BuildEnv(...)

-- 浏览页列表行的右键菜单：申请、密语队长、举报（含一键举报广告）、屏蔽队长或同标题、关注/取消关注队长、复制队长名字和英雄榜/WCL链接。
-- 写法跟BrowseSearchBox.lua一样，作为BrowsePanel的方法挂上，行右键（BrowsePanel的OnItemMenu）调它。
-- Profile、CharacterLink都是共享命名空间里的名字，直接用。

function BrowsePanel:ToggleActivityMenu(anchor, activity)
    local usable, reason = self:CheckSignUpStatus(activity)
    -- 自己挂的、自己所在的队伍不给举报。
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
            -- 标题跟菜单项同字，只在有原因可说（申请不了）时带上，能申请时悬停什么都不弹。
            tooltipTitle = reason and not (activity:IsDelisted() or activity:IsApplication()) and L['申请加入'],
            tooltipText = reason,
            tooltipWhileDisabled = true,
            tooltipOnButton = true,
        },
        {
            text = WHISPER_LEADER,
            func = function()
                -- 同申请人右键的密语：先用新接口，旧名只在暴雪兼容层里有。
                (ChatFrameUtil and ChatFrameUtil.SendTell or ChatFrame_SendTell)(activity:GetLeader())
            end,
            disabled = not activity:GetLeader(),
            -- 读不到队长名字、按钮灰着时才说要先申请（暴雪右键菜单也这样）
            tooltipTitle = not activity:GetLeader() and not activity:IsApplication() and WHISPER,
            tooltipText = not activity:GetLeader() and not activity:IsApplication() and LFG_LIST_MUST_SIGN_UP_TO_WHISPER,
            tooltipOnButton = true,
            tooltipWhileDisabled = true,
        },
        {
            text = LFG_LIST_REPORT_GROUP_FOR,
            func = function()
                -- 只打开举报框，跟暴雪自己的右键菜单一样。别顺手刷新暴雪那张藏着的搜索页：
                -- 刷的不是我们的列表，还会以插件身份改写暴雪搜索页的字段，受限时排序回调还会比较secret。
                LFGList_ReportListing(activity:GetID(), activity:GetLeader());
            end,
        },
        {
            text = L['一键举报广告'],
            func = function()
                -- 暴雪自己右键菜单里的“举报广告”就是这么调的，只传searchResultID。不包pcall：
                -- 受限时被拦下（ADDON_ACTION_BLOCKED）要让报错露出来，不然分不清是哪种情况。
                if quickReport then
                    quickReport(activity:GetID())
                else
                    -- 客户端没有这个函数就退回举报框，不假装一键。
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
            -- 关注队长（白名单，FollowList.lua）：只加标记，不改排序、不影响过滤。已经关注着就是取消关注。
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
            -- 跟“申请加入”一样，只在有原因可说（标题被隐藏）时带提示，平时悬停什么都不弹。
            tooltipTitle = titleHidden and L['屏蔽同标题玩家'] or nil,
            tooltipText = titleHidden and L['标题被隐藏时不能按标题屏蔽'] or nil,
            tooltipOnButton = true,
            tooltipWhileDisabled = true,
            func = function()
                local title = activity:GetSummary()
                -- 拿不到标题就别往下走：secret会被清成nil，nil当表键会直接报“table index is nil”。
                -- 判空和提示都在Profile:BlockTitle里，Shift+左键走同一条路。
                if not title or title == '' then
                    return
                end
                if MEETINGSTONE_UI_DB.IGNORE_TIPS_LOG then
                    print(L['添加过滤:'], title)
                end
                Profile:BlockTitle(title)
            end,
        },
        {
            text = L['复制队长名字'],
            func = function()
                local name = activity:GetLeader()
                UI:CallUrlDialog(name, L['请按<|cff00ff00Ctrl+C|r>复制角色名称'])
            end,
        },
    }
    -- 被暴雪隐藏的标题：给一个“显示”项；暴雪自己也是点标题或右键才揭示。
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
