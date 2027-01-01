local E, L, V, P, G = unpack(ElvUI)
local EE = E:GetModule("ElvUI_Enhanced")
if EE:IsOff("lootConfirm") then return end

local LC = E:NewModule("Enhanced_LootConfirm", "AceEvent-3.0")

local ConfirmLootRoll = ConfirmLootRoll
local ConfirmLootSlot = ConfirmLootSlot
local GetLootRollItemInfo = GetLootRollItemInfo
local RollOnLoot = RollOnLoot
local StaticPopup_Hide = StaticPopup_Hide

local ROLL_GREED, ROLL_DISENCHANT = 2, 3
local QUALITY_UNCOMMON = 2

function LC:LOOT_BIND_CONFIRM(_, slot)
	if not E.db.enhanced.lootConfirm.confirmLoot then return end

	ConfirmLootSlot(slot)
	StaticPopup_Hide("LOOT_BIND")
end

function LC:CONFIRM_ROLL(_, rollID, rollType)
	if not E.db.enhanced.lootConfirm.confirmRolls then return end

	ConfirmLootRoll(rollID, rollType)
	StaticPopup_Hide("CONFIRM_LOOT_ROLL")
end

function LC:START_LOOT_ROLL(_, rollID)
	local db = E.db.enhanced.lootConfirm
	if not (db.autoGreed or db.autoDisenchant) then return end

	local _, _, _, quality, _, _, canGreed, canDisenchant = GetLootRollItemInfo(rollID)
	if quality ~= QUALITY_UNCOMMON then return end

	if db.autoDisenchant and canDisenchant then
		RollOnLoot(rollID, ROLL_DISENCHANT)
	elseif db.autoGreed and canGreed then
		RollOnLoot(rollID, ROLL_GREED)
	end
end

function LC:Initialize()
	if not E.private.enhanced.lootConfirm then return end

	self:RegisterEvent("LOOT_BIND_CONFIRM")
	self:RegisterEvent("CONFIRM_LOOT_ROLL", "CONFIRM_ROLL")
	self:RegisterEvent("CONFIRM_DISENCHANT_ROLL", "CONFIRM_ROLL")
	self:RegisterEvent("START_LOOT_ROLL")
	self.Initialized = true
end

local function InitializeCallback()
	LC:Initialize()
end

E:RegisterModule(LC:GetName(), InitializeCallback)