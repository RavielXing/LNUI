





local _, addon = ...
local MerchantOverlay = {}
addon.MerchantOverlay = MerchantOverlay


local DEFAULT_MERCHANT_PAGE_SIZE = 10
local MAX_MERCHANT_OVERLAY_SCAN = 200

local trackedButtons = setmetatable({}, { __mode = "k" })


local sessionCache = {}


local waitingForMarketData = false
local initialized = false
local updateScheduled = false
local marketFallbackTimer = nil

local function ClearSessionCache()
    wipe(sessionCache)
end

local function CancelMarketFallbackTimer()
    if marketFallbackTimer then
        marketFallbackTimer:Cancel()
        marketFallbackTimer = nil
    end
end

local function IsSecretValue(value)
    return type(issecretvalue) == "function" and issecretvalue(value)
end

local function CanAccessAllValues(...)
    if type(canaccessallvalues) == "function" then
        return canaccessallvalues(...)
    end

    for i = 1, select("#", ...) do
        if IsSecretValue(select(i, ...)) then
            return false
        end
    end

    return true
end

local function IsSafeValue(value)
    if IsSecretValue(value) then return false end
    if not CanAccessAllValues(value) then return false end
    return value ~= nil
end

local function IsSafeLookupKey(value)
    return IsSafeValue(value)
end

local function IsSafeAnchor(frame)
    return IsSafeValue(frame)
end

local function GetMerchantPageSize()
    local pageSize = _G.MERCHANT_ITEMS_PER_PAGE
    if IsSecretValue(pageSize) or type(pageSize) ~= "number" or pageSize < 1 then
        return DEFAULT_MERCHANT_PAGE_SIZE
    end

    pageSize = math.floor(pageSize)

    return math.min(pageSize, MAX_MERCHANT_OVERLAY_SCAN)
end

local function HideButtonOverlay(button)
    local overlay = button and trackedButtons[button]
    if not overlay then
        return
    end

    overlay.hcShadow:Hide()
    overlay.hcIcon:Hide()
    overlay.checkShadow:Hide()
    overlay.checkmark:Hide()
    overlay.frame:Hide()
end

local function GetLookupKey(button, displayIndex, numItems)
    local itemID

    if displayIndex and displayIndex > 0 and displayIndex <= numItems and type(GetMerchantItemID) == "function" then
        itemID = GetMerchantItemID(displayIndex)
    end

    if type(itemID) == "number" and IsSafeLookupKey(itemID) then
        return itemID
    end

    local link = button and button.link
    if IsSafeLookupKey(link) then
        local linkType = type(link)
        if linkType == "string" or linkType == "number" then
            return link
        end
    end

    return nil
end


function MerchantOverlay:GetOverlay(button)
    local overlay = trackedButtons[button]
    if overlay then
        return overlay
    end

    local frame = addon.CreateItemButtonOverlayFrame("HousingCodexMerchantItemButtonOverlayTemplate")

    
    local hcIcon, hcShadow = addon.SetupIconWithShadow(frame.HCIcon, frame.HCShadow)

    
    local checkmark, checkShadow = addon.SetupOwnedCheckmark(frame.Checkmark, frame.CheckShadow)

    overlay = {
        frame = frame,
        hcIcon = hcIcon,
        hcShadow = hcShadow,
        checkmark = checkmark,
        checkShadow = checkShadow,
    }
    trackedButtons[button] = overlay

    return overlay
end

function MerchantOverlay:ScheduleUpdateMerchantButtons()
    if updateScheduled then
        return
    end

    updateScheduled = true
    C_Timer.After(0, function()
        updateScheduled = false
        self:UpdateMerchantButtons()
    end)
end


function MerchantOverlay:UpdateMerchantButtons()
    if not addon.IsFrameShown(MerchantFrame) then
        self:HideAllOverlays()
        return
    end

    if MerchantFrame.selectedTab and MerchantFrame.selectedTab ~= 1 then
        self:HideAllOverlays()
        return
    end

    if not addon.db or not addon.db.settings then
        self:HideAllOverlays()
        return
    end

    if not C_HousingCatalog or not C_HousingCatalog.GetCatalogEntryInfoByItem then
        self:HideAllOverlays()
        return
    end

    local showDecorIcon = addon.db.settings.showVendorDecorIndicators
    local showOwnedCheckmark = addon.db.settings.showVendorOwnedCheckmark

    
    if not showDecorIcon and not showOwnedCheckmark then
        self:HideAllOverlays()
        return
    end

    self:HideAllOverlays()

    local pageSize = GetMerchantPageSize()
    
    
    local numItems = 0
    if type(GetMerchantNumItems) == "function" then
        numItems = GetMerchantNumItems()
    end
    if IsSecretValue(numItems) or type(numItems) ~= "number" or numItems <= 0 then
        return
    end

    local currentPage = MerchantFrame.page
    if IsSecretValue(currentPage) or type(currentPage) ~= "number" or currentPage < 1 then
        currentPage = 1
    end

    local pageOffset = (currentPage - 1) * pageSize
    local remainingItems = math.max(0, numItems - pageOffset)
    local scanCount = math.min(pageSize, remainingItems, MAX_MERCHANT_OVERLAY_SCAN)

    for i = 1, scanCount do
        local button = _G["MerchantItem"..i.."ItemButton"]
        if addon.IsFrameShown(button) then
            local buttonID = button:GetID()
            local displayIndex
            if not IsSecretValue(buttonID) and type(buttonID) == "number" and buttonID > 0 and buttonID <= numItems then
                displayIndex = buttonID
            else
                displayIndex = pageOffset + i
            end

            local lookupKey = GetLookupKey(button, displayIndex, numItems)

            
            local catalogInfo
            if lookupKey then
                local cached = sessionCache[lookupKey]
                if cached == nil then
                    catalogInfo = C_HousingCatalog.GetCatalogEntryInfoByItem(lookupKey)
                    sessionCache[lookupKey] = catalogInfo or false
                elseif cached then
                    catalogInfo = cached
                end
            end

            local isDecor = catalogInfo ~= nil
            if isDecor and catalogInfo.recordID and not addon:ShouldDisplayDecor(catalogInfo.recordID) then
                isDecor = false
            end
            local isOwned = isDecor and addon.IsDecorOwned(catalogInfo)
            local showDecor = isDecor and showDecorIcon
            local showCheckmark = isOwned and showOwnedCheckmark
            if (showDecor or showCheckmark) and IsSafeAnchor(button) then
                local overlay = self:GetOverlay(button)
                overlay.frame:ClearAllPoints()
                overlay.frame:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0)
                overlay.hcShadow:SetShown(showDecor)
                overlay.hcIcon:SetShown(showDecor)
                overlay.checkShadow:SetShown(showCheckmark)
                overlay.checkmark:SetShown(showCheckmark)
                overlay.frame:Show()
            end
        end
    end
end


function MerchantOverlay:HideAllOverlays()
    for button in pairs(trackedButtons) do
        HideButtonOverlay(button)
    end
end


function MerchantOverlay:HookMerchantFrame()
    if type(MerchantFrame_UpdateMerchantInfo) == "function" then
        hooksecurefunc("MerchantFrame_UpdateMerchantInfo", function()
            self:ScheduleUpdateMerchantButtons()
        end)
    end
    addon:Debug("MerchantOverlay: Hooked MerchantFrame_UpdateMerchantInfo")
end


function MerchantOverlay:Initialize()
    if initialized then return end
    initialized = true

    self:HookMerchantFrame()

    
    self.eventFrame = CreateFrame("Frame")
    self.eventFrame:RegisterEvent("MERCHANT_CLOSED")
    self.eventFrame:RegisterEvent("MERCHANT_SHOW")
    self.eventFrame:RegisterEvent("HOUSING_MARKET_AVAILABILITY_UPDATED")
    self.eventFrame:SetScript("OnEvent", function(_, event)
        if event == "MERCHANT_SHOW" then
            CancelMarketFallbackTimer()
            
            if C_HousingCatalog and C_HousingCatalog.RequestHousingMarketInfoRefresh then
                C_HousingCatalog.RequestHousingMarketInfoRefresh()
            end
            waitingForMarketData = true
            
            marketFallbackTimer = C_Timer.NewTimer(0.5, function()
                marketFallbackTimer = nil
                if waitingForMarketData and addon.IsFrameShown(MerchantFrame) then
                    waitingForMarketData = false
                    ClearSessionCache()
                    self:ScheduleUpdateMerchantButtons()
                end
            end)
        elseif event == "HOUSING_MARKET_AVAILABILITY_UPDATED" then
            
            waitingForMarketData = false
            CancelMarketFallbackTimer()
            if addon.IsFrameShown(MerchantFrame) then
                ClearSessionCache()
                self:ScheduleUpdateMerchantButtons()
            end
        elseif event == "MERCHANT_CLOSED" then
            waitingForMarketData = false
            CancelMarketFallbackTimer()
            ClearSessionCache()
            self:HideAllOverlays()
        end
    end)

    
    addon:RegisterInternalEvent("RECORD_OWNERSHIP_UPDATED", function(recordID, collectionStateChanged)
        if not collectionStateChanged then return end
        if not addon.IsFrameShown(MerchantFrame) then return end
        
        ClearSessionCache()
        self:ScheduleUpdateMerchantButtons()
    end)

    addon:Debug("MerchantOverlay initialized")
end


addon:RegisterInternalEvent("DATA_LOADED", function()
    MerchantOverlay:Initialize()
    
    
    ClearSessionCache()
    MerchantOverlay:ScheduleUpdateMerchantButtons()
end)

addon:RegisterInternalEvent(addon.Events.DECOR_VISIBILITY_CHANGED, function()
    ClearSessionCache()
    MerchantOverlay:ScheduleUpdateMerchantButtons()
end)
