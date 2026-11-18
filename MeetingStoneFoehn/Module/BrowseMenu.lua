BuildEnv(...)

function BrowsePanel:ToggleActivityMenu(anchor, activity)
    local usable, reason = self:CheckSignUpStatus(activity)
    local ownGroup = activity:IsSelf() or activity:IsInActivity()
    local quickReport = LFGList_ReportAdvertisement
    local titleHidden = activity:IsTitleHidden()

    local menu = {
        {
            text = activity:GetName(), isTitle = true, notCheckable = true
        },
        {
            text = L['申请加入'],
            func = function()
                self:SignUp(activity)
            end,
            disabled = not usable or activity:IsDelisted() or activity:IsApplication(),
            tooltipTitle = reason and not (activity:IsDelisted() or activity:IsApplication()) and L['申请加入'],
            tooltipText = reason,
            tooltipWhileDisabled = true,
            tooltipOnButton = true,
        },
        {
            text = WHISPER_LEADER,
            func = function()
                (ChatFrameUtil and ChatFrameUtil.SendTell or ChatFrame_SendTell)(activity:GetLeader())
            end,
            disabled = not activity:GetLeader(),
            tooltipTitle = not activity:IsApplication() and WHISPER,
            tooltipText = not activity:IsApplication() and LFG_LIST_MUST_SIGN_UP_TO_WHISPER,
            tooltipOnButton = true,
            tooltipWhileDisabled = true,
        },
        {
            text = LFG_LIST_REPORT_GROUP_FOR,
            func = function()
                LFGList_ReportListing(activity:GetID(), activity:GetLeader());
            end,
        },
        {
            text = L['一键举报广告'],
            func = function()
                if quickReport then
                    quickReport(activity:GetID())
                else
                    LFGList_ReportListing(activity:GetID(), activity:GetLeader())
                end
            end,
            disabled = ownGroup or activity:IsDelisted(),
            tooltipTitle = L['一键举报广告'],
            tooltipText = quickReport and L['直接以广告理由提交，不能撤销'] or L['这个客户端不能一键提交，会打开举报框'],
            tooltipOnButton = true,
            tooltipWhileDisabled = true,
        },
        {
            text = L['屏蔽队长'],
            func = function()
                Profile:Block(activity:GetLeader(), Profile.BLOCK_LEADER, L['队长'])
            end,
        },
        {
            text = FollowList.IsFollowed(activity:GetLeader()) and L['移出白名单'] or L['加入白名单'],
            func = function()
                local leader = activity:GetLeader()
                if FollowList.IsFollowed(leader) then
                    FollowList.UnfollowName(leader)
                else
                    FollowList.Follow(leader)
                end
            end,
            disabled = not activity:GetLeader(),
        },
        {
            text = L['屏蔽同标题玩家'],
            disabled = titleHidden,
            tooltipTitle = titleHidden and L['屏蔽同标题玩家'] or nil,
            tooltipText = titleHidden and L['标题被隐藏时不能按标题屏蔽'] or nil,
            tooltipOnButton = true,
            tooltipWhileDisabled = true,
            func = function()
                local title = activity:GetSummary()
                if not title or title == '' then
                    return
                end
                if MEETINGSTONE_UI_DB.IGNORE_TIPS_LOG then
                    print(L['添加过滤：'], title)
                end
                Profile:BlockTitle(title)
            end,
        },
        {
            text = L['复制队长名字'],
            func = function()
                local name = activity:GetLeader()
                UI:CallUrlDialog(name)
            end,
        },
    }
    if titleHidden then
        tinsert(menu, 2, {
            text = L['显示被隐藏的标题'],
            func = function()
                C_LFGList.RevealCensoredSearchResult(activity:GetID())
                LfgService:UpdateActivity(activity:GetID())
                self.ActivityList:Refresh()
            end,
        })
    end
    CharacterLink.AppendMenuItems(menu, activity:GetLeader(), L['复制队长英雄榜链接'], L['复制队长WCL链接'])
    tinsert(menu, { text = CANCEL })
    UI:ToggleMenu(anchor, menu, 'cursor')
end
