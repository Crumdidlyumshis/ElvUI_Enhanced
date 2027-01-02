local E, L, V, P, G = unpack(ElvUI)
local EE = E:GetModule('ElvUI_Enhanced')
if EE:IsOff('questSounds') then return end

local QS = E:NewModule('Enhanced_QuestSounds', 'AceEvent-3.0')
local LSM = E.Libs.LSM

local match = string.match
local tonumber = tonumber

local GetNumQuestLeaderBoards = GetNumQuestLeaderBoards
local GetNumQuestLogEntries = GetNumQuestLogEntries
local GetQuestLogLeaderBoard = GetQuestLogLeaderBoard
local GetQuestLogTitle = GetQuestLogTitle
local PlaySoundFile = PlaySoundFile

LSM:Register('sound', 'Quest Complete', [[Sound\Creature\Peon\PeonBuildingComplete1.wav]])
LSM:Register('sound', 'Objective Complete', [[Sound\Interface\AuctionWindowOpen.wav]])
LSM:Register('sound', 'Map Ping', [[Sound\Interface\MapPing.wav]])

-- what was done at the last look: 1 quest complete, finished objectives and the sum of all counters
local completed, objectives, progress = {}, {}, {}

function QS:Play(key)
	local sound = LSM:Fetch('sound', E.db.enhanced.questSounds[key], true)
	if sound then
		PlaySoundFile(sound)
	end
end

function QS:QUEST_LOG_UPDATE()
	local questDone, objectiveDone, moreProgress

	-- quests below a collapsed header are not listed, they keep what was known
	for index = 1, GetNumQuestLogEntries() do
		local _, _, _, _, isHeader, _, isComplete, _, questID = GetQuestLogTitle(index)
		if not isHeader and questID then
			local finishedCount, total = 0, 0
			for i = 1, GetNumQuestLeaderBoards(index) do
				local text, _, finished = GetQuestLogLeaderBoard(i, index)
				if finished then
					finishedCount = finishedCount + 1
				end

				total = total + (tonumber(text and match(text, '(%d+)%s*/%s*%d+')) or 0)
			end

			local done = isComplete == 1
			if objectives[questID] then -- a new quest has nothing to compare with
				questDone = questDone or done and not completed[questID]
				objectiveDone = objectiveDone or finishedCount > objectives[questID]
				moreProgress = moreProgress or total > progress[questID]
			end

			completed[questID], objectives[questID], progress[questID] = done, finishedCount, total
		end
	end

	if questDone then
		self:Play('complete')
	elseif objectiveDone then
		self:Play('objective')
	elseif moreProgress then
		self:Play('progress')
	end
end

function QS:Initialize()
	if not E.private.enhanced.questSounds then return end

	self:RegisterEvent('QUEST_LOG_UPDATE')
	self.Initialized = true
end

local function InitializeCallback()
	QS:Initialize()
end

E:RegisterModule(QS:GetName(), InitializeCallback)