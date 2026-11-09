local _, SELFAQ = ...

local debug = SELFAQ.debug
local clone = SELFAQ.clone
local L = SELFAQ.L
local player = SELFAQ.player
local initSV = SELFAQ.initSV
local GetItemTexture = SELFAQ.GetItemTexture
local GetItemEquipLoc = SELFAQ.GetItemEquipLoc
local loopSlots = SELFAQ.loopSlots
local GetItemLink = SELFAQ.GetItemLink
local chatInfo = SELFAQ.chatInfo
local popupInfo = SELFAQ.popupInfo


function SELFAQ.addonInit()

        SELFAQ.customSlots()

        SELFAQ.updateAllItems( )

        SELFAQ.settingInit()

end

function SELFAQ.scanBagItems()

    SELFAQ.items = {}
    SELFAQ.itemInBags = {}

    if not SELFAQ.slots or #SELFAQ.slots == 0 then
        SELFAQ.customSlots()
    end

    for bag = 0, 4 do
        local numSlots = C_Container.GetContainerNumSlots(bag)
        for slot = 1, numSlots do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID then
                local itemID = info.itemID
                local slotID = SELFAQ.GetItemSlot(itemID)

                if slotID and slotID > 0 then
                    for _, v in pairs(SELFAQ.slots) do
                        if v == slotID or (SELFAQ.isSharedSlot(slotID, v)) then
                            if not SELFAQ.items[v] then
                                SELFAQ.items[v] = {}
                            end
                            if not tContains(SELFAQ.items[v], itemID) then
                                table.insert(SELFAQ.items[v], itemID)
                            end
                            SELFAQ.itemInBags[itemID] = bag * 100 + slot
                        end
                    end
                end
            end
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
    if (itemSlot == 16) and (targetSlot == 16 or targetSlot == 17) then
        return true
    end
    return false
end

function SELFAQ.pruneItemButtons()
    if not SELFAQ.itemButtons then
        return
    end

    local bagged = SELFAQ.itemInBags or {}

    for itemID, button in pairs(SELFAQ.itemButtons) do
        if not bagged[itemID] then
            button:Hide()
            button:SetScript("OnEnter", nil)
            button:SetScript("OnLeave", nil)
            button:SetScript("OnClick", nil)
            button:SetParent(nil)
            SELFAQ.itemButtons[itemID] = nil
        end
    end
end

function SELFAQ.updateAllItems()

    SELFAQ.scanBagItems()

    SELFAQ.pruneItemButtons()

    for k, v in pairs(SELFAQ.slots) do
        SELFAQ.updateItemButton(v)
    end

end
