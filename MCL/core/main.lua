local MCL, MCLcore = ...;
local GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
local L = MCLcore.L or {}
MCLcore.Main = {};
local MCL_Load = MCLcore.Main;
local init_load = true
local load_check = 0
local region = GetCVar('portal')
MCLcore.itemToMountCache = MCLcore.itemToMountCache or {}
MCLcore.unresolvedMounts = MCLcore.unresolvedMounts or {}

--lnui 物品到坐骑的映射持久化，避免每次登录重新解析上千个物品
local cacheLoaded = false
local savedCacheCount = -1
local cacheWasCold = true
local currentBuild = select(2, GetBuildInfo())

local function LoadPersistentCache()
    if cacheLoaded then return end
    cacheLoaded = true

    if type(MCL_CACHE) ~= "table" then
        MCL_CACHE = {}
    end

    --lnui 客户端版本变了就丢弃旧映射，避免物品与坐骑对应关系过期
    if MCL_CACHE.build ~= currentBuild then
        MCL_CACHE.itemToMount = {}
        MCL_CACHE.build = currentBuild
        savedCacheCount = -1

        return
    end

    if type(MCL_CACHE.itemToMount) ~= "table" then
        MCL_CACHE.itemToMount = {}
    end

    local stored = MCL_CACHE.itemToMount
    local loaded = 0

    for itemID, mountID in pairs(stored) do
        if type(itemID) == "number" and type(mountID) == "number" then
            if MCLcore.itemToMountCache[itemID] == nil then
                MCLcore.itemToMountCache[itemID] = mountID
                loaded = loaded + 1
            end
        end
    end

    if loaded > 0 then
        cacheWasCold = false
        savedCacheCount = -1
    end
end

local function SavePersistentCache(force)
    if type(MCL_CACHE) ~= "table" then
        MCL_CACHE = {}
    end

    if type(MCL_CACHE.itemToMount) ~= "table" then
        MCL_CACHE.itemToMount = {}
    end

    local count = 0

    for _ in pairs(MCLcore.itemToMountCache) do
        count = count + 1
    end

    if not force and count == savedCacheCount then return end

    local stored = MCL_CACHE.itemToMount

    for itemID, mountID in pairs(MCLcore.itemToMountCache) do
        stored[itemID] = mountID
    end

    MCL_CACHE.build = currentBuild
    savedCacheCount = count
end

local function CollectAllItemIDs()
    local ids = {}

    for _, section in pairs(MCLcore.mountList) do
        for _, field in pairs(section) do
            if type(field) == "table" then
                for _, category in pairs(field) do
                    if type(category) == "table" and category.mounts then
                        for _, entry in ipairs(category.mounts) do
                            if type(entry) == "number" then
                                ids[entry] = true
                            elseif type(entry) == "string" and not entry:match("^m") then
                                local num = tonumber(entry)
                                if num then ids[num] = true end
                            end
                        end
                    end
                end
            end
        end
    end

    return ids
end

local allItemIDs

local function PreWarmAllItems()
    allItemIDs = CollectAllItemIDs()

    for itemID in pairs(allItemIDs) do
        if MCLcore.itemToMountCache[itemID] == nil then
            C_Item.RequestLoadItemDataByID(itemID)
        end
    end
end

local function ResolveItemCache()
    if not allItemIDs then return 0, 0 end
    local resolved, pending = 0, 0

    for itemID in pairs(allItemIDs) do
        if MCLcore.itemToMountCache[itemID] then
            resolved = resolved + 1
        else
            local mountID = C_MountJournal.GetMountFromItem(itemID)

            if mountID then
                MCLcore.itemToMountCache[itemID] = mountID
                resolved = resolved + 1
            else
                pending = pending + 1
                C_Item.RequestLoadItemDataByID(itemID)
            end
        end
    end

    return resolved, pending
end

local mountInit = {
    attempts = 0,
    maxAttempts = 40,
    stableChecks = 0,
    requiredStableChecks = 2,
    lastCount = 0,
    lastIDsHash = nil,
    initialized = false,
}

local function HashIDs(ids)
    if not ids then return 0 end
    table.sort(ids)
    local acc = 0

    for i=1,#ids do
        acc = (acc * 33 + ids[i]) % 2147483647
    end

    return acc
end

local function IsMountAPIPartiallyReady()
    local ids = C_MountJournal.GetMountIDs()
    if not ids or #ids == 0 then return false end
    local testId = ids[1]
    local name, spellID = C_MountJournal.GetMountInfoByID(testId)

    return (name ~= nil and spellID ~= nil)
end

local function PollMountJournalReadiness(callback)
    if mountInit.initialized then return end
    mountInit.attempts = mountInit.attempts + 1
    local ready = IsMountAPIPartiallyReady()
    local ids = C_MountJournal.GetMountIDs() or {}
    local count = #ids
    local hash = HashIDs({unpack(ids)})

    if ready then
        if count == mountInit.lastCount and hash == mountInit.lastIDsHash then
            mountInit.stableChecks = mountInit.stableChecks + 1
        else
            mountInit.stableChecks = 0
        end

        mountInit.lastCount = count
        mountInit.lastIDsHash = hash

        if mountInit.stableChecks >= mountInit.requiredStableChecks then
            local resolved, pending = ResolveItemCache()
            --lnui 缓存命中时立即放行，只有首次冷启动才多等一会儿
            local pendingGate = cacheWasCold and 10 or 3

            if pending == 0 or mountInit.attempts >= pendingGate then
                mountInit.initialized = true
                if callback then callback(true) end

                return
            end

            mountInit.stableChecks = mountInit.requiredStableChecks
        end
    end

    if mountInit.attempts >= mountInit.maxAttempts then
        ResolveItemCache()
        mountInit.initialized = true
        if callback then callback(false) end

        return
    end

    C_Timer.After(1, function() PollMountJournalReadiness(callback) end)
end

local function IsRegionalFiltered(id)

    if MCLcore.regionalFilter[region] ~= nil then
        for _, filteredId in pairs(MCLcore.regionalFilter[region]) do
            if filteredId == id then
                return true
            end
        end
    end

    return false
end

local function CountMounts()
    MCLcore.mountList = MCLcore.mountList or {}
    local count = 0

    for _, section in pairs(MCLcore.mountList) do
        if type(section) == "table" then
            for _, field in pairs(section) do
                if type(field) == "table" then
                    for _, category in pairs(field) do
                        if type(category.mounts) == "table" then
                            count = count + #category.mounts
                        end
                    end
                end
            end
        end
    end

    return count
end

MCL_OnAddonCompartmentClick = function()
    MCL_Load:Toggle()
end

local totalMountCount = CountMounts()
local debugMode = false
local invalidMounts = {}
local validMounts = {}

local function InitMounts()
    load_check = 0
    totalMountCount = 0
    MCLcore.unresolvedMounts = {}

    if debugMode then
        invalidMounts = {}
        validMounts = {}
    end

    for _, section in pairs(MCLcore.mountList) do
        for _, field in pairs(section) do
            if (type(field) == "table") then
                for _, category in pairs(field) do
                    for _, mountEntry in pairs(category.mounts) do
                        if not IsRegionalFiltered(mountEntry) then
                            if not string.match(mountEntry, "^m") then
                                totalMountCount = totalMountCount + 1
                                local mountID = MCLcore.itemToMountCache[mountEntry]

                                if not mountID then
                                    C_Item.RequestLoadItemDataByID(mountEntry)
                                    mountID = C_MountJournal.GetMountFromItem(mountEntry)

                                    if mountID then
                                        MCLcore.itemToMountCache[mountEntry] = mountID
                                    end
                                end

                                load_check = load_check + 1

                                if mountID then
                                    if debugMode then
                                        table.insert(validMounts, {itemID = mountEntry, mountID = mountID, expansion = section.name, category = category.name})
                                    end
                                else
                                    MCLcore.unresolvedMounts[mountEntry] = {
                                        section = section.name,
                                        category = category.name,
                                    }

                                    if debugMode then
                                        local itemName = GetItemInfo(mountEntry) or L["Unknown Item"]
                                        table.insert(invalidMounts, {itemID = mountEntry, itemName = itemName, expansion = section.name, category = category.name})
                                    end
                                end
                            else
                                totalMountCount = totalMountCount + 1
                                load_check = load_check + 1

                                if debugMode then
                                    local mountIDNum = tonumber(string.sub(mountEntry, 2))
                                    local mountName = C_MountJournal.GetMountInfoByID(mountIDNum)

                                    if not mountName then
                                        table.insert(invalidMounts, {mountID = mountIDNum, expansion = section.name, category = category.name, type = "mountID"})
                                    else
                                        table.insert(validMounts, {mountID = mountIDNum, mountName = mountName, expansion = section.name, category = category.name, type = "mountID"})
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    if debugMode then
    end
end

MCLcore.dataLoaded = false
local scanDone = false

--lnui 只做一遍扫描，未解析的物品交给 deferred resolver 后台补齐，不再阻塞界面
function MCL_Load:PreLoad()
    if MCLcore.dataLoaded then
        return true
    end

    LoadPersistentCache()

    if not scanDone then
        scanDone = true
        InitMounts()
    end

    MCLcore.dataLoaded = true

    return true
end

local MAX_INIT_RETRIES = 3
local loadingFrame
local loadingTicker
local loadingDots = 0

local function CreateLoadingFrame()
    local LL = MCLcore.L or L or {}
    local f = CreateFrame("Frame", "MCL_LoadingFrame", UIParent, "BackdropTemplate")
    f:SetSize(340, 90)
    f:SetPoint("CENTER", UIParent, "CENTER", 0, 120)
    f:SetFrameStrata("DIALOG")
    f:SetBackdrop({
        bgFile   = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(f),
    })
    f:SetBackdropColor(MCL_SHADE("SURFACE_SUNKEN", 0.95))
    f:SetBackdropBorderColor(MCL_SHADE("BORDER_ACCENT", 0.7))
    local header = f:CreateTexture(nil, "ARTWORK")
    header:SetColorTexture(MCL_SHADE("SURFACE_PANEL", 0.9))
    header:SetHeight(22)
    header:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1)
    header:SetPoint("TOPRIGHT", f, "TOPRIGHT", -1, -1)
    local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("LEFT", header, "LEFT", 10, 0)
    title:SetText("|cFF1FB7EBMCL|r " .. (LL["Mount Collection Log"] or "Mount Collection Log"))
    title:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
    local msg = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    msg:SetPoint("CENTER", f, "CENTER", 0, -4)
    msg:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
    f.msg = msg
    local sub = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    sub:SetPoint("BOTTOM", f, "BOTTOM", 0, 10)
    sub:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
    sub:SetText(LL["Waiting for the game to finish loading mounts..."]
        or "Waiting for the game to finish loading mounts...")
    f.sub = sub
    f:Hide()

    return f
end

function MCL_Load:ShowLoadingIndicator()
    if not loadingFrame then loadingFrame = CreateLoadingFrame() end
    local LL = MCLcore.L or L or {}
    local base = LL["Loading mount data"] or "Loading mount data"
    loadingDots = 0
    loadingFrame.msg:SetText(base)
    loadingFrame:Show()
    if loadingTicker then loadingTicker:Cancel() end
    loadingTicker = C_Timer.NewTicker(0.4, function()
        if not loadingFrame or not loadingFrame:IsShown() then return end
        loadingDots = (loadingDots + 1) % 4
        loadingFrame.msg:SetText(base .. string.rep(".", loadingDots))
    end)
end

function MCL_Load:HideLoadingIndicator()

    if loadingTicker then
        loadingTicker:Cancel()
        loadingTicker = nil
    end

    if loadingFrame then loadingFrame:Hide() end
end

function MCL_Load:Init(force, showOnComplete)

    local function proceed()
        local retries = 0
        local repeatCheck
        repeatCheck = function()

            if MCL_Load:PreLoad() then
                if MCLcore.MCL_MF == nil then
                    if not MCLcore.Frames then
                        return false
                    end

                    if not MCLcore.Frames or not MCLcore.Frames.CreateMainFrame then
                        return false
                    end

                    MCLcore.MCL_MF = MCLcore.Frames:CreateMainFrame()
                    MCLcore.MCL_MF:SetShown(false)

                    if MCLcore.Function and MCLcore.Function.initSections then
                        local validationPassed = true

                        if type(MCL_DB) ~= "table" then
                            if MCL_DB ~= nil then
                            -- print("MCL: Corrupted database detected, resetting...")--lnui
                            end

                            MCL_DB = {}
                            validationPassed = false
                        end

                        if type(MOUNTLIST) ~= "table" then
                            if MOUNTLIST ~= nil then
                            end

                            MOUNTLIST = {}
                            validationPassed = false
                        end

                        if type(MCL_PINNED) ~= "table" then
                            if MCL_PINNED ~= nil then
                            end

                            MCL_PINNED = {}
                            validationPassed = false
                        end

                        if type(MCL_SETTINGS) ~= "table" then
                            if MCL_SETTINGS ~= nil then
                            end

                            MCL_SETTINGS = {}
                            validationPassed = false
                        end

                        local success = pcall(MCLcore.Function.initSections, MCLcore.Function)

                        if not success then
                            retries = retries + 1

                            if retries < MAX_INIT_RETRIES then
                                C_Timer.After(1, repeatCheck)
                            else
                                MCL_Load:HideLoadingIndicator()
                            end

                            return false
                        end
                    else
                    end

                    if MCLcore.Function and MCLcore.Function.CleanupInvalidPinnedMounts then
                        MCLcore.Function:CleanupInvalidPinnedMounts()
                    end
                end

                if MCLcore.Function and MCLcore.Function.UpdateCollection then
                    MCLcore.Function:UpdateCollection()
                end

                if showOnComplete and MCLcore.MCL_MF then
                    MCLcore.Frames:OpenMainFrame()
                end

                MCL_Load:HideLoadingIndicator()

                if MCLcore.Toast and MCLcore.Toast.ShowReady then
                    MCLcore.Toast:ShowReady()
                end

                init_load = false
            else
                retries = retries + 1

                if retries < MAX_INIT_RETRIES then
                    C_Timer.After(1, repeatCheck)
                else
                    MCL_Load:HideLoadingIndicator()
                end
            end
        end

        if force then
            load_check = 0
            scanDone = false
            MCLcore.dataLoaded = false
        end

        if not MCLcore.dataLoaded then
            init_load = true
            repeatCheck()
        end
    end

    if not mountInit.initialized then
        PollMountJournalReadiness(function(stable)
            proceed()
        end)
    else
        proceed()
    end
end

function MCL_Load:Toggle()

    if MCLcore.dataLoaded == false then
        MCL_Load:ShowLoadingIndicator()
        MCL_Load:Init(false, true)

        return
    end

    if MCLcore.MCL_MF == nil then
        MCL_Load:ShowLoadingIndicator()
        MCL_Load:Init(false, true)

        return
    else
        if MCLcore.MCL_MF:IsShown() then
            MCLcore.Frames:CloseMainFrame()
        else
            MCLcore.Frames:OpenMainFrame()
        end
    end
end

local f = CreateFrame("Frame")
local login = true

local function EnsureCollectionsLoaded()

    if not C_AddOns.IsAddOnLoaded("Blizzard_Collections") then
        local ok = pcall(C_AddOns.LoadAddOn, "Blizzard_Collections")

        if not ok then
            C_Timer.After(2, EnsureCollectionsLoaded)

            return false
        end
    end

    return true
end

MCLcore.lastBlockedAction = nil
local blockWatcher = CreateFrame("Frame")
blockWatcher:RegisterEvent("ADDON_ACTION_BLOCKED")
blockWatcher:RegisterEvent("ADDON_ACTION_FORBIDDEN")
blockWatcher:SetScript("OnEvent", function(_, event, addon, func)
    if addon ~= MCL then return end
    MCLcore.lastBlockedAction = { event = event, func = func or "?", when = GetTime() }
    print("|cFF1FB7EBMCL|r |cFFFF6060" .. event .. "|r: " .. tostring(func)
        .. " - please report this, it tells us exactly what to guard.")
end)

local function ClearMountFilters()
    if C_AddOns and C_AddOns.IsAddOnLoaded
       and not C_AddOns.IsAddOnLoaded("Blizzard_Collections") then
        return
    end

    if C_MountJournal.SetCollectedFilterSetting then
        pcall(C_MountJournal.SetCollectedFilterSetting, LE_MOUNT_JOURNAL_FILTER_COLLECTED, true)
        pcall(C_MountJournal.SetCollectedFilterSetting, LE_MOUNT_JOURNAL_FILTER_NOT_COLLECTED, true)
    end

    if C_MountJournal.SetSearch then
        pcall(C_MountJournal.SetSearch, "")
    end

    if C_MountJournal.SetAllFactionFilters then
        pcall(C_MountJournal.SetAllFactionFilters, true)
    end

    if C_MountJournal.SetAllTypeFilters then
        pcall(C_MountJournal.SetAllTypeFilters, true)
    end
end

local started = false
local cacheSaveTicker

local function startMCL()
    if started then return end
    started = true

        if MCLcore.C and MCLcore.C.ApplyTheme then
            MCL_SETTINGS = MCL_SETTINGS or {}
            MCLcore.C.ApplyTheme(MCLcore.C.ActiveThemeKey())
        end

        if MCLcore.StylePicker then
            MCLcore.StylePicker:MaybePromptOnLogin()
        end

        EnsureCollectionsLoaded()
        ClearMountFilters()
        LoadPersistentCache()
        PreWarmAllItems()
        MCL_Load:Init()

        if not cacheSaveTicker then
            cacheSaveTicker = C_Timer.NewTicker(60, function()
                SavePersistentCache(false)
            end)
        end

        if MCLcore.InitializeSearch then
            MCLcore.InitializeSearch()
        end

        if MCLcore.MountCard then
            MCLcore.MountCard:CreateMountCard()
        end
end

local function onevent(self, event, arg1, ...)

    if event == "ADDON_LOADED" and MCL == arg1 then
        f:UnregisterEvent("ADDON_LOADED")
        login = nil

        if IsLoggedIn and IsLoggedIn() then
            startMCL()
        end
    elseif event == "PLAYER_LOGIN" then
        f:UnregisterEvent("PLAYER_LOGIN")
        login = nil
        startMCL()
    elseif event == "PLAYER_LOGOUT" then
        SavePersistentCache(true)
    end
end

local deferredResolver = CreateFrame("Frame")
local deferredTicks = 0
local MAX_DEFERRED_TICKS = 40
local deferredRunning = false
local deferredIdleTicks = 0
local MAX_IDLE_TICKS = 4

local function CountUnresolved()
    local pending = 0

    if MCLcore.unresolvedMounts then
        for _ in pairs(MCLcore.unresolvedMounts) do
            pending = pending + 1
        end
    end

    return pending
end

local function RunDeferredResolver()
    if deferredRunning then return end

    --lnui 没有待解析物品就完全不动界面，避免每次打开都整表重建
    if CountUnresolved() == 0 then return end

    deferredRunning = true
    deferredTicks = 0
    deferredIdleTicks = 0

    local function tick()
        deferredTicks = deferredTicks + 1

        if not MCLcore.dataLoaded then
            if deferredTicks < MAX_DEFERRED_TICKS then
                C_Timer.After(3, tick)
            end

            return
        end

        local newlyResolved = 0

        if MCLcore.unresolvedMounts then
            for itemID, info in pairs(MCLcore.unresolvedMounts) do
                local mountID = MCLcore.itemToMountCache[itemID]

                if not mountID then
                    mountID = C_MountJournal.GetMountFromItem(itemID)

                    if mountID then
                        MCLcore.itemToMountCache[itemID] = mountID
                    else
                        C_Item.RequestLoadItemDataByID(itemID)
                    end
                end

                if mountID then
                    MCLcore.unresolvedMounts[itemID] = nil
                    newlyResolved = newlyResolved + 1
                end
            end
        end

        if newlyResolved > 0 then
            deferredIdleTicks = 0

            if MCLcore.Function and MCLcore.Function.initSections and MCLcore.MCL_MF then
                local currentTabName = nil

                if MCLcore.currentlySelectedTab and MCLcore.currentlySelectedTab.section then
                    currentTabName = MCLcore.currentlySelectedTab.section.name
                end

                pcall(MCLcore.Function.initSections, MCLcore.Function)

                if MCLcore.Function.UpdateCollection then
                    pcall(MCLcore.Function.UpdateCollection, MCLcore.Function)
                end

                if currentTabName and MCLcore.MCL_MF_Nav and MCLcore.MCL_MF_Nav.tabs then
                    for _, tab in ipairs(MCLcore.MCL_MF_Nav.tabs) do
                        if tab.section and tab.section.name == currentTabName then
                            pcall(tab.GetScript, tab, "OnClick")

                            if tab:GetScript("OnClick") then
                                pcall(tab:GetScript("OnClick"), tab)
                            end

                            break
                        end
                    end
                end
            end
        elseif MCLcore.Function and MCLcore.Function.UpdateCollection then
            deferredIdleTicks = deferredIdleTicks + 1

            if deferredIdleTicks >= MAX_IDLE_TICKS then
                deferredRunning = false

                return
            end

            pcall(MCLcore.Function.UpdateCollection, MCLcore.Function)
        end

        local stillPending = 0

        if MCLcore.unresolvedMounts then
            for _ in pairs(MCLcore.unresolvedMounts) do
                stillPending = stillPending + 1
            end
        end

        if stillPending > 0 and deferredTicks < MAX_DEFERRED_TICKS then
            C_Timer.After(3, tick)
        else
            deferredRunning = false
        end
    end

    C_Timer.After(5, tick)
end

local itemListener = CreateFrame("Frame")
itemListener:RegisterEvent("GET_ITEM_INFO_RECEIVED")
itemListener:SetScript("OnEvent", function(_, _, itemID)

    if itemID and not MCLcore.itemToMountCache[itemID] then
        local mountID = C_MountJournal.GetMountFromItem(itemID)

        if mountID then
            MCLcore.itemToMountCache[itemID] = mountID
        end
    end

    if MCLcore.unresolvedMounts and not deferredRunning then
        local hasUnresolved = false

        for _ in pairs(MCLcore.unresolvedMounts) do
            hasUnresolved = true
            break
        end

        if hasUnresolved then
            RunDeferredResolver()
        end
    end
end)

f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_LOGOUT")
f:SetScript("OnEvent", onevent)
hooksecurefunc(MCL_Load, "Init", function()
    C_Timer.After(8, function()

        if MCLcore.dataLoaded then
            RunDeferredResolver()
        end
    end)
end)
