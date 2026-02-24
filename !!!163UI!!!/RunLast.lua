local _, U1 = ...

CoreRegisterEvent("INIT_COMPLETED", {
    INIT_COMPLETED = function()
        if not U1DBG then return end
        local now = date("%Y%m%d")
        if now >= "20260217" and now <= "20260217" then
            local greetings = {
                {"马年到，祝你的人生副本“全通”，生活BOSS“单刷”！愿你掉率百分百，大秘层数节节高，低保必出毕业装，坐骑声望手到擒来！以此为证，2026，我们策马奔腾，把把都是“史诗级”胜利！"}
            }
            if U1DBG.GreetingCNY ~= now then
                U1DBG.GreetingCNY = now
                local day = tonumber(now) - 20260217 + 1
                if greetings[day] then
                    C_Timer.After(3, function()
                        U1Message(#greetings[day] == 1 and greetings[day][1] or "休息时间总是过的飞快"..greetings[day][1].."，离春节假期还有N天"..greetings[day][2].."！", 1, 1, 0)
                    end)
                end
            end
        end
    end
})
