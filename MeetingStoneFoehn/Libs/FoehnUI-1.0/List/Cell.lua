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
