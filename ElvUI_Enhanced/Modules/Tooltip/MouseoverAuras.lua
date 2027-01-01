local E, L, V, P, G = unpack(ElvUI)
local EE = E:GetModule("ElvUI_Enhanced")
if EE:IsOff("mouseoverAuras") then return end

local MA = E:NewModule("Enhanced_MouseoverAuras", "AceEvent-3.0")

local unpack = unpack

local CreateFrame = CreateFrame
local GetCursorPosition = GetCursorPosition
local UnitAura = UnitAura
local UnitExists = UnitExists

local icons = {}

local function CreateIcon(index)
	local icon = CreateFrame("Frame", "ElvUI_EnhancedMouseoverAura"..index, MA.frame)
	icon:SetTemplate()

	icon.texture = icon:CreateTexture(nil, "ARTWORK")
	icon.texture:SetInside()
	icon.texture:SetTexCoord(unpack(E.TexCoords))

	icon.cooldown = CreateFrame("Cooldown", "$parentCooldown", icon, "CooldownFrameTemplate")
	icon.cooldown:SetInside()
	icon.cooldown:SetReverse(true)
	E:RegisterCooldown(icon.cooldown)

	-- above the cooldown
	icon.overlay = CreateFrame("Frame", nil, icon)
	icon.overlay:SetAllPoints()
	icon.overlay:SetFrameLevel(icon.cooldown:GetFrameLevel() + 2)
	icon.count = icon.overlay:CreateFontString(nil, "OVERLAY")
	icon.count:FontTemplate(nil, 11, "OUTLINE")
	icon.count:Point("BOTTOMRIGHT", 0, 1)

	icons[index] = icon
	return icon
end

local function AddAuras(shown, filter)
	local db = E.db.enhanced.mouseoverAuras

	for index = 1, 40 do
		if shown >= db.maxIcons then break end

		local name, _, texture, count, _, duration, expires = UnitAura("mouseover", index, filter)
		if not name then break end

		shown = shown + 1

		local icon = icons[shown] or CreateIcon(shown)
		icon:Size(db.size)
		icon:ClearAllPoints()
		icon:Point("BOTTOMLEFT", MA.frame, "BOTTOMLEFT", (shown - 1) * (db.size + db.spacing), 0)
		icon.texture:SetTexture(texture)
		icon.count:SetText(count and count > 1 and count or "")

		if duration and duration > 0 then
			icon.cooldown:SetCooldown(expires - duration, duration)
			icon.cooldown:Show()
		else
			icon.cooldown:Hide()
		end
		icon:Show()
	end

	return shown
end

function MA:Update()
	local db = E.db.enhanced.mouseoverAuras
	local shown = 0

	if UnitExists("mouseover") then
		if db.debuffs then
			shown = AddAuras(shown, "HARMFUL|PLAYER")
		end
		if db.buffs then
			shown = AddAuras(shown, "HELPFUL|PLAYER")
		end
	end

	for i = shown + 1, #icons do
		icons[i]:Hide()
	end

	self.frame:SetShown(shown > 0)
end

function MA:UNIT_AURA(_, unit)
	if unit == "mouseover" or UnitIsUnit(unit, "mouseover") then
		self:Update()
	end
end

-- there is no event when the mouse leaves a unit
local function OnUpdate(self)
	if not UnitExists("mouseover") then
		self:Hide()
		return
	end

	local x, y = GetCursorPosition()
	local scale = self:GetEffectiveScale()
	local db = E.db.enhanced.mouseoverAuras
	self:ClearAllPoints()
	self:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x / scale + db.xOffset, y / scale + db.yOffset)
end

function MA:Initialize()
	if not E.private.enhanced.mouseoverAuras then return end

	self.frame = CreateFrame("Frame", "ElvUI_EnhancedMouseoverAuras", UIParent)
	self.frame:SetFrameStrata("TOOLTIP")
	self.frame:Size(1)
	self.frame:Hide()
	self.frame:SetScript("OnUpdate", OnUpdate)

	self:RegisterEvent("UPDATE_MOUSEOVER_UNIT", "Update")
	self:RegisterEvent("UNIT_AURA")
	self.Initialized = true
end

local function InitializeCallback()
	MA:Initialize()
end

E:RegisterModule(MA:GetName(), InitializeCallback)