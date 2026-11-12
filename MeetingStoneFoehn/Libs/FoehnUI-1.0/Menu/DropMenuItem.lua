-- 菜单里的一项：左边勾选位（单选圆点/多选勾），中间字，右边二级箭头；分隔线项只画一条横线。
-- 点击、悬停经ListRow转给菜单（OnItemClick/OnItemEnter/OnItemLeave），菜单按条目的字段决定怎么画、点了干什么。
local UI = LibStub('FoehnUI-1.0')

local DropMenuItem = UI:NewClass('DropMenuItem', UI:GetClass('ListRow'))

local ICON_SIZE = 16
local TEXT_GAP = 2
-- 勾选位、箭头各占的宽（图标16加2的空）。
local SLOT_WIDTH = 18
local SEPARATOR_HEIGHT = 8

local CHECK_TEXTURE = [[Interface\Common\UI-DropDownRadioChecks]]
local ARROW_TEXTURE = [[Interface\ChatFrame\ChatFrameExpandArrow]]
local SEPARATOR_TEXTURE = [[Interface\Common\UI-TooltipDivider-Transparent]]
local HIGHLIGHT_TEXTURE = [[Interface\QuestFrame\UI-QuestTitleHighlight]]
local WHITE8X8 = [[Interface\Buttons\WHITE8X8]]
local NORMAL_FONT = 'GameFontHighlightSmallLeft'
local DISABLED_FONT = 'GameFontNormalSmallLeft'

-- 勾选图是2×2四格：上排多选（左已勾、右没勾），下排单选（左已选、右没选）。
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

    -- 菜单项只认左键单击。不挂双击：挂了的话快速连点第二下进双击、不进单击，多选项会少切一次。
    self:RegisterForClicks('LeftButtonUp')
    self:SetScript('OnDoubleClick', nil)
end

-- checkable为假时不留勾选位，字顶到最左。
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

-- 菜单按最宽的一项定宽。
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

-- 到这里时客户端已经把勾选态翻过了：多选项按翻后的状态画勾，菜单拿GetChecked()当新值传给业务。
-- 不放音效、不改列表选中（菜单没有选中这回事）。
function DropMenuItem:OnClick()
    self:SetCheckState(self.checkable, self.isNotRadio, self:GetChecked())
    self:FireHandler('OnItemClick')
end
