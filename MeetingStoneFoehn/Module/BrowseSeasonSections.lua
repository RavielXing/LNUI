-- 赛季和职业面板里的三块：职业过滤（需要/不要、每个职业一行）、团本区（难度格）、团本BOSS过滤。
-- 只定义BrowsePanel的方法；面板骨架在BrowseSeasonPanel.lua。
BuildEnv(...)

local BrowsePanel = Addon:GetModule('BrowsePanel')

-- 跟BrowseSeasonPanel.lua共用的尺寸，在那边定（BrowsePanel.SeasonLayout），这里取成局部。
local Layout = BrowsePanel.SeasonLayout
local CONTENT_MARGIN = Layout.CONTENT_MARGIN
local SECTION_GAP = Layout.SECTION_GAP
local CHECK_TEXT_LEFT = Layout.CHECK_TEXT_LEFT

-- 职业过滤：需要、不要那行和每个职业一行的高度；圆点16加字前3的空，每列后面再留SPEC_COLUMN_GAP。
local MODE_ROW_HEIGHT = 24
local SPEC_ROW_HEIGHT = 20
local RADIO_WIDTH = 16 + 3
local SPEC_COLUMN_GAP = 8

-- 圆点连字一共多宽，后面再留一列的空。
local function RadioWidth(radio)
    return RADIO_WIDTH + math.ceil(radio.label:GetStringWidth()) + SPEC_COLUMN_GAP
end

-- 职业过滤：需要、不要两个圈，下面每个职业一行（职业圈＋各专精的圈），样式跟申请人过滤一样，判定在GroupFilter.SpecPasses。
-- 圈的亮暗每次都按配置重算（RefreshSpecChecks）：职业圈是推出来的，点一个专精会连带它变。
-- 每行按自己那几个专精的字宽往右排，不按“第几个专精”对齐：按列对齐会被“野兽控制”“恶魔学识”这种长名字把整列撑宽，
-- 德鲁伊四个专精那行再按四列铺开，整块就宽出去了。职业名那一列仍然对齐；整块宽度取最宽的一行。
-- 专精表还没取到（一个职业都没有）时先空着，记specSectionEmpty，面板显示时再建。
function BrowsePanel:BuildSpecSection()
    local panel = self.SeasonFilterPanel
    if self.SpecSection then
        self.SpecSection:Hide()
    end
    local t = ApplicantFilter.GetSpecTable()
    local config = GroupFilter.GetConfig(GroupFilter.SPEC)
    -- 存档里有、表里没有的专精（暴雪删了或改了编号）清掉：面板上看不见，留着会让过滤一直开着。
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
    -- 名单晚到时面板开着就会重建，重建出来的字跟上当前字体（没开自定义字体时什么都不做）。
    Fonts:Apply(section)
end

-- 改职业过滤的唯一入口：改完重画圆点、对一遍嗜血那行的红字，再刷列表。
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

-- 团本区：每个团本一行，普通、英雄、史诗三格横排，某个难度没有活动就空着那格。
-- 勾选存在self.RaidFilter[activityId]，跟SeasonFilter一样只在本次登录有效，一个都没勾就是nil。
local RAID_HEADER_HEIGHT = 18
local RAID_ROW_HEIGHT = 22
local RAID_COLUMN_WIDTH = 45
-- 团本名和难度格之间至少留的空。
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

-- 建在当前面板上；名单变了（换赛季、登录时数据晚到）就整块重建，旧的那块藏掉。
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
    -- 最长的团本名多宽，面板宽度要用。名字两头都锚着，GetStringWidth量到的可能是截断后的宽，用不受宽度限制的那个。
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

    -- 名单上已经没有的活动不能还勾着：勾着看不见的格子，会把团本列表整片挡掉。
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
    Fonts:Apply(section)
end

-- 团本BOSS过滤：团本格和人数那几行中间。先一行标题，括号里那句是说给玩家的：击杀记录是挂牌带的，不一定是团长本人的CD。
-- 再按GetSeasonRaidBosses（冒险指南现取，取不到用Data.lua的兜底表）每个团本一行团本名、每个首领一个勾选框，顺序照列表；
-- 只有一个首领的团本（基希克斯破封、潮缚石窟）列表里没有。
-- 勾选存RAID_GROUP_FILTER.bosses，键是dungeonEncounterID，换客户端语言也认得；判定在GroupFilter.BossPasses。
-- 列表里一个团本都没有时整块高0，人数那几行直接接在团本格下面。
-- 列表换了（换赛季、冒险指南晚到）整块重建，旧的那块藏掉；block.version记着建的时候是哪一版（见UpdateSeasonFilterMode）。
local BOSS_TEXT_HEIGHT = 18
local BOSS_ROW_HEIGHT = 20
local BOSS_MODE_HEIGHT = 20

-- 勾选框的说明跟着已击杀/未击杀变：同一句话不能两种模式都用。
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
        -- 已击杀/未击杀放在标题下面、团本名上面。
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
    Fonts:Apply(block)
end

-- 勾选框按存档重画（重置/切模式以后），说明也跟着模式换。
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
