U1RegisterAddon("DuowanChat", {
    title = LOCALE_zhCN and "多玩聊天条" or "多玩聊天条",
    defaultEnable = 1,
    tags = {TAG_CHAT},
    load = "LOGIN", --5.0 script ran too long
    frames = {"DWCChatFrame"},
    desc = LOCALE_zhCN and "来自多玩及大脚的聊天条插件，在聊天框下方显示各个频道的切换按钮，此外还提供表情图标、世界频道、属性报告、整页复制（聊天框左上角按钮）等功能。`其他功能参见设置窗口。" or "来自多玩及大脚的聊天条插件，在聊天框下方显示各个频道的切换按钮，此外还提供表情图标、世界频道、属性报告、整页复制（聊天框左上角按钮）等功能。`其他功能参见设置窗口。",
    icon = [[Interface\ICONS\Achievement_halloween_smiley_01]],

    toggle = function(name, info, enable, justload)
        CoreUIEnableOrDisable(DuowanChat, enable);
        U1CfgCallSub(name, "report", enable);
    end,

    ------- Options --------
    {
        type="checkbox",
        text = LOCALE_zhCN and "开启玩家属性发送" or "開啟玩家屬性發送",
        var = "report",
        default = 1,
        tip = LOCALE_zhCN and "聊天条中增加属性发送按钮`左键发送简约信息`右键发送详细信息" or "聊天條中增加屬性發送按鈕`左鍵發送簡約信息`右鍵發送詳細信息",
        callback = function(cfg, v, loading) DuowanStat_Toggle(v) end,
    },
    {
        text = LOCALE_zhCN and "显示发言人的级别" or "顯示發言人的級別",
        var = "level",
        default = 1,
        getvalue = function() return DuowanChat.db.profile.enablelevel end,
        callback = function(cfg, v, loading) DuowanChat.db.profile.enablelevel = not not v end,
    },
    {
        text = LOCALE_zhCN and "团队时显示小队编号" or "團隊時顯示小隊編號",
        var = "subgroup",
        default = 1,
        getvalue = function() return DuowanChat.db.profile.enablesubgroup end,
        callback = function(cfg, v, loading) DuowanChat.db.profile.enablesubgroup = not not v end,
    },
    {
        text = LOCALE_zhCN and "创建个人聊天窗口" or "創建個人聊天窗口",
        var = "channel",
        tip = LOCALE_zhCN and "说明`创建一个窗口显示仅和自己相关的信息，排除公共频道，避免信息爆炸。" or "說明`創建一個窗口顯示僅和自己相關的信息，排除公共頻道，避免信息爆炸。",
        getvalue = function() return DuowanChat.db.profile.enablechatchannel end,
        callback = function(cfg, v, loading)
            DuowanChat.db.profile.enablechatchannel = not not v
            local modChatChannel = DuowanChat:GetModule("CHATCHANNEL", true);
            if(modChatChannel)then
                if v then
                    modChatChannel._SetByOption = true;
                    modChatChannel:Enable()
                else
                    modChatChannel:Disable()
                end
            end
            DuowanChat:Refresh()
        end,
    },

    {
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function() LibStub("AceConfigDialog-3.0"):Open("DuowanChat"); end,
    },

});

if(not ChatFrame_AddMessageEventFilter) then return end
local L = {}
L["BigFootChannel"] = LOCALE_zhCN and "大脚世界频道" or "大腳世界頻道"
L["WorldChannel"] = LOCALE_zhCN and "世界频道" or "世界頻道"


local notice_filter = function(cf, event, msg, sender, lang, channelStr,
    target, flags, unknown, channelNumber, channelName, unknown2, counter, ...)

    if(channelName:find(L.BigFootChannel)) then
        return false, msg, sender, lang, channelStr, target, flags, unknown,
        channelNumber, L.WorldChannel, unknown2, counter, ...
    end
end

ChatFrame_AddMessageEventFilter('CHAT_MSG_CHANNEL_NOTICE', notice_filter)
ChatFrame_AddMessageEventFilter('CHAT_MSG_CHANNEL_NOTICE_USER', notice_filter)

local join_leave_filter = function(cf, event, msg, sender, lang, channelStr,
    target, flags, unknown, channelNumber, channelName, unknown2, counter)
    if(channelName:find(L.BigFootChannel)) then
        return true
    end
end

ChatFrame_AddMessageEventFilter('CHAT_MSG_CHANNEL_JOIN', join_leave_filter)
ChatFrame_AddMessageEventFilter('CHAT_MSG_CHANNEL_LEAVE', join_leave_filter)

