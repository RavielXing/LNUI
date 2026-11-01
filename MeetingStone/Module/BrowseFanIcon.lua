-- 浏览页列表的老农粉丝图标：图标列的包装和悬停提示。
-- 要包BrowsePanel.ActivityList图标列的iconHandler，跟BrowseFilter一样等加载门（Main.lua的Addon:OnLoadedReady）。
-- 加载门按登记先后跑，这个文件在Module.xml里排在BrowseFilter.lua后面，装的时候过滤面板（InitSeasonFilter）已经装好。
BuildEnv(...)

local function Run()
    -- FanList只有这个函数里用，取成局部，别往共享命名空间里写（同BrowseFilter）。
    local FanList = Addon.FanList
    local BrowsePanel = Addon:GetModule('BrowsePanel')

    -- 队伍里有人在粉丝名单上（名单来自整合包）就给列表那行挂图标。
    -- 没装整合包时整段不装（FanList.Enabled）：图标列不包、每行不判粉丝、悬停提示不挂。之后整合包才加载的，
    -- FanList那边收到ADDON_LOADED再回调这里补装；名单就绪那一下会重画可见行，图标会出来。
    local function InstallLaonong()
        local LAONONG_ICON = [[Interface\AddOns\MeetingStone\Media\laonong]]

        -- 名单版本：名单就绪时加1，让就绪前算出来的空结果自动作废，不用整张清空。
        local laonongVersion = 1

        local laonongCache = setmetatable({}, {__mode = "k"})

        -- 粉丝名单要登录后过一会儿才填好，没好之前查不到人不算数，不能记进缓存，
        -- 不然那些行会一直停在好友或战网图标上，永远轮不到粉丝图标。
        local donatorsReady = false

        -- 名单就绪只会走到一次：顺手把当前可见的那几行重画一遍，让登录时先画出来的旧图标当场纠正。
        -- 别调Refresh()，它会把列表滚回顶部；buttons是公开接口，FireFormat只重算这一行。
        local function SetDonatorsReady()
            if donatorsReady then return end
            donatorsReady = true
            laonongVersion = laonongVersion + 1
            if FanList then FanList.Invalidate() end
            if not BrowsePanel or not BrowsePanel.ActivityList then return end
            local buttons = BrowsePanel.ActivityList.buttons
            if not buttons then return end
            for i = 1, #buttons do
                local row = buttons[i]
                if row then row:FireFormat() end
            end
        end

        -- 延迟调整合包的粉丝表接口填players，避免初始化冲突。
        C_Timer.After(8, function()
            if type(U1Donators) ~= "table" then
                SetDonatorsReady()
                return
            end
            if type(U1Donators.players) == "table" then
                local n = 0
                for _ in pairs(U1Donators.players) do n = n + 1; break end
                if n > 0 then
                    SetDonatorsReady()
                    return
                end
            end
            pcall(function()
                local f
                if U1Donators.CreateFrame then f = U1Donators:CreateFrame() end
                if f then f:Hide() end
            end)
            -- 名单到这会儿要么本来就填好了，要么刚补填过，之后的判断可以记缓存了。
            SetDonatorsReady()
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
            local buttons = list and list.buttons
            if not buttons or not list:IsVisible() then return end
            for i = 1, #buttons do
                local row = buttons[i]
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
            if not donatorsReady then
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
            if cache.fan or (names and not issecretvalue(numMembers) and type(numMembers) == 'number' and #names >= numMembers) then
                cache.rev, cache.version = rev, laonongVersion
            else
                cache.rev = nil
                QueueRetry(cache, rev)
            end
            return cache.fan
        end

        -- 包装图标列的iconHandler：粉丝图标高于好友，低于自己、队伍、已申请、金牌、银牌。
        local oldIconHandler = BrowsePanel.ActivityList.sortButtons[1].iconHandler
        BrowsePanel.ActivityList.sortButtons[1].iconHandler = function(activity)
            if activity:IsUnusable() then return end

            -- 自己、队伍、已申请、金牌、银牌沿用原图标。
            if activity:IsSelf() or activity:IsInActivity() or activity:IsApplication()
                or activity:IsGoldLeader() or activity:IsSilverLeader() then
                return oldIconHandler(activity)
            end

            -- 粉丝图标优先于好友和战网图标（同一个人两个身份时也走这里）。字体色不归它管，
            -- 蓝色是核心在标题列按好友身份给的（IsAnyFriend），两边互不影响。
            if HasLaonongFan(activity) then
                return LAONONG_ICON, 0, 1, 0, 1
            end

            return oldIconHandler(activity)
        end

        -- 粉丝图标的tooltip。核心在同一个事件上挂了金银牌导师的tooltip，一个事件名只能存一个回调，
        -- 所以先把原回调取出来，在新回调里接着调。
        local ActivityList = BrowsePanel.ActivityList
        local origGridEnter = ActivityList.events and ActivityList.events['OnGridEnter_@']
        ActivityList:SetCallback('OnGridEnter_@', function(view, button, activity)
            if origGridEnter then
                origGridEnter(view, button, activity)
            end
            if activity:IsSelf() or activity:IsInActivity() or activity:IsApplication() then return end
            if activity:IsGoldLeader() or activity:IsSilverLeader() then return end
            if HasLaonongFan(activity) then
                GameTooltip:SetOwner(button.Icon, 'ANCHOR_RIGHT')
                GameTooltip:SetText(L['老农粉丝'], 1, 0.82, 0)
                GameTooltip:Show()
            end
        end)
    end
    FanList.OnEnabled(InstallLaonong)
end

Addon:OnLoadedReady(Run)
