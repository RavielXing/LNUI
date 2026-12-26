local _, addon = ...

addon.TimewalkingWeek = {}
local TimewalkingWeek = addon.TimewalkingWeek

local UNKNOWN_RETRY_SECONDS = 60
local MAX_MONTH_OFFSET = 1
local HOLIDAY_CALENDAR_TYPE = "HOLIDAY"
local TIME_FIELDS = { "year", "month", "monthDay", "hour", "minute" }

local VENDOR_EXPANSION = {
    [234555] = "CLASSIC",
    [98685] = "TBC",
    [98690] = "WRATH",
    [101759] = "CATA",
    [118828] = "MOP",
    [239840] = "BFA",
    [252687] = "SL",
    [255019] = "DF",
}

local HOLIDAY_EXPANSION = {
    [1508] = "CLASSIC", [1583] = "CLASSIC", [1584] = "CLASSIC", [1585] = "CLASSIC",
    [559] = "TBC", [622] = "TBC", [624] = "TBC", [623] = "TBC",
    [562] = "WRATH", [616] = "WRATH", [618] = "WRATH", [617] = "WRATH",
    [587] = "CATA", [628] = "CATA", [630] = "CATA", [629] = "CATA",
    [643] = "MOP", [652] = "MOP", [656] = "MOP", [654] = "MOP",
    [1056] = "WOD", [1063] = "WOD", [1065] = "WOD", [1068] = "WOD",
    [1263] = "LEGION", [1265] = "LEGION", [1267] = "LEGION", [1269] = "LEGION",
    [1271] = "LEGION", [1273] = "LEGION", [1275] = "LEGION", [1277] = "LEGION",
    [1669] = "BFA", [1667] = "BFA", [1668] = "BFA", [1666] = "BFA",
    [1703] = "SL", [1705] = "SL", [1709] = "SL", [1707] = "SL",
    [1722] = "DF", [1720] = "DF", [1721] = "DF", [1719] = "DF",
}

local state = { dayKey = nil, known = false, active = {}, retryAt = 0 }

local function IsSecret(value)
    return type(issecretvalue) == "function" and issecretvalue(value)
end

local function CanReadTable(tbl)
    if type(tbl) ~= "table" or IsSecret(tbl) then return false end
    return type(canaccesstable) ~= "function" or canaccesstable(tbl)
end

local function IsChatLockdown()
    return C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() == true
end

local function ReadHolidayRow(monthOffset, day, index)
    local event = C_Calendar.GetDayEvent(monthOffset, day, index)
    if event == nil then return true, nil, nil, true end
    if not CanReadTable(event) then return false end
    local calendarType, eventID, title = event.calendarType, event.eventID, event.title
    if IsSecret(calendarType) or IsSecret(eventID) or IsSecret(title) then return false end
    if calendarType ~= HOLIDAY_CALENDAR_TYPE then return true end
    return true, eventID, title, nil, event
end

local function ScanDay(monthOffset, day, isRecent, scan)
    local count = C_Calendar.GetNumDayEvents(monthOffset, day)
    if type(count) ~= "number" or IsSecret(count) then return false end
    for index = 1, count do
        local ok, eventID, title, missing = ReadHolidayRow(monthOffset, day, index)
        if not ok or (missing and isRecent) then return false end
        if eventID then
            local expansion = HOLIDAY_EXPANSION[eventID]
            if expansion then
                scan.seen = true
                if type(title) == "string" then scan.timewalkingTitles[title] = true end
                if isRecent then scan.active[expansion] = true end
            elseif isRecent and type(title) == "string" then
                scan.recentUnknownTitles[#scan.recentUnknownTitles + 1] = title
            end
        end
    end
    return true
end

local function GetMonthInfo(monthOffset)
    local info = C_Calendar.GetMonthInfo(monthOffset)
    if not CanReadTable(info) or type(info.month) ~= "number" or type(info.year) ~= "number"
        or type(info.numDays) ~= "number" then
        return nil
    end
    return info
end

local function GetTodayOffset(now, viewed)
    local todayOffset = (now.year - viewed.year) * 12 + (now.month - viewed.month)
    if todayOffset < -MAX_MONTH_OFFSET or todayOffset > MAX_MONTH_OFFSET then return nil end
    return todayOffset
end

local function ScanCalendar(now)
    if IsChatLockdown() then return nil end
    local viewed = GetMonthInfo(0)
    if not viewed then return nil end

    local todayOffset = GetTodayOffset(now, viewed)
    if not todayOffset then return nil end

    local today = now.monthDay
    local scan = { seen = false, active = {}, timewalkingTitles = {}, recentUnknownTitles = {} }

    if today == 1 then
        if todayOffset - 1 < -MAX_MONTH_OFFSET then return nil end
        local previous = GetMonthInfo(todayOffset - 1)
        if not previous or not ScanDay(todayOffset - 1, previous.numDays, true, scan) then return nil end
    end

    for monthOffset = todayOffset, math.min(todayOffset + 1, MAX_MONTH_OFFSET) do
        local month = GetMonthInfo(monthOffset)
        if not month then return nil end
        for day = 1, month.numDays do
            local isRecent = monthOffset == todayOffset and (day == today or day == today - 1)
            if not ScanDay(monthOffset, day, isRecent, scan) then return nil end
        end
    end

    for _, title in ipairs(scan.recentUnknownTitles) do
        if scan.timewalkingTitles[title] then
            return false, scan.active
        end
    end
    return scan.seen, scan.active
end

local function MarkUnknown()
    state.known = false
    state.active = {}
    state.dayKey = nil
    state.retryAt = GetTime() + UNKNOWN_RETRY_SECONDS
end

function TimewalkingWeek:Refresh()
    if not C_Calendar or not C_DateAndTime then return end
    local now = C_DateAndTime.GetCurrentCalendarTime()
    if not CanReadTable(now) or type(now.year) ~= "number" or type(now.month) ~= "number"
        or type(now.monthDay) ~= "number" then
        MarkUnknown()
        return
    end

    local dayKey = now.year * 10000 + now.month * 100 + now.monthDay
    if state.dayKey == dayKey then return end
    if GetTime() < state.retryAt then return end

    local known, active = ScanCalendar(now)
    if not known then
        MarkUnknown()
        return
    end

    state.known = true
    state.active = active
    state.dayKey = dayKey
end

function TimewalkingWeek:GetRetryDelay()
    if not C_Calendar or not C_DateAndTime then return nil end
    if state.dayKey ~= nil or state.retryAt == 0 then return nil end
    return math.max(0, state.retryAt - GetTime())
end

local function CopyTime(source)
    if not CanReadTable(source) then return nil end
    local copy = {}
    for _, field in ipairs(TIME_FIELDS) do
        local value = source[field]
        if IsSecret(value) or type(value) ~= "number" then return nil end
        copy[field] = value
    end
    return copy
end

local function ReadEndFromTomorrow(todayOffset, today, eventID)
    local month = GetMonthInfo(todayOffset)
    if not month then return nil end
    local monthOffset, day = todayOffset, today + 1
    if day > month.numDays then
        monthOffset, day = todayOffset + 1, 1
        if monthOffset > MAX_MONTH_OFFSET then return nil end
    end
    local count = C_Calendar.GetNumDayEvents(monthOffset, day)
    if type(count) ~= "number" or IsSecret(count) then return nil end
    for index = 1, count do
        local ok, rowEventID, _, _, event = ReadHolidayRow(monthOffset, day, index)
        if ok and rowEventID == eventID then return CopyTime(event.endTime) end
    end
    return nil
end

local function IsSameDate(a, b)
    return a.monthDay == b.monthDay and a.month == b.month and a.year == b.year
end

function TimewalkingWeek:ReadTodayHolidays()
    if not C_Calendar or not C_DateAndTime then return nil end
    local now = CopyTime(C_DateAndTime.GetCurrentCalendarTime())
    if not now then return nil end
    if IsChatLockdown() then return now end

    local viewed = GetMonthInfo(0)
    local todayOffset = viewed and GetTodayOffset(now, viewed)
    if not todayOffset then return now end
    local count = C_Calendar.GetNumDayEvents(todayOffset, now.monthDay)
    if type(count) ~= "number" or IsSecret(count) then return now end

    local rows, partial = {}, false
    for index = 1, count do
        local ok, eventID, title, missing, event = ReadHolidayRow(todayOffset, now.monthDay, index)
        if not ok or missing then
            partial = true
        elseif eventID then
            local startTime, endTime = CopyTime(event.startTime), CopyTime(event.endTime)
            if startTime and endTime and IsSameDate(startTime, endTime) then
                endTime = ReadEndFromTomorrow(todayOffset, now.monthDay, eventID) or endTime
            end
            rows[#rows + 1] = {
                eventID = eventID,
                title = type(title) == "string" and title or nil,
                expansion = HOLIDAY_EXPANSION[eventID],
                startTime = startTime,
                endTime = endTime,
            }
        end
    end
    return now, rows, partial
end

function TimewalkingWeek:GetExpansionVendors(expansion)
    local npcIds = {}
    for npcId, vendorExpansion in pairs(VENDOR_EXPANSION) do
        if vendorExpansion == expansion then npcIds[#npcIds + 1] = npcId end
    end
    table.sort(npcIds)
    return npcIds
end

function TimewalkingWeek:GetVendorExpansion(npcId)
    return VENDOR_EXPANSION[npcId]
end

function TimewalkingWeek:GetVendorExpansions()
    local seen, expansions = {}, {}
    for _, expansion in pairs(VENDOR_EXPANSION) do
        if not seen[expansion] then
            seen[expansion] = true
            expansions[#expansions + 1] = expansion
        end
    end
    local order = addon.CONSTANTS.EXPANSION_ORDER
    table.sort(expansions, function(a, b)
        return order["EXPANSION_" .. a] > order["EXPANSION_" .. b]
    end)
    return expansions
end

function TimewalkingWeek:IsTimewalkingVendor(npcId)
    return self:GetVendorExpansion(npcId) ~= nil
end

local labelColor
function TimewalkingWeek:GetLabelColor()
    labelColor = labelColor or CreateColor(unpack(addon.CONSTANTS.COLORS.TEXT_TERTIARY))
    return labelColor
end

function TimewalkingWeek:GetLabelSuffix(npcId)
    if not self:IsTimewalkingVendor(npcId) then return "" end
    return " " .. self:GetLabelColor():WrapTextInColorCode("(" .. addon.L["VENDOR_TIMEWALKING_WEEK_ONLY"] .. ")")
end

function TimewalkingWeek:IsVendorOffWeek(npcId)
    local expansion = self:GetVendorExpansion(npcId)
    if not expansion or not state.known then return false end
    return not state.active[expansion]
end
