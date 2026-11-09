local UI = LibStub('FoehnUI-1.0')

local select = select

local Tooltip = UI:NewClass('Tooltip', 'GameTooltip.GameTooltipTemplate')
Tooltip._Meta.__uiname = 'FoehnUITooltip'

local DARK_STYLE = { layoutType = 'TooltipDefaultDarkLayout' }

function UI:ApplyDarkTooltipStyle(frame)
    local style = GAME_TOOLTIP_BACKDROP_STYLE_DEFAULT_DARK or DARK_STYLE
    if SharedTooltip_SetBackdropStyle then
        SharedTooltip_SetBackdropStyle(frame, style)
    elseif NineSliceUtil and NineSliceUtil.GetLayout and NineSliceUtil.ApplyLayout and frame.NineSlice then
        NineSliceUtil.ApplyLayout(frame.NineSlice, NineSliceUtil.GetLayout('TooltipDefaultDarkLayout'))
    end
end

local HEADER_GAP = 10
local HEADER_EXTRA_HEIGHT = 8
local HEADER_SEPARATOR_Y = -3
local SEPARATOR_Y = -5
local SEPARATOR_INSET = 5
local SEPARATOR_HEIGHT = 2
local SEPARATOR_R, SEPARATOR_G, SEPARATOR_B, SEPARATOR_A = 0.3, 0.3, 0.3, 0.7

local function LineColor(r, g, b)
    if r or g or b then
        return r or 0, g or 0, b or 0
    end
    local color = NORMAL_FONT_COLOR
    return color.r, color.g, color.b
end

function Tooltip:Constructor()
    self.separators = {}
    self.usedSeparators = 0
    self.headerCount = 0
    self:SetFrameStrata('TOOLTIP')
    if UI.native and not UI:IsArtMissing('boxNative') then
        UI:ApplyDarkTooltipStyle(self)
    end
end

local function Append(self, method, ...)
    local before = self:NumLines()
    self:SuperCall(method, ...)
    local line = self:NumLines()
    if line > before then
        return line
    end
end

local function NextSeparator(self)
    local used = self.usedSeparators + 1
    self.usedSeparators = used
    local separator = self.separators[used]
    if not separator then
        separator = self:CreateTexture(nil, 'OVERLAY')
        separator:SetColorTexture(SEPARATOR_R, SEPARATOR_G, SEPARATOR_B, SEPARATOR_A)
        separator:SetHeight(SEPARATOR_HEIGHT)
        separator:SetPoint('LEFT', SEPARATOR_INSET, 0)
        separator:SetPoint('RIGHT', -SEPARATOR_INSET, 0)
        self.separators[used] = separator
    end
    separator:Show()
    return separator
end

function Tooltip:SetOwner(...)
    self:SuperCall('SetOwner', ...)
    for i = 1, self.usedSeparators do
        self.separators[i]:Hide()
    end
    self.usedSeparators = 0
    self.headerCount = 0
end

function Tooltip:AddHeader(text, r, g, b, wrap)
    local line = Append(self, 'AddLine', text, nil, nil, nil, wrap)
    if not line then
        return
    end
    local left = self:GetLeftLine(line)
    if line > 1 then
        local above = self:GetLeftLine(line - 1)
        left:SetFontObject('GameTooltipHeaderText')
        left:SetPoint('TOPLEFT', above, 'BOTTOMLEFT', 0, -HEADER_GAP)
        NextSeparator(self):SetPoint('TOP', above, 'BOTTOM', 0, HEADER_SEPARATOR_Y)
        self.headerCount = self.headerCount + 1
    end
    left:SetTextColor(LineColor(r, g, b))
end

function Tooltip:AddSepatator()
    if self:NumLines() == 0 then
        return
    end
    self:SuperCall('AddLine', ' ')
    NextSeparator(self):SetPoint('TOP', self:GetLeftLine(self:NumLines()), 'TOP', 0, SEPARATOR_Y)
end

function Tooltip:AddLine(text, r, g, b, wrap)
    local line = Append(self, 'AddLine', text, nil, nil, nil, wrap)
    if not line then
        return
    end
    local left = self:GetLeftLine(line)
    left:SetFontObject('GameTooltipText')
    left:SetTextColor(LineColor(r, g, b))
end

function Tooltip:AddDoubleLine(textLeft, textRight, rL, gL, bL, rR, gR, bR)
    local line = Append(self, 'AddDoubleLine', textLeft, textRight)
    if not line then
        return
    end
    local left, right = self:GetLeftLine(line), self:GetRightLine(line)
    left:SetFontObject('GameTooltipText')
    left:SetTextColor(LineColor(rL, gL, bL))
    right:SetFontObject('GameTooltipText')
    right:SetTextColor(LineColor(rR, gR, bR))
end

function Tooltip:Show()
    self:SuperCall('Show')
    self:SetHeight(self:GetHeight() + self.headerCount * HEADER_EXTRA_HEIGHT)
end

function Tooltip:GetGlobalTooltip()
    local shared = Tooltip.shared
    if not shared then
        shared = Tooltip:New(UIParent)
        Tooltip.shared = shared
    end
    return shared
end


local Hint = UI:NewMixin('Tooltip')

local function ShowHint(owner)
    local lines = owner.foehnTooltip
    if not lines.text then
        return
    end
    if owner.tooltipAnchor then
        GameTooltip:SetOwner(owner, owner.tooltipAnchor)
    else
        GameTooltip_SetDefaultAnchor(GameTooltip, owner)
    end
    GameTooltip:SetText(lines.text)
    for i = 1, lines.count do
        local text = lines[i]
        if text == nil then
            break
        end
        GameTooltip:AddLine(text, 1, 1, 1, true)
    end
    GameTooltip:Show()
end

local function HideHint()
    GameTooltip:Hide()
end

function Hint:SetTooltip(text, ...)
    local lines = self.foehnTooltip
    if not lines then
        lines = { count = 0 }
        self.foehnTooltip = lines
        self:HookScript('OnEnter', ShowHint)
        self:HookScript('OnLeave', HideHint)
    end
    local count = select('#', ...)
    for i = 1, count do
        lines[i] = (select(i, ...))
    end
    for i = count + 1, lines.count do
        lines[i] = nil
    end
    lines.count = count
    lines.text = text
end

function Hint:SetTooltipAnchor(anchor)
    self.tooltipAnchor = anchor
end
