U1RegisterAddon("WeakAuras", {
    title = "WeakAuras2",
    defaultEnable = 0,
    load = "NORMAL",
    minimap = "LibDBIcon10_WeakAuras",
    tags = { TAG_RAID },
    icon = "Interface\\AddOns\\WeakAuras\\Media\\Textures\\icon.blp",
    desc = LOCALE_zhCN and "Weakauras是一款功能强大的光环条监控插件。可以监控游戏中角色的技能冷却时间、特效触发提醒，还可以通过直接复制黏贴字符串来拷贝其他玩家的WA设置界面。可以说如果想彻底掌握一个职业，WA的设置是不可或缺的一环。" or "Weakauras是一款功能強大的光環條監控插件。可以監控遊戲中角色的技能冷卻時間、特效觸發提醒，還可以通過直接復製黏貼字符串來拷貝其他玩家的WA設置界面。可以說如果想徹底掌握一個職業，WA的設置是不可或缺的一環。",

    {
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function(cfg, v, loading) SlashCmdList.WEAKAURAS("") end,
    },

});

U1RegisterAddon("WeakAurasModelPaths", { parent = "WeakAuras", title = "WeakAuras: 模型库", protected = nil, hide = nil });
U1RegisterAddon("WeakAurasOptions", { parent = "WeakAuras", title = "WeakAuras: 配置界面", protected = nil, hide = nil });
U1RegisterAddon("WeakAurasTemplates", { parent = "WeakAuras", title = "WeakAuras: 预设模板", protected = nil, hide = nil });
U1RegisterAddon("WeakAurasArchive", { parent = "WeakAuras", title = "WeakAuras: 档案库", protected = nil, hide = nil });