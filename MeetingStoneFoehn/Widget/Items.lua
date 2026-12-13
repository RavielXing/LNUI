
BuildEnv(...)

-- 列表行（基类ListRow）和自定义格子（基类ListCell）都在FoehnUI里，新旧两个列表引擎都用这一套。

local BrowseItem = Addon:NewClass('BrowseItem', UI:GetClass('ListRow'))

function BrowseItem:Constructor()
    self:SetCheckedTexture([[Interface\HelpFrame\HelpFrameButton-Highlight]])
    self:GetCheckedTexture():SetTexCoord(0, 1, 0, 0.57)

    self:SetHighlightTexture([[Interface\HelpFrame\HelpFrameButton-Highlight]], 'ADD')
    self:GetHighlightTexture():SetTexCoord(0, 1, 0, 0.57)

    local tLeft = self:CreateTexture(nil, 'BACKGROUND') do
        tLeft:SetTexture([[Interface\AuctionFrame\UI-AuctionItemNameFrame]])
        tLeft:SetTexCoord(0, 0.078125, 0, 1)
        tLeft:SetWidth(10)
        tLeft:SetPoint('TOPLEFT')
        tLeft:SetPoint('BOTTOMLEFT')
    end

    local tRight = self:CreateTexture(nil, 'BACKGROUND') do
        tRight:SetTexture([[Interface\AuctionFrame\UI-AuctionItemNameFrame]])
        tRight:SetTexCoord(0.75, 0.828125, 0, 1)
        tRight:SetWidth(10)
        tRight:SetPoint('TOPRIGHT')
        tRight:SetPoint('BOTTOMRIGHT')
    end

    local tMid = self:CreateTexture(nil, 'BACKGROUND') do
        tMid:SetTexture([[Interface\AuctionFrame\UI-AuctionItemNameFrame]])
        tMid:SetTexCoord(0.078125, 0.75, 0, 1)
        tMid:SetPoint('TOPLEFT', tLeft, 'TOPRIGHT')
        tMid:SetPoint('BOTTOMRIGHT', tRight, 'BOTTOMLEFT')
    end
end

local RecentItem = Addon:NewClass('RecentItem', UI:GetClass('ListRow'))

function RecentItem:Constructor()
    local Bg = self:CreateTexture(nil, 'BACKGROUND') do
        Bg:SetAllPoints(self)
    end

    local ht = self:CreateTexture(nil, 'HIGHLIGHT') do
        ht:SetAllPoints(true)
        ht:SetColorTexture(1, 0.82, 0, 0.3)
    end

    self.Bg = Bg
end

function RecentItem:SetID(i)
    self:SuperCall('SetID', i)

    local color = i%2 == 0 and HIGHLIGHT_FONT_COLOR or GRAY_FONT_COLOR

    self.Bg:SetColorTexture(color.r, color.g, color.b, 0.1)
end

local ApplicantItem = Addon:NewClass('ApplicantItem', UI:GetClass('ListRow'))

-- 斑马纹逐行交替，取值跟“最近玩友”那列一致；块底只用来圈出一个申请人的整块，淡到几乎看不出。
local STRIPE_ALPHA = 0.1
local BLOCK_ALPHA = 0.02

function ApplicantItem:Constructor()
    self:SetCheckedTexture([[Interface\HelpFrame\HelpFrameButton-Highlight]])
    self:GetCheckedTexture():SetTexCoord(0, 1, 0, 0.57)

    self:SetHighlightTexture([[Interface\HelpFrame\HelpFrameButton-Highlight]], 'ADD')
    self:GetHighlightTexture():SetTexCoord(0, 1, 0, 0.57)

    local stripe = self:CreateTexture(nil, 'BACKGROUND') do
        stripe:SetAllPoints(self)
    end

    local bg = self:CreateTexture(nil, 'BACKGROUND') do
        bg:SetPoint('TOPLEFT', 0, -1)
        bg:SetPoint('BOTTOMRIGHT', 0, 1)
        bg:SetColorTexture(1, 1, 1, BLOCK_ALPHA)
        bg:Hide()
    end

    self.stripe = stripe
    self.bg = bg
end

-- 斑马纹按行号上色，每次绑数据都重上一遍，行被复用也不会留着上一次的颜色。
function ApplicantItem:SetID(i)
    self:SuperCall('SetID', i)

    local color = i % 2 == 0 and HIGHLIGHT_FONT_COLOR or GRAY_FONT_COLOR
    self.stripe:SetColorTexture(color.r, color.g, color.b, STRIPE_ALPHA)
end

-- 组首行传这组最后一个可见行（单人就是自己），块底从这行盖到那一行；组内其余行传nil，块底藏掉。
-- 邀请、拒绝、状态字看的是“是不是组首”，不看块底显没显示。
function ApplicantItem:SetBlockRange(endButton)
    self.blockEnd = endButton
    self.bg:ClearAllPoints()
    self.bg:SetPoint('TOPLEFT', 0, -1)
    self.bg:SetPoint('BOTTOMRIGHT', endButton or self, 'BOTTOMRIGHT', 0, 1)
    self.bg:SetShown(endButton ~= nil)
end

function ApplicantItem:IsBlockStart()
    return self.blockEnd ~= nil
end

function ApplicantItem:GetBlockEnd()
    return self.blockEnd
end

-- 单元格

local RoleItem = Addon:NewClass('RoleItem', UI:GetClass('ListCell'))

function RoleItem:Constructor()
    local function ButtonOnClick(object)
        self:GetParent():FireHandler('OnRoleClick', object.role)
    end

    local RoleIcon1 = CreateFrame('Button', nil, self) do
        UI:Embed(RoleIcon1, 'Tooltip')
        RoleIcon1:SetTooltipAnchor('ANCHOR_TOP')
        RoleIcon1:SetSize(19, 19)
        RoleIcon1:SetPoint('RIGHT', self, 'CENTER', -2, 0)
        RoleIcon1:SetNormalTexture([[Interface\LFGFrame\UI-LFG-ICON-PORTRAITROLES]])
        RoleIcon1:SetHighlightTexture([[Interface\LFGFrame\UI-LFG-ICON-PORTRAITROLES]], 'ADD')
        RoleIcon1:SetScript('OnClick', ButtonOnClick)
    end

    local RoleIcon2 = CreateFrame('Button', nil, self) do
        UI:Embed(RoleIcon2, 'Tooltip')
        RoleIcon2:SetTooltipAnchor('ANCHOR_TOP')
        RoleIcon2:SetSize(19, 19)
        RoleIcon2:SetPoint('LEFT', self, 'CENTER', 2, 0)
        RoleIcon2:SetNormalTexture([[Interface\LFGFrame\UI-LFG-ICON-PORTRAITROLES]])
        RoleIcon2:SetHighlightTexture([[Interface\LFGFrame\UI-LFG-ICON-PORTRAITROLES]], 'ADD')
        RoleIcon2:SetScript('OnClick', ButtonOnClick)
    end

    self.RoleIcon1 = RoleIcon1
    self.RoleIcon2 = RoleIcon2
end

function RoleItem:SetMember(applicant)
    local assignedRole = applicant:IsAssignedRole()
    local tank = applicant:IsTank()
    local healer = applicant:IsHealer()
    local damage = applicant:IsDamage()
    local result = applicant:GetResult()
    -- 不是队长/助理时职责图标只显示、不能点（管理页对他们不再整块盖住）。
    local touchy = applicant:GetTouchy() and CanManageApplicants()

    local role1 = tank and 'TANK' or (healer and 'HEALER' or (damage and 'DAMAGER'))
    -- 三个职责都读不到（受限时被清成nil）就不画：拿nil取纹理坐标什么也不返回，SetTexCoord会报参数错。
    if not role1 then
        self.RoleIcon1:Hide()
        self.RoleIcon2:Hide()
        return
    end

    local RoleIcon1 = self.RoleIcon1 do
        local RoleIcon1NormalTexture = RoleIcon1:GetNormalTexture()

        RoleIcon1NormalTexture:SetTexCoord(GetTexCoordsForRoleSmallCircle(role1))
        RoleIcon1NormalTexture:SetDesaturated(not result)

        RoleIcon1:GetHighlightTexture():SetTexCoord(GetTexCoordsForRoleSmallCircle(role1))
        RoleIcon1:SetEnabled(result and touchy and role1 ~= assignedRole)
        RoleIcon1:SetAlpha(role1 == assignedRole and 1 or 0.3)
        RoleIcon1:Show()
        RoleIcon1:SetTooltip(SET_ROLE, _G[role1])

        RoleIcon1.role = role1
    end

    local RoleIcon2 = self.RoleIcon2 do
        local role2 = (tank and healer and 'HEALER') or ((tank or healer) and damage and 'DAMAGER')

        RoleIcon2:SetShown(role2)

        if not role2 then
            return
        end

        local RoleIcon2NormalTexture = RoleIcon2:GetNormalTexture()
        RoleIcon2NormalTexture:SetTexCoord(GetTexCoordsForRoleSmallCircle(role2))
        RoleIcon2NormalTexture:SetDesaturated(not result)

        RoleIcon2:GetHighlightTexture():SetTexCoord(GetTexCoordsForRoleSmallCircle(role2))
        RoleIcon2:SetEnabled(result and touchy and role2 ~= assignedRole)
        RoleIcon2:SetAlpha(role2 == assignedRole and 1 or 0.3)
        RoleIcon2:SetTooltip(SET_ROLE, _G[role2])

        RoleIcon2.role = role2
    end
end

local OperationGrid = Addon:NewClass('OperationGrid', UI:GetClass('ListCell'))

-- 这组从组首到块尾一共几个可见行（行号是列表下标，同组连着）。组首滚出去时，从第一个露出来的成员行算。
local function BlockRows(row)
    local last = row:GetBlockEnd()
    local n = last and last:GetID() - row:GetID() + 1 or 1
    return n > 1 and n or 1
end

function OperationGrid:Constructor()
    -- 转圈由回调在真发出邀请/拒绝后再开（ApplicantPanel），这里先转的话被拦下时就一直转着。
    local function ButtonOnClick(object)
        self:GetParent():FireHandler(object.Handler)
    end

    local InviteButton = UI:CreatePressButton(self) do
        InviteButton:SetSize(70, 22)
        InviteButton:SetPoint('TOPLEFT', 10, -5)
        InviteButton:SetScript('OnClick', ButtonOnClick)
        InviteButton.Handler = 'OnInviteClick'
    end

    local DeclineButton = UI:CreatePressButton(self) do
        DeclineButton:SetSize(24, 22)
        DeclineButton:SetPoint('TOPLEFT', InviteButton, 'TOPRIGHT', 3, 0)
        DeclineButton:SetPoint('BOTTOMLEFT', InviteButton, 'BOTTOMRIGHT', 3, 0)
        DeclineButton:SetScript('OnClick', ButtonOnClick)
        DeclineButton.Handler = 'OnDeclineClick'

        -- 红叉建在内容框里（同RefreshButton的图标）。
        local Icon = UI:GetPressContent(DeclineButton):CreateTexture(nil, 'ARTWORK')
        Icon:SetPoint('CENTER')
        Icon:SetAtlas('groupfinder-icon-redx', true)
    end

    local Spinner = CreateFrame('Frame', nil, self, 'LoadingSpinnerTemplate') do
        Spinner:SetPoint('LEFT', DeclineButton, 'RIGHT', -5, 0)
        Spinner:SetSize(32, 32)
        Spinner.Anim:Play()
        Spinner:Hide()
    end

    -- 状态字的位置跟着这一组占几行走（SetBlockLayout）。
    local StatusText = self:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall') do
        StatusText:SetPoint('CENTER')
        StatusText:Show()
    end

    self.InviteButton = InviteButton
    self.DeclineButton = DeclineButton
    self.StatusText = StatusText
    self.Spinner = Spinner
end

function OperationGrid:SetMember(applicant, activityID)
    local status = applicant:GetStatus()
    local numMembers = applicant:GetNumMembers()

	-- 活动已解散或过期时拿不到info，按0走下面的无限人数分支，别去索引nil。
	local activityInfo = GetActivityInfo(activityID);
	local numAllowed = activityInfo and activityInfo.maxNumPlayers or 0;

    if numAllowed == 0 then
        numAllowed = MAX_RAID_MEMBERS
    end

    -- 单人挂牌时GetNumGroupMembers是0，挂牌的人自己也占一个位置。
    local currentCount = math.max(GetNumGroupMembers(LE_PARTY_CATEGORY_HOME), 1)
    local numInvited = C_LFGList.GetNumInvitedApplicantMembers()
    if issecretvalue(numInvited) then numInvited = 0 end

    -- 邀请、拒绝只在一组的第一个可见行给，而且得是队长/助理；不是的只看状态字，不给按钮。
    local row = self:GetParent()
    local first = row:IsBlockStart()
    local enable = first and CanManageApplicants()
    local rows = first and numMembers > 1 and BlockRows(row) or 1
    self:SetBlockLayout(rows)
    self:SetInviteButton(enable, numMembers, rows > 1)

    if numMembers + currentCount > numAllowed then
        self:SetText(LFG_LIST_GROUP_TOO_FULL)
    elseif numMembers + currentCount + numInvited > numAllowed then
        self:SetText(L['你的邀请已满。'])
    elseif status == 'applied' then
        self.DeclineButton:SetShown(enable)
        self:SetSpinner(enable and applicant:GetPendingStatus())
    else
        self:SetText(INVITE_STATUS_NAMES[status])
    end
end

-- 跨两行以上才有地方放两行字，写“邀请队伍（N）”；单人、组里只露一行时按钮22高，写“邀请”。
function OperationGrid:SetInviteButton(enable, numMembers, tall)
    if enable then
        self.InviteButton:Show()
        if numMembers > 1 and tall then
            self.InviteButton:SetFormattedText(LFG_LIST_INVITE_GROUP, numMembers)
        else
            self.InviteButton:SetText(INVITE)
        end
    else
        self.InviteButton:Hide()
    end
end

-- 邀请、拒绝从本行顶下5起，往下盖住这组rows个可见行、底部留5；状态字和转圈在这一块的竖直正中。
-- 伸到下面几行的部分要高过那几行的格子，不然被盖住、也点不到。单人rows=1，22高。
function OperationGrid:SetBlockLayout(rows)
    local owner = self:GetParent():GetOwner()
    local height = rows * owner:GetItemHeight() + (rows - 1) * owner:GetItemSpacing()
    self.InviteButton:SetHeight(height - 10)
    self.StatusText:ClearAllPoints()
    self.StatusText:SetPoint('CENTER', self, 'TOP', 0, -height / 2)
    local level = self:GetFrameLevel() + 3
    self.InviteButton:SetFrameLevel(level)
    self.DeclineButton:SetFrameLevel(level)
    self.Spinner:SetFrameLevel(level)
end

function OperationGrid:SetSpinner(enable)
    self.InviteButton:SetEnabled(not enable)
    self.DeclineButton:SetEnabled(not enable)
    self.Spinner:SetShown(enable)
    self.StatusText:Hide()
end

-- 状态字只写在一组的第一个可见行（跟邀请按钮一个位置）；不是队长/助理的没有按钮，照样看状态字。
-- 别的行藏掉：格子按行复用，不藏的话挂着上一个人的状态。
function OperationGrid:SetText(text)
    local first = self:GetParent():IsBlockStart()
    self.StatusText:SetShown(first)
    if first then
        self.StatusText:SetText(text)
    end
    self.InviteButton:Hide()
    self.DeclineButton:Hide()
    self.Spinner:Hide()
end

local SummaryGrid = Addon:NewClass('SummaryGrid', UI:GetClass('ListCell'))

-- 说明被暴雪隐藏时的占位，跟提示框同一个：暴雪全局有就用它，没有就用本地化兜底；文件加载时取一次。
local HIDDEN_COMMENT_TEXT = rawget(_G, 'CENSORED_LFG_COMMENT') or L['说明已被隐藏']

function SummaryGrid:Constructor()
    local ExpirationTime = self:CreateFontString(nil, 'ARTWORK', 'GameFontGreenSmall') do
        ExpirationTime:SetWidth(35)
        ExpirationTime:SetPoint('RIGHT', -35, 0)
        ExpirationTime:Hide()
        ExpirationTime:SetJustifyH('LEFT')
    end

    local PendingLabel = self:CreateFontString(nil, 'ARTWORK', 'GameFontGreenSmall') do
        PendingLabel:SetText(LFG_LIST_PENDING)
        PendingLabel:SetWidth(70)
        PendingLabel:SetPoint('RIGHT', ExpirationTime, 'LEFT', -3, 0)
        PendingLabel:Hide()
        PendingLabel:SetJustifyH('RIGHT')
    end

    local CancelButton = UI:CreatePressButton(self) do
        CancelButton:SetSize(26, 24)
        CancelButton:SetPoint('RIGHT', -9, 0)
        CancelButton:Hide()
        CancelButton:SetScript('OnClick', function()
            self:GetParent():FireHandler('OnItemDecline')
        end)

        local Icon = UI:GetPressContent(CancelButton):CreateTexture(nil, 'ARTWORK') do
            Icon:SetAtlas('groupfinder-icon-redx', true)
            Icon:SetPoint('CENTER')
        end

        CancelButton:SetScript('OnEnable', function()
            Icon:SetDesaturated(false)
        end)
        CancelButton:SetScript('OnDisable', function()
            Icon:SetDesaturated(true)
        end)
        -- 灰掉时说明原因（不能代表队伍操作时暴雪不给取消）。
        CancelButton:SetMotionScriptsWhileDisabled(true)
        CancelButton:SetScript('OnEnter', function(button)
            if button.tooltip and not button:IsEnabled() then
                GameTooltip:SetOwner(button, 'ANCHOR_LEFT')
                GameTooltip:SetText(button.tooltip, 1, 1, 1, 1, true)
                GameTooltip:Show()
            end
        end)
        CancelButton:SetScript('OnLeave', function()
            GameTooltip:Hide()
        end)
        CancelButton:HookScript('OnHide', function(button)
            if GameTooltip:GetOwner() == button then
                GameTooltip:Hide()
            end
        end)
    end

    local Spinner = CreateFrame('Frame', nil, self, 'LoadingSpinnerTemplate') do
        Spinner:Hide()
        Spinner:SetSize(48, 48)
        Spinner:SetPoint('RIGHT', 0, 0)
        Spinner:SetScript('OnShow', function(Spinner)
            Spinner.Anim:Play()
        end)
        Spinner:SetScript('OnHide', function(Spinner)
            Spinner.Anim:Stop()
        end)
    end

    local VoiceChat = CreateFrame('Button', nil, self) do
        VoiceChat:SetPoint('LEFT')
        VoiceChat:SetSize(16, 14)
        VoiceChat:SetScript('OnShow', function(VoiceChat)
            VoiceChat:SetWidth(16)
        end)
        VoiceChat:SetScript('OnHide', function(VoiceChat)
            VoiceChat:SetWidth(1)
        end)
        VoiceChat:SetScript('OnEnter', function(VoiceChat)
            local text = self.voiceModeText or self.voiceChat
            if not text then
                return
            end
            GameTooltip:SetOwner(VoiceChat, 'ANCHOR_RIGHT')
            GameTooltip:SetText(format(L['语音聊天：|cffffffff%s|r'], text))
            GameTooltip:Show()
        end)
        VoiceChat:SetScript('OnLeave', GameTooltip_Hide)

        local Icon = VoiceChat:CreateTexture(nil, 'ARTWORK') do
            Icon:SetAllPoints(true)
            Icon:SetAtlas('groupfinder-icon-voice')
        end
    end

    local Summary = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightLeft') do
        Summary:SetPoint('LEFT', VoiceChat, 'RIGHT', 1, 0)
        Summary:SetPoint('RIGHT', -2, 0)
        Summary:SetWordWrap(false)
    end

    self.VoiceChat = VoiceChat
    self.ExpirationTime = ExpirationTime
    self.PendingLabel = PendingLabel
    self.CancelButton = CancelButton
    self.Spinner = Spinner
    self.Summary = Summary
end

function SummaryGrid:SetActivity(activity)
    local appStatus, pendingStatus = activity:GetApplicationStatus(), activity:GetPendingStatus()
    if issecretvalue(appStatus) then appStatus = nil end
    if issecretvalue(pendingStatus) then pendingStatus = nil end
    local expiration = activity:GetApplicationExpiration()
    if issecretvalue(expiration) then expiration = nil end
    local voiceChat = activity:GetVoiceChat()
    if issecretvalue(voiceChat) then voiceChat = nil end
    -- 新版挂牌不再带语音文本，只带模式（0无/1旧版/2Discord/3自定义）：喇叭图标和它的提示都按模式出。
    local voiceMode = activity:GetVoiceMode()
    if issecretvalue(voiceMode) then voiceMode = nil end
    local voiceModeText
    if voiceMode and voiceMode ~= 0 then
        voiceModeText = LFGVoiceChatUtil.GetVoiceModeLabel(voiceMode)
    end

    self.expiration = expiration
    self.voiceChat = voiceChat
    self.voiceModeText = voiceModeText
    self.Spinner:SetShown(pendingStatus == 'applied')
    -- comment是secret时SetText会中断整行格式化，先清空；secret文本本身读不出来。
    local comment = activity:GetComment()
    if activity:IsTitleHidden() then
        -- 暴雪替玩家藏起来的说明，列表这一格也别露原文。
        self.Summary:SetText(HIDDEN_COMMENT_TEXT)
    elseif issecretvalue(comment) then
        self.Summary:SetText('')
    else
        self.Summary:SetText(comment or '')
    end
    -- 换字体对象会触发文字重排，状态没变就别换。
    local delisted, finished = activity:IsDelisted(), activity:IsApplicationFinished()
    if issecretvalue(delisted) then delisted = false end
    -- 过期留着的行（保留过期队伍）跟撤牌一样用灰字。
    delisted = delisted or activity:IsExpired()
    if issecretvalue(finished) then finished = false end
    local fontObject = (delisted or finished) and 'GameFontDisableLeft' or
                           'GameFontHighlightLeft'
    if self.appliedFontObject ~= fontObject then
        self.appliedFontObject = fontObject
        self.Summary:SetFontObject(fontObject)
    end
    self.CancelButton:SetEnabled(LFGListUtil_IsAppEmpowered())
    self.CancelButton.tooltip = not LFGListUtil_IsAppEmpowered() and LFG_LIST_APP_UNEMPOWERED
    self.VoiceChat:SetShown(voiceModeText ~= nil or voiceChat ~= nil)

    if pendingStatus == 'applied' and C_LFGList.GetRoleCheckInfo() then
        self.PendingLabel:SetText(LFG_LIST_ROLE_CHECK)
        self.PendingLabel:SetTextColor(NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)
        self.PendingLabel:Show()
        self.ExpirationTime:Hide()
        self.CancelButton:Hide()
    elseif pendingStatus == 'cancelled' or appStatus == 'cancelled' or appStatus == 'failed' then
        self.PendingLabel:SetText(LFG_LIST_APP_CANCELLED)
        self.PendingLabel:SetTextColor(RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b)
        self.PendingLabel:Show()
        self.ExpirationTime:Hide()
        self.CancelButton:Hide()
    elseif appStatus == 'declined' or appStatus == 'declined_full' or appStatus == 'declined_delisted' then
        self.PendingLabel:SetText(LFG_LIST_APP_DECLINED)
        self.PendingLabel:SetTextColor(RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b)
        self.PendingLabel:Show()
        self.ExpirationTime:Hide()
        self.CancelButton:Hide()
    elseif appStatus == 'timedout' then
        self.PendingLabel:SetText(LFG_LIST_APP_TIMED_OUT)
        self.PendingLabel:SetTextColor(RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b)
        self.PendingLabel:Show()
        self.ExpirationTime:Hide()
        self.CancelButton:Hide()
    elseif appStatus == 'invited' then
        self.PendingLabel:SetText(LFG_LIST_APP_INVITED)
        self.PendingLabel:SetTextColor(GREEN_FONT_COLOR.r, GREEN_FONT_COLOR.g, GREEN_FONT_COLOR.b)
        self.PendingLabel:Show()
        self.ExpirationTime:Hide()
        self.CancelButton:Hide()
    elseif appStatus == 'inviteaccepted' then
        self.PendingLabel:SetText(LFG_LIST_APP_INVITE_ACCEPTED)
        self.PendingLabel:SetTextColor(GREEN_FONT_COLOR.r, GREEN_FONT_COLOR.g, GREEN_FONT_COLOR.b)
        self.PendingLabel:Show()
        self.ExpirationTime:Hide()
        self.CancelButton:Hide()
    elseif appStatus == 'invitedeclined' then
        self.PendingLabel:SetText(LFG_LIST_APP_INVITE_DECLINED)
        self.PendingLabel:SetTextColor(RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b)
        self.PendingLabel:Show()
        self.ExpirationTime:Hide()
        self.CancelButton:Hide()
    elseif activity:IsApplication() and pendingStatus ~= 'applied' then
        self.PendingLabel:SetText(LFG_LIST_PENDING)
        self.PendingLabel:SetTextColor(GREEN_FONT_COLOR.r, GREEN_FONT_COLOR.g, GREEN_FONT_COLOR.b)
        self.PendingLabel:Show()
        self.ExpirationTime:Show()
        self.CancelButton:Show()
    else
        self.PendingLabel:Hide()
        self.ExpirationTime:Hide()
        self.CancelButton:Hide()
    end

    if self.ExpirationTime:IsShown() then
        self.PendingLabel:SetPoint('RIGHT', self.ExpirationTime, 'LEFT', -3, 0);
    else
        self.PendingLabel:SetPoint('RIGHT', self.ExpirationTime, 'RIGHT', -3, 0);
    end

    if self.PendingLabel:IsShown() or self.Spinner:IsShown() then
        self.Summary:SetPoint('RIGHT', self.PendingLabel, 'LEFT', -2, 0)
    else
        self.Summary:SetPoint('RIGHT', -2, 0)
    end

    -- 只有倒计时显示着（申请着、还没结束）才每帧走：拒了、撤了、超时、已邀请时倒计时藏着，不用挂。
    if self.ExpirationTime:IsShown() then
        self:SetScript('OnUpdate', self.UpdateExpiration)
    else
        self:SetScript('OnUpdate', nil)
    end
end

-- 每帧都会进来，但显示只精确到秒：字面只由剩下的整秒数决定（%d截掉小数，剩余时长不为负，截断就是向下取整），
-- 整秒数没变就不写。按整秒数记，不按队伍记：这一格换绑到别的队伍时，整秒数一样字面就一样，不用另外作废。
function SummaryGrid:UpdateExpiration()
    local duration = 0
    local now = GetTime()
    if self.expiration and self.expiration > now then
        duration = self.expiration - now;
    end

    local whole = math.floor(duration)
    if whole == self.shownExpiration then
        return
    end
    self.shownExpiration = whole

    local minutes = math.floor(duration / 60);
    local seconds = duration % 60;
    self.ExpirationTime:SetFormattedText('%d:%.2d', minutes, seconds);
end
