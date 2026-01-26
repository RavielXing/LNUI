U1RegisterAddon("TinyTooltip-Remake", {
    title = LOCALE_zhCN and "鼠标提示增强" or "鼠標提示增強",
    load = "NORMAL",
    defaultEnable = 1,
    tags = { TAG_INTERFACE },
    icon = [[Interface\Icons\Achievement_PVP_O_14]],
    desc = LOCALE_zhCN and "高度可定制的提示信息增强插件。" or "高度可定製的提示信息增強插件。",

    {
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function(cfg, v, loading)
			Settings.OpenToCategory(U1GetSettingCategoryIDByName("TinyTooltip-Remake"))
        end
    }

});
