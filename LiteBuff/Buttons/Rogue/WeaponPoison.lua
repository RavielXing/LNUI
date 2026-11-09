
if select(2, UnitClass("player")) ~= "ROGUE" then return end

local _, addon = ...
local L = addon.L

local spellList1 = {}

local button1 = addon:CreateActionButton("RoguePoison1", L["damage poisons"], nil, 3600, "PLAYER_AURA")
button1:SetFlyProtect()

local spellIDs1 = {
    315584, 
    8679,   
    2823,   
    381664, 
}
function button1:OnSpellUpdate()
    wipe(spellList1)
    for _, id in ipairs(spellIDs1) do
        if IsSpellKnown(id) then
            addon:BuildSpellList(spellList1, id)
        end
        button1:SetScrollable(spellList1)
    end
end

local spellList2 = {}
local spellIDs2 = {
    3408, 
    5761, 381637, 
}

local button2 = addon:CreateActionButton("RoguePoison2", L["utility poisons"], nil, 3600, "PLAYER_AURA")
button2:SetFlyProtect()

function button2:OnSpellUpdate()
    wipe(spellList2)
    for _, id in ipairs(spellIDs2) do
        if IsSpellKnown(id) then
            addon:BuildSpellList(spellList2, id)
        end
        button2:SetScrollable(spellList2)
    end
end

