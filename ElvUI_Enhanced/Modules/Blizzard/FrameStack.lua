local E, L, V, P, G = unpack(ElvUI)
if E:GetModule("ElvUI_Enhanced"):IsOffInGlobal("frameStack") then return end

local mod = E:GetModule("Enhanced_Blizzard")
local S = E:GetModule("Skins")
local CH = E:GetModule("Chat")

local _G = _G
local ipairs, next, pcall, rawget, select, tostring, type = ipairs, next, pcall, rawget, select, tostring, type
local floor, max, min = math.floor, math.max, math.min
local find, format, gsub, lower, match = string.find, string.format, string.gsub, string.lower, string.match
local tremove, tsort, wipe = table.remove, table.sort, table.wipe

local CreateFrame = CreateFrame
local EnumerateFrames = EnumerateFrames
local GetMouseFocus = GetMouseFocus
local IsAddOnLoaded, LoadAddOn = IsAddOnLoaded, LoadAddOn
local loadstring = loadstring

-- the frame stack of retail (/fstack): ALT for the next frame, SHIFT for its textures and CTRL to inspect it
local FrameStack = {}
mod.FrameStack = FrameStack

-- the table inspector of retail (CTRL in the frame stack, /tinspect)
local Inspector = {}
mod.Inspector = Inspector

local UPDATE_TIME = 0.1
local MAX_LINES = 40
local ROW_HEIGHT = 18

local strataOrder = {WORLD = 0, BACKGROUND = 1, LOW = 2, MEDIUM = 3, HIGH = 4, DIALOG = 5, FULLSCREEN = 6, FULLSCREEN_DIALOG = 7, TOOLTIP = 8}

-- names which were found in the parent, kept as long as the frame has no other one
local names = setmetatable({}, {__mode = "k"})

local function IsObject(object)
	return type(object) == "table" and type(rawget(object, 0)) == "userdata" and object.GetObjectType ~= nil
end

local function GetObjectName(object)
	local name = object.GetName and object:GetName()
	if name then return name end

	name = names[object]
	if name then return name end

	local parent = object.GetParent and object:GetParent()
	if parent then
		for key, value in next, parent do
			if value == object and type(key) == "string" then
				name = format("%s.%s", GetObjectName(parent), key)
				names[object] = name

				return name
			end
		end
	end

	return match(tostring(object), "table: (.+)") or tostring(object)
end

local stack, order, lines = {}, {}, {}
local tooltip, highlight, hitRect
local selected, focus, lastMouse, showTextures

local function SortStack(a, b)
	local strataA, strataB = strataOrder[a:GetFrameStrata()] or -1, strataOrder[b:GetFrameStrata()] or -1
	if strataA ~= strataB then return strataA > strataB end

	local levelA, levelB = a:GetFrameLevel(), b:GetFrameLevel()
	if levelA ~= levelB then return levelA > levelB end

	return order[a] > order[b]
end

function FrameStack:Scan()
	wipe(stack)
	wipe(order)

	local showHidden, index = tooltip.showHidden, 0
	local frame = EnumerateFrames()
	while frame do
		if frame ~= tooltip and frame ~= highlight and (showHidden or frame:IsVisible()) and frame:IsMouseOver() then
			index = index + 1
			stack[index] = frame
			order[frame] = index
		end

		frame = EnumerateFrames(frame)
	end

	tsort(stack, SortStack)

	-- what was picked with ALT stays until the mouse moves on to something else
	local mouse = GetMouseFocus()
	if mouse ~= lastMouse then
		lastMouse, selected = mouse, nil
	end

	focus = selected and order[selected] and selected or mouse and order[mouse] and mouse or stack[1]
end

function FrameStack:Highlight()
	if not focus or focus == _G.WorldFrame then
		highlight:Hide()
		return
	end

	highlight:ClearAllPoints()
	highlight:SetPoint("BOTTOMLEFT", focus)
	highlight:SetPoint("TOPRIGHT", focus)
	highlight:Show()

	local left, right, top, bottom = focus:GetHitRectInsets()
	if left ~= 0 or right ~= 0 or top ~= 0 or bottom ~= 0 then
		local scale = focus:GetEffectiveScale()
		hitRect:ClearAllPoints()
		hitRect:SetPoint("TOPLEFT", focus, left * scale, -top * scale)
		hitRect:SetPoint("BOTTOMRIGHT", focus, -right * scale, bottom * scale)
		hitRect:Show()
	else
		hitRect:Hide()
	end
end

function FrameStack:AddTextures()
	local found
	for _, region in ipairs({focus:GetRegions()}) do
		if region:IsObjectType("Texture") and region:IsShown() and region:IsMouseOver() then
			if not found then
				found = true
				tooltip:AddLine(" ")
				tooltip:AddLine(L["Textures"], 1, .82, 0)
			end

			tooltip:AddDoubleLine(format("%s  |cff808080%s|r", GetObjectName(region), region:GetDrawLayer() or ""), tostring(region:GetTexture()), 1, 1, 1, .4, .8, 1)
		end
	end

	if not found then
		tooltip:AddLine(" ")
		tooltip:AddLine(L["No textures here"], .5, .5, .5)
	end
end

function FrameStack:Update()
	self:Scan()
	self:Highlight()

	-- the lines first, the list can be a lot longer than the screen
	wipe(lines)
	local strata, position
	for _, frame in ipairs(stack) do
		local current = frame:GetFrameStrata()
		if current ~= strata then
			strata = current
			lines[#lines + 1] = strata
		end

		lines[#lines + 1] = frame
		if frame == focus then
			position = #lines
		end
	end

	local first = max(min((position or 1) - floor(MAX_LINES / 2), #lines - MAX_LINES + 1), 1)
	local last = min(first + MAX_LINES - 1, #lines)

	tooltip:ClearLines()
	tooltip:AddLine(L["Frame Stack"], 1, 1, 1)

	if first > 1 then
		tooltip:AddLine("...", .5, .5, .5)
	end

	for i = first, last do
		local line = lines[i]
		if type(line) == "string" then
			tooltip:AddLine(line, 1, .82, 0)
		elseif line == focus then
			tooltip:AddLine(format("-> <%d> %s", line:GetFrameLevel(), GetObjectName(line)), 0, 1, 0)
		elseif line:IsVisible() then
			tooltip:AddLine(format("   <%d> %s", line:GetFrameLevel(), GetObjectName(line)), 1, 1, 1)
		else
			tooltip:AddLine(format("   <%d> %s", line:GetFrameLevel(), GetObjectName(line)), .5, .5, .5)
		end
	end

	if last < #lines then
		tooltip:AddLine("...", .5, .5, .5)
	end

	if showTextures and focus then
		self:AddTextures()
	end

	tooltip:AddLine(" ")
	tooltip:AddLine(L["ALT: next frame, SHIFT: textures, CTRL: inspect"], .4, .8, 1)
	tooltip:Show()
end

function FrameStack:Cycle(delta)
	if #stack == 0 then return end

	local index = 1
	for i, frame in ipairs(stack) do
		if frame == focus then
			index = i
			break
		end
	end

	selected = stack[(index - 1 + delta) % #stack + 1]
	self:Update()
end

function FrameStack:OnKey(key, state)
	if state ~= 1 then return end

	if key == "LALT" or key == "RALT" then
		self:Cycle(key == "LALT" and 1 or -1)
	elseif key == "LSHIFT" or key == "RSHIFT" then
		showTextures = not showTextures
		self:Update()
	elseif (key == "LCTRL" or key == "RCTRL") and focus then
		Inspector:Inspect(focus)
	end
end

local elapsedTime = 0
local function FrameStack_OnUpdate(_, elapsed)
	elapsedTime = elapsedTime + elapsed

	if elapsedTime >= UPDATE_TIME then
		elapsedTime = 0
		FrameStack:Update()
	end
end

-- Inspector
local entries, filtered, history, rows = {}, {}, {}, {}
local target, filter, window = nil, ""

local function ValueText(value)
	local kind = type(value)
	if kind == "string" then
		return format('|cffce9178"%s"|r', (gsub(value, "|", "||")))
	elseif kind == "number" then
		return format("|cffb5cea8%s|r", tostring(value))
	elseif IsObject(value) then
		return format("|cff66c3d1%s|r |cff808080%s|r", GetObjectName(value), value:GetObjectType())
	elseif kind == "table" then
		return format("|cffffd100%s|r", tostring(value))
	end

	return format("|cff569cd6%s|r", tostring(value))
end

local function Round(value)
	return type(value) == "number" and floor(value * 100 + .5) / 100 or value
end

function Inspector:AddHeader(text)
	entries[#entries + 1] = {header = text}
end

-- only text which is shown is made, a table can have thousands of values
function Inspector:Add(name, value, text)
	entries[#entries + 1] = {name = tostring(name), value = value, text = text}
end

function Inspector:AddMethod(name, method)
	if target[method] then
		local ok, value = pcall(target[method], target)
		if ok and value ~= nil then
			self:Add(name, Round(value))
		end
	end
end

function Inspector:AddList(header, method)
	if not target[method] then return end

	local list = {target[method](target)}
	if #list == 0 then return end

	self:AddHeader(format("%s (%d)", header, #list))
	for i, object in ipairs(list) do
		self:Add(i, object)
	end
end

local scripts = {"OnLoad", "OnShow", "OnHide", "OnUpdate", "OnEvent", "OnClick", "PreClick", "PostClick", "OnDoubleClick", "OnEnter", "OnLeave", "OnMouseDown", "OnMouseUp", "OnMouseWheel", "OnDragStart", "OnDragStop", "OnReceiveDrag", "OnSizeChanged", "OnValueChanged", "OnTextChanged", "OnAttributeChanged"}

function Inspector:AddObject()
	self:AddHeader(L["Attributes"])
	self:AddMethod(L["Type"], "GetObjectType")
	self:AddMethod(L["Parent"], "GetParent")
	self:AddMethod(L["Frame Strata"], "GetFrameStrata")
	self:AddMethod(L["Frame Level"], "GetFrameLevel")
	self:AddMethod(L["Draw Layer"], "GetDrawLayer")
	self:AddMethod(L["Texture"], "GetTexture")
	self:AddMethod(L["Text"], "GetText")
	self:AddMethod(L["Width"], "GetWidth")
	self:AddMethod(L["Height"], "GetHeight")
	self:AddMethod(L["Scale"], "GetEffectiveScale")
	self:AddMethod(L["Alpha"], "GetAlpha")

	for _, method in ipairs({"IsShown", "IsVisible", "IsMouseEnabled", "IsProtected"}) do
		if target[method] then
			self:Add(method, target[method](target) and true or false)
		end
	end

	for i = 1, target.GetNumPoints and target:GetNumPoints() or 0 do
		local point, relativeTo, relativePoint, x, y = target:GetPoint(i)
		self:Add(L["Point"].." "..i, relativeTo, format("%s, %s, %s, %s, %s", point, relativeTo and GetObjectName(relativeTo) or "nil", relativePoint or point, tostring(Round(x)), tostring(Round(y))))
	end

	self:AddList(L["Children"], "GetChildren")
	self:AddList(L["Regions"], "GetRegions")

	if target.HasScript then
		local first = true
		for _, script in ipairs(scripts) do
			local handler = target:HasScript(script) and target:GetScript(script)
			if handler then
				if first then
					first = nil
					self:AddHeader(L["Scripts"])
				end

				self:Add(script, handler)
			end
		end
	end
end

local function SortKeys(a, b)
	local typeA, typeB = type(a), type(b)
	if typeA == "number" and typeB == "number" then return a < b end
	if typeA ~= typeB then return typeA == "number" or typeB ~= "number" and typeA < typeB end

	return tostring(a) < tostring(b)
end

function Inspector:Refresh()
	wipe(entries)

	local object = IsObject(target)
	if object then
		self:AddObject()
	end

	local keys = {}
	for key in next, target do
		if not (object and key == 0) then
			keys[#keys + 1] = key
		end
	end

	if #keys > 0 then
		tsort(keys, SortKeys)

		self:AddHeader(format("%s (%d)", L["Values"], #keys))
		for _, key in ipairs(keys) do
			self:Add(key, rawget(target, key))
		end
	end

	window.title:SetText(object and GetObjectName(target) or self.name or tostring(target))
	if #history > 0 then window.back:Enable() else window.back:Disable() end
	if object and target:GetParent() then window.parent:Enable() else window.parent:Disable() end

	self:SetFilter(filter)
end

function Inspector:SetFilter(text)
	filter = lower(text)
	wipe(filtered)

	for _, entry in ipairs(entries) do
		if filter == "" then
			filtered[#filtered + 1] = entry
		elseif not entry.header and (find(lower(entry.name), filter, 1, true) or find(lower(entry.text or type(entry.value) == "string" and entry.value or IsObject(entry.value) and GetObjectName(entry.value) or ""), filter, 1, true)) then
			filtered[#filtered + 1] = entry
		end
	end

	window.scroll:SetValue(0)
	self:UpdateRows()
end

function Inspector:Inspect(value, name, isBack)
	if type(value) ~= "table" then return end

	if not window then
		self:Create()
	end

	if target and target ~= value and not isBack then
		history[#history + 1] = target
	end

	target, self.name = value, name

	window:Show()
	window.search:SetText("")
	self:Refresh()
end

function Inspector:Back()
	local value = tremove(history)
	if value then
		self:Inspect(value, nil, true)
	end
end

function Inspector:UpdateRows()
	local visible = max(floor((window.list:GetHeight() - 4) / ROW_HEIGHT), 1)
	local maximum = max(#filtered - visible, 0)

	window.scroll:SetMinMaxValues(0, maximum)

	local offset = min(floor(window.scroll:GetValue() + .5), maximum)
	for i = 1, max(visible, #rows) do
		local entry = i <= visible and filtered[offset + i]
		if entry then
			local row = rows[i] or self:CreateRow(i)
			row.entry = entry

			if entry.header then
				row.name:SetText(format("|cffffd100%s|r", entry.header))
				row.value:SetText("")
			else
				row.name:SetText(entry.name)
				row.value:SetText(entry.text or ValueText(entry.value))
			end

			row:Show()
		elseif rows[i] then
			rows[i]:Hide()
		end
	end
end

-- same clicks as in the developer tools of ElvUI on retail
local function Row_OnClick(row, button)
	local entry = row.entry
	if entry.header then return end

	local value = entry.value
	if button == "RightButton" then
		CH:SetChatEditBoxMessage(IsObject(value) and GetObjectName(value) or tostring(value))
	elseif button == "MiddleButton" then
		if IsObject(value) then
			local key = value:IsObjectType("Texture") and "TEX" or "FRAME"
			_G[key] = value
			E:Print(format("_G.%s set to: ", key), GetObjectName(value))
		end
	elseif type(value) == "table" then
		Inspector:Inspect(value, entry.name)
	end
end

-- shows on the screen what the mouse is over in the list
local function Row_OnEnter(row)
	local value = row.entry and row.entry.value
	if IsObject(value) and value.IsVisible and value:IsVisible() and value ~= _G.WorldFrame then
		highlight:ClearAllPoints()
		highlight:SetPoint("BOTTOMLEFT", value)
		highlight:SetPoint("TOPRIGHT", value)
		hitRect:Hide()
		highlight:Show()
	end
end

local function Row_OnLeave()
	highlight:Hide()
end

function Inspector:CreateRow(index)
	local row = CreateFrame("Button", nil, window.list)
	row:Height(ROW_HEIGHT)
	row:Point("TOPLEFT", 4, -(index - 1) * ROW_HEIGHT - 2)
	row:Point("RIGHT", -4, 0)
	row:RegisterForClicks("LeftButtonUp", "RightButtonUp", "MiddleButtonUp")
	row:SetScript("OnClick", Row_OnClick)
	row:SetScript("OnEnter", Row_OnEnter)
	row:SetScript("OnLeave", Row_OnLeave)

	local texture = row:CreateTexture(nil, "HIGHLIGHT")
	texture:SetTexture(1, 1, 1, .1)
	texture:SetAllPoints()

	row.name = row:CreateFontString(nil, "OVERLAY")
	row.name:FontTemplate(nil, 12)
	row.name:SetJustifyH("LEFT")
	row.name:Height(ROW_HEIGHT) -- only one line
	row.name:Width(170)
	row.name:Point("LEFT")

	row.value = row:CreateFontString(nil, "OVERLAY")
	row.value:FontTemplate(nil, 12)
	row.value:SetJustifyH("LEFT")
	row.value:Height(ROW_HEIGHT)
	row.value:Point("LEFT", row.name, "RIGHT", 6, 0)
	row.value:Point("RIGHT")

	rows[index] = row

	return row
end

local function CreateButton(text, width, func)
	local button = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
	button:Size(width, 20)
	button:SetText(text)
	button:SetScript("OnClick", func)
	S:HandleButton(button)

	return button
end

function Inspector:Create()
	window = CreateFrame("Frame", "EnhancedInspector", E.UIParent)
	self.window = window
	window:Hide()
	window:Size(500, 420)
	window:Point("CENTER")
	window:SetFrameStrata("DIALOG")
	window:SetToplevel(true)
	window:SetClampedToScreen(true)
	window:EnableMouse(true)
	window:SetMovable(true)
	window:SetResizable(true)
	window:SetMinResize(400, 200)
	window:RegisterForDrag("LeftButton")
	window:SetScript("OnDragStart", window.StartMoving)
	window:SetScript("OnDragStop", window.StopMovingOrSizing)
	window:SetTemplate("Transparent")

	window.title = window:CreateFontString(nil, "OVERLAY")
	window.title:FontTemplate(nil, 14)
	window.title:SetTextColor(1, .82, 0)
	window.title:Height(16)
	window.title:Point("TOPLEFT", 10, -8)
	window.title:Point("TOPRIGHT", -30, -8)

	local close = CreateFrame("Button", nil, window, "UIPanelCloseButton")
	close:SetScript("OnClick", function() window:Hide() end)
	S:HandleCloseButton(close, window)

	window.back = CreateButton(BACK, 70, function() Inspector:Back() end)
	window.back:Point("TOPLEFT", 8, -30)
	window.parent = CreateButton(L["Parent"], 70, function() Inspector:Inspect(target:GetParent()) end)
	window.parent:Point("LEFT", window.back, "RIGHT", 4, 0)
	local refresh = CreateButton(L["Refresh"], 70, function() Inspector:Refresh() end)
	refresh:Point("LEFT", window.parent, "RIGHT", 4, 0)

	local editBox = CreateFrame("EditBox", "EnhancedInspectorSearch", window, "InputBoxTemplate")
	window.search = editBox
	editBox:SetAutoFocus(false)
	editBox:Height(18)
	editBox:Point("LEFT", refresh, "RIGHT", 10, 0)
	editBox:Point("RIGHT", -13, 0)
	S:HandleEditBox(editBox)

	local hint = editBox:CreateFontString(nil, "OVERLAY")
	hint:FontTemplate(nil, 12)
	hint:SetTextColor(.5, .5, .5)
	hint:Point("LEFT", 2, 0)
	hint:SetText(SEARCH)

	window.list = CreateFrame("Frame", nil, window)
	window.list:Point("TOPLEFT", 8, -56)
	window.list:Point("BOTTOMRIGHT", -26, 20)
	window.list:SetTemplate()
	window.list:EnableMouseWheel(true)
	window.list:SetScript("OnMouseWheel", function(_, delta)
		window.scroll:SetValue(window.scroll:GetValue() - delta * 3)
	end)

	window.scroll = CreateFrame("Slider", nil, window)
	window.scroll:SetOrientation("VERTICAL")
	window.scroll:SetMinMaxValues(0, 0)
	window.scroll:SetValueStep(1)
	window.scroll:SetValue(0)
	window.scroll:Point("TOPLEFT", window.list, "TOPRIGHT", 4, 0)
	window.scroll:Point("BOTTOMLEFT", window.list, "BOTTOMRIGHT", 4, 0)
	S:HandleSliderFrame(window.scroll)

	local resize = CreateFrame("Button", nil, window)
	resize:Size(16)
	resize:Point("BOTTOMRIGHT", -1, 1)
	resize:SetNormalTexture([[Interface\ChatFrame\UI-ChatIM-SizeGrabber-Up]])
	resize:SetHighlightTexture([[Interface\ChatFrame\UI-ChatIM-SizeGrabber-Highlight]])
	resize:SetPushedTexture([[Interface\ChatFrame\UI-ChatIM-SizeGrabber-Down]])
	resize:SetScript("OnMouseDown", function() window:StartSizing("BOTTOMRIGHT") end)
	resize:SetScript("OnMouseUp", function() window:StopMovingOrSizing() end)

	editBox:SetScript("OnEscapePressed", function(box) box:SetText("") box:ClearFocus() end)
	editBox:SetScript("OnEnterPressed", editBox.ClearFocus)
	editBox:SetScript("OnTextChanged", function(box)
		local text = box:GetText()
		if text == "" then hint:Show() else hint:Hide() end
		if lower(text) ~= filter then
			Inspector:SetFilter(text)
		end
	end)

	window.scroll:SetScript("OnValueChanged", function() Inspector:UpdateRows() end)
	window:SetScript("OnSizeChanged", function() Inspector:UpdateRows() end)
	window:SetScript("OnHide", function() -- do not keep what was looked at in the memory
		wipe(entries)
		wipe(filtered)
		wipe(history)
		target = nil
		highlight:Hide()
	end)
end

function Inspector:HandleSlashCmd(msg)
	msg = match(msg or "", "^%s*(.-)%s*$")

	local value
	if msg == "" then
		value = GetMouseFocus()
	else
		local func = loadstring("return "..msg)
		if func then
			value = select(2, pcall(func))
		end
	end

	if type(value) == "table" then
		self:Inspect(value, msg ~= "" and msg or nil)
	else
		E:Print(format("%s: %s", msg, tostring(value)))
	end
end

function mod:FrameStackInitialize()
	if not IsAddOnLoaded("Blizzard_DebugTools") then
		LoadAddOn("Blizzard_DebugTools")
	end

	-- the tooltip of the game and the highlight of ElvUI, only filled in another way
	tooltip = _G.FrameStackTooltip
	highlight = _G.FrameStackHighlight
	hitRect = _G.FrameStackHighlightHitRectTexture

	tooltip:SetScript("OnUpdate", FrameStack_OnUpdate)

	local listener = CreateFrame("Frame")
	listener:SetScript("OnEvent", function(_, _, key, state) FrameStack:OnKey(key, state) end)
	tooltip:HookScript("OnShow", function() listener:RegisterEvent("MODIFIER_STATE_CHANGED") end)
	tooltip:HookScript("OnHide", function()
		listener:UnregisterEvent("MODIFIER_STATE_CHANGED")
		highlight:Hide()

		wipe(stack)
		wipe(order)
		wipe(lines)
		selected, focus, lastMouse = nil, nil, nil
	end)

	_G.SLASH_ENHANCED_TINSPECT1 = "/tinspect"
	_G.SLASH_ENHANCED_TINSPECT2 = "/tableinspect"
	_G.SlashCmdList.ENHANCED_TINSPECT = function(msg)
		Inspector:HandleSlashCmd(msg)
	end
end
