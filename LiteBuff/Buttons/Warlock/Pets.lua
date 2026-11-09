
if select(2, UnitClass("player")) ~= "WARLOCK" then return end

local _, addon = ...
local L = addon.L

local wipe = wipe

local spellList = {}
local button

local function RebuildSpellList()
    wipe(spellList)

    local specID
    local index = GetSpecialization()
    if index then
        specID = GetSpecializationInfo(index)
    end

    local order
    if specID == 266 then
        order = { 30146, 691, 688, 697, 366222 }
    else
        order = { 691, 688, 697, 366222 }
    end

    for _, id in ipairs(order) do
        if IsSpellKnown(id) then
            addon:BuildSpellList(spellList, id)
        end
    end

    if #spellList == 0 then
        for _, id in ipairs({ 688, 697, 691, 366222, 30146 }) do
            if IsSpellKnown(id) then
                addon:BuildSpellList(spellList, id)
            end
        end
    end

    button:SetScrollable(spellList, "spell1")
end

button = addon:CreateActionButton("WarlockPets", "召唤恶魔", nil, nil, "DUAL")
button:SetFlyProtect()
button:RequireSpell(688)
button:SetScrollable(spellList, "spell1")

RebuildSpellList()

function button:OnSpellUpdate()
    RebuildSpellList()
end
