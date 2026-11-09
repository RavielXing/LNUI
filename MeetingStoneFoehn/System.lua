
BuildEnv(...)

System = Addon:NewModule('System', 'LibInvoke-1.0')

function System:OnInitialize()
end


function System.Invoke:Error(msg)
    UI:CallWarningDialog(msg, 1)
end


local frames = CHAT_FRAMES
function System:Log(msg)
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
