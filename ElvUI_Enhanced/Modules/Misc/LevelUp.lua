local E, L, V, P, G = unpack(ElvUI)
local EE = E:GetModule("ElvUI_Enhanced")
EE.LevelUpFound = true
if EE:IsOff("levelUp") then return end

local LU = E:NewModule("Enhanced_LevelUp", "AceEvent-3.0")
local LSM = E.Libs.LSM

local _G = _G
local format, min = string.format, math.min
local concat, wipe = table.concat, table.wipe
local select, tonumber = select, tonumber

local CreateFrame = CreateFrame
local Screenshot = Screenshot
local UnitLevel = UnitLevel

local WIDTH, HEIGHT = 420, 96
local FADE_IN, FADE_OUT = 0.6, 1.2

local lines = {}

-- a texture which fades out to the left and to the right, made of two halves
local function CreateBand(parent, layer, height)
	local band = {}
	for index, point in ipairs({"RIGHT", "LEFT"}) do
		local half = parent:CreateTexture(nil, layer)
		half:SetTexture(E.media.blankTex)
		half:SetHeight(height)
		half.point = point
		band[index] = half
	end

	return band
end

local function SetBandColor(band, r, g, b, a)
	band[1]:SetGradientAlpha("HORIZONTAL", r, g, b, 0, r, g, b, a)
	band[2]:SetGradientAlpha("HORIZONTAL", r, g, b, a, r, g, b, 0)
end

local function SetBandWidth(band, width)
	band[1]:SetWidth(width / 2)
	band[2]:SetWidth(width / 2)
end

local function SetBandPoint(band, anchor, relativePoint)
	for _, half in ipairs(band) do
		half:SetPoint(half.point, anchor, relativePoint)
	end
end

local function OnUpdate(frame, elapsed)
	frame.time = frame.time + elapsed

	local remaining = frame.duration + FADE_IN + FADE_OUT - frame.time
	if remaining <= 0 then
		frame:Hide()
		return
	end

	local progress = min(frame.time / FADE_IN, 1)
	frame:SetAlpha(min(progress, remaining / FADE_OUT))

	if frame.progress ~= progress then -- the lines grow from the middle
		frame.progress = progress

		local width = WIDTH * (1 - (1 - progress) * (1 - progress))
		SetBandWidth(frame.top, width)
		SetBandWidth(frame.bottom, width)
	end

	if frame.screenshot and progress == 1 then
		frame.screenshot = false
		Screenshot()
	end
end

-- health, mana, talent points and the five stats, in the order of the event
local function GetDetails(db, health, mana, talents, ...)
	wipe(lines)

	if db.talents and (talents or 0) > 0 then
		lines[#lines + 1] = format("|cff40c057%s|r", format(_G.LEVEL_UP_CHAR_POINTS, talents))
	end

	if db.stats and health then
		local stats = format("+%d %s", health, _G.HEALTH)
		if (mana or 0) > 0 then
			stats = format("%s   +%d %s", stats, mana, _G.MANA)
		end
		lines[#lines + 1] = stats

		stats = ""
		for i = 1, 5 do
			local value = select(i, ...)
			if value and value > 0 then
				stats = format("%s%s+%d %s", stats, stats ~= "" and "   " or "", value, _G["SPELL_STAT"..i.."_NAME"])
			end
		end

		if stats ~= "" then
			lines[#lines + 1] = stats
		end
	end

	return concat(lines, "\n")
end

function LU:Show(level, ...)
	local db, frame = E.db.enhanced.levelUp, self.frame

	frame.level:SetFormattedText("%s %d", _G.LEVEL, level)
	frame.details:SetText(GetDetails(db, ...))

	-- another level while it is shown only starts the time again
	frame.time = frame:IsShown() and min(frame.time, FADE_IN) or 0
	frame.progress = nil
	frame.duration = db.duration
	OnUpdate(frame, 0)
	frame:Show()
end

function LU:PLAYER_LEVEL_UP(_, level, ...)
	self.frame.screenshot = E.db.enhanced.levelUp.screenshot
	self:Show(tonumber(level) or UnitLevel("player") + 1, ...)
end

function LU:Test()
	self.frame.screenshot = false
	self:Show(UnitLevel("player"), 120, 90, 1, 2, 1, 3, 1, 2)
end

function LU:UpdateSettings()
	if not self.Initialized then return end

	local db, frame = E.db.enhanced.levelUp, self.frame
	local color = db.classColor and E:ClassColor(E.myclass, true) or db.color
	local font = LSM:Fetch("font", db.font)

	self.holder:Size(WIDTH * db.scale, HEIGHT * db.scale)
	frame:SetScale(db.scale)

	SetBandColor(frame.background, 0, 0, 0, 0.6)
	SetBandColor(frame.top, color.r, color.g, color.b, 1)
	SetBandColor(frame.bottom, color.r, color.g, color.b, 1)

	frame.header:FontTemplate(font, 18, db.fontOutline)
	frame.level:FontTemplate(font, 32, db.fontOutline)
	frame.level:SetTextColor(color.r, color.g, color.b)
	frame.details:FontTemplate(font, 13, db.fontOutline)
end

function LU:CreateBanner()
	self.holder = CreateFrame("Frame", "ElvUI_EnhancedLevelUp", E.UIParent)
	self.holder:Point("TOP", E.UIParent, "TOP", 0, -160)
	self.holder:Size(WIDTH, HEIGHT)

	local frame = CreateFrame("Frame", nil, self.holder)
	frame:SetFrameStrata("HIGH")
	frame:SetPoint("CENTER")
	frame:SetWidth(WIDTH)
	frame:SetHeight(HEIGHT)
	frame:Hide()
	frame:SetScript("OnUpdate", OnUpdate)
	self.frame = frame

	frame.background = CreateBand(frame, "BACKGROUND", HEIGHT)
	SetBandPoint(frame.background, frame, "CENTER")
	SetBandWidth(frame.background, WIDTH)

	frame.top = CreateBand(frame, "ARTWORK", 2)
	SetBandPoint(frame.top, frame, "TOP")

	frame.bottom = CreateBand(frame, "ARTWORK", 2)
	SetBandPoint(frame.bottom, frame, "BOTTOM")

	frame.header = frame:CreateFontString(nil, "OVERLAY")
	frame.header:FontTemplate()
	frame.header:SetPoint("TOP", 0, -16)
	frame.header:SetText(L["You've Reached"])

	frame.level = frame:CreateFontString(nil, "OVERLAY")
	frame.level:FontTemplate()
	frame.level:SetPoint("TOP", frame.header, "BOTTOM", 0, -8)

	frame.details = frame:CreateFontString(nil, "OVERLAY")
	frame.details:FontTemplate()
	frame.details:SetPoint("TOP", frame, "BOTTOM", 0, -8)
	frame.details:SetSpacing(4)

	E:CreateMover(self.holder, "EnhancedLevelUpMover", L["Level Up"], nil, nil, nil, "ALL,GENERAL", nil, "enhanced,blizzard,levelUp")
end

function LU:Initialize()
	if not E.private.enhanced.levelUp or EE:IsStandalone("NewLevelFrame") then return end

	self:CreateBanner()
	self.Initialized = true
	self:UpdateSettings()

	self:RegisterEvent("PLAYER_LEVEL_UP")
end

local function InitializeCallback()
	LU:Initialize()
end

E:RegisterModule(LU:GetName(), InitializeCallback)
