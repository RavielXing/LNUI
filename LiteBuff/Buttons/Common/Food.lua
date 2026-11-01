local GetItemInfo = GetItemInfo or C_Item.GetItemInfo
------------------------------------------------------------
-- Food.lua
-- 食物按钮：滚轮切食物类型
-- 左键吃普通版，右键吃丰盛版；图标优先显示普通版
-- 滚轮/选择/计数/扫描在ItemWheelButton.lua, 这里只配食物组和丰盛标记
------------------------------------------------------------



local _, addon = ...
local L = addon.L

local GetItemName = C_Item and C_Item.GetItemNameByID or GetItemInfo

-- 普通食物
local NORMAL_FOODS = {
    255845, 255846, 242272, 242273, 242275, 255848, 242274,
    242277, 242286, 242278, 242283, 242287, 242276, 242280,
    242284, 242281, 242285, 242299, 242298, 242289, 255847,
}

-- 对应丰盛版
local HEARTY_FOODS = {
    [255845] = 266985,
    [255846] = 266996,
    [242272] = 266986,
    [242273] = 242745,
    [242274] = 242746,
    [242275] = 242747,
    [242276] = 242748,
    [242277] = 242749,
    [242278] = 242750,
    [242280] = 242752,
    [242281] = 242753,
    [242283] = 242755,
    [242284] = 242756,
    [242285] = 242757,
    [242286] = 242758,
    [242287] = 242759,
    [242289] = 242761,
    [255848] = 268680,
    [255847] = 268679,
}

local FOOD_GROUPS = {}
for _, id in ipairs(NORMAL_FOODS) do
    tinsert(FOOD_GROUPS, { normal = id, hearty = HEARTY_FOODS[id] })
end

local function UpdateHeartyMark(btn, showHearty)
    if not btn.icon.heartyText then
        btn.icon.heartyText = btn.icon:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        btn.icon.heartyText:SetPoint("CENTER", btn.icon, "CENTER", 0, 0)
        btn.icon.heartyText:SetJustifyH("CENTER")
        btn.icon.heartyText:SetFontObject("GameFontNormalLarge")
    end
    if showHearty then
        btn.icon.heartyText:SetText("丰盛")
        btn.icon.heartyText:SetTextColor(0.2, 0.6, 1, 1)
        btn.icon.heartyText:Show()
    else
        btn.icon.heartyText:Hide()
    end
end

local function ItemName(id)
    local name = GetItemName and GetItemName(id)
    if not name and GetItemInfo then
        name = GetItemInfo(id)
    end
    return name or ("item:" .. id)
end

addon.CreateItemWheelButton("CommonFood", "食物", {
    entries = FOOD_GROUPS,
    dual = true,
    Ids = function(group)
        return group.normal, group.hearty
    end,
    OnUpdate = function(btn, group, leftId, rightId)
        btn.currentNormalName = ItemName(leftId)
        btn.currentHeartyName = ItemName(rightId)
        UpdateHeartyMark(btn, leftId == group.hearty)
    end,
    OnClickTooltip = function(btn, tooltip)
        tooltip:AddLine(L["left click"] .. (btn.currentNormalName or ""), 1, 1, 1, 1)
        tooltip:AddLine(L["right click"] .. (btn.currentHeartyName or ""), 1, 1, 1, 1)
    end,
})
