local UI = LibStub('FoehnUI-1.0')

local floor, max, tonumber = math.floor, math.max, tonumber

local GRIP_SIZE = 14
local TRIANGLE_SIZE = 11
local TRIANGLE_INSET = 3
local TRIANGLE_R, TRIANGLE_G, TRIANGLE_B = 1, 0.82, 0
local ALPHA_IDLE = 0.35
local ALPHA_HOVER = 0.9
local FADE_SECONDS = 0.25
local LEVEL_GAP = 500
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
    self:SetScript('OnHide', self.EndDrag)
end

function Grip:Setup(opts)
    local panel = self.panel
    self.store, self.widthKey, self.heightKey = opts.store, opts.widthKey, opts.heightKey
    self.tooltip = opts.tooltip
    self.bottomReserve = opts.bottomReserve or 0
    panel.defaultWidth, panel.defaultHeight = opts.width, opts.height
    panel:SetResizable(true)
    panel:SetResizeBounds(opts.width, opts.height)
end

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

function UI:EnablePanelResize(panel, opts)
    local grip = Grip:New(panel)
    grip:Setup(opts)
    return grip
end
