BuildEnv(...)

local BrowsePanel = Addon:GetModule('BrowsePanel')

local Layout = BrowsePanel.SeasonLayout
local CONTENT_MARGIN = Layout.CONTENT_MARGIN
local SECTION_GAP = Layout.SECTION_GAP
local CHECK_TEXT_LEFT = Layout.CHECK_TEXT_LEFT

local MODE_ROW_HEIGHT = 24
local SPEC_ROW_HEIGHT = 20
local RADIO_WIDTH = 16 + 3
local SPEC_COLUMN_GAP = 8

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
