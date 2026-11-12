-- 主窗底下的页签按钮：人物面板那种从窗口底边垂下来的样式。
-- 两套三段式贴图（左角、中段、右角）：没选中的平一点，选中的高3像素、往上顶住窗口。
-- 选中的那颗灰掉（点了也没用），字往下挪一点，看起来跟窗口连成一体。
local UI = LibStub('FoehnUI-1.0')

local TabButton = UI:NewClass('TabButton', 'Button')

local HEIGHT = 32
local TEXT_PADDING = 30
local EDGE_WIDTH = 13.6

-- 贴图里左角、中段、右角的横向分界。两张图同一套切法，只是选中那张只用上半截。
local U_OUTER_LEFT, U_INNER_LEFT, U_INNER_RIGHT, U_OUTER_RIGHT = 0.05, 0.15625, 0.84375, 0.95

local IDLE = {
    file = [[Interface\PaperDollInfoFrame\UI-Character-InActiveTab]],
    height = 32,
    vBottom = 1,
    yOffset = -1,
    textY = 2,
}
local ACTIVE = {
    file = [[Interface\PaperDollInfoFrame\UI-Character-ActiveTab]],
    height = 35,
    vBottom = 0.546875,
    yOffset = 0,
    textY = -3,
}

local HIGHLIGHT_FILE = [[Interface\PaperDollInfoFrame\UI-Character-Tab-RealHighlight]]

-- 有新东西要看（比如有人申请）时页签上那道呼吸光，跟鼠标指上去的高亮同一张图。
local FLASH_DURATION = 0.8

local function Piece(button, look, u1, u2)
    local piece = button:CreateTexture(nil, 'BACKGROUND')
    piece:SetTexture(look.file)
    piece:SetTexCoord(u1, u2, 0, look.vBottom)
    return piece
end

local function BuildLook(button, look)
    local left = Piece(button, look, U_OUTER_LEFT, U_INNER_LEFT)
    left:SetSize(EDGE_WIDTH, look.height)
    left:SetPoint('TOPLEFT', 0, look.yOffset)

    local right = Piece(button, look, U_INNER_RIGHT, U_OUTER_RIGHT)
    right:SetSize(EDGE_WIDTH, look.height)
    right:SetPoint('TOPRIGHT', 0, look.yOffset)

    local middle = Piece(button, look, U_INNER_LEFT, U_INNER_RIGHT)
    middle:SetPoint('TOPLEFT', left, 'TOPRIGHT')
    middle:SetPoint('BOTTOMRIGHT', right, 'BOTTOMLEFT')

    return { left, middle, right }
end

local function ShowLook(pieces, shown)
    for i = 1, #pieces do
        pieces[i]:SetShown(shown)
    end
end

local function OnClick(self, mouseButton)
    PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    if mouseButton == 'LeftButton' and not IsModifierKeyDown() and self.onPick then
        self.onPick(self.index)
    end
end

function TabButton:Constructor()
    self:SetSize(10, HEIGHT)
    self.idleLook = BuildLook(self, IDLE)
    self.activeLook = BuildLook(self, ACTIVE)

    self:SetFontString(self:CreateFontString(nil, 'OVERLAY'))
    UI:SetButtonFonts(self, 'GameFontNormalSmall', 'GameFontHighlightSmall', 'GameFontHighlightSmall')

    self:SetHighlightTexture(HIGHLIGHT_FILE, 'ADD')
    local glow = self:GetHighlightTexture()
    glow:ClearAllPoints()
    glow:SetPoint('TOPLEFT', 3, 5)
    glow:SetPoint('BOTTOMRIGHT', -3, 0)
    glow:SetTexCoord(0.1, 0.9, 0, 1)

    self:SetMotionScriptsWhileDisabled(true)
    self:RegisterForClicks('LeftButtonUp', 'RightButtonUp')
    self:SetScript('OnClick', OnClick)
end

-- index是第几页，onPick(index)是点中时要做的事；主窗建按钮时一次给好。
function TabButton:Bind(index, onPick)
    self.index = index
    self.onPick = onPick
end

-- 换字以后再调，宽度按字宽算。
function TabButton:SetActive(active)
    ShowLook(self.idleLook, not active)
    ShowLook(self.activeLook, active)
    self:SetEnabled(not active)
    self:GetFontString():SetPoint('CENTER', 0, (active and ACTIVE or IDLE).textY)
    self:SetWidth(self:GetTextWidth() + TEXT_PADDING)
end

function TabButton:SetFlashing(flashing)
    local flash = self.Flash
    if not flash then
        if not flashing then
            return
        end
        flash = UI:GetClass('AlphaFlash'):New(self)
        flash:Hide()
        flash:SetPoint('TOPLEFT', 4, 5)
        flash:SetPoint('BOTTOMRIGHT', -4, 0)
        flash:SetTexture(HIGHLIGHT_FILE)
        flash:SetTexCoord(0.1, 0.9, 0, 1)
        flash:SetDuration(FLASH_DURATION)
        self.Flash = flash
    end
    flash:SetShown(flashing)
end
