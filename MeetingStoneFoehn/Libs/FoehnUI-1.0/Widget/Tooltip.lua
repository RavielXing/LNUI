-- 提示框两样东西：
-- Tooltip类：带小标题和分隔线的提示框（队伍/申请人/玩友三套提示框、菜单项提示用它）。
--      小标题上方自动画一条分隔线、跟上一段空开；AddSepatator单独插一条分隔线（名字少个r，业务一直这么叫，别改）。
-- 'Tooltip'混入：给任意按钮/框加SetTooltip(标题, 第二行, 第三行…)，指上去用游戏自己的GameTooltip显示。
local UI = LibStub('FoehnUI-1.0')

local select = select

local Tooltip = UI:NewClass('Tooltip', 'GameTooltip.GameTooltipTemplate')
-- 提示框模板要有名字（模板里的行按“名字TextLeftN”建），按序号起名。
Tooltip._Meta.__uiname = 'FoehnUITooltip'

-- 新版UI的深色九宫格；没有暴雪的样式表时按布局名套。
local DARK_STYLE = { layoutType = 'TooltipDefaultDarkLayout' }

function UI:ApplyDarkTooltipStyle(frame)
    local style = GAME_TOOLTIP_BACKDROP_STYLE_DEFAULT_DARK or DARK_STYLE
    if SharedTooltip_SetBackdropStyle then
        SharedTooltip_SetBackdropStyle(frame, style)
    elseif NineSliceUtil and NineSliceUtil.GetLayout and NineSliceUtil.ApplyLayout and frame.NineSlice then
        NineSliceUtil.ApplyLayout(frame.NineSlice, NineSliceUtil.GetLayout('TooltipDefaultDarkLayout'))
    end
end

-- 小标题比普通行往下多空的距离；每个小标题让整个框加高的量（暴雪算高时不知道这段空）。
local HEADER_GAP = 10
local HEADER_EXTRA_HEIGHT = 8
local HEADER_SEPARATOR_Y = -3
local SEPARATOR_Y = -5
local SEPARATOR_INSET = 5
local SEPARATOR_HEIGHT = 2
local SEPARATOR_R, SEPARATOR_G, SEPARATOR_B, SEPARATOR_A = 0.3, 0.3, 0.3, 0.7

-- 颜色三个都没给用默认的金黄字，给了一部分时缺的当0。
local function LineColor(r, g, b)
    if r or g or b then
        return r or 0, g or 0, b or 0
    end
    local color = NORMAL_FONT_COLOR
    return color.r, color.g, color.b
end

-- 不套深色九宫格：GameTooltip模板的OnHide每次都会把底板重置回默认布局
-- （GameTooltip_OnHide → SharedTooltip_SetBackdropStyle(self, nil)），
-- 只在构造时套一次的话，只有第一次显示是深色，之后又变回默认，前后不一致。
function Tooltip:Constructor()
    self.separators = {}
    self.usedSeparators = 0
    self.headerCount = 0
    self:SetFrameStrata('TOOLTIP')
    UI:ApplyFont(self, true)
end

-- 文本为空时暴雪不加行，行数不涨；这时返回nil，调用方别去染上一行。
local function Append(self, method, ...)
    local before = self:NumLines()
    self:SuperCall(method, ...)
    local line = self:NumLines()
    if line > before then
        return line
    end
end

-- 分隔线用完就藏，下一次SetOwner从头复用，不每次新建。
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

-- 换主人就是一张新提示框：分隔线全收起，小标题从零数。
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

-- 加一个空行，分隔线画在这一行里。框里还没东西时不加。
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

-- 行是游戏按需加的，新加的行显示前补一遍字体（插件没开自定义字体时这一句什么都不做）。
function Tooltip:Show()
    UI:ApplyFont(self)
    self:SuperCall('Show')
    self:SetHeight(self:GetHeight() + self.headerCount * HEADER_EXTRA_HEIGHT)
end

-- 菜单项提示共用的一个实例，第一次用时才建。
function Tooltip:GetGlobalTooltip()
    local shared = Tooltip.shared
    if not shared then
        shared = Tooltip:New(UIParent)
        Tooltip.shared = shared
    end
    return shared
end

-- SetTooltip混入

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

-- 第一行是标题，后面每个参数一行白字（自动换行）。可以反复调，换内容不新建表；标题给nil就不再弹。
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

-- 不设就用游戏的默认位置（右下角或跟着鼠标，看玩家设置）。
function Hint:SetTooltipAnchor(anchor)
    self.tooltipAnchor = anchor
end
