local E, L, V, P, G = unpack(ElvUI)
local EE = E:GetModule("ElvUI_Enhanced")
if EE:IsOff("fasterLoot") then return end

local FL = E:NewModule("Enhanced_FasterLoot", "AceEvent-3.0")

local GetLootMethod = GetLootMethod
local GetNumLootItems = GetNumLootItems
local LootSlot = LootSlot

function FL:LOOT_OPENED(_, autoLoot)
	if not autoLoot or autoLoot == 0 then return end

	-- the master looter has to choose who gets the items
	local method, partyMaster = GetLootMethod()
	if method == "master" and partyMaster == 0 then return end

	for slot = GetNumLootItems(), 1, -1 do
		LootSlot(slot)
	end
end

function FL:Initialize()
	if not E.private.enhanced.fasterLoot then return end

	self:RegisterEvent("LOOT_OPENED")
	self.Initialized = true
end

local function InitializeCallback()
	FL:Initialize()
end

E:RegisterModule(FL:GetName(), InitializeCallback)