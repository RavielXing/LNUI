local _,rematch = ...
rematch.timer = {}


local running = {} 
local isRunning = {} 
local times = {} 
local arg1s = {} 
local arg2s = {} 
local arg3s = {} 

local frame = CreateFrame("Frame")
frame:Hide()

function rematch.timer:Start(duration,func,arg1,arg2,arg3)
    assert(type(func)=="function" and type(duration)=="number","Invalid timer start.")
    isRunning[func] = true
    times[func] = duration
    arg1s[func] = arg1
    arg2s[func] = arg2
    arg3s[func] = arg3
    if not tContains(running,func) then
        tinsert(running,func)
    end
    frame:Show()
end

function rematch.timer:Stop(func)
    if isRunning[func] then
        isRunning[func] = nil
        for i=#running,1,-1 do
            if running[i]==func then
                tremove(running,i)
                isRunning[func] = nil
            end
        end
    end
end

frame:SetScript("OnUpdate",function(self,elapsed)
    local tick = false

    for i=#running,1,-1 do
        local func = running[i]
        if func and times[func] then
            times[func] = times[func] - elapsed
            if times[func] < 0 then
                tremove(running,i)
                isRunning[func] = nil
                func(arg1s[func],arg2s[func],arg3s[func])
            end
            tick = true
        end
    end

    if not tick then
        self:Hide()
    end
end)

function rematch.timer:IsRunning(func)
    return isRunning[func] and true or false
end
