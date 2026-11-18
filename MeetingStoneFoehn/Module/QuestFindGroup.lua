BuildEnv(...)

local function OnBeginFindQuestGroup(_, questID)
    if InCombatLockdown() or not PVEFrame or not PVEFrame:IsShown() or C_LFGList.HasActiveEntryInfo() then
        return
    end
    if issecretvalue(questID) then
        return
    end
    local activityID, categoryID, _, questName = LFGListUtil_GetQuestCategoryData(questID)
    if issecretvalue(activityID) or issecretvalue(categoryID) or not activityID or not categoryID then
        return
    end
    if issecretvalue(questName) then
        questName = nil
    end
    local quest = { questID = questID, activityID = activityID, categoryID = categoryID, questName = questName }
    if not BrowsePanel:AdoptExternalSearch(GetActivityCode(nil, nil, categoryID), quest) then
        return
    end
    HideUIPanel(PVEFrame)
    Addon:ShowModule('MainPanel')
    MainPanel:SelectPanel(BrowsePanel)
end

if type(LFGListFrame_BeginFindQuestGroup) == 'function' then
    hooksecurefunc('LFGListFrame_BeginFindQuestGroup', OnBeginFindQuestGroup)
end
