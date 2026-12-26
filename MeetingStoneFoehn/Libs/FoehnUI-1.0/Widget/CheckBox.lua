-- 勾选框：暴雪标准的小方框，字写在框右边，点字也算点框。
-- 业务会直接读.Text（量字宽对齐、改颜色），这个字段名不能改。
-- 另有UI:NewCheckMark(行)：菜单行左边只画不点的标记，单选画圆点、多选画方框，跟过滤面板的圆点、这里的勾选框同一套图。
local UI = LibStub('FoehnUI-1.0')

local CheckBox = UI:NewClass('CheckBox', 'CheckButton')

local BOX_SIZE = 20
local TEXT_GAP = 2

local TEXTURE_UP = [[Interface\Buttons\UI-CheckBox-Up]]
local TEXTURE_DOWN = [[Interface\Buttons\UI-CheckBox-Down]]
local TEXTURE_CHECK = [[Interface\Buttons\UI-CheckBox-Check]]
local TEXTURE_CHECK_DISABLED = [[Interface\Buttons\UI-CheckBox-Check-Disabled]]
local TEXTURE_HIGHLIGHT = [[Interface\Buttons\UI-CheckBox-Highlight]]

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

-- ===== 菜单行的勾选标记 =====
-- 圆点图横着四格：空圈、选中的点、悬停、灰掉的点。
local TEXTURE_RADIO = [[Interface\Buttons\UI-RadioButton]]
local RADIO_SIZE = 16
-- 标记占行左边16宽。方框的图四周留白，画20宽时看得见的框正好14，不碰右边的字。
local MARK_CENTER = 8
-- 原图的线偏暗，菜单底又黑：空圈、方框、选中的圆点用同一张图叠加着再画一遍提亮，这是叠加那遍的不透明度。勾本来就亮，不叠。
-- 提亮强度按用户反馈比原先降两成：0.6→0.48、1→0.8、0.35→0.28。
local RADIO_LIFT, BOX_LIFT, DOT_LIFT = 0.48, 0.8, 0.28
-- 灰掉的项不提亮，整个再压暗一点。
local DISABLED_ALPHA = 0.6

local CheckMark = {}
CheckMark.__index = CheckMark

local function SetQuarter(texture, index)
    texture:SetTexCoord(index * 0.25, (index + 1) * 0.25, 0, 1)
end

-- 圆点和方框换着用（行是复用的），种类变了才换图。
local function SetKind(mark, isNotRadio)
    if mark.isNotRadio == isNotRadio then
        return
    end
    mark.isNotRadio = isNotRadio
    for _, texture in ipairs(mark.textures) do
        local size = isNotRadio and BOX_SIZE or RADIO_SIZE
        texture:SetSize(size, size)
        texture:SetTexCoord(0, 1, 0, 1)
    end
    if isNotRadio then
        mark.Box:SetTexture(TEXTURE_UP)
        mark.Lift:SetTexture(TEXTURE_UP)
        mark.Hover:SetTexture(TEXTURE_HIGHLIGHT)
    else
        for _, texture in ipairs(mark.textures) do
            texture:SetTexture(TEXTURE_RADIO)
        end
        SetQuarter(mark.Box, 0)
        SetQuarter(mark.Lift, 0)
        SetQuarter(mark.Shine, 1)
        SetQuarter(mark.Hover, 2)
    end
    mark.Lift:SetAlpha(isNotRadio and BOX_LIFT or RADIO_LIFT)
end

function CheckMark:SetState(isNotRadio, checked, enabled)
    isNotRadio, checked, enabled = isNotRadio and true or false, checked and true or false, enabled and true or false
    SetKind(self, isNotRadio)
    self.shown = true
    self.Box:Show()
    self.Box:SetAlpha(enabled and 1 or DISABLED_ALPHA)
    self.Lift:SetShown(enabled)
    self.Hover:SetShown(enabled)
    self.Tick:SetShown(checked)
    self.Shine:SetShown(checked and enabled and not isNotRadio)
    if isNotRadio then
        self.Tick:SetTexture(enabled and TEXTURE_CHECK or TEXTURE_CHECK_DISABLED)
    else
        SetQuarter(self.Tick, enabled and 1 or 3)
    end
end

function CheckMark:Hide()
    self.shown = false
    for _, texture in ipairs(self.textures) do
        texture:Hide()
    end
end

function CheckMark:IsShown()
    return self.shown
end

-- 建在这一行上，竖着居中、靠最左。悬停那张在行的高亮层，指着整行时客户端自己显示。
function UI:NewCheckMark(row)
    local mark = setmetatable({ shown = false }, CheckMark)
    mark.Box = row:CreateTexture(nil, 'OVERLAY', nil, 0)
    mark.Lift = row:CreateTexture(nil, 'OVERLAY', nil, 1)
    mark.Lift:SetBlendMode('ADD')
    mark.Tick = row:CreateTexture(nil, 'OVERLAY', nil, 2)
    mark.Shine = row:CreateTexture(nil, 'OVERLAY', nil, 3)
    mark.Shine:SetBlendMode('ADD')
    mark.Shine:SetAlpha(DOT_LIFT)
    mark.Hover = row:CreateTexture(nil, 'HIGHLIGHT')
    mark.Hover:SetBlendMode('ADD')
    mark.textures = { mark.Box, mark.Lift, mark.Tick, mark.Shine, mark.Hover }
    for _, texture in ipairs(mark.textures) do
        texture:SetPoint('CENTER', row, 'LEFT', MARK_CENTER, 0)
        texture:Hide()
    end
    return mark
end
