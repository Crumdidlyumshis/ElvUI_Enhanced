local E, L, V, P, G = unpack(ElvUI)
local WF = E:NewModule('Enhanced_WatchFrame', 'AceHook-3.0', 'AceEvent-3.0')

local _G = _G
local ipairs, tonumber = ipairs, tonumber
local strfind, format = strfind, format

local GetQuestIndexForWatch = GetQuestIndexForWatch
local GetQuestLogTitle = GetQuestLogTitle
local GetQuestLogCompletionText = GetQuestLogCompletionText
local GetQuestDifficultyColor = GetQuestDifficultyColor
local IsInInstance, IsResting, UnitAffectingCombat = IsInInstance, IsResting, UnitAffectingCombat
local GetAchievementInfo = GetAchievementInfo
local hooksecurefunc = hooksecurefunc
local CreateFrame = CreateFrame
local PlaySound = PlaySound
local wipe = wipe

local WatchFrame = _G.WatchFrame
local WATCHFRAME_LINKBUTTONS = _G.WATCHFRAME_LINKBUTTONS

local statedriver = {
	['NONE'] = function()
		WatchFrame.userCollapsed = false
		WatchFrame_Expand(WatchFrame)
		WatchFrame:Show()
	end,
	['COLLAPSED'] = function()
		WatchFrame.userCollapsed = true
		WatchFrame_Collapse(WatchFrame)
		WatchFrame:Show()
	end,
	['HIDDEN'] = function()
		WatchFrame:Hide()
	end
}

function WF:ChangeState()
	if UnitAffectingCombat('player') then
		WF:RegisterEvent('PLAYER_REGEN_ENABLED', 'ChangeState')
		WF.inCombat = true
		return
	end

	if IsResting() then
		statedriver[WF.db.city](WatchFrame)
	else
		local _, instanceType = IsInInstance()
		if instanceType == 'pvp' then
			statedriver[WF.db.pvp](WatchFrame)
		elseif instanceType == 'arena' then
			statedriver[WF.db.arena](WatchFrame)
		elseif instanceType == 'party' then
			statedriver[WF.db.party](WatchFrame)
		elseif instanceType == 'raid' then
			statedriver[WF.db.raid](WatchFrame)
		else
			statedriver['NONE'](WatchFrame)
		end
	end

	if WF.inCombat then
		WF:UnregisterEvent('PLAYER_REGEN_ENABLED')
		WF.inCombat = nil
	end
end

function WF:UpdateSettings()
	if WF.db.enable then
		WF:RegisterEvent('PLAYER_ENTERING_WORLD', 'ChangeState')
		WF:RegisterEvent('PLAYER_UPDATE_RESTING', 'ChangeState')
	else
		WF:UnregisterEvent('PLAYER_ENTERING_WORLD')
		WF:UnregisterEvent('PLAYER_UPDATE_RESTING')
	end
end

function WF:UpdateWatchFrame()
	local db = WF.db
	if not db or not WatchFrame or WatchFrame.userCollapsed then return end

	for _, link in ipairs(WATCHFRAME_LINKBUTTONS or {}) do
		if link.type == 'QUEST' then
			local questIndex = GetQuestIndexForWatch(link.index)
			if questIndex then
				local _, level = GetQuestLogTitle(questIndex)
				local color = GetQuestDifficultyColor(level)
				local startLine, lastLine = link.startLine, link.lastLine

				for i = startLine, lastLine do
					local line = link.lines[i]
					if line and line.text then
						local text = line.text:GetText() or ''

						if i == startLine then
							if db.level and not strfind(text, '^%[.*%].*') then
								text = format('[%d] %s', level, text)
								line.text:SetText(text)
							end
							if db.color then
								line.text:SetTextColor(color.r, color.g, color.b)
							end
						elseif db.color then
							local r, g, b = 1, 1, 1
							if text == GetQuestLogCompletionText(questIndex) then
								r, g, b = 0.25, 1, 0.25
							else
								local _, _, num, needed = strfind(text, '([%d]+)/([%d]+)')
								if num and needed then
									local progress = tonumber(num) / tonumber(needed)
									r, g, b = E:ColorGradient(progress, 1, 0, 0, 1, 1, 0, 0.25, 1, 0.25)
								end
							end
							line.text:SetTextColor(r, g, b)
						end
					end
				end
			end
		elseif link.type == 'ACHIEVEMENT' and db.color then
			local startLine, lastLine = link.startLine, link.lastLine
			local achievementID = link.id or link.index
			local completed = false

			if achievementID and type(achievementID) == 'number' then
				completed = select(4, GetAchievementInfo(achievementID))
			end

			local criteriaMap = {}
			if achievementID and GetAchievementNumCriteria then
				local numCriteria = GetAchievementNumCriteria(achievementID)
				for i = 1, numCriteria do
					local critText, _, done, quantity, reqQuantity = GetAchievementCriteriaInfo(achievementID, i)
					if critText and critText ~= '' then
						criteriaMap[critText] = {
							done = done,
							quantity = quantity or 0,
							reqQuantity = reqQuantity or 0
						}
					end
				end
			end

			for i = startLine, lastLine do
				local line = link.lines[i]
				if line and line.text then
					local text = line.text:GetText() or ''

					if i == startLine then
						-- Main achievement title
						if completed then
							line.text:SetTextColor(0.25, 1, 0.25)
						else
							line.text:SetTextColor(1, 0.82, 0)
						end
					else
						local r, g, b = 1, 1, 1
						local hasProgress = false

						-- Check for criteria progress
						for critText, data in pairs(criteriaMap) do
							if text:find(critText, 1, true) then
								if data.reqQuantity > 0 then
									hasProgress = true
									if data.done then
										r, g, b = 0.25, 1, 0.25
									else
										local progress = data.quantity / data.reqQuantity
										r, g, b = E:ColorGradient(progress, 1, 0, 0, 1, 1, 0, 0.25, 1, 0.25)
									end
								elseif data.done then
									hasProgress = true
									r, g, b = 0.25, 1, 0.25
								end
								break
							end
						end

						if not hasProgress then
							local _, _, num, needed = strfind(text, '([%d]+)%s*/%s*([%d]+)')
							if num and needed then
								hasProgress = true
								local progress = tonumber(num) / tonumber(needed)
								r, g, b = E:ColorGradient(progress, 1, 0, 0, 1, 1, 0, 0.25, 1, 0.25)
							end
						end

						-- Only apply color if there's actual progress tracking
						if hasProgress then
							line.text:SetTextColor(r, g, b)
						end
					end
				end
			end
		end
	end
end

-- Retail Style: quests first, a header with its own button for quests and for achievements
-- This only moves and hides what the client placed, so that the quest items can still be used.
local HEADER_HEIGHT = 20
local TITLE_COLOR = {r = 0.75, g = 0.61, b = 0}
local hidden = {} -- of the collapsed sections, until the next update of the client
local sections = {
	{type = 'QUEST', name = _G.QUESTS_LABEL},
	{type = 'ACHIEVEMENT', name = _G.ACHIEVEMENTS}
}

local function HideObject(object)
	if object and object:IsShown() then
		object:Hide()
		hidden[#hidden + 1] = object
	end
end

local function HideSection(section)
	for _, link in ipairs(WATCHFRAME_LINKBUTTONS) do
		if link.type == section.type then
			HideObject(link)

			for i = link.startLine, link.lastLine do
				HideObject(link.lines[i])
			end
		end
	end

	if section.type == 'QUEST' then
		for i = 1, _G.WATCHFRAME_NUM_ITEMS do
			HideObject(_G['WatchFrameItem'..i])
		end

		for buttonType = _G.QUEST_POI_NUMERIC, _G.QUEST_POI_COMPLETE_OUT do
			local index = 1
			local button = _G[format('poiWatchFrameLines%d_%d', buttonType, index)]
			while button do
				HideObject(button)

				index = index + 1
				button = _G[format('poiWatchFrameLines%d_%d', buttonType, index)]
			end
		end
	end
end

local function Header_OnClick(button)
	local section = button.section
	section.collapsed = not section.collapsed
	PlaySound(section.collapsed and 'igMiniMapClose' or 'igMiniMapOpen')

	for _, object in ipairs(hidden) do
		object:Show()
	end

	WF:UpdateSections()
end

local function CreateHeader(section)
	local header = CreateFrame('Frame', nil, _G.WatchFrameLines)
	header:SetHeight(HEADER_HEIGHT)

	header.text = header:CreateFontString(nil, 'OVERLAY', 'GameFontNormal')
	header.text:SetPoint('LEFT')

	local button = CreateFrame('Button', nil, header)
	button:Size(15)
	button:SetPoint('RIGHT', -2, 0)
	button:SetHighlightTexture([[Interface\Buttons\UI-PlusButton-Hilight]], 'ADD')
	button:SetScript('OnClick', Header_OnClick)
	button.section = section
	header.button = button

	section.header = header

	return header
end

function WF:UpdateSections()
	wipe(hidden)

	for _, section in ipairs(sections) do
		section.first, section.height = nil, 0

		for _, link in ipairs(WATCHFRAME_LINKBUTTONS) do
			if link.type == section.type then
				local title = link.lines[link.startLine]
				if section.first then
					section.height = section.height + _G.WATCHFRAME_QUEST_OFFSET
				else
					section.first = title
				end

				for i = link.startLine, link.lastLine do
					section.height = section.height + link.lines[i]:GetHeight() - (i > link.startLine and _G.WATCHFRAMELINES_FONTSPACING or 0)
				end

				if not WF.db.color then
					title.text:SetTextColor(TITLE_COLOR.r, TITLE_COLOR.g, TITLE_COLOR.b)
					title.color = TITLE_COLOR -- used by the skin after the mouse left
				end
			end
		end
	end

	local title, lines = _G.WatchFrameTitle, _G.WatchFrameLines
	title:SetText(L["All Objectives"])
	_G.WatchFrameHeader:SetWidth(title:GetWidth() + 4)

	local offset = _G.WATCHFRAME_INITIAL_OFFSET
	if _G.WATCHFRAME_NUM_TIMERS > 0 then -- the timers stay on top
		for _, line in ipairs(_G.WATCHFRAME_TIMERLINES) do
			offset = offset - line:GetHeight()
		end

		offset = offset - _G.WATCHFRAME_TYPE_OFFSET
	end

	for _, section in ipairs(sections) do
		local header = section.header or CreateHeader(section)
		if section.first then
			header.text:SetFont(title:GetFont())
			header.text:SetShadowColor(title:GetShadowColor())
			header.text:SetShadowOffset(title:GetShadowOffset())
			header.text:SetText(section.name)
			header.button:SetNormalTexture(section.collapsed and E.Media.Textures.PlusButton or E.Media.Textures.MinusButton)
			header:SetPoint('TOPLEFT', lines, 0, offset)
			header:SetPoint('TOPRIGHT', lines, 24, offset)
			header:Show()

			offset = offset - HEADER_HEIGHT

			if section.collapsed then
				HideSection(section)
			else
				section.first:SetPoint('TOPRIGHT', lines, 'TOPRIGHT', 0, offset)
				section.first:SetPoint('TOPLEFT', lines, 'TOPLEFT', 0, offset)

				offset = offset - section.height - _G.WATCHFRAME_TYPE_OFFSET
			end
		else
			header:Hide()
		end
	end
end

function WF:WatchFrame_Update()
	if WF.db.level or WF.db.color then
		WF:UpdateWatchFrame()
	end

	if WF.db.retail then
		WF:UpdateSections()
	end
end

local function RestoreQuestColors()
	if not WF.db or not WF.db.color then return end
	WF:UpdateWatchFrame()
end

local function ResetLineColors()
	for _, link in ipairs(WATCHFRAME_LINKBUTTONS or {}) do
		if link.lines and link.startLine and link.lastLine then
			for i = link.startLine, link.lastLine do
				local line = link.lines[i]
				if line and line.text then
					if i == link.startLine then
						line.text:SetTextColor(0.75, 0.61, 0)
					else
						line.text:SetTextColor(0.8, 0.8, 0.8)
					end
				end
			end
		end
	end
end

-- brings the colors back after the mouse left a quest
local function HookLinkButtons()
	if not WF.db.color then return end

	for _, button in ipairs(WATCHFRAME_LINKBUTTONS or {}) do
		if not button.__colorHooked then
			button:HookScript('OnLeave', RestoreQuestColors)
			button.__colorHooked = true
		end
	end
end

function WF:QuestLevelToggle()
	if WF.db.color and not WF.linksHooked then
		hooksecurefunc('WatchFrame_Update', HookLinkButtons)
		WF.linksHooked = true
	end

	if WF.db.level or WF.db.color or WF.db.retail then
		if not WF:IsHooked('WatchFrame_Update') then
			WF:SecureHook('WatchFrame_Update')
		end
	elseif WF:IsHooked('WatchFrame_Update') then
		WF:Unhook('WatchFrame_Update')
	end
	WatchFrame_Update()
end

function WF:QuestColorToggle()
	if not WF.db.color then
		ResetLineColors()
	end
	WF:QuestLevelToggle()
end

function WF:RetailStyleToggle()
	if not WF.db.retail then
		for _, section in ipairs(sections) do
			if section.header then
				section.header:Hide()
			end
		end
	end

	WF:QuestLevelToggle()
end

function WF:Initialize()
	WF.db = E.db.enhanced.watchframe

	if WF.db.enable then
		WF:UpdateSettings()
	end

	if WF.db.level or WF.db.color or WF.db.retail then
		WF:QuestLevelToggle()
	end
end

E:RegisterModule(WF:GetName())