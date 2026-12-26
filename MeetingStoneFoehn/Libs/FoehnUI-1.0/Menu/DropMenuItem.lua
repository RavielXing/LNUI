-- 菜单里的一项：左边勾选位（单选圆点/多选方框，Widget/CheckBox.lua的NewCheckMark），中间字，右边二级箭头；分隔线项只画一条横线。
-- 点击、悬停经ListRow转给菜单（OnItemClick/OnItemEnter/OnItemLeave），菜单按条目的字段决定怎么画、点了干什么。
local UI = LibStub('FoehnUI-1.0')

local DropMenuItem = UI:NewClass('DropMenuItem', UI:GetClass('ListRow'))

local ICON_SIZE = 16
-- 勾选位、箭头各占的宽（图标16加2的空）。
local SLOT_WIDTH = 18
local SEPARATOR_HEIGHT = 8

local ARROW_TEXTURE = [[Interface\ChatFrame\ChatFrameExpandArrow]]
local SEPARATOR_TEXTURE = [[Interface\Common\UI-TooltipDivider-Transparent]]
local HIGHLIGHT_TEXTURE = [[Interface\QuestFrame\UI-QuestTitleHighlight]]
-- 整行底铺到离菜单边这么远，留给边框。
local ART_MARGIN = 6
local NORMAL_FONT = 'GameFontHighlightSmallLeft'
local DISABLED_FONT = 'GameFontNormalSmallLeft'

function DropMenuItem:Constructor()
    local arrow = self:CreateTexture(nil, 'OVERLAY')
    arrow:SetTexture(ARROW_TEXTURE)
    arrow:SetSize(ICON_SIZE, ICON_SIZE)
    arrow:SetPoint('RIGHT')

    local text = self:CreateFontString(nil, 'OVERLAY')
    text:SetPoint('LEFT', SLOT_WIDTH, 0)

    local separator = self:CreateTexture(nil, 'BACKGROUND')
    separator:SetTexture(SEPARATOR_TEXTURE)
    separator:SetHeight(SEPARATOR_HEIGHT)
    separator:SetPoint('LEFT')
    separator:SetPoint('RIGHT')
    separator:Hide()

    self:SetFontString(text)
    UI:SetButtonFonts(self, NORMAL_FONT, nil, DISABLED_FONT)
    -- 单选菜单里当前选着的那项铺一条金底；多选、普通项不铺
    local active, hover = UI:NewRowArt(self)
    if active then
        self.Active, self.Hover = active, hover
    else
        self:SetHighlightTexture(HIGHLIGHT_TEXTURE, 'ADD')
    end

    self.CheckMark = UI:NewCheckMark(self)
    self.Arrow = arrow
    self.Text = text
    self.Separator = separator

    -- 不挂双击：挂了的话快速连点第二下进双击、不进单击，多选项会少切一次。
    self:RegisterForClicks('LeftButtonUp')
    self:SetScript('OnDoubleClick', nil)
end

-- checkable为假时不留勾选位，字顶到最左。
function DropMenuItem:SetCheckState(checkable, isNotRadio, checked)
    if checkable then
        self.CheckMark:SetState(isNotRadio, checked, self:IsEnabled())
    else
        self.CheckMark:Hide()
    end
    self.Text:SetPoint('LEFT', checkable and SLOT_WIDTH or 0, 0)
    self.checkable, self.isNotRadio = checkable or nil, isNotRadio or nil
    self:SetChecked(checked)
    -- 行是复用的，每次都按这一项重设
    if self.Active then
        self.Active:SetShown(checkable and not isNotRadio and checked and true or false)
    end
end

-- 铺着金底的、点不了的（标题、分隔线、灰掉的）不要悬停，灰掉的勾选标记也跟着暗。勾选态、能不能点都定了以后再调。
function DropMenuItem:RefreshHover()
    if self.checkable then
        self.CheckMark:SetState(self.isNotRadio, self:GetChecked(), self:IsEnabled())
    end
    if self.Active then
        self.Hover:SetAlpha(self:IsEnabled() and not self.Active:IsShown() and 1 or 0)
    end
end

-- 整行底往两边铺到菜单边框内侧。右边有滚动条时铺到行尾为止，不盖滚动条。行是复用的，每次画行都来一遍，没变就不动。
function DropMenuItem:FitArt(paddingLeft, paddingRight, hasScrollBar)
    local left = math.max(0, paddingLeft - ART_MARGIN)
    local right = hasScrollBar and 0 or math.max(0, paddingRight - ART_MARGIN)
    if self.Active and (self.artLeft ~= left or self.artRight ~= right) then
        self.artLeft, self.artRight = left, right
        UI:PlaceRowArt(self.Active, self, left, right)
        UI:PlaceRowArt(self.Hover, self, left, right)
    end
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
    if self.CheckMark:IsShown() then
        width = width + SLOT_WIDTH
    end
    return width
end

-- 到这里时客户端已经把勾选态翻过了：多选项按翻后的状态画勾，菜单拿GetChecked()当新值传给业务。
-- 不放音效、不改列表选中（菜单没有选中这回事）。
function DropMenuItem:OnClick()
    self:SetCheckState(self.checkable, self.isNotRadio, self:GetChecked())
    self:RefreshHover()
    self:FireHandler('OnItemClick')
end
