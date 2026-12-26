BuildEnv(...)

-- 管理活动页的申请人过滤面板：需要/不要、职责、职业和专精、装等、分数、本副本最高限时层数、自动拒绝。用圆点不用勾，空心没选、实心选中。
-- 限时层数那行的圆点没有自己的存档键，亮不亮按门槛算（≥2亮）。
-- 面板只改配置，改完调ApplicantFilter.Changed()；判定在Logic\ApplicantFilter.lua。
-- 圆点的亮暗每次都按配置重算（RefreshChecks），不信CheckButton自己点出来的状态：职责圈、职业圈是推出来的，
-- 点一个专精会连带别的圈变。
-- 第一次点开时才建：职业和专精表要登录后才取得全。
-- 自动拒绝开着时，面板开着就先停（边点边拒会按半成品条件拒人，拒了撤不回）；关面板时条件要是改过，再确认一次。
ApplicantFilterPanel = {}

local PANEL_MIN_WIDTH = 300
local ROW_HEIGHT = 20
local CLASS_GAP = 10
local SPEC_GAP = 8
local ROLE_COLUMN_WIDTH = 90
local ROLES = { 'TANK', 'HEALER', 'DAMAGER' }
local ROLE_TEXT = { TANK = L['坦克'], HEALER = L['治疗'], DAMAGER = L['输出'] }

-- 圆点按钮，材质跟暴雪的UIRadioButtonTemplate同一张图。不继承那个模板：它带$parentText，起名规则不好控。
-- 浏览页大秘境面板的专精圈也用它（ApplicantFilterPanel.CreateRadio）。
local function CreateRadio(parent, text)
    local radio = CreateFrame('CheckButton', nil, parent)
    radio:SetSize(16, 16)
    radio:SetNormalTexture([[Interface\Buttons\UI-RadioButton]])
    radio:GetNormalTexture():SetTexCoord(0, 0.25, 0, 1)
    radio:SetCheckedTexture([[Interface\Buttons\UI-RadioButton]])
    radio:GetCheckedTexture():SetTexCoord(0.25, 0.5, 0, 1)
    radio:SetHighlightTexture([[Interface\Buttons\UI-RadioButton]], 'ADD')
    radio:GetHighlightTexture():SetTexCoord(0.5, 0.75, 0, 1)

    local label = radio:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
    label:SetPoint('LEFT', radio, 'RIGHT', 3, 0)
    label:SetText(text or '')
    -- 点字也算点圆点。
    radio:SetHitRectInsets(0, -(label:GetStringWidth() + 3), 0, 0)
    radio.label = label
    return radio
end
ApplicantFilterPanel.CreateRadio = CreateRadio

-- 一个圆点连字一共多宽（浏览页专精那块也用同一套算法，只是那边把间距一起算进去了）。
local function RadioWidth(radio)
    return 19 + math.ceil(radio.label:GetStringWidth())
end

-- 分段的横线，左右各离父级边8（内容离边10，线比内容两头各长2）。浏览页大秘境面板也用它（ApplicantFilterPanel.CreateSeparator）。
-- 换高度时（浏览页面板换模式）用PlaceSeparator挪，别再画一条。
local function PlaceSeparator(line, y)
    line:ClearAllPoints()
    line:SetPoint('TOPLEFT', 8, y)
    line:SetPoint('TOPRIGHT', -8, y)
end
ApplicantFilterPanel.PlaceSeparator = PlaceSeparator

local function NewLine(parent)
    local line = parent:CreateTexture(nil, 'ARTWORK')
    line:SetColorTexture(1, 1, 1, 0.15)
    return line
end

local function CreateSeparator(parent, y)
    local line = NewLine(parent)
    line:SetHeight(1)
    PlaceSeparator(line, y)
    return line
end
ApplicantFilterPanel.CreateSeparator = CreateSeparator

-- 竖线，颜色粗细跟横线一样，浏览页大秘境面板两列中间那条用。x是线左边离父级左边多远，top、bottom是两头离父级顶边多远（往下是负数）。
local function PlaceVerticalSeparator(line, x, top, bottom)
    line:ClearAllPoints()
    line:SetPoint('TOPLEFT', x, top)
    line:SetPoint('BOTTOMLEFT', line:GetParent(), 'TOPLEFT', x, bottom)
end
ApplicantFilterPanel.PlaceVerticalSeparator = PlaceVerticalSeparator

function ApplicantFilterPanel.CreateVerticalSeparator(parent)
    local line = NewLine(parent)
    line:SetWidth(1)
    return line
end

-- 分数框：只收数字，回车或失去焦点时才写进配置。
local function CreateScoreBox(parent)
    local box = CreateFrame('EditBox', nil, parent, 'InputBoxTemplate')
    box:SetSize(50, 20)
    box:SetAutoFocus(false)
    box:SetNumeric(true)
    box:SetMaxLetters(5)
    box:SetJustifyH('CENTER')
    box:SetScript('OnEnterPressed', box.ClearFocus)
    box:SetScript('OnEscapePressed', function(self)
        -- 不写回：失去焦点那步会把框里的字换回配置里的值。
        self.cancelled = true
        self:ClearFocus()
    end)
    return box
end

-- 本副本最高限时层数那一行只在挂地下城（含大秘境）时有用，挂团本、PvP等别的分类时藏起来。
-- 还没挂牌、挂牌读不到（secret）时照样显示：先填好门槛再挂牌也行，判定那边自己按申请人的活动再认一次（Applicant:IsDungeonListing）。
local function ListingShowsTimedLevel()
    local entry = C_LFGList.GetActiveEntryInfo()
    if type(entry) ~= 'table' or issecrettable(entry) or type(entry.activityIDs) ~= 'table' then
        return true
    end
    local activityID = entry.activityIDs[1]
    if issecretvalue(activityID) or type(activityID) ~= 'number' then
        return true
    end
    local info = C_LFGList.GetActivityInfoTable(activityID)
    if type(info) ~= 'table' or issecrettable(info) or issecretvalue(info.categoryID) then
        return true
    end
    return info.categoryID == 2
end
ApplicantFilterPanel.ListingShowsTimedLevel = ListingShowsTimedLevel

-- 限时层数的框：两位数够用（层数到不了三位）。
local TIMED_LEVEL_BOX_WIDTH = 30

function ApplicantFilterPanel:Create()
    local t = ApplicantFilter.GetSpecTable()
    local config = ApplicantFilter.GetConfig()

    -- 存档里有、表里没有的专精（暴雪删了或改了编号）清掉：面板上看不见，留着会让过滤一直开着。
    if next(t.specInfo) then
        for specID in pairs(config.specs) do
            if not t.specInfo[specID] then
                config.specs[specID] = nil
            end
        end
    end

    local panel = CreateFrame('Frame', nil, ManagerPanel, 'SimplePanelTemplate')
    -- SimplePanelTemplate 的边比主窗低一截，上沿补3才跟主窗上边框齐；只锚上边，高度变了只动底边。
    panel:SetPoint('TOPLEFT', MainPanel, 'TOPRIGHT', 0, 3)
    panel:SetFrameLevel(ManagerPanel:GetFrameLevel() + 20)
    panel:EnableMouse(true)
    panel:Hide()
    -- 开关走UI:SetSlideShown（滑出淡入），点叉也是。
    UI:EnableSlide(panel)

    local closeButton = CreateFrame('Button', nil, panel, 'UIPanelCloseButton')
    closeButton:SetPoint('TOPRIGHT', 0, -1)
    -- 模板里边框（NineSlice）写死500层、关闭按钮510层。面板建出来以后又往上抬了将近20层，已经建好的边框跟着抬过了510，
    -- 后建的关闭按钮还是510，就被边框压住一角。按边框实际的层数放到它上面一层。
    closeButton:SetFrameLevel(panel.NineSlice:GetFrameLevel() + 1)

    local title = panel:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
    title:SetPoint('TOPLEFT', 5, -10)
    title:SetText(L['申请人过滤'])

    local inset = panel.Inset
    local y = -8

    -- 需要/不要：只改判定的方向，下面的圈一个都不动。跟下面各行一样从左边10开始。
    local needRadio = CreateRadio(inset, L['需要'])
    needRadio:SetPoint('TOPLEFT', 10, y)
    needRadio:SetScript('OnClick', function()
        self:Update(function(c) c.mode = 'need' end)
    end)
    local avoidRadio = CreateRadio(inset, L['不要'])
    avoidRadio:SetPoint('TOPLEFT', 10 + RadioWidth(needRadio) + SPEC_GAP, y)
    avoidRadio:SetScript('OnClick', function()
        self:Update(function(c) c.mode = 'avoid' end)
    end)
    y = y - 26
    CreateSeparator(inset, y)
    y = y - 8

    -- 职责：所有职业里属于这个职责的专精。
    local roleRadios = {}
    for i, role in ipairs(ROLES) do
        local radio = CreateRadio(inset, ROLE_TEXT[role])
        radio:SetPoint('TOPLEFT', 10 + (i - 1) * ROLE_COLUMN_WIDTH, y)
        radio:SetScript('OnClick', function()
            self:Update(function(c) ApplicantFilter.ToggleSpecs(c.specs, t.roleSpecs[role]) end)
        end)
        roleRadios[role] = radio
    end
    y = y - 24
    CreateSeparator(inset, y)
    y = y - 8

    -- 每个职业一行：职业圈（整个职业）+ 各专精的圈。职业名染职业色。
    -- 每行按自己的字宽往右排，不按“第几个专精”对齐：按列对齐会被“野兽控制”“恶魔学识”这种长名字撑宽，
    -- 德鲁伊四个专精那行再按四列铺开，面板就宽出去了。职业名那一列仍然对齐；面板宽度按最宽的一行算。
    local classRadios, specRadios = {}, {}
    local classWidth, contentWidth = 0, 0
    local classRows = {}
    for _, class in ipairs(t.classes) do
        local color = RAID_CLASS_COLORS[class.classFile]
        local name = color and format('|c%s%s|r', color.colorStr, class.name) or class.name
        local radio = CreateRadio(inset, name)
        radio:SetScript('OnClick', function()
            self:Update(function(c) ApplicantFilter.ToggleSpecs(c.specs, class.specs) end)
        end)
        classRadios[class] = radio
        classWidth = math.max(classWidth, RadioWidth(radio))
        local row = { radio = radio, specs = {}, widths = {} }
        for i, specID in ipairs(class.specs) do
            local specRadio = CreateRadio(inset, t.specInfo[specID].name)
            specRadio:SetScript('OnClick', function()
                self:Update(function(c) c.specs[specID] = not c.specs[specID] or nil end)
            end)
            specRadios[specID] = specRadio
            row.specs[i] = specRadio
            row.widths[i] = RadioWidth(specRadio)
        end
        classRows[#classRows + 1] = row
    end
    for _, row in ipairs(classRows) do
        row.radio:SetPoint('TOPLEFT', 10, y)
        local x = 10 + classWidth + CLASS_GAP
        for i, specRadio in ipairs(row.specs) do
            specRadio:SetPoint('TOPLEFT', x, y)
            x = x + row.widths[i] + SPEC_GAP
        end
        contentWidth = math.max(contentWidth, x - SPEC_GAP)
        y = y - ROW_HEIGHT
    end
    y = y - 4
    CreateSeparator(inset, y)
    y = y - 8

    -- 一行区间过滤：圆点＋两个数字框。圈开着才生效，区间两端都算在内。装等、分数两行一个样子，配置键是 前缀On/Min/Max。
    -- 两个框任一个改完：读不出数就退回原值，左边大于右边就对调。
    local function CreateRangeRow(text, prefix)
        local radio = CreateRadio(inset, text)
        radio:SetPoint('TOPLEFT', 10, y)
        radio:SetScript('OnClick', function()
            self:Update(function(c) c[prefix .. 'On'] = not c[prefix .. 'On'] end)
        end)
        local minBox = CreateScoreBox(inset)
        minBox:SetPoint('LEFT', radio, 'LEFT', 115, 0)
        local dash = inset:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
        dash:SetPoint('LEFT', minBox, 'RIGHT', 6, 0)
        dash:SetText('-')
        local maxBox = CreateScoreBox(inset)
        maxBox:SetPoint('LEFT', dash, 'RIGHT', 10, 0)
        local function Commit(box)
            local cancelled = box.cancelled
            box.cancelled = nil
            local low, high = tonumber(minBox:GetText()), tonumber(maxBox:GetText())
            if cancelled or not low or not high then
                self:RefreshChecks()
                return
            end
            if low > high then
                low, high = high, low
            end
            -- 点进框没改数就离开（关面板时OnHide也会ClearFocus一次）不算改了条件，不然会弹“条件改过了”。
            local config = ApplicantFilter.GetConfig()
            if config[prefix .. 'Min'] == low and config[prefix .. 'Max'] == high then
                self:RefreshChecks()
                return
            end
            self:Update(function(c) c[prefix .. 'Min'], c[prefix .. 'Max'] = low, high end)
        end
        minBox:SetScript('OnEditFocusLost', Commit)
        maxBox:SetScript('OnEditFocusLost', Commit)
        y = y - 24
        return radio, minBox, maxBox, dash
    end

    -- 装等在职业和分数中间。
    local itemLevelRadio, itemLevelMinBox, itemLevelMaxBox = CreateRangeRow(L['装等过滤'], 'itemLevel')
    local scoreRadio, minBox, maxBox, dash = CreateRangeRow(L['分数过滤'], 'score')

    -- ○本副本最高限时层数需≥ [框]：圆点不另存开关，亮不亮就看timedLevelMin（≥2亮，ApplicantFilter.TimedLevelMin）。
    -- 框：改成≥2圆点自动亮、立刻生效；改成0/1、清空都按0存、圆点灭（1不回写）。读不出数退回原值。
    -- 圆点：亮着点一下清成0；灭着点一下恢复这次会话里上一个≥2的数，没有就2（lastTimedLevel，RefreshChecks里记）。
    -- 改完跟别的条件一样走Update（自动拒绝开着时关面板会再确认）。
    -- 挂的不是地下城时整行藏起来、自动拒绝那行顶上来（RefreshChecks里的LayoutTimedRow）。
    local timedRow = CreateFrame('Frame', nil, inset)
    timedRow:SetSize(1, 20)
    timedRow:SetPoint('TOPLEFT', 10, y + 2)
    local timedRadio = CreateRadio(timedRow, L['本副本最高限时层数需≥'])
    timedRadio:SetPoint('LEFT', 0, 0)
    timedRadio:SetScript('OnClick', function()
        if ApplicantFilter.TimedLevelMin(ApplicantFilter.GetConfig()) then
            self:Update(function(c) c.timedLevelMin = 0 end)
        else
            local value = self.lastTimedLevel or ApplicantFilter.TIMED_LEVEL_FLOOR
            self:Update(function(c) c.timedLevelMin = value end)
        end
    end)
    local timedBox = CreateScoreBox(timedRow)
    timedBox:SetWidth(TIMED_LEVEL_BOX_WIDTH)
    timedBox:SetMaxLetters(2)
    timedBox:SetPoint('LEFT', timedRadio.label, 'RIGHT', 8, 0)
    local function ShowTimedTip(owner)
        GameTooltip:SetOwner(owner, 'ANCHOR_RIGHT')
        GameTooltip:SetText(L['副本最高限时层数过滤'])
        GameTooltip:AddLine(L['只显示当前选择副本最高限时层数大于等于该层数的申请人。最低为2。'],
            1, 1, 1, true)
        GameTooltip:Show()
    end
    timedRadio:SetScript('OnEnter', ShowTimedTip)
    timedRadio:SetScript('OnLeave', GameTooltip_Hide)
    timedBox:SetScript('OnEnter', ShowTimedTip)
    timedBox:SetScript('OnLeave', GameTooltip_Hide)
    timedBox:SetScript('OnEditFocusLost', function(box)
        local cancelled = box.cancelled
        box.cancelled = nil
        local text = box:GetText()
        local value = text == '' and 0 or tonumber(text)
        if value then
            value = ApplicantFilter.TimedLevelMin({ timedLevelMin = value }) or 0
        end
        if cancelled or not value or (ApplicantFilter.TimedLevelMin(ApplicantFilter.GetConfig()) or 0) == value then
            self:RefreshChecks()
            return
        end
        self:Update(function(c) c.timedLevelMin = value end)
    end)
    local timedRowY = y
    y = y - 24

    -- 自动拒绝：点一下直接开或关，不弹确认。开着时面板开着先停、关面板才按条件拒（IsHoldingAutoDecline），
    -- 好友和公会成员照旧不拒（ApplicantAuto:FindDeclineTargets），名字里写明了。条件改过的确认在关面板时（下面的OnHide）。
    local autoRadio = CreateRadio(inset, L['自动拒绝被过滤的申请人（好友与公会除外）'])
    autoRadio:SetPoint('TOPLEFT', 10, y)
    local autoY = y
    autoRadio:SetScript('OnClick', function()
        if ApplicantFilter.GetConfig().autoDecline then
            self:Update(function(c) c.autoDecline = false end, true)
        else
            -- 刚打开，之前改过的条件就按现在的算，关面板时不再为它们确认。
            self.conditionChanged = nil
            self:Update(function(c) c.autoDecline = true end, true)
        end
    end)
    y = y - 24

    -- 重置：清掉专精、关掉分数、装等和自动拒绝，限时层数回到0；需要/不要和两组区间都不动（框里还是原来的数，下次打开那行直接用）。
    local resetButton = CreateFrame('Button', nil, panel, 'UIPanelButtonTemplate')
    resetButton:SetSize(160, 22)
    resetButton:SetPoint('BOTTOM', panel, 'BOTTOM', 0, 3)
    resetButton:SetText(L['重置'])
    resetButton:SetScript('OnClick', function()
        self:Update(function(c)
            wipe(c.specs)
            c.scoreOn = false
            c.itemLevelOn = false
            c.timedLevelMin = 0
            c.autoDecline = false
        end)
    end)

    -- 宽度取最宽的一行：职业行、职责行、需要/不要、分数（装等那行字更短，框的位置一样）、限时层数（圆点连字＋框）、自动拒绝；不写死420。
    local roleWidth = 10 + (#ROLES - 1) * ROLE_COLUMN_WIDTH + RadioWidth(roleRadios.DAMAGER)
    local modeWidth = 10 + RadioWidth(needRadio) + SPEC_GAP + RadioWidth(avoidRadio)
    local scoreWidth = 10 + 115 + 50 + 6 + math.ceil(dash:GetStringWidth()) + 10 + 50
    local autoWidth = 10 + RadioWidth(autoRadio)
    local timedWidth = 10 + RadioWidth(timedRadio) + 8 + TIMED_LEVEL_BOX_WIDTH
    contentWidth = math.max(contentWidth, roleWidth, modeWidth, scoreWidth, autoWidth, timedWidth)
    panel:SetSize(math.max(PANEL_MIN_WIDTH, contentWidth + 10), 26 + (-y) + 6 + 26)
    -- 限时层数那行藏起来时：自动拒绝挪到它的位置，面板矮一行。
    self.timedRow, self.timedRadio, self.timedBox = timedRow, timedRadio, timedBox
    self.timedRowY, self.autoY, self.panelHeight = timedRowY, autoY, panel:GetHeight()

    self.panel = panel
    self.specTable = t
    self.needRadio, self.avoidRadio = needRadio, avoidRadio
    self.roleRadios, self.classRadios, self.specRadios = roleRadios, classRadios, specRadios
    self.scoreRadio, self.minBox, self.maxBox, self.autoRadio = scoreRadio, minBox, maxBox, autoRadio
    self.itemLevelRadio, self.itemLevelMinBox, self.itemLevelMaxBox = itemLevelRadio, itemLevelMinBox, itemLevelMaxBox

    panel:HookScript('OnShow', function()
        self:RefreshChecks()
    end)
    -- 关面板（含主面板整个关掉）：自动拒绝开着、条件又改过，就按新条件再确认一次，取消就关掉自动拒绝。
    -- 不管确认与否最后都发一次变更，让面板开着时停下的自动拒绝接着排。
    panel:HookScript('OnHide', function()
        -- 分数、装等框还在输入就关面板的话，先把它提交了，不然这次改动会落在确认之后、绕过确认。
        itemLevelMinBox:ClearFocus()
        itemLevelMaxBox:ClearFocus()
        minBox:ClearFocus()
        maxBox:ClearFocus()
        timedBox:ClearFocus()
        local config = ApplicantFilter.GetConfig()
        if not (config.autoDecline and self.conditionChanged) then
            self.conditionChanged = nil
            ApplicantFilter.Changed()
            return
        end
        self.confirming = true
        -- 晚一帧再弹：按Esc关主窗时，暴雪是挨个收登记过的窗，当场弹的这个框会被同一下Esc收掉，等于替玩家点了取消。
        C_Timer.After(0, function()
            local count = ApplicantAuto:FindDeclineTargets(false)
            UI:CallMessageDialog(format(L['过滤条件改过了。按新条件继续自动拒绝的话，现在会拒绝 %d 人，确定吗？（取消会关掉自动拒绝）'], count),
                function(accepted)
                    self.confirming = nil
                    self.conditionChanged = nil
                    if not accepted then
                        config.autoDecline = false
                        self:RefreshChecks()
                    end
                    ApplicantFilter.Changed()
                end)
        end)
    end)
end

-- 改配置的唯一入口：改完重画圆点、通知列表和按钮。isAutoSwitch：这次改的是自动拒绝开关本身，不算改条件。
function ApplicantFilterPanel:Update(change, isAutoSwitch)
    change(ApplicantFilter.GetConfig())
    if not isAutoSwitch then
        self.conditionChanged = true
    end
    self:RefreshChecks()
    ApplicantFilter.Changed()
end

-- 自动拒绝要不要先停：面板开着（正在改条件），或者关面板时弹的确认还没回。
-- 确认框万一被别的弹窗顶掉、回调没来，就一直停着，下次开关面板会再问，停着是安全的那一边。
function ApplicantFilterPanel:IsHoldingAutoDecline()
    return self.confirming or (self.panel ~= nil and self.panel:IsVisible()) or false
end

function ApplicantFilterPanel:RefreshChecks()
    local config = ApplicantFilter.GetConfig()
    local specs = config.specs
    local t = self.specTable

    self.needRadio:SetChecked(config.mode == 'need')
    self.avoidRadio:SetChecked(config.mode == 'avoid')
    for role, radio in pairs(self.roleRadios) do
        radio:SetChecked(ApplicantFilter.AllSelected(specs, t.roleSpecs[role]))
    end
    for class, radio in pairs(self.classRadios) do
        radio:SetChecked(ApplicantFilter.AllSelected(specs, class.specs))
    end
    for specID, radio in pairs(self.specRadios) do
        radio:SetChecked(specs[specID] == true)
    end
    self.itemLevelRadio:SetChecked(config.itemLevelOn == true)
    if not self.itemLevelMinBox:HasFocus() then
        self.itemLevelMinBox:SetText(tostring(config.itemLevelMin))
    end
    if not self.itemLevelMaxBox:HasFocus() then
        self.itemLevelMaxBox:SetText(tostring(config.itemLevelMax))
    end
    self.scoreRadio:SetChecked(config.scoreOn == true)
    if not self.minBox:HasFocus() then
        self.minBox:SetText(tostring(config.scoreMin))
    end
    if not self.maxBox:HasFocus() then
        self.maxBox:SetText(tostring(config.scoreMax))
    end
    local timedLevel = ApplicantFilter.TimedLevelMin(config)
    if timedLevel then
        self.lastTimedLevel = timedLevel
    end
    self.timedRadio:SetChecked(timedLevel ~= nil)
    if not self.timedBox:HasFocus() then
        self.timedBox:SetText(tostring(timedLevel or 0))
    end
    self.autoRadio:SetChecked(config.autoDecline == true)
    self:LayoutTimedRow()
end

-- 按挂牌分类显隐限时层数那行（ListingShowsTimedLevel），自动拒绝跟着挪、面板高度跟着变。存档里的门槛不动。
function ApplicantFilterPanel:LayoutTimedRow()
    local shown = ListingShowsTimedLevel()
    self.timedRow:SetShown(shown)
    self.autoRadio:ClearAllPoints()
    self.autoRadio:SetPoint('TOPLEFT', 10, shown and self.autoY or self.timedRowY)
    self.panel:SetHeight(shown and self.panelHeight or self.panelHeight - 24)
end

function ApplicantFilterPanel:Toggle()
    -- 上次建的时候职业表还没取到（面板是空的），这次重建。
    if self.panel and #self.specTable.classes == 0 then
        self.panel:Hide()
        self.panel = nil
    end
    if not self.panel then
        self:Create()
    end
    UI:SetSlideShown(self.panel, not UI:IsSlideShown(self.panel))
end
