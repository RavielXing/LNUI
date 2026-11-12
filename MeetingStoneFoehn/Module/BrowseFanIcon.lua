-- 浏览页列表的老农粉丝标记：图标列的包装、悬停提示，以及认出粉丝那一行的金色跑马灯。
-- 要包BrowsePanel.ActivityList图标列的iconHandler，跟BrowseFilter一样等加载门（Main.lua的Addon:OnLoadedReady）。
-- 加载门按登记先后跑，这个文件在Module.xml里排在BrowseFilter.lua后面，装的时候过滤面板（InitSeasonFilter）已经装好。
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

-- 申请人列表（ApplicantPanel.lua）用的是同一盏灯：实现在这儿，只把一个入口借出去，不另抄一份。
-- 那边文件在Module.xml里排在这文件前面，加载时这个表还不存在，所以它是在重画行的时候现取的。
Addon.LaonongMarquee = { Apply = ApplyMarquee }
-- 设置页开关改了：把两个列表里可见的行重画一遍，灯当场亮/灭。
local function RefreshVisible(list)
    if not list then return end
    for i = 1, list:GetShownCount() do
        local row = list:GetButton(i)
        if row then row:FireFormat() end
    end
end

function Addon.LaonongMarquee.Refresh()
    local BrowsePanel = Addon:GetModule('BrowsePanel', true)
    local ApplicantPanel = Addon:GetModule('ApplicantPanel', true)
    RefreshVisible(BrowsePanel and BrowsePanel.ActivityList)
    RefreshVisible(ApplicantPanel and ApplicantPanel.ApplicantList)
end

local function Run()
    -- FanList只有这个函数里用，取成局部，别往共享命名空间里写（同BrowseFilter）。
    local FanList = Addon.FanList
    local BrowsePanel = Addon:GetModule('BrowsePanel')

    -- 队伍里有人在粉丝名单上（名单来自整合包）就给列表那行挂图标。
    -- 没装整合包时整段不装（FanList.Enabled）：图标列不包、每行不判粉丝、悬停提示不挂。之后整合包才加载的，
    -- FanList那边收到ADDON_LOADED再回调这里补装；名单就绪那一下会重画可见行，图标会出来。
    local function InstallLaonong()
        local LAONONG_ICON = [[Interface\AddOns\MeetingStoneFoehn\Media\laonong]]

        -- 名单版本：名单就绪时加1，让就绪前算出来的空结果自动作废，不用整张清空。
        local laonongVersion = 1

        local laonongCache = setmetatable({}, {__mode = "k"})

        -- 粉丝名单要登录后过一会儿才填好，没好之前查不到人不算数，不能记进缓存，
        -- 不然那些行会一直停在好友或战网图标上，永远轮不到粉丝图标。
        local donatorsReady = false

        -- 名单就绪只会走到一次：顺手把两个列表当前可见的那几行重画一遍，让登录时先画出来的旧图标、没亮的灯当场纠正
        -- （申请人列表的粉丝判定也读这份名单）。别调列表的Refresh()，它会把列表滚回顶部；这里只重画可见的滚动行。
        local function SetDonatorsReady()
            if donatorsReady then return end
            donatorsReady = true
            laonongVersion = laonongVersion + 1
            if FanList then FanList.Invalidate() end
            Addon.LaonongMarquee.Refresh()
        end

        -- 名单没填好时不能当“就绪”：HasLaonongFan会把“名字读全但名单空”的行记成非粉丝，图标要等成员版本变才出来。
        -- 先等8秒让163UI自己填；还没填好就每5秒看一次，最多看一分钟，真没有数据才按空名单处理。
        local READY_POLL_SECONDS = 5
        local READY_POLL_MAX = 12
        local fanDataMissing = false
        local function PollDonators(attempt)
            if FanList.Ready() then
                SetDonatorsReady()
            elseif attempt >= READY_POLL_MAX then
                fanDataMissing = true
                SetDonatorsReady()
            else
                C_Timer.After(READY_POLL_SECONDS, function() PollDonators(attempt + 1) end)
            end
        end

        -- 延迟调整合包的粉丝表接口填players，避免初始化冲突。
        C_Timer.After(8, function()
            if type(U1Donators) ~= "table" then
                -- 接口还没建出来（163UI后加载或版本不同），等它；真等不到按空名单处理。
                PollDonators(0)
                return
            end
            if FanList.Ready() then
                SetDonatorsReady()
                return
            end
            pcall(function()
                local f
                if U1Donators.CreateFrame then f = U1Donators:CreateFrame() end
                if f then f:Hide() end
            end)
            if FanList.Ready() then
                SetDonatorsReady()
            else
                PollDonators(0)
            end
        end)

        -- 补判：名字没读全、又还没认出粉丝的行（缓存里rev是nil），过一会儿把这几行再画一次。
        -- 缺的名字暴雪往往晚一点才给，FanList.GetMemberNames会补读；读到了图标当场出来，不用等下一次列表刷新。
        -- 只重画这几行（FireFormat只重算这一行），别Refresh()，会把列表滚回顶部；名字读全了、认出粉丝了的行不重画，不闪。
        -- 有上限：同一支队同一个成员版本号最多补RETRY_DELAYS那么多次；整个列表同时只排一个定时器，一次把要补的行一起画。
        local RETRY_DELAYS = { 0.2, 0.5 }
        local retryQueued = false

        local function RetryUndecided()
            retryQueued = false
            local list = BrowsePanel and BrowsePanel.ActivityList
            if not list or not list:IsVisible() then return end
            for i = 1, list:GetShownCount() do
                local row = list:GetButton(i)
                if row and row:IsShown() then
                    local activity = list:GetItem(row:GetID())
                    local cache = activity and laonongCache[activity]
                    if cache and cache.rev == nil then
                        row:FireFormat()
                    end
                end
            end
        end

        local function QueueRetry(cache, rev)
            if cache.retryRev ~= rev then
                cache.retryRev, cache.retries = rev, 0
            end
            if cache.retries >= #RETRY_DELAYS then return end
            cache.retries = cache.retries + 1
            if retryQueued then return end
            retryQueued = true
            C_Timer.After(RETRY_DELAYS[cache.retries], RetryUndecided)
        end

        local function HasLaonongFan(activity)
            if not activity then return false end
            -- 缓存键用队伍成员版本号，别用revision：年龄字段每秒把revision推一次，用它等于每秒给每一行重算一遍，
            -- 每次白读一张GetSearchResultInfo大表。成员名单本来就按rosterVersion缓存，按revision重算也不会更新鲜。
            local rev
            if activity.GetRosterVersion then rev = activity:GetRosterVersion() end
            rev = rev or 0
            local cache = laonongCache[activity]
            -- 缓存一直有效，直到队伍成员变了（rosterVersion变）或名单就绪（version变）。
            if cache then
                if cache.rev == rev and cache.version == laonongVersion then return cache.fan end
            else
                cache = { rev = rev, version = laonongVersion, fan = false }
                laonongCache[activity] = cache
            end
            -- 名单还没好时结果不算数，但也要按这支队记一次，不记的话每次重画都要把整队成员重查一遍。
            if not donatorsReady or fanDataMissing then
                return false
            end

            -- 成员名单走FanList（和tooltip共用一份缓存，一趟读全队），这里只做判定。
            -- 队员名不带服务器，只能按名字查；队长的名字单独补一次，粉丝自己开的队才不会漏。
            local names = FanList.GetMemberNames(activity)
            -- 每次重算都从没有开始：只置真不置假的话，粉丝退队后图标一直挂着。
            cache.fan = false
            if names then
                for i = 1, #names do
                    if FanList.IsFanName(names[i]) then
                        cache.fan = true
                        break
                    end
                end
            end
            -- 成员表里队长那条不一定有名字；粉丝自己开的队要单独查一次队长，不然永远不亮。
            -- 队长名也可能不带服务器，IsFan会按玩家本服补，同服队长照样能认出来。
            local leader = activity.GetLeader and activity:GetLeader()
            if leader and FanList.IsFan(leader) then
                cache.fan = true
            end
            -- 名单读全了才记版本。受限时成员读不到，残缺结果记下来的话，离开受限后只要这条结果没再刷新，
            -- 图标就一直不出来。FanList那层也是同一条规矩：残缺结果不留档。
            -- 已经是粉丝的队（队长命中）可以先记，成员表缺名字不妨碍这个结论。
            local numMembers = activity.GetNumMembers and activity:GetNumMembers()
            if cache.fan or (FanList.Ready() and names and not issecretvalue(numMembers) and type(numMembers) == 'number' and #names >= numMembers) then
                cache.rev, cache.version = rev, laonongVersion
            else
                cache.rev = nil
                QueueRetry(cache, rev)
            end
            return cache.fan
        end

        -- 图标列这次画行刚判过的那一条和结论：画行时图标列先跑、跑马灯紧跟着要同一个结论，直接拿，用完就清。
        -- 再判一遍的话，名字没读全的行会把整队再读一次，补判次数（RETRY_DELAYS）也会一次画行就用掉两次。
        local judgedActivity, judgedFan

        -- 自己、队伍、已申请、金牌、银牌的标记排在粉丝前面：这几种行图标列沿用原图标，不亮灯，悬停也不出粉丝提示。
        -- 三处共用这一份，灯、图标、提示认的是同一批行。
        local function OutranksFan(activity)
            return activity:IsSelf() or activity:IsInActivity() or activity:IsApplication()
                or activity:IsGoldLeader() or activity:IsSilverLeader()
        end

        -- 这一行算不算“亮老农标记的行”：图标列那套判断（不可用、先让位的几种）在这里也走一遍，
        -- 跑马灯和图标是同一个身份，亮的位置必须一致，不能灯亮着牌子却没有。
        local function IsFanRow(activity)
            if activity ~= nil and activity == judgedActivity then
                judgedActivity = nil
                return judgedFan
            end
            if not activity or activity:IsUnusable() then return false end
            if OutranksFan(activity) then
                return false
            end
            return HasLaonongFan(activity) == true
        end

        -- 包装图标列的iconHandler：粉丝图标高于好友，低于自己、队伍、已申请、金牌、银牌。
        local iconColumn = BrowsePanel.ActivityList:GetColumn('@')
        local oldIconHandler = iconColumn.iconHandler
        iconColumn.iconHandler = function(activity)
            judgedActivity, judgedFan = activity, false
            if activity:IsUnusable() then return end

            -- 自己、队伍、已申请、金牌、银牌沿用原图标。
            if OutranksFan(activity) then
                return oldIconHandler(activity)
            end

            -- 粉丝图标优先于好友和战网图标（同一个人两个身份时也走这里）。字体色不归它管，
            -- 蓝色是核心在标题列按好友身份给的（IsAnyFriend），两边互不影响。
            if HasLaonongFan(activity) then
                judgedFan = true
                return LAONONG_ICON, 0, 1, 0, 1
            end

            return oldIconHandler(activity)
        end

        -- 粉丝图标的tooltip。核心在同一个事件上挂了金银牌导师的tooltip，一个事件名只能存一个回调，
        -- 所以先把原回调取出来，在新回调里接着调。
        local ActivityList = BrowsePanel.ActivityList
        local origGridEnter = ActivityList:GetCallback('OnGridEnter_@')
        ActivityList:SetCallback('OnGridEnter_@', function(view, button, activity)
            if origGridEnter then
                origGridEnter(view, button, activity)
            end
            if OutranksFan(activity) then return end
            if HasLaonongFan(activity) then
                GameTooltip:SetOwner(button.Icon, 'ANCHOR_RIGHT')
                GameTooltip:SetText(L['老农粉丝'], 1, 0.82, 0)
                GameTooltip:Show()
            end
        end)

        -- 粉丝行的跑马灯。表格每画一行都发OnItemFormatted（滚动、换页、成员变动都会画），
        -- 所以灯挂在这上面按“这一行当前是哪支队伍”现判：亮了就给灯，不亮就藏，不靠别处记得去关。
        -- 名单刚就绪那一下SetDonatorsReady也是靠重画可见行纠正的，灯跟着一起出来，不用再加一套刷新。
        local origFormatted = ActivityList:GetCallback('OnItemFormatted')
        ActivityList:SetCallback('OnItemFormatted', function(view, row, activity)
            if origFormatted then
                origFormatted(view, row, activity)
            end
            ApplyMarquee(row, IsFanRow(activity))
        end)
    end
    FanList.OnEnabled(InstallLaonong)
end

Addon:OnLoadedReady(Run)
