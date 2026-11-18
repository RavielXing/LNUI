BuildEnv(...)

local BrowsePanel = Addon:GetModule('BrowsePanel')
local MainPanel = Addon:GetModule('MainPanel')
local Profile = Addon:GetModule('Profile')

local PANEL_MIN_WIDTH = 380
local RAID_PANEL_MIN_WIDTH = 280
local INSET_WIDTH_PAD = 10
local INSET_HEIGHT_PAD = 26 + 26
local CONTENT_MARGIN = 10
local SECTION_GAP = 8
local DUNGEON_ROW_HEIGHT = 20
local DUNGEON_COLUMN_WIDTH = 160
local CHECK_TEXT_LEFT = 22 + 2

BrowsePanel.SeasonLayout = {
    CONTENT_MARGIN = CONTENT_MARGIN,
    SECTION_GAP = SECTION_GAP,
    DUNGEON_COLUMN_WIDTH = DUNGEON_COLUMN_WIDTH,
    CHECK_TEXT_LEFT = CHECK_TEXT_LEFT,
}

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
        Box:SetWidth(DUNGEON_COLUMN_WIDTH)
        if i == 1 then
            Box:SetPoint('TOPLEFT', CONTENT_MARGIN, -CONTENT_MARGIN)
        else
            Box:SetPoint('TOPLEFT', self.FilterChecks[i - 1], 'BOTTOMLEFT')
        end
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

local function BuildTopAndSpec(self, panel, Dungeons)
    self:BuildDungeonExtra()
    self:BuildPvpExtra()
    self.seasonTopHeight = math.max(#Dungeons * DUNGEON_ROW_HEIGHT, self.DungeonExtra:GetHeight())
    local spacer = CreateFrame('Frame', nil, panel.Inset)
    spacer:SetPoint('TOPLEFT', CONTENT_MARGIN, -CONTENT_MARGIN)
    spacer:SetSize(1, self.seasonTopHeight)
    self.SpecSpacer = spacer
    self.SpecSeparator = ApplicantFilterPanel.CreateSeparator(panel.Inset,
        -(CONTENT_MARGIN + self.seasonTopHeight + SECTION_GAP / 2))
    self:BuildSpecSection()
end

local function CreateResetButton(self, panel)
    local ResetFilterButton = CreateFrame('Button', nil, panel, 'UIPanelButtonTemplate')
    do
        ResetFilterButton:SetSize(160, 22)
        ResetFilterButton:SetPoint('BOTTOM', panel, 'BOTTOM', 0, 3)
        ResetFilterButton:SetText(L['重置'])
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
    self.SeasonFilter = nil
    CreateResetButton(self, panel)

    self:BuildRaidSection()
    self:BuildRaidExtra()
    self:BuildRaidBossBlock()
    self:UpdateSeasonFilterMode(true)
end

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

local RAID_EXTRA_GAP = 10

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
        local top = pvp and self.PvpExtra:GetHeight() or self.seasonTopHeight
        self.SpecSpacer:SetHeight(top)
        ApplicantFilterPanel.PlaceSeparator(self.SpecSeparator, -(CONTENT_MARGIN + top + SECTION_GAP / 2))
        panel:SetHeight(INSET_HEIGHT_PAD + CONTENT_MARGIN * 2 + top + SECTION_GAP + self.SpecSection:GetHeight())
    end
    self:UpdateLustWarning()
end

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
        TCount:SetMotionScriptsWhileDisabled(true)
        TCount.defaultTooltip = tooltip
    end
    self.MemberFilterBoxes = self.MemberFilterBoxes or {}
    self.MemberFilterBoxes[DB_Name] = TCount
end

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
    self.RefreshButton:SetPoint('TOPRIGHT', MainPanel, 'TOPRIGHT', -180, -38)
    local button = CreateFrame('Button', nil, self, 'UIMenuButtonStretchTemplate')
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
end

function BrowsePanel:InitSeasonFilter()
    self:CreateSeasonFilterPanel()
    self:CreateSeasonFilterButton()
    AddSeasonRaidsListener(function()
        if not self.SeasonFilterPanel then
            return
        end
        self:BuildRaidSection()
        self:UpdateSeasonFilterMode(true)
        self.ActivityList:InvalidateFilter()
        self.ActivityList:Refresh()
        self:ServerFilterChanged()
    end)
end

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
