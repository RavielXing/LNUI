U1RegisterAddon("GladiatorlosSA2", {
    title = LOCALE_zhCN and "PVP语音提示" or "PVP語音提示",
    defaultEnable = 0,
    -- optionsAfterLogin = 1,
    -- load = "LOGIN",

    tags = { TAG_PVP },
    icon = [[Interface\Icons\Achievement_PVP_O_14]],
    desc = LOCALE_zhCN and "语音提示所有与PVP相关的地方玩家技能，例如控制、打断之类。默认仅在竞技场启用，请使用/gsa命令打开配置界面进行修改。" or "語音提示所有與PVP相關的地方玩家技能，例如控製、打斷之類。默認僅在競技場啟用，請使用/gsa命令打開配置界面進行修改。",

    {
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function(cfg, v, loading) CoreIOF_OTC("GladiatorlosSA") end,
    },
    {
        text = LOCALE_zhCN and "选择性启用语音警报" or "選擇性啟用語音警報",
        var = "notall",
        default = 1,
        getvalue = function() return not GladiatorlosSA.db1.profile.all end,
        callback = function(cfg, v, loading) GladiatorlosSA.db1.profile.all = not v end,
        {
            text = LOCALE_zhCN and "在竞技场中启用" or "在競技場中啟用",
            var = "arena",
            default = 1,
            getvalue = function() return GladiatorlosSA.db1.profile.arena end,
            callback = function(cfg, v, loading) GladiatorlosSA.db1.profile.arena = not not v end,
        },
        {
            text = LOCALE_zhCN and "在战场中启用" or "在戰場中啟用",
            var = "battleground",
            default = 1,
            getvalue = function() return GladiatorlosSA.db1.profile.battleground end,
            callback = function(cfg, v, loading) GladiatorlosSA.db1.profile.battleground = not not v end,
        },
        {
            text = LOCALE_zhCN and "在野外启用" or "在野外啟用",
            var = "field",
            getvalue = function() return GladiatorlosSA.db1.profile.field end,
            callback = function(cfg, v, loading) GladiatorlosSA.db1.profile.field = not not v end,
        },
    },
});