U1RegisterAddon("PlateColor", {
    title = LOCALE_zhCN and "源生血条增强" or "源生血條增強",
    defaultEnable = 1,
    tags = { TAG_INTERFACE },
    icon = [[Interface\AddOns\PlateColor\texture\pc]],
    desc = LOCALE_zhCN and "多功能源生血条增强插件。" or "多功能源生血條增強插件。",

    {
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function(cfg, v, loading) SlashCmdList["PLATECOLOR"]("") end,
    }

});

