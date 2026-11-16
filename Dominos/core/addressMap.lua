
local AddonName, Addon = ...
local L = LibStub('AceLocale-3.0'):GetLocale(AddonName)
local PAGE_SIZE = 12
local NUM_ADDRESSES = 360

local PAGE_ORDER = { 1, 6, 5, 3, 4, 13, 14, 15, 2, 7, 8, 9, 10, 11, 12 }
local LAST_ORDERED = #PAGE_ORDER * PAGE_SIZE

local addressPages = {}
for addressPage, page in ipairs(PAGE_ORDER) do
    addressPages[page] = addressPage
end

local function remap(index, pages)
    if index < 1 or index > LAST_ORDERED then
        return index
    end

    local page = math.floor((index - 1) / PAGE_SIZE)
    return (pages[page + 1] - 1) * PAGE_SIZE + (index - 1) % PAGE_SIZE + 1
end

local function getSlot(address)
    return remap(address, PAGE_ORDER)
end

local function getAddress(slot)
    return remap(slot, addressPages)
end

local regions = {}

local regionAt = {}

local regionStartingAt = {}

local function addRegion(region)
    region.name = region.name or region.label
    region.available = region.available ~= false

    regions[#regions + 1] = region

    local parent = region.parent
    if parent then
        parent.children = parent.children or {}
        parent.children[#parent.children + 1] = region
    end

    if not region.section then
        regionStartingAt[region.address] = regionStartingAt[region.address] or region
    end

    for address = region.address, region.address + region.size - 1 do
        regionAt[address] = region
    end

    return region
end

local TOTEM_PAGE = 12

local function actionBar(n)
    return L.ActionBarDisplayName:format(n)
end

local function bonusBar(n)
    return L.BonusBarRegion:format(n)
end

local PAGE_LABELS = {
    [1] = actionBar(1),
    [6] = actionBar(2),
    [5] = actionBar(3),
    [3] = actionBar(4),
    [4] = actionBar(5),
    [13] = actionBar(6),
    [14] = actionBar(7),
    [15] = actionBar(8),
    [2] = L.ActionPageRegion:format(2),
    [7] = bonusBar(1),
    [8] = bonusBar(2),
    [9] = bonusBar(3),
    [10] = bonusBar(4),
    [11] = Addon:IsGameType('standard') and L.SkyridingRegion or bonusBar(5),
    [TOTEM_PAGE] = L.TotemsRegion,
}

local function getSpellName(spellId)
    if C_Spell and C_Spell.GetSpellName then
        return C_Spell.GetSpellName(spellId)
    end

    return GetSpellInfo and (GetSpellInfo(spellId))
end

local function addTotemSets(totemPage)
    local numSets = NUM_MULTI_CAST_PAGES or 3
    local setSize = PAGE_SIZE / numSets

    for i = 1, numSets do
        local spellId = TOTEM_MULTI_CAST_SUMMON_SPELLS and TOTEM_MULTI_CAST_SUMMON_SPELLS[i]

        addRegion {
            label = (spellId and getSpellName(spellId)) or L.TotemSetRegion:format(i),
            address = totemPage.address + (i - 1) * setSize,
            size = setSize,
            available = totemPage.available,
            parent = totemPage
        }
    end
end

local function addActionPages()

    local hasTotems = Addon:IsGameType('cata', 'wrath', 'forever')

    local section = addRegion {
        label = L.ActionPagesRegion,
        address = 1,
        size = LAST_ORDERED,
        section = true
    }

    for addressPage, page in ipairs(PAGE_ORDER) do
        local region = addRegion {
            label = PAGE_LABELS[page],
            address = (addressPage - 1) * PAGE_SIZE + 1,
            size = PAGE_SIZE,
            available = page ~= TOTEM_PAGE or hasTotems,
            parent = section
        }

        if page == TOTEM_PAGE and region.available then
            addTotemSets(region)
        end
    end
end

local function addGamepadRegions()
    local K = Constants and Constants.GamepadActionBarConstants
    if not (C_GamepadUI and C_GamepadUI.GetFirstGamepadActionStorageSlotIndex and K) then
        return
    end

    local GROUP_SIZE = K.NUM_SLOTS_PER_GAMEPAD_ACTION_BAR_GROUP
    local BAR_SIZE = GROUP_SIZE * 2

    local function keyName(key)
        return GetBindingText(key, true)
    end

    local lt = keyName('PADLTRIGGER')
    local rt = keyName('PADRTRIGGER')

    local DPAD_KEYS = { 'PADDLEFT', 'PADDUP', 'PADDRIGHT', 'PADDDOWN' }
    local FACE_KEYS = { 'PAD3', 'PAD4', 'PAD2', 'PAD1' }

    local address = C_GamepadUI.GetFirstGamepadActionStorageSlotIndex()

    local function getName(owner, modifier, label)
        return L.GamepadBarKeys:format(owner, modifier and L.GamepadModifiersRegion:format(modifier, label) or label)
    end

    local function addGroup(parent, owner, modifier, label, keys)
        local addressNames

        if #keys == GROUP_SIZE then
            addressNames = {}

            for i, key in ipairs(keys) do
                addressNames[i] = getName(owner, modifier, keyName(key))
            end
        end

        addRegion {
            label = label,
            name = getName(owner, modifier, label),
            address = address,
            size = GROUP_SIZE,
            parent = parent,
            addressNames = addressNames
        }

        address = address + GROUP_SIZE
    end

    local function addBar(parent, owner, modifier)
        addGroup(parent, owner, modifier, L.GamepadDpadRegion, DPAD_KEYS)
        addGroup(parent, owner, modifier, L.GamepadFaceRegion, FACE_KEYS)
    end

    for i = 1, K.NUM_STANDARD_PAGES_PER_GAMEPAD_ACTION_BAR_PAGE_UNIT do
        local owner = L.GamepadPageRegion:format(i)
        local page = addRegion { label = owner, address = address, size = GROUP_SIZE + 3 * BAR_SIZE }

        addGroup(page, owner, nil, L.GamepadDpadRegion, DPAD_KEYS)

        for _, modifier in ipairs { lt, rt, L.GamepadModifiersRegion:format(lt, rt) } do
            local layer = addRegion {
                label = modifier,
                name = getName(owner, nil, modifier),
                address = address,
                size = BAR_SIZE,
                parent = page
            }

            addBar(layer, owner, modifier)
        end
    end

    local stanceBars = addRegion {
        label = L.GamepadStanceBarsRegion,
        address = address,
        size = K.NUM_GAMEPAD_STANCE_ACTION_BARS * BAR_SIZE,
        section = true
    }

    for i = 1, K.NUM_GAMEPAD_STANCE_ACTION_BARS do
        local owner = L.GamepadStanceBarRegion:format(i)

        addBar(addRegion { label = owner, address = address, size = BAR_SIZE, parent = stanceBars }, owner)
    end

    if address <= NUM_ADDRESSES then
        addRegion { label = L.UnusedRegion, address = address, size = NUM_ADDRESSES - address + 1, unnamed = true }
    end
end

addActionPages()
addGamepadRegions()

local maxSlot = 0
for _, region in ipairs(regions) do
    if region.available and not region.section then
        maxSlot = math.max(maxSlot, getSlot(region.address) + region.size - 1)
    end
end

local AddressMap = {}

function AddressMap:GetSlot(address)
    local region = regionAt[address]

    return region and region.available and getSlot(address) or 0
end

function AddressMap:GetAddress(slot)
    return getAddress(slot)
end

function AddressMap:GetRegions()
    return regions
end

function AddressMap:GetRegion(address)
    return regionAt[address]
end

local function getSlotName(address)
    local region = regionAt[address]
    if not region or region.unnamed then
        return L.SlotName:format(address)
    end

    return L.RegionSlotName:format(region.name, address - region.address + 1)
end

function AddressMap:GetName(address)
    local region = regionStartingAt[address]
    if region and not region.unnamed then
        return region.name
    end

    return getSlotName(address)
end

function AddressMap:GetAddressName(address)
    local region = regionAt[address]
    local names = region and region.addressNames

    return names and names[address - region.address + 1] or getSlotName(address)
end

function AddressMap:GetNumAddresses()
    return NUM_ADDRESSES
end

function AddressMap:GetMaxSlot()
    return maxSlot
end

Addon.AddressMap = AddressMap
