local math_floor = math.floor
local math_min = math.min
local pcall = pcall
local format = format
local tostring = tostring

local C_Timer = C_Timer

MEETINGSTONE_UI_E_POINTS = MEETINGSTONE_UI_E_POINTS or {}
BuildEnv(...)

local function WantsNativeUI()
    local default = DEFAULT_CONFIG.account.enableNativeUI == true
    local db = _G.MEETINGSTONE_UI_DB
    if type(db) ~= 'table' or db.RESET_ALL_PENDING == true then
        return default
    end
    if tonumber(db.saveVersion) ~= Profile.SAVE_VERSION then
        return default
    end
    local global = db.global
    if type(global) ~= 'table' or global.enableNativeUI == nil then
        return default
    end
    return global.enableNativeUI == true
end

local useNativeUI = WantsNativeUI()
local nativeUIFallback = false
if useNativeUI and UI:IsArtMissing('panelNative') then
    useNativeUI = false
    nativeUIFallback = true
end

UI.native = useNativeUI

MainPanel = Addon:NewModule(UI:GetClass(useNativeUI and 'PanelNative' or 'Panel'):New(UIParent), 'MainPanel', 'AceEvent-3.0')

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

    self:SetSize(1042, 597)
    self:SetText(format(L['集合石 - Foehn %s'], ADDON_VERSION))

    local logoButton = CreateFrame('Button', nil, self)
    local logoSize = 46
    if self.nativeUI and self.PortraitContainer and self.PortraitContainer.portrait then
        logoSize = 58
        logoButton:SetPoint('CENTER', self.PortraitContainer.portrait, 'CENTER', 0, 0)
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
        if (MEETINGSTONE_UI_E_POINTS ~= nil and MEETINGSTONE_UI_E_POINTS.x ~= nil) then
            self:ClearAllPoints()
            self:SetPoint(MEETINGSTONE_UI_E_POINTS.a1, UIParent, MEETINGSTONE_UI_E_POINTS.a2, MEETINGSTONE_UI_E_POINTS.x,
                MEETINGSTONE_UI_E_POINTS.y)
        end
    end)

    self:RegisterEvent('AJ_PVE_LFG_ACTION')
    self:RegisterEvent('AJ_PVP_LFG_ACTION', 'AJ_PVE_LFG_ACTION')

    PVEFrame:UnregisterEvent('AJ_PVE_LFG_ACTION')
    PVEFrame:UnregisterEvent('AJ_PVP_LFG_ACTION')


    self.GameTooltip = UI:GetClass('Tooltip'):New(self)
end

function MainPanel:OnEnable()
    C_LFGList.RequestAvailableActivities()
    if nativeUIFallback then
        System:Log(format(L['新版界面资源缺失（%s），已回退到老界面'], UI:GetMissingArt('panelNative') or ''))
    else
        local missingArt = UI:GetMissingArt()
        if missingArt then
            System:Log(format(L['缺少暴雪界面图（%s），已换成纯色或不显示'], missingArt))
        end
    end
end

function MainPanel:AJ_PVE_LFG_ACTION()
    Addon:ShowModule('MainPanel')
    MainPanel:SelectPanel(BrowsePanel)
end

