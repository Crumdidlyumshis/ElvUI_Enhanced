local E, L, V, P, G = unpack(ElvUI)
local EE = E:GetModule("ElvUI_Enhanced")
EE.FriendToastsFound = true
if EE:IsStandalone("BNetToast") or EE:IsOff("friendToasts") then return end

-- Based on BNetToast by Bonho and Bunny67
local FT = E:NewModule("Enhanced_FriendToasts", "AceEvent-3.0", "AceHook-3.0")

local _G = _G
local format, gsub, match, trim = string.format, string.gsub, string.match, string.trim
local abs, ceil, cos, max, min, pi = math.abs, math.ceil, math.cos, math.max, math.min, math.pi
local ipairs, pairs, tinsert, tremove, wipe = ipairs, pairs, table.insert, table.remove, wipe

local LCG = E.Libs.CustomGlow

local BNConnected = BNConnected
local CreateFrame = CreateFrame
local GetFriendInfo = GetFriendInfo
local GetGuildRosterInfo = GetGuildRosterInfo
local GetNumFriends = GetNumFriends
local GetNumGuildMembers = GetNumGuildMembers
local GuildRoster = GuildRoster
local InCombatLockdown = InCombatLockdown
local InviteUnit = InviteUnit
local IsInGuild = IsInGuild
local IsShiftKeyDown = IsShiftKeyDown
local PlaySound = PlaySound
local SendChatMessage = SendChatMessage

local CLASS_ICON_TCOORDS = CLASS_ICON_TCOORDS
local CLASS_ICONS = [[Interface\Glues\CharacterCreate\UI-CharacterCreate-Classes]]
local TOAST_ICONS = [[Interface\FriendsFrame\UI-Toast-ToastIcons]]
local ICON_SIZE, ICON_SPACING = 34, 8
local TEXT_OFFSET = ICON_SIZE + ICON_SPACING * 2
local MAX_LINE_WIDTH = (BN_TOAST_MAX_LINE_WIDTH or 196) - (TEXT_OFFSET - 44) -- the text of the game starts at 44
local BREATH_TIME = 2.4
local RAINBOW_TIME, RAINBOW_PIECE = 4, 6
local SHINES, SHINE_TIME, SHINE_LENGTH = 2, 1.2, 190
local SWIPE_TIME, SWIPE_LENGTH, SWIPE_ROWS, SWIPE_ALPHA = 1, 220, 10, 0.65
local FLASH_START, FLASH_TIME, FLASH_ALPHA = 0.85, 0.8, 0.6
local GRADIENT = [[Interface\AddOns\ElvUI_Enhanced\Media\Textures\Shine]]
local BORDER_KEY = "FriendToasts"

local queue, classes, whispers = {}, {}, {}
local shown -- the toast of ours which is visible
local menuOpen -- its right-click menu

local classFiles = {}
for file, name in pairs(LOCALIZED_CLASS_NAMES_MALE) do classFiles[name] = file end
for file, name in pairs(LOCALIZED_CLASS_NAMES_FEMALE) do classFiles[name] = file end

local function GetPattern(text)
	text = gsub(text, "%%%d?%$?s", "\001")
	text = gsub(text, "[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")

	return "^"..gsub(text, "\001", "(.+)").."$"
end

local ONLINE = GetPattern(ERR_FRIEND_ONLINE_SS)
local OFFLINE = GetPattern(ERR_FRIEND_OFFLINE_S)

local function GetGuildInfo(name)
	if not IsInGuild() then return end

	for i = 1, GetNumGuildMembers(true) do
		local member, _, _, level, _, zone, _, _, _, _, classFile = GetGuildRosterInfo(i)
		if member == name then
			return level, classFile, zone
		end
	end
end

function FT:GetInfo(name)
	local friend, level, class, zone, connected = GetFriendInfo(name)
	if friend and connected then
		return level, classFiles[class], zone
	end

	level, class, zone = GetGuildInfo(name)
	return level, class or classes[name], zone
end

-- the name and if it came online, nothing when there should not be a toast
function FT:ParseMessage(message)
	if not message then return end

	local db = E.db.enhanced.friendToasts
	local name, online = match(message, ONLINE), true
	if not name then
		name, online = match(message, OFFLINE), false
	end

	if not name or not db[online and "online" or "offline"] then return end
	if not db.combat and InCombatLockdown() then return end
	if not db[GetFriendInfo(name) and "friends" or "guild"] then return end

	return name, online
end

-- until the toast is gone
local function BreatheGlow(self, elapsed)
	self.timer = (self.timer + elapsed * E.db.enhanced.friendToasts.animationSpeed) % BREATH_TIME

	local alpha = self.solid and 1 or (1 - cos(self.timer / BREATH_TIME * 2 * pi)) / 2
	self:SetBackdropBorderColor(self.r, self.g, self.b, alpha)
	for _, layer in ipairs(self.layers) do
		layer:SetBackdropBorderColor(self.r, self.g, self.b, alpha)
	end
end

local function GetRainbow(hue)
	hue = (hue % 1) * 6

	return max(0, min(1, abs(hue - 3) - 1)), max(0, min(1, 2 - abs(hue - 2))), max(0, min(1, 2 - abs(hue - 4)))
end

-- the glow changes its color, the lines and sparkles have different ones which move along
local function UpdateRainbow(self, elapsed)
	self.timer = self.timer + elapsed * E.db.enhanced.friendToasts.animationSpeed

	local hue = self.timer / RAINBOW_TIME
	local glow = FT.Glow
	if glow and glow:IsShown() then
		glow.r, glow.g, glow.b = GetRainbow(hue)
	end

	local effects = FT.Effects
	local lines = effects["_PixelGlow"..BORDER_KEY] or effects["_AutoCastGlow"..BORDER_KEY]
	if lines then
		local count = lines.info.N
		for i, texture in ipairs(lines.textures) do
			local r, g, b = GetRainbow(hue + (i % count) / count)
			texture:SetVertexColor(r, g, b, 1)
		end
	end
end

-- an animation also changes the alpha of all children and can leave them invisible, so the effects are not children of the toast
local function UpdateEffects(self)
	self:SetAlpha(_G.BNToastFrame:GetAlpha())
end

local function CreateEffects(toast)
	local effects = CreateFrame("Frame", nil, E.UIParent)
	effects:SetFrameStrata(toast:GetFrameStrata())
	effects:SetFrameLevel(toast:GetFrameLevel())
	effects:SetAllPoints(toast)
	effects:SetScript("OnUpdate", UpdateEffects)
	effects:Hide()

	return effects
end

local function CreateGlow(effects)
	local glow = effects:CreateShadow(8, true)
	glow:SetScript("OnUpdate", BreatheGlow)

	-- more on top of it, they make it brighter towards the border
	glow.layers = {}
	for i, size in ipairs({7, 5, 4}) do
		local layer = effects:CreateShadow(size, true)
		layer:SetParent(glow)
		layer:SetFrameLevel(glow:GetFrameLevel())
		glow.layers[i] = layer
	end

	return glow
end

-- same as the border of SetTemplate
local function GetBorderSize()
	return E:Scale(E.twoPixelsPlease and 2 or 1)
end

local function CreateOverlay(effects, onUpdate)
	local frame = CreateFrame("Frame", nil, effects)
	frame:SetAllPoints()
	frame:SetFrameLevel(effects:GetFrameLevel() + 8)
	frame:SetScript("OnUpdate", onUpdate)

	return frame
end

-- the part of the gradient from start on which is on this side, an image because SetGradientAlpha does not show everywhere
local function UpdatePiece(piece, start, size, first, length, r, g, b, a)
	local from, to = max(start, first), min(start + size, first + length)
	if to <= from then
		piece:Hide()
		return
	end

	local p1, p2 = (from - start) / size, (to - start) / size
	piece:ClearAllPoints()
	if piece.vertical then -- turned, goes from the top to the bottom
		piece:SetPoint(piece.point, 0, first - from)
		piece:SetHeight(to - from)
		piece:SetTexCoord(p1, 0, p2, 0, p1, 1, p2, 1)
	else
		piece:SetPoint(piece.point, from - first, piece.offset or 0)
		piece:SetWidth(to - from)
		piece:SetTexCoord(p1, p2, 0, 1)
	end
	piece:SetVertexColor(r, g, b, a)
	piece:Show()
end

-- goes from the top left corner along both ways and meets in the bottom right one
local function MoveShine(self, elapsed)
	self.timer = self.timer + elapsed * E.db.enhanced.friendToasts.animationSpeed

	local progress = self.timer / SHINE_TIME
	if progress >= SHINES then
		self:Hide()
		return
	end

	local width, height = self:GetWidth(), self:GetHeight()
	local path = width + height
	local start = (progress % 1) * (path + SHINE_LENGTH) - SHINE_LENGTH
	local r, g, b = self.r, self.g, self.b
	if self.rainbow then
		r, g, b = GetRainbow(start / path)
	end

	UpdatePiece(self.top, start, SHINE_LENGTH, 0, width, r, g, b, 1)
	UpdatePiece(self.right, start, SHINE_LENGTH, width, height, r, g, b, 1)
	UpdatePiece(self.left, start, SHINE_LENGTH, 0, height, r, g, b, 1)
	UpdatePiece(self.bottom, start, SHINE_LENGTH, height, width, r, g, b, 1)
end

local function CreateShine(effects)
	local shine = CreateOverlay(effects, MoveShine)

	for name, point in pairs({top = "TOPLEFT", left = "TOPLEFT", right = "TOPRIGHT", bottom = "BOTTOMLEFT"}) do
		local piece = shine:CreateTexture(nil, "OVERLAY")
		piece:SetTexture(GRADIENT)
		piece:SetBlendMode("ADD")
		piece.point = point
		piece.vertical = name == "left" or name == "right"
		shine[name] = piece
	end

	return shine
end

local function StartShine(shine, color)
	local size = GetBorderSize()
	for _, name in ipairs({"top", "left", "right", "bottom"}) do
		local piece = shine[name]
		if piece.vertical then
			piece:SetWidth(size)
		else
			piece:SetHeight(size)
		end
	end

	shine.r, shine.g, shine.b = color.r, color.g, color.b
	shine.rainbow = E.db.enhanced.friendToasts.animationRainbow
	shine.timer = 0

	MoveShine(shine, 0)
	shine:Show()
end

-- like the moving border but without gaps, short pieces next to each other which pass their color on clockwise
local function MoveRainbow(self, elapsed)
	self.timer = self.timer + elapsed * E.db.enhanced.friendToasts.animationSpeed

	local move = self.timer / RAINBOW_TIME
	for i = 1, self.count do
		local piece = self.pieces[i]
		piece:SetVertexColor(GetRainbow(piece.position - move))
	end
end

local rainbowSides = {
	{point = "TOPLEFT", x = 1, y = 0},
	{point = "TOPRIGHT", x = 0, y = -1},
	{point = "BOTTOMRIGHT", x = -1, y = 0},
	{point = "BOTTOMLEFT", x = 0, y = 1}
}

local function StartRainbow(frame, effects)
	local width, height = effects:GetWidth(), effects:GetHeight()
	local around, position, index = 2 * (width + height), 0, 0
	local pixel, border = E:Scale(1), GetBorderSize()

	for _, side in ipairs(rainbowSides) do
		local horizontal = side.x ~= 0
		local length = horizontal and width or height
		local count = ceil(length / RAINBOW_PIECE)
		local size = length / count

		for i = 0, count - 1 do
			index = index + 1

			local piece = frame.pieces[index]
			if not piece then
				piece = frame:CreateTexture(nil, "OVERLAY")
				piece:SetTexture(E.media.blankTex)
				frame.pieces[index] = piece
			end

			local long = i < count - 1 and size + pixel or size -- overlaps the next one, no gaps from rounding
			piece.position = (position + (i + 0.5) * size) / around
			piece:ClearAllPoints()
			piece:SetPoint(side.point, side.x * i * size, side.y * i * size)
			piece:SetWidth(horizontal and long or border)
			piece:SetHeight(horizontal and border or long)
		end

		position = position + length
	end

	frame.count, frame.timer = index, 0
	MoveRainbow(frame, 0)
	frame:Show()
end

local function Smooth(progress)
	return progress * progress * (3 - 2 * progress)
end

-- a soft band from the top left to the bottom right corner, then a short flash which fades out
local function MoveSwipe(self, elapsed)
	self.timer = self.timer + elapsed * E.db.enhanced.friendToasts.animationSpeed

	local progress = self.timer / SWIPE_TIME
	local fade = (self.timer - SWIPE_TIME) / FLASH_TIME
	if fade >= 1 then
		self:Hide()
		return
	end

	local width = self:GetWidth()
	local path = width + self:GetHeight()
	local start = Smooth(min(progress, 1)) * (path + SWIPE_LENGTH) - SWIPE_LENGTH
	for _, row in ipairs(self.rows) do -- lower ones are later, this makes it diagonal
		local r, g, b = self.r, self.g, self.b
		if self.rainbow then
			r, g, b = GetRainbow((start + row.offset) / path)
		end
		UpdatePiece(row, start + row.offset, SWIPE_LENGTH, 0, width, r, g, b, SWIPE_ALPHA)
	end

	local light = 0
	if fade > 0 then
		light = 1 - Smooth(fade)
	elseif progress > FLASH_START then
		light = Smooth((progress - FLASH_START) / (1 - FLASH_START))
	end
	self.flash:SetVertexColor(self.r, self.g, self.b, light * FLASH_ALPHA)
end

local function CreateSwipe(frame)
	frame.rows = {}
	for i = 1, SWIPE_ROWS do
		local row = frame:CreateTexture(nil, "OVERLAY")
		row:SetTexture(GRADIENT)
		row:SetBlendMode("ADD")
		row.point = "TOPLEFT"
		frame.rows[i] = row
	end

	frame.flash = frame:CreateTexture(nil, "OVERLAY")
	frame.flash:SetTexture(E.media.blankTex)
	frame.flash:SetBlendMode("ADD")
	frame.flash:SetAllPoints()
end

local function StartSwipe(frame, effects, color)
	local pixel, height = E:Scale(1), effects:GetHeight()
	local size = ceil(height / SWIPE_ROWS / pixel) * pixel -- full pixels, there would be lines between the rows
	for i, row in ipairs(frame.rows) do
		local offset = (i - 1) * size
		row.offset = -offset
		row:SetHeight(max(min(size, height - offset), 0.001))
	end

	frame.rainbow = E.db.enhanced.friendToasts.animationRainbow
	frame.r, frame.g, frame.b = color.r, color.g, color.b
	if frame.rainbow then
		frame.r, frame.g, frame.b = 1, 1, 1
	end

	frame.timer = 0
	MoveSwipe(frame, 0)
	frame:Show()
end

function FT:StopAnimation()
	LCG.PixelGlow_Stop(self.Effects, BORDER_KEY)
	LCG.AutoCastGlow_Stop(self.Effects, BORDER_KEY)
	self.Effects:Hide()

	if self.Glow then self.Glow:Hide() end
	if self.Shine then self.Shine:Hide() end
	if self.Rainbow then self.Rainbow:Hide() end
	if self.RainbowBorder then self.RainbowBorder:Hide() end
	if self.Swipe then self.Swipe:Hide() end
end

function FT:StartAnimation()
	self:StopAnimation()

	local db = E.db.enhanced.friendToasts
	local effects, animation, speed = self.Effects, db.animation, db.animationSpeed
	if animation == "NONE" then return end

	UpdateEffects(effects)
	effects:Show()

	local color = db.animationClassColor and shown.color or db.animationColor
	if animation == "SHINE" or animation == "SHINEGLOW" then
		self.Shine = self.Shine or CreateShine(effects)
		StartShine(self.Shine, color)
	elseif animation == "RAINBOW" then
		if not self.RainbowBorder then
			self.RainbowBorder = CreateOverlay(effects, MoveRainbow)
			self.RainbowBorder.pieces = {}
		end
		StartRainbow(self.RainbowBorder, effects)
	elseif animation == "SWIPE" then
		if not self.Swipe then
			self.Swipe = CreateOverlay(effects, MoveSwipe)
			CreateSwipe(self.Swipe)
		end
		StartSwipe(self.Swipe, effects, color)
	elseif animation == "SPARKLES" then
		LCG.AutoCastGlow_Start(effects, {color.r, color.g, color.b, 1}, 8, 0.2 * speed, 1.2, 0, 0, BORDER_KEY)
	elseif animation == "BORDER" then
		LCG.PixelGlow_Start(effects, {color.r, color.g, color.b, 1}, 8, 0.25 * speed, nil, GetBorderSize(), 0, 0, false, BORDER_KEY)
	end

	if animation == "GLOW" or animation == "SOLIDGLOW" or animation == "SHINEGLOW" then
		self.Glow = self.Glow or CreateGlow(effects)

		local glow = self.Glow
		glow.timer = 0
		glow.solid = animation == "SOLIDGLOW"
		glow.r, glow.g, glow.b = color.r, color.g, color.b
		BreatheGlow(glow, 0)
		glow:Show()
	end

	if db.animationRainbow and (animation == "GLOW" or animation == "SOLIDGLOW" or animation == "SHINEGLOW" or animation == "BORDER" or animation == "SPARKLES") then
		if not self.Rainbow then
			self.Rainbow = CreateFrame("Frame", nil, effects)
			self.Rainbow:SetScript("OnUpdate", UpdateRainbow)
		end

		self.Rainbow.timer = 0
		UpdateRainbow(self.Rainbow, 0)
		self.Rainbow:Show()
	end
end

function FT:UpdateText()
	local name, online = shown.name, shown.online
	local db = E.db.enhanced.friendToasts
	local level, class, zone = shown.level, shown.class, shown.zone
	if not shown.test then
		level, class, zone = self:GetInfo(name)
	end

	local icon = _G.BNToastFrameIconTexture
	local coords = db.classIcon and class and CLASS_ICON_TCOORDS[class]
	if coords then
		icon:SetTexture(CLASS_ICONS)
		icon:SetTexCoord(coords[1] + 0.02, coords[2] - 0.02, coords[3] + 0.02, coords[4] - 0.02)
	else
		icon:SetTexture(TOAST_ICONS)
		icon:SetTexCoord(0, 0.25, 0.5, 1)
	end

	local top, bottom = _G.BNToastFrameTopLine, _G.BNToastFrameBottomLine
	local color = class and E:ClassColor(class) or FRIENDS_BNET_NAME_COLOR
	local text = online and BN_TOAST_ONLINE or BN_TOAST_OFFLINE
	shown.color = color

	top:SetText(name)
	if db.details and online and level and level > 0 then
		top:SetFormattedText("%s |cff00ff00%s|r", name, FRIENDS_LIST_ONLINE)
		text = format("%s %d", LEVEL, level)
		if zone and zone ~= "" then
			text = format("%s - %s", text, zone)
		end
	end
	top:SetTextColor(color.r, color.g, color.b)
	top:Show()

	bottom:SetWidth(0)
	bottom:SetText(text)
	bottom:SetTextColor(FRIENDS_GRAY_COLOR.r, FRIENDS_GRAY_COLOR.g, FRIENDS_GRAY_COLOR.b)
	bottom:Show()

	_G.BNToastFrame.tooltip = nil
	if bottom:GetWidth() > MAX_LINE_WIDTH then
		bottom:SetWidth(MAX_LINE_WIDTH)
		_G.BNToastFrame.tooltip = text
	end

	_G.BNToastFrameDoubleLine:Hide()
end

function FT:ShowNext()
	local frame = _G.BNToastFrame
	if frame:IsShown() or not queue[1] then return end

	shown = tremove(queue, 1)
	self:UpdateText()

	if not _G.BNETMover then
		_G.BNToastFrame_UpdateAnchor(true)
	end

	local db = E.db.enhanced.friendToasts
	frame:Show()
	frame.animIn:Play()
	self:StartAnimation()

	if db.sound then
		PlaySound(18019)
	end

	frame.waitAndAnimOut:Stop()
	if frame:IsMouseOver() then
		frame.waitAndAnimOut.animOut:SetStartDelay(1)
	else -- shorter when many are waiting
		frame.waitAndAnimOut.animOut:SetStartDelay(#queue > 2 and min(db.duration, 2) or db.duration)
		frame.waitAndAnimOut:Play()
	end
end

function FT:AddToast(toast)
	for i, data in ipairs(queue) do
		if data.name == toast.name then
			tremove(queue, i)
			break
		end
	end

	tinsert(queue, toast)
	self:ShowNext()
end

function FT:Test()
	self:AddToast({name = E.myname, online = true, level = E.mylevel, class = E.myclass, zone = GetRealZoneText(), test = true})
end

function FT:Preview() -- plays the chosen animation again
	if shown and _G.BNToastFrame:IsShown() then
		self:StartAnimation()
	else
		self:Test()
	end
end

function FT:CHAT_MSG_SYSTEM(_, message)
	local name, online = self:ParseMessage(message)
	if not name then return end

	if not GetFriendInfo(name) and IsInGuild() and not GetGuildInfo(name) then
		GuildRoster() -- not loaded yet, the toast is updated when it is
	end

	self:AddToast({name = name, online = online})
end

function FT:UpdateInfo(event)
	if event == "FRIENDLIST_UPDATE" then -- the class is unknown once they are offline
		for i = 1, GetNumFriends() do
			local name, _, class, _, connected = GetFriendInfo(i)
			if name and connected then
				classes[name] = classFiles[class]
			end
		end
	end

	if shown and not shown.test and _G.BNToastFrame:IsShown() then
		self:UpdateText()
	end
end

local function ChatFilter(_, _, message)
	return E.db.enhanced.friendToasts.hideChat and FT:ParseMessage(message) ~= nil
end

-- the toast stays as long as its menu is open
local function KeepWhileMenu()
	if shown and menuOpen then
		_G.AlertFrame_StopOutAnimation(_G.BNToastFrame)
	end
end

local function OnMenuHide()
	if not menuOpen then return end
	menuOpen = nil

	local frame = _G.BNToastFrame
	if shown and frame:IsShown() and not frame:IsMouseOver() then
		_G.AlertFrame_StopOutAnimation(frame) -- also sets the short delay
		_G.AlertFrame_ResumeOutAnimation(frame)
	end
end

local function OnClick(self, button)
	if not shown then
		return _G.BNToastFrame_OnClick(self, button)
	end

	local name, online = shown.name, shown.online
	if button == "RightButton" then
		_G.FriendsFrame_ShowDropdown(name, online, nil, nil, nil, GetFriendInfo(name) and 1)

		menuOpen = _G.DropDownList1:IsShown()
		KeepWhileMenu()
		return
	end

	_G.CloseDropDownMenus()
	_G.GameTooltip:Hide()
	_G.BNToastFrame_Close()

	if online and IsShiftKeyDown() then
		InviteUnit(name)
	elseif online then
		_G.ChatFrame_SendTell(name)
	end
end

local function OnHide(self)
	if self:IsShown() then return end -- only the whole UI was hidden

	shown, menuOpen = nil, nil
	FT:StopAnimation()

	if queue[1] then
		E:Delay(0.1, FT.ShowNext, FT)
	end
end

-- one of Battle.net, it only changes the coords of the icon
local function BlizzardToast()
	shown = nil
	_G.BNToastFrameIconTexture:SetTexture(TOAST_ICONS)
end

-- the box above the friends list, needs Battle.net without this
local function SendNext()
	local data = tremove(whispers, 1)
	if not data then return end

	SendChatMessage(data.message, "WHISPER", nil, data.name)

	if whispers[1] then -- not all at once, servers mute for that
		E:Delay(0.5, SendNext)
	end
end

local function OnEnterPressed(self)
	if BNConnected() or not E.db.enhanced.friendToasts.broadcast then
		return _G.FriendsFrameBroadcastInput_OnEnterPressed(self)
	end

	local message = trim(self:GetText() or "")
	local sending = whispers[1]
	if message ~= "" and not sending then
		for i = 1, GetNumFriends() do
			local name, _, _, _, connected = GetFriendInfo(i)
			if name and connected then
				tinsert(whispers, {name = name, message = message})
			end
		end

		SendNext()
	end

	_G.FriendsFrameBroadcastInput_UpdateDisplay(self, sending and message or "")
end

function FT:UpdateBroadcast()
	if BNConnected() then return end

	if E.db.enhanced.friendToasts.broadcast then
		_G.FriendsFrameBroadcastInput:Show()
	else
		wipe(whispers)
		_G.FriendsFrameBroadcastInput:Hide()
	end
end

function FT:Initialize()
	if not E.private.enhanced.friendToasts then return end

	self:RegisterEvent("CHAT_MSG_SYSTEM")
	self:RegisterEvent("FRIENDLIST_UPDATE", "UpdateInfo")
	self:RegisterEvent("GUILD_ROSTER_UPDATE", "UpdateInfo")
	ChatFrame_AddMessageEventFilter("CHAT_MSG_SYSTEM", ChatFilter)

	-- the game leaves no space between the icon and the text
	_G.BNToastFrameIconTexture:Size(ICON_SIZE)
	_G.BNToastFrameIconTexture:Point("LEFT", ICON_SPACING, 0)
	_G.BNToastFrameTopLine:Point("TOPLEFT", TEXT_OFFSET, -10)
	_G.BNToastFrameDoubleLine:Point("TOPLEFT", TEXT_OFFSET, 0)

	_G.BNToastFrameClickFrame:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	_G.BNToastFrameClickFrame:SetScript("OnClick", OnClick)
	_G.BNToastFrameClickFrame:HookScript("OnLeave", KeepWhileMenu)
	_G.BNToastFrameCloseButton:HookScript("OnLeave", KeepWhileMenu)
	_G.BNToastFrame:HookScript("OnHide", OnHide)
	_G.DropDownList1:HookScript("OnHide", OnMenuHide)
	self:SecureHook("BNToastFrame_Show", BlizzardToast)

	_G.FriendsFrameBroadcastInput:SetScript("OnEnterPressed", OnEnterPressed)
	self:SecureHook("FriendsFrame_CheckBattlenetStatus", "UpdateBroadcast")
	self:UpdateBroadcast()

	self.Effects = CreateEffects(_G.BNToastFrame)
	self:UpdateInfo("FRIENDLIST_UPDATE")

	self.Initialized = true
end

local function InitializeCallback()
	FT:Initialize()
end

E:RegisterModule(FT:GetName(), InitializeCallback)
