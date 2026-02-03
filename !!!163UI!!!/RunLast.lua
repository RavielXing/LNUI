local _, U1 = ...

CoreRegisterEvent("INIT_COMPLETED", {
    INIT_COMPLETED = function()
        if not U1DBG then return end
        local now = date("%Y%m%d")
        if now >= "20260122" and now <= "20260124" then
            local greetings = {
                {"努力适配12.0中...注意1：游戏大版本更新，请删除Interface和WTF文件夹一次。注意2：优先保证基本功能适配，其他原有功能争取早日归来。"}, {"努力适配12.0中...注意1：游戏大版本更新，请删除Interface和WTF文件夹一次。注意2：优先保证基本功能适配，其他原有功能争取早日归来。"}, {"努力适配12.0中...注意1：游戏大版本更新，请删除Interface和WTF文件夹一次。注意2：优先保证基本功能适配，其他原有功能争取早日归来。"}
            }
            if U1DBG.GreetingCNY ~= now then
                U1DBG.GreetingCNY = now
                local day = tonumber(now) - 20260122 + 1
                if greetings[day] then
                    C_Timer.After(3, function()
                        U1Message(#greetings[day] == 1 and greetings[day][1] or "休息时间总是过的飞快"..greetings[day][1].."，离春节假期还有N天"..greetings[day][2].."！", 1, 1, 0)
                    end)
                end
            end
        end
    end
})
