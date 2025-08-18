------------------------------------------------------------
-- Shields.lua
--
-- Abin
-- 2011/11/13
------------------------------------------------------------

if select(2, UnitClass("player")) ~= "SHAMAN" then return end

local _, addon = ...
local L = addon.L

local button = addon:CreateActionButton("ShamanShields1", L["shields"], nil, 3600, "PLAYER_AURA")

local function RegisterShieldByList()
	local spell = addon:BuildSpellList(nil, 192106)
	button:SetSpell(spell.id)
	local spell2
	if (IsSpellKnown(52127)) then
		local spell2 = addon:BuildSpellList(nil, 52127)
		button:SetSpell2(spell2.id)
		button:SetAttribute("spell2", spell2.spell)
	end
	button:SetAttribute("spell", spell.spell)
end
button:SetFlyProtect("type1", "spell", "type2", "spell")
RegisterShieldByList()


function button:OnSpellUpdate()
	RegisterShieldByList()
end

