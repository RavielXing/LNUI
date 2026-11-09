local GetItemInfo = GetItemInfo or C_Item.GetItemInfo



local _, addon = ...
local L = addon.L

local InCombatLockdown = InCombatLockdown
local GetItemCount = (C_Item and C_Item.GetItemCount) or GetItemCount
local GetItemName = C_Item and C_Item.GetItemNameByID or GetItemInfo
local GetItemIcon = C_Item and C_Item.GetItemIconByID or GetItemInfo

local function noop() end

local function GetCount(counts, id)
    if counts then
        return counts[id] or 0
    end
    return GetItemCount(id) or 0
end

local function ItemName(id)
    local name = GetItemName and GetItemName(id)
    if not name and GetItemInfo then
        name = GetItemInfo(id)
    end
    return name or ("item:" .. id)
end

local function CurrentItem(btn)
    local list = btn.availableItems
    return list and list[btn.index] or nil
end

local function IndexOfItem(list, itemID)
    for i, item in ipairs(list) do
        if item.main == itemID then
            return i
        end
    end
end

local function RefreshAvailable(btn, counts)
    if counts then
        btn._lastCounts = counts
    end
    local newList = {}
    for _, item in ipairs(btn.wheelItems) do
        item.hasMain = GetCount(counts, item.main) > 0
        item.hasAlt = item.alt and GetCount(counts, item.alt) > 0 or false
        if item.hasMain or item.hasAlt then
            tinsert(newList, item)
        end
    end
    btn.availableItems = newList
    if #newList == 0 then
        btn:Hide()
        return false
    end

    local selected = btn.selectedId and IndexOfItem(newList, btn.selectedId)
    if selected then
        btn.index = selected
    elseif btn.selectedId or not btn.index or btn.index > #newList then
        btn.index = 1
    end

    if not btn:IsShown() then
        btn:Show()
    end
    return true
end

local function UpdateCountText(btn, count)
    if not btn.icon.countText then
        btn.icon.countText = btn.icon:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        btn.icon.countText:SetPoint("BOTTOMRIGHT", btn.icon, "BOTTOMRIGHT", -1, 1)
        btn.icon.countText:SetJustifyH("RIGHT")
        btn.icon.countText:SetFont(STANDARD_TEXT_FONT, 15, "OUTLINE")
        btn.icon.countText:SetTextColor(0, 1, 0, 1)
    end
    if count and count > 0 then
        btn.icon.countText:SetText(count)
        btn.icon.countText:Show()
    else
        btn.icon.countText:Hide()
    end
end

local function UpdateCurrentItem(btn)
    local item = CurrentItem(btn)
    if not item then
        return
    end

    local leftId = item.hasMain and item.main or item.alt
    local rightId = item.hasAlt and item.alt or item.main

    local icon = GetItemIcon and GetItemIcon(leftId)
    if icon then
        btn.icon:SetIcon(icon)
    end

    if not InCombatLockdown() then
        btn:SetAttribute("type", "item")
        btn:SetAttribute("item", "item:" .. leftId)
        if btn.wheel.dual then
            btn:SetAttribute("type2", "item")
            btn:SetAttribute("item2", "item:" .. rightId)
        end
    end

    btn.currentName = ItemName(leftId)

    if btn.wheel.OnUpdate then
        btn.wheel.OnUpdate(btn, item.entry, leftId, rightId)
    end

    local count
    if btn._lastCounts then
        count = btn._lastCounts[leftId] or 0
    else
        count = GetItemCount(leftId) or 0
    end
    UpdateCountText(btn, count)

    btn:UpdateTooltip()
end

local function CycleButton(btn, delta)
    local list = btn.availableItems
    if not list or #list <= 1 then
        return
    end
    btn.index = btn.index - delta
    if btn.index < 1 then
        btn.index = #list
    elseif btn.index > #list then
        btn.index = 1
    end
    btn.selectedId = list[btn.index].main
    addon:SaveData("specdb", btn.key, btn.selectedId)
    UpdateCurrentItem(btn)
end

local function RefreshNames(btn)
    local item = CurrentItem(btn)
    if not item then
        return
    end
    local leftId = item.hasMain and item.main or item.alt
    local rightId = item.hasAlt and item.alt or item.main
    btn.currentName = ItemName(leftId)
    if btn.wheel.OnUpdate then
        btn.wheel.OnUpdate(btn, item.entry, leftId, rightId)
    end
end

local createdButtons = {}
local itemEventFrame = CreateFrame("Frame")
itemEventFrame:RegisterEvent("GET_ITEM_INFO_RECEIVED")
itemEventFrame:SetScript("OnEvent", function(self, event, id)
    for _, btn in ipairs(createdButtons) do
        local item = CurrentItem(btn)
        if item and (item.main == id or item.alt == id) then
            UpdateCurrentItem(btn)
        end
    end
end)

local function Button_OnMouseWheel(self, delta)
    if InCombatLockdown() then
        return
    end
    CycleButton(self, delta)
end

local function Button_OnTooltipText(self, tooltip)
    RefreshNames(self)
    if self.currentName then
        tooltip:AddLine(self.currentName, 1, 1, 1, 1)
    end
    self.wheel.OnClickTooltip(self, tooltip)
    tooltip:AddLine(L["mouse wheel choose"] .. self.title, 1, 1, 1, 1)
    if self.wheel.OnTooltip then
        self.wheel.OnTooltip(self, tooltip)
    end
end

local function Button_OnTalentSwitch(self)
    local saved = addon:LoadData("specdb", self.key)
    self.selectedId = type(saved) == "number" and saved or nil
    if not self.selectedId then
        self.index = 1
    end
    if InCombatLockdown() then
        return
    end
    if RefreshAvailable(self, self._lastCounts) then
        UpdateCurrentItem(self)
    end
end

local function Button_OnEnable(self)
    if InCombatLockdown() then
        return
    end
    local scan = addon.ConsumableScan
    if scan then
        if next(scan.counts) then
            RefreshAvailable(self, scan.counts)
            UpdateCurrentItem(self)
        end
        scan:RequestScan()
    else
        RefreshAvailable(self)
        UpdateCurrentItem(self)
    end
end

function addon.CreateItemWheelButton(key, title, cfg)
    local btn
    if cfg.dual then
        btn = addon:CreateActionButton(key, title, nil, nil, "DUAL", "ITEM")
    else
        btn = addon:CreateActionButton(key, title, nil, nil, "ITEM")
    end
    if not btn then
        return nil
    end

    btn.wheel = cfg
    btn.wheelItems = {}
    for i, entry in ipairs(cfg.entries) do
        local main, alt = cfg.Ids(entry)
        btn.wheelItems[i] = { entry = entry, main = main, alt = alt }
    end
    btn.availableItems = {}
    btn.index = 1

    if cfg.dual then
        btn:SetFlyProtect("type", "item", "type2", "item")
        btn:SetAttribute("type", "item")
        btn:SetAttribute("type2", "item")
    else
        btn:SetFlyProtect("type", "item")
        btn:SetAttribute("type", "item")
    end

    btn:SetScript("OnMouseWheel", Button_OnMouseWheel)

    btn.OnTooltipLeftText = noop
    if cfg.dual then
        btn.OnTooltipRightText = noop
    end
    btn.OnTooltipText = Button_OnTooltipText
    btn.OnTalentSwitch = Button_OnTalentSwitch
    btn.OnEnable = Button_OnEnable

    for _, item in ipairs(btn.wheelItems) do
        if C_Item and C_Item.RequestLoadItemDataByID then
            C_Item.RequestLoadItemDataByID(item.main)
            if item.alt then
                C_Item.RequestLoadItemDataByID(item.alt)
            end
        end
    end

    local scan = addon.ConsumableScan
    if scan then
        local ids = {}
        for _, item in ipairs(btn.wheelItems) do
            tinsert(ids, item.main)
            if item.alt then
                tinsert(ids, item.alt)
            end
        end
        scan:AddItems(ids)
        scan:AddCallback(function(counts)
            if not btn or btn:GetAttribute("disabled") then
                return
            end
            if RefreshAvailable(btn, counts) then
                if not CurrentItem(btn) then
                    btn.index = 1
                end
                UpdateCurrentItem(btn)
            end
        end)
    end

    RefreshAvailable(btn)
    UpdateCurrentItem(btn)
    tinsert(createdButtons, btn)
    return btn
end
