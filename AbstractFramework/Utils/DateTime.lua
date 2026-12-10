local AF = select(2, ...)
local L = AF.L
local format = string.format
local date, time = date, time
local weekdays = {
    _G.WEEKDAY_SUNDAY, _G.WEEKDAY_MONDAY, _G.WEEKDAY_TUESDAY, _G.WEEKDAY_WEDNESDAY, _G.WEEKDAY_THURSDAY, _G.WEEKDAY_FRIDAY, _G.WEEKDAY_SATURDAY
}
local months = {
    _G.MONTH_JANUARY, _G.MONTH_FEBRUARY, _G.MONTH_MARCH, _G.MONTH_APRIL, _G.MONTH_MAY, _G.MONTH_JUNE,
    _G.MONTH_JULY, _G.MONTH_AUGUST, _G.MONTH_SEPTEMBER, _G.MONTH_OCTOBER, _G.MONTH_NOVEMBER, _G.MONTH_DECEMBER
}

function AF.FormatTime(sec, format)
    format = format or "%Y/%m/%d %H:%M:%S"

    return date(format, sec)
end

function AF.GetDateString(sec)
    return date("%Y%m%d", sec)
end

function AF.GetDateSeconds(dateStr)
    if type(dateStr) ~= "string" then return end
    local year, month, day = dateStr:match("(%d%d%d%d)(%d%d)(%d%d)")
    if not (year and month and day) then return end

    return time({year = year, month = month, day = day, hour = 0, min = 0, sec = 0})
end

function AF.GetDateTable(sec)
    local t = date("*t", sec)
    t.weekdayName = weekdays[t.wday]
    t.monthName = months[t.month]

    return t
end

function AF.GetNextDaySeconds(asRemaining)
    local now = time()
    local tomorrow = date("*t", now)
    tomorrow.day = tomorrow.day + 1
    tomorrow.hour = 0
    tomorrow.min = 0
    tomorrow.sec = 0

    if asRemaining then
        return time(tomorrow) - now
    else
        return time(tomorrow)
    end
end

function AF.IsToday(sec, useServerTime)

    if type(sec) ~= "number" then
        return false
    end

    local today = date("%Y%m%d", useServerTime and time() or GetServerTime())
    local dateStr = date("%Y%m%d", sec)

    return today == dateStr
end

local SEC = _G.SPELL_DURATION_SEC
local MIN = _G.SPELL_DURATION_MIN
local HOURS = _G.SPELL_DURATION_HOURS
local DAYS = _G.SPELL_DURATION_DAYS
local INT_SEC = _G.INT_SPELL_DURATION_SEC
local INT_MIN = _G.INT_SPELL_DURATION_MIN
local INT_HOURS = _G.INT_SPELL_DURATION_HOURS
local INT_DAYS = _G.INT_SPELL_DURATION_DAYS

function AF.FormatDuration(sec)

    if sec > 86400 then
        return format(DAYS, AF.RoundToDecimal(sec / 86400, 1))
    elseif sec > 3600 then
        return format(HOURS, AF.RoundToDecimal(sec / 3600, 1))
    elseif sec > 60 then
        return format(MIN, AF.RoundToDecimal(sec / 60, 1))
    else
        return format(SEC, AF.RoundToDecimal(sec, 1))
    end
end

function AF.FormatDurationInt(sec)

    if sec > 86400 then
        return format(INT_DAYS, AF.Round(sec / 86400))
    elseif sec > 3600 then
        return format(INT_HOURS, AF.Round(sec / 3600))
    elseif sec > 60 then
        return format(INT_MIN, AF.Round(sec / 60))
    else
        return format(INT_SEC, AF.Round(sec))
    end
end

function AF.FormatRelativeTime(sec)
    sec = time() - sec
    local suffix = sec < 0 and L["%s from now"] or L["%s ago"]
    sec = abs(sec)

    if sec == 0 then
        sec = L["just now"]
    elseif sec < 60 then
        sec = suffix:format(L["%d seconds"]:format(sec))
    elseif sec < 3600 then
        sec = suffix:format(L["%d minutes"]:format(sec / 60))
    elseif sec < 86400 then
        sec = suffix:format(L["%d hours"]:format(sec / 3600))
    elseif sec < 604800 then
        sec = suffix:format(L["%d days"]:format(sec / 86400))
    elseif sec < 2419200 then
        sec = suffix:format(L["%d weeks"]:format(sec / 604800))
    elseif sec < 29030400 then
        sec = suffix:format(L["%d months"]:format(sec / 2419200))
    else
        sec = suffix:format(L["%d years"]:format(sec / 29030400))
    end

    return sec
end