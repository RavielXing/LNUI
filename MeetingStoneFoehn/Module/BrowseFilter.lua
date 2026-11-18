BuildEnv(...)

local BrowsePanel = Addon:GetModule('BrowsePanel')
local Profile = Addon:GetModule('Profile')

local function CreateRoleChecks()
    local ROLE_FILTERS = Profile:GetRoleFilters()
    local NO_TAKEOVER = {}
    local function ComputeMyClass()
        local _, myclass = UnitClass("player")
        return myclass
    end
    local function ComputeMyRole()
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
        local useTank = ROLE_FILTERS.FILTER_TANK and not takeover.TANK
        local useHealer = ROLE_FILTERS.FILTER_HEALTH and not takeover.HEALER
        local useDamage = ROLE_FILTERS.FILTER_DAMAGE and not takeover.DAMAGER
        if ROLE_FILTERS.FILTER_MULTY then
            local show = false
            if not useTank and not useHealer and not useDamage then
                show = true
            end
            if useTank and data.TANK < tcount then
                show = true
            end
            if useHealer and data.HEALER < hcount then
                show = true
            end
            if useDamage and data.DAMAGER < dcount then
                show = true
            end
            return show
        else
            if useTank and data.TANK >= tcount then
                return false
            end
            if useHealer and data.HEALER >= hcount then
                return false
            end
            if useDamage and data.DAMAGER >= dcount then
                return false
            end
            return true
        end
    end
    local function CheckPVPJobsFilter(data, hcount, dcount)
        if ROLE_FILTERS.FILTER_HEALTH and data.HEALER >= hcount then
            return false
        end
        if (ROLE_FILTERS.FILTER_TANK or ROLE_FILTERS.FILTER_DAMAGE) and data.TANK + data.DAMAGER >= dcount then
            return false
        end
        return true
    end
    return CheckJobsFilter, CheckPVPJobsFilter
end

local function InstallActivityFilter()
    local CheckJobsFilter, CheckPVPJobsFilter = CreateRoleChecks()

    local origActivityFilter = BrowsePanel.ActivityList.GetFilter and BrowsePanel.ActivityList:GetFilter()
        or BrowsePanel.ActivityList.filter
    local function GetActivityItem()
        return BrowsePanel.ActivityDropdown:GetItem()
    end
    BrowsePanel.ActivityList:RegisterFilter(function(activity, ...)
        local leader = activity:GetLeader()
        if leader == nil then
            return false
        end
        if activity:IsApplication() and not activity:IsApplicationFinished() then
            return true
        end
        local leaderKey = Profile:BlockKey(leader)
        if leaderKey and BrowsePanel.IgnoreLeaderOnly[leaderKey] then
            return false
        end

        if GroupFilter.IsDeclinedHidden(activity) then
            return false
        end

        if activity:IsSelf() or activity:IsInActivity() or activity:IsApplication() then
            return true
        end
        if GroupFilter.IsDescribedHidden(activity) then
            return false
        end
        local activityItem = BrowsePanel:RoundValue('activityItem', GetActivityItem)
        local categoryId = activityItem and activityItem.categoryId
        if categoryId and categoryId ~= activity:GetCategoryID() then
            return false
        end

        if origActivityFilter and not origActivityFilter(activity, ...) then
            return false
        end
        if categoryId == 2 and not GroupFilter.ScorePasses(activity, GroupFilter.GetConfig(GroupFilter.DUNGEON)) then
            return false
        end
        if categoryId == 2 and not GroupFilter.LeaverPasses(activity, GroupFilter.GetConfig(GroupFilter.DUNGEON)) then
            return false
        end
        if GroupFilter.IsRatedPvpCategory(categoryId)
            and not GroupFilter.PvpScorePasses(activity, GroupFilter.GetConfig(GroupFilter.PVP)) then
            return false
        end
        if categoryId == 2 and BrowsePanel.SeasonFilter and (not BrowsePanel.SeasonFilter[activity:GetGroupID()] or not activity:IsMythicPlusActivity()) then
            return false
        end
        if categoryId == 3 then
            if BrowsePanel.RaidFilter and not BrowsePanel.RaidFilter[activity:GetActivityID()] then
                return false
            end
            if not GroupFilter.BossPasses(activity, GroupFilter.GetConfig(GroupFilter.RAID)) then
                return false
            end
        end
        local data = activity:GetMemberCounts()
        if data then
            if not activityItem then
                return
            end
            local activityId = activityItem.activityId
            local groupId = activity:GetGroupID()

            if categoryId ~= activity:GetCategoryID() then
                return false
            end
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
                if not GroupFilter.CountsPass(data, GroupFilter.GetConfig(GroupFilter.PVP)) then
                    return false
                end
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
                for i, v in ipairs(BrowsePanel:RoundValue('seasonDungeons', GetCurrentSeasonDungeons)) do
                    if groupId == v then
                        if not CheckJobsFilter(data, 1, 1, 3, true, activity) then
                            return false
                        end
                    end
                end
            end
        end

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

        if GroupFilter.IsInitialSpecHidden(activity) then
            return false
        end

        if categoryId ~= 3 and not GroupFilter.SpecPasses(activity, GroupFilter.GetConfig(GroupFilter.SPEC)) then
            return false
        end
        return origActivityFilter ~= nil or activity:Match(...)
    end)
end

local function Run()

    local function InitSavedData()
        Profile:RebuildBlockMaps()
    end

    if not Profile.blockMap or not next(Profile.blockMap) then
        Profile:NormBlockList()
    end
    InitSavedData()

    InstallActivityFilter()

    BrowsePanel:InitSeasonFilter()
    BrowsePanel:RegisterMessage('MEETINGSTONE_BROWSE_ACTIVITY_CHANGED', function()
        BrowsePanel:UpdateSeasonFilterMode()
    end)
end

Addon:OnLoadedReady(Run)
