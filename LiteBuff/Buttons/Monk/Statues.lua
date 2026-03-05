------------------------------------------------------------
-- Statues.lua
--
-- Abin
-- 2013/7/22
------------------------------------------------------------

if select(2, UnitClass("player")) ~= "MONK" then return end

local _, addon = ...

local button = addon:CreateActionButton("MonkOxStatue", 115315, nil, 900, "DUAL")
button:SetSpell(115315)
button:SetAttribute("spell", button.spell)
button:RequireSpell(115315)
button:SetFlyProtect()
button:SetAttribute("type2", "destroytotem")
button:SetAttribute("totem-slot2", 1)

function button:OnUpdateTimer()
    local haveTotem, name, startTime, duration = GetTotemInfo(1)
    
    -- 修复：使用 tonumber() 避免 taint 问题
    -- 在战斗中，GetTotemInfo 返回的数值可能被标记为受保护值
    startTime = tonumber(startTime)
    duration = tonumber(duration)
    
    if startTime and startTime > 0 and duration and duration > 0 then
        return "NONE", startTime + duration
    end
    return "R"
end