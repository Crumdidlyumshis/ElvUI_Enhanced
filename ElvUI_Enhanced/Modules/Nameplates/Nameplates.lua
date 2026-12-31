local E, L, V, P, G = unpack(ElvUI)
local ENP = E:NewModule("Enhanced_NamePlates", "AceHook-3.0", "AceEvent-3.0")
local NP = E:GetModule("NamePlates")
local M = E:GetModule("Misc")
local CH = E:GetModule("Chat")

local ipairs, next, pairs = ipairs, next, pairs
local sub, gsub = string.sub, string.gsub
local match, gmatch, format, lower = string.match, string.gmatch, string.format, string.lower
local tinsert, tremove = table.insert, table.remove

local CreateFrame = CreateFrame
local GetTime = GetTime
local UnitClass = UnitClass
local UnitIsPlayer = UnitIsPlayer
local UnitName = UnitName
local UnitReaction = UnitReaction
local ICON_LIST = ICON_LIST
local ICON_TAG_LIST = ICON_TAG_LIST
local UNKNOWN = UNKNOWN

local classMap = {}

function ENP:UPDATE_MOUSEOVER_UNIT()
	if not UnitIsPlayer("mouseover") or UnitReaction("mouseover", "player") == 2 then return end

	local name, realm = UnitName("mouseover")
	if realm or not name or name == UNKNOWN then return end

	local _, class = UnitClass("mouseover")
	EnhancedDB.UnitClass[name] = classMap[class]
end

-- Class Cache
local function UnitClassHook(self, frame, unitType)
	local class = ENP.hooks[NP].UnitClass(self, frame, unitType)
	if not class and unitType == "FRIENDLY_PLAYER" then
		class = CLASS_SORT_ORDER[EnhancedDB.UnitClass[frame.UnitName]]
	end

	return class
end

function ENP:ClassCache()
	if E.db.enhanced.nameplates.classCache then
		if not self:IsHooked(NP, "UnitClass") then
			self:RawHook(NP, "UnitClass", UnitClassHook)
		end
	else
		if self:IsHooked(NP, "UnitClass") then
			self:Unhook(NP, "UnitClass")
		end
	end
end

-- Smooth Scaling
local SCALE_DURATION = 0.2
local scalingPlates, shownPlates = {}, {}
local plateTexts, textInfo = {}, {}
local settingFont

local function SetTextScale(text, info, scale)
	if info.scale == scale then return end
	info.scale = scale

	if info.font and info.size > 0 then -- some have no font until they are used
		settingFont = true
		text:SetFont(info.font, info.size * scale, info.flags)
		settingFont = nil
	end
end

local function SetFontHook(text, font, size, flags)
	if settingFont then return end

	local info = textInfo[text]
	local scale = info.scale
	info.font, info.size, info.flags, info.scale = font, size, flags, 1
	SetTextScale(text, info, scale)
end

local function CollectTexts(object, texts, skip)
	for _, region in ipairs({object:GetRegions()}) do
		if region:IsObjectType("FontString") then
			if not textInfo[region] then
				local font, size, flags = region:GetFont()
				textInfo[region] = {font = font, size = size, flags = flags, scale = 1}
				hooksecurefunc(region, "SetFont", SetFontHook)
			end

			texts[region] = not skip
		end
	end

	for _, child in ipairs({object:GetChildren()}) do
		CollectTexts(child, texts, skip or child.keepSize)
	end
end

local function SetKeepSize(element, keep, scale)
	if not element then return end

	element.keepSize = keep or nil
	element:SetScale(keep and scale or 1)
end

-- the parts which should not follow the scale of the nameplate get the opposite one
local function UpdateKeptSizes(frame, collect)
	local db = E.db.enhanced.nameplates
	local scale = E.uiscale / frame:GetScale()

	SetKeepSize(frame.CastBar, db.keepCastBarSize, scale)
	SetKeepSize(frame.Auras, db.keepAuraSize, scale)
	SetKeepSize(frame.Buffs, db.keepAuraSize, scale)
	SetKeepSize(frame.Debuffs, db.keepAuraSize, scale)

	local texts = plateTexts[frame]
	if collect and db.keepTextSize and (texts or scale ~= 1 or scalingPlates[frame]) then
		if not texts then
			texts = {}
			plateTexts[frame] = texts
		end

		CollectTexts(frame, texts)
	end

	if texts then
		for text, keep in pairs(texts) do
			SetTextScale(text, textInfo[text], keep and db.keepTextSize and scale or 1)
		end
	end
end

local scaleFrame = CreateFrame("Frame")
scaleFrame:Hide()
scaleFrame:SetScript("OnUpdate", function(self, elapsed)
	for frame, info in pairs(scalingPlates) do
		info.elapsed = info.elapsed + elapsed

		if not frame.currentScale then -- hidden
			scalingPlates[frame] = nil
		elseif info.elapsed >= SCALE_DURATION then
			frame:SetScale(info.to)
			scalingPlates[frame] = nil
			UpdateKeptSizes(frame)
		else
			frame:SetScale(info.from + (info.to - info.from) * (info.elapsed / SCALE_DURATION))
			UpdateKeptSizes(frame)
		end
	end

	if not next(scalingPlates) then
		self:Hide()
	end
end)

local function ScalePlateHook(self, frame, scale)
	if frame.currentScale == scale then return end

	if not frame.currentScale then -- the nameplate just appeared or got updated
		shownPlates[frame] = GetTime()
	end

	local from, info = frame:GetScale(), scalingPlates[frame]
	ENP.hooks[NP].ScalePlate(self, frame, scale)

	if not E.db.enhanced.nameplates.smoothScale or frame == NP.TestFrame or GetTime() - (shownPlates[frame] or 0) < 0.1 then
		scalingPlates[frame] = nil
		UpdateKeptSizes(frame, true)
		return
	end

	if not info then
		info = {}
		scalingPlates[frame] = info
	end

	info.from, info.to, info.elapsed = from, frame:GetScale(), 0
	frame:SetScale(from)
	UpdateKeptSizes(frame, true)
	scaleFrame:Show()
end

local function Construct_AuraIconHook(_, parent)
	local frame = parent:GetParent()
	if frame.currentScale then
		UpdateKeptSizes(frame, true)
	end
end

function ENP:SmoothScale()
	local db = E.db.enhanced.nameplates
	local hooked = self:IsHooked(NP, "ScalePlate")

	if not db.smoothScale then
		for frame, info in pairs(scalingPlates) do
			if frame.currentScale then
				frame:SetScale(info.to)
			end
			scalingPlates[frame] = nil
		end
	end

	if db.smoothScale or db.keepTextSize or db.keepCastBarSize or db.keepAuraSize then
		if not hooked then
			self:RawHook(NP, "ScalePlate", ScalePlateHook)
			self:SecureHook(NP, "Construct_AuraIcon", Construct_AuraIconHook)
		end
	elseif hooked then
		self:Unhook(NP, "ScalePlate")
		self:Unhook(NP, "Construct_AuraIcon")
	else
		return
	end

	for plate in pairs(NP.CreatedPlates) do
		if plate.UnitFrame then
			UpdateKeptSizes(plate.UnitFrame, true)
		end
	end
end

-- Title Cache, ElvUI only knows the guilds and titles until you log out
function ENP:TitleCache()
	if E.db.enhanced.nameplates.rememberTitles then
		if NP.GuildByName ~= EnhancedDB.Guilds then
			NP.GuildByName = E:CopyTable(EnhancedDB.Guilds, NP.GuildByName)
			NP.TitleByName = E:CopyTable(EnhancedDB.Titles, NP.TitleByName)
		end
	elseif NP.GuildByName == EnhancedDB.Guilds then
		NP.GuildByName = E:CopyTable({}, NP.GuildByName)
		NP.TitleByName = E:CopyTable({}, NP.TitleByName)
	end
end

-- Chat Bubbles
local events = {
	"CHAT_MSG_GUILD",
	"CHAT_MSG_OFFICER",
	"CHAT_MSG_PARTY",
	"CHAT_MSG_PARTY_LEADER",
	"CHAT_MSG_RAID",
	"CHAT_MSG_RAID_LEADER",
	"CHAT_MSG_RAID_WARNING",
	"CHAT_MSG_BATTLEGROUND",
	"CHAT_MSG_BATTLEGROUND_LEADER",
	"CHAT_MSG_CHANNEL",
	"CHAT_MSG_SAY",
	"CHAT_MSG_YELL",
	"CHAT_MSG_MONSTER_SAY",
	"CHAT_MSG_MONSTER_YELL"
}

local bubbleList = {}
local delayFrame = CreateFrame("Frame")
delayFrame:Hide()
delayFrame:SetScript("OnUpdate", function(self, elapsed)
	local i, frame = 1

	while bubbleList[i] do
		frame = bubbleList[i]
		frame.delay = frame.delay - elapsed

		if frame.delay <= 0 then
			frame.delay = 0
			E:UIFrameFadeOut(frame, .2, frame:GetAlpha(), 0)
			tremove(bubbleList, i)
		else
			i = i + 1
		end
	end

	if #bubbleList == 0 then
		self:Hide()
	end
end)

local function SetBubbleDelay(frame, delay)
	local found

	if #bubbleList > 0 then
		for _, v in ipairs(bubbleList) do
			if v == frame then
				v.delay = delay
				found = true
				break
			end
		end
	end

	if not found then
		frame.delay = delay
		tinsert(bubbleList, frame)
		delayFrame:Show()
	end
end

local inactiveBubbles = {}

local function ReleaseBubble(frame)
	inactiveBubbles[#inactiveBubbles + 1] = frame
	frame.parent.bubbleFrame = nil
	frame:Hide()
end

local function FadeClosure(frame)
	if frame.fadeInfo.mode == "OUT" then
		ReleaseBubble(frame)
	end
end

local function CreateBubble()
	local frame = CreateFrame("Frame")
	frame:SetFrameStrata("BACKGROUND")
	frame:Hide()
	frame.text = frame:CreateFontString()
	frame.text:SetJustifyH("CENTER")
	frame.text:SetJustifyV("MIDDLE")
	frame.text:SetWordWrap(true)
	frame.text:SetNonSpaceWrap(true)
	frame:SetPoint("TOPLEFT", frame.text, -15, 15)
	frame:SetPoint("BOTTOMRIGHT", frame.text, 15, -15)
	M:SkinBubble(frame)

	frame.delay = 0
	frame.FadeObject = {
		finishedFuncKeep = true,
		finishedArg1 = frame,
		finishedFunc = FadeClosure
	}

	return frame
end

local function AcquireBubble()
	local numInactiveObjects = #inactiveBubbles
	if numInactiveObjects > 0 then
		local frame = inactiveBubbles[numInactiveObjects]
		inactiveBubbles[numInactiveObjects] = nil
		return frame
	end

	return CreateBubble()
end

local function replaceIconTags(value)
	value = lower(value)
	if ICON_TAG_LIST[value] and ICON_LIST[ICON_TAG_LIST[value]] then
		return format("%s0|t", ICON_LIST[ICON_TAG_LIST[value]])
	end
end

function ENP:AddBubbleMessage(frame, msg, author, guid)
	if E.private.general.chatBubbleName then
		M:AddChatBubbleName(frame, guid, author)
	else
		frame.Name:SetText()
	end

	frame.text:SetText(msg)

	if frame.text:GetStringWidth() > 300 then
		frame.text:SetWidth(300)
	end

	local rebuiltString

	if E.private.chat.enable and E.private.general.classColorMentionsSpeech then
		local classColorTable, lowerCaseWord, isFirstWord, tempWord, wordMatch, classMatch
		if msg and match(msg, "%s-%S+%s*") then
			for word in gmatch(msg, "%s-%S+%s*") do
				tempWord = gsub(word, "^[%s%p]-([^%s%p]+)([%-]?[^%s%p]-)[%s%p]*$","%1%2")
				lowerCaseWord = lower(tempWord)

				classMatch = CH.ClassNames[lowerCaseWord]
				wordMatch = classMatch and lowerCaseWord

				if wordMatch and not E.global.chat.classColorMentionExcludedNames[wordMatch] then
					classColorTable = CUSTOM_CLASS_COLORS and CUSTOM_CLASS_COLORS[classMatch] or RAID_CLASS_COLORS[classMatch]
					word = gsub(word, gsub(tempWord, "%-","%%-"), format("\124cff%.2x%.2x%.2x%s\124r", classColorTable.r*255, classColorTable.g*255, classColorTable.b*255, tempWord))
				end

				if not isFirstWord then
					rebuiltString = word
					isFirstWord = true
				else
					rebuiltString = format("%s%s", rebuiltString, word)
				end
			end
		end
	end

	if msg then
		rebuiltString = gsub(rebuiltString or msg, "{([^}]+)}", replaceIconTags)
	end

	if rebuiltString then
		frame.text:SetText(rebuiltString)
	end
end

function ENP:FindNameplateByChatMsg(event, msg, author, _, _, _, _, _, channelID, _, _, _, guid)
	if author == UnitName("player") or not author then return end
	if not next(NP.VisiblePlates) then return end

	local chatType = sub(event, 10)
	if sub(chatType, 1, 7) == "CHANNEL" then
		chatType = "CHANNEL"..channelID
	end

	local info = ChatTypeInfo[chatType]
	if not info then return end

	for frame in pairs(NP.VisiblePlates) do
		if frame.UnitName == author then
			local bubbleFrame
			if not frame.bubbleFrame then
				bubbleFrame = AcquireBubble()
				frame.bubbleFrame = bubbleFrame
				bubbleFrame.text:ClearAllPoints()
				bubbleFrame.text:SetPoint("BOTTOM", frame, "TOP", 0, 20)
				bubbleFrame:Show()
				E:UIFrameFadeIn(bubbleFrame, .2, 0, 1)
			else
				bubbleFrame = frame.bubbleFrame
			end

			bubbleFrame.parent = frame

			bubbleFrame.text:SetSize(0, 0)
			bubbleFrame.text:SetTextColor(info.r, info.g, info.b)
			bubbleFrame.author = author

			if E.private.general.chatBubbles == "backdrop" then
				if E.PixelMode then
					bubbleFrame:SetBackdropBorderColor(info.r, info.g, info.b)
				else
					local r, g, b = info.r, info.g, info.b
					bubbleFrame.bordertop:SetTexture(r, g, b)
					bubbleFrame.borderbottom:SetTexture(r, g, b)
					bubbleFrame.borderleft:SetTexture(r, g, b)
					bubbleFrame.borderright:SetTexture(r, g, b)
				end
			end

			ENP:AddBubbleMessage(bubbleFrame, msg, author, guid)

			if bubbleFrame.delay == 0 then
				E:UIFrameFadeRemoveFrame(bubbleFrame)
				E:UIFrameFadeIn(bubbleFrame, .2, bubbleFrame:GetAlpha(), 1)
			end

			local _, delayMult = gsub(msg, "%s+", "")
			SetBubbleDelay(bubbleFrame, 2 + (0.5 * delayMult))
		end
	end
end

local function OnShowHook(frame, ...)
	ENP.hooks[NP].OnShow(frame, ...)

	if frame.UnitFrame.bubbleFrame then
		frame.UnitFrame.bubbleFrame = nil
	end

	if #bubbleList > 0 then
		for _, bubbleFrame in ipairs(bubbleList) do
			if frame.UnitFrame.UnitName == bubbleFrame.author then
				frame.UnitFrame.bubbleFrame = bubbleFrame
				bubbleFrame.parent = frame.UnitFrame

				bubbleFrame.text:ClearAllPoints()
				bubbleFrame.text:SetPoint("BOTTOM", frame.UnitFrame, "TOP", 0, 20)
				bubbleFrame:Show()
				break
			end
		end
	end
end

local function OnHideHook(frame)
	if frame.UnitFrame.bubbleFrame then
		frame.UnitFrame.bubbleFrame:Hide()
	end
end

function ENP:ChatBubbles()
	if E.db.enhanced.nameplates.chatBubbles then
		for _, event in ipairs(events) do
			ENP:RegisterEvent(event, "FindNameplateByChatMsg")
		end
	else
		for _, event in ipairs(events) do
			ENP:UnregisterEvent(event)
		end
	end
end

function ENP:UpdateAllSettings()
	self:ClassCache()
	self:SmoothScale()
	self:ChatBubbles()
	self:TitleCache()

	if E.db.enhanced.nameplates.classCache then
		self:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
	else
		self:UnregisterEvent("UPDATE_MOUSEOVER_UNIT")
	end

	if E.db.enhanced.nameplates.chatBubbles then
		if not ENP:IsHooked(NP, "OnHide") then
			ENP:Hook(NP, "OnHide", OnHideHook)
		end
		if not ENP:IsHooked(NP, "OnShow") then
			ENP:RawHook(NP, "OnShow", OnShowHook, true)
		end
	else
		if ENP:IsHooked(NP, "OnHide") then
			ENP:Unhook(NP, "OnHide")
		end
		if ENP:IsHooked(NP, "OnShow") then
			ENP:Unhook(NP, "OnShow")
		end
	end
end

function ENP:Initialize()
	EnhancedDB.UnitClass = EnhancedDB.UnitClass or {}
	EnhancedDB.Guilds = EnhancedDB.Guilds or {}
	EnhancedDB.Titles = EnhancedDB.Titles or {}

	for i, class in ipairs(CLASS_SORT_ORDER) do
		classMap[class] = i
	end

	ENP:UpdateAllSettings()
end

local function InitializeCallback()
	ENP:Initialize()
end

E:RegisterModule(ENP:GetName(), InitializeCallback)
