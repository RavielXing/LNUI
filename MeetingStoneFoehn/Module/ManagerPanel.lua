
BuildEnv(...)

ManagerPanel = Addon:NewModule(CreateFrame('Frame'), 'ManagerPanel', 'AceEvent-3.0', 'AceBucket-3.0')

-- 组队变化（有人进出、换队长、升降助理）单独一个桶，见OnRosterChanged。
local ROSTER_EVENTS = {
    'PARTY_LEADER_CHANGED',
    'GROUP_ROSTER_UPDATE',
}

-- 顶栏“当前团队”那一行：人数、职责变了就重数。
local GROUP_ROLE_EVENTS = {
    'GROUP_ROSTER_UPDATE',
    'PLAYER_ROLES_ASSIGNED',
}

local ROLE_ICON = {
    TANK = '|A:roleicon-tiny-tank:14:14|a',
    HEALER = '|A:roleicon-tiny-healer:14:14|a',
    DAMAGER = '|A:roleicon-tiny-dps:14:14|a',
}

local CHECK_USEABLE_EVENTS = {
    'UPDATE_BATTLEFIELD_STATUS',
    'LFG_UPDATE',
    'LFG_ROLE_CHECK_UPDATE',
    'LFG_PROPOSAL_UPDATE',
    'LFG_PROPOSAL_FAILED',
    'LFG_PROPOSAL_SUCCEEDED',
    'LFG_PROPOSAL_SHOW',
    'LFG_QUEUE_STATUS_UPDATE',
}

function ManagerPanel:OnInitialize()
    UI:Embed(self, 'Owner', 'Tab', 'Refresh')

    MainPanel:RegisterPanel(L['管理队伍'], self, 5, 70)

    -- frames
    local FullBlocker = Addon:GetClass('Cover'):New(self) do
        FullBlocker:SetPoint('TOPLEFT', -3, 3)
        FullBlocker:SetPoint('BOTTOMRIGHT', 3, -3)
        FullBlocker:SetStyle('CIRCLE')
        FullBlocker:SetBackgroundColor(0.01, 0.01, 0.015, 0.95)
        FullBlocker:Hide()
    end

    local ApplicantListBlocker = Addon:GetClass('Cover'):New(self) do
        -- 申请人列表从CreatePanel右边+8开始（左栏193）：201，遮罩跟列表留3px。
        ApplicantListBlocker:SetPoint('TOPLEFT', 204, 0)
        ApplicantListBlocker:SetPoint('BOTTOMRIGHT')
        ApplicantListBlocker:SetStyle('LINE')
        ApplicantListBlocker:Hide()
    end

    local RefreshButton = Addon:GetClass('RefreshButton'):New(self) do
        RefreshButton:SetPoint('TOPRIGHT', self:GetOwner(), 'TOPRIGHT', -10, -23)
        RefreshButton:SetScript('OnClick', function()
            if self:HasActivity() then
                C_LFGList.RefreshApplicants()
            end
        end)
    end

    -- 申请人过滤按钮挨着刷新按钮左边，“已过滤N人”再挨着它左边。
    -- 宽度按字算，不窄于106：锚的是右边，加宽只往左长，“已过滤N人”跟着往左挪。
    -- 悬停时字换成大一号的GameFontHighlight，两边多留些，免得一悬停就顶到边。
    local FilterButton = UI:CreatePressButton(self) do
        FilterButton:SetText(L['申请人过滤'])
        FilterButton:SetSize(math.max(106, math.ceil(FilterButton:GetTextWidth()) + 36), 31)
        FilterButton:SetPoint('RIGHT', RefreshButton, 'LEFT', -4, 0)
        FilterButton:SetHighlightFontObject('GameFontHighlight')
        FilterButton:SetDisabledFontObject('GameFontDisable')
        FilterButton:SetScript('OnClick', function()
            ApplicantFilterPanel:Toggle()
        end)
    end

    local FilterCount = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall') do
        FilterCount:SetPoint('RIGHT', FilterButton, 'LEFT', -8, 0)
        FilterCount:Hide()
    end

    -- 有活动但我不是队长/助理：列表照常能滚、能选、能右键复制名字，只是行上不给邀请/拒绝/改职责。
    -- 原因写在顶栏这一行，不盖列表。
    local ReadOnlyHint = self:CreateFontString(nil, 'ARTWORK', 'GameFontNormalSmall') do
        ReadOnlyHint:SetPoint('RIGHT', FilterCount, 'LEFT', -8, 0)
        ReadOnlyHint:SetText(L['只有队长或助理能处理申请'])
        ReadOnlyHint:Hide()
    end

    -- 当前队伍三种职责各几个人，在申请人列表上方、“申请人过滤”左边那块空白里，左边跟列表对齐、上下跟按钮居中。
    -- 不在队伍里整行不出。只是陈述，不判断配得合不合理。
    -- 这块的右边到“申请人过滤”左边为止，裁掉多出的，窗口再窄也不换行、不压按钮。
    local GroupRoles = CreateFrame('Frame', nil, self) do
        GroupRoles:SetPoint('BOTTOMLEFT', ApplicantPanel, 'TOPLEFT', 4, 0)
        GroupRoles:SetPoint('TOPRIGHT', FilterButton, 'TOPLEFT', -8, 0)
        GroupRoles:SetClipsChildren(true)
        GroupRoles:Hide()
    end
    local GroupRolesText = GroupRoles:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall') do
        GroupRolesText:SetPoint('LEFT', GroupRoles, 'TOPLEFT', 0, -FilterButton:GetHeight() / 2)
        GroupRolesText:SetWordWrap(false)
    end

    self.FullBlocker = FullBlocker
    self.ReadOnlyHint = ReadOnlyHint
    self.ApplicantListBlocker = ApplicantListBlocker
    self.RefreshButton = RefreshButton
    self.FilterButton = FilterButton
    self.FilterCount = FilterCount
    self.GroupRoles = GroupRoles
    self.GroupRolesText = GroupRolesText
    self:UpdateFilterButton()
    self:RegisterMessage('MEETINGSTONE_APPLICANT_FILTER_CHANGED', 'UpdateFilterButton')

    self:RegisterBucketEvent(CHECK_USEABLE_EVENTS, 0.1, 'CheckUseable')
    self:RegisterBucketEvent(ROSTER_EVENTS, 0.1, 'OnRosterChanged')
    self:RegisterBucketEvent(GROUP_ROLE_EVENTS, 0.1, 'UpdateGroupRoles')

    self:RegisterMessage('MEETINGSTONE_CREATING_ACTIVITY', 'ShowCreatingBlocker')

    self:RegisterEvent('LFG_LIST_ENTRY_CREATION_FAILED', 'HideCreatingBlocker')
    self:RegisterEvent('LFG_LIST_ACTIVE_ENTRY_UPDATE', 'HideCreatingBlocker')

    self:SetScript('OnShow', self.OnShow)
end

function ManagerPanel:OnShow()
    self:CheckUseable()
    self:UpdateGroupRoles()
end

-- 启用时先记一次当前权限：/reload或延迟加载后canManage还是nil，OnRosterChanged不认nil，
-- 第一次升成队长/助理就漏拉。只记不拉：登录时不多拉一次。
function ManagerPanel:OnEnable()
    self.canManage = CanManageApplicants() and true or false
    -- 遮罩跟申请人列表同宽；左栏宽度以后变了也不用再改固定值。
    if ApplicantPanel and self.ApplicantListBlocker then
        self.ApplicantListBlocker:ClearAllPoints()
        self.ApplicantListBlocker:SetPoint('TOPLEFT', ApplicantPanel, 'TOPLEFT', 3, 0)
        self.ApplicantListBlocker:SetPoint('BOTTOMRIGHT')
    end
end

function ManagerPanel:CheckUseable()
    C_LFGList.RefreshApplicants()
    self:UpdateUseable()
end

-- 组队变化：权限、遮罩照旧当场算；申请人不找暴雪重拉，面板开着时拿暴雪手里现有的名单重建列表。
-- RefreshApplicants会当场发一次申请人名单事件，暴雪隐藏着的招募页跟着整表重建，团本每进一个人就付一次。
-- 暴雪自己只在招募页打开时调它（LFGList.lua的LFGListApplicationViewer_OnShow）；招募页开着时组队变化也不调，
-- 只重算邀请按钮。申请、撤回、邀请、拒绝都是服务端推过来的（名单事件和单人事件），不靠这里拉。
-- 列表跟组队有关的只有行上的邀请按钮（满员、已邀人数），UpdateApplicantsList比对组队人数，变了自己会重画。
-- 例外：刚拿到管理权（当上队长或助理）那一下照旧重拉，面板关着也拉。没有管理权时暴雪每收到一条单人事件
-- 就把那人RemoveApplicant掉（LFGListApplicationViewer_OnEvent，招募页关着也这样），手里的名单可能缺人；
-- 面板关着时自动邀请、自动拒绝也读这份名单，不拉的话缺的人要等打开面板才补回来。
-- 自动邀请、自动拒绝在这里直接叫，判据都在它们自己里面（开关、队长或助理、受限、空位）；
-- 不能指望名单事件顺带触发，面板关着时那次事件不一定来。面板打开时OnShow会补一次CheckUseable。
function ManagerPanel:OnRosterChanged()
    -- 只认看见过的“没有→有”：还没算过权限（nil）不算拿到。
    local couldManage = self.canManage
    self:UpdateUseable()
    if self.canManage and couldManage == false then
        -- 名单事件会当场叫起列表重建、自动邀请、自动拒绝，这里不另叫。
        C_LFGList.RefreshApplicants()
        return
    end
    if self:IsVisible() then
        ApplicantPanel:UpdateApplicantsList()
    end
    ApplicantAuto:UpdateAutoInvite()
    ApplicantAuto:QueueAutoDecline()
end

-- 权限、遮罩、刷新按钮、只读提示，发MEETINGSTONE_PERMISSION_UPDATE。不碰申请人。
-- 能不能处理申请人记在self.canManage，组队变化时拿它认“刚拿到管理权”。
function ManagerPanel:UpdateUseable()
    local isLeader = IsGroupLeader()
    local isManager = IsActivityManager()
    local msg = LFGListUtil_GetActiveQueueMessage(false)
    self.canManage = CanManageApplicants() and true or false

    self.RefreshButton:Disable()
    self.ReadOnlyHint:Hide()

    if self:HasActivity() then
        -- 有活动时申请人列表谁都能看，不拿遮罩盖；非队长只是行上的按钮和点击不给（按CanManageApplicants）。
        -- 能不能操作按CanManageApplicants，行上的按钮和点击都是这一个判据（Items.lua、ApplicantPanel）。
        self:SetApplicantListBlocker(false)
        if self.canManage then
            self.RefreshButton:Enable()
        elseif not self.FullBlocker:IsVisible() then
            self.ReadOnlyHint:Show()
        end
    else
        if isLeader then
            self:SetApplicantListBlocker(msg or L['请创建队伍'])
        else
            self:SetApplicantListBlocker(msg or L['只有团长才能预创建队伍'])
        end
    end
    self:SendMessage('MEETINGSTONE_PERMISSION_UPDATE', isLeader and not msg, isManager)
end

-- 只问有没有挂牌，不用GetActiveEntryInfo（每次组队事件都要建一张表）。
function ManagerPanel:HasActivity()
    return C_LFGList.HasActiveEntryInfo()
end

-- 挂牌事件的created：true是新建成功，nil是撤下，false是普通更新（改了内容、屏蔽通知等，有没有挂牌没变）。
-- 普通更新不影响权限和遮罩，不用重跑CheckUseable（它会顺带重拉申请人）；但创建中那层遮罩还在时照跑，
-- 那是我们自己点的创建/更新，撤遮罩后只读提示要跟着回来。创建失败同理：只有我们点的那次要收尾。
-- 别只看遮罩：撤下、到期、用暴雪界面建队时遮罩根本没出来，这几样也得刷。
function ManagerPanel:HideCreatingBlocker(event, created)
    local creating = self.FullBlocker:IsShown()
    self:SetBlocker(false)
    if creating or (event == 'LFG_LIST_ACTIVE_ENTRY_UPDATE' and created ~= false) then
        self:CheckUseable()
    end
end

function ManagerPanel:ShowCreatingBlocker()
    self:SetBlocker(LFG_LIST_CREATING_ENTRY, true)
end

function ManagerPanel:SetBlocker(text, showIcon)
    self.FullBlocker:SetText(text, not showIcon)
    self.FullBlocker:SetShown(text)
    if text then
        self:SetApplicantListBlocker(false)
        self.ReadOnlyHint:Hide()
    end
end

function ManagerPanel:SetApplicantListBlocker(text)
    if text and not self.FullBlocker:IsVisible() then
        self.ApplicantListBlocker:SetText(text)
        self.ApplicantListBlocker:Show()
    else
        self.ApplicantListBlocker:Hide()
    end
end

-- 按钮字一直用正常黄色，过滤开没开靠计数和面板看，不染绿。
function ManagerPanel:UpdateFilterButton()
    self.FilterButton:SetNormalFontObject('GameFontNormal')
end

-- 申请人列表刷新时报被藏掉的人数。0就整个藏起来，不显示“已过滤0人”。
function ManagerPanel:SetApplicantFilterCount(n)
    if n > 0 then
        self.FilterCount:SetText(format(L['已过滤 %d 人'], n))
        self.FilterCount:Show()
    else
        self.FilterCount:Hide()
    end
end

-- 职责读到TANK/HEALER/DAMAGER才算，NONE、读不到（secret）都不算，也不另写“未设”。
local function CountRole(counts, unit)
    local role = UnitGroupRolesAssigned(unit)
    if not issecretvalue(role) and counts[role] then
        counts[role] = counts[role] + 1
    end
end

local roleCounts = { TANK = 0, HEALER = 0, DAMAGER = 0 }

-- 当前小队/团队里三种职责的人数。面板没开着时不数，打开时OnShow补一次。
function ManagerPanel:UpdateGroupRoles()
    if not self:IsVisible() then
        return
    end
    if not IsInGroup() then
        self.GroupRoles:Hide()
        return
    end
    roleCounts.TANK, roleCounts.HEALER, roleCounts.DAMAGER = 0, 0, 0
    if IsInRaid() then
        for i = 1, GetNumGroupMembers() do
            CountRole(roleCounts, 'raid' .. i)
        end
    else
        CountRole(roleCounts, 'player')
        for i = 1, GetNumSubgroupMembers() do
            CountRole(roleCounts, 'party' .. i)
        end
    end
    self.GroupRolesText:SetFormattedText(L['当前团队：%s %d  %s %d  %s %d'], ROLE_ICON.TANK, roleCounts.TANK,
        ROLE_ICON.HEALER, roleCounts.HEALER, ROLE_ICON.DAMAGER, roleCounts.DAMAGER)
    self.GroupRoles:Show()
end
