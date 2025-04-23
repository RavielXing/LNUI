U1RegisterAddon("AbstractFramework", {
    title = LOCALE_zhCN and "大脚工匠" or "大脚工匠",
    defaultEnable = 0,
    optionsAfterVar = 1,
    tags = {TAG_ITEM, TAG_GOOD },
    icon = [[Interface\AddOns\BFCraftsman\BFC]],
    desc = LOCALE_zhCN and "BFCraftsman 是一个简化工匠与客户之间连接的插件，提供游戏内制作服务平台，工匠可以轻松发布和管理其代工服务，玩家可以快速找到并联系可用的工匠，通过插件消息实现近乎实时的通信，无需外部网站。" or "BFCraftsman 是一個簡化工匠與客戶之間連接的插件，提供遊戲內製作服務平臺，工匠可以輕松發布和管理其代工服務，玩家可以快速找到並聯系可用的工匠，通過插件消息實現近乎實時的通信，無需外部網站。",

	{
		text = "配置插件",
		callback = function()
			SlashCmdList["BFCRAFTSMAN"]()
		end,
	},

});

U1RegisterAddon("BFCraftsman", {
    parent = "AbstractFramework",
    minimap = "LibDBIcon10_BFCraftsman",
    title = LOCALE_zhCN and "大脚工匠" or "大脚工匠",
    defaultEnable = 0,
    desc = LOCALE_zhCN and "大脚工匠。" or "大脚工匠。",
})