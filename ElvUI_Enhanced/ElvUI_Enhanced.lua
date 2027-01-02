local E, L, V, P, G = unpack(ElvUI)
local EE = E:NewModule('ElvUI_Enhanced')
local EP = E.Libs.EP

local addonName = ...

local format, strmatch = string.format, string.match

local function gsPopupShow()
	local url = 'https://www.wowinterface.com/downloads/getfile.php?id=12245&aid=47105'

	E.PopupDialogs['GS_VERSION_INVALID'] = {
		text = L["GearScore '3.1.20b - Release' is not for WotLK. Download 3.1.7. Disable this version?"],
		button1 = DISABLE,
		hideOnEscape = 1,
		showAlert = 1,
		OnShow = function(self)
			self.editBox:SetAutoFocus(false)
			self.editBox.width = self.editBox:GetWidth()
			self.editBox:SetWidth(220)
			self.editBox:SetText(url)
			self.editBox:HighlightText()
			ChatEdit_FocusActiveWindow()
		end,
		OnAccept = function()
			DisableAddOn('GearScore')
			DisableAddOn('BonusScanner')
			ReloadUI()
		end,
		OnHide = function(self)
			self.editBox:SetWidth(self.editBox.width or 50)
			self.editBox.width = nil
		end,
		EditBoxOnEnterPressed = function(self)
			ChatEdit_FocusActiveWindow()
			self:GetParent():Hide()
		end,
		EditBoxOnEscapePressed = function(self)
			ChatEdit_FocusActiveWindow()
			self:GetParent():Hide()
		end,
		EditBoxOnTextChanged = function(self)
			if self:GetText() ~= url then
				self:SetText(url)
			end
			self:HighlightText()
			self:ClearFocus()
			ChatEdit_FocusActiveWindow()
		end,
		OnEditFocusGained = function(self)
			self:HighlightText()
		end
	}

	E:StaticPopup_Show('GS_VERSION_INVALID')
end

function EE:ColorizeSettingName(name)
	return format('|cffff8000%s|r', name)
end

function EE:DBConversions()
	if E.db.enhanced.general.trainAllButton ~= nil then
		E.db.enhanced.general.trainAllSkills = E.db.enhanced.general.trainAllButton
		E.db.enhanced.general.trainAllButton = nil
	end

	if E.private.skins.animations ~= nil then
		E.private.enhanced.animatedAchievementBars = E.private.skins.animations
		E.private.skins.animations = nil
	end

	if E.private.enhanced.blizzard and E.private.enhanced.blizzard.deathRecap ~= nil then
		E.private.enhanced.deathRecap = E.private.enhanced.blizzard.deathRecap
		self.needsReload = E.private.enhanced.deathRecap
		E.private.enhanced.blizzard.deathRecap = nil
	end

	if E.private.enhanced.character.model and E.private.enhanced.character.model.enable ~= nil then
		E.private.enhanced.character.modelFrames = E.private.enhanced.character.model.enable
		self.needsReload = self.needsReload or E.private.enhanced.character.modelFrames
		E.private.enhanced.character.model.enable = nil
	end

	if E.db.unitframe.units.player.portrait.detachFromFrame ~= nil then
		E.db.enhanced.unitframe.detachPortrait.player.enable = E.db.unitframe.units.player.portrait.detachFromFrame
		E.db.enhanced.unitframe.detachPortrait.player.width = E.db.unitframe.units.player.portrait.detachedWidth
		E.db.enhanced.unitframe.detachPortrait.player.height = E.db.unitframe.units.player.portrait.detachedHeight
		E.db.enhanced.unitframe.detachPortrait.target.enable = E.db.unitframe.units.target.portrait.detachFromFrame
		E.db.enhanced.unitframe.detachPortrait.target.width = E.db.unitframe.units.target.portrait.detachedWidth
		E.db.enhanced.unitframe.detachPortrait.target.height = E.db.unitframe.units.target.portrait.detachedHeight

		E.db.unitframe.units.player.portrait.detachFromFrame = nil
		E.db.unitframe.units.player.portrait.detachedWidth = nil
		E.db.unitframe.units.player.portrait.detachedHeight = nil
		E.db.unitframe.units.target.portrait.detachFromFrame = nil
		E.db.unitframe.units.target.portrait.detachedWidth = nil
		E.db.unitframe.units.target.portrait.detachedHeight = nil
	end

	if E.db.enhanced.nameplates.cacheUnitClass ~= nil then
		E.db.enhanced.nameplates.classCache = E.db.enhanced.nameplates.cacheUnitClass
		E.db.enhanced.nameplates.cacheUnitClass = nil
	end
	if EnhancedDB and EnhancedDB.UnitClass and next(EnhancedDB.UnitClass) then
		local classMap = {}
		for i, class in ipairs(CLASS_SORT_ORDER) do
			classMap[class] = i
		end
		for name, class in pairs(EnhancedDB.UnitClass) do
			if type(class) == 'string' then
				EnhancedDB.UnitClass[name] = classMap[class]
			end
		end

		EnhancedDB.UnitClass[UNKNOWN] = nil
	end

	if E.db.general.minimap.buttons then
		E.private.enhanced.minimapButtonGrabber = true

		E.db.enhanced.minimap.buttonGrabber.buttonSize = E.db.general.minimap.buttons.buttonsize
		E.db.enhanced.minimap.buttonGrabber.buttonSpacing = E.db.general.minimap.buttons.buttonspacing
		E.db.enhanced.minimap.buttonGrabber.backdrop = E.db.general.minimap.buttons.backdrop
		E.db.enhanced.minimap.buttonGrabber.backdropSpacing = E.db.general.minimap.buttons.backdropSpacing
		E.db.enhanced.minimap.buttonGrabber.buttonsPerRow = E.db.general.minimap.buttons.buttonsPerRow
		E.db.enhanced.minimap.buttonGrabber.alpha = E.db.general.minimap.buttons.alpha
		E.db.enhanced.minimap.buttonGrabber.mouseover = E.db.general.minimap.buttons.mouseover
		E.db.enhanced.minimap.buttonGrabber.growFrom = E.db.general.minimap.buttons.point

		if E.db.general.minimap.buttons.insideMinimap then
			E.db.enhanced.minimap.buttonGrabber.insideMinimap.enable = E.db.general.minimap.buttons.insideMinimap.enable
			E.db.enhanced.minimap.buttonGrabber.insideMinimap.position = E.db.general.minimap.buttons.insideMinimap.position
			E.db.enhanced.minimap.buttonGrabber.insideMinimap.xOffset = E.db.general.minimap.buttons.insideMinimap.xOffset
			E.db.enhanced.minimap.buttonGrabber.insideMinimap.yOffset = E.db.general.minimap.buttons.insideMinimap.yOffset
		end

		E.db.general.minimap.buttons = nil
	end

	if E.db.fogofwar then
		E.db.enhanced.map.fogClear.enable = E.db.fogofwar.enable
		self.needsReload = self.needsReload or E.db.fogofwar.enable

		if E.db.fogofwar.color then
			E.db.enhanced.map.fogClear.color.r = E.db.fogofwar.color.r
			E.db.enhanced.map.fogClear.color.g = E.db.fogofwar.color.g
			E.db.enhanced.map.fogClear.color.b = E.db.fogofwar.color.b
			E.db.enhanced.map.fogClear.color.a = E.db.fogofwar.color.a
		end

		E.db.fogofwar = nil
	end

	self:MovedToElvUI()
end

-- ElvUI does these by itself now, keep what was set here
function EE:MovedToElvUI()
	local general = E.db.enhanced.general

	if general.autoRepChange then
		E.db.general.autoTrackReputation = true
	end

	if general.hideZoneText then
		E.db.general.hideZoneText = true
		E:GetModule('Misc'):ZoneTextToggle()
	end

	general.autoRepChange, general.hideZoneText = nil, nil

	if E.private.general.selectQuestReward ~= nil then
		E.private.enhanced.selectQuestReward = E.private.general.selectQuestReward
		E.private.general.selectQuestReward = nil
	end

	local errorFrame = E.db.enhanced.blizzard.errorFrame
	if errorFrame.font or errorFrame.fontSize or errorFrame.fontOutline then
		if errorFrame.enable then
			local errortext = E.db.general.fonts.errortext
			errortext.enable = true
			errortext.font = errorFrame.font or 'PT Sans Narrow'
			errortext.size = errorFrame.fontSize or 12
			errortext.outline = errorFrame.fontOutline or 'NONE'

			E:UpdateBlizzardFonts()
		end

		errorFrame.font, errorFrame.fontSize, errorFrame.fontOutline = nil, nil, nil
	end

	local nameplates = E.db.enhanced.nameplates
	if nameplates.titleCache then
		local units = E.db.nameplates.units
		self:MoveTitle(units.FRIENDLY_PLAYER.title, nameplates.guild, 'guild')
		self:MoveTitle(units.FRIENDLY_NPC.title, nameplates.npc, 'npctitle')
		self:MoveTitle(units.ENEMY_NPC.title, nameplates.npc, 'npctitle')

		nameplates.rememberTitles = true
		E:GetModule('NamePlates'):ConfigureAll()
	end

	nameplates.titleCache, nameplates.guild, nameplates.npc = nil, nil, nil

	-- lists of the old titles, new ones are saved by name
	EnhancedDB.UnitTitle, EnhancedDB.GuildList, EnhancedDB.NPCList = nil, nil, nil
end

function EE:MoveTitle(title, old, tag)
	if title.enable then return end -- already uses the one of ElvUI

	title.enable = true
	title.font = old and old.font or 'PT Sans Narrow'
	title.fontSize = old and old.fontSize or 11
	title.fontOutline = old and old.fontOutline or 'OUTLINE'
	title.format = format('%s[%s%s]', old and old.reactionColor and '[reactioncolor]' or '', tag, old and old.separator == '<' and ':brackets' or '')
end

-- addons which are part of Enhanced now, and the setting that turns them on here
local mergedAddons = {
	{'ElvUI_MinimapButtons'},
	{'ElvUI_FogofWar'},
	{'ElvUI_ProfileConverter'},
	{'ElvUI_EnhancedFriendsList', 'friendsList'},
	{'ElvUI_SwingBar', 'swingBar'},
	{'ElvUI_VisualProcs', 'visualProcs'},
	{'BNetToast', 'friendToasts'},
	{'MinimapBlips', 'trackingIcons'},
	{'NewLevelFrame', 'levelUp'}
}

-- the old addon is still enabled, it does the work until the next reload
local standalone = {}
for _, data in ipairs(mergedAddons) do
	local _, _, _, enabled, _, reason = GetAddOnInfo(data[1])
	standalone[data[1]] = enabled and reason ~= 'MISSING'
end

function EE:IsStandalone(name)
	return standalone[name]
end

-- files of features that need a reload to be turned on stop loading when this is true
local function IsOff(settings, ...)
	if not settings then return end -- not known yet, better load it

	local value = settings.enhanced -- only has what was changed at this point, the defaults are all off
	for i = 1, select('#', ...) do
		value = type(value) == 'table' and value[select(i, ...)]
	end

	return not value
end

function EE:IsOff(...)
	return IsOff(E.private, ...)
end

function EE:IsOffInProfile(...)
	local enhanced = E.private and E.private.enhanced
	local switches = type(enhanced) == 'table' and enhanced.switches
	local path = table.concat({...}, '.')
	if switches and switches[path] ~= nil then
		return not switches[path]
	end

	return IsOff(E.db, ...)
end

function EE:IsOffInGlobal(...)
	return IsOff(E.global, ...)
end

-- these were saved for each character, keep them on when any of the characters used them
local function MoveToGlobal(...)
	local profiles = ElvPrivateDB and ElvPrivateDB.profiles
	if not profiles then return end

	for _, profile in pairs(profiles) do
		local enhanced = profile.enhanced
		for i = 1, enhanced and select('#', ...) or 0 do
			local key = select(i, ...)
			if enhanced[key] then
				ElvDB = ElvDB or {}

				-- the saved one and the one used until the database is ready
				for _, settings in ipairs({ElvDB, E}) do
					settings.global = settings.global or {}
					settings.global.enhanced = settings.global.enhanced or {}
					settings.global.enhanced[key] = true
				end
			end

			enhanced[key] = nil
		end
	end
end

MoveToGlobal('eventLog', 'frameStack', 'luaErrors')

-- the files below should already load by the settings of the account
if not IsOff(E.global, 'accountWide') and E.private then
	E.private.enhanced = E.global.enhanced.private or {}
end

-- features of the profile which are turned on for each character, or for the account with the setting below
EE.ProfileSwitches = {
	'blizzard.dressUpFrame.enable', 'blizzard.errorFrame.enable', 'blizzard.takeAllMail',
	'character.animations', 'character.characterBackground', 'character.companionBackground', 'character.inspectBackground', 'character.petBackground',
	'chat.dpsLinks',
	'equipment.enable',
	'general.alreadyKnown', 'general.altBuyMaxStack', 'general.declineduel', 'general.pvpAutoRelease', 'general.showQuestLevel', 'general.trainAllSkills', 'general.undressButton',
	'map.fogClear.enable',
	'minimap.hideincombat', 'minimap.location',
	'nameplates.chatBubbles', 'nameplates.classCache', 'nameplates.rememberTitles',
	'timerTracker.enable',
	'tooltip.progressInfo.enable', 'tooltip.tooltipIcon.enable',
	'unitframe.detachPortrait.player.enable', 'unitframe.detachPortrait.target.enable', 'unitframe.portraitHDModelFix.enable', 'unitframe.units.target.classicon.enable',
	'watchframe.color', 'watchframe.enable', 'watchframe.level', 'watchframe.retail'
}

local function GetSwitch(path)
	local parent, name = E.db.enhanced, path
	for key, rest in function() return strmatch(name, '^([^.]+)%.(.+)$') end do
		parent, name = parent[key], rest
	end

	return parent, name
end

function EE:SaveSwitches(onlyMissing)
	local switches = E.private.enhanced.switches
	for _, path in ipairs(self.ProfileSwitches) do
		if not onlyMissing or switches[path] == nil then
			local parent, name = GetSwitch(path)
			switches[path] = parent[name] and true or false
		end
	end
end

function EE:LoadSwitches()
	self:SaveSwitches(true) -- starts with the ones of the profile

	for path, value in pairs(E.private.enhanced.switches) do
		local parent, name = GetSwitch(path)
		parent[name] = value
	end
end

-- uses the settings of the account in place of the ones of the character, which are kept
local character
function EE:UpdateAccountWide()
	local shared = E.global.enhanced.private

	if E.global.enhanced.accountWide then
		if E.private.enhanced ~= shared then
			self:SaveSwitches(true)
			character = {profile = E.private, enhanced = E.private.enhanced}
			E.private.enhanced = shared
		end
	else
		self:RestoreCharacter()
	end
end

-- also called before the game saves, only the own settings belong to the character
function EE:RestoreCharacter()
	if character and character.profile.enhanced == E.global.enhanced.private then
		character.profile.enhanced = character.enhanced
	end

	character = nil
end

function EE:SetAccountWide(value)
	if value and not E.global.enhanced.accountWide then -- start with the ones of this character
		E:CopyTable(wipe(E.global.enhanced.private), E.private.enhanced)
	end

	E.global.enhanced.accountWide = value
	self:UpdateAccountWide()
	self:LoadSwitches()
end

-- the game finds new files only after a restart, not after a reload
function EE:NeedsRestart()
	return not (E:GetModule('Enhanced_ProfileConverter', true) and self.LevelUpFound)
end

-- turns the old ones off, not before login because their saved data has to be loaded once
function EE:CheckMergedAddons()
	if self:NeedsRestart() then
		E:Print(L["ElvUI Enhanced was updated. Please close the game completely and start it again."])
		return
	end

	local found = {}
	for _, data in ipairs(mergedAddons) do
		local name, setting = data[1], data[2]

		if self:IsStandalone(name) then
			found[#found + 1] = name
			DisableAddOn(name)

			if setting then
				E.private.enhanced[setting] = true
			end
		end
	end

	if #found == 0 then return end

	E.PopupDialogs.ENHANCED_MERGED_ADDON = {
		text = format(L["These addons are part of |cffFFD100ElvUI_Enhanced|r now, the old ones were turned off:\n\n|cffFFD100%s|r\n\nReload to finish. Your settings are kept."], table.concat(found, '\n')),
		button1 = ACCEPT,
		button2 = CANCEL,
		OnAccept = ReloadUI,
		whileDead = 1,
		hideOnEscape = false
	}

	E:StaticPopup_Show('ENHANCED_MERGED_ADDON')
end

function EE:Initialize()
	EnhancedDB = EnhancedDB or {}

	self.version = GetAddOnMetadata('ElvUI_Enhanced', 'Version')

	self:UpdateAccountWide()
	E.charSettings.RegisterCallback(self, 'OnDatabaseShutdown', 'RestoreCharacter')
	E.charSettings.RegisterCallback(self, 'OnProfileShutdown', 'RestoreCharacter')

	self:DBConversions()
	self:LoadSwitches()
	hooksecurefunc(E, 'UpdateDB', function() self:LoadSwitches() end) -- another profile

	EP:RegisterPlugin(addonName, self.GetOptions)

	if E.db.general.loginmessage then
		print(format(L["ENH_LOGIN_MSG"], E.media.hexvaluecolor, EE.version))
	end

	if IsAddOnLoaded('GearScore') and IsAddOnLoaded('BonusScanner') then
		if GetAddOnMetadata('GearScore', 'Version') == '3.1.20b - Release' then
			gsPopupShow()
		end
	end

	if self.needsReload then -- an old setting was carried over, its files were not loaded
		E:StaticPopup_Show('PRIVATE_RL')
	end

	self:CheckMergedAddons()
end

local function InitializeCallback()
	EE:Initialize()
end

E:RegisterModule(EE:GetName(), InitializeCallback)
