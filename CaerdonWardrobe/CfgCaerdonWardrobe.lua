U1RegisterAddon("CaerdonWardrobe", {
    title = LOCALE_zhCN and "幻化装备提示" or "幻化裝備提示",
    defaultEnable = 1,
    tags = {TAG_ITEM},
    icon = [[Interface\Store\category-icon-featured]],
    desc = LOCALE_zhCN and "显示幻化装备收藏提示。" or "顯示幻化裝備收藏提示。",

    {
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function(cfg, v, loading)
			Settings.OpenToCategory(U1GetSettingCategoryIDByName("Caerdon Wardrobe"))
        end
    }
});

