local function SetBlizzardCDM(enabled)
    local value = enabled and "1" or "0"
    local ok = pcall(function()
        C_CVar.SetCVar("cooldownViewerEnabled", value)
    end)
    if not ok then
        pcall(function()
            SetCVar("cooldownViewerEnabled", value)
        end)
    end
end

local function IsFlashed()
    return U1DB and U1DB.CoolinatorReloadFlashed and true or false
end

local function FlashReload()
    U1ChangeReloadList("Coolinator", false, 0, 1)
    if UUI and UUI.ReloadFlashRefresh then
        UUI.ReloadFlashRefresh()
    end
    if U1DB then
        U1DB.CoolinatorReloadFlashed = true
    end
end

U1RegisterAddon("Coolinator", {
    title = LOCALE_zhCN and "冷却管理器" or "冷卻管理器",
    defaultEnable = 0,
    load = "NORMAL",
    tags = { TAG_COMBATINFO },
    icon = [[Interface\AddOns\Coolinator\Assets\logo.tga]],
    desc = LOCALE_zhCN and "暴雪冷却管理器增强插件，支持自定义冷却、增益与法术布局。" or "暴雪冷卻管理器增強插件，支援自定義冷卻、增益與法術佈局。",
    pics = 1,

    runAfterLoad = function(info, name)
        if U1IsAddonEnabled(name) then
            local currentCDM = C_CVar.GetCVar("cooldownViewerEnabled")
            if currentCDM ~= "1" then
                SetBlizzardCDM(true)
            end

            if not IsFlashed() then
                FlashReload()
            end
        end
    end,

    toggle = function(name, info, enable, justload)
        if not justload then
            if enable then
                SetBlizzardCDM(true)

                if not IsFlashed() then
                    FlashReload()
                end
            else
                SetBlizzardCDM(false)

                if U1DB then
                    U1DB.CoolinatorReloadFlashed = false
                end
            end
        end
    end,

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

    {
        type = "text",
        text = '|cffFF2D2D勾选启用插件后，请"重载界面"。|r',
    },
})