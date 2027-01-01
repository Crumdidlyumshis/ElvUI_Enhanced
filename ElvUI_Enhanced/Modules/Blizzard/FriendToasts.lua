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
local MAX_LINE_WIDTH = BN_TOAST_MAX_LINE_WIDTH or 196
local BREATH_TIME = 2.4
local RAINBOW_TIME, RAINBOW_PIECE, RAINBOW_SIZE = 4, 25, 2
local SWIPE_TIME, SWIPE_TAIL, SWIPE_FRONT, SWIPE_ROWS, SWIPE_ALPHA = 0.6, 90, 45, 10, 0.5
local FLASH_IN, FLASH_OUT, FLASH_ALPHA = 0.08, 0.45, 0.7
local SHINES, SHINE_TIME, SHINE_TAIL, SHINE_FRONT = 2, 1.2, 130, 50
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

-- until the toast is gone, fades with the color because the alpha of the frame belongs to the toast
local function BreatheGlow(self, elapsed)
	self.timer = (self.timer + elapsed * E.db.enhanced.friendToasts.animationSpeed) % BREATH_TIME

	local alpha = (1 - cos(self.timer / BREATH_TIME * 2 * pi)) / 2
	self:SetBackdropBorderColor(self.r, self.g, self.b, alpha)
	self.inner:SetBackdropBorderColor(self.r, self.g, self.b, alpha)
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

	local toast = _G.BNToastFrame
	local lines = toast["_PixelGlow"..BORDER_KEY] or toast["_AutoCastGlow"..BORDER_KEY]
	if lines then
		local count = lines.info.N
		for i, texture in ipairs(lines.textures) do
			local r, g, b = GetRainbow(hue + (i % count) / count)
			texture:SetVertexColor(r, g, b, 1)
		end
	end
end

local function CreateGlow(toast)
	local glow = toast:CreateShadow(8, true)
	glow:SetScript("OnUpdate", BreatheGlow)

	-- a second one on top of it, makes the part next to the border brighter
	local inner = toast:CreateShadow(4, true)
	inner:SetParent(glow)
	inner:SetFrameLevel(glow:GetFrameLevel())
	glow.inner = inner

	return glow
end

local function CreateOverlay(toast, onUpdate)
	local frame = CreateFrame("Frame", nil, toast)
	frame:SetAllPoints()
	frame:SetFrameLevel(toast:GetFrameLevel() + 8)
	frame:SetScript("OnUpdate", onUpdate)

	return frame
end

-- the part of a gradient from start to stop which is on this side
local function UpdatePiece(piece, start, stop, first, length, c1, c2)
	local from, to = max(start, first), min(stop, first + length)
	if to <= from then
		piece:Hide()
		return
	end

	local p1, p2 = (from - start) / (stop - start), (to - start) / (stop - start)
	local r1, g1, b1, a1 = c1[1] + (c2[1] - c1[1]) * p1, c1[2] + (c2[2] - c1[2]) * p1, c1[3] + (c2[3] - c1[3]) * p1, c1[4] + (c2[4] - c1[4]) * p1
	local r2, g2, b2, a2 = c1[1] + (c2[1] - c1[1]) * p2, c1[2] + (c2[2] - c1[2]) * p2, c1[3] + (c2[3] - c1[3]) * p2, c1[4] + (c2[4] - c1[4]) * p2

	piece:ClearAllPoints()
	if piece.vertical then -- the gradient starts at the bottom, the shine goes down
		piece:SetPoint(piece.point, 0, first - from)
		piece:SetHeight(to - from)
		piece:SetGradientAlpha("VERTICAL", r2, g2, b2, a2, r1, g1, b1, a1)
	else
		piece:SetPoint(piece.point, from - first, piece.offset or 0)
		piece:SetWidth(to - from)
		piece:SetGradientAlpha("HORIZONTAL", r1, g1, b1, a1, r2, g2, b2, a2)
	end
	piece:Show()
end

-- a long tail, bright in the middle and a short soft front
local function UpdateSide(shine, name, middle, first, length)
	UpdatePiece(shine[name.."Tail"], middle - SHINE_TAIL, middle, first, length, shine.tail, shine.center)
	UpdatePiece(shine[name.."Front"], middle, middle + SHINE_FRONT, first, length, shine.center, shine.front)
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
	local middle = (progress % 1) * (width + height + SHINE_TAIL + SHINE_FRONT) - SHINE_FRONT
	if self.rainbow then -- every part of the border has its own color
		local path, tail, center, front = width + height, self.tail, self.center, self.front
		tail[1], tail[2], tail[3] = GetRainbow((middle - SHINE_TAIL) / path)
		center[1], center[2], center[3] = GetRainbow(middle / path)
		front[1], front[2], front[3] = GetRainbow((middle + SHINE_FRONT) / path)
	end

	UpdateSide(self, "top", middle, 0, width)
	UpdateSide(self, "right", middle, width, height)
	UpdateSide(self, "left", middle, 0, height)
	UpdateSide(self, "bottom", middle, height, width)
end

local function CreateShine(toast)
	local shine = CreateOverlay(toast, MoveShine)

	for name, point in pairs({top = "TOPLEFT", left = "TOPLEFT", right = "TOPRIGHT", bottom = "BOTTOMLEFT"}) do
		for _, part in ipairs({"Tail", "Front"}) do
			local piece = shine:CreateTexture(nil, "OVERLAY")
			piece:SetTexture(E.media.blankTex)
			piece:SetBlendMode("ADD")
			piece.point = point
			piece.vertical = name == "left" or name == "right"
			shine[name..part] = piece
		end
	end

	return shine
end

local function StartShine(shine, color)
	local size = E:Scale(E.twoPixelsPlease and 2 or 1) -- same as the border of SetTemplate
	for _, name in ipairs({"top", "left", "right", "bottom"}) do
		for _, part in ipairs({"Tail", "Front"}) do
			local piece = shine[name..part]
			if piece.vertical then
				piece:SetWidth(size)
			else
				piece:SetHeight(size)
			end
		end
	end

	local r, g, b = color.r, color.g, color.b
	shine.tail = {r, g, b, 0}
	shine.front = {r, g, b, 0}
	shine.center = {(r + 1) / 2, (g + 1) / 2, (b + 1) / 2, 1}
	shine.rainbow = E.db.enhanced.friendToasts.animationRainbow
	shine.timer = 0

	MoveShine(shine, 0)
	shine:Show()
end

-- one line around the whole border with all the colors, they move clockwise
local function MoveRainbow(self, elapsed)
	self.timer = self.timer + elapsed * E.db.enhanced.friendToasts.animationSpeed

	local move = self.timer / RAINBOW_TIME
	for i = 1, self.count do
		local piece = self.pieces[i]
		local r1, g1, b1 = GetRainbow(piece.start - move)
		local r2, g2, b2 = GetRainbow(piece.stop - move)
		if piece.reverse then
			piece:SetGradientAlpha(piece.direction, r2, g2, b2, 1, r1, g1, b1, 1)
		else
			piece:SetGradientAlpha(piece.direction, r1, g1, b1, 1, r2, g2, b2, 1)
		end
	end
end

-- a gradient begins left or at the bottom, clockwise is the other way on the right and bottom side
local rainbowSides = {
	{point = "TOPLEFT", x = 1, y = 0},
	{point = "TOPRIGHT", x = 0, y = -1, reverse = true},
	{point = "BOTTOMRIGHT", x = -1, y = 0, reverse = true},
	{point = "BOTTOMLEFT", x = 0, y = 1}
}

local function StartRainbow(frame, toast)
	local width, height = toast:GetWidth(), toast:GetHeight()
	local around, position, index = 2 * (width + height), 0, 0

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

			piece.start, piece.stop = (position + i * size) / around, (position + (i + 1) * size) / around
			piece.direction, piece.reverse = horizontal and "HORIZONTAL" or "VERTICAL", side.reverse
			piece:ClearAllPoints()
			piece:SetPoint(side.point, side.x * i * size, side.y * i * size)
			piece:SetWidth(horizontal and size or RAINBOW_SIZE)
			piece:SetHeight(horizontal and RAINBOW_SIZE or size)
		end

		position = position + length
	end

	frame.count, frame.timer = index, 0
	MoveRainbow(frame, 0)
	frame:Show()
end

-- a soft band from the top left to the bottom right corner, then a flash that fades out
local function MoveSwipe(self, elapsed)
	self.timer = self.timer + elapsed * E.db.enhanced.friendToasts.animationSpeed

	local width = self:GetWidth()
	local progress = self.timer / SWIPE_TIME
	if progress < 1 then
		local path = width + self:GetHeight()
		local middle = progress * (path + SWIPE_TAIL + SWIPE_FRONT) - SWIPE_FRONT
		if self.rainbow then
			local tail, center, front = self.tail, self.center, self.front
			tail[1], tail[2], tail[3] = GetRainbow((middle - SWIPE_TAIL) / path)
			center[1], center[2], center[3] = GetRainbow(middle / path)
			front[1], front[2], front[3] = GetRainbow((middle + SWIPE_FRONT) / path)
		end

		for _, row in ipairs(self.rows) do -- lower ones are later, this makes it diagonal
			local x = middle + row.Tail.offset
			UpdatePiece(row.Tail, x - SWIPE_TAIL, x, 0, width, self.tail, self.center)
			UpdatePiece(row.Front, x, x + SWIPE_FRONT, 0, width, self.center, self.front)
		end

		return
	end

	if not self.flash:IsShown() then
		for _, row in ipairs(self.rows) do
			row.Tail:Hide()
			row.Front:Hide()
		end
		self.flash:Show()
	end

	local flash = self.timer - SWIPE_TIME
	if flash < FLASH_IN then
		self.flash:SetAlpha(FLASH_ALPHA * flash / FLASH_IN)
	elseif flash < FLASH_IN + FLASH_OUT then
		self.flash:SetAlpha(FLASH_ALPHA * (1 - (flash - FLASH_IN) / FLASH_OUT) ^ 2)
	else
		self:Hide()
	end
end

local function CreateSwipe(frame)
	frame.rows = {}
	for i = 1, SWIPE_ROWS do
		local row = {}
		for _, part in ipairs({"Tail", "Front"}) do
			local piece = frame:CreateTexture(nil, "OVERLAY")
			piece:SetTexture(E.media.blankTex)
			piece:SetBlendMode("ADD")
			piece.point = "TOPLEFT"
			row[part] = piece
		end
		frame.rows[i] = row
	end

	frame.flash = frame:CreateTexture(nil, "OVERLAY")
	frame.flash:SetTexture(E.media.blankTex)
	frame.flash:SetBlendMode("ADD")
	frame.flash:SetAllPoints()
end

local function StartSwipe(frame, toast, color)
	local pixel, height = E:Scale(1), toast:GetHeight()
	local size = ceil(height / SWIPE_ROWS / pixel) * pixel -- full pixels, there would be lines between the rows
	for i, row in ipairs(frame.rows) do
		local offset = (i - 1) * size
		for _, piece in pairs(row) do
			piece.offset = -offset
			piece:SetHeight(max(min(size, height - offset), 0.001))
			piece:SetAlpha(offset < height and 1 or 0)
		end
	end

	local r, g, b = color.r, color.g, color.b
	frame.tail = {r, g, b, 0}
	frame.front = {r, g, b, 0}
	frame.center = {(r + 1) / 2, (g + 1) / 2, (b + 1) / 2, SWIPE_ALPHA}
	frame.rainbow = E.db.enhanced.friendToasts.animationRainbow

	if frame.rainbow then
		r, g, b = 1, 1, 1
	end
	frame.flash:SetVertexColor((r + 1) / 2, (g + 1) / 2, (b + 1) / 2)
	frame.flash:Hide()

	frame.timer = 0
	MoveSwipe(frame, 0)
	frame:Show()
end

function FT:StopAnimation()
	LCG.PixelGlow_Stop(_G.BNToastFrame, BORDER_KEY)
	LCG.AutoCastGlow_Stop(_G.BNToastFrame, BORDER_KEY)

	if self.Glow then self.Glow:Hide() end
	if self.Shine then self.Shine:Hide() end
	if self.Rainbow then self.Rainbow:Hide() end
	if self.RainbowBorder then self.RainbowBorder:Hide() end
	if self.Swipe then self.Swipe:Hide() end
end

function FT:StartAnimation()
	self:StopAnimation()

	local db = E.db.enhanced.friendToasts
	local toast, animation, speed = _G.BNToastFrame, db.animation, db.animationSpeed
	local color = db.animationClassColor and shown.color or db.animationColor
	if animation == "SHINE" or animation == "SHINEGLOW" then
		self.Shine = self.Shine or CreateShine(toast)
		StartShine(self.Shine, color)
	elseif animation == "RAINBOW" then
		if not self.RainbowBorder then
			self.RainbowBorder = CreateOverlay(toast, MoveRainbow)
			self.RainbowBorder.pieces = {}
		end
		StartRainbow(self.RainbowBorder, toast)
	elseif animation == "SWIPE" then
		if not self.Swipe then
			self.Swipe = CreateOverlay(toast, MoveSwipe)
			CreateSwipe(self.Swipe)
		end
		StartSwipe(self.Swipe, toast, color)
	elseif animation == "SPARKLES" then
		LCG.AutoCastGlow_Start(toast, {color.r, color.g, color.b, 1}, 8, 0.2 * speed, 1.2, 0, 0, BORDER_KEY)
	elseif animation == "BORDER" then
		LCG.PixelGlow_Start(toast, {color.r, color.g, color.b, 1}, 8, 0.25 * speed, nil, 2, 0, 0, false, BORDER_KEY)
	end

	if animation == "GLOW" or animation == "SHINEGLOW" then
		self.Glow = self.Glow or CreateGlow(toast)

		local glow = self.Glow
		glow.timer = 0
		glow.r, glow.g, glow.b = color.r, color.g, color.b
		BreatheGlow(glow, 0)
		glow:Show()
	end

	if db.animationRainbow and (animation == "GLOW" or animation == "SHINEGLOW" or animation == "BORDER" or animation == "SPARKLES") then
		if not self.Rainbow then
			self.Rainbow = CreateFrame("Frame", nil, toast)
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

	self:UpdateInfo("FRIENDLIST_UPDATE")

	self.Initialized = true
end

local function InitializeCallback()
	FT:Initialize()
end

E:RegisterModule(FT:GetName(), InitializeCallback)
