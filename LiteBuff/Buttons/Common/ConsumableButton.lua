------------------------------------------------------------
-- ConsumableButton.lua
-- 通用“物品+滚轮切换”按钮：每项一个物品，左键使用
-- 滚轮/选择/计数/扫描在ItemWheelButton.lua, 这里只是单物品的配置
------------------------------------------------------------



local _, addon = ...
local L = addon.L

local function EntryIds(entry)
    return entry.id
end

local function ClickTooltip(btn, tooltip)
    tooltip:AddLine(L["left click"] .. L["use"], 1, 1, 1, 1)
end

-- onUpdateEntry(btn, entry): 当前物品换了以后调; onTooltip(btn, tooltip): 滚轮行之后追加
function addon.CreateConsumableWheelButton(key, title, allEntries, onUpdateEntry, onTooltip)
    return addon.CreateItemWheelButton(key, title, {
        entries = allEntries,
        Ids = EntryIds,
        OnUpdate = function(btn, entry, itemID)
            btn.currentItemID = itemID
            if onUpdateEntry then
                onUpdateEntry(btn, entry)
            end
        end,
        OnClickTooltip = ClickTooltip,
        OnTooltip = onTooltip,
    })
end
