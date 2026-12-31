local E, L, V, P, G = unpack(ElvUI)
local EE = E:GetModule("ElvUI_Enhanced")
local ACH = E.Libs.ACH

local format = string.format
local ipairs, unpack = ipairs, unpack
local GetAddOnMetadata = GetAddOnMetadata

local ENABLE = format("|cff40c057%s|r", L["Enable"])
local ICON_COORDS = {0.08, 0.92, 0.08, 0.92}

local TEXT_POINTS = {
	TOP = "TOP",
	TOPLEFT = "TOPLEFT",
	TOPRIGHT = "TOPRIGHT",
	BOTTOM = "BOTTOM",
	BOTTOMLEFT = "BOTTOMLEFT",
	BOTTOMRIGHT = "BOTTOMRIGHT"
}

local ALL_POINTS = {
	TOPLEFT = "TOPLEFT",
	LEFT = "LEFT",
	BOTTOMLEFT = "BOTTOMLEFT",
	RIGHT = "RIGHT",
	TOPRIGHT = "TOPRIGHT",
	BOTTOMRIGHT = "BOTTOMRIGHT",
	CENTER = "CENTER",
	TOP = "TOP",
	BOTTOM = "BOTTOM"
}

local offset = {min = -50, max = 50, step = 1}
local fontSize = {min = 6, max = 36, step = 1}
local detachedSize = {min = 10, max = 600, step = 1}

do -- the title on top, a label with big centered text
	local AceGUI = E.Libs.AceGUI
	local font = CreateFont("ElvUI_EnhancedTitleFont")

	AceGUI:RegisterWidgetType("Enhanced_Title", function()
		local widget = AceGUI.WidgetRegistry.Label()
		widget.type = "Enhanced_Title"

		local OnAcquire, SetFontObject = widget.OnAcquire, widget.SetFontObject
		widget.OnAcquire = function(self)
			E:SetFont(font, E.media.normFont, 40, "SHADOW")

			OnAcquire(self)
			self:SetJustifyH("CENTER")
		end
		widget.SetFontObject = function(self)
			SetFontObject(self, font)
		end

		return widget
	end, 1)
end

local function InlineGroup(name, order, get, set, disabled)
	local group = ACH:Group(name, nil, order, nil, get, set, disabled)
	group.inline = true

	return group
end

-- an entry of the list on the left
local function Page(name, order, color, icon)
	local page = ACH:Group(format("|cff%s%s|r", color, name), nil, order, "tab")
	page.icon = [[Interface\Icons\]]..icon
	page.iconCoords = ICON_COORDS

	return page
end

-- a tab of a page, starts with a box that explains it
local function Section(name, order, desc, get, set, disabled)
	local section = ACH:Group(name, nil, order, nil, get, set, disabled)
	section.args.desc = InlineGroup(L["Description"], 0)
	section.args.desc.args.text = ACH:Description(desc, 1, "medium")

	return section
end

local function ColorGetter(getColors, getDefaults, hasAlpha)
	return function()
		local t, d = getColors(), getDefaults()
		return t.r, t.g, t.b, hasAlpha and t.a or 1, d.r, d.g, d.b, hasAlpha and d.a or 1
	end
end

local function ReloadPrivate()
	E:StaticPopup_Show("PRIVATE_RL")
end

local function ItemOptions()
	local M = E:GetModule("Enhanced_Misc")
	local EI = E:GetModule("Enhanced_EquipmentInfo")
	local page = Page(L["Items"], 1, "f6b93b", "INV_Misc_Bag_08")

	local general = Section(L["General"], 1, L["Small helpers for merchants, trainers and the mailbox."], function(info) return E.db.enhanced.general[info[#info]] end)
	page.args.general = general
	general.args.alreadyKnown = ACH:Toggle(L["Already Known"], L["Change color of item icons which already known."], 1, nil, nil, nil, nil, function(_, value) E.db.enhanced.general.alreadyKnown = value E:GetModule("Enhanced_AlreadyKnown"):ToggleState() end)
	general.args.altBuyMaxStack = ACH:Toggle(L["Alt-Click Merchant"], L["Holding Alt key while buying something from vendor will now buy an entire stack."], 2, nil, nil, nil, nil, function(_, value) E.db.enhanced.general.altBuyMaxStack = value M:BuyStackToggle() end)
	general.args.trainAllSkills = ACH:Toggle(L["Train All Button"], L["Add button to Trainer frame with ability to train all available skills in one click."], 3, nil, nil, nil, nil, function(_, value) E.db.enhanced.general.trainAllSkills = value E:GetModule("Enhanced_TrainAll"):ToggleState() end)
	general.args.takeAllMail = ACH:Toggle(L["Take All Mail"], L["Add buttons to the mailbox which take all items or only the money."], 4, nil, nil, nil, function() return E.db.enhanced.blizzard.takeAllMail end, function(_, value)
		E.db.enhanced.blizzard.takeAllMail = value

		local TAM = E:GetModule("Enhanced_TakeAllMail")
		if value and not TAM.initialized then
			TAM:Initialize()
		elseif not value then
			E:StaticPopup_Show("CONFIG_RL")
		end
	end)

	local function disabled() return not E.db.enhanced.equipment.enable end
	local function SetPosition(which)
		return function(info, value) E.db.enhanced.equipment[which][info[#info]] = value EI:UpdateTextSettings() end
	end

	local equipment = Section(L["Equipment Info"], 2, L["Shows the durability and the item level on the slots of the character screen."])
	page.args.equipment = equipment
	equipment.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, "full", function() return E.db.enhanced.equipment.enable end, function(_, value) E.db.enhanced.equipment.enable = value EI:ToggleState() end)

	local function durabilityDisabled() return disabled() or not E.db.enhanced.equipment.durability.enable end
	local durability = InlineGroup(DURABILITY, 2, function(info) return E.db.enhanced.equipment.durability[info[#info]] end, function(info, value) E.db.enhanced.equipment.durability[info[#info]] = value EI:UpdateText() end, durabilityDisabled)
	equipment.args.durability = durability
	durability.args.enable = ACH:Toggle(ENABLE, L["Enable/Disable the display of durability information on the character screen."], 1, nil, nil, nil, nil, nil, disabled)
	durability.args.onlydamaged = ACH:Toggle(L["Damaged Only"], L["Only show durability information for items that are damaged."], 2)
	durability.args.spacer = ACH:Spacer(3, "full")
	durability.args.position = ACH:Select(L["Position"], nil, 4, TEXT_POINTS, nil, nil, nil, SetPosition("durability"))
	durability.args.xOffset = ACH:Range(L["X-Offset"], nil, 5, offset, nil, nil, SetPosition("durability"))
	durability.args.yOffset = ACH:Range(L["Y-Offset"], nil, 6, offset, nil, nil, SetPosition("durability"))

	local function itemLevelDisabled() return disabled() or not E.db.enhanced.equipment.itemlevel.enable end
	local itemlevel = InlineGroup(L["Item Level"], 3, function(info) return E.db.enhanced.equipment.itemlevel[info[#info]] end, function(info, value) E.db.enhanced.equipment.itemlevel[info[#info]] = value EI:UpdateText() end, itemLevelDisabled)
	equipment.args.itemlevel = itemlevel
	itemlevel.args.info = ACH:Description(L["Only used while ElvUI does not show its own item levels, which need the Enhanced Character Frame."], 0, "medium")
	itemlevel.args.enable = ACH:Toggle(ENABLE, L["Enable/Disable the display of item levels on the character screen."], 1, nil, nil, nil, nil, nil, disabled)
	itemlevel.args.qualityColor = ACH:Toggle(L["Quality Color"], nil, 2)
	itemlevel.args.elvui = ACH:Execute(L["Options of ElvUI"], nil, 3, function() E.Libs.AceConfigDialog:SelectGroup("ElvUI", "general", "blizzardImprovements", "itemLevelInfo") end, nil, nil, nil, nil, nil, false)
	itemlevel.args.spacer = ACH:Spacer(4, "full")
	itemlevel.args.position = ACH:Select(L["Position"], nil, 5, TEXT_POINTS, nil, nil, nil, SetPosition("itemlevel"))
	itemlevel.args.xOffset = ACH:Range(L["X-Offset"], nil, 6, offset, nil, nil, SetPosition("itemlevel"))
	itemlevel.args.yOffset = ACH:Range(L["Y-Offset"], nil, 7, offset, nil, nil, SetPosition("itemlevel"))

	local font = InlineGroup(L["Font"], 4, function(info) return E.db.enhanced.equipment[info[#info]] end, function(info, value) E.db.enhanced.equipment[info[#info]] = value EI:UpdateTextSettings() end, disabled)
	equipment.args.fontGroup = font
	font.args.font = ACH:SharedMediaFont(L["Font"], nil, 1)
	font.args.fontSize = ACH:Range(L["Font Size"], nil, 2, fontSize)
	font.args.fontOutline = ACH:FontFlags(L["Font Outline"], nil, 3)

	return page
end

local function CombatOptions()
	local page = Page(L["Combat"], 2, "e55039", "Ability_DualWield")

	-- Lose Control
	local function loseDisabled() return not E.private.enhanced.loseControl.enable end
	local lose = Section(L["Lose Control"], 1, L["Shows a big icon with the time left while you are stunned, silenced or can't control your character."], function(info) return E.db.enhanced.loseControl[info[#info]] end, function(info, value) E.db.enhanced.loseControl[info[#info]] = value E:GetModule("Enhanced_LoseControl"):UpdateSettings() end)
	page.args.loseControl = lose
	lose.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, "full", function() return E.private.enhanced.loseControl.enable end, function(_, value) E.private.enhanced.loseControl.enable = value E:GetModule("Enhanced_LoseControl"):ToggleState() end)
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
	local interrupt = Section(L["Interrupt Tracker"], 2, L["Shows the cooldowns of the interrupts used by enemy players."], function(info) return E.db.enhanced.interruptTracker[info[#info]] end, function(info, value) E.db.enhanced.interruptTracker[info[#info]] = value E:GetModule("Enhanced_InterruptTracker"):UpdateAllIconsTimers() end)
	page.args.interruptTracker = interrupt
	interrupt.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, "full", function() return E.private.enhanced.interruptTracker.enable end, function(_, value) E.private.enhanced.interruptTracker.enable = value ReloadPrivate() end)
	interrupt.args.size = ACH:Range(L["Size"], nil, 2, {min = 10, max = 120, step = 1}, nil, nil, nil, interruptDisabled)

	local places = InlineGroup(L["Where to show"], 3, function(info) return E.private.enhanced.interruptTracker[info[#info]] end, function(info, value) E.private.enhanced.interruptTracker[info[#info]] = value E:GetModule("Enhanced_InterruptTracker"):UpdateState() end, interruptDisabled)
	interrupt.args.enableGroup = places
	places.args.everywhere = ACH:Toggle(L["Everywhere"], L["Show Everywhere"], 1)
	places.args.arena = ACH:Toggle(ARENA, L["Show on Arena."], 2, nil, nil, nil, nil, nil, placeDisabled)
	places.args.battleground = ACH:Toggle(BATTLEGROUND, L["Show on Battleground."], 3, nil, nil, nil, nil, nil, placeDisabled)

	local text = InlineGroup(L["Text"], 4, function(info) return E.db.enhanced.interruptTracker.text[info[#info]] end, function(info, value) E.db.enhanced.interruptTracker.text[info[#info]] = value E:GetModule("Enhanced_InterruptTracker"):UpdateAllIconsTimers() end, interruptDisabled)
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
	timer.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, "full", nil, function(_, value) E.db.enhanced.timerTracker.enable = value E:GetModule("Enhanced_TimerTracker"):ToggleState() end)
	timer.args.dbm = ACH:Toggle(L["Hook DBM"], nil, 2, nil, nil, nil, nil, function(_, value) E.db.enhanced.timerTracker.dbm = value E:GetModule("Enhanced_TimerTracker"):HookDBM() end, timerDisabled)
	timer.args.dbmTimerType = ACH:Select(L["DBM Timer Type"], nil, 3, {L["PvP"], L["Challenge Mode"], L["Player Countdown"]}, nil, nil, nil, function(_, value) E.db.enhanced.timerTracker.dbmTimerType = value end, function() return timerDisabled() or not E.db.enhanced.timerTracker.dbm end)

	-- Death Recap
	local death = Section(L["Death Recap"], 4, L["Shows the last hits you took after you died."])
	page.args.deathRecap = death
	death.args.deathRecap = ACH:Toggle(ENABLE, nil, 1, nil, nil, "full", function() return E.private.enhanced.deathRecap end, function(_, value) E.private.enhanced.deathRecap = value ReloadPrivate() end)

	return page
end

local function MapOptions()
	local MFC = E:GetModule("Enhanced_FogClear")
	local ML = E:GetModule("Enhanced_MinimapLocation")
	local MBG = E:GetModule("Enhanced_MinimapButtonGrabber")
	local page = Page(L["Maps"], 3, "78e08f", "INV_Misc_Map_01")

	-- Fog of War
	local fog = Section(L["Fog of War"], 1, L["Shows the areas of the world map which you have not discovered yet."])
	page.args.fogClear = fog
	fog.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, "full", function() return E.db.enhanced.map.fogClear.enable end, function(_, value) E.db.enhanced.map.fogClear.enable = value MFC:UpdateFog() end)
	fog.args.overlay = ACH:Color(L["Overlay Color"], nil, 2, true, nil, ColorGetter(function() return E.db.enhanced.map.fogClear.color end, function() return P.enhanced.map.fogClear.color end, true), function(_, r, g, b, a)
		local color = E.db.enhanced.map.fogClear.color
		color.r, color.g, color.b, color.a = r, g, b, a
		MFC:UpdateWorldMapOverlays()
	end, function() return not E.db.enhanced.map.fogClear.enable end)

	-- Minimap
	local function minimapDisabled() return not E.private.general.minimap.enable end
	local function locationDisabled() return minimapDisabled() or not (E.db.enhanced.minimap.location and E.db.general.minimap.locationText == "ABOVE") end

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
	location.args.locationText = ACH:Select(L["Location Text"], locationText.desc, 2, locationText.values, nil, nil, function() return E.db.general.minimap.locationText end, function(_, value) E.db.general.minimap.locationText = value E:GetModule("Minimap"):UpdateSettings() E:GetModule("Minimap"):Update_ZoneText() end)
	location.args.showlocationdigits = ACH:Toggle(L["Show Location Digits"], L["Toggle Location Digits."], 3, nil, nil, nil, nil, nil, locationDisabled)
	location.args.locationdigits = ACH:Range(L["Location Digits"], L["Number of digits for map location."], 4, {min = 0, max = 2, step = 1}, nil, nil, function(_, value) E.db.enhanced.minimap.locationdigits = value E:GetModule("Minimap"):UpdateSettings() end, function() return locationDisabled() or not E.db.enhanced.minimap.showlocationdigits end)

	local combatHide = InlineGroup(L["Combat Hide"], 2)
	minimap.args.combatHide = combatHide
	combatHide.args.hideincombat = ACH:Toggle(ENABLE, L["Hide minimap while in combat."], 1)
	combatHide.args.fadeindelay = ACH:Range(L["FadeIn Delay"], L["The time to wait before fading the minimap back in after combat hide. (0 = Disabled)"], 2, {min = 0, max = 20, step = 1}, nil, nil, nil, function() return minimapDisabled() or not E.db.enhanced.minimap.hideincombat end)

	-- Minimap Button Grabber
	local function grabberDisabled() return minimapDisabled() or not E.private.enhanced.minimapButtonGrabber end
	local buttons = Section(L["Minimap Button Grabber"], 3, L["Collects the minimap buttons of other addons in a bar. ElvUI leaves these buttons alone while this is enabled."], function(info) return E.db.enhanced.minimap.buttonGrabber[info[#info]] end, function(info, value) E.db.enhanced.minimap.buttonGrabber[info[#info]] = value MBG:UpdateLayout() end)
	page.args.minimapButtons = buttons
	buttons.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, "full", function() return E.private.enhanced.minimapButtonGrabber end, function(_, value)
		E.private.enhanced.minimapButtonGrabber = value

		if value and not MBG.initialized then
			MBG:Initialize()
		elseif not value then
			ReloadPrivate()
		end
	end, minimapDisabled)

	local layout = InlineGroup(L["Layout"], 2, nil, nil, grabberDisabled)
	buttons.args.layout = layout
	layout.args.growFrom = ACH:Select(L["Grow direction"], nil, 1, {TOPLEFT = "DOWN -> RIGHT", TOPRIGHT = "DOWN -> LEFT", BOTTOMLEFT = "UP -> RIGHT", BOTTOMRIGHT = "UP -> LEFT"})
	layout.args.buttonsPerRow = ACH:Range(L["Buttons Per Row"], L["The amount of buttons to display per row."], 2, {min = 1, max = 12, step = 1})
	layout.args.buttonSize = ACH:Range(L["Button Size"], nil, 3, {min = 2, max = 60, step = 1})
	layout.args.buttonSpacing = ACH:Range(L["Button Spacing"], L["The spacing between buttons."], 4, {min = -1, max = 24, step = 1})
	layout.args.backdrop = ACH:Toggle(L["Backdrop"], nil, 5)
	layout.args.backdropSpacing = ACH:Range(L["Backdrop Spacing"], L["The spacing between the backdrop and the buttons."], 6, {min = -1, max = 15, step = 1}, nil, nil, nil, function() return grabberDisabled() or not E.db.enhanced.minimap.buttonGrabber.backdrop end)
	layout.args.mouseover = ACH:Toggle(L["Mouse Over"], L["The frame is not shown unless you mouse over the frame."], 7, nil, nil, nil, nil, function(_, value) E.db.enhanced.minimap.buttonGrabber.mouseover = value MBG:ToggleMouseover() end)
	layout.args.alpha = ACH:Range(L["Alpha"], nil, 8, {min = 0, max = 1, step = 0.01, isPercent = true}, nil, nil, function(_, value) E.db.enhanced.minimap.buttonGrabber.alpha = value MBG:UpdateAlpha() end)

	local inside = InlineGroup(L["Inside Minimap"], 3, function(info) return E.db.enhanced.minimap.buttonGrabber.insideMinimap[info[#info]] end, function(info, value) E.db.enhanced.minimap.buttonGrabber.insideMinimap[info[#info]] = value MBG:UpdatePosition() end, function() return grabberDisabled() or not E.db.enhanced.minimap.buttonGrabber.insideMinimap.enable end)
	buttons.args.insideMinimapGroup = inside
	inside.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, nil, nil, nil, grabberDisabled)
	inside.args.position = ACH:Select(L["Position"], nil, 2, ALL_POINTS)
	inside.args.xOffset = ACH:Range(L["X-Offset"], nil, 3, {min = -20, max = 20, step = 1})
	inside.args.yOffset = ACH:Range(L["Y-Offset"], nil, 4, {min = -20, max = 20, step = 1})

	return page
end

local function QuestOptions()
	local M = E:GetModule("Enhanced_Misc")
	local WF = E:GetModule("Enhanced_WatchFrame")
	local page = Page(L["Quests"], 4, "fad390", "INV_Misc_Note_01")

	local general = Section(L["General"], 1, L["Quest levels in the quest log and a preselected quest reward."])
	page.args.general = general
	general.args.showQuestLevel = ACH:Toggle(L["Show Quest Level"], L["Display quest levels at Quest Log."], 1, nil, nil, nil, function() return E.db.enhanced.general.showQuestLevel end, function(_, value) E.db.enhanced.general.showQuestLevel = value M:QuestLevelToggle() end)
	general.args.selectQuestReward = ACH:Toggle(L["Select Quest Reward"], L["Automatically select the quest reward with the highest vendor sell value."], 2, nil, nil, nil, function() return E.private.enhanced.selectQuestReward end, function(_, value) E.private.enhanced.selectQuestReward = value M:ToggleQuestReward() end)

	local states = {NONE = L["None"], COLLAPSED = L["Collapsed"], HIDDEN = L["Hidden"]}
	local tracker = Section(L["Quest Tracker"], 2, L["WATCHFRAME_DESC"], function(info) return E.db.enhanced.watchframe[info[#info]] end)
	page.args.watchframe = tracker
	tracker.args.level = ACH:Toggle(L["Show Quest Level"], L["Display quest levels at Quest Tracker."], 1, nil, nil, nil, nil, function(_, value) E.db.enhanced.watchframe.level = value WF:QuestLevelToggle() end)
	tracker.args.color = ACH:Toggle(L["Colorize Quests"], L["Color quests by difficulty and progress in the Quest Tracker."], 2, nil, nil, nil, nil, function(_, value) E.db.enhanced.watchframe.color = value WF:QuestColorToggle() end)

	local visibility = InlineGroup(L["Visibility State"], 3, nil, function(info, value) E.db.enhanced.watchframe[info[#info]] = value WF:ChangeState() end, function() return not E.db.enhanced.watchframe.enable end)
	tracker.args.settings = visibility
	visibility.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, "full", nil, function(_, value) E.db.enhanced.watchframe.enable = value WF:UpdateSettings() end, false)
	visibility.args.city = ACH:Select(L["City (Resting)"], nil, 2, states)
	visibility.args.pvp = ACH:Select(L["PvP"], nil, 3, states)
	visibility.args.arena = ACH:Select(L["Arena"], nil, 4, states)
	visibility.args.party = ACH:Select(L["Party"], nil, 5, states)
	visibility.args.raid = ACH:Select(L["Raid"], nil, 6, states)

	return page
end

local function SocialOptions()
	local M = E:GetModule("Enhanced_Misc")
	local page = Page(L["Social"], 5, "82ccdd", "INV_Letter_15")

	local general = Section(L["General"], 1, L["Less spam from other players."])
	page.args.general = general
	general.args.dpsLinks = ACH:Toggle(L["Filter DPS meters Spam"], L["Replaces reports from damage meters with a clickable hyperlink to reduce chat spam"], 1, nil, nil, nil, function() return E.db.enhanced.chat.dpsLinks end, function(_, value) E.db.enhanced.chat.dpsLinks = value E:GetModule("Enhanced_DPSLinks"):UpdateSettings() end)
	general.args.declineduel = ACH:Toggle(L["Decline Duel"], L["Auto decline all duels"], 2, nil, nil, nil, function() return E.db.enhanced.general.declineduel end, function(_, value) E.db.enhanced.general.declineduel = value M:DeclineDuel() end)

	return page
end

local function ActionbarOptions()
	local KPA = E:GetModule("Enhanced_KeyPressAnimation")
	local page = Page(L["ActionBars"], 6, "60a3bc", "INV_Misc_Gear_01")

	local function disabled() return not E.private.enhanced.actionbar.keyPressAnimation end
	local animation = Section(L["Key Press Animation"], 1, L["Plays an animation on an action button when you press it."], function(info) return E.db.enhanced.actionbar.keyPressAnimation[info[#info]] end, function(info, value) E.db.enhanced.actionbar.keyPressAnimation[info[#info]] = value KPA:UpdateSetting() end)
	page.args.keyPressAnimation = animation
	animation.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, "full", function() return E.private.enhanced.actionbar.keyPressAnimation end, function(_, value) E.private.enhanced.actionbar.keyPressAnimation = value ReloadPrivate() end)
	animation.args.color = ACH:Color(L["COLOR"], nil, 2, nil, nil, ColorGetter(function() return E.db.enhanced.actionbar.keyPressAnimation.color end, function() return P.enhanced.actionbar.keyPressAnimation.color end), function(_, r, g, b)
		local color = E.db.enhanced.actionbar.keyPressAnimation.color
		color.r, color.g, color.b = r, g, b
		KPA:UpdateSetting()
	end, disabled)
	animation.args.scale = ACH:Range(L["Scale"], nil, 3, {min = 1, max = 3, step = 0.1, isPercent = true}, nil, nil, nil, disabled)
	animation.args.rotation = ACH:Range(L["Rotation"], nil, 4, {min = 0, max = 360, step = 1}, nil, nil, nil, disabled)

	return page
end

local function UnitFrameOptions()
	local page = Page(L["UnitFrames"], 7, "b8e994", "INV_Misc_Head_Dragon_01")

	local function DetachedPortrait(unit, order)
		local function disabled()
			local portrait = E.db.unitframe.units[unit].portrait
			return not portrait.enable or portrait.overlay
		end

		local group = InlineGroup(L["Detached Portrait"], order, function(info) return E.db.enhanced.unitframe.detachPortrait[unit][info[#info]] end, function(info, value) E.db.enhanced.unitframe.detachPortrait[unit][info[#info]] = value E:GetModule("UnitFrames"):CreateAndUpdateUF(unit) end, disabled)
		group.args.enable = ACH:Toggle(L["Detach From Frame"], nil, 1, nil, nil, "full", nil, function(_, value) E.db.enhanced.unitframe.detachPortrait[unit].enable = value E:GetModule("Enhanced_DetachedPortrait"):ToggleState(unit) end)
		group.args.width = ACH:Range(L["Detached Width"], nil, 2, detachedSize)
		group.args.height = ACH:Range(L["Detached Height"], nil, 3, detachedSize)

		return group
	end

	-- Portrait HD Fix
	local function fixDisabled() return not E.db.enhanced.unitframe.portraitHDModelFix.enable end
	local fix = Section(L["Portrait HD Fix"], 1, L["Corrects the camera of 3D portraits which show the wrong part of a model when HD patches are used."], function(info) return E.db.enhanced.unitframe.portraitHDModelFix[info[#info]] end, function(info, value) E.db.enhanced.unitframe.portraitHDModelFix[info[#info]] = value end)
	page.args.portraitHDModelFix = fix
	fix.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, "full", nil, function(_, value) E.db.enhanced.unitframe.portraitHDModelFix.enable = value E:GetModule("Enhanced_PortraitHDModelFix"):ToggleState() end)
	fix.args.debug = ACH:Toggle(L["Debug"], L["Print to chat model names of units with enabled 3D portraits."], 2, nil, nil, nil, nil, nil, fixDisabled)
	fix.args.modelsToFix = ACH:Input(L["Models to fix"], L["List of models with broken portrait camera. Separate each model name with a ';' symbol."], 3, true, "full", nil, function(_, value) E.db.enhanced.unitframe.portraitHDModelFix.modelsToFix = value E:GetModule("Enhanced_PortraitHDModelFix"):UpdatePortraits() end, fixDisabled)

	-- Player
	local player = Section(L["Player"], 2, L["Separates the portrait from the unit frame, so it can be moved and sized on its own."])
	page.args.player = player
	player.args.detachPortrait = DetachedPortrait("player", 1)

	-- Target
	local target = Section(L["Target"], 3, L["Separates the portrait from the unit frame and shows the class of your target as an icon."])
	page.args.target = target
	target.args.detachPortrait = DetachedPortrait("target", 1)

	local function iconDisabled() return not E.db.enhanced.unitframe.units.target.classicon.enable end
	local classIcon = InlineGroup(L["Class Icons"], 2, function(info) return E.db.enhanced.unitframe.units.target.classicon[info[#info]] end, function(info, value) E.db.enhanced.unitframe.units.target.classicon[info[#info]] = value E:GetModule("Enhanced_TargetClass"):ToggleSettings() end, iconDisabled)
	target.args.classIcon = classIcon
	classIcon.args.enable = ACH:Toggle(ENABLE, L["Show class icon for units."], 1, nil, nil, "full", nil, nil, false)
	classIcon.args.size = ACH:Range(L["Size"], L["Size of the indicator icon."], 2, {min = 16, max = 40, step = 1})
	classIcon.args.xOffset = ACH:Range(L["X-Offset"], nil, 3, {min = -100, max = 100, step = 1})
	classIcon.args.yOffset = ACH:Range(L["Y-Offset"], nil, 4, {min = -80, max = 40, step = 1})

	return page
end

local function NamePlatesOptions()
	local ENP = E:GetModule("Enhanced_NamePlates")
	local page = Page(L["NamePlates"], 8, "f8c291", "INV_Misc_Spyglass_03")

	local function get(info) return E.db.enhanced.nameplates[info[#info]] end
	local function set(info, value)
		E.db.enhanced.nameplates[info[#info]] = value
		ENP:UpdateAllSettings()
		E:GetModule("NamePlates"):ConfigureAll()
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
	local TI = E:GetModule("Enhanced_TooltipIcon")
	local PI = E:GetModule("Enhanced_ProgressionInfo")
	local page = Page(L["Tooltip"], 9, "a29bfe", "INV_Scroll_03")

	-- Tooltip Icon
	local function iconDisabled() return not E.db.enhanced.tooltip.tooltipIcon.enable end
	local icon = Section(L["Tooltip Icon"], 1, L["Show/Hides an Icon for Spells and Items on the Tooltip."], function(info) return E.db.enhanced.tooltip.tooltipIcon[info[#info]] end)
	page.args.tooltipIcon = icon
	icon.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, "full", nil, function(_, value)
		E.db.enhanced.tooltip.tooltipIcon.enable = value
		TI:ToggleItemsState()
		TI:ToggleSpellsState()
		TI:ToggleAchievementsState()
	end)
	icon.args.tooltipIconSpells = ACH:Toggle(SPELLS, L["Show/Hides an Icon for Spells on the Tooltip."], 2, nil, nil, nil, nil, function(_, value) E.db.enhanced.tooltip.tooltipIcon.tooltipIconSpells = value TI:ToggleSpellsState() end, iconDisabled)
	icon.args.tooltipIconItems = ACH:Toggle(ITEMS, L["Show/Hides an Icon for Items on the Tooltip."], 3, nil, nil, nil, nil, function(_, value) E.db.enhanced.tooltip.tooltipIcon.tooltipIconItems = value TI:ToggleItemsState() end, iconDisabled)
	icon.args.tooltipIconAchievements = ACH:Toggle(ACHIEVEMENTS, L["Show/Hides an Icon for Achievements on the Tooltip."], 4, nil, nil, nil, nil, function(_, value) E.db.enhanced.tooltip.tooltipIcon.tooltipIconAchievements = value TI:ToggleAchievementsState() end, iconDisabled)

	-- Progress Info
	local function progressDisabled() return not E.db.enhanced.tooltip.progressInfo.enable end
	local progress = Section(L["Progress Info"], 2, L["Shows the raid progress of a player on the tooltip."], function(info) return E.db.enhanced.tooltip.progressInfo[info[#info]] end, function(info, value) E.db.enhanced.tooltip.progressInfo[info[#info]] = value end)
	page.args.progressInfo = progress
	progress.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, "full", nil, function(_, value) E.db.enhanced.tooltip.progressInfo.enable = value PI:ToggleState() end)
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
	local B = E:GetModule("Enhanced_Blizzard")
	local CHAR = E:GetModule("Enhanced_CharacterFrame")
	local page = Page(L["BlizzUI Improvements"], 10, "e58eff", "INV_Shirt_White_01")

	-- Character Frame
	local function characterDisabled() return not E.private.enhanced.character.enable end
	local character = Section(L["Character Frame"], 1, L["Replaces the character screen with the one of later expansions, with its stats on the side."], function(info) return E.private.enhanced.character[info[#info]] end, function(info, value) E.private.enhanced.character[info[#info]] = value ReloadPrivate() end)
	page.args.characterFrame = character
	character.args.enable = ACH:Toggle(L["Enhanced Character Frame"], format("%s (%s)", L["Enable/Disable the display of the Cata+ character frame stats panel"], L["Disabled if WotLK HD client interface enabled"]), 1, nil, nil, nil, nil, nil, function() return E:IsHDPatch() end)
	character.args.modelFrames = ACH:Toggle(L["Enhanced Model Frames"], nil, 2)
	character.args.animations = ACH:Toggle(L["Smooth Animations"], nil, 3, nil, nil, nil, function() return E.db.enhanced.character.animations end, function(_, value) E.db.enhanced.character.animations = value ReloadPrivate() end, characterDisabled)

	local backgrounds = InlineGroup(L["Paperdoll Backgrounds"], 4, function(info) return E.db.enhanced.character[info[#info]] end, nil, characterDisabled)
	character.args.paperdollBackgrounds = backgrounds
	for index, data in ipairs({
		{"characterBackground", "desaturateCharacter", L["Character Background"], "UpdateCharacterModelFrame"},
		{"petBackground", "desaturatePet", L["Pet Background"], "UpdatePetModelFrame"},
		{"inspectBackground", "desaturateInspect", L["Inspect Background"], "UpdateInspectModelFrame"},
		{"companionBackground", "desaturateCompanion", L["Companion Background"], "UpdateCompanionModelFrame"}
	}) do
		local background, desaturate, name, update = unpack(data)
		local order = index * 3
		local function set(info, value) E.db.enhanced.character[info[#info]] = value CHAR[update](CHAR) end

		backgrounds.args[background] = ACH:Toggle(name, nil, order, nil, nil, nil, nil, set)
		backgrounds.args[desaturate] = ACH:Toggle(L["Desaturate"], nil, order + 1, nil, nil, nil, nil, set, function() return characterDisabled() or not E.db.enhanced.character[background] end)
		backgrounds.args["spacer"..index] = ACH:Spacer(order + 2, "full")
	end

	-- Dressing Room
	local dressing = Section(L["Dressing Room"], 2, L["Makes the dressing room bigger and adds a button to undress the model."], function(info) return E.db.enhanced.blizzard.dressUpFrame[info[#info]] end)
	page.args.dressingRoom = dressing
	dressing.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, "full", nil, function(_, value) E.db.enhanced.blizzard.dressUpFrame.enable = value ReloadPrivate() end)
	dressing.args.multiplier = ACH:Range(L["Scale"], nil, 2, {min = 1, max = 2, step = 0.01, isPercent = true}, nil, nil, function(_, value) E.db.enhanced.blizzard.dressUpFrame.multiplier = value B:UpdateDressUpFrame() end, function() return not E.db.enhanced.blizzard.dressUpFrame.enable end)
	dressing.args.undressButton = ACH:Toggle(L["Undress Button"], L["Add button to Dressing Room frame with ability to undress model."], 3, nil, nil, nil, function() return E.db.enhanced.general.undressButton end, function(_, value) E.db.enhanced.general.undressButton = value E:GetModule("Enhanced_UndressButtons"):ToggleState() end)

	-- Error Frame
	local function errorDisabled() return not E.db.enhanced.blizzard.errorFrame.enable end
	local errorFrame = Section(L["Error Frame"], 3, L["Changes the size of the frame with the red error messages and lets you move it. The font is set in the font options of ElvUI."], function(info) return E.db.enhanced.blizzard.errorFrame[info[#info]] end, function(info, value) E.db.enhanced.blizzard.errorFrame[info[#info]] = value B:ErrorFrameSize() end)
	page.args.errorFrame = errorFrame
	errorFrame.args.enable = ACH:Toggle(ENABLE, nil, 1, nil, nil, "full", nil, function(_, value) E.db.enhanced.blizzard.errorFrame.enable = value B:ErrorFrameToggle() end)
	errorFrame.args.width = ACH:Range(L["Width"], L["Set the width of Error Frame. Too narrow frame may cause messages to be split in several lines"], 2, {min = 100, max = 1000, step = 1}, nil, nil, nil, errorDisabled)
	errorFrame.args.height = ACH:Range(L["Height"], L["Set the height of Error Frame. Higher frame can show more lines at once."], 3, {min = 30, max = 300, step = 1}, nil, nil, nil, errorDisabled)
	errorFrame.args.elvui = ACH:Execute(L["Options of ElvUI"], nil, 4, function() E.Libs.AceConfigDialog:SelectGroup("ElvUI", "general", "fonts") end)

	-- Achievements
	local achievements = Section(ACHIEVEMENTS, 4, L["Fills the bars of the achievement window with an animation."])
	page.args.achievements = achievements
	achievements.args.animatedAchievementBars = ACH:Toggle(L["Animated Achievement Bars"], nil, 1, nil, nil, nil, function() return E.private.enhanced.animatedAchievementBars end, function(_, value) E.private.enhanced.animatedAchievementBars = value ReloadPrivate() end)

	return page
end

local function MiscOptions()
	local M = E:GetModule("Enhanced_Misc")
	local page = Page(L["Miscellaneous"], 11, "cad3c8", "INV_Misc_Wrench_01")

	local general = Section(L["General"], 1, L["Everything that does not fit anywhere else."], function(info) return E.db.enhanced.general[info[#info]] end)
	page.args.general = general
	general.args.pvpAutoRelease = ACH:Toggle(L["PvP Autorelease"], L["Automatically release body when killed inside a battleground."], 1, nil, nil, nil, nil, function(_, value) E.db.enhanced.general.pvpAutoRelease = value M:AutoRelease() end)
	general.args.moverTransparancy = ACH:Range(L["Mover Transparency"], L["Changes the transparency of all the movers."], 2, {min = 0, max = 1, step = 0.01, isPercent = true}, nil, nil, function(_, value) E.db.enhanced.general.moverTransparancy = value M:UpdateMoverTransparancy() end)

	return page
end

local function InformationOptions()
	local page = Page(L["Information"], 12, "ffffff", "INV_Misc_Book_09")

	local about = Section(L["Information"], 1, format("%s %s", L["Version"], EE.version or GetAddOnMetadata("ElvUI_Enhanced", "Version")))
	page.args.about = about
	about.args.issues = ACH:Input(L["Ticket Tracker"], nil, 1, nil, "full", function() return "https://github.com/Crumdidlyumshis/ElvUI_Enhanced/issues" end)
	about.args.issues.focusSelect = true

	-- options which are part of ElvUI now
	local moved = Section(L["Moved to ElvUI"], 2, L["ElvUI has these options by itself now. What you had set here was carried over."])
	page.args.moved = moved
	for index, data in ipairs({
		{L["Track Reputation"], "general", "general"},
		{L["Hide Zone Text"], "general", "blizzardImprovements", "general"},
		{L["Error Font"], "general", "fonts"},
		{L["Guilds and NPC Titles"], "nameplates"}
	}) do
		moved.args["option"..index] = ACH:Execute(data[1], nil, index, function() E.Libs.AceConfigDialog:SelectGroup("ElvUI", unpack(data, 2)) end)
	end

	return page
end

function EE:GetOptions()
	local title = format("|cff1784d1E|cff3399d1l|cff4daed1v|cff66c3d1U|cff80d8d1I|r |cffffffff%s|r", L["Enhanced"])

	local options = ACH:Group(title, nil, 50, "tree")
	E.Options.args.enhanced = options

	options.args.title = ACH:Description(title, 1, nil, nil, nil, nil, nil, "full")
	options.args.title.dialogControl = "Enhanced_Title"
	options.args.version = ACH:Header(format("%s %s", L["Version"], EE.version or ""), 2)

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
end
