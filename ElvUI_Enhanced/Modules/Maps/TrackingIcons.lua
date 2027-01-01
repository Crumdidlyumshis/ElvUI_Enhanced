local E, L, V, P, G = unpack(ElvUI)
local EE = E:GetModule("ElvUI_Enhanced")
if EE:IsOff("trackingIcons") then return end

local TI = E:NewModule("Enhanced_TrackingIcons", "AceEvent-3.0")

local Minimap = Minimap

local DEFAULT = [[Interface\Minimap\ObjectIcons]]
local FOLDER = [[Interface\AddOns\ElvUI_Enhanced\Media\Textures\Tracking\]]

-- every texture has the layout of the one from the game: 8 icons in a row, 2 rows
function TI:GetTexture()
	local db = E.db.enhanced.trackingIcons
	if db.texture == "CUSTOM" then
		return db.custom ~= "" and db.custom or DEFAULT
	elseif db.texture == "Blizzard" then
		return DEFAULT
	end

	return FOLDER..db.texture
end

function TI:Update()
	Minimap:SetBlipTexture(self:GetTexture())
end

function TI:Initialize()
	if not E.private.enhanced.trackingIcons or EE:IsStandalone("MinimapBlips") then return end

	self:RegisterEvent("PLAYER_ENTERING_WORLD", "Update") -- the game resets it on loading screens
	self:Update()

	self.Initialized = true
end

function TI:UpdateSettings()
	if self.Initialized then
		self:Update()
	end
end

local function InitializeCallback()
	TI:Initialize()
end

E:RegisterModule(TI:GetName(), InitializeCallback)
