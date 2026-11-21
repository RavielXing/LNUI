local GetAddOnMetadata = GetAddOnMetadata or C_AddOns.GetAddOnMetadata

if not GetContainerItemInfo then
    PickupContainerItem = PickupContainerItem or C_Container.PickupContainerItem
    GetContainerNumSlots = GetContainerNumSlots or C_Container.GetContainerNumSlots
    GetContainerItemLink = GetContainerItemLink or C_Container.GetContainerItemLink
    GetContainerItemID = GetContainerItemID or C_Container.GetContainerItemID
    GetContainerItemInfo = function(...)
        local item = C_Container.GetContainerItemInfo(...)
        if item then
            return item.iconFileID, item.stackCount, item.isLocked, item.quality, item.isReadable, item.hasLoot, item.hyperlink, item.isFiltered, item.hasNoValue, item.itemID, item.isBound
        end
    end
    GetContainerNumFreeSlots = GetContainerNumFreeSlots or C_Container.GetContainerNumFreeSlots
    ContainerIDToInventoryID = ContainerIDToInventoryID or C_Container.ContainerIDToInventoryID
    UseContainerItem = UseContainerItem or C_Container.UseContainerItem
end

if not CoreOnEvent then
    local listeners = {}
    local bus = CreateFrame("Frame")
    bus:SetScript("OnEvent", function(_, event, ...)
        local list = listeners[event]
        if list then
            for i = 1, #list do
                list[i](event, ...)
            end
        end
    end)
    function CoreOnEvent(event, func, frame)
        if frame and type(frame) == "table" then
            frame:RegisterEvent(event)
            frame[event] = func
            return frame
        end
        local list = listeners[event]
        if not list then
            list = {}
            listeners[event] = list
            bus:RegisterEvent(event)
        end
        tinsert(list, func)
        return bus
    end
end

if not CoreScheduleTimer then
    function CoreScheduleTimer(repeating, delay, callback, arg)
        if repeating then
            return C_Timer.NewTicker(delay, function() callback(arg) end)
        end
        return C_Timer.NewTimer(delay, function() callback(arg) end)
    end
end

if not CoreUISetScale then
    function CoreUISetScale(frame, scale)
        frame:SetScale(scale)
    end
end

local InCombatLockdown = InCombatLockdown
local GetContainerItemLink = GetContainerItemLink or C_Container.GetContainerItemLink
local GetInventoryItemLink = GetInventoryItemLink
local strfind = strfind
local tonumber = tonumber
local ipairs = ipairs
local GetContainerNumSlots = GetContainerNumSlots
local UseContainerItem = UseContainerItem
local pairs = pairs
local HideDropDownMenu = HideDropDownMenu
local type = type
local ShowHelm = ShowHelm
local ShowCloak = ShowCloak
local format = format
local tostring = tostring
local tinsert = tinsert
local StaticPopup_Show = StaticPopup_Show

local function GetEquipmentSetInfoByName(name)
    local equipmentSetID = C_EquipmentSet.GetEquipmentSetID(name)
    if equipmentSetID then
        return C_EquipmentSet.GetEquipmentSetInfo(equipmentSetID)
    end
end
local ModifyEquipmentSet = ModifyEquipmentSet
local EquipSet = C_EquipmentSet.UseEquipmentSet or EquipmentManager_EquipSet
local GetSetItemIDs = GetEquipmentSetItemIDs or C_EquipmentSet.GetEquipmentSetItemIDs

local DEFAULT_CHAT_FRAME = DEFAULT_CHAT_FRAME

if not EquipmentManager_UnpackLocation then
    function EquipmentManager_UnpackLocation(location)
        if not location or location <= 0 then
            return nil, nil, nil, nil, nil, nil, nil, nil
        end

        local bitlib = bit32 or bit
        if not bitlib then
            return nil, nil, nil, nil, nil, nil, nil, nil
        end

        local ITEM_INVENTORY_LOCATION_PLAYER = 0x1
        local ITEM_INVENTORY_LOCATION_BANK = 0x2
        local ITEM_INVENTORY_LOCATION_BAGS = 0x4
        local ITEM_INVENTORY_LOCATION_VOIDSTORAGE = 0x8

        local player = bitlib.band(location, ITEM_INVENTORY_LOCATION_PLAYER) ~= 0
        local bank = bitlib.band(location, ITEM_INVENTORY_LOCATION_BANK) ~= 0
        local bags = bitlib.band(location, ITEM_INVENTORY_LOCATION_BAGS) ~= 0
        local voidStorage = bitlib.band(location, ITEM_INVENTORY_LOCATION_VOIDSTORAGE) ~= 0

        local slot = bitlib.band(bitlib.rshift(location, 4), 0xFFF)
        if slot == 0 then slot = nil end

        local bag = bitlib.band(bitlib.rshift(location, 16), 0xFF)
        if bag == 0 then bag = nil end

        local voidTab = bitlib.band(bitlib.rshift(location, 24), 0x3F)
        if voidTab == 0 then voidTab = nil end

        local voidSlot = bitlib.band(bitlib.rshift(location, 30), 0x3F)
        if voidSlot == 0 then voidSlot = nil end

        return player, bank, bags, voidStorage, slot, bag, voidTab, voidSlot
    end
end

local addonName, addon = ...
_G["GearManagerEx"] = addon
addon.version = GetAddOnMetadata(addonName, "Version") or "1.0"
addon.db = { stripped = {}, showHelms = {}, showCloaks = {}, toolbar = {} }

local L = addon.L
addon.name = L["addon name"]
local callbacks = {}

local function GetItemId(bag, slot)
    local lnk
    if slot then
        lnk = GetContainerItemLink(bag, slot)
    else
        lnk = GetInventoryItemLink("player", bag)
    end

    if lnk then
        local _, _, id = strfind(lnk, "item:(%d+).+%[(.+)%]")
        return tonumber(id or "")
    end
end

local function UseContainerItemById(containers, itemId)
    if (itemId or 0) <= 0 or InCombatLockdown() then
        return
    end

    for i = 1, #containers do
        local bag = containers[i]
        for slot = 1, GetContainerNumSlots(bag) do
            local id = GetItemId(bag, slot)
            if id == itemId then
                UseContainerItem(bag, slot)
                return bag, slot
            end
        end
    end
end

local function ApplyShowFlags(name)
    if InCombatLockdown() then
        return
    end

    local show = addon.db.showHelms[name]
    if type(show) == "number" then
        ShowHelm(show == 1)
    end

    show = addon.db.showCloaks[name]
    if type(show) == "number" then
        ShowCloak(show == 1)
    end
end

local function UpdateWornSet(silent)
    local ids = C_EquipmentSet.GetEquipmentSetIDs()
    local name, setID
    for i = 1, #ids do
        local setName, _, id, isEquipped = C_EquipmentSet.GetEquipmentSetInfo(ids[i])
        if isEquipped then
            name, setID = setName, id
            break
        end
    end

    if name ~= addon.activeSet or setID ~= addon.activeId then
        HideDropDownMenu(1)
        local prevName = addon.activeSet
        addon.activeId, addon.activeSet = setID, name
        if name then
            ApplyShowFlags(name)
            if not silent then
                addon:Print(format(L["wore set"], name))
            end
        end

        addon:OnActiveSetChanged(name, prevName)
    end
end

function addon:Print(msg, r, g, b)
    DEFAULT_CHAT_FRAME:AddMessage("|cffffff78"..addon.name..":|r "..tostring(msg), r, g, b)
end

function addon:RegisterCallback(func, arg1)
    local data
    if type(func) == "function" then
        data = { func = func, arg1 = arg1 }
    elseif type(func) == "table" and type(arg1) == "string" then
        data = { object = func, func = arg1 }
    end

    if data then
        tinsert(callbacks, data)
    end
end

function addon:OnActiveSetChanged(name, prevName)
    local data
    for _, data in ipairs(callbacks) do
        if data.object then
            local func = data.object[data.func]
            if type(func) == "function" then
                func(data.object, name, prevName)
            end
        else
            if data.arg1 == nil then
                data.func(name, prevName)
            else
                data.func(data.arg1, name, prevName)
            end
        end
    end
end

function addon:GetActiveSet()
    if addon.activeId then
        local name, icon = C_EquipmentSet.GetEquipmentSetInfo(addon.activeId)
        return name, icon, addon.activeId
    end
end

local BAGS = {}
for i = 0, NUM_BAG_SLOTS do
    BAGS[i + 1] = i
end

local BANKS = { BANK_CONTAINER or -1 }
do
    local first = (NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS + 1) + 1
    for i = first, first + (NUM_BANKBAGSLOTS or 7) - 1 do
        tinsert(BANKS, i)
    end
end

function addon:BankSet(name, deposit)
    if addon.bankOpened and type(name) == "string" then
        local setids = GetSetItemIDs(name)
        if not setids then
            return
        end

        local containers = deposit and BAGS or BANKS
        local id
        for _, id in pairs(setids) do
            if id and id ~= 0 then
                UseContainerItemById(containers, id)
            end
        end
        return 1
    end
end

function addon:BindSetToTalent(setId, talentId)
    if type(setId) ~= "number" then
        return
    end

    local numSpecs = GetNumSpecializations()
    if talentId < 1 or talentId > numSpecs then
        return
    end

    if talentId ~= C_EquipmentSet.GetEquipmentSetAssignedSpec(setId) then
        C_EquipmentSet.AssignSpecToEquipmentSet(setId, talentId)
    else
        C_EquipmentSet.UnassignEquipmentSetSpec(setId)
    end

    if PaperDollEquipmentManagerPane_Update then
        PaperDollEquipmentManagerPane_Update(true)
    end
end

function addon:ResaveSet(setID)
    if type(setID) == "number" then
        local name, icon = C_EquipmentSet.GetEquipmentSetInfo(setID)
        if not name then
            return
        end

        PaperDollFrame_ClearIgnoredSlots();
        PaperDollFrame_IgnoreSlotsForSet(setID);
        local dialog = StaticPopup_Show("CONFIRM_OVERWRITE_EQUIPMENT_SET", name);
        if ( dialog ) then
            dialog.data = setID;
            dialog.selectedIcon = icon;
        else
            UIErrorsFrame:AddMessage(ERR_CLIENT_LOCKED_OUT, 1.0, 0.1, 0.1, 1.0);
        end
        return 1
    end
end

local setToRename
local function OnPopupRenameSet(name)
    name = strtrim(name or "")
    if name == "" then
        return 1
    end

    if GetEquipmentSetInfoByName(name) then
        addon:Print(format(L["name exists"], name), 1, 0, 0)
        return 1
    end

    addon.db.showHelms[name] = addon.db.showHelms[setToRename]
    addon.db.showCloaks[name] = addon.db.showCloaks[setToRename]

    addon:Print(format(L["set renamed"], setToRename, name))
    ModifyEquipmentSet(setToRename, name)
end

local renameData = {
    preferredIndex = 3,
    button1 = OKAY,
    button2 = CANCEL,
    hasEditBox = 1,
    timeout = 0,
    exclusive = 1,
    whileDead = 1,
    hideOnEscape = 1,

    OnAccept = function(self)
        return OnPopupRenameSet(self.editBox:GetText())
    end,

    EditBoxOnEnterPressed = function(self)
        if not OnPopupRenameSet(self:GetText()) then
            self:GetParent():Hide()
        end
    end,

    EditBoxOnEscapePressed = function(self)
        self:GetParent():Hide()
    end,

    OnShow = function(self)
        self.editBox:SetText(setToRename or "")
        self.editBox:SetFocus()
        self.editBox:HighlightText()
    end,
}

StaticPopupDialogs["GEARMANAGEREX_RENAMESET"] = renameData

function addon:RenameSet(name)
    if type(name) == "string" and GetEquipmentSetInfoByName(name) then
        renameData.text = format(L["label text"], name)
        setToRename = name
        StaticPopup_Show("GEARMANAGEREX_RENAMESET")
        return 1
    end
end

function addon:DeleteSet(setID)
    if type(setID) == "number" then
        local name, icon = C_EquipmentSet.GetEquipmentSetInfo(setID)
        if not name then
            return
        end
        local frame = StaticPopup_Show("CONFIRM_DELETE_EQUIPMENT_SET", name)
        if frame then
            frame.data = setID
        end
        return 1
    end
end

function addon:EquipSetByIndex(id)
    if InCombatLockdown() or type(id) ~= "number" then
        return
    end

    local ids = C_EquipmentSet.GetEquipmentSetIDs()
    local setID = ids and ids[id]
    if setID and EquipSet then
        EquipSet(setID)
    end
end

function addon:IsHelmShownForSet(name)
    if type(name) == "string" and GetEquipmentSetInfoByName(name) then
        return addon.db.showHelms[name] == 1
    end
end

function addon:IsCloakShownForSet(name)
    if type(name) == "string" and GetEquipmentSetInfoByName(name) then
        return addon.db.showCloaks[name] == 1
    end
end

function addon:ToggleShowHelm(name)
    if type(name) ~= "string" or not GetEquipmentSetInfoByName(name) then
        return
    end

    local show = addon.db.showHelms[name] == 1 and 0 or 1
    addon.db.showHelms[name] = show

    if addon.activeSet == name and not InCombatLockdown() then
        ShowHelm(show == 1)
    end
end

function addon:ToggleShowCloak(name)
    if type(name) ~= "string" or not GetEquipmentSetInfoByName(name) then
        return
    end

    local show = addon.db.showCloaks[name] == 1 and 0 or 1
    addon.db.showCloaks[name] = show

    if addon.activeSet == name and not InCombatLockdown() then
        ShowCloak(show == 1)
    end
end

local needCheck, updateElapsed
local frame = CreateFrame("Frame")
addon.frame = frame
frame:Hide()
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("BANKFRAME_OPENED")
frame:RegisterEvent("BANKFRAME_CLOSED")
frame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
frame:RegisterEvent("EQUIPMENT_SETS_CHANGED")

frame:SetScript("OnEvent", function(self, event, id)
    if event == "ADDON_LOADED" and id == addonName then
		if type(GearManagerExDB) ~= "table" then
			GearManagerExDB = {}
        end

        addon.db = GearManagerExDB

        if type(addon.db.showHelms) ~= "table" then
            addon.db.showHelms = {}
        end

        if type(addon.db.showCloaks) ~= "table" then
            addon.db.showCloaks = {}
        end

        if addon.toolbar then
            if type(addon.db.toolbar) ~= "table" then
                addon.db.toolbar = {numeric = 1}
            end
            addon.toolbar:OnInitialize(addon.db.toolbar)
        end

    elseif event == "BANKFRAME_OPENED" then
        addon.bankOpened = 1
		HideDropDownMenu(1)
    elseif event == "BANKFRAME_CLOSED" then
        addon.bankOpened = nil
		HideDropDownMenu(1)
    elseif event == "PLAYER_ENTERING_WORLD" then
        if addon.db.talentBind then
            local specs = GetNumSpecializations()
            local found
            for i = 1, specs do
                if C_EquipmentSet.GetEquipmentSetForSpec(i) then
                    found = true
                    break
                end
            end
            if not found then
                for spec, name in pairs(addon.db.talentBind) do
                    local setId = C_EquipmentSet.GetEquipmentSetID(name)
                    if setId then
                        C_EquipmentSet.AssignSpecToEquipmentSet(setId, spec)
                        addon:Print(format(L["bound to spec"], name, select(2, GetSpecializationInfo(spec))))
                    end
                end
            end
            addon.db.talentBind = nil
        end

    elseif event == "PLAYER_LOGIN" then
        updateElapsed = 0
        needCheck = "login"
        self:Show()
    elseif event == "PLAYER_EQUIPMENT_CHANGED" then
        needCheck = 1
        self:Show()
    elseif event == "EQUIPMENT_SETS_CHANGED" then
        local name
        for name in pairs(addon.db.showHelms) do
            if not GetEquipmentSetInfoByName(name) then
                addon.db.showHelms[name] = nil
            end
        end

        for name in pairs(addon.db.showCloaks) do
            if not GetEquipmentSetInfoByName(name) then
                addon.db.showCloaks[name] = nil
            end
        end

        UpdateWornSet()
    end
end)

frame:SetScript("OnUpdate", function(self, elapsed)
    updateElapsed = (updateElapsed or 0) + elapsed
    if updateElapsed > 0.2 then
        updateElapsed = 0
        if needCheck then
            UpdateWornSet(needCheck == "login")
            needCheck = nil
        end
        if not needCheck then
            self:Hide()
        end
    end
end)

if GearSetButton_OnEnter then
    hooksecurefunc("GearSetButton_OnEnter", function(self)
        if type(self.name) == "string" and self.name ~= "" and GameTooltipTextLeft1:GetText() == self.name then
            GameTooltip:AddLine(L["tooltip prompt"], 0, 1, 0, 1)
            GameTooltip:Show()
        end
    end)
end

BINDING_HEADER_GEARMANAGEREX_TITLE = addon.name
BINDING_NAME_GEARMANAGEREX_QUICKSTRIP = L["quick strip"]
BINDING_NAME_GEARMANAGEREX_WEARSET1 = L["wear set"].." 1"
BINDING_NAME_GEARMANAGEREX_WEARSET2 = L["wear set"].." 2"
BINDING_NAME_GEARMANAGEREX_WEARSET3 = L["wear set"].." 3"
BINDING_NAME_GEARMANAGEREX_WEARSET4 = L["wear set"].." 4"
BINDING_NAME_GEARMANAGEREX_WEARSET5 = L["wear set"].." 5"
BINDING_NAME_GEARMANAGEREX_WEARSET6 = L["wear set"].." 6"
BINDING_NAME_GEARMANAGEREX_WEARSET7 = L["wear set"].." 7"
BINDING_NAME_GEARMANAGEREX_WEARSET8 = L["wear set"].." 8"
BINDING_NAME_GEARMANAGEREX_WEARSET9 = L["wear set"].." 9"
BINDING_NAME_GEARMANAGEREX_WEARSET10 = L["wear set"].." 10"

function GearManagerEx_Toggle(noCreate)
    if PaperDollFrame.EquipmentManagerPane:IsVisible() then
        ToggleCharacter("PaperDollFrame")
        return
    end
    if not PaperDollFrame:IsVisible() then
        ToggleCharacter("PaperDollFrame");
    end

    if not CharacterFrame.Expanded then CharacterFrame_Expand() end

    RunOnNextFrame(function()
        PaperDollFrame_SetSidebar(PaperDollSidebarTab3, PaperDollSidebarTab3:GetID())
        if not noCreate then
            GearManagerPopupFrame:Show();
            PaperDollFrame.EquipmentManagerPane.selectedSetName = nil;
            PaperDollFrame_ClearIgnoredSlots();
            PaperDollEquipmentManagerPane_Update(true);
            PaperDollFrame_IgnoreSlot(4);
            PaperDollFrame_IgnoreSlot(19);
            StaticPopup_Hide("CONFIRM_SAVE_EQUIPMENT_SET");
            StaticPopup_Hide("CONFIRM_OVERWRITE_EQUIPMENT_SET");
        end
    end)
end

do
    local curr, avail, rev = {}, {}, {}
    local slots = {16, 17}

    local function findLocationsForSlots()
        wipe(avail)
        wipe(rev)
        for _, slot in ipairs(slots) do
            GetInventoryItemsForSlot(slot, avail)
        end
        for loc,v in pairs(avail) do
            local player, bank, bags, void, slot, bag = EquipmentManager_UnpackLocation(loc);
            if bags and slot and bag then
                local link = GetContainerItemLink(bag, slot)
                if link then
                    rev[link] = loc
                end
            end
        end
    end

    local function findInBag()
        for bag = 0, NUM_BAG_SLOTS do
            for slot = 1, GetContainerNumSlots(bag) do
                local link = GetContainerItemLink(bag, slot)
                if link and curr[link] then
                    curr[link] = nil
                    return bag, slot
                end
            end
        end
    end

    local function findAndSwapItem()
        for _, invSlot in ipairs(slots) do
            local link = GetInventoryItemLink("player", invSlot)
            local loc = link and rev[link]
            if loc then
                local player, bank, bags, void, slot, bag = EquipmentManager_UnpackLocation(loc);
                if bags and bag and slot then
                    if GetContainerItemLink(bag, slot) == nil then
                        local cbag, cslot = findInBag()
                        if cbag and cslot then
                            PickupContainerItem(cbag, cslot)
                            PickupContainerItem(bag, slot)
                            break
                        end
                    end
                end
            end
        end
    end

    CoreOnEvent("EQUIPMENT_SWAP_FINISHED", function(event, success)
        if not success then return end
        wipe(curr)
        for _, slot in ipairs(slots) do
            curr[GetInventoryItemLink("player", slot) or ""] = true
        end
        findLocationsForSlots()
        CoreScheduleTimer(false, 0.1, findAndSwapItem)
    end)
end