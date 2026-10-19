U1RegisterAddon("StatDiminishing", {
    title = LOCALE_zhCN and "属性溢出提示" or "屬性溢出提示",
    defaultEnable = 0,
    tags = { TAG_INTERFACE },
    icon = 135768,
    desc = LOCALE_zhCN and "在角色面板悬停属性时显示当前的递减档位与惩罚，覆盖全部7项副属性。" or "在角色屬性面板懸停屬性時顯示當前的遞減檔位與懲罰，覆蓋全部7項副屬性。",
    author = "heilongv",
    pics = 1,

    toggle = function(name, info, enable)
        if StatDiminishing_SetEnabled then StatDiminishing_SetEnabled(enable) end
    end,

    -- 不带var的数组项按163UI约定文件就是按钮(CfgExample)
    -- 插件自己的面板功能是全的, 这里只给个入口, 暂时不考虑把选项嵌入面板
    {
        text = LOCALE_zhCN and "设置" or "設定",
        callback = function()
            if StatDiminishing_OpenConfig then StatDiminishing_OpenConfig() end
        end,
    },
})
