local E, L, V, P, G = unpack(ElvUI)
local EE = E:GetModule("ElvUI_Enhanced")
if EE:IsOff("movableFrames") then return end

local MF = E:NewModule("Enhanced_MovableFrames", "AceEvent-3.0", "AceHook-3.0")

local _G = _G
local ipairs, pairs, wipe = ipairs, pairs, wipe

local InCombatLockdown = InCombatLockdown

-- the world map is left to ElvUI
local frames = {
	"AddFriendFrame",
	"BankFrame",
	"CharacterFrame",
	"DressUpFrame",
	"FriendsFrame",
	"GameMenuFrame",
	"GossipFrame",
	"GuildRegistrarFrame",
	"HelpFrame",
	"InterfaceOptionsFrame",
	"ItemTextFrame",
	"LFDParentFrame",
	"LFRParentFrame",
	"MailFrame",
	"MerchantFrame",
	"OpenMailFrame",
	"PetStableFrame",
	"PetitionFrame",
	"PVPParentFrame",
	"QuestFrame",
	"QuestLogDetailFrame",
	"QuestLogFrame",
	"SpellBookFrame",
	"TabardFrame",
	"TaxiFrame",
	"TradeFrame",
	"VideoOptionsFrame"
}

-- these exist after their addon was loaded
local addonFrames = {
	Blizzard_AchievementUI = "AchievementFrame",
	Blizzard_AuctionUI = "AuctionFrame",
	Blizzard_BarbershopUI = "BarberShopFrame",
	Blizzard_BindingUI = "KeyBindingFrame",
	Blizzard_Calendar = "CalendarFrame",
	Blizzard_GMSurveyUI = "GMSurveyFrame",
	Blizzard_GuildBankUI = "GuildBankFrame",
	Blizzard_InspectUI = "InspectFrame",
	Blizzard_ItemSocketingUI = "ItemSocketingFrame",
	Blizzard_MacroUI = "MacroFrame",
	Blizzard_TalentUI = "PlayerTalentFrame",
	Blizzard_TokenUI = "CharacterFrame", -- adds the currency page
	Blizzard_TradeSkillUI = "TradeSkillFrame",
	Blizzard_TrainerUI = "ClassTrainerFrame"
}

-- pages which cover their window and take the mouse instead of it
local pages = {
	CharacterFrame = {"PaperDollFrame", "PetPaperDollFrame", "PetPaperDollFrameCompanionFrame", "PetPaperDollFramePetFrame", "ReputationFrame", "SkillFrame", "TokenFrame"},
	InspectFrame = {"InspectPVPFrame", "InspectTalentFrame"},
	PVPParentFrame = {"PVPBattlegroundFrame", "PVPFrame"}
}
local movablePages = {}

local positions = {} -- until the next reload, or the ones of the profile when they are saved

local function GetPositions()
	local db = E.db.enhanced.movableFrames
	return db.save and db.positions or positions
end

-- the game does not allow to move these while fighting
local function IsLocked(frame)
	return frame:IsProtected() and InCombatLockdown()
end

local placing
local function PlaceFrame(frame)
	if placing or frame.isMoving or IsLocked(frame) then return end

	local position = GetPositions()[frame:GetName()]
	if not position then return end

	placing = true
	frame:ClearAllPoints()
	frame:SetPoint(position.point, E.UIParent, position.relativePoint, position.x, position.y)
	placing = nil
end

local function OnDragStart(frame)
	if IsLocked(frame) then return end

	frame.isMoving = true
	frame:StartMoving()
end

local function OnDragStop(frame)
	if not frame.isMoving then return end

	frame:StopMovingOrSizing()
	frame:SetUserPlaced(false) -- the game would save it too
	frame.isMoving = nil

	-- from the corner, so it does not depend on what it is attached to
	local scale = frame:GetEffectiveScale() / E.UIParent:GetEffectiveScale()
	GetPositions()[frame:GetName()] = {
		point = "TOPLEFT",
		relativePoint = "BOTTOMLEFT",
		x = E:Round(frame:GetLeft() - E.UIParent:GetLeft() / scale),
		y = E:Round(frame:GetTop() - E.UIParent:GetBottom() / scale)
	}

	PlaceFrame(frame)
end

function MF:AddPages(frame)
	for _, name in ipairs(pages[frame:GetName()]) do
		local page = _G[name]
		if page and not movablePages[page] then
			movablePages[page] = true

			page:RegisterForDrag("LeftButton")
			page:HookScript("OnDragStart", function() OnDragStart(frame) end)
			page:HookScript("OnDragStop", function() OnDragStop(frame) end)
		end
	end
end

function MF:MakeMovable(name)
	local frame = _G[name]
	if not frame then return end

	if IsLocked(frame) then -- again after the fight
		self:RegisterEvent("PLAYER_REGEN_ENABLED")
		self.waiting = self.waiting or {}
		self.waiting[name] = true
		return
	end

	if pages[name] then
		self:AddPages(frame)
	end

	if self:IsHooked(frame, "SetPoint") then return end

	frame:SetMovable(true)
	frame:SetClampedToScreen(true)
	if not pages[name] then -- the pages do it, the window is larger than what is seen of it
		frame:EnableMouse(true)
	end
	frame:RegisterForDrag("LeftButton")
	frame:HookScript("OnDragStart", OnDragStart)
	frame:HookScript("OnDragStop", OnDragStop)
	frame:HookScript("OnHide", OnDragStop)
	frame:HookScript("OnShow", PlaceFrame)

	self:SecureHook(frame, "SetPoint", PlaceFrame) -- the game lines its windows up again all the time
end

function MF:PLAYER_REGEN_ENABLED(event)
	self:UnregisterEvent(event)

	for name in pairs(self.waiting) do
		self:MakeMovable(name)
	end
	wipe(self.waiting)
end

function MF:ADDON_LOADED(_, addon)
	local name = addonFrames[addon]
	if name then
		self:MakeMovable(name)
	end
end

function MF:Reset()
	wipe(positions)
	wipe(E.db.enhanced.movableFrames.positions)
end

function MF:Initialize()
	if not E.private.enhanced.movableFrames then return end

	for _, name in ipairs(frames) do
		self:MakeMovable(name)
	end
	for _, name in pairs(addonFrames) do
		self:MakeMovable(name)
	end

	self:RegisterEvent("ADDON_LOADED")
	self.Initialized = true
end

local function InitializeCallback()
	MF:Initialize()
end

E:RegisterModule(MF:GetName(), InitializeCallback)