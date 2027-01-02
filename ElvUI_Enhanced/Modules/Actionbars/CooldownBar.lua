local E, L, V, P, G = unpack(ElvUI)
local EE = E:GetModule('ElvUI_Enhanced')
if EE:IsOff('cooldownBar') then return end

local CB = E:NewModule('Enhanced_CooldownBar', 'AceEvent-3.0')

local _G = _G
local pairs, wipe = pairs, wipe
local abs, min = math.abs, math.min
local format, match = string.format, string.match
local tremove, tsort = table.remove, table.sort

local CreateFrame = CreateFrame
local GetContainerItemCooldown = GetContainerItemCooldown
local GetContainerItemInfo = GetContainerItemInfo
local GetContainerItemLink = GetContainerItemLink
local GetContainerNumSlots = GetContainerNumSlots
local GetInventoryItemCooldown = GetInventoryItemCooldown
local GetInventoryItemLink = GetInventoryItemLink
local GetInventoryItemTexture = GetInventoryItemTexture
local GetNumPartyMembers = GetNumPartyMembers
local GetNumRaidMembers = GetNumRaidMembers
local GetNumSpellTabs = GetNumSpellTabs
local GetRuneCooldown = GetRuneCooldown
local GetSpellCooldown = GetSpellCooldown
local GetSpellName = GetSpellName
local GetSpellTabInfo = GetSpellTabInfo
local GetSpellTexture = GetSpellTexture
local GetTime = GetTime
local HasPetSpells = HasPetSpells
local IsInInstance = IsInInstance
local IsPassiveSpell = IsPassiveSpell
local SecondsToTime = SecondsToTime
local SendChatMessage = SendChatMessage

local BOOKTYPE_SPELL, BOOKTYPE_PET = BOOKTYPE_SPELL, BOOKTYPE_PET
local GameTooltip = GameTooltip

local spells, petSpells = {}, {} -- name = index in the spellbook
local pool, active, icons, seen = {}, {}, {}, {}

local GROWTH = {
	RIGHT = {'LEFT', 'RIGHT', 1, 0},
	LEFT = {'RIGHT', 'LEFT', -1, 0},
	UP = {'BOTTOM', 'TOP', 0, 1},
	DOWN = {'TOP', 'BOTTOM', 0, -1}
}

local function SortByTime(a, b)
	if a.expires ~= b.expires then
		return a.expires < b.expires
	end

	return a.name < b.name
end

-- the abilities of a death knight also report the time until their runes are back
local function IsRuneCooldown(start, duration)
	if E.myclass ~= 'DEATHKNIGHT' then return end

	for i = 1, 6 do
		local runeStart, runeDuration = GetRuneCooldown(i)
		if runeStart and abs(runeStart - start) < 0.1 and abs(runeDuration - duration) < 0.1 then
			return true
		end
	end
end

local function AddCooldown(name, texture, start, duration, index, book, link)
	if not name or not start or start == 0 or seen[name] then return end

	local db = E.db.enhanced.cooldownBar
	if duration < db.minDuration or duration > db.maxDuration or db.ignored[name] then return end
	if not link and IsRuneCooldown(start, duration) then return end

	seen[name] = true

	local count = #active + 1
	local data = pool[count]
	if not data then
		data = {}
		pool[count] = data
	end

	data.name, data.texture, data.start, data.duration = name, texture, start, duration
	data.index, data.book, data.link = index, book, link
	data.expires = start + duration

	active[count] = data
end

local function ScanBook(list, first, last, book)
	for index = first, last do
		local name = GetSpellName(index, book)
		if name and not IsPassiveSpell(index, book) then
			list[name] = index
		end
	end
end

function CB:UpdateSpells()
	wipe(spells)
	wipe(petSpells)

	for tab = 1, GetNumSpellTabs() do
		local _, _, offset, numSpells = GetSpellTabInfo(tab)
		ScanBook(spells, offset + 1, offset + numSpells, BOOKTYPE_SPELL)
	end

	ScanBook(petSpells, 1, HasPetSpells() or 0, BOOKTYPE_PET)

	self.needUpdate = true
end

local function ItemName(link)
	return link and match(link, '%[(.-)%]')
end

local function CollectItems()
	for slot = 1, 19 do
		local start, duration = GetInventoryItemCooldown('player', slot)
		if start and start > 0 then
			local link = GetInventoryItemLink('player', slot)
			AddCooldown(ItemName(link), GetInventoryItemTexture('player', slot), start, duration, nil, nil, link)
		end
	end

	for bag = 0, 4 do
		for slot = 1, GetContainerNumSlots(bag) do
			local start, duration = GetContainerItemCooldown(bag, slot)
			if start and start > 0 then
				local link = GetContainerItemLink(bag, slot)
				AddCooldown(ItemName(link), GetContainerItemInfo(bag, slot), start, duration, nil, nil, link)
			end
		end
	end
end

-- some spells of the player, to see the bar without using them
local function CollectTest()
	local db = E.db.enhanced.cooldownBar
	local count = 0
	for name, index in pairs(spells) do
		if not db.ignored[name] and not seen[name] then
			count = count + 1
			AddCooldown(name, GetSpellTexture(index, BOOKTYPE_SPELL), CB.testStart, min(db.minDuration + count * 5, db.maxDuration), index, BOOKTYPE_SPELL)
		end

		if count == 5 then break end
	end
end

local function Icon_OnEnter(self)
	local db = E.db.enhanced.cooldownBar
	if not db.tooltips then return end

	if db.tooltipAnchor == 'DEFAULT' then -- where ElvUI shows the others
		_G.GameTooltip_SetDefaultAnchor(GameTooltip, self) -- not a local, ElvUI hooks it after this file is loaded
		if not GameTooltip:IsOwned(self) then return end -- hidden by its visibility options
	else
		GameTooltip:SetOwner(self, db.tooltipAnchor)
	end

	if self.data.link then
		GameTooltip:SetHyperlink(self.data.link)
	else
		GameTooltip:SetSpell(self.data.index, self.data.book)
	end
	GameTooltip:AddLine(L["Left-click tells your group, right-click hides it from the bar."], 0.6, 0.6, 0.6, true)
	GameTooltip:Show()
end

local function Icon_OnClick(self, button)
	local data = self.data
	if button == 'RightButton' then
		E.db.enhanced.cooldownBar.ignored[data.name] = true
		CB:Update()
		return
	end

	local _, instanceType = IsInInstance()
	local text = format(L["%s is ready in %s"], data.link or data.name, SecondsToTime(data.expires - GetTime()))
	local channel = instanceType == 'pvp' and 'BATTLEGROUND' or GetNumRaidMembers() > 0 and 'RAID' or GetNumPartyMembers() > 0 and 'PARTY'
	if channel then
		SendChatMessage(text, channel)
	else
		E:Print(text)
	end
end

local function CreateIcon(index)
	local icon = CreateFrame('Button', 'ElvUI_EnhancedCooldownBarIcon'..index, CB.frame)
	icon:SetTemplate()
	icon:RegisterForClicks('LeftButtonUp', 'RightButtonUp')
	icon:SetScript('OnEnter', Icon_OnEnter)
	icon:SetScript('OnLeave', GameTooltip_Hide)
	icon:SetScript('OnClick', Icon_OnClick)

	icon.texture = icon:CreateTexture(nil, 'ARTWORK')
	icon.texture:SetInside()
	icon.texture:SetTexCoord(unpack(E.TexCoords))

	icon.cooldown = CreateFrame('Cooldown', '$parentCooldown', icon, 'CooldownFrameTemplate')
	icon.cooldown:SetInside()
	E:RegisterCooldown(icon.cooldown)

	icons[index] = icon
	return icon
end

function CB:Update()
	self.needUpdate = nil

	wipe(active)
	wipe(seen)

	local db = E.db.enhanced.cooldownBar
	if db.spells then
		for name, index in pairs(spells) do
			local start, duration = GetSpellCooldown(index, BOOKTYPE_SPELL)
			AddCooldown(name, GetSpellTexture(index, BOOKTYPE_SPELL), start, duration, index, BOOKTYPE_SPELL)
		end
	end
	if db.pet then
		for name, index in pairs(petSpells) do
			local start, duration = GetSpellCooldown(index, BOOKTYPE_PET)
			AddCooldown(name, GetSpellTexture(index, BOOKTYPE_PET), start, duration, index, BOOKTYPE_PET)
		end
	end
	if db.items then
		CollectItems()
	end

	if self.testStart then
		CollectTest()

		for i = #active, 1, -1 do -- the ones that are over
			if active[i].expires <= GetTime() then
				tremove(active, i)
			end
		end

		self.testStart = active[1] and self.testStart
	end

	tsort(active, SortByTime)
	self.nextExpires = active[1] and active[1].expires

	local point, relativePoint, x, y = unpack(GROWTH[db.growth])
	for i = 1, db.maxIcons do
		local data = active[i]
		if not data then break end

		local icon = icons[i] or CreateIcon(i)
		icon:Size(db.size)
		icon:ClearAllPoints()
		if i == 1 then
			icon:Point('CENTER', self.frame)
		else
			icon:Point(point, icons[i - 1], relativePoint, x * db.spacing, y * db.spacing)
		end

		icon.data = data
		icon.texture:SetTexture(data.texture)
		if icon.start ~= data.start or icon.duration ~= data.duration then
			icon.start, icon.duration = data.start, data.duration
			icon.cooldown:SetCooldown(data.start, data.duration)
		end
		icon:EnableMouse(db.tooltips)
		icon:Show()
	end

	for i = #active < db.maxIcons and #active + 1 or db.maxIcons + 1, #icons do
		icons[i]:Hide()
		icons[i].start = nil
	end
end

function CB:UpdateSettings()
	self.frame:Size(E.db.enhanced.cooldownBar.size)
	self:Update()
end

function CB:Test()
	self.testStart = GetTime()
	self:Update()
end

function CB:ResetIgnored()
	wipe(E.db.enhanced.cooldownBar.ignored)
	self:Update()
end

function CB:MarkUpdate()
	self.needUpdate = true
end

-- the events come many times in a row
local function OnUpdate(self, elapsed)
	self.elapsed = (self.elapsed or 0) + elapsed
	if self.elapsed < 0.1 then return end
	self.elapsed = 0

	if CB.needUpdate or CB.nextExpires and CB.nextExpires <= GetTime() then
		CB:Update()
	end
end

function CB:Initialize()
	if not E.private.enhanced.cooldownBar then return end

	self.frame = CreateFrame('Frame', 'ElvUI_EnhancedCooldownBar', E.UIParent)
	self.frame:Size(E.db.enhanced.cooldownBar.size)
	self.frame:Point('CENTER', E.UIParent, 'CENTER', 0, -180)
	self.frame:SetScript('OnUpdate', OnUpdate)
	E:CreateMover(self.frame, 'EnhancedCooldownBarMover', L["Cooldown Bar"], nil, nil, nil, 'ALL,ACTIONBARS', nil, 'enhanced,actionbars,cooldownBar')

	self:RegisterEvent('SPELLS_CHANGED', 'UpdateSpells')
	self:RegisterEvent('PLAYER_ENTERING_WORLD', 'UpdateSpells')
	self:RegisterEvent('PET_BAR_UPDATE', 'UpdateSpells')
	self:RegisterEvent('SPELL_UPDATE_COOLDOWN', 'MarkUpdate')
	self:RegisterEvent('BAG_UPDATE_COOLDOWN', 'MarkUpdate')
	self:RegisterEvent('PET_BAR_UPDATE_COOLDOWN', 'MarkUpdate')

	self.Initialized = true
	self:UpdateSpells()
end

local function InitializeCallback()
	CB:Initialize()
end

E:RegisterModule(CB:GetName(), InitializeCallback)