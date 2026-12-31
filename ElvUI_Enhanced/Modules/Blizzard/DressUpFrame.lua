local E, L, V, P, G = unpack(ElvUI)
local mod = E:GetModule("Enhanced_Blizzard")
local S = E:GetModule("Skins")

function mod:UpdateDressUpFrame()
	local mult = E.db.enhanced.blizzard.dressUpFrame.multiplier

	if ElvCharacterDB.Enhanced_DressUpResize then
		DressUpFrame:Size(384 * mult, 512 * mult)
		S:SetNextPrevButtonDirection(DressUpFrameResizeButton, "up")
	else
		DressUpFrame:Size(384, 512)
		S:SetNextPrevButtonDirection(DressUpFrameResizeButton)
	end

	DressUpFrame:GetLeft() -- update size
	S:SetUIPanelWindowInfo(DressUpFrame, "width")
end

function mod:DressUpFrame()
	if not E.db.enhanced.blizzard.dressUpFrame.enable then return end

	DressUpBackgroundTopLeft:SetAlpha(0)
	DressUpBackgroundTopRight:SetAlpha(0)
	DressUpBackgroundBotLeft:SetAlpha(0)
	DressUpBackgroundBotRight:SetAlpha(0)

	DressUpFrameCancelButton:ClearAllPoints()
	DressUpFrameCancelButton:Point("BOTTOMRIGHT", -40, 84)

	DressUpModel:ClearAllPoints()
	DressUpModel:Point("TOPLEFT", 20, -67)
	DressUpModel:Point("BOTTOMRIGHT", -41, 114)

	local resizeButton = CreateFrame("Button", "DressUpFrameResizeButton", DressUpFrame)
	S:HandleNextPrevButton(resizeButton, nil, nil, true)
	resizeButton:Size(26)
	resizeButton:Point("RIGHT", DressUpFrameCloseButton, "LEFT", 10, 0)
	resizeButton:SetScript("OnClick", function()
		if ElvCharacterDB.Enhanced_DressUpResize then
			ElvCharacterDB.Enhanced_DressUpResize = nil
		else
			ElvCharacterDB.Enhanced_DressUpResize = true
		end

		mod:UpdateDressUpFrame()
	end)

	local _, classFileName = UnitClass("player")
	DressUpFrame.ModelBackground = DressUpFrame:CreateTexture()
	DressUpFrame.ModelBackground:SetAllPoints(DressUpModel)
	DressUpFrame.ModelBackground:SetTexture([[Interface\AddOns\ElvUI_Enhanced\Media\Textures\backgrounds\DressingRoom]]..classFileName)
	DressUpFrame.ModelBackground:SetTexCoord(0.00195312, 0.935547, 0.00195312, 0.978516)
	DressUpFrame.ModelBackground:SetDesaturated(true)

	self:UpdateDressUpFrame()
end