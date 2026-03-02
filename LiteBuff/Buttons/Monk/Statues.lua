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
    -- 通过 startTime 和 duration 判断图腾是否存在（避免使用 haveTotem）
    if type(startTime) == "number" and startTime > 0 and type(duration) == "number" and duration > 0 then
        return "NONE", startTime + duration
    end
    return "R"
end