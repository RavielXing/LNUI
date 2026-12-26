local _, addon = ...

local EndeavorsData = {}
addon.EndeavorsData = EndeavorsData

local CONST = addon.CONSTANTS.ENDEAVORS

local state = {
    isInNeighborhood = false,
    hasHouse = false,
    ownsHouseElsewhere = false,
    houseGUID = nil,
    houseLevel = 0,
    houseFavor = 0,
    houseFavorNeeded = 0,
    houseFavorTotal = 0,
    houseFavorTotalNeeded = 0,
    maxHouseLevel = 0,
    isMaxLevel = false,
    initiativeInfo = nil,
    taskSnapshots = {},
    sessionProgress = {},
    lastNeighborhoodGUID = nil,
    lastCycleID = nil,
    initiativeDataFresh = false,
}
EndeavorsData.state = state

local zoneCheckTimer = nil
local initiativeUpdateTimer = nil
local initiativePollTicker = nil

local houseListRetryCount = 0
local HOUSE_LIST_MAX_RETRIES = 3

local function ParseTaskProgress(text)
    if not text then return nil, nil end
    local current, max = text:match("(%d+)%s*/%s*(%d+)")
    if current and max then
        return tonumber(current), tonumber(max)
    end
    return nil, nil
end

local function SafeCall(func, ...)
    local ok, result = pcall(func, ...)
    if ok then return result end
    addon:Debug("Endeavors: SafeCall failed:", result)
    return nil
end

local function CheckNeighborhoodZone()
    if not (addon.db and addon.db.endeavors and addon.db.endeavors.enabled) then
        state.isInNeighborhood = false
        return
    end
    local wasInNeighborhood = state.isInNeighborhood
    local isOnMap = C_Housing.IsOnNeighborhoodMap()
    local isInHouse = C_Housing.IsInsideHouseOrPlot()
    state.isInNeighborhood = isOnMap or isInHouse

    addon:Debug("Endeavors: CheckNeighborhoodZone - onMap:", isOnMap, "inHouse:", isInHouse, "was:", wasInNeighborhood, "now:", state.isInNeighborhood)

    if state.isInNeighborhood and not wasInNeighborhood then
        EndeavorsData:OnEnterNeighborhood()
    elseif not state.isInNeighborhood and wasInNeighborhood then
        EndeavorsData:OnLeaveNeighborhood()
    end
end

function EndeavorsData:OnEnterNeighborhood()
    addon:Debug("Endeavors: entered neighborhood")

    C_Housing.GetPlayerOwnedHouses()

    if addon.db and addon.db.endeavors and addon.db.endeavors.showEndeavorProgress then
        C_NeighborhoodInitiative.RequestNeighborhoodInitiativeInfo()
    end

    state.maxHouseLevel = C_Housing.GetMaxHouseLevel() or 0

    addon:FireEvent("ENDEAVORS_ZONE_CHANGED", true)
end

function EndeavorsData:OnLeaveNeighborhood()
    addon:Debug("Endeavors: left neighborhood")

    self:StopInitiativePoll()
    houseListRetryCount = 0

    state.hasHouse = false
    state.ownsHouseElsewhere = false
    state.houseGUID = nil
    state.houseLevel = 0
    state.houseFavor = 0
    state.houseFavorNeeded = 0
    state.houseFavorTotal = 0
    state.houseFavorTotalNeeded = 0
    state.isMaxLevel = false
    state.initiativeInfo = nil
    state.initiativeDataFresh = false
    wipe(state.taskSnapshots)
    state.lastNeighborhoodGUID = nil
    state.lastCycleID = nil

    addon:FireEvent("ENDEAVORS_ZONE_CHANGED", false)
end

local function OnHouseListUpdated(houseInfoList)
    if not state.isInNeighborhood then return end

    if not houseInfoList or #houseInfoList == 0 then
        state.hasHouse = false
        state.ownsHouseElsewhere = false
        state.houseGUID = nil
        addon:FireEvent("ENDEAVORS_HOUSE_LEVEL_UPDATED")
        return
    end

    local neighborhoodGUID = C_Housing.GetCurrentNeighborhoodGUID()
    local matchedHouse = nil

    if neighborhoodGUID then
        for _, houseInfo in ipairs(houseInfoList) do
            if houseInfo.neighborhoodGUID == neighborhoodGUID then
                matchedHouse = houseInfo
                break
            end
        end
    end

    if not matchedHouse and not neighborhoodGUID and houseListRetryCount < HOUSE_LIST_MAX_RETRIES then
        houseListRetryCount = houseListRetryCount + 1
        addon:Debug("Endeavors: neighborhoodGUID nil, retry", houseListRetryCount)
        C_Timer.After(1.0, function()
            if state.isInNeighborhood then
                C_Housing.GetPlayerOwnedHouses()
            end
        end)
        return
    end

    if not matchedHouse then
        state.hasHouse = false
        state.ownsHouseElsewhere = neighborhoodGUID ~= nil
        state.houseGUID = nil
        addon:FireEvent("ENDEAVORS_HOUSE_LEVEL_UPDATED")
        return
    end

    houseListRetryCount = 0
    state.hasHouse = true
    state.ownsHouseElsewhere = false

    if matchedHouse.houseGUID then
        state.houseGUID = matchedHouse.houseGUID
        SafeCall(C_Housing.GetCurrentHouseLevelFavor, state.houseGUID)
    end

    addon:FireEvent("ENDEAVORS_HOUSE_LEVEL_UPDATED")
end

local function OnHouseLevelFavorUpdated(houseLevelFavor)
    if not state.isInNeighborhood then return end
    if not houseLevelFavor then return end
    if houseLevelFavor.houseGUID ~= state.houseGUID then return end

    state.houseLevel = houseLevelFavor.houseLevel or 0
    state.houseFavor = houseLevelFavor.houseFavor or 0
    if state.maxHouseLevel <= 0 then
        state.maxHouseLevel = C_Housing.GetMaxHouseLevel() or 0
    end
    state.isMaxLevel = state.maxHouseLevel > 0 and state.houseLevel >= state.maxHouseLevel

    state.houseFavorTotal = state.houseFavor

    if state.isMaxLevel then
        state.houseFavorNeeded = 0
        state.houseFavorTotalNeeded = 0
    else
        local favorForCurrent = SafeCall(C_Housing.GetHouseLevelFavorForLevel, state.houseLevel) or 0
        local favorForNext = SafeCall(C_Housing.GetHouseLevelFavorForLevel, state.houseLevel + 1)

        if favorForNext then
            state.houseFavorTotalNeeded = favorForNext
            state.houseFavor = state.houseFavor - favorForCurrent
            state.houseFavorNeeded = favorForNext - favorForCurrent
        else
            state.houseFavorTotalNeeded = 0
            state.houseFavorNeeded = 0
        end
    end

    addon:FireEvent("ENDEAVORS_HOUSE_LEVEL_UPDATED")
end

local function OnHouseLevelChanged()
    if not state.isInNeighborhood or not state.houseGUID then return end
    SafeCall(C_Housing.GetCurrentHouseLevelFavor, state.houseGUID)
end

local function DiffTaskProgress(info)
    if not info or not info.tasks then return false end

    local function ApplyTaskDetails(entry, task)
        entry.ID = task.ID
        entry.description = task.description or ""
        entry.timesCompleted = task.timesCompleted or 0
        entry.rewardQuestID = task.rewardQuestID or 0
        entry.taskType = task.taskType
        entry.requirementsList = task.requirementsList
        entry.tracked = task.tracked
        entry.completed = task.completed
        entry.supersedes = task.supersedes
    end

    local hasChanges = false
    for _, task in ipairs(info.tasks) do
        local taskID = task.ID
        if taskID then
            local current, max
            if task.requirementsList then
                for _, reqEntry in ipairs(task.requirementsList) do
                    current, max = ParseTaskProgress(reqEntry.requirementText)
                    if current and max then break end
                end
            end
            if current and max then
                local oldSnapshot = state.taskSnapshots[taskID]
                local isCompleted = task.completed
                local prevProgress = state.sessionProgress[taskID]

                if oldSnapshot then
                    local delta = current - oldSnapshot.current
                    if delta > 0 or (isCompleted and not (prevProgress and prevProgress.completed)) then
                        hasChanges = true
                        state.sessionProgress[taskID] = {
                            taskName = task.taskName or "",
                            current = current,
                            max = max,
                            lastChangedTime = GetTime(),
                            delta = (prevProgress and prevProgress.delta or 0) + math.max(delta, 0),
                        }
                        ApplyTaskDetails(state.sessionProgress[taskID], task)

                        if isCompleted then
                            addon:FireEvent("ENDEAVORS_TASK_COMPLETED", task.taskName or "")
                        end
                    elseif prevProgress then
                        prevProgress.current = current
                        prevProgress.max = max
                        ApplyTaskDetails(prevProgress, task)
                    end
                end

                state.taskSnapshots[taskID] = { current = current, max = max }
            end
        end
    end

    return hasChanges
end

local function OnInitiativeUpdated()
    addon:Debug("Endeavors: OnInitiativeUpdated - isInNeighborhood:", state.isInNeighborhood)
    if not state.isInNeighborhood then return end

    local info = C_NeighborhoodInitiative.GetNeighborhoodInitiativeInfo()
    addon:Debug("Endeavors: info:", info ~= nil, "isLoaded:", info and info.isLoaded, "tasks:", info and info.tasks and #info.tasks or 0)
    if not info or not info.isLoaded then return end

    state.initiativeInfo = info

    local scopeChanged = info.neighborhoodGUID and info.currentCycleID
        and (state.lastNeighborhoodGUID ~= info.neighborhoodGUID or state.lastCycleID ~= info.currentCycleID)
    if scopeChanged then
        wipe(state.taskSnapshots)
        wipe(state.sessionProgress)
        state.lastNeighborhoodGUID = info.neighborhoodGUID
        state.lastCycleID = info.currentCycleID
    end

    state.initiativeDataFresh = true

    if addon.db and addon.db.settings and addon.db.settings.debugMode then
        local snapshotCount = 0
        for _ in pairs(state.taskSnapshots) do snapshotCount = snapshotCount + 1 end
        addon:Debug("Endeavors: pre-diff snapshots:", snapshotCount)
    end

    local hasChanges = DiffTaskProgress(info)

    if addon.db and addon.db.settings and addon.db.settings.debugMode then
        local afterCount = 0
        for _ in pairs(state.taskSnapshots) do afterCount = afterCount + 1 end
        local progressCount = 0
        for _ in pairs(state.sessionProgress) do progressCount = progressCount + 1 end
        addon:Debug("Endeavors: post-diff snapshots:", afterCount, "sessionProgress:", progressCount, "hasChanges:", hasChanges)
    end

    addon:FireEvent("ENDEAVORS_INITIATIVE_UPDATED", hasChanges)
end

local function ScheduleInitiativeUpdate()
    if initiativeUpdateTimer then initiativeUpdateTimer:Cancel() end
    initiativeUpdateTimer = C_Timer.NewTimer(CONST.UPDATE_DEBOUNCE, OnInitiativeUpdated)
end

local function OnTaskCompleted()
    addon:Debug("Endeavors: INITIATIVE_TASK_COMPLETED fired, isInNeighborhood:", state.isInNeighborhood)
    if not state.isInNeighborhood then return end
    C_NeighborhoodInitiative.RequestNeighborhoodInitiativeInfo()
end

function EndeavorsData:IsInNeighborhood()
    return state.isInNeighborhood
end

function EndeavorsData:RecheckNeighborhoodZone()
    CheckNeighborhoodZone()
end

function EndeavorsData:HasHouse()
    return state.hasHouse
end

function EndeavorsData:IsVisitingOtherNeighborhood()
    return state.ownsHouseElsewhere and not state.hasHouse
end

function EndeavorsData:GetHouseLevel()
    return state.houseLevel
end

function EndeavorsData:IsMaxLevel()
    return state.isMaxLevel
end

function EndeavorsData:GetHouseXPProgress()
    if state.isMaxLevel then
        return 1, 1, true
    end
    if not state.houseFavorNeeded or state.houseFavorNeeded <= 0 then
        return 0, 1, false
    end
    return state.houseFavor, state.houseFavorNeeded, false
end

function EndeavorsData:GetHouseXPTotal()
    return state.houseFavorTotal, state.houseFavorTotalNeeded
end

function EndeavorsData:GetInitiativeInfo()
    return state.initiativeInfo
end

function EndeavorsData:GetTaskCompletionCount(taskID, taskName)
    local tasksByID = {}
    local info = state.initiativeInfo
    if info and info.tasks then
        for _, task in ipairs(info.tasks) do
            if task.ID then
                tasksByID[task.ID] = task
            end
        end
    end

    local task = taskID and (tasksByID[taskID] or state.sessionProgress[taskID])
    if not task and taskName and info and info.tasks then
        for _, candidate in ipairs(info.tasks) do
            if candidate.taskName == taskName and (not candidate.supersedes or candidate.supersedes == 0) then
                task = candidate
                break
            end
        end
    end

    if not task then
        return 0, false
    end

    local current = task
    local seen = {}
    while current and current.supersedes and current.supersedes ~= 0 do
        local currentID = current.ID
        if currentID then
            if seen[currentID] then break end
            seen[currentID] = true
        end

        local parent = tasksByID[current.supersedes] or state.sessionProgress[current.supersedes]
        if not parent then break end
        current = parent
    end

    return tonumber((current or task).timesCompleted) or 0, true
end

function EndeavorsData:IsInitiativeEnabled()
    return C_NeighborhoodInitiative.IsInitiativeEnabled()
end

function EndeavorsData:GetAvailableHouseXP()
    local fn = C_NeighborhoodInitiative and C_NeighborhoodInitiative.GetAvailableHouseXP
    if not fn then return 0 end
    local ok, value = pcall(fn)
    if not ok or type(value) ~= "number" then return 0 end
    return value
end

function EndeavorsData:GetActiveTasks()
    if not state.initiativeDataFresh then return {} end

    local now = GetTime()
    local result = {}

    for taskID, entry in pairs(state.sessionProgress) do
        local age = now - entry.lastChangedTime
        if age < CONST.TASK_FADE_TIMEOUT and entry.delta > 0 and not entry.completed then
            result[#result + 1] = {
                taskID = taskID,
                taskName = entry.taskName,
                current = entry.current,
                max = entry.max,
                age = age,
                lastChangedTime = entry.lastChangedTime,
                timesCompleted = entry.timesCompleted,
                rewardQuestID = entry.rewardQuestID,
                taskType = entry.taskType,
                description = entry.description,
                requirementsList = entry.requirementsList,
                tracked = entry.tracked,
                completed = entry.completed,
                supersedes = entry.supersedes,
            }
        end
    end

    table.sort(result, function(a, b)
        return a.lastChangedTime > b.lastChangedTime
    end)

    if next(state.sessionProgress) and #result == 0 then
        for taskID, entry in pairs(state.sessionProgress) do
            local age = now - entry.lastChangedTime
            addon:Debug("Endeavors: filtered task", taskID, "delta:", entry.delta, "age:", string.format("%.1f", age), "limit:", CONST.TASK_FADE_TIMEOUT, "completed:", entry.completed)
        end
    end

    return result
end

function EndeavorsData:PruneExpiredTasks()
    local now = GetTime()
    local pruned = false

    for taskID, entry in pairs(state.sessionProgress) do
        if (now - entry.lastChangedTime) >= CONST.TASK_FADE_TIMEOUT then
            state.sessionProgress[taskID] = nil
            pruned = true
        end
    end

    return pruned
end

function EndeavorsData:StartInitiativePoll()
    if initiativePollTicker then return end
    if not state.isInNeighborhood then return end
    initiativePollTicker = C_Timer.NewTicker(CONST.INITIATIVE_POLL_INTERVAL, function()
        if not state.isInNeighborhood then
            EndeavorsData:StopInitiativePoll()
            return
        end
        C_NeighborhoodInitiative.RequestNeighborhoodInitiativeInfo()
    end)
end

function EndeavorsData:StopInitiativePoll()
    if initiativePollTicker then
        initiativePollTicker:Cancel()
        initiativePollTicker = nil
    end
end

function addon:OpenHousingDashboard(tabID, hideMainFrame)
    if InCombatLockdown() then return end
    if PlayerIsTimerunning()
        or not C_Housing.IsHousingServiceEnabled()
        or C_PlayerInfo.IsPlayerNPERestricted() then
        return
    end
    if not HousingDashboardFrame then
        pcall(C_AddOns.LoadAddOn, "Blizzard_HousingDashboard")
    end
    if not HousingDashboardFrame then return end

    local function SetDashboardTab(dashboardFrame, tab)
        local setTab = dashboardFrame and dashboardFrame.SetTab
        if type(setTab) ~= "function" or tab == nil then return false end
        return pcall(setTab, dashboardFrame, tab)
    end

    if hideMainFrame and self.MainFrame then
        self.MainFrame:Hide()
    end
    ShowUIPanel(HousingDashboardFrame)
    if not SetDashboardTab(HousingDashboardFrame, HousingDashboardFrame.houseInfoTab) then return end
    local contentFrame = HousingDashboardFrame.HouseInfoContent
        and HousingDashboardFrame.HouseInfoContent.ContentFrame
    if contentFrame then
        if not contentFrame.tabsInitialized then
            pcall(contentFrame.Initialize, contentFrame)
        end
        if contentFrame[tabID] then
            SetDashboardTab(contentFrame, contentFrame[tabID])
        end
    end
end

local function ScheduleZoneCheck()
    if zoneCheckTimer then zoneCheckTimer:Cancel() end
    zoneCheckTimer = C_Timer.NewTimer(CONST.ZONE_CHECK_DEBOUNCE, CheckNeighborhoodZone)
end

addon:RegisterWoWEvent("ZONE_CHANGED_NEW_AREA", ScheduleZoneCheck)
addon:RegisterWoWEvent("ZONE_CHANGED",          ScheduleZoneCheck)
addon:RegisterWoWEvent("ZONE_CHANGED_INDOORS",  ScheduleZoneCheck)
addon:RegisterWoWEvent("PLAYER_MAP_CHANGED",    ScheduleZoneCheck)

addon:RegisterWoWEvent("PLAYER_ENTERING_WORLD", function()
    C_Timer.After(1.0, CheckNeighborhoodZone)
end)

addon:RegisterWoWEvent("HOUSE_PLOT_ENTERED", function()
    if zoneCheckTimer then zoneCheckTimer:Cancel() end
    zoneCheckTimer = nil
    CheckNeighborhoodZone()
end)

addon:RegisterWoWEvent("HOUSE_PLOT_EXITED", ScheduleZoneCheck)

addon:RegisterWoWEvent("PLAYER_HOUSE_LIST_UPDATED", OnHouseListUpdated)
addon:RegisterWoWEvent("HOUSE_LEVEL_FAVOR_UPDATED", OnHouseLevelFavorUpdated)
addon:RegisterWoWEvent("HOUSE_LEVEL_CHANGED", OnHouseLevelChanged)

addon:RegisterWoWEvent("NEIGHBORHOOD_INITIATIVE_UPDATED", ScheduleInitiativeUpdate)
addon:RegisterWoWEvent("INITIATIVE_TASKS_TRACKED_LIST_CHANGED", ScheduleInitiativeUpdate)
addon:RegisterWoWEvent("INITIATIVE_TASKS_TRACKED_UPDATED", ScheduleInitiativeUpdate)
addon:RegisterWoWEvent("INITIATIVE_TASK_COMPLETED", OnTaskCompleted)
