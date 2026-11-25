------------------------------------------------------------
-- Portal.lua
--
-- Abin
-- 2012/1/25
------------------------------------------------------------

if select(2, UnitClass("player")) ~= "DRUID" then return end

local _, addon = ...
local IsSpellKnown = addon.IsSpellKnown
local L = addon.L

local DREAMWALK = 193753
local MOONGLADE = 18960

-- 按钮先建出来: 登录时法术书可能还没读好, IsSpellKnown会全返回false。
-- 拿它决定建不建, 设置面板里的这一项就会时有时无(选项列表只列已创建的按钮)。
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
	-- 进世界和法术变动都可能在战斗中发生; 受保护按钮这时不能Show/Hide/SetAttribute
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

-- 登录时那一次法术书可能还没读好, 进世界后(法术已就绪)补一次;
-- 用前置钩子挂, 不覆盖OnEnterWorld本身(原来的刷图标/文字照旧跑)
button:HookMethod("OnEnterWorld", ApplySpell)

-- 以后学会/换到另一个传送技能时跟上; 战斗中由ApplySpell自己挡
function button:OnSpellUpdate()
	ApplySpell()
end

ApplySpell()
