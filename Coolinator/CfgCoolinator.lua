U1RegisterAddon("Coolinator", {
    title = LOCALE_zhCN and "冷却管理器" or "冷卻管理器",
    defaultEnable = 0,
    load = "NORMAL",
    tags = { TAG_COMBATINFO },
    icon = [[Interface\AddOns\Coolinator\Assets\logo.tga]],
    desc = LOCALE_zhCN and "暴雪冷却管理器增强插件，支持自定义冷却、增益与法术布局。" or "暴雪冷卻管理器增強插件，支援自定義冷卻、增益與法術佈局。",
    pics = 1,

    {
        type = "button",
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function(cfg, v, loading)
            Settings.OpenToCategory(U1GetSettingCategoryIDByName("Coolinator"))
        end
    },

    {
        type = "button",
        text = LOCALE_zhCN and "进入/关闭编辑模式" or "進入/關閉編輯模式",
        callback = function(cfg, v, loading)
            local cmd = "/cooli d"
            local editBox = ChatEdit_GetLastActiveWindow()
            if not editBox then
                ChatFrame_OpenChat(cmd)
                editBox = ChatEdit_GetLastActiveWindow()
            end
            if editBox then
                editBox:SetText(cmd)
                ChatEdit_SendText(editBox)
            end
        end
    },
})