BuildEnv(...)

local BrowsePanel = Addon:GetModule('BrowsePanel')

local Layout = BrowsePanel.SeasonLayout
local CONTENT_MARGIN = Layout.CONTENT_MARGIN
local DUNGEON_COLUMN_WIDTH = Layout.DUNGEON_COLUMN_WIDTH
local CHECK_TEXT_LEFT = Layout.CHECK_TEXT_LEFT

local EXTRA_ROW_HEIGHT = 26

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

function BrowsePanel:BuildRaidExtra()
    local panel = self.SeasonFilterPanel
    local extra = CreateFrame('Frame', nil, panel.Inset)
    extra.rows = {}
    AddRoleRows(self, extra, GroupFilter.RAID, 40)
    FinishExtra(extra)
    self.RaidExtra = extra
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
