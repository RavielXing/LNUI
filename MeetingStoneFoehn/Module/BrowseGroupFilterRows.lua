-- 大秘境、团本、PVP面板上的过滤行：人数区间、嗜血/逃兵勾选、队长评分框，以及重置、嗜血红字、主面板职责开关的接管置灰。
-- 只定义BrowsePanel的方法；面板骨架在BrowseSeasonPanel.lua。
BuildEnv(...)
local BrowsePanel = Addon:GetModule('BrowsePanel')
local Profile = Addon:GetModule('Profile')
-- 跟BrowseSeasonPanel.lua共用的尺寸，在那边定（BrowsePanel.SeasonLayout），这里取成局部。
local Layout = BrowsePanel.SeasonLayout
local CONTENT_MARGIN = Layout.CONTENT_MARGIN
local DUNGEON_EXTRA_LEFT = Layout.DUNGEON_EXTRA_LEFT
local CHECK_TEXT_LEFT = Layout.CHECK_TEXT_LEFT
-- 过滤行的行距：行高22，留4的空。
local EXTRA_ROW_HEIGHT = 26
-- 三个面板上的过滤行。人数三行都有；同职过滤、嗜血、逃兵、队长大秘境评分只在大秘境，队长PVP评分只在PVP。团本的BOSS过滤不是这种行，见BuildRaidBossBlock。
-- “过滤已拒绝队伍”在通用过滤面板上（BrowsePanel.lua），这几个面板没有。
-- 跟着面板一起建（大秘境名单到了整个面板重建时也重建），值都从存档读，重建不丢。
-- 这些行不进FilterChecks：团队副本模式下FilterChecks整个藏掉，这些行由各自的extra框管显隐。
local ROLE_ROW_TEXT = { tank = L['坦克人数'], healer = L['治疗人数'], damage = L['输出人数'] }
-- 改了一行：写回存档，主面板那几个开关的置灰和嗜血那行的红字跟着对一遍，再刷列表。
function BrowsePanel:OnGroupFilterChanged()
    self:UpdateTakeover()
    self:UpdateLustWarning()
    self.ActivityList:InvalidateFilter()
    self.ActivityList:Refresh()
    -- 人数区间开关会接管底栏职责开关，下推的needs*跟着变。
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
        -- 空框存false（不限）：存nil的话/reload后GetConfig会按默认值补回去，重置时pairs也遍历不到。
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

-- 勾选行。onChanged拿到新的勾选状态，写存档、刷列表都归它（各行的存档和刷新路子不一样，见BuildDungeonExtra）。
local function AddCheckRow(extra, text, checked, onChanged, tooltip)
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

-- 一组行建完后对齐：区间行的标签宽取这组里最宽的字（多留2），数字框就都从同一处开始；
-- 顺带算出这组最少要多宽（needWidth），面板宽度按它定。勾选行的字没设宽，量出来多长就占多长。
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

-- 队长大秘境评分：只管地下城分类，还是那种两行的框（勾选框带字一行，两个数字框一行）。字有七个，
-- 做成单行那样数字框跟在字后面，右列就太宽了。高度跟FilterBox一样按60算，不按EXTRA_ROW_HEIGHT，
-- 所以不进extra.rows（FinishExtra只认区间行和勾选行），接在那几行底下，建完把高和宽另外加给右列。
-- 存在这组配置（key）的scoreOn、scoreMin、scoreMax，0或空那端不限，判定在GroupFilter.ScorePasses。
-- PVP面板的队长PVP评分是同一个框，存PVP_GROUP_FILTER，判定在GroupFilter.PvpScorePasses。
-- 大秘境框默认0-9999（打开就是这两个数），PVP框的默认值仍在PVP配置里，不在这里写。
local SCORE_BOX_MAX = 9999
local SCORE_BOX_HEIGHT = 60
-- 第二行：勾选框22宽的缩进，两个60宽的数字框，中间“-”两边各空5（FilterBox.lua），“-”按8算。
local SCORE_BOX_INPUT_WIDTH = 22 + 60 + 5 + 8 + 5 + 60
-- 填框时数字框会一路发OnValueChanged，FilterBox跟着按数字重算勾选、发OnChanged，
-- 不挡的话填到一半就把“有数就勾上”写回存档，存着的“关”会被冲成“开”。所以先挡住，最后再按存档设勾选。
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
    -- FilterBox只要框里有非0数就自动勾（默认0-9999时，点一下框再失焦就勾了）。评分框只在值真变了才自动勾：
    -- 程序填框、失焦没改数都不动；玩家改数/清空照旧。lastMin/lastMax记当前值。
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
        -- 空框存false（不限，存nil的话/reload后会被补回默认值），填了0就存0（0也是不限，但框里要能留住这个0）。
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

-- 大秘境面板右边那列，从副本列右边隔COLUMN_GAP开始，顶边跟正选/反向那行对齐（右列没有这一行，从内容顶开始用满那块空）。
function BrowsePanel:BuildDungeonExtra()
    local panel = self.SeasonFilterPanel
    local extra = CreateFrame('Frame', nil, panel.Inset)
    extra.rows = {}
    extra:SetPoint('TOPLEFT', DUNGEON_EXTRA_LEFT, -CONTENT_MARGIN)
    extra:SetPoint('TOPRIGHT', -CONTENT_MARGIN, -CONTENT_MARGIN)
    AddRoleRows(self, extra, GroupFilter.DUNGEON, 5)
    -- 同职过滤是账号级开关（存档根FILTER_JOB），不在GroupFilter那组配置里，面板重置也不动它。
    -- 写Profile会发MEETINGSTONE_EXTRA_CHANGED，列表由BrowsePanel收了去刷，这里不再刷一遍。
    extra.JobRow = AddCheckRow(extra, L['同职过滤'], Profile:GetExtra('FILTER_JOB'), function(checked)
        Profile:SetExtra('FILTER_JOB', checked)
    end, format(L['五人副本时，隐藏已有同职责%s的队伍'], UnitClass('player')))
    local config = GroupFilter.GetConfig(GroupFilter.DUNGEON)
    extra.LustRow = AddCheckRow(extra, L['过滤无嗜血/英勇队伍'], config.lustOn, function(checked)
        GroupFilter.GetConfig(GroupFilter.DUNGEON).lustOn = checked
        self:OnGroupFilterChanged()
    end, L['按成员职业判断（萨满、法师、猎人、唤魔师），不代表一定开得出。成员读不到时不隐藏。'])
    -- 逃兵这行没有职业互斥，不需要嗜血那种标红。
    extra.LeaverRow = AddCheckRow(extra, L['过滤有逃兵队伍'], config.leaverOn, function(checked)
        GroupFilter.GetConfig(GroupFilter.DUNGEON).leaverOn = checked
        self:OnGroupFilterChanged()
    end, L['队里有人带逃兵标记（暴雪的逃跑者）就不显示，跟“特殊”列那个图标同一个判断。只管地下城；成员读不到时不隐藏。'])
    FinishExtra(extra)
    AddScoreBox(self, extra, GroupFilter.DUNGEON, L['队长大秘境评分'])
    self.DungeonExtra = extra
end

-- PVP面板上半区：没有副本列，占满一行。人数一组配置管竞技场、练习赛、战场、评级战场，评级战场一队10人，框的上限按10给。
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

-- 练习赛、战场也开PVP面板，但队长PVP评分只在竞技场、评级战场判（GroupFilter.IsRatedPvpCategory），
-- 这两个分类里那一格置灰、指上去说明为什么；存档里的勾和数不动，切回竞技场、评级战场照旧能改。
-- 竞技场和练习赛都是pvp模式，模式没变也要按分类重算，所以UpdateSeasonFilterMode每次都调。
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

-- 团本格下面那几行（人数）。锚点在UpdateSeasonFilterMode里挂：团本区换赛季会整块重建，得跟着新的那块走。
function BrowsePanel:BuildRaidExtra()
    local panel = self.SeasonFilterPanel
    local extra = CreateFrame('Frame', nil, panel.Inset)
    extra.rows = {}
    AddRoleRows(self, extra, GroupFilter.RAID, 40)
    FinishExtra(extra)
    self.RaidExtra = extra
end

-- 重置：这组的勾选全关、数字回到默认值；老存档里已经没有控件的键（Boss击杀数的bossOn那几个）清掉。
function BrowsePanel:ResetGroupFilter(key, extra)
    local config = GroupFilter.GetConfig(key)
    local defaults = DEFAULT_CONFIG.extra[key]

    for k in pairs(config) do
        local v = defaults[k]
        -- 子表（团本的bosses）给一张新的空表：把DEFAULT_CONFIG里那张交出去，之后勾选就直接改到默认值上了。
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

-- 一行标红、换说明，或者恢复。只在真变了时动（row.warning记着上次的）。
-- 换字体对象而不是SetTextColor：按钮换状态时会按字体对象重设颜色，直接改色一悬停就没了。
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

-- 嗜血那行：只在“职业过滤不要四个嗜血职业的全部专精＋过滤无嗜血”这个组合下标红、换说明（见GroupFilter.IsLustContradiction）。
function BrowsePanel:UpdateLustWarning()
    local row = self.DungeonExtra and self.DungeonExtra.LustRow

    if not row then
        return
    end

    SetRowWarning(row, GroupFilter.IsLustContradiction(), L['过滤无嗜血/英勇队伍'],
        L['你同时在职业过滤里选了不要萨满、法师、猎人、唤魔师的全部专精，再过滤无嗜血就一个队伍都不剩。'],
        L['按成员职业判断（萨满、法师、猎人、唤魔师），不代表一定开得出。成员读不到时不隐藏。'])
end

-- 主面板“坦克”“治疗”“输出”三个开关：当前分类的赛季面板上开着同一职责的人数区间时置灰，
-- 判定也不算它们（CheckJobsFilter的takeover），存档里的勾选不动。三项都被接管时“多选-或”没有作用对象，也置灰。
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
    -- PVP面板开一行就三项全接管（GroupFilter.GetRoleTakeover），说明不点名是哪一行。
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
