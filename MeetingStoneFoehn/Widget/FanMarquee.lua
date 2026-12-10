-- 老农粉丝行的金色跑马灯：给列表的一行上灯/下灯，把一个列表的可见行重画一遍。
-- 哪一行是粉丝、开关改了刷哪两个列表是业务那边的事：浏览页在Module\BrowseFanIcon.lua，申请人列表在Module\ApplicantPanel.lua。
-- 放在Widget里，比所有模块先加载，Addon.LaonongMarquee在模块文件跑之前就有了。
BuildEnv(...)
local Profile = Addon:GetModule('Profile')
-- 粉丝行的金色跑马灯
-- 四条金色描线把整行框起来，上下两条光带一正一反来回跑，合起来就是跑马灯。
-- 没用LNuiChat那套幻化循环图集（transmog-itemSlot-flipbook-loop-*，ChannelBar.lua的AttachTransmogPendingFX）：
-- 那四张图集在本版本客户端上取不到（C_Texture.GetAtlasInfo查出来是空），SetAtlas之后纹理是空的，
-- 加色叠上去什么都画不出来，所以照抄过去实测一点动静都没有。
-- 这里全部用SetColorTexture现画，不依赖任何图集，客户端只要跑得起来就一定看得见。
local MARQUEE_R, MARQUEE_G, MARQUEE_B = 1, 0.82, 0.18   -- 老农金，跟“老农粉丝”提示字一个色
local MARQUEE_RIM_ALPHA = 0.55        -- 行框描线的不透明度
local MARQUEE_SWEEP_SECONDS = 2.4     -- 光带跑一趟的时间
local MARQUEE_BAR_HEIGHT = 5          -- 光带高度（像素）
local MARQUEE_BAR_ALPHA = 0.95        -- 光带最亮处的不透明度
-- 摆位：行宽行高变了（列表换宽、换列宽、换行高）都要重摆，所以挂在OnSizeChanged上。
-- 描线贴着行的四条边；光带从行的左边外头起步，跑到右边外头，来回算一趟的距离在这里改。
local function LayoutMarquee(fx)
    local row = fx:GetParent()
    local width, height = row:GetWidth(), row:GetHeight()
    if width <= 0 or height <= 0 then return end
    fx.RimTop:ClearAllPoints()
    fx.RimTop:SetSize(width, 1)
    fx.RimTop:SetPoint('TOPLEFT', row, 'TOPLEFT', 0, 0)
    fx.RimBottom:ClearAllPoints()
    fx.RimBottom:SetSize(width, 1)
    fx.RimBottom:SetPoint('BOTTOMLEFT', row, 'BOTTOMLEFT', 0, 0)
    fx.RimLeft:ClearAllPoints()
    fx.RimLeft:SetSize(1, height)
    fx.RimLeft:SetPoint('TOPLEFT', row, 'TOPLEFT', 0, 0)
    fx.RimRight:ClearAllPoints()
    fx.RimRight:SetSize(1, height)
    fx.RimRight:SetPoint('TOPRIGHT', row, 'TOPRIGHT', 0, 0)
    local barWidth = math.max(60, width * 0.28)
    local travel = width + barWidth
    local top, bottom = fx.TopSweep, fx.BottomSweep

    if top then
        top:ClearAllPoints()
        top:SetSize(barWidth, MARQUEE_BAR_HEIGHT)
        top:SetPoint('CENTER', row, 'TOPLEFT', -barWidth / 2, 0)
        local stepWidth = barWidth / #top.Steps
        for i = 1, #top.Steps do top.Steps[i]:SetWidth(stepWidth) end
        if top.Move then top.Move:SetOffset(travel, 0) end
    end

    if bottom then
        bottom:ClearAllPoints()
        bottom:SetSize(barWidth, MARQUEE_BAR_HEIGHT)
        bottom:SetPoint('CENTER', row, 'TOPLEFT', width + barWidth / 2, -height)
        local stepWidth = barWidth / #bottom.Steps
        for i = 1, #bottom.Steps do bottom.Steps[i]:SetWidth(stepWidth) end
        if bottom.Move then bottom.Move:SetOffset(-travel, 0) end
    end
end

-- 列表行的底是浅色的拍品框，加色叠上去会被底色调成奶黄，看不太出来；用正常混合反而金得清楚。
local function AddRim(fx)
    local texture = fx:CreateTexture(nil, 'OVERLAY', nil, 0)
    texture:SetColorTexture(MARQUEE_R, MARQUEE_G, MARQUEE_B, MARQUEE_RIM_ALPHA)

    return texture
end

-- 一条光带：切两半，左半由透亮到实、右半由实到透亮，横向渐变出柔边，跑起来是一颗光珠不是一段硬边色块。
local function AddSweep(fx, key)
    local bar = CreateFrame('Frame', nil, fx)
    bar:SetHeight(MARQUEE_BAR_HEIGHT)
    local highlight = CreateColor(MARQUEE_R, MARQUEE_G, MARQUEE_B, MARQUEE_BAR_ALPHA)
    local clear = CreateColor(MARQUEE_R, MARQUEE_G, MARQUEE_B, 0)
    local leftHalf = bar:CreateTexture(nil, 'OVERLAY', nil, 1)
    leftHalf:SetColorTexture(1, 1, 1, 1)
    leftHalf:SetGradient('HORIZONTAL', clear, highlight)
    leftHalf:SetPoint('TOPLEFT')
    leftHalf:SetPoint('BOTTOMLEFT')
    local rightHalf = bar:CreateTexture(nil, 'OVERLAY', nil, 1)
    rightHalf:SetColorTexture(1, 1, 1, 1)
    rightHalf:SetGradient('HORIZONTAL', highlight, clear)
    rightHalf:SetPoint('TOPLEFT', leftHalf, 'TOPRIGHT')
    rightHalf:SetPoint('BOTTOMLEFT', leftHalf, 'BOTTOMRIGHT')
    bar.Steps = { leftHalf, rightHalf }
    fx[key] = bar

    return bar
end

-- 两条光带各挂各的动画组：一个组只动自己那条，互不牵连。开停都走这里，ApplyMarquee和OnHide共用。
-- 新灯先自己跑；每跑完一趟统一重启一次，后亮起来的行也在下一轮跟前面的同相。
local runningMarquees = setmetatable({}, { __mode = 'k' })
local syncTicker

local function RestartRunning()

    for fx in pairs(runningMarquees) do
        if fx:IsShown() then
            for i = 1, #fx.Sweeps do
                local anim = fx.Sweeps[i].Anim

                if anim then
                    anim:Stop()
                    anim:Play()
                end
            end
        end
    end
end

-- 有灯在跑才开着，一个都不剩就停，空闲时不占定时器。
local function UpdateTicker()

    if next(runningMarquees) then
        if not syncTicker then
            syncTicker = C_Timer.NewTicker(MARQUEE_SWEEP_SECONDS, RestartRunning)
        end
    elseif syncTicker then
        syncTicker:Cancel()
        syncTicker = nil
    end
end

local function SetMarqueeRunning(fx, running)
    local sweeps = fx.Sweeps
    if not sweeps then return end

    if running then
        if fx.Running then return end
        -- 看不见时不置Running（列表整个藏着时设置页改开关、名单就绪也会画行）：动画起不来，同步定时器白跑，
        -- 还没有OnHide来关它。等真露出来由OnShow再开。
        if not fx:IsVisible() then return end
        fx.Running = true
        runningMarquees[fx] = true

        for i = 1, #sweeps do
            local anim = sweeps[i].Anim

            if anim and not anim:IsPlaying() then
                anim:Play()
            end
        end

        UpdateTicker()
    else
        if not fx.Running then return end
        fx.Running = false
        runningMarquees[fx] = nil

        for i = 1, #sweeps do
            local anim = sweeps[i].Anim

            if anim and anim:IsPlaying() then
                anim:Stop()
            end
        end

        UpdateTicker()
    end
end

-- 一行一套：行是列表复用的，灯挂在行上跟着行走，换数据只换显示不换框。
local function CreateMarquee(row)
    local fx = CreateFrame('Frame', nil, row)
    fx:SetAllPoints(row)
    -- 格子是行的+1层，灯得压在格子上面，行框才不会被格子的图标和字盖住。
    fx:SetFrameLevel(row:GetFrameLevel() + 2)
    fx:EnableMouse(false)
    fx:Hide()
    fx.RimTop, fx.RimBottom = AddRim(fx), AddRim(fx)
    fx.RimLeft, fx.RimRight = AddRim(fx), AddRim(fx)
    local top, bottom = AddSweep(fx, 'TopSweep'), AddSweep(fx, 'BottomSweep')
    fx.Sweeps = { top, bottom }
    -- 两条光带一正一反：上边从左跑到右，下边从右跑到左，像光绕着行转。
    -- 跑多远在LayoutMarquee里按行宽算，这里只给时长和匀速。
    for i = 1, #fx.Sweeps do
        local bar = fx.Sweeps[i]
        local anim = bar:CreateAnimationGroup()
        anim:SetLooping('REPEAT')
        local move = anim:CreateAnimation('Translation')
        move:SetDuration(MARQUEE_SWEEP_SECONDS)
        move:SetSmoothing('NONE')
        bar.Anim, bar.Move = anim, move
    end

    fx:SetScript('OnSizeChanged', LayoutMarquee)
    -- 灯框自己是显示着的（上次画行判成亮），随父框重新露出来（搜索遮罩收起、面板重开）时接着跑：
    -- 父框藏起来那下OnHide已经把它停了，不重画行就没人再开。复用来的行Show以后同一次调用里就FireFormat重判，
    -- 不该亮的当场又藏掉，画面上看不到。
    fx:SetScript('OnShow', function(self)
        LayoutMarquee(self)
        SetMarqueeRunning(self, true)
    end)

    fx:SetScript('OnHide', function(self)
        SetMarqueeRunning(self, false)
    end)

    LayoutMarquee(fx)

    return fx
end

-- 每次画行按这一行的数据重判：亮就给灯（没有就现造），不亮就藏，行被列表换给别的队伍时灯跟着灭。
local function ApplyMarquee(row, show)

    if show and not Profile:GetExtra('LAONONG_MARQUEE') then
        show = false
    end

    local fx = row.MSFLaonongFX

    if not show then
        if fx then
            -- 无条件藏：行本身可能正被列表藏着，IsShown()看不出它其实亮着，留着就会在下次露出来。
            fx:Hide()
            SetMarqueeRunning(fx, false)
        end

        return
    end

    if not fx then
        fx = CreateMarquee(row)
        row.MSFLaonongFX = fx
    end

    if not fx:IsShown() then
        fx:Show()
    end

    SetMarqueeRunning(fx, true)
end

-- 把一个列表当前可见的行重画一遍（FireFormat只重算这一行），灯当场亮/灭。别调列表的Refresh()，会滚回顶部。
local function RefreshVisible(list)
    if not list then return end

    for i = 1, list:GetShownCount() do
        local row = list:GetButton(i)
        if row then row:FireFormat() end
    end
end

-- 浏览页和申请人列表（ApplicantPanel.lua）用的是同一盏灯：实现在这儿，只把入口借出去，不另抄一份。
-- 申请人列表在画行时现取；Refresh（开关改了刷哪两个列表）由Module\BrowseFanIcon.lua补上。
Addon.LaonongMarquee = { Apply = ApplyMarquee, RefreshList = RefreshVisible }
