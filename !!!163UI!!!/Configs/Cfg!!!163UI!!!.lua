local L = select(2,...).L
U1_NEW_ICON = '|TInterface\\OptionsFrame\\UI-OptionsFrame-NewFeatureIcon:0:0:0:-1|t'
U1_LOAD_CONFIRM_TAINT = LOCALE_zhCN and "可能导致卡动作条，建议先别用" or "可能導致卡動作條，建議先別用"

function U1CfgMakeCVarOption(title, cvar, default, options)
    local info = u1copy(options) or {}

    info.text = title
    info.var = "cvar_"..cvar
    info.dontCompareDefaultWhenSave = true
    local origin_callback = info.callback

    if pcall(GetCVarDefault, cvar) then
        info.getvalue = info.getvalue or function()
            if info.type == "checkbox" or info.type == nil then
                return GetCVarBool(cvar)
            else
                local v = tostring(GetCVar(cvar))
                if v == "nil" then return tostring(GetCVarDefault(cvar)) else return v end
            end
        end
        info.callback = function(cfg, v, loading)
            if loading then
                if U1DB.configs[cfg._path] == nil then
                    return
                end
            end
            if( false and InCombatLockdown()) then
                U1Message(LOCALE_zhCN and "战斗中无法设置此选项,请结束战斗后重试." or "戰鬥中無法設置此選項,請結束戰鬥後重試.")
            else
                if origin_callback then
                    origin_callback(cfg, v, loading)
                else
                    SetCVar(cvar, v)
                end
            end
        end
        if info.default ~= nil then U1Message(LOCALE_zhCN and "CVAR选项的default没效果，在参数上设置" or "CVAR選項的default沒效果，在參數上設置", info.cvar) end
        if default ~= nil then info.defaultFirstRun = default end
    else
        info.disabled = 1
        info.tip = format(LOCALE_zhCN and "已失效``当前版本没有'%s'这个设置变量'" or "已失效``當前版本沒有'%s'這個設置變量'", cvar)
        info.getvalue = nil
        info.callback = nil
    end

    return info
end

U1RegisterAddon("!!!Libs", { load = "NORMAL", protected = 1, hide = 1 }) U1EnableAddOn("!!!Libs")

U1RegisterAddon("!!!163UI!!!", {
    title = L["爱不易"],
    tags = {TAG_MANAGEMENT},
    desc = L["爱不易是新一代整合插件。其设计理念是兼顾整合插件的易用性和单体插件的灵活性，同时适合普通和高级用户群体。|n|n    功能上，爱不易实现了任意插件的随需加载，并可先进入游戏再逐一加载插件，此为全球首创。此外还有标签分类、拼音检索、界面缩排等特色功能。"],
    protected = 1,
    icon = "Interface\\AddOns\\!!!163UI!!!\\Textures\\UI2-logo",
    nopic = 1,
    author = L["爱不易"],

    {
        var = "showTrackerButton",
        default = true,
        text = U1_NEW_ICON .. "显示任务通报和自动交接",
        tip = LOCALE_zhCN and "说明`任务追踪标题栏这两个按钮因为有加载对应插件的功能，所以是比较特殊的存在，无法通过关闭插件来隐藏。只能在设置里加一个选项。" or "說明`任務追蹤標題欄這兩個按鈕因為有加載對應插件的功能，所以是比較特殊的存在，無法通過關閉插件來隱藏。只能在設置裏加一個選項。",
        callback = function(cfg, v, loading)
            RunOnNextFrame(function()
                if QuestAnnounceTrackerQuickSwitch then CoreUIShowOrHide(QuestAnnounceTrackerQuickSwitch, v) end
                local btn = AutoTurnInTrackerQuickSwitch
                if btn then
                    if btn.SetCfgVisible then
                        -- AutoTurnIn 的按钮有自己的可见性轮询，必须把设置写进轮询里去
                        btn:SetCfgVisible(v ~= false)
                    else
                        CoreUIShowOrHide(btn, v)
                    end
                end
            end)
        end
    },

    {
        var = "soundRedirect",
        text = LOCALE_zhCN and "插件声音通过主声道播放" or "插件聲音通過主聲道播放",
        tip = LOCALE_zhCN and "说明`开启此选项后，第三方的插件音效会从主声道播放，而不是默认的'声音效果'声道。这样就可以把所有的音效都关掉，但不会错过插件提示的声音。`注意，'系统-声音'设置里最上面的'开启声效'不能管, 要关的是'声音效果'和'环境音效'" or "說明`開啟此選項後，第三方的插件音效會從主聲道播放，而不是默認的'聲音效果'聲道。這樣就可以把所有的音效都關掉，但不會錯過插件提示的聲音。`註意，'系統-聲音'設置裏最上面的'開啟聲效'不能管, 要關的是'聲音效果'和'環境音效'",
        default = 1,
        callback = function(cfg, v, loading)
            if loading then
                local config = cfg._path
                local playS, playSF = PlaySound, PlaySoundFile
                local wipe, playing, looping, updater = table.wipe, {}, {}, CreateFrame("Frame", "U1_SOUND_REDIRECT")
                looping[SOUNDKIT.UI_BONUS_LOOT_ROLL_LOOP or ""] = true
                looping[SOUNDKIT.IG_CREATURE_AGGRO_SELECT or 0] = true
                looping[SOUNDKIT.IG_CHARACTER_NPC_SELECT or 0] = true
                looping[SOUNDKIT.IG_CREATURE_NEUTRAL_SELECT or 0] = true
                looping[SOUNDKIT.INTERFACE_SOUND_LOST_TARGET_UNIT or 0] = true
                updater:SetScript("OnUpdate", function(self) wipe(playing) end)
                if CreateLoopingSoundEffectEmitter then
                    hooksecurefunc("CreateLoopingSoundEffectEmitter", function(startingSound, loopingSound)
                        if type(loopingSound) == "number" or type(loopingSound) == "string" then
                            looping[loopingSound] = true
                        end
                    end)
                end
                local function shouldRedirect(channel, sound)
                    if type(sound) ~= "number" and type(sound) ~= "string" then
                        return false
                    end
                    if issecretvalue and issecretvalue(sound) then
                        return false
                    end
                    local ok, isLooping = pcall(function() return looping[sound] end)
                    if ok and isLooping then return end
                    if(not U1GetCfgValue(config)) then return end
                    channel = channel and type(channel) == "string" and channel:upper() or "SFX"
                    if(channel == "MASTER") then return end
                    local ok2, isPlaying = pcall(function() return playing[sound] end)
                    if ok2 and isPlaying then return end
                    if(GetCVarBool("Sound_EnableSFX") and channel~="MUSIC" and channel~="MASTER" and channel~="AMBIENCE") then return end
                    pcall(function() playing[sound] = true end)
                    return true
                end
                -- 说明：PlaySound 在暴雪自己的界面排版链里也会被调用（例如任务追踪器换阶段），
                -- 这里的钩子一旦抛错会连带把调用方一起打断，所以钩子体一律用 pcall 隔离，
                -- 出问题最多是这个选项不生效，不影响暴雪界面。
                local function RedirectSoundHook(originalPlay)
                    return function(sound, channel)
                        pcall(function()
                            if type(sound) ~= "number" and type(sound) ~= "string" then
                                return
                            end
                            if shouldRedirect(channel, sound) then
                                originalPlay(sound, "Master")
                            end
                        end)
                    end
                end
                hooksecurefunc("PlaySound", RedirectSoundHook(playS))
                if playSF then
                    hooksecurefunc("PlaySoundFile", RedirectSoundHook(playSF))
                end
            else
                if v then
                    if GetCVarBool("Sound_EnableSFX") then
                        U1Message(LOCALE_zhCN and "已关闭游戏音效，现在只会听到插件的声音" or "已關閉遊戲音效，現在只會聽到插件的聲音")
                    end
                    SetCVar("Sound_EnableSFX", "0")
                    SetCVar("Sound_EnableAmbience", "0")
                    Sound_GameSystem_RestartSoundSystem()
                end
            end
            CoreUIShowOrHide(U1_SOUND_REDIRECT, v)
        end
    },
    {
        var = "ahkeep",
        text = LOCALE_zhCN and "保持拍卖行等界面开启" or "保持拍賣行等界面開啟",
        tip = LOCALE_zhCN and "说明`打开交易技能等界面时保持拍卖行界面开启，适用于屏幕分辨率不高的玩家。如果遇到拍卖行无法打开的情况，请尝试关闭此选项。" or "說明`打開交易技能等界面時保持拍賣行界面開啟，適用於屏幕分辨率不高的玩家。如果遇到拍賣行無法打開的情況，請嘗試關閉此選項。",
        default = false,
        callback = function(cfg, v, loading)
            if loading and not v then return end
            local function handleFrame(frameName, v)
                local frame = _G[frameName]
                if not frame then return end
                if v then
                    frame:SetAttribute("UIPanelLayout-defined", false);
                    frame:SetAttribute("UIPanelLayout-area", false);
                    tinsertdata(UISpecialFrames, frameName)
                else
                    frame:SetAttribute("UIPanelLayout-defined", true);
                    frame:SetAttribute("UIPanelLayout-area", UIPanelWindows[frameName].area or "doublewide");
                    tremovedata(UISpecialFrames, frameName)
                end
                if not frame._hooked163 then
                    frame._hooked163 = true
                    hooksecurefunc(frame, "SetAttributeNoHandler", function(self, arg1, value)
                        if (arg1 == "UIPanelLayout-area" and value and U1GetCfgValueFast2(cfg)) then
                            self:SetAttribute(arg1, false);
                            self:SetAttribute("UIPanelLayout-defined", false);
                        end
                    end)
                end
            end
            CoreDependCall("Blizzard_AuctionHouseUI", function() handleFrame("AuctionHouseFrame", v) end)
            CoreDependCall("Blizzard_Soulbinds", function() handleFrame("SoulbindViewer", v) end)
        end,
    },
    {
        var = "fixhot",
        text = LOCALE_zhCN and "临时修复动作条热键乱码" or "臨時修復動作條熱鍵亂碼",
        tip = LOCALE_zhCN and "说明`暴雪给动作条热键设置的默认字体不支持中文，所以遇到'鼠标滚轮'之类的就会显示????，这个选项是用来临时修复的，如果自己修改了字体，请关闭。" or "说明`暴雪给动作条热键设置的默认字体不支持中文，所以遇到'鼠标滚轮'之类的就会显示????，这个选项是用来临时修复的，如果自己修改了字体，请关闭。",
        default = 1,
        callback = function(cfg, v, loading)
            U1NumberFontNormalSmallGray = U1NumberFontNormalSmallGray or WW:Font("U1NumberFontNormalSmallGray", ChatFontNormal, 12, .6, .6, .6, 1):SetFontFlags("OUTLINE"):un()
            if loading then
                CoreDependCall("ExtraActionBar", function()
                    hooksecurefunc("U1BAR_CreateBar", function(name)
                        local font, height, flags
                        if U1GetCfgValue(cfg._path) then
                            font, height, flags = U1NumberFontNormalSmallGray:GetFont()
                        else
                            font, height, flags = NumberFontNormalSmallGray:GetFont()
                        end
                        for i=1, 12 do _G[name.."AB"..i.."HotKey"]:SetFont(font, height, flags) end
                    end)
                end)
            end
            if loading and not v then return end

            local font, height, flags
            if v then
                font, height, flags = U1NumberFontNormalSmallGray:GetFont()
            else
                font, height, flags = NumberFontNormalSmallGray:GetFont()
            end
            for _, btn in next, ActionBarButtonEventsFrame.frames do
                if btn:GetName() then
                    local hotkey = _G[btn:GetName().."HotKey"]
                    if hotkey then
                        hotkey:SetSize(37, 10)
                        hotkey:SetFont(font, height, flags)
                    end
                end
            end
            for i=1, 10 do
                if _G["U1BAR"..i] then
                    for j =1, 12 do _G["U1BAR"..i.."AB"..j.."HotKey"]:SetFont(font, height, flags) end
                end
            end
        end,
    },
    {
        text = LOCALE_zhCN and "重置界面框体顺序" or "重置界面框體順序",
        confirm = LOCALE_zhCN and "此操作需要重载界面，您是否确定？" or "此操作需要重載界面，您是否確定？",
        tip = LOCALE_zhCN and "说明:暴雪目前的界面存在一个BUG，当打开过多界面时，框体层次顺序可能会出错，使得某些按钮被遮挡无法看到，或者无法点击。` `当出现类似问题的时候，尝试点击此按钮，会重置所有框体的层次并重载界面，问题一般就会修复。" or "说明:暴雪目前的界面存在一个BUG，当打开过多界面时，框体层次顺序可能会出错，使得某些按钮被遮挡无法看到，或者无法点击。` `当出现类似问题的时候，尝试点击此按钮，会重置所有框体的层次并重载界面，问题一般就会修复。",
        callback = function(cfg, v, loading)
            local f = EnumerateFrames()
            while f do
                if f:IsUserPlaced() then
                    f:SetFrameLevel(1)
                end
                f = EnumerateFrames(f)
            end
            ReloadUI()
        end
    },
    {
        text = L["小地图相关"], type = "text",
        {
            lower = true,
            text = L["收集全部小地图图标"],
            callback = function(cfg, v, loading)
                CoreCall("U1_MMBCollectAll");
                CoreCall("U1_MMBUpdateUI");
            end
        },
        {
            text = L["还原全部小地图图标"],
            callback = function(cfg, v, loading)
                CoreCall("U1_MMBRestoreAll");
                CoreCall("U1_MMBUpdateUI");
            end
        },
        {
            var = "coord",
            default = 1,
            text = LOCALE_zhCN and "显示坐标小窗" or "顯示坐標小窗",
            callback = function(cfg, v, loading) if not MinimapCoordsButton then return end if v then MinimapCoordsButton:Show() else MinimapCoordsButton:Hide() end end,
        },
        {
            var = "mmp_elite",
            default = nil,
            text = LOCALE_zhCN and "图标用精英边框" or "圖標用精英邊框",
            callback = function(cfg, v, loading)
                local function change(on)
                    if not (LibDBIcon10_U1MMB and LibDBIcon10_U1MMB.overlay) then return end
                    LibDBIcon10_U1MMB.overlay:SetTexture(on and "Interface\\AddOns\\!!!163UI!!!\\Textures\\UI2-minimap-btn" or 136430)
                end
                if loading and U1_CreateMinimapButton then
                    hooksecurefunc("U1_CreateMinimapButton", function() change(v) end)
                else
                    change(v)
                end
            end,
        },

    },
    {
        text = L["控制台设置"], type = "text",
        {
            var = "scale",
            text = LOCALE_zhCN and "缩放比例" or "縮放比例",
            default = 1,
            type = "spin",
            range = { 0.5, 1.5, 0.1 },
            callback = function(cfg, v, loading)
                UUI():SetScale(v)
            end,
        },
        {
            var = "alpha",
            text = LOCALE_zhCN and "透明度" or "透明度",
            default = 1,
            type = "spin",
            range = { 0.3, 1, 0.1 },
            callback = function(cfg, v, loading)
                UUI():SetAlpha(v)
            end,
        },
        {
            var = "english",
            text = L["显示插件英文名"],
            default = false,
            tip = L["说明`选中显示插件目录的名字，适合中高级用户快速选择所需插件。"],
            getvalue = function() return U1GetShowOrigin() end,
            callback = function(cfg, v, loading)
                U1SetShowOrigin(v);
                if not loading then
                    U1SortAddons();
                    UUI.Right.ADDON_SELECTED();
                end
            end,
        },
        {
            var = "sortmem",
            text = L["按插件所用内存排序"],
            default = false,
            tip = L["说明`选中则按插件(包括子模块)所占内存大小进行排序，否则按插件名称排序。"],
            getvalue = function() return not U1DB.sortByName end,
            callback = function(cfg, v, loading)
                U1DB.sortByName = not v;
                if not loading then
                    UpdateAddOnMemoryUsage();
                    U1SortAddons()
                end
            end,
        },
        {
            text = LOCALE_zhCN and "清理自动保存方案" or "清理自動保存方案",
            tip = LOCALE_zhCN and "说明`一些小号长久运行生成的方案比较占内存，一键清理" or "說明`一些小號長久運行生成的方案比較占內存，一鍵清理",
            confirm = LOCALE_zhCN and "即将清理方案管理里所有自动保存的方案，以及橙装闪换的数据，会自动重载，请确定" or "即將清理方案管理裏所有自動保存的方案，以及橙裝閃換的數據，會自動重載，請確定",
            callback = function(cfg, v, loading)
                U1DBG.profiles.auto = nil
                U1DB.LS = nil
                ReloadUI()
            end,
        },
        -- lnui: 全局通用配置(共享插件启停)开关 — per-character 开关
        {
            text = LOCALE_zhCN and "全局通用配置(共享插件启停)" or "全帳號通用配置(共用插件啟停)",
            type = "checkbox",
            tip = LOCALE_zhCN and "说明`开启后，本角色的插件启停状态会与'全局通用配置'方案同步。`|cffffd100注意：这是当前角色的开关，不是全账号开关——每个角色需要单独开启。|r`开启时会先备份当前角色的插件状态，关闭时会恢复到开启前的状态。`在方案管理里，'全局通用配置'排在第一位，是受保护的基线方案。" or "說明`開啟後，本角色的插件啟停狀態會與'全帳號通用配置'方案同步。`|cffffd100注意：這是當前角色的開關，不是全帳號開關——每個角色需要單獨開啟。|r`開啟時會先備份當前角色的插件狀態，關閉時會恢復到開啟前的狀態。`在方案管理裏，'全帳號通用配置'排在第一位，是受保護的基線方案。",
            getvalue = function() return U1DB and U1DB.shareAddonEnable and true or false end,
            callback = function(cfg, v, loading)
                if loading then return end
                if v then
                    U1DB.shareAddonEnable = true
                    if U1Profiles then
                        U1Profiles:BackupPreSharedAddons()
                        U1.sharedSyncReady = false
                        U1Profiles:ApplySharedToCurrent()
                        U1.sharedSyncReady = true
                    end
                    U1Message(LOCALE_zhCN and "[共享启停]已开启全局通用配置，当前角色已与共享配置同步。" or "[共用啟停]已開啟全帳號通用配置，當前角色已與共用配置同步。")
                else
                    StaticPopupDialogs["U1163_SHARE_DISABLE"] = {
                        text = LOCALE_zhCN and "关闭全局通用配置将恢复本角色开启前的插件状态，之后对共享配置的修改将不再影响本角色。确定关闭吗？" or "關閉全帳號通用配置將恢復本角色開啟前的插件狀態，之後對共用配置的修改將不再影響本角色。確定關閉嗎？",
                        button1 = YES,
                        button2 = NO,
                        OnAccept = function()
                            U1DB.shareAddonEnable = false
                            if U1Profiles then
                                U1Profiles:RestorePreSharedAddons()
                            end
                            U1Message(LOCALE_zhCN and "[共享启停]已关闭全局通用配置，本角色已恢复原始状态。" or "[共用啟停]已關閉全帳號通用配置，本角色已恢復原始狀態。")
                        end,
                        hideOnEscape = 1,
                        timeout = 0,
                        exclusive = 1,
                        whileDead = 1,
                    }
                    StaticPopup_Show("U1163_SHARE_DISABLE")
                end
            end,
        },
    },
});
