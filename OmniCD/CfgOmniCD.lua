U1RegisterAddon("OmniCD", {
    title = LOCALE_zhCN and "队友技能监控" or "隊友技能監控",
    defaultEnable = 0,
    load = "LATER",
    --optdeps = { "Grid", "CompactRaid", "ShadowedUnitFrames" },

    tags = { TAG_RAID },
    icon = [[Interface\AddOns\OmniCD\Media\omnicd-logo64-c]],

    desc = LOCALE_zhCN and "在小队框架或独立显示队友的打断爆发等重要技能冷却计时，部分功能和ExRT重复。" or "在小隊框架或獨立顯示隊友的打斷爆發等重要技能冷卻計時，部分功能和ExRT重復。",
    toggle = function(name, info, enable, justload)
    end,

    {
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function(cfg, v, loading) SlashCmdList["OmniCD"]("") end,
    },
});