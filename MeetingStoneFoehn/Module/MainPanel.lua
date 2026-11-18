local math_floor = math.floor
local math_min = math.min
local pcall = pcall
local format = format
local tostring = tostring

local C_Timer = C_Timer

MEETINGSTONE_UI_E_POINTS = MEETINGSTONE_UI_E_POINTS or {}
BuildEnv(...)

MainPanel = Addon:NewModule(UI:GetClass('PanelNative'):New(UIParent), 'MainPanel', 'AceEvent-3.0')

local DEFAULT_WIDTH, DEFAULT_HEIGHT = 1042, 597
local SIZE_WIDTH_KEY, SIZE_HEIGHT_KEY = 'foehnWidth', 'foehnHeight'

local function GetUIScale()
    local scale = Profile:GetSetting('uiscale')
    if scale == nil then
        return DEFAULT_CONFIG.fallback.uiscale
    elseif scale < 0.5 then
        return 0.5
    end
    return scale
end

function MainPanel:OnInitialize()
    UI:Embed(self, 'Refresh')

    self:SetSize(DEFAULT_WIDTH, DEFAULT_HEIGHT)
    self:SetText(format(L['集合石 - Foehn %s'], ADDON_VERSION))

    local logoButton = CreateFrame('Button', nil, self)
    local logoSize = 46
    local portrait = self.PortraitContainer
    if portrait and portrait.portrait and portrait:IsShown() then
        logoSize = 58
        logoButton:SetPoint('CENTER', portrait.portrait, 'CENTER', 0, 0)
        logoButton:SetFrameLevel(self:GetFrameLevel() + 520)
    else
        logoButton:SetPoint('TOPLEFT', self, 'TOPLEFT', -20, 20)
    end
    logoButton:SetSize(logoSize, logoSize)

    local border = logoButton:CreateTexture(nil, 'OVERLAY')
    border:SetAllPoints()
    border:SetTexture('Interface\\LFGFrame\\UI-LFG-Eye-Border')

    local icon = logoButton:CreateTexture(nil, 'ARTWORK')
    icon:SetSize(logoSize, logoSize)
    icon:SetPoint('CENTER')

    icon:SetAtlas('groupfinder-eye-flipbook-searching')

    local EYE_LOOP_DURATION = 2.0
    self.eyeAnim = icon:CreateAnimationGroup()
    self.eyeAnim:SetLooping('REPEAT')
    local eyeFlip = self.eyeAnim:CreateAnimation('FlipBook')
    eyeFlip:SetOrder(1)
    eyeFlip:SetDuration(EYE_LOOP_DURATION)
    eyeFlip:SetSmoothing('NONE')
    eyeFlip:SetFlipBookRows(8)
    eyeFlip:SetFlipBookColumns(11)
    eyeFlip:SetFlipBookFrames(80)

    self.eyeIcon = icon

    logoButton:SetHighlightTexture('Interface\\LFGFrame\\UI-LFG-Eye-Highlight')
    logoButton:SetPushedTexture('Interface\\LFGFrame\\UI-LFG-Eye-Pressed')

    logoButton:SetScript('OnClick', function()
        if PVEFrame_ToggleFrame then
            PVEFrame_ToggleFrame()
        elseif ToggleLFG then
            ToggleLFG()
        end
    end)

    local function StartEyeAnimation()
        self.eyeAnim:Play()
    end

    local function StopEyeAnimation()
        self.eyeAnim:Stop()
    end

    self:EnableUIPanel(true)
    self:SetTabStyle('BOTTOM')
    self:SetTopHeight(80)
    self:RegisterForDrag('LeftButton')
    self:SetMovable(true)
    self:SetScript('OnDragStart', self.StartMoving)
    self:SetScript('OnDragStop', self.StopMovingOrSizing)
    self:SetClampedToScreen(true)
    self.resizeGrip = UI:EnablePanelResize(self, {
        width = DEFAULT_WIDTH,
        height = DEFAULT_HEIGHT,
        store = MEETINGSTONE_UI_E_POINTS,
        widthKey = SIZE_WIDTH_KEY,
        heightKey = SIZE_HEIGHT_KEY,
        bottomReserve = 30,
        tooltip = L['左键拖拽自由拉伸尺寸，右键单击恢复默认'],
    })
    Addon.MainPanel = self
    UI:RegisterUIPanel(self)

    self:SetScale(GetUIScale())
    UI:SetMenuScaleSource(GetUIScale)

    self:HookScript('OnHide', function()
        StopEyeAnimation()
        local anchor1, _, anchor2, x, y = self:GetPoint()
        MEETINGSTONE_UI_E_POINTS.x = x
        MEETINGSTONE_UI_E_POINTS.y = y
        MEETINGSTONE_UI_E_POINTS.a1 = anchor1
        MEETINGSTONE_UI_E_POINTS.a2 = anchor2
    end)

    self:HookScript('OnShow', function()
        StartEyeAnimation()
        C_Timer.After(0, function()
            self:SendMessage('MEETINGSTONE_OPEN')
        end)
        self.resizeGrip:RestoreSize()
        if (MEETINGSTONE_UI_E_POINTS ~= nil and MEETINGSTONE_UI_E_POINTS.x ~= nil) then
            self:ClearAllPoints()
            self:SetPoint(MEETINGSTONE_UI_E_POINTS.a1, UIParent, MEETINGSTONE_UI_E_POINTS.a2, MEETINGSTONE_UI_E_POINTS.x,
                MEETINGSTONE_UI_E_POINTS.y)
        end
    end)

    self:RegisterEvent('AJ_PVE_LFG_ACTION')
    self:RegisterEvent('DISPLAY_SIZE_CHANGED', 'ClampToScreen')
    self:RegisterEvent('UI_SCALE_CHANGED', 'ClampToScreen')
    self:RegisterEvent('AJ_PVP_LFG_ACTION', 'AJ_PVE_LFG_ACTION')

    PVEFrame:UnregisterEvent('AJ_PVE_LFG_ACTION')
    PVEFrame:UnregisterEvent('AJ_PVP_LFG_ACTION')

    self.GameTooltip = UI:GetClass('Tooltip'):New(self)
end

function MainPanel:ClampToScreen()
    if self:IsShown() then
        self.resizeGrip:RestoreSize()
    end
end

function MainPanel:SetUIScale(scale)
    self:SetScale(scale)
    self:ClampToScreen()
end

function MainPanel:OnEnable()
    C_LFGList.RequestAvailableActivities()
    local missingArt = UI:GetMissingArt()
    if missingArt then
        System:Log(format(L['缺少暴雪界面图（%s），已换成纯色或不显示'], missingArt))
    end
end

function MainPanel:AJ_PVE_LFG_ACTION()
    Addon:ShowModule('MainPanel')
    MainPanel:SelectPanel(BrowsePanel)
end
