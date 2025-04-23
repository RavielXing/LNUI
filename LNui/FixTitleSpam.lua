-- 屏蔽上线的成就提示

do
    local titleString = NEW_TITLE_EARNED:gsub("%%s", "(.+)")
    local function filter(_, _, msg)
        if strfind(msg, titleString) then
            return true
        end
    end
    ChatFrame_AddMessageEventFilter("CHAT_MSG_SYSTEM", filter)

    -- 延迟 10 秒后取消过滤
    C_Timer.After(10, function()
        ChatFrame_RemoveMessageEventFilter("CHAT_MSG_SYSTEM", filter)
    end)
end