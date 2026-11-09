local UI = LibStub('FoehnUI-1.0')

local ipairs, error, tinsert = ipairs, error, table.insert

local Header = UI:NewClass('ListHeaderButton', 'Button')

local HEADER_HEIGHT = 19
local TAB_TEXTURE = [[Interface\FriendsFrame\WhoFrame-ColumnTabs]]
local TAB_TOP, TAB_BOTTOM = 0, 0.59375
local TAB_LEFT_CAP = { width = 5, l = 0, r = 0.078125, point = 'TOPLEFT' }
local TAB_RIGHT_CAP = { width = 4, l = 0.90625, r = 0.96875, point = 'TOPRIGHT' }
local TAB_MIDDLE_L, TAB_MIDDLE_R = 0.078125, 0.90625

local ARROW_TEXTURE = [[Interface\Buttons\UI-SortArrow]]
local ARROW_U = 0.5625
local HIGHLIGHT_TEXTURE = [[Interface\PaperDollInfoFrame\UI-Character-Tab-Highlight]]
local LABEL_INSET = 8

local function MakeCap(button, spec)
    local cap = button:CreateTexture(nil, 'BACKGROUND')
    cap:SetTexture(TAB_TEXTURE)
    cap:SetTexCoord(spec.l, spec.r, TAB_TOP, TAB_BOTTOM)
    cap:SetSize(spec.width, HEADER_HEIGHT)
    cap:SetPoint(spec.point)
    return cap
end

local function HeaderOnClick(self)
    if self.sortHandler then
        self:GetParent():SetSortHandler(self.sortHandler)
    end
end

function Header:Constructor()
    local left = MakeCap(self, TAB_LEFT_CAP)
    local right = MakeCap(self, TAB_RIGHT_CAP)
    local middle = self:CreateTexture(nil, 'BACKGROUND')
    middle:SetTexture(TAB_TEXTURE)
    middle:SetTexCoord(TAB_MIDDLE_L, TAB_MIDDLE_R, TAB_TOP, TAB_BOTTOM)
    middle:SetPoint('TOPLEFT', left, 'TOPRIGHT')
    middle:SetPoint('BOTTOMRIGHT', right, 'BOTTOMLEFT')

    local label = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
    self:SetFontString(label)
    self:SetLabelAlign(nil)

    local arrow = self:CreateTexture(nil, 'OVERLAY')
    arrow:SetTexture(ARROW_TEXTURE)
    arrow:SetSize(9, 8)
    arrow:SetPoint('LEFT', label, 'RIGHT', 3, -2)
    arrow:Hide()
    self.SortArrow = arrow

    self:SetHighlightTexture(HIGHLIGHT_TEXTURE, 'ADD')
    local highlight = self:GetHighlightTexture()
    highlight:SetHeight(24)
    highlight:ClearAllPoints()
    highlight:SetPoint('LEFT')
    highlight:SetPoint('RIGHT', 4, 0)

    self:SetScript('OnClick', HeaderOnClick)
end

function Header:SetLabelAlign(align)
    local label = self:GetFontString()
    label:ClearAllPoints()
    if align == 'CENTER' then
        label:SetPoint('CENTER', 0, 0)
    else
        label:SetPoint('LEFT', LABEL_INSET, 0)
    end
end

function Header:ShowSortArrow(direction)
    local arrow = self.SortArrow
    if direction == 'UP' then
        arrow:SetTexCoord(0, ARROW_U, 1, 0)
        arrow:Show()
    elseif direction == 'DOWN' then
        arrow:SetTexCoord(0, ARROW_U, 0, 1)
        arrow:Show()
    else
        arrow:Hide()
    end
end

local DataGridView = UI:NewClass('DataGridView', 'Frame', 'ListModel', 'ListEngine')

DataGridView.instances = setmetatable({}, { __mode = 'k' })

local DefaultCell = UI:GetClass('ListCell')

function DataGridView:Constructor()
    self:InitModel()
    self:InitEngine()
    self.sortButtons = {}
    self.columnX = {}
    self:SetCallback('OnItemCreated', self.OnItemCreated)
    self:SetCallback('OnItemFormatted', self.OnItemFormatted)
    DataGridView.instances[self] = true
end

function DataGridView:AddHeader(column, headerStyle)
    local header = UI:GetClass('ListHeaderButton'):New(self)
    header:SetSize(column.width, HEADER_HEIGHT)
    header:SetText(column.text)
    header.key = column.key
    header.width = column.width
    header.style = column.style
    header.class = column.class
    header.enableMouse = column.enableMouse
    header.sortHandler = column.sortHandler
    header.showHandler = column.showHandler
    header.textHandler = column.textHandler
    header.iconHandler = column.iconHandler
    header.formatHandler = column.formatHandler
    header:SetLabelAlign(column.headerStyle or headerStyle)

    local headers = self.sortButtons
    local n = #headers
    if n > 0 then
        header:SetPoint('LEFT', headers[n], 'RIGHT', -1, 0)
        self.columnX[n + 1] = self.columnX[n] + headers[n].width - 1
    else
        self.columnX[1] = 0
    end
    tinsert(headers, header)
end

function DataGridView:InitHeader(columns, headerStyle)
    for _, column in ipairs(columns) do
        self:AddHeader(column, headerStyle)
    end
end

function DataGridView:SetHeaderPoint(...)
    local first = self.sortButtons[1]
    if not first then
        error('FoehnUI: SetHeaderPoint needs InitHeader first', 2)
    end
    first:SetPoint(...)
end

function DataGridView:GetHeaderButtons()
    return self.sortButtons
end

function DataGridView:GetColumn(key)
    for _, header in ipairs(self.sortButtons) do
        if header.key == key then
            return header
        end
    end
end

function DataGridView:UpdateSortArrows()
    local handler, desc = self.sortHandler, self.sortDesc
    for _, header in ipairs(self.sortButtons) do
        if header.sortHandler and header.sortHandler == handler then
            header:ShowSortArrow(desc and 'UP' or 'DOWN')
        else
            header:ShowSortArrow(nil)
        end
    end
end

function DataGridView:OnItemCreated(row)
    local headers, columnX = self.sortButtons, self.columnX
    local count = #headers
    for i = 1, count do
        local column = headers[i]
        local cell
        if column.class then
            cell = column.class:New(row)
        else
            cell = DefaultCell:New(row, column.style)
        end
        cell:EnableMouse(column.enableMouse)
        cell:SetPoint('TOPLEFT', columnX[i], 0)
        cell:SetPoint('BOTTOMLEFT', columnX[i], 0)
        cell:SetFrameLevel(row:GetFrameLevel() + 1)
        cell.key = column.key
        if i == count then
            cell:SetPoint('TOPRIGHT')
        else
            cell:SetWidth(column.width)
        end
        row[column.key] = cell
        self:Fire('OnGridCreated', cell, column.key)
    end
end

function DataGridView:OnItemFormatted(row, data)
    if not data then
        return
    end
    local headers = self.sortButtons
    for i = 1, #headers do
        local column = headers[i]
        local cell = row[column.key]
        if cell then
            local show = column.showHandler
            if show then
                local text, r, g, b, icon, left, right, top, bottom, width, height = show(data)
                cell:SetText(text)
                cell:GetFontString():SetTextColor(r or 1, g or 1, b or 1)
                cell:SetIcon(icon, left, right, top, bottom, width, height)
            end
            local textHandler = column.textHandler
            if textHandler then
                local text, r, g, b = textHandler(data)
                cell:SetText(text)
                cell:GetFontString():SetTextColor(r or 1, g or 1, b or 1)
            end
            local iconHandler = column.iconHandler
            if iconHandler then
                cell:SetIcon(iconHandler(data))
            end
            local format = column.formatHandler
            if format then
                format(cell, data)
            end
        end
    end
end
