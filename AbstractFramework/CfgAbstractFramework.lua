U1RegisterAddon("AbstractFramework", {
    title = LOCALE_zhCN and "大脚工匠/黑市插件" or "大脚工匠/黑市插件",
    defaultEnable = 1,
    optionsAfterVar = 1,
    tags = {TAG_ITEM, TAG_GOOD },
    icon = [[Interface\AddOns\AbstractFramework\Media\Icons\AF]],
    desc = LOCALE_zhCN and "大脚工匠/黑市插件。" or "大脚工匠/黑市插件。",

	{
		text = "大脚工匠",
		callback = function()
			SlashCmdList["BFCRAFTSMAN"]()
		end,
	},
	
	{
		text = "大脚黑市",
		callback = function()
			SlashCmdList["BFBLACKMARKET"]()
		end,
	},

});

U1RegisterAddon("BFCraftsman", {
    parent = "AbstractFramework",
    minimap = "LibDBIcon10_BFCraftsman",
    title = LOCALE_zhCN and "勾选开启-大脚工匠" or "勾選開啓-大脚工匠",
    defaultEnable = 0,
    desc = LOCALE_zhCN and "大脚工匠。" or "大脚工匠。",
})

U1RegisterAddon("BFBlackMarket", {
    parent = "AbstractFramework",
    minimap = "LibDBIcon10_BFBlackMarket",
    title = LOCALE_zhCN and "勾选开启-大脚黑市" or "勾選開啓-大脚黑市",
    defaultEnable = 0,
    desc = LOCALE_zhCN and "大脚黑市。" or "大脚黑市。",
})