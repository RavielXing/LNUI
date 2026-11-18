
BuildEnv(...)

CreatePanel = Addon:NewModule(CreateFrame('Frame', nil, ManagerPanel), 'CreatePanel', 'AceEvent-3.0')

local function SnapshotLayout(region)
    local layout = { parent = region:GetParent(), width = region:GetWidth(), height = region:GetHeight() }
    for i = 1, region:GetNumPoints() do
        layout[i] = { region:GetPoint(i) }
    end
    return layout
end

local function RestoreLayout(region, layout)
    region:SetParent(layout.parent)
    region:ClearAllPoints()
    region:SetSize(layout.width, layout.height)
    for _, point in ipairs(layout) do
        region:SetPoint(unpack(point, 1, 5))
    end
end

local STOP_AT_MIN, STOP_AT_MAX = 2, 39
local STOP_AT_DEFAULT = STOP_AT_MAX

local function ParseStopAt(text)
    if type(text) ~= 'string' or not text:find('^%d+$') then
        return nil
    end
    local n = tonumber(text)
    if n >= STOP_AT_MIN and n <= STOP_AT_MAX then
        return n
    end
end

local function FitDescriptionWidth(description)
    local width = description:GetWidth()
    description.EditBox:SetWidth(width - 18)
    description.EditBox.Instructions:SetWidth(width)
end

local function CreateInputBorder(parent)
    local border = CreateFrame('Frame', nil, parent)
    local function Piece(name)
        local texture = border:CreateTexture(nil, 'BACKGROUND')
        texture:SetTexture([[Interface\Common\Common-Input-Border-]] .. name)
        return texture
    end
    local tl, tr, bl, br = Piece('TL'), Piece('TR'), Piece('BL'), Piece('BR')
    for _, corner in ipairs({ tl, tr, bl, br }) do
        corner:SetSize(8, 8)
    end
    tl:SetPoint('TOPLEFT', -5, 5)
    tr:SetPoint('TOPRIGHT', 5, 5)
    bl:SetPoint('BOTTOMLEFT', -5, -5)
    br:SetPoint('BOTTOMRIGHT', 5, -5)
    local top, bottom, left, right = Piece('T'), Piece('B'), Piece('L'), Piece('R')
    top:SetPoint('TOPLEFT', tl, 'TOPRIGHT')
    top:SetPoint('BOTTOMRIGHT', tr, 'BOTTOMLEFT')
    bottom:SetPoint('TOPLEFT', bl, 'TOPRIGHT')
    bottom:SetPoint('BOTTOMRIGHT', br, 'BOTTOMLEFT')
    left:SetPoint('TOPLEFT', tl, 'BOTTOMLEFT')
    left:SetPoint('BOTTOMRIGHT', bl, 'TOPRIGHT')
    right:SetPoint('TOPLEFT', tr, 'BOTTOMLEFT')
    right:SetPoint('BOTTOMRIGHT', br, 'TOPRIGHT')
    local middle = Piece('M')
    middle:SetPoint('TOPLEFT', left, 'TOPRIGHT')
    middle:SetPoint('BOTTOMRIGHT', right, 'BOTTOMLEFT')
    return border
end

local function CreateViewBoard(self, panelWidth)
    local ViewBoardWidget = CreateFrame('Frame', nil, self) do
        ViewBoardWidget:SetAllPoints(true)
        ViewBoardWidget:Hide()
        ViewBoardWidget:SetScript('OnShow', function()
            self:UpdateActivityView()
        end)
    end

    local InfoWidget = CreateFrame('Frame', nil, ViewBoardWidget) do
        InfoWidget:SetPoint('TOPLEFT')
        InfoWidget:SetSize(panelWidth, 120)

        local bg = InfoWidget:CreateTexture(nil, 'BACKGROUND', nil, 1)
        bg:SetPoint('TOPLEFT', -2, 2)
        bg:SetPoint('BOTTOMRIGHT', 2, 2)

        local icon = InfoWidget:CreateTexture(nil, 'ARTWORK')
        icon:SetTexture([[INTERFACE\GROUPFRAME\UI-GROUP-MAINTANKICON]])
        icon:SetPoint('TOPLEFT', 10, -8)
        icon:SetSize(16, 16)

        local title = InfoWidget:CreateFontString(nil, 'OVERLAY', 'GameFontNormalLargeLeft')
        title:SetPoint('TOPLEFT', icon, 'TOPRIGHT', 3, 0)
        title:SetPoint('RIGHT', -10, 0)

        local summary = CreateFrame('Frame', nil, InfoWidget)
        summary:SetPoint('TOPLEFT', title, 'BOTTOMLEFT', -5, -3)
        summary:SetPoint('RIGHT', -5, 0)
        summary:SetPoint('BOTTOM', 0, 26)
        summary:EnableMouse(true)
        local summaryLabel = summary:CreateFontString(nil, 'OVERLAY', 'GameFontDisableSmallLeft')
        summaryLabel:SetAllPoints(summary)
        summaryLabel:SetJustifyV('TOP')
        summary:SetScript('OnEnter', function(summary)
            local textWidth, width = summaryLabel:GetStringWidth(), summaryLabel:GetWidth()
            if issecretvalue(textWidth) or issecretvalue(width) then
                return
            end
            if (textWidth or 0) > width then
                GameTooltip:SetOwner(summary, 'ANCHOR_RIGHT')
                GameTooltip:SetText(title:GetText() or '')
                GameTooltip:AddLine(summaryLabel:GetText() or '', GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b, true)
                GameTooltip:Show()
            end
        end)
        summary:SetScript('OnLeave', GameTooltip_Hide)

        local privateGroupLabel = InfoWidget:CreateFontString(nil, 'OVERLAY', 'GameFontNormalLeft') do
            privateGroupLabel:SetPoint('TOPLEFT', summary, 'BOTTOMLEFT', -10, -4)
            privateGroupLabel:SetText(L['仅好友和公会可见'])
            privateGroupLabel:SetTextColor(0.51, 0.77, 1)
        end

        InfoWidget.Title = title
        InfoWidget.Background = bg
        InfoWidget.Summary = summaryLabel
        InfoWidget.PrivateGroup = privateGroupLabel
    end
    return ViewBoardWidget, InfoWidget
end

local function CreateMemberAndMiscWidgets(self, ViewBoardWidget, InfoWidget)
    local MemberWidget = UI:GetClass('TitleWidget'):New(ViewBoardWidget) do
        MemberWidget:SetPoint('TOPLEFT', InfoWidget, 'BOTTOMLEFT', 2, -3)
        MemberWidget:SetPoint('TOPRIGHT', InfoWidget, 'BOTTOMRIGHT', -2, -3)
        MemberWidget:SetHeight(70)

        local icon = MemberWidget:CreateTexture(nil, 'ARTWORK')
        icon:SetTexture([[INTERFACE\CHATFRAME\UI-ChatConversationIcon]])
        icon:SetPoint('TOPLEFT', 10, -5)
        icon:SetSize(16, 16)
        local text = MemberWidget:CreateFontString(nil, 'OVERLAY', 'GameFontNormalLargeLeft')
        text:SetPoint('LEFT', icon, 'RIGHT', 3, 0)
        text:SetText(L['队伍配置'])

        local member = CreateFrame('Frame', nil, MemberWidget, 'LFGListGroupDataDisplayTemplate')
        member:SetPoint('TOPLEFT', icon, 'BOTTOMLEFT', 10, -10)
        member:SetSize(150, 20)

        MemberWidget.Member = member
        MemberWidget.Member.SetMember = function(self, activity)
            local activityID = activity:GetActivityID()
            if activityID then
                local data = GetGroupMemberCounts()
                data.DAMAGER = data.DAMAGER + data.NOROLE
                LFGListGroupDataDisplay_Update(self, activityID, data)
                return true
            end
        end
    end

    local MiscWidget = UI:GetClass('TitleWidget'):New(ViewBoardWidget) do
        MiscWidget:SetPoint('TOPLEFT', MemberWidget, 'BOTTOMLEFT', 0, -3)
        MiscWidget:SetPoint('BOTTOMRIGHT', -2, 0)
        MiscWidget:SetHeight(150)

        local icon = MiscWidget:CreateTexture(nil, 'ARTWORK')
        icon:SetTexture([[INTERFACE\CHATFRAME\UI-ChatWhisperIcon]])
        icon:SetPoint('TOPLEFT', 10, -5)
        icon:SetSize(16, 16)
        local text = MiscWidget:CreateFontString(nil, 'OVERLAY', 'GameFontNormalLargeLeft')
        text:SetPoint('LEFT', icon, 'RIGHT', 3, 0)
        text:SetText(L['队伍需求'])

        local pvpRatingLabel = MiscWidget:CreateFontString(nil, 'OVERLAY', 'GameFontNormalLeft')
        pvpRatingLabel:SetPoint('BOTTOMLEFT', 20, 20)
        pvpRatingLabel:SetText(L['PvP 等级：'])
        local pvpRatingText = MiscWidget:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightLeft')
        pvpRatingText:SetPoint('LEFT', pvpRatingLabel, 'RIGHT', 3, 0)

        local lvlLabel = MiscWidget:CreateFontString(nil, 'OVERLAY', 'GameFontNormalLeft')
        lvlLabel:SetPoint('BOTTOMLEFT', pvpRatingLabel, 'TOPLEFT', 0, 10)
        lvlLabel:SetText(L['角色等级：'])
        local lvlText = MiscWidget:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightLeft')
        lvlText:SetPoint('LEFT', lvlLabel, 'RIGHT', 3, 0)

        local voiceLabel = MiscWidget:CreateFontString(nil, 'OVERLAY', 'GameFontNormalLeft')
        voiceLabel:SetPoint('BOTTOMLEFT', lvlLabel, 'TOPLEFT', 0, 10)
        voiceLabel:SetText(L['语音聊天：'])
        local voiceText = MiscWidget:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightLeft')
        voiceText:SetPoint('LEFT', voiceLabel, 'RIGHT', 3, 0)

        local itemLevelLabel = MiscWidget:CreateFontString(nil, 'OVERLAY', 'GameFontNormalLeft')
        itemLevelLabel:SetPoint('BOTTOMLEFT', voiceLabel, 'TOPLEFT', 0, 10)
        itemLevelLabel:SetText(L['最低装等：'])
        local itemLevelText = MiscWidget:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightLeft')
        itemLevelText:SetPoint('LEFT', itemLevelLabel, 'RIGHT', 3, 0)
        itemLevelText:SetText('665')

        local comment = CreateFrame('Frame', nil, MiscWidget)
        comment:SetPoint('TOPLEFT', icon, 'BOTTOMLEFT', 10, -6)
        comment:SetPoint('RIGHT', -10, 0)
        comment:SetPoint('BOTTOM', itemLevelLabel, 'TOP', 0, 8)
        comment:EnableMouse(true)
        local commentText = comment:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmallLeft')
        commentText:SetAllPoints(comment)
        commentText:SetJustifyV('TOP')
        comment:SetScript('OnEnter', function()
            local text = MiscWidget.commentPlain
            if text then
                GameTooltip:SetOwner(comment, 'ANCHOR_RIGHT')
                GameTooltip:SetText(text, 1, 1, 1, 1, true)
                GameTooltip:Show()
            end
        end)
        comment:SetScript('OnLeave', GameTooltip_Hide)

        MiscWidget.Comment = commentText
        MiscWidget.Voice = voiceText
        MiscWidget.ItemLevel = itemLevelText
        MiscWidget.Level = lvlText
    end
    return MemberWidget, MiscWidget
end

local function CreateActivityOptions(self, panelWidth)
    local CreateWidget = CreateFrame('Frame', nil, self) do
        CreateWidget:SetAllPoints(true)
        CreateWidget:Hide()
        CreateWidget:SetScript('OnShow', function()
            self:ReclaimCreationBoxes()
            self:UpdateActivity()
            self:UpdateControlState()
        end)
        CreateWidget:SetScript('OnHide', function()
            self:CancelQuestCreate()
            self:ReleaseCreationBoxes()
        end)
    end

    local ActivityOptions = UI:GetClass('TitleWidget'):New(CreateWidget) do
        ActivityOptions:SetPoint('TOPLEFT')
        ActivityOptions:SetSize(panelWidth, 96)
        ActivityOptions:SetText(L['请选择活动属性'])
    end

    local ActivityType = UI:GetClass('Dropdown'):New(ActivityOptions) do
        ActivityType:SetPoint('TOP', 0, -30)
        ActivityType:SetSize(panelWidth + 1, 26)
        ActivityType:SetDefaultText(L['请选择活动类型'])
        ActivityType:SetMaxItem(20)
        ActivityType:SetCallback('OnSelectChanged', function(_, item)
            if self.questCreate and not self.selectingQuest then
                self:CancelQuestCreate()
            end
            self:InitProfile()
            self:UpdateControlState()
        end)
    end

    local KeystoneButton = CreateFrame('Button', nil, ActivityOptions) do
        KeystoneButton:SetPoint('TOPRIGHT', -3, -2)
        KeystoneButton:SetSize(16, 16)
        KeystoneButton:SetNormalTexture(4352494)
        KeystoneButton:SetHighlightTexture([[Interface\Buttons\ButtonHilight-Square]], 'ADD')
        KeystoneButton:SetMotionScriptsWhileDisabled(true)
        KeystoneButton:SetScript('OnClick', function()
            self:UseOwnedKeystone()
        end)
        KeystoneButton:SetScript('OnEnter', function(button)
            GameTooltip:SetOwner(button, 'ANCHOR_RIGHT')
            GameTooltip:SetText(L['用我的钥石'], 1, 1, 1)
            GameTooltip:AddLine(L['按你身上的钥石选好副本（没有钥石时再找时光钥石）。'], nil, nil, nil, true)
            GameTooltip:Show()
        end)
        KeystoneButton:SetScript('OnLeave', GameTooltip_Hide)
    end

    local GeneralPlaystyle = UI:GetClass('Dropdown'):New(ActivityType) do
        GeneralPlaystyle:SetPoint('TOP', 0, -30)
        GeneralPlaystyle:SetSize(panelWidth + 1, 26)
        GeneralPlaystyle:SetDefaultText(L['请选择游戏风格'])
        GeneralPlaystyle:SetMaxItem(20)
        GeneralPlaystyle:SetCallback('OnSelectChanged', function(_, item)
            self:UpdateControlState()
        end)
    end
    return CreateWidget, ActivityOptions, ActivityType, KeystoneButton, GeneralPlaystyle
end

local function CreateTitleArea(self, CreateWidget, ActivityOptions)
    local TitleBox = LFGListFrame.EntryCreation.Name
    local TitleWidget = UI:GetClass('TitleWidget'):New(CreateWidget) do
        TitleWidget:SetPoint('TOPLEFT', ActivityOptions, 'BOTTOMLEFT', 0, -3)
        TitleWidget:SetPoint('TOPRIGHT', ActivityOptions, 'BOTTOMRIGHT', 0, -3)
        TitleWidget:SetHeight(94)
        TitleWidget:SetText(L['活动标题'])
        TitleWidget:SetScript('OnShow', function(TitleWidget)
            TitleWidget:SetObject(TitleBox, 10, 10, 15, 10)
            self:UpdateQuestBanner()
        end)
        local TitleBorder = CreateInputBorder(TitleWidget)
        TitleBorder:SetFrameLevel(TitleWidget:GetFrameLevel())
        TitleBorder:SetPoint('TOPLEFT', TitleWidget, 'TOPLEFT', 10, -15 - 15)
        TitleBorder:SetPoint('BOTTOMRIGHT', TitleWidget, 'BOTTOMRIGHT', -10, 10)
        TitleBox:HookScript('OnTextChanged', function()
            self:UpdateControlState()
        end)
    end

    local QuestBanner = CreateFrame('Frame', nil, TitleWidget) do
        QuestBanner:SetPoint('TOPLEFT', TitleWidget, 'TOPLEFT', 14, -15 - 19)
        QuestBanner:SetPoint('BOTTOMRIGHT', TitleWidget, 'BOTTOMRIGHT', -14, 14)
        QuestBanner:Hide()
        local text = QuestBanner:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmallLeft')
        text:SetPoint('TOPLEFT')
        text:SetPoint('TOPRIGHT')
        text:SetJustifyV('TOP')
        text:SetMaxLines(2)
        local cancel = CreateFrame('Button', nil, QuestBanner, 'UIPanelButtonTemplate')
        cancel:SetPoint('BOTTOM')
        cancel:SetSize(110, 18)
        cancel:SetNormalFontObject('GameFontNormalSmall')
        cancel:SetHighlightFontObject('GameFontHighlightSmall')
        cancel:SetText(L['取消任务建队'])
        cancel:SetScript('OnClick', function()
            self:CancelQuestCreate()
        end)
        QuestBanner.Text = text
        QuestBanner.Cancel = cancel
    end
    return TitleBox, TitleWidget, QuestBanner
end

local function CreateVoiceItemLevel(self, CreateWidget, panelWidth)
    local VoiceItemLevelWidget = UI:GetClass('TitleWidget'):New(CreateWidget) do
        VoiceItemLevelWidget:SetPoint('BOTTOMLEFT')
        VoiceItemLevelWidget:SetSize(panelWidth, 100)
    end

    local ItemLevel = UI:GetClass('NumericBox'):New(VoiceItemLevelWidget) do
        ItemLevel:SetPoint('TOP', VoiceItemLevelWidget, 36, -3)
        ItemLevel:SetSize(100, 23)
        ItemLevel:SetLabel(L['最低装等'])
        ItemLevel:SetValueStep(10)
        ItemLevel:SetMinMaxValues(0, 2000)
    end

    local Score = UI:GetClass('NumericBox'):New(VoiceItemLevelWidget) do
        Score:SetPoint('TOP', ItemLevel, 'BOTTOM', 0, -1)
        Score:SetSize(100, 23)
        Score:SetLabel(L['最低分数'])
        Score:SetValueStep(1)
        Score:SetMinMaxValues(0, 4000)
    end

    local VoiceBox = LFGListFrame.EntryCreation.VoiceChat.EditBox do
        VoiceItemLevelWidget:SetScript('OnShow', function(VoiceItemLevelWidget)
            VoiceBox:ClearAllPoints()
            VoiceBox:SetParent(VoiceItemLevelWidget)
            VoiceBox:SetPoint('TOP', Score, 'BOTTOM', 0, -3)
            VoiceBox:SetSize(96, 18)
        end)
        local voiceScripts = {}
        for _, name in ipairs({ 'OnTextChanged', 'OnEditFocusLost', 'OnEnable', 'OnDisable' }) do
            voiceScripts[name] = { blizzard = VoiceBox:GetScript(name) }
        end
        VoiceBox:SetScript('OnTextChanged', nil)
        VoiceBox:SetScript('OnEditFocusLost', nil)

        local label = VoiceBox:CreateFontString(nil, 'OVERLAY', 'GameFontHighlight')
        label:SetPoint('RIGHT', VoiceBox, 'LEFT', -8, 0)
        label:SetText(L['语音聊天'])
        self.VoiceLabel = label

        VoiceBox:SetScript('OnEnable', function()
            label:SetAlpha(1)
        end)
        VoiceBox:SetScript('OnDisable', function()
            label:SetAlpha(0.5)
        end)
        for name, item in pairs(voiceScripts) do
            item.ours = VoiceBox:GetScript(name)
        end
        self.voiceScripts = voiceScripts

        VoiceBox.Instructions:Hide()
        self.blizzardVoiceInstructionsShow = VoiceBox.Instructions.Show
        VoiceBox.Instructions.Show = nop
    end

    local PrivateGroup = CreateFrame('CheckButton', nil, VoiceItemLevelWidget) do
        PrivateGroup:SetSize(22, 22)
        PrivateGroup:SetNormalTexture([[Interface\Buttons\UI-CheckBox-Up]])
        PrivateGroup:SetPushedTexture([[Interface\Buttons\UI-CheckBox-Down]])
        PrivateGroup:SetHighlightTexture([[Interface\Buttons\UI-CheckBox-Highlight]])
        PrivateGroup:SetCheckedTexture([[Interface\Buttons\UI-CheckBox-Check]])
        PrivateGroup:SetDisabledCheckedTexture([[Interface\Buttons\UI-CheckBox-Check-Disabled]])
        PrivateGroup:SetPoint('TOPLEFT', VoiceBox, 'BOTTOMLEFT', -80, 0)
        local text = PrivateGroup:CreateFontString(nil, 'ARTWORK')
        text:SetPoint('LEFT', PrivateGroup, 'RIGHT', 2, 0)
        PrivateGroup:SetFontString(text)
        PrivateGroup:SetNormalFontObject('GameFontHighlightSmall')
        PrivateGroup:SetHighlightFontObject('GameFontNormalSmall')
        PrivateGroup:SetDisabledFontObject('GameFontDisableSmall')
        PrivateGroup:SetText(L['仅好友'])
        UI:Embed(PrivateGroup, 'Tooltip')
        PrivateGroup:SetTooltip(LFG_LIST_PRIVATE_TOOLTIP)
    end
	
	local CrossFactionGroup = CreateFrame('CheckButton', nil, VoiceItemLevelWidget) do
        CrossFactionGroup:SetSize(22, 22)
        CrossFactionGroup:SetNormalTexture([[Interface\Buttons\UI-CheckBox-Up]])
        CrossFactionGroup:SetPushedTexture([[Interface\Buttons\UI-CheckBox-Down]])
        CrossFactionGroup:SetHighlightTexture([[Interface\Buttons\UI-CheckBox-Highlight]])
        CrossFactionGroup:SetCheckedTexture([[Interface\Buttons\UI-CheckBox-Check]])
        CrossFactionGroup:SetDisabledCheckedTexture([[Interface\Buttons\UI-CheckBox-Check-Disabled]])
        CrossFactionGroup:SetPoint('TOPLEFT', VoiceBox, 'BOTTOMLEFT', -2, 0)
        local text = CrossFactionGroup:CreateFontString(nil, 'ARTWORK')
        text:SetPoint('LEFT', CrossFactionGroup, 'RIGHT', 2, 0)
        CrossFactionGroup:SetFontString(text)
        CrossFactionGroup:SetNormalFontObject('GameFontHighlightSmall')
        CrossFactionGroup:SetHighlightFontObject('GameFontNormalSmall')
        CrossFactionGroup:SetDisabledFontObject('GameFontDisableSmall')
		
		local _, localizedFaction = UnitFactionGroup("player");		
        CrossFactionGroup:SetText(LFG_LIST_CROSS_FACTION:format(localizedFaction));
		UI:Embed(CrossFactionGroup, 'Tooltip')
        CrossFactionGroup:SetTooltip(LFG_LIST_CROSS_FACTION_TOOLTIP:format(localizedFaction))
    end
    return VoiceItemLevelWidget, ItemLevel, Score, VoiceBox, PrivateGroup, CrossFactionGroup
end

local function CreateAutoInviteRow(self)
	local AutoInvite = UI:GetClass('CheckBox'):New(self)
    do
        AutoInvite:SetPoint('BOTTOMRIGHT', self, 'TOPLEFT', 20, 4)
        AutoInvite:SetText(L['自动邀请'])
        AutoInvite:SetChecked(not not Profile:GetSetting('AUTO_INVITE_JOIN'))
        AutoInvite:SetScript('OnClick', function()
            Profile:SetSetting('AUTO_INVITE_JOIN', AutoInvite:GetChecked())
            local activityItem = self.ActivityType:GetItem()
            if activityItem then
                Profile:SetActivityAutoInvite(activityItem.text, AutoInvite:GetChecked())
            end
            self:UpdateAutoInviteState()
            if AutoInvite:GetChecked() then
                self:TakeOverNativeAutoAccept()
            end
            ApplicantAuto:UpdateAutoInvite()
        end)
        UI:Embed(AutoInvite, 'Tooltip')
        AutoInvite:SetMotionScriptsWhileDisabled(true)
    end

    local stopAtTooltip = L['团队人数（含已邀请未进的）到设定人数时暂停自动邀请，少于设定人数后自动继续。设成5或更少时不自动转团。']
    local StopAt = UI:GetClass('CheckBox'):New(self)
    do
        StopAt:SetPoint('LEFT', AutoInvite.Text, 'RIGHT', 2, 0)
        StopAt:SetChecked(false)
        StopAt:SetScript('OnClick', function()
            self:OnStopAtClick()
        end)
        UI:Embed(StopAt, 'Tooltip')
        StopAt:SetTooltip(stopAtTooltip)
        StopAt:SetMotionScriptsWhileDisabled(true)
    end

    local StopAtBox = UI:GetClass('InputBox'):New(self)
    do
        StopAtBox:SetPoint('LEFT', StopAt, 'RIGHT', 2, 0)
        StopAtBox:SetSize(38, 20)
        StopAtBox:SetMaxLetters(3)
        StopAtBox:SetJustifyH('CENTER')
        StopAtBox:SetTextInsets(4, 4, 0, 0)
        StopAtBox:SetText(tostring(STOP_AT_DEFAULT))
        StopAtBox:SetCallback('OnTextChanged', function(_, userInput)
            self:OnStopAtTextChanged(userInput)
        end)
        StopAtBox:SetCallback('OnEditFocusLost', function()
            self:CommitStopAt()
        end)
        UI:Embed(StopAtBox, 'Tooltip')
        StopAtBox:SetTooltip(stopAtTooltip)
    end

    local StopAtLabel = CreateFrame('Button', nil, self)
    do
        StopAtLabel:SetPoint('LEFT', StopAtBox, 'RIGHT', 3, 0)
        local text = StopAtLabel:CreateFontString(nil, 'OVERLAY')
        text:SetPoint('LEFT')
        StopAtLabel:SetFontString(text)
        StopAtLabel:SetNormalFontObject('GameFontNormalSmall')
        StopAtLabel:SetHighlightFontObject('GameFontHighlightSmall')
        StopAtLabel:SetDisabledFontObject('GameFontDisableSmall')
        StopAtLabel:SetText(L['人停止'])
        StopAtLabel:SetSize(text:GetStringWidth(), 20)
        StopAtLabel:SetScript('OnClick', function()
            StopAtBox:SetFocus()
        end)
        UI:Embed(StopAtLabel, 'Tooltip')
        StopAtLabel:SetTooltip(stopAtTooltip)
        StopAtLabel:SetMotionScriptsWhileDisabled(true)
    end
    return AutoInvite, StopAt, StopAtBox, StopAtLabel
end

local function CreateSummaryAndButtons(self, CreateWidget, TitleWidget, VoiceItemLevelWidget)
    local SummaryWidget = UI:GetClass('TitleWidget'):New(CreateWidget) do
        SummaryWidget:SetPoint('TOPLEFT', TitleWidget, 'BOTTOMLEFT', 0, -3)
        SummaryWidget:SetPoint('BOTTOMRIGHT', VoiceItemLevelWidget, 'TOPRIGHT', 0, 3)
        SummaryWidget:SetText(L['活动说明'])
        SummaryWidget:SetScript('OnShow', function(SummaryWidget)
            SummaryWidget:SetObject(LFGListFrame.EntryCreation.Description, 10, 10, 15, 10)
            FitDescriptionWidth(LFGListFrame.EntryCreation.Description)
        end)
    end

    local DisbandButton = CreateFrame('Button', nil, self, 'UIPanelButtonTemplate') do
        DisbandButton:SetPoint('BOTTOM', ManagerPanel:GetOwner(), 'BOTTOM', 60, 4)
        DisbandButton:SetSize(120, 22)
        DisbandButton:SetText(L['解散活动'])
        DisbandButton:Disable()
        DisbandButton:SetScript('OnClick', function()
            self:DisbandActivity()
        end)
        MagicButton_OnLoad(DisbandButton)
    end

    local CreateButton = CreateFrame('Button', nil, self, 'UIPanelButtonTemplate') do
        CreateButton:SetPoint('RIGHT', DisbandButton, 'LEFT')
        CreateButton:SetSize(120, 22)
        CreateButton:SetText(L['创建活动'])
        CreateButton:Disable()
        CreateButton:SetScript('OnClick', function(CreateButton)
            self:CreateActivity()
        end)
        MagicButton_OnLoad(CreateButton)
    end
    return DisbandButton, CreateButton
end

local function RegisterTabOrder(self, TitleBox, ItemLevel, Score, VoiceBox)
    local function RememberTabHandlers(box)
        local saved = {
            box = box,
            blizzardScript = box:GetScript('OnTabPressed'),
            blizzardID = box:GetID(),
        }
        self:RegisterInputBox(box)
        saved.ourScript = box:GetScript('OnTabPressed')
        saved.ourID = box:GetID()
        return saved
    end

    local titleTab = RememberTabHandlers(TitleBox)
    local summaryTab = RememberTabHandlers(self.SummaryBox)
    self:RegisterInputBox(ItemLevel)
    self:RegisterInputBox(Score)
    self.tabHandlers = { titleTab, summaryTab, RememberTabHandlers(VoiceBox) }
end

local function RegisterCreateEvents(self)
    self:RegisterEvent('LFG_LIST_ACTIVE_ENTRY_UPDATE')
    self:RegisterEvent('LFG_LIST_AVAILABILITY_UPDATE')
    self:RegisterEvent('LFG_LIST_ENTRY_CREATION_FAILED')
    self:RegisterMessage('MEETINGSTONE_PERMISSION_UPDATE', 'ChooseWidget')
    self:RegisterMessage('MEETINGSTONE_RESTRICTION_CHANGED')
    self:RegisterMessage('MEETINGSTONE_LFG_DATALOCK_RELEASED')

    self:RegisterMessage('MEETINGSTONE_SETTING_CHANGED_packedPvp', 'LFG_LIST_AVAILABILITY_UPDATE')
    self:RegisterEvent('GROUP_ROSTER_UPDATE', 'UpdateAutoInviteState')
    self:RegisterEvent('PLAYER_ENTERING_WORLD', 'UpdateAutoInviteState')
    self:UpdateAutoInviteState()

    self:SetScript('OnShow', self.ChooseWidget)

    hooksecurefunc('LFGListApplicationViewer_OpenEditMode', function()
        if C_LFGList.IsCensoredActiveEntryUnresolved() then
            self:YieldEditToBlizzard()
        end
    end)
end

function CreatePanel:OnInitialize()
    UI:Embed(self, 'Owner', 'Tab', 'Refresh')

    self:SetPoint('TOPLEFT')
    self:SetPoint('BOTTOMLEFT')
    local panelWidth = 193
    self:SetWidth(panelWidth)

	local gameLocale = GetLocale()
	local shortlang
	if gameLocale == "zhTW" then
		shortlang = 'TW'
	else
		shortlang = 'CN'
	end
	
    local line = UI:GetClass('VerticalLine'):New(self) do
        line:SetPoint('TOPLEFT', self, 'TOPRIGHT', -3, 5)
        line:SetPoint('BOTTOMLEFT', self, 'BOTTOMRIGHT', -3, -5)
    end
    local ViewBoardWidget, InfoWidget = CreateViewBoard(self, panelWidth)
    local MemberWidget, MiscWidget = CreateMemberAndMiscWidgets(self, ViewBoardWidget, InfoWidget)

    local CreateWidget, ActivityOptions, ActivityType, KeystoneButton, GeneralPlaystyle = CreateActivityOptions(self, panelWidth)
    local TitleBox, TitleWidget, QuestBanner = CreateTitleArea(self, CreateWidget, ActivityOptions)
    local VoiceItemLevelWidget, ItemLevel, Score, VoiceBox, PrivateGroup, CrossFactionGroup = CreateVoiceItemLevel(self, CreateWidget, panelWidth)
    local AutoInvite, StopAt, StopAtBox, StopAtLabel = CreateAutoInviteRow(self)
    local DisbandButton, CreateButton = CreateSummaryAndButtons(self, CreateWidget, TitleWidget, VoiceItemLevelWidget)

    self.TitleBox = TitleBox
    self.QuestBanner = QuestBanner
    self.blizzardTitleLook = {
        multiLine = TitleBox:IsMultiLine(),
        borders = { TitleBox.Left, TitleBox.Middle, TitleBox.Right },
        bordersShown = { TitleBox.Left:IsShown(), TitleBox.Middle:IsShown(), TitleBox.Right:IsShown() },
        instructionsJustifyV = TitleBox.Instructions:GetJustifyV(),
    }
    self.SummaryBox = LFGListFrame.EntryCreation.Description.EditBox
    self.blizzardBoxLayouts = {
        { box = TitleBox, layout = SnapshotLayout(TitleBox) },
        { box = LFGListFrame.EntryCreation.Description, layout = SnapshotLayout(LFGListFrame.EntryCreation.Description) },
        { box = VoiceBox, layout = SnapshotLayout(VoiceBox) },
    }
    self.VoiceBox = VoiceBox
    self.ItemLevel = ItemLevel
    self.CreateButton = CreateButton
    self.DisbandButton = DisbandButton
    self.ActivityType = ActivityType
    self.KeystoneButton = KeystoneButton
    self.GeneralPlaystyle = GeneralPlaystyle
    self.Score = Score
    self.PrivateGroup = PrivateGroup
    self.CrossFactionGroup = CrossFactionGroup
    self.AutoInvite = AutoInvite
    self.StopAt = StopAt
    self.StopAtBox = StopAtBox
    self.StopAtLabel = StopAtLabel
    self.stopAtEnabled = false
    self.stopAtValue = STOP_AT_DEFAULT
    self.stopAtDirty = nil

    self.ViewBoardWidget = ViewBoardWidget
    self.InfoWidget = InfoWidget
    self.MemberWidget = MemberWidget
    self.MiscWidget = MiscWidget
    self.CreateWidget = CreateWidget

    RegisterTabOrder(self, TitleBox, ItemLevel, Score, VoiceBox)

    RegisterCreateEvents(self)

    self:ReleaseCreationBoxes()
end

function CreatePanel:YieldEditToBlizzard()
    if MainPanel:IsShown() then
        Addon:HideModule('MainPanel')
    end
    self:ReleaseCreationBoxes()
end

function CreatePanel:ReleaseCreationBoxes()
    if self.boxesReleased then
        return
    end
    self.boxesReleased = true
    for _, item in ipairs(self.blizzardBoxLayouts) do
        RestoreLayout(item.box, item.layout)
    end
    self.TitleBox:Show()
    FitDescriptionWidth(LFGListFrame.EntryCreation.Description)
    self:SetTitleMultiLine(false)
    self.VoiceLabel:Hide()
    for name, item in pairs(self.voiceScripts) do
        self.VoiceBox:SetScript(name, item.blizzard)
    end
    self.VoiceBox.Instructions.Show = self.blizzardVoiceInstructionsShow
    self.VoiceBox.Instructions:SetShown(self.VoiceBox:GetText() == '')
    for _, item in ipairs(self.tabHandlers) do
        item.box:SetScript('OnTabPressed', item.blizzardScript)
        item.box:SetID(item.blizzardID)
    end
end

function CreatePanel:ReclaimCreationBoxes()
    if not self.boxesReleased then
        return
    end
    self.boxesReleased = false
    self:SetTitleMultiLine(true)
    self.VoiceLabel:Show()
    for name, item in pairs(self.voiceScripts) do
        self.VoiceBox:SetScript(name, item.ours)
    end
    self.VoiceBox.Instructions:Hide()
    self.VoiceBox.Instructions.Show = nop
    for _, item in ipairs(self.tabHandlers) do
        item.box:SetScript('OnTabPressed', item.ourScript)
        item.box:SetID(item.ourID)
    end
    if LFGListFrame.EntryCreation:IsVisible() and not InCombatLockdown() then
        HideUIPanel(PVEFrame)
    end
end

function CreatePanel:SetTitleMultiLine(enable)
    local box, look = self.TitleBox, self.blizzardTitleLook
    if enable then
        box:SetMultiLine(true)
        for _, region in ipairs(look.borders) do
            region:Hide()
        end
        box.Instructions:SetJustifyV('TOP')
    else
        box:SetMultiLine(look.multiLine)
        for i, region in ipairs(look.borders) do
            region:SetShown(look.bordersShown[i])
        end
        box.Instructions:SetJustifyV(look.instructionsJustifyV)
    end
end

function CreatePanel:UpdateControlState()
    if not self.CreateWidget:IsVisible() then
        return
    end

    local activityItem = self:GetFormActivityItem()
    local quest = self.questCreate

    local isCreated = self:IsActivityCreated()
    local isLeader = IsGroupLeader()
    local enable = activityItem
    local editable = enable and true

    local locked = IsActivityLockedForCustomText and
        IsActivityLockedForCustomText(activityItem and activityItem.categoryId,
            activityItem and activityItem.activityId)
    if locked then
        editable = false
    end

    self.ActivityType:SetEnabled(isLeader and not isCreated)
    self.KeystoneButton:SetEnabled(isLeader and not isCreated)

    self.PrivateGroup:SetEnabled(editable)
		
	self.CrossFactionGroup:SetEnabled(editable)    
	
	if activityItem then
		local activityInfo = C_LFGList.GetActivityInfoTable(activityItem.activityId);
		local categoryId = activityInfo and activityInfo.categoryID;	
	
		if categoryId == 6 or categoryId == 1 or categoryId == 8 then
			self.CrossFactionGroup:SetChecked(true)
			self.CrossFactionGroup:SetEnabled(false)
		end
	end
    self.ItemLevel:SetEnabled(editable)
    self.VoiceBox:SetEnabled(editable)
    self.TitleBox:SetEnabled(editable and not quest)
    self.SummaryBox:SetEnabled(editable)
    if not locked then
        self.VoiceBox.LockButton:Hide()
        self.TitleBox.LockButton:Hide()
        LFGListFrame.EntryCreation.Description.LockButton:Hide()
    end
	local activityId = activityItem and activityItem.activityId
	self.Score:SetEnabled(editable and (IsMythicPlusActivity(activityId) or IsRatedPvpActivity(activityId)) and true or false)

    self.DisbandButton:SetEnabled(isCreated and isLeader)
    local title = self.TitleBox:GetText()
    local titleOK = quest ~= nil or (title:trim() ~= '' and not title:find('\n', 1, true))
    self.CreateButton:SetEnabled(enable and isLeader and titleOK)
    self:UpdateQuestBanner()

    if enable then
        self:UpdateValueRanges(activityItem)
    end

    self.CreateButton:SetText(isCreated and L['更新活动'] or L['创建活动'])
end

function CreatePanel:UpdateValueRanges(activityItem)
    self.ItemLevel:SetMinMaxValues(0, GetPlayerItemLevel())

	if IsMythicPlusActivity(activityItem and activityItem.activityId) then
		self.Score:SetMinMaxValues(0, C_ChallengeMode.GetOverallDungeonScore())
	end
	if IsRatedPvpActivity(activityItem and activityItem.activityId) then
		if activityItem.activityId == 6 then
			self.Score:SetMinMaxValues(0, GetPlayerBracketPvPRating(1))
		end
		if activityItem.activityId == 7 then
			self.Score:SetMinMaxValues(0, GetPlayerBracketPvPRating(2))
		end
		if activityItem.activityId == 19 then
			self.Score:SetMinMaxValues(0, GetPlayerBracketPvPRating(4))
		end
	end

end

function CreatePanel:InitProfile()
    local activityItem = self:GetFormActivityItem()
    if not activityItem then
        return
    end
	local activityInfo = C_LFGList.GetActivityInfoTable(activityItem.activityId);
	local categoryId = activityInfo and activityInfo.categoryID;	
	
	if categoryId ~= 6 and categoryId ~= 1 and categoryId ~= 8 then
		self.CrossFactionGroup:SetChecked(false)
		self.CrossFactionGroup:SetEnabled(true)
	end
	
    local activityId = activityItem.activityId

    local profile, voice = Profile:GetActivityProfile(activityItem.text, activityId)
    self:RestoreAutoInvite(activityItem.text)
    local iLvl, summary, minLvl, pvpRating, honorLevel ,dungeonScore = 0, '', 10, 0, 0 ,0

    if profile then
        iLvl = profile.ItemLevel
        summary = profile.Summary
        pvpRating = profile.PvpRating or 0
		dungeonScore = profile.DungeonScore or 0
    else
        local activityInfo = C_LFGList.GetActivityInfoTable(activityId);
        if activityInfo then
            local suggested = activityInfo.ilvlSuggestion;
            local infoMinLevel = activityInfo.minLevel;

            iLvl = min(suggested, GetPlayerItemLevel())
            minLvl = infoMinLevel == 0 and MIN_PLAYER_LEVEL or infoMinLevel
        end
    end

    self:UpdateValueRanges(activityItem)
    self.ItemLevel:SetText(iLvl)
	if IsMythicPlusActivity(activityItem and activityItem.activityId) then
		self.Score:SetText(dungeonScore)
	end
	if IsRatedPvpActivity(activityItem and activityItem.activityId) then
		self.Score:SetText(pvpRating)
	end
end

function CreatePanel:RestoreAutoInvite(key)
    if self:IsActivityCreated() then
        return
    end
    local enabled = Profile:GetActivityAutoInvite(key)
    if enabled == nil then
        return
    end
    Profile:SetSetting('AUTO_INVITE_JOIN', enabled)
    self.AutoInvite:SetChecked(enabled)
    self:UpdateAutoInviteState()
end

function CreatePanel:UpdateAutoInviteState()
    local isLeader = IsGroupLeader() and true or false
    self.AutoInvite:SetEnabled(isLeader)
    self.AutoInvite:SetTooltip(not isLeader and L['只有队长会自动邀请'] or nil)
    local stopEnabled = isLeader and self.AutoInvite:GetChecked() and true or false
    if not stopEnabled and self.StopAtBox:HasFocus() then
        self.StopAtBox:ClearFocus()
    end
    self.StopAt:SetEnabled(stopEnabled)
    self.StopAtBox:SetEnabled(stopEnabled)
    self.StopAtLabel:SetEnabled(stopEnabled)
    local color = stopEnabled and HIGHLIGHT_FONT_COLOR or GRAY_FONT_COLOR
    self.StopAtBox:SetTextColor(color.r, color.g, color.b)
end

function CreatePanel:GetAutoInviteStopAt()
    if self.stopAtEnabled then
        return self.stopAtValue
    end
end

function CreatePanel:OnStopAtTextChanged(userInput)
    if not userInput then
        return
    end
    self.stopAtDirty = true
    self.StopAt:SetChecked(ParseStopAt(self.StopAtBox:GetText()) ~= nil)
end

function CreatePanel:CommitStopAt()
    if not self.stopAtDirty then
        return
    end
    self.stopAtDirty = nil
    local n = ParseStopAt(self.StopAtBox:GetText())
    self.stopAtEnabled = n ~= nil
    if n then
        self.stopAtValue = n
    end
    self.StopAt:SetChecked(self.stopAtEnabled)
    ApplicantAuto:UpdateAutoInvite()
end

function CreatePanel:OnStopAtClick()
    self.stopAtDirty = nil
    local n = ParseStopAt(self.StopAtBox:GetText())
    if not n then
        self.StopAt:SetChecked(false)
    else
        self.stopAtValue = n
    end
    self.stopAtEnabled = self.StopAt:GetChecked() and true or false
    ApplicantAuto:UpdateAutoInvite()
end

function CreatePanel:ChooseWidget()
    self:UpdateAutoInviteState()
    local isLeader = IsGroupLeader()
    local isCreated = self:IsActivityCreated()
    local showCreate = isLeader or not isCreated

    if self.CreateWidget:IsShown() ~= showCreate then
        self.CreateWidget:SetShown(showCreate)
    end
    if self.ViewBoardWidget:IsShown() ~= (not showCreate) then
        self.ViewBoardWidget:SetShown(not showCreate)
    end
    if not showCreate then
        self.CreateButton:Disable()
        self.DisbandButton:Disable()
    end
end

local function QuestStillListable(quest)
    if not quest or issecretvalue(quest.questID) then
        return false
    end
    local activityID = LFGListUtil_GetQuestCategoryData(quest.questID)
    return not issecretvalue(activityID) and activityID ~= nil and activityID == quest.activityID
end

local function ListingRejectedReason()
    local _, numActiveApplications = C_LFGList.GetNumApplications()
    if issecretvalue(numActiveApplications) then numActiveApplications = 0 end
    if (numActiveApplications or 0) > 0 then
        return L['你还有正在申请的队伍，先取消申请再创建活动。']
    end
    local reason = LFGListUtil_GetActiveQueueMessage(false)
    if reason then
        return reason
    end
    if C_LFGList.HasActiveEntryInfo() then
        return L['活动更新失败，请重试。']
    end
    return L['活动创建失败，请重试。']
end

function CreatePanel:CreateActivity()
    self:ClearInputBoxFocus()

    if not IsGroupLeader() then
        return
    end
    local activityItem = self:GetFormActivityItem()
    if not activityItem then
        return
    end
    local quest = self.questCreate
    if quest and not QuestStillListable(quest) then
        System:Error(L['这个任务现在不能找组（已完成、已放弃或没有找组活动）。'])
        return
    end
	local mScore,pScore = 0,0
	if IsMythicPlusActivity(activityItem and activityItem.activityId) then
		mScore = self.Score:GetNumber()
	end
	
	if IsRatedPvpActivity(activityItem and activityItem.activityId) then
		pScore = self.Score:GetNumber()
	end
	
    local activity = CurrentActivity:FromAddon({
        ActivityID = activityItem.activityId,
        QuestID = quest and quest.questID,

        ItemLevel = self.ItemLevel:GetNumber(),
        GeneralPlaystyle = self.GeneralPlaystyle:GetValue(),
        HonorLevel = 0,
		MythicPlusRating = mScore,
		PvpRating = pScore,
        PrivateGroup = self.PrivateGroup:GetChecked(),
		CrossFactionGroup = not (self.CrossFactionGroup:GetChecked())
    })
    if self:Create(activity, not quest, activityItem.text) then
        local relist = self.pendingRelist
        if not (relist and relist.stage == 'repost') then
            self.CreateButton:Disable()
        end
    else
        System:Error(ListingRejectedReason())
        self:ChooseWidget()
    end
end

local function CrossFactionChanged(listed, wanted)
    if issecretvalue(listed) then
        return false
    end
    return (not listed) ~= (not wanted)
end

local RELIST_REMOVE_TIMEOUT = 8
local RELIST_REPOST_TIMEOUT = 300

function CreatePanel:Create(activity, isSelf, profileKey)
    local entry = C_LFGList.HasActiveEntryInfo() and C_LFGList.GetActiveEntryInfo()
    local autoAccept = false
    local relist
    if entry then
        if not issecretvalue(entry.autoAccept) then
            autoAccept = entry.autoAccept
        end
        if not issecretvalue(entry.questID) then
            activity:SetQuestID(entry.questID)
        end
        if CrossFactionChanged(entry.isCrossFactionListing, activity:GetCrossFactionGroup()) then
            self:BeginRelist(activity, autoAccept)
            return true
        end
    else
        relist = self:GetRelistForRepost(activity)
        if relist then
            autoAccept = relist.autoAccept
            if activity:GetQuestID() == nil then
                activity:SetQuestID(relist.questID)
            end
        end
    end
    if Profile:GetSetting('AUTO_INVITE_JOIN') then
        autoAccept = false
    end
    local handler = entry and C_LFGList.UpdateListing or C_LFGList.CreateListing

    if handler(activity:GetCreateArguments(autoAccept)) then
        if relist then
            self.pendingRelist = nil
        end
        if isSelf then
            Profile:SaveActivityProfile(activity, profileKey)
            Profile:SaveCreateHistory(activity:GetCode())
        end
        self:SendMessage('MEETINGSTONE_CREATING_ACTIVITY', true)
        return true
    else
        return false
    end
end

function CreatePanel:TakeOverNativeAutoAccept()
    if not IsGroupLeader() or InCombatLockdown() or Restriction:IsRestricted() or not C_LFGList.HasActiveEntryInfo() then
        return
    end
    if C_LFGList.IsCensoredActiveEntryUnresolved() or (self.boxesReleased and LFGListFrame.EntryCreation:IsVisible()) then
        return
    end
    local entry = C_LFGList.GetActiveEntryInfo()
    if not entry or issecrettable(entry) or issecretvalue(entry.autoAccept) or entry.autoAccept ~= true then
        return
    end
    local createData = {
        activityIDs = entry.activityIDs,
        questID = entry.questID,
        isAutoAccept = false,
        isCrossFactionListing = entry.isCrossFactionListing,
        isPrivateGroup = entry.privateGroup,
        playstyle = entry.playstyle,
        generalPlaystyle = entry.generalPlaystyle,
        requiredDungeonScore = entry.requiredDungeonScore,
        requiredItemLevel = entry.requiredItemLevel,
        requiredPvpRating = entry.requiredPvpRating,
    }
    for _, v in pairs(createData) do
        if issecretvalue(v) then
            return
        end
    end
    C_LFGList.CopyActiveEntryInfoToCreationFields()
    if C_LFGList.UpdateListing(createData) then
        ApplicantAuto:MarkNativeTakeover()
    end
end

function CreatePanel:BeginRelist(activity, autoAccept)
    System:Log(L['跨阵营设置要重新挂牌才能生效：现在先撤下原活动（申请人会清空），撤下后请再点一次「创建活动」。'])
    self.pendingRelist = {
        stage = 'remove',
        at = GetTime(),
        code = activity:GetCode(),
        questID = activity:GetQuestID(),
        autoAccept = autoAccept,
    }
    C_LFGList.RemoveListing()
end

function CreatePanel:TakeRelistRemoval(created)
    local relist = self.pendingRelist
    if not relist then
        return false
    end
    if created then
        self.pendingRelist = nil
        return false
    end
    if created == false then
        return false
    end
    if relist.stage ~= 'remove' or GetTime() - relist.at > RELIST_REMOVE_TIMEOUT then
        self.pendingRelist = nil
        return false
    end
    relist.stage = 'repost'
    relist.at = GetTime()
    return true
end

function CreatePanel:GetRelistForRepost(activity)
    local relist = self.pendingRelist
    if not relist or relist.stage ~= 'repost' then
        return
    end
    if GetTime() - relist.at > RELIST_REPOST_TIMEOUT or relist.code ~= activity:GetCode() then
        self.pendingRelist = nil
        return
    end
    return relist
end

function CreatePanel:IsActivityCreated()
    return C_LFGList.HasActiveEntryInfo()
end

function CreatePanel:ClearAllContent()
    self.ItemLevel:SetNumber(0)
    self.Score:SetNumber(0)
    self.ActivityType:SetValue(nil)
    self.GeneralPlaystyle:SetValue(nil)
    self.PrivateGroup:SetChecked(false)
    self.CrossFactionGroup:SetChecked(true)
end

function CreatePanel:UpdateActivity()
    if not self.CreateWidget:IsVisible() then
        return
    end

    local activity = CurrentActivity:GetActive()
    if not activity then
        return
    end
    if activity.hadSecret then
        return
    end
    self.ActivityType:SetValue(activity:GetCode())
    self.GeneralPlaystyle:SetValue(activity:GetGeneralPlaystyle())
    self.ItemLevel:SetText(activity:GetItemLevel())
	  
	local score
	if IsRatedPvpActivity(activity:GetActivityID()) then
		score = activity:GetPvpRating()
	else
		score = activity:GetMythicPlusRating() or activity:GetPvpRating()
	end
	self.Score:SetText(score or '')
    self.PrivateGroup:SetChecked(activity:GetPrivateGroup())
	self.CrossFactionGroup:SetChecked(not (activity:GetCrossFactionGroup()))
end

function CreatePanel:UpdateActivityView()
    if not self.ViewBoardWidget:IsVisible() then
        return
    end
    local activity = CurrentActivity:GetActive()
    if not activity then
        return
    end

    self.InfoWidget.Title:SetText(activity:GetName())
    self.InfoWidget.Summary:SetText(activity:GetSummary() or '')
    self.MemberWidget.Member:SetShown(self.MemberWidget.Member:SetMember(activity))
    self.MiscWidget.Voice:SetText(activity:GetVoiceChat())
    self.MiscWidget.ItemLevel:SetText(activity:GetItemLevel())

    local comment = activity:GetComment()
    local raw
    if activity.hadSecret then
        local info = C_LFGList.GetActiveEntryInfo()
        raw = info and info.comment
    end
    if issecretvalue(raw) then
        self.MiscWidget.Comment:SetText(raw)
        self.MiscWidget.commentPlain = nil
    elseif comment and comment ~= '' then
        self.MiscWidget.Comment:SetText(comment)
        self.MiscWidget.commentPlain = comment
    else
        self.MiscWidget.Comment:SetText('')
        self.MiscWidget.commentPlain = nil
    end

    local privateGroup = activity:GetPrivateGroup()
    if not issecretvalue(privateGroup) and privateGroup then
        self.InfoWidget.PrivateGroup:Show()
    else
        self.InfoWidget.PrivateGroup:Hide()
    end
    local atlasName, suffix = nil, ''
    do
		local activityInfo = C_LFGList.GetActivityInfoTable(activity:GetActivityID());
		local categoryID = activityInfo and activityInfo.categoryID;
		local filters = activityInfo and activityInfo.filters;

		local separateRecommended
		if categoryID then
			local categoryInfo = C_LFGList.GetLfgCategoryInfo(categoryID);
			separateRecommended = categoryInfo and categoryInfo.separateRecommended
		end
		
		if separateRecommended and filters and bit.band(filters, Enum.LFGListFilter.Recommended) ~= 0 then
			atlasName = 'groupfinder-background-'..(LFG_LIST_CATEGORY_TEXTURES[categoryID] or 'raids')..'-'..LFG_LIST_PER_EXPANSION_TEXTURES[LFGListUtil_GetCurrentExpansion()]
		elseif separateRecommended and filters and bit.band(filters, Enum.LFGListFilter.NotRecommended) ~= 0 then
			atlasName = 'groupfinder-background-'..(LFG_LIST_CATEGORY_TEXTURES[categoryID] or 'raids')..'-'..LFG_LIST_PER_EXPANSION_TEXTURES[math.max(0,LFGListUtil_GetCurrentExpansion() - 1)]
		else
			atlasName = 'groupfinder-background-'..(LFG_LIST_CATEGORY_TEXTURES[categoryID] or 'questing')
		end

        if filters then
            if bit.band(filters, Enum.LFGListFilter.PvE) ~= 0 then
                suffix = '-pve'
            elseif bit.band(filters, Enum.LFGListFilter.PvP) ~= 0 then
                suffix = '-pvp'
            end
        end
    end

    if atlasName then
        if not self.InfoWidget.Background:SetAtlas(atlasName..suffix, true) then
            self.InfoWidget.Background:SetAtlas(atlasName, true)
        end
    end
end

function CreatePanel:GetCurrentActivity()
    return CurrentActivity:GetActive()
end

function CreatePanel:MEETINGSTONE_RESTRICTION_CHANGED(_, restricted)
    local cached = CurrentActivity:PeekActive()
    if restricted or not (cached and cached.hadSecret) then
        return
    end
    CurrentActivity:InvalidateActive()
    self:UpdateActivity()
    self:UpdateActivityView()
    self:UpdateControlState()
end

function CreatePanel:MEETINGSTONE_LFG_DATALOCK_RELEASED()
    self:MEETINGSTONE_RESTRICTION_CHANGED(nil, false)
end

function CreatePanel:LFG_LIST_AVAILABILITY_UPDATE()
    self:UpdateMenu()
    self:ChooseWidget()
end

function CreatePanel:LFG_LIST_ACTIVE_ENTRY_UPDATE(_, isCreated)
    local relisting = self:TakeRelistRemoval(isCreated)
    if isCreated and self.questCreate then
        self:CancelQuestCreate()
        BrowsePanel:SetQuestSearch(nil)
    end
    if not isCreated and not relisting then
        self:ClearAllContent()
    end
    CurrentActivity:InvalidateActive()
    self:ChooseWidget()
    local blizzardEditing = self.boxesReleased and LFGListFrame.EntryCreation:IsVisible()
    if not relisting and not blizzardEditing and not C_LFGList.IsCensoredActiveEntryUnresolved() then
        C_LFGList.CopyActiveEntryInfoToCreationFields()
    end
    self:UpdateActivity()
    self:UpdateActivityView()
    self:UpdateControlState()
end

function CreatePanel:LFG_LIST_ENTRY_CREATION_FAILED()
    self.pendingRelist = nil
    System:Error(ListingRejectedReason())
    self:UpdateControlState()
end

function CreatePanel:GetFormActivityItem()
    local quest = self.questCreate
    local item = self.ActivityType:GetItem()
    if quest and not (item and item.activityId == quest.activityID) then
        return quest.item
    end
    return item
end

function CreatePanel:OpenQuestCreate(quest)
    if self:IsActivityCreated() then
        System:Error(L['已经挂着活动，先解散再按任务建队。'])
        return false
    end
    if not QuestStillListable(quest) then
        System:Error(L['这个任务现在不能找组（已完成、已放弃或没有找组活动）。'])
        return false
    end
    local questName = quest.questName
    if not questName then
        questName = QuestUtils_GetQuestName(quest.questID)
        if issecretvalue(questName) then
            questName = nil
        end
    end
    questName = questName or ''
    local code = GetActivityCode(quest.activityID)
    self.questCreate = {
        questID = quest.questID,
        activityID = quest.activityID,
        categoryID = quest.categoryID,
        questName = questName,
        item = { activityId = quest.activityID, categoryId = quest.categoryID, text = questName, fullName = questName, value = code },
    }
    C_LFGList.ClearCreationTextFields()
    MainPanel:SelectPanel(ManagerPanel)
    self.selectingQuest = true
    self.ActivityType:SetValue(code)
    self.selectingQuest = nil
    if self.ActivityType:GetValue() ~= code then
        self.ActivityType:SetValue(nil)
        self:InitProfile()
    end
    self:UpdateQuestBanner()
    self:UpdateControlState()
    return true
end

function CreatePanel:CancelQuestCreate()
    if not self.questCreate then
        return
    end
    self.questCreate = nil
    self:UpdateQuestBanner()
    self:UpdateControlState()
end

function CreatePanel:UpdateQuestBanner()
    local quest = self.questCreate
    if quest then
        self.QuestBanner.Text:SetText(format(L['按任务建队：%s'], quest.questName))
    end
    self.QuestBanner:SetShown(quest ~= nil)
    if not self.boxesReleased then
        self.TitleBox:SetShown(not quest)
    end
end

function CreatePanel:UpdateMenu()
    self.ActivityType:SetMenuTable(GetActivitesMenuTable(ACTIVITY_FILTER_CREATE))
    self.GeneralPlaystyle:SetMenuTable(self:GetPlayerStyleMenuTable())
end

function CreatePanel:DisbandActivity()
    if not IsGroupLeader() then
        return
    end
    self.pendingRelist = nil
    C_LFGList.RemoveListing()
end

function CreatePanel:UseOwnedKeystone()
    if self:IsActivityCreated() then
        return
    end
    local activityID = C_LFGList.GetOwnedKeystoneActivityAndGroupAndLevel()
    if issecretvalue(activityID) or not activityID then
        activityID = C_LFGList.GetOwnedKeystoneActivityAndGroupAndLevel(true)
    end
    if issecretvalue(activityID) or type(activityID) ~= 'number' then
        System:Log(L['你身上没有钥石'])
        return
    end
    local value = GetActivityCode(activityID)
    self:SelectActivity(value)
    if self.ActivityType:GetValue() ~= value then
        System:Log(L['活动列表里没有你钥石的副本'])
    end
end

function CreatePanel:SelectActivity(value, summary)
    if not self:IsActivityCreated() then
        self.ActivityType:SetValue(value)
    end
end

function CreatePanel:OpenFor(...)
    MainPanel:SelectPanel(ManagerPanel)
    if not self:IsActivityCreated() then
        self:SelectActivity(...)
    end
end

function CreatePanel:GetPlayerStyleMenuTable()
    local list = {}
    tinsert(list, 1, {
        text = GROUP_FINDER_GENERAL_PLAYSTYLE1,
        value = Enum.LFGEntryGeneralPlaystyle.Learning,
        notClickable = false,
        hasArrow = false,
    })
    tinsert(list, 2, {
        text = GROUP_FINDER_GENERAL_PLAYSTYLE2,
        value = Enum.LFGEntryGeneralPlaystyle.FunRelaxed,
        notClickable = false,
        hasArrow = false,
    })
    tinsert(list, 3, {
        text = GROUP_FINDER_GENERAL_PLAYSTYLE3,
        value = Enum.LFGEntryGeneralPlaystyle.FunSerious,
        notClickable = false,
        hasArrow = false,
    })
    tinsert(list, 4, {
        text = GROUP_FINDER_GENERAL_PLAYSTYLE4,
        value = Enum.LFGEntryGeneralPlaystyle.Expert,
        notClickable = false,
        hasArrow = false,
    })
    return list
end
