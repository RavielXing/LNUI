------------------------------------------------------------
-- WeaponPoison.lua
--
-- Abin
-- 2011/11/13
------------------------------------------------------------

if select(2, UnitClass("player")) ~= "ROGUE" then return end

local _, addon = ...
local IsSpellKnown = addon.IsSpellKnown
local L = addon.L

local CANCEL_AURA_SNIPPET = [[
    self:SetAttribute("type2", "cancelaura")
    local name = self:GetAttribute("spell2List"..index)
    if name then
        self:SetAttribute("spell2", name)
    end
]]

-- 右键是cancelaura, 只能按光环名字取消; spellList里的id不能直接用
-- spell2不能留空: 暴雪的cancelaura取不到spell就退到index属性, 去取消身上第index个buff
-- (index是滚轮序号, 一直有值)。列表为空时填按钮类别名, 它不是任何光环, 右键什么也不取消
local function ApplyCancelSpell(button, spellList)
    local selected = spellList[button.index]
    for i = 1, #spellList do
        button:SetAttribute("spell2List"..i, spellList[i].spell)
    end
    button:SetAttribute("spell2", selected and selected.spell or button.category)
end

local function PoisonRightTooltip(self, tooltip)
    if self.spell2 then
        tooltip:AddLine(L["right click"]..CANCEL.." "..self.spell2, 1, 1, 1, 1)
    end
end

local spellList1 = {}

local button1 = addon:CreateActionButton("RoguePoison1", L["damage poisons"], nil, 3600, "PLAYER_AURA", "DUAL")
-- 速效药膏的BUFFID和技能ID不同
button1.spellList2 = spellList1
button1:SetAttribute("type2", "cancelaura")
button1:SetFlyProtect("type1", "spell", "type2", "cancelaura")
button1.OnTooltipRightText = PoisonRightTooltip
-- 不要加RequireSpell(315584): 2级技能名字不一样, 技能书按名字但IsSpellKnown用真实ID
--button1:SetScrollable(spellList1)

--伤害性毒药
local spellIDs1 = {
    315584, --通用: 速效药膏
    8679,   --通用: 致伤药膏
    2823,   --奇袭: 夺命药膏
    381664, --奇袭天赋倒数第四排: 增效药膏
}
function button1:OnSpellUpdate()
    wipe(spellList1)
    for _, id in ipairs(spellIDs1) do
        if IsSpellKnown(id) then
            addon:BuildSpellList(spellList1, id)
        end
    end
    button1:SetScrollable(spellList1, "spell1", CANCEL_AURA_SNIPPET)
    ApplyCancelSpell(button1, spellList1)
end

local spellList2 = {}
local spellIDs2 = {
    3408, --减速药膏
    5761, 381637, ----迟钝药膏, 萎缩药膏 通用天赋第三排二选一
}

local button2 = addon:CreateActionButton("RoguePoison2", L["utility poisons"], nil, 3600, "PLAYER_AURA", "DUAL")
button2.spellList2 = spellList2
button2:SetAttribute("type2", "cancelaura")
button2:SetFlyProtect("type1", "spell", "type2", "cancelaura")
button2.OnTooltipRightText = PoisonRightTooltip
-- button2同样不加RequireSpell, 滚轮列表由OnSpellUpdate按IsSpellKnown构建

function button2:OnSpellUpdate()
    wipe(spellList2)
    for _, id in ipairs(spellIDs2) do
        if IsSpellKnown(id) then
            addon:BuildSpellList(spellList2, id)
        end
    end
    button2:SetScrollable(spellList2, "spell1", CANCEL_AURA_SNIPPET)
    ApplyCancelSpell(button2, spellList2)
end
