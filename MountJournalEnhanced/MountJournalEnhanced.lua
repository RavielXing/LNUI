local ADDON_NAME, ADDON = ...

-- For debugging purpose. When users post errors, this should get included in the dump.
ADDON.AddonVersion = C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version")
ADDON.ClientVersion = GetBuildInfo()
ADDON.ClientLocale = GetLocale()
ADDON.ClientRegion = GetCurrentRegionName()

ADDON.isRetail = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE
ADDON.isClassic = not ADDON.isRetail

-- see: https://www.townlong-yak.com/framexml/live/Blizzard_SharedXML/CallbackRegistry.lua
ADDON.Events = CreateFromMixins(EventRegistry)
ADDON.Events:OnLoad()
ADDON.Events:SetUndefinedEventsAllowed(true)

local function InitUI()
    local updateUI = function ()
        if MountJournal:IsShown() then
            ADDON:FilterMounts()
        end
    end
    EventRegistry:RegisterCallback("MountJournal.OnShow", updateUI, ADDON_NAME.."-show.update")
    ADDON.Events:RegisterFrameEventAndCallback("ZONE_CHANGED", updateUI, 'init')
    ADDON.Events:RegisterFrameEventAndCallback("ZONE_CHANGED_INDOORS", updateUI, 'init')
    ADDON.Events:RegisterFrameEventAndCallback("MOUNT_JOURNAL_USABILITY_CHANGED", updateUI, 'init')

    -- MOUNT_JOURNAL_SEARCH_UPDATED is also triggered with favorite updates. Lags heavy when MJ is shown and profiles are switched.
    MountJournal:UnregisterEvent("MOUNT_JOURNAL_SEARCH_UPDATED")
    MountJournal.searchBox:SetScript("OnTextChanged", function()
        SearchBoxTemplate_OnTextChanged(MountJournal.searchBox)
        ADDON:FilterMounts()
    end)
end

function ADDON:ResetIngameFilter()
    -- reset default filter settings
    C_MountJournal.SetCollectedFilterSetting(LE_MOUNT_JOURNAL_FILTER_COLLECTED, true)
    C_MountJournal.SetCollectedFilterSetting(LE_MOUNT_JOURNAL_FILTER_NOT_COLLECTED, true)
    C_MountJournal.SetCollectedFilterSetting(LE_MOUNT_JOURNAL_FILTER_UNUSABLE, true)
    C_MountJournal.SetAllSourceFilters(true)
    C_MountJournal.SetSearch("")
    C_MountJournal.SetAllTypeFilters(true)
end
ADDON:ResetIngameFilter()

local function intersectTableKeys(tbl, keysToKeep)
    local result = {}

    for key, val in pairs(tbl) do
        if type(key) == "string" and type(val) == "table" then
            local subResult = intersectTableKeys(val, keysToKeep)
            if not TableIsEmpty(subResult) then
                result[key] = subResult
            end
        elseif nil ~= keysToKeep[key] then
            result[key] = val
        end
    end

    return result
end
local function CleanupDatabase()
    local mountIds = C_MountJournal.GetMountIDs()
    mountIds = CopyValuesAsKeys(mountIds)
    ADDON.DB.Colors = intersectTableKeys(ADDON.DB.Colors, mountIds)
    ADDON.DB.Customization = intersectTableKeys(ADDON.DB.Customization, mountIds)
    ADDON.DB.Family = intersectTableKeys(ADDON.DB.Family, mountIds)
    ADDON.DB.Restrictions = intersectTableKeys(ADDON.DB.Restrictions, mountIds)
    ADDON.DB.Tradable = intersectTableKeys(ADDON.DB.Tradable, mountIds)
end

local loggedIn = false
local function initialize()
    if MountJournal then
        ADDON.Events:UnregisterFrameEvent("ADDON_LOADED")
        ADDON.Events:TriggerEvent("OnJournalLoaded")
        ADDON.Events:UnregisterEventsByEventTable({"OnJournalLoaded"})
    end

    if not loggedIn and IsLoggedIn() then
        loggedIn = true
        CleanupDatabase()
        ADDON:ResetIngameFilter()
        ADDON.Events:TriggerEvent("OnInit")
        ADDON.Events:TriggerEvent("OnLogin")
        ADDON.Events:TriggerEvent("AfterLogin")
        ADDON.Events:UnregisterEventsByEventTable({"OnInit", "OnLogin", "AfterLogin"})
        ADDON.Events:UnregisterFrameEvent("PLAYER_ENTERING_WORLD")
    end
end

ADDON.Events:RegisterFrameEventAndCallback("PLAYER_ENTERING_WORLD", function(_, isLogin, isReload)
    if isLogin or isReload then
        initialize()
        if not MountJournal then
            ADDON.Events:RegisterFrameEventAndCallback("ADDON_LOADED", initialize, 'init')
        end
    end
end, "init")

EventRegistry:RegisterCallback("MountJournal.OnShow", function()
    -- MountJournal gets always initially shown before switching to the actual tab.
    if CollectionsJournal.selectedTab == COLLECTIONS_JOURNAL_TAB_INDEX_MOUNTS and not ADDON.initialized then
        InitUI()
        ADDON.initialized = true
        C_Timer.After(0, function()
            -- EventRegistry might crash when removing an callback while looping through all callbacks
            EventRegistry:UnregisterCallback("MountJournal.OnShow", ADDON_NAME)
        end)

        ADDON.Events:TriggerEvent("preloadUI")
        ADDON.Events:TriggerEvent("loadUI")
        ADDON.Events:TriggerEvent("postloadUI")
        ADDON.Events:UnregisterEventsByEventTable({"preloadUI", "loadUI", "postloadUI"})

        local selected = ADDON.Api:GetSelected()
        if selected == nil or selected == select(12, C_MountJournal.GetDisplayedMountInfo(1)) then
            local dataprovider = ADDON.Api:GetDataProvider()
            if dataprovider:GetSize() > 0 then
                ADDON.Api:SetSelected(dataprovider:Find(1).mountID)
            end
        end
    end
end, ADDON_NAME)

-- ============================================================================
-- [LNui][修复] 兼容"游戏内中途启用插件（不重载界面）"的场景
-- 背景：插件初始为"未启用"状态时（DefaultState: Disabled），在登录后才通过
--       !!!163UI!!! 控制中心勾选启用。163UI 走 C_AddOns.LoadAddOn 直接加载本插件，
--       此时 PLAYER_ENTERING_WORLD 早在登录时已触发过、不会再触发，
--       initialize() 永不执行，ADDON.settings 一直为 nil。
--       之后打开坐骑界面，MountJournal.OnShow -> preloadUI/loadUI/postloadUI
--       各 UI 模块读取 ADDON.settings.xxx 时，全部报
--       "attempt to index field 'settings' (a nil value)"。
-- 修复：检测到"已登录但从未初始化"时补跑 initialize()。延迟到下一帧执行，
--       确保本插件所有 .lua 文件均已加载、各事件回调均已注册（否则 OnInit
--       触发时 Settings.lua 的 settings 初始化回调还没挂上，等于白触发）。
--       若 MountJournal 尚未加载，再挂 ADDON_LOADED 兜底补齐 OnJournalLoaded
--       （与正常登录路径 line 93-95 的行为保持一致）。
-- ============================================================================
if not loggedIn and IsLoggedIn() then
    C_Timer.After(0, function()
        if not loggedIn and IsLoggedIn() then
            initialize()
            if not MountJournal then
                ADDON.Events:RegisterFrameEventAndCallback("ADDON_LOADED", initialize, 'late-load')
            end
        end
    end)
end
