U1_CHAT_WORLD_CHANNEL = LOCALE_zhCN and "大脚世界频道" or "大腳世界頻道";

U1RegisterAddon("163UI_Chat", {
    title = LOCALE_zhCN and "聊天增强" or "聊天增強",
    defaultEnable = 1,
    load = "LOGIN",
    desc = LOCALE_zhCN and "和聊天框相关的小插件，提供聊天框缩放、鼠标滚轮增强、TAB切换频道、点击时间标记复制文本等功能，详情参见设置页面。` `此外还整合了'自动查询密语详情'及'智能切换声望条'的功能。" or "和聊天框相關的小插件，提供聊天框縮放、鼠標滾輪增強、TAB切換頻道、點擊時間標記復製文本等功能，詳情參見設置頁面。` `此外還整合了'自動查詢密語詳情'及'智能切換聲望條'的功能。",

    tags = { TAG_CHAT },

    --icon = [[Interface\Icons\Achievement_WorldEvent_ChildrensWeek]],
    author = "warbaby(爱不易)",
    icon = [[Interface\Icons\Spell_Holy_HolyGuidance]],
    ------- Options --------
    {
        var = "worldchannel",
        default = true,  --lnui，默认开启世界频道
        text = LOCALE_zhCN and "加入世界频道" or "加入世界頻道",
        callback = function(cfg, v, loading)
            if v then
                local id, name = JoinChannelByName(U1_CHAT_WORLD_CHANNEL)
                if not id then
                    CoreOnEvent("INITIAL_CLUBS_LOADED", function()
                        JoinChannelByName(U1_CHAT_WORLD_CHANNEL)
                        return true
                    end)
                end
            else
                LeaveChannelByName(U1_CHAT_WORLD_CHANNEL)
            end
            if DuowanChat and DuowanChat.SetBFChannelMuted and dwChannel_RefreshMuteButton then
                DuowanChat:SetBFChannelMuted(not v)
                dwChannel_RefreshMuteButton()
            end
        end,
    },

    {
        var = "whispersticky",
        default = false,
        type = "checkbox",
        text = LOCALE_zhCN and "保持上次密语对象" or "保持上次密語對象",
        tip = LOCALE_zhCN and "说明`按回车时显示的是最近一次密语的人，容易密错人，请注意哦。" or "說明`按回車時顯示的是最近一次密語的人，容易密錯人，請註意哦。",
        callback = function(cfg, v, loading)
            ChatTypeInfo["WHISPER"].sticky = v and 1 or 0;
            ChatTypeInfo["BN_WHISPER"].sticky = v and 1 or 0;
            if not v then
                WithAllChatFrameOnce(function(cf)
                    local ctype = cf.editBox:GetAttribute("chatType")
                    if ctype=="WHISPER" or ctype=="BN_WHISPER" then
                        cf.editBox:SetAttribute("chatType", "SAY")
                    end
                    local stype = cf.editBox:GetAttribute("stickyType")
                    if stype=="WHISPER" or stype=="BN_WHISPER" then
                        cf.editBox:SetAttribute("stickyType", "SAY")
                    end
                end)
            end
        end,
    },

    {
        var = "editontop",
        default = false,
        type = "checkbox",
        text = LOCALE_zhCN and "输入框位于窗口顶部" or "輸入框位於窗口頂部",
        callback = function(cfg, v, loading)
            if loading and not v then return end
            --WithAllAndFutureChatFrames在代码里直接运行了
            U1_Chat_UpdateAllEditBoxPosition()
        end,
        {
            var = "offset",
            default = 0,
            type= "spin",
            range = {-100, 100, 10},
            text = LOCALE_zhCN and "位置偏移量" or "位置偏移量",
            tip = LOCALE_zhCN and "说明`向上为正，向下为负数，默认0是在聊天标签上沿。" or "說明`向上為正，向下為負數，默認0是在聊天標簽上沿。",
            callback = function(cfg, v, loading)
                if not loading then U1CfgCallBack(cfg._parent, nil, loading); end
            end,
        }
    },
    {
        var = "betterts",
        default = true,
        text = LOCALE_zhCN and "聊天时间戳点击复制" or "聊天時間戳點擊復製",
        tip = LOCALE_zhCN and "说明`修改系统设置，美化颜色，并且可以点击时间戳复制这一行聊天文本。` `设置后时间戳会显示为浅蓝色，且对非聊天记录也能有效，时间戳格式需要在暴雪界面的社交-聊天时间戳里设置。" or "說明`修改系統設置，美化顏色，並且可以點擊時間戳復製這一行聊天文本。` `設置後時間戳會顯示為淺藍色，且對非聊天記錄也能有效，時間戳格式需要在暴雪界面的社交-聊天時間戳裏設置。",
        callback = function(cfg, v, loading)
            local cvalue = GetCVar("showTimestamps")
            if loading then
                U1DB.configs["163ui_chat/format"] = nil
                U1DB.configs["163ui_chat/format2"] = nil
                U1DB.configs["163ui_chat/format3"] = nil
                local options = {
                    ["none"] = true,
                    [TIMESTAMP_FORMAT_HHMM] = true,
                    [TIMESTAMP_FORMAT_HHMMSS] = true,
                    [TIMESTAMP_FORMAT_HHMM_AMPM] = true,
                    [TIMESTAMP_FORMAT_HHMMSS_AMPM] = true,
                    [TIMESTAMP_FORMAT_HHMM_24HR] = true,
                    [TIMESTAMP_FORMAT_HHMMSS_24HR] = true,
                }
                if not options[cvalue] then
                    SetCVar("showTimestamps", TIMESTAMP_FORMAT_HHMM_24HR)
                    CHAT_TIMESTAMP_FORMAT = nil --初次修正强制为nil,10没有这个变量也无所谓了
                    U1Message(LOCALE_zhCN and "重置了聊天时间戳格式，请在选项-游戏功能-社交里修改" or "重置了聊天時間戳格式，請在選項-遊戲功能-社交裏修改")
                end
                if v and not U1DBG.first_run_betterts and GetCVar("showTimestamps") == "none" then
                    SetCVar("showTimestamps", TIMESTAMP_FORMAT_HHMM_24HR)
                    U1Message(LOCALE_zhCN and "自动设置聊天时间戳格式为" .. TIMESTAMP_FORMAT_HHMM_24HR or "自動設置聊天時間戳格式為" .. TIMESTAMP_FORMAT_HHMM_24HR)
                end
                U1DBG.first_run_betterts = true

            elseif v then
                if GetCVar("showTimestamps") == "none" then
                    SetCVar("showTimestamps", TIMESTAMP_FORMAT_HHMM_24HR)
                    U1Message(LOCALE_zhCN and "自动设置聊天时间戳格式为" .. TIMESTAMP_FORMAT_HHMM_24HR or "自動設置聊天時間戳格式為" .. TIMESTAMP_FORMAT_HHMM_24HR)
                end
            end
        end,

        {
            text = LOCALE_zhCN and "设置聊天时间戳格式" or "設置聊天時間戳格式",
            callback = function()
                if not SettingsPanel then return end
                for _, cat in ipairs(SettingsPanel:GetAllCategories()) do
                    if cat:GetName() == SOCIAL_LABEL then
                        Settings.OpenToCategory(cat:GetID(), TIMESTAMPS_LABEL)
                        break
                    end
                end
            end
        }
    },
    {
        var = "maxLines",
        default = nil,
        type = "spin",
        range = {0, 5000, 500,},
        text = LOCALE_zhCN and "设置聊天框的记录行数" or "設置聊天框的記錄行數",
        cols = 4,
        callback = function(cfg, v, loading)
            local path = cfg._path
            WithAllChatFrameCheckLoading(loading, function(frame)
                local lines = U1GetCfgValue(path)
                if lines and lines ~= 0 then
                    frame:SetMaxLines(lines)
                end
            end)
            if not loading and v and v ~= 0 then
                U1Message(LOCALE_zhCN and "聊天框记录行数设置为|cffffd100"..v.."|r" or "聊天框記錄行數設置為|cffffd100"..v.."|r");
            end
        end,
    },
    {
        var = "customtab",
        default = 1,
        text = LOCALE_zhCN and "启用TAB智能切换对话模式" or "啟用TAB智能切換對話模式",
        tip = LOCALE_zhCN and "说明`按TAB键可以在说/公会/小队/团队/战场等对话模式下切换，小提示：按住SHIFT再按TAB可以向前翻。" or "說明`按TAB鍵可以在說/公會/小隊/團隊/戰場等對話模式下切換，小提示：按住SHIFT再按TAB可以向前翻。",
        callback = function(cfg, v, loading)
            togglehook(nil, "ChatEdit_CustomTabPressed_Inner", noop, not v);
        end,
        {
            var="tabchannel",
            text=LOCALE_zhCN and "是否在通用频道之间切换" or "是否在通用頻道之間切換",
            tip=LOCALE_zhCN and "说明`循环时包含'综合','交易'等通用频道。" or "說明`循環時包含'綜合','交易'等通用頻道。",
        },
    },
    {
        var = 'chatColorNamesByClass',
        default = false,
        text = LOCALE_zhCN and "聊天框名字使用职业颜色" or "聊天框名字使用職業顏色",
        tip = LOCALE_zhCN and '说明`选中后将自动启用所有频道和玩家信息的[使用职业颜色]选项, 关闭时不会自动禁用这些选项' or '說明`選中後將自動啟用所有頻道和玩家信息的[使用職業顏色]選項, 關閉時不會自動禁用這些選項',
        callback = function(cfg, v, loading)
            -- U1_Chat_EnableChatColorNamesByClassGroup(v)
        end,
    },
});

if WithAllAndFutureChatFrames then
    WithAllAndFutureChatFrames(function(frame)
        --frame:SetClampRectInsets(5, -40, 0, 0) --10.0之后没用了
        for i=1, 2 do
            local p1, rel, p2, x, y = frame.editBox:GetPoint(2)
            if p1 == "RIGHT" then
                frame.editBox:SetPoint(p1, rel, p2, x - 20, y) --把中英按钮切换空出来
                break
            end
        end
    end)
end