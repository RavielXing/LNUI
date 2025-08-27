local ADDON, Quest_Counter = ...
local classc = (CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS)[select(2, UnitClass("player"))]

-- 创建插件框架
local QuestCounter = CreateFrame("Frame", "QuestCounterFrame")
QuestCounter:RegisterEvent("ADDON_LOADED")
QuestCounter:RegisterEvent("PLAYER_LOGIN")

-- 最大任务数量
local MAX_QUESTS = 35

-- 本地化文本
local LOCALE_TEXT = {
    zhCN = "已接 %d/%d 个任务",
    zhTW = "已接 %d/%d 個任務",
    default = "Quests: %d/%d"
}

-- 获取本地化文本
local function GetLocalizedText(questsCounted)
    local locale = GetLocale()
    local formatString = LOCALE_TEXT[locale] or LOCALE_TEXT.default
    return string.format(formatString, questsCounted, MAX_QUESTS)
end

-- 计算任务数量的函数
local function CountQuests()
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

-- 更新任务计数显示
function QuestCounter:UpdateQuestCount()
    if not (QuestObjectiveTracker and QuestObjectiveTracker.Header and QuestObjectiveTracker.Header.Text) then
        return
    end
    
    local questsCounted = CountQuests()
    QuestObjectiveTracker.Header.Text:SetText(GetLocalizedText(questsCounted))
end

-- 事件处理函数
function QuestCounter:OnEvent(event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON then
        self:UnregisterEvent("ADDON_LOADED")
        self:Initialize()
    elseif event == "PLAYER_LOGIN" then
        self:UnregisterEvent("PLAYER_LOGIN")
        self:UpdateQuestCount()
    elseif event == "QUEST_ACCEPTED" or event == "QUEST_AUTOCOMPLETE" or
           event == "QUEST_LOG_UPDATE" or event == "QUEST_REMOVED" or
           event == "QUEST_WATCH_LIST_CHANGED" or event == "UNIT_QUEST_LOG_CHANGED" then
        self:UpdateQuestCount()
    end
end

-- 初始化函数
function QuestCounter:Initialize()
    -- 注册任务相关事件
    self:RegisterEvent("QUEST_ACCEPTED")
    self:RegisterEvent("QUEST_AUTOCOMPLETE")
    self:RegisterEvent("QUEST_LOG_UPDATE")
    self:RegisterEvent("QUEST_REMOVED")
    self:RegisterEvent("QUEST_WATCH_LIST_CHANGED")
    self:RegisterUnitEvent("UNIT_QUEST_LOG_CHANGED", "player")
    
    -- 确保在UI元素显示时更新显示
    if QuestObjectiveTracker and QuestObjectiveTracker.Header then
        QuestObjectiveTracker.Header:HookScript("OnShow", function()
            self:UpdateQuestCount()
        end)
    end
    
    -- 初始更新
    self:UpdateQuestCount()
end

-- 设置事件处理器
QuestCounter:SetScript("OnEvent", QuestCounter.OnEvent)