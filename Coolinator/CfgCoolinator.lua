-- ============================================================
-- 同步设置暴雪自带冷却管理器启用状态
-- 放在 U1RegisterAddon 外面，避免污染配置表
-- ============================================================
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

-- 手动勾选启用插件，重载插件按钮闪烁（仅首次勾选时闪烁一次）
-- 标记必须存入 U1DB 持久化：勾选后插件立即加载（runAfterLoad 触发闪烁），
-- 之后每次重载界面插件都会再次加载，靠该标记避免重复闪烁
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
            -- ============================================================
            -- Coolinator 加载后，确保暴雪自带冷却管理器已启用
            -- 处理玩家手动在游戏设置里关闭 CDM 的情况
            -- 手动勾选启用时插件会立即加载并走到这里，在此处闪烁
            -- "重载界面"按钮；该标记已持久化，之后重载界面不再闪烁
            -- ============================================================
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
                -- ============================================================
                -- 勾选启用 Coolinator 时，同步启用暴雪自带冷却管理器
                -- （手动勾选未加载插件时走的是 U1LoadAddOn 流程，
                --   toggle 以 justload 调用，闪烁实际在 runAfterLoad 中完成）
                -- ============================================================
                SetBlizzardCDM(true)

                if not IsFlashed() then
                    FlashReload()
                end
            else
                -- ============================================================
                -- 取消勾选禁用 Coolinator 时，同步禁用暴雪自带冷却管理器
                -- 重置标记，下次勾选时会再次闪烁提示
                -- ============================================================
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
