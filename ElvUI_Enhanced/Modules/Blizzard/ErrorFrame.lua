local E, L, V, P, G = unpack(ElvUI)
local mod = E:GetModule("Enhanced_Blizzard")

local max = math.max

-- ElvUI sets the font and with it the size of the frame, so this has to come after it
function mod:ErrorFrameSize()
	local db = E.db.enhanced.blizzard.errorFrame
	if not db.enable then return end

	-- a bigger font needs a bigger frame, otherwise the messages overlap (same scaling as ElvUI)
	local _, size = ErrorFont:GetFont()
	local diff = max(((size or 16) - 16) / 16, 0)

	UIErrorsFrame:Size(db.width * (diff + 1), db.height * (diff * 1.75 + 1))
end

function mod:ErrorFrameToggle()
	if E.db.enhanced.blizzard.errorFrame.enable then
		if not self:IsHooked(E, "UpdateBlizzardFonts") then
			self:SecureHook(E, "UpdateBlizzardFonts", "ErrorFrameSize")
		end

		self:ErrorFrameSize()

		if not UIErrorsFrame.mover then
			E:CreateMover(UIErrorsFrame, "UIErrorsFrameMover", L["Error Frame"], nil, nil, nil, "ALL,GENERAL", nil, "enhanced,blizzard,errorFrame")
		else
			E:EnableMover(UIErrorsFrame.mover:GetName())
		end
	elseif UIErrorsFrame.mover then
		self:Unhook(E, "UpdateBlizzardFonts")
		E:DisableMover(UIErrorsFrame.mover:GetName())

		UIErrorsFrame:ClearAllPoints()
		UIErrorsFrame:Point("TOP", 0, -122)

		E:UpdateBlizzardFonts()
	end
end
