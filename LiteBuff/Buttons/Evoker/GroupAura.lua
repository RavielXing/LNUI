------------------------------------------------------------
-- Fortitude.lua
--
-- Abin
-- 2011/11/13
------------------------------------------------------------
if select(2, UnitClass("player")) ~= "EVOKER" then return end

local _, addon = ...
local L = addon.L

local button = addon:CreateActionButton("EvokerBuff", 364342, nil, 3600, "GROUP_AURA")
button:SetSpell(364342, "STAMINA")
button:SetAttribute("spell", button.spell)
button:RequireSpell(364342)
button:SetFlyProtect()