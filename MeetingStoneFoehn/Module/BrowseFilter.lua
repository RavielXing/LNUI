BuildEnv(...)

local function Run()
    local BrowsePanel = Addon:GetModule('BrowsePanel')
    local MainPanel = Addon:GetModule('MainPanel')
    local Profile = Addon:GetModule('Profile')

    local function InitSavedData()
        Profile:RebuildBlockMaps()
    end

    if not Profile.blockMap or not next(Profile.blockMap) then
        Profile:NormBlockList()
    end
    InitSavedData()

    local ROLE_FILTERS = Profile:GetRoleFilters()
    local NO_TAKEOVER = {}
    local function ComputeMyClass()
        local _, myclass = UnitClass("player")
        return myclass
    end
    local function ComputeMyRole()
        local spec = C_SpecializationInfo.GetSpecialization()
        local roleFn = GetSpecializationRole or (C_SpecializationInfo and C_SpecializationInfo.GetSpecializationRole)
        return spec and roleFn and roleFn(spec)
    end
    local function CheckJobsFilter(data, tcount, hcount, dcount, ignore_same_job, activity, takeover)
        takeover = takeover or NO_TAKEOVER
        if ignore_same_job and MEETINGSTONE_UI_DB.FILTER_JOB then
            local myclass = BrowsePanel:RoundValue('myClass', ComputeMyClass)
            local myrole = BrowsePanel:RoundValue('myRole', ComputeMyRole)
            local roles = activity:GetMemberRoles()
            for i = 1, activity:GetNumMembers() do
                local entry = roles[i]
                if myrole and entry and entry.role == myrole and entry.class == myclass then
                    return false
                end
            end
        end
        local useTank = ROLE_FILTERS.FILTER_TANK and not takeover.TANK
        local useHealer = ROLE_FILTERS.FILTER_HEALTH and not takeover.HEALER
        local useDamage = ROLE_FILTERS.FILTER_DAMAGE and not takeover.DAMAGER
        if ROLE_FILTERS.FILTER_MULTY then
            local show = false
            if not useTank and not useHealer and not useDamage then
                show = true
            end
            if useTank and data.TANK < tcount then
                show = true
            end
            if useHealer and data.HEALER < hcount then
                show = true
            end
            if useDamage and data.DAMAGER < dcount then
                show = true
            end
            return show
        else
            if useTank and data.TANK >= tcount then
                return false
            end
            if useHealer and data.HEALER >= hcount then
                return false
            end
            if useDamage and data.DAMAGER >= dcount then
                return false
            end
            return true
        end
    end
    local function CheckPVPJobsFilter(data, hcount, dcount)
        if ROLE_FILTERS.FILTER_HEALTH and data.HEALER >= hcount then
            return false
        end
        if (ROLE_FILTERS.FILTER_TANK or ROLE_FILTERS.FILTER_DAMAGE) and data.TANK + data.DAMAGER >= dcount then
            return false
        end
        return true
    end

    local origActivityFilter = BrowsePanel.ActivityList.GetFilter and BrowsePanel.ActivityList:GetFilter()
        or BrowsePanel.ActivityList.filter
    local function GetActivityItem()
        return BrowsePanel.ActivityDropdown:GetItem()
    end
    BrowsePanel.ActivityList:RegisterFilter(function(activity, ...)
        local leader = activity:GetLeader()
        if leader == nil then
            return false
        end
        if activity:IsApplication() and not activity:IsApplicationFinished() then
            return true
        end
        local leaderKey = Profile:BlockKey(leader)
        if leaderKey and BrowsePanel.IgnoreLeaderOnly[leaderKey] then
            return false
        end

        if GroupFilter.IsDeclinedHidden(activity) then
            return false
        end

        if activity:IsSelf() or activity:IsInActivity() or activity:IsApplication() then
            return true
        end
        if GroupFilter.IsDescribedHidden(activity) then
            return false
        end
        local activityItem = BrowsePanel:RoundValue('activityItem', GetActivityItem)
        local categoryId = activityItem and activityItem.categoryId
        if categoryId and categoryId ~= activity:GetCategoryID() then
            return false
        end


        if origActivityFilter and not origActivityFilter(activity, ...) then
            return false
        end
        if categoryId == 2 and not GroupFilter.ScorePasses(activity, GroupFilter.GetConfig(GroupFilter.DUNGEON)) then
            return false
        end
        if categoryId == 2 and not GroupFilter.LeaverPasses(activity, GroupFilter.GetConfig(GroupFilter.DUNGEON)) then
            return false
        end
        if GroupFilter.IsRatedPvpCategory(categoryId)
            and not GroupFilter.PvpScorePasses(activity, GroupFilter.GetConfig(GroupFilter.PVP)) then
            return false
        end
        if categoryId == 2 and BrowsePanel.SeasonFilter and (not BrowsePanel.SeasonFilter[activity:GetGroupID()] or not activity:IsMythicPlusActivity()) then
            return false
        end
        if categoryId == 3 then
            if BrowsePanel.RaidFilter and not BrowsePanel.RaidFilter[activity:GetActivityID()] then
                return false
            end
            if not GroupFilter.BossPasses(activity, GroupFilter.GetConfig(GroupFilter.RAID)) then
                return false
            end
        end
        local data = activity:GetMemberCounts()
        if data then
            if not activityItem then
                return
            end
            local activityId = activityItem.activityId
            local groupId = activity:GetGroupID()

            if categoryId ~= activity:GetCategoryID() then
                return false
            end
            if categoryId == 2 then
                local config = GroupFilter.GetConfig(GroupFilter.DUNGEON)
                if not GroupFilter.CountsPass(data, config) or not GroupFilter.LustPasses(activity, config) then
                    return false
                end
                if not CheckJobsFilter(data, 1, 1, 3, true, activity, GroupFilter.GetRoleTakeover(2)) then
                    return false
                end
            elseif categoryId == 3 then
                if not GroupFilter.CountsPass(data, GroupFilter.GetConfig(GroupFilter.RAID)) then
                    return false
                end
                if not CheckJobsFilter(data, 2, 6, 22, nil, activity, GroupFilter.GetRoleTakeover(3)) then
                    return false
                end
            elseif GroupFilter.IsPvpCategory(categoryId) then
                if not GroupFilter.CountsPass(data, GroupFilter.GetConfig(GroupFilter.PVP)) then
                    return false
                end
                if not next(GroupFilter.GetRoleTakeover(categoryId)) then
                    if categoryId == 9 then
                        if not CheckPVPJobsFilter(data, 3, 7) then
                            return false
                        end
                    elseif activityId == 6 then
                        if not CheckPVPJobsFilter(data, 1, 2) then
                            return false
                        end
                    elseif activityId == 7 then
                        if not CheckPVPJobsFilter(data, 1, 3) then
                            return false
                        end
                    end
                end
            else
                for i, v in ipairs(BrowsePanel:RoundValue('seasonDungeons', GetCurrentSeasonDungeons)) do
                    if groupId == v then
                        if not CheckJobsFilter(data, 1, 1, 3, true, activity) then
                            return false
                        end
                    end
                end
            end
        end

        local title = activity:GetSummary()
        if BrowsePanel.IgnoreWithTitle[title] then
            local isNew = Profile:Block(leader, Profile.BLOCK_TITLE)
            if isNew and MEETINGSTONE_UI_DB.IGNORE_TIPS_LOG then
                System:Log(string.format(L['因为标题「%s」在屏蔽列表里, 队长 %s 已被自动加入屏蔽名单'], title, leader))
            end
            return false
        end
        if leaderKey and BrowsePanel.IgnoreWithLeader[leaderKey] then
            return false
        end

        if MEETINGSTONE_UI_DB['SCORE'] then
            if not activity:GetLeaderScore() or activity:GetLeaderScore() < MEETINGSTONE_UI_DB['SCORE'] then
                return false
            end
        end

        if GroupFilter.IsInitialSpecHidden(activity) then
            return false
        end

        if categoryId ~= 3 and not GroupFilter.SpecPasses(activity, GroupFilter.GetConfig(GroupFilter.SPEC)) then
            return false
        end
        return origActivityFilter ~= nil or activity:Match(...)
    end)

    local PANEL_MIN_WIDTH = 380
    local RAID_PANEL_MIN_WIDTH = 280
    local INSET_WIDTH_PAD = 10
    local INSET_HEIGHT_PAD = 26 + 26
    local CONTENT_MARGIN = 10
    local SECTION_GAP = 8
    local DUNGEON_ROW_HEIGHT = 20
    local DUNGEON_COLUMN_WIDTH = 160
    local EXTRA_ROW_HEIGHT = 26
    local MODE_ROW_HEIGHT = 24
    local SPEC_ROW_HEIGHT = 20
    local RADIO_WIDTH = 16 + 3
    local SPEC_COLUMN_GAP = 8
    local CHECK_TEXT_LEFT = 22 + 2

    function BrowsePanel:CreateSeasonFilterPanel()
        local Dungeons = GetCurrentSeasonDungeons()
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

        self.FilterChecks = {}

        for i, groupId in ipairs(Dungeons) do
            if not self.SeasonFilter then
                self.SeasonFilter = {}
            end
            local groupInfo = C_LFGList.GetActivityGroupInfo(groupId)
            local v = groupInfo or ""

            local Box = Addon:GetClass('CheckBox'):New(panel.Inset)
            Box.Check:SetText(v)
            local text = v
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

        self.SeasonFilter = nil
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

        self:BuildRaidSection()
        self:BuildRaidExtra()
        self:BuildRaidBossBlock()
        self:UpdateSeasonFilterMode(true)
    end

    local function RadioWidth(radio)
        return RADIO_WIDTH + math.ceil(radio.label:GetStringWidth()) + SPEC_COLUMN_GAP
    end

    function BrowsePanel:BuildSpecSection()
        local panel = self.SeasonFilterPanel
        if self.SpecSection then
            self.SpecSection:Hide()
        end
        local t = ApplicantFilter.GetSpecTable()
        local config = GroupFilter.GetConfig(GroupFilter.SPEC)
        if next(t.specInfo) then
            for specID in pairs(config.specs) do
                if not t.specInfo[specID] then
                    config.specs[specID] = nil
                end
            end
        end

        local CreateRadio = ApplicantFilterPanel.CreateRadio
        local section = CreateFrame('Frame', nil, panel.Inset)
        section:SetPoint('TOPLEFT', self.SpecSpacer, 'BOTTOMLEFT', 0, -SECTION_GAP)

        local need = CreateRadio(section, L['需要'])
        need:SetPoint('TOPLEFT', 0, 0)
        need:SetScript('OnClick', function()
            self:UpdateSpecFilter(function(c) c.mode = 'need' end)
        end)
        local avoid = CreateRadio(section, L['不要'])
        avoid:SetPoint('TOPLEFT', RadioWidth(need) + SPEC_COLUMN_GAP, 0)
        avoid:SetScript('OnClick', function()
            self:UpdateSpecFilter(function(c) c.mode = 'avoid' end)
        end)

        local classRadios, specRadios, rows = {}, {}, {}
        local classWidth = 0
        for _, class in ipairs(t.classes) do
            local color = RAID_CLASS_COLORS[class.classFile]
            local radio = CreateRadio(section, color and format('|c%s%s|r', color.colorStr, class.name) or class.name)
            radio:SetScript('OnClick', function()
                self:UpdateSpecFilter(function(c) ApplicantFilter.ToggleSpecs(c.specs, class.specs) end)
            end)
            classRadios[class] = radio
            classWidth = math.max(classWidth, RadioWidth(radio))
            local row = { radio = radio, specs = {}, widths = {} }
            for i, specID in ipairs(class.specs) do
                local specRadio = CreateRadio(section, t.specInfo[specID].name)
                specRadio:SetScript('OnClick', function()
                    self:UpdateSpecFilter(function(c) c.specs[specID] = not c.specs[specID] or nil end)
                end)
                specRadios[specID] = specRadio
                row.specs[i] = specRadio
                row.widths[i] = RadioWidth(specRadio)
            end
            rows[#rows + 1] = row
        end
        local width = 0
        for _, row in ipairs(rows) do
            local rowWidth = classWidth
            for _, w in ipairs(row.widths) do
                rowWidth = rowWidth + w
            end
            row.width = rowWidth
            width = math.max(width, rowWidth)
        end
        for r, row in ipairs(rows) do
            local y = -(MODE_ROW_HEIGHT + (r - 1) * SPEC_ROW_HEIGHT)
            row.radio:SetPoint('TOPLEFT', 0, y)
            local x = classWidth
            for i, specRadio in ipairs(row.specs) do
                specRadio:SetPoint('TOPLEFT', x, y)
                x = x + row.widths[i]
            end
        end
        section:SetSize(math.max(width, RadioWidth(need) + SPEC_COLUMN_GAP + RadioWidth(avoid)),
            MODE_ROW_HEIGHT + #rows * SPEC_ROW_HEIGHT)

        self.SpecSection = section
        self.specRadios = { need = need, avoid = avoid, classes = classRadios, specs = specRadios }
        self.specSectionEmpty = #t.classes == 0
        self:RefreshSpecChecks()
    end

    function BrowsePanel:UpdateSpecFilter(change)
        change(GroupFilter.GetConfig(GroupFilter.SPEC))
        self:RefreshSpecChecks()
        self:UpdateLustWarning()
        self.ActivityList:InvalidateFilter()
        self.ActivityList:Refresh()
    end

    function BrowsePanel:RefreshSpecChecks()
        local radios = self.specRadios
        if not radios then
            return
        end
        local config = GroupFilter.GetConfig(GroupFilter.SPEC)
        radios.need:SetChecked(config.mode == 'need')
        radios.avoid:SetChecked(config.mode == 'avoid')
        for class, radio in pairs(radios.classes) do
            radio:SetChecked(ApplicantFilter.AllSelected(config.specs, class.specs))
        end
        for specID, radio in pairs(radios.specs) do
            radio:SetChecked(config.specs[specID] == true)
        end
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

    local RAID_HEADER_HEIGHT = 18
    local RAID_ROW_HEIGHT = 22
    local RAID_COLUMN_WIDTH = 45
    local RAID_NAME_GAP = 8
    local RAID_COLUMN_TITLES = { PLAYER_DIFFICULTY1, PLAYER_DIFFICULTY2, PLAYER_DIFFICULTY6 }

    function BrowsePanel:SetRaidFilter(activityId, checked)
        if checked then
            self.RaidFilter = self.RaidFilter or {}
            self.RaidFilter[activityId] = true
        elseif self.RaidFilter then
            self.RaidFilter[activityId] = nil
            if not next(self.RaidFilter) then
                self.RaidFilter = nil
            end
        end
        self.ActivityList:InvalidateFilter()
        self.ActivityList:Refresh()
        self:ServerFilterChanged()
    end

    function BrowsePanel:BuildRaidSection()
        local panel = self.SeasonFilterPanel
        if self.RaidSection then
            self.RaidSection:Hide()
        end
        local raids = GetCurrentSeasonRaids()
        local section = CreateFrame('Frame', nil, panel.Inset)
        section:SetPoint('TOPLEFT', CONTENT_MARGIN, -CONTENT_MARGIN)
        section:SetPoint('TOPRIGHT', -CONTENT_MARGIN, -CONTENT_MARGIN)

        for column, title in ipairs(RAID_COLUMN_TITLES) do
            local text = section:CreateFontString(nil, 'ARTWORK', 'GameFontNormalSmall')
            text:SetPoint('TOP', section, 'TOPRIGHT', -(3.5 - column) * RAID_COLUMN_WIDTH, 0)
            text:SetText(title)
        end

        self.RaidChecks = {}
        local listed = {}
        local nameWidth = 0
        for i, raid in ipairs(raids) do
            local y = -(RAID_HEADER_HEIGHT + (i - 1) * RAID_ROW_HEIGHT)
            local name = section:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
            name:SetPoint('TOPLEFT', 2, y - 5)
            name:SetPoint('RIGHT', section, 'RIGHT', -3 * RAID_COLUMN_WIDTH, 0)
            name:SetJustifyH('LEFT')
            name:SetWordWrap(false)
            name:SetText(raid.name or '')
            nameWidth = math.max(nameWidth, math.ceil(name:GetUnboundedStringWidth()))
            for column = 1, 3 do
                local activityId = raid[column]
                if activityId then
                    listed[activityId] = true
                    local box = Addon:GetClass('CheckBox'):New(section)
                    box:SetSize(22, 20)
                    box:SetPoint('TOPLEFT', section, 'TOPRIGHT', -(4 - column) * RAID_COLUMN_WIDTH + (RAID_COLUMN_WIDTH - 22) / 2, y)
                    box.Check:SetChecked(self.RaidFilter and self.RaidFilter[activityId] or false)
                    box:SetCallback('OnChanged', function(b)
                        self:SetRaidFilter(activityId, b.Check:GetChecked())
                    end)
                    table.insert(self.RaidChecks, box)
                end
            end
        end
        local height = RAID_HEADER_HEIGHT + #raids * RAID_ROW_HEIGHT
        if #raids == 0 then
            local empty = section:CreateFontString(nil, 'ARTWORK', 'GameFontDisableSmall')
            empty:SetPoint('TOPLEFT', 2, -RAID_HEADER_HEIGHT - 5)
            empty:SetText(L['暂无'])
            nameWidth = math.ceil(empty:GetUnboundedStringWidth())
            height = height + RAID_ROW_HEIGHT
        end
        section:SetHeight(height)
        self.raidSectionNeedWidth = 2 + nameWidth + RAID_NAME_GAP + 3 * RAID_COLUMN_WIDTH

        if self.RaidFilter then
            for activityId in pairs(self.RaidFilter) do
                if not listed[activityId] then
                    self.RaidFilter[activityId] = nil
                end
            end
            if not next(self.RaidFilter) then
                self.RaidFilter = nil
            end
        end

        self.RaidSection = section
        self.raidSectionHeight = height
    end

    local ROLE_ROW_TEXT = { tank = L['坦克人数'], healer = L['治疗人数'], damage = L['输出人数'] }

    function BrowsePanel:OnGroupFilterChanged()
        self:UpdateTakeover()
        self:UpdateLustWarning()
        self.ActivityList:InvalidateFilter()
        self.ActivityList:Refresh()
        self:ServerFilterChanged()
    end

    local function AddRangeRow(self, extra, key, field, text, maxValue, tooltip)
        local row = Addon:GetClass('RangeCheckRow'):New(extra)
        row:SetHeight(22)
        row:SetPoint('TOPLEFT', 0, -#extra.rows * EXTRA_ROW_HEIGHT)
        row:SetPoint('RIGHT')
        row:SetText(text)
        row:SetMinMaxValues(0, maxValue)
        row:SetTooltip(text, tooltip)
        local config = GroupFilter.GetConfig(key)
        row:SetValues(config[field .. 'On'], config[field .. 'Min'], config[field .. 'Max'])
        row:SetCallback('OnChanged', function(r)
            local c = GroupFilter.GetConfig(key)
            local on, low, high = r:GetValues()
            if low == nil then
                low = false
            end
            if high == nil then
                high = false
            end
            c[field .. 'On'], c[field .. 'Min'], c[field .. 'Max'] = on, low, high
            self:OnGroupFilterChanged()
        end)
        row.field = field
        table.insert(extra.rows, row)
        return row
    end

    local function AddCheckRow(self, extra, text, checked, onChanged, tooltip)
        local box = Addon:GetClass('CheckBox'):New(extra)
        box:SetHeight(20)
        box:SetPoint('TOPLEFT', 0, -#extra.rows * EXTRA_ROW_HEIGHT - 1)
        box:SetPoint('RIGHT')
        box.Check:SetText(text)
        box.Check:SetChecked(checked and true or false)
        box.Check:SetHitRectInsets(0, -120, 0, 0)
        UI:Embed(box.Check, 'Tooltip')
        box.Check:SetTooltipAnchor('ANCHOR_RIGHT')
        box.Check:SetTooltip(text, tooltip)
        box:SetCallback('OnChanged', function(b)
            onChanged(b.Check:GetChecked() and true or false)
            self:OnGroupFilterChanged()
        end)
        table.insert(extra.rows, box)
        return box
    end

    local function AddRoleRows(self, extra, key, maxValue)
        for _, item in ipairs(GroupFilter.ROLES) do
            local text = ROLE_ROW_TEXT[item.key]
            AddRangeRow(self, extra, key, item.key, text, maxValue,
                format(L['只显示%s在这个范围内的队伍。空着的一边不限；没选职责的人不计入；读不到人数时不隐藏。'], text))
        end
    end

    local function FinishExtra(extra)
        local labelWidth = 0
        for _, row in ipairs(extra.rows) do
            if row.field then
                labelWidth = math.max(labelWidth, row:GetTextWidth() + 2)
            end
        end
        local needWidth = 0
        for _, row in ipairs(extra.rows) do
            if row.field then
                row:SetLabelWidth(labelWidth)
                needWidth = math.max(needWidth, row:GetWidthFor(labelWidth))
            else
                needWidth = math.max(needWidth, CHECK_TEXT_LEFT + math.ceil(row.Check:GetFontString():GetStringWidth()))
            end
        end
        extra.needWidth = needWidth
        extra:SetHeight(#extra.rows * EXTRA_ROW_HEIGHT)
    end

    local SCORE_BOX_MAX = 9999
    local SCORE_BOX_HEIGHT = 60
    local SCORE_BOX_INPUT_WIDTH = 22 + 60 + 5 + 8 + 5 + 60

    local function FillScoreBox(box, config)
        box.filling = true
        box.MinBox:SetText(config.scoreMin and tostring(config.scoreMin) or '')
        box.MaxBox:SetText(config.scoreMax and tostring(config.scoreMax) or '')
        box.Check:SetChecked(config.scoreOn and true or false)
        box.filling = nil
    end

    local function AddScoreBox(self, extra, key, text)
        local box = Addon:GetClass('FilterBox'):New(extra)
        box:SetPoint('TOPLEFT', 0, -#extra.rows * EXTRA_ROW_HEIGHT)
        box:SetPoint('RIGHT')
        box.Check:SetText(text)
        box.MinBox:SetMinMaxValues(0, SCORE_BOX_MAX)
        box.MaxBox:SetMinMaxValues(0, SCORE_BOX_MAX)
        box.MinBox:SetValueStep(1)
        box.MaxBox:SetValueStep(1)
        FillScoreBox(box, GroupFilter.GetConfig(key))
        local baseUpdateCheck = box.UpdateCheck
        box.lastMin, box.lastMax = box.MinBox:GetNumber(), box.MaxBox:GetNumber()
        function box:UpdateCheck()
            local low, high = self.MinBox:GetNumber(), self.MaxBox:GetNumber()
            if low == self.lastMin and high == self.lastMax then
                return
            end
            self.lastMin, self.lastMax = low, high
            baseUpdateCheck(self)
        end
        box:SetCallback('OnChanged', function(b)
            if b.filling then
                return
            end
            local c = GroupFilter.GetConfig(key)
            local low, high = b.MinBox:GetNumber(), b.MaxBox:GetNumber()
            c.scoreOn = b.Check:GetChecked() and true or false
            c.scoreMin = b.MinBox:GetText() ~= '' and low or false
            c.scoreMax = b.MaxBox:GetText() ~= '' and high or false
            self:OnGroupFilterChanged()
        end)
        extra.ScoreBox = box
        extra.needWidth = math.max(extra.needWidth, SCORE_BOX_INPUT_WIDTH,
            CHECK_TEXT_LEFT + math.ceil(box.Check:GetFontString():GetStringWidth()))
        extra:SetHeight(#extra.rows * EXTRA_ROW_HEIGHT + SCORE_BOX_HEIGHT)
    end

    function BrowsePanel:BuildDungeonExtra()
        local panel = self.SeasonFilterPanel
        local extra = CreateFrame('Frame', nil, panel.Inset)
        extra.rows = {}
        extra:SetPoint('TOPLEFT', CONTENT_MARGIN + DUNGEON_COLUMN_WIDTH, -CONTENT_MARGIN)
        extra:SetPoint('TOPRIGHT', -CONTENT_MARGIN, -CONTENT_MARGIN)
        AddRoleRows(self, extra, GroupFilter.DUNGEON, 5)
        local config = GroupFilter.GetConfig(GroupFilter.DUNGEON)
        extra.LustRow = AddCheckRow(self, extra, L['过滤无嗜血/英勇队伍'], config.lustOn, function(checked)
            GroupFilter.GetConfig(GroupFilter.DUNGEON).lustOn = checked
        end, L['按成员职业判断（萨满、法师、猎人、唤魔师），不代表一定开得出。成员读不到时不隐藏。'])
        extra.LeaverRow = AddCheckRow(self, extra, L['过滤有逃兵队伍'], config.leaverOn, function(checked)
            GroupFilter.GetConfig(GroupFilter.DUNGEON).leaverOn = checked
        end, L['队里有人带逃兵标记（暴雪的逃跑者）就不显示，跟“特殊”列那个图标同一个判断。只管地下城；成员读不到时不隐藏。'])
        FinishExtra(extra)
        AddScoreBox(self, extra, GroupFilter.DUNGEON, L['队长大秘境评分'])
        self.DungeonExtra = extra
    end

    local PVP_MAX_MEMBERS = 10

    function BrowsePanel:BuildPvpExtra()
        local panel = self.SeasonFilterPanel
        local extra = CreateFrame('Frame', nil, panel.Inset)
        extra.rows = {}
        extra:SetPoint('TOPLEFT', CONTENT_MARGIN, -CONTENT_MARGIN)
        extra:SetPoint('TOPRIGHT', -CONTENT_MARGIN, -CONTENT_MARGIN)
        AddRoleRows(self, extra, GroupFilter.PVP, PVP_MAX_MEMBERS)
        FinishExtra(extra)
        AddScoreBox(self, extra, GroupFilter.PVP, L['队长PVP评分'])
        self.PvpExtra = extra
    end

    function BrowsePanel:UpdatePvpScoreBox(categoryId)
        local box = self.PvpExtra and self.PvpExtra.ScoreBox
        if not box then
            return
        end
        local enabled = not GroupFilter.IsPvpCategory(categoryId) or GroupFilter.IsRatedPvpCategory(categoryId)
        local check = box.Check
        if not check.SetTooltip then
            UI:Embed(check, 'Tooltip')
            check:SetTooltipAnchor('ANCHOR_RIGHT')
            check:SetMotionScriptsWhileDisabled(true)
        end
        check:SetEnabled(enabled)
        box.MinBox:SetEnabled(enabled)
        box.MaxBox:SetEnabled(enabled)
        if enabled then
            check:SetTooltip(nil)
        else
            check:SetTooltip(L['说明'], L['练习赛和战场不按队长PVP评分过滤，这一项只在竞技场、评级战场生效'])
        end
    end

    local RAID_EXTRA_GAP = 10

    function BrowsePanel:BuildRaidExtra()
        local panel = self.SeasonFilterPanel
        local extra = CreateFrame('Frame', nil, panel.Inset)
        extra.rows = {}
        AddRoleRows(self, extra, GroupFilter.RAID, 40)
        FinishExtra(extra)
        self.RaidExtra = extra
    end

    local BOSS_TEXT_HEIGHT = 18
    local BOSS_ROW_HEIGHT = 20
    local BOSS_MODE_HEIGHT = 20

    local function BossTooltipText(config)
        if config.bossKilled then
            return L['勾上后只显示挂牌里这个首领已经击杀的队伍，勾了几个就要几个都击杀。击杀记录读不到时不隐藏。']
        end
        return L['勾上后只显示挂牌里这个首领还没击杀的队伍，勾了几个就要几个都没击杀。击杀记录读不到时不隐藏。']
    end

    function BrowsePanel:BuildRaidBossBlock()
        local panel = self.SeasonFilterPanel
        if self.RaidBossBlock then
            self.RaidBossBlock:Hide()
        end
        local raids, version = GetSeasonRaidBosses()
        local block = CreateFrame('Frame', nil, panel.Inset)
        local config = GroupFilter.GetConfig(GroupFilter.RAID)
        local checks = {}
        local y, needWidth = 0, 0
        local function AddText(text, fontObject)
            local fs = block:CreateFontString(nil, 'ARTWORK', fontObject)
            fs:SetPoint('TOPLEFT', 2, -y - 3)
            fs:SetJustifyH('LEFT')
            fs:SetText(text)
            needWidth = math.max(needWidth, 2 + math.ceil(fs:GetUnboundedStringWidth()))
            y = y + BOSS_TEXT_HEIGHT
        end
        if #raids > 0 then
            AddText(L['BOSS过滤（注意团长不一定用自己CD）'], 'GameFontNormalSmall')
            local CreateRadio = ApplicantFilterPanel.CreateRadio
            local killedRadio = CreateRadio(block, L['已击杀'])
            local notKilledRadio = CreateRadio(block, L['未击杀'])
            local killedWidth = math.ceil(killedRadio.label:GetStringWidth())
            killedRadio:SetPoint('TOPLEFT', 0, -y)
            notKilledRadio:SetPoint('TOPLEFT', killedWidth + 30, -y)
            killedRadio:SetChecked(config.bossKilled == true)
            notKilledRadio:SetChecked(config.bossKilled ~= true)
            local function SetBossKilled(value)
                GroupFilter.GetConfig(GroupFilter.RAID).bossKilled = value and true or false
                self:RefreshRaidBossChecks()
                self:OnGroupFilterChanged()
            end
            killedRadio:SetScript('OnClick', function() SetBossKilled(true) end)
            notKilledRadio:SetScript('OnClick', function() SetBossKilled(false) end)
            block.killedRadio, block.notKilledRadio = killedRadio, notKilledRadio
            needWidth = math.max(needWidth, 2 + killedWidth + 30 + 19
                + math.ceil(notKilledRadio.label:GetStringWidth()))
            y = y + BOSS_MODE_HEIGHT
        end
        for _, raid in ipairs(raids) do
            AddText(format(L['%s：'], C_LFGList.GetActivityGroupInfo(raid.groupId) or raid.name or ''), 'GameFontHighlightSmall')
            for _, boss in ipairs(raid.bosses) do
                local name = GroupFilter.BossName(boss)
                local box = Addon:GetClass('CheckBox'):New(block)
                box:SetHeight(BOSS_ROW_HEIGHT)
                box:SetPoint('TOPLEFT', 0, -y)
                box:SetPoint('RIGHT')
                box.Check:SetText(name)
                box.Check:SetChecked(config.bosses[boss.id] == true)
                local textWidth = math.ceil(box.Check:GetFontString():GetStringWidth())
                box.Check:SetHitRectInsets(0, -(2 + textWidth), 0, 0)
                UI:Embed(box.Check, 'Tooltip')
                box.Check:SetTooltipAnchor('ANCHOR_RIGHT')
                box.Check:SetTooltip(name, BossTooltipText(config))
                box:SetCallback('OnChanged', function(b)
                    GroupFilter.GetConfig(GroupFilter.RAID).bosses[boss.id] = b.Check:GetChecked() and true or nil
                    self:OnGroupFilterChanged()
                end)
                box.bossId = boss.id
                checks[#checks + 1] = box
                needWidth = math.max(needWidth, CHECK_TEXT_LEFT + textWidth)
                y = y + BOSS_ROW_HEIGHT
            end
        end
        block:SetHeight(y)
        block.needWidth = needWidth
        block.checks = checks
        block.version = version
        self.RaidBossBlock = block
    end

    function BrowsePanel:RefreshRaidBossChecks()
        local config = GroupFilter.GetConfig(GroupFilter.RAID)
        local bosses = config.bosses
        local desc = BossTooltipText(config)
        for _, box in ipairs(self.RaidBossBlock.checks) do
            box.Check:SetChecked(bosses[box.bossId] == true)
            box.Check:SetTooltip(box.Check:GetText(), desc)
        end
        local block = self.RaidBossBlock
        if block.killedRadio then
            block.killedRadio:SetChecked(config.bossKilled == true)
            block.notKilledRadio:SetChecked(config.bossKilled ~= true)
        end
    end

    function BrowsePanel:ResetGroupFilter(key, extra)
        local config = GroupFilter.GetConfig(key)
        local defaults = DEFAULT_CONFIG.extra[key]
        for k in pairs(config) do
            local v = defaults[k]
            if type(v) == 'table' then
                v = {}
            end
            config[k] = v
        end
        for _, row in ipairs(extra.rows) do
            if row.field then
                row:SetValues(config[row.field .. 'On'], config[row.field .. 'Min'], config[row.field .. 'Max'])
            end
        end
        if extra.LustRow then
            extra.LustRow.Check:SetChecked(config.lustOn)
        end
        if extra.LeaverRow then
            extra.LeaverRow.Check:SetChecked(config.leaverOn)
        end
        if extra.ScoreBox then
            FillScoreBox(extra.ScoreBox, config)
        end
    end

    local function SetRowWarning(row, warn, title, warnText, normalText)
        if row.warning == warn then
            return
        end
        row.warning = warn
        local check = row.Check
        check:SetNormalFontObject(warn and 'GameFontRedSmall' or 'GameFontHighlightSmall')
        check:SetHighlightFontObject(warn and 'GameFontRedSmall' or 'GameFontNormalSmall')
        check:SetTooltip(title, warn and warnText or normalText)
    end

    function BrowsePanel:UpdateLustWarning()
        local row = self.DungeonExtra and self.DungeonExtra.LustRow
        if not row then
            return
        end
        SetRowWarning(row, GroupFilter.IsLustContradiction(), L['过滤无嗜血/英勇队伍'],
            L['你同时在职业过滤里选了不要萨满、法师、猎人、唤魔师的全部专精，再过滤无嗜血就一个队伍都不剩。'],
            L['按成员职业判断（萨满、法师、猎人、唤魔师），不代表一定开得出。成员读不到时不隐藏。'])
    end

    local TAKEOVER_SWITCHES = {
        { role = 'TANK', db = 'FILTER_TANK', field = 'tank' },
        { role = 'HEALER', db = 'FILTER_HEALTH', field = 'healer' },
        { role = 'DAMAGER', db = 'FILTER_DAMAGE', field = 'damage' },
    }

    function BrowsePanel:UpdateTakeover()
        local boxes = self.MemberFilterBoxes
        if not boxes then
            return
        end
        local item = self.ActivityDropdown:GetItem()
        local categoryId = item and item.categoryId
        local takeover = GroupFilter.GetRoleTakeover(categoryId)
        local pvp = GroupFilter.IsPvpCategory(categoryId)
        local panelName = categoryId == 3 and L['团队副本'] or pvp and L['PVP'] or L['大秘境']
        local pvpText = pvp and format(L['%s面板上开着人数过滤，这一项暂时不生效'], panelName)
        local taken = 0
        for _, sw in ipairs(TAKEOVER_SWITCHES) do
            local box = boxes[sw.db]
            if takeover[sw.role] then
                taken = taken + 1
                box:Disable()
                box:SetTooltip(L['说明'], pvpText or format(L['%s面板的「%s」开着，这一项暂时不生效'], panelName, ROLE_ROW_TEXT[sw.field]))
            else
                box:Enable()
                box:SetTooltip(L['说明'], box.defaultTooltip)
            end
        end
        local multy = boxes.FILTER_MULTY
        if taken == #TAKEOVER_SWITCHES then
            multy:Disable()
            multy:SetTooltip(L['说明'], pvpText or format(L['%s面板上三个人数都开着，这一项暂时不生效'], panelName))
        else
            multy:Enable()
            multy:SetTooltip(L['说明'], multy.defaultTooltip)
        end
    end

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
            if UI.native then
                local text = button:GetFontString()
                if text then
                    text:ClearAllPoints()
                    text:SetPoint('CENTER', 0, 0)
                end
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


    BrowsePanel:InitSeasonFilter()
    BrowsePanel:RegisterMessage('MEETINGSTONE_BROWSE_ACTIVITY_CHANGED', function()
        BrowsePanel:UpdateSeasonFilterMode()
    end)
end

Addon:OnLoadedReady(Run)
