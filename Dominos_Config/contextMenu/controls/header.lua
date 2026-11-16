
local _, Addon = ...

local function create(parent)
    local header = CreateFrame('Frame', nil, parent, 'ResizeLayoutFrame')

    header.expand = true

    local text = header:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
    text:SetJustifyH('LEFT')
    text:SetPoint('TOPLEFT', 0, 1)

    text:SetText('X')
    text:SetHeight(text:GetStringHeight())
    header.Text = text

    local divider = header:CreateTexture(nil, 'ARTWORK')
    divider:SetAtlas('Options_HorizontalDivider', true)
    divider:SetPoint('BOTTOMLEFT')
    divider:SetPoint('BOTTOMRIGHT')

    header:SetFixedHeight(text:GetStringHeight() + divider:GetHeight() + 4)
    header:MarkDirty()

    return header
end

local function bind(header)
    header.Text:SetText(header.menu:Localize(header.def.name, header.def.locale))
end

local function refresh() end

local function release(header)

    header.topPadding = nil
end

Addon:RegisterControlType('header', {
    Create = create,
    Bind = bind,
    Refresh = refresh,
    Release = release
})
