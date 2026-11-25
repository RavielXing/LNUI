
if select(2, UnitClass("player")) ~= "MAGE" then return end
local _, addon = ...
local L = addon.L

local spellList = {}
addon:BuildSpellList(spellList, 130)
local button = addon:CreateActionButton("MageFunction", '缓落', nil, nil, 'DUAL', 'PLAYER_AURA')
button:SetAttribute("type", "spell")
button:RequireSpell(130)
button:SetScrollable(spellList)

