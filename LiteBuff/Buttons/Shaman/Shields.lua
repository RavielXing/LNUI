------------------------------------------------------------
-- Shields.lua
--
-- Abin
-- 2011/11/13
------------------------------------------------------------

if select(2, UnitClass("player")) ~= "SHAMAN" then return end

local _, addon = ...
local IsSpellKnown = addon.IsSpellKnown
local L = addon.L

local button = addon:CreateActionButton("ShamanShields1", L["shields"], nil, 3600, "PLAYER_AURA")

local function RegisterShieldByList()
	button:SetSpell(192106)
	local spell2 = IsSpellKnown(52127) and 52127 or nil
	button:SetSpell2(spell2)
	button:SetAttribute("spell2", button.spell2)
	button:SetAttribute("spell", button.spell)
end
button:SetFlyProtect("type1", "spell", "type2", "spell")
RegisterShieldByList()


function button:OnSpellUpdate()
	RegisterShieldByList()
end

