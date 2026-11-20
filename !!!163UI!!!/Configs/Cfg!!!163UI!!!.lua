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

-- lnui: 额外设置(163UI_MoreOptions)并入老农设置,旧存档路径(163ui_moreoptions/)下的值在首次加载时迁移到新路径
local MORE_OPTIONS_OLD_PATH_PREFIX = "163ui_moreoptions/"
local function U1MigrateMoreOptionsValue(cfg, value)
    if not cfg or not cfg.var or not cfg._path then return value end
    if not U1DB or not U1DB.configs then return value end
    local oldPath = MORE_OPTIONS_OLD_PATH_PREFIX..cfg.var
    local oldValue = U1DB.configs[oldPath]
    if oldValue == nil then return value end
    if U1DB.configs[cfg._path] == nil then
        local decoded = U1DecodeNIL(oldValue)
        if decoded ~= nil then
            value = decoded
            U1SaveDBValue(cfg, decoded)
        end
    end
    U1DB.configs[oldPath] = nil
    return value
end

-- lnui: 163UI_MoreOptions 目录已移除,清理它残留的选中状态与启停记录,避免打开一个空面板
CoreOnEvent("VARIABLES_LOADED", function()
    if U1DB then
        if U1DB.selectedAddon == "163ui_moreoptions" then
            U1DB.selectedAddon = string.lower("!!!163UI!!!")
        end
        if U1DB.addons then U1DB.addons["163ui_moreoptions"] = nil end
    end
    return true
end)

StaticPopupDialogs["U1_COPY_SHARED_CONFIRM"] = {
    preferredIndex = 3,
    text = LOCALE_zhCN
        and "确定要把[|cff00ff00全局通用配置|r]单次复制到当前角色吗?\n\n"
            .. "说明: 单次复制,本角色|cffff8800不会|r加入共享。复制后本角色独立修改不关联。`\n"
            .. "|cffff8800警告: 这会覆盖当前角色当前的插件启停配置!|r"
        or  "確定要把[|cff00ff00全帳號通用配置|r]單次複製到當前角色嗎?\n\n"
            .. "說明: 單次複製,本角色|cffff8800不會|r加入共用。複製後本角色獨立修改不關聯。`\n"
            .. "|cffff8800警告: 這會覆蓋當前角色當前的插件啟停配置!|r",
    button1 = YES,
    button2 = CANCEL,
    OnAccept = function(self)
        if not U1Profiles or not U1DB or not U1DB.addons then return end
        local prof = U1Profiles:EnsureSharedProfile()
        if not prof or not prof.u1dbaddons or next(prof.u1dbaddons) == nil then return end

        local applied = 0
        for k, v in pairs(prof.u1dbaddons) do
            if type(k) == "string" and (v == 0 or v == 1) then
                if U1KeepProtectedEnabled(k) then
                    -- lnui: 受保护插件不允许被关闭
                else
                    U1DB.addons[k] = v
                    local curEnabled = C_AddOns.GetAddOnEnableState(k, U1PlayerGuid) >= 2
                    local wantEnabled = v == 1
                    if curEnabled ~= wantEnabled then
                        if wantEnabled then
                            U1EnableAddOn(k)
                        else
                            U1DisableAddOn(k)
                        end
                        applied = applied + 1
                    end
                end
            end
        end

        U1Message(format(LOCALE_zhCN and "[单次复制]已把[全局通用配置]复制到当前角色(%d 个插件)。本角色未加入共享,后续修改不关联。" or "[單次複製]已把[全帳號通用配置]複製到當前角色(%d 個插件)。本角色未加入共用,後續修改不關聯。", applied))
    end,
    hideOnEscape = 1,
    timeout = 0,
    exclusive = 1,
    whileDead = 1,
}

U1RegisterAddon("!!!163UI!!!", {
    title = L["爱不易"],
    tags = {TAG_MANAGEMENT},
    desc = L["爱不易是新一代整合插件。其设计理念是兼顾整合插件的易用性和单体插件的灵活性，同时适合普通和高级用户群体。|n|n    功能上，爱不易实现了任意插件的随需加载，并可先进入游戏再逐一加载插件，此为全球首创。此外还有标签分类、拼音检索、界面缩排等特色功能。"],
    protected = 1,
    icon = "Interface\\AddOns\\!!!163UI!!!\\Textures\\UI2-logo",
    nopic = 1,
    author = L["爱不易"],

    -- lnui: 以下选项原属"额外设置"(163UI_MoreOptions),已并入老农设置,排列顺序与原面板保持一致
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
    {
        text = LOCALE_zhCN and "单次复制共享配置到当前角色" or "單次複製共用配置到當前角色",
        tip = LOCALE_zhCN
            and "说明`把[全局通用配置]单次复制到当前角色(会弹框确认)。`\n"
                .. "本角色|cffff8800不会|r因此加入共享,后续独立修改不关联。`\n"
                .. "适用场景: 想用一次共享配置但又不想开启共享开关时使用。`\n"
                .. "前提: 必须有其他角色开启过共享并生成了[全局通用配置]基线。`\n"
                .. "|cffff8800本按钮是给未开启共享配置开关的角色使用的。|r"
            or  "說明`把[全帳號通用配置]單次複製到當前角色(會彈框確認)。`\n"
                .. "本角色|cffff8800不會|r因此加入共用,後續獨立修改不關聯。`\n"
                .. "適用場景: 想用一次共用配置但又不想開啟共用開關時使用。`\n"
                .. "前提: 必須有其他角色開啟過共用並生成了[全帳號通用配置]基線。`\n"
                .. "|cffff8800本按鈕是給未開啟共用配置開關的角色使用的。|r",
        callback = function(cfg, v, loading)
            if loading then return end
            if not U1Profiles then return end
            if U1DB and U1DB.shareAddonEnable then
                U1Message(LOCALE_zhCN and "[单次复制]本角色已开启共享,请直接使用共享配置(无需单次复制)。" or "[單次複製]本角色已開啟共用,請直接使用共用配置(無需單次複製)。")
                return
            end
            local prof = U1Profiles:GetSharedProfile()
            if not prof or not prof.u1dbaddons or next(prof.u1dbaddons) == nil then
                U1Message(LOCALE_zhCN and "[单次复制]共享配置不存在,请先在某个角色开启共享以生成基线。" or "[單次複製]共用配置不存在,請先在某個角色開啟共用以生成基線。")
                return
            end
            StaticPopup_Show("U1_COPY_SHARED_CONFIRM")
        end,
    },

    U1CfgMakeCVarOption(LOCALE_zhCN and U1_NEW_ICON.."简易原汁原味" or U1_NEW_ICON.."簡易原汁原味", "overrideArchive", 1, {
        tip = LOCALE_zhCN and "说明`通过设置变量达到简易反和谐的目的，没有任何风险。可以和谐大部分模型，比如坟包会替换成白骨，技能图标似乎不会变化。``\n如果开启后卡蓝条或无法进入游戏，请删除WTF\\Config.wtf``|cffff0000设置后必须重启游戏才能生效。|r" or "說明`通過設置變量達到簡易反和諧的目的，沒有任何風險。可以和諧大部分模型，比如墳包會替換成白骨，技能圖標似乎不會變化。``\n如果開啟後卡藍條或無法進入遊戲，請刪除WTF\\Config.wtf``|cffff0000設置後必須重啟遊戲才能生效。|r",
        confirm = LOCALE_zhCN and "注意：如果开启后|cffff7777无法进入游戏|r，请删除WTF\\Config.wtf文件即可恢复（或只移除其中的overrideArchive条目）\n\n请确认，然后关闭游戏重新进入。" or "註意：如果開啟後|cffff7777無法進入遊戲|r，請刪除WTF\\Config.wtf文件即可恢復（或只移除其中的overrideArchive條目）\n\n請確認，然後關閉遊戲重新進入。",
        getvalue = function() return not GetCVarBool("overrideArchive") end,
        callback = function(cfg, v, loading) SetCVar("overrideArchive", v and "0" or "1") end,
    }),

    { text = LOCALE_zhCN and "伤害数字大小" or "傷害數字大小", tip = LOCALE_zhCN and "说明`数字越大，字体越大" or "說明`數字越大，字體越大",  var = "WorldTextScale_v2", type = "spin", range = {1, 4, 0.5}, default = 1, callback = function(cfg, v, loading) if loading then v = U1MigrateMoreOptionsValue(cfg, v) end SetCVar("WorldTextScale_v2", v or 1.0) end, },

    { text = LOCALE_zhCN and "伤害数字跳跃范围" or "傷害數字跳躍範圍", tip = LOCALE_zhCN and "说明`数字越大，跳跃越快、范围越大" or "說明`數字越大，跳躍越快、範圍越大", var = "floatingCombatTextCombatDamage_v2DirectionalScale", type = "spin", range = {0, 5}, default = 1, callback = function(cfg, v, loading) if loading then v = U1MigrateMoreOptionsValue(cfg, v) end SetCVar("floatingCombatTextCombatDamage_v2DirectionalScale", v or 1.0) end, },

    U1CfgMakeCVarOption(LOCALE_zhCN and "伤害数字千分符" or "傷害數字千分符", "breakUpLargeNumbers_v2", 1, {
        tip = LOCALE_zhCN and "说明`是否伤害数字显示千分符" or "說明`是否傷害數字顯示千分符",
        reload = 1,
    }),

    U1CfgMakeCVarOption(LOCALE_zhCN and "鼠标观察速度" or "鼠標觀察速度", "rawMouseEnable", 1, {
        tip = LOCALE_zhCN and "说明`鼠标自动帮你重置到屏幕中心" or "說明`鼠標自動幫你重置到屏幕中心",
        reload = 1,
    }),

    U1CfgMakeCVarOption(LOCALE_zhCN and "是否全屏幕泛光" or "是否全屏幕泛光", "ffxGlow", 1, {
        tip = LOCALE_zhCN and "说明`打钩为开启全屏泛光，不打钩为关闭" or "說明`打鉤為開啟全屏泛光，不打鉤為關閉",
        reload = 1,
    }),

    U1CfgMakeCVarOption(LOCALE_zhCN and "24小时制" or "24小時制", "timeMgrUseMilitaryTime", 1, {
        tip = LOCALE_zhCN and "说明`24小时时间制" or "說明`24小時時間制",
        reload = 1,
    }),

    U1CfgMakeCVarOption(LOCALE_zhCN and "按下按键时施法" or "按下按鍵時施法", "ActionButtonUseKeyDown", nil, {
        tip = LOCALE_zhCN and "说明`按下按键时，就施放技能;反之，就是在松开按键后施放" or "说明`按下按键时，就施放技能;反之，就是在松开按键后施放",
        reload = 1,
    }),

    U1CfgMakeCVarOption(LOCALE_zhCN and "移动时大地图透明" or "移動時大地圖透明", "mapFade", 0, {
        tip = LOCALE_zhCN and "说明`移动时大地图透明" or "說明`移動時大地圖透明",
        reload = 1,
    }),

    U1CfgMakeCVarOption(LOCALE_zhCN and "自动显示装备对比" or "自動顯示裝備對比", "alwaysCompareItems", 1, {
        tip = LOCALE_zhCN and "说明`自动显示装备对比" or "說明`自動顯示裝備對比",
        reload = 1,
    }),

    U1CfgMakeCVarOption(LOCALE_zhCN and "鼠标位置打开拾取框" or "鼠標位置打開拾取框", "lootUnderMouse", 1, {
        tip = LOCALE_zhCN and "说明`鼠标位置打开拾取框" or "說明`鼠標位置打開拾取框",
        reload = 1,
    }),

    U1CfgMakeCVarOption(LOCALE_zhCN and "自动取消飞行" or "自動取消飛行", "autoDismountFlying", 1, {
        tip = LOCALE_zhCN and "说明`自动取消飞行" or "說明`自動取消飛行",
        reload = 1,
    }),

    U1CfgMakeCVarOption(LOCALE_zhCN and "姓名板的最大显示距离" or "姓名板的最大顯示距離", "nameplateMaxDistance", 60, {
        tip = LOCALE_zhCN and "说明`8.2后已被固定为60码，无法修改" or "說明`8.2後已被固定為60碼，無法修改",
        disableOnLoad = true,
        type = "spin",
        range = {59, 60, 5},
    }),

    U1CfgMakeCVarOption(LOCALE_zhCN and "显示目标所有DEBUFF" or "顯示目標所有DEBUFF", "noBuffDebuffFilterOnTarget", 0, {
        tip = LOCALE_zhCN and "说明`在目标头像上是否显示所有DEBUFF" or "說明`在目標頭像上是否顯示所有DEBUFF",
    }),

    U1CfgMakeCVarOption(LOCALE_zhCN and "显示目标施法条" or "顯示目標施法條", "showTargetCastbar", 1, {
        tip = LOCALE_zhCN and "说明`是否在目标头像下方显示施法条`7.0以后暴雪将此选项精简掉了" or "說明`是否在目標頭像下方顯示施法條`7.0以後暴雪將此選項精簡掉了",
        reload = 1,
    }),

    U1CfgMakeCVarOption(LOCALE_zhCN and "显示目标仇恨值" or "顯示目標仇恨值", "threatShowNumeric", 1, {
        tip = LOCALE_zhCN and "说明`在目标头像上方显示当前仇恨百分比" or "說明`在目標頭像上方顯示當前仇恨百分比",
    }),

    U1CfgMakeCVarOption(LOCALE_zhCN and "自动追踪任务" or "自動追蹤任務", "autoQuestWatch", 1, {
        tip = LOCALE_zhCN and "说明`接受任务后自动添加到追踪列表里`7.0以后暴雪将此选项精简掉了" or "說明`接受任務後自動添加到追蹤列表裏`7.0以後暴雪將此選項精簡掉了",
        reload = 1,
    }),

    U1CfgMakeCVarOption(LOCALE_zhCN and "连击点界面位置" or "連擊點界面位置", "comboPointLocation", nil, {
        type = "radio",
        options = { LOCALE_zhCN and "玩家头像下" or "玩家頭像下", "2", LOCALE_zhCN and "经典:目标头像" or "經典:目標頭像", "1", },
        reload = 1,
    }),

    {
        var = "checkAddonVersion",
        text = L["允许加载过期插件"],
        tip = L["说明`和人物选择功能插件界面上的选项一致"],
        default = "1",
        getvalue = function() return GetCVar("checkAddonVersion")=="0" end,
        callback = function(cfg, v, loading)
            SetCVar("checkAddonVersion", v and "0" or "1")
        end,
    },

    {
        var = "cameraDistanceMaxZoomFactor",
        text = L["设置最远镜头距离"],
        tip = L["说明`这个值是修改\"界面-镜头-最大镜头距离\"绝对值, 比如, 系统默认为15, 界面设置里调到最大是15，调到中间是7.5。当设置此选项为25时，调到最大是25，调到中间是12.5"],
        type = "spin",
        range = {1, 2.6, 0.1},
        cols = 3,
        default = "2.6",
        getvalue = function() return ceil(GetCVar("cameraDistanceMaxZoomFactor")*10)/10 end,
        callback = function(cfg, v, loading) SetCVar("cameraDistanceMaxZoomFactor", v) end,
    },

    {
        text = LOCALE_zhCN and "姓名板设置" or "姓名板設置", type = "text",
        U1CfgMakeCVarOption(LOCALE_zhCN and U1_NEW_ICON.."友方玩家姓名板职业颜色" or U1_NEW_ICON.."友方玩家姓名板職業顏色", "ShowClassColorInFriendlyNameplate", nil, {
            reload = 1,
            tip = LOCALE_zhCN and "说明`7.2.5新增变量，无法通过界面设置" or "說明`7.2.5新增變量，無法通過界面設置",
        }),
        U1CfgMakeCVarOption(LOCALE_zhCN and "敌方玩家职业颜色" or "敵方玩家職業顏色", "ShowClassColorInNameplate", nil, { reload = 1 }),

        U1CfgMakeCVarOption(LOCALE_zhCN and "显示友方NPC的姓名板" or "顯示友方NPC的姓名板", "nameplateShowFriendlyNPCs", nil, {
            tip = LOCALE_zhCN and "说明`7.1之后，友方NPC的姓名板无法通过界面设置" or "說明`7.1之後，友方NPC的姓名板無法通過界面設置",
        }),

        U1CfgMakeCVarOption(LOCALE_zhCN and "姓名板分散不重叠" or "姓名板分散不重疊", "nameplateMotion", 1, { tip = UNIT_NAMEPLATES_TYPE_TOOLTIP_2, callback = function(cfg, v, loading)
            if not loading then
                local function f()
                    SetCVar(cfg.var:gsub("^cvar_", ""), v)
                    local d = InterfaceOptionsNamesPanelUnitNameplatesMotionDropDown
                    if d then
                        local v
                        d.value = v
                        d.selectedValue = v
                    end
                end
                CoreLeaveCombatCall("nameplateMotion", LOCALE_zhCN and "脱战后会自动更新设置" or "脫戰後會自動更新設置", f)
            end
        end}),

        U1CfgMakeCVarOption(LOCALE_zhCN and "允许姓名板移到屏幕之外" or "允許姓名板移到屏幕之外", "nameplateOtherTopInset", nil, {
            tip = LOCALE_zhCN and "说明`7.0之后，姓名板默认会收缩到屏幕之内挤在一起``此选项可以恢复到7.0之前的方式" or "說明`7.0之後，姓名板默認會收縮到屏幕之內擠在一起``此選項可以恢復到7.0之前的方式",
            secure = 1,
            getvalue = function() if GetCVar("nameplateOtherTopInset") == "-1" then return true else return false end end,
            callback = function(cfg, v, loading)
                if v then
                    SetCVar("nameplateTargetRadialPosition", 2)
                    SetCVar("nameplateOtherTopInset", 0.08)
                    SetCVar("nameplateOtherBottomInset", 0.1)
                else
                    SetCVar("nameplateTargetRadialPosition", GetCVarDefault("nameplateTargetRadialPosition"))
                    SetCVar("nameplateOtherTopInset", GetCVarDefault("nameplateOtherTopInset"))
                    SetCVar("nameplateOtherBottomInset", GetCVarDefault("nameplateOtherBottomInset"))
                end
            end
        }),

        U1CfgMakeCVarOption(LOCALE_zhCN and "切换友方姓名板显示" or "切換友方姓名板顯示", "nameplateShowFriends", nil, { secure = 1, callback = function(cfg, v, loading)
            if not loading then SetCVar(cfg.var:gsub("^cvar_", ""), v) end
        end}),
    },

    {
        text = LOCALE_zhCN and "暴雪伤害数字设置" or "暴雪傷害數字設置", type = "text",
        U1CfgMakeCVarOption(LOCALE_zhCN and "人物伤害" or "人物傷害", "floatingCombatTextCombatDamage_v2", 1),
        U1CfgMakeCVarOption(LOCALE_zhCN and "人物治疗" or "人物治療", "floatingCombatTextCombatHealing_v2", 1),
        U1CfgMakeCVarOption(LOCALE_zhCN and "人物持续伤害" or "人物持續傷害", "floatingCombatTextCombatLogPeriodicSpells_v2", 1),
        U1CfgMakeCVarOption(LOCALE_zhCN and "宠物普攻" or "寵物普攻", "floatingCombatTextPetMeleeDamage_v2", 0),
        U1CfgMakeCVarOption(LOCALE_zhCN and "宠物技能" or "寵物技能", "floatingCombatTextPetSpellDamage_v2", 0),
    },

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
    },
});
