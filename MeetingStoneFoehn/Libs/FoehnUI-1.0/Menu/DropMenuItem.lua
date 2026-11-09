local UI = LibStub('FoehnUI-1.0')

local DropMenuItem = UI:NewClass('DropMenuItem', UI:GetClass('ListRow'))

local ICON_SIZE = 16
local TEXT_GAP = 2
local SLOT_WIDTH = 18
local SEPARATOR_HEIGHT = 8

local CHECK_TEXTURE = [[Interface\Common\UI-DropDownRadioChecks]]
local ARROW_TEXTURE = [[Interface\ChatFrame\ChatFrameExpandArrow]]
local SEPARATOR_TEXTURE = [[Interface\Common\UI-TooltipDivider-Transparent]]
local HIGHLIGHT_TEXTURE = [[Interface\QuestFrame\UI-QuestTitleHighlight]]
local WHITE8X8 = [[Interface\Buttons\WHITE8X8]]
local NORMAL_FONT = 'GameFontHighlightSmallLeft'
local DISABLED_FONT = 'GameFontNormalSmallLeft'

local function SetCheckCoords(texture, isNotRadio, checked)
    local left = checked and 0 or 0.5
    local top = isNotRadio and 0 or 0.5
    texture:SetTexCoord(left, left + 0.5, top, top + 0.5)
end

function DropMenuItem:Constructor()
    local check = self:CreateTexture(nil, 'OVERLAY')
    check:SetTexture(CHECK_TEXTURE)
    check:SetSize(ICON_SIZE, ICON_SIZE)
    check:SetPoint('LEFT')

    local arrow = self:CreateTexture(nil, 'OVERLAY')
    arrow:SetTexture(ARROW_TEXTURE)
    arrow:SetSize(ICON_SIZE, ICON_SIZE)
    arrow:SetPoint('RIGHT')

    local text = self:CreateFontString(nil, 'OVERLAY')
    text:SetPoint('LEFT', check, 'RIGHT', TEXT_GAP, 0)

    local separator = self:CreateTexture(nil, 'BACKGROUND')
    separator:SetTexture(SEPARATOR_TEXTURE)
    separator:SetHeight(SEPARATOR_HEIGHT)
    separator:SetPoint('LEFT')
    separator:SetPoint('RIGHT')
    separator:Hide()

    self:SetFontString(text)
    UI:SetButtonFonts(self, NORMAL_FONT, nil, DISABLED_FONT)
    if UI.native and not UI:IsArtMissing('menuNative') then
        self:SetHighlightTexture(WHITE8X8, 'ADD')
        local highlight = self:GetHighlightTexture()
        highlight:SetVertexColor(0.85, 0.7, 0.25, 0.12)
        highlight:SetAllPoints(self)
    else
        self:SetHighlightTexture(HIGHLIGHT_TEXTURE, 'ADD')
    end

    self.CheckBox = check
    self.Arrow = arrow
    self.Text = text
    self.Separator = separator

    self:RegisterForClicks('LeftButtonUp')
    self:SetScript('OnDoubleClick', nil)
end

function DropMenuItem:SetCheckState(checkable, isNotRadio, checked)
    local check = self.CheckBox
    if checkable then
        SetCheckCoords(check, isNotRadio, checked)
        self.Text:SetPoint('LEFT', check, 'RIGHT', TEXT_GAP, 0)
        check:Show()
    else
        self.Text:SetPoint('LEFT')
        check:Hide()
    end
    self.checkable, self.isNotRadio = checkable or nil, isNotRadio or nil
    self:SetChecked(checked)
end

function DropMenuItem:SetHasArrow(hasArrow)
    self.Arrow:SetShown(hasArrow)
end

function DropMenuItem:SetSeparator(isSeparator)
    self.Separator:SetShown(isSeparator)
end

function DropMenuItem:SetFontObject(font)
    self:SetNormalFontObject(font or NORMAL_FONT)
end

function DropMenuItem:GetAutoWidth()
    local width = self.Text:GetStringWidth()
    if self.Arrow:IsShown() then
        width = width + SLOT_WIDTH
    end
    if self.CheckBox:IsShown() then
        width = width + SLOT_WIDTH
    end
    return width
end

function DropMenuItem:OnClick()
    self:SetCheckState(self.checkable, self.isNotRadio, self:GetChecked())
    self:FireHandler('OnItemClick')
end
