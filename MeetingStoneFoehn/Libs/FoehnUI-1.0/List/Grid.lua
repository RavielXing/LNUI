-- 表格列表DataGridView：Model（数据）+ Engine（摆行）+ 这里的表头、列定义、格子分发。
-- 列定义就挂在表头按钮上（key、width、style、class、enableMouse和各个处理器），sortButtons[i]就是第i列。
-- 行类由业务SetItemClass给（继承ListRow），列没写class的格子用ListCell。
-- 本库只按"行契约"调行：New(parent, highlightWithoutChecked)、SetOwner、SetID、SetHeight、SetChecked、
-- Show/Hide、FireFormat、SetSelectable、Group；格子只调New(row, style)、EnableMouse、SetText、SetIcon、GetFontString。
local UI = LibStub('FoehnUI-1.0')

local ipairs, error, tinsert = ipairs, error, table.insert
local floor = math.floor

-- 表头按钮
local Header = UI:NewClass('ListHeaderButton', 'Button')

local HEADER_HEIGHT = 19
local TAB_TEXTURE = [[Interface\FriendsFrame\WhoFrame-ColumnTabs]]
-- 页签底图切三段（左帽、右帽、中间拉伸），坐标是这张图上的位置。
local TAB_TOP, TAB_BOTTOM = 0, 0.59375
local TAB_LEFT_CAP = { width = 5, l = 0, r = 0.078125, point = 'TOPLEFT' }
local TAB_RIGHT_CAP = { width = 4, l = 0.90625, r = 0.96875, point = 'TOPRIGHT' }
local TAB_MIDDLE_L, TAB_MIDDLE_R = 0.078125, 0.90625

local ARROW_TEXTURE = [[Interface\Buttons\UI-SortArrow]]
local ARROW_U = 0.5625
local ARROW_WIDTH = 9
local ARROW_GAP = 3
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

-- 左键：点同一列翻转升降序，点别的列换成按那一列排（列表的SetSortHandler就是这个语义）。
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
    arrow:SetSize(ARROW_WIDTH, 8)
    arrow:SetPoint('LEFT', label, 'RIGHT', ARROW_GAP, -2)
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

-- 表头字的对齐：默认靠左，'CENTER'居中。数据格的对齐另由列的style管。
function Header:SetLabelAlign(align)
    local label = self:GetFontString()
    label:ClearAllPoints()
    if align == 'CENTER' then
        label:SetPoint('CENTER', 0, 0)
    else
        label:SetPoint('LEFT', LABEL_INSET, 0)
    end
end

-- 箭头跟在字后面; 窄列('@'这种)会顶出表头右边, 改贴右边放。
local function PlaceSortArrow(header)
    local arrow, label = header.SortArrow, header:GetFontString()
    arrow:ClearAllPoints()
    local labelRight, headerRight = label:GetRight(), header:GetRight()
    if labelRight and headerRight and labelRight + ARROW_GAP + ARROW_WIDTH > headerRight then
        arrow:SetPoint('RIGHT', -2, -2)
    else
        arrow:SetPoint('LEFT', label, 'RIGHT', ARROW_GAP, -2)
    end
end

-- 'UP'是降序、'DOWN'是升序，nil不显示。
function Header:ShowSortArrow(direction)
    local arrow = self.SortArrow
    if direction == 'UP' then
        arrow:SetTexCoord(0, ARROW_U, 1, 0)
        PlaceSortArrow(self)
        arrow:Show()
    elseif direction == 'DOWN' then
        arrow:SetTexCoord(0, ARROW_U, 0, 1)
        PlaceSortArrow(self)
        arrow:Show()
    else
        arrow:Hide()
    end
end

-- 表格列表
local DataGridView = UI:NewClass('DataGridView', 'Frame', 'ListModel', 'ListEngine')

-- 活着的列表（弱引用），排查用。
DataGridView.instances = setmetatable({}, { __mode = 'k' })

-- 列没给class时用的格子类。
local DefaultCell = UI:GetClass('ListCell')

function DataGridView:Constructor()
    self:InitModel()
    self:InitEngine()
    self.sortButtons = {}
    self.columnX = {}
    -- 列定义里写的宽度之和（等比缩放的基准），和上一次算出的表头总宽。
    self.baseColumnTotal = 0
    self.headerWidth = 0
    -- 走单槽回调（跟旧库一样）：业务要是自己SetCallback了同名事件，就整个接管建格子、填格子。
    self:SetCallback('OnItemCreated', self.OnItemCreated)
    self:SetCallback('OnItemFormatted', self.OnItemFormatted)
    -- 进页面时也要按当前宽度摆一次表头；只靠OnSizeChanged的话，/reload进来宽度没变就不重算。
    self:HookScript('OnShow', function(frame)
        frame:ApplyColumnWidths()
    end)
    DataGridView.instances[self] = true
end

-- headerStyle只管表头字的对齐；列定义里的headerStyle优先，没写用第二个参数（整张表的默认）。
function DataGridView:AddHeader(column, headerStyle)
    local header = UI:GetClass('ListHeaderButton'):New(self)
    header:SetSize(column.width, HEADER_HEIGHT)
    header:SetText(column.text)
    header.key = column.key
    header.width = column.width
    header.baseWidth = column.width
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
    -- 相邻两列压1像素（表头和格子都这样），边框才不会画成两条。
    if n > 0 then
        header:SetPoint('LEFT', headers[n], 'RIGHT', -1, 0)
        self.columnX[n + 1] = self.columnX[n] + headers[n].width - 1
    else
        self.columnX[1] = 0
    end
    tinsert(headers, header)
    self.baseColumnTotal = self.baseColumnTotal + column.width
end

function DataGridView:InitHeader(columns, headerStyle)
    for _, column in ipairs(columns) do
        self:AddHeader(column, headerStyle)
    end
end

function DataGridView:SetHeaderPoint(point, frame, relPoint, x, y)
    local first = self.sortButtons[1]
    if not first then
        error('FoehnUI: SetHeaderPoint needs InitHeader first', 2)
    end
    self.headerPoint = { point = point, frame = frame, relPoint = relPoint, x = x, y = y }
    first:SetPoint(point, frame, relPoint, x, y)
end

-- 没有滚动条时表头整体再往里收几像素（左缘右移）。
function DataGridView:SetHeaderLeftExtraNoBar(extra)
    self.headerLeftExtraNoBar = extra
    self:ApplyColumnWidths()
end

-- 有滚动条时表头左缘的额外偏移（负数往左）。
function DataGridView:SetHeaderLeftExtraBar(extra)
    self.headerLeftExtraBar = extra
    self:ApplyColumnWidths()
end

-- 表头按钮（同时也是列定义），给业务包点击脚本（比如右键回到默认排序）。返回的就是内部那张表，别往里加减。
function DataGridView:GetHeaderButtons()
    return self.sortButtons
end

-- 按key取列定义，业务可以换它的处理器（比如包一层图标）。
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

-- 表头总宽按表头自己的左边缘量：右缘停在列表右边（有滚动条时停在箭头左边缘），
-- 左边偏了多少都算进去，不会因为表头整体左移而右边短一截。
-- 表头右缘再往右多出几像素（各页自己定，默认0）。
function DataGridView:SetHeaderRightExtra(extra)
    self.headerRightExtra = extra
end

-- 没有滚动条时表头右缘多出的像素（有滚动条时用上面那个）。
function DataGridView:SetHeaderRightExtraNoBar(extra)
    self.headerRightExtraNoBar = extra
end

-- 没有滚动条时也按“有滚动条时的那条右缘”算宽度（同一页一个宽度）。
function DataGridView:SetHeaderWidthFollowBar(follow)
    self.headerWidthFollowBar = follow
end

function DataGridView:GetHeaderWidth()
    local first = self.sortButtons[1]
    local left, right = first and first:GetLeft(), self:GetRight()
    if not left or not right then
        return nil
    end
    local extra = 0
    local bar = self.ScrollBar
    if bar and bar:IsShown() then
        local button = bar.ScrollUpButton
        if button and button:GetLeft() then
            right = button:GetLeft()
        end
        extra = self.headerRightExtra or 0
    elseif self.headerWidthFollowBar then
        local extraRight = self.headerRightExtra or 0
        local button = bar and bar.ScrollUpButton
        local buttonLeft = button and button:GetLeft()
        if buttonLeft then
            extra = buttonLeft + extraRight - right
        else
            extra = extraRight - 18
        end
    else
        extra = self.headerRightExtraNoBar or 0
    end
    return right - left + extra
end

-- 一格的左边和宽度。最后一格不设宽：它两头都钉在行上，跟着行宽走。
local function PlaceCell(cell, x, width)
    cell:SetPoint('TOPLEFT', x, 0)
    cell:SetPoint('BOTTOMLEFT', x, 0)
    if width then
        cell:SetWidth(width)
    end
end

local function PlaceRowCells(row, headers, columnX, count)
    for i = 1, count do
        local cell = row[headers[i].key]
        if cell then
            PlaceCell(cell, columnX[i], i < count and headers[i].width or nil)
        end
    end
end

-- 整张表头撑到GetHeaderWidth给的宽，按各列原宽同一比例分：按累计右边取整，每列误差不超过1像素，零头都落在最后一列。
-- 表头和已经造出来的行（滚动区、冻结条）一起改；之后新造的行按columnX建，自然对齐。
function DataGridView:ApplyColumnWidths()
    local hp, first = self.headerPoint, self.sortButtons[1]
    if hp and first then
        local bar = self.ScrollBar
        local extra
        if bar and bar:IsShown() then
            extra = self.headerLeftExtraBar or 0
        else
            extra = self.headerLeftExtraNoBar or 0
        end
        first:SetPoint(hp.point, hp.frame, hp.relPoint, hp.x + extra, hp.y)
    end
    local target = self:GetHeaderWidth()
    if not target or target == self.headerWidth then
        return
    end
    local headers, columnX = self.sortButtons, self.columnX
    local count = #headers
    local base = self.baseColumnTotal
    if count == 0 or base <= 0 then
        return
    end
    self.headerWidth = target

    local scale = target / base
    local sum, left = 0, 0
    for i = 1, count do
        local header = headers[i]
        sum = sum + header.baseWidth
        local right
        if i == count then
            right = target
        else
            right = floor(sum * scale + 0.5)
        end
        header.width = right - left
        header:SetWidth(header.width)
        -- 相邻两列压1像素，跟AddHeader一样。
        columnX[i] = left - (i - 1)
        left = right
    end

    local rows = self.rows
    for k = 1, #rows do
        PlaceRowCells(rows[k], headers, columnX, count)
    end
    rows = self.frozenRows
    for k = 1, #rows do
        PlaceRowCells(rows[k], headers, columnX, count)
    end

    -- 窄列放大以后箭头可能不用再贴右了，按新宽度重摆。
    for i = 1, count do
        local header = headers[i]
        if header.SortArrow:IsShown() then
            PlaceSortArrow(header)
        end
    end
end

-- 行造好时（OnItemCreated）按列建格子：格子挂在row[key]上，最后一列拉到行的右边。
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
        PlaceCell(cell, columnX[i], i < count and column.width or nil)
        cell:SetFrameLevel(row:GetFrameLevel() + 1)
        cell.key = column.key
        if i == count then
            cell:SetPoint('TOPRIGHT')
        end
        row[column.key] = cell
        self:Fire('OnGridCreated', cell, column.key)
    end
end

-- 每次画行（FireFormat→OnItemFormatted）按列跑处理器：show给文字颜色和图标，text只给文字颜色，
-- icon只给图标（返回值原样透传给SetIcon），format拿格子自己画。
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
