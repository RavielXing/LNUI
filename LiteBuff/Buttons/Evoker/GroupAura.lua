if select(2, UnitClass("player")) ~= "EVOKER" then return end

local _, addon = ...
local L = addon.L

local button = addon:CreateActionButton("EvokerBuff", 364342, nil, 3600, "GROUP_AURA")

button:SetSpell(381748, "STAMINA")

local castSpellInfo = C_Spell.GetSpellInfo(364342)
button:SetAttribute("spell", castSpellInfo and castSpellInfo.name or 364342)

button:SetSpell2(369536)
button:SetAttribute("spell2", button.spell2)
button:RequireSpell(364342)
button:SetFlyProtect()

function button:OnGroupVerifyUnit(unit)
	return true
end