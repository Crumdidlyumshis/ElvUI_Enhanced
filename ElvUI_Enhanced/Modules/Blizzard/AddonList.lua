local E, L, V, P, G = unpack(ElvUI)
local BL = E:GetModule('Enhanced_Blizzard')

local _G = _G
local ipairs, pairs, select, unpack = ipairs, pairs, select, unpack
local floor, max, min = math.floor, math.max, math.min
local find, format, gsub = string.find, string.format, string.gsub
local lower, match = string.lower, string.match
local tconcat, tinsert, tsort, wipe = table.concat, table.insert, table.sort, table.wipe
local collectgarbage = collectgarbage

local CreateFrame = CreateFrame
local DisableAddOn = DisableAddOn
local EnableAddOn = EnableAddOn
local GetAddOnDependencies = GetAddOnDependencies
local GetAddOnInfo = GetAddOnInfo
local GetAddOnMetadata = GetAddOnMetadata
local GetCVar = GetCVar
local GetNumAddOns = GetNumAddOns
local GetScriptCPUUsage = GetScriptCPUUsage
local IsAddOnLoadOnDemand = IsAddOnLoadOnDemand
local IsAddOnLoaded = IsAddOnLoaded
local IsShiftKeyDown = IsShiftKeyDown
local LoadAddOn = LoadAddOn
local PlaySound = PlaySound
local SetCVar = SetCVar

local NUM_ROWS = 17
local ROW_HEIGHT = 24

local list, categories, collapsed, rows = {}, {}, {}, {}
local search = ''

local function AddonList_HasAnyChanged()
	local status = ElvUI_AddonList.startStatus
	if GetCVar('checkAddonVersion') ~= status.versionCheck then return true end

	for i = 1, GetNumAddOns() do
		local _, _, _, enabled, _, reason = GetAddOnInfo(i)

		if not ((enabled == status[i].enabled and not status[i].lod)
		or reason == 'DEP_DISABLED'
		or status[i].reason == 'DEP_DISABLED'
		or (enabled and status[i].lod and not IsAddOnLoaded(i))
		or (not enabled and status[i].lod and not IsAddOnLoaded(i)))
		then
			return true
		end
	end
end

local function AddonList_IsAddOnLoadOnDemand(index)
	if IsAddOnLoadOnDemand(index) and not IsAddOnLoaded(index) then
		return true
	end
end

local function AddonList_IsDepsLoaded(...)
	local depsCount = select('#', ...)
	if depsCount == 0 then return end

	for i = 1, depsCount do
		if not IsAddOnLoaded(select(i, ...)) then
			return
		end
	end

	return true
end

local function AddonList_SetStatus(entry, load, status, reload)
	entry.LoadButton:SetShown(load)
	entry.Status:SetShown(status)
	entry.Reload:SetShown(reload)
end

-- without the color codes and icons, to sort and search
local function AddonList_PlainText(text)
	text = gsub(text, '|c%x%x%x%x%x%x%x%x', '')
	text = gsub(text, '|T.-|t', '')

	return lower((gsub(text, '|r', '')))
end

-- most addons have no category of their own, then the one of the addon they belong to counts
local function AddonList_FindCategory(name, indexes, depth)
	local index = indexes[lower(name)]
	if not index or depth > 5 then return end

	if find(name, '^ElvUI') then
		return L["UI Overhaul"]
	end

	local category = match(GetAddOnMetadata(index, 'X-Category') or '', '^%s*([^,/;]*[^,/;%s])')
	if category then return category end

	for i = 1, select('#', GetAddOnDependencies(index)) do
		category = AddonList_FindCategory(select(i, GetAddOnDependencies(index)), indexes, depth + 1)
		if category then return category end
	end
end

local function AddonList_BuildCategories()
	local indexes, byName = {}, {}
	for i = 1, GetNumAddOns() do
		indexes[lower((GetAddOnInfo(i)))] = i
	end

	for i = 1, GetNumAddOns() do
		local name, title = GetAddOnInfo(i)
		local category = AddonList_FindCategory(name, indexes, 1) or OTHER

		if not byName[category] then
			byName[category] = {name = category, addons = {}}
			tinsert(categories, byName[category])
		end

		tinsert(byName[category].addons, {index = i, sort = AddonList_PlainText(title or name), name = lower(name)})
	end

	tsort(categories, function(a, b)
		if (a.name == OTHER) ~= (b.name == OTHER) then return b.name == OTHER end
		return a.name < b.name
	end)

	for _, category in ipairs(categories) do
		tsort(category.addons, function(a, b)
			if a.sort ~= b.sort then return a.sort < b.sort end
			return a.index < b.index
		end)
	end
end

-- the lines to show: categories and the addons in them
local function AddonList_BuildList()
	wipe(list)

	for _, category in ipairs(categories) do
		local header

		for _, addon in ipairs(category.addons) do
			if search == '' or find(addon.sort, search, 1, true) or find(addon.name, search, 1, true) then
				if not header then
					header = true
					tinsert(list, category)
				end

				if search == '' and collapsed[category.name] then break end
				tinsert(list, addon)
			end
		end
	end
end

local function AddonList_UpdateCategory(entry, category)
	local S = E:GetModule('Skins')

	entry.id = nil
	entry.category = category.name
	entry.Category:SetText(category.name)
	entry.Category:Show()
	entry.Arrow:SetRotation(S.ArrowRotation[search == '' and collapsed[category.name] and 'right' or 'down'])
	entry.Arrow:Show()

	entry.Enabled:Hide()
	entry.Logo:Hide()
	entry.Title:Hide()
	AddonList_SetStatus(entry)
end

local function AddonList_UpdateAddon(entry, addonIndex)
	local startStatus = ElvUI_AddonList.startStatus[addonIndex]
	local name, title, _, enabled, loadable, reason = GetAddOnInfo(addonIndex)

	entry.id = addonIndex
	entry.category = nil
	entry.Category:Hide()
	entry.Arrow:Hide()

	entry.Enabled:SetChecked(enabled)
	entry.Enabled:Show()

	local checked = entry.Enabled:GetCheckedTexture()
	if reason == 'DEP_DISABLED' then
		checked:SetVertexColor(.6, .6, .6)
	else
		checked:SetVertexColor(unpack(E.media.rgbvaluecolor))
	end

	if find(name, '^ElvUI') then
		entry.Logo:Show()
		entry.Title:Point('LEFT', 66, 0)
	else
		entry.Logo:Hide()
		entry.Title:Point('LEFT', 44, 0)
	end

	if loadable or (enabled and (reason == 'DEP_DEMAND_LOADED' or reason == 'DEMAND_LOADED')) then
		entry.Title:SetTextColor(1.0, 0.78, 0.0)
	elseif enabled and reason ~= 'DEP_DISABLED' then
		entry.Title:SetTextColor(1.0, 0.1, 0.1)
	else
		entry.Title:SetTextColor(0.5, 0.5, 0.5)
	end

	entry.Title:SetText(title or name)
	entry.Title:Show()

	if enabled then
		entry.Status:SetTextColor(.7, .7, .7)
	else
		entry.Status:SetTextColor(.4, .4, .4)
	end
	entry.Status:SetText(not loadable and reason and _G['ADDON_'..reason] or '')

	if enabled ~= startStatus.enabled and reason ~= 'DEP_DISABLED' and startStatus.reason ~= 'DEP_DISABLED' then
		if enabled then
			if AddonList_IsAddOnLoadOnDemand(addonIndex) then
				AddonList_SetStatus(entry, AddonList_IsDepsLoaded(GetAddOnDependencies(addonIndex)))
			else
				AddonList_SetStatus(entry, nil, nil, true)
			end
		elseif AddonList_IsAddOnLoadOnDemand(addonIndex) then
			AddonList_SetStatus(entry, nil, true)
		else
			AddonList_SetStatus(entry, nil, nil, true)
		end
	else
		AddonList_SetStatus(entry, nil, true)
	end
end

local function AddonList_Update()
	local addonList = ElvUI_AddonList
	addonList.offset = max(min(addonList.offset, #list - NUM_ROWS), 0)

	for i, entry in ipairs(rows) do
		local data = list[addonList.offset + i]

		if not data then
			entry:Hide()
		else
			if data.addons then
				AddonList_UpdateCategory(entry, data)
			else
				AddonList_UpdateAddon(entry, data.index)
			end

			entry:Show()
		end
	end

	FauxScrollFrame_Update(ElvUI_AddonListScrollFrame, #list, NUM_ROWS, ROW_HEIGHT, nil, nil, nil, nil, nil, nil, true)

	addonList.ForceLoad:SetChecked(GetCVar('checkAddonVersion') == '0')

	if AddonList_HasAnyChanged() then
		ElvUI_AddonListOkayButton:SetText(L["Reload UI"])
		addonList.shouldReload = true
	else
		ElvUI_AddonListOkayButton:SetText(OKAY)
		addonList.shouldReload = false
	end
end

local function AddonList_Rebuild()
	AddonList_BuildList()
	AddonList_Update()
end

-- what was ticked when the window opened, closing it without Okay goes back to that
local function AddonList_Save(addonList)
	addonList.before = {versionCheck = GetCVar('checkAddonVersion')}

	for i = 1, GetNumAddOns() do
		addonList.before[i] = select(4, GetAddOnInfo(i)) or false
	end
end

local function AddonList_Revert(addonList)
	local before = addonList.before

	for i = 1, GetNumAddOns() do
		if (select(4, GetAddOnInfo(i)) or false) ~= before[i] then
			if before[i] then
				EnableAddOn(i)
			else
				DisableAddOn(i)
			end
		end
	end

	if GetCVar('checkAddonVersion') ~= before.versionCheck then
		SetCVar('checkAddonVersion', before.versionCheck)
	end
end

-- the client only measures the CPU while script profiling is on, the memory is always known
local function AddonList_UpdateUsage(addonList, elapsed)
	local usage = addonList.usage
	usage.time = usage.time + elapsed
	if usage.time < 1 then return end

	local value
	if usage.cpu then
		local total = GetScriptCPUUsage()
		value = max(total - usage.cpu, 0) / (usage.time * 10) -- ms of the last seconds in percent
		usage.cpu = total
	else
		value = collectgarbage('count') / 1024
	end

	usage.time = 0
	usage.count = usage.count + 1
	usage.sum = usage.sum + value
	usage.peak = max(usage.peak, value)

	local text = usage.cpu and '%.0f%%' or '%.1f MB'
	usage.current:SetFormattedText(usage.cpu and L["Current CPU: %s"] or L["Current Memory: %s"], format(text, value))
	usage.average:SetFormattedText(usage.cpu and L["Average CPU: %s"] or L["Average Memory: %s"], format(text, usage.sum / usage.count))
	usage.highest:SetFormattedText(usage.cpu and L["Peak CPU: %s"] or L["Peak Memory: %s"], format(text, usage.peak))
end

local function AddonList_StartUsage(addonList)
	local usage = addonList.usage
	usage.cpu = GetCVar('scriptProfile') == '1' and GetScriptCPUUsage() or nil
	usage.count, usage.sum, usage.peak, usage.time = 0, 0, 0, 0

	AddonList_UpdateUsage(addonList, 1)

	if usage.cpu then -- nothing measured yet
		usage.count = 0
	end
end

-- an addon does not load without the ones it needs
local function AddonList_EnableDeps(...)
	for i = 1, select('#', ...) do
		local name = select(i, ...)
		local _, _, _, enabled, _, reason = GetAddOnInfo(name)
		if not enabled and reason ~= 'MISSING' then
			EnableAddOn(name)
			AddonList_EnableDeps(GetAddOnDependencies(name))
		end
	end
end

local function AddonList_Enable(index, enabled)
	if enabled then
		EnableAddOn(index)
		AddonList_EnableDeps(GetAddOnDependencies(index))
	else
		DisableAddOn(index)
	end

	AddonList_Update()
end

local function AddonList_LoadAddOn(index)
	if not AddonList_IsAddOnLoadOnDemand(index) then return end

	LoadAddOn(index)

	if IsAddOnLoaded(index) then
		ElvUI_AddonList.startStatus[index].enabled = 1
		ElvUI_AddonList.startStatus[index].lod = nil
	end

	AddonList_Update()
end

local function AddonTooltip_BuildDeps(...)
	local depsCount = select('#', ...)
	if depsCount == 0 then return end

	local deps

	if depsCount == 1 then
		deps = ...
	elseif depsCount > 1 then
		deps = tconcat({...}, ', ')
	end

	return L["Dependencies: "] .. deps
end

local function AddonTooltip_Update(self)
	if not self.id then
		GameTooltip:Hide()
		return
	end

	local name, title, notes, _, _, security = GetAddOnInfo(self.id)
	if not name then return end

	GameTooltip:SetOwner(self)

	if security == 'BANNED' then
		GameTooltip:SetText(L["This addon has been disabled. You should install an updated version."])
	else
		if title then
			GameTooltip:AddLine(title)
		else
			GameTooltip:AddLine(name)
		end

		if notes then
			GameTooltip:AddLine(notes, 1.0, 1.0, 1.0)
		end

		local dependsStr = AddonTooltip_BuildDeps(GetAddOnDependencies(self.id))
		if dependsStr then
			GameTooltip:AddLine(dependsStr)
		end
	end

	GameTooltip:Show()
end

-- sets of addons, used by all characters
local function AddonList_SaveProfile(name)
	local profile = {}
	for i = 1, GetNumAddOns() do
		local addon, _, _, enabled = GetAddOnInfo(i)
		profile[addon] = enabled and true or false
	end

	E.global.enhanced.addonProfiles[name] = profile
end

local function AddonList_LoadProfile(name)
	local profile = E.global.enhanced.addonProfiles[name]
	if not profile then return end

	for i = 1, GetNumAddOns() do
		local enabled = profile[GetAddOnInfo(i)]
		if enabled then
			EnableAddOn(i)
		elseif enabled == false then -- addons which were installed later stay as they are
			DisableAddOn(i)
		end
	end

	AddonList_Update()
end

local function SaveNewProfile(popup)
	local name = strtrim(popup.editBox:GetText())
	if name ~= '' then
		AddonList_SaveProfile(name)
	end
end

local function AddonList_NewProfile()
	E.PopupDialogs.ENHANCED_ADDON_PROFILE = E.PopupDialogs.ENHANCED_ADDON_PROFILE or {
		text = L["Name of the new addon profile:"],
		button1 = ACCEPT,
		button2 = CANCEL,
		hasEditBox = 1,
		OnShow = function(self)
			self.editBox:SetText('')
			self.editBox:SetFocus()
		end,
		OnAccept = SaveNewProfile,
		EditBoxOnEnterPressed = function(self)
			SaveNewProfile(self:GetParent())
			self:GetParent():Hide()
		end,
		EditBoxOnEscapePressed = function(self)
			self:GetParent():Hide()
		end,
		timeout = 0,
		whileDead = 1,
		hideOnEscape = 1
	}

	E:StaticPopup_Show('ENHANCED_ADDON_PROFILE')
end

local function AddonList_ProfileMenu()
	local names = {}
	for name in pairs(E.global.enhanced.addonProfiles) do
		names[#names + 1] = name
	end
	tsort(names)

	local menu = {{text = L["Addon Profiles"], isTitle = true, notCheckable = true}}
	for _, name in ipairs(names) do
		menu[#menu + 1] = {text = name, hasArrow = true, notCheckable = true, menuList = {
			{text = L["Load"], notCheckable = true, func = function() CloseDropDownMenus() AddonList_LoadProfile(name) end},
			{text = L["Overwrite"], notCheckable = true, func = function() CloseDropDownMenus() AddonList_SaveProfile(name) end},
			{text = DELETE, notCheckable = true, func = function() CloseDropDownMenus() E.global.enhanced.addonProfiles[name] = nil end}
		}}
	end
	menu[#menu + 1] = {text = L["Save as New Profile"], notCheckable = true, func = AddonList_NewProfile}

	EasyMenu(menu, E.EasyMenu, 'cursor', nil, nil, 'MENU')
end

local function CreateAddonList(startStatus)
	local S = E:GetModule('Skins')

	local addonList = CreateFrame('Frame', 'ElvUI_AddonList', UIParent)
	addonList:SetFrameStrata('HIGH')
	addonList:Size(600, 568)
	addonList:Point('CENTER', 0, 0)
	addonList:SetTemplate('Transparent')
	addonList:SetClampedToScreen(true)
	addonList:SetMovable(true)
	addonList:EnableMouse(true)
	addonList:RegisterForDrag('LeftButton')
	addonList:Hide()
	tinsert(UISpecialFrames, addonList:GetName())

	addonList.offset = 0
	addonList.startStatus = startStatus

	addonList:SetScript('OnDragStart', function(self)
		if IsShiftKeyDown() then
			self:StartMoving()
		end
	end)
	addonList:SetScript('OnDragStop', function(self)
		self:StopMovingOrSizing()
	end)

	local function CreateText(size, ...)
		local text = addonList:CreateFontString(nil, 'OVERLAY')
		text:FontTemplate(nil, size)
		text:Point(...)

		return text
	end

	local addonTitle = CreateText(14, 'TOP', 0, -7)
	addonTitle:SetTextColor(1, .82, 0)
	addonTitle:SetText(L["AddOn List"])

	local close = CreateFrame('Button', nil, addonList, 'UIPanelCloseButton')
	close:SetScript('OnClick', function() addonList:Hide() end)
	S:HandleCloseButton(close, addonList)

	-- retail has a list of the characters here, in game 3.3.5a only changes the addons of this one
	local character = CreateText(13, 'LEFT', addonList, 'TOPLEFT', 24, -42)
	character:SetText(E.myname)

	local forceLoad = CreateFrame('CheckButton', '$parentForceLoad', addonList, 'UICheckButtonTemplate')
	forceLoad:Size(26)
	forceLoad:Point('LEFT', addonList, 'TOPLEFT', 192, -42)
	S:HandleCheckBox(forceLoad)
	forceLoad:SetScript('OnClick', function(self)
		SetCVar('checkAddonVersion', self:GetChecked() and '0' or '1')
		PlaySound('igMainMenuOptionCheckBoxOn')
		AddonList_Update()
	end)
	addonList.ForceLoad = forceLoad

	local forceText = CreateText(12, 'LEFT', forceLoad, 'RIGHT', 4, 0)
	forceText:SetTextColor(1, .82, 0)
	forceText:SetText(L["Load out of date AddOns"])

	local searchBox = CreateFrame('EditBox', '$parentSearchBox', addonList, 'InputBoxTemplate')
	searchBox:SetAutoFocus(false)
	searchBox:Size(160, 20)
	searchBox:Point('TOPRIGHT', -16, -32)
	S:HandleEditBox(searchBox, nil, true)
	searchBox:SetScript('OnEnterPressed', searchBox.ClearFocus)
	searchBox:SetScript('OnEscapePressed', function(self)
		self:SetText('')
		self:ClearFocus()
	end)
	searchBox:HookScript('OnTextChanged', function(self)
		local text = lower(self:GetText())
		if text == search then return end

		search = text
		addonList.offset = 0
		ElvUI_AddonListScrollFrameScrollBar:SetValue(0)
		AddonList_Rebuild()
	end)

	local usageTitle = CreateText(13, 'TOPLEFT', 24, -66)
	usageTitle:SetTextColor(1, .82, 0)
	usageTitle:SetText(L["AddOn Usage"])

	addonList.usage = {
		current = CreateText(12, 'TOPLEFT', 24, -84),
		average = CreateText(12, 'TOP', 0, -84),
		highest = CreateText(12, 'TOPRIGHT', -24, -84)
	}

	local line = addonList:CreateTexture(nil, 'ARTWORK')
	line:SetTexture(1, 1, 1, .25)
	line:Height(E.mult)
	line:Point('TOPLEFT', 24, -104)
	line:Point('TOPRIGHT', -24, -104)

	local cancelButton = CreateFrame('Button', '$parentCancelButton', addonList, 'UIPanelButtonTemplate')
	cancelButton:Size(80, 22)
	cancelButton:Point('BOTTOMRIGHT', -4, 4)
	cancelButton:SetText(CANCEL)
	S:HandleButton(cancelButton)
	cancelButton:SetScript('OnClick', function()
		ElvUI_AddonList:Hide()
	end)

	local okayButton = CreateFrame('Button', '$parentOkayButton', addonList, 'UIPanelButtonTemplate')
	okayButton:Size(80, 22)
	okayButton:Point('RIGHT', cancelButton, 'LEFT', -1, 0)
	okayButton:SetText(OKAY)
	S:HandleButton(okayButton)
	okayButton:SetScript('OnClick', function()
		addonList.before = nil -- keep the changes

		if ElvUI_AddonList.shouldReload then
			ReloadUI()
		else
			ElvUI_AddonList:Hide()
		end
	end)

	local enableAllButton = CreateFrame('Button', '$parentEnableAllButton', addonList, 'UIPanelButtonTemplate')
	enableAllButton:Size(120, 22)
	enableAllButton:Point('BOTTOMLEFT', 4, 4)
	enableAllButton:SetText(L["Enable All"])
	S:HandleButton(enableAllButton)
	enableAllButton:SetScript('OnClick', function()
		EnableAllAddOns()
		AddonList_Update()
	end)

	local disableAllButton = CreateFrame('Button', '$parentDisableAllButton', addonList, 'UIPanelButtonTemplate')
	disableAllButton:Size(120, 22)
	disableAllButton:Point('LEFT', enableAllButton, 'RIGHT', 1, 0)
	disableAllButton:SetText(L["Disable All"])
	S:HandleButton(disableAllButton)
	disableAllButton:SetScript('OnClick', function()
		DisableAllAddOns()
		AddonList_Update()
	end)

	local profilesButton = CreateFrame('Button', '$parentProfilesButton', addonList, 'UIPanelButtonTemplate')
	profilesButton:Size(120, 22)
	profilesButton:Point('LEFT', disableAllButton, 'RIGHT', 1, 0)
	profilesButton:SetText(L["Addon Profiles"])
	S:HandleButton(profilesButton)
	profilesButton:SetScript('OnClick', AddonList_ProfileMenu)

	addonList:SetScript('OnShow', function(self)
		if not self.before then -- it also shows again together with the whole interface
			AddonList_Save(self)
		end

		AddonList_StartUsage(self)
		AddonList_Rebuild()
		PlaySound('igMainMenuOption')
	end)
	addonList:SetScript('OnHide', function(self)
		if self:IsShown() then return end -- only the whole interface got hidden

		if self.before then
			AddonList_Revert(self)
			self.before = nil
		end

		PlaySound('igMainMenuOptionCheckBoxOn')
	end)
	addonList:SetScript('OnUpdate', AddonList_UpdateUsage)

	local scrollFrame = CreateFrame('ScrollFrame', '$parentScrollFrame', addonList, 'FauxScrollFrameTemplate')
	scrollFrame:Point('TOPLEFT', 20, -112)
	scrollFrame:Point('BOTTOMRIGHT', -32, 34)
	scrollFrame.scrollBar = _G[scrollFrame:GetName()..'ScrollBar']
	S:HandleScrollBar(scrollFrame.scrollBar)

	scrollFrame.scrollBar:Point('TOPLEFT', scrollFrame, 'TOPRIGHT', 3, -19)
	scrollFrame.scrollBar:Point('BOTTOMLEFT', scrollFrame, 'BOTTOMRIGHT', 3, 19)

	scrollFrame:SetScript('OnVerticalScroll', function(self, offset)
		self.scrollBar:SetValue(offset)
		addonList.offset = floor((offset / ROW_HEIGHT) + 0.5)
		AddonList_Update()

		for _, entry in ipairs(rows) do
			if GameTooltip:IsOwned(entry) then
				AddonTooltip_Update(entry)
			end
		end
	end)

	local function Enable_OnClick(self)
		AddonList_Enable(self:GetParent().id, self:GetChecked())
		PlaySound('igMainMenuOptionCheckBoxOn')
	end

	local function Load_OnClick(self)
		AddonList_LoadAddOn(self:GetParent().id)
	end

	local function Entry_OnClick(self)
		if not self.category or search ~= '' then return end

		collapsed[self.category] = not collapsed[self.category] or nil
		PlaySound('igMainMenuOptionCheckBoxOn')
		AddonList_Rebuild()
	end

	for i = 1, NUM_ROWS do
		local entry = CreateFrame('Button', 'ElvUI_AddonListEntry'..i, scrollFrame)
		entry:Height(ROW_HEIGHT)
		entry:Point('TOPLEFT', 0, -(i - 1) * ROW_HEIGHT)
		entry:Point('TOPRIGHT', -4, -(i - 1) * ROW_HEIGHT)

		entry.Arrow = entry:CreateTexture(nil, 'ARTWORK')
		entry.Arrow:SetTexture(E.Media.Textures.ArrowUp)
		entry.Arrow:SetVertexColor(1, .82, 0)
		entry.Arrow:Size(12)
		entry.Arrow:Point('LEFT', 2, 0)

		entry.Category = entry:CreateFontString(nil, 'OVERLAY')
		entry.Category:FontTemplate(nil, 13)
		entry.Category:SetTextColor(1, .82, 0)
		entry.Category:Point('LEFT', 20, 0)

		entry.Enabled = CreateFrame('CheckButton', '$parentEnabled', entry)
		entry.Enabled:Size(24)
		entry.Enabled:Point('LEFT', 16, 0)
		S:HandleCheckBox(entry.Enabled)

		entry.Logo = entry:CreateTexture(nil, 'ARTWORK')
		entry.Logo:SetTexture([[Interface\AddOns\ElvUI\Game\Shared\Media\Textures\LogoAddon]])
		entry.Logo:Size(16)
		entry.Logo:Point('LEFT', 44, 0)

		entry.Status = entry:CreateFontString(nil, 'OVERLAY')
		entry.Status:FontTemplate(nil, 11)
		entry.Status:SetJustifyH('RIGHT')
		entry.Status:Point('RIGHT', -4, 0)

		entry.Reload = entry:CreateFontString(nil, 'OVERLAY')
		entry.Reload:FontTemplate(nil, 11)
		entry.Reload:SetTextColor(1, .3, .3)
		entry.Reload:SetJustifyH('RIGHT')
		entry.Reload:Point('RIGHT', -4, 0)
		entry.Reload:SetText(L["Requires Reload"])

		entry.LoadButton = CreateFrame('Button', '$parentLoad', entry, 'UIPanelButtonTemplate')
		entry.LoadButton:Size(100, 20)
		entry.LoadButton:Point('RIGHT', -4, 0)
		entry.LoadButton:SetText(L["Load AddOn"])
		S:HandleButton(entry.LoadButton)

		entry.Title = entry:CreateFontString(nil, 'OVERLAY')
		entry.Title:FontTemplate(nil, 13)
		entry.Title:SetJustifyH('LEFT')
		entry.Title:Height(ROW_HEIGHT) -- only one line
		entry.Title:Point('LEFT', 44, 0)
		entry.Title:Point('RIGHT', -190, 0)

		entry:SetScript('OnClick', Entry_OnClick)
		entry:SetScript('OnEnter', AddonTooltip_Update)
		entry:SetScript('OnLeave', GameTooltip_Hide)
		entry.Enabled:SetScript('OnClick', Enable_OnClick)
		entry.LoadButton:SetScript('OnClick', Load_OnClick)

		rows[i] = entry
	end

	AddonList_BuildCategories()
end

function BL:AddonList()
	if IsAddOnLoaded('ACP') then return end

	-- how the addons were at login, to know when a reload is needed
	local startStatus = {versionCheck = GetCVar('checkAddonVersion')}

	for i = 1, GetNumAddOns() do
		local _, _, _, enabled, _, reason = GetAddOnInfo(i)
		startStatus[i] = {
			enabled = enabled,
			reason = reason,
			lod = IsAddOnLoadOnDemand(i)
		}
	end

	local S = E:GetModule('Skins')
	local buttonAddons = CreateFrame('Button', 'ElvUI_AddonListButton', GameMenuFrame, 'GameMenuButtonTemplate')
	buttonAddons:SetText(_G.ADDONS)

	S:HandleButton(buttonAddons)

	buttonAddons:SetScript('OnClick', function()
		HideUIPanel(GameMenuFrame)

		if not ElvUI_AddonList then -- built when it is opened for the first time
			CreateAddonList(startStatus)
		end

		ElvUI_AddonList:Show()
	end)

	local point, relativeTo, relativePoint, x, y = _G.GameMenuButtonMacros:GetPoint(1)
	if (relativeTo and relativeTo ~= buttonAddons) then
		buttonAddons:SetPoint(point, relativeTo, relativePoint, x, y)
	end

	local btnFilter = {
		['GameMenuButtonLogout'] = true,
		['GameMenuButtonContinue'] = true
	}

	-- Cache frequently used values
	local SPACING = -1
	local TOP_PADDING = -25
	local HEIGHT_PADDING = 45
	local DEFAULT_BTN_HEIGHT = 22

	-- Pre-allocate table to avoid repeated allocations
	local buttons = {}

	hooksecurefunc(GameMenuFrame, 'Show', function(self)
		-- Clear previous buttons (reuse table)
		for i = #buttons, 1, -1 do
			buttons[i] = nil
		end

		local buttonCount = 0
		for _, button in ipairs({self:GetChildren()}) do
			if button:IsShown() and button:GetObjectType() == 'Button' then
				buttonCount = buttonCount + 1
				buttons[buttonCount] = button
			end
		end

		-- Exit early if no buttons
		if buttonCount == 0 then return end

		-- Sort by Y position (top to bottom) - cache GetCenter calls
		table.sort(buttons, function(a, b)
			local _, ay = a:GetCenter()
			local _, by = b:GetCenter()
			return (ay or 0) > (by or 0)
		end)

		-- Get button height once from first button
		local btnHeight = buttons[1]:GetHeight() or DEFAULT_BTN_HEIGHT
		local firstTop, lastBottom

		-- Re-anchor buttons and track positions in single loop
		for i, btn in ipairs(buttons) do
			if i > buttonCount then break end

			local btnName = btn:GetName()
			btn:ClearAllPoints()

			if i == 1 then
				btn:SetPoint('TOP', self, 'TOP', 0, TOP_PADDING)
				firstTop = btn:GetTop()
			else
				local spacing = btnFilter[btnName] and -btnHeight or SPACING
				btn:SetPoint('TOP', buttons[i-1], 'BOTTOM', 0, spacing)
			end

			-- Update lastBottom for final button
			if i == buttonCount then
				lastBottom = btn:GetBottom()
			end
		end

		-- Adjust frame height if we have valid positions
		if firstTop and lastBottom then
			self:SetHeight((firstTop - lastBottom) + HEIGHT_PADDING)
		end
	end)
end