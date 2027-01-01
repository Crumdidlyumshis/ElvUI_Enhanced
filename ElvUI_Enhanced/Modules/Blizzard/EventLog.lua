local E, L, V, P, G = unpack(ElvUI)
if E:GetModule("ElvUI_Enhanced"):IsOffInGlobal("eventLog") then return end

local mod = E:GetModule("Enhanced_Blizzard")
local S = E:GetModule("Skins")
local TT = E:GetModule("Tooltip")

local _G = _G
local ipairs, pairs, select, tonumber, tostring, type = ipairs, pairs, select, tonumber, tostring, type
local floor, max, min = math.floor, math.max, math.min
local find, format, gsub, lower = string.find, string.format, string.gsub, string.lower
local tconcat, tremove, tsort, wipe = table.concat, table.remove, table.sort, table.wipe

local CreateFrame = CreateFrame
local IsAddOnLoaded, LoadAddOn = IsAddOnLoaded, LoadAddOn
local GetTime, date, time = GetTime, date, time

-- the event log of retail (/etrace)
local EventLog = {}
mod.EventLog = EventLog

local MAX_ENTRIES, TRIM = 1000, 100
local ROW_HEIGHT = 24
local BUTTON_SIZE = 18
local UPDATE_TIME = 0.1

local log, results, filterList, rows, parts = {}, {}, {}, {}, {}
local view, search = "log", ""
local frames, lastTime, marks = 0, 0, 0
local frame, listener, tooltip, selected, capture
local clock = time() - GetTime()

-- these happen all the time and only hide the interesting ones
local defaultFilters = {
	"ACTIONBAR_SLOT_CHANGED",
	"ACTIONBAR_UPDATE_COOLDOWN",
	"ACTIONBAR_UPDATE_STATE",
	"ACTIONBAR_UPDATE_USABLE",
	"BAG_UPDATE_COOLDOWN",
	"COMBAT_LOG_EVENT",
	"CURSOR_UPDATE",
	"SPELL_UPDATE_COOLDOWN",
	"SPELL_UPDATE_USABLE",
	"UPDATE_INVENTORY_ALERTS",
	"UPDATE_MOUSEOVER_UNIT"
}

function EventLog:DB()
	local db = EnhancedDB.EventLog
	if not db then
		db = {arguments = true, time = true, hidden = false, width = 600, height = 400}
		EnhancedDB.EventLog = db
	end

	if not db.filters then
		db.filters = {}
		for _, event in ipairs(defaultFilters) do
			db.filters[event] = true
		end
	end

	return db
end

function EventLog:FormatValue(value)
	local kind = type(value)
	if kind == "string" then
		return format('|cffce9178"%s"|r', (gsub(value, "|", "||")))
	elseif kind == "number" then
		return format("|cffb5cea8%s|r", tostring(value))
	elseif kind == "nil" then
		return "|cff808080nil|r"
	end

	return format("|cff569cd6%s|r", tostring(value))
end

function EventLog:FormatTime(entry)
	local now = clock + entry.time
	return format("%s.%03d", date("%H:%M:%S", floor(now)), floor((now % 1) * 1000))
end

function EventLog:FormatArguments(entry)
	if entry.args == 0 then return "" end

	wipe(parts)
	for i = 1, entry.args do
		parts[i] = self:FormatValue(entry[i])
	end

	return tconcat(parts, ", ")
end

function EventLog:Matches(entry)
	if find(lower(entry.event), search, 1, true) then return true end

	for i = 1, entry.args do
		local value = entry[i]
		if value ~= nil and find(lower(tostring(value)), search, 1, true) then return true end
	end
end

function EventLog:UpdateResults()
	wipe(results)

	if search ~= "" then
		for _, entry in ipairs(log) do
			if self:Matches(entry) then
				results[#results + 1] = entry
			end
		end
	end
end

function EventLog:UpdateFilterList()
	wipe(filterList)

	for event in pairs(self:DB().filters) do
		filterList[#filterList + 1] = event
	end

	tsort(filterList)
end

function EventLog:GetList()
	return view == "filter" and filterList or search ~= "" and results or log
end

-- keeps the newest line in view, but only when it was before
function EventLog:ListChanged(removed)
	if not frame then return end

	local _, maximum = frame.scroll:GetMinMaxValues()
	local value = frame.scroll:GetValue()
	frame.follow = view == "log" and value >= maximum

	if removed and not frame.follow then
		frame.scroll:SetValue(max(value - removed, 0))
	end

	frame.dirty = true
end

function EventLog:Add(event, ...)
	local now = GetTime()
	local entry = {event = event, time = now, passed = lastTime > 0 and now - lastTime or 0, frame = frames, args = select("#", ...), ...}
	lastTime = now

	local removed
	if #log >= MAX_ENTRIES + TRIM then
		local count = #log
		for i = 1, count do
			log[i] = log[i + TRIM]
		end

		if selected and selected.time < log[1].time then
			selected = nil
			tooltip:Hide()
		end

		self:UpdateResults()
		removed = search == "" and TRIM or nil
	end

	log[#log + 1] = entry
	if search ~= "" and self:Matches(entry) then
		results[#results + 1] = entry
	end

	self:ListChanged(removed)

	return entry
end

function EventLog:OnEvent(event, ...)
	if self:DB().filters[event] then return end

	self:Add(event, ...)

	if capture then
		capture = capture - 1

		if capture <= 0 then
			self:SetRunning(false)
		end
	end
end

function EventLog:Mark()
	marks = marks + 1
	self:Add(format("%s %d", L["Mark"], marks)).mark = true
end

function EventLog:Clear()
	wipe(log)
	wipe(results)
	selected, marks = nil, 0

	tooltip:Hide()
	self:ListChanged()
end

function EventLog:SetFilter(event, value)
	self:DB().filters[event] = value

	if value then
		for i = #log, 1, -1 do
			if log[i].event == event then
				if selected == log[i] then
					selected = nil
					tooltip:Hide()
				end

				tremove(log, i)
			end
		end

		self:UpdateResults()
	end

	self:UpdateFilterList()
	self:ListChanged()
end

function EventLog:SetAllFilters(value)
	local filters = self:DB().filters
	for event in pairs(filters) do
		filters[event] = value
	end

	self:UpdateFilterList()
	self:ListChanged()
end

function EventLog:ResetFilters()
	self:DB().filters = nil

	self:UpdateFilterList()
	self:ListChanged()
end

function EventLog:UpdateListener()
	local active = frame.running and (frame:IsShown() or self:DB().hidden)
	if active == listener.active then return end

	listener.active = active
	if active then
		lastTime = 0
		listener:RegisterAllEvents()
		listener:Show()
	else
		listener:UnregisterAllEvents()
		listener:Hide()
	end
end

function EventLog:SetRunning(running)
	frame.running = running
	frame.playback:SetText(running and L["Pause"] or START)

	if not running then
		capture = nil
	end

	self:UpdateListener()
end

function EventLog:SetSearch(text)
	search = lower(text)

	self:UpdateResults()
	self:ListChanged()
	frame.follow = true
end

function EventLog:SetView(name)
	view = name
	selected = nil
	tooltip:Hide()

	local isLog = name == "log"
	for _, object in ipairs(frame.logBar) do
		if isLog then object:Show() else object:Hide() end
	end
	for _, object in ipairs(frame.filterBar) do
		if isLog then object:Hide() else object:Show() end
	end

	if isLog then
		frame.viewLog:Disable()
		frame.viewFilter:Enable()
	else
		frame.viewLog:Enable()
		frame.viewFilter:Disable()
		self:UpdateFilterList()
	end

	frame.scroll:SetValue(0)
	frame.follow = isLog
	frame.dirty = true
end

function EventLog:ShowTooltip(row)
	local entry = row.entry
	if view ~= "log" or not entry then return end

	tooltip:SetOwner(row, "ANCHOR_NONE")
	tooltip:ClearAllPoints()
	tooltip:Point("TOPLEFT", frame, "TOPRIGHT", 4, 0)
	tooltip:AddLine(entry.event, 1, 1, 1)
	tooltip:AddDoubleLine(L["Time"], self:FormatTime(entry), 1, .82, 0, 1, 1, 1)
	tooltip:AddDoubleLine(L["Since the last event"], format("%.3f", entry.passed), 1, .82, 0, 1, 1, 1)
	tooltip:AddDoubleLine(L["Frame"], entry.frame, 1, .82, 0, 1, 1, 1)

	for i = 1, entry.args do
		tooltip:AddDoubleLine(format("arg %d:", i), self:FormatValue(entry[i]), 1, .82, 0, 1, 1, 1)
	end

	tooltip:Show()
end

local function Row_OnEnter(row)
	if not selected then
		EventLog:ShowTooltip(row)
	end
end

local function Row_OnLeave()
	if not selected then
		tooltip:Hide()
	end
end

-- a click keeps the tooltip, another one lets it go
local function Row_OnClick(row)
	if view == "filter" then
		EventLog:SetFilter(row.event, not EventLog:DB().filters[row.event])
		return
	end

	if selected == row.entry then
		selected = nil
		tooltip:Hide()
	else
		selected = row.entry
		EventLog:ShowTooltip(row)
	end

	frame.dirty = true
end

local function Row_OnDoubleClick(row)
	if view == "log" and row.entry and not row.entry.mark then
		frame.search:SetText(row.entry.event)
	end
end

local function Remove_OnClick(button)
	local row = button:GetParent()
	EventLog:SetFilter(row.event, view == "log" or nil)
end

local function Check_OnClick(button)
	Row_OnClick(button:GetParent())
end

function EventLog:CreateRow(index)
	local row = CreateFrame("Button", nil, frame.list)
	row:Height(ROW_HEIGHT)
	row:Point("TOPLEFT", 2, -(index - 1) * ROW_HEIGHT - 2)
	row:Point("RIGHT", -2, 0)
	row:SetScript("OnEnter", Row_OnEnter)
	row:SetScript("OnLeave", Row_OnLeave)
	row:SetScript("OnClick", Row_OnClick)
	row:SetScript("OnDoubleClick", Row_OnDoubleClick)

	local highlight = row:CreateTexture(nil, "HIGHLIGHT")
	highlight:SetTexture(1, 1, 1, .1)
	highlight:SetAllPoints()

	row.background = row:CreateTexture(nil, "BACKGROUND")
	row.background:Point("TOPLEFT")
	row.background:Point("BOTTOMRIGHT", 0, 1)

	row.selected = row:CreateTexture(nil, "BORDER")
	row.selected:SetTexture(1, .82, 0, .2)
	row.selected:SetAllPoints()

	row.remove = CreateFrame("Button", nil, row, "UIPanelCloseButton")
	row.remove:SetScript("OnClick", Remove_OnClick)
	S:HandleCloseButton(row.remove)
	row.remove:ClearAllPoints()
	row.remove:Size(BUTTON_SIZE)
	row.remove:SetHitRectInsets(0, 0, 0, 0)
	row.remove:Point("LEFT", 0, 0)

	row.check = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
	row.check:SetScript("OnClick", Check_OnClick)
	S:HandleCheckBox(row.check)
	row.check:ClearAllPoints()
	row.check:Size(BUTTON_SIZE + 4)
	row.check:Point("LEFT", row.remove, "RIGHT", 0, 0)

	row.time = row:CreateFontString(nil, "OVERLAY")
	row.time:FontTemplate(nil, 12)
	row.time:SetTextColor(.6, .6, .6)
	row.time:SetJustifyH("RIGHT")
	row.time:Point("RIGHT", -2, 0)

	row.text = row:CreateFontString(nil, "OVERLAY")
	row.text:FontTemplate(nil, 13)
	row.text:SetJustifyH("LEFT")
	row.text:Height(ROW_HEIGHT) -- only one line

	rows[index] = row

	return row
end

function EventLog:UpdateRow(row, data, index)
	local db = self:DB()

	-- every other row is a bit lighter, it belongs to the entry so it moves along with it
	local shade = index % 2 == 0 and .083 or .075
	row.background:SetTexture(shade, shade, shade)

	row.text:ClearAllPoints()

	if view == "filter" then
		row.entry, row.event = nil, data
		row.text:Point("LEFT", row.check, "RIGHT", 4, 0)
		row.text:Point("RIGHT", -2, 0)
		row.text:SetText(data)
		row.check:SetChecked(db.filters[data])
		row.check:Show()
		row.remove:Show()
		row.time:Hide()
		row.selected:Hide()
	else
		row.entry, row.event = data, data.event
		row.text:Point("LEFT", row.remove, "RIGHT", 4, 0)
		row.check:Hide()

		if db.time then
			row.time:SetText(self:FormatTime(data))
			row.time:Show()
			row.text:Point("RIGHT", row.time, "LEFT", -6, 0)
		else
			row.time:Hide()
			row.text:Point("RIGHT", -2, 0)
		end

		if data.mark then
			row.remove:Hide()
			row.text:SetText(format("|cff66c3d1%s|r", data.event))
		else
			row.remove:Show()
			row.text:SetText(db.arguments and format("|cffffd100%s|r  %s", data.event, self:FormatArguments(data)) or format("|cffffd100%s|r", data.event))
		end

		if data == selected then row.selected:Show() else row.selected:Hide() end
	end

	row:Show()
end

function EventLog:Refresh()
	frame.dirty = nil

	local list = self:GetList()
	local visible = max(floor((frame.list:GetHeight() - 4) / ROW_HEIGHT), 1)
	local maximum = max(#list - visible, 0)

	frame.scroll:SetMinMaxValues(0, maximum)
	if frame.follow then
		frame.scroll:SetValue(maximum)
	end

	local offset = min(floor(frame.scroll:GetValue() + .5), maximum)
	for i = 1, max(visible, #rows) do
		local data = i <= visible and list[offset + i]
		if data then
			self:UpdateRow(rows[i] or self:CreateRow(i), data, offset + i)
		elseif rows[i] then
			rows[i]:Hide()
		end
	end

	frame.dirty = nil -- moving the scroll bar asks for another one
end

local elapsedTime = 0
local function OnUpdate(_, elapsed)
	elapsedTime = elapsedTime + elapsed

	if frame.dirty and elapsedTime >= UPDATE_TIME then
		elapsedTime = 0
		EventLog:Refresh()
	end
end

local function OnMouseWheel(_, delta)
	frame.scroll:SetValue(frame.scroll:GetValue() - delta * 3)
end

function EventLog:OpenOptions(button)
	local db = self:DB()
	local function Toggle(text, key)
		return {text = text, checked = db[key], keepShownOnClick = true, func = function()
			db[key] = not db[key]
			frame.dirty = true
			EventLog:UpdateListener()
		end}
	end

	E:SetEasyMenuAnchor(E.EasyMenu, button)
	_G.EasyMenu({
		Toggle(L["Show Arguments"], "arguments"),
		Toggle(L["Show Time"], "time"),
		Toggle(L["Log Events When Hidden"], "hidden"),
		{text = L["Restore Default Filters"], notCheckable = true, func = function() EventLog:ResetFilters() end}
	}, E.EasyMenu, nil, nil, nil, "MENU")
end

local function CreateButton(text, width, func)
	local button = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
	button:Size(width, 20)
	button:SetText(text)
	button:SetScript("OnClick", func)
	S:HandleButton(button)

	return button
end

function EventLog:Create()
	local db = self:DB()

	frame = CreateFrame("Frame", "EnhancedEventLog", E.UIParent)
	self.frame = frame
	frame:Hide()
	frame:Size(db.width, db.height)
	frame:Point("CENTER")
	frame:SetFrameStrata("HIGH")
	frame:SetToplevel(true)
	frame:SetClampedToScreen(true)
	frame:EnableMouse(true)
	frame:SetMovable(true)
	frame:SetResizable(true)
	frame:SetMinResize(480, 200)
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnDragStart", frame.StartMoving)
	frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
	frame:SetTemplate("Transparent")

	local title = frame:CreateFontString(nil, "OVERLAY")
	title:FontTemplate(nil, 14)
	title:SetTextColor(1, .82, 0)
	title:Point("TOP", 0, -8)
	title:SetText(L["Event Log"])

	local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
	close:SetScript("OnClick", function() frame:Hide() end)
	S:HandleCloseButton(close, frame)

	-- which list is shown, and the options
	frame.viewLog = CreateButton(L["Log"], 80, function() EventLog:SetView("log") end)
	frame.viewLog:Point("TOPLEFT", 8, -30)
	frame.viewFilter = CreateButton(FILTERS, 80, function() EventLog:SetView("filter") end)
	frame.viewFilter:Point("LEFT", frame.viewLog, "RIGHT", 4, 0)

	local options = CreateButton(L["Options"], 80, function(button) EventLog:OpenOptions(button) end)
	options:Point("TOPRIGHT", -8, -30)

	-- bar of the log
	local discard = CreateButton(L["Discard All"], 90, function() EventLog:Clear() end)
	discard:Point("TOPRIGHT", -8, -56)
	frame.playback = CreateButton(L["Pause"], 70, function() EventLog:SetRunning(not frame.running) end)
	frame.playback:Point("RIGHT", discard, "LEFT", -4, 0)
	local mark = CreateButton(L["Mark"], 70, function() EventLog:Mark() end)
	mark:Point("RIGHT", frame.playback, "LEFT", -4, 0)

	local editBox = CreateFrame("EditBox", "EnhancedEventLogSearch", frame, "InputBoxTemplate")
	frame.search = editBox
	editBox:SetAutoFocus(false)
	editBox:Height(18)
	editBox:Point("TOPLEFT", 13, -57)
	editBox:Point("RIGHT", mark, "LEFT", -10, 0)
	S:HandleEditBox(editBox)

	local hint = editBox:CreateFontString(nil, "OVERLAY")
	hint:FontTemplate(nil, 12)
	hint:SetTextColor(.5, .5, .5)
	hint:Point("LEFT", 2, 0)
	hint:SetText(SEARCH)

	editBox:SetScript("OnEscapePressed", function(box) box:SetText("") box:ClearFocus() end)
	editBox:SetScript("OnEnterPressed", editBox.ClearFocus)
	editBox:SetScript("OnTextChanged", function(box)
		local text = box:GetText()
		if text == "" then hint:Show() else hint:Hide() end
		EventLog:SetSearch(text)
	end)

	frame.logBar = {discard, frame.playback, mark, editBox}

	-- bar of the filters
	local remove = CreateButton(L["Discard All"], 90, function()
		wipe(EventLog:DB().filters)
		EventLog:UpdateFilterList()
		EventLog:ListChanged()
	end)
	remove:Point("TOPRIGHT", -8, -56)
	local uncheck = CreateButton(L["Uncheck All"], 90, function() EventLog:SetAllFilters(false) end)
	uncheck:Point("RIGHT", remove, "LEFT", -4, 0)
	local check = CreateButton(L["Check All"], 90, function() EventLog:SetAllFilters(true) end)
	check:Point("RIGHT", uncheck, "LEFT", -4, 0)

	frame.filterBar = {remove, uncheck, check}

	-- the list
	frame.list = CreateFrame("Frame", nil, frame)
	frame.list:Point("TOPLEFT", 8, -82)
	frame.list:Point("BOTTOMRIGHT", -26, 20)
	frame.list:SetTemplate("Transparent")
	frame.list:EnableMouseWheel(true)
	frame.list:SetScript("OnMouseWheel", OnMouseWheel)

	frame.scroll = CreateFrame("Slider", nil, frame)
	frame.scroll:SetOrientation("VERTICAL")
	frame.scroll:SetMinMaxValues(0, 0)
	frame.scroll:SetValueStep(1)
	frame.scroll:SetValue(0)
	frame.scroll:Point("TOPLEFT", frame.list, "TOPRIGHT", 4, 0)
	frame.scroll:Point("BOTTOMLEFT", frame.list, "BOTTOMRIGHT", 4, 0)
	S:HandleSliderFrame(frame.scroll)
	frame.scroll:SetScript("OnValueChanged", function(scroll, value)
		local _, maximum = scroll:GetMinMaxValues()
		frame.follow = view == "log" and value >= maximum
		frame.dirty = true
	end)

	local resize = CreateFrame("Button", nil, frame)
	resize:Size(16)
	resize:Point("BOTTOMRIGHT", -1, 1)
	resize:SetNormalTexture([[Interface\ChatFrame\UI-ChatIM-SizeGrabber-Up]])
	resize:SetHighlightTexture([[Interface\ChatFrame\UI-ChatIM-SizeGrabber-Highlight]])
	resize:SetPushedTexture([[Interface\ChatFrame\UI-ChatIM-SizeGrabber-Down]])
	resize:SetScript("OnMouseDown", function() frame:StartSizing("BOTTOMRIGHT") end)
	resize:SetScript("OnMouseUp", function()
		frame:StopMovingOrSizing()
		db.width, db.height = floor(frame:GetWidth() + .5), floor(frame:GetHeight() + .5)
	end)

	tooltip = CreateFrame("GameTooltip", "EnhancedEventLogTooltip", frame, "GameTooltipTemplate")
	if E.private.skins.blizzard.enable and E.private.skins.blizzard.tooltip then
		TT:SecureHookScript(tooltip, "OnShow", "SetStyle")
	end

	-- gets the events and counts the frames, only while it is running
	listener = CreateFrame("Frame")
	listener:Hide()
	listener:SetScript("OnEvent", function(_, event, ...) EventLog:OnEvent(event, ...) end)
	listener:SetScript("OnUpdate", function() frames = frames + 1 end)

	frame:SetScript("OnUpdate", OnUpdate)
	frame:SetScript("OnSizeChanged", function() frame.dirty = true end)
	frame:SetScript("OnShow", function()
		frame.dirty = true
		EventLog:UpdateListener()
	end)
	frame:SetScript("OnHide", function()
		selected = nil
		EventLog:UpdateListener()
	end)

	self:SetView("log")
	self:SetRunning(true)
end

function EventLog:Show()
	if not frame then
		self:Create()
	end

	frame:Show()
end

function EventLog:HandleSlashCmd(msg)
	msg = lower(msg or "")
	local count = tonumber(msg)

	if msg == "" and frame and frame:IsShown() then
		frame:Hide()
	elseif msg == "" then
		self:Show()
	elseif msg == "start" then
		self:Show()
		self:SetRunning(true)
	elseif msg == "stop" then
		if frame then self:SetRunning(false) end
	elseif msg == "mark" then
		self:Show()
		self:Mark()
	elseif count and count > 0 then
		self:Show()
		self:SetRunning(true)
		capture = count
	end
end

function mod:EventLogInitialize()
	if not IsAddOnLoaded("Blizzard_DebugTools") then
		LoadAddOn("Blizzard_DebugTools")
	end

	-- /etrace and /eventtrace call this
	_G.EventTraceFrame_HandleSlashCmd = function(msg)
		EventLog:HandleSlashCmd(msg)
	end
end
