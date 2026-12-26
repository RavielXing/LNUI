-- 多列单选下拉菜单：每行一个单选点＋几列字，每列各自对齐，整列共用同一个起点和宽度。
-- DropMenu一项只有一串字，比例字体靠拼空格对不齐；要分列对齐的菜单用这个。没有子菜单、不滚动。
--   local menu = UI:NewColumnMenu(主人, 列, onSelect)
--     主人：打开它的那个控件。菜单挂在主人的父级下（跟着一起缩放、一起藏），开在主人正下方；
--     列：从左到右排，{ { key = 'level', justify = 'RIGHT' }, { key = 'track' } }，justify不写是左对齐；
--     onSelect(value, 那一行的数据)：点了跟当前值不同的一行才调，调的时候菜单已经收起。
--   menu:Toggle(行, 当前值)、menu:Open(行, 当前值)、menu:Hide()、menu:IsShown()
--     行：{ { value = 1, level = '292', track = '勇士' }, ... }，字按列的key取；没有字的格子留空，整列都没字的列不占宽。
-- 收起：选了一行、点外面、Esc、主人藏起来、鼠标离开一会儿。点主人自己不收，由主人去Toggle。
local UI = LibStub('FoehnUI-1.0')

local ipairs, wipe = ipairs, wipe
local ceil, max = math.ceil, math.max

local ColumnMenu = UI:NewClass('ColumnMenu', 'Frame.TooltipBackdropTemplate')

local ROW_HEIGHT = 20
local PADDING_X, PADDING_Y = 12, 10
-- 单选点占的宽，和它跟第一列之间的空。
local MARK_WIDTH, MARK_GAP = 16, 4
local COLUMN_GAP = 12
-- 单选点加各列至少这么宽。
local MIN_WIDTH = 120
-- 整行底往左右各伸出这么多，铺到菜单边框内侧。
local ART_SPREAD = 6
local OWNER_GAP = 2
local TEXT_FONT = 'GameFontHighlightSmallLeft'

function ColumnMenu:Constructor(_, owner, columns, onSelect)
    self.owner, self.columns, self.onSelect = owner, columns, onSelect
    self.rows, self.widths = {}, {}
    UI:ApplyDarkTooltipStyle(self)
    self:SetFrameStrata('FULLSCREEN_DIALOG')
    self:SetToplevel(true)
    self:SetClampedToScreen(true)
    self:EnableMouse(true)
    self:Hide()
    self:SetScript('OnShow', self.OnShow)
    self:SetScript('OnHide', self.OnHide)
    self:SetScript('OnEvent', self.OnMouseDownAnywhere)
    UI:GetClass('AutoHideController'):New(self)
end

function ColumnMenu:GetOwner()
    return self.owner
end

function ColumnMenu:OnShow()
    self:RegisterEvent('GLOBAL_MOUSE_DOWN')
end

-- 父级藏了也会走到这里，那时自己还算“显示着”：真的收掉，不然父级再出来菜单跟着冒出来。
function ColumnMenu:OnHide()
    self:UnregisterEvent('GLOBAL_MOUSE_DOWN')
    self:Hide()
end

function ColumnMenu:OnMouseDownAnywhere()
    if not self:IsMouseOver() and not self.owner:IsMouseOver() then
        self:Hide()
    end
end

local function RowOnClick(row)
    local menu, data = row:GetParent(), row.data
    menu:Hide()
    if data.value ~= menu.value then
        menu.onSelect(data.value, data)
    end
end

function ColumnMenu:GetRow(index)
    local row = self.rows[index]
    if row then
        return row
    end
    row = CreateFrame('Button', nil, self)
    row:SetHeight(ROW_HEIGHT)
    row:SetPoint('TOPLEFT', PADDING_X, -(PADDING_Y + (index - 1) * ROW_HEIGHT))
    row.active, row.hover = UI:NewRowArt(row, ART_SPREAD)
    if not row.active then
        -- 缺图：只剩淡金色的悬停。
        row:SetHighlightTexture([[Interface\Buttons\WHITE8X8]], 'ADD')
        row:GetHighlightTexture():SetVertexColor(0.85, 0.7, 0.25, 0.2)
    end
    row.check = UI:NewCheckMark(row)
    row.cells = {}
    for _, column in ipairs(self.columns) do
        local cell = row:CreateFontString(nil, 'OVERLAY', TEXT_FONT)
        cell:SetJustifyH(column.justify or 'LEFT')
        cell:SetWordWrap(false)
        row.cells[column.key] = cell
    end
    row:SetScript('OnClick', RowOnClick)
    UI:ApplyFont(row)
    self.rows[index] = row
    return row
end

-- 填一行，顺便把每列最宽的字记进widths。上回限过的宽会影响GetStringWidth，所以量不受宽度限的那个。
function ColumnMenu:FillRow(row, data)
    local widths = self.widths
    row.data = data
    for _, column in ipairs(self.columns) do
        local key = column.key
        local cell, text = row.cells[key], data[key]
        cell:SetText(text or '')
        cell:SetShown(text ~= nil)
        local measure = cell.GetUnboundedStringWidth or cell.GetStringWidth
        widths[key] = max(widths[key] or 0, ceil(measure(cell)))
    end
    local current = data.value == self.value
    row.check:SetState(false, current, true)
    if row.active then
        row.active:SetShown(current)
        row.hover:SetAlpha(current and 0 or 1)
    end
    row:Show()
end

-- 前count行的各列从左往右摆，返回单选点加各列的总宽。整列没字的不占宽，它的格子都藏着，不用摆。
function ColumnMenu:PlaceColumns(count)
    local x = MARK_WIDTH + MARK_GAP
    for _, column in ipairs(self.columns) do
        local key = column.key
        local width = self.widths[key] or 0
        if width > 0 then
            for i = 1, count do
                local row = self.rows[i]
                local cell = row.cells[key]
                cell:ClearAllPoints()
                cell:SetPoint('LEFT', row, 'LEFT', x, 0)
                cell:SetWidth(width)
            end
            x = x + width + COLUMN_GAP
        end
    end
    return max(MIN_WIDTH, x - COLUMN_GAP)
end

function ColumnMenu:Open(rows, value)
    -- 别的下拉菜单还开着就收掉，两个菜单别叠在一起。
    UI:GetClass('DropMenu').CloseOtherMenu(self)
    self.value = value
    wipe(self.widths)
    for i, data in ipairs(rows) do
        self:FillRow(self:GetRow(i), data)
    end
    for i = #rows + 1, #self.rows do
        self.rows[i]:Hide()
    end
    local width = self:PlaceColumns(#rows)
    for i = 1, #rows do
        self.rows[i]:SetWidth(width)
    end
    self:SetSize(width + 2 * PADDING_X, #rows * ROW_HEIGHT + 2 * PADDING_Y)
    self:ClearAllPoints()
    self:SetPoint('TOPLEFT', self.owner, 'BOTTOMLEFT', 0, -OWNER_GAP)
    self:Show()
end

function ColumnMenu:Toggle(rows, value)
    if self:IsShown() then
        self:Hide()
    else
        self:Open(rows, value)
    end
end

function UI:NewColumnMenu(owner, columns, onSelect)
    return ColumnMenu:New(owner:GetParent(), owner, columns, onSelect)
end
