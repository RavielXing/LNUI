CanIMogIt.eventFrame = CreateFrame("Frame", nil, UIParent, BackdropTemplateMixin and "BackdropTemplate");
CanIMogIt.eventFrame:SetPoint("BOTTOMLEFT", UIParent, "TOPLEFT", 0, 0);
CanIMogIt.eventFrame:SetSize(1, 1);

local EVENTS = {
    "ADDON_LOADED",
    "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED",
    "AUCTION_HOUSE_NEW_RESULTS_RECEIVED",
    "AUCTION_HOUSE_SHOW",
    "BAG_CONTAINER_UPDATE",
    "BAG_NEW_ITEMS_UPDATED",
    "BAG_SLOT_FLAGS_UPDATED",
    "BAG_UPDATE_DELAYED",
    "BANK_BAG_SLOT_FLAGS_UPDATED",
    "BANKFRAME_OPENED",
    "BLACK_MARKET_CLOSE",
    "BLACK_MARKET_ITEM_UPDATE",
    "BLACK_MARKET_OPEN",
    "CHAT_MSG_LOOT",
    "GARRISON_HIDE_LANDING_PAGE",
    "GET_ITEM_INFO_RECEIVED",
    "GUILDBANKBAGSLOTS_CHANGED",
    "HOUSE_DECOR_ADDED_TO_CHEST",
    "ITEM_LOCK_CHANGED",
    "LOADING_SCREEN_DISABLED",
    "LOADING_SCREEN_ENABLED",
    "LOOT_OPENED",
    "MERCHANT_SHOW",
    "NEW_MOUNT_ADDED",
    "NEW_TOY_ADDED",
    "PET_JOURNAL_LIST_UPDATE",
    "PLAYER_LOGIN",
    "PLAYER_SPECIALIZATION_CHANGED",
    "PLAYERBANKSLOTS_CHANGED",
    "QUEST_ACCEPTED",
    "START_LOOT_ROLL",
    "TRADE_SKILL_LIST_UPDATE",
    "TRADE_SKILL_SHOW",
    "TRANSMOG_COLLECTION_SOURCE_ADDED",
    "TRANSMOG_COLLECTION_SOURCE_REMOVED",
    "TRANSMOG_COLLECTION_UPDATED",
    "TRANSMOG_SEARCH_UPDATED",
    "UNIT_INVENTORY_CHANGED",
}

for i, event in pairs(EVENTS) do
    CanIMogIt.eventFrame:RegisterEvent(event);
end

CanIMogIt.Events = {}
CanIMogIt.EventsList = EVENTS

for i, event in pairs(EVENTS) do
    CanIMogIt.Events[event] = true
end

local ifNotBusyLimit = .008
local ifNotBusyEvents = {}

local loadingScreenEnabled = true
local loadingScreenEvents = {
    ["PLAYER_LOGIN"] = true,
    ["ADDON_LOADED"] = true,
}

local function RunIfNotBusy(func, ...)
    local args = {...}
    table.insert(ifNotBusyEvents, {func, args})
end

local function RunIfNotBusyEvents()
    if #ifNotBusyEvents == 0 or loadingScreenEnabled then
        return
    end
    local startTime = GetTimePreciseSec()
    while #ifNotBusyEvents > 0 do
        local currentTime = GetTimePreciseSec()
        if currentTime - startTime > ifNotBusyLimit then
            break
        end
        local eventData = ifNotBusyEvents[1]
        table.remove(ifNotBusyEvents, 1)
        local func, args = eventData[1], eventData[2]
        func(unpack(args))
    end
end

CanIMogIt.eventFrame:SetScript("OnUpdate", RunIfNotBusyEvents)
CanIMogIt.eventFrame:Show();

CanIMogIt.eventFrame.eventFunctions = {}

CanIMogIt.eventFrame.smartEventFunctions = {}

function CanIMogIt.eventFrame:AddSmartEvent(func, events)
    for i, event in ipairs(events) do
        if not CanIMogIt.eventFrame.smartEventFunctions[event] then
            CanIMogIt.eventFrame.smartEventFunctions[event] = {}
        end
        table.insert(CanIMogIt.eventFrame.smartEventFunctions[event], func)
    end
end

local function RunSmartEvent(event, ...)
    for i, func in ipairs(CanIMogIt.eventFrame.smartEventFunctions[event]) do
        RunIfNotBusy(func, event, ...)
    end
end

local function SmartEventHook(self, event, ...)
    if event == "LOADING_SCREEN_ENABLED" then
        loadingScreenEnabled = true
    elseif event == "LOADING_SCREEN_DISABLED" then
        loadingScreenEnabled = false
    end

    if loadingScreenEvents[event] then
        RunSmartEvent(event, ...)
        return
    end

    if loadingScreenEnabled then
        return
    end

    if CanIMogIt.eventFrame.smartEventFunctions[event] then
        RunSmartEvent(event, ...)
    end
end
CanIMogIt.eventFrame:SetScript("OnEvent", SmartEventHook);

function CanIMogIt.frame.AddonLoaded(event, addonName)
    if event == "ADDON_LOADED" and addonName == "CanIMogIt" then
        CanIMogIt.frame.Init()
    end
end
CanIMogIt.eventFrame:AddSmartEvent(CanIMogIt.frame.AddonLoaded, {"ADDON_LOADED"})

local transmogEvents = {
    ["TRANSMOG_COLLECTION_SOURCE_ADDED"] = true,
    ["TRANSMOG_COLLECTION_SOURCE_REMOVED"] = true,
    ["TRANSMOG_COLLECTION_UPDATED"] = true,
}

local function TransmogCollectionUpdated(event, ...)
    if transmogEvents[event] then
        CanIMogIt:ResetCache()
    end
end

CanIMogIt.eventFrame:AddSmartEvent(TransmogCollectionUpdated, {"TRANSMOG_COLLECTION_SOURCE_ADDED", "TRANSMOG_COLLECTION_SOURCE_REMOVED", "TRANSMOG_COLLECTION_UPDATED"})
