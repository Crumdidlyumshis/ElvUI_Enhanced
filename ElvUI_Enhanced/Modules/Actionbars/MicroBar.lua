local E, L, V, P, G = unpack(ElvUI)
if E:GetModule('ElvUI_Enhanced'):IsOff('actionbar', 'modernMicroIcons') then return end

local MB = E:NewModule('Enhanced_MicroBar')
local AB = E:GetModule('ActionBars')

local hooksecurefunc = hooksecurefunc

-- the first row of the icon texture of ElvUI, the character and PvP buttons have their own
local function UpdateTexture(_, name)
	local button, offset = _G[name], AB.MICRO_OFFSETS[name]
	if not button or not offset or name == 'CharacterMicroButton' then return end

	for _, texture in next, {button:GetNormalTexture(), button:GetPushedTexture(), button:GetDisabledTexture()} do
		texture:SetTexture(E.Media.Textures.MicroBar)
		texture:SetTexCoord(offset, offset + 0.065, 0.038, 0.35)
	end
end

function MB:Initialize()
	if not AB.Initialized then return end

	hooksecurefunc(AB, 'UpdateMicroButtonTexture', UpdateTexture)
	AB:UpdateMicroBarTextures()
end

local function InitializeCallback()
	MB:Initialize()
end

E:RegisterModule(MB:GetName(), InitializeCallback)
