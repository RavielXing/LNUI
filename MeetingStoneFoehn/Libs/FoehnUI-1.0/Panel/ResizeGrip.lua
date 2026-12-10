-- 主窗右下角的拉伸把手：左键按住拖改宽高（上边、左边不动），右键单击回默认尺寸。
-- 只能放大：最小就是默认尺寸，最大到屏幕边。战斗中按下不响应，也不给任何提示，外观不变。
-- 尺寸存在调用方给的表里（跟窗口位置同一张表），等于默认值的那一维不存，所以没拖过的存档里什么都不多。
-- 默认尺寸记在窗口的defaultWidth/defaultHeight上，表格列表按它算列宽放大了多少（Grid.lua）。
local UI = LibStub('FoehnUI-1.0')
local floor, max, tonumber = math.floor, math.max, tonumber
local GRIP_SIZE = 14              -- 命中区边长，钉在窗口右下角
local TRIANGLE_SIZE = 11          -- 三角形两条直角边
local TRIANGLE_INSET = 3          -- 直角离窗口右下角往里挪多少，别压在外框边上
local TRIANGLE_R, TRIANGLE_G, TRIANGLE_B = 1, 0.82, 0
local ALPHA_IDLE = 0.35
local ALPHA_HOVER = 0.9
local FADE_SECONDS = 0.25
local LEVEL_GAP = 500             -- 压在外框和各页内容上面
local CURSOR = 'UI_RESIZE_CURSOR'
local Grip = UI:NewClass('PanelResizeGrip', 'Button')

local function Round(v)
    return floor(v + 0.5)
end

local function Clamp(v, low, high)

    if v > high then
        v = high
    end

    if v < low then
        v = low
    end

    return v
end

-- 屏幕在窗口自己的坐标里有多大（窗口有自己的缩放）。
local function ScreenSize(panel)
    local parent = panel:GetParent()
    local scale = panel:GetScale()

    return parent:GetWidth() / scale, parent:GetHeight() / scale
end

local function ShowHover(self)
    self.fade:Stop()
    self:SetAlpha(ALPHA_HOVER)
end

local function FadeOut(self)

    if self:GetAlpha() > ALPHA_IDLE then
        self.fade:Play()
    end
end

local function FadeFinished(fade)
    fade:GetParent():SetAlpha(ALPHA_IDLE)
end

local function OnEnter(self)
    SetCursor(CURSOR)
    ShowHover(self)

    if not self.sizing then
        GameTooltip:SetOwner(self, 'ANCHOR_TOPLEFT')
        GameTooltip:SetText(self.tooltip, 1, 1, 1)
        GameTooltip:Show()
    end
end

local function OnLeave(self)

    if GameTooltip:IsOwned(self) then
        GameTooltip:Hide()
    end

    -- 拖的时候鼠标会滑出把手（顶到最小、最大尺寸时），光标和亮度等松手再收。
    if not self.sizing then
        SetCursor(nil)
        FadeOut(self)
    end
end

local function OnMouseDown(self, button)

    if button == 'LeftButton' then
        self:BeginDrag()
    end
end

local function OnMouseUp(self, button)

    if button == 'LeftButton' then
        self:EndDrag()
    elseif button == 'RightButton' then
        self:ResetSize()
    end
end

function Grip:Constructor(panel)
    self.panel = panel
    self:SetSize(GRIP_SIZE, GRIP_SIZE)
    self:SetPoint('BOTTOMRIGHT', panel, 'BOTTOMRIGHT', 0, 0)
    self:SetFrameLevel(panel:GetFrameLevel() + LEVEL_GAP)
    self:EnableMouse(true)
    -- 直角三角形：一块纯色方块，把左上角那个顶点挪到右上角，剩下右上、右下、左下三个点。不用贴图，也就没有缺图。
    local triangle = self:CreateTexture(nil, 'OVERLAY')
    triangle:SetColorTexture(TRIANGLE_R, TRIANGLE_G, TRIANGLE_B, 1)
    triangle:SetSize(TRIANGLE_SIZE, TRIANGLE_SIZE)
    triangle:SetPoint('BOTTOMRIGHT', -TRIANGLE_INSET, TRIANGLE_INSET)
    triangle:SetVertexOffset(UPPER_LEFT_VERTEX, TRIANGLE_SIZE, 0)
    self.Triangle = triangle
    local fade = self:CreateAnimationGroup()
    local alpha = fade:CreateAnimation('Alpha')
    alpha:SetFromAlpha(ALPHA_HOVER)
    alpha:SetToAlpha(ALPHA_IDLE)
    alpha:SetDuration(FADE_SECONDS)
    fade:SetScript('OnFinished', FadeFinished)
    self.fade = fade
    self:SetAlpha(ALPHA_IDLE)
    self:SetScript('OnEnter', OnEnter)
    self:SetScript('OnLeave', OnLeave)
    self:SetScript('OnMouseDown', OnMouseDown)
    self:SetScript('OnMouseUp', OnMouseUp)
    -- 拖到一半窗口被关（Esc、按键开关）：照松手处理，别让窗口一直粘在鼠标上。
    self:SetScript('OnHide', self.EndDrag)
end

-- 选项：width/height默认尺寸（也是下限），store存尺寸的表，widthKey/heightKey表里的键，tooltip悬停提示。
function Grip:Setup(opts)
    local panel = self.panel
    self.store, self.widthKey, self.heightKey = opts.store, opts.widthKey, opts.heightKey
    self.tooltip = opts.tooltip
    -- 窗口底下还挂着页签，最大高度要给它留出来，不然拖到屏幕底页签就点不到了。
    self.bottomReserve = opts.bottomReserve or 0
    panel.defaultWidth, panel.defaultHeight = opts.width, opts.height
    panel:SetResizable(true)
    panel:SetResizeBounds(opts.width, opts.height)
end

-- 按存档摆尺寸，夹在默认和屏幕之间（换了小分辨率、拔了显示器）。夹出来的不写回：存的是玩家要的，屏幕够大时还回来。
function Grip:RestoreSize()
    local panel, store = self.panel, self.store
    local defaultWidth, defaultHeight = panel.defaultWidth, panel.defaultHeight
    local screenWidth, screenHeight = ScreenSize(panel)
    local width = Clamp(tonumber(store[self.widthKey]) or defaultWidth, defaultWidth, max(defaultWidth, screenWidth))
    local height = Clamp(tonumber(store[self.heightKey]) or defaultHeight, defaultHeight,
        max(defaultHeight, screenHeight))
    width, height = Round(width), Round(height)

    if width ~= Round(panel:GetWidth()) or height ~= Round(panel:GetHeight()) then
        panel:SetSize(width, height)
    end
end

-- 等于默认的那一维存nil：老存档没有这两个键，读出来就是默认。
function Grip:SaveSize(width, height)
    local panel, store = self.panel, self.store
    store[self.widthKey] = width ~= panel.defaultWidth and width or nil
    store[self.heightKey] = height ~= panel.defaultHeight and height or nil
end

function Grip:BeginDrag()

    if self.sizing or InCombatLockdown() then
        return
    end

    local panel = self.panel
    local defaultWidth, defaultHeight = panel.defaultWidth, panel.defaultHeight
    -- 上边、左边不动，右边最多到屏幕右边，下边最多到屏幕底减掉页签那截。窗口现在已经比这大（刚换过分辨率）就按现在的算，免得一按就缩。
    local screenWidth, screenHeight = ScreenSize(panel)
    local maxWidth, maxHeight = screenWidth, screenHeight
    local left, top = panel:GetLeft(), panel:GetTop()

    if left and top then
        maxWidth, maxHeight = screenWidth - left, top - self.bottomReserve
    end

    maxWidth = max(maxWidth, panel:GetWidth(), defaultWidth)
    maxHeight = max(maxHeight, panel:GetHeight(), defaultHeight)
    panel:SetResizeBounds(defaultWidth, defaultHeight, maxWidth, maxHeight)
    self.sizing = true

    if GameTooltip:IsOwned(self) then
        GameTooltip:Hide()
    end

    UI:BeginSizing()
    panel:StartSizing('BOTTOMRIGHT', true)
end

-- 松手：尺寸取整（拖出来的带小数，列宽和行会落在半像素上），存档，再让等着的列表、设置页重排一次。
function Grip:EndDrag()

    if not self.sizing then
        return
    end

    self.sizing = nil
    local panel = self.panel
    panel:StopMovingOrSizing()
    local width, height = Round(panel:GetWidth()), Round(panel:GetHeight())
    panel:SetSize(width, height)
    self:SaveSize(width, height)
    UI:EndSizing()

    if not self:IsMouseOver() then
        SetCursor(nil)
        FadeOut(self)
    end
end

-- 右键：回默认尺寸，左上角不动（窗口按中心锚着的话，直接改尺寸会四边一起缩，看着像窗口跳了）。
function Grip:ResetSize()

    if self.sizing or InCombatLockdown() then
        return
    end

    local panel = self.panel
    local left, top = panel:GetLeft(), panel:GetTop()
    panel:SetSize(panel.defaultWidth, panel.defaultHeight)

    if left and top then
        panel:ClearAllPoints()
        panel:SetPoint('TOPLEFT', panel:GetParent(), 'BOTTOMLEFT', left, top)
    end

    self:SaveSize(panel.defaultWidth, panel.defaultHeight)
end

-- 给窗口装上把手并设好默认尺寸，返回把手。
function UI:EnablePanelResize(panel, opts)
    local grip = Grip:New(panel)
    grip:Setup(opts)

    return grip
end
