local _, SELFAQ = ...

local itemKeyCache = {}

local function itemSortKey(id)
    local cached = itemKeyCache[id]
    if cached then
        return cached[1], cached[2]
    end

    local _, _, quality, iLevel = C_Item.GetItemInfo(id)
    if not quality then
        return 0, 0
    end

    itemKeyCache[id] = { quality, iLevel or 0 }

    return quality, iLevel or 0
end

function SELFAQ.scanBagItems()
    SELFAQ.items = {}
    SELFAQ.itemInBags = {}

    if #SELFAQ.slots == 0 then
        return
    end

    for bag = 0, NUM_BAG_SLOTS do
        local numSlots = C_Container.GetContainerNumSlots(bag)
        for slot = 1, numSlots do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID then
                local itemID = info.itemID
                local slotID = SELFAQ.GetItemSlot(itemID)

                if slotID then
                    for _, targetSlot in ipairs(SELFAQ.slots) do
                        if targetSlot == slotID or SELFAQ.isSharedSlot(slotID, targetSlot) then
                            local list = SELFAQ.items[targetSlot]
                            if not list then
                                list = {}
                                SELFAQ.items[targetSlot] = list
                            end

                            if not SELFAQ.contains(list, itemID) then
                                table.insert(list, itemID)
                            end

                            if not SELFAQ.itemInBags[itemID] then
                                SELFAQ.itemInBags[itemID] = { bag, slot }
                            end
                        end
                    end
                end
            end
        end
    end

    for _, list in pairs(SELFAQ.items) do
        if #list > 1 then
            table.sort(list, function(a, b)
                local qa, ia = itemSortKey(a)
                local qb, ib = itemSortKey(b)

                if qa ~= qb then
                    return qa > qb
                end
                if ia ~= ib then
                    return ia > ib
                end

                return a < b
            end)
        end
    end
end

function SELFAQ.isSharedSlot(itemSlot, targetSlot)
    if (itemSlot == 11 or itemSlot == 12) and (targetSlot == 11 or targetSlot == 12) then
        return true
    end
    if (itemSlot == 13 or itemSlot == 14) and (targetSlot == 13 or targetSlot == 14) then
        return true
    end
    if itemSlot == 16 and (targetSlot == 16 or targetSlot == 17) then
        return true
    end
    return false
end

function SELFAQ.updateAllItems()
    SELFAQ.scanBagItems()
    SELFAQ.pruneItemButtons()

    for _, slot in ipairs(SELFAQ.slots) do
        SELFAQ.updateItemButton(slot)
    end

    SELFAQ.updateSlotCooldowns()
end
