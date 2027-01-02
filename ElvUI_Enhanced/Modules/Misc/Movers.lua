local E, L, V, P, G = unpack(ElvUI)
local M = E:GetModule('Enhanced_Misc')

local pairs = pairs

-- ElvUI shows the other movers fully again when the mouse leaves one
local function OnLeave(self)
	local alpha = E.db.enhanced.general.moverTransparancy
	for _, holder in pairs(E.CreatedMovers) do
		local mover = holder.mover
		if mover and mover:IsShown() and mover ~= self then
			E:UIFrameFadeIn(mover, 0.75, mover:GetAlpha(), alpha)
		end
	end
end

local function UpdateMover(mover)
	if not mover.EnhancedHooked then
		mover:HookScript('OnLeave', OnLeave)
		mover.EnhancedHooked = true
	end

	mover:SetAlpha(E.db.enhanced.general.moverTransparancy)
end

function M:UpdateMoverTransparancy()
	for _, holder in pairs(E.CreatedMovers) do
		if holder.mover then
			UpdateMover(holder.mover)
		end
	end
end

function M:LoadMoverTransparancy()
	hooksecurefunc(E, 'CreateMover', function(_, parent)
		if parent.mover then
			UpdateMover(parent.mover)
		end
	end)

	self:UpdateMoverTransparancy()
end
