U1RegisterAddon("MeetingStone", {
    title = "集合石Foehn",
    desc = LOCALE_zhCN and "集合石 - Foehn：起源于集合石开源项目的长期维护版本，已内置原扩展插件的全部功能。" or "集合石 - Foehn：起源於集合石開源專案的長期維護版本，已內建原擴充插件的全部功能。",
    tags = { TAG_RAID },
    author = "heilongv",
    icon = [[Interface\AddOns\MeetingStone\Media\Logo.tga]],
    minimap = "LibDBIcon10_MeetingStone",
    nopic = 1,
    defaultEnable = 1,
    load = "NORMAL", -- 整合包按正常时机加载本插件（不推迟加载）
});
