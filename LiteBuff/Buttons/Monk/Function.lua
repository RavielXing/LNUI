------------------------------------------------------------
-- Function.lua
--
-- Abin
-- 2012/1/25
------------------------------------------------------------

if select(2, UnitClass("player")) ~= "MONK" then return end

local _, addon = ...
local IsSpellKnown = addon.IsSpellKnown
local L = addon.L

local PARALYSIS = 115078
local ZEN_FLIGHT = 125883

-- 按钮无条件建, 两个技能等法术书读好了再挂: 登录时IsSpellKnown可能全返回false,
-- 在加载期判的话按钮就是空的(没图标、点了没反应), 要重载才补上
local info = C_Spell.GetSpellInfo(PARALYSIS)
local button = addon:CreateActionButton("MONKFUNCTION", info and info.name or "分筋错骨", nil, nil, "DUAL")
if not button then return end

-- 会就挂上, 不会(没学/天赋换掉了)就摘掉; 只在变了的时候动属性
local function ApplySpells()
	-- 进世界和法术变动都可能在战斗中发生; 受保护按钮这时不能SetAttribute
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

-- 进世界后补一次, 以后学会/忘掉时跟上; 用前置钩子, 不覆盖OnEnterWorld本身
button:HookMethod("OnEnterWorld", ApplySpells)

function button:OnSpellUpdate()
	ApplySpells()
end
