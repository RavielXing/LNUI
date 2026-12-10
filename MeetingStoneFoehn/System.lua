BuildEnv(...)
System = Addon:NewModule('System', 'FoehnInvoke-1.0')

function System:OnInitialize()
end

function System.Invoke:Error(msg)
    UI:CallWarningDialog(msg, 1)
end

local frames = CHAT_FRAMES

function System:Log(msg)
    -- 别伪造CHAT_MSG_SYSTEM事件去调聊天框的OnEvent：12.x的处理会读discordInfo，假事件里没有，一调就报错。
    -- AddMessage是官方接口，时间戳和过滤照样走聊天框自己那套。
    local text = L['|cff00ffff集合石：|r'] .. msg

    for i, v in ipairs(frames) do
        local frame = _G[v]

        if frame and frame:IsEventRegistered('CHAT_MSG_SYSTEM') then
            frame:AddMessage(text)
        end
    end
end

function System:Logf(formatString, ...)
    local args = {...}

    for i, v in ipairs(args) do
        args[i] = '|cfffed000' .. v .. '|r'
    end

    self:Log(formatString:format(unpack(args)))
end
