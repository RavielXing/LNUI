-- 主面板：窗口本体和左上角那颗眼睛按钮。三套tooltip在Tooltips.lua，方法还挂在MainPanel上。
-- 顶上一串local是常用全局函数的别名，省得每次查_G。
local math_floor = math.floor
local math_min = math.min
local pcall = pcall
local format = format
local tostring = tostring

local C_Timer = C_Timer

-- 存档表（SavedVariables），存面板坐标，另有双击加入勾选的镜像（真值在账号存档quickJoin，见BrowsePanel:SetQuickJoin）。
-- 这里只是在存档载入前垫个空表，要读值得等OnInitialize以后。
-- 注意：这行必须在BuildEnv之前，写进真_G。挪到后面会写进共享环境表并被缓存住，存档载入后读不到，坐标就不再保存。
MEETINGSTONE_UI_E_POINTS = MEETINGSTONE_UI_E_POINTS or {}
BuildEnv(...)

-- 建窗时按存档里的开关选外框模板。TOC开了LoadSavedVariablesFirst，存档在文件作用域已经读进来，但存档库还没建，
-- 读到的是原始存档：存档库下线时把跟默认一样的值删掉，所以“没这个键”就是默认值（新界面），不能只认==true。
-- 全新存档、这次加载要整份重置、存档版本对不上，也都按默认算。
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
-- 新模板或它那套图集缺了就直接用老UI，别建到一半再换。
if useNativeUI and UI:IsArtMissing('panelNative') then
    useNativeUI = false
    nativeUIFallback = true
end

-- 提示框、候选框这些不是主窗的子框，靠这个标记跟着走同一套外观；老UI保持老样子。
UI.native = useNativeUI

MainPanel = Addon:NewModule(UI:GetClass(useNativeUI and 'PanelNative' or 'Panel'):New(UIParent), 'MainPanel', 'AceEvent-3.0')

-- 面板和弹出菜单共用的缩放。下限跟设置界面的滑条一致（0.5），卡得更高的话拖小后一/reload就被打回去。
-- 没设过时用1.0，别跟着下限变成0.5，不然新角色一打开就是半尺寸面板。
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

    -- 高597：浏览页列表正好14个整行（每行32加间距1），最底下不露半行。宽1042：浏览页列宽合计1034（见BrowsePanel的表头）。
    -- 所有页签共用这个尺寸，改了要一起看管理活动、最近玩友、屏蔽名单三页的列宽：每页最后一列在行里会拉到行右边，表头要跟着补齐。
    self:SetSize(1042, 597)
    self:SetText(format(L['集合石 - Foehn %s'], ADDON_VERSION))

    -- 照着游戏自带的寻求组队按钮做的，眼睛是暴雪那套循环动画图集。
    local logoButton = CreateFrame('Button', nil, self)
    local logoSize = 46
    if self.nativeUI and self.PortraitContainer and self.PortraitContainer.portrait then
        -- 新版外框左上角是头像圈，眼睛放进圈里并放大到银圈刚好贴住金圈内沿。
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

    -- 11列8行共80帧，就是QueueStatusButton排队时转的那个圈。
    icon:SetAtlas('groupfinder-eye-flipbook-searching')

    -- 转一圈的秒数，官方约2秒一圈。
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
    -- 挂在插件命名空间上，别挂_G。
    Addon.MainPanel = self
    UI:RegisterUIPanel(self)

    self:SetScale(GetUIScale())
    -- 菜单每次打开时按当前设置取缩放（设置页拖滑条后不用重载）。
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
        -- 推到下一帧，别拖慢面板显示。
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
    -- 新版资源缺件时已经回老UI了，说一句；平时只报老UI自己的缺件。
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

