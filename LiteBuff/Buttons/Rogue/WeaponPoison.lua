
if select(2, UnitClass("player")) ~= "ROGUE" then return end

local _, addon = ...
local L = addon.L

local CANCEL_AURA_SNIPPET = [[
    self:SetAttribute("type2", "cancelaura")
    self:SetAttribute("spell2", spell)
]]

local spellList1 = {}

local button1 = addon:CreateActionButton("RoguePoison1", L["damage poisons"], nil, 3600, "PLAYER_AURA", "DUAL")
button1.spellList2 = spellList1
button1:SetAttribute("type2", "cancelaura")
button1:SetFlyProtect("type1", "spell", "type2", "cancelaura")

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
    end
    button1:SetScrollable(spellList1, "spell1", CANCEL_AURA_SNIPPET)
    local selected = spellList1[button1.index]
    button1:SetAttribute("spell2", selected and selected.id)
end

local spellList2 = {}
local spellIDs2 = {
    3408,
    5761, 381637,
}

local button2 = addon:CreateActionButton("RoguePoison2", L["utility poisons"], nil, 3600, "PLAYER_AURA", "DUAL")
button2.spellList2 = spellList2
button2:SetAttribute("type2", "cancelaura")
button2:SetFlyProtect("type1", "spell", "type2", "cancelaura")

function button2:OnSpellUpdate()
    wipe(spellList2)
    for _, id in ipairs(spellIDs2) do
        if IsSpellKnown(id) then
            addon:BuildSpellList(spellList2, id)
        end
    end
    button2:SetScrollable(spellList2, "spell1", CANCEL_AURA_SNIPPET)
    local selected = spellList2[button2.index]
    button2:SetAttribute("spell2", selected and selected.id)
end
