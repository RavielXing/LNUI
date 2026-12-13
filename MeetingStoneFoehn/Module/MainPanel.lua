-- 主面板：窗口本体和左上角那颗眼睛按钮。三套tooltip在Tooltips.lua，方法还挂在MainPanel上。
-- 顶上一串local是常用全局函数的别名，省得每次查_G。
local format = format

-- 存档表（SavedVariables），存面板坐标，另有双击加入勾选的镜像（真值在账号存档quickJoin，见BrowsePanel:SetQuickJoin）。
-- 这里只是在存档载入前垫个空表，要读值得等OnInitialize以后。
-- 注意：这行必须在BuildEnv之前，写进真_G。挪到后面会写进共享环境表并被缓存住，存档载入后读不到，坐标就不再保存。
MEETINGSTONE_UI_E_POINTS = MEETINGSTONE_UI_E_POINTS or {}
BuildEnv(...)

MainPanel = Addon:NewModule(UI:GetClass('PanelNative'):New(UIParent), 'MainPanel', 'AceEvent-3.0')

-- 默认尺寸，也是右下角拉伸的下限（只能放大）。高597：浏览页列表正好14个整行（每行32加间距1），最底下不露半行。
-- 宽1042：浏览页列宽合计1034（见BrowsePanel的表头）。所有页签共用，改了要一起看管理活动、最近玩友、屏蔽名单三页的列宽。
-- 拖大以后各页表格按同一比例放宽每一列（FoehnUI的Grid.lua），高度多出来的就多显示几行，不对齐整行。
local DEFAULT_WIDTH, DEFAULT_HEIGHT = 1042, 597
-- 拖出来的尺寸存在面板坐标那张表里，“恢复全部默认”会连同位置一起清掉。别的分叉读这张表的x/y/a1/a2/QuickJoin，键名别撞。
local SIZE_WIDTH_KEY, SIZE_HEIGHT_KEY = 'foehnWidth', 'foehnHeight'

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

    self:SetSize(DEFAULT_WIDTH, DEFAULT_HEIGHT)
    self:SetText(format(L['集合石 - Foehn %s'], ADDON_VERSION))

    -- 照着游戏自带的寻求组队按钮做的，眼睛是暴雪那套循环动画图集。
    local logoButton = CreateFrame('Button', nil, self)
    local logoSize = 46
    local portrait = self.PortraitContainer
    if portrait and portrait.portrait and portrait:IsShown() then
        -- 外框左上角是头像圈，眼睛放进圈里并放大到银圈刚好贴住金圈内沿。
        -- 主窗缺件换纯色时头像圈藏掉了（Panel.lua），眼睛挂在窗口左上角。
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
    -- 拖着主窗时不跑右侧面板、菜单的展开收起过渡（UI:BeginMoving把正在跑的落到终点）。
    self:SetScript('OnDragStart', function()
        UI:BeginMoving(self)
        self:StartMoving()
    end)
    self:SetScript('OnDragStop', function()
        self:StopMovingOrSizing()
        UI:EndMoving()
    end)
    self:SetClampedToScreen(true)
    -- 存档表在这时已经载入（OnInitialize在ADDON_LOADED之后），“恢复全部默认”清它用的是wipe，表还是这一张。
    self.resizeGrip = UI:EnablePanelResize(self, {
        width = DEFAULT_WIDTH,
        height = DEFAULT_HEIGHT,
        store = MEETINGSTONE_UI_E_POINTS,
        widthKey = SIZE_WIDTH_KEY,
        heightKey = SIZE_HEIGHT_KEY,
        -- 页签挂在窗口底边下面30（FoehnUI的Panel.lua：TAB_DROP），拖动上限给它留出来。
        bottomReserve = 30,
        tooltip = L['左键拖拽自由拉伸尺寸，右键单击恢复默认'],
    })
    -- 挂在插件命名空间上，别挂_G。
    Addon.MainPanel = self
    UI:RegisterUIPanel(self)

    self:SetScale(GetUIScale())
    -- 菜单每次打开时按当前设置取缩放（设置页拖滑条后不用重载）。
    UI:SetMenuScaleSource(GetUIScale)
    -- 展开收起的过渡（悬浮窗摘要、右侧面板、菜单）按设置开关；设置页改了当场改（OptionPanel里的smoothAnimations）。
    UI:SetAnimationsEnabled(Profile:GetExtra('SMOOTH_ANIMATIONS'))

    self:HookScript('OnHide', function()
        -- 拖到一半被Esc/快捷键关掉：OnDragStop不来，别让UI.moving一直指着看不见的主窗。
        if UI.moving == self then
            UI:EndMoving()
        end
        StopEyeAnimation()
        local anchor1, _, anchor2, x, y = self:GetPoint()
        MEETINGSTONE_UI_E_POINTS.x = x
        MEETINGSTONE_UI_E_POINTS.y = y
        MEETINGSTONE_UI_E_POINTS.a1 = anchor1
        MEETINGSTONE_UI_E_POINTS.a2 = anchor2
    end)

    self:HookScript('OnShow', function()
        StartEyeAnimation()
        self.resizeGrip:RestoreSize()
        if (MEETINGSTONE_UI_E_POINTS ~= nil and MEETINGSTONE_UI_E_POINTS.x ~= nil) then
            self:ClearAllPoints()
            self:SetPoint(MEETINGSTONE_UI_E_POINTS.a1, UIParent, MEETINGSTONE_UI_E_POINTS.a2, MEETINGSTONE_UI_E_POINTS.x,
                MEETINGSTONE_UI_E_POINTS.y)
        end
        -- 要当场发，别推到下一帧：打开面板那次自动搜在这条消息里，C_LFGList.Search只能在点击/按键（硬件事件）里调，
        -- 定时器回调已经离开了那次点击，客户端会拦下、什么都不搜，还报“插件导致界面行为失效”。
        -- 小地图图标、按键、/ms、暴雪组队窗口转过来的打开都是点击或按键，这里还在那次事件里。放在尺寸、位置恢复之后，列表按最终大小刷。
        self:SendMessage('MEETINGSTONE_OPEN')
    end)

    self:RegisterEvent('AJ_PVE_LFG_ACTION')
    -- 换分辨率、换窗口模式、改游戏界面缩放：开着的话按新屏幕把尺寸夹回来。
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

-- 设置页改集合石自己的缩放：屏幕在窗口坐标里的大小跟着变，拖大过的窗口要重新夹一次。
function MainPanel:SetUIScale(scale)
    self:SetScale(scale)
    self:ClampToScreen()
    self:SendMessage('MEETINGSTONE_UI_SCALE_CHANGED', scale)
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

