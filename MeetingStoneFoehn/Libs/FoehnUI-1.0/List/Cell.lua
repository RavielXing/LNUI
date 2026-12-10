-- 表格的格子基类。一格是一个Button，带一行字（Text）和一个图标（Icon），列定义的style决定显示哪个：
--   'LEFT' / 'RIGHT' / 'NORMAL'（不写就是它）：只有字，靠左 / 靠右 / 居中；
--   'ICON' 或 'ICON:宽:高'：只有图标，居中，默认16×16。
-- 格子上的鼠标事件转给列表：列表:Fire(事件名, 格子, 这一行的数据, 列key)，紧接着再发一次"事件名_列key"。
-- 点格子等于点这一行（选中、右键菜单照走行的逻辑），指着格子时整行亮。
local UI = LibStub('FoehnUI-1.0')
local Cell = UI:NewClass('ListCell', 'Button')
local type, tonumber, error, tostring = type, tonumber, error, tostring
local strmatch, strfind, strsub = string.match, string.find, string.sub
local DEFAULT_ICON_SIZE = 16
local TEXT_FONTS = {
    LEFT = 'GameFontHighlightLeft',
    RIGHT = 'GameFontHighlightRight',
    NORMAL = 'GameFontHighlight',
}
-- 图标格的字不显示，也给个字体：业务的处理器照样会往图标格里写字（比如"无"），没字体的字串写不进去。
local ICON_FONT = 'GameFontHighlight'

function Cell:Constructor(_, style)
    local kind, width, height = strmatch(style or 'NORMAL', '^(%u+):?(%d*):?(%d*)$')
    local isIcon = kind == 'ICON'
    local font = isIcon and ICON_FONT or TEXT_FONTS[kind]

    if not font then
        error(('FoehnUI: unknown cell style "%s"'):format(tostring(style)), 3)
    end

    if isIcon then
        self.iconWidth = tonumber(width)
        self.iconHeight = tonumber(height)
    end

    -- 图标和字两样都建，style只决定亮哪一样（处理器两样都会调）。
    local icon = self:CreateTexture(nil, 'OVERLAY')
    icon:SetSize(self.iconWidth or DEFAULT_ICON_SIZE, self.iconHeight or self.iconWidth or DEFAULT_ICON_SIZE)

    if isIcon then
        icon:SetPoint('CENTER')
    else
        icon:Hide()
    end

    self.Icon = icon
    local text = self:CreateFontString(nil, 'OVERLAY')
    text:SetWordWrap(false)
    text:SetPoint('LEFT')
    text:SetPoint('RIGHT')
    self:SetFontString(text)
    self:SetNormalFontObject(font)

    if isIcon then
        text:Hide()
    end

    self.Text = text
    self:RegisterForClicks('AnyUp')
    self:SetScript('OnClick', self.OnClick)
    self:SetScript('OnEnter', self.OnEnter)
    self:SetScript('OnLeave', self.OnLeave)
end

-- 事件
-- "事件名_列key"按需拼一次就记着，指着、点格子时不再拼串。
local keyedNames = {}

local function KeyedName(name, key)
    local byKey = keyedNames[name]

    if not byKey then
        byKey = {}
        keyedNames[name] = byKey
    end

    local full = byKey[key]

    if not full then
        full = name .. '_' .. key
        byKey[key] = full
    end

    return full
end

function Cell:FireHandler(name)
    local row = self:GetParent()
    local owner = row:GetOwner()

    if not owner then
        return
    end

    local item = owner:GetItem(row:GetID())
    local key = self.key
    owner:Fire(name, self, item, key)
    owner:Fire(KeyedName(name, key), self, item, key)
end

function Cell:OnClick(button, down)
    local row = self:GetParent()

    if row:IsEnabled() then
        row:Click(button, down)

        if button == 'LeftButton' then
            self:FireHandler('OnGridClick')
        end
    end
end

-- 指着格子时整行亮（禁用的行不亮），离开就灭；行自己的进出逻辑照走。
local function Hover(cell, entering)
    local row = cell:GetParent()

    if entering and row:IsEnabled() then
        row:LockHighlight()
    else
        row:UnlockHighlight()
    end

    if entering then
        row:OnEnter()
        cell:FireHandler('OnGridEnter')
    else
        row:OnLeave()
        cell:FireHandler('OnGridLeave')
    end
end

function Cell:OnEnter()
    Hover(self, true)
end

function Cell:OnLeave()
    Hover(self, false)
end

-- 图标
-- 处理器也可以直接给一段内嵌纹理串"|T路径:高:宽:x偏移:y偏移:图宽:图高:左:右:上:下|t"（申请人的阵营列就这么给）。
-- 每种串只解析一次，结果记着，画行时不再切串。
local inlineCache = {}

local function ReadFields(body, out)
    local n, pos = 0, 1

    while true do
        local stop = strfind(body, ':', pos, true)
        n = n + 1

        if stop then
            out[n] = strsub(body, pos, stop - 1)
            pos = stop + 1
        else
            out[n] = strsub(body, pos)

            return n
        end
    end
end

local function ParseInline(s)
    local entry = inlineCache[s]

    if entry ~= nil then
        return entry
    end

    entry = false
    local body = strmatch(s, '|T([^|]+)|t')

    if body then
        local f = {}
        ReadFields(body, f)
        local dimX, dimY = tonumber(f[6]), tonumber(f[7])
        local l, r, t, b = tonumber(f[8]), tonumber(f[9]), tonumber(f[10]), tonumber(f[11])
        entry = { path = f[1], height = tonumber(f[2]), width = tonumber(f[3]) }

        if dimX and dimY and l and r and t and b then
            entry.left, entry.right, entry.top, entry.bottom = l / dimX, r / dimX, t / dimY, b / dimY
        end
    end

    inlineCache[s] = entry

    return entry
end

-- left可以是数（四个坐标挨着给）、也可以是{左, 右, 上, 下}这样的表（CLASS_ICON_TCOORDS），不给就整张图。
-- 宽高不给按列style里的，再不给16。
function Cell:SetIcon(icon, left, right, top, bottom, width, height)
    local texture = self.Icon

    if not icon or icon == '' then
        texture:Hide()

        return
    end

    if type(icon) == 'string' and strfind(icon, '|T', 1, true) then
        local entry = ParseInline(icon)

        if entry then
            icon, left, right, top, bottom = entry.path, entry.left, entry.right, entry.top, entry.bottom
            width, height = entry.width, entry.height
        end
    end

    texture:SetTexture(icon)

    if type(left) == 'table' then
        texture:SetTexCoord(left[1], left[2], left[3], left[4])
    elseif left then
        texture:SetTexCoord(left, right, top, bottom)
    else
        texture:SetTexCoord(0, 1, 0, 1)
    end

    width = width or self.iconWidth or DEFAULT_ICON_SIZE
    height = height or self.iconHeight or width
    texture:SetSize(width, height)
    texture:Show()
end
