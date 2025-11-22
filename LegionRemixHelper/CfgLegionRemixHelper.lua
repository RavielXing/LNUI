U1RegisterAddon("LegionRemixHelper", {
    title = LOCALE_zhCN and "军团幻境助手" or "軍團幻境助手",
    defaultEnable = 1,
    load = "NORMAL",
    tags = { TAG_MANAGEMENT, TAG_GOOD  },
    icon = [[Interface\Addons\LegionRemixHelper\Media\Textures\logo]],
    desc = LOCALE_zhCN and "军团幻境必备的专属插件，可以协助我们更好的玩军团幻境。" or "軍團幻境必備的專屬插件，可以協助我們更好的玩軍團幻境。",

    {
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function(cfg, v, loading) Settings.OpenToCategory(U1GetSettingCategoryIDByName("LegionRemixHelper")) end,
    },

    {
        type = "text",
        text = "|cffFF2D2D勾选启用插件后，请“重载界面”。|r",       
    },

});