local ADDON_NAME, addon = ...

local CONTENT_TRACKING_TYPE = Enum and Enum.ContentTrackingType
local CONTENT_TRACKING_ERROR = Enum and Enum.ContentTrackingError
local CONTENT_TRACKING_STOP_TYPE = Enum and Enum.ContentTrackingStopType

HousingCodex = addon

addon.version = C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version") or "unknown"

addon.L = {}

addon.dataLoaded = false
addon.dataLoadFailed = false
addon.decorRecords = {}

addon.CONSTANTS = {
    ISSUES_URL = "https://github.com/Daeveren/HousingCodexLive/issues",

    GRID_OUTER_PAD = 6,
    GRID_CELL_GAP = 4,
    DEFAULT_TILE_SIZE = 168,
    MIN_TILE_SIZE = 64,
    MAX_TILE_SIZE = 350,

    DEFAULT_FRAME_WIDTH = 912,
    DEFAULT_FRAME_HEIGHT = 800,
    MIN_FRAME_WIDTH = 400,
    MIN_FRAME_HEIGHT = 400,
    PREVIEW_DEFAULT_WIDTH = 500,

    SIDEBAR_WIDTH = 167,
    HEADER_HEIGHT = 32,

    HTAB_ICON_SIZE = 18,
    HTAB_HEIGHT = 26,
    HTAB_GAP = 4,
    HTAB_PADDING_X = 10,

    CATEGORY_BUTTON_HEIGHT = 32,
    CATEGORY_ICON_SIZE = 20,
    CATEGORY_PADDING = 8,
    CATEGORY_ICON_SELECTED_TINT = { 1, 0.82, 0.35 },
    CATEGORY_ICON_SELECTED_ALPHA = 1,
    CATEGORY_ICON_UNSELECTED_ALPHA = 0.8,

    ICON_CROP_COORDS = { 0.08, 0.92, 0.08, 0.92 },

    WISHLIST_STAR_SIZE_GRID = 20,
    WISHLIST_STAR_SIZE_PREVIEW = 24,
    WISHLIST_STAR_SIZE_HIERARCHY = 14,

    TILE_ICON_INSETS = { LEFT = 6, TOP = 6, RIGHT = 6, BOTTOM = 20 },

    TILE_SELECTION_GLOW = {
        TEXTURE = "Interface\\AddOns\\HousingCodex\\Media\\TileSelectionGlow",
        ALPHA = 0.25,
        INSET = 3,
        SUBLEVEL = -1,
    },

    HIERARCHY_PADDING = 8,
    HIERARCHY_ROW_HEIGHT = 26,
    HIERARCHY_HEADER_HEIGHT = 32,
    HIERARCHY_PANEL_WIDTH = 198,
    SELECTION_BORDER_WIDTH = 3,
    EXPAND_CHEVRON = {
        SIZE = 12,
        LEFT = 8,
        ATLAS_COLLAPSED = "friendslist-categorybutton-arrow-right",
        ATLAS_EXPANDED = "friendslist-categorybutton-arrow-down",
    },
    SOURCE_ROW_BASE_HEIGHT = 32,
    DECOR_ROW_HEIGHT = 24,
    ITEM_SEARCH_MATCH = {
        ATLAS = "common-icon-forwardarrow",
        SIZE = 20,
        GUTTER = 24,
        COLOR = { 64 / 255, 1, 64 / 255, 1 },
    },
    SEARCH_MATCH_HIGHLIGHT = "|cFFFFA040",

    COLORS = {
        GOLD = { 1, 0.82, 0, 1 },
        GOLD_DIM = { 0.8, 0.66, 0, 1 },
        TITLE = { 0.9, 0.85, 0.5, 1 },
        TITLEBAR_BG = { 0.08, 0.08, 0.1, 0.95 },
        SIDEBAR_BG = { 0.05, 0.05, 0.08, 0.9 },
        CONTENT_BG = { 0, 0, 0, 0.8 },
        TAB_NORMAL = { 0.1, 0.1, 0.12, 0.8 },
        TAB_HOVER = { 0.15, 0.15, 0.17, 0.9 },
        TAB_SELECTED = { 0.12, 0.12, 0.14, 1 },
        TAB_TEXT_INACTIVE = { 0.56, 0.56, 0.56, 1 },
        TAB_ICON_ALPHA_INACTIVE = 0.75,
        TEXT_PRIMARY = { 1, 1, 1, 1 },
        TEXT_SECONDARY = { 0.9, 0.9, 0.9, 1 },
        TEXT_TERTIARY = { 0.7, 0.7, 0.7, 1 },
        TEXT_DISABLED = { 0.5, 0.5, 0.5, 1 },
        WARNING_ORANGE = { 0.8, 0.4, 0.19, 1 },
        BORDER = { 0.3, 0.3, 0.3, 1 },

        PROGRESS_COMPLETE = { 0.2, 1, 0.2, 1 },
        PROGRESS_NEAR_COMPLETE = { 0.6, 0.9, 0.1, 1 },
        PROGRESS_MID = { 0.75, 0.65, 0.35, 1 },
        PROGRESS_LOW_DIM = { 0.6, 0.6, 0.6, 1 },

        PANEL_NORMAL = { 0.14, 0.14, 0.16, 0.9 },
        PANEL_HOVER = { 0.19, 0.19, 0.21, 1 },
        PANEL_NORMAL_ALT = { 0.12, 0.12, 0.14, 0.95 },
        PANEL_HOVER_ALT = { 0.16, 0.16, 0.18, 1 },

        ROW_BG = { 0.08, 0.08, 0.10, 0.9 },
        ROW_BG_SOLID = { 0.08, 0.08, 0.10, 1 },

        SOURCE_NAME_GOLD = { 0.92, 0.76, 0, 1 },

        ROW_SELECTED = { 0.20, 0.20, 0.22, 1 },
    },

    TRACKING_TYPE_DECOR = CONTENT_TRACKING_TYPE and CONTENT_TRACKING_TYPE.Decor,
    TRACKING_TYPE_ACHIEVEMENT = CONTENT_TRACKING_TYPE and CONTENT_TRACKING_TYPE.Achievement,
    TRACKING_ERROR_MAX = CONTENT_TRACKING_ERROR and CONTENT_TRACKING_ERROR.MaxTracked,
    TRACKING_ERROR_UNTRACKABLE = CONTENT_TRACKING_ERROR and CONTENT_TRACKING_ERROR.Untrackable,
    TRACKING_ERROR_ALREADY_TRACKED = CONTENT_TRACKING_ERROR and CONTENT_TRACKING_ERROR.AlreadyTracked,
    TRACKING_STOP_MANUAL = CONTENT_TRACKING_STOP_TYPE and CONTENT_TRACKING_STOP_TYPE.Manual,
    WAYPOINT_MATCH_EPSILON = 0.0001,
    WAYPOINT_OWNER_GENERIC = "generic",
    WAYPOINT_OWNER_TREASURE_HUNT = "treasure-hunt",
    WAYPOINT_OWNER_VENDOR_TRACKING = "vendor-tracking",
    VENDOR_CURRENCY_GOLD_KEY = "__gold",
    PVP_ACHIEVEMENT_CATEGORY_ID = 95,

    HOUSING_SIZE_KEYS = {
        [0] = nil,
        [65] = "SIZE_TINY",
        [66] = "SIZE_SMALL",
        [67] = "SIZE_MEDIUM",
        [68] = "SIZE_LARGE",
        [69] = "SIZE_HUGE",
    },

    CUSTOM_SORT_THRESHOLD = 100,
    SORT_NATIVE_NEWEST = 0,
    SORT_NATIVE_ALPHA = 1,
    SORT_NATIVE_COLLECTED = 2,
    SORT_NATIVE_EXPANSION = 3,
    SORT_NATIVE_BUDGET = 4,
    SORT_CLIENT_SIZE = 100,
    SORT_CLIENT_QUANTITY = 101,
    SORT_CLIENT_PLACED = 102,

    DECOR_ENTRY_TYPE = Enum.HousingCatalogEntryType and Enum.HousingCatalogEntryType.Decor or 1,
    ROOM_ENTRY_TYPE = Enum.HousingCatalogEntryType and Enum.HousingCatalogEntryType.Room or 2,

    BUILTIN_ALL_CATEGORY_ID = Constants.HousingCatalogConsts.HOUSING_CATALOG_ALL_CATEGORY_ID,

    CAMERA = {
        TRANSITION_IMMEDIATE = CAMERA_TRANSITION_TYPE_IMMEDIATE or 1,
        MODIFICATION_DISCARD = CAMERA_MODIFICATION_TYPE_DISCARD or 1,
        MODIFICATION_MAINTAIN = CAMERA_MODIFICATION_TYPE_MAINTAIN or 1,
        ORBIT_MOUSE_YAW = ORBIT_CAMERA_MOUSE_MODE_YAW_ROTATION or 1,
        ORBIT_MOUSE_PITCH = ORBIT_CAMERA_MOUSE_MODE_PITCH_ROTATION or 2,
        ORBIT_MOUSE_ZOOM = ORBIT_CAMERA_MOUSE_MODE_ZOOM or 6,
        ORBIT_MOUSE_PAN_HORIZONTAL = ORBIT_CAMERA_MOUSE_PAN_HORIZONTAL or 7,
        ORBIT_MOUSE_PAN_VERTICAL = ORBIT_CAMERA_MOUSE_PAN_VERTICAL or 8,
        PREVIEW_MIN_ZOOM_SCALE = 0.5,
        ROTATION_SPEED = 0.5,
        ZOOM_STEP = 0.02,
    },

    SCENE_PRESETS = {
        [0]  = Enum.HousingCatalogEntryModelScenePresets.DecorDefault,
        [65] = Enum.HousingCatalogEntryModelScenePresets.DecorTiny,
        [66] = Enum.HousingCatalogEntryModelScenePresets.DecorSmall,
        [67] = Enum.HousingCatalogEntryModelScenePresets.DecorMedium,
        [68] = Enum.HousingCatalogEntryModelScenePresets.DecorLarge,
        [69] = Enum.HousingCatalogEntryModelScenePresets.DecorHuge,
    },
    DEFAULT_SCENE_ID = Enum.HousingCatalogEntryModelScenePresets.DecorDefault,
    MODEL_SCENE_ID = 1317,
    HOVER_PREVIEW_SIZE = 240,

    TOGGLE_BUTTON_BACKDROP = {
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 10,
        insets = { left = 2, right = 2, top = 2, bottom = 2 }
    },

    POPUP_BACKDROP = {
        bgFile = "Interface/Tooltips/UI-Tooltip-Background",
        edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
        edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 }
    },

    SOURCE_PREFIX_COLOR = "|cffeac100",
    COLOR_RESET = "|r",

    ACTION_BUTTON = {
        MIN_WIDTH = 50,
        PADDING_H = 12,
        HEIGHT = 20,
        SPACING = 4,
        COLOR_NORMAL = { 0.15, 0.15, 0.18, 0.9 },
        COLOR_HOVER = { 0.2, 0.2, 0.24, 1 },
        COLOR_ACTIVE = { 0.25, 0.22, 0.1, 1 },
        COLOR_TEXT_NORMAL = { 0.7, 0.7, 0.7, 1 },
        COLOR_TEXT_ACTIVE = { 1, 0.82, 0, 1 },
        COLOR_BORDER_NORMAL = { 0.3, 0.3, 0.3, 1 },
        COLOR_BORDER_ACTIVE = { 0.6, 0.5, 0.1, 1 },
    },

    SOURCE_LABEL_KEYS = {
        ALL_DECOR = "PROGRESS_SOURCE_ALL",
        VENDORS = "PROGRESS_SOURCE_VENDORS",
        PROMOTIONAL = "PROGRESS_SOURCE_PROMOTIONAL",
        QUESTS = "PROGRESS_SOURCE_QUESTS",
        RENOWN = "PROGRESS_SOURCE_RENOWN",
        ACHIEVEMENTS = "PROGRESS_SOURCE_ACHIEVEMENTS",
        DROPS = "PROGRESS_SOURCE_DROPS",
        PROFESSIONS = "PROGRESS_SOURCE_PROFESSIONS",
        PVP = "PROGRESS_SOURCE_PVP",
    },

    EXPANSION_ORDER = {
        ["EXPANSION_CLASSIC"] = 1,
        ["EXPANSION_TBC"] = 2,
        ["EXPANSION_WRATH"] = 3,
        ["EXPANSION_CATA"] = 4,
        ["EXPANSION_MOP"] = 5,
        ["EXPANSION_WOD"] = 6,
        ["EXPANSION_LEGION"] = 7,
        ["EXPANSION_BFA"] = 8,
        ["EXPANSION_SL"] = 9,
        ["EXPANSION_DF"] = 10,
        ["EXPANSION_TWW"] = 11,
        ["EXPANSION_MIDNIGHT"] = 12,
    },

    TIMER = {
        INPUT_DEBOUNCE = 0.15,
        SEARCH_DEBOUNCE = 0.2,
        OWNERSHIP_REFRESH_DEBOUNCE = 0.1,
        STANDING_REFRESH_DEBOUNCE = 0.1,
        QUEST_REFRESH_DEBOUNCE = 0.1,
        NPC_NAME_RETRIES = { 0.25, 1, 3 },
        STORAGE_UPDATE_DEBOUNCE = 0.5,
        HISTORY_DEBOUNCE = 2.0,
        BUDGET_CAPTURE_DEBOUNCE = 0.05,
        BUDGET_CAPTURE_RETRY_SHORT = 0.25,
        BUDGET_CAPTURE_RETRY_LONG = 1.0,
        BUDGET_CURRENT_HOUSE_INFO_TIMEOUT = 1.0,
        BUDGET_OWNED_LIST_RETRY_DELAY = 1.0,
        BUDGET_OWNED_LIST_MAX_RETRIES = 2,
        BUDGET_OWNED_LIST_FALLBACK_DELAY = 10.0,
        ITEM_LINK_LOAD_TIMEOUT = 2.0,
        ITEM_COST_NAME_REFRESH_DEBOUNCE = 0.1,
        LIMITED_EVENTS_CHECK_DELAY = 2.0,
        LIMITED_EVENTS_LOGIN_RETRY = 10.0,
        LIMITED_EVENTS_RETRY = 60.0,
        LIMITED_EVENTS_LOGIN_WINDOW = 300,
    },

    PLACEMENT_BUDGET_WARN_THRESHOLD = 0.8,
    PLACEMENT_BUDGET_WARN_COLOR = { 1.0, 0.55, 0.1, 1 },
    COLLECTION_HISTORY_BAR_MAX_H = 24,
    COLLECTION_HISTORY_BAR_MIN_H = 2,
    COLLECTION_HISTORY_DISPLAY_DAYS = 15,
    COLLECTION_HISTORY_RETENTION_DAYS = 30,
    WISHLIST_GROUP_HEADER_H = 24,

    WHATSNEW = {
        WIDTH = 680,
        HEIGHT = 460,
        WELCOME_WIDTH = 800,
        WELCOME_HEIGHT = 560,
        HEADER_HEIGHT = 52,
        FOOTER_HEIGHT = 50,
        ENTRY_SPACING = 12,
        ENTRY_PADDING = 8,
        ACCENT_BAR_WIDTH = 3,
        SHOW_DELAY = 1.5,
        ANIM_FADE_IN = 0.875,
        ANIM_SLIDE_OFFSET = 30,
        ANIM_FADE_OUT = 0.2,
        MAX_DISMISS_COUNT = 2,
    },

    ENDEAVORS = {
        PANEL_WIDTH = 100,
        PANEL_WIDTH_EXPANDED = 210,
        TASK_FADE_TIMEOUT = 1200,
        MAX_VISIBLE_TASKS = 3,
        FADE_CHECK_INTERVAL = 5,
        ZONE_CHECK_DEBOUNCE = 0.3,
        UPDATE_DEBOUNCE = 0.15,
        XP_BAR_HEIGHT = 6,
        ENDEAVOR_BAR_HEIGHT = 6,
        TITLE_BAR_HEIGHT = 20,
        TASK_ROW_HEIGHT = 16,
        TITLE_HIDE_DELAY = 2,
        TITLE_HIDE_DELAY_LOGIN = 6,
        TITLE_FADE_IN = 0.15,
        TITLE_FADE_OUT = 0.3,
        WIDTH_ANIM_DURATION = 0.3,
        BAR_LAYOUT_DURATION = 0.35,
        TASK_COLLAPSE_DELAY = 60,
        INITIATIVE_POLL_INTERVAL = 10,
        TYPEWRITER_CHAR_DELAY = 0.03,
        COMMUNITY_COUPON_CURRENCY_ID = 3363,
    },

    NPC_CRAFTING_SOURCES = {
        ["Junkyard Tinkering"] = true,
    },

    VENDOR_PIN = {
        SIZE = 22,
        SCALE_FACTOR = 1,
        SCALE_MIN = 0.7,
        SCALE_MAX = 1.3,
        TOOLTIP_ITEM_LIMIT = 10,
        REFRESH_DEBOUNCE = 0.1,
    },
}

addon.CONSTANTS.PANEL_BACKDROP = addon.CONSTANTS.TOGGLE_BUTTON_BACKDROP

do
    local interfaceVersion = type(GetBuildInfo) == "function" and select(4, GetBuildInfo())
    addon.CONSTANTS.IS_PATCH_12_2 = (tonumber(interfaceVersion) or 0) >= 120200
end

do
    local sortEnum = Enum.HousingCatalogSortType
    addon.CONSTANTS.NATIVE_SORT_ENUM = {
        [addon.CONSTANTS.SORT_NATIVE_NEWEST] = sortEnum and sortEnum.DateAdded or 0,
        [addon.CONSTANTS.SORT_NATIVE_ALPHA] = sortEnum and sortEnum.Alphabetical or 1,
    }
    if sortEnum and addon.CONSTANTS.IS_PATCH_12_2 then
        local nativeSorts = addon.CONSTANTS.NATIVE_SORT_ENUM
        nativeSorts[addon.CONSTANTS.SORT_NATIVE_COLLECTED] = sortEnum.DateAcquired
        nativeSorts[addon.CONSTANTS.SORT_NATIVE_EXPANSION] = sortEnum.Expansion
        nativeSorts[addon.CONSTANTS.SORT_NATIVE_BUDGET] = sortEnum.PlacementCost
    end
end

function addon:IsSortTypeSupported(sortType)
    return sortType >= addon.CONSTANTS.CUSTOM_SORT_THRESHOLD
        or addon.CONSTANTS.NATIVE_SORT_ENUM[sortType] ~= nil
end

function addon:GetSortType()
    local sortType = self.db and self.db.browser and self.db.browser.sortType
    if sortType and self:IsSortTypeSupported(sortType) then return sortType end
    return addon.CONSTANTS.SORT_NATIVE_NEWEST
end

function addon:ApplyNativeSortType(searcher, sortType)
    local nativeValue = sortType and addon.CONSTANTS.NATIVE_SORT_ENUM[sortType]
    if not searcher or nativeValue == nil then return false end
    searcher:SetSortType(nativeValue)
    return true
end

function addon:SupportsBuyableFilter(searcher)
    return addon.CONSTANTS.IS_PATCH_12_2 and searcher ~= nil
        and type(searcher.SetBuyFromUIOnly) == "function"
        and type(searcher.IsBuyFromUIOnlyActive) == "function"
        and type(searcher.ToggleBuyFromUIOnly) == "function"
end

function addon.IsRoomRecord(record)
    return record ~= nil and record.entryType == addon.CONSTANTS.ROOM_ENTRY_TYPE
end

addon.internalEvents = {}

addon.Events = {
    DATA_LOADED                     = "DATA_LOADED",
    DATA_LOAD_STARTED               = "DATA_LOAD_STARTED",
    DATA_LOAD_FAILED                = "DATA_LOAD_FAILED",
    RECORD_SELECTED                 = "RECORD_SELECTED",
    SEARCH_RESULTS_UPDATED          = "SEARCH_RESULTS_UPDATED",
    SEARCH_TEXT_CHANGED             = "SEARCH_TEXT_CHANGED",
    TRACKING_CHANGED                = "TRACKING_CHANGED",
    VENDOR_TRACKING_CHANGED         = "VENDOR_TRACKING_CHANGED",
    RECORD_OWNERSHIP_UPDATED        = "RECORD_OWNERSHIP_UPDATED",
    WISHLIST_CHANGED                = "WISHLIST_CHANGED",
    DECOR_VISIBILITY_CHANGED        = "DECOR_VISIBILITY_CHANGED",
    TAB_CHANGED                     = "TAB_CHANGED",
    FILTER_CHANGED                  = "FILTER_CHANGED",
    CATEGORY_CACHE_INVALIDATED      = "CATEGORY_CACHE_INVALIDATED",
    SUBCATEGORY_CACHE_INVALIDATED   = "SUBCATEGORY_CACHE_INVALIDATED",
    ACHIEVEMENT_COMPLETION_CHANGED  = "ACHIEVEMENT_COMPLETION_CHANGED",
    QUEST_ALL_TITLES_LOADED         = "QUEST_ALL_TITLES_LOADED",
    QUEST_FACTION_CHANGED           = "QUEST_FACTION_CHANGED",
    ZONE_DECOR_CACHE_INVALIDATED    = "ZONE_DECOR_CACHE_INVALIDATED",
    PLAYER_PROFESSIONS_CHANGED      = "PLAYER_PROFESSIONS_CHANGED",
    FACTION_STANDING_CHANGED        = "FACTION_STANDING_CHANGED",
    WAYPOINT_CHANGED                = "WAYPOINT_CHANGED",
    COLLECTION_HISTORY_UPDATED      = "COLLECTION_HISTORY_UPDATED",
    PLACEMENT_BUDGET_UPDATED        = "PLACEMENT_BUDGET_UPDATED",
    ENDEAVORS_ZONE_CHANGED          = "ENDEAVORS_ZONE_CHANGED",
    ENDEAVORS_HOUSE_LEVEL_UPDATED   = "ENDEAVORS_HOUSE_LEVEL_UPDATED",
    ENDEAVORS_INITIATIVE_UPDATED    = "ENDEAVORS_INITIATIVE_UPDATED",
    ENDEAVORS_TASK_COMPLETED        = "ENDEAVORS_TASK_COMPLETED",
    VENDOR_NAMES_LOADED             = "VENDOR_NAMES_LOADED",
    LIMITED_EVENTS_CHANGED          = "LIMITED_EVENTS_CHANGED",
    ITEM_COST_NAME_LOADED           = "ITEM_COST_NAME_LOADED",
}

function addon:RegisterInternalEvent(event, callback)
    self.internalEvents[event] = self.internalEvents[event] or {}
    table.insert(self.internalEvents[event], callback)
end

function addon:UnregisterInternalEvent(event, callback)
    local callbacks = self.internalEvents[event]
    if not callbacks then return end

    for i, cb in ipairs(callbacks) do
        if cb == callback then
            table.remove(callbacks, i)
            return
        end
    end
end

local TRACE_MAX = 100
addon.traceLog = {}
addon.traceLogCursor = 0
addon.traceLogCount = 0

local function FormatDiagnosticValue(value)
    if value == nil then return "nil" end

    if type(issecretvalue) == "function" then
        local ok, isSecret = pcall(issecretvalue, value)
        if not ok or isSecret then
            return "<redacted>"
        end
    end

    local valueType = type(value)
    if valueType == "string" or valueType == "number" or valueType == "boolean" then
        return tostring(value)
    end
    return "<" .. valueType .. ">"
end

function addon:Trace(event, ...)
    if not (self.db and self.db.settings and self.db.settings.debugMode) then return end

    local parts = { FormatDiagnosticValue(event) }
    for i = 1, select("#", ...) do
        parts[#parts + 1] = FormatDiagnosticValue(select(i, ...))
    end

    local elapsed = type(GetTime) == "function" and GetTime() or 0
    local elapsedIsSecret = false
    if type(issecretvalue) == "function" then
        local ok, isSecret = pcall(issecretvalue, elapsed)
        elapsedIsSecret = not ok or isSecret
    end
    if type(elapsed) ~= "number" or elapsedIsSecret then
        elapsed = 0
    end

    local cursor = (self.traceLogCursor % TRACE_MAX) + 1
    self.traceLog[cursor] = {
        t = elapsed,
        e = table.concat(parts, " "),
    }
    self.traceLogCursor = cursor
    if self.traceLogCount < TRACE_MAX then
        self.traceLogCount = self.traceLogCount + 1
    end
end

function addon:ClearTraceLog()
    wipe(self.traceLog)
    self.traceLogCursor = 0
    self.traceLogCount = 0
    self:Print(self.L["EVENT_TRACE_LOG_CLEARED"])
end

local function DispatchCallbacks(callbacks, ...)
    if #callbacks == 1 then
        xpcall(callbacks[1], CallErrorHandler, ...)
        return
    end
    local snapshot = {}
    for i, cb in ipairs(callbacks) do
        snapshot[i] = cb
    end
    for _, cb in ipairs(snapshot) do
        xpcall(cb, CallErrorHandler, ...)
    end
end

function addon:FireEvent(event, ...)
    self:Trace(event)
    local callbacks = self.internalEvents[event]
    if not callbacks then return end
    DispatchCallbacks(callbacks, ...)
end

addon.eventFrame = CreateFrame("Frame")
addon.wowEventCallbacks = {}

function addon:RegisterWoWEvent(event, callback)
    self.wowEventCallbacks[event] = self.wowEventCallbacks[event] or {}
    table.insert(self.wowEventCallbacks[event], callback)
    self.eventFrame:RegisterEvent(event)
end

function addon:UnregisterWoWEvent(event, callback)
    local callbacks = self.wowEventCallbacks[event]
    if not callbacks then return end

    for i, cb in ipairs(callbacks) do
        if cb == callback then
            table.remove(callbacks, i)
            break
        end
    end

    if #callbacks == 0 then
        self.eventFrame:UnregisterEvent(event)
        self.wowEventCallbacks[event] = nil
    end
end

addon.eventFrame:SetScript("OnEvent", function(_, event, ...)
    local callbacks = addon.wowEventCallbacks[event]
    if not callbacks then return end
    DispatchCallbacks(callbacks, ...)
end)

function addon:Print(msg)
    print("|cFFFFD100Housing Codex:|r " .. tostring(msg))
end

function addon:FormatLargeNumber(value)
    local number = math.floor(tonumber(value) or 0)
    if BreakUpLargeNumbers then
        return BreakUpLargeNumbers(number)
    end
    return tostring(number)
end

function addon:AnchorTooltipToCursor(owner)
    GameTooltip:SetOwner(owner, "ANCHOR_CURSOR_RIGHT")
end

local function GetVendorDecorCostSource(vendorData, decorId)
    if not vendorData then return nil end

    local costSource = vendorData.decorCostSources and vendorData.decorCostSources[decorId]
    if costSource then
        vendorData = costSource
    end
    return vendorData
end

function addon:GetVendorDecorCostMetadata(vendorData, decorId)
    vendorData = GetVendorDecorCostSource(vendorData, decorId)
    if not vendorData then return nil, nil, false, 0 end

    local detail = vendorData.itemCostDetails and vendorData.itemCostDetails[decorId]
    local components = detail and detail.components
    if components and components[1] then
        local primary = components[1]
        return primary.amount, primary.currencyName, true, #components
    end

    local itemCosts = vendorData.itemCosts
    if itemCosts then
        local amount = itemCosts[decorId]
        if amount ~= nil then
            return amount, vendorData.currencyName, true, 1
        end
        return nil, nil, false, 0
    end

    if vendorData.cost ~= nil then
        return vendorData.cost, vendorData.currencyName, false, 1
    end
    return nil, vendorData.currencyName, false, 0
end

function addon:GetVendorDecorCostDetails(vendorData, decorId)
    vendorData = GetVendorDecorCostSource(vendorData, decorId)
    if not vendorData then return nil, nil, false, nil end

    local detail = vendorData.itemCostDetails and vendorData.itemCostDetails[decorId]
    local components = detail and detail.components
    if components and components[1] then
        local primary = components[1]
        return primary.amount, primary.currencyName, true, components
    end

    local itemCosts = vendorData.itemCosts
    if itemCosts and itemCosts[decorId] ~= nil then
        local amount = itemCosts[decorId]
        local fallbackComponents = amount and {
            {
                kind = vendorData.currencyName and "currency" or "gold",
                amount = amount,
                currencyName = vendorData.currencyName,
            },
        } or nil
        return amount, vendorData.currencyName, true, fallbackComponents
    end
    if itemCosts then
        return nil, nil, false, nil
    end

    local amount = vendorData.cost
    local fallbackComponents = amount and {
        {
            kind = vendorData.currencyName and "currency" or "gold",
            amount = amount,
            currencyName = vendorData.currencyName,
        },
    } or nil
    return amount, vendorData.currencyName, false, fallbackComponents
end

local function ForEachVendorDecorCurrencyKey(owner, vendorData, decorId, callback, context)
    vendorData = GetVendorDecorCostSource(vendorData, decorId)
    if not vendorData then return false end

    local detail = vendorData.itemCostDetails and vendorData.itemCostDetails[decorId]
    local components = detail and detail.components
    if components then
        for _, component in ipairs(components) do
            local key = component.currencyName
            if not key or key == "" then
                if component.kind == "gold" then
                    key = owner.CONSTANTS.VENDOR_CURRENCY_GOLD_KEY
                elseif component.kind == "item" then
                    key = owner:GetItemCostCurrencyKey(component.itemID)
                end
            end
            if key and key ~= "" and callback(key, context) then
                return true
            end
        end
    else
        local itemCosts = vendorData.itemCosts
        local amount = itemCosts and itemCosts[decorId]
        if itemCosts and amount == nil then return false end
        if not itemCosts then amount = vendorData.cost end
        if amount ~= nil then
            local currencyName = vendorData.currencyName
            if currencyName and currencyName ~= "" then
                return callback(currencyName, context) and true or false
            end
            return callback(owner.CONSTANTS.VENDOR_CURRENCY_GOLD_KEY, context) and true or false
        end
    end
    return false
end

local function AddVendorCurrencyKey(key, target)
    target[key] = true
    return false
end

local function VendorCurrencyKeyIsSelected(key, selectedKeys)
    return selectedKeys[key] == true
end

function addon:AddVendorDecorCurrencyKeys(vendorData, decorId, target)
    ForEachVendorDecorCurrencyKey(self, vendorData, decorId, AddVendorCurrencyKey, target)
end

function addon:VendorDecorMatchesCurrencyKeys(vendorData, decorId, keys)
    return ForEachVendorDecorCurrencyKey(self, vendorData, decorId, VendorCurrencyKeyIsSelected, keys)
end

function addon:VendorDecorHasCurrencyMatching(vendorData, decorId, predicate, context)
    return ForEachVendorDecorCurrencyKey(self, vendorData, decorId, predicate, context)
end

function addon:GetDecorLink(recordID, callback)
    local record = recordID and self:GetRecord(recordID)
    local fallback = string.format("|cFFFFD100[%s]|r", record and record.name or addon.L["UNKNOWN"])
    local itemID = record and record.itemID

    if type(itemID) ~= "number" or itemID == 0 or not C_Item.DoesItemExistByID(itemID) then
        callback(fallback)
        return
    end

    local done = false
    local function Finish(link)
        if done then return end
        done = true
        callback(link or fallback)
    end

    local item = Item:CreateFromItemID(itemID)
    item:ContinueOnItemLoad(function()
        Finish(item:GetItemLink())
    end)
    if not done then
        C_Timer.After(self.CONSTANTS.TIMER.ITEM_LINK_LOAD_TIMEOUT, function()
            Finish(nil)
        end)
    end
end

function addon:Debug(...)
    if self.db and self.db.settings and self.db.settings.debugMode then
        local parts = {}
        for i = 1, select("#", ...) do
            parts[i] = FormatDiagnosticValue(select(i, ...))
        end
        print("|cFF888888[HC Debug]|r " .. table.concat(parts, " "))
    end
end

addon.debugCounters = {}

function addon:CountDebug(category, key)
    if not (self.db and self.db.settings and self.db.settings.debugMode) then return end
    local cat = self.debugCounters[category]
    if not cat then
        cat = {}
        self.debugCounters[category] = cat
    end
    cat[key] = (cat[key] or 0) + 1
end

function addon:PrintDebugCounters()
    if not next(self.debugCounters) then
        self:Print("No debug counters recorded (enable debug mode first)")
        return
    end
    self:Print("|cFFFFD100Debug Counters:|r")
    local categories = {}
    for cat in pairs(self.debugCounters) do
        categories[#categories + 1] = cat
    end
    table.sort(categories)
    for _, cat in ipairs(categories) do
        local keys = {}
        for key in pairs(self.debugCounters[cat]) do
            keys[#keys + 1] = key
        end
        table.sort(keys)
        for _, key in ipairs(keys) do
            self:Print(string.format("  %s.%s = %d", cat, key, self.debugCounters[cat][key]))
        end
    end
end

function addon:ResetDebugCounters()
    wipe(self.debugCounters)
    self:Print("Debug counters reset")
end

function addon:PrintTraceLog()
    local count = self.traceLogCount or 0
    if count == 0 then
        self:Print("No trace entries (enable debug mode to record)")
        return
    end
    self:Print(string.format("|cFFFFD100Event Trace (%d entries):|r", count))

    local startIndex = 1
    if count == TRACE_MAX then
        startIndex = (self.traceLogCursor % TRACE_MAX) + 1
    end

    for i = 1, count do
        local logIndex = ((startIndex + i - 2) % TRACE_MAX) + 1
        local entry = self.traceLog[logIndex]
        self:Print(string.format("  %d. [%.1fs] %s", i, entry.t, entry.e))
    end
end

function addon:ResetBackgroundTexture(bg)
    if not bg then return end
    bg:SetTexture("Interface\\Buttons\\WHITE8x8")
    bg:SetGradient("HORIZONTAL", CreateColor(1, 1, 1, 1), CreateColor(1, 1, 1, 1))
end

function addon:CreateExpandChevron(parent)
    local chevron = self.CONSTANTS.EXPAND_CHEVRON
    local tex = parent:CreateTexture(nil, "OVERLAY")
    tex:SetSize(chevron.SIZE, chevron.SIZE)
    tex:SetPoint("LEFT", chevron.LEFT, 0)
    tex:SetVertexColor(1, 1, 1, 1)
    return tex
end

function addon:SetExpandChevron(tex, isExpanded)
    local chevron = self.CONSTANTS.EXPAND_CHEVRON
    tex:SetAtlas(isExpanded and chevron.ATLAS_EXPANDED or chevron.ATLAS_COLLAPSED, false)
    tex:SetVertexColor(1, 1, 1, 1)
end

function addon:CreateEmptyStateFrame(parent, messageKey, descKey, descWidth)
    local L = self.L
    local frame = CreateFrame("Frame", nil, parent)
    frame:SetAllPoints()
    frame:Hide()

    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.04, 0.04, 0.06, 0.95)

    local hasDesc = descKey ~= nil
    local msg = self:CreateFontString(frame, "OVERLAY", hasDesc and "GameFontNormal" or "GameFontNormalLarge")
    msg:SetPoint("CENTER", 0, hasDesc and 10 or 0)
    msg:SetText(L[messageKey])
    msg:SetTextColor(hasDesc and 0.6 or 0.5, hasDesc and 0.6 or 0.5, hasDesc and 0.6 or 0.5, 1)

    if hasDesc then
        local desc = self:CreateFontString(frame, "OVERLAY", "GameFontNormal")
        desc:SetPoint("TOP", msg, "BOTTOM", 0, -8)
        desc:SetText(L[descKey])
        desc:SetTextColor(0.5, 0.5, 0.5, 1)
        if descWidth then desc:SetWidth(descWidth) end
    end

    return frame
end

function addon:PrintTrackingResult(errorCode, startedKey, failedKey, maxKey, alreadyKey)
    local L = self.L
    if errorCode == nil then
        self:Print(L[startedKey])
    elseif self.CONSTANTS.TRACKING_ERROR_MAX and errorCode == self.CONSTANTS.TRACKING_ERROR_MAX then
        self:Print(L[maxKey])
    elseif self.CONSTANTS.TRACKING_ERROR_ALREADY_TRACKED and errorCode == self.CONSTANTS.TRACKING_ERROR_ALREADY_TRACKED then
        self:Print(L[alreadyKey])
    else
        self:Print(L[failedKey])
    end
end

local function SplitUTF8Chars(text)
    local chars = {}
    local i = 1
    local len = #text
    while i <= len do
        local b = text:byte(i)
        local size = (b >= 240 and 4) or (b >= 224 and 3) or (b >= 192 and 2) or 1
        chars[#chars + 1] = text:sub(i, i + size - 1)
        i = i + size
    end
    return chars
end
addon.SplitUTF8Chars = SplitUTF8Chars

local SEARCH_PUNCTUATION_REPLACEMENTS = {
    ["‘"] = "'",
    ["’"] = "'",
    ["“"] = '"',
    ["”"] = '"',
    ["‐"] = "-",
    ["‑"] = "-",
    ["‒"] = "-",
    ["–"] = "-",
    ["—"] = "-",
    ["−"] = "-",
    ["\227\128\128"] = " ",
    ["\194\160"] = " ",
    ["\226\128\175"] = " ",
}

local SEARCH_LETTERS = {}
for plain, letters in pairs({
    a = "ÀÁÂÃÄÅàáâãäå", ae = "Ææ", c = "Çç", d = "Ðð", e = "ÈÉÊËèéêë", i = "ÌÍÎÏìíîï", n = "Ññ",
    o = "ÒÓÔÕÖØòóôõöø", oe = "Œœ", ss = "ßẞ", th = "Þþ", u = "ÙÚÛÜùúûü", y = "ÝŸýÿ",
    ["е"] = "Ёё",
}) do
    for _, letter in ipairs(SplitUTF8Chars(letters)) do
        SEARCH_LETTERS[letter] = plain
    end
end
for byte = 144, 159 do
    SEARCH_LETTERS["\208" .. string.char(byte)] = "\208" .. string.char(byte + 32)
end
for byte = 160, 175 do
    SEARCH_LETTERS["\208" .. string.char(byte)] = "\209" .. string.char(byte - 32)
end

local function FoldSearchLetters(text)
    return (strlower(text):gsub("[\195-\225][\128-\191]+", SEARCH_LETTERS))
end

function addon:NormalizeSearchText(text)
    local normalized = tostring(text or "")
    for source, replacement in pairs(SEARCH_PUNCTUATION_REPLACEMENTS) do
        normalized = normalized:gsub(source, replacement)
    end
    normalized = normalized:gsub('"', "")
    return FoldSearchLetters(strtrim(normalized))
end

function addon:HighlightSearchMatch(displayText, normalizedSearch)
    if type(displayText) ~= "string" or displayText == "" then return displayText end
    if type(normalizedSearch) ~= "string" or normalizedSearch == "" then return displayText end
    if displayText:find("|", 1, true) then return displayText end

    local parts, charStart, charEnd = {}, {}, {}
    local byteCount = 0
    local pos = 1
    for _, char in ipairs(SplitUTF8Chars(displayText)) do
        local charLast = pos + #char - 1
        local mapped = SEARCH_PUNCTUATION_REPLACEMENTS[char] or char
        if mapped == '"' then mapped = "" end
        mapped = FoldSearchLetters(mapped)
        for _ = 1, #mapped do
            byteCount = byteCount + 1
            charStart[byteCount], charEnd[byteCount] = pos, charLast
        end
        parts[#parts + 1] = mapped
        pos = charLast + 1
    end

    local untrimmed = table.concat(parts)
    local normalized = strtrim(untrimmed)
    if normalized == "" or normalized ~= self:NormalizeSearchText(displayText) then return displayText end
    local lead = untrimmed:find(normalized, 1, true) - 1

    local matchStart, matchEnd = normalized:find(normalizedSearch, 1, true)
    if not matchStart then return displayText end
    local spanStart, spanEnd = charStart[matchStart + lead], charEnd[matchEnd + lead]
    if not spanStart or not spanEnd or spanEnd < spanStart then return displayText end

    return displayText:sub(1, spanStart - 1)
        .. self.CONSTANTS.SEARCH_MATCH_HIGHLIGHT
        .. displayText:sub(spanStart, spanEnd)
        .. "|r"
        .. displayText:sub(spanEnd + 1)
end

function addon.IsValidMapId(mapId)
    return type(mapId) == "number" and mapId > 0
end

function addon.HasValidCoordinates(data)
    return type(data.x) == "number" and type(data.y) == "number"
end

function addon.IsFrameShown(targetFrame)
    if not targetFrame or type(targetFrame.IsShown) ~= "function" then
        return false
    end

    local shown = targetFrame:IsShown()
    if type(issecretvalue) == "function" and issecretvalue(shown) then
        return false
    end

    return shown == true
end

function addon:SetupEscapeClose(frame, close)
    local function Listen()
        frame:SetPropagateKeyboardInput(true)
        frame:EnableKeyboard(true)
    end

    frame:SetScript("OnKeyDown", function(f, key)
        if InCombatLockdown() then return end

        local isEscape = key == "ESCAPE"
        f:SetPropagateKeyboardInput(not isEscape)
        if isEscape then close() end
    end)

    self:RegisterWoWEvent("PLAYER_REGEN_DISABLED", function() frame:EnableKeyboard(false) end)
    self:RegisterWoWEvent("PLAYER_REGEN_ENABLED", Listen)

    if not InCombatLockdown() then Listen() end
end

local CHECKBOX_ART_SCALE = 0.62
local CHECKBOX_ART_FALLBACK_SIZE = 30
local CHECKBOX_LABEL_GAP = 3

local function ApplyCheckboxAtlas(texture, atlas, artScale, blendMode)
    if not texture then return end
    texture:SetAtlas(atlas)
    local info = C_Texture.GetAtlasInfo(atlas)
    local width = (info and info.width) or CHECKBOX_ART_FALLBACK_SIZE
    local height = (info and info.height) or CHECKBOX_ART_FALLBACK_SIZE
    texture:ClearAllPoints()
    texture:SetPoint("CENTER")
    texture:SetSize(width * artScale, height * artScale)
    if blendMode then
        texture:SetBlendMode(blendMode)
    end
end

function addon:CreateCheckbox(parent, artScale)
    artScale = artScale or CHECKBOX_ART_SCALE
    local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    local box = check:GetNormalTexture()
    ApplyCheckboxAtlas(box, "checkbox-minimal", artScale)
    ApplyCheckboxAtlas(check:GetPushedTexture(), "checkbox-minimal", artScale)
    ApplyCheckboxAtlas(check:GetHighlightTexture(), "checkbox-minimal", artScale, "ADD")
    ApplyCheckboxAtlas(check:GetCheckedTexture(), "checkmark-minimal", artScale)
    ApplyCheckboxAtlas(check:GetDisabledCheckedTexture(), "checkmark-minimal-disabled", artScale)

    if check.Text and box then
        check.Text:ClearAllPoints()
        check.Text:SetPoint("LEFT", box, "RIGHT", CHECKBOX_LABEL_GAP, 0)
    end
    return check
end

function addon:CreateActionButton(parent, label, onClick, onTooltip)
    local AB = self.CONSTANTS.ACTION_BUTTON
    local BACKDROP = self.CONSTANTS.TOGGLE_BUTTON_BACKDROP
    local COLORS = self.CONSTANTS.COLORS

    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    btn:SetBackdrop(BACKDROP)
    btn.isActive = false
    btn.isEnabled = true

    local text = self:CreateFontString(btn, "OVERLAY", "GameFontNormal")
    text:SetText(label)

    local textWidth = text:GetStringWidth()
    local btnWidth = math.max(AB.MIN_WIDTH, textWidth + AB.PADDING_H)
    btn:SetSize(btnWidth, AB.HEIGHT)

    text:SetPoint("CENTER")
    btn.text = text

    local function UpdateVisuals()
        if not btn.isEnabled then
            btn:SetBackdropColor(0.1, 0.1, 0.1, 0.6)
            btn:SetBackdropBorderColor(0.2, 0.2, 0.2, 0.6)
            btn.text:SetTextColor(0.35, 0.35, 0.35, 1)
        elseif btn.isActive then
            btn:SetBackdropColor(unpack(AB.COLOR_ACTIVE))
            btn:SetBackdropBorderColor(unpack(AB.COLOR_BORDER_ACTIVE))
            btn.text:SetTextColor(unpack(AB.COLOR_TEXT_ACTIVE))
        else
            btn:SetBackdropColor(unpack(AB.COLOR_NORMAL))
            btn:SetBackdropBorderColor(unpack(AB.COLOR_BORDER_NORMAL))
            btn.text:SetTextColor(unpack(AB.COLOR_TEXT_NORMAL))
        end
    end

    function btn:SetActive(active)
        self.isActive = active
        UpdateVisuals()
    end

    function btn:SetEnabled(enabled)
        self.isEnabled = enabled
        UpdateVisuals()
    end

    function btn:SetText(newLabel)
        self.text:SetText(newLabel)
        if self.hasFixedSize then return end
        local newWidth = math.max(AB.MIN_WIDTH, self.text:GetStringWidth() + AB.PADDING_H)
        self:SetWidth(newWidth)
    end

    function btn:SetFixedSize(width, height)
        self.hasFixedSize = true
        self:SetSize(width, height)
    end

    btn:SetScript("OnClick", function(_, mouseButton)
        if btn.isEnabled and onClick then
            onClick(btn, mouseButton)
        end
    end)

    btn:SetScript("OnEnter", function(b)
        if b.isEnabled and not b.isActive then
            b:SetBackdropColor(unpack(AB.COLOR_HOVER))
        end
        if onTooltip then
            onTooltip(b)
        end
    end)

    btn:SetScript("OnLeave", function(b)
        UpdateVisuals()
        GameTooltip:Hide()
    end)

    UpdateVisuals()
    return btn
end

local STAR_COLOR_EMPTY = { 0.4, 0.4, 0.4, 1 }
local STAR_COLOR_HOVER = { 0.7, 0.7, 0.7, 1 }

function addon:CreateWishlistStarButton(parent, owner)
    local STAR_SIZE = self.CONSTANTS.WISHLIST_STAR_SIZE_PREVIEW
    local GOLD = self.CONSTANTS.COLORS.GOLD
    local L = self.L

    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(STAR_SIZE, STAR_SIZE)

    local star = btn:CreateTexture(nil, "ARTWORK")
    star:SetAllPoints()
    star:SetAtlas("PetJournal-FavoritesIcon")
    star:SetDesaturated(true)
    star:SetVertexColor(unpack(STAR_COLOR_EMPTY))
    btn.star = star

    function btn:UpdateState(recordID)
        local isWishlisted = recordID and addon:IsWishlisted(recordID)
        self.star:SetDesaturated(not isWishlisted)
        self.star:SetVertexColor(unpack(isWishlisted and GOLD or STAR_COLOR_EMPTY))
    end

    btn:SetScript("OnClick", function()
        local recordID = owner.currentRecordID
        if not recordID then return end

        local isNowWishlisted = addon:ToggleWishlist(recordID)
        local key = isNowWishlisted and L["WISHLIST_ADDED"] or L["WISHLIST_REMOVED"]
        addon:GetDecorLink(recordID, function(link)
            addon:Print(string.format(key, link))
        end)
        btn:UpdateState(recordID)
        if isNowWishlisted then
            addon:PlayStarTwinkle(star, btn)
        end
    end)

    btn:SetScript("OnEnter", function(b)
        local recordID = owner.currentRecordID
        if not recordID then return end

        local isWishlisted = addon:IsWishlisted(recordID)
        if not isWishlisted then
            b.star:SetVertexColor(unpack(STAR_COLOR_HOVER))
        end

        local tooltipText = isWishlisted and L["WISHLIST_REMOVE"] or L["WISHLIST_ADD"]
        GameTooltip:SetOwner(b, "ANCHOR_RIGHT")
        GameTooltip:SetText(tooltipText)
        GameTooltip:Show()
    end)

    btn:SetScript("OnLeave", function()
        btn:UpdateState(owner.currentRecordID)
        GameTooltip:Hide()
    end)

    return btn
end

function addon:ApplyTrackButtonState(btn, enabled, isTracking, isVendor)
    local L = self.L
    local trackKey = isVendor and "VENDORS_ACTION_TRACK" or "ACTION_TRACK"
    local untrackKey = isVendor and "VENDORS_ACTION_UNTRACK" or "ACTION_UNTRACK"
    btn:SetEnabled(enabled)
    btn:SetActive(enabled and isTracking)
    btn:SetText(enabled and isTracking and L[untrackKey] or L[trackKey])
end

function addon:ShowTrackTooltip(btn, title, description, r, g, b)
    GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
    GameTooltip:SetText(title)
    GameTooltip:AddLine(description, r, g, b)
    GameTooltip:Show()
end

function addon:CreateActionsRow(owner, parent, anchorElement, gap, rightPad)
    local AB = self.CONSTANTS.ACTION_BUTTON
    local L = self.L

    local actionsRow = CreateFrame("Frame", nil, parent)
    actionsRow:SetHeight(AB.HEIGHT + 4)
    actionsRow:SetPoint("TOPLEFT", anchorElement, "BOTTOMLEFT", 0, -(gap or 8))
    actionsRow:SetPoint("RIGHT", parent, "RIGHT", -(rightPad or 8), 0)
    owner.actionsRow = actionsRow

    local wishlistBtn = self:CreateWishlistStarButton(actionsRow, owner)
    wishlistBtn:SetPoint("LEFT", actionsRow, "LEFT", 0, 0)
    owner.wishlistButton = wishlistBtn

    local trackBtn = self:CreateActionButton(
        actionsRow,
        L["ACTION_TRACK"],
        function() owner:OnTrackButtonClick() end,
        function(btn) owner:ShowTrackButtonTooltip(btn) end
    )
    trackBtn:SetPoint("LEFT", wishlistBtn, "RIGHT", AB.SPACING + 4, 0)
    owner.trackButton = trackBtn

    local linkBtn = self:CreateActionButton(
        actionsRow,
        L["ACTION_LINK"],
        function(btn, mouseButton)
            if mouseButton == "RightButton" then
                owner:OnLinkButtonRightClick()
            else
                owner:OnLinkButtonClick()
            end
        end,
        function(btn) owner:ShowLinkButtonTooltip(btn) end
    )
    linkBtn:SetPoint("LEFT", trackBtn, "RIGHT", AB.SPACING, 0)
    linkBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    owner.linkButton = linkBtn
end

function addon:AttachTileSizeSlider(slider, valueText, owner)
    slider:SetScript("OnValueChanged", function(sliderFrame, value)
        value = math.floor(value)
        valueText:SetText(tostring(value))
        if sliderFrame.debounceTimer then
            sliderFrame.debounceTimer:Cancel()
        end
        sliderFrame.debounceTimer = C_Timer.NewTimer(self.CONSTANTS.TIMER.INPUT_DEBOUNCE, function()
            sliderFrame.debounceTimer = nil
            owner:SetTileSize(value)
        end)
    end)
end

function addon:AttachGridResizeHandler(container, owner)
    container:SetScript("OnSizeChanged", function()
        if owner.resizeTimer then owner.resizeTimer:Cancel() end
        owner.resizeTimer = C_Timer.NewTimer(self.CONSTANTS.TIMER.INPUT_DEBOUNCE, function()
            owner.resizeTimer = nil
            if owner.scrollBox and owner.view then
                if owner.BuildWishlistElements and owner.RefreshData then
                    owner:RefreshData()
                else
                    owner.scrollBox:FullUpdate(ScrollBoxConstants.UpdateImmediately)
                end
            end
        end)
    end)
end

function addon:ApplyTileSizeToView(owner)
    if not owner.view or not owner.scrollBox then return end

    if owner.resizeTimer then
        owner.resizeTimer:Cancel()
        owner.resizeTimer = nil
    end

    owner.view:SetElementSize(owner.tileSize, owner.tileSize)
    owner.view:SetStrideExtent(owner.tileSize)

    owner.scrollBox:Rebuild(ScrollBoxConstants.RetainScrollPosition)
end

function addon:MergeDefaults(target, defaults)
    for key, value in pairs(defaults) do
        if type(value) == "table" then
            if type(target[key]) ~= "table" then
                target[key] = {}
            end
            self:MergeDefaults(target[key], value)
        elseif target[key] == nil then
            target[key] = value
        end
    end
end

addon.TILE_BACKDROP = {
    bgFile = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 12,
    insets = { left = 2, right = 2, top = 2, bottom = 2 }
}

function addon:SetTileSelected(tile, selected)
    local shown = selected and true or false
    if tile.hcTileSelected == shown then return end
    tile.hcTileSelected = shown
    local COLORS = self.CONSTANTS.COLORS
    tile:SetBackdropBorderColor(unpack(shown and COLORS.GOLD or COLORS.BORDER))
    if tile.selectionGlow then
        tile.selectionGlow:SetShown(shown)
    end
end

local function CreateTileSelectionGlow(tile)
    local GLOW = addon.CONSTANTS.TILE_SELECTION_GLOW
    local GOLD = addon.CONSTANTS.COLORS.GOLD
    local inset = GLOW.INSET
    local glow = tile:CreateTexture(nil, "OVERLAY", nil, GLOW.SUBLEVEL)
    glow:SetTexture(GLOW.TEXTURE)
    glow:SetPoint("TOPLEFT", inset, -inset)
    glow:SetPoint("BOTTOMRIGHT", -inset, inset)
    glow:SetVertexColor(GOLD[1], GOLD[2], GOLD[3], GLOW.ALPHA)
    glow:Hide()
    tile.selectionGlow = glow
end

function addon:SetupTileFrame(tile, tileSize, onLeaveCallback)
    local COLORS = self.CONSTANTS.COLORS
    local WISHLIST_STAR_SIZE = self.CONSTANTS.WISHLIST_STAR_SIZE_GRID

    tile:SetSize(tileSize, tileSize)
    tile:EnableMouse(true)
    tile:SetBackdrop(self.TILE_BACKDROP)
    tile:SetBackdropColor(0.06, 0.06, 0.08, 1)

    local insets = self.CONSTANTS.TILE_ICON_INSETS
    local icon = tile:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", insets.LEFT, -insets.TOP)
    icon:SetPoint("BOTTOMRIGHT", -insets.RIGHT, insets.BOTTOM)
    tile.icon = icon

    CreateTileSelectionGlow(tile)
    self:SetTileSelected(tile, false)

    local placed = self:CreateFontString(tile, "OVERLAY", "GameFontHighlight")
    placed:SetPoint("BOTTOMRIGHT", -4, 3)
    placed:SetTextColor(0.4, 0.8, 0.4, 1)
    self:SetFontSize(placed, 13, "OUTLINE")
    placed:Hide()
    tile.placed = placed

    local qty = self:CreateFontString(tile, "OVERLAY", "GameFontHighlight")
    qty:SetPoint("BOTTOMRIGHT", -4, 3)
    qty:SetTextColor(unpack(COLORS.TEXT_DISABLED))
    self:SetFontSize(qty, 13, "OUTLINE")
    tile.quantity = qty

    local wishlistStar = tile:CreateTexture(nil, "OVERLAY")
    wishlistStar:SetSize(WISHLIST_STAR_SIZE, WISHLIST_STAR_SIZE)
    wishlistStar:SetPoint("TOPRIGHT", -2, -2)
    wishlistStar:SetAtlas("PetJournal-FavoritesIcon")
    wishlistStar:SetVertexColor(unpack(COLORS.GOLD))
    wishlistStar:Hide()
    tile.wishlistStar = wishlistStar

    local promoBadge = self:CreateFontString(tile, "OVERLAY", "GameFontHighlight")
    promoBadge:SetPoint("BOTTOMLEFT", 4, 3)
    promoBadge:SetTextColor(1.0, 0.6, 0.2, 1.0)
    self:SetFontSize(promoBadge, 11, "OUTLINE")
    promoBadge:SetText(addon.L["TILE_BADGE_PROMO"])
    promoBadge:Hide()
    tile.promoBadge = promoBadge

    tile:SetScript("OnLeave", function(t)
        addon:StopTileIconZoom(t)
        if onLeaveCallback then
            onLeaveCallback(t)
        end
    end)
end

local TILE_MODEL_SCENE_ID = addon.CONSTANTS.MODEL_SCENE_ID
local TILE_MODEL_ACTOR_TAG = "decor"

function addon:SetupTileDisplay(tile, record, cameraModType)
    local useModelScene = record and record.isModelOnly and record.modelAsset

    if useModelScene then
        if not tile.modelScene then
            local insets = addon.CONSTANTS.TILE_ICON_INSETS
            local modelScene = CreateFrame("ModelScene", nil, tile, "NonInteractableModelSceneMixinTemplate")
            modelScene:EnableMouse(false)
            modelScene:SetPoint("TOPLEFT", insets.LEFT, -insets.TOP)
            modelScene:SetPoint("BOTTOMRIGHT", -insets.RIGHT, insets.BOTTOM)
            tile.modelScene = modelScene
            modelScene:TransitionToModelSceneID(TILE_MODEL_SCENE_ID, addon.CONSTANTS.CAMERA.TRANSITION_IMMEDIATE, cameraModType, true)
        end

        tile.icon:Hide()
        local modelScene = tile.modelScene
        local actor = modelScene:GetActorByTag(TILE_MODEL_ACTOR_TAG)
        if not actor then
            actor = modelScene:AcquireActor()
            if actor then
                modelScene.tagToActor = modelScene.tagToActor or {}
                modelScene.tagToActor[TILE_MODEL_ACTOR_TAG] = actor
            end
        end

        if actor then
            local success = actor:SetModelByFileID(record.modelAsset)
            if success then
                modelScene:Show()
                return true
            end
        end

        if tile.modelScene then tile.modelScene:Hide() end
        addon:SetIcon(tile.icon, record.icon or "Interface\\Icons\\INV_Misc_QuestionMark", record.iconType)
        tile.icon:Show()
        return false
    end

    if tile.modelScene then tile.modelScene:Hide() end

    if record and record.iconType == "atlas" then
        tile.icon:SetAtlas(record.icon)
    elseif record then
        tile.icon:SetTexture(record.icon)
    else
        tile.icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
    end
    tile.icon:Show()
    return true
end

addon.BINDING_ACTION = "HOUSINGCODEX_TOGGLE"

addon.MODIFIER_KEYS = {
    LSHIFT = true, RSHIFT = true,
    LCTRL = true, RCTRL = true,
    LALT = true, RALT = true,
}

function addon.GetKeybindDisplayText()
    local key1, key2 = GetBindingKey(addon.BINDING_ACTION)
    if not key1 then return nil end
    local text = GetBindingText(key1)
    if key2 then
        text = text .. " / " .. GetBindingText(key2)
    end
    return text
end

SLASH_HOUSINGCODEX1 = "/hc"
SLASH_HOUSINGCODEX2 = "/hcodex"
SLASH_HOUSINGCODEX3 = "/housingcodex"

function addon:PrintSlashCommandHelp()
    local L = self.L

    self:Print("|cFFFFD100" .. L["HELP_TITLE"] .. "|r")
    self:Print("  " .. L["HELP_ALIASES"])
    self:Print("  " .. L["HELP_TOGGLE"])
    self:Print("  " .. L["HELP_SETTINGS"])
    self:Print("  " .. L["HELP_RESET"])
    self:Print("  " .. L["HELP_RETRY"])
    self:Print("  " .. L["HELP_FONT"])
    self:Print("  " .. L["HELP_VERSION"])
    self:Print("  " .. L["HELP_HELP"])
end

local function ParseDevDecorAuditIDs(cmd)
    local ids = {}
    local seen = {}
    local args = strtrim(cmd:sub(#"devdecorcheck" + 1))

    for token in string.gmatch(args, "%d+") do
        local decorId = tonumber(token)
        if decorId and not seen[decorId] then
            ids[#ids + 1] = decorId
            seen[decorId] = true
        end
    end

    return ids
end

local function GetRecordLocation(decorId)
    if addon.decorRecords and addon.decorRecords[decorId] then return "native" end

    local fallback = addon.fallbackRecords and addon.fallbackRecords[decorId]
    if fallback and fallback ~= false then return "fallback" end
    if fallback == false then return "miss" end

    return "none"
end

local function FindAchievementSourcesForDecor(decorId)
    local sources = {}
    if not addon.AchievementSourceData then return "" end

    for achievementId, achievementData in pairs(addon.AchievementSourceData) do
        if achievementData.decorIds then
            for _, achievementDecorId in ipairs(achievementData.decorIds) do
                if achievementDecorId == decorId then
                    sources[#sources + 1] = tostring(achievementId)
                    break
                end
            end
        end
    end

    table.sort(sources)
    return table.concat(sources, ",")
end

local function SearchResultsContain(recordIDs, decorId)
    for _, recordID in ipairs(recordIDs or {}) do
        if recordID == decorId then return true end
    end
    return false
end

function addon:CreateDevReportPopup()
    if self.devReportPopup then return self.devReportPopup end

    local popup = CreateFrame("Frame", "HousingCodexDevReportPopup", UIParent, "BackdropTemplate")
    popup:SetSize(760, 520)
    popup:SetPoint("CENTER")
    popup:SetFrameStrata("DIALOG")
    popup:SetClampedToScreen(true)
    popup:EnableMouse(true)
    popup:SetMovable(true)
    popup:RegisterForDrag("LeftButton")
    popup:SetScript("OnDragStart", popup.StartMoving)
    popup:SetScript("OnDragStop", popup.StopMovingOrSizing)
    popup:SetBackdrop(addon.CONSTANTS.POPUP_BACKDROP)
    popup:SetBackdropColor(0.05, 0.05, 0.06, 0.98)
    popup:SetBackdropBorderColor(0.6, 0.6, 0.6)
    popup:Hide()
    tinsert(UISpecialFrames, "HousingCodexDevReportPopup")

    local title = self:CreateFontString(popup, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOPLEFT", 12, -10)
    title:SetText("Housing Codex Dev Decor Audit")
    title:SetTextColor(unpack(self.CONSTANTS.COLORS.GOLD))

    local closeBtn = CreateFrame("Button", nil, popup, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", popup, "TOPRIGHT", -2, -2)
    closeBtn:SetSize(24, 24)
    closeBtn:SetScript("OnClick", function() popup:Hide() end)

    local scrollFrame = CreateFrame("ScrollFrame", nil, popup, "ScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", 12, -36)
    scrollFrame:SetPoint("BOTTOMRIGHT", -22, 12)

    local editBox = CreateFrame("EditBox", nil, scrollFrame)
    editBox:SetMultiLine(true)
    editBox:SetAutoFocus(false)
    editBox:SetFontObject(self:GetFontObject("GameFontHighlightSmall"))
    self:RegisterFontString(editBox, "GameFontHighlightSmall")
    editBox:SetWidth(700)
    editBox:SetHeight(460)
    editBox:SetScript("OnEscapePressed", function() popup:Hide() end)
    scrollFrame:SetScrollChild(editBox)
    popup.editBox = editBox

    popup:SetScript("OnShow", function()
        editBox:SetFocus()
        editBox:HighlightText()
    end)

    self.devReportPopup = popup
    return popup
end

function addon:ShowDevReportPopup(text)
    if InCombatLockdown() then
        self:Print(self.L["COMBAT_LOCKDOWN_MESSAGE"])
        return
    end

    local popup = self:CreateDevReportPopup()
    local lineCount = 1
    for _ in string.gmatch(text or "", "\n") do
        lineCount = lineCount + 1
    end
    popup.editBox:SetHeight(math.max(460, lineCount * 16))
    popup.editBox:SetText(text or "")
    popup.editBox:HighlightText()
    popup:Show()
end

function addon:RunDevDecorAudit(cmd)
    if not self.dataLoaded then
        self:Print(self.L["DATA_NOT_LOADED"])
        return
    end

    local ids = ParseDevDecorAuditIDs(cmd)
    if #ids == 0 then
        self:Print("Usage: /hc devdecorcheck <decorId> [decorId ...]")
        return
    end

    local rows = {}
    local resolvedCount = 0
    for _, decorId in ipairs(ids) do
        local beforeLocation = GetRecordLocation(decorId)
        local beforeRecord = self:GetRecord(decorId)
        local resolvedRecord = self:ResolveRecord(decorId)
        local afterLocation = GetRecordLocation(decorId)
        local record = self:GetRecord(decorId)
        local name = self:ResolveDecorName(decorId, record or resolvedRecord or beforeRecord)
        local icon = record and record.icon or self:ResolveDecorIcon(decorId)
        local sourceText = record and record.sourceText or ""
        local vendorFallback = self.VendorItemFallback and self.VendorItemFallback[decorId]
        local vendorSource = self.GetVendorSourceText and self:GetVendorSourceText(decorId) or nil
        local achievementSources = FindAchievementSourcesForDecor(decorId)

        if resolvedRecord then resolvedCount = resolvedCount + 1 end

        rows[#rows + 1] = {
            decorId = decorId,
            beforeLocation = beforeLocation,
            afterLocation = afterLocation,
            resolved = resolvedRecord ~= nil,
            name = name or "",
            icon = icon,
            sourceText = sourceText,
            vendorFallback = vendorFallback ~= nil,
            vendorSource = vendorSource or "",
            achievementSources = achievementSources,
            searchHit = false,
        }
    end

    if self.indexesBuilt then
        if not self.byWordIndexBuilt then
            self:BuildWordIndex()
        end
        for _, row in ipairs(rows) do
            if row.name ~= "" then
                row.searchHit = SearchResultsContain(self:SearchByText(row.name), row.decorId)
            end
        end
    end

    local lines = {}
    lines[#lines + 1] = "Housing Codex dev decor audit"
    lines[#lines + 1] = "Version: " .. tostring(self.version)
    lines[#lines + 1] = "Checked: " .. tostring(date("%Y-%m-%d %H:%M:%S"))
    lines[#lines + 1] = "IDs checked: " .. tostring(#rows)
    lines[#lines + 1] = "Resolved after check: " .. tostring(resolvedCount)
    lines[#lines + 1] = "Columns: decorId | before | after | resolved | wordSearchAfter | vendorFallback | achievementIds | name | icon | sourceText/vendorSource"
    lines[#lines + 1] = ""

    for _, row in ipairs(rows) do
        local source = row.sourceText ~= "" and row.sourceText or row.vendorSource
        lines[#lines + 1] = table.concat({
            tostring(row.decorId),
            row.beforeLocation,
            row.afterLocation,
            row.resolved and "yes" or "no",
            row.searchHit and "yes" or "no",
            row.vendorFallback and "yes" or "no",
            row.achievementSources ~= "" and row.achievementSources or "-",
            row.name ~= "" and row.name or "-",
            tostring(row.icon or "-"),
            source ~= "" and source or "-",
        }, " | ")
    end

    self:ShowDevReportPopup(table.concat(lines, "\n"))
end

function addon:RunDevPatchMissingReport()
    if not self.dataLoaded then
        self:Print(self.L["DATA_NOT_LOADED"])
        return
    end

    local seen = {}
    local rows = {}
    local function AddRecord(recordID, record, location)
        if seen[recordID] or not record or record == false then return end
        seen[recordID] = true
        if record.addedPatch and record.addedPatch ~= "" then return end

        rows[#rows + 1] = {
            recordID = recordID,
            itemID = record.itemID,
            name = record.name or self:ResolveDecorName(recordID, record) or "",
            sourceText = record.sourceText or "",
            location = location,
        }
    end

    for recordID, record in pairs(self.decorRecords or {}) do
        AddRecord(recordID, record, "native")
    end
    for recordID, record in pairs(self.fallbackRecords or {}) do
        AddRecord(recordID, record, "fallback")
    end

    table.sort(rows, function(a, b) return a.recordID < b.recordID end)

    local lines = {}
    lines[#lines + 1] = "Housing Codex missing patch data report"
    lines[#lines + 1] = "Version: " .. tostring(self.version)
    lines[#lines + 1] = "Checked: " .. tostring(date("%Y-%m-%d %H:%M:%S"))
    lines[#lines + 1] = "Missing records: " .. tostring(#rows)
    lines[#lines + 1] = "Columns: recordID | itemID | location | name | sourceText"
    lines[#lines + 1] = ""

    for _, row in ipairs(rows) do
        lines[#lines + 1] = table.concat({
            tostring(row.recordID),
            tostring(row.itemID or "-"),
            row.location,
            row.name ~= "" and row.name or "-",
            row.sourceText ~= "" and row.sourceText or "-",
        }, " | ")
    end

    self:ShowDevReportPopup(table.concat(lines, "\n"))
end

function addon:RunDevInspect(searchName)
    local L = self.L
    if not self.dataLoaded then
        self:Print(L["DATA_NOT_LOADED"])
        return
    end
    for recordID, record in pairs(self.decorRecords) do
        if record.name:lower():find(searchName) then
            self:Print(string.format(L["INSPECT_FOUND"], record.name, recordID))
            self:Print("  icon: " .. tostring(record.icon) .. " (type: " .. type(record.icon) .. ")")
            self:Print("  iconType: " .. tostring(record.iconType))
            self:Print("  modelAssetPresent: " .. tostring(record.modelAsset ~= nil))
            self:Print("  isModelOnly: " .. tostring(record.isModelOnly))
            self:Print("  modelAsset: " .. tostring(record.modelAsset))
            local entryType = record.entryType
            local rawRecordID = record.recordID
            local info = self.GetCatalogEntryInfoByRecordID(entryType, rawRecordID)
            if info then
                self:Print("  RAW iconTexture: " .. tostring(info.iconTexture) .. " (type: " .. type(info.iconTexture) .. ")")
                self:Print("  RAW iconAtlas: " .. tostring(info.iconAtlas) .. " (type: " .. type(info.iconAtlas) .. ")")
                self:Print("  RAW asset: " .. tostring(info.asset))
                local decorIcon = C_HousingDecor and C_HousingDecor.GetDecorIcon and C_HousingDecor.GetDecorIcon(recordID)
                self:Print("  GetDecorIcon: " .. tostring(decorIcon) .. " (type: " .. type(decorIcon) .. ")")
            end
            return
        end
    end
    self:Print(string.format(L["INSPECT_NOT_FOUND"], searchName))
end

SlashCmdList["HOUSINGCODEX"] = function(msg)
    local cmd = strlower(strtrim(msg or ""))
    local L = addon.L

    if cmd == "help" or cmd == "?" then
        addon:PrintSlashCommandHelp()
    elseif cmd == "settings" or cmd == "options" then
        if InCombatLockdown() then
            addon:Print(L["COMBAT_LOCKDOWN_MESSAGE"])
            return
        end
        if addon.Settings then
            addon.Settings:Open()
        else
            addon:Print(L["SETTINGS_NOT_AVAILABLE"])
        end
    elseif cmd == "retry" or cmd == "reload" then
        addon:Print(L["RETRYING_DATA_LOAD"])
        addon.dataLoaded = false
        addon:ResetAllIndexFlags()
        addon:ResetLoadState()
        addon:LoadData()
    elseif cmd == "reset" then
        addon.MainFrame:ResetPosition()
    elseif cmd == "stats reset" then
        addon:ResetDebugCounters()
    elseif cmd == "stats" then
        addon:PrintDebugCounters()
    elseif cmd == "log clear" then
        addon:ClearTraceLog()
    elseif cmd == "log" then
        addon:PrintTraceLog()
    elseif cmd == "debug" then
        if addon.db then
            addon.db.settings.debugMode = not addon.db.settings.debugMode
            local status = addon.db.settings.debugMode and L["DEBUG_ON"] or L["DEBUG_OFF"]
            addon:Print(string.format(L["DEBUG_MODE_STATUS"], status))
        end
    elseif cmd == "font" then
        if addon.db then
            addon:SetCustomFontEnabled(not addon.db.settings.useCustomFont)
            local status = addon.db.settings.useCustomFont and L["DEBUG_ON"] or L["DEBUG_OFF"]
            addon:Print(string.format(L["FONT_MODE_STATUS"], status))
        end
    elseif cmd == "version" or cmd == "ver" then
        addon:Print(string.format(L["VERSION_FORMAT"], addon.version))
        if addon:HasCatalogLookupErrors() then
            addon:Print(string.format(L["LOAD_DIAGNOSTICS"], addon:GetLoadDiagnosticsText()))
        elseif addon:HasCatalogBuildSkips() then
            addon:Print(string.format(L["CATALOG_LOAD_NOTES"], addon:GetLoadDiagnosticsText()))
        end
    elseif cmd == "whatsnew" then
        if addon.WhatsNew then
            addon.WhatsNew:ForceShow("whatsnew")
        end
    elseif cmd == "welcome" then
        if addon.WhatsNew then
            addon.WhatsNew:ForceShow("welcome")
        end
    elseif cmd == "devdecorcheck" or cmd:find("^devdecorcheck%s+") then
        addon:RunDevDecorAudit(cmd)
    elseif cmd == "devpatchmissing" then
        addon:RunDevPatchMissingReport()
    elseif cmd:find("^inspect ") then
        addon:RunDevInspect(cmd:sub(9):lower())
    elseif addon.MainFrame then
        addon.MainFrame:Toggle()
    else
        addon:Print("v" .. addon.version .. " - " .. L["MAIN_WINDOW_NOT_AVAILABLE"])
    end
end

function addon:GetCompletionProgressColor(percent)
    local t = percent / 100
    local r = 0.8 - (0.4 * t)
    local g = 0.5 + (0.25 * t)
    local b = 0.2 + (0.15 * t)
    return r, g, b, 1
end

local SEARCH_MAX_WIDTH = 250
local SEARCH_MIN_WIDTH = 80
local FILTER_WIDTH_ESTIMATE = 180

function addon:UpdateSimpleToolbarLayout(currentLayout, toolbarWidth, searchBox, filterContainer)
    local paddingAndOffset = 60

    local newLayout
    local searchWidth = SEARCH_MAX_WIDTH
    local showFilter = true

    local availableWithFilter = toolbarWidth - paddingAndOffset - FILTER_WIDTH_ESTIMATE

    if availableWithFilter >= SEARCH_MAX_WIDTH then
        newLayout = "full"
        searchWidth = SEARCH_MAX_WIDTH
    elseif availableWithFilter >= SEARCH_MIN_WIDTH then
        newLayout = "full"
        searchWidth = availableWithFilter
    else
        showFilter = false
        local availableWithoutFilter = toolbarWidth - paddingAndOffset

        if availableWithoutFilter >= SEARCH_MAX_WIDTH then
            newLayout = "noFilter"
            searchWidth = SEARCH_MAX_WIDTH
        elseif availableWithoutFilter >= SEARCH_MIN_WIDTH then
            newLayout = "noFilter"
            searchWidth = availableWithoutFilter
        else
            newLayout = "minimal"
        end
    end

    if searchBox then
        if newLayout == "minimal" then
            searchBox:Hide()
        else
            searchBox:SetWidth(searchWidth)
            searchBox:Show()
        end
    end

    if filterContainer then filterContainer:SetShown(showFilter) end

    if currentLayout == newLayout then return nil end
    return newLayout
end

function addon:CreateWowheadURL(record)
    local slug = record.name:lower()
    slug = slug:gsub("%s+", "-")
    slug = slug:gsub("[^%w%-]", "")
    slug = slug:gsub("%-+", "-")
    return string.format("https://www.wowhead.com/decor/%s-%d", slug, record.recordID)
end

addon.urlPopup = nil

function addon:CreateURLPopup()
    if self.urlPopup then return self.urlPopup end

    local popup = CreateFrame("Frame", "HousingCodexURLPopup", UIParent, "BackdropTemplate")
    popup:SetSize(480, 54)
    popup:SetFrameStrata("DIALOG")
    popup:SetBackdrop(addon.CONSTANTS.POPUP_BACKDROP)
    popup:SetBackdropColor(0.1, 0.1, 0.1, 0.95)
    popup:SetBackdropBorderColor(0.6, 0.6, 0.6)
    popup:Hide()
    popup:SetClampedToScreen(true)
    popup:EnableMouse(true)
    tinsert(UISpecialFrames, "HousingCodexURLPopup")

    local closeBtn = CreateFrame("Button", nil, popup, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", popup, "TOPRIGHT", 2, 2)
    closeBtn:SetSize(20, 20)
    closeBtn:SetScript("OnClick", function() popup:Hide() end)

    local editBox = CreateFrame("EditBox", nil, popup)
    editBox:SetPoint("TOPLEFT", 10, -10)
    editBox:SetPoint("RIGHT", closeBtn, "LEFT", -4, 0)
    editBox:SetHeight(20)
    editBox:SetFontObject(self:GetFontObject("GameFontHighlight"))
    self:RegisterFontString(editBox, "GameFontHighlight")
    editBox:SetAutoFocus(false)
    editBox:EnableMouse(true)
    local function ClosePopup(self)
        self:ClearFocus()
        popup:Hide()
    end
    editBox:SetScript("OnEscapePressed", ClosePopup)
    editBox:SetScript("OnEnterPressed", ClosePopup)
    editBox:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    editBox:SetScript("OnMouseUp", function(self) self:HighlightText() end)
    editBox:SetScript("OnTextChanged", function(self, userInput)
        if userInput and popup.url then
            self:SetText(popup.url)
            self:HighlightText()
        end
    end)
    popup.editBox = editBox

    local caption = self:CreateFontString(popup, "OVERLAY", "GameFontNormalSmall")
    caption:SetPoint("BOTTOMLEFT", 10, 9)
    caption:SetPoint("RIGHT", -10, 0)
    caption:SetJustifyH("LEFT")
    caption:SetWordWrap(false)
    caption:SetText(self.L["URL_POPUP_HINT"])
    caption:SetTextColor(unpack(self.CONSTANTS.COLORS.TEXT_TERTIARY))

    popup:SetScript("OnShow", function()
        editBox:SetFocus()
        editBox:HighlightText()
    end)

    self.urlPopup = popup
    return popup
end

function addon:ShowURLPopup(url, anchorButton)
    if InCombatLockdown() then
        self:Print(self.L["COMBAT_LOCKDOWN_MESSAGE"])
        return
    end

    local popup = self:CreateURLPopup()
    popup.url = url
    popup.editBox:SetText(url)
    popup:ClearAllPoints()
    popup:SetPoint("TOPLEFT", anchorButton, "BOTTOMLEFT", 0, -5)
    popup:Show()
end

function addon:InsertItemChatLink(recordID)
    local record = recordID and self:GetRecord(recordID)
    if not record then return end
    self:GetDecorLink(recordID, function(link)
        ChatFrameUtil.OpenChat("")
        C_Timer.After(0, function()
            if ChatFrameUtil.InsertLink(link) then
                addon:Print(addon.L["LINK_INSERTED"])
            else
                addon:Print(addon.L["LINK_ERROR"])
            end
        end)
    end)
end

function addon:OpenItemWowheadURL(recordID, anchorFrame)
    local record = recordID and self:GetRecord(recordID)
    if not record then return end
    self:ShowURLPopup(self:CreateWowheadURL(record), anchorFrame)
end

function addon:ShowActionLinkTooltip(btn)
    GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
    GameTooltip:SetText(self.L["ACTION_LINK"])
    GameTooltip:AddLine(self.L["ACTION_LINK_TOOLTIP"], 1, 1, 1)
    GameTooltip:AddLine(self.L["ACTION_LINK_TOOLTIP_RIGHTCLICK"], 0.7, 0.7, 0.7)
    GameTooltip:Show()
end

addon.SHADOW_COLOR = { 0, 0, 0, 0.7 }
addon.CHECKMARK_SHADOW_COLOR = { 0, 0, 0, 0.45 }
addon.OWNED_CHECKMARK_COLOR = { 0, 1, 0, 1 }

function addon.CreateItemButtonOverlayFrame(templateName)
    local frame = CreateFrame("Frame", nil, UIParent, templateName)
    frame:SetFrameLevel(1000)
    frame:Hide()
    return frame
end

function addon.SetupIconWithShadow(icon, shadow)
    shadow:SetVertexColor(unpack(addon.SHADOW_COLOR))
    icon:SetVertexColor(1, 1, 1, 1)
    return icon, shadow
end

function addon.SetupOwnedCheckmark(icon, shadow)
    shadow:ClearAllPoints()
    shadow:SetPoint("CENTER", icon, "CENTER", 1, -1)
    shadow:SetVertexColor(unpack(addon.CHECKMARK_SHADOW_COLOR))
    icon:SetVertexColor(unpack(addon.OWNED_CHECKMARK_COLOR))
    return icon, shadow
end

function addon.IsDecorOwned(catalogInfo)
    if type(catalogInfo) ~= "table" then return false end
    if addon.IsInfoCollected and addon.IsInfoCollected(catalogInfo) then return true end
    local recordID = catalogInfo.recordID
    if recordID then
        if addon.indexes and addon.indexes.collected and addon.indexes.collected[recordID] then return true end
        local fallback = addon.fallbackRecords and addon.fallbackRecords[recordID]
        if fallback and fallback.isCollected then return true end
    end
    return false
end

function addon:SetIcon(texture, icon, iconType)
    if not icon then return end
    if iconType == "atlas" then
        texture:SetAtlas(icon, false, nil, true)
    else
        texture:SetTexture(icon)
    end
end

local function OnAddonLoaded(loadedAddon)
    if loadedAddon ~= ADDON_NAME then return end

    if addon.InitializeDB then
        addon:InitializeDB()
    else
        if not HousingCodexDB then HousingCodexDB = {} end
        addon.db = HousingCodexDB
    end

    if addon.LDB then addon.LDB:Initialize() end
    if addon.Settings then addon.Settings:Initialize() end

    addon:Debug("Addon loaded")
    addon:UnregisterWoWEvent("ADDON_LOADED", OnAddonLoaded)
end
addon:RegisterWoWEvent("ADDON_LOADED", OnAddonLoaded)

addon:RegisterWoWEvent("PLAYER_ENTERING_WORLD", function()
    C_Timer.After(0.5, function()
        if addon.LoadData then
            addon:LoadData()
        end
    end)
end)

addon:RegisterWoWEvent("HOUSING_CATALOG_CATEGORY_UPDATED", function(categoryID)
    addon:FireEvent("CATEGORY_CACHE_INVALIDATED", categoryID)
end)

addon:RegisterWoWEvent("HOUSING_CATALOG_SUBCATEGORY_UPDATED", function(subcategoryID)
    addon:FireEvent("SUBCATEGORY_CACHE_INVALIDATED", subcategoryID)
end)
