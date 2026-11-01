------------------------------------------------------------
-- GroupAura.lua
-- 青铜龙的祝福-唤魔师群体buff
-- 364342是施法技能, 381748是队友身上的1小时光环
------------------------------------------------------------
if select(2, UnitClass("player")) ~= "EVOKER" then return end

local _, addon = ...
local L = addon.L

-- 第2个参数364342仅用于按钮图标显示
local button = addon:CreateActionButton("EvokerBuff", 364342, nil, 3600, "GROUP_AURA")

-- 用光环ID381748做监测, 364342才是点击施放的技能
button:SetSpell(381748, "STAMINA")

-- SetSpell(381748)会把button.spell改成381748, 它是个光环不能直接施放;
-- 这里手动把施法技能改回364342
local castSpellInfo = C_Spell.GetSpellInfo(364342)
button:SetAttribute("spell", castSpellInfo and castSpellInfo.name or 364342)

button:SetSpell2(369536)
button:SetAttribute("spell2", button.spell2)
button:RequireSpell(364342)
button:SetFlyProtect()

-- 青铜龙的祝福给所有职业, 不按UnitPowerType过滤;
-- 只看UnitPowerType(unit)==0会漏掉战士/盗贼/DK/熊德等
function button:OnGroupVerifyUnit(unit)
	return true
end