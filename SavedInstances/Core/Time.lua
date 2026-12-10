local SI, L = unpack((select(2, ...)))
local date, floor, time, tonumber = date, floor, time, tonumber
local C_DateAndTime_GetCurrentCalendarTime = C_DateAndTime.GetCurrentCalendarTime
local C_DateAndTime_GetSecondsUntilWeeklyReset = C_DateAndTime.GetSecondsUntilWeeklyReset
local C_Calendar_GetMonthInfo = C_Calendar.GetMonthInfo
local C_Calendar_SetAbsMonth = C_Calendar.SetAbsMonth
local GetQuestResetTime = GetQuestResetTime
do
  local GTToffset = time() - GetTime()

  function SI:GetTimeToTime(val)

    if not val then
      return
    end

    return val + GTToffset
  end
end

function SI:GetServerOffset()
  local serverDate = C_DateAndTime_GetCurrentCalendarTime()
  local serverWeekday, serverMinute, serverHour = serverDate.weekday - 1, serverDate.minute, serverDate.hour
  local localWeekday = tonumber(date("%w"))
  local localHour, localMinute = tonumber(date("%H")), tonumber(date("%M"))

  if serverWeekday == (localWeekday + 1) % 7 then
    serverHour = serverHour + 24
  elseif localWeekday == (serverWeekday + 1) % 7 then
    localHour = localHour + 24
  end

  local serverT = serverHour + serverMinute / 60
  local localT = localHour + localMinute / 60
  local offset = floor((serverT - localT) * 2 + 0.5) / 2

  return offset
end

function SI:GetNextDailyResetTime()
  local resetTime = GetQuestResetTime()
  if
    not resetTime
    or resetTime <= 0
    or resetTime > 24 * 60 * 60 + 30
  then
    return
  end

  return time() + resetTime
end

SI.GetNextDailySkillResetTime = SI.GetNextDailyResetTime

function SI:GetNextWeeklyResetTime()
  return time() + C_DateAndTime_GetSecondsUntilWeeklyReset()
end
do
  local darkmoonEnd = { hour = 23, min = 59 }

  function SI:GetNextDarkmoonResetTime()
    local currentCalendarTime = C_DateAndTime_GetCurrentCalendarTime()
    C_Calendar_SetAbsMonth(currentCalendarTime.month, currentCalendarTime.year)
    local monthInfo = C_Calendar_GetMonthInfo()
    local firstWeekday = monthInfo.firstWeekday
    local firstSunday = ((firstWeekday == 1) and 1) or (9 - firstWeekday)
    darkmoonEnd.year = monthInfo.year
    darkmoonEnd.month = monthInfo.month
    darkmoonEnd.day = firstSunday + 7

    return time(darkmoonEnd) - SI:GetServerOffset() * 3600
  end
end
