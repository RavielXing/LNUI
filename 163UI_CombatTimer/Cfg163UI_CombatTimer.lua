U1RegisterAddon("163UI_CombatTimer", {
    title = LOCALE_zhCN and "战斗计时" or "戰鬥計時",
    tags = { TAG_COMBATINFO },
    atlas = "Mobile-CombatIcon",
    desc = LOCALE_zhCN and "显示进入战斗和战斗结束的提示，同时显示当前战斗持续时间，更多功能还会逐渐完善。" or "顯示進入戰鬥和戰鬥結束的提示，同時顯示當前戰鬥持續時間，更多功能還會逐漸完善。",
    pics = 1,
    author = "warbaby(爱不易)",
    defaultEnable = 1,
    frames = {"U1CT"},
    toggle = function(name, info, enable, justload)

        if enable then
            if U1CT_SetClassIcon then U1CT_SetClassIcon() end
            if U1CT_ApplyLockPosition then U1CT_ApplyLockPosition() end
            if U1CT_ApplyScale then U1CT_ApplyScale() end
            if U1CT_ApplyAnimDirection then U1CT_ApplyAnimDirection() end
            if U1CT_ApplyAnimTiming then U1CT_ApplyAnimTiming() end

            if U1CT_ApplyStyle then
                U1CT_ApplyStyle(true)
                U1CT_ApplyStyle(false)
            end

            if U1CT_StartTimer then
                if UnitAffectingCombat("player") then
                    U1CT_StartTimer(true)
                else
                    U1CT_StartTimer(false)
                end
            end

            U1CT:RegisterEvent("PLAYER_REGEN_DISABLED")
            U1CT:RegisterEvent("PLAYER_REGEN_ENABLED")
            U1CT:RegisterEvent("ENCOUNTER_START")
            U1CT:RegisterEvent("ENCOUNTER_END")
            U1CT:RegisterEvent("PLAYER_ENTERING_WORLD")
            if U1CT_UpdateVisibility then U1CT_UpdateVisibility() end
        else
            U1CT:UnregisterAllEvents()
            U1CT.start = nil
            U1CT:SetScript("OnUpdate", nil)
            if U1CT.Anim then U1CT.Anim:Stop() end
            -- lnui：关闭插件时把可能正在播放的横幅一起收掉，避免停在半场动画上
            if CombatTimerEnterBanner then CombatTimerEnterBanner:Hide() end
            if CombatTimerLeaveBanner then CombatTimerLeaveBanner:Hide() end
            U1CT:Hide()
        end
    end,

    {
        text = LOCALE_zhCN and "锁定位置" or "鎖定位置",
        var = "lock_position",
        default = false,
        callback = function(cfg, v, loading)

            if U1CT_ApplyLockPosition then
                U1CT_ApplyLockPosition(v)
            end
        end,
    },
    {
        text = LOCALE_zhCN and "提示文字位置" or "提示文字位置",
        var = "yoffset",
        type = "spin",
        range = { -500, 500, 50 },
        default = 200,
        callback = function(cfg, v, loading)

            if CombatTimerEnterBanner then
                CombatTimerEnterBanner:SetPoint("CENTER", 0, v)
            end

            if CombatTimerLeaveBanner then
                CombatTimerLeaveBanner:SetPoint("CENTER", 0, v)
            end

            if loading then return end

            if U1CT_PlayBanner then
                U1CT_PlayBanner(true)
            end
        end
    },
    {
        text = LOCALE_zhCN and "提示文字停留时间" or "提示文字停留時間",
        var = "duration",
        type = "spin",
        range = { 0.5, 2.5, 0.1 },
        default = 1.5,
        callback = function(cfg, v, loading)

            if U1CT_ApplyAnimTiming then
                U1CT_ApplyAnimTiming()
            end

            if loading then return end

            if U1CT_PlayBanner then
                U1CT_PlayBanner(true)
            end
        end
    },
    {
        text = LOCALE_zhCN and "进入战斗提示" or "進入戰鬥提示",
        var = "enter_anim",
        default = true,
        callback = function(cfg, v, loading)
            if not v or loading then return end

            if U1CT_PlayBanner then
                U1CT_PlayBanner(true)
            end
        end,

        {
            type = "input",
            text = LOCALE_zhCN and "主要文字" or "主要文字",
            var = "title",
            default = LOCALE_zhCN and "进入战斗" or "進入戰鬥",
            callback = function(cfg, v, loading)
                if U1CT_ApplyStyle then U1CT_ApplyStyle(true) end
                if loading then return end
                if U1CT_PlayBanner then U1CT_PlayBanner(true) end
            end,
        },
        {
            type = "spin",
            text = LOCALE_zhCN and "主要文字大小" or "主要文字大小",
            var = "title_font_size",
            range = { 12, 36, 1 },
            default = 22,
            callback = function(cfg, v, loading)
                if U1CT_ApplyStyle then U1CT_ApplyStyle(true) end
            end
        },
        {
            type = "input",
            text = LOCALE_zhCN and "次要文字" or "次要文字",
            var = "label",
            default = LOCALE_zhCN and "战斗计时" or "戰鬥計時",
            callback = function(cfg, v, loading)
                if U1CT_ApplyStyle then U1CT_ApplyStyle(true) end
                if loading then return end
                if U1CT_PlayBanner then U1CT_PlayBanner(true) end
            end,
        },
        {
            type = "spin",
            text = LOCALE_zhCN and "次要文字大小" or "次要文字大小",
            var = "label_font_size",
            range = { 10, 24, 1 },
            default = 14,
            callback = function(cfg, v, loading)
                if U1CT_ApplyStyle then U1CT_ApplyStyle(true) end
            end
        },
    },
    {
        text = LOCALE_zhCN and "动画方向" or "動畫方向",
        var = "anim_direction",
        type = "drop",
        options = {
            LOCALE_zhCN and "上下（进入自上而下，离开自下而上）" or "上下（進入自上而下，離開自下而上）", 1,
            LOCALE_zhCN and "左右（进入从左到右，离开从右到左）" or "左右（進入從左到右，離開從右到左）", 2,
        },
        default = 1,
        tip = LOCALE_zhCN and "说明`决定进出战斗横幅滑入滑出的方向`切换后立即播放一次预览" or "說明`決定進出戰鬥橫幅滑入滑出的方向`切換後立即播放一次預覽",
        callback = function(cfg, v, loading)
            if U1CT_ApplyAnimDirection then U1CT_ApplyAnimDirection() end
            if loading then return end

            if U1CT_PlayBanner then
                U1CT_PlayBanner(true)
            end
        end,
    },
    {
        text = LOCALE_zhCN and "进入战斗音效" or "進入戰鬥音效",
        var = "enter_sound",
        default = true,
        callback = function(cfg, v, loading)
            if not v or loading then return end

            if U1CT_PlaySound then
                U1CT_PlaySound(true)
            end
        end,

        {
            text = LOCALE_zhCN and "音效选择" or "音效選擇",
            var = "ogg",
            type = "drop",
            options = {
                LOCALE_zhCN and "女声开火" or "女聲開火", 9633,
                LOCALE_zhCN and "哐" or "哐", 17317,
                LOCALE_zhCN and "嘭" or "嘭", 962,
                LOCALE_zhCN and "咯噔" or "咯噔", "Interface/AddOns/163UI_CombatTimer/interface_ui_70_artifact_forge_colorchange_03.ogg",
            },
            default = "Interface/AddOns/163UI_CombatTimer/interface_ui_70_artifact_forge_colorchange_03.ogg",
            callback = function(cfg, v, loading)
                if not v or loading then return end

                if U1CT_PlaySound then
                    U1CT_PlaySound(true)
                end
            end,
        }
    },
    {
        text = LOCALE_zhCN and "离开战斗提示" or "離開戰鬥提示",
        var = "leave_anim",
        default = true,
        callback = function(cfg, v, loading)
            if not v or loading then return end

            if U1CT_PlayBanner then
                U1CT_PlayBanner(false)
            end
        end,

        {
            type = "input",
            text = LOCALE_zhCN and "提示文字" or "提示文字",
            var = "title",
            default = LOCALE_zhCN and "离开战斗" or "離開戰鬥",
            callback = function(cfg, v, loading)
                if U1CT_ApplyStyle then U1CT_ApplyStyle(false) end
                if loading then return end
                if U1CT_PlayBanner then U1CT_PlayBanner(false) end
            end,
        },
        {
            type = "spin",
            text = LOCALE_zhCN and "文字大小" or "文字大小",
            var = "leave_font_size",
            range = { 12, 36, 1 },
            default = 22,
            callback = function(cfg, v, loading)
                if U1CT_ApplyStyle then U1CT_ApplyStyle(false) end
            end
        },
    },
    {
        text = LOCALE_zhCN and "离开战斗音效" or "離開戰鬥音效",
        var = "leave_sound",
        default = false,
        callback = function(cfg, v, loading)
            if not v or loading then return end

            if U1CT_PlaySound then
                U1CT_PlaySound(false)
            end
        end,
    },
    {
        text = LOCALE_zhCN and "启用计时器" or "啟用計時器",
        var = "timer",
        default = true,
        callback = function(cfg, v, loading)

            if U1CT_UpdateVisibility then
                U1CT_UpdateVisibility()
            else
                CoreUIShowOrHide(U1CT, v)
            end

            if U1CT_UpdateTimerScript then U1CT_UpdateTimerScript() end
        end,

        {
            text = LOCALE_zhCN and "计时数字字体" or "計時數字字體",
            var = "timer_font",
            type = "drop",
            default = ChatFontNormal:GetFont() or "Fonts\\FRIZQT__.ttf",
            options = CtlSharedMediaOptions("font"),
            callback = function(cfg, v, loading)
                local font, size, outline = U1CT.text:GetFont()
                if not size or size <= 0 then size = 19 end
                if not outline then outline = "" end
                U1CT.text:SetFont(v, size, outline)

                if not loading and not InCombatLockdown() then
                    if U1CT_StartTimer then
                        U1CT_StartTimer(true)
                        CoreScheduleBucket("U1CT_CFG_STOP", 5.0, U1CT_StartTimer, false)
                    end
                end
            end,
        },
        {
            text = LOCALE_zhCN and "计时数字缩放" or "計時數字縮放",
            var = "timer_scale",
            type = "spin",
            range = { 0.6, 2.0, 0.1 },
            default = 1,
            tip = LOCALE_zhCN and "说明`调整计时器整体的显示大小`原尺寸为 1.0" or "說明`調整計時器整體的顯示大小`原尺寸為 1.0",
            callback = function(cfg, v, loading)
                if U1CT_ApplyScale then U1CT_ApplyScale() end
            end,
        },
        {
            text = LOCALE_zhCN and "非战斗时显示" or "非戰鬥時顯示",
            var = "show_idle",
            default = true,
            tip = LOCALE_zhCN and "说明`关闭后只在战斗中出现计时器`离开战斗立即隐藏" or "說明`關閉後只在戰鬥中出現計時器`離開戰鬥立即隱藏",
            callback = function(cfg, v, loading)
                if U1CT_UpdateVisibility then U1CT_UpdateVisibility() end
            end,
        },
        {
            text = LOCALE_zhCN and "计时精度" or "計時精度",
            var = "timer_precision",
            type = "drop",
            options = {
                LOCALE_zhCN and "0.01 秒（百分之一）" or "0.01 秒（百分之一）", 0.01,
                LOCALE_zhCN and "0.1 秒（十分之一）" or "0.1 秒（十分之一）", 0.1,
            },
            default = 0.1,
            tip = LOCALE_zhCN and "说明`0.01 秒刷新更细腻，0.1 秒更省性能`只影响小数位的显示" or "說明`0.01 秒刷新更細膩，0.1 秒更省效能`只影響小數位的顯示",
            callback = function(cfg, v, loading)
                if U1CT_ApplyPrecision then U1CT_ApplyPrecision() end
            end,
        },
    },
    {
        text = LOCALE_zhCN and "显示职业图标" or "顯示職業圖標",
        var = "show_class_icon",
        default = true,
        callback = function(cfg, v, loading)

            if U1CT_SetFactionTexture then
                U1CT_SetFactionTexture()
            end

            if loading then return end

            if U1CT_PlayBanner then
                U1CT_PlayBanner(true)
            end
        end,

        {
            type = "spin",
            text = LOCALE_zhCN and "图标贴边距离" or "圖示貼邊距離",
            var = "class_icon_inset",
            range = { -50, 50, 1 },
            default = 30,
            tip = LOCALE_zhCN and "说明`图标到横幅左右边缘的距离，单位像素`正数向内缩（越大越靠中间），0 为刚好贴边，负数向外移出横幅`默认 30" or "說明`圖示到橫幅左右邊緣的距離，單位像素`正數向內縮（越大越靠中間），0 為剛好貼邊，負數向外移出橫幅`預設 30",
            callback = function(cfg, v, loading)

                if U1CT_SetClassIcon then U1CT_SetClassIcon() end

                if loading then return end

                if U1CT_PlayBanner then U1CT_PlayBanner(true) end
            end,
        },
        {
            type = "spin",
            text = LOCALE_zhCN and "图标大小" or "圖示大小",
            var = "class_icon_size",
            range = { 30, 90, 2 },
            default = 58,
            tip = LOCALE_zhCN and "说明`职业图标的边长像素`默认 58，与横幅高度约 80 时观感最协调" or "說明`職業圖示的邊長像素`預設 58，與橫幅高度約 80 時觀感最協調",
            callback = function(cfg, v, loading)

                if U1CT_SetClassIcon then U1CT_SetClassIcon() end

                if loading then return end

                if U1CT_PlayBanner then U1CT_PlayBanner(true) end
            end,
        },
    },
    {
        text = LOCALE_zhCN and "上次战斗时长" or "上次戰鬥時長",
        var = "last_duration",
        visible = false,
        default = 0,
    },
    {
        text = LOCALE_zhCN and "最长战斗时长" or "最長戰鬥時長",
        var = "best_duration",
        visible = false,
        default = 0,
    },
})
