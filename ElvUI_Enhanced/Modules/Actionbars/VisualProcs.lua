local E, L, V, P, G = unpack(ElvUI)
if E:GetModule("ElvUI_Enhanced"):IsStandalone("ElvUI_VisualProcs") or E:GetModule("ElvUI_Enhanced"):IsOff("visualProcs") then return end

local LBP = LibStub("LibBlizzardProcs-1.0", true)

local VP = E:NewModule("VisualProcs", "AceEvent-3.0")

local LAB = E.Libs.LAB
local LCG = E.Libs.CustomGlow

local find = string.find
local pairs, ipairs = pairs, ipairs

local function OverlayGlowShow(self, spellID)
	if self:GetSpellId() == spellID then
		LCG.ShowOverlayGlow(self)
	end
end

local function OverlayGlowHide(self, spellID)
	if self:GetSpellId() == spellID then
		LCG.HideOverlayGlow(self)
	end
end

local function UpdateOverlayGlow(self)
	local spellID = self:GetSpellId()

	if self:HasAction() then
		if not self.eventsRegistered then
			LBP:RegisterEvent("SPELL_ACTIVATION_OVERLAY_GLOW_SHOW", self, OverlayGlowShow)
			LBP:RegisterEvent("SPELL_ACTIVATION_OVERLAY_GLOW_HIDE", self, OverlayGlowHide)
			self.eventsRegistered = true
		end

		if spellID then
			LBP:ChangeAction(self._state_action, spellID)
		end
	else
		if self.eventsRegistered then
			LBP:UnregisterEvent("SPELL_ACTIVATION_OVERLAY_GLOW_SHOW", self)
			LBP:UnregisterEvent("SPELL_ACTIVATION_OVERLAY_GLOW_HIDE", self)
			self.eventsRegistered = nil
		end
	end

	if spellID and LBP:IsSpellOverlayed(spellID) then
		LCG.ShowOverlayGlow(self)
	else
		LCG.HideOverlayGlow(self)
	end
end

local function OverlayShow(self, spellID, texture, positions, scale, r, g, b)
	LBP:ShowAllOverlays(self, spellID, texture, positions, scale, r, g, b)
end

local function OverlayHide(self, spellID)
	if spellID then
		LBP:HideOverlays(self, spellID)
	else
		LBP:HideAllOverlays(self)
	end
end

function VP:ToggleTestFrame()
	self.overlayFrame.test = not self.overlayFrame.test

	if self.overlayFrame.test then
		LBP:HideAllOverlays(self.overlayFrame)

		local path = LBP.mediaPath .. [[overlay\]]
		local foundTop, foundLeft

		for _, data in ipairs(LBP_Data.OverlayTextures[LBP.playerClass]) do
			if not foundTop and find(data[3], "Top") then
				foundTop = true
				LBP:ShowAllOverlays(self.overlayFrame, 100000, path .. data[2], data[3], data[4], data[5], data[6], data[7])
			elseif not foundLeft and find(data[3], "Left") then
				foundLeft = true
				LBP:ShowAllOverlays(self.overlayFrame, 100001, path .. data[2], data[3], data[4], data[5], data[6], data[7])
			end

			if foundTop and foundLeft then
				break
			end
		end

		self:RegisterEvent("PLAYER_REGEN_DISABLED", "ToggleTestFrame")
	else
		LBP:HideAllOverlays(self.overlayFrame)
		self:UnregisterEvent("PLAYER_REGEN_DISABLED")
	end
end

function VP:ToggleButtonGlow()
	if not LBP.isClassSupported then return end

	LBP.disableButtonGlow = not (E.private.actionbar.enable and E.db.visualProcs.buttonGlow.enable)

	if E.private.actionbar.enable and E.db.visualProcs.buttonGlow.enable then
		LAB.RegisterCallback(LBP, "OnButtonUpdate", function(_, button)
			UpdateOverlayGlow(button)
		end)
	else
		LAB.UnregisterCallback(LBP, "OnButtonUpdate")

		LBP:DisableButtonGlows()
	end

	self:UpdateState()
end

function VP:UpdateOverlay()
	if not LBP.isClassSupported then return end

	local scale = E.db.visualProcs.overlay.scale

	LBP.overlay.sizeScale = scale
	LBP.overlay.longSide = 256 * scale
	LBP.overlay.shortSide = 128 * scale

	self.overlayFrame:SetSize(256 * scale, 256 * scale)

	for _, overlayList in pairs(LBP.overlay.inUse) do
		if overlayList then
			for i = 1, #overlayList do
				LBP:OverlayPointSize(self.overlayFrame, overlayList[i], 1)
			end
		end
	end
end

function VP:UpdateSettings()
	if not LBP.isClassSupported then return end

	LBP.disableSound = E.db.visualProcs.overlay.disableSound
end

function VP:ToggleOverlay()
	if not LBP.isClassSupported then return end

	LBP.disableOverlay = not E.db.visualProcs.overlay.enable

	if E.db.visualProcs.overlay.enable then
		LBP:RegisterEvent("SPELL_ACTIVATION_OVERLAY_SHOW", self.overlayFrame, OverlayShow)
		LBP:RegisterEvent("SPELL_ACTIVATION_OVERLAY_HIDE", self.overlayFrame, OverlayHide)
		self.overlayFrame:Show()
	else
		LBP:UnregisterEvent("SPELL_ACTIVATION_OVERLAY_SHOW", self.overlayFrame)
		LBP:UnregisterEvent("SPELL_ACTIVATION_OVERLAY_HIDE", self.overlayFrame)

		LBP:DisableOverlays()
		self:UnregisterAllEvents()
		self.overlayFrame.test = false
		self.overlayFrame:Hide()
	end

	self:UpdateState()
end

function VP:UpdateState()
	if LBP.disableOverlay and LBP.disableButtonGlow then
		if LBP:isEnabled() then
			LBP:Disable()
		end
	else
		if not LBP:isEnabled() then
			LBP:Enable()
		end
	end
end

function VP:Initialize()
	if not E.private.enhanced.visualProcs then return end

	LBP.mediaPath = [[Interface\AddOns\ElvUI_Enhanced\Libraries\LibBlizzardProcs\textures\]]

	self.overlayFrame = CreateFrame("Frame", "ElvUI_VisualProcsOverlay", UIParent)
	self.overlayFrame:Point("CENTER")

	self:UpdateSettings()
	self:ToggleButtonGlow()
	self:UpdateOverlay()
	self:ToggleOverlay()

	self.Initialized = true
end

local function InitializeCallback()
	VP:Initialize()
end

E:RegisterModule(VP:GetName(), InitializeCallback)
