BuildEnv(...)
-- 任务追踪栏的“找组”（绿眼睛）接到集合石浏览页。
-- 暴雪那条路（LFGList.lua）：LFGListUtil_FindQuestGroup → 没挂牌时LFGListFrame_BeginFindQuestGroup：
--   PVEFrame_ShowFrame开暴雪的预创建队伍页 → 选任务所在分类 → C_LFGList.SetSearchToQuestID把搜索框写成这个任务 → 发一次搜索
--   → 给暴雪创建页设“任务”自动建队。这条路不经过LFGListUtil_OpenBestWindow，Main.lua那个钩子接不到。
-- 这里在它后面挂个后置钩子：暴雪那次搜索已经发出去了，浏览页把下拉框选到同一个分类、把那次搜索认成自己的
-- （BrowsePanel:AdoptExternalSearch），接过来了才收起暴雪窗口、打开集合石浏览页，结果回来屏蔽名单等过滤照常生效。
-- 不自己再搜一次（连着两次会被节流），不碰暴雪的框和函数，不用pcall吞错。
-- 下面几种窗口留给暴雪，什么都不做：
--   战斗中（插件收不了UI面板，见Main.lua那个钩子的同一条）；
--   暴雪没开窗口（这个任务没有找组活动）；
--   挂着牌（暴雪那次是撤牌：撤完它会再调一次本函数，那时再接）；
--   任务映射不到活动/分类，或读到的是secret（不比较、不拼接）；
--   浏览页接不过来（受限、菜单还没到、浏览菜单里没有这个分类）。
-- 接过来时把任务交给浏览页（只在内存里），浏览页底部出“按任务建队”，点了进集合石创建页的任务模式（CreatePanel:OpenQuestCreate），
-- 不用回暴雪窗口建队。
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
