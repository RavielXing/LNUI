-- 浏览页右上角的“队伍钥石”按钮，点开主窗右边的队伍钥石窗（跟大秘境、通用过滤两个面板互斥）。
-- 窗里一张表：成员（队长带皇冠）、钥石（副本简称+层数）、传送（点了传送到这个本）、播报（在队伍频道说这个人的钥石）；
-- 底边“刷新信息”向小队再要一轮钥石。
-- 数据全由PartyKeystone给，这里只管显示；别的钥石插件的框一概不碰。
BuildEnv(...)

PartyKeystoneFrame = Addon:NewModule('PartyKeystoneFrame', 'AceEvent-3.0')

-- 本赛季钥石副本的简称，按挑战模式地图ID（钥石里带的就是这个ID）。游戏里没有简称这种数据，只能手写；没列的本显示游戏给的全名。
local SHORT_NAMES = {
    [588] = L['毒牙'],   -- 毒牙祭坛
    [586] = L['纳洛'],   -- 纳洛拉克的洞穴
    [249] = L['诸王'],   -- 诸王之眠
    [584] = L['夺目'],   -- 夺目谷
    [250] = L['神庙'],   -- 塞塔里斯神庙
    [587] = L['密谋'],   -- 密谋小径
    [399] = L['红玉'],   -- 红玉新生法池
    [585] = L['虚痕'],   -- 虚空之痕竞技场
}

-- 小队最多5人，行是固定的5行，不滚动。
local MAX_ROWS = 5
local ROW_HEIGHT = 24
local ICON_SIZE = 20
-- 四列的左边（相对Inset）和宽：成员、钥石、传送、播报。
local COL_MEMBER, COL_KEY, COL_TELEPORT, COL_SPEAKER = 10, 140, 222, 262
local COL_ICON_WIDTH = 34
-- 名字最宽多少，再长截断，后面还要放皇冠。
local NAME_MAX_WIDTH = COL_KEY - COL_MEMBER - 22
local PANEL_WIDTH = 320
-- 高度：标题26 + 列头行 + 5行 + 状态行 + 底边按钮带26，Inset上下各让26。
local HEADER_TOP = 8
local ROWS_TOP = HEADER_TOP + 20
local PANEL_HEIGHT = 26 + ROWS_TOP + MAX_ROWS * ROW_HEIGHT + 22 + 26 + 4
local GREY = { 0.6, 0.6, 0.6 }
local LEADER_ICON = [[Interface\GroupFrame\UI-Group-LeaderIcon]]
local NO_DATA_ICON = [[Interface\Icons\INV_Misc_QuestionMark]]

local function ReasonText(reason, announce)
    if reason == 'lockdown' and announce then
        return L['当前场景不能在队伍频道发言']
    elseif reason == 'party' then
        return L['需要先组队']
    elseif reason == 'cooldown' then
        return L['操作太频繁，稍后再试']
    elseif reason == 'send' then
        return L['发送失败，稍后再试']
    elseif reason == 'lockdown' then
        return L['当前场景不能请求队伍钥石']
    end
end

-- 副本全称，拿不到（换赛季、secret）返回nil。
local function MapName(mapID)
    local name = C_ChallengeMode.GetMapUIInfo(mapID)
    if type(name) ~= 'string' or issecretvalue(name) or name == '' then
        return nil
    end
    return name
end

-- 钥石列的副本名：有简称用简称，没有用全名，全名也拿不到写“未知地下城”。
local function ShortName(mapID)
    return SHORT_NAMES[mapID] or MapName(mapID) or L['未知地下城']
end

local function InParty()
    return IsInGroup(LE_PARTY_CATEGORY_HOME) and not IsInRaid(LE_PARTY_CATEGORY_HOME)
end

-- 这个本的传送：返回 法术ID或nil, 状态（'nodata'没数据 / 'unlearned'没学会 / 'combat'战斗中 / 'cooldown'冷却中 / 'ready'能传）。
-- 没学会时法术ID给第一个，图标照样有得画。
function PartyKeystoneFrame:TeleportState(mapID)
    local spells = GetTeleportSpells(mapID)
    if not spells then
        return nil, 'nodata'
    end
    local spell
    for _, id in ipairs(spells) do
        if C_SpellBook.IsSpellKnown(id) then
            spell = id
            break
        end
    end
    if not spell then
        return spells[1], 'unlearned'
    end
    if self.inCombat or InCombatLockdown() then
        return spell, 'combat'
    end
    -- 公共冷却不算；isActive不会是secret。
    local info = C_Spell.GetSpellCooldown(spell)
    if info and info.isActive and not info.isOnGCD then
        return spell, 'cooldown'
    end
    return spell, 'ready'
end

local TELEPORT_TIPS = {
    nodata = L['传送:这个本还没有传送数据'],
    unlearned = L['传送:还没学会'],
    combat = L['传送:战斗中不能用'],
    cooldown = L['传送:冷却中'],
}

-- 传送按钮是InsecureActionButtonTemplate：脱战时点击才施放（模板自己挡战斗），不是受保护框，
-- 放在主窗里不会让战斗中关窗、切页签被拦。能传时把/cast宏设好，别的状态清掉。
local function ClearCast(button)
    button:SetAttribute('type1', nil)
    button:SetAttribute('macrotext1', nil)
    button:SetAttribute('spell1', nil)
end

local function SetCast(button, spell)
    ClearCast(button)
    local name = C_Spell.GetSpellName(spell)
    if type(name) == 'string' and name ~= '' then
        button:SetAttribute('type1', 'macro')
        button:SetAttribute('macrotext1', '/cast ' .. name)
    else
        -- 取不到法术名时退回按法术ID施放。
        button:SetAttribute('type1', 'spell')
        button:SetAttribute('spell1', spell)
    end
end

local function CreateRow(self, parent, index)
    local row = CreateFrame('Frame', nil, parent)
    row:SetHeight(ROW_HEIGHT)
    row:SetPoint('TOPLEFT', 0, -(ROWS_TOP + (index - 1) * ROW_HEIGHT))
    row:SetPoint('TOPRIGHT', 0, -(ROWS_TOP + (index - 1) * ROW_HEIGHT))

    local name = row:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight')
    name:SetPoint('LEFT', COL_MEMBER, 0)
    name:SetJustifyH('LEFT')
    name:SetWordWrap(false)
    row.Name = name

    -- 队长皇冠紧跟在名字后面。
    local crown = row:CreateTexture(nil, 'OVERLAY')
    crown:SetSize(14, 14)
    crown:SetPoint('LEFT', name, 'RIGHT', 3, 0)
    crown:SetTexture(LEADER_ICON)
    crown:Hide()
    row.Crown = crown

    local key = row:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight')
    key:SetPoint('LEFT', COL_KEY, 0)
    -- 换赛季没简称时写全名，长了截断，不压传送列。
    key:SetWidth(COL_TELEPORT - COL_KEY - 4)
    key:SetJustifyH('LEFT')
    key:SetWordWrap(false)
    row.Key = key

    local teleport = CreateFrame('Button', nil, row, 'InsecureActionButtonTemplate')
    teleport:SetSize(ICON_SIZE, ICON_SIZE)
    teleport:SetPoint('LEFT', COL_TELEPORT + (COL_ICON_WIDTH - ICON_SIZE) / 2, 0)
    teleport:RegisterForClicks('AnyDown')
    teleport:SetAttribute('pressAndHoldAction', true)
    local icon = teleport:CreateTexture(nil, 'ARTWORK')
    icon:SetAllPoints()
    teleport.Icon = icon
    teleport:SetHighlightTexture([[Interface\Buttons\ButtonHilight-Square]], 'ADD')
    teleport:SetScript('OnEnter', function(button)
        self:ShowTeleportTip(button)
    end)
    teleport:SetScript('OnLeave', GameTooltip_Hide)
    teleport:Hide()
    row.Teleport = teleport

    local speaker = CreateFrame('Button', nil, row)
    speaker:SetSize(ICON_SIZE, ICON_SIZE)
    speaker:SetPoint('LEFT', COL_SPEAKER + (COL_ICON_WIDTH - ICON_SIZE) / 2, 0)
    local voice = speaker:CreateTexture(nil, 'ARTWORK')
    voice:SetAllPoints()
    voice:SetAtlas('groupfinder-icon-voice')
    speaker.Icon = voice
    speaker:SetHighlightTexture([[Interface\Buttons\ButtonHilight-Square]], 'ADD')
    -- 不在小队时是灰的，指上去照样说明为什么不能点。
    speaker:SetMotionScriptsWhileDisabled(true)
    speaker:SetScript('OnClick', function(button)
        self:Announce(button)
    end)
    speaker:SetScript('OnEnter', function(button)
        GameTooltip:SetOwner(button, 'ANCHOR_RIGHT')
        GameTooltip:SetText(L['播报'])
        if button:IsEnabled() then
            GameTooltip:AddLine(L['在队伍频道说一下这个人的钥石'], 1, 1, 1)
        else
            GameTooltip:AddLine(L['需要先组队'], GREY[1], GREY[2], GREY[3])
        end
        GameTooltip:Show()
    end)
    speaker:SetScript('OnLeave', GameTooltip_Hide)
    speaker:Hide()
    row.Speaker = speaker

    row:Hide()
    return row
end

local function CreateHeader(parent, text, left, width)
    local label = parent:CreateFontString(nil, 'ARTWORK', 'GameFontNormalSmall')
    label:SetPoint('TOPLEFT', left, -HEADER_TOP)
    label:SetWidth(width)
    label:SetJustifyH(width == COL_ICON_WIDTH and 'CENTER' or 'LEFT')
    label:SetText(text)
    return label
end

-- 右侧窗：跟大秘境、通用过滤同一个底板（SimplePanelTemplate），上沿跟主窗上边框齐、贴在主窗右边，滑出淡入。
local function CreatePanel(self)
    local panel = CreateFrame('Frame', nil, BrowsePanel, 'SimplePanelTemplate')
    panel:SetSize(PANEL_WIDTH, PANEL_HEIGHT)
    panel:SetPoint('TOPLEFT', MainPanel, 'TOPRIGHT', 0, 3)
    panel:SetFrameLevel(BrowsePanel.ActivityList:GetFrameLevel() + 5)
    panel:EnableMouse(true)
    panel:Hide()
    UI:EnableSlide(panel)

    local closeButton = CreateFrame('Button', nil, panel, 'UIPanelCloseButton')
    closeButton:SetPoint('TOPRIGHT', 0, -1)

    local title = panel:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
    title:SetPoint('TOPLEFT', 5, -10)
    title:SetText(L['队伍钥石'])

    -- 列头只是字，不能点、不排序。
    local inset = panel.Inset
    panel.Headers = {
        CreateHeader(inset, L['成员'], COL_MEMBER, COL_KEY - COL_MEMBER),
        CreateHeader(inset, L['钥石'], COL_KEY, COL_TELEPORT - COL_KEY),
        CreateHeader(inset, L['传送'], COL_TELEPORT, COL_ICON_WIDTH),
        CreateHeader(inset, L['播报'], COL_SPEAKER, COL_ICON_WIDTH),
    }

    local rows = {}
    for i = 1, MAX_ROWS do
        rows[i] = CreateRow(self, inset, i)
    end
    panel.Rows = rows

    -- 点了按钮没成（冷却、没组队、受限）的那句红字，关窗就清。
    local status = inset:CreateFontString(nil, 'ARTWORK', 'GameFontRedSmall')
    status:SetPoint('BOTTOMLEFT', COL_MEMBER, 6)
    status:SetPoint('BOTTOMRIGHT', -10, 6)
    status:SetJustifyH('LEFT')
    status:SetWordWrap(false)
    panel.Status = status

    -- 底边的红按钮，样式照通用过滤底部的“重置”。
    local refresh = CreateFrame('Button', nil, panel, 'UIPanelButtonTemplate')
    refresh:SetSize(160, 22)
    refresh:SetPoint('BOTTOM', panel, 'BOTTOM', 0, 3)
    refresh:SetText(L['刷新信息'])
    refresh:SetScript('OnClick', function()
        self:RequestKeys()
    end)
    panel.RefreshInfoButton = refresh

    panel:HookScript('OnShow', function()
        self:Refresh()
    end)
    panel:HookScript('OnHide', function()
        status:SetText('')
    end)
    return panel
end

function PartyKeystoneFrame:OnInitialize()
    self.inCombat = InCombatLockdown()

    local button = UI:CreatePressButton(BrowsePanel)
    do
        button:SetSize(83, 31)
        button:SetText(L['队伍钥石'])
        button:SetNormalFontObject('GameFontNormal')
        button:SetHighlightFontObject('GameFontHighlight')
        button:SetDisabledFontObject('GameFontDisable')
        local text = button:GetFontString()
        if text then
            text:ClearAllPoints()
            text:SetPoint('CENTER', 0, 0)
        end
        button:SetScript('OnClick', function()
            BrowsePanel:SwitchPanel(self.Panel)
        end)
    end
    self.Button = button
    self.Panel = CreatePanel(self)
    -- 位置归浏览页的工具栏排（大秘境左边，没有大秘境就在通用过滤左边）；窗进右侧面板的互斥。
    BrowsePanel.PartyKeystoneButton = button
    BrowsePanel.PartyKeystonePanel = self.Panel
    BrowsePanel:LayoutToolbar()

    self:RegisterMessage('MEETINGSTONE_PARTY_KEYSTONE_UPDATED', 'Refresh')
    self:RegisterMessage('MEETINGSTONE_PARTY_KEYSTONE_ROSTER', 'OnRosterChanged')
    self:RegisterMessage('MEETINGSTONE_TELEPORTS_UPDATED', 'RefreshTeleports')
    self:RegisterMessage('MEETINGSTONE_PARTY_KEYSTONE_OPTION', 'UpdateButton')
    -- 按钮只在地下城分类露出来，浏览页切活动类型时跟着判一次。
    self:RegisterMessage('MEETINGSTONE_BROWSE_ACTIVITY_CHANGED', 'UpdateButton')
    -- 进战斗（这时还没锁）先把传送宏清掉，脱战再设回去；冷却、学会了新法术只重判传送列（窗关着时不判）。
    -- 冷却事件每个公共冷却都来，这条路不重拿名单、不重画别的列。
    self:RegisterEvent('PLAYER_REGEN_DISABLED', function()
        self.inCombat = true
        self:RefreshTeleports()
    end)
    self:RegisterEvent('PLAYER_REGEN_ENABLED', function()
        self.inCombat = false
        self:RefreshTeleports()
    end)
    self:RegisterEvent('SPELL_UPDATE_COOLDOWN', 'RefreshTeleports')
    self:RegisterEvent('SPELLS_CHANGED', 'RefreshTeleports')
    -- 队长转给别人时名单没变，皇冠要自己跟。
    self:RegisterEvent('PARTY_LEADER_CHANGED', 'Refresh')

    -- 浏览页重新打开时活动下拉可能已经恢复好了，但不会为此再发一次活动切换消息，这里补判一次。
    BrowsePanel:HookScript('OnShow', function()
        self:UpdateButton()
    end)

    self:UpdateButton()
end

-- 只在地下城分类、开关开着、不在团队时露出来；没组队也显示（只看得到自己）。按钮藏了窗也收。
function PartyKeystoneFrame:UpdateButton()
    local button = self.Button
    if not button then
        return
    end
    local item = BrowsePanel:GetCurrentActivity()
    local show = PartyKeystone:IsFeatureOn() and item and item.categoryId == 2
        and not IsInRaid(LE_PARTY_CATEGORY_HOME)
    button:SetShown(show and true or false)
    if not show then
        UI:SetSlideShown(self.Panel, false)
    end
end

function PartyKeystoneFrame:OnRosterChanged()
    self:UpdateButton()
    self:Refresh()
end

-- 重画整张表。窗关着不画，开窗时（OnShow）补一次。
function PartyKeystoneFrame:Refresh()
    local panel = self.Panel
    if not panel or not panel:IsShown() then
        return
    end
    local roster = PartyKeystone:GetRoster()
    -- 没数据的人：请求等够了还没回就是“未响应”，跟“无钥石”（对方明确说没有）分开。
    local missing = PartyKeystone:IsReplyOverdue() and L['未响应'] or L['未知']
    local party = InParty()
    for i, row in ipairs(panel.Rows) do
        local member = roster[i]
        if member then
            self:PaintRow(row, member, missing, party)
            row:Show()
        else
            row.member = nil
            ClearCast(row.Teleport)
            row:Hide()
        end
    end
end

-- 名字按职业上色；拿不到职业（没同步到、secret）就用默认白字。行是复用的，每次都要设一遍。
local function PaintNameColor(name, unit)
    local _, class = UnitClass(unit)
    local color = not issecretvalue(class) and class and RAID_CLASS_COLORS[class]
    if color then
        name:SetTextColor(color.r, color.g, color.b)
    else
        name:SetTextColor(1, 1, 1)
    end
end

function PartyKeystoneFrame:PaintRow(row, member, missing, party)
    row.member = member
    row.Name:SetText(member.name)
    PaintNameColor(row.Name, member.unit)
    row.Name:SetWidth(math.min(row.Name:GetUnboundedStringWidth(), NAME_MAX_WIDTH))
    local leader = UnitIsGroupLeader(member.unit)
    row.Crown:SetShown(not issecretvalue(leader) and leader == true)

    local key = PartyKeystone:Get(member.fullName)
    local teleport, speaker = row.Teleport, row.Speaker
    if not key or key.level <= 0 then
        row.Key:SetText(key and L['无钥石'] or missing)
        row.Key:SetTextColor(GREY[1], GREY[2], GREY[3])
        ClearCast(teleport)
        teleport.mapID = nil
        teleport:Hide()
        speaker:Hide()
        return
    end
    row.Key:SetFormattedText('%s +%d', ShortName(key.mapID), key.level)
    row.Key:SetTextColor(1, 1, 1)

    teleport.mapID = key.mapID
    self:PaintTeleport(teleport)
    teleport:Show()

    speaker:SetEnabled(party)
    speaker.Icon:SetDesaturated(not party)
    speaker.Icon:SetAlpha(party and 1 or 0.5)
    speaker:Show()
end

-- 传送按钮按这个本现在的状态画：能传设好宏、图标亮着，别的清宏、图标变灰。
function PartyKeystoneFrame:PaintTeleport(teleport)
    local spell, state = self:TeleportState(teleport.mapID)
    teleport.Icon:SetTexture(spell and C_Spell.GetSpellTexture(spell) or NO_DATA_ICON)
    teleport.Icon:SetDesaturated(state ~= 'ready')
    teleport.Icon:SetAlpha(state == 'ready' and 1 or 0.5)
    if state == 'ready' then
        SetCast(teleport, spell)
    else
        ClearCast(teleport)
    end
end

function PartyKeystoneFrame:RefreshTeleports()
    local panel = self.Panel
    if not panel or not panel:IsShown() then
        return
    end
    for _, row in ipairs(panel.Rows) do
        local teleport = row.Teleport
        if row.member and teleport.mapID then
            self:PaintTeleport(teleport)
        end
    end
end

function PartyKeystoneFrame:ShowTeleportTip(button)
    local mapID = button.mapID
    if not mapID then
        return
    end
    -- 指上去时按当前状态重判一次：冷却可能刚好转完，提示写着能传、宏却还是清掉的就点了没反应，补画一次。
    -- 判成别的状态只写提示、不清宏：公共冷却的标记只在冷却事件里靠得住。
    local spell, state = self:TeleportState(mapID)
    if state == 'ready' then
        self:PaintTeleport(button)
    end
    GameTooltip:SetOwner(button, 'ANCHOR_RIGHT')
    GameTooltip:SetText(spell and C_Spell.GetSpellName(spell) or MapName(mapID) or L['未知地下城'])
    if state == 'ready' then
        GameTooltip:AddLine(L['点击传送到副本门口'], 0.3, 1, 0.3)
    else
        GameTooltip:AddLine(TELEPORT_TIPS[state], GREY[1], GREY[2], GREY[3])
    end
    GameTooltip:Show()
end

function PartyKeystoneFrame:SetStatus(ok, reason, announce)
    self.Panel.Status:SetText(ok and '' or (ReasonText(reason, announce) or ''))
end

function PartyKeystoneFrame:Announce(button)
    local member = button:GetParent().member
    if not member then
        return
    end
    local ok, reason = PartyKeystone:AnnounceMember(member.fullName, member.name)
    self:SetStatus(ok, reason, true)
end

-- 窗底的“刷新信息”：走协议再要一轮，冷却照PartyKeystone的硬冷却（不force）。
function PartyKeystoneFrame:RequestKeys()
    self:SetStatus(PartyKeystone:Request())
    self:Refresh()
end
