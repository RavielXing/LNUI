local AF = select(2, ...)

if LOCALE_zhCN then
    AF.WEEKDAY_NAMES = {"一", "二", "三", "四", "五", "六", "日"}
    AF.FIRST_WEEKDAY = 1
else
    AF.WEEKDAY_NAMES = {"Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"}
    AF.FIRST_WEEKDAY = 7
end

if AF.portal == "US" then
    AF.RAID_LOCKOUT_RESET_DAY = 2
elseif AF.portal == "EU" then
    AF.RAID_LOCKOUT_RESET_DAY = 3
else
    AF.RAID_LOCKOUT_RESET_DAY = 4
end

local days_in_month = {31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31}

local function IsLeapYear(year)
    return year % 400 == 0 or (year % 4 == 0 and year % 100 ~= 0)
end

local function GetMonthInfo(year, month)
    local numDays, firstWeekday

    if month == 2 and IsLeapYear(year) then
        numDays = 29
    else
        numDays = days_in_month[month]
    end

    firstWeekday = tonumber(date("%u", time {["day"] = 1, ["month"] = month, ["year"] = year}))

    return numDays, firstWeekday
end

local MIN_YEAR, MAX_YEAR = 2020, 2040
local calendar

local function FillDays(year, month)
    local numDays, firstWeekday = GetMonthInfo(year, month)
    local start = (firstWeekday >= AF.FIRST_WEEKDAY) and (firstWeekday - AF.FIRST_WEEKDAY + 1) or (7 - AF.FIRST_WEEKDAY + 1 + firstWeekday)
    local day = 1

    for i, b in ipairs(calendar.days) do
        if i >= start and i < start + numDays then
            b.id = day
            b:SetEnabled(true)
            b:SetText(day)
            b.accentColor = calendar.owner.accentColor
            b._hoverColor = AF.GetButtonHoverColor(b.accentColor)
            local str = string.format("%04d%02d%02d", calendar.date.year, calendar.date.month, day)

            if calendar.marks[str] then
                b.tooltips = calendar.marks[str].tooltips
                b.mark:SetColor(calendar.marks[str].color)
                b.mark:Show()
            else
                b.tooltips = nil
                b.mark:Hide()
            end

            day = day + 1
        else
            b.id = -1
            b.tooltips = nil
            b.mark:Hide()
            b:SetEnabled(false)
            b:SetText("")
        end
    end

    local today = date("*t")

    if month == today.month and year == today.year then
        calendar.todayMark:SetParent(calendar.days[start + today.day - 1])
        AF.ClearPoints(calendar.todayMark)
        AF.SetPoint(calendar.todayMark, "BOTTOMLEFT", 1, 1)
        AF.SetPoint(calendar.todayMark, "BOTTOMRIGHT", -1, 1)
        calendar.todayMark:Show()
    else
        calendar.todayMark:Hide()
    end

    local selected = date("*t", calendar.date.timestamp)

    if year == selected.year and month == selected.month then
        calendar.highlight(selected.day)
    else
        calendar.highlight()
    end

    calendar.previous:SetEnabled(not (year == MIN_YEAR and month == 1))
    calendar.next:SetEnabled(not (year == MAX_YEAR and month == 12))
end

local function CreateCalendar()
    calendar = AF.CreateBorderedFrame(AF.UIParent, "AF_Calendar", 185, 167, nil, "accent")
    calendar:SetClampedToScreen(true)
    calendar:EnableMouse(true)
    local year = AF.CreateDropdown(calendar, 65, 7, "vertical")
    calendar.year = year
    local items = {}

    for i = MIN_YEAR, MAX_YEAR do
        tinsert(items, {
            ["text"] = i,
            ["onClick"] = function()
                calendar.date.year = i
                FillDays(calendar.date.year, calendar.date.month)
            end,
        })
    end

    year:SetItems(items)
    local month = AF.CreateDropdown(calendar, 51, 7, "vertical")
    calendar.month = month
    items = {}

    for i = 1, 12 do
        tinsert(items, {
            ["text"] = i,
            ["onClick"] = function()
                calendar.date.month = i
                FillDays(calendar.date.year, calendar.date.month)
            end,
        })
    end

    month:SetItems(items)
    local previous = AF.CreateButton(calendar, nil, "accent_hover", 35, 20)
    calendar.previous = previous
    previous:SetTexture(AF.GetIcon("ArrowLeft1"), {16, 16}, {"CENTER", 0, 0})
    previous:SetScript("OnClick", function()
        calendar.date.month = calendar.date.month - 1

        if calendar.date.month == 0 then
            calendar.date.month = 12
            calendar.date.year = calendar.date.year - 1
            year:SetSelectedValue(calendar.date.year)
        end

        FillDays(calendar.date.year, calendar.date.month)
        month:SetSelectedValue(calendar.date.month)
    end)

    local next = AF.CreateButton(calendar, nil, "accent_hover", 35, 20)
    calendar.next = next
    next:SetTexture(AF.GetIcon("ArrowRight1"), {16, 16}, {"CENTER", 0, 0})
    next:SetScript("OnClick", function()
        calendar.date.month = calendar.date.month + 1

        if calendar.date.month == 13 then
            calendar.date.month = 1
            calendar.date.year = calendar.date.year + 1
            year:SetSelectedValue(calendar.date.year)
        end

        FillDays(calendar.date.year, calendar.date.month)
        month:SetSelectedValue(calendar.date.month)
    end)

    AF.SetPoint(previous, "TOPLEFT", 1, -1)
    AF.SetPoint(next, "TOPRIGHT", -1, -1)
    AF.SetPoint(year, "TOPLEFT", previous, "TOPRIGHT", -1, 0)
    AF.SetPoint(month, "TOPLEFT", year, "TOPRIGHT", -1, 0)
    AF.SetPoint(month, "TOPRIGHT", next, "TOPLEFT", 1, 0)
    local headers = {}
    calendar.headers = headers

    for i = 1, 7 do
        headers[i] = AF.CreateBorderedFrame(calendar, nil, 27, 20, "widget", "black")
        local weekday

        if AF.FIRST_WEEKDAY + (i - 1) > 7 then
            weekday = AF.FIRST_WEEKDAY + (i - 1) - 7
        else
            weekday = AF.FIRST_WEEKDAY + (i - 1)
        end

        headers[i].weekday = weekday
        local name = AF.L[AF.WEEKDAY_NAMES[weekday]]
        headers[i].text = AF.CreateFontString(headers[i], name)
        AF.SetPoint(headers[i].text, "CENTER")

        if weekday == AF.RAID_LOCKOUT_RESET_DAY then
            headers[i].text:SetColor("accent")
            headers[0] = headers[i]
        end

        if i == 1 then
            AF.SetPoint(headers[i], "TOPLEFT", 1, -26)
        else
            AF.SetPoint(headers[i], "TOPLEFT", headers[i - 1], "TOPRIGHT", -1, 0)
        end
    end

    local days = {}
    calendar.days = days

    for i = 1, 42 do
        days[i] = AF.CreateButton(calendar, "", "accent_hover", 27, 20)
        AF.ClearPoints(days[i].text)
        AF.SetPoint(days[i].text, "CENTER")
        days[i].mark = AF.CreateTexture(days[i], AF.GetIcon("Mark"))
        AF.SetSize(days[i].mark, 8, 8)
        AF.SetPoint(days[i].mark, "TOPRIGHT", -1, -1)
        days[i].mark:Hide()

        if i == 1 then
            AF.SetPoint(days[i], "TOPLEFT", 1, -51)
        elseif i % 7 == 1 then
            AF.SetPoint(days[i], "TOPLEFT", days[i - 7], "BOTTOMLEFT", 0, 1)
        else
            AF.SetPoint(days[i], "TOPLEFT", days[i - 1], "TOPRIGHT", -1, 0)
        end
    end

    calendar.highlight = AF.CreateButtonGroup(days, nil, nil, function(b, d)
        calendar.date.day = d
        calendar.owner:SetDate(calendar.date)
        calendar.date.timestamp = calendar.owner.date.timestamp

        if calendar.callback then
            calendar.callback(calendar.date)
        end

        calendar:Hide()
    end, function(self)
        AF.ShowTooltip(self, "TOPLEFT", 0, 2, self.tooltips)
    end)

    local todayMark = AF.CreateTexture(calendar, nil, "gray")
    calendar.todayMark = todayMark
    AF.SetHeight(todayMark, 1)
    calendar:SetScript("OnMouseWheel", function() end)
    calendar:SetScript("OnHide", function()
        calendar:Hide()
    end)

    function calendar:UpdatePixels()
        AF.RePoint(calendar)
        AF.ReBorder(calendar)
        local height1 = AF.ConvertPixelsForRegion(51, calendar) + AF.ConvertPixelsForRegion(1, calendar)
        local height2 = AF.ConvertPixelsForRegion(20, calendar) * 6
        local height3 = AF.ConvertPixelsForRegion(1, calendar) * 5
        calendar:SetHeight(height1 + height2 - height3)
        local width1 = AF.ConvertPixelsForRegion(1, calendar) * 2
        local width2 = AF.ConvertPixelsForRegion(27, calendar) * 7
        local width3 = AF.ConvertPixelsForRegion(1, calendar) * 6
        calendar:SetWidth(width1 + width2 - width3)
    end

    calendar.date = {}

    function calendar:SetDate(date)
        calendar.date.year = date.year
        calendar.date.month = date.month
        calendar.date.day = date.day
        calendar.date.timestamp = date.timestamp
        calendar.year:SetSelectedValue(date.year)
        calendar.month:SetSelectedValue(date.month)
        FillDays(date.year, date.month, date.day)
    end
end

local function ShowCalendar(parent, position, date, marks, callback)
    if not calendar then CreateCalendar() end

    if calendar:IsShown() and calendar.owner == parent then
        calendar:Hide()

        return
    end

    calendar.owner = parent
    calendar.callback = callback
    calendar.marks = marks
    calendar:SetBackdropBorderColor(AF.GetColorRGB(parent.accentColor))
    calendar.headers[0].text:SetColor(parent.accentColor)
    calendar.previous:SetColor(parent.accentColor .. "_hover")
    calendar.next:SetColor(parent.accentColor .. "_hover")
    calendar.year.button:SetColor(parent.accentColor .. "_hover")
    calendar.year.accentColor = parent.accentColor
    calendar.month.button:SetColor(parent.accentColor .. "_hover")
    calendar.month.accentColor = parent.accentColor
    calendar.year.reloadRequired = true
    calendar.month.reloadRequired = true
    AF.ClearPoints(calendar)

    if position == "BOTTOMLEFT" then
        AF.SetPoint(calendar, "TOPLEFT", parent, "BOTTOMLEFT", 0, -5)
    elseif position == "BOTTOMRIGHT" then
        AF.SetPoint(calendar, "TOPRIGHT", parent, "BOTTOMRIGHT", 0, -5)
    elseif position == "TOPRIGHT" then
        AF.SetPoint(calendar, "BOTTOMRIGHT", parent, "TOPRIGHT", 0, 5)
    else
        AF.SetPoint(calendar, "BOTTOMLEFT", parent, "TOPLEFT", 0, 5)
    end

    calendar:SetDate(date)
    calendar:SetParent(parent)
    AF.SetFrameLevel(calendar, 20)
    calendar:UpdatePixels()
    calendar:Show()
end

local AF_CalendarButtonMixin = {}

function AF_CalendarButtonMixin:SetDate(d)

    if type(d) == "string" then
        local _y, _m, _d = d:match("(%d%d%d%d)(%d%d)(%d%d)")
        self.date.year = tonumber(_y)
        self.date.month = tonumber(_m)
        self.date.day = tonumber(_d)
        self.date.timestamp = time {year = _y, month = _m, day = _d}
    elseif type(d) == "number" then
        local dt = _G.date("*t", d)
        self.date.year = dt.year
        self.date.month = dt.month
        self.date.day = dt.day
        self.date.timestamp = time(self.date)
    elseif type(d) == "table" then
        self.date.year = tonumber(d.year)
        self.date.month = tonumber(d.month)
        self.date.day = tonumber(d.day)
        self.date.timestamp = time(self.date)
    end

    self:SetText(self.date.year .. "/" .. self.date.month .. "/" .. self.date.day)
end

function AF_CalendarButtonMixin:SetMarks(marks)
    self.marks = marks

    if calendar and calendar:IsShown() and calendar.owner == self then
        calendar.marks = self.marks
        FillDays(self.date.year, self.date.month)
    end
end

function AF_CalendarButtonMixin:ClearMarks()
    self.marks = nil

    if calendar and calendar:IsShown() and calendar.owner == self then
        calendar.marks = nil
        FillDays(self.date.year, self.date.month)
    end
end

function AF_CalendarButtonMixin:SetOnDateChanged(callback)
    self.callback = callback
end

function AF.CreateCalendarButton(parent, width, calendarPosition)
    local button = AF.CreateButton(parent, "", AF.GetAddonAccentColorName(), width or 110, 20)
    Mixin(button, AF_CalendarButtonMixin)
    button.date = {}
    button.marks = {
    }
    button:SetTexture(AF.GetIcon("Calendar"), {16, 16}, {"LEFT", 2, 0})
    button:SetDate(time())
    button:SetOnClick(function()
        ShowCalendar(button, calendarPosition, button.date, button.marks, button.callback)
    end)

    return button
end