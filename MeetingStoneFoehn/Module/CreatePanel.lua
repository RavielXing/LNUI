BuildEnv(...)

CreatePanel = Addon:NewModule(CreateFrame('Frame', nil, ManagerPanel), 'CreatePanel', 'AceEvent-3.0')

-- 版式工具
-- 记下控件现在的父级、锚点和尺寸，交还暴雪时用RestoreLayout照原样放回。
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

-- 顶栏“[N]人停止”的人数：只认2~39，默认39。整个选项不进存档，每次登录/重载都回到没勾、39。
local STOP_AT_MIN, STOP_AT_MAX = 2, 39
local STOP_AT_DEFAULT = STOP_AT_MAX

-- 数字框里的字算不算有效人数：只认纯数字且在2~39里；空、字母、0、1、40、100都无效。无效不钳、不改字，只是不生效。
local function ParseStopAt(text)
    if type(text) ~= 'string' or not text:find('^%d+$') then
        return nil
    end
    local n = tonumber(text)
    if n >= STOP_AT_MIN and n <= STOP_AT_MAX then
        return n
    end
end

-- 说明框换了外框宽度后，里面打字的EditBox和提示字要按新宽度重算（外框宽-18和外框宽）。
-- 只照抄InputScrollFrame_OnLoad里跟宽度有关的两行，别整个调它：它会再建一根滚动条换掉self.ScrollBar，
-- 旧的那根留在原地不再更新。暴雪自己也只在加载时调一次。
local function FitDescriptionWidth(description)
    local width = description:GetWidth()
    description.EditBox:SetWidth(width - 18)
    description.EditBox.Instructions:SetWidth(width)
end

-- 跟说明框同一套边框（InputScrollFrameTemplate那九张图，四边各比框大5）。
-- 标题框是三行高，暴雪给它的单行边框（左中右三段，竖着只有20高）会缩在中间，借用期间换成这个。
-- 图是半透明的黑，底下是widget的浅色底（TitleWidget的Bg）：谁先画，颜色就不一样，浅色底后画会把框里盖成灰的。
-- 所以图直接建在widget自己身上、比Bg高一个子层。放到同层级的另一个框里，两边谁先画客户端不保证。
-- 返回的框只用来定位，本身不画东西。
local function CreateInputBorder(widget)
    local border = CreateFrame('Frame', nil, widget)
    local function Piece(name)
        local texture = widget:CreateTexture(nil, 'BACKGROUND', nil, 1)
        texture:SetTexture([[Interface\Common\Common-Input-Border-]] .. name)
        return texture
    end
    local tl, tr, bl, br = Piece('TL'), Piece('TR'), Piece('BL'), Piece('BR')
    for _, corner in ipairs({ tl, tr, bl, br }) do
        corner:SetSize(8, 8)
    end
    tl:SetPoint('TOPLEFT', border, 'TOPLEFT', -5, 5)
    tr:SetPoint('TOPRIGHT', border, 'TOPRIGHT', 5, 5)
    bl:SetPoint('BOTTOMLEFT', border, 'BOTTOMLEFT', -5, -5)
    br:SetPoint('BOTTOMRIGHT', border, 'BOTTOMRIGHT', 5, -5)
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

-- 建面板
local function CreateViewBoard(self, panelWidth)
    -- 查看板：左边那块只读信息（队伍概况、成员、杂项）。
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
        -- 底下留26给“仅好友和公会可见”那行。
        summary:SetPoint('BOTTOM', 0, 26)
        summary:EnableMouse(true)
        local summaryLabel = summary:CreateFontString(nil, 'OVERLAY', 'GameFontDisableSmallLeft')
        summaryLabel:SetAllPoints(summary)
        summaryLabel:SetJustifyV('TOP')
        summary:SetScript('OnEnter', function(summary)
            -- 受限内容里的说明文字尺寸是secret，不能拿来比较；读不到就不弹提示。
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

-- 查看板下半：成员和杂项两块。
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
        pvpRatingLabel:SetText(L['PvP 等级:'])
        local pvpRatingText = MiscWidget:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightLeft')
        pvpRatingText:SetPoint('LEFT', pvpRatingLabel, 'RIGHT', 3, 0)

        local voiceLabel = MiscWidget:CreateFontString(nil, 'OVERLAY', 'GameFontNormalLeft')
        voiceLabel:SetPoint('BOTTOMLEFT', pvpRatingLabel, 'TOPLEFT', 0, 10)
        voiceLabel:SetText(L['语音聊天:'])
        local voiceText = MiscWidget:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightLeft')
        voiceText:SetPoint('LEFT', voiceLabel, 'RIGHT', 3, 0)

        local itemLevelLabel = MiscWidget:CreateFontString(nil, 'OVERLAY', 'GameFontNormalLeft')
        itemLevelLabel:SetPoint('BOTTOMLEFT', voiceLabel, 'TOPLEFT', 0, 10)
        itemLevelLabel:SetText(L['最低装等:'])
        local itemLevelText = MiscWidget:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightLeft')
        itemLevelText:SetPoint('LEFT', itemLevelLabel, 'RIGHT', 3, 0)
        itemLevelText:SetText('665')

        -- 队伍说明（挂牌时填的那段备注），放在标题和最低装等中间那块空白里。上下都锚死，字多了在框里截掉，悬停看全文。
        -- 锚法跟上面InfoWidget的说明一样。查看板只在不是队长时出（队长看到的是创建表单，说明框里就是它），代码不按权限分。
        local comment = CreateFrame('Frame', nil, MiscWidget)
        comment:SetPoint('TOPLEFT', icon, 'BOTTOMLEFT', 10, -6)
        comment:SetPoint('RIGHT', -10, 0)
        comment:SetPoint('BOTTOM', itemLevelLabel, 'TOP', 0, 8)
        comment:EnableMouse(true)
        local commentText = comment:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmallLeft')
        commentText:SetAllPoints(comment)
        commentText:SetJustifyV('TOP')
        comment:SetScript('OnEnter', function()
            -- 只有读得到的说明才弹；受限时是secret，这里存的是nil。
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
        MiscWidget.PvpRatingLabel = pvpRatingLabel
        MiscWidget.PvpRating = pvpRatingText
    end
    return MemberWidget, MiscWidget
end

local function CreateActivityOptions(self, panelWidth)
    -- 创建表单：队伍属性、标题、简介、语音和装等分数。
    local CreateWidget = CreateFrame('Frame', nil, self) do
        CreateWidget:SetAllPoints(true)
        CreateWidget:Hide()
        CreateWidget:SetScript('OnShow', function()
            -- 借来的控件可能在屏蔽编辑时交还给了暴雪，先拿回来；父级和锚点由下面各块自己的OnShow摆。
            self:ReclaimCreationBoxes()
            self:UpdateActivity()
            self:UpdateControlState()
        end)
        CreateWidget:SetScript('OnHide', function()
            -- 表单收起就放弃任务建队（要再按任务建，回浏览页再点一次）。放在交还前面：退出时要先把标题框放出来。
            self:CancelQuestCreate()
            -- 表单不在屏幕上时把借来的框还给暴雪，不然暴雪自己的创建页会缺名称和说明两个框。
            self:ReleaseCreationBoxes()
        end)
    end

    local ActivityOptions = UI:GetClass('TitleWidget'):New(CreateWidget) do
        ActivityOptions:SetPoint('TOPLEFT')
        ActivityOptions:SetSize(panelWidth, 96)
        ActivityOptions:SetText(L['请选择队伍属性'])
    end

    local ActivityType = UI:GetClass('Dropdown'):New(ActivityOptions) do
        ActivityType:SetPoint('TOP', 0, -30)
        -- 跟着左栏宽（左栏169、框170时两边各多出半像素，照这个比例）。
        ActivityType:SetSize(panelWidth + 1, 26)
        ActivityType:SetDefaultText(L['请选择队伍类型'])
        ActivityType:SetMaxItem(20)
        ActivityType:SetCallback('OnSelectChanged', function(_, item)
            -- 玩家自己换了活动类型就退出任务建队（OpenQuestCreate自己选的那一下不算）。
            if self.questCreate and not self.selectingQuest then
                self:CancelQuestCreate()
            end
            self:InitProfile()
            self:UpdateControlState()
        end)
    end

    -- “用我的钥石”：标题栏右边一个钥石图标，点了按身上的钥石把活动类型选到那个副本（UseOwnedKeystone）。
    -- 只在点的时候选，打开面板、换分类都不自动选。可点不可点跟活动类型下拉一起走（UpdateControlState）。
    local KeystoneButton = CreateFrame('Button', nil, ActivityOptions) do
        KeystoneButton:SetPoint('TOPRIGHT', -3, -2)
        KeystoneButton:SetSize(16, 16)
        -- 图标是“史诗钥石”（物品180653）的图标文件4352494，按12.1.5客户端数据（wago Item表）核过。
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
        -- 选风格不调InitProfile：它会把装等和分数冲回存档值。
        GeneralPlaystyle:SetCallback('OnSelectChanged', function(_, item)
            self:UpdateControlState()
        end)
    end

    -- 手动选“任务”分类的活动建队，挂牌带不上任务，服务端只给5人上限（按任务建队才到40人）。
    -- 放页面顶栏、让开左上角头像圈，跟右边“当前团队”那一行同高：页面顶离窗口顶81，刷新按钮31高、顶在-26，
    -- 行中心就是页面顶往上39.5。显隐见UpdateQuestCapHint。
    local QuestCapHint = CreateWidget:CreateFontString(nil, 'OVERLAY', 'GameFontNormalSmall')
    QuestCapHint:SetPoint('LEFT', CreateWidget, 'TOPLEFT', 48, 39.5)
    QuestCapHint:SetText(L['手动任务建队上限5人'])
    QuestCapHint:Hide()
    return CreateWidget, ActivityOptions, ActivityType, KeystoneButton, GeneralPlaystyle, QuestCapHint
end

local function CreateTitleArea(self, CreateWidget, ActivityOptions)
    -- 标题区三行高（标题最多31个字，一行放十来个），框的边距跟说明区一样。只是显示上折行：
    -- 借来时改成多行框（SetTitleMultiLine），回车照旧只收起焦点，不插换行（暴雪给它挂了OnEnterPressed，多行框挂了它就不自己插换行）。
    local TitleBox = LFGListFrame.EntryCreation.Name
    local TitleWidget = UI:GetClass('TitleWidget'):New(CreateWidget) do
        TitleWidget:SetPoint('TOPLEFT', ActivityOptions, 'BOTTOMLEFT', 0, -3)
        TitleWidget:SetPoint('TOPRIGHT', ActivityOptions, 'BOTTOMRIGHT', 0, -3)
        TitleWidget:SetHeight(94)
        TitleWidget:SetText(L['队伍标题'])
        TitleWidget:SetScript('OnShow', function(TitleWidget)
            TitleWidget:SetObject(TitleBox, 10, 10, 15, 10)
            -- SetObject会把框Show出来，任务模式下要接着藏回去（见UpdateQuestBanner）。
            self:UpdateQuestBanner()
        end)
        -- 边框画在标题区上、跟框同一块地方，不挂在框上：框交还给暴雪时标题区是藏着的，边框不会跟过去。
        local TitleBorder = CreateInputBorder(TitleWidget)
        TitleBorder:SetPoint('TOPLEFT', TitleWidget, 'TOPLEFT', 10, -15 - 15)
        TitleBorder:SetPoint('BOTTOMRIGHT', TitleWidget, 'BOTTOMRIGHT', -10, 10)
        -- 用HookScript追加，别覆盖：暴雪那条脚本管着创建页“完成编辑”按钮能不能点，标题被屏蔽时就靠它认出标题改过了。
        -- 覆盖掉的话，用户在暴雪那页只改标题，按钮会一直是灰的。
        TitleBox:HookScript('OnTextChanged', function()
            self:UpdateControlState()
        end)
    end

    -- 按任务建队时标题区换成任务横幅。任务队伍的标题由服务端按任务给：暴雪自己按任务建队先清空三个输入框
    -- （LFGList.lua的LFGListEntryCreation_CheckAutoCreate），编辑任务队时标题框禁用（LFGListEntryCreation_SetEditMode）；
    -- 标题框是受保护的（securityDisableSetText），插件也写不进任务名，所以任务模式下把框藏起来，这里写明是哪个任务、给个取消。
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
        -- 左栏193：装等/分数框宽100、中线偏右36，右边距10.5，左边标签多出12。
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

    -- 12.1.7起暴雪把语音聊天换成"勾选框+下拉框"，没有文本输入框了：拿不到就不搬，也不碰它的脚本。
    local voiceChatFrame = LFGListFrame.EntryCreation.VoiceChat
    local VoiceBox = voiceChatFrame and voiceChatFrame.EditBox
    if VoiceBox then
        VoiceItemLevelWidget:SetScript('OnShow', function(VoiceItemLevelWidget)
            VoiceBox:ClearAllPoints()
            VoiceBox:SetParent(VoiceItemLevelWidget)
            VoiceBox:SetPoint('TOP', Score, 'BOTTOM', 0, -3)
			-- 跟上面的装等、分数框对齐。
            VoiceBox:SetSize(96, 18)
        end)
        -- 暴雪这几条脚本假定父级是暴雪的VoiceChat（OnTextChanged里直接取self:GetParent().CheckButton），框进了我们面板就报错。
        -- 所以框在我们这边时用我们的，交还时换回暴雪的。别永久换掉：那样暴雪页里语音框打字不会自动勾选，提示字也不再出现。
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

    -- 新版没有文本框，只有"勾选框+语音模式下拉框"：暴雪那两个不用，换成我们自己的下拉框（材质跟活动类型一致）。
    -- 暴雪的页要用这块时把它的控件露回去，回来再藏起来。
    local voiceRow, voiceMode
    if not VoiceBox and voiceChatFrame then
        voiceRow = voiceChatFrame
        local creation = LFGListFrame.EntryCreation
        local function ModeItems()
            local items = {}
            local function add(mode)
                items[#items + 1] = { text = LFGVoiceChatUtil.GetVoiceModeLabel(mode), value = mode }
            end
            add(Enum.LFGEntryVoiceMode.None)
            if C_Discord and C_Discord.IsVoiceEnabled() then
                add(Enum.LFGEntryVoiceMode.Discord)
            end
            add(Enum.LFGEntryVoiceMode.Legacy)
            add(Enum.LFGEntryVoiceMode.Custom)
            return items
        end
        local label = VoiceItemLevelWidget:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
        label:SetText(L['语音'])
        -- 摆放按上面那行算（见PlaceVoiceRow）：左端齐“最低分数”标签的左边，右端齐它的输入框右边，两边合计等长。
        voiceMode = UI:GetClass('Dropdown'):New(VoiceItemLevelWidget) do
            voiceMode:SetPoint('TOPLEFT', VoiceItemLevelWidget, 'TOPLEFT', 60, -53)
            voiceMode:SetSize(100, 22)
            voiceMode:SetMenuTable(ModeItems())
            voiceMode:SetCallback('OnSelectChanged', function(_, item)
                LFGListEntryCreation_SetVoiceMode(creation, item.value)
            end)
        end
        local function PlaceVoiceRow()
            voiceRow:ClearAllPoints()
            voiceRow:SetParent(VoiceItemLevelWidget)
            voiceRow:SetPoint('TOPLEFT', VoiceItemLevelWidget, 'TOPLEFT', 0, -53)
            voiceRow:SetSize(panelWidth, 22)
            if voiceRow.CheckButton then
                voiceRow.CheckButton:Hide()
            end
            if voiceRow.Dropdown then
                voiceRow.Dropdown:Hide()
            end
            -- 上面装等、分数框：左端82.5、宽100，标签贴框左边留5。这一行照它摆，总长看起来一样。
            local BOX_LEFT, GAP = 82.5, 5
            local labelLeft = BOX_LEFT - GAP - (Score.Label:GetStringWidth() or 0)
            label:ClearAllPoints()
            label:SetPoint('LEFT', VoiceItemLevelWidget, 'TOPLEFT', labelLeft, -64)
            local dropLeft = labelLeft + (label:GetStringWidth() or 0) + GAP
            voiceMode:ClearAllPoints()
            voiceMode:SetPoint('TOPLEFT', VoiceItemLevelWidget, 'TOPLEFT', dropLeft, -53)
            voiceMode:SetSize(BOX_LEFT + 100 - dropLeft, 22)
            voiceMode:SetValue(LFGListEntryCreation_GetVoiceMode(creation))
            voiceMode:Show()
            label:Show()
        end
        self.VoiceMode = voiceMode
        function self:PlaceVoiceRow()
            PlaceVoiceRow()
        end
        function self:RestoreVoiceRow()
            voiceMode:Hide()
            label:Hide()
            voiceRow:ClearAllPoints()
            voiceRow:SetParent(LFGListFrame.EntryCreation)
            voiceRow:SetPoint('TOPLEFT', LFGListFrame.EntryCreation.CrossFactionGroup, 'BOTTOMLEFT', 0, -3)
            voiceRow:SetSize(296, 22)
            if voiceRow.CheckButton then
                voiceRow.CheckButton:Show()
            end
            if voiceRow.Dropdown then
                voiceRow.Dropdown:Show()
            end
            if voiceRow.Label then
                voiceRow.Label:Show()
            end
        end
        VoiceItemLevelWidget:SetScript('OnShow', PlaceVoiceRow)
    end

    -- 两个勾选框挂在语音那一行下面：老版贴文本框底边，新版贴整块底边，都没有就往下补21保持原位。
    local anchorBox, anchorY = VoiceBox or voiceRow or Score, (VoiceBox or voiceRow) and 0 or -21
    local privateX, crossX = -80, -2
    if voiceRow and not VoiceBox then
        privateX, crossX = 4, 82
    end

    local PrivateGroup = CreateFrame('CheckButton', nil, VoiceItemLevelWidget) do
        PrivateGroup:SetSize(22, 22)
        PrivateGroup:SetNormalTexture([[Interface\Buttons\UI-CheckBox-Up]])
        PrivateGroup:SetPushedTexture([[Interface\Buttons\UI-CheckBox-Down]])
        PrivateGroup:SetHighlightTexture([[Interface\Buttons\UI-CheckBox-Highlight]])
        PrivateGroup:SetCheckedTexture([[Interface\Buttons\UI-CheckBox-Check]])
        PrivateGroup:SetDisabledCheckedTexture([[Interface\Buttons\UI-CheckBox-Check-Disabled]])
        -- 语音框左边跟着右移12，两个勾选框各往回挪12，留在原位、不拉伸。
        PrivateGroup:SetPoint('TOPLEFT', anchorBox, 'BOTTOMLEFT', privateX, anchorY)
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
        CrossFactionGroup:SetPoint('TOPLEFT', anchorBox, 'BOTTOMLEFT', crossX, anchorY)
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
    return VoiceItemLevelWidget, ItemLevel, Score, VoiceBox, PrivateGroup, CrossFactionGroup, voiceRow
end

-- 顶栏“自动邀请”和“□[N]人停止”那一组。
local function CreateAutoInviteRow(self)
	local AutoInvite = UI:GetClass('CheckBox'):New(self)
    do
        -- 往下让开左上角头像圈一点点，底边留4px，再往下就贴到“请选择队伍属性”那行上了。
        AutoInvite:SetPoint('BOTTOMRIGHT', self, 'TOPLEFT', 17, 4)
        AutoInvite:SetText(L['自动邀请'])
        -- 框左移3后不动，字和后面的停止组再往左2：字离框近2，停止组挂在字右边跟着走。
        AutoInvite.Text:SetPoint('LEFT', AutoInvite, 'RIGHT', 0, 0)
        -- 只回显开关状态，不碰玩家的客户端设置。
        AutoInvite:SetChecked(not not Profile:GetSetting('AUTO_INVITE_JOIN'))
        -- 自动邀请只管有人申请就按空位邀，跟能搜到哪些队伍无关，所以不用动语言筛选那类设置。
        AutoInvite:SetScript('OnClick', function()
            Profile:SetSetting('AUTO_INVITE_JOIN', AutoInvite:GetChecked())
            -- 选着活动类型时顺手记到这类活动名下，下次选同一类活动自动恢复。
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
        -- 不是队长时变灰（见UpdateAutoInviteState），灰着也要能悬停看说明：按钮禁用后默认不发OnEnter/OnLeave。
        UI:Embed(AutoInvite, 'Tooltip')
        AutoInvite:SetMotionScriptsWhileDisabled(true)
    end

    -- “□[N]人停止”：复选框只管开/关、不写字；数字框；“人停止”。
    -- 复选框本身只有20宽，字挂在框外右边，所以整组接在AutoInvite.Text后面，接框的话会压住“自动邀请”四个字。
    -- 整个选项不进存档：状态只在self.stopAtEnabled/stopAtValue（OnInitialize末尾给默认），ApplicantAuto经GetAutoInviteStopAt读。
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

    -- 宽38按三位数排（“100”也放得下），不按2~39做成两位宽。不注册进Tab链（不调RegisterInputBox、不设OnTabPressed），
    -- 按Tab从别的框跳过它；回车走InputBox自己的OnEnterPressed，只收起焦点（失焦时提交），不碰创建/搜索。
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

    -- “人停止”做成按钮：点字聚焦数字框（复选框只切换开/关）。灰/亮跟复选框一起（UpdateAutoInviteState）。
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

-- 说明区，以及底栏的解散、创建两个按钮。
local function CreateSummaryAndButtons(self, CreateWidget, TitleWidget, VoiceItemLevelWidget)
    local SummaryWidget = UI:GetClass('TitleWidget'):New(CreateWidget) do
        SummaryWidget:SetPoint('TOPLEFT', TitleWidget, 'BOTTOMLEFT', 0, -3)
        SummaryWidget:SetPoint('BOTTOMRIGHT', VoiceItemLevelWidget, 'TOPRIGHT', 0, 3)
        SummaryWidget:SetText(L['队伍说明'])
        SummaryWidget:SetScript('OnShow', function(SummaryWidget)
            SummaryWidget:SetObject(LFGListFrame.EntryCreation.Description, 10, 10, 15, 10)
            FitDescriptionWidth(LFGListFrame.EntryCreation.Description)
        end)
        -- 表单收起（切页签、关主窗、交还暴雪）时模板窗口跟着关，没保存的输入一起丢掉。
        SummaryWidget:HookScript('OnHide', function()
            DescriptionTemplates:Hide()
        end)
    end

    -- “模板设置”：说明区标题行最右边一颗深色小按钮，只在创建/编辑表单里（挂在说明区上，跟表单一起显隐）。
    -- 按钮在标题行里（说明框从标题行下面才开始），不压标题字和说明框。
    local TemplateButton = UI:CreatePressButton(SummaryWidget) do
        TemplateButton:SetSize(72, 20)
        TemplateButton:SetPoint('TOPRIGHT', SummaryWidget, 'TOPRIGHT', -4, -2)
        TemplateButton:SetText(L['模板设置'])
        TemplateButton:SetScript('OnClick', function()
            DescriptionTemplates:Toggle()
        end)
    end

    local DisbandButton = CreateFrame('Button', nil, self, 'UIPanelButtonTemplate') do
        DisbandButton:SetPoint('BOTTOM', ManagerPanel:GetOwner(), 'BOTTOM', 60, 4)
        DisbandButton:SetSize(120, 22)
        DisbandButton:SetText(L['撤下队伍'])
        DisbandButton:Disable()
        DisbandButton:SetScript('OnClick', function()
            self:DisbandActivity()
        end)
        MagicButton_OnLoad(DisbandButton)
    end

    local CreateButton = CreateFrame('Button', nil, self, 'UIPanelButtonTemplate') do
        CreateButton:SetPoint('RIGHT', DisbandButton, 'LEFT')
        CreateButton:SetSize(120, 22)
        CreateButton:SetText(L['创建队伍'])
        CreateButton:Disable()
        CreateButton:SetScript('OnClick', function(CreateButton)
            self:CreateActivity()
        end)
        MagicButton_OnLoad(CreateButton)
    end
    return DisbandButton, CreateButton
end

local function RegisterTabOrder(self, TitleBox, ItemLevel, Score, VoiceBox)
    -- RegisterInputBox会把借来的三个框的Tab行为和ID换成我们的，交还给暴雪时要还原，
    -- 所以注册前先存暴雪那套，注册后再存我们这套，取回时重挂。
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

    -- 注册顺序就是Tab顺序，按屏幕从上到下：标题、说明、装等、分数、语音。
    local titleTab = RememberTabHandlers(TitleBox)
    local summaryTab = RememberTabHandlers(self.SummaryBox)
    self:RegisterInputBox(ItemLevel)
    self:RegisterInputBox(Score)
    -- 新版暴雪没有语音文本框，这一档就不注册（Tab直接到下一个）。
    self.tabHandlers = { titleTab, summaryTab, VoiceBox and RememberTabHandlers(VoiceBox) }
end

-- 面板收的事件和消息，以及暴雪编辑模式的后置钩子。
local function RegisterCreateEvents(self)
    self:RegisterEvent('LFG_LIST_ACTIVE_ENTRY_UPDATE')
    self:RegisterEvent('LFG_LIST_AVAILABILITY_UPDATE')
    self:RegisterEvent('LFG_LIST_ENTRY_CREATION_FAILED')
    self:RegisterEvent('LFG_LIST_ENTRY_EXPIRED_TOO_MANY_PLAYERS')
    self:RegisterMessage('MEETINGSTONE_PERMISSION_UPDATE', 'ChooseWidget')
    self:RegisterMessage('MEETINGSTONE_RESTRICTION_CHANGED')
    self:RegisterMessage('MEETINGSTONE_LFG_DATALOCK_RELEASED')

    self:RegisterMessage('MEETINGSTONE_SETTING_CHANGED_packedPvp', 'LFG_LIST_AVAILABILITY_UPDATE')
    -- 队长换人、进出队伍、上下线时，自动邀请勾选框跟着灰/亮。
    self:RegisterEvent('GROUP_ROSTER_UPDATE', 'UpdateAutoInviteState')
    self:RegisterEvent('PLAYER_ENTERING_WORLD', 'UpdateAutoInviteState')
    self:UpdateAutoInviteState()

    self:SetScript('OnShow', self.ChooseWidget)

    -- 自己挂的队标题被屏蔽时，在提示框或暴雪招募页点“编辑”会进暴雪创建页的编辑模式。屏蔽没处理完就把这一趟让给暴雪（其他集合石插件也让路）。
    -- 用后置钩子，不替换暴雪函数；判据就是暴雪创建页自己用的接口。打开窗口那一步的让路在Main.lua的OpenBestWindow钩子里。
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
    -- 左栏193：多出的24从右边申请人列表借（描述−16，@、角色名、职责、职业各−2），列表跟着右移，主面板总宽不变。
    local panelWidth = 193
    self:SetWidth(panelWidth)

    local line = UI:GetClass('VerticalLine'):New(self) do
        line:SetPoint('TOPLEFT', self, 'TOPRIGHT', -3, 5)
        line:SetPoint('BOTTOMLEFT', self, 'BOTTOMRIGHT', -3, -5)
    end
    local ViewBoardWidget, InfoWidget = CreateViewBoard(self, panelWidth)
    local MemberWidget, MiscWidget = CreateMemberAndMiscWidgets(self, ViewBoardWidget, InfoWidget)

    local CreateWidget, ActivityOptions, ActivityType, KeystoneButton, GeneralPlaystyle, QuestCapHint = CreateActivityOptions(self, panelWidth)
    local TitleBox, TitleWidget, QuestBanner = CreateTitleArea(self, CreateWidget, ActivityOptions)
    local VoiceItemLevelWidget, ItemLevel, Score, VoiceBox, PrivateGroup, CrossFactionGroup = CreateVoiceItemLevel(self, CreateWidget, panelWidth)
    local AutoInvite, StopAt, StopAtBox, StopAtLabel = CreateAutoInviteRow(self)
    local DisbandButton, CreateButton = CreateSummaryAndButtons(self, CreateWidget, TitleWidget, VoiceItemLevelWidget)

    self.TitleBox = TitleBox
    self.QuestBanner = QuestBanner
    -- 标题框在暴雪页上的显示属性（单行、单行边框、提示字竖着居中），交还时照这个改回去。
    self.blizzardTitleLook = {
        multiLine = TitleBox:IsMultiLine(),
        borders = { TitleBox.Left, TitleBox.Middle, TitleBox.Right },
        bordersShown = { TitleBox.Left:IsShown(), TitleBox.Middle:IsShown(), TitleBox.Right:IsShown() },
        instructionsJustifyV = TitleBox.Instructions:GetJustifyV(),
    }
    self.SummaryBox = LFGListFrame.EntryCreation.Description.EditBox
    -- 借来的三个暴雪输入框（标题、说明、语音）的原样。这时它们还没挪进我们面板（挪是在各块的OnShow里），
    -- 只在这里记一次，之后每次交还都照这个放回。
    self.blizzardBoxLayouts = {
        { box = TitleBox, layout = SnapshotLayout(TitleBox) },
        { box = LFGListFrame.EntryCreation.Description, layout = SnapshotLayout(LFGListFrame.EntryCreation.Description) },
    }
    if VoiceBox then
        self.blizzardBoxLayouts[#self.blizzardBoxLayouts + 1] = { box = VoiceBox, layout = SnapshotLayout(VoiceBox) }
    end
    self.VoiceBox = VoiceBox
    self.ItemLevel = ItemLevel
    self.CreateButton = CreateButton
    self.DisbandButton = DisbandButton
    self.ActivityType = ActivityType
    self.QuestCapHint = QuestCapHint
    self.KeystoneButton = KeystoneButton
    self.GeneralPlaystyle = GeneralPlaystyle
    self.Score = Score
    self.PrivateGroup = PrivateGroup
    self.CrossFactionGroup = CrossFactionGroup
    self.AutoInvite = AutoInvite
    self.StopAt = StopAt
    self.StopAtBox = StopAtBox
    self.StopAtLabel = StopAtLabel
    -- 停止人数的运行期状态（不进存档）：没勾、39。stopAtDirty＝这次聚焦以后玩家改过字，失焦时才按字定勾选。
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

    -- 起始状态就是“已交还”：三个框还在暴雪创建页里。不在这里交还一次的话，第一次显示表单前暴雪页上是我们这套
    -- （多一个“语音聊天”标签压在暴雪的标签上、Tab走我们的、语音提示字不出），而且第一次显示时ReclaimCreationBoxes会当成没交还过直接返回。
    self:ReleaseCreationBoxes()
end

-- 借用暴雪控件
-- 屏蔽编辑那一趟：收起集合石面板，把借来的输入框还给暴雪创建页，让暴雪那页完整可用。
-- 先收面板再还控件：面板开着时还控件，我们的创建表单就空了。
function CreatePanel:YieldEditToBlizzard()
    if MainPanel:IsShown() then
        Addon:HideModule('MainPanel')
    end
    self:ReleaseCreationBoxes()
end

-- 三个输入框放回暴雪创建页原位，语音框上我们挂的标签藏起来（它是语音框的子对象，不藏会跟进暴雪页、压在暴雪的标签上）。
-- 跟ReclaimCreationBoxes成对；已经交还过就不再动，重复调不会把控件搬丢。
function CreatePanel:ReleaseCreationBoxes()
    if self.boxesReleased then
        return
    end
    self.boxesReleased = true
    for _, item in ipairs(self.blizzardBoxLayouts) do
        RestoreLayout(item.box, item.layout)
    end
    -- 任务模式下标题框是藏着的（UpdateQuestBanner），暴雪页上要有它。
    self.TitleBox:Show()
    -- 说明框里EditBox的宽度在我们面板里按窄框重算过，放回暴雪页不重算的话，字会在一半宽处折行。
    FitDescriptionWidth(LFGListFrame.EntryCreation.Description)
    self:SetTitleMultiLine(false)
    if self.RestoreVoiceRow then
        self:RestoreVoiceRow()
    end
    if self.VoiceBox then
        self.VoiceLabel:Hide()
        -- 语音框的脚本和提示字也换回暴雪的。暴雪靠OnTextChanged里的SetShown显隐提示字（不走Show），
        -- 光恢复Show不够，这里按当前文字显隐一次。
        for name, item in pairs(self.voiceScripts) do
            self.VoiceBox:SetScript(name, item.blizzard)
        end
        self.VoiceBox.Instructions.Show = self.blizzardVoiceInstructionsShow
        self.VoiceBox.Instructions:SetShown(self.VoiceBox:GetText() == '')
    end
    -- Tab行为和序号也换回暴雪那套，不然在暴雪页里按Tab会跳到我们藏着的输入框上。
    for _, item in ipairs(self.tabHandlers) do
        if item then
            item.box:SetScript('OnTabPressed', item.blizzardScript)
            item.box:SetID(item.blizzardID)
        end
    end
end

-- 只还原交还时换掉的东西，父级和锚点由TitleWidget:SetObject等各块的OnShow照旧摆。没交还过就什么都不做。
-- 暴雪那页还开着（屏蔽没改完就点开了集合石）就把它收起：控件只有一份，留着那页就是一张缺标题框的表。
function CreatePanel:ReclaimCreationBoxes()
    if not self.boxesReleased then
        return
    end
    self.boxesReleased = false
    self:SetTitleMultiLine(true)
    if self.PlaceVoiceRow then
        self:PlaceVoiceRow()
    end
    if self.VoiceBox then
        self.VoiceLabel:Show()
        for name, item in pairs(self.voiceScripts) do
            self.VoiceBox:SetScript(name, item.ours)
        end
        self.VoiceBox.Instructions:Hide()
        self.VoiceBox.Instructions.Show = nop
    end
    -- 控件回到我们面板，Tab行为和序号换回我们这套（库那边的登记还在，不用重新注册）。
    for _, item in ipairs(self.tabHandlers) do
        if item then
            item.box:SetScript('OnTabPressed', item.ourScript)
            item.box:SetID(item.ourID)
        end
    end
    -- 战斗中插件不能收UI面板（HideUIPanel会拦下并提示“插件阻止了界面操作”），这时让暴雪那页留着。
    if LFGListFrame.EntryCreation:IsVisible() and not InCombatLockdown() then
        HideUIPanel(PVEFrame)
    end
end

-- 标题框在我们面板里是三行显示：多行、藏掉暴雪的单行边框（换成标题区上那个）、提示字靠上。
-- 交还时三样都按blizzardTitleLook改回去，暴雪页上还是原来的单行框。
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

-- 控件状态
function CreatePanel:UpdateControlState()
    if not self.CreateWidget:IsVisible() then
        return
    end

    local activityItem = self:GetFormActivityItem()
    local quest = self.questCreate

    local isCreated = self:IsActivityCreated()
    local isLeader = IsGroupLeader()
    local enable = activityItem
    -- 下面要传给SetEnabled，取真假就行，别把菜单项表本身传进去。
    local editable = enable and true

    -- 暴雪给这三个框挂的LFGEditBoxMixin会顺着父级链读selectedCategory等字段判“自定义文字锁”，借进我们面板后读不到，
    -- 就判成锁着：框被禁用、还冒出挂锁按钮，跟我们随后的启用对不上。所以这里按真活动自己算一次（未绑安全令的号才会真锁）。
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
	
	-- 任务、战场、自定义不能跨阵营：勾上“仅限本阵营”并禁用。
	if activityItem then
		local activityInfo = C_LFGList.GetActivityInfoTable(activityItem.activityId);
		local categoryId = activityInfo and activityInfo.categoryID;	
	
		if categoryId == 6 or categoryId == 1 or categoryId == 8 then
			self.CrossFactionGroup:SetChecked(true)
			self.CrossFactionGroup:SetEnabled(false)
		end
	end
    self.ItemLevel:SetEnabled(editable)
    if self.VoiceBox then
        self.VoiceBox:SetEnabled(editable)
    end
    self.TitleBox:SetEnabled(editable and not quest)
    self.SummaryBox:SetEnabled(editable)
    -- 没锁着就把三个挂锁按钮藏掉：暴雪平时就藏着，借进我们面板后判据失灵会把它们显示出来；真锁着时留着，那是暴雪的原意。
    -- 说明框的挂锁按钮不在SummaryBox（裸EditBox）上，而在外层滚动框Description上（LFGList.xml）。
    if not locked then
        if self.VoiceBox then
            self.VoiceBox.LockButton:Hide()
        end
        self.TitleBox.LockButton:Hide()
        LFGListFrame.EntryCreation.Description.LockButton:Hide()
    end
	-- 只有大秘境和评级PvP会读这个框（CreateActivity），别的活动填了也不生效。
	local activityId = activityItem and activityItem.activityId
	self.Score:SetEnabled(editable and (IsMythicPlusActivity(activityId) or IsRatedPvpActivity(activityId)) and true or false)

    self.DisbandButton:SetEnabled(isCreated and isLeader)
    -- 多行框粘贴时可能带进换行，标题里有换行就不让创建（插件改不了这个框的字，只能让玩家自己删）。
    -- 任务模式不看标题：任务队伍的标题由服务端按任务给，框是清空藏着的。
    local title = self.TitleBox:GetText()
    local titleOK = quest ~= nil or (title:trim() ~= '' and not title:find('\n', 1, true))
    self.CreateButton:SetEnabled(enable and isLeader and titleOK)
    self:UpdateQuestBanner()

    if enable then
        self:UpdateValueRanges(activityItem)
    end

    self.CreateButton:SetText(isCreated and L['更新队伍'] or L['创建队伍'])
    self:UpdateQuestCapHint(isCreated)
end

-- 手动选“任务”分类的活动、又不是按任务建队：这条路只有5人上限。
-- 挂着的是带任务的牌就不出：那份上限是40人，这句说的是手动建队这条路。
function CreatePanel:UpdateQuestCapHint(isCreated)
    local item = self.ActivityType:GetItem()
    local show = item and not self.questCreate
    if show then
        local info = GetActivityInfo(item.activityId)
        show = info and not issecretvalue(info.categoryID) and info.categoryID == 1
    end
    if show and isCreated then
        local activity = CurrentActivity:GetActive()
        -- 受限里这份挂牌读不全（hadSecret）：questID清成nil不代表它不是任务挂牌，宁可不提示
        show = activity ~= nil and not activity.hadSecret and activity:GetQuestID() == nil
    end
    self.QuestCapHint:SetShown(show and true or false)
end

-- 必须先设上下限再填存档值：框越界会把值收回上限，反过来的话新活动的分数会按上一个活动的上限截断
-- （大秘境分0时切到3v3，存的1800变0），还会被存回活动存档。
function CreatePanel:UpdateValueRanges(activityItem)
    self.ItemLevel:SetMinMaxValues(0, GetPlayerItemLevel(IsUseHonorLevel(activityItem and activityItem.activityId)))

	if IsMythicPlusActivity(activityItem and activityItem.activityId) then
		self.Score:SetMinMaxValues(0, C_ChallengeMode.GetOverallDungeonScore())
	end
	-- 某一档没数据时GetPersonalRatedInfo返回nil，直接塞给SetMinMaxValues会报错，走API.lua按0算的那个。
	if IsRatedPvpActivity(activityItem and activityItem.activityId) then
		if activityItem.activityId == 6 then
			self.Score:SetMinMaxValues(0, GetPlayerBracketPvPRating(1))
		end
		if activityItem.activityId == 7 then
			self.Score:SetMinMaxValues(0, GetPlayerBracketPvPRating(2))
		end
		if activityItem.activityId == 19 then -- 评级战场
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
		-- 除了任务、战场、自定义，默认跨阵营。
		self.CrossFactionGroup:SetChecked(false)
		self.CrossFactionGroup:SetEnabled(true)
	end
	
    local activityId = activityItem.activityId

    local profile = Profile:GetActivityProfile(activityItem.text, activityId)
    self:RestoreAutoInvite(activityItem.text)
    local iLvl, pvpRating, dungeonScore = 0, 0, 0

    if profile then
        iLvl = profile.ItemLevel
        pvpRating = profile.PvpRating or 0
		dungeonScore = profile.DungeonScore or 0
    else
        local activityInfo = C_LFGList.GetActivityInfoTable(activityId);
        -- 只赋值，别加local：会遮住外面的同名变量，下面min()拿到nil就报错。
        if activityInfo then
            local suggested = activityInfo.ilvlSuggestion;

            iLvl = min(suggested, GetPlayerItemLevel(IsUseHonorLevel(activityId)))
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

-- 选活动类型时恢复这类活动上次的自动邀请开关。已经挂着牌就不动：挂牌期间UpdateActivity会把下拉框设回当前活动
-- （也会走到InitProfile），那时改开关等于把用户挂牌后手动关掉的自动邀请又打开。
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

-- 自动邀请只认队长（IsGroupLeader，单人挂牌也算），助理、队员勾着也不邀。不是队长时勾选框保持原值、变灰，
-- 悬停说明原因；当回队长就恢复可点。只动控件，不改AUTO_INVITE_JOIN和按活动记的开关。
-- 团队助理的手动邀请/拒绝按钮跟这个无关，照旧按CanManageApplicants给。
-- “[N]人停止”跟着自动邀请：自动邀请没勾或不是队长时复选框、数字框、“人停止”一起变灰，勾选和数字照留。
function CreatePanel:UpdateAutoInviteState()
    local isLeader = IsGroupLeader() and true or false
    self.AutoInvite:SetEnabled(isLeader)
    self.AutoInvite:SetTooltip(not isLeader and L['只有队长会自动邀请'] or nil)
    local stopEnabled = isLeader and self.AutoInvite:GetChecked() and true or false
    -- 正在输入时变灰：先收起焦点（照常提交一次），不然禁用的框还拿着键盘。
    if not stopEnabled and self.StopAtBox:HasFocus() then
        self.StopAtBox:ClearFocus()
    end
    self.StopAt:SetEnabled(stopEnabled)
    self.StopAtBox:SetEnabled(stopEnabled)
    self.StopAtLabel:SetEnabled(stopEnabled)
    -- InputBox只在框是空的时候换灰字（见它的OnDisable），有数字时字色在这里跟着灰/亮。
    local color = stopEnabled and HIGHLIGHT_FONT_COLOR or GRAY_FONT_COLOR
    self.StopAtBox:SetTextColor(color.r, color.g, color.b)
end

-- 生效的停止人数：勾着且数字有效时返回N，否则nil（不封顶）。只认提交过的值，正在输入的字不算（见CommitStopAt）。
function CreatePanel:GetAutoInviteStopAt()
    if self.stopAtEnabled then
        return self.stopAtValue
    end
end

-- 输入过程中只跟着字改勾选（有效就勾、无效就取消），不改生效值、不重算自动邀请：输入35时先按的3不该先生效。
-- 没勾也能输入。程序自己SetText（userInput为假）不算玩家改字。
function CreatePanel:OnStopAtTextChanged(userInput)
    if not userInput then
        return
    end
    self.stopAtDirty = true
    self.StopAt:SetChecked(ParseStopAt(self.StopAtBox:GetText()) ~= nil)
end

-- 回车/失焦时提交：这次聚焦后改过字才按字定生效（有效就勾上并封顶，无效就取消、解除封顶，字照留），然后重算一次自动邀请。
-- 没改过字（只是点进去又出来）不动：手动取消勾选后点一下框，不会因为字有效又勾回来。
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

-- 手动点复选框：数字有效才能勾上，无效时点了也弹回没勾、不生效。手动的这一下算数，盖过还没提交的字。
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

    -- 只在状态真变了才动：队伍有人进出都会跑到这里，多隐藏一下会把标题输入框的键盘焦点和输入法一起顶掉。
    if self.CreateWidget:IsShown() ~= showCreate then
        self.CreateWidget:SetShown(showCreate)
    end
    if self.ViewBoardWidget:IsShown() ~= (not showCreate) then
        self.ViewBoardWidget:SetShown(not showCreate)
    end
    -- 两个按钮挂在面板上不随表单隐藏，而UpdateControlState只在表单可见时才跑。
    -- 不在这里置灰的话，失去队长后它们会停在当队长时的样子（“更新队伍”还能点）。
    if not showCreate then
        self.CreateButton:Disable()
        self.DisbandButton:Disable()
    end
end

-- 挂牌
-- 任务还能不能按任务挂：跟暴雪找组同一个判据（LFGListUtil_GetQuestCategoryData：任务名查得到、有找组活动），
-- 而且映射到的还是当初那个活动。读到secret也不算（不比较）。
local function QuestStillListable(quest)
    if not quest or issecretvalue(quest.questID) then
        return false
    end
    local activityID = LFGListUtil_GetQuestCategoryData(quest.questID)
    return not issecretvalue(activityID) and activityID ~= nil and activityID == quest.activityID
end

-- CreateListing/UpdateListing当场返回假时暴雪不给原因。常见三种：身上还有活跃申请、在随机/PvP队列里、
-- 或者更新时服务端拒绝。申请这条GetActiveQueueMessage不管，得自己看GetNumApplications的第二个返回值；
-- 队列那条用暴雪现成文案；都说不出才用我们的通用文案。
local function ListingRejectedReason()
    local _, numActiveApplications = C_LFGList.GetNumApplications()
    if issecretvalue(numActiveApplications) then numActiveApplications = 0 end
    if (numActiveApplications or 0) > 0 then
        return L['你还有正在申请的队伍，先取消申请再创建队伍。']
    end
    local reason = LFGListUtil_GetActiveQueueMessage(false)
    if reason then
        return reason
    end
    if C_LFGList.HasActiveEntryInfo() then
        return L['队伍更新失败，请重试。']
    end
    return L['队伍创建失败，请重试。']
end

function CreatePanel:CreateActivity()
    self:ClearInputBoxFocus()

    -- 只有队长能挂牌和改挂牌；按钮该灰没灰时点下去，就是以队员身份调UpdateListing。
    if not IsGroupLeader() then
        return
    end
    local activityItem = self:GetFormActivityItem()
    -- 没选活动时按钮本该是灰的（UpdateControlState管），该灰没灰时点下去，下面就会对nil取下标。
    if not activityItem then
        return
    end
    -- 任务建队：任务交了、放弃了或映射变了就说清楚，不把任务丢掉当普通队挂出去；任务模式留着，玩家自己取消。
    local quest = self.questCreate
    if quest and not QuestStillListable(quest) then
        System:Error(L['这个任务现在不能找组（已完成、已放弃或没有对应的队伍类型）。'])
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
    if self:ConvertBeforeQuestListing(activity) then
        return
    end
    -- 任务队伍、下拉框里没有的活动不记活动存档和创建历史：键在下拉框里选不到，只会在存档里越攒越多。
    if self:Create(activity, not quest and activityItem ~= self.listedItem, activityItem.text) then
        -- 重挂时撤下若在这次点击里就被确认（stage已到repost），撤牌事件里已经刷新过按钮，
        -- 这里再置灰就把按钮锁死，用户点不了第二次（事件同步派发时一定如此）。
        local relist = self.pendingRelist
        if not (relist and relist.stage == 'repost') then
            self.CreateButton:Disable()
        end
    else
        System:Error(ListingRejectedReason())
        self:ChooseWidget()
    end
end

-- 还没挂牌、小队已经满5人，又要挂带任务的活动（挂牌带questID、上限大于5）：挂上去服务端立刻按“人数到上限”撤牌
-- （暴雪自己的创建页也拦不住这种）。这次点击只转团、不挂，转好了再点一次“创建队伍”；转不了（战斗中、任务同步、
-- 官方不允许、受限）就说清楚，同样不挂。返回真＝这次不挂。已经挂着牌（更新队伍）、团队、不满5人都不管。
function CreatePanel:ConvertBeforeQuestListing(activity)
    if C_LFGList.HasActiveEntryInfo() or IsInRaid(LE_PARTY_CATEGORY_HOME)
        or ApplicantPanel:GroupSize() < MAX_PARTY_MEMBERS + 1 or not ApplicantAuto:IsBigQuestListing(activity) then
        return false
    end
    if ApplicantAuto:PartyConvertible(false) then
        C_PartyInfo.ConvertToRaid()
        System:Log(L['小队已满5人，任务队伍要转成团队才能挂:已转为团队，转好后再点一次「创建队伍」。'])
    else
        System:Error(L['小队已满5人，任务队伍要先转为团队才能挂（战斗中、任务同步时转不了）。'])
    end
    return true
end

-- 跨阵营开关变了UpdateListing改不动：服务端按阵营分桶存挂牌，暴雪编辑模式遇到这种情况也是撤下重挂。
-- 当前挂牌那一项是secret就按没变算，secret不能拿来比较。
local function CrossFactionChanged(listed, wanted)
    if issecretvalue(listed) then
        return false
    end
    return (not listed) ~= (not wanted)
end

-- 跨阵营重挂的撤下发出后，这么多秒内没等到“挂牌已撤下”事件，就当撤下没成（被拒或事件丢了），记录作废。
local RELIST_REMOVE_TIMEOUT = 8
-- 撤下确认后，这么多秒内用户没再点“创建队伍”，就不再把旧挂牌的任务和自动接受带到新挂牌上。
local RELIST_REPOST_TIMEOUT = 300

-- profileKey必须跟读存档时用的键一致（InitProfile读的是activityItem.text），传GetName()在分类113和1574号活动上对不上。
-- 只有CreateActivity（一次点击）会调Create，跨阵营重挂的撤下（BeginRelist）才能放在这里；
-- 以后有非点击的路要调Create，得先把重挂那段挪开。
function CreatePanel:Create(activity, isSelf, profileKey)
    local entry = C_LFGList.HasActiveEntryInfo() and C_LFGList.GetActiveEntryInfo()
    local autoAccept = false
    local relist
    if entry then
        -- 任务和自动接受跟着当前挂牌走（暴雪编辑模式也从当前挂牌读回这两项），是secret就不带。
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
            -- 认“还是这个活动”只比code（activityID/customID），不比任务：撤下后用户若在暴雪界面给同一活动换了任务再回来点创建，
            -- 旧任务会盖上去。正常两次点击之间碰不到：走暴雪界面建队会收到“新建成功”事件，记录在那里就清掉了。
            autoAccept = relist.autoAccept
            -- 表单自己带了任务（按任务建队）就以表单为准。
            if activity:GetQuestID() == nil then
                activity:SetQuestID(relist.questID)
            end
        end
    end
    -- 集合石自动邀请开着就不让暴雪“自动接受”一起拉人（见ApplicantAuto:UpdateAutoInvite里自动接受那段）。
    -- 重挂的撤下在上面已经返回，记录里的autoAccept留着，等用户再点创建时走到这里同样关掉。
    if Profile:GetSetting('AUTO_INVITE_JOIN') then
        autoAccept = false
    end
    local handler = entry and C_LFGList.UpdateListing or C_LFGList.CreateListing

    -- 语音模式（无/旧版/Discord/自定义）在暴雪创建页那套状态里，我们自己的下拉框调的也是它；
    -- 不显式带上，服务端按默认“无”处理，选了语音也等于没选。
    local args = activity:GetCreateArguments(autoAccept)
    if LFGListEntryCreation_GetVoiceMode then
        args.voiceMode = LFGListEntryCreation_GetVoiceMode(LFGListFrame.EntryCreation)
    end

    if handler(args) then
        -- 挂上以后把自己的语音提供方切到跟挂牌一致，跟暴雪创建页一样。
        if args.voiceMode and LFGVoiceChatUtil and LFGVoiceChatUtil.UpdateLeaderVoiceProvider then
            LFGVoiceChatUtil.UpdateLeaderVoiceProvider(args.voiceMode)
        end
        -- 挂上了才清记录：当场被拒（handler返回假）时，用户重试还能带上任务和自动接受。
        -- 服务端事后回报的失败（LFG_LIST_ENTRY_CREATION_FAILED）由那边清掉，免得反复带同一份旧任务。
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

-- 勾上“自动邀请”时，当前挂牌开着暴雪“自动接受”就在这次点击里关掉，由集合石来邀。
-- 照暴雪自己的开关（LFGList.lua LFGListUtil_SetAutoAccept）：先把挂牌抄回创建输入框，再原样UpdateListing只改这一项。
-- 改挂牌是受限操作，只在点击里做；不是队长、战斗中、受限、字段读不到、屏蔽标题没处理完、
-- 用户正在暴雪创建页改字（抄回会冲掉）时都不动，ApplicantAuto会提示用户点“更新队伍”。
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
        voiceMode = entry.voiceMode,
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

-- 跨阵营重挂
-- 跨阵营重挂第一步：提示后撤下当前挂牌（会清空申请人），任务和自动接受记下留给新挂牌，等用户再点一次“创建队伍”。
-- 不能在这次点击里接着CreateListing：同一次点击里第二个受限的队伍变更会被拒（暴雪编辑模式能连做，是因为跑在安全代码里）。
-- 记录分两段，各有时限：remove是撤下已发出、等事件确认，repost是已确认、等用户再点创建。code用来认活动没换，换了就不带任务。
function CreatePanel:BeginRelist(activity, autoAccept)
    System:Log(L['跨阵营设置要重新挂牌才能生效:现在先撤下原队伍（申请人会清空），撤下后请再点一次「创建队伍」。'])
    self.pendingRelist = {
        stage = 'remove',
        at = GetTime(),
        code = activity:GetCode(),
        questID = activity:GetQuestID(),
        autoAccept = autoAccept,
    }
    C_LFGList.RemoveListing()
end

-- 判断这次挂牌事件是不是重挂自己发的那次撤下，只认一次、只认时限内的。created为nil是挂牌被撤下（暴雪LFGListFrame_UpdateFrame也这么认），
-- true是新建成功，false是普通更新或屏蔽通知。用事件参数认，别回查HasActiveEntryInfo：
-- 回查拿到的是派发时的快照，不一定已经没挂牌。
function CreatePanel:TakeRelistRemoval(created)
    local relist = self.pendingRelist
    if not relist then
        return false
    end
    if created then
        -- 新挂牌建好了（不管走哪条路），记录用完。
        self.pendingRelist = nil
        return false
    end
    if created == false then
        return false
    end
    if relist.stage ~= 'remove' or GetTime() - relist.at > RELIST_REMOVE_TIMEOUT then
        -- 早确认过了或已超时：这次撤下不是我们那次（到期、解散、被撤），记录作废，照常处理。
        self.pendingRelist = nil
        return false
    end
    relist.stage = 'repost'
    relist.at = GetTime()
    return true
end

-- 撤下已确认、没超时、活动还是同一个，才把记下的任务和自动接受交给这次创建；不满足就作废。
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

-- 当前活动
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
    -- 受限期间建的对象字段被清成了0或nil，回填进表单再点“更新队伍”就会把装等和分数要求发成0。
    -- 所以表单留空（按钮跟着灰），离开受限时MEETINGSTONE_RESTRICTION_CHANGED会按真实数据补一次。
    if activity.hadSecret then
        return
    end
    local code = activity:GetCode()
    self.ActivityType:SetValue(code)
    self.listedItem = nil
    if self.ActivityType:GetValue() ~= code then
        -- 挂着的活动下拉框里没有（暴雪界面挂的、按任务挂的）：别留着上一次选的，更新时会把挂牌改成那个；按挂牌自己拼一项顶上。
        self.ActivityType:SetValue(nil)
        local name = activity:GetName()
        local info = GetActivityInfo(activity:GetActivityID())
        self.listedItem = {
            activityId = activity:GetActivityID(), categoryId = info and info.categoryID,
            text = name, fullName = name, value = code,
        }
        self.ActivityType:SetText(name)
    end
    local playstyle = activity:GetGeneralPlaystyle()
    self.GeneralPlaystyle:SetValue(playstyle)
    if self.GeneralPlaystyle:GetValue() ~= playstyle then
        self.GeneralPlaystyle:SetValue(nil)
    end
    self:FillVoiceMode()
    self.ItemLevel:SetText(activity:GetItemLevel())
	  
	-- 大秘境分数0也是真值，写成a or b的话PvP挂牌的分数永远轮不到。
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

-- 语音模式照当前挂牌填回暴雪创建页那份状态和我们的下拉框（暴雪进编辑模式也先做这一步）：
-- 更新时从那里读，不填的话/reload后、接任队长后点一次“更新队伍”，挂牌的语音就变成“无”。
function CreatePanel:FillVoiceMode()
    if not (self.VoiceMode and LFGListEntryCreation_SetVoiceMode) then
        return
    end
    local entry = C_LFGList.GetActiveEntryInfo()
    if not entry or issecrettable(entry) then
        return
    end
    local mode = entry.voiceMode
    if issecretvalue(mode) or type(mode) ~= 'number' then
        return
    end
    LFGListEntryCreation_SetVoiceMode(LFGListFrame.EntryCreation, mode)
    self.VoiceMode:SetValue(mode)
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
    -- 语音：自己挂牌那份现在带的是模式（无/旧版/Discord/自定义），文本字段是空的，先按模式显示。
    local voice
    local entry = C_LFGList.GetActiveEntryInfo()
    if entry and not issecretvalue(entry) then
        local mode = entry.voiceMode
        if not issecretvalue(mode) and mode and mode ~= 0 then
            voice = LFGVoiceChatUtil.GetVoiceModeLabel(mode)
        end
    end
    self.MiscWidget.Voice:SetText(voice or activity:GetVoiceChat())
    self.MiscWidget.ItemLevel:SetText(activity:GetItemLevel())
    -- 只有评级PvP的挂牌有这一项，没有就整行不出。
    local pvpRating = activity:GetPvpRating() or 0
    self.MiscWidget.PvpRatingLabel:SetShown(pvpRating > 0)
    self.MiscWidget.PvpRating:SetText(pvpRating > 0 and pvpRating or '')

    -- 队伍说明。受限时缓存里的说明清成了nil，原始值是secret：只原样交给SetText（允许显示），
    -- 不判空、不量长度、不拼接，悬停也不弹。离开受限时MEETINGSTONE_RESTRICTION_CHANGED会重建缓存再走一遍这里。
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

    -- 受限内容里私密标记可能是secret，不能直接判真假；读不到就先不显示。
    local privateGroup = activity:GetPrivateGroup()
    if not issecretvalue(privateGroup) and privateGroup then
        self.InfoWidget.PrivateGroup:Show()
    else
        self.InfoWidget.PrivateGroup:Hide()
    end
    -- suffix必须有初值：不带PvE或PvP标志时，下面atlasName..suffix会拼nil报错。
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

-- 当前挂牌的缓存在Cache/CurrentActivity.lua（CurrentActivity:GetActive）。这一行留给外部宿主、皮肤按老名字取。
function CreatePanel:GetCurrentActivity()
    return CurrentActivity:GetActive()
end

-- 事件
-- 受限期间建的当前活动是清洗过的残缺版（见CurrentActivity:UpdateBySystem），缓存只在挂牌更新事件时作废，
-- 不管的话打完首领打开面板读到的还是它。离开受限时作废一次，按真实数据补表单和查看板。
-- 缓存是干净对象就什么都不做，别冲掉用户正在填的表单。
-- 申请人列表收同一个消息时先调它：两边谁先收到没保证，自动邀请不能拿残缺版判是不是任务挂牌。重复调没关系，第二次已经是干净的。
function CreatePanel:RebuildTaintedActivity()
    local cached = CurrentActivity:PeekActive()
    if not (cached and cached.hadSecret) then
        return
    end
    CurrentActivity:InvalidateActive()
    self:UpdateActivity()
    self:UpdateActivityView()
    self:UpdateControlState()
end

function CreatePanel:MEETINGSTONE_RESTRICTION_CHANGED(_, restricted)
    if not restricted then
        self:RebuildTaintedActivity()
    end
end

-- 首领战/PvP对局不冻结，但聊天锁里GetActiveEntryInfo照样按字段变secret：锁里来过一条申请人事件，缓存就是残缺版。
-- 锁解除时照上面一样作废重建，不等挂牌变动；缓存是干净的（锁里没人读过、或大秘境解除时已经补过）就不动。
function CreatePanel:MEETINGSTONE_LFG_DATALOCK_RELEASED()
    self:RebuildTaintedActivity()
end

function CreatePanel:LFG_LIST_AVAILABILITY_UPDATE()
    self:UpdateMenu()
    self:ChooseWidget()
end

-- 人数到上限被撤的事件先到时，等撤牌事件的最长秒数（两个是同一下服务端通知，正常同一帧到）。
local TOO_MANY_RESTORE_WINDOW = 3

function CreatePanel:LFG_LIST_ACTIVE_ENTRY_UPDATE(_, isCreated)
    -- 重挂撤下那一下不清表单、不调CopyActiveEntryInfoToCreationFields：用户下一次点击要按这份表单挂新牌，
    -- 而Copy在已经没挂牌时会重写暴雪那几个创建输入框，毁掉撤下前复制好的受保护文本。
    -- 跳过只认重挂自己那次撤下，确认过、超时、新建成功、解散都会让它失效（见TakeRelistRemoval），之后照常清空和Copy。
    local relisting = self:TakeRelistRemoval(isCreated)
    -- 按任务建队挂上了：任务模式和浏览页那次任务搜索都清掉，之后的创建不再带任务。
    if isCreated and self.questCreate then
        self:CancelQuestCreate()
        BrowsePanel:SetQuestSearch(nil)
    end
    if not isCreated and not relisting then
        self:ClearAllContent()
    end
    CurrentActivity:InvalidateActive()
    self:RememberListing()
    self:ChooseWidget()
    -- 两种时候别重填，不然挂牌更新事件（比如有人申请）会冲掉用户刚打的字：屏蔽还没处理（用户正在暴雪创建页改标题）；
    -- 控件在暴雪那边且暴雪创建页开着（暴雪自己也只在进编辑模式时用LFGListEntryCreation_SetEditMode重填一次）。
    -- 控件在我们面板、或暴雪页关着时照旧重填：下次打开表单要显示的是当前挂牌。
    local blizzardEditing = self.boxesReleased and LFGListFrame.EntryCreation:IsVisible()
    if not relisting and not blizzardEditing and not C_LFGList.IsCensoredActiveEntryUnresolved() then
        C_LFGList.CopyActiveEntryInfoToCreationFields()
    end
    -- 暴雪的重填只认暴雪那套控件，而CreateWidget的OnShow刷新只在面板从隐藏变显示时跑（ChooseWidget有守卫），
    -- 不在这里补的话，开着面板点更新后类型、风格会回到“请选择…”，装等和分数变0。放在暴雪那句之后，以我们的数据为准。
    self:UpdateActivity()
    -- 查看板平时只在OnShow刷新；队长改了装等或标题、有人进组时，开着的查看板要跟着变。
    self:UpdateActivityView()
    -- 撤下后表单清空了，可按钮状态只有CreateWidget的OnShow和两个下拉框的回调会刷，这条路上都不跑，
    -- 不在这里刷的话“创建”按钮会停在撤下前的可用状态。
    self:UpdateControlState()
    -- 人数到上限被撤的事件先到、撤牌事件后到：表单刚清空，这时再把撤下的那份填回去。
    if not isCreated and self.tooManyAt and GetTime() - self.tooManyAt <= TOO_MANY_RESTORE_WINDOW then
        self:RestoreExpiredListing()
    end
end

-- 人数到上限被撤（暴雪弹“已经达到当前活动的人数上限，活动已经自动解散”那条）后把撤下的那份填回表单，免得重挂时任务丢了：
-- 按任务挂的退回任务模式（浏览页那次任务搜索在挂上时已经清掉，不填回去就只能回任务追踪栏重找）。
-- 两个事件谁先到不一定：撤牌事件已经来过就当场填，还挂着就记下时刻，等撤牌事件清完表单再填（窗口见上面TOO_MANY_RESTORE_WINDOW）。
-- 只管带任务的挂牌：地下城、手动选的任务活动到5人被撤都是正常满员，不填回去。
function CreatePanel:LFG_LIST_ENTRY_EXPIRED_TOO_MANY_PLAYERS()
    if C_LFGList.HasActiveEntryInfo() then
        self.tooManyAt = GetTime()
    else
        self:RestoreExpiredListing()
    end
end

-- 挂着带任务的牌时记下活动和任务（撤牌事件来时已经读不到了），别的活动清掉。残缺版（受限里读成secret的）见下面。
function CreatePanel:RememberListing()
    if not C_LFGList.HasActiveEntryInfo() then
        return
    end
    local activity = CurrentActivity:GetActive()
    if not activity then
        return
    end
    -- 残缺版留着上一份，只对同一份挂牌成立（受限里字段读成secret）；活动换了（受限里另挂的一份）上一份就不是它了，
    -- 留着的话这份到上限被撤时会把早先那个任务填回表单。activityID官方标了NeverSecret，能比。
    if activity.hadSecret then
        local last = self.lastListing
        if last and activity:GetActivityID() ~= last.activityID then
            self.lastListing = nil
        end
        return
    end
    if ApplicantAuto:IsBigQuestListing(activity) then
        self.lastListing = { activityID = activity:GetActivityID(), questID = activity:GetQuestID() }
    else
        self.lastListing = nil
    end
end

function CreatePanel:RestoreExpiredListing()
    local last = self.lastListing
    self.lastListing, self.tooManyAt = nil, nil
    -- 只在小队里填：团队满员（40人任务到上限）被撤是正常满，不碰表单。
    if not last or IsInRaid(LE_PARTY_CATEGORY_HOME) or self:IsActivityCreated() or not IsGroupLeader() then
        return
    end
    -- 记下来的一定带任务（上面只记 IsBigQuestListing 的牌），跟按任务建队同一个判据：
    -- 任务交了、放弃了、映射变了就不填回去（QuestStillListable）。
    local activityID, categoryID, _, questName = LFGListUtil_GetQuestCategoryData(last.questID)
    if issecretvalue(activityID) or issecretvalue(categoryID) or activityID ~= last.activityID or not categoryID then
        return
    end
    if issecretvalue(questName) then
        questName = nil
    end
    self:SetQuestCreate({ questID = last.questID, activityID = activityID, categoryID = categoryID, questName = questName })
    self:SelectQuestActivity()
    self:UpdateControlState()
    System:Log(L['任务队伍在小队满5人时被撤下了（任务挂牌要转成团队才能超过5人），已把队伍设置填回表单，点「创建队伍」即可重挂。'])
end

-- 有意不做：队长转给自己时把装等要求调到不高于自己再重发。这会对所有队伍生效（包括别人用暴雪界面挂的），
-- 会静默调低前任队长设的装等要求，playstyle被GetCreateArguments写死成1，Create失败也没有反馈。
-- 要做得先补上questID（可能还有playstyle）的往返。

function CreatePanel:LFG_LIST_ENTRY_CREATION_FAILED()
    -- 创建没成：重挂带过来的任务和自动接受别再留着反复发，它们跟这份表单已经对不上了。
    self.pendingRelist = nil
    -- 服务端事后回报时也说清原因：最常见的是身上还有活跃申请（GetActiveQueueMessage只在当场返回假时用得上）。
    System:Error(ListingRejectedReason())
    -- 点创建时按钮被置灰了（等挂牌事件来再刷），失败时不会有挂牌事件，不在这里刷的话“请重试”了按钮却是灰的。
    self:UpdateControlState()
end

-- 按任务建队
-- 表单现在按哪个活动算：任务模式下是任务那个活动（下拉框里有就用菜单项，没有就用任务那一项，不往菜单里塞），平时是下拉框选中项；
-- 挂着的活动下拉框里没有时用按挂牌拼的那一项（UpdateActivity）。
function CreatePanel:GetFormActivityItem()
    local quest = self.questCreate
    local item = self.ActivityType:GetItem()
    if quest and not (item and item.activityId == quest.activityID) then
        return quest.item
    end
    return item or self:IsActivityCreated() and self.listedItem or nil
end

-- 从浏览页“按任务建队”进来（BrowsePanel:GetQuestSearch给的任务）：切到管理页，表单进任务模式。
-- 已经挂着牌、任务不能找组了：说一句，不进任务模式。任务只记在内存里，不进存档；从管理页正常进来不带任务。
function CreatePanel:OpenQuestCreate(quest)
    if self:IsActivityCreated() then
        System:Error(L['已经挂着队伍，先撤下再按任务建队。'])
        return false
    end
    if not QuestStillListable(quest) then
        System:Error(L['这个任务现在不能找组（已完成、已放弃或没有对应的队伍类型）。'])
        return false
    end
    self:SetQuestCreate(quest)
    -- 跟暴雪按任务建队一样先清掉三个输入框（标题、说明、语音）：任务队伍不带自定义标题。说明和语音进来后照样能填。
    C_LFGList.ClearCreationTextFields()
    MainPanel:SelectPanel(ManagerPanel)
    self:SelectQuestActivity()
    return true
end

-- 记下任务（只在内存里）。任务名读不到时现查，secret或查不到就空着。
function CreatePanel:SetQuestCreate(quest)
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
end

-- 下拉框选到任务那个活动（这一下不算玩家自己换类型），出横幅、刷按钮。
function CreatePanel:SelectQuestActivity()
    local code = self.questCreate.item.value
    self.selectingQuest = true
    self.ActivityType:SetValue(code)
    self.selectingQuest = nil
    if self.ActivityType:GetValue() ~= code then
        -- 下拉框里没有这个活动：清空下拉框（别显示上一次选的活动），装等这些按任务那一项重填。
        self.ActivityType:SetValue(nil)
        self:InitProfile()
    end
    self:UpdateQuestBanner()
    self:UpdateControlState()
end

-- 退出任务模式（点“取消任务建队”、自己换了活动类型、表单收起、按任务挂上了）：之后的创建不带任务。
function CreatePanel:CancelQuestCreate()
    if not self.questCreate then
        return
    end
    self.questCreate = nil
    self:UpdateQuestBanner()
    self:UpdateControlState()
end

-- 标题区：任务模式出横幅、藏标题框；平时反过来。框交还给暴雪时不动它（那时归暴雪页，ReleaseCreationBoxes会放出来）。
function CreatePanel:UpdateQuestBanner()
    local quest = self.questCreate
    if quest then
        self.QuestBanner.Text:SetText(format(L['按任务建队:%s'], quest.questName))
    end
    self.QuestBanner:SetShown(quest ~= nil)
    if not self.boxesReleased then
        self.TitleBox:SetShown(not quest)
    end
end

-- 菜单
function CreatePanel:UpdateMenu()
    self.ActivityType:SetMenuTable(GetActivitesMenuTable(ACTIVITY_FILTER_CREATE))
    self.GeneralPlaystyle:SetMenuTable(self:GetPlayerStyleMenuTable())
end

function CreatePanel:DisbandActivity()
    if not IsGroupLeader() then
        return
    end
    -- 用户自己解散：跨阵营重挂的记录作废，这次撤下照常清表单。
    self.pendingRelist = nil
    C_LFGList.RemoveListing()
end

-- 按身上的钥石选副本，照暴雪创建页的做法（LFGList.lua的LFGListEntryCreation_SetEditMode）：先找普通钥石，没有再找时光钥石。
-- 先选活动类型（走SelectActivity，跟“没有找到”里的“创建队伍”同一条路），选上以后InitProfile照常按这个副本填装等、分数；
-- 选上了再填一次暴雪预置标题（FillPrebuiltTitle）。没有钥石、菜单里找不到这个副本，都在聊天框说一句，不动当前选择、不写标题。
function CreatePanel:UseOwnedKeystone()
    if self:IsActivityCreated() then
        return
    end
    local activityID, groupID = C_LFGList.GetOwnedKeystoneActivityAndGroupAndLevel()
    if issecretvalue(activityID) or not activityID then
        activityID, groupID = C_LFGList.GetOwnedKeystoneActivityAndGroupAndLevel(true)
    end
    if issecretvalue(activityID) or type(activityID) ~= 'number' then
        System:Log(L['你身上没有钥石'])
        return
    end
    local value = GetActivityCode(activityID)
    self:SelectActivity(value)
    if self.ActivityType:GetValue() ~= value then
        System:Log(L['队伍类型列表里没有你钥石的副本'])
        return
    end
    self:FillPrebuiltTitle(activityID, groupID)
end

-- 标题框受保护（securityDisableSetText），插件写不进自定义字，只能让暴雪按活动填它自己的预置标题（一般是“+层数”，
-- 带游戏风格时多一段风格字），跟暴雪创建页的LFGListEntryCreation_SetTitleFromActivityInfo同一个接口。只在点钥石按钮这一下填，
-- 之后玩家照常改，不反复覆盖。任务建队（标题框藏着、标题归服务端）、框交还给暴雪时不填；
-- 未绑安全令的号（自定义文字锁着）照填：暴雪自己对锁着的号也是填预置标题，那是它唯一能用的标题。
-- 风格用表单上当前选的，没选按“无”。groupID读不到时按活动表里的组补。接口当场出错不往外抛（不报错、标题不动）。
function CreatePanel:FillPrebuiltTitle(activityID, groupID)
    if self.questCreate or self.boxesReleased or not C_LFGList.SetEntryTitle then
        return false
    end
    if issecretvalue(groupID) or type(groupID) ~= 'number' then
        local info = C_LFGList.GetActivityInfoTable(activityID)
        groupID = info and info.groupFinderActivityGroupID
        if issecretvalue(groupID) or type(groupID) ~= 'number' then
            return false
        end
    end
    local playstyle = self.GeneralPlaystyle:GetValue()
    if type(playstyle) ~= 'number' then
        playstyle = Enum.LFGEntryGeneralPlaystyle and Enum.LFGEntryGeneralPlaystyle.None
    end
    return (pcall(C_LFGList.SetEntryTitle, activityID, groupID, nil, playstyle))
end

function CreatePanel:SelectActivity(value)
    if not self:IsActivityCreated() then
        self.ActivityType:SetValue(value)
    end
end

-- 从别的页跳过来创建（浏览页“没有找到”里的“创建队伍”）：切到管理页，还没挂牌就把表单选到这个活动类型。
function CreatePanel:OpenFor(value)
    MainPanel:SelectPanel(ManagerPanel)
    if not self:IsActivityCreated() then
        self:SelectActivity(value)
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
