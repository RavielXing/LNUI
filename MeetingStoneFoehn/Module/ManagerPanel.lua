
BuildEnv(...)

ManagerPanel = Addon:NewModule(CreateFrame('Frame'), 'ManagerPanel', 'AceEvent-3.0', 'AceBucket-3.0')
local ApplicantsListFrame = nil
local ApplicantsListEditBox = nil

local ROSTER_EVENTS = {
    'PARTY_LEADER_CHANGED',
    'GROUP_ROSTER_UPDATE',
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

    MainPanel:RegisterPanel(L['管理活动'], self, 5, 70)

    local FullBlocker = Addon:GetClass('Cover'):New(self) do
        FullBlocker:SetPoint('TOPLEFT', -3, 3)
        FullBlocker:SetPoint('BOTTOMRIGHT', 3, -3)
        FullBlocker:SetStyle('CIRCLE')
        if UI.native then
            FullBlocker:SetBackgroundColor(0.01, 0.01, 0.015, 0.95)
        else
            FullBlocker:SetBackground([[Interface\DialogFrame\UI-DialogBox-Background-Dark]])
        end
        FullBlocker:Hide()
    end

    local ApplicantListBlocker = Addon:GetClass('Cover'):New(self) do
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

    local FilterButton = CreateFrame('Button', nil, self, 'UIMenuButtonStretchTemplate') do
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

    local ReadOnlyHint = self:CreateFontString(nil, 'ARTWORK', 'GameFontNormalSmall') do
        ReadOnlyHint:SetPoint('RIGHT', FilterCount, 'LEFT', -8, 0)
        ReadOnlyHint:SetText(L['只有队长或助理能处理申请'])
        ReadOnlyHint:Hide()
    end

    self.FullBlocker = FullBlocker
    self.ReadOnlyHint = ReadOnlyHint
    self.ApplicantListBlocker = ApplicantListBlocker
    self.RefreshButton = RefreshButton
    self.FilterButton = FilterButton
    self.FilterCount = FilterCount
    self:UpdateFilterButton()
    self:RegisterMessage('MEETINGSTONE_APPLICANT_FILTER_CHANGED', 'UpdateFilterButton')

    self:RegisterBucketEvent(CHECK_USEABLE_EVENTS, 0.1, 'CheckUseable')
    self:RegisterBucketEvent(ROSTER_EVENTS, 0.1, 'OnRosterChanged')

    self:RegisterMessage('MEETINGSTONE_CREATING_ACTIVITY', 'ShowCreatingBlocker')

    self:RegisterEvent('LFG_LIST_ENTRY_CREATION_FAILED', 'HideCreatingBlocker')
    self:RegisterEvent('LFG_LIST_ACTIVE_ENTRY_UPDATE', 'HideCreatingBlocker')

    self:SetScript('OnShow', self.CheckUseable)
end

function ManagerPanel:OnEnable()
    self.canManage = CanManageApplicants() and true or false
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

function ManagerPanel:OnRosterChanged()
    local couldManage = self.canManage
    self:UpdateUseable()
    if self.canManage and couldManage == false then
        C_LFGList.RefreshApplicants()
        return
    end
    if self:IsVisible() then
        ApplicantPanel:UpdateApplicantsList()
    end
    ApplicantAuto:UpdateAutoInvite()
    ApplicantAuto:QueueAutoDecline()
end

function ManagerPanel:UpdateUseable()
    local isLeader = IsGroupLeader()
    local isManager = IsActivityManager()
    local msg = LFGListUtil_GetActiveQueueMessage(false)
    self.canManage = CanManageApplicants() and true or false

    self.RefreshButton:Disable()
    self.ReadOnlyHint:Hide()

    if self:HasActivity() then
        self:SetApplicantListBlocker(false)
        if self.canManage then
            self.RefreshButton:Enable()
        elseif not self.FullBlocker:IsVisible() then
            self.ReadOnlyHint:Show()
        end
    else
        if isLeader then
            self:SetApplicantListBlocker(msg or L['请创建活动'])
        else
            self:SetApplicantListBlocker(msg or L['只有团长才能预创建队伍'])
        end
    end
    self:SendMessage('MEETINGSTONE_PERMISSION_UPDATE', isLeader and not msg, isManager)
end

function ManagerPanel:HasActivity()
    return C_LFGList.HasActiveEntryInfo()
end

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

function ManagerPanel:UpdateFilterButton()
    self.FilterButton:SetNormalFontObject('GameFontNormal')
end

function ManagerPanel:SetApplicantFilterCount(n)
    if n > 0 then
        self.FilterCount:SetText(format(L['已过滤 %d 人'], n))
        self.FilterCount:Show()
    else
        self.FilterCount:Hide()
    end
end
