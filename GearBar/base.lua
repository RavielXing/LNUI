local _, SELFAQ = ...

local L = SELFAQ.L

SELFAQ.clone = function(org)
    local res = {}
    for k, v in pairs(org) do
        if type(v) == "table" then
            res[k] = SELFAQ.clone(v)
        else
            res[k] = v
        end
    end
    return res
end

SELFAQ.contains = function(t, v)
    for i = 1, #t do
        if t[i] == v then
            return true
        end
    end
    return false
end

SELFAQ.reverseId = function(id)
    if id == nil then
        return 0, 0
    end

    local order = math.floor(id / 1000000)
    local rid = id % 1000000

    return rid, order
end

SELFAQ.reverseBagSlot = function(id)
    local info = SELFAQ.itemInBags and SELFAQ.itemInBags[id]

    if info == nil then
        return -1
    end

    if type(info) == "table" then
        return info[1], info[2]
    end

    local bag = math.floor(info / 100)
    local slot = info % 100

    return bag, slot
end

SELFAQ.otherSlot = function(slot_id)
    local other = 0

    if slot_id == 11 or slot_id == 12 then
        other = 23 - slot_id
    elseif slot_id == 13 or slot_id == 14 then
        other = 27 - slot_id
    elseif slot_id == 16 or slot_id == 17 then
        other = 33 - slot_id
    end

    return other
end

SELFAQ.chatInfo = function(s)
    if not AQSV or AQSV.hideChatInfo then
        return
    end

    print(L["prefix"]..s)
end

SELFAQ.initSV = function(v, init)
    if v == nil then
        if type(init) == "table" then
            return SELFAQ.clone(init)
        end
        v = init
    end
    return v
end

SELFAQ.equipLocToSlot = {
    INVTYPE_HEAD = 1,
    INVTYPE_NECK = 2,
    INVTYPE_SHOULDER = 3,
    INVTYPE_CHEST = 5,
    INVTYPE_ROBE = 5,
    INVTYPE_WAIST = 6,
    INVTYPE_LEGS = 7,
    INVTYPE_FEET = 8,
    INVTYPE_WRIST = 9,
    INVTYPE_HAND = 10,
    INVTYPE_FINGER = 11,
    INVTYPE_TRINKET = 13,
    INVTYPE_CLOAK = 15,
    INVTYPE_WEAPON = 16,
    INVTYPE_2HWEAPON = 16,
    INVTYPE_WEAPONMAINHAND = 16,
    INVTYPE_SHIELD = 17,
    INVTYPE_WEAPONOFFHAND = 17,
    INVTYPE_HOLDABLE = 17,
    INVTYPE_RANGED = 18,
    INVTYPE_THROWN = 18,
    INVTYPE_RANGEDRIGHT = 18,
    INVTYPE_RELIC = 18,
}

local slotCache = {}

SELFAQ.GetItemEquipLoc = function(id)
    local _, _, _, equipLoc = C_Item.GetItemInfoInstant(id)
    return equipLoc
end

SELFAQ.GetItemSlot = function(id)
    local cached = slotCache[id]
    if cached then
        return cached ~= 0 and cached or nil
    end

    local equipLoc = SELFAQ.GetItemEquipLoc(id)
    if not equipLoc then
        return nil
    end

    local slot = SELFAQ.equipLocToSlot[equipLoc] or 0
    slotCache[id] = slot

    return slot ~= 0 and slot or nil
end

SELFAQ.GetItemTexture = function(id)
    local _, _, _, _, icon = C_Item.GetItemInfoInstant(id)
    return icon
end

SELFAQ.equipByID = function(item_id, slot_id)
    if not SELFAQ.playerCanEquip() then
        return false
    end

    if not item_id or item_id <= 0 then
        return false
    end

    if CursorHasItem() then
        return false
    end

    local bag, slot = SELFAQ.reverseBagSlot(item_id)

    if bag and bag >= 0 then
        C_Container.PickupContainerItem(bag, slot)

        if CursorHasItem() then
            EquipCursorItem(slot_id)
            return true
        end
    end

    C_Item.EquipItemByName(item_id, slot_id)

    return true
end

SELFAQ.playerCanEquip = function()
    if UnitAffectingCombat("player") then
        return false
    end

    if UnitIsDeadOrGhost("player") then
        return false
    end

    if UnitOnTaxi("player") then
        return false
    end

    return true
end
