local E, L, V, P, G = unpack(ElvUI)
local mod = E:NewModule("Enhanced_Blizzard", "AceHook-3.0", "AceEvent-3.0")

function mod:Initialize()
	if self.DeathRecap then
		self:DeathRecap()
	end

	if self.LuaErrors then
		self:LuaErrors()
	end

	if self.EventLogInitialize then
		self:EventLogInitialize()
	end

	if self.FrameStackInitialize then
		self:FrameStackInitialize()
	end

	self:AddonList()
	self:DressUpFrame()
	self:ErrorFrameToggle()
end

local function InitializeCallback()
	mod:Initialize()
end

E:RegisterModule(mod:GetName(), InitializeCallback)