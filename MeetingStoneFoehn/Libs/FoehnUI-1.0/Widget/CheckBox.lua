-- 勾选框：暴雪标准的小方框，字写在框右边，点字也算点框。
-- 业务会直接读.Text（量字宽对齐、改颜色），这个字段名不能改。
local UI = LibStub('FoehnUI-1.0')

local CheckBox = UI:NewClass('CheckBox', 'CheckButton')

local BOX_SIZE = 20
local TEXT_GAP = 2

local TEXTURE_UP = [[Interface\Buttons\UI-CheckBox-Up]]
local TEXTURE_DOWN = [[Interface\Buttons\UI-CheckBox-Down]]
local TEXTURE_CHECK = [[Interface\Buttons\UI-CheckBox-Check]]
local TEXTURE_CHECK_DISABLED = [[Interface\Buttons\UI-CheckBox-Check-Disabled]]
local TEXTURE_HIGHLIGHT = [[Interface\Buttons\UI-CheckBox-Highlight]]
local TEXTURE_WHITE = [[Interface\Buttons\WHITE8X8]]

function CheckBox:Constructor()
    self:SetSize(BOX_SIZE, BOX_SIZE)
    self:SetNormalTexture(TEXTURE_UP)
    self:SetPushedTexture(TEXTURE_DOWN)
    self:SetCheckedTexture(TEXTURE_CHECK)
    self:SetDisabledCheckedTexture(TEXTURE_CHECK_DISABLED)
    self:SetHighlightTexture(TEXTURE_HIGHLIGHT, 'ADD')

    self.Text = self:CreateFontString(nil, 'OVERLAY')
    self.Text:SetPoint('LEFT', self, 'RIGHT', TEXT_GAP, 0)
    self:SetFontString(self.Text)
    UI:SetButtonFonts(self, 'GameFontNormalSmall', 'GameFontHighlightSmall', 'GameFontDisableSmall')
end

-- 点击区往右伸出一个字宽，字有多长就能点多远。
function CheckBox:SetText(text)
    self.Text:SetText(text)
    local width = self.Text:GetWidth()
    self:SetHitRectInsets(0, -width, 0, 0)
end
