-- 主面板：窗口本体和左上角那颗眼睛按钮。三套tooltip在Tooltips.lua，方法还挂在MainPanel上。
-- 顶上一串local是常用全局函数的别名，省得每次查_G。
local math_floor = math.floor
local math_min = math.min
local pcall = pcall
local format = format
local tostring = tostring

local C_Timer = C_Timer

-- 存档表（SavedVariables），存双击加入的勾选和面板坐标。这里只是在存档载入前垫个空表，要读值得等OnInitialize以后。
-- 注意：这行必须在BuildEnv之前，写进真_G。挪到后面会写进共享环境表并被缓存住，存档载入后读不到，坐标和勾选就不再保存。
MEETINGSTONE_UI_E_POINTS = MEETINGSTONE_UI_E_POINTS or {}
BuildEnv(...)

MainPanel = Addon:NewModule(GUI:GetClass('Panel'):New(UIParent), 'MainPanel', 'AceEvent-3.0')

function MainPanel:OnInitialize()
    GUI:Embed(self, 'Refresh')

    -- 高597：浏览页列表正好14个整行（每行32加间距1），最底下不露半行。宽1042：浏览页列宽合计1034（见BrowsePanel的表头）。
    -- 所有页签共用这个尺寸，改了要一起看管理活动、最近玩友、屏蔽名单三页的列宽：每页最后一列在行里会拉到行右边，表头要跟着补齐。
    self:SetSize(1042, 597)
    self:SetText(format(L['集合石 - Foehn %s'], ADDON_VERSION))

    -- 照着游戏自带的寻求组队按钮做的，眼睛是暴雪那套循环动画图集。
    local logoButton = CreateFrame('Button', nil, self)
    logoButton:SetSize(46, 46)
    logoButton:SetPoint('TOPLEFT', self, 'TOPLEFT', -20, 20)

    local border = logoButton:CreateTexture(nil, 'OVERLAY')
    border:SetAllPoints()
    border:SetTexture('Interface\\LFGFrame\\UI-LFG-Eye-Border')

    local icon = logoButton:CreateTexture(nil, 'ARTWORK')
    icon:SetSize(46, 46)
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
    GUI:RegisterUIPanel(self)

    local scale = Profile:GetSetting('uiscale')
    -- 下限跟设置界面的滑条一致（0.5），卡得更高的话拖小后一/reload就被打回去。
    -- 没设过时用1.0，别跟着下限变成0.5，不然新角色一打开就是半尺寸面板。
    if scale == nil then
        scale = DEFAULT_CONFIG.fallback.uiscale
    elseif scale < 0.5 then
        scale = 0.5
    end
    self:SetScale(scale)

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


    self.GameTooltip = GUI:GetClass('Tooltip'):New(self)
end

function MainPanel:OnEnable()
    C_LFGList.RequestAvailableActivities()
end

function MainPanel:AJ_PVE_LFG_ACTION()
    Addon:ShowModule('MainPanel')
    MainPanel:SelectPanel(BrowsePanel)
end

