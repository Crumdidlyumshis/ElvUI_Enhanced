local E, L, V, P, G = unpack(ElvUI)
local EE = E:GetModule('ElvUI_Enhanced')
if EE:IsOff('smoothScrolling') then return end

local S = E:GetModule('Skins')

local next, pairs = next, pairs
local abs, max, min = math.abs, math.max, math.min

local CreateFrame = CreateFrame
local hooksecurefunc = hooksecurefunc

local SPEED = 12

local bars, moving, rows = {}, {}, {}

local updater = CreateFrame('Frame')
updater:Hide()
updater:SetScript('OnUpdate', function(self, elapsed)
	for bar, info in pairs(moving) do
		if not bar:IsVisible() or abs(bar:GetValue() - info.last) > 2 then -- something else moved it, like dragging
			moving[bar] = nil
		else
			local distance = info.target - info.value
			if abs(distance) < 0.5 then
				moving[bar] = nil
				bar:SetValue(info.target)
			else
				info.value = info.value + distance * min(1, elapsed * SPEED)
				bar:SetValue(info.value)
				info.last = bar:GetValue()
			end
		end
	end

	if not next(moving) then
		self:Hide()
	end
end)

local function HandleScrollBar(_, bar)
	local frame = bar:GetParent()
	if bars[bar] or not frame or not frame:IsObjectType('ScrollFrame') then return end

	local scroll = frame:GetScript('OnMouseWheel')
	if not scroll then return end

	local info = {}
	bars[bar] = info

	frame:SetScript('OnMouseWheel', function(self, delta)
		if rows[self] or not bar:IsVisible() then
			return scroll(self, delta)
		end

		local value = bar:GetValue()
		local start = moving[bar] and info.target or value
		if self.buttons and self.buttonHeight then -- the step is known, every change of the value would update all buttons
			local _, maximum = bar:GetMinMaxValues()
			info.target = max(0, min(maximum, start - delta * (self.stepSize or self.buttonHeight)))
		else -- let it scroll by its own step, then go back and glide to that spot
			bar:SetValue(start)
			scroll(self, delta)
			info.target = bar:GetValue()
			bar:SetValue(value)
		end

		if info.target == value then
			moving[bar] = nil
			return
		end

		info.value, info.last = value, bar:GetValue()
		moving[bar] = info
		updater:Show()
	end)
end

hooksecurefunc(S, 'HandleScrollBar', HandleScrollBar)
hooksecurefunc(S, 'HandleTrimScrollBar', HandleScrollBar)

-- these lists only show whole rows
hooksecurefunc('FauxScrollFrame_Update', function(frame)
	rows[frame] = true
end)
