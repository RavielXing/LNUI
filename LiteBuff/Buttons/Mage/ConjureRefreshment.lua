
if select(2, UnitClass("player")) ~= "MAGE" then return end
local _, addon = ...
local L = addon.L


local button = addon:CreateActionButton("MageConjureRefreshment", 42955, nil, nil, 'DUAL')
button:SetSpell(42955)
button:SetAttribute("spell", button.spell)
button:SetSpell2(43987)
button:SetAttribute("spell2", button.spell2)
button:SetFlyProtect()

-- button.icon.text:ClearAllPoints()
-- button.icon.text:SetPoint("BOTTOMRIGHT")

