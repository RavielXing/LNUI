local UI = LibStub('FoehnUI-1.0')

local TitleWidget = UI:NewClass('TitleWidget', 'Frame')

local BG_R, BG_G, BG_B, BG_A = 0.95, 0.95, 1, 0.09
local TITLE_INSET = 5
local TITLE_LINE = 15
local OBJECT_INSET = 5

function TitleWidget:Constructor()
    local bg = self:CreateTexture(nil, 'BACKGROUND')
    bg:SetAllPoints(self)
    bg:SetColorTexture(BG_R, BG_G, BG_B, BG_A)

    local title = self:CreateFontString(nil, 'OVERLAY', 'GameFontNormalSmall')
    title:SetPoint('TOPLEFT', TITLE_INSET, -TITLE_INSET)

    self.Bg = bg
    self.Text = title
end

function TitleWidget:GetText()
    return (self.Text:GetText())
end

function TitleWidget:SetText(text)
    self.Text:SetText(text)
end

function TitleWidget:SetObject(object, left, right, top, bottom)
    left = left or OBJECT_INSET
    right = right or left
    top = top or left
    bottom = bottom or top

    self.Object = object
    object:SetParent(self)
    object:ClearAllPoints()
    object:SetPoint('TOPLEFT', left, -(top + TITLE_LINE))
    object:SetPoint('BOTTOMRIGHT', -right, bottom)
    object:Show()
    return object
end

function TitleWidget:SetBgShown(shown)
    self.Bg:SetShown(shown)
end

function TitleWidget:GetObject()
    return self.Object
end
