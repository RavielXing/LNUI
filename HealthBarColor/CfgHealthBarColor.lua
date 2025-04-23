U1RegisterAddon("HealthBarColor", {
    title = LOCALE_zhCN and "头像血条颜色" or "頭像血條顏色",
    load = "LOGIN",
    minimap = "LibDBIcon10_HealthBarColor",
    defaultEnable = 1,
    tags = { TAG_INTERFACE },
    desc = LOCALE_zhCN and "暴雪头象职业染色。" or "暴雪頭象職業染色。",
    icon = [[Interface\AddOns\HealthBarColor\Media\Textures\Icon]],
    weakConflicts = { "ShadowedUnitFrames" },
});
