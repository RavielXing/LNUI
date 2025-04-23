U1RegisterAddon("Comergy_Redux", {
    title = LOCALE_zhCN and "职业能量监控" or "職業能量監控",
    defaultEnable = 0,
    tags = { TAG_COMBATINFO },
    icon = [[Interface\Icons\INV_Artifact_XP04]],

    desc = LOCALE_zhCN and "轻量美观的能量及资源点数监控插件。``可以作为潜行者和死亡骑士的连击点/符文监控，也支持神圣能量、灵魂碎片、奥术冲能、真气的显示，适用于各个职业。" or "輕量美觀的能量及資源點數監控插件。``可以作為潛行者和死亡騎士的連擊點/符文監控，也支持神聖能量、靈魂碎片、奧術沖能、真氣的顯示，適用於各個職業。",

    toggle = function(name, info, enable, justload)
        if justload then
            if Comergy_Settings.Enabled == false then
                Comergy_Settings.Enabled = true
                CoreScheduleTimer(false, 0.1, ComergyOnConfigChange)
            end
            hooksecurefunc("ComergyOnConfigChange", function()
                if Comergy_Settings.Enabled then
                    EnableAddOn("Comergy_Redux")
                else
                    DisableAddOn("Comergy_Redux")
                end
            end)
            CoreHideOnPetBattle(ComergyMainFrame)
        else
            Comergy_Settings.Enabled = enable
            ComergyOnConfigChange()
            return false
        end
    end,

    {
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function()
            SlashCmdList["COMERGY"]()
        end
    },

    {
        text = LOCALE_zhCN and "锁定框体位置" or "鎖定框體位置",
        var = "Locked",
        getvalue = function() return Comergy_Settings.Locked end,
        callback = function(cfg, v, loading)
            Comergy_Settings.Locked = v
            if not loading then ComergyOnConfigChange() end
        end
    },

    {
        text = LOCALE_zhCN and "垂直显示模式" or "垂直顯示模式",
        var = "VerticalBars",
        getvalue = function() return Comergy_Settings.VerticalBars end,
        callback = function(cfg, v, loading)
            Comergy_Settings.VerticalBars = v
            if not loading then ComergyOnConfigChange() end
        end
    },

    {
        text = LOCALE_zhCN and "显示玩家血条" or "顯示玩家血條",
        var = "ShowPlayerHealthBar",
        default = 1,
        getvalue = function() return Comergy_Settings.ShowPlayerHealthBar end,
        callback = function(cfg, v, loading)
            if loading then return end
            Comergy_Settings.ShowPlayerHealthBar = v
            ComergyOnConfigChange()
        end
    },

    {
        text = LOCALE_zhCN and "显示目标血条" or "顯示目標血條",
        var = "ShowTargetHealthBar",
        default = 1,
        getvalue = function() return Comergy_Settings.ShowTargetHealthBar end,
        callback = function(cfg, v, loading)
            if loading then return end
            Comergy_Settings.ShowTargetHealthBar = v
            ComergyOnConfigChange()
        end
    },

    {
        text = LOCALE_zhCN and "重置所有设置为默认" or "重置所有設置為默認",
        confirm = LOCALE_zhCN and "设置将无法恢复！\n确认重置并自动重载界面？" or "設置將無法恢復！\n確認重置並自動重載界面？",
        callback = function()
            Comergy_Config = nil
            ReloadUI()
        end
    },

});

U1RegisterAddon("Comergy_Redux_Options", { protected = 1, hide = 1 })

