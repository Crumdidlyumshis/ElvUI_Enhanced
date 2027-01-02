local E, L, V, P, G = unpack(ElvUI)
local EE = E:GetModule('ElvUI_Enhanced')
local ACH = E.Libs.ACH

local format = string.format
local ipairs, unpack = ipairs, unpack
local GetAddOnMetadata = GetAddOnMetadata

local ENABLE = format('|cff40c057%s|r', L["Enable"])
local ICON_COORDS = {0.08, 0.92, 0.08, 0.92}

local TEXT_POINTS = {
	TOP = 'TOP',
	TOPLEFT = 'TOPLEFT',
	TOPRIGHT = 'TOPRIGHT',
	BOTTOM = 'BOTTOM',
	BOTTOMLEFT = 'BOTTOMLEFT',
	BOTTOMRIGHT = 'BOTTOMRIGHT'
}

local ALL_POINTS = {
	TOPLEFT = 'TOPLEFT',
	LEFT = 'LEFT',
	BOTTOMLEFT = 'BOTTOMLEFT',
	RIGHT = 'RIGHT',
	TOPRIGHT = 'TOPRIGHT',
	BOTTOMRIGHT = 'BOTTOMRIGHT',
	CENTER = 'CENTER',
	TOP = 'TOP',
	BOTTOM = 'BOTTOM'
}

local offset = {min = -50, max = 50, step = 1}
local fontSize = {min = 6, max = 36, step = 1}
local detachedSize = {min = 10, max = 600, step = 1}

do -- the title on top, a label with big centered text
	local AceGUI = E.Libs.AceGUI
	local font = CreateFont('ElvUI_EnhancedTitleFont')

	AceGUI:RegisterWidgetType('Enhanced_Title', function()
		local widget = AceGUI.WidgetRegistry.Label()
		widget.type = 'Enhanced_Title'

		local OnAcquire, SetFontObject = widget.OnAcquire, widget.SetFontObject
		widget.OnAcquire = function(self)
			E:SetFont(font, E.media.normFont, 40, 'SHADOW')

			OnAcquire(self)
			self:SetJustifyH('CENTER')
		end
		widget.SetFontObject = function(self)
			SetFontObject(self, font)
		end

		return widget
	end, 1)
end

-- modules which are off are not loaded, their options do nothing until the reload
local notLoaded = setmetatable({}, {__index = function(_, key)
	if key ~= 'Initialized' then
		return E.noop
	end
end})

local function GetModule(name)
	return E:GetModule(name, true) or notLoaded
end

local function InlineGroup(name, order, get, set, disabled)
	local group = ACH:Group(name, nil, order, nil, get, set, disabled)
	group.inline = true

	return group
end

-- an entry of the list on the left
local function Page(name, order, color, icon)
	local page = ACH:Group(format('|cff%s%s|r', color, name), nil, order, 'tab')
	page.icon = [[Interface\Icons\]]..icon
	page.iconCoords = ICON_COORDS

	return page
end

-- a tab of a page, starts with a box that explains it
local function Section(name, order, desc, get, set, disabled)
	local section = ACH:Group(name, nil, order, nil, get, set, disabled)
	section.args.desc = InlineGroup(L["Description"], 0)
	section.args.desc.args.text = ACH:Description(desc, 1, 'medium')

	return section
end

local function ColorGetter(getColors, getDefaults, hasAlpha)
	return function()
		local t, d = getColors(), getDefaults()
		return t.r, t.g, t.b, hasAlpha and t.a or 1, d.r, d.g, d.b, hasAlpha and d.a or 1
	end
end

-- icon and colors of the rainbow chat logo
local function RainbowText(text, plain)
	return format('%s %s', E:TextureString(E.Media.ChatLogos.Rainbow, ':16:16'), plain and text or E:TextGradient(text, E:HexsToRGBs(nil, 'FD3E44', 'FE9849', 'FFDE4B', '6DFD65', '54C4FC', 'A35DFA', 'C679FB', 'FE81C1')))
end

local function ReloadPrivate()
	E.ShowPopup = true
end

local function ReloadGlobal()
	E.ShowPopup = true
end

local function ItemOptions()
	local M = E:GetModule('Enhanced_Misc')
	local EI = E:GetModule('Enhanced_EquipmentInfo')
	local page = Page(L["Items"], 1, 'f6b93b', 'INV_Misc_Bag_08')

	local general = Section(L["General"], 1, L["Small helpers for merchants, trainers and the mailbox."], function(info) return E.db.enhanced.general[info[#info]] end)
	page.args.general = general
	general.args.alreadyKnown = ACH:Toggle(L["Already Known"], L["Change color of item icons which already known."], 1, nil, nil, nil, nil, function(_, value) E.db.enhanced.general.alreadyKnown = value E:GetModule('Enhanced_AlreadyKnown'):ToggleState() end)
	general.args.altBuyMaxStack = ACH:Toggle(L["Alt-Click Merchant"], L["Holding Alt key while buying something from vendor will now buy an entire stack."], 2, nil, nil, nil, nil, function(_, value) E.db.enhanced.general.altBuyMaxStack = value M:BuyStackToggle() end)
	general.args.trainAllSkills = ACH:Toggle(L["Train All Button"], L["Add button to Trainer frame with ability to train all available skills in one click."], 3, nil, nil, nil, nil, function(_, value) E.db.enhanced.general.trainAllSkills = value E:GetModule('Enhanced_TrainAll'):ToggleState() end)
	general.args.takeAllMail = ACH:Toggle(L["Take All Mail"], L["Add buttons to the mailbox which take all items or only the money."], 4, nil, nil, nil, function() return E.db.enhanced.blizzard.takeAllMail end, function(_, value)
		E.db.enhanced.blizzard.takeAllMail = value

		local TAM = E:GetModule('Enhanced_TakeAllMail')
		if value and not TAM.initialized then
			TAM:Initialize()
		elseif not value then
			E.ShowPopup = true
		end
	end)

	-- Loot
	local function lootDisabled() return not E.private.enhanced.lootConfirm end
	local loot = Section(L["Loot"], 3, L["Picks up loot faster and answers the questions about loot for you."], function(info) return E.db.enhanced.lootConfirm[info[#info]] end, function(info, value) E.db.enhanced.lootConfirm[info[#info]] = value end)
	page.args.loot = loot
	loot.args.fasterLoot = ACH:Toggle(L["Faster Loot"], L["Takes all items at once when auto loot is used."], 1, nil, nil, 'full', function() return E.private.enhanced.fasterLoot end, function(_, value) E.private.enhanced.fasterLoot = value ReloadPrivate() end)
	loot.args.lootConfirm = ACH:Toggle(L["Loot Confirmation"], L["Turns on the options below."], 2, nil, nil, 'full', function() return E.private.enhanced.lootConfirm end, function(_, value) E.private.enhanced.lootConfirm = value ReloadPrivate() end)
	loot.args.confirmLoot = ACH:Toggle(L["Confirm Loot"], L["Takes items which bind when picked up without asking."], 3, nil, nil, nil, nil, nil, lootDisabled)
	loot.args.confirmRolls = ACH:Toggle(L["Confirm Rolls"], L["Rolls for items which bind when picked up without asking."], 4, nil, nil, nil, nil, nil, lootDisabled)
	loot.args.autoGreed = ACH:Toggle(L["Auto Greed"], L["Automatically rolls greed on green items."], 5, nil, nil, nil, nil, nil, lootDisabled)
	loot.args.autoDisenchant = ACH:Toggle(L["Auto Disenchant"], L["Automatically rolls disenchant on green items, greed is only used when nobody can disenchant."], 6, nil, nil, nil, nil, nil, lootDisabled)

	local function disabled() return not E.db.enhanced.equipment.enable end
	local function SetPosition(which)
		return function(info, value) E.db.enhanced.equipment[which][info[#info]] = value EI:UpdateTextSettings() end
	end

	local equipment = Section(L["Equipment Info"], 2, L["Shows the durability and the item level on the slots of the character screen."])
	page.args.equipment = equipment
	equipment.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.db.enhanced.equipment.enable end, function(_, value) E.db.enhanced.equipment.enable = value EI:ToggleState() end)

	local function durabilityDisabled() return disabled() or not E.db.enhanced.equipment.durability.enable end
	local durability = InlineGroup(DURABILITY, 2, function(info) return E.db.enhanced.equipment.durability[info[#info]] end, function(info, value) E.db.enhanced.equipment.durability[info[#info]] = value EI:UpdateText() end, durabilityDisabled)
	equipment.args.durability = durability
	durability.args.enable = ACH:Toggle(ENABLE, L["Enable/Disable the display of durability information on the character screen."], 1, nil, nil, nil, nil, nil, disabled)
	durability.args.onlydamaged = ACH:Toggle(L["Damaged Only"], L["Only show durability information for items that are damaged."], 2)
	durability.args.spacer = ACH:Spacer(3, 'full')
	durability.args.position = ACH:Select(L["Position"], nil, 4, TEXT_POINTS, nil, nil, nil, SetPosition('durability'))
	durability.args.xOffset = ACH:Range(L["X-Offset"], nil, 5, offset, nil, nil, SetPosition('durability'))
	durability.args.yOffset = ACH:Range(L["Y-Offset"], nil, 6, offset, nil, nil, SetPosition('durability'))

	local function itemLevelDisabled() return disabled() or not E.db.enhanced.equipment.itemlevel.enable end
	local itemlevel = InlineGroup(L["Item Level"], 3, function(info) return E.db.enhanced.equipment.itemlevel[info[#info]] end, function(info, value) E.db.enhanced.equipment.itemlevel[info[#info]] = value EI:UpdateText() end, itemLevelDisabled)
	equipment.args.itemlevel = itemlevel
	itemlevel.args.info = ACH:Description(L["Only used while ElvUI does not show its own item levels, which need the Enhanced Character Frame."], 0, 'medium')
	itemlevel.args.enable = ACH:Toggle(ENABLE, L["Enable/Disable the display of item levels on the character screen."], 1, nil, nil, nil, nil, nil, disabled)
	itemlevel.args.qualityColor = ACH:Toggle(L["Quality Color"], nil, 2)
	itemlevel.args.elvui = ACH:Execute(L["Options of ElvUI"], nil, 3, function() E.Libs.AceConfigDialog:SelectGroup('ElvUI', 'general', 'blizzardImprovements', 'itemLevelInfo') end, nil, nil, nil, nil, nil, false)
	itemlevel.args.spacer = ACH:Spacer(4, 'full')
	itemlevel.args.position = ACH:Select(L["Position"], nil, 5, TEXT_POINTS, nil, nil, nil, SetPosition('itemlevel'))
	itemlevel.args.xOffset = ACH:Range(L["X-Offset"], nil, 6, offset, nil, nil, SetPosition('itemlevel'))
	itemlevel.args.yOffset = ACH:Range(L["Y-Offset"], nil, 7, offset, nil, nil, SetPosition('itemlevel'))

	local font = InlineGroup(L["Font"], 4, function(info) return E.db.enhanced.equipment[info[#info]] end, function(info, value) E.db.enhanced.equipment[info[#info]] = value EI:UpdateTextSettings() end, disabled)
	equipment.args.fontGroup = font
	font.args.font = ACH:SharedMediaFont(L["Font"], nil, 1)
	font.args.fontSize = ACH:Range(L["Font Size"], nil, 2, fontSize)
	font.args.fontOutline = ACH:FontFlags(L["Font Outline"], nil, 3)

	return page
end

local function CombatOptions()
	local page = Page(L["Combat"], 2, 'e55039', 'Ability_DualWield')

	-- Lose Control
	local function loseDisabled() return not E.private.enhanced.loseControl.enable end
	local lose = Section(L["Lose Control"], 1, L["Shows a big icon with the time left while you are stunned, silenced or can't control your character."], function(info) return E.db.enhanced.loseControl[info[#info]] end, function(info, value) E.db.enhanced.loseControl[info[#info]] = value E:GetModule('Enhanced_LoseControl'):UpdateSettings() end)
	page.args.loseControl = lose
	lose.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.private.enhanced.loseControl.enable end, function(_, value) E.private.enhanced.loseControl.enable = value E:GetModule('Enhanced_LoseControl'):ToggleState() end)
	lose.args.compactMode = ACH:Toggle(L["Compact mode"], nil, 2, nil, nil, nil, nil, nil, loseDisabled)
	lose.args.iconSize = ACH:Range(L["Icon Size"], nil, 3, {min = 30, max = 120, step = 1}, nil, nil, nil, loseDisabled)

	local types = InlineGroup(TYPE, 4, nil, function(info, value) E.db.enhanced.loseControl[info[#info]] = value end, loseDisabled)
	lose.args.typeGroup = types
	types.args.CC = ACH:Toggle(L["CC"], nil, 1)
	types.args.PvE = ACH:Toggle(L["PvE"], nil, 2)
	types.args.Silence = ACH:Toggle(L["Silence"], nil, 3)
	types.args.Disarm = ACH:Toggle(L["Disarm"], nil, 4)
	types.args.Root = ACH:Toggle(L["Root"], nil, 5)
	types.args.Snare = ACH:Toggle(L["Snare"], nil, 6)

	-- Interrupt Tracker
	local function interruptDisabled() return not E.private.enhanced.interruptTracker.enable end
	local function placeDisabled() return interruptDisabled() or E.private.enhanced.interruptTracker.everywhere end
	local interrupt = Section(L["Interrupt Tracker"], 2, L["Shows the cooldowns of the interrupts used by enemy players."], function(info) return E.db.enhanced.interruptTracker[info[#info]] end, function(info, value) E.db.enhanced.interruptTracker[info[#info]] = value GetModule('Enhanced_InterruptTracker'):UpdateAllIconsTimers() end)
	page.args.interruptTracker = interrupt
	interrupt.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.private.enhanced.interruptTracker.enable end, function(_, value) E.private.enhanced.interruptTracker.enable = value ReloadPrivate() end)
	interrupt.args.size = ACH:Range(L["Size"], nil, 2, {min = 10, max = 120, step = 1}, nil, nil, nil, interruptDisabled)

	local places = InlineGroup(L["Where to show"], 3, function(info) return E.private.enhanced.interruptTracker[info[#info]] end, function(info, value) E.private.enhanced.interruptTracker[info[#info]] = value GetModule('Enhanced_InterruptTracker'):UpdateState() end, interruptDisabled)
	interrupt.args.enableGroup = places
	places.args.everywhere = ACH:Toggle(L["Everywhere"], L["Show Everywhere"], 1)
	places.args.arena = ACH:Toggle(ARENA, L["Show on Arena."], 2, nil, nil, nil, nil, nil, placeDisabled)
	places.args.battleground = ACH:Toggle(BATTLEGROUND, L["Show on Battleground."], 3, nil, nil, nil, nil, nil, placeDisabled)

	local text = InlineGroup(L["Text"], 4, function(info) return E.db.enhanced.interruptTracker.text[info[#info]] end, function(info, value) E.db.enhanced.interruptTracker.text[info[#info]] = value GetModule('Enhanced_InterruptTracker'):UpdateAllIconsTimers() end, interruptDisabled)
	interrupt.args.textGroup = text
	text.args.position = ACH:Select(L["Text Position"], nil, 1, ALL_POINTS)
	text.args.xOffset = ACH:Range(L["X-Offset"], nil, 2, {min = -300, max = 300, step = 1})
	text.args.yOffset = ACH:Range(L["Y-Offset"], nil, 3, {min = -300, max = 300, step = 1})
	text.args.font = ACH:SharedMediaFont(L["Font"], nil, 4)
	text.args.fontSize = ACH:Range(L["Font Size"], nil, 5, fontSize)
	text.args.fontOutline = ACH:FontFlags(L["Font Outline"], nil, 6)

	-- Timer Tracker
	local function timerDisabled() return not E.db.enhanced.timerTracker.enable end
	local timer = Section(L["Timer Tracker"], 3, L["Shows big numbers in the middle of the screen before a battleground, an arena or a pull starts."], function(info) return E.db.enhanced.timerTracker[info[#info]] end)
	page.args.timerTracker = timer
	timer.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', nil, function(_, value) E.db.enhanced.timerTracker.enable = value E:GetModule('Enhanced_TimerTracker'):ToggleState() end)
	timer.args.countdown = ACH:Toggle(L["Raid Control Countdown"], L["Shows the numbers when you or your group leader presses Countdown in the Raid Control panel of ElvUI."], 1.5, nil, nil, nil, nil, function(_, value) E.db.enhanced.timerTracker.countdown = value E:GetModule('Enhanced_TimerTracker'):ToggleState() end, timerDisabled)
	timer.args.dbm = ACH:Toggle(L["Hook DBM"], nil, 2, nil, nil, nil, nil, function(_, value) E.db.enhanced.timerTracker.dbm = value E:GetModule('Enhanced_TimerTracker'):HookDBM() end, timerDisabled)
	timer.args.dbmTimerType = ACH:Select(L["DBM Timer Type"], nil, 3, {L["PvP"], L["Challenge Mode"], L["Player Countdown"]}, nil, nil, nil, function(_, value) E.db.enhanced.timerTracker.dbmTimerType = value end, function() return timerDisabled() or not E.db.enhanced.timerTracker.dbm end)

	-- Death Recap
	local death = Section(L["Death Recap"], 4, L["Shows the last hits you took after you died."])
	page.args.deathRecap = death
	death.args.deathRecap = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.private.enhanced.deathRecap end, function(_, value) E.private.enhanced.deathRecap = value ReloadPrivate() end)

	-- Aura Reminder
	local AR = GetModule('Enhanced_AuraReminder')
	local function reminderDisabled() return not AR.Initialized end
	local reminder = Section(L["Aura Reminder"], 5, L["Shows an icon when a buff of your class or the enchant of your weapon is missing. Move it with /moveui."], function(info) return E.db.enhanced.auraReminder[info[#info]] end, function(info, value) E.db.enhanced.auraReminder[info[#info]] = value AR:UpdateSettings() end)
	page.args.auraReminder = reminder
	reminder.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.private.enhanced.auraReminder end, function(_, value) E.private.enhanced.auraReminder = value ReloadPrivate() end)
	reminder.args.when = ACH:Select(L["Show"], nil, 2, {ALWAYS = L["Always"], COMBAT = L["In Combat"], INSTANCE = L["In Instances"]}, nil, nil, nil, nil, reminderDisabled)
	reminder.args.hideResting = ACH:Toggle(L["Hide While Resting"], nil, 3, nil, nil, nil, nil, nil, reminderDisabled)
	reminder.args.classBuffs = ACH:Toggle(L["Class Buffs"], L["Armors, aspects, seals, shouts and other buffs every player of your class should have."], 4, nil, nil, nil, nil, nil, reminderDisabled)
	reminder.args.weapons = ACH:Toggle(L["Weapon Enchants"], L["Poisons of rogues and weapon enchants of shamans."], 5, nil, nil, nil, nil, nil, reminderDisabled)
	reminder.args.size = ACH:Range(L["Icon Size"], nil, 6, {min = 16, max = 80, step = 1}, nil, nil, nil, reminderDisabled)
	reminder.args.spacing = ACH:Range(L["Spacing"], nil, 7, {min = 0, max = 20, step = 1}, nil, nil, nil, reminderDisabled)
	reminder.args.sound = ACH:SharedMediaSound(L["Sound"], nil, 8, nil, nil, nil, reminderDisabled)
	reminder.args.custom = ACH:Input(L["More Buffs"], L["Names of other buffs you want to be reminded of, separated by commas."], 9, nil, 'full', nil, nil, reminderDisabled)

	return page
end

local function MapOptions()
	local MFC = E:GetModule('Enhanced_FogClear')
	local ML = E:GetModule('Enhanced_MinimapLocation')
	local MBG = E:GetModule('Enhanced_MinimapButtonGrabber')
	local page = Page(L["Maps"], 3, '78e08f', 'INV_Misc_Map_01')

	-- Fog of War
	local fog = Section(L["Fog of War"], 1, L["Shows the areas of the world map which you have not discovered yet."])
	page.args.fogClear = fog
	fog.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.db.enhanced.map.fogClear.enable end, function(_, value)
		E.db.enhanced.map.fogClear.enable = value
		MFC:UpdateFog()

		if value and not MFC.Overlays then -- the map data is only loaded while this is on
			E.ShowPopup = true
		end
	end)
	fog.args.overlay = ACH:Color(L["Overlay Color"], nil, 2, true, nil, ColorGetter(function() return E.db.enhanced.map.fogClear.color end, function() return P.enhanced.map.fogClear.color end, true), function(_, r, g, b, a)
		local color = E.db.enhanced.map.fogClear.color
		color.r, color.g, color.b, color.a = r, g, b, a
		MFC:UpdateWorldMapOverlays()
	end, function() return not E.db.enhanced.map.fogClear.enable end)

	-- Minimap
	local function minimapDisabled() return not E.private.general.minimap.enable end
	local function locationDisabled() return minimapDisabled() or not (E.db.enhanced.minimap.location and E.db.general.minimap.locationText == 'ABOVE') end

	local locationText = E.Options.args.maps.args.minimap.args.cluster.args.locationTextGroup.args.locationText
	locationText.values = {
		MOUSEOVER = L["Minimap Mouseover"],
		SHOW = L["Always Display"],
		ABOVE = EE:ColorizeSettingName(L["Above Minimap"]),
		HIDE = L["Hide"]
	}

	local minimap = Section(L["Minimap"], 2, L["Moves the location text above the minimap, with the coordinates next to it, and hides the minimap in combat."], function(info) return E.db.enhanced.minimap[info[#info]] end, function(info, value) E.db.enhanced.minimap[info[#info]] = value ML:UpdateSettings() end, minimapDisabled)
	page.args.minimap = minimap

	local location = InlineGroup(L["Location Panel"], 1)
	minimap.args.locationGroup = location
	location.args.location = ACH:Toggle(ENABLE, L["Toggle Location Panel."], 1)
	location.args.locationText = ACH:Select(L["Location Text"], locationText.desc, 2, locationText.values, nil, nil, function() return E.db.general.minimap.locationText end, function(_, value) E.db.general.minimap.locationText = value E:GetModule('Minimap'):UpdateSettings() E:GetModule('Minimap'):Update_ZoneText() end)
	location.args.showlocationdigits = ACH:Toggle(L["Show Location Digits"], L["Toggle Location Digits."], 3, nil, nil, nil, nil, nil, locationDisabled)
	location.args.locationdigits = ACH:Range(L["Location Digits"], L["Number of digits for map location."], 4, {min = 0, max = 2, step = 1}, nil, nil, function(_, value) E.db.enhanced.minimap.locationdigits = value E:GetModule('Minimap'):UpdateSettings() end, function() return locationDisabled() or not E.db.enhanced.minimap.showlocationdigits end)

	local combatHide = InlineGroup(L["Combat Hide"], 2)
	minimap.args.combatHide = combatHide
	combatHide.args.hideincombat = ACH:Toggle(ENABLE, L["Hide minimap while in combat."], 1)
	combatHide.args.fadeindelay = ACH:Range(L["FadeIn Delay"], L["The time to wait before fading the minimap back in after combat hide. (0 = Disabled)"], 2, {min = 0, max = 20, step = 1}, nil, nil, nil, function() return minimapDisabled() or not E.db.enhanced.minimap.hideincombat end)

	-- Minimap Button Grabber
	local function grabberDisabled() return minimapDisabled() or not E.private.enhanced.minimapButtonGrabber end
	local buttons = Section(L["Minimap Button Grabber"], 3, L["Collects the minimap buttons of other addons in a bar. ElvUI leaves these buttons alone while this is enabled."], function(info) return E.db.enhanced.minimap.buttonGrabber[info[#info]] end, function(info, value) E.db.enhanced.minimap.buttonGrabber[info[#info]] = value MBG:UpdateLayout() end)
	page.args.minimapButtons = buttons
	buttons.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.private.enhanced.minimapButtonGrabber end, function(_, value)
		E.private.enhanced.minimapButtonGrabber = value

		if value and not MBG.initialized then
			MBG:Initialize()
		elseif not value then
			ReloadPrivate()
		end
	end, minimapDisabled)

	local layout = InlineGroup(L["Layout"], 2, nil, nil, grabberDisabled)
	buttons.args.layout = layout
	layout.args.growFrom = ACH:Select(L["Grow direction"], nil, 1, {TOPLEFT = 'DOWN -> RIGHT', TOPRIGHT = 'DOWN -> LEFT', BOTTOMLEFT = 'UP -> RIGHT', BOTTOMRIGHT = 'UP -> LEFT'})
	layout.args.buttonsPerRow = ACH:Range(L["Buttons Per Row"], L["The amount of buttons to display per row."], 2, {min = 1, max = 12, step = 1})
	layout.args.buttonSize = ACH:Range(L["Button Size"], nil, 3, {min = 2, max = 60, step = 1})
	layout.args.buttonSpacing = ACH:Range(L["Button Spacing"], L["The spacing between buttons."], 4, {min = -1, max = 24, step = 1})
	layout.args.backdrop = ACH:Toggle(L["Backdrop"], nil, 5)
	layout.args.backdropSpacing = ACH:Range(L["Backdrop Spacing"], L["The spacing between the backdrop and the buttons."], 6, {min = -1, max = 15, step = 1}, nil, nil, nil, function() return grabberDisabled() or not E.db.enhanced.minimap.buttonGrabber.backdrop end)
	layout.args.mouseover = ACH:Toggle(L["Mouse Over"], L["The frame is not shown unless you mouse over the frame."], 7, nil, nil, nil, nil, function(_, value) E.db.enhanced.minimap.buttonGrabber.mouseover = value MBG:ToggleMouseover() end)
	layout.args.alpha = ACH:Range(L["Alpha"], nil, 8, {min = 0, max = 1, step = 0.01, isPercent = true}, nil, nil, function(_, value) E.db.enhanced.minimap.buttonGrabber.alpha = value MBG:UpdateAlpha() end)

	layout.args.strata = ACH:Select(L["Frame Strata"], nil, 9, {BACKGROUND = 'BACKGROUND', LOW = 'LOW', MEDIUM = 'MEDIUM', HIGH = 'HIGH'}, nil, nil, nil, function(_, value) E.db.enhanced.minimap.buttonGrabber.strata = value MBG:UpdateVisibility() end)
	layout.args.visibility = ACH:Input(L["Visibility State"], L["Works like a macro, for example: [combat] hide; show"], 10, nil, 'full', nil, function(_, value) E.db.enhanced.minimap.buttonGrabber.visibility = value MBG:UpdateVisibility() end)

	local inside = InlineGroup(L["Inside Minimap"], 3, function(info) return E.db.enhanced.minimap.buttonGrabber.insideMinimap[info[#info]] end, function(info, value) E.db.enhanced.minimap.buttonGrabber.insideMinimap[info[#info]] = value MBG:UpdatePosition() end, function() return grabberDisabled() or not E.db.enhanced.minimap.buttonGrabber.insideMinimap.enable end)
	buttons.args.insideMinimapGroup = inside
	inside.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, nil, nil, nil, grabberDisabled)
	inside.args.position = ACH:Select(L["Position"], nil, 2, ALL_POINTS)
	inside.args.xOffset = ACH:Range(L["X-Offset"], nil, 3, {min = -20, max = 20, step = 1})
	inside.args.yOffset = ACH:Range(L["Y-Offset"], nil, 4, {min = -20, max = 20, step = 1})

	-- Tracking Icons
	if not EE:IsStandalone('MinimapBlips') then -- the old addon still does it
		local TI = GetModule('Enhanced_TrackingIcons')
		local function trackingDisabled() return not TI.Initialized end
		local tracking = Section(L["Tracking Icons"], 4, L["Changes the icons of players, creatures, quests, herbs and ore on the minimap, so they are easier to tell apart."], function(info) return E.db.enhanced.trackingIcons[info[#info]] end, function(info, value) E.db.enhanced.trackingIcons[info[#info]] = value TI:UpdateSettings() end)
		page.args.trackingIcons = tracking
		tracking.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.private.enhanced.trackingIcons end, function(_, value) E.private.enhanced.trackingIcons = value ReloadPrivate() end)
		tracking.args.texture = ACH:Select(L["Texture"], nil, 2, {Blizzard = 'Blizzard', Flags = L["Quest Flags"], Symbols = L["Big Symbols"], Dots = L["Bright Dots"], Shapes = L["Shapes"], Glow = L["Glowing"], CUSTOM = L["Custom"]}, nil, nil, nil, nil, trackingDisabled)
		tracking.args.custom = ACH:Input(L["Custom Texture"], L["The path of a texture from another addon, for example: Interface\\AddOns\\MyAddon\\ObjectIcons. It needs the same layout as the one of the game."], 3, nil, 'full', nil, nil, trackingDisabled, function() return E.db.enhanced.trackingIcons.texture ~= 'CUSTOM' end)
		tracking.args.preview = ACH:Description('', 4, nil, function() return TI:GetTexture(), 384, 96 end, nil, nil, nil, 'full', trackingDisabled)
	end

	return page
end

local function QuestOptions()
	local M = E:GetModule('Enhanced_Misc')
	local WF = E:GetModule('Enhanced_WatchFrame')
	local page = Page(L["Quests"], 4, 'fad390', 'INV_Misc_Note_01')

	local general = Section(L["General"], 1, L["Quest levels in the quest log and a preselected quest reward."])
	page.args.general = general
	general.args.showQuestLevel = ACH:Toggle(L["Show Quest Level"], L["Display quest levels at Quest Log."], 1, nil, nil, nil, function() return E.db.enhanced.general.showQuestLevel end, function(_, value) E.db.enhanced.general.showQuestLevel = value M:QuestLevelToggle() end)
	general.args.selectQuestReward = ACH:Toggle(L["Select Quest Reward"], L["Automatically select the quest reward with the highest vendor sell value."], 2, nil, nil, nil, function() return E.private.enhanced.selectQuestReward end, function(_, value) E.private.enhanced.selectQuestReward = value M:ToggleQuestReward() end)

	-- Quest Sounds
	local QS = GetModule('Enhanced_QuestSounds')
	local function soundsDisabled() return not QS.Initialized end
	local sounds = Section(L["Quest Sounds"], 3, L["Plays a sound when you make progress in a quest."], function(info) return E.db.enhanced.questSounds[info[#info]] end, function(info, value) E.db.enhanced.questSounds[info[#info]] = value end)
	page.args.questSounds = sounds
	sounds.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.private.enhanced.questSounds end, function(_, value) E.private.enhanced.questSounds = value ReloadPrivate() end)
	sounds.args.complete = ACH:SharedMediaSound(L["Quest Complete"], nil, 2, nil, nil, nil, soundsDisabled)
	sounds.args.objective = ACH:SharedMediaSound(L["Objective Complete"], nil, 3, nil, nil, nil, soundsDisabled)
	sounds.args.progress = ACH:SharedMediaSound(L["Progress"], nil, 4, nil, nil, nil, soundsDisabled)

	local states = {NONE = L["None"], COLLAPSED = L["Collapsed"], HIDDEN = L["Hidden"]}
	local tracker = Section(L["Quest Tracker"], 2, L["WATCHFRAME_DESC"], function(info) return E.db.enhanced.watchframe[info[#info]] end)
	page.args.watchframe = tracker
	tracker.args.level = ACH:Toggle(L["Show Quest Level"], L["Display quest levels at Quest Tracker."], 1, nil, nil, nil, nil, function(_, value) E.db.enhanced.watchframe.level = value WF:QuestLevelToggle() end)
	tracker.args.color = ACH:Toggle(L["Colorize Quests"], L["Color quests by difficulty and progress in the Quest Tracker."], 2, nil, nil, nil, nil, function(_, value) E.db.enhanced.watchframe.color = value WF:QuestColorToggle() end)

	tracker.args.retail = ACH:Toggle(L["Retail Style"], L["Shows quests and achievements in sections of their own, which can be collapsed, with quests on top."], 3, nil, nil, nil, nil, function(_, value) E.db.enhanced.watchframe.retail = value WF:RetailStyleToggle() end)

	local visibility = InlineGroup(L["Visibility State"], 4, nil, function(info, value) E.db.enhanced.watchframe[info[#info]] = value WF:ChangeState() end, function() return not E.db.enhanced.watchframe.enable end)
	tracker.args.settings = visibility
	visibility.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', nil, function(_, value) E.db.enhanced.watchframe.enable = value WF:UpdateSettings() end, false)
	visibility.args.city = ACH:Select(L["City (Resting)"], nil, 2, states)
	visibility.args.pvp = ACH:Select(L["PvP"], nil, 3, states)
	visibility.args.arena = ACH:Select(L["Arena"], nil, 4, states)
	visibility.args.party = ACH:Select(L["Party"], nil, 5, states)
	visibility.args.raid = ACH:Select(L["Raid"], nil, 6, states)

	return page
end

local function FriendToastsOptions(page)
	if EE:NeedsRestart() or EE:IsStandalone('BNetToast') then return end -- the old addon still does it

	local FT = GetModule('Enhanced_FriendToasts')
	local function disabled() return not FT.Initialized end

	local toasts = Section(L["Friend Alerts"], 5, L["Shows a small window when a friend or guild member comes online or goes offline. Left-click whispers, SHIFT + left-click invites and right-click opens the menu. Move it with /moveui, it is called BNet Frame."], function(info) return E.db.enhanced.friendToasts[info[#info]] end, function(info, value) E.db.enhanced.friendToasts[info[#info]] = value end)
	page.args.friendToasts = toasts
	toasts.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.private.enhanced.friendToasts end, function(_, value) E.private.enhanced.friendToasts = value ReloadPrivate() end)
	toasts.args.test = ACH:Execute(L["Test"], nil, 2, function() FT:Test() end, nil, nil, nil, nil, nil, disabled)

	local show = InlineGroup(L["Show"], 3, nil, nil, disabled)
	toasts.args.show = show
	show.args.friends = ACH:Toggle(L["Friends"], nil, 1)
	show.args.guild = ACH:Toggle(L["Guild Members"], L["Needs the guild member alert of the game's social options."], 2)
	show.args.online = ACH:Toggle(L["Coming Online"], nil, 3)
	show.args.offline = ACH:Toggle(L["Going Offline"], nil, 4)
	show.args.combat = ACH:Toggle(L["In Combat"], L["The message is shown in the chat instead when this is off."], 5)

	local look = InlineGroup(L["Look"], 4, nil, nil, disabled)
	toasts.args.look = look
	look.args.details = ACH:Toggle(L["Level and Zone"], nil, 1)
	look.args.classIcon = ACH:Toggle(L["Class Icon"], nil, 2)
	look.args.sound = ACH:Toggle(L["Sound"], nil, 3)
	look.args.duration = ACH:Range(L["Duration"], nil, 4, {min = 1, max = 15, step = 0.5})

	local animation = InlineGroup(L["Animation"], 5, nil, function(info, value) E.db.enhanced.friendToasts[info[#info]] = value FT:Preview() end, disabled)
	toasts.args.animations = animation
	local function noAnimation() return disabled() or E.db.enhanced.friendToasts.animation == 'NONE' end
	local function onlyRainbow() return noAnimation() or E.db.enhanced.friendToasts.animation == 'RAINBOW' end
	local function noSpeed() return noAnimation() or E.db.enhanced.friendToasts.animation == 'SOLIDGLOW' and not E.db.enhanced.friendToasts.animationRainbow end
	local function noColor() return onlyRainbow() or E.db.enhanced.friendToasts.animationRainbow end
	animation.args.animation = ACH:Select(L["Effect"], L["Plays when the alert appears."], 1, {NONE = L["None"], SHINE = L["Border Shine"], SHINEGLOW = L["Border Shine and Glow"], GLOW = L["Breathing Glow"], SOLIDGLOW = L["Solid Glow"], BORDER = L["Moving Border"], RAINBOW = L["Solid Moving Border"], SWIPE = L["Swipe"], SPARKLES = L["Sparkles"]})
	animation.args.animationSpeed = ACH:Range(L["Speed"], nil, 2, {min = 0.25, max = 3, step = 0.05, isPercent = true}, nil, nil, nil, noSpeed)
	animation.args.animationClassColor = ACH:Toggle(L["Class Color"], L["Uses the class color of the player instead of the custom color."], 3, nil, nil, nil, nil, nil, noColor)
	animation.args.animationColor = ACH:Color(L["Custom Color"], nil, 4, nil, nil, ColorGetter(function() return E.db.enhanced.friendToasts.animationColor end, function() return P.enhanced.friendToasts.animationColor end), function(_, r, g, b)
		local color = E.db.enhanced.friendToasts.animationColor
		color.r, color.g, color.b = r, g, b
		FT:Preview()
	end, function() return noColor() or E.db.enhanced.friendToasts.animationClassColor end)
	local rainbow, greyRainbow = RainbowText(L["Rainbow"]), RainbowText(L["Rainbow"], true)
	animation.args.animationRainbow = ACH:Toggle(function() return onlyRainbow() and greyRainbow or rainbow end, L["Uses all colors of the rainbow instead of one."], 5, nil, nil, nil, nil, nil, onlyRainbow)

	local chat = InlineGroup(L["Chat"], 6, nil, nil, disabled)
	toasts.args.chat = chat
	chat.args.hideChat = ACH:Toggle(L["Hide Chat Message"], L["Hides the message in the chat when it is shown as an alert."], 1)
	chat.args.broadcast = ACH:Toggle(L["Broadcast"], L["Shows the message box above your friends list. What you type there is whispered to every friend who is online."], 2, nil, nil, nil, nil, function(_, value) E.db.enhanced.friendToasts.broadcast = value FT:UpdateBroadcast() end)
end

local function FriendsListOptions(page)
	if EE:NeedsRestart() or EE:IsStandalone('ElvUI_EnhancedFriendsList') then return end -- the old addon still does it

	local EFL = GetModule('EnhancedFriendsList')

	local function disabled() return not EFL.Initialized end
	local function Update() if EFL.Initialized then EFL:Update() FriendsList_Update() FriendsFrameStatusDropDown_Update() end end

	local general = Section(L["Friends List"], 2, L["Changes the look of your friends list, with class colors, class icons and the time a friend was last seen."], function(info) return E.db.enhanceFriendsList[info[#info]] end, function(info, value) E.db.enhanceFriendsList[info[#info]] = value Update() end)
	page.args.friendsList = general
	general.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.private.enhanced.friendsList end, function(_, value) E.private.enhanced.friendsList = value ReloadPrivate() end)
	general.args.showBackground = ACH:Toggle(L["Show Background"], nil, 2, nil, nil, nil, nil, nil, disabled)
	general.args.statusBackground = ACH:Toggle(L["Status Background"], L["Colors the background by online, away and busy."], 2.1, nil, nil, nil, nil, nil, function() return disabled() or not E.db.enhanceFriendsList.showBackground end)
	general.args.showHighlight = ACH:Toggle(L["Show Highlight"], nil, 2.2, nil, nil, nil, nil, nil, disabled)
	general.args.showStatusIcon = ACH:Toggle(L["Show Status Icon"], nil, 3, nil, nil, nil, nil, nil, disabled)
	general.args.statusIcons = ACH:Select(L["Status Icons Textures"], nil, 4, {Default = L["Default"], Square = 'Square', D3 = 'Diablo 3'}, nil, nil, nil, nil, function() return disabled() or not E.db.enhanceFriendsList.showStatusIcon end)

	for index, key in ipairs({'name', 'zone'}) do
		local font = InlineGroup(key == 'name' and L["Name Font"] or L["Zone Font"], 4 + index, nil, nil, disabled)
		general.args[key..'FontGroup'] = font
		font.args[key..'Font'] = ACH:SharedMediaFont(L["Font"], nil, 1)
		font.args[key..'FontSize'] = ACH:Range(L["Font Size"], nil, 2, {min = 6, max = 22, step = 1})
		font.args[key..'FontOutline'] = ACH:FontFlags(L["Font Outline"], L["Set the font outline."], 3)
	end

	local function StateOptions(which, order, name, desc)
		local function db() return E.db.enhanceFriendsList[which] end
		local function Without(...)
			local keys = {...}
			return function()
				if disabled() then return true end
				for _, key in ipairs(keys) do
					if not db()[key] then return true end
				end
			end
		end

		local section = Section(name, order, desc, function(info) return db()[info[#info]] end, function(info, value) db()[info[#info]] = value Update() end, disabled)
		page.args['friends'..which] = section

		local names = InlineGroup(NAME, 1)
		section.args.name = names
		names.args.enhancedName = ACH:Toggle(L["Enhanced Name"], nil, 1)
		names.args.colorizeNameOnly = ACH:Toggle(L["Colorize Name Only"], nil, 2, nil, nil, nil, nil, nil, Without('enhancedName'))

		local level = InlineGroup(LEVEL, 2)
		section.args.levels = level
		level.args.level = ACH:Toggle(L["Show"], nil, 1)
		level.args.levelColor = ACH:Toggle(L["Level Range Color"], nil, 2, nil, nil, nil, nil, nil, Without('level'))
		level.args.levelText = ACH:Toggle(L["Level Text"], L["Hides the 'Level' or 'L' text."], 3, nil, nil, nil, nil, nil, Without('level'))
		level.args.shortLevel = ACH:Toggle(L["Short Level"], nil, 4, nil, nil, nil, nil, nil, Without('level', 'levelText'))

		local class = InlineGroup(CLASS, 3)
		section.args.class = class
		class.args.classText = ACH:Toggle(L["Class Text"], nil, 1)
		class.args.classIcon = ACH:Toggle(L["Class Icon"], nil, 2)

		local zone = InlineGroup(ZONE, 4)
		section.args.zone = zone
		zone.args.zoneText = ACH:Toggle(L["Zone Text"], nil, 1)

		if which == 'Offline' then
			zone.args.lastSeen = ACH:Toggle(L["Last Seen"], nil, 2)
			return
		end

		class.args.classIconStatusColor = ACH:Toggle(L["Class Icon Status Color"], nil, 3, nil, nil, nil, nil, nil, Without('classIcon'))

		local function ZoneColor(label, position, key, setting)
			return ACH:Color(label, nil, position, nil, nil, ColorGetter(function() return db()[key] end, function() return P.enhanceFriendsList[which][key] end), function(_, r, g, b)
				local color = db()[key]
				color.r, color.g, color.b = r, g, b
				Update()
			end, Without('zoneText', setting))
		end

		zone.args.spacer = ACH:Spacer(2, 'full')
		zone.args.enhancedZone = ACH:Toggle(L["Enhanced Zone"], nil, 3, nil, nil, nil, nil, nil, Without('zoneText'))
		zone.args.enhancedZoneColor = ZoneColor(L["Enhanced Zone Color"], 4, 'enhancedZoneColor', 'enhancedZone')
		zone.args.spacer2 = ACH:Spacer(5, 'full')
		zone.args.sameZone = ACH:Toggle(L["Same Zone"], L["Friends that are in the same area as you, have their zone info colorized green."], 6, nil, nil, nil, nil, nil, Without('zoneText'))
		zone.args.sameZoneColor = ZoneColor(L["Same Zone Color"], 7, 'sameZoneColor', 'sameZone')
	end

	StateOptions('Online', 3, L["Online Friends"], L["What the friends list shows for friends who are online."])
	StateOptions('Offline', 4, L["Offline Friends"], L["What the friends list shows for friends who are offline."])
end

local function SocialOptions()
	local M = E:GetModule('Enhanced_Misc')
	local page = Page(L["Social"], 5, '82ccdd', 'INV_Letter_15')

	local general = Section(L["General"], 1, L["Less spam from other players."])
	page.args.general = general
	general.args.dpsLinks = ACH:Toggle(L["Filter DPS meters Spam"], L["Replaces reports from damage meters with a clickable hyperlink to reduce chat spam"], 1, nil, nil, nil, function() return E.db.enhanced.chat.dpsLinks end, function(_, value) E.db.enhanced.chat.dpsLinks = value E:GetModule('Enhanced_DPSLinks'):UpdateSettings() end)
	general.args.declineduel = ACH:Toggle(L["Decline Duel"], L["Auto decline all duels"], 2, nil, nil, nil, function() return E.db.enhanced.general.declineduel end, function(_, value) E.db.enhanced.general.declineduel = value M:DeclineDuel() end)

	FriendsListOptions(page)
	FriendToastsOptions(page)

	return page
end

local function VisualProcsOptions(page)
	if EE:NeedsRestart() or EE:IsStandalone('ElvUI_VisualProcs') then return end -- the old addon still does it

	local VP = GetModule('VisualProcs')

	local function disabled() return not (VP.Initialized and LibStub('LibBlizzardProcs-1.0').isClassSupported) end
	local function overlayDisabled() return disabled() or not E.db.visualProcs.overlay.enable end

	local procs = Section(L["Visual Procs"], 2, L["Lights up your screen and your action buttons when a proc makes one of your spells better, like in Cataclysm."])
	page.args.visualProcs = procs
	procs.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.private.enhanced.visualProcs end, function(_, value) E.private.enhanced.visualProcs = value ReloadPrivate() end)
	procs.args.buttonGlow = ACH:Toggle(L["Button Glow"], nil, 2, nil, nil, nil, function() return E.db.visualProcs.buttonGlow.enable end, function(_, value) E.db.visualProcs.buttonGlow.enable = value VP:ToggleButtonGlow() end, disabled)

	local overlay = InlineGroup(L["Overlay Frame"], 3, function(info) return E.db.visualProcs.overlay[info[#info]] end, nil, overlayDisabled)
	procs.args.overlay = overlay
	overlay.args.enable = ACH:Toggle(L["Enable"], nil, 1, nil, nil, nil, nil, function(_, value) E.db.visualProcs.overlay.enable = value VP:ToggleOverlay() end, disabled)
	overlay.args.disableSound = ACH:Toggle(L["Disable Sound"], L["Disable playing sound on overlay proc."], 2, nil, nil, nil, nil, function(_, value) E.db.visualProcs.overlay.disableSound = value VP:UpdateSettings() end)
	overlay.args.scale = ACH:Range(L["Overlay Frame Scale"], nil, 3, {min = 0.1, max = 2, step = 0.01, isPercent = true}, nil, nil, function(_, value) E.db.visualProcs.overlay.scale = value VP:UpdateOverlay() end)
	overlay.args.test = ACH:Execute(L["Show/Hide Overlay"], nil, 4, function() VP:ToggleTestFrame() end)
end

local function ActionbarOptions()
	local KPA = GetModule('Enhanced_KeyPressAnimation')
	local page = Page(L["ActionBars"], 6, '60a3bc', 'INV_Misc_Gear_01')

	local function disabled() return not E.private.enhanced.actionbar.keyPressAnimation end
	local animation = Section(L["Key Press Animation"], 1, L["Plays an animation on an action button when you press it."], function(info) return E.db.enhanced.actionbar.keyPressAnimation[info[#info]] end, function(info, value) E.db.enhanced.actionbar.keyPressAnimation[info[#info]] = value KPA:UpdateSetting() end)
	page.args.keyPressAnimation = animation
	animation.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.private.enhanced.actionbar.keyPressAnimation end, function(_, value) E.private.enhanced.actionbar.keyPressAnimation = value ReloadPrivate() end)
	animation.args.color = ACH:Color(L["COLOR"], nil, 2, nil, nil, ColorGetter(function() return E.db.enhanced.actionbar.keyPressAnimation.color end, function() return P.enhanced.actionbar.keyPressAnimation.color end), function(_, r, g, b)
		local color = E.db.enhanced.actionbar.keyPressAnimation.color
		color.r, color.g, color.b = r, g, b
		KPA:UpdateSetting()
	end, disabled)
	animation.args.scale = ACH:Range(L["Scale"], nil, 3, {min = 1, max = 3, step = 0.1, isPercent = true}, nil, nil, nil, disabled)
	animation.args.rotation = ACH:Range(L["Rotation"], nil, 4, {min = 0, max = 360, step = 1}, nil, nil, nil, disabled)

	VisualProcsOptions(page)

	-- Micro Bar
	local micro = Section(L["Micro Bar"], 4, L["Uses the micro bar icons of the newer versions of the game."])
	page.args.microBar = micro
	micro.args.enable = ACH:Toggle(L["Modern Icons"], nil, 1, nil, nil, 'full', function() return E.private.enhanced.actionbar.modernMicroIcons end, function(_, value) E.private.enhanced.actionbar.modernMicroIcons = value ReloadPrivate() end, function() return not E.ActionBars.Initialized end)

	-- Cooldown Bar
	local CB = GetModule('Enhanced_CooldownBar')
	local function barDisabled() return not CB.Initialized end
	local bar = Section(L["Cooldown Bar"], 5, L["Shows everything that is on cooldown in one bar, the next one that is ready comes first. Move it with /moveui."]..' '..L["It is hidden while nothing is on cooldown."], function(info) return E.db.enhanced.cooldownBar[info[#info]] end, function(info, value) E.db.enhanced.cooldownBar[info[#info]] = value CB:UpdateSettings() end)
	page.args.cooldownBar = bar
	bar.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.private.enhanced.cooldownBar end, function(_, value) E.private.enhanced.cooldownBar = value ReloadPrivate() end)
	bar.args.spells = ACH:Toggle(L["Spells"], nil, 2, nil, nil, nil, nil, nil, barDisabled)
	bar.args.pet = ACH:Toggle(L["Pet"], nil, 3, nil, nil, nil, nil, nil, barDisabled)
	bar.args.items = ACH:Toggle(L["Items"], nil, 4, nil, nil, nil, nil, nil, barDisabled)
	bar.args.minDuration = ACH:Range(L["Shortest Cooldown"], L["Shorter cooldowns are not shown, in seconds."], 5, {min = 2, max = 60, step = 1}, nil, nil, nil, barDisabled)
	bar.args.maxDuration = ACH:Range(L["Longest Cooldown"], L["Longer cooldowns are not shown, in seconds."], 6, {min = 10, max = 3600, step = 10}, nil, nil, nil, barDisabled)
	bar.args.size = ACH:Range(L["Icon Size"], nil, 7, {min = 16, max = 60, step = 1}, nil, nil, nil, barDisabled)
	bar.args.spacing = ACH:Range(L["Spacing"], nil, 8, {min = 0, max = 20, step = 1}, nil, nil, nil, barDisabled)
	bar.args.maxIcons = ACH:Range(L["Max Icons"], nil, 9, {min = 1, max = 30, step = 1}, nil, nil, nil, barDisabled)
	bar.args.growth = ACH:Select(L["Grow direction"], nil, 10, {RIGHT = L["Right"], LEFT = L["Left"], UP = L["Up"], DOWN = L["Down"]}, nil, nil, nil, nil, barDisabled)
	bar.args.tooltips = ACH:Toggle(L["Tooltips and Clicks"], L["Left-click tells your group, right-click hides it from the bar."], 11, nil, nil, nil, nil, nil, barDisabled)
	bar.args.tooltipAnchor = ACH:Select(L["Tooltip Position"], nil, 11.2, {DEFAULT = L["ElvUI Default"], ANCHOR_TOP = L["TOP"], ANCHOR_RIGHT = L["RIGHT"], ANCHOR_BOTTOM = L["BOTTOM"], ANCHOR_LEFT = L["LEFT"], ANCHOR_TOPRIGHT = L["TOPRIGHT"], ANCHOR_BOTTOMRIGHT = L["BOTTOMRIGHT"], ANCHOR_TOPLEFT = L["TOPLEFT"], ANCHOR_BOTTOMLEFT = L["BOTTOMLEFT"], ANCHOR_CURSOR = L["CURSOR"]}, nil, nil, nil, nil, function() return barDisabled() or not E.db.enhanced.cooldownBar.tooltips end)
	bar.args.test = ACH:Execute(L["Test"], L["Shows the bar with some of your spells for a few seconds."], 11.5, function() CB:Test() end, nil, nil, nil, nil, nil, barDisabled)
	bar.args.reset = ACH:Execute(L["Show Hidden Again"], nil, 12, function() CB:ResetIgnored() end, nil, nil, nil, nil, nil, barDisabled)

	return page
end

local function SwingBarOptions(page)
	if EE:NeedsRestart() or EE:IsStandalone('ElvUI_SwingBar') then return end -- the old addon still does it

	local SB = GetModule('SwingBar')

	local function db() return E.db.unitframe.units.player.swingbar end
	local function Update() if SB.Initialized then E:GetModule('UnitFrames'):CreateAndUpdateUF('player') end end
	local function disabled() return not (SB.Initialized and db().enable) end
	local function textDisabled() return disabled() or not db().text.enable end

	local function BarColor(name, order, get, getDefault, isDisabled)
		return ACH:Color(name, nil, order, nil, nil, ColorGetter(get, getDefault), function(_, r, g, b)
			local color = get()
			color.r, color.g, color.b = r, g, b
			Update()
		end, isDisabled)
	end

	local function Test(...)
		local bar = ElvUF_PlayerSwingBar
		if bar.testMode then
			bar:Hide()
			bar.testMode = nil
			return
		end

		bar:Show()
		for _, name in ipairs({'Twohand', 'Mainhand', 'Offhand'}) do
			bar[name]:Hide()
		end

		for _, name in ipairs({...}) do
			bar[name]:Show()
			bar[name]:SetMinMaxValues(1, 100)
			bar[name]:SetValue(math.random(10, 90))
			bar[name].Text:SetText('0.0')
		end

		bar.testMode = true
	end

	local swing = Section(L["Swing Bar"], 4, L["Shows a bar with the time until your next weapon swing or shot."], function(info) return db()[info[#info]] end, function(info, value) db()[info[#info]] = value Update() end)
	page.args.swingBar = swing
	swing.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.private.enhanced.swingBar and db().enable end, function(_, value)
		db().enable = value

		if value and not SB.Initialized then
			E.private.enhanced.swingBar = true
			ReloadPrivate()
		else
			Update()
		end
	end, function() return not E.private.unitframe.enable end)
	swing.args.testSingle = ACH:Execute(L["Show Swing Bar"], nil, 2, function() Test('Twohand') end, nil, nil, nil, nil, nil, disabled)
	swing.args.testDual = ACH:Execute(L["Show Swing Bar (Dual Wield)"], nil, 3, function() Test('Mainhand', 'Offhand') end, nil, nil, nil, nil, nil, disabled)
	swing.args.restore = ACH:Execute(L["Restore Defaults"], nil, 4, function() E:CopyTable(db(), P.unitframe.units.player.swingbar) E:ResetMovers(L["Player SwingBar"]) Update() end, nil, nil, nil, nil, nil, disabled)

	local bar = InlineGroup(L["Bar"], 5, nil, nil, disabled)
	swing.args.bar = bar
	bar.args.width = ACH:Range(L["Width"], nil, 1, {min = 5, max = 1200, step = 1})
	bar.args.height = ACH:Range(L["Height"], nil, 2, {min = 5, max = 600, step = 1})
	bar.args.spacing = ACH:Range(L["Spacing"], nil, 3, {min = 0, max = 20, step = 1})
	bar.args.spark = ACH:Toggle(L["Spark"], nil, 4)
	bar.args.verticalOrientation = ACH:Toggle(L["Vertical Fill Direction"], nil, 5)
	bar.args.color = BarColor(L["COLOR"], 6, function() return db().color end, function() return P.unitframe.units.player.swingbar.color end)
	bar.args.backdropColor = BarColor(L["Backdrop Color"], 7, function() return db().backdropColor end, function() return P.unitframe.units.player.swingbar.backdropColor end)

	local text = InlineGroup(L["Text"], 6, function(info) return db().text[info[#info]] end, function(info, value) db().text[info[#info]] = value Update() end, textDisabled)
	swing.args.textGroup = text
	text.args.enable = ACH:Toggle(L["Enable"], nil, 1, nil, nil, 'full', nil, nil, disabled)
	text.args.position = ACH:Select(L["Text Position"], nil, 2, ALL_POINTS)
	text.args.xOffset = ACH:Range(L["X-Offset"], nil, 3, {min = -300, max = 300, step = 1})
	text.args.yOffset = ACH:Range(L["Y-Offset"], nil, 4, {min = -300, max = 300, step = 1})
	text.args.color = BarColor(L["Text Color"], 5, function() return db().text.color end, function() return P.unitframe.units.player.swingbar.text.color end)
	text.args.font = ACH:SharedMediaFont(L["Font"], nil, 6)
	text.args.fontSize = ACH:Range(L["Font Size"], nil, 7, fontSize)
	text.args.fontOutline = ACH:FontFlags(L["Font Outline"], nil, 8)
end

local function UnitFrameOptions()
	local page = Page(L["UnitFrames"], 7, 'b8e994', 'INV_Misc_Head_Dragon_01')

	local function DetachedPortrait(unit, order)
		local function disabled()
			local portrait = E.db.unitframe.units[unit].portrait
			return not portrait.enable or portrait.overlay
		end

		local group = InlineGroup(L["Detached Portrait"], order, function(info) return E.db.enhanced.unitframe.detachPortrait[unit][info[#info]] end, function(info, value) E.db.enhanced.unitframe.detachPortrait[unit][info[#info]] = value E:GetModule('UnitFrames'):CreateAndUpdateUF(unit) end, disabled)
		group.args.enable = ACH:Toggle(L["Detach From Frame"], nil, 1, nil, nil, 'full', nil, function(_, value) E.db.enhanced.unitframe.detachPortrait[unit].enable = value E:GetModule('Enhanced_DetachedPortrait'):ToggleState(unit) end)
		group.args.width = ACH:Range(L["Detached Width"], nil, 2, detachedSize)
		group.args.height = ACH:Range(L["Detached Height"], nil, 3, detachedSize)

		return group
	end

	-- Portrait HD Fix
	local function fixDisabled() return not E.db.enhanced.unitframe.portraitHDModelFix.enable end
	local fix = Section(L["Portrait HD Fix"], 1, L["Corrects the camera of 3D portraits which show the wrong part of a model when HD patches are used."], function(info) return E.db.enhanced.unitframe.portraitHDModelFix[info[#info]] end, function(info, value) E.db.enhanced.unitframe.portraitHDModelFix[info[#info]] = value end)
	page.args.portraitHDModelFix = fix
	fix.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', nil, function(_, value) E.db.enhanced.unitframe.portraitHDModelFix.enable = value E:GetModule('Enhanced_PortraitHDModelFix'):ToggleState() end)
	fix.args.debug = ACH:Toggle(L["Debug"], L["Print to chat model names of units with enabled 3D portraits."], 2, nil, nil, nil, nil, nil, fixDisabled)
	fix.args.modelsToFix = ACH:Input(L["Models to fix"], L["List of models with broken portrait camera. Separate each model name with a ';' symbol."], 3, true, 'full', nil, function(_, value) E.db.enhanced.unitframe.portraitHDModelFix.modelsToFix = value E:GetModule('Enhanced_PortraitHDModelFix'):UpdatePortraits() end, fixDisabled)

	-- Player
	local player = Section(L["Player"], 2, L["Separates the portrait from the unit frame, so it can be moved and sized on its own."])
	page.args.player = player
	player.args.detachPortrait = DetachedPortrait('player', 1)

	-- Target
	local target = Section(L["Target"], 3, L["Separates the portrait from the unit frame and shows the class of your target as an icon."])
	page.args.target = target
	target.args.detachPortrait = DetachedPortrait('target', 1)

	local function iconDisabled() return not E.db.enhanced.unitframe.units.target.classicon.enable end
	local classIcon = InlineGroup(L["Class Icons"], 2, function(info) return E.db.enhanced.unitframe.units.target.classicon[info[#info]] end, function(info, value) E.db.enhanced.unitframe.units.target.classicon[info[#info]] = value E:GetModule('Enhanced_TargetClass'):ToggleSettings() end, iconDisabled)
	target.args.classIcon = classIcon
	classIcon.args.enable = ACH:Toggle(ENABLE, L["Show class icon for units."], 1, nil, nil, 'full', nil, nil, false)
	classIcon.args.size = ACH:Range(L["Size"], L["Size of the indicator icon."], 2, {min = 16, max = 40, step = 1})
	classIcon.args.xOffset = ACH:Range(L["X-Offset"], nil, 3, {min = -100, max = 100, step = 1})
	classIcon.args.yOffset = ACH:Range(L["Y-Offset"], nil, 4, {min = -80, max = 40, step = 1})

	-- Dragon Overlay
	local DO = GetModule('Enhanced_DragonOverlay')
	local function dragonDisabled() return not DO.Initialized end
	local dragon = Section(L["Dragon Overlay"], 5, L["Puts a dragon around the unit frames of elite, rare and boss enemies. It fits itself to the height of the frame."], function(info) return E.db.enhanced.dragonOverlay[info[#info]] end, function(info, value) E.db.enhanced.dragonOverlay[info[#info]] = value DO:UpdateSettings() end)
	page.args.dragonOverlay = dragon
	dragon.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.private.enhanced.dragonOverlay end, function(_, value) E.private.enhanced.dragonOverlay = value ReloadPrivate() end)
	dragon.args.design = ACH:Select(L["Design"], L["Only Classic and Modern have a dragon without wings."], 2, {Classic = L["Classic"], Modern = L["Modern"], Blurry = L["Blurry"], Round = L["Round"], Tiny = L["Tiny"], Wing = L["Wing"]}, nil, nil, nil, nil, dragonDisabled)
	dragon.args.side = ACH:Select(L["Side"], L["The dragon of your own frame is on the other side."], 3, {LEFT = L["Left"], RIGHT = L["Right"]}, nil, nil, nil, nil, dragonDisabled)
	dragon.args.layer = ACH:Select(L["Layer"], nil, 4, {ABOVE = L["Above Text"], BELOW = L["Below Text"], BEHIND = L["Behind Frame"]}, nil, nil, nil, nil, dragonDisabled)
	dragon.args.scale = ACH:Range(L["Scale"], nil, 5, {min = 0.5, max = 2, step = 0.01, isPercent = true}, nil, nil, nil, dragonDisabled)
	dragon.args.xOffset = ACH:Range(L["X-Offset"], nil, 6, {min = -100, max = 100, step = 1}, nil, nil, nil, dragonDisabled)
	dragon.args.yOffset = ACH:Range(L["Y-Offset"], nil, 7, {min = -100, max = 100, step = 1}, nil, nil, nil, dragonDisabled)
	dragon.args.units = ACH:MultiSelect(L["Unit Frames"], nil, 8, {target = L["Target"], focus = L["Focus"], boss = L["Boss"], player = L["Player"]}, nil, nil, function(_, key) return E.db.enhanced.dragonOverlay.units[key] end, function(_, key, value) E.db.enhanced.dragonOverlay.units[key] = value DO:UpdateSettings() end, dragonDisabled)

	for index, data in ipairs({{'elite', L["Elite"]}, {'rareelite', L["Rare Elite"]}, {'rare', L["Rare"]}, {'worldboss', L["Boss"]}, {'player', L["Player"]}}) do
		local key, name = unpack(data)
		local group = InlineGroup(name, 10 + index, nil, nil, dragonDisabled)
		dragon.args[key] = group
		group.args.style = ACH:Select(L["Style"], nil, 1, {NONE = L["None"], DRAGON = L["Dragon"], WINGED = L["Winged Dragon"]}, nil, nil, function() return E.db.enhanced.dragonOverlay[key].style end, function(_, value) E.db.enhanced.dragonOverlay[key].style = value DO:UpdateSettings() end)
		group.args.color = ACH:Color(L["COLOR"], nil, 2, nil, nil, ColorGetter(function() return E.db.enhanced.dragonOverlay[key].color end, function() return P.enhanced.dragonOverlay[key].color end), function(_, r, g, b)
			local color = E.db.enhanced.dragonOverlay[key].color
			color.r, color.g, color.b = r, g, b
			DO:UpdateSettings()
		end)
	end

	SwingBarOptions(page)

	return page
end

local function NamePlatesOptions()
	local ENP = E:GetModule('Enhanced_NamePlates')
	local page = Page(L["NamePlates"], 8, 'f8c291', 'INV_Misc_Spyglass_03')

	local function get(info) return E.db.enhanced.nameplates[info[#info]] end
	local function set(info, value)
		E.db.enhanced.nameplates[info[#info]] = value
		ENP:UpdateAllSettings()
		E:GetModule('NamePlates'):ConfigureAll()
	end

	local general = Section(L["General"], 1, L["Remembers what the nameplates can't know by themselves and shows chat messages above them."], get, set)
	page.args.general = general
	general.args.classCache = ACH:Toggle(L["Cache Unit Class"], L["Remember the class of friendly players between sessions."], 1)
	general.args.rememberTitles = ACH:Toggle(L["Cache Unit Guilds / NPC Titles"], L["Remember guilds and NPC titles between sessions. How they look is set at the title of each unit in the nameplate options of ElvUI."], 2)
	general.args.chatBubbles = ACH:Toggle(L["Chat Bubbles"], nil, 3)

	local scaling = Section(L["Scaling"], 2, L["Changes how a nameplate grows and shrinks, for example when you target it."], get, function(info, value) E.db.enhanced.nameplates[info[#info]] = value ENP:SmoothScale() end)
	page.args.scaling = scaling
	scaling.args.smoothScale = ACH:Toggle(L["Smooth Scaling"], L["Smoothly change the size of a nameplate when its scale changes."], 1)
	scaling.args.keepTextSize = ACH:Toggle(L["Don't Scale Text"], L["Keep the size of the texts when the scale of a nameplate changes."], 2)
	scaling.args.keepCastBarSize = ACH:Toggle(L["Don't Scale Castbar"], L["Keep the size of the castbar when the scale of a nameplate changes."], 3)
	scaling.args.keepAuraSize = ACH:Toggle(L["Don't Scale Auras"], L["Keep the size of the buffs and debuffs when the scale of a nameplate changes."], 4)

	return page
end

local function TooltipOptions()
	local TI = E:GetModule('Enhanced_TooltipIcon')
	local PI = E:GetModule('Enhanced_ProgressionInfo')
	local page = Page(L["Tooltip"], 9, 'a29bfe', 'INV_Scroll_03')

	-- Tooltip Icon
	local function iconDisabled() return not E.db.enhanced.tooltip.tooltipIcon.enable end
	local icon = Section(L["Tooltip Icon"], 1, L["Show/Hides an Icon for Spells and Items on the Tooltip."], function(info) return E.db.enhanced.tooltip.tooltipIcon[info[#info]] end)
	page.args.tooltipIcon = icon
	icon.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', nil, function(_, value)
		E.db.enhanced.tooltip.tooltipIcon.enable = value
		TI:ToggleItemsState()
		TI:ToggleSpellsState()
		TI:ToggleAchievementsState()
	end)
	icon.args.tooltipIconSpells = ACH:Toggle(SPELLS, L["Show/Hides an Icon for Spells on the Tooltip."], 2, nil, nil, nil, nil, function(_, value) E.db.enhanced.tooltip.tooltipIcon.tooltipIconSpells = value TI:ToggleSpellsState() end, iconDisabled)
	icon.args.tooltipIconItems = ACH:Toggle(ITEMS, L["Show/Hides an Icon for Items on the Tooltip."], 3, nil, nil, nil, nil, function(_, value) E.db.enhanced.tooltip.tooltipIcon.tooltipIconItems = value TI:ToggleItemsState() end, iconDisabled)
	icon.args.tooltipIconAchievements = ACH:Toggle(ACHIEVEMENTS, L["Show/Hides an Icon for Achievements on the Tooltip."], 4, nil, nil, nil, nil, function(_, value) E.db.enhanced.tooltip.tooltipIcon.tooltipIconAchievements = value TI:ToggleAchievementsState() end, iconDisabled)

	-- Mouseover Auras
	local MA = GetModule('Enhanced_MouseoverAuras')
	local function aurasDisabled() return not MA.Initialized end
	local auras = Section(L["Mouseover Auras"], 3, L["Shows your own buffs and debuffs of the unit below your mouse next to the cursor."], function(info) return E.db.enhanced.mouseoverAuras[info[#info]] end, function(info, value) E.db.enhanced.mouseoverAuras[info[#info]] = value end)
	page.args.mouseoverAuras = auras
	auras.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.private.enhanced.mouseoverAuras end, function(_, value) E.private.enhanced.mouseoverAuras = value ReloadPrivate() end)
	auras.args.buffs = ACH:Toggle(L["Buffs"], nil, 2, nil, nil, nil, nil, nil, aurasDisabled)
	auras.args.debuffs = ACH:Toggle(L["Debuffs"], nil, 3, nil, nil, nil, nil, nil, aurasDisabled)
	auras.args.size = ACH:Range(L["Icon Size"], nil, 4, {min = 12, max = 60, step = 1}, nil, nil, nil, aurasDisabled)
	auras.args.spacing = ACH:Range(L["Spacing"], nil, 5, {min = 0, max = 20, step = 1}, nil, nil, nil, aurasDisabled)
	auras.args.maxIcons = ACH:Range(L["Max Icons"], nil, 6, {min = 1, max = 20, step = 1}, nil, nil, nil, aurasDisabled)
	auras.args.xOffset = ACH:Range(L["X-Offset"], nil, 7, {min = -100, max = 100, step = 1}, nil, nil, nil, aurasDisabled)
	auras.args.yOffset = ACH:Range(L["Y-Offset"], nil, 8, {min = -100, max = 100, step = 1}, nil, nil, nil, aurasDisabled)

	-- Progress Info
	local function progressDisabled() return not E.db.enhanced.tooltip.progressInfo.enable end
	local progress = Section(L["Progress Info"], 2, L["Shows the raid progress of a player on the tooltip."], function(info) return E.db.enhanced.tooltip.progressInfo[info[#info]] end, function(info, value) E.db.enhanced.tooltip.progressInfo[info[#info]] = value end)
	page.args.progressInfo = progress
	progress.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', nil, function(_, value) E.db.enhanced.tooltip.progressInfo.enable = value PI:ToggleState() end)
	progress.args.checkAchievements = ACH:Toggle(L["Check Achievements"], L["Check achievement completion instead of boss kill stats.\nSome servers log incorrect boss kill statistics, this is an alternative way to get player progress."], 2, nil, nil, nil, nil, nil, progressDisabled)
	progress.args.checkPlayer = ACH:Toggle(L["Check Player"], nil, 3, nil, nil, nil, nil, nil, progressDisabled)
	progress.args.modifier = ACH:Select(L["Visibility"], nil, 4, {ALL = ALWAYS, SHIFT = SHIFT_KEY, ALT = ALT_KEY, CTRL = CTRL_KEY}, nil, nil, nil, function(_, value) E.db.enhanced.tooltip.progressInfo.modifier = value PI:UpdateModifier() end, progressDisabled)

	local tiers = InlineGroup(L["Tiers"], 5, function(info) return E.db.enhanced.tooltip.progressInfo.tiers[info[#info]] end, function(info, value) E.db.enhanced.tooltip.progressInfo.tiers[info[#info]] = value PI:UpdateSettings() end, progressDisabled)
	progress.args.tiers = tiers
	tiers.args.RS = ACH:Toggle(L["Ruby Sanctum"], nil, 1)
	tiers.args.ICC = ACH:Toggle(L["Icecrown Citadel"], nil, 2)
	tiers.args.ToC = ACH:Toggle(L["Trial of the Crusader"], nil, 3)
	tiers.args.Ulduar = ACH:Toggle(L["Ulduar"], nil, 4)

	return page
end

local function BlizzardOptions()
	local B = E:GetModule('Enhanced_Blizzard')
	local CHAR = GetModule('Enhanced_CharacterFrame')
	local page = Page(L["BlizzUI Improvements"], 10, 'e58eff', 'INV_Shirt_White_01')

	-- Character Frame
	local function characterDisabled() return not E.private.enhanced.character.enable end
	local character = Section(L["Character Frame"], 1, L["Replaces the character screen with the one of later expansions, with its stats on the side."], function(info) return E.private.enhanced.character[info[#info]] end, function(info, value) E.private.enhanced.character[info[#info]] = value ReloadPrivate() end)
	page.args.characterFrame = character
	character.args.enable = ACH:Toggle(L["Enhanced Character Frame"], format('%s (%s)', L["Enable/Disable the display of the Cata+ character frame stats panel"], L["Disabled if WotLK HD client interface enabled"]), 1, nil, nil, nil, nil, nil, function() return E:IsHDPatch() end)
	character.args.modelFrames = ACH:Toggle(L["Enhanced Model Frames"], nil, 2)
	character.args.animations = ACH:Toggle(L["Smooth Animations"], nil, 3, nil, nil, nil, function() return E.db.enhanced.character.animations end, function(_, value) E.db.enhanced.character.animations = value ReloadPrivate() end, characterDisabled)

	local backgrounds = InlineGroup(L["Paperdoll Backgrounds"], 4, function(info) return E.db.enhanced.character[info[#info]] end, nil, characterDisabled)
	character.args.paperdollBackgrounds = backgrounds
	for index, data in ipairs({
		{'characterBackground', 'desaturateCharacter', L["Character Background"], 'UpdateCharacterModelFrame'},
		{'petBackground', 'desaturatePet', L["Pet Background"], 'UpdatePetModelFrame'},
		{'inspectBackground', 'desaturateInspect', L["Inspect Background"], 'UpdateInspectModelFrame'},
		{'companionBackground', 'desaturateCompanion', L["Companion Background"], 'UpdateCompanionModelFrame'}
	}) do
		local background, desaturate, name, update = unpack(data)
		local order = index * 3
		local function set(info, value) E.db.enhanced.character[info[#info]] = value CHAR[update](CHAR) end

		backgrounds.args[background] = ACH:Toggle(name, nil, order, nil, nil, nil, nil, set)
		backgrounds.args[desaturate] = ACH:Toggle(L["Desaturate"], nil, order + 1, nil, nil, nil, nil, set, function() return characterDisabled() or not E.db.enhanced.character[background] end)
		backgrounds.args['spacer'..index] = ACH:Spacer(order + 2, 'full')
	end

	-- Dressing Room
	local dressing = Section(L["Dressing Room"], 2, L["Makes the dressing room bigger and adds a button to undress the model."], function(info) return E.db.enhanced.blizzard.dressUpFrame[info[#info]] end)
	page.args.dressingRoom = dressing
	dressing.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', nil, function(_, value) E.db.enhanced.blizzard.dressUpFrame.enable = value ReloadPrivate() end)
	dressing.args.multiplier = ACH:Range(L["Scale"], nil, 2, {min = 1, max = 2, step = 0.01, isPercent = true}, nil, nil, function(_, value) E.db.enhanced.blizzard.dressUpFrame.multiplier = value B:UpdateDressUpFrame() end, function() return not E.db.enhanced.blizzard.dressUpFrame.enable end)
	dressing.args.undressButton = ACH:Toggle(L["Undress Button"], L["Add button to Dressing Room frame with ability to undress model."], 3, nil, nil, nil, function() return E.db.enhanced.general.undressButton end, function(_, value) E.db.enhanced.general.undressButton = value E:GetModule('Enhanced_UndressButtons'):ToggleState() end)

	-- Error Frame
	local function errorDisabled() return not E.db.enhanced.blizzard.errorFrame.enable end
	local errorFrame = Section(L["Error Frame"], 3, L["Changes the size of the frame with the red error messages and lets you move it. The font is set in the font options of ElvUI."], function(info) return E.db.enhanced.blizzard.errorFrame[info[#info]] end, function(info, value) E.db.enhanced.blizzard.errorFrame[info[#info]] = value B:ErrorFrameSize() end)
	page.args.errorFrame = errorFrame
	errorFrame.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', nil, function(_, value) E.db.enhanced.blizzard.errorFrame.enable = value B:ErrorFrameToggle() end)
	errorFrame.args.width = ACH:Range(L["Width"], L["Set the width of Error Frame. Too narrow frame may cause messages to be split in several lines"], 2, {min = 100, max = 1000, step = 1}, nil, nil, nil, errorDisabled)
	errorFrame.args.height = ACH:Range(L["Height"], L["Set the height of Error Frame. Higher frame can show more lines at once."], 3, {min = 30, max = 300, step = 1}, nil, nil, nil, errorDisabled)
	errorFrame.args.elvui = ACH:Execute(L["Options of ElvUI"], nil, 4, function() E.Libs.AceConfigDialog:SelectGroup('ElvUI', 'general', 'fonts') end)

	-- Achievements
	local achievements = Section(ACHIEVEMENTS, 4, L["Fills the bars of the achievement window with an animation."])
	page.args.achievements = achievements
	achievements.args.animatedAchievementBars = ACH:Toggle(L["Animated Achievement Bars"], nil, 1, nil, nil, nil, function() return E.private.enhanced.animatedAchievementBars end, function(_, value) E.private.enhanced.animatedAchievementBars = value ReloadPrivate() end)

	-- Lua Errors
	local luaErrors = Section(L["Lua Errors"], 5, L["The window with the lua errors like retail: a reload button, arrows to switch between the errors, and long errors are not cut off."])
	page.args.luaErrors = luaErrors
	luaErrors.args.luaErrors = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.global.enhanced.luaErrors end, function(_, value) E.global.enhanced.luaErrors = value ReloadGlobal() end)

	-- Event Log
	local eventLog = Section(L["Event Log"], 6, L["Replaces the window of /etrace with the event log of retail: search, filters, pause, marks and a window you can resize."])
	page.args.eventLog = eventLog
	eventLog.args.eventLog = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.global.enhanced.eventLog end, function(_, value) E.global.enhanced.eventLog = value ReloadGlobal() end)
	eventLog.args.open = ACH:Execute(L["Open"], nil, 2, function() local log = B.EventLog if log then log:Show() end end, nil, nil, nil, nil, nil, function() return not B.EventLog end)

	-- Frame Stack
	local frameStack = Section(L["Frame Stack"], 7, L["Upgrades /fstack like retail: ALT picks the next frame, SHIFT shows its textures and CTRL opens a window with everything about it. That window also opens with /tinspect."])
	page.args.frameStack = frameStack
	frameStack.args.frameStack = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.global.enhanced.frameStack end, function(_, value) E.global.enhanced.frameStack = value ReloadGlobal() end)
	frameStack.args.open = ACH:Execute(L["Open"], nil, 2, function() FrameStackTooltip_Toggle() end, nil, nil, nil, nil, nil, function() return not B.FrameStack end)

	-- Movable Frames
	local MF = GetModule('Enhanced_MovableFrames')
	local function movableDisabled() return not MF.Initialized end
	local movable = Section(L["Movable Windows"], 8, L["Lets you drag the windows of the game with the left mouse button. The world map is moved by ElvUI."])
	page.args.movableFrames = movable
	movable.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.private.enhanced.movableFrames end, function(_, value) E.private.enhanced.movableFrames = value ReloadPrivate() end)
	movable.args.save = ACH:Toggle(L["Remember Positions"], L["Otherwise the windows are back at their place after a reload."], 2, nil, nil, nil, function() return E.db.enhanced.movableFrames.save end, function(_, value) E.db.enhanced.movableFrames.save = value end, movableDisabled)
	movable.args.reset = ACH:Execute(L["Reset Positions"], nil, 3, function() MF:Reset() end, nil, nil, nil, nil, nil, movableDisabled)

	-- Level Up
	if not EE:IsStandalone('NewLevelFrame') then -- the old addon still does it
		local LU = GetModule('Enhanced_LevelUp')
		local function levelDisabled() return not LU.Initialized end
		local level = Section(L["Level Up"], 9, L["Shows a banner with your new level and what you got when you level up. Move it with /moveui."], function(info) return E.db.enhanced.levelUp[info[#info]] end, function(info, value) E.db.enhanced.levelUp[info[#info]] = value LU:UpdateSettings() end)
		page.args.levelUp = level
		level.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.private.enhanced.levelUp end, function(_, value) E.private.enhanced.levelUp = value ReloadPrivate() end)
		level.args.test = ACH:Execute(L["Test"], nil, 2, function() LU:Test() end, nil, nil, nil, nil, nil, levelDisabled)
		level.args.talents = ACH:Toggle(L["Talent Points"], nil, 3, nil, nil, nil, nil, nil, levelDisabled)
		level.args.stats = ACH:Toggle(L["Stats"], L["Health, mana and the other stats you got."], 4, nil, nil, nil, nil, nil, levelDisabled)
		level.args.screenshot = ACH:Toggle(L["Take a Screenshot"], nil, 5, nil, nil, nil, nil, nil, levelDisabled)
		level.args.scale = ACH:Range(L["Scale"], nil, 6, {min = 0.5, max = 2, step = 0.01, isPercent = true}, nil, nil, nil, levelDisabled)
		level.args.duration = ACH:Range(L["Duration"], nil, 7, {min = 2, max = 15, step = 1}, nil, nil, nil, levelDisabled)
		level.args.font = ACH:SharedMediaFont(L["Font"], nil, 8, nil, nil, nil, levelDisabled)
		level.args.fontOutline = ACH:FontFlags(L["Font Outline"], nil, 9, nil, nil, nil, levelDisabled)
		level.args.classColor = ACH:Toggle(L["Class Color"], nil, 10, nil, nil, nil, nil, nil, levelDisabled)
		level.args.color = ACH:Color(L["COLOR"], nil, 11, nil, nil, ColorGetter(function() return E.db.enhanced.levelUp.color end, function() return P.enhanced.levelUp.color end), function(_, r, g, b)
			local color = E.db.enhanced.levelUp.color
			color.r, color.g, color.b = r, g, b
			LU:UpdateSettings()
		end, function() return levelDisabled() or E.db.enhanced.levelUp.classColor end)
	end

	-- Smooth Scrolling
	local scrolling = Section(L["Smooth Scrolling"], 10, L["Lists and pages glide when you use the mouse wheel. Lists that only show whole rows, like the auction house, stay as they are."])
	page.args.smoothScrolling = scrolling
	scrolling.args.smoothScrolling = ACH:Toggle(ENABLE, nil, 1, nil, nil, 'full', function() return E.private.enhanced.smoothScrolling end, function(_, value) E.private.enhanced.smoothScrolling = value ReloadPrivate() end)

	return page
end

local function MiscOptions()
	local M = E:GetModule('Enhanced_Misc')
	local page = Page(L["Miscellaneous"], 11, 'cad3c8', 'INV_Misc_Wrench_01')

	local general = Section(L["General"], 1, L["Everything that does not fit anywhere else."], function(info) return E.db.enhanced.general[info[#info]] end)
	page.args.general = general
	general.args.pvpAutoRelease = ACH:Toggle(L["PvP Autorelease"], L["Automatically release body when killed inside a battleground."], 1, nil, nil, nil, nil, function(_, value) E.db.enhanced.general.pvpAutoRelease = value M:AutoRelease() end)
	general.args.moverTransparancy = ACH:Range(L["Mover Transparency"], L["Changes the transparency of all the movers."], 2, {min = 0, max = 1, step = 0.01, isPercent = true}, nil, nil, function(_, value) E.db.enhanced.general.moverTransparancy = value M:UpdateMoverTransparancy() end)

	if EE:NeedsRestart() then return page end

	local PC = E:GetModule('Enhanced_ProfileConverter')
	local converter = Section(L["Profile Converter"], 2, L["Converts an exported profile from Wago, TukUI or another player to a different ElvUI version, in both directions. Settings which were renamed or have different defaults are converted too."])
	page.args.profileConverter = converter
	converter.args.source = ACH:Select(L["Convert from"], L["Automatic finds the version by the settings in the profile. Choose it yourself if the result does not look right."], 1, {AUTO = L["Automatic"], ELVUI = PC.Versions.ELVUI, RETAIL = PC.Versions.RETAIL, CLASSIC = PC.Versions.CLASSIC, OLD = PC.Versions.OLD}, nil, 'double', function() return PC.source end, function(_, value) PC:SetSource(value) end)
	converter.args.target = ACH:Select(L["Convert to"], nil, 2, PC.Versions, nil, 'double', function() return PC.target end, function(_, value) PC:SetTarget(value) end)
	converter.args.reset = ACH:Execute(L["Clear"], nil, 3, function() PC:Convert() end)
	converter.args.status = ACH:Description(function() return PC:GetStatus() end, 4, 'medium')
	converter.args.text = ACH:Input('', nil, 5, 20, 'full', function() return PC:GetText() end, function(_, value) PC:Convert(value) end)

	return page
end

local function InformationOptions()
	local page = Page(L["Information"], 12, 'ffffff', 'INV_Misc_Book_09')

	local about = Section(L["Information"], 1, format('%s %s', L["Version"], EE.version or GetAddOnMetadata('ElvUI_Enhanced', 'Version')))
	page.args.about = about
	about.args.issues = ACH:Input(L["Ticket Tracker"], nil, 1, nil, 'full', function() return 'https://github.com/Crumdidlyumshis/ElvUI_Enhanced/issues' end)
	about.args.issues.focusSelect = true

	-- options which are part of ElvUI now
	local moved = Section(L["Moved to ElvUI"], 2, L["ElvUI has these options by itself now. What you had set here was carried over."])
	page.args.moved = moved
	for index, data in ipairs({
		{L["Track Reputation"], 'general', 'general'},
		{L["Hide Zone Text"], 'general', 'blizzardImprovements', 'general'},
		{L["Error Font"], 'general', 'fonts'},
		{L["Guilds and NPC Titles"], 'nameplates'}
	}) do
		moved.args['option'..index] = ACH:Execute(data[1], nil, index, function() E.Libs.AceConfigDialog:SelectGroup('ElvUI', unpack(data, 2)) end)
	end

	return page
end

-- options which are new since the last release, the Whats New button of ElvUI looks for the icon
local whatsNew = {
	{'items', 'loot'},
	{'combat', 'auraReminder'},
	{'maps', 'minimapButtons', 'layout', 'strata'},
	{'maps', 'minimapButtons', 'layout', 'visibility'},
	{'quests', 'questSounds'},
	{'quests', 'watchframe', 'retail'},
	{'social', 'friendsList', 'statusBackground'},
	{'social', 'friendsList', 'showHighlight'},
	{'actionbars', 'cooldownBar'},
	{'actionbars', 'cooldownBar', 'tooltipAnchor'},
	{'actionbars', 'cooldownBar', 'test'},
	{'actionbars', 'microBar'},
	{'tooltip', 'mouseoverAuras'},
	{'blizzard', 'movableFrames'},
	{'blizzard', 'smoothScrolling'},
	{'blizzard', 'levelUp'},
	{'maps', 'trackingIcons'},
	{'unitframes', 'dragonOverlay'}
}

local function MarkNewOptions(options)
	if not E.NewSign then return end

	for _, path in ipairs(whatsNew) do
		local option = options
		for _, key in ipairs(path) do
			option = option and option.args and option.args[key]
		end

		if option then
			option.name = E.NewSign..option.name
		end
	end
end

-- keeps the switches of the profile for this character or the account, after any of the options is changed
local function SaveAfterSet(group)
	for _, option in pairs(group.args) do
		local set = option.set
		if type(set) == 'function' then
			option.set = function(...)
				set(...)
				EE:SaveSwitches()
			end
		end

		if option.args then
			SaveAfterSet(option)
		end
	end
end

function EE:GetOptions()
	local title = format('|cff1784d1E|cff3399d1l|cff4daed1v|cff66c3d1U|cff80d8d1I|r |cffffffff%s|r', L["Enhanced"])

	local options = ACH:Group(title, nil, 50, 'tree')
	E.Options.args.enhanced = options

	options.args.title = ACH:Description(title, 1, nil, nil, nil, nil, nil, 'full')
	options.args.title.dialogControl = 'Enhanced_Title'
	options.args.version = ACH:Header(format('%s %s', L["Version"], EE.version or ''), 2)
	options.args.accountWide = ACH:Toggle(L["Save settings account-wide"], L["When unchecked, the features you turn on here are only saved for this character. Colors, sizes and other options are saved in your ElvUI profile."], 3, nil, function(_, value)
		return value and L["All characters will use the features which are turned on for this character. Continue?"] or L["Each character will use its own features again. Continue?"]
	end, 'full', function() return E.global.enhanced.accountWide end, function(_, value) EE:SetAccountWide(value) ReloadGlobal() end)

	options.args.items = ItemOptions()
	options.args.combat = CombatOptions()
	options.args.maps = MapOptions()
	options.args.quests = QuestOptions()
	options.args.social = SocialOptions()
	options.args.actionbars = ActionbarOptions()
	options.args.unitframes = UnitFrameOptions()
	options.args.nameplates = NamePlatesOptions()
	options.args.tooltip = TooltipOptions()
	options.args.blizzard = BlizzardOptions()
	options.args.misc = MiscOptions()
	options.args.information = InformationOptions()

	SaveAfterSet(options)
	MarkNewOptions(options)
end
