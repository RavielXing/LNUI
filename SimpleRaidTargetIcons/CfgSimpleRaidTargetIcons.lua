U1RegisterAddon("SimpleRaidTargetIcons", {
    title = LOCALE_zhCN and "快速标记助手" or "快速標記助手",
    defaultEnable = 0,
    tags = { TAG_COMBATINFO },
    icon = [[Interface\Icons\Ability_Xaril_MasterPoisoner_White]],
    desc = LOCALE_zhCN and "双击任意单位或者目标头像，会弹出圆形排列的标记按钮。" or "雙擊任意單位或者目標頭像，會彈出圓形排列的標記按鈕。",

    {
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function(cfg, v, loading)
            local func = CoreIOF_OTC or InterfaceOptionsFrame_OpenToCategory
            func("SRTI")
        end
    }

});
