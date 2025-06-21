U1RegisterAddon("TalentTreeTweaks", {
    title = LOCALE_zhCN and "缓解卡动作条" or "緩解卡動作條",
    defaultEnable = 0,
    tags = { TAG_MANAGEMENT },
    desc = LOCALE_zhCN and "专门用于德鲁伊、盗贼职业，一个缓解动作条失效/卡动作条的插件。" or "專門用於德魯伊、盜賊職業，一個緩解動作條失效/卡動作條的插件。",
    icon = [[Interface\Icons\Achievement_PVP_O_10]],

	{
	type = "text",
        text = "|cffFF2D2D勾选启用插件后，请“重载界面”。|r",      
	},

    {
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function(cfg, v, loading)
			Settings.OpenToCategory(U1GetSettingCategoryIDByName("Talent Tree Tweaks"))
        end
    }
});
