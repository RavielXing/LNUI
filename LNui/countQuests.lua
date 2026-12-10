local ADDON, Quest_Counter = ...
QuestCounter = CreateFrame("Frame", "QuestCounterFrame")
local pendingUpdate = false

local function getMaxQuests()
    return C_QuestLog.GetMaxNumQuestsCanAccept() or MAX_QUESTLOG_QUESTS or 35
end

local function countQuests()
    local questsCounted = 0
    local numQuestLogEntries = C_QuestLog.GetNumQuestLogEntries()

    for index = 1, numQuestLogEntries do
        local questInfo = C_QuestLog.GetInfo(index)

        if questInfo and not questInfo.isHeader and not questInfo.isHidden then
            questsCounted = questsCounted + 1
        end
    end

    return questsCounted
end

local function getHeaderText()
    local header = QuestObjectiveTracker and QuestObjectiveTracker.Header

    return header and header.Text
end

function QuestCounter:UpdateQuestCount()
    local headerText = getHeaderText()
    if not headerText then return end
    local questsCounted = countQuests()
    local displayText = string.format(LOCALE_zhCN and "已接 %d/%d 个任务" or "已接 %d/%d 個任務", questsCounted, getMaxQuests())

    if headerText:GetText() ~= displayText then
        headerText:SetText(displayText)
    end
end

local function scheduleUpdate()
    if pendingUpdate then return end
    pendingUpdate = true
    C_Timer.After(0, function()
        pendingUpdate = false
        QuestCounter:UpdateQuestCount()
    end)
end

function QuestCounter:OnEvent(event, ...)

    if event == "QUEST_LOG_UPDATE" or event == "QUEST_ACCEPTED" or event == "PLAYER_LOGIN" then
        scheduleUpdate()
    end
end

function QuestCounter:OnLoad()
    self:RegisterEvent('QUEST_LOG_UPDATE')
    self:RegisterEvent('QUEST_ACCEPTED')
    self:RegisterEvent('PLAYER_LOGIN')
    self:SetScript("OnEvent", QuestCounter.OnEvent)
    self:UpdateQuestCount()
end

QuestCounter:OnLoad()
