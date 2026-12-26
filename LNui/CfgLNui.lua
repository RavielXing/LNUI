U1PLUG = {}

local function load(cfg, v, loading, no_reload, plugin, text)
    plugin = plugin or cfg.var

    if v and U1PLUG[plugin] then
        U1PLUG[plugin]()
        U1PLUG[plugin] = nil

        if not loading then
            local message = (LOCALE_zhCN and "已启用小功能 - " or "已啓用小功能 - ") .. text
            U1Message(message, 0.2, 1.0, 0.2)
        end
    elseif not v and not no_reload then
        if not loading then
            U1Message(LOCALE_zhCN and "停用小功能可能需要重载界面。" or "停用小功能可能需要重載界面。", 1.0, 0.2, 0.2)
        end
    end
end

local skipTalkingHeadConfirm = LOCALE_zhCN and "启用后将自动关闭“双击空格关闭台词窗口”功能。\n是否继续?" or "啟用後將自動關閉「雙擊空格關閉臺詞窗口」功能。\n是否繼續?"

-- 台词窗口两个选项互相联动时，用它避免重复提示，lnui
local talkingHeadSyncing

-- 写存档 + 执行回调 + 同步勾选框状态，lnui
local function SaveTalkingHeadCfg(cfg, value, loading)
    if not cfg then return end

    U1SaveDBValue(cfg, value)
    U1CfgCallBack(cfg, value, loading)

    local ctl = cfg._ctl

    if ctl and ctl.CtlLoadValue then
        ctl:CtlLoadValue(value)
    end
end

U1_NEW_ICON = U1_NEW_ICON or '|TInterface\\OptionsFrame\\UI-OptionsFrame-NewFeatureIcon:0:0:0:-1|t'
U1RegisterAddon("LNui", {
    title = LOCALE_zhCN and "老农工具箱" or "老农工具箱",
    defaultEnable = 1,
    load = "NORMAL",
    protected = 1,  --无法被关闭
    tags = { TAG_MANAGEMENT },
    icon = [[Interface\AddOns\!!!163UI!!!\Textures\UI2-icon]],
    desc = LOCALE_zhCN and "各种贴心小功能" or "各种贴心小功能",
    nopic = 1,
	{
		type = "text",
        text = "|cffFF2D2D启用/关闭相关功能后，需【重载界面】|r",
	},
    {
        text = LOCALE_zhCN and "显示布局网格" or "显示布局网格",
        tip = LOCALE_zhCN and "说明`快捷命令/align 20 或 /wangge 30, 默认格子大小是30" or "说明`快捷命令/align 20 或 /wangge 30, 默认格子大小是30",
        callback = function(cfg, v, loading) SlashCmdList["EALIGN_UPDATED"]("") end,
    },
    {
        var = "elong",
        text = LOCALE_zhCN and U1_NEW_ICON.."嗜血技能语音" or U1_NEW_ICON.."嗜血技能語音",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`为嗜血与英勇等重要技能添加语音文件。" or "說明`為嗜血與英勇等重要技能添加語音文件。",
    },
    {
        var = "AutoHideLootHistory",
        text = LOCALE_zhCN and "自动关闭战利品投掷" or "自動關閉戰利品投擲",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`15秒后自动关闭战利品投掷窗口，若鼠标在窗口上暂停计时。" or "說明`15秒後自動關閉戰利品投擲窗口，若鼠標在窗口上暫停計時。",
    },
    {
        var = "ActionBar",
        text = LOCALE_zhCN and "隐藏动作条按钮名称" or "隱藏動作條按鈕名稱",
        default = false,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`隐藏暴雪动作条上的宏、装备方案等按钮的名称。" or "說明`隱藏暴雪動作條上的宏、裝備方案等按鈕的名稱。",
    },
    {
        var = "daojishi",
        text = LOCALE_zhCN and "显示随机框到期时间" or "顯示隨機到期時間",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`在随机或PVP排队界面显示到期时间。" or "說明`在隨機或PVP排隊界面顯示到期時間。",
    },
    {
        var = "ArcaneMage",
        text = LOCALE_zhCN and "奥术涌动倒数提醒" or "奧術涌動倒數提醒",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`奥术涌动剩余4秒提醒：准备奥术之魂321。" or "說明`奧術涌動 剩餘4秒 提醒：準備奧術之魂321。",
    },
    {
        var = "na",
        text = LOCALE_zhCN and "Buff栏显示N/A" or "Buff欄顯示N/A",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`BUFF和DEBUFF显示N/A功能。" or "說明`BUFF和DEBUFF顯示N/A功能。",
    },
    {
        var = "QuickAuctionBuyer",
        text = LOCALE_zhCN and "拍卖行购物助手" or "拍賣行購物助手",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`拍卖行界面右侧扩展快速搜索[消耗品][宝石][附魔]的工具。" or "說明`拍賣行界面右側擴展快速搜索[消耗品][寶石][附魔]的工具。",
    },
    {
        var = "VersionChecker",
        text = LOCALE_zhCN and "有新版整合包更新通报" or "有新版整合包更新通報",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`当老农整合包有新版更新时，在聊天框中提示。" or "說明`當老農整合包有新版更新時，在聊天框中提示。",
    },
    {
        var = "touxiang",
        text = LOCALE_zhCN and "原生头像增强" or "原生頭像增强",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`原生头像职业颜色、材质替换、万亿简写、点击交易、精英头像、隐藏元素等。`可设置3D头像显示。" or "說明`原生頭像職業顏色、材質替換、萬億簡寫、點擊交易、精英頭像、隱藏元素等。`可設置3D頭像顯示。",
        {
            var = "3dportrait",
            default = true,
            text = LOCALE_zhCN and "3D头像显示" or "3D頭像顯示",
            tip = LOCALE_zhCN and "说明`将玩家、目标、小队、宠物框架的2D平面头像替换为实时3D模型，单位不可见时自动回退2D头像。" or "說明`將玩家、目標、小隊、寵物框架的2D平面頭像替換為實時3D模型，單位不可見時自動回退2D頭像。",
        },
        {
            var = "hideAlternateManaText",
            default = true,
            text = LOCALE_zhCN and "隐藏萨满、小德、暗牧法力数值" or "隱藏薩滿、小德、暗牧法力數值",
            callback = function(cfg, v, loading)

                if not loading and LNui_RefreshAlternateManaText then
                    LNui_RefreshAlternateManaText()
                end
            end,

            tip = LOCALE_zhCN and "说明`玩家头像出现第三条替换能量条时（萨满、平衡德、暗牧），隐藏该法力条的百分比和数值；法师等只有血量和法力条的职业不受影响。" or "說明`玩家頭像出現第三條替換能量條時（薩滿、平衡德、暗牧），隱藏該法力條的百分比和數值；法師等只有血量和法力條的職業不受影響。",
        },
        {
            var = "hidePlayerHitNumber",
            default = true,
            text = LOCALE_zhCN and "隐藏玩家头像伤害治疗数字" or "隱藏玩家頭像傷害治療數字",
            tip = LOCALE_zhCN and "说明`隐藏玩家头像上受到的伤害/治疗数字（含宠物头像），默认开启。" or "說明`隱藏玩家頭像上受到的傷害/治療數字（含寵物頭像），默認開啟。",
        },
    },
    {
        var = "MythicScore", text = LOCALE_zhCN and "史诗钥石界面增强" or "史詩鑰石介面增強", default = true,
        {
            var = "MythicWeekPanel",
            default = true,
            text = LOCALE_zhCN and "本周大秘境面板显示" or "本周大秘境面板显示",
            tip = LOCALE_zhCN and "说明`在史诗钥石界面右侧显示本周大秘境完成记录面板。" or "說明`在史詩鑰石介面右側顯示本週大祕境完成記錄面板。",
        },
    },
    {
        var = "UnlimitedMapPinDistance", text = LOCALE_zhCN and "导航地图标记无限距离" or "导航地图标记无限距离", default = true, callback = load, tip = LOCALE_zhCN and "说明`9.0新增的游戏内导航，暴雪限制地图标记在1000码-100码之内才显示，可以取消这个限制" or "说明`9.0新增的游戏内导航，暴雪限制地图标记在1000码-100码之内才显示，可以取消这个限制"
    },
    {
        var = "AlwaysShowAltBarText", text = LOCALE_zhCN and "始终显示特殊能量条的文字" or "始终显示特殊能量条的文字", default = true,
        tip = LOCALE_zhCN and "说明`在大小幻象里，始终显示能量条上面的文字，便于查看。" or "说明`在大小幻象里，始终显示能量条上面的文字，便于查看。",
    },
    {
        var = "AddonProfilerToggle",
        text = LOCALE_zhCN and "关闭CPU性能分析" or "關閉CPU性能分析",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "关闭暴雪插件性能分析功能，恢复11.1消失的帧数。" or "關閉暴雪插件性能分析功能，恢復11.1消失的幀數。",
    },
    {
        var = "ItemUpgradeTooltip",
        text = LOCALE_zhCN and "装备升级装等范围" or "裝備升級裝等範圍",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "在装备界面显示装备升级装等范围。" or "在裝備界面顯示裝備升級裝等範圍。",
    },
    {
        var = "ExaltedPlus", text = LOCALE_zhCN and "声望增强" or "声望增强", default = true, callback = load,
        tip = LOCALE_zhCN and "说明`7.2版本新增功能`声望面板直接显示崇拜后的进度。`获得声望时会显示当前进度。`可以设置自动追踪刚获得的声望。" or "说明`7.2版本新增功能`声望面板直接显示崇拜后的进度。`获得声望时会显示当前进度。`可以设置自动追踪刚获得的声望。",
        {
            var = "autotrace",
            default = true,
            text = LOCALE_zhCN and "满级后自动追踪刚提升的声望" or "满级后自动追踪刚提升的声望"
        }
    },
    {
        var = "minimapdifficulty",
        text = LOCALE_zhCN and "小地图副本难度" or "小地圖副本難度",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`小地图显示副本难度。" or "说明`小地圖顯示副本難度。",
    },
    {
        var = "DamageValue",
        text = LOCALE_zhCN and "原生伤害统计增强" or "原生傷害統計增强",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`伤害统计显示万亿，支持拖动标题栏调整位置，并可通过右下角标志缩放。" or "说明`傷害統計顯示萬億，支持拖動標題欄調整位置，並可通過右下角標志縮放。",
    },
    {
        var = "skipTalkingHead",
        default = false,
        text = LOCALE_zhCN and "完全屏蔽剧情台词窗口" or "完全屏蔽剧情台词窗口",
        confirm = skipTalkingHeadConfirm,
        tip = LOCALE_zhCN and "说明`7.0新增的窗口，如果启用此选项，则完全屏蔽，毫无痕迹。`子选项为另一种处理方式：保留窗口，用双击空格键关闭。" or "说明`7.0新增的窗口，如果启用此选项，则完全屏蔽，毫无痕迹。`子选项為另一種處理方式：保留窗口，用雙擊空格鍵關閉。",
        callback = function(cfg, v, loading)
            cfg.confirm = v and nil or skipTalkingHeadConfirm
            U1Toggle_SkipTalkingHead(v, loading)
            local child = U1CfgFindChild(cfg, "shuangjikongge")

            if not child then return end

            if loading then
                -- 父选项关闭时框架不会加载子选项，这里手动补上，保证双击空格独立生效，lnui
                U1CfgCallBack(child, v and false or nil, true)

                return
            end

            SaveTalkingHeadCfg(child, not v, false)

            if not talkingHeadSyncing then
                if v then
                    U1Message(LOCALE_zhCN and "已同时关闭“双击空格关闭台词窗口”功能。" or "已同時關閉「雙擊空格關閉臺詞窗口」功能。", 0.2, 1.0, 0.2)
                else
                    U1Message(LOCALE_zhCN and "已同时开启“双击空格关闭台词窗口”功能。" or "已同時開啟「雙擊空格關閉臺詞窗口」功能。", 0.2, 1.0, 0.2)
                end
            end

            -- 点父项后框架会把子项置灰，子项要随时可点，这里放开，lnui
            if child._ctl then
                C_Timer.After(0, function() child._ctl:CtlEnable() end)
            end
        end,
        {
            var = "shuangjikongge",
            default = true,
            alwaysEnable = true,
            text = LOCALE_zhCN and "双击空格关闭台词窗口" or "雙擊空格關閉臺詞窗口",
            tip = LOCALE_zhCN and "说明`你可以通过双击空格键，来关闭剧情台词窗口。`默认开启；与上方完全屏蔽互斥：开启任一项会自动关闭另一项。" or "説明`你可以通過雙擊空格鍵，來關閉劇情臺詞窗口。`默認開啟；與上方完全屏蔽互斥：開啟任一項會自動關閉另一項。",
            callback = function(cfg, v, loading)
                local parentCfg = U1CfgFindChild("LNui", "skipTalkingHead")

                -- 开启双击空格，就自动关掉完全屏蔽，lnui
                if v and parentCfg and U1LoadDBValue(parentCfg) then
                    if loading then
                        v = false
                    else
                        talkingHeadSyncing = true
                        SaveTalkingHeadCfg(parentCfg, false, false)
                        talkingHeadSyncing = nil
                        U1Message(LOCALE_zhCN and "已同时关闭“完全屏蔽剧情台词窗口”功能。" or "已同時關閉「完全屏蔽劇情臺詞窗口」功能。", 0.2, 1.0, 0.2)
                    end
                end

                if U1Toggle_ShuangJiKongGe then U1Toggle_ShuangJiKongGe(v) end
                load(cfg, v, loading, true, nil, cfg.text)
            end,
        },
    },
    {
        var = "88Movie",
        text = LOCALE_zhCN and "隐藏游戏过场动画" or "隱藏遊戲過場動畫",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`自动跳过预渲染动画和游戏引擎过场，判定方式参考 DBM。`关闭总开关后不再拦截任何动画；下方子项可分别控制拦截范围。" or "說明`自動跳過預渲染動畫和遊戲引擎過場，判定方式參考 DBM。`關閉總開關後不再攔截任何動畫；下方子項可分別控制攔截範圍。",
        {
            var = "skipInFight",
            default = true,
            text = LOCALE_zhCN and "自动跳过Boss战斗时的过场动画" or "自動跳過Boss戰鬥時的過場動畫",
        },
        {
            var = "skipInInstance",
            default = true,
            text = LOCALE_zhCN and "自动跳过副本、地下城内非战斗时的过场动画" or "自動跳過副本、地下城內非戰鬥時的過場動畫",
        },
        {
            var = "onlyFirstTime",
            default = true,
            text = LOCALE_zhCN and "仅第一次播放（建议开启，防止剧情或者任务bug）" or "僅第一次播放（建議開啟，防止劇情或者任務bug）",
        },
    },
    {
        var = "HideQuickJoin",
        text = LOCALE_zhCN and "屏蔽快速加入提示" or "屏蔽快速加入提示",
        default = false,
        tip = LOCALE_zhCN and "说明`7.1新增的快速加入提示消息，贴心提供屏蔽功能。" or "说明`7.1新增的快速加入提示消息，贴心提供屏蔽功能。",
        callback = function(cfg, v, loading) U1Toggle_QuickJoinToasts(not v, loading) end,
    },
    {
        var = "replaceTalent",
        default = true,
        text = LOCALE_zhCN and "自动替换天赋技能" or "自动替换天赋技能",
        tip = LOCALE_zhCN and "说明`当同一层天赋是不能并存的主动技能时，更换天赋会用新技能替换动作条上的旧技能，而不是同时存在新旧两个技能" or "说明`当同一层天赋是不能并存的主动技能时，更换天赋会用新技能替换动作条上的旧技能，而不是同时存在新旧两个技能",
    },
    {
        var = "garrisonMMB",
        default = true,
        text = LOCALE_zhCN and "职业大厅小地图按钮" or "职业大厅小地图按钮",
        tip = LOCALE_zhCN and "说明`把职业大厅小地图按钮缩小为普通小地图按钮大小，并支持拖动。关闭此功能需要重载界面" or "说明`把职业大厅小地图按钮缩小为普通小地图按钮大小，并支持拖动。关闭此功能需要重载界面",
        callback = function(cfg, v, loading)
            if not loading and v then U1_ProcessGarrisonLandingPageMMB() end
            if not loading and not v then U1Message(LOCALE_zhCN and "停用小功能需要重载界面" or "停用小功能需要重载界面", 1.0, 0.2, 0.2) end
        end
    },
    {
        var = "QuestWatchSort", text = LOCALE_zhCN and "任务追踪按距离排序" or "任务追踪按距离排序", default = false, callback = load,
        tip = LOCALE_zhCN and "说明`按任务远近进行排序``暴雪的任务排序功能失效很久了,为您临时提供解决方案" or "说明`按任务远近进行排序``暴雪的任务排序功能失效很久了,为您临时提供解决方案",
    },
    {
        var = "DejaPRFader",
        text = LOCALE_zhCN and "隐藏团队管理边框" or "隱藏團隊管理邊框",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`隐藏团队管理左侧的边框。" or "説明`隱藏團隊管理左側的邊框。",
    },
    {
        var = "Focuser",
        text = LOCALE_zhCN and "shift焦点目标" or "shift焦點目標",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`shift + 目标，可以快速设置焦点目标。" or "说明`shift + 目標，可以快速設置焦點目標。",
    },
    {
        var = "LFGInviteAnnouncer",
        text = LOCALE_zhCN and "提示加入什么副本" or "提示加入什麽副本",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`集合石进组后提示你加入的是什么副本&活动，输入 /lfgia move，拖动你想要的位置。" or "说明`集合石進組後提示妳加入的是什麽副本&活動，輸入 /lfgia move，拖動你想要的位置。",
    },
    {
        var = "AutoLootPlus",
        text = LOCALE_zhCN and "超快自动拾取" or "超快自動拾取",
        default = false,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`打开拾取界面的瞬间捡起里面所有东西(只在开启自动拾取时有效)。" or "说明`打開拾取界面的瞬間撿起裏面所有東西(只在開啟自動拾取時有效)。",
    },
    {
        var = "CastBar",
        text = LOCALE_zhCN and "原生施法条增强" or "原生施法條增強",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`在原生施法条上增加图标和倒计时。" or "说明`在原生施法條上增加圖標和倒計時。",
    },
    {
        var = "CopyFriendList",
        text = LOCALE_zhCN and "好友复制功能" or "好友复制功能",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`点击好友列表（O键面板）左上角可以弹出好友复制功能菜单，可以复制同账号下其他角色的游戏内好友列表。" or "说明`点击好友列表（O键面板）左上角可以弹出好友复制功能菜单，可以复制同账号下其他角色的游戏内好友列表。",
    },
    {
        var = "FriendsGuildTab",
        text = LOCALE_zhCN and "好友面板公会切换按钮" or "好友面板公会切换按钮",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`在好友面板右下角添加切换到公会面板的按钮" or "说明`在好友面板右下角添加切换到公会面板的按钮",
    },
    {
        var = "GuildRosterButtons",
        text = LOCALE_zhCN and "公会名单切换按钮" or "公会名单切换按钮",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`在公会名单面板上显示一组按钮，用来切换'玩家状态','专业'等，比默认的下拉菜单方式要方便一些。" or "说明`在公会名单面板上显示一组按钮，用来切换'玩家状态','专业'等，比默认的下拉菜单方式要方便一些。",
    },
    {
        var = "FixBlizGuild",
        text = LOCALE_zhCN and "延迟加载公会新闻" or "延迟加载公会新闻",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`打开公会面板时不加载公会新闻，可能会减少初次打开公会卡死的问题。" or "说明`打开公会面板时不加载公会新闻，可能会减少初次打开公会卡死的问题。",
    },
    {
        var = "OpenBags",
        text = LOCALE_zhCN and "开启银行/邮箱时打开全部背包" or "開啟銀行/郵箱時打開全部背包",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`开启后，打开银行或邮箱时自动展开全部背包。" or "說明`開啟後，打開銀行或郵箱時自動展開全部背包。",
    },
    {
        var = "bfautorelease",
        default = false,
        text = LOCALE_zhCN and "战场中自动释放灵魂" or "战场中自动释放灵魂",
    },
    {
        var = "SlashCommands",
        text = LOCALE_zhCN and "快捷命令" or "快捷命令",
        default = true,
        callback = function(cfg, v, loading)
            load(cfg, v, loading, nil, nil, cfg.text)
        end,

        tip = LOCALE_zhCN and "说明`增加若干命令行指令`● /tele 传入传出随机副本`● /in 秒数 其他命令`　　延迟N秒后执行其他命令`　　例如/in 1 /yell 开怪啦" or "说明`增加若干命令行指令`● /tele 传入传出随机副本`● /in 秒数 其他命令`　　延迟N秒后执行其他命令`　　例如/in 1 /yell 开怪啦",
    },
})
