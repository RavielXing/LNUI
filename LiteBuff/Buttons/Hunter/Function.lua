
if select(2, UnitClass("player")) ~= "HUNTER" then return end
local _, addon = ...
local L = addon.L

local SPELLS = { 1232995, 125050 }

local function CurrentSpell()
	for _, spell in ipairs(SPELLS) do
		if IsSpellKnown(spell) then
			return spell
		end
	end
end

local info = C_Spell.GetSpellInfo(CurrentSpell() or SPELLS[1])
local button = addon:CreateActionButton("HUNTERFunction", info and info.name or "取回", nil, 3600, "DUAL")
if not button then return end

local function ApplySpell()
	if InCombatLockdown() then
		return
	end

	local spell = CurrentSpell()
	if not spell then
		button:Hide()
		return
	end

	if spell ~= button.functionSpell then
		button.functionSpell = spell
		button:SetSpell(spell)
		button:SetAttribute("type", "spell")
		button:SetAttribute("spell", button.spell)
	end

	if not button:GetAttribute("disabled") then
		button:Show()
	end
end

function button:OnValidate()
	return CurrentSpell() ~= nil
end

button:HookMethod("OnEnterWorld", ApplySpell)

function button:OnSpellUpdate()
	ApplySpell()
end

ApplySpell()

