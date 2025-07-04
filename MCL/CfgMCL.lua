U1RegisterAddon("MCL", {
    title = LOCALE_zhCN and "坐骑收集日志" or "坐騎收集日誌",
    load = "LOGIN",
    minimap = "LibDBIcon10_MCL!",
    defaultEnable = 1,
    tags = { TAG_INTERFACE, TAG_GOOD },
    desc = LOCALE_zhCN and "一个用于记录坐骑收集的工具。" or "一個用於記錄坐騎收集的工具。",
    icon = [[Interface\AddOns\MCL\mcl-logo-32]],

    {
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function(cfg, v, loading)
			Settings.OpenToCategory(U1GetSettingCategoryIDByName("MCL"))
        end
    }
});
