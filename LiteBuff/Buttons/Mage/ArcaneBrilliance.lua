
if select(2, UnitClass("player")) ~= "MAGE" then return end

local UnitPowerType = UnitPowerType

local _, addon = ...
local L = addon.L

local button = addon:CreateActionButton("MageArcaneBrilliance", 1459, nil, 3600, "GROUP_AURA")
button:SetSpell(1459, "SPELL_POWER")
button:SetAttribute("spell", button.spell)
button:RequireSpell(1459)
button:SetFlyProtect()

function button:OnGroupVerifyUnit(unit)
	local powerType = UnitPowerType(unit)
	if issecretvalue and issecretvalue(powerType) then
		return false
	end
	return powerType == 0
end