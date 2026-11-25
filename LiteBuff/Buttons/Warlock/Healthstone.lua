------------------------------------------------------------
-- Healthstone.lua
--
-- Abin
-- 2011/11/13
------------------------------------------------------------

if select(2, UnitClass("player")) ~= "WARLOCK" then return end

local IsShiftKeyDown = IsShiftKeyDown

local _, addon = ...
local IsPlayerSpell = addon.IsPlayerSpell
local L = addon.L

local ceateSpell = addon:BuildSpellList(nil, 6201)
local shiftCeateSpell = addon:BuildSpellList(nil, 29893)

local button = addon:CreateActionButton("WarlockHealthstone", 6262, nil, 120, "DUAL", "ITEM")
button:SetFlyProtect("type1", "item", "type2", "spell", "shift-type2", "spell")
local function updateSpell()
	local itemId = IsPlayerSpell(386689) and 224464 or 5512
	button:SetSpell(IsPlayerSpell(386689) and 452930 or 6262)
	button:SetItem(itemId, 3, 1)
	-- 不等背包里有才绑: 登录时没石头的话, 之后造出来左键也得能用
	button:SetAttribute("item", "item:"..itemId)
end 
updateSpell()
button:SetSpell2(29893)
button.icon2:Hide()
button:RequireSpell(6201)

button:SetAttribute("spell", ceateSpell.spell)
button:SetAttribute("shift-spell2", shiftCeateSpell.spell)

function button:OnEnable()
	self:RegisterEvent("MODIFIER_STATE_CHANGED")
	self:MODIFIER_STATE_CHANGED()
end

function button:OnTooltipRightText(tooltip)
	tooltip:AddLine(L["right click"]..ceateSpell.spell, 1, 1, 1, 1)
	tooltip:AddLine("Shift - "..L["right click"]..shiftCeateSpell.spell, 1, 1, 1, 1)
end

function button:OnSpellUpdate()
	updateSpell()
end

function button:OnUpdateTimer()
	return self.itemCount > 0 and "G", self.itemCooldownExpires
end

function button:MODIFIER_STATE_CHANGED()
	if IsShiftKeyDown() then
		button:SetSpell2(shiftCeateSpell)
		self.icon2:Show()
	else
		button:SetSpell2(ceateSpell)
		self.icon2:Hide()
	end
	self:UpdateTooltip()
end