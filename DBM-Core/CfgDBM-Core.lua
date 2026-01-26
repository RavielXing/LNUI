U1RegisterAddon("DBM-Core", {
    title = LOCALE_zhCN and "首领模块DBM" or "首領模塊DBM",
    defaultEnable = 1,
    load = "NORMAL", 
    minimap = "LibDBIcon10_DBM",
    frames = {"DBMMinimapButton"},
    tags = { TAG_RAID },
    icon = [[Interface\Icons\INV_Helmet_06]],
    desc = LOCALE_zhCN and "DBM是一款强大的老牌首领报警插件，让你在RAID副本中游刃有余。" or "DBM是一款強大的老牌首領報警插件，讓你在RAID副本中遊刃有余。",
    pics = 3,

    iconTip = "$title`显示距离提示窗",
    iconFunc = function()
        if DBM.RangeCheck:IsShown() then DBM.RangeCheck:Hide() else DBM.RangeCheck:Show() end
    end,

    {
        var="range",
        text="显示DBM距离提示窗",
        tip="说明`显示一个窗口显示和其他团员之间的距离。右键点击窗口可以设置距离、雷达模式等选项。",
        callback = function(cfg, v, loading) if(v)then DBM.RangeCheck:Show(nil, nil, true) else DBM.RangeCheck:Hide(true) end end,
    },

    {
        text="测试计时条",
        callback = function(cfg, v, loading) DBM:DemoMode() end,
    },
    {
        text="配置选项",
        callback = function(cfg, v, loading) SlashCmdList["DEADLYBOSSMODS"]("") end,
    },

});
-- U1RegisterAddon("DBM-Affixes", { title = "副本词缀模块", });
U1RegisterAddon("DBM-Brawlers", { title = '搏击俱乐部', });
U1RegisterAddon("DBM-Challenges", { title = "个人挑战模块", });
U1RegisterAddon("DBM-KhazAlgar", { title = "卡兹阿加世界", });
U1RegisterAddon("DBM-GUI", { title = "配置选项模块", });
U1RegisterAddon("DBM-Party-BC", { title = "5人本-燃烧的远征", });
U1RegisterAddon("DBM-Party-BfA", { title = "5人本-争霸艾泽拉斯", });
U1RegisterAddon("DBM-Party-Cataclysm", { title = "5人本-大地的裂变", });
U1RegisterAddon("DBM-Party-Dragonflight", { title = "5人本-巨龙时代", });
U1RegisterAddon("DBM-Party-Legion", { title = "5人本-军团再临", });
U1RegisterAddon("DBM-Party-MoP", { title = "5人本-熊猫人之谜", });
U1RegisterAddon("DBM-Party-Shadowlands", { title = "5人本-暗影国度", });
U1RegisterAddon("DBM-Party-Vanilla", { title = "5人本-经典旧世", });
U1RegisterAddon("DBM-Party-WoD", { title = "5人本-德拉诺之王", });
U1RegisterAddon("DBM-Party-WotLK", { title = "5人本-巫妖王之怒", });
U1RegisterAddon("DBM-Raids-WarWithin", { title = "团本-地心之战", });
U1RegisterAddon("DBM-StatusBarTimers", { title = "状态条计时器", load = "NORMAL", protected = nil, defaultEnable = 1, hide = 1, });
-- U1RegisterAddon("DBM-VPYike", { title = "夏一可語音包", load = "NORMAL", protected = 1 });
U1RegisterAddon("DBM-WorldEvents", { title = "世界事件模块", });
U1RegisterAddon("DBM-Delves-WarWithin", { title = "地下堡-地心之战", });
U1RegisterAddon("DBM-Party-WarWithin", { title = "5人本-地心之战", });
U1RegisterAddon("DBM-BrokenIsles", { title = "世界-破碎群岛", });
U1RegisterAddon("DBM-Raids-Legion", { title = "团本-军团幻彩", });