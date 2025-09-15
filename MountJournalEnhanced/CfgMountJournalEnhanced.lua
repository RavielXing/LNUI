U1RegisterAddon("MountJournalEnhanced", {
    title = LOCALE_zhCN and "坐骑收集增强" or "坐騎收集增強",
    defaultEnable = 0,
    load = "LOGIN",
    tags = { TAG_INTERFACE },
    icon = [[Interface\Addons\MountJournalEnhanced\UI\icons\mje.png]],
    desc = LOCALE_zhCN and "展示当前的收藏进度和待收集项目，帮助玩家更好地规划收集目标。" or "展示當前的收藏進度和待收集項目，幫助玩家更好地規劃收集目標。",

    {
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function(cfg, v, loading) SlashCmdList["MOUNTJOURNALENHANCED"]("options") end,
    }

});
