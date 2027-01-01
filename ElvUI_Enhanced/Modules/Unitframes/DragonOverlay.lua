local E, L, V, P, G = unpack(ElvUI)
local EE = E:GetModule("ElvUI_Enhanced")
if EE:IsOff("dragonOverlay") then return end

local DO = E:NewModule("Enhanced_DragonOverlay", "AceEvent-3.0")

local _G = _G
local max = math.max
local pairs = pairs

local CreateFrame = CreateFrame
local UnitClassification = UnitClassification
local UnitIsPlayer = UnitIsPlayer

local FOLDER = [[Interface\AddOns\ElvUI_Enhanced\Media\Textures\Dragons\]]

-- where the corners of the unit frame are on the texture, from its left and top
local designs = {
	Classic = {file = "Classic", size = 256, edge = 102, top = 26, bottom = 118, winged = true},
	Modern = {file = "Modern", size = 256, edge = 99, top = 24, bottom = 122, winged = true},
	-- from SimpleRareElite, see the files next to the textures
	Blurry = {file = "SimpleRareElite\\Blurry", size = 128, edge = 78, top = 27, bottom = 84},
	Round = {file = "SimpleRareElite\\Round", size = 128, edge = 82, top = 10, bottom = 79},
	Tiny = {file = "SimpleRareElite\\Tiny", size = 128, edge = 86, top = 10, bottom = 79},
	Wing = {file = "SimpleRareElite\\Wing", size = 128, edge = 84, top = 15, bottom = 69}
}

local units = {
	player = "ElvUF_Player",
	target = "ElvUF_Target",
	focus = "ElvUF_Focus"
}

for i = 1, 4 do
	units["boss"..i] = "ElvUF_Boss"..i
end

-- compared to the unit frame, its texts are 100 above it
local levels = {
	ABOVE = 150,
	BELOW = 50,
	BEHIND = -1
}

local overlays = {}

function DO:GetStyle(unit)
	local db = E.db.enhanced.dragonOverlay
	if not db.units[unit:gsub("%d", "")] then return end

	if unit == "player" then
		return db.player
	elseif not UnitIsPlayer(unit) then
		return db[UnitClassification(unit)] -- normal and trivial have no style
	end
end

function DO:Update(unit)
	local overlay = overlays[unit]
	if not overlay then return end

	local style = self:GetStyle(unit)
	if not style or style.style == "NONE" then
		overlay:Hide()
		return
	end

	local db = E.db.enhanced.dragonOverlay
	local design, frame = designs[db.design] or designs.Classic, overlay.frame
	local scale = frame:GetHeight() / (design.bottom - design.top) * db.scale
	local left = (db.side == "LEFT") ~= (unit == "player") -- the one of the player looks at the target

	local texture = overlay.texture
	texture:SetTexture(FOLDER..design.file..(design.winged and style.style == "WINGED" and "Winged" or ""))
	texture:SetVertexColor(style.color.r, style.color.g, style.color.b)
	texture:SetTexCoord(left and 1 or 0, left and 0 or 1, 0, 1)

	overlay:SetWidth(design.size * scale)
	overlay:SetHeight(design.size * scale)
	overlay:ClearAllPoints()
	if left then
		overlay:SetPoint("TOPRIGHT", frame, "TOPLEFT", design.edge * scale - db.xOffset, design.top * scale + db.yOffset)
	else
		overlay:SetPoint("TOPLEFT", frame, "TOPRIGHT", -design.edge * scale + db.xOffset, design.top * scale + db.yOffset)
	end

	overlay:SetFrameLevel(max(frame:GetFrameLevel() + (levels[db.layer] or levels.BELOW), 0))
	overlay:Show()
end

function DO:UpdateSettings()
	if not self.Initialized then return end

	for unit in pairs(overlays) do
		self:Update(unit)
	end
end

function DO:CreateOverlay(unit, frame)
	local overlay = CreateFrame("Frame", nil, frame)
	overlay.frame = frame
	overlay.texture = overlay:CreateTexture(nil, "ARTWORK")
	overlay.texture:SetAllPoints()
	overlay:Hide()
	overlays[unit] = overlay

	local function Update()
		DO:Update(unit)
	end

	frame:HookScript("OnShow", Update)
	frame:HookScript("OnSizeChanged", Update)
end

function DO:PLAYER_TARGET_CHANGED()
	self:Update("target")
end

function DO:PLAYER_FOCUS_CHANGED()
	self:Update("focus")
end

function DO:UNIT_CLASSIFICATION_CHANGED(_, unit)
	self:Update(unit)
end

function DO:Initialize()
	if not E.private.enhanced.dragonOverlay or not E.private.unitframe.enable then return end

	for unit, name in pairs(units) do
		local frame = _G[name]
		if frame then
			self:CreateOverlay(unit, frame)
		end
	end

	self:RegisterEvent("PLAYER_TARGET_CHANGED")
	self:RegisterEvent("PLAYER_FOCUS_CHANGED")
	self:RegisterEvent("UNIT_CLASSIFICATION_CHANGED")
	self:RegisterEvent("INSTANCE_ENCOUNTER_ENGAGE_UNIT", "UpdateSettings")

	self.Initialized = true
	self:UpdateSettings()
end

local function InitializeCallback()
	DO:Initialize()
end

E:RegisterModule(DO:GetName(), InitializeCallback)
