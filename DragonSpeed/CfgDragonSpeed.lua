U1RegisterAddon("DragonSpeed", {
    title = LOCALE_zhCN and "坐骑能量条美化" or "坐騎能量條美化",
    defaultEnable = 1,
    tags = { TAG_INTERFACE },
    icon = [[Interface\AddOns\DragonSpeed\icon]],
    desc = LOCALE_zhCN and "显示龙骑滑翔速度并自定义坐骑能量条主题。" or "显示龙骑滑翔速度并自定义坐骑能量条主题。",

    {
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function(cfg, v, loading) Settings.OpenToCategory(U1GetSettingCategoryIDByName("DragonSpeed")) end,
    },
});