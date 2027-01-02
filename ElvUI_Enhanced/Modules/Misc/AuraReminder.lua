local E, L, V, P, G = unpack(ElvUI)
local EE = E:GetModule('ElvUI_Enhanced')
if EE:IsOff('auraReminder') then return end

local AR = E:NewModule('Enhanced_AuraReminder', 'AceEvent-3.0', 'AceTimer-3.0')
local LSM = E.Libs.LSM

local ipairs, unpack, wipe = ipairs, unpack, wipe
local gmatch, trim = string.gmatch, strtrim

local CreateFrame = CreateFrame
local GetInventoryItemTexture = GetInventoryItemTexture
local GetSpellInfo = GetSpellInfo
local GetWeaponEnchantInfo = GetWeaponEnchantInfo
local InCombatLockdown = InCombatLockdown
local IsInInstance = IsInInstance
local IsMounted = IsMounted
local IsResting = IsResting
local OffhandHasWeapon = OffhandHasWeapon
local PlaySoundFile = PlaySoundFile
local UnitBuff = UnitBuff
local UnitInVehicle = UnitInVehicle
local UnitIsDeadOrGhost = UnitIsDeadOrGhost
local UnitLevel = UnitLevel
local UnitOnTaxi = UnitOnTaxi

-- one buff of each list should be active, own = only counts when you cast it
local buffs = ({
	DEATHKNIGHT = {{57330, 8075}}, -- Horn of Winter, Strength of Earth does the same
	DRUID = {{1126, 21849}}, -- Mark of the Wild, Gift of the Wild
	HUNTER = {{61846, 13165, 34074, 13161, 20043, 13163, 5118, 13159, own = true}}, -- aspects
	MAGE = {{30482, 6117, 7302, 168}}, -- armors
	PALADIN = {
		{31801, 53736, 20375, 21084, 20166, 20165, 20164}, -- seals
		{7294, 465, 19746, 32223, 19876, 19888, 19891, own = true} -- auras
	},
	PRIEST = {{588}}, -- Inner Fire
	SHAMAN = {{324, 52127, 974}}, -- shields
	WARLOCK = {{28176, 706, 687}}, -- armors
	WARRIOR = {{6673, 469, own = true}} -- shouts
})[E.myclass] or {}

-- classes which put something on their weapons: the level they learn it
local weaponLevel = ({ROGUE = 20, SHAMAN = 1})[E.myclass]

local icons, missing, custom = {}, {}, {}

local function HasBuff(name, own)
	local buff, _, _, _, _, _, _, caster = UnitBuff('player', name)
	return buff and (not own or caster == 'player')
end

local function CheckList(list)
	local texture
	for _, spellID in ipairs(list) do
		local name = GetSpellInfo(spellID)
		if name then
			if HasBuff(name, list.own) then return end

			if not texture then -- only known spells are found by their name
				local _, _, icon = GetSpellInfo(name)
				texture = icon
			end
		end
	end

	return texture
end

local function ShouldShow()
	local db = E.db.enhanced.auraReminder
	if UnitIsDeadOrGhost('player') or UnitInVehicle('player') or UnitOnTaxi('player') or IsMounted() then return end
	if db.hideResting and IsResting() then return end

	if db.when == 'COMBAT' then
		return InCombatLockdown()
	elseif db.when == 'INSTANCE' then
		return IsInInstance()
	end

	return true
end

local function CollectMissing()
	local db = E.db.enhanced.auraReminder

	if db.classBuffs then
		for _, list in ipairs(buffs) do
			missing[#missing + 1] = CheckList(list)
		end
	end

	if db.weapons and weaponLevel and UnitLevel('player') >= weaponLevel then
		local mainHand, _, _, offHand = GetWeaponEnchantInfo()
		if not mainHand then
			missing[#missing + 1] = GetInventoryItemTexture('player', 16)
		end
		if not offHand and OffhandHasWeapon() then
			missing[#missing + 1] = GetInventoryItemTexture('player', 17)
		end
	end

	for _, name in ipairs(custom) do
		if not HasBuff(name) then
			local _, _, icon = GetSpellInfo(name)
			missing[#missing + 1] = icon or [[Interface\Icons\INV_Misc_QuestionMark]]
		end
	end
end

local function CreateIcon(index)
	local icon = CreateFrame('Frame', 'ElvUI_EnhancedAuraReminderIcon'..index, AR.frame)
	icon:SetTemplate()

	icon.texture = icon:CreateTexture(nil, 'ARTWORK')
	icon.texture:SetInside()
	icon.texture:SetTexCoord(unpack(E.TexCoords))

	icons[index] = icon
	return icon
end

function AR:Update()
	wipe(missing)

	if ShouldShow() then
		CollectMissing()
	end

	local db = E.db.enhanced.auraReminder
	local count = #missing
	for i = 1, count do
		local icon = icons[i] or CreateIcon(i)
		icon:Size(db.size)
		icon:ClearAllPoints()
		icon:Point('CENTER', self.frame, 'CENTER', (i - (count + 1) / 2) * (db.size + db.spacing), 0)
		icon.texture:SetTexture(missing[i])
		icon:Show()
	end

	for i = count + 1, #icons do
		icons[i]:Hide()
	end

	if count > (self.count or 0) then
		local sound = LSM:Fetch('sound', db.sound, true)
		if sound then
			PlaySoundFile(sound)
		end
	end
	self.count = count
end

function AR:UNIT_AURA(_, unit)
	if unit == 'player' then
		self:Update()
	end
end

function AR:UpdateSettings()
	local db = E.db.enhanced.auraReminder

	wipe(custom)
	for name in gmatch(db.custom, '[^,]+') do
		name = trim(name)
		if name ~= '' then
			custom[#custom + 1] = name
		end
	end

	self.frame:Size(db.size)
	self:Update()
end

function AR:Initialize()
	if not E.private.enhanced.auraReminder then return end

	self.frame = CreateFrame('Frame', 'ElvUI_EnhancedAuraReminder', E.UIParent)
	self.frame:Size(E.db.enhanced.auraReminder.size)
	self.frame:Point('CENTER', E.UIParent, 'CENTER', 0, 180)
	E:CreateMover(self.frame, 'EnhancedAuraReminderMover', L["Aura Reminder"], nil, nil, nil, 'ALL,GENERAL', nil, 'enhanced,combat,auraReminder')

	self:RegisterEvent('UNIT_AURA')
	for _, event in ipairs({'PLAYER_ENTERING_WORLD', 'PLAYER_REGEN_DISABLED', 'PLAYER_UPDATE_RESTING', 'PLAYER_ALIVE', 'PLAYER_UNGHOST', 'PLAYER_DEAD', 'SPELLS_CHANGED', 'UNIT_ENTERED_VEHICLE', 'UNIT_EXITED_VEHICLE', 'PLAYER_CONTROL_GAINED'}) do
		self:RegisterEvent(event, 'Update')
	end
	self:RegisterEvent('PLAYER_REGEN_ENABLED', 'Update')

	if weaponLevel then -- the game has no event for these
		self:ScheduleRepeatingTimer('Update', 2)
	end

	self.Initialized = true
	self:UpdateSettings()
end

local function InitializeCallback()
	AR:Initialize()
end

E:RegisterModule(AR:GetName(), InitializeCallback)