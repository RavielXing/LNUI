local ADDON, Quest_Counter = ...
QuestCounter = CreateFrame("Frame", "QuestCounterFrame")

local MAX_QUESTS = 35
local lastQuestCountUpdate = 0
local lastQuestCountNumber = nil
local function countQuests()
local questsCounted = 0
local numQuestLogEntries = C_QuestLog.GetNumQuestLogEntries()
for index = 1, numQuestLogEntries do
local questInfo = C_QuestLog.GetInfo(index)
if not questInfo["isHeader"] and not questInfo["isHidden"] then
questsCounted = questsCounted + 1
end
end
return questsCounted
end

function QuestCounter:UpdateQuestCount()
local now = GetTime()
if now - lastQuestCountUpdate < 0.5 then return end
lastQuestCountUpdate = now

local questsCounted = countQuests()
local displayText = string.format(LOCALE_zhCN and "已接 %d/%d 个任务" or "已接 %d/%d 個任務", questsCounted, MAX_QUESTS)

if lastQuestCountNumber ~= questsCounted then
lastQuestCountNumber = questsCounted
QuestObjectiveTracker.Header.Text:SetText(displayText)
end
end

function QuestCounter:OnShow()
if QuestObjectiveTracker and QuestObjectiveTracker.Header and QuestObjectiveTracker.Header.Text then
lastQuestCountUpdate = 0
self:UpdateQuestCount()
else
self:UnregisterAllEvents()
end
end

function QuestCounter:OnLoad()
self:RegisterEvent('QUEST_ACCEPTED')
self:RegisterEvent('QUEST_AUTOCOMPLETE')
self:RegisterEvent('QUEST_LOG_UPDATE')
self:RegisterEvent('QUEST_REMOVED')
self:RegisterEvent('QUEST_WATCH_LIST_CHANGED')
self:RegisterUnitEvent('UNIT_QUEST_LOG_CHANGED', 'player')

if QuestObjectiveTracker and QuestObjectiveTracker.Header then
QuestObjectiveTracker.Header:HookScript("OnShow", function()
C_Timer.After(0, function() self:OnShow() end)
end)
end

self:UpdateQuestCount()
end

function QuestCounter:OnEvent(event, ...)
if event == "QUEST_ACCEPTED" or event == "QUEST_AUTOCOMPLETE" or
event == "QUEST_LOG_UPDATE" or event == "QUEST_REMOVED" or
event == "QUEST_WATCH_LIST_CHANGED" or event == "UNIT_QUEST_LOG_CHANGED" then
self:UpdateQuestCount()
end
end

QuestCounter:SetScript("OnEvent", QuestCounter.OnEvent)
QuestCounter:SetScript("OnLoad", QuestCounter.OnLoad)
QuestCounter:OnLoad()
