------------------------------------------------------------
-- ShapeShift.lua.lua
--
-- Abin
-- 2014/10/17
------------------------------------------------------------

if select(2, UnitClass("player")) ~= "DRUID" then return end

local _, addon = ...
local IsSpellKnown = addon.IsSpellKnown
local L = addon.L

local spellList = {}

local function RegisterShapeByList()
	wipe(spellList)
	addon:BuildSpellList(spellList, 5487)
    addon:BuildSpellList(spellList, 768)
    if(IsSpellKnown(24858)) then
        addon:BuildSpellList(spellList, 24858)
    end
end

local button = addon:CreateActionButton("DruidShapeShift", L["shapeshift"], nil, nil, "STANCE", "DUAL")
button:SetAttribute("type", "spell")
button:SetSpell2(783)
button:SetAttribute("spell2", button.spell2) --use spell will not work
--列表得先备好: SetScrollable会立刻按第1项设图标和项数, 挂空表上去图标就一直是空的
RegisterShapeByList()
button:SetScrollable(spellList)

function button:OnSpellUpdate()
	RegisterShapeByList()
	button:SetScrollable(spellList, "spell1")
end