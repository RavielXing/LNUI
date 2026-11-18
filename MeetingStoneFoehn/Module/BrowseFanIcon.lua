BuildEnv(...)

local ApplyMarquee = Addon.LaonongMarquee.Apply
local RefreshVisible = Addon.LaonongMarquee.RefreshList

function Addon.LaonongMarquee.Refresh()
    local BrowsePanel = Addon:GetModule('BrowsePanel', true)
    local ApplicantPanel = Addon:GetModule('ApplicantPanel', true)
    RefreshVisible(BrowsePanel and BrowsePanel.ActivityList)
    RefreshVisible(ApplicantPanel and ApplicantPanel.ApplicantList)
end

local FanList, BrowsePanel

local LAONONG_ICON = [[Interface\AddOns\MeetingStoneFoehn\Media\laonong]]

local laonongVersion = 1

local laonongCache = setmetatable({}, {__mode = "k"})

local donatorsReady = false

local function SetDonatorsReady()
    if donatorsReady then return end
    donatorsReady = true
    laonongVersion = laonongVersion + 1
    if FanList then FanList.Invalidate() end
    Addon.LaonongMarquee.Refresh()
end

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

local function WaitForDonators()
    C_Timer.After(8, function()
        if type(U1Donators) ~= "table" then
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
end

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
    local rev
    if activity.GetRosterVersion then rev = activity:GetRosterVersion() end
    rev = rev or 0
    local cache = laonongCache[activity]
    if cache then
        if cache.rev == rev and cache.version == laonongVersion then return cache.fan end
    else
        cache = { rev = rev, version = laonongVersion, fan = false }
        laonongCache[activity] = cache
    end
    if not donatorsReady or fanDataMissing then
        return false
    end

    local names = FanList.GetMemberNames(activity)
    cache.fan = false
    if names then
        for i = 1, #names do
            if FanList.IsFanName(names[i]) then
                cache.fan = true
                break
            end
        end
    end
    local leader = activity.GetLeader and activity:GetLeader()
    if leader and FanList.IsFan(leader) then
        cache.fan = true
    end
    local numMembers = activity.GetNumMembers and activity:GetNumMembers()
    if cache.fan or (FanList.Ready() and names and not issecretvalue(numMembers) and type(numMembers) == 'number' and #names >= numMembers) then
        cache.rev, cache.version = rev, laonongVersion
    else
        cache.rev = nil
        QueueRetry(cache, rev)
    end
    return cache.fan
end

local judgedActivity, judgedFan

local function OutranksFan(activity)
    return activity:IsSelf() or activity:IsInActivity() or activity:IsApplication()
        or activity:IsGoldLeader() or activity:IsSilverLeader()
end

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

local function WrapIconColumn()
    local iconColumn = BrowsePanel.ActivityList:GetColumn('@')
    local oldIconHandler = iconColumn.iconHandler
    iconColumn.iconHandler = function(activity)
        judgedActivity, judgedFan = activity, false
        if activity:IsUnusable() then return end

        if OutranksFan(activity) then
            return oldIconHandler(activity)
        end

        if HasLaonongFan(activity) then
            judgedFan = true
            return LAONONG_ICON, 0, 1, 0, 1
        end

        return oldIconHandler(activity)
    end
end

local function HookFanTooltip(ActivityList)
    local origGridEnter = ActivityList:GetCallback('OnGridEnter_@')
    ActivityList:SetCallback('OnGridEnter_@', function(view, button, activity)
        if origGridEnter then
            origGridEnter(view, button, activity)
        end
        if activity:IsUnusable() then return end
        if OutranksFan(activity) then return end
        if HasLaonongFan(activity) then
            GameTooltip:SetOwner(button.Icon, 'ANCHOR_RIGHT')
            GameTooltip:SetText(L['老农粉丝'], 1, 0.82, 0)
            GameTooltip:Show()
        end
    end)
end

local function HookRowMarquee(ActivityList)
    local origFormatted = ActivityList:GetCallback('OnItemFormatted')
    ActivityList:SetCallback('OnItemFormatted', function(view, row, activity)
        if origFormatted then
            origFormatted(view, row, activity)
        end
        ApplyMarquee(row, IsFanRow(activity))
    end)
end

local function InstallLaonong()
    WaitForDonators()
    WrapIconColumn()
    local ActivityList = BrowsePanel.ActivityList
    HookFanTooltip(ActivityList)
    HookRowMarquee(ActivityList)
end

local function Run()
    FanList = Addon.FanList
    BrowsePanel = Addon:GetModule('BrowsePanel')
    FanList.OnEnabled(InstallLaonong)
end

Addon:OnLoadedReady(Run)
