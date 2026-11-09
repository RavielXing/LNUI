


local _, addon = ...
local L = addon.L

local function EntryIds(entry)
    return entry.id
end

local function ClickTooltip(btn, tooltip)
    tooltip:AddLine(L["left click"] .. L["use"], 1, 1, 1, 1)
end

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
