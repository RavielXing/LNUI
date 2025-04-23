U1RegisterAddon("163UI_ChatHistory", {
    title = LOCALE_zhCN and "聊天历史" or "聊天歷史",
    defaultEnable = 1,
    load = 'NORMAL',

    tags = {TAG_CHAT},
    desc = LOCALE_zhCN and "重新登入时可以重新显示上次游戏时10分钟之内的聊天文本。``并且在聊天输入框中，可以通过按↑↓键获取上次游戏甚至是其他角色的输入记录（举例说明：换号进团时，我密团长甲说：|cffffffff'XX职业要吗，我换号'|r,甲说'好',然后我换号进游戏后，只要按回车再按一下上，聊天框里就能显示|cffffffff'告诉甲：XX职业要吗，我换号'|r，非常方便）" or "重新登入時可以重新顯示上次遊戲時10分鐘之內的聊天文本。``並且在聊天輸入框中，可以通過按↑↓鍵獲取上次遊戲甚至是其他角色的輸入記錄（舉例說明：換號進團時，我密團長甲說：|cffffffff'XX職業要嗎，我換號'|r,甲說'好',然後我換號進遊戲後，只要按回車再按一下上，聊天框裏就能顯示|cffffffff'告訴甲：XX職業要嗎，我換號'|r，非常方便）",


    author = "warbaby(爱不易)",
    
    icon = [[Interface\ICONS\INV_Inscription_Scroll]],

    {
        text = LOCALE_zhCN and '显示上次游戏的历史信息' or '顯示上次遊戲的歷史信息',
        var = "showhis",
        tip = LOCALE_zhCN and '说明`进入游戏时, 会显示上次游戏中10分钟以内的所有聊天文本。' or '說明`進入遊戲時, 會顯示上次遊戲中10分鐘以內的所有聊天文本。',
        type = 'checkbox',
        getvalue = function()
            return ChatHistoryDB and ChatHistoryDB.backlog
        end,
        callback = function(cfg, v, loading)
            if ChatHistoryDB then
                ChatHistoryDB.backlog = not not v
            end
        end,

        {
            text = LOCALE_zhCN and "清除本账号所有历史信息" or "清除本賬號所有歷史信息",
            reload = 1,
            callback = function(cfg, v, loading)
                _G["_163UI_ChatHistoryBacklogDB"] = nil
            end,
        }
    },

    {
        var = "keep_session",
        type = "checkbox",
        text = LOCALE_zhCN and "保存输入历史供下次登录使用" or "保存輸入歷史供下次登錄使用",
        tip = LOCALE_zhCN and "说明`在输入框中按ALT+↑可以调用出上次登录期间输入的历史。" or "說明`在輸入框中按ALT+↑可以調用出上次登錄期間輸入的歷史。",
        default = 1,
        reload = 1,
        callback = function(cfg, v, loading)
            local db = ChatHistoryDB or _G["163UI_ChatHistory"].defaultDB;
            db.keep_session = v;
        end,
        {
            var = "character_only",
            type = "checkbox",
            text = LOCALE_zhCN and "读取同账户角色的输入历史" or "讀取同賬戶角色的輸入歷史",
            tip = LOCALE_zhCN and "说明`可以使用同账户其他角色近期的聊天输入历史。" or "說明`可以使用同賬戶其他角色近期的聊天輸入歷史。",
            reload = 1,
            default = 1,
            callback = function(cfg, v, loading)
                local db = ChatHistoryDB or _G["163UI_ChatHistory"].defaultDB;
                db.character_only = not v;
            end
        }
    },
    {
        var = "hookAdd",
        text = LOCALE_zhCN and "防止输入历史丢失" or "防止輸入歷史丟失",
        tip = LOCALE_zhCN and "说明`暴雪默认编辑一条输入历史后，会替换掉原来的记录。` `比如先说一个'收10个花'，然后ALT+↑和退格键改成'收10个草'，这时输入历史里的'收10个花'就被替换掉了。` `|cffff0000注意：开启本功能后只能手工输入安全命令,比如不能记录'/target 怪物'等命令，请根据自己的情况决定是否启用。|r" or "說明`暴雪默認編輯一條輸入歷史後，會替換掉原來的記錄。` `比如先說一個'收10個花'，然後ALT+↑和退格鍵改成'收10個草'，這時輸入歷史裏的'收10個花'就被替換掉了。` `|cffff0000註意：開啟本功能後只能手工輸入安全命令,比如不能記錄'/target 怪物'等命令，請根據自己的情況決定是否啟用。|r",
        default = 1,
        callback = function(cfg, v, loading)
            togglehook(nil, "U1ChatHistory_HookAddHistoryLine", noop, not v);
        end,
    },
    {
        var = "maxlines",
        text = LOCALE_zhCN and "设置输入历史最大数目" or "設置輸入歷史最大數目",
        type = "radio",
        default = 30,
        cols = 4,
        options = {LOCALE_zhCN and "默认" or "默認", 0, "15", 15, "30", 30, "50", 50},
        callback = function(cfg, v, loading)
            local db = ChatHistoryDB or _G["163UI_ChatHistory"].defaultDB;
            db.lines = v;
            WithAllChatFrameCheckLoading(loading, function(cf)
                if db.lines ~= 0 then
                    cf.editBox:SetHistoryLines(db.lines)
                end
            end)
        end,
    },
})
