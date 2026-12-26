local _, addon = ...

addon.LimitedEvents = {}
local LimitedEvents = addon.LimitedEvents

local TimewalkingWeek = addon.TimewalkingWeek
local TIMER = addon.CONSTANTS.TIMER

local MINUTES_PER_DAY = 24 * 60
local BOUNDARY_SLACK_SECONDS = 5

local HOLIDAY_CATEGORY = "drop"

local HOLIDAY_SOURCES = {
    [141] = "Feast of Winter Veil (seasonal event)",
    [324] = "Hallow's End (seasonal event)",
    [372] = "Brewfest (seasonal event)",
}

local lastKnown = {}
local publishedSignature = ""

local loginAt
local ownershipPending = false
local calendarRequested = false
local checkTimer, boundaryTimer, retryTimer

local function ToDayNumber(date)
    local year, month = date.year, date.month
    if month <= 2 then
        year, month = year - 1, month + 12
    end
    return 365 * year + math.floor(year / 4) - math.floor(year / 100) + math.floor(year / 400)
        + math.floor((153 * (month - 3) + 2) / 5) + date.monthDay
end

local function ToMinutes(date)
    return ToDayNumber(date) * MINUTES_PER_DAY + date.hour * 60 + date.minute
end

local function DescribeRow(row)
    local sourceName = HOLIDAY_SOURCES[row.eventID]
    if sourceName then
        return {
            key = "HOLIDAY_" .. row.eventID,
            category = HOLIDAY_CATEGORY,
            sourceName = sourceName,
            title = row.title or addon:GetLocalizedSourceName(sourceName),
        }
    end
    if row.expansion and #TimewalkingWeek:GetExpansionVendors(row.expansion) > 0 then
        return {
            key = "TIMEWALKING_" .. row.expansion,
            expansion = row.expansion,
            title = string.format(addon.L["LIMITED_EVENT_TIMEWALKING"], addon.L["EXPANSION_" .. row.expansion]),
        }
    end
    return nil
end

local function ReadRunning()
    local now, rows, partial = TimewalkingWeek:ReadTodayHolidays()
    if not now then return {}, nil end

    local nowMinutes, today = ToMinutes(now), ToDayNumber(now)
    local status = { nowMinutes = nowMinutes }
    local byKey = {}
    for _, row in ipairs(rows or {}) do
        local event = DescribeRow(row)
        if event and row.startTime and row.endTime and ToDayNumber(row.endTime) > ToDayNumber(row.startTime) then
            event.startsAt = ToMinutes(row.startTime)
            event.endsAt, event.endDay = ToMinutes(row.endTime), ToDayNumber(row.endTime)
            local listed = byKey[event.key]
            if nowMinutes < event.startsAt then
                status.nextStart = math.min(status.nextStart or event.startsAt, event.startsAt)
            elseif nowMinutes < event.endsAt and (not listed or listed.endsAt < event.endsAt) then
                byKey[event.key] = event
            end
        elseif event then
            partial = true
        end
    end

    status.complete = rows ~= nil and not partial
    if not status.complete then
        for _, event in ipairs(lastKnown) do
            if not byKey[event.key] and nowMinutes < event.endsAt then
                byKey[event.key] = event
            end
        end
    end

    local events = {}
    for _, event in pairs(byKey) do
        event.daysLeft = event.endDay - today
        events[#events + 1] = event
    end
    table.sort(events, function(a, b)
        if a.endsAt ~= b.endsAt then return a.endsAt < b.endsAt end
        return a.key < b.key
    end)
    lastKnown = events
    return events, status
end

local function GetSignature(events)
    local parts = {}
    for _, event in ipairs(events) do
        parts[#parts + 1] = string.format("%s:%d:%d", event.key, event.endsAt, event.daysLeft)
    end
    return table.concat(parts, "|")
end

local ScheduleCheck

function LimitedEvents:GetRunning()
    local events = ReadRunning()
    if GetSignature(events) ~= publishedSignature then ScheduleCheck() end
    return events
end

function LimitedEvents:GetEndsText(event)
    local L = addon.L
    if event.daysLeft <= 0 then return L["LIMITED_EVENT_ENDS_TODAY"] end
    if event.daysLeft == 1 then return L["LIMITED_EVENT_ENDS_TOMORROW"] end
    return string.format(L["LIMITED_EVENT_ENDS_DAYS"], event.daysLeft)
end

local function GetHolidayDecorIds(event)
    for _, source in ipairs(addon.DropSourceData and addon.DropSourceData[event.category] or {}) do
        if source.sourceName == event.sourceName then
            return addon:FilterVisibleDecorIds(source.decorIds)
        end
    end
    return {}
end

local function GetTimewalkingDecorIds(event)
    local decorIds, seen = {}, {}
    for _, npcId in ipairs(TimewalkingWeek:GetExpansionVendors(event.expansion)) do
        local vendor = addon.vendorIndex and addon.vendorIndex[npcId]
        for _, decorId in ipairs(vendor and vendor.decorIds or {}) do
            if not seen[decorId] and addon:IsVendorDecorResolvable(decorId) and addon:ShouldDisplayDecor(decorId) then
                seen[decorId] = true
                decorIds[#decorIds + 1] = decorId
            end
        end
    end
    return decorIds
end

function LimitedEvents:GetSeller(event, decorId)
    if not event.expansion then return nil end
    for _, npcId in ipairs(TimewalkingWeek:GetExpansionVendors(event.expansion)) do
        local vendor = addon.vendorIndex and addon.vendorIndex[npcId]
        if vendor and tContains(vendor.decorIds, decorId) then return npcId, vendor.npcName end
    end
    return nil
end

function LimitedEvents:GetProgress(event)
    local progress = { missing = {}, owned = {}, total = 0, unresolved = 0 }
    for _, decorId in ipairs(event.expansion and GetTimewalkingDecorIds(event) or GetHolidayDecorIds(event)) do
        local record = addon:ResolveRecord(decorId)
        local list = record and record.isCollected and progress.owned or progress.missing
        list[#list + 1] = decorId
        progress.total = progress.total + 1
        if not record then progress.unresolved = progress.unresolved + 1 end
    end
    return progress
end

local function IsOwnershipSettled()
    return addon.dataLoaded and not ownershipPending and not addon:HasIncompleteCatalog()
end

local function WasAnnounced(announced, event)
    local endDay = announced[event.key]
    return type(endDay) == "number" and math.abs(endDay - event.endDay) <= 1
end

local function AnnounceEvents(events, nowMinutes)
    local db = addon.db
    if not db or not db.settings.announceLimitedEvents then return false end

    local loginMinutes = math.floor(nowMinutes + 1 - (GetTime() - loginAt) / 60)
    local announced = db.limitedEvents.announced
    local pending = {}
    for _, event in ipairs(events) do
        if event.startsAt <= loginMinutes and not WasAnnounced(announced, event) then
            pending[#pending + 1] = event
        end
    end
    if #pending == 0 then return false end
    if not IsOwnershipSettled() then return true end

    local waiting = false
    for _, event in ipairs(pending) do
        local progress = LimitedEvents:GetProgress(event)
        if progress.unresolved > 0 then
            waiting = true
        elseif #progress.missing > 0 then
            addon:Print(string.format(addon.L["LIMITED_EVENT_CHAT"], event.title,
                LimitedEvents:GetEndsText(event), #progress.missing, progress.total))
            announced[event.key] = event.endDay
        end
    end
    return waiting
end

local RunCheck

local function ScheduleBoundary(events, status)
    if boundaryTimer then boundaryTimer:Cancel() end
    local boundary = (math.floor(status.nowMinutes / MINUTES_PER_DAY) + 1) * MINUTES_PER_DAY
    if status.nextStart then boundary = math.min(boundary, status.nextStart) end
    for _, event in ipairs(events) do
        boundary = math.min(boundary, event.endsAt)
    end
    boundaryTimer = C_Timer.NewTimer((boundary - status.nowMinutes) * 60 + BOUNDARY_SLACK_SECONDS, function()
        boundaryTimer = nil
        RunCheck()
    end)
end

local function IsLoginWindowOpen()
    return loginAt ~= nil and GetTime() - loginAt < TIMER.LIMITED_EVENTS_LOGIN_WINDOW
end

RunCheck = function()
    local events, status = ReadRunning()
    if status then ScheduleBoundary(events, status) end

    local signature = GetSignature(events)
    if signature ~= publishedSignature then
        publishedSignature = signature
        addon:FireEvent(addon.Events.LIMITED_EVENTS_CHANGED)
    end

    local loggingIn = IsLoginWindowOpen()
    local retry = not status or not status.complete
    if loggingIn and status then
        if status.complete and #events == 0 and not calendarRequested then
            calendarRequested = true
            C_Calendar.OpenCalendar()
            retry = true
        end
        if AnnounceEvents(events, status.nowMinutes) then retry = true end
    end

    if retry and not retryTimer then
        local delay = loggingIn and TIMER.LIMITED_EVENTS_LOGIN_RETRY or TIMER.LIMITED_EVENTS_RETRY
        retryTimer = C_Timer.NewTimer(delay, function()
            retryTimer = nil
            RunCheck()
        end)
    end
end

ScheduleCheck = function()
    if checkTimer then return end
    checkTimer = C_Timer.NewTimer(TIMER.LIMITED_EVENTS_CHECK_DELAY, function()
        checkTimer = nil
        RunCheck()
    end)
end

addon:RegisterWoWEvent("PLAYER_ENTERING_WORLD", function()
    loginAt = loginAt or GetTime()
    ScheduleCheck()
end)

addon:RegisterWoWEvent("CALENDAR_UPDATE_EVENT_LIST", ScheduleCheck)

addon:RegisterWoWEvent("HOUSING_STORAGE_UPDATED", function()
    if addon.dataLoaded or addon.loadingInProgress then ownershipPending = true end
end)

addon:RegisterWoWEvent("HOUSING_STORAGE_ENTRY_UPDATED", function()
    if not addon.dataLoaded and addon.loadingInProgress then ownershipPending = true end
end)

addon:RegisterInternalEvent(addon.Events.RECORD_OWNERSHIP_UPDATED, function(_, _, updateKind)
    if updateKind == "bulk" then ownershipPending = false end
end)

addon:RegisterInternalEvent(addon.Events.DATA_LOADED, ScheduleCheck)
