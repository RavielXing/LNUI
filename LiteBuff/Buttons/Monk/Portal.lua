------------------------------------------------------------
-- Portal.lua
--
-- Abin
-- 2012/1/25
------------------------------------------------------------

if select(2, UnitClass("player")) ~= "MONK" then return end

local _, addon = ...
local IsSpellKnown = addon.IsSpellKnown
local L = addon.L

local PILGRIMAGE = 126892
local ZEN_FLIGHT = 125883

local info = C_Spell.GetSpellInfo(PILGRIMAGE)
local button = addon:CreateActionButton("MONKPORTAL", info and info.name or "禅宗朝圣", nil, nil, "DUAL")
if not button then return end
button:SetSpell(PILGRIMAGE)
button:SetAttribute("spell", button.spell)

-- 右键的禅意飞行等法术书读好了再挂: 登录时IsSpellKnown可能返回false,
-- 在加载期判的话右键就一直是空的, 要重载才补上
local function ApplySpell2()
	-- 进世界和法术变动都可能在战斗中发生; 受保护按钮这时不能SetAttribute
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
-- 只登记type1/type2; 别再写无后缀的type: 飞行中type1被清掉后点击会回退到type, 飞行保护就失效了
button:SetFlyProtect("type1", "spell", "type2", "spell")

-- 进世界后补一次, 以后学会/忘掉时跟上; 用前置钩子, 不覆盖OnEnterWorld本身
button:HookMethod("OnEnterWorld", ApplySpell2)

function button:OnSpellUpdate()
	ApplySpell2()
end

