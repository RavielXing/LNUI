U1RegisterAddon("Hekili", {
    title = LOCALE_zhCN and "Hekili 输出助手" or "Hekili 輸出助手",
    defaultEnable = 0,
    minimap = "LibDBIcon10_Hekili",
    tags = { TAG_COMBATINFO, TAG_GOOD },
    icon = [[Interface\AddOns\Hekili\Textures\LOGO-ORANGE]],
	modifier = "胡里胡涂@NGA",
    desc = LOCALE_zhCN and "画面上会显示3个图示，提示现在和接下来建议施放的技能，跟著图示按技能，做为输出迴圈的新手教学，快速上手这个职业。``也可以在设定中启用快捷列闪烁的功能，提示你该施放的技能，哪个亮就按哪个。" or "畫面上會顯示3個圖示，提示現在和接下來建議施放的技能，跟著圖示按技能，做為輸出迴圈的新手教學，快速上手這個職業。``也可以在設定中啟用快捷列閃爍的功能，提示你該施放的技能，哪個亮就按哪個。",

    {
        text = "设定选项",
        callback = function() SlashCmdList["ACECONSOLE_HEKILI"]("") end,
    },
	{
        text = "解锁/锁定位置",
        callback = function() SlashCmdList["ACECONSOLE_HEKILI"]("move") end,
    },
	{
	type = "text",
        text = "|cffFF2D2D勾选启用插件后，请“重载界面”。|r",       
	},
})
