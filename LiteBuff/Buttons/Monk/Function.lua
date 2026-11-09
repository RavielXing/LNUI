
if select(2, UnitClass("player")) ~= "MONK" then return end

local _, addon = ...
local L = addon.L

local PARALYSIS = 115078
local ZEN_FLIGHT = 125883

local info = C_Spell.GetSpellInfo(PARALYSIS)
local button = addon:CreateActionButton("MONKFUNCTION", info and info.name or "分筋错骨", nil, nil, "DUAL")
if not button then return end

local function ApplySpells()
	if InCombatLockdown() then
		return
	end

	local left = IsSpellKnown(PARALYSIS) and PARALYSIS or nil
	if left ~= button.leftSpell then
		button.leftSpell = left
		button:SetSpell(left)
		button:SetAttribute("spell", button.spell)
	end

	local right = IsSpellKnown(ZEN_FLIGHT) and ZEN_FLIGHT or nil
	if right ~= button.rightSpell then
		button.rightSpell = right
		button:SetSpell2(right)
		button:SetAttribute("spell2", button.spell2)
	end
end

ApplySpells()
button:SetFlyProtect("type1", "spell", "type2", "spell")

button:HookMethod("OnEnterWorld", ApplySpells)

function button:OnSpellUpdate()
	ApplySpells()
end
