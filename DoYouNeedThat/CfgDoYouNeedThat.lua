U1RegisterAddon("DoYouNeedThat", {
    title = LOCALE_zhCN and "你要这装备吗？" or "你要這裝備嗎？",
    defaultEnable = 0,
    tags = {TAG_ITEM, TAG_GOOD },
    icon = [[Interface\Cursor\pickup]],
    desc = LOCALE_zhCN and "战斗结束后，出现你需要的装备时候，可以私密对方求装备。" or "戰斗結束後，出現你需要的裝備時候，可以私密對方求裝備。",

    {
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function(cfg, v, loading)
            local func = CoreIOF_OTC or InterfaceOptionsFrame_OpenToCategory
            func("DoYouNeedThat")
        end
    },

});
