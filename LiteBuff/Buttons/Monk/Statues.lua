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
    -- 受限时图腾槽整组可能是secret: 读不到就不判有无, 按非buff按钮的口径不挂边框
    if issecretvalue and (issecretvalue(haveTotem) or issecretvalue(startTime) or issecretvalue(duration)) then
        return "NONE"
    end
    local st, du = 0, 0
    if haveTotem then
        st = startTime or 0
        du = duration or 0
    end
    
    if st > 0 and du > 0 then
        return "NONE", st + du
    end
    return "R"
end