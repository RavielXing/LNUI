-- 浏览页的过滤增强：职责过滤、组合过滤器，加载门在文件末尾。
-- 赛季和职业面板拆在三个文件里（BrowseSeasonPanel、BrowseSeasonSections、BrowseGroupFilterRows），只定义BrowsePanel的方法，
-- 由这里的Run()调InitSeasonFilter装上。屏蔽快捷键不在这里，在BlockList.lua末尾；
-- 行右键菜单在BrowseMenu.lua，粉丝图标在BrowseFanIcon.lua。
BuildEnv(...)

-- 模块在各自文件加载时就建好了，这里加载期取和Run()里取是同一个对象。
local BrowsePanel = Addon:GetModule('BrowsePanel')
local Profile = Addon:GetModule('Profile')

-- 大秘境面板的副本勾选（BrowsePanel.SeasonFilter，有勾选才调）：正选只留勾上的组，反向（SeasonFilterExclude）藏勾上的组；
-- 两种都只留大秘境队伍（服务端那边同样按难度位收窄，见ServerFilter.Build）。
local function SeasonDungeonPasses(activity)
    local checked = BrowsePanel.SeasonFilter[activity:GetGroupID()]
    if BrowsePanel.SeasonFilterExclude then
        checked = not checked
    end
    return checked and activity:IsMythicPlusActivity()
end

-- 同职、坦克/治疗/输出这几项的判断。职责开关在存档库建好以后才取得到，判定时现取当前角色档那张表。
local function CreateRoleChecks()
    -- 职责过滤
    -- 坦克、治疗、输出、多选-或每个角色一份（Profile:GetRoleFilters）。判定时现取，角色档切换或重建不会拿着旧表；
    -- 同职过滤（FILTER_JOB）还是账号共用，照旧读存档根。
    -- 同职过滤拿玩家自己的职责去比，别写死'DAMAGER'：那样治疗和坦克勾了会把同职业输出的队也一起藏掉。
    -- takeover是赛季面板上开着人数区间的职责（GroupFilter.GetRoleTakeover）：那几项主面板的开关不参与，
    -- 人数由面板判，同一个量只在一处下结论。“多选-或”只在剩下的主面板职责开关之间起作用。
    local NO_TAKEOVER = {}
    -- 自己的职业和职责一轮之内不会变，按过滤轮次记一份（BrowsePanel:RoundValue），同职过滤开着时每轮只读一次。
    local function ComputeMyClass()
        local _, myclass = UnitClass("player")
        return myclass
    end
    local function ComputeMyRole()
        -- 全局GetSpecialization在12.1只由兼容层（CVar loadDeprecationFallbacks）补上，走C_SpecializationInfo。
        local spec = C_SpecializationInfo.GetSpecialization()
        local roleFn = GetSpecializationRole or (C_SpecializationInfo and C_SpecializationInfo.GetSpecializationRole)
        return spec and roleFn and roleFn(spec)
    end
    local function CheckJobsFilter(data, tcount, hcount, dcount, ignore_same_job, activity, takeover)
        takeover = takeover or NO_TAKEOVER
        if ignore_same_job and MEETINGSTONE_UI_DB.FILTER_JOB then
            local myclass = BrowsePanel:RoundValue('myClass', ComputeMyClass)
            local myrole = BrowsePanel:RoundValue('myRole', ComputeMyRole)
            local roles = activity:GetMemberRoles()
            for i = 1, activity:GetNumMembers() do
                local entry = roles[i]
                if myrole and entry and entry.role == myrole and entry.class == myclass then
                    return false
                end
            end
        end
        -- 计数表可能是secret：读不到就不因为这项藏，跟CountsPass一个口径，别拿去比较。
        if issecrettable(data) then
            return true
        end
        local tank, healer, damage = data.TANK, data.HEALER, data.DAMAGER
        if issecretvalue(tank) or issecretvalue(healer) or issecretvalue(damage) then
            return true
        end
        -- 每次判都取当前角色档的表：角色档切换/重建时，加载期捕获的那张引用可能已经不是现在这张。
        local filters = Profile:GetRoleFilters()
        local useTank = filters.FILTER_TANK and not takeover.TANK
        local useHealer = filters.FILTER_HEALTH and not takeover.HEALER
        local useDamage = filters.FILTER_DAMAGE and not takeover.DAMAGER
        if filters.FILTER_MULTY then
            local show = false
            if not useTank and not useHealer and not useDamage then
                show = true
            end
            if useTank and tank < tcount then
                show = true
            end
            if useHealer and healer < hcount then
                show = true
            end
            if useDamage and damage < dcount then
                show = true
            end
            return show
        else
            if useTank and tank >= tcount then
                return false
            end
            if useHealer and healer >= hcount then
                return false
            end
            if useDamage and damage >= dcount then
                return false
            end
            return true
        end
    end
    local function CheckPVPJobsFilter(data, hcount, dcount)
        if issecrettable(data) then
            return true
        end
        local tank, healer, damage = data.TANK, data.HEALER, data.DAMAGER
        if issecretvalue(tank) or issecretvalue(healer) or issecretvalue(damage) then
            return true
        end
        local filters = Profile:GetRoleFilters()
        if filters.FILTER_HEALTH and healer >= hcount then
            return false
        end
        if (filters.FILTER_TANK or filters.FILTER_DAMAGE) and tank + damage >= dcount then
            return false
        end
        return true
    end
    return CheckJobsFilter, CheckPVPJobsFilter
end

local function InstallActivityFilter()
    local CheckJobsFilter, CheckPVPJobsFilter = CreateRoleChecks()

    -- 组合过滤器
    -- 过滤器是单槽位（FoehnUI列表Model.lua的RegisterFilter直接self.filter = fn），直接注册会把核心那个（阵营判断+activity:Match）整个顶掉。
    -- 核心在面板初始化时就注册好了，这里取一次原函数存着就够。
    local origActivityFilter = BrowsePanel.ActivityList.GetFilter and BrowsePanel.ActivityList:GetFilter()
        or BrowsePanel.ActivityList.filter
    -- 下拉框选中项一轮之内不变，按过滤轮次记一份（BrowsePanel:RoundValue）。
    local function GetActivityItem()
        return BrowsePanel.ActivityDropdown:GetItem()
    end
    BrowsePanel.ActivityList:RegisterFilter(function(activity, ...)
        -- 正在进行的申请（申请着、受邀待回，跟置顶档0同一批）不吃屏蔽名单和“隐藏已拒绝”：拉黑以前申请的、被拒后又申请的，都照常显示。
        -- 只认“进行中”，不能拿IsApplication()：被拒的队它也是真，那样“隐藏已拒绝”就整个没用了。申请一结束（被拒、取消、超时）就恢复照判。
        -- 两张表里的记录都不动。放在队长名判断前面：暴雪的leaderName本来就可能是nil（文档Nilable），读不到队长名也不能把自己的申请藏掉。
        if activity:IsApplication() and not activity:IsApplicationFinished() then
            return true
        end
        local leader = activity:GetLeader()
        if leader == nil then
            -- 队长名读不到（受限里leaderName是secret，Activity:Update清成nil）：别的队判不了屏蔽名单，照旧藏；
            -- 自己开的、自己在的队按队伍GUID认得出来（Activity:IsSelf/IsInActivity后半段），照样放行，跟上面免过滤一个意思。
            return activity:IsSelf() or activity:IsInActivity() or false
        end
        local leaderKey = Profile:BlockKey(leader)
        if leaderKey and BrowsePanel.IgnoreLeaderOnly[leaderKey] then
            -- 条目在用户点屏蔽时就写进去了（菜单、Ctrl点、最近玩友），这里不用再补。
            return false
        end

        -- 我申请过、被对方拒了的队伍（正在申请的上面已经放过去了）。得放在下面“已申请的永远显示”前面：被拒的队伍IsApplication()也是真，放后面永远走不到。
        -- 好友的队伍也一样藏。
        if GroupFilter.IsDeclinedHidden(activity) then
            return false
        end

        -- 免过滤判定必须放在核心过滤器之前，放后面拦不住核心那套阵营+Match。
        -- 自己开的、已在队里、已申请的永远显示，把自己那条藏起来没意义。
        if activity:IsSelf() or activity:IsInActivity() or activity:IsApplication() then
            return true
        end
        -- 写了说明的队伍放在免过滤后面：自己开的、已在队里、已申请的写了说明也照常显示。
        if GroupFilter.IsDescribedHidden(activity) then
            return false
        end
        -- 活动类型这道门谁都不能绕：选地下城就不该冒出团本。
        local activityItem = BrowsePanel:RoundValue('activityItem', GetActivityItem)
        local categoryId = activityItem and activityItem.categoryId
        if categoryId and categoryId ~= activity:GetCategoryID() then
            return false
        end

        -- 好友的队伍不免过滤，跟普通队伍一样走下面全部判断；通过了靠排序排在前面（Activity:UpdateSortValue的好友档）。
        -- 不设“好友队伍永远显示”开关：服务端按0分先砍掉的队伍，插件这边也拿不回来，免也免不全。

        -- 先跑核心的过滤器（阵营判断+activity:Match），参数原样透传，核心不通过就直接否掉。
        if origActivityFilter and not origActivityFilter(activity, ...) then
            return false
        end
        -- 队长大秘境评分只管地下城。不靠成员计数，放在下面那段外头，计数读不到时照样判。
        if categoryId == 2 and not GroupFilter.ScorePasses(activity, GroupFilter.GetConfig(GroupFilter.DUNGEON)) then
            return false
        end
        -- 过滤有逃兵队伍也只管地下城（大秘境面板那一行），读的是成员不是计数，同样放在外头。
        if categoryId == 2 and not GroupFilter.LeaverPasses(activity, GroupFilter.GetConfig(GroupFilter.DUNGEON)) then
            return false
        end
        -- 队长PVP评分同理，只管竞技场和评级战场；练习赛、战场也用PVP面板，但没有评分可比，不判。
        if GroupFilter.IsRatedPvpCategory(categoryId)
            and not GroupFilter.PvpScorePasses(activity, GroupFilter.GetConfig(GroupFilter.PVP)) then
            return false
        end
        -- 副本勾选、团本难度勾选、BOSS过滤也不靠成员计数，计数读不到时照样判。
        if categoryId == 2 and BrowsePanel.SeasonFilter and not SeasonDungeonPasses(activity) then
            return false
        end
        if categoryId == 3 then
            -- 团本面板按活动勾（一个难度一个活动），跟大秘境的SeasonFilter各管一个分类，互不影响。
            if BrowsePanel.RaidFilter and not BrowsePanel.RaidFilter[activity:GetActivityID()] then
                return false
            end
            if not GroupFilter.BossPasses(activity, GroupFilter.GetConfig(GroupFilter.RAID)) then
                return false
            end
        end
        local data = activity:GetMemberCounts()
        if data then
            -- 上面已经按activityItem.categoryId挡过分类（activityItem为空时categoryId也为空，同样挡一次）。
            if not activityItem then
                return
            end
            local activityId = activityItem.activityId
            local groupId = activity:GetGroupID()

            -- 开头已按分类挡过（自定义搜索文本混进来的别的分类也在那挡了），这里不会为真，只当保险留着。
            if categoryId ~= activity:GetCategoryID() then
                return false
            end
            -- 分类编号：任务1，地下堡121，地下城2，团队3，竞技场4，竞技场练习赛7，战场8，评级9，自定义6。
            if categoryId == 2 then
                local config = GroupFilter.GetConfig(GroupFilter.DUNGEON)
                if not GroupFilter.CountsPass(data, config) or not GroupFilter.LustPasses(activity, config) then
                    return false
                end
                if not CheckJobsFilter(data, 1, 1, 3, true, activity, GroupFilter.GetRoleTakeover(2)) then
                    return false
                end
            elseif categoryId == 3 then
                if not GroupFilter.CountsPass(data, GroupFilter.GetConfig(GroupFilter.RAID)) then
                    return false
                end
                if not CheckJobsFilter(data, 2, 6, 22, nil, activity, GroupFilter.GetRoleTakeover(3)) then
                    return false
                end
            elseif GroupFilter.IsPvpCategory(categoryId) then
                -- PVP面板上开着人数的话由它判，主面板三个开关那套老判定整个让开（见GroupFilter.GetRoleTakeover）。
                if not GroupFilter.CountsPass(data, GroupFilter.GetConfig(GroupFilter.PVP)) then
                    return false
                end
                -- 下面的老判定只认评级战场和2v2、3v3；练习赛、战场面板上没开人数时不判职责，跟以前一样。
                if not next(GroupFilter.GetRoleTakeover(categoryId)) then
                    if categoryId == 9 then
                        if not CheckPVPJobsFilter(data, 3, 7) then
                            return false
                        end
                    elseif activityId == 6 then
                        if not CheckPVPJobsFilter(data, 1, 2) then
                            return false
                        end
                    elseif activityId == 7 then
                        if not CheckPVPJobsFilter(data, 1, 3) then
                            return false
                        end
                    end
                end
            else
                -- 名单没就绪时GetCurrentSeasonDungeons每调一次就向服务器要一次、可能还扫一遍活动表；一轮只取一次（结果一样）。
                for i, v in ipairs(BrowsePanel:RoundValue('seasonDungeons', GetCurrentSeasonDungeons)) do
                    if groupId == v then
                        if not CheckJobsFilter(data, 1, 1, 3, true, activity) then
                            return false
                        end
                    end
                end
            end
        end

        -- 同标题屏蔽一直开着，设置页没有开关：不想用的人不去屏蔽标题就行。
        local title = activity:GetSummary()
        if BrowsePanel.IgnoreWithTitle[title] then
            local isNew = Profile:Block(leader, Profile.BLOCK_TITLE)
            if isNew and MEETINGSTONE_UI_DB.IGNORE_TIPS_LOG then
                System:Log(string.format(L['因为标题「%s」在屏蔽列表里, 队长 %s 已被自动加入屏蔽名单'], title, leader))
            end
            return false
        end
        if leaderKey and BrowsePanel.IgnoreWithLeader[leaderKey] then
            return false
        end

        if MEETINGSTONE_UI_DB['SCORE'] then
            if not activity:GetLeaderScore() or activity:GetLeaderScore() < MEETINGSTONE_UI_DB['SCORE'] then
                return false
            end
        end

        -- 队里有人还没选专精（“初始”）就藏，开关是通用过滤面板上的HIDE_INITIAL_SPEC，怎么认见GroupFilter.IsInitialSpecMember。
        if GroupFilter.IsInitialSpecHidden(activity) then
            return false
        end

        -- 职业过滤在团队副本面板上不显示，团本也就不按它判，不然存档里选着的专精会变成看不见的过滤。
        -- 上面“初始”专精那条不是职业过滤的一部分，团本照样判。
        if categoryId ~= 3 and not GroupFilter.SpecPasses(activity, GroupFilter.GetConfig(GroupFilter.SPEC)) then
            return false
        end
        -- 核心过滤器（origActivityFilter）上面已经跑过同参数的Match，这里不重复跑。
        return origActivityFilter ~= nil or activity:Match(...)
    end)
end

local function Run()
    -- 这里一次装好赛季和职业面板、职责过滤、大秘境按钮，中途任何一步抛错后面就全装不上，
    -- 界面上还看不出断在哪，改的时候留意顺序。

    -- 屏蔽数据初始化
    -- 名单怎么存、老存档怎么转都在Profile:NormBlockList，翻成过滤器要的两个map在Profile:RebuildBlockMaps，
    -- 登录后调一次（这时本服名多半拿到了）。存档全局要等ADDON_LOADED之后才填好，所以不能在文件作用域跑。
    -- 存档根上那几个开关的默认值由Profile:OnInitialize补齐（Profile:GetExtra），不在这里补。
    local function InitSavedData()
        Profile:RebuildBlockMaps()
    end

    -- 归一那步在ADDON_LOADED时跑，那时存档可能还没填全；登录后再过一遍（幂等，好的存档直接空转），
    -- 保证下面读到的和存档里的是同一份。
    if not Profile.blockMap or not next(Profile.blockMap) then
        Profile:NormBlockList()
    end
    InitSavedData()

    InstallActivityFilter()

    BrowsePanel:InitSeasonFilter()
    -- 浏览页切活动类型时（BrowsePanel的OnSelectChanged发）：大秘境/团本/PVP面板跟着换模式。
    BrowsePanel:RegisterMessage('MEETINGSTONE_BROWSE_ACTIVITY_CHANGED', function()
        BrowsePanel:UpdateSeasonFilterMode()
    end)
end

-- 加载门：Run()要等存档全局加载、BrowsePanel.ActivityList建好，怎么等见Main.lua的Addon:OnLoadedReady。
Addon:OnLoadedReady(Run)
