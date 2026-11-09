
if select(2, UnitClass("player")) ~= "DRUID" then return end

local _, addon = ...
local L = addon.L

local DREAMWALK = 193753
local MOONGLADE = 18960

local info = C_Spell.GetSpellInfo(DREAMWALK)
local button = addon:CreateActionButton("DRUIDPORTAL", info and info.name or "梦境行者", nil, 3600, "DUAL")
if not button then return end

local function CurrentSpell()
	if IsSpellKnown(DREAMWALK) then
		return DREAMWALK
	end
	if IsSpellKnown(MOONGLADE) then
		return MOONGLADE
	end
end

local function ApplySpell()
	if InCombatLockdown() then
		return
	end

	local spell = CurrentSpell()
	if not spell then
		button:Hide()
		return
	end

	if spell ~= button.portalSpell then
		button.portalSpell = spell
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
