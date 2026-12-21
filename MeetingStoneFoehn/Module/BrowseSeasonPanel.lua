-- 浏览页右边的赛季和职业面板：面板骨架、宽度、三种模式切换、底栏的职责开关和大秘境按钮。
-- 只定义BrowsePanel的方法；BrowseFilter的加载门调InitSeasonFilter才装上。
BuildEnv(...)

local BrowsePanel = Addon:GetModule('BrowsePanel')
local MainPanel = Addon:GetModule('MainPanel')
local Profile = Addon:GetModule('Profile')

-- 赛季和职业面板
-- 左边一列是副本，顶上一行正选/反向：正选只显示勾上的副本，反向不显示勾上的副本，一个都没勾就是不按副本过滤；
-- 右边一列是人数、同职、嗜血、逃兵、队长评分，从内容顶开始，跟正选/反向那行对齐；下面是职业过滤（需要、不要，每个职业一行）。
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
-- 副本列和右列之间的空，中间画一条竖线。英文副本名截断后最长到副本列右边差2，线两边都还留4、5。
local COLUMN_GAP = 8
-- 右列从哪儿开始。
local DUNGEON_EXTRA_LEFT = CONTENT_MARGIN + DUNGEON_COLUMN_WIDTH + COLUMN_GAP
-- 副本列从哪儿开始：内容边距再让出正选/反向那一行（行高跟副本行一样）。右列不让，从内容顶开始。
local DUNGEON_TOP = CONTENT_MARGIN + DUNGEON_ROW_HEIGHT
-- 集合石自建CheckBox的勾选框宽22，字在它右边2处开始。
local CHECK_TEXT_LEFT = 22 + 2

-- 刷新在最右，右边离主窗右边的边距；旧布局里通用过滤在最右，其右边缘距右边 180-83*2=14（BrowsePanel:PlaceRefreshButton）。
local TOOLBAR_RIGHT_WITH_SEASON = 14
-- 底栏“过滤队长0分队伍”的勾选框中心离主窗底边中点往右多远。
local SCORE_FILTER_X = 80

-- 上面几个尺寸BrowseSeasonSections.lua、BrowseGroupFilterRows.lua也要用，只在这儿定一次。
BrowsePanel.SeasonLayout = {
    CONTENT_MARGIN = CONTENT_MARGIN,
    DUNGEON_EXTRA_LEFT = DUNGEON_EXTRA_LEFT,
    SECTION_GAP = SECTION_GAP,
    CHECK_TEXT_LEFT = CHECK_TEXT_LEFT,
}

-- 面板骨架：底板、关闭按钮、标题，打开时按需重建职业过滤、切模式。建出来是关着的。
local function CreatePanelFrame(self)
    local panel = CreateFrame('Frame', nil, self, 'SimplePanelTemplate')

    do
        UI:Embed(panel, 'Refresh')

        -- 上沿跟主窗上边框齐，补3；三种模式只改高宽，只锚上边，切模式只动底边。名单晚到整块重建时也走这里。
        panel:SetPoint('TOPLEFT', MainPanel, 'TOPRIGHT', 0, 3)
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
    -- 开关走UI:SetSlideShown（滑出淡入），点叉也是。
    UI:EnableSlide(panel)
    return panel
end

-- 正选/反向两个圈，样式跟职业过滤的需要/不要一样。选的是哪个记在self.SeasonFilterExclude（反向为true），
-- 跟副本勾选一样只在本次登录有效：面板重建（真名单到了）照旧，重载回正选。
local SEASON_MODE_TEXT = {
    include = { L['正选'], L['只显示勾上的副本'] },
    exclude = { L['反向'], L['勾上的副本不显示，没勾的照常显示'] },
}
-- 两个圈之间的空，跟需要/不要那行一样（圈宽16+字前3，后面再空16）。
local SEASON_MODE_GAP = 16

local function CreateSeasonModeRadio(row, key, onClick)
    local text, tip = SEASON_MODE_TEXT[key][1], SEASON_MODE_TEXT[key][2]
    local radio = ApplicantFilterPanel.CreateRadio(row, text)
    radio:SetScript('OnClick', onClick)
    radio:SetScript('OnEnter', function(r)
        GameTooltip:SetOwner(r, 'ANCHOR_RIGHT')
        GameTooltip:SetText(text)
        GameTooltip:AddLine(tip, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    radio:SetScript('OnLeave', GameTooltip_Hide)
    return radio
end

local function CreateSeasonModeRow(self, panel)
    local row = CreateFrame('Frame', nil, panel.Inset)
    row:SetPoint('TOPLEFT', CONTENT_MARGIN, -CONTENT_MARGIN)
    row:SetSize(DUNGEON_COLUMN_WIDTH, DUNGEON_ROW_HEIGHT)
    local include = CreateSeasonModeRadio(row, 'include', function()
        self:SetSeasonFilterExclude(false)
    end)
    include:SetPoint('LEFT', 0, 0)
    local exclude = CreateSeasonModeRadio(row, 'exclude', function()
        self:SetSeasonFilterExclude(true)
    end)
    exclude:SetPoint('LEFT', 16 + 3 + math.ceil(include.label:GetStringWidth()) + SEASON_MODE_GAP, 0)
    self.SeasonModeRow = row
    self.SeasonModeRadios = { include = include, exclude = exclude }
    self:RefreshSeasonModeRadios()
end

-- 圈的亮暗按self.SeasonFilterExclude重算：CheckButton点一下自己会翻，点已经选着的那个也会把它点灭。
function BrowsePanel:RefreshSeasonModeRadios()
    local radios = self.SeasonModeRadios
    if radios then
        radios.include:SetChecked(not self.SeasonFilterExclude)
        radios.exclude:SetChecked(self.SeasonFilterExclude == true)
    end
end

-- 切正选/反向：勾选一个不动，只换判定。没勾任何副本、或者当前不是地下城分类时两种一样，不刷也不搜。
-- 有勾选时结果整个换了一批，当场按新条件搜一次（这是点击，能搜），跟刷新按钮同一条路（DoSearch），受限、菜单、节流照它的规矩；
-- 刷新按钮还在2秒冷却里就不搜，跟别的过滤变化一样让刷新按钮闪（ServerFilterChanged），没搜出去的也一样。
function BrowsePanel:SetSeasonFilterExclude(exclude)
    exclude = exclude or nil
    local changed = self.SeasonFilterExclude ~= exclude
    self.SeasonFilterExclude = exclude
    self:RefreshSeasonModeRadios()
    if not changed or not self.SeasonFilter then
        return
    end
    -- 副本勾选只在地下城分类起作用（BrowseFilter和ServerFilter.Build都只认它）。任务、地下堡、自定义用的也是这块面板，
    -- 在那几类下切换，列表和下推参数都不变，不刷也不搜。
    local item = self.ActivityDropdown:GetItem()
    if not item or item.categoryId ~= 2 then
        return
    end
    self.ActivityList:InvalidateFilter()
    self.ActivityList:Refresh()
    if self.disableRefreshTimer or not self:DoSearch() then
        self:ServerFilterChanged()
    end
end

-- 左边一列副本，一个副本一个勾选框；勾选结果记在self.SeasonFilter。
local function CreateDungeonChecks(self, panel, Dungeons)
    CreateSeasonModeRow(self, panel)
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
            Box:SetPoint('TOPLEFT', CONTENT_MARGIN, -DUNGEON_TOP)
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
        -- 玩家正开着这块面板时真名单到了：重建以后照样开着（重建出来的面板默认是关的）。正在收的不算开着。
        local wasShown = UI:IsSlideShown(self.SeasonFilterPanel)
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

-- 职业过滤接在副本列和右边那列里较高的那个底下（左列从正选/反向那行底下开始，右列从内容顶开始），副本少的赛季也不会压到右边。
-- PVP模式下接在PVP那块底下：垫块的高度和分割线的位置换模式时重设（UpdateSeasonFilterMode）。
local function BuildTopAndSpec(self, panel, Dungeons)
    self:BuildDungeonExtra()
    self:BuildPvpExtra()
    self.seasonTopHeight = math.max(DUNGEON_TOP - CONTENT_MARGIN + #Dungeons * DUNGEON_ROW_HEIGHT,
        self.DungeonExtra:GetHeight())
    local spacer = CreateFrame('Frame', nil, panel.Inset)
    spacer:SetPoint('TOPLEFT', CONTENT_MARGIN, -CONTENT_MARGIN)
    spacer:SetSize(1, self.seasonTopHeight)
    self.SpecSpacer = spacer
    -- 上半区和职业过滤之间一条横线，跟申请人过滤面板的分段线一个样子，画在两块中间的空当里，不占高度。
    -- 每个面板只画一次：职业过滤会单独重建（BuildSpecSection），线不跟着重建，就叠不出第二条；换模式只挪不重画。
    self.SpecSeparator = ApplicantFilterPanel.CreateSeparator(panel.Inset,
        -(CONTENT_MARGIN + self.seasonTopHeight + SECTION_GAP / 2))
    -- 副本列和右列中间一条竖线，只在大秘境模式；两头各比上半区多出2（跟横线左右各比内容长2一样），位置在UpdateSeasonFilterMode里定。
    self.ColumnSeparator = ApplicantFilterPanel.CreateVerticalSeparator(panel.Inset)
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
                    self.SeasonFilterExclude = nil
                    self:RefreshSeasonModeRadios()
                    self:ResetGroupFilter(GroupFilter.DUNGEON, self.DungeonExtra)
                end
                local spec = GroupFilter.GetConfig(GroupFilter.SPEC)
                wipe(spec.specs)
                spec.mode = DEFAULT_CONFIG.extra.SPEC_FILTER.mode
                self:RefreshSpecChecks()
            end
            self:OnGroupFilterChanged()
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
    -- 团本面板两条横线：团本格和BOSS过滤之间、BOSS过滤和人数之间，只在团本模式，位置在UpdateSeasonFilterMode里定。
    -- 团本区、BOSS过滤会单独重建，线不跟着建，只挪。
    self.RaidSeparators = {
        ApplicantFilterPanel.CreateSeparator(panel.Inset, 0),
        ApplicantFilterPanel.CreateSeparator(panel.Inset, 0),
    }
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
        inner = math.max(DUNGEON_EXTRA_LEFT - CONTENT_MARGIN + self.DungeonExtra.needWidth, self.SpecSection:GetWidth())
        minWidth = PANEL_MIN_WIDTH
    end
    self.SeasonFilterPanel:SetWidth(math.max(minWidth, inner + CONTENT_MARGIN * 2 + INSET_WIDTH_PAD))
end

-- 团本格、BOSS过滤、人数三块之间的距离，横线画在正中，UpdateSeasonFilterMode挂锚点时用。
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
    self.SeasonModeRow:SetShown(mode == 'dungeon')
    self.ColumnSeparator:SetShown(mode == 'dungeon')
    self.DungeonExtra:SetShown(mode == 'dungeon')
    self.PvpExtra:SetShown(pvp)
    self.SpecSection:SetShown(not raid)
    self.SpecSeparator:SetShown(not raid)
    self.RaidSection:SetShown(raid)
    self.RaidExtra:SetShown(raid)
    self.RaidBossBlock:SetShown(raid)
    self.RaidSeparators[1]:SetShown(raid)
    self.RaidSeparators[2]:SetShown(raid)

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
        local sectionBottom = CONTENT_MARGIN + self.raidSectionHeight
        local blockBottom = sectionBottom + RAID_EXTRA_GAP + block:GetHeight()
        ApplicantFilterPanel.PlaceSeparator(self.RaidSeparators[1], -(sectionBottom + RAID_EXTRA_GAP / 2))
        -- BOSS过滤那块高0时（这个赛季没有BOSS表）它跟人数之间没有空当，第二条不画，第一条就隔开团本格和人数。
        ApplicantFilterPanel.PlaceSeparator(self.RaidSeparators[2], -(blockBottom + blockGap / 2))
        self.RaidSeparators[2]:SetShown(blockGap > 0)
        panel:SetHeight(INSET_HEIGHT_PAD + CONTENT_MARGIN + blockBottom + blockGap + self.RaidExtra:GetHeight())
    else
        -- 职业过滤接在垫块底下，垫块跟当前上半区一样高；那条线跟着挪到两块中间。
        local top = pvp and self.PvpExtra:GetHeight() or self.seasonTopHeight
        self.SpecSpacer:SetHeight(top)
        ApplicantFilterPanel.PlaceSeparator(self.SpecSeparator, -(CONTENT_MARGIN + top + SECTION_GAP / 2))
        if not pvp then
            ApplicantFilterPanel.PlaceVerticalSeparator(self.ColumnSeparator, DUNGEON_EXTRA_LEFT - COLUMN_GAP / 2 - 1,
                -(CONTENT_MARGIN - 2), -(CONTENT_MARGIN + top + 2))
        end
        panel:SetHeight(INSET_HEIGHT_PAD + CONTENT_MARGIN * 2 + top + SECTION_GAP + self.SpecSection:GetHeight())
    end
    self:UpdateLustWarning()
end

-- 底栏职责开关（坦克、治疗、输出、多选-或），每个角色一份，读写走Profile:GetRoleFilter/SetRoleFilter，
-- 写了发MEETINGSTONE_EXTRA_CHANGED，列表由BrowsePanel收了去刷。
-- 建好的框按存档键挂在MemberFilterBoxes上，置灰时要找回来（UpdateTakeover）。同职过滤在大秘境面板右列（BuildDungeonExtra）。
local function CreateMemberFilter(self, x, text, DB_Name, tooltip)
    local TCount = UI:GetClass('CheckBox'):New(self)
    do
        TCount:SetSize(24, 24)
        TCount:SetPoint('BOTTOMLEFT', MainPanel, x, 3)
        TCount:SetText(text)
        TCount:SetChecked(Profile:GetRoleFilter(DB_Name))
        TCount:SetScript('OnClick', function()
            Profile:SetRoleFilter(DB_Name, not Profile:GetRoleFilter(DB_Name))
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
-- 放在底栏中线右边SCORE_FILTER_X处（原来“同职过滤”的位置），跟职责开关同一条底边。
-- 右下角的活动总数左边界接在这个框的字后面（见下），受限时那句黄字太长就截断，不跟它叠。
local function CreateScoreFilter(self, text, score)
    local DB_Name = 'SCORE'
    local filterScoreCheckBox = UI:GetClass('CheckBox'):New(self)
    do
        filterScoreCheckBox:SetSize(24, 24)
        filterScoreCheckBox:SetPoint('BOTTOM', MainPanel, SCORE_FILTER_X, 3)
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
    -- 大秘境按钮夹在通用过滤和刷新之间，刷新仍钉在最右，缩进跟只有两个按钮时一致。
    self:PlaceRefreshButton(TOOLBAR_RIGHT_WITH_SEASON)
    local button = UI:CreatePressButton(self)
    do
        UI:Embed(button, 'Tooltip')
        button:SetTooltipAnchor('ANCHOR_RIGHT')
        button:SetTooltip(L['大秘过滤'])
        button:SetSize(83, 31)
        button:SetPoint('RIGHT', self.AdvButton, 'LEFT', 0, 0)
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
    self.AdvButton:SetPoint('RIGHT', self.RefreshButton, 'LEFT', 0, 0)
    -- 队友钥石按钮锚到大秘境按钮左边（它初始化时本按钮还没建，先挂在通用过滤左侧兜底）。
    if PartyKeystoneFrame and PartyKeystoneFrame.Button then
        PartyKeystoneFrame.Button:SetPoint('RIGHT', button, 'LEFT', 0, 0)
    end
    self.AdvButton:SetScript('OnClick', function()
        self:SwitchPanel(self.AdvFilterPanel)
    end)

    CreateMemberFilter(self, 70, L['坦克'], 'FILTER_TANK', L["隐藏已有坦克职业的队伍，允许多选"])
    CreateMemberFilter(self, 130, L['治疗'], 'FILTER_HEALTH', L["隐藏已有治疗职业的队伍，允许多选"])
    CreateMemberFilter(self, 190, L['输出'], 'FILTER_DAMAGE', L["隐藏输出职业满的队伍，允许多选"])
    CreateMemberFilter(self, 250, L['多选-"或"条件'], 'FILTER_MULTY',
        L['勾选时，显示需求任意一个左侧打钩职责的队伍。\n不勾选时，只显示同时需求左侧打钩职责的队伍。'])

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

-- 列表右边那几个面板一次只开一个。显隐走UI:SetSlideShown（滑出淡入，动画关着时瞬变）。
function BrowsePanel:SwitchPanel(panel)
    local list = {
        self.SeasonFilterPanel,
        self.AdvFilterPanel,
    }
    for i, v in ipairs(list) do
        if v == panel then
            UI:SetSlideShown(v, not UI:IsSlideShown(v))
        else
            UI:SetSlideShown(v, false)
        end
    end
end
