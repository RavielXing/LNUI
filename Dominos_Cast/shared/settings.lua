local _, Addon = ...
local Dominos = LibStub('AceAddon-3.0'):GetAddon('Dominos')
local LSM = LibStub('LibSharedMedia-3.0')
local TimerMixin = Addon.TimerMixin
local TimerBorder = Addon.TimerBorder
local TimerBarSettingsMixin = {}

local function getStockFont()
    return TimerMixin.stockFontObject:GetFont()
end

local function applyFont(bar, fontString)
    local stockPath = getStockFont()
    local fontID = bar:GetFontID()
    local fontPath = fontID and LSM:Fetch(LSM.MediaType.FONT, fontID) or stockPath
    local size = bar:GetFontSize()
    local outline = bar:GetFontOutline()
    local ok, loaded = pcall(fontString.SetFont, fontString, fontPath, size, outline)

    if not ok or loaded == false then
        fontString:SetFont(stockPath, size, outline)
    end

    if outline == '' then
        fontString:SetShadowOffset(TimerMixin.stockFontObject:GetShadowOffset())
    else
        fontString:SetShadowOffset(0, 0)
    end
end

function TimerBarSettingsMixin:ApplyTimerBarStyle(timer)
    timer:SetTexture(self:GetTextureID())
    timer:SetBorder(self:ShowingBorder(), self:GetBorderID(), self:GetBorderSize(), self:GetCustomBorderColor())
    applyFont(self, timer.label)
    applyFont(self, timer.time)
    timer:SetTextShown(self:ShowingLabel(), self:ShowingTime())
end

function TimerBarSettingsMixin:UpdateTimerBarStyle()

    for _, timer in ipairs(self:GetTimers()) do
        self:ApplyTimerBarStyle(timer)
    end

    self:Layout()
end

function TimerBarSettingsMixin:OnMediaRegistered(mediaType, key)
    local sets = self.sets
    if (mediaType == LSM.MediaType.STATUSBAR and key == sets.texture)
        or (mediaType == LSM.MediaType.BORDER and key == sets.border)
        or (mediaType == LSM.MediaType.FONT and key == sets.font) then
        self:UpdateTimerBarStyle()
    end
end

function TimerBarSettingsMixin:SetDesiredWidth(width)
    self.sets.width = width
    self:Layout()
end

function TimerBarSettingsMixin:GetDesiredWidth()
    return self.sets.width
end

function TimerBarSettingsMixin:SetDesiredHeight(height)
    self.sets.height = height
    self:Layout()
end

function TimerBarSettingsMixin:GetDesiredHeight()
    return self.sets.height
end

function TimerBarSettingsMixin:SetTextureID(textureID)
    self.sets.texture = textureID
    self:UpdateTimerBarStyle()
end

function TimerBarSettingsMixin:GetTextureID()
    local textureID = self.sets.texture

    if textureID and LSM:IsValid(LSM.MediaType.STATUSBAR, textureID) then
        return textureID
    end

    return LSM:GetDefault(LSM.MediaType.STATUSBAR)
end

function TimerBarSettingsMixin:GetBorderOutset()

    if not self:ShowingBorder() then
        return 0
    end

    return TimerBorder:GetOutset(self:GetBorderID(), self:GetBorderSize())
end

function TimerBarSettingsMixin:SetShowBorder(enable)
    self.sets.showBorder = enable and true or false
    self:UpdateTimerBarStyle()
end

function TimerBarSettingsMixin:ShowingBorder()
    return self.sets.showBorder
end

function TimerBarSettingsMixin:SetBorderID(borderID)
    self.sets.border = borderID or nil
    self:UpdateTimerBarStyle()
end

function TimerBarSettingsMixin:GetBorderID()
    local borderID = self.sets.border

    if borderID and LSM:IsValid(LSM.MediaType.BORDER, borderID) then
        return borderID
    end
end

function TimerBarSettingsMixin:SetBorderSize(size)
    self.sets.borderSize = size
    self:UpdateTimerBarStyle()
end

function TimerBarSettingsMixin:GetBorderSize()
    return self.sets.borderSize
end

function TimerBarSettingsMixin:SetBorderColor(hex)
    self.sets.borderColor = hex
    self:UpdateTimerBarStyle()
end

function TimerBarSettingsMixin:GetBorderColor()
    local color = self:GetCustomBorderColor() or TimerBorder:GetStockColor(self:GetBorderID())

    return Dominos:GetHexFromColor(color:GetRGBA())
end

function TimerBarSettingsMixin:GetCustomBorderColor()
    local hex = self.sets.borderColor

    return hex and Dominos:GetColorFromHex(hex)
end

function TimerBarSettingsMixin:GetColor(key)
    local colors = self.sets.colors
    local hex = colors and colors[key]

    return hex and Dominos:GetColorFromHex(hex) or self.DEFAULT_COLORS[key]
end

function TimerBarSettingsMixin:GetColorHex(key)
    return Dominos:GetHexFromColor(self:GetColor(key):GetRGBA())
end

function TimerBarSettingsMixin:SetColor(key, hex)
    local colors = self.sets.colors

    if hex then
        if not colors then
            colors = {}
            self.sets.colors = colors
        end

        colors[key] = hex
    elseif colors then
        colors[key] = nil

        if next(colors) == nil then
            self.sets.colors = nil
        end
    end

    self:UpdateColors()
end

function TimerBarSettingsMixin:SetFontID(fontID)
    self.sets.font = fontID or nil
    self:UpdateTimerBarStyle()
end

function TimerBarSettingsMixin:GetFontID()
    local fontID = self.sets.font

    if fontID and LSM:IsValid(LSM.MediaType.FONT, fontID) then
        return fontID
    end
end

function TimerBarSettingsMixin:SetFontSize(size)
    self.sets.fontSize = size
    self:UpdateTimerBarStyle()
end

function TimerBarSettingsMixin:GetFontSize()

    if self.sets.fontSize then
        return self.sets.fontSize
    end

    local _, size = getStockFont()

    return Round(size)
end

function TimerBarSettingsMixin:SetFontOutline(outline)
    self.sets.fontOutline = outline
    self:UpdateTimerBarStyle()
end

function TimerBarSettingsMixin:GetFontOutline()

    if self.sets.fontOutline then
        return self.sets.fontOutline
    end

    local _, _, flags = getStockFont()
    flags = flags or ''

    if flags:find('THICKOUTLINE', 1, true) then
        return 'THICKOUTLINE'
    elseif flags:find('OUTLINE', 1, true) then
        return 'OUTLINE'
    end

    return ''
end

function TimerBarSettingsMixin:SetShowLabel(enable)
    self.sets.showLabel = enable and true or false
    self:UpdateTimerBarStyle()
end

function TimerBarSettingsMixin:ShowingLabel()
    return self.sets.showLabel
end

function TimerBarSettingsMixin:SetShowTime(enable)
    self.sets.showTime = enable and true or false
    self:UpdateTimerBarStyle()
end

function TimerBarSettingsMixin:ShowingTime()
    return self.sets.showTime
end

Addon.TimerBarSettingsMixin = TimerBarSettingsMixin
