
if select(2, UnitClass("player")) ~= "MAGE" then return end
local _, addon = ...
local L = addon.L

local _SPELL = GetSpellInfo(130)

local button = addon:CreateActionButton("MageFunction", _SPELL, nil, nil, 'DUAL')
button:SetSpell(130)
button:SetAttribute("spell", button.spell)
button:SetSpell2(131784)
button:SetAttribute("spell2", button.spell2)
button:SetFlyProtect()

-- button.icon.text:ClearAllPoints()
-- button.icon.text:SetPoint("BOTTOMRIGHT")

