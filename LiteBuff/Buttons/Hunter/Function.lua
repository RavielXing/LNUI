
if select(2, UnitClass("player")) ~= "HUNTER" then return end
local _, addon = ...
local IsSpellKnown = addon.IsSpellKnown
local L = addon.L

-- 新编号的技能优先, 没学就用旧的那个
local SPELLS = { 1232995, 125050 }

local function CurrentSpell()
	for _, spell in ipairs(SPELLS) do
		if IsSpellKnown(spell) then
			return spell
		end
	end
end

-- 按钮先建出来: 登录时法术书可能还没读好, IsSpellKnown会全返回false。
-- 拿它决定建不建, 设置面板里的这一项就会时有时无(选项列表只列已创建的按钮)。
-- 标题用当时会的那个技能的名字, 一个都读不到就用新编号的
local info = C_Spell.GetSpellInfo(CurrentSpell() or SPELLS[1])
local button = addon:CreateActionButton("HUNTERFunction", info and info.name or "取回", nil, 3600, "DUAL")
if not button then return end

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

-- 登录时那一次法术书可能还没读好, 进世界后(法术已就绪)补一次;
-- 用前置钩子挂, 不覆盖OnEnterWorld本身(原来的刷图标/文字照旧跑)
button:HookMethod("OnEnterWorld", ApplySpell)

-- 以后学会/换到另一个技能时跟上; 战斗中由ApplySpell自己挡
function button:OnSpellUpdate()
	ApplySpell()
end

ApplySpell()

