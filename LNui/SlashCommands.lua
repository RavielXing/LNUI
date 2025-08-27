U1PLUG["SlashCommands"] = function()
    --[[------------------------------------------------------------
    /tele           LFGTeleport to dungeon
    /in 5 /say hi   ACE3IN
    ---------------------------------------------------------------]]

    -- 局部化所有需要的全局函数和变量
    local IsInInstance, LFGTeleport = IsInInstance, LFGTeleport
    local print, strsplit, tonumber, strjoin = print, strsplit, tonumber, strjoin
    local CreateFrame, DEFAULT_CHAT_FRAME = CreateFrame, DEFAULT_CHAT_FRAME
    local ChatEdit_SendText, IsSecureCmd = ChatEdit_SendText, IsSecureCmd

    -- 注册 /tele 命令
    SLASH_SLASHTELE1 = '/tele'
    SlashCmdList.SLASHTELE = function()
        local inInstance, instanceType = IsInInstance()
        LFGTeleport(instanceType and instanceType == 'party')
    end

    -- 检查 AceTimer 是否可用
    local AceTimer = LibStub and LibStub('AceTimer-3.0', true)
    if not AceTimer then return end

    -- 创建编辑框（使用更安全的方式）
    local editbox = CreateFrame('EditBox', 'SlashInEditBox', UIParent)
    editbox:Hide()
    editbox:SetAutoFocus(false)
    editbox:SetScript('OnEscapePressed', editbox.Hide)

    local function execute(line)
        local eb = DEFAULT_CHAT_FRAME.editBox
        editbox:SetAttribute('chatType', eb:GetAttribute('chatType'))
        editbox:SetAttribute('tellTarget', eb:GetAttribute('tellTarget'))
        editbox:SetAttribute('channelTarget', eb:GetAttribute('channelTarget'))
        editbox:SetText(line)
        ChatEdit_SendText(editbox)
    end

    local function err(value, msg)
        if not value then
            print("|cFFFF0000Error:|r " .. msg)
            return true
        end
    end

    local function slash_in(msg)
        -- 使用更现代的字符串处理方法
        local seconds, command, args = msg:match("^(%S+)%s+(%S+)%s*(.*)$")
        seconds = tonumber(seconds)

        if err(seconds, 'Bad arguments to /in. Usage: /in <seconds> <command> [args]') or
            err(command and not IsSecureCmd(command), ('Cannot call secure command: %s'):format(command)) then
            return
        end

        AceTimer:ScheduleTimer(execute, seconds, args and #args > 0 and strjoin(' ', command, args) or command)
    end

    -- 注册 /in 命令
    SLASH_ACE3IN1 = '/in'
    SlashCmdList.ACE3IN = slash_in
end