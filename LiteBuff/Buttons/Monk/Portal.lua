
if select(2, UnitClass("player")) ~= "MONK" then return end

local _, addon = ...
local L = addon.L

local PILGRIMAGE = 126892
local ZEN_FLIGHT = 125883

local info = C_Spell.GetSpellInfo(PILGRIMAGE)
local button = addon:CreateActionButton("MONKPORTAL", info and info.name or "禅宗朝圣", nil, nil, "DUAL")
if not button then return end
button:SetSpell(PILGRIMAGE)
button:SetAttribute("spell", button.spell)

local function ApplySpell2()
	if InCombatLockdown() then
		return
	end

	local right = IsSpellKnown(ZEN_FLIGHT) and ZEN_FLIGHT or nil
	if right ~= button.rightSpell then
		button.rightSpell = right
		button:SetSpell2(right)
		button:SetAttribute("spell2", button.spell2)
	end
end

ApplySpell2()
button:SetFlyProtect("type1", "spell", "type2", "spell")
button:SetAttribute("type", 'spell')

button:HookMethod("OnEnterWorld", ApplySpell2)

function button:OnSpellUpdate()
	ApplySpell2()
end

