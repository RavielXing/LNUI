-- 浏览页右边的赛季和职业面板：面板骨架、宽度、三种模式切换、底栏的职责开关和大秘境按钮。
-- 只定义BrowsePanel的方法；BrowseFilter的加载门调InitSeasonFilter才装上。
BuildEnv(...)

local BrowsePanel = Addon:GetModule('BrowsePanel')
local MainPanel = Addon:GetModule('MainPanel')
local Profile = Addon:GetModule('Profile')

-- 赛季和职业面板
-- 左边一列是副本，勾掉哪个就不显示哪个；右边一列是人数、嗜血、逃兵、队长评分；下面是职业过滤（需要、不要，每个职业一行）。
-- 活动类型是团队副本时整块换成团队副本面板（见UpdateSeasonFilterMode）：上面团本格，中间BOSS过滤，下面人数，
-- 职业过滤不显示，团本也不按它判。竞技场、练习赛、战场、评级战场换成PVP面板：上面人数和队长PVP评分占满一行，下面还是同一块职业过滤。
-- 尺寸：Inset比面板左右共窄10、上下各让出26（SimplePanelTemplate），内容离Inset边10。
-- 宽度按当前模式的内容实测算（UpdateSeasonPanelWidth），大秘境不低于PANEL_MIN_WIDTH、团队副本和PVP不低于RAID_PANEL_MIN_WIDTH，
-- 英文客户端字长就跟着变宽；高度按行数算。
local PANEL_MIN_WIDTH = 380
local RAID_PANEL_MIN_WIDTH = 280
local INSET_WIDTH_PAD = 10
local INSET_HEIGHT_PAD = 26 + 26
local CONTENT_MARGIN = 10
local SECTION_GAP = 8
local DUNGEON_ROW_HEIGHT = 20
local DUNGEON_COLUMN_WIDTH = 160
-- 集合石自建CheckBox的勾选框宽22，字在它右边2处开始。
local CHECK_TEXT_LEFT = 22 + 2

-- 工具栏多了赛季按钮（大秘境/团队副本/PvP，宽83）以后，刷新按钮右边离主窗右边多远（BrowsePanel:PlaceRefreshButton）。
local TOOLBAR_RIGHT_WITH_SEASON = 180

-- 上面四个尺寸BrowseSeasonSections.lua、BrowseGroupFilterRows.lua也要用，只在这儿定一次。
BrowsePanel.SeasonLayout = {
    CONTENT_MARGIN = CONTENT_MARGIN,
    SECTION_GAP = SECTION_GAP,
    DUNGEON_COLUMN_WIDTH = DUNGEON_COLUMN_WIDTH,
    CHECK_TEXT_LEFT = CHECK_TEXT_LEFT,
}

-- 面板骨架：底板、关闭按钮、标题，打开时按需重建职业过滤、切模式。建出来是关着的。
local function CreatePanelFrame(self)
    local panel = CreateFrame('Frame', nil, self, 'SimplePanelTemplate')

    do
        UI:Embed(panel, 'Refresh')

        panel:SetPoint('TOPLEFT', MainPanel, 'TOPRIGHT', 0, -30)
        panel:SetFrameLevel(self.ActivityList:GetFrameLevel() + 5)
        panel:EnableMouse(true)

        local closeButton = CreateFrame('Button', nil, panel, 'UIPanelCloseButton')
        do
            closeButton:SetPoint('TOPRIGHT', 0, -1)
        end

        local Label = panel:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
        do
            Label:SetPoint('TOPLEFT', 5, -10)
            Label:SetText(L['大秘境-条件过滤'])
        end
        panel.Label = Label
        panel:HookScript('OnShow', function()
            -- 建面板时专精表还没取到，职业过滤是空的，这时再建一次。
            if self.specSectionEmpty then
                self:BuildSpecSection()
                self:UpdateSeasonFilterMode(true)
            else
                self:UpdateSeasonFilterMode()
            end
        end)
    end
    self.SeasonFilterPanel = panel
    panel:SetShown(false)
    return panel
end

-- 左边一列副本，一个副本一个勾选框；勾选结果记在self.SeasonFilter。
local function CreateDungeonChecks(self, panel, Dungeons)
    self.FilterChecks = {}

    for i, groupId in ipairs(Dungeons) do
        if not self.SeasonFilter then
            self.SeasonFilter = {}
        end
        local groupInfo = C_LFGList.GetActivityGroupInfo(groupId)
        local v = groupInfo or ""

        local Box = Addon:GetClass('CheckBox'):New(panel.Inset)
        Box.Check:SetText(v)
        Box:SetCallback('OnChanged', function(box)
            if not self.SeasonFilter then
                self.SeasonFilter = {}
            end
            self.SeasonFilter[groupId] = box.Check:GetChecked()
            if not box.Check:GetChecked() then
                local clear = true
                for k, v2 in pairs(self.SeasonFilter) do
                    if v2 then
                        clear = false
                        break
                    end
                end
                if clear then
                    self.SeasonFilter = nil
                end
            end
            self.ActivityList:InvalidateFilter()
            self.ActivityList:Refresh()
            self:ServerFilterChanged()
        end)
        Box.dungeonName = v
        -- 副本只占左边一列，右边留给人数那几行。名字太长（英文客户端）就截断，悬停看全名。
        Box:SetWidth(DUNGEON_COLUMN_WIDTH)
        if i == 1 then
            Box:SetPoint('TOPLEFT', CONTENT_MARGIN, -CONTENT_MARGIN)
        else
            Box:SetPoint('TOPLEFT', self.FilterChecks[i - 1], 'BOTTOMLEFT')
        end
        -- 设了宽度的字默认居中，要靠左得自己设。
        local label = Box.Check:GetFontString()
        label:SetWidth(DUNGEON_COLUMN_WIDTH - CHECK_TEXT_LEFT - 2)
        label:SetJustifyH('LEFT')
        label:SetWordWrap(false)
        Box.Check:HookScript('OnEnter', function(check)
            if label:IsTruncated() then
                GameTooltip:SetOwner(check, 'ANCHOR_RIGHT')
                GameTooltip:SetText(v)
                GameTooltip:Show()
            end
        end)
        Box.Check:HookScript('OnLeave', GameTooltip_Hide)

        table.insert(self.FilterChecks, Box)
    end
end

-- 建面板这会儿名单可能是手写兜底（顺序和内容都可能不对），真名单到了就把面板重建一遍。
-- 名单已经到了的话AddSeasonDungeonsListener当场回调：这一步夹在副本行和上半区中间，顺序别动。
local function WatchSeasonDungeons(self, Dungeons)
    AddSeasonDungeonsListener(function()
        if not self.SeasonFilterPanel then
            return
        end
        local fresh = GetCurrentSeasonDungeons()
        if #fresh == #Dungeons then
            local same = true
            for i, groupId in ipairs(fresh) do
                if groupId ~= Dungeons[i] then
                    same = false
                    break
                end
            end
            if same then
                return
            end
        end
        local checked = {}
        for _, box in ipairs(self.FilterChecks) do
            if box.dungeonName and box.Check:GetChecked() then
                checked[box.dungeonName] = true
            end
        end
        -- 玩家正开着这块面板时真名单到了：重建以后照样开着（新面板建出来是关的）。
        local wasShown = self.SeasonFilterPanel:IsShown()
        self.SeasonFilterPanel:Hide()
        self.SeasonFilterPanel = nil
        self.FilterChecks = {}
        self.SeasonFilter = nil
        self:CreateSeasonFilterPanel()
        self.SeasonFilterPanel:SetShown(wasShown)
        for i, box in ipairs(self.FilterChecks) do
            if checked[box.dungeonName] then
                box.Check:SetChecked(true)
                self.SeasonFilter = self.SeasonFilter or {}
                self.SeasonFilter[fresh[i]] = true
            end
        end
        self.ActivityList:InvalidateFilter()
        self.ActivityList:Refresh()
        self:ServerFilterChanged()
    end)
end

-- 职业过滤接在副本列和右边那列里较高的那个底下，副本少的赛季也不会压到右边。
-- PVP模式下接在PVP那块底下：垫块的高度和分割线的位置换模式时重设（UpdateSeasonFilterMode）。
local function BuildTopAndSpec(self, panel, Dungeons)
    self:BuildDungeonExtra()
    self:BuildPvpExtra()
    self.seasonTopHeight = math.max(#Dungeons * DUNGEON_ROW_HEIGHT, self.DungeonExtra:GetHeight())
    local spacer = CreateFrame('Frame', nil, panel.Inset)
    spacer:SetPoint('TOPLEFT', CONTENT_MARGIN, -CONTENT_MARGIN)
    spacer:SetSize(1, self.seasonTopHeight)
    self.SpecSpacer = spacer
    -- 上半区和职业过滤之间一条横线，跟申请人过滤面板的分段线一个样子，画在两块中间的空当里，不占高度。
    -- 每个面板只画一次：职业过滤会单独重建（BuildSpecSection），线不跟着重建，就叠不出第二条；换模式只挪不重画。
    self.SpecSeparator = ApplicantFilterPanel.CreateSeparator(panel.Inset,
        -(CONTENT_MARGIN + self.seasonTopHeight + SECTION_GAP / 2))
    self:BuildSpecSection()
end

-- 底栏的重置按钮。
local function CreateResetButton(self, panel)
    local ResetFilterButton = CreateFrame('Button', nil, panel, 'UIPanelButtonTemplate')
    do
        ResetFilterButton:SetSize(160, 22)
        ResetFilterButton:SetPoint('BOTTOM', panel, 'BOTTOM', 0, 3)
        ResetFilterButton:SetText(L['重置'])
        -- 只清当前模式看得见的：团队副本面板上按重置，不该去动藏起来的职业过滤；PVP面板上按，不动大秘境的副本勾选和人数。
        -- 职业过滤大秘境和PVP两个面板共用一份，哪边重置都清。
        ResetFilterButton:SetScript('OnClick', function()
            if panel.mode == 'raid' then
                for _, box in ipairs(self.RaidChecks) do
                    box:Clear()
                end
                self.RaidFilter = nil
                self:ResetGroupFilter(GroupFilter.RAID, self.RaidExtra)
                self:RefreshRaidBossChecks()
            else
                if panel.mode == 'pvp' then
                    self:ResetGroupFilter(GroupFilter.PVP, self.PvpExtra)
                else
                    for i, box in ipairs(self.FilterChecks) do
                        box:Clear()
                    end
                    self.SeasonFilter = nil
                    self:ResetGroupFilter(GroupFilter.DUNGEON, self.DungeonExtra)
                end
                local spec = GroupFilter.GetConfig(GroupFilter.SPEC)
                wipe(spec.specs)
                spec.mode = DEFAULT_CONFIG.extra.SPEC_FILTER.mode
                self:RefreshSpecChecks()
            end
            self:UpdateTakeover()
            self:UpdateLustWarning()
            self.ActivityList:InvalidateFilter()
            self.ActivityList:Refresh()
            self:ServerFilterChanged()
        end)
    end
end

function BrowsePanel:CreateSeasonFilterPanel()
    local Dungeons = GetCurrentSeasonDungeons()
    local panel = CreatePanelFrame(self)
    CreateDungeonChecks(self, panel, Dungeons)
    WatchSeasonDungeons(self, Dungeons)
    BuildTopAndSpec(self, panel, Dungeons)
    -- 副本行建的时候可能给SeasonFilter占了一张空表，建完清回nil。
    self.SeasonFilter = nil
    CreateResetButton(self, panel)

    self:BuildRaidSection()
    self:BuildRaidExtra()
    self:BuildRaidBossBlock()
    self:UpdateSeasonFilterMode(true)
end

-- 面板宽度按当前模式算：大秘境取上半区（副本列＋右列）和职业过滤里宽的那个，不低于PANEL_MIN_WIDTH；
-- 团队副本取团本区和下面那几行里宽的那个，不低于RAID_PANEL_MIN_WIDTH。团本这边要的宽度短得多，
-- 两种模式合用一个宽度的话，团本面板左右会空出一大截。PVP没有副本列，取PVP那块和职业过滤里宽的那个，下限跟团本一样。
function BrowsePanel:UpdateSeasonPanelWidth()
    local inner, minWidth
    local mode = self.SeasonFilterPanel.mode
    if mode == 'raid' then
        inner = math.max(self.raidSectionNeedWidth, self.RaidBossBlock.needWidth, self.RaidExtra.needWidth)
        minWidth = RAID_PANEL_MIN_WIDTH
    elseif mode == 'pvp' then
        inner = math.max(self.PvpExtra.needWidth, self.SpecSection:GetWidth())
        minWidth = RAID_PANEL_MIN_WIDTH
    else
        inner = math.max(DUNGEON_COLUMN_WIDTH + self.DungeonExtra.needWidth, self.SpecSection:GetWidth())
        minWidth = PANEL_MIN_WIDTH
    end
    self.SeasonFilterPanel:SetWidth(math.max(minWidth, inner + CONTENT_MARGIN * 2 + INSET_WIDTH_PAD))
end

-- 团本格下面那几行（人数）离团本区的距离，UpdateSeasonFilterMode挂锚点时用。
local RAID_EXTRA_GAP = 10

-- 三种模式：团队副本（分类3）是raid，PvP四个分类（竞技场4、练习赛7、战场8、评级战场9，GroupFilter.IsPvpCategory）是pvp，
-- 别的分类一律dungeon（自定义PvP也算），
-- 所以按钮写什么、点开就是什么。各模式各存各的勾选，切来切去都还在。force：上半区刚重建过，没切模式也要重新锚、重算高度。
local MODE_TEXT = {
    dungeon = { button = L['大秘境'], tooltip = L['大秘过滤'], title = L['大秘境-条件过滤'] },
    raid = { button = L['团队副本'], tooltip = L['团本过滤'], title = L['团队副本-条件过滤'] },
    pvp = { button = L['PVP'], tooltip = L['PVP过滤'], title = L['PVP-条件过滤'] },
}

local function SeasonFilterModeFor(categoryId)
    if categoryId == 3 then
        return 'raid'
    elseif GroupFilter.IsPvpCategory(categoryId) then
        return 'pvp'
    end
    return 'dungeon'
end

function BrowsePanel:UpdateSeasonFilterMode(force)
    local panel = self.SeasonFilterPanel
    if not panel then
        return
    end
    local item = self.ActivityDropdown:GetItem()
    local categoryId = item and item.categoryId
    local mode = SeasonFilterModeFor(categoryId)
    -- 团本模式下BOSS过滤的列表换过版本（冒险指南这次才读到、或者读到的跟兜底表不一样）就重建那块，再按新高度重排。
    if mode == 'raid' and self.RaidBossBlock.version ~= select(2, GetSeasonRaidBosses()) then
        self:BuildRaidBossBlock()
        force = true
    end
    local text = MODE_TEXT[mode]
    local button = self.SeasonFilterButton
    if button then
        button:SetText(text.button)
        button:SetTooltip(text.tooltip)
    end
    self:UpdateTakeover()
    self:UpdatePvpScoreBox(categoryId)
    if panel.mode == mode and not force then
        return
    end
    panel.mode = mode
    panel.Label:SetText(text.title)
    local raid, pvp = mode == 'raid', mode == 'pvp'
    -- 副本框和右列只在大秘境；分割线和职业过滤大秘境、PVP都有，团队副本面板上不显示。
    for _, box in ipairs(self.FilterChecks) do
        box:SetShown(mode == 'dungeon')
    end
    self.DungeonExtra:SetShown(mode == 'dungeon')
    self.PvpExtra:SetShown(pvp)
    self.SpecSection:SetShown(not raid)
    self.SpecSeparator:SetShown(not raid)
    self.RaidSection:SetShown(raid)
    self.RaidExtra:SetShown(raid)
    self.RaidBossBlock:SetShown(raid)

    self:UpdateSeasonPanelWidth()
    if raid then
        -- 团本格 → BOSS过滤 → 人数，各隔RAID_EXTRA_GAP；BOSS过滤那块高0时不多隔。
        local block = self.RaidBossBlock
        local blockGap = block:GetHeight() > 0 and RAID_EXTRA_GAP or 0
        block:ClearAllPoints()
        block:SetPoint('TOPLEFT', self.RaidSection, 'BOTTOMLEFT', 0, -RAID_EXTRA_GAP)
        block:SetPoint('TOPRIGHT', self.RaidSection, 'BOTTOMRIGHT', 0, -RAID_EXTRA_GAP)
        self.RaidExtra:ClearAllPoints()
        self.RaidExtra:SetPoint('TOPLEFT', block, 'BOTTOMLEFT', 0, -blockGap)
        self.RaidExtra:SetPoint('TOPRIGHT', block, 'BOTTOMRIGHT', 0, -blockGap)
        panel:SetHeight(INSET_HEIGHT_PAD + CONTENT_MARGIN * 2
            + self.raidSectionHeight + RAID_EXTRA_GAP + block:GetHeight() + blockGap + self.RaidExtra:GetHeight())
    else
        -- 职业过滤接在垫块底下，垫块跟当前上半区一样高；那条线跟着挪到两块中间。
        local top = pvp and self.PvpExtra:GetHeight() or self.seasonTopHeight
        self.SpecSpacer:SetHeight(top)
        ApplicantFilterPanel.PlaceSeparator(self.SpecSeparator, -(CONTENT_MARGIN + top + SECTION_GAP / 2))
        panel:SetHeight(INSET_HEIGHT_PAD + CONTENT_MARGIN * 2 + top + SECTION_GAP + self.SpecSection:GetHeight())
    end
    self:UpdateLustWarning()
end

-- 成员和分数勾选
-- 建好的框按存档键挂在MemberFilterBoxes上，置灰时要找回来（UpdateTakeover）。
-- perCharacter的（坦克、治疗、输出、多选-或）存在角色存档，读写走Profile:GetRoleFilter/SetRoleFilter；
-- 其余（同职过滤）存在账号存档根上，走Profile:GetExtra/SetExtra。两边写了都发MEETINGSTONE_EXTRA_CHANGED，列表由BrowsePanel收了去刷。
local function CreateMemberFilter(self, point, MainPanel, x, text, DB_Name, tooltip, perCharacter)
    local get = perCharacter and Profile.GetRoleFilter or Profile.GetExtra
    local set = perCharacter and Profile.SetRoleFilter or Profile.SetExtra
    local TCount = UI:GetClass('CheckBox'):New(self)
    do
        TCount:SetSize(24, 24)
        TCount:SetPoint(point, MainPanel, x, 3)
        TCount:SetText(text)
        TCount:SetChecked(get(Profile, DB_Name))
        TCount:SetScript('OnClick', function()
            set(Profile, DB_Name, not get(Profile, DB_Name))
        end)
    end
    if tooltip then
        UI:Embed(TCount, 'Tooltip')
        TCount:SetTooltip(L["说明"], tooltip)
        TCount:SetTooltipAnchor("ANCHOR_BOTTOMRIGHT")
        -- 置灰时也要能看说明。
        TCount:SetMotionScriptsWhileDisabled(true)
        TCount.defaultTooltip = tooltip
    end
    self.MemberFilterBoxes = self.MemberFilterBoxes or {}
    self.MemberFilterBoxes[DB_Name] = TCount
end

-- SCORE开着时存分数下限（数字），关了存false；读的地方nil和false一样都当关。
-- 放在底栏“同职过滤”右边，锚在它的字后面：字多长（英文、繁中）都跟着往右排，不会叠上去。
-- 右下角的活动总数左边界接在这个框的字后面（见下），受限时那句黄字太长就截断，不跟它叠。
local function CreateScoreFilter(self, text, score)
    local DB_Name = 'SCORE'
    local filterScoreCheckBox = UI:GetClass('CheckBox'):New(self)
    do
        filterScoreCheckBox:SetSize(24, 24)
        filterScoreCheckBox:SetPoint('LEFT', self.MemberFilterBoxes.FILTER_JOB.Text, 'RIGHT', 10, 0)
        filterScoreCheckBox:SetText(text)
        filterScoreCheckBox:SetChecked(Profile:GetExtra(DB_Name))
        filterScoreCheckBox:SetScript("OnClick", function()
            if Profile:GetExtra(DB_Name) then
                Profile:SetExtra(DB_Name, false)
            else
                Profile:SetExtra(DB_Name, score)
            end
        end)
        UI:Embed(filterScoreCheckBox, 'Tooltip')
        filterScoreCheckBox:SetTooltip(L["说明"], L["过滤队长是0分的队伍, 可能有助于减少广告"])
        filterScoreCheckBox:SetTooltipAnchor("ANCHOR_TOPLEFT")
    end
    self.ActivityTotals:SetPoint('LEFT', filterScoreCheckBox.Text, 'RIGHT', 10, 0)
    self.ActivityTotals:SetWordWrap(false)
end

function BrowsePanel:CreateSeasonFilterButton()
    -- 多了一个按钮，整排往左让一格。
    self:PlaceRefreshButton(TOOLBAR_RIGHT_WITH_SEASON)
    local button = UI:CreatePressButton(self)
    do
        UI:Embed(button, 'Tooltip')
        button:SetTooltipAnchor('ANCHOR_RIGHT')
        button:SetTooltip(L['大秘过滤'])
        button:SetSize(83, 31)
        button:SetPoint('LEFT', self.RefreshButton, 'RIGHT', 0, 0)
        button:SetText(L['大秘境'])
        button:SetNormalFontObject('GameFontNormal')
        button:SetHighlightFontObject('GameFontHighlight')
        button:SetDisabledFontObject('GameFontDisable')
        local text = button:GetFontString()
        if text then
            text:ClearAllPoints()
            text:SetPoint('CENTER', 0, 0)
        end

        button:SetScript('OnClick', function()
            self:UpdateSeasonFilterMode()
            self:SwitchPanel(self.SeasonFilterPanel)
        end)
    end
    self.SeasonFilterButton = button
    self:UpdateSeasonFilterMode()
    self.AdvButton:SetPoint('LEFT', button, 'RIGHT', 0, 0)
    self.AdvButton:SetScript('OnClick', function()
        self:SwitchPanel(self.AdvFilterPanel)
    end)

    CreateMemberFilter(self, 'BOTTOMLEFT', MainPanel, 70, L['坦克'], 'FILTER_TANK', L["隐藏已有坦克职业的队伍，允许多选"], true)
    CreateMemberFilter(self, 'BOTTOMLEFT', MainPanel, 130, L['治疗'], 'FILTER_HEALTH', L["隐藏已有治疗职业的队伍，允许多选"], true)
    CreateMemberFilter(self, 'BOTTOMLEFT', MainPanel, 190, L['输出'], 'FILTER_DAMAGE', L["隐藏输出职业满的队伍，允许多选"], true)
    CreateMemberFilter(self, 'BOTTOMLEFT', MainPanel, 250, L['多选-"或"条件'], 'FILTER_MULTY',
        L['勾选时，显示需求任意一个左侧打钩职责的队伍。\n不勾选时，只显示同时需求左侧打钩职责的队伍。'], true)

    CreateMemberFilter(self, 'BOTTOM', MainPanel, 80, L['同职过滤'], 'FILTER_JOB',
        string.format(L["五人副本时，隐藏已有同职责%s的队伍"], UnitClass("player")))
    CreateScoreFilter(self, L['过滤队长0分队伍'], 1)
    self:UpdateTakeover()
    -- 这格留空：这排的框都直接锚在MainPanel上，没有谁锚着它。
end

function BrowsePanel:InitSeasonFilter()
    self:CreateSeasonFilterPanel()
    self:CreateSeasonFilterButton()
    -- 只登记一次：大秘境名单到了会把整个面板重建，那条路里CreateSeasonFilterPanel自己会重建团本区。
    AddSeasonRaidsListener(function()
        if not self.SeasonFilterPanel then
            return
        end
        self:BuildRaidSection()
        self:UpdateSeasonFilterMode(true)
        self.ActivityList:InvalidateFilter()
        self.ActivityList:Refresh()
        -- 名单上没了的难度从勾选里摘掉了（BuildRaidSection），可能是放宽。
        self:ServerFilterChanged()
    end)
end

-- 列表右边那几个面板一次只开一个。
function BrowsePanel:SwitchPanel(panel)
    local list = {
        self.SeasonFilterPanel,
        self.AdvFilterPanel,
    }
    for i, v in ipairs(list) do
        if v == panel then
            v:SetShown(not v:IsShown())
        else
            v:SetShown(false)
        end
    end
end
