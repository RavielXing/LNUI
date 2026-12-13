
BuildEnv(...)

DataBroker = Addon:NewModule('DataBroker', 'AceEvent-3.0')

-- 悬浮窗收起时的高度；申请摘要伸出来那块的高度（两行字，上下各留一点边）。
local PANEL_HEIGHT = 26
local SUMMARY_HEIGHT = 34
-- 摘要伸缩的过渡（FoehnUI的Tween）：伸0.22秒、收0.16秒，先快后慢。动画关着、拖着悬浮窗时当场到位。
local SUMMARY_OPEN_TIME = 0.22
local SUMMARY_CLOSE_TIME = 0.16
-- 有新申请时整块边框的呼吸金边：跟刷新按钮（Widget/RefreshButton.lua）同一张贴图、同一个颜色和节奏，比框四边各大出几像素。
local GLOW_TEXTURE = [[Interface\AddOns\MeetingStoneFoehn\Media\RefreshGlow.tga]]
-- 这张图四边有约4%的透明边；悬浮窗比刷新按钮宽，按+2挂会亮在边框里面。
-- 按面板尺寸补到+6，亮边正好压在悬浮窗边框上。
local GLOW_OUTSET = 6

local ICON1 = [[|TInterface\AddOns\MeetingStoneFoehn\Media\DataBroker:12:12:0:0:128:32:0:32:0:32|t]]
local ICON2 = [[|TInterface\AddOns\MeetingStoneFoehn\Media\DataBroker:12:12:0:0:128:32:32:65:0:32|t]]
local TEXT_FORMAT = format('%s %%d   %s %%d', ICON1, ICON2)

-- 悬浮条的位置：存、恢复、拖动（2.0起自写，替代LibWindow-1.1）
-- 存档格式跟LibWindow-1.1一模一样，老存档直接能用：storage里point/x/y/scale；
-- x、y是乘过缩放的屏幕坐标，以UIParent上离窗口最近的那条边/那个角（都不近就中心）为基准，换分辨率时贴着同一条边。
-- 只服务悬浮条这一个框，没做LibWindow的滚轮缩放、按Alt才接鼠标这些用不上的功能。
local abs = math.abs

local function SavePanelPosition(frame, storage)
    local s = frame:GetScale()
    local left, right, top, bottom = frame:GetLeft(), frame:GetRight(), frame:GetTop(), frame:GetBottom()
    if not s or not left or not right or not top or not bottom then
        return
    end
    -- 申请摘要伸出来时整块变高，存的还是收起时那一块（顶边不动，底边按收起高度算），收起后回到同一个位置。
    if frame.baseHeight then
        bottom = top - frame.baseHeight
    end
    left, right, top, bottom = left * s, right * s, top * s, bottom * s
    local parent = frame:GetParent()
    local pwidth, pheight = parent:GetWidth(), parent:GetHeight()

    local x, y, point
    if left < (pwidth - right) and left < abs((left + right) / 2 - pwidth / 2) then
        x, point = left, 'LEFT'
    elseif (pwidth - right) < abs((left + right) / 2 - pwidth / 2) then
        x, point = right - pwidth, 'RIGHT'
    else
        x, point = (left + right) / 2 - pwidth / 2, ''
    end
    if bottom < (pheight - top) and bottom < abs((bottom + top) / 2 - pheight / 2) then
        y, point = bottom, 'BOTTOM' .. point
    elseif (pheight - top) < abs((bottom + top) / 2 - pheight / 2) then
        y, point = top - pheight, 'TOP' .. point
    else
        y = (bottom + top) / 2 - pheight / 2
    end
    if point == '' then
        point = 'CENTER'
    end

    storage.x, storage.y, storage.point, storage.scale = x, y, point, s
    frame:ClearAllPoints()
    frame:SetPoint(point, parent, point, x / s, y / s)
    if frame.OnPositionRestored then
        frame:OnPositionRestored()
    end
end

local function RestorePanelPosition(frame, storage)
    local x, y, point, s = storage.x, storage.y, storage.point, storage.scale
    if s then
        frame:SetScale(s)
    else
        s = frame:GetScale()
    end
    if not x or not y then
        x, y, point = 0, 0, 'CENTER'
    end
    x, y = x / s, y / s
    frame:ClearAllPoints()
    if not point and y == 0 then
        point = 'CENTER'
    end
    if not point then
        -- 只有坐标没有锚点：照LibWindow的处理，先按左上角贴屏幕左下角的坐标放，下一帧换算成最近的边存回去。
        frame:SetPoint('TOPLEFT', frame:GetParent(), 'BOTTOMLEFT', x, y)
        C_Timer.After(0, function()
            SavePanelPosition(frame, storage)
        end)
        return
    end
    frame:SetPoint(point, frame:GetParent(), point, x, y)
    if frame.OnPositionRestored then
        frame:OnPositionRestored()
    end
end

-- 拖着的时候不跑伸缩过渡（UI:BeginMoving把正在跑的落到终点）。
local function MakePanelDraggable(frame, storage)
    frame:SetMovable(true)
    frame:SetScript('OnDragStart', function(f)
        UI:BeginMoving(f)
        f:StartMoving()
    end)
    frame:SetScript('OnDragStop', function(f)
        f:StopMovingOrSizing()
        UI:EndMoving()
        SavePanelPosition(f, storage)
    end)
    -- 解锁一次调一次，钩子只挂一回，不然每次解锁都多叠一层。
    if not frame.dragHideHooked then
        frame.dragHideHooked = true
        frame:HookScript('OnHide', function(f)
            if UI.moving == f then
                UI:EndMoving()
            end
        end)
    end
    frame:RegisterForDrag('LeftButton')
end

-- 提示框排好以后，标题行要往右挪多少才居中。量的都是排版结果（提示框宽、标题左边距、标题字宽），不写死像素，
-- 界面缩放、标题长短都跟着走；标题本来就是最宽的那行（两边没有余量）或者还量不到时返回nil，不用动。
local function TitleCenterOffset(tooltip)
    local title = tooltip.TextLeft1
    local tipLeft, titleLeft = tooltip:GetLeft(), title and title:GetLeft()
    if not tipLeft or not titleLeft then
        return nil
    end
    -- 提示框左右留的边一样宽，都是标题现在的左边距。
    local slack = tooltip:GetWidth() - 2 * (titleLeft - tipLeft) - title:GetStringWidth()
    if slack < 1 then
        return nil
    end
    return slack / 2
end

-- 悬浮窗/小地图条目的提示：标题一行，下面两行数字。titleOffset是标题行的左缩进（AddLine的第6个参数），不给就是靠左。
-- 只缩进标题这一行，数据行、图标、提示框宽度都不变；不改GameTooltip的字串锚点和对齐，别处用GameTooltip不受影响。
function DataBroker:FillTooltip(titleOffset)
    GameTooltip:ClearLines()
    GameTooltip:AddLine(L['集合石'], NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b, false, titleOffset)
    if C_LFGList.HasActiveEntryInfo() then
        -- 跟悬浮窗文字（UpdateLabel）一样取第2个返回值：活跃数，不算已拒绝/失效的。
        GameTooltip:AddDoubleLine(ICON1 .. L['申请人数'], (select(2, C_LFGList.GetNumApplicants())), 1, 1, 1, 1, 1, 1)
    else
        GameTooltip:AddDoubleLine(ICON1 .. L['申请中队伍'], (select(2, C_LFGList.GetNumApplications())), 1, 1, 1, 1, 1, 1)
    end
    local item = BrowsePanel:GetCurrentActivity()
    local label = item and format(L['“%s”总数'], item.text) or L['队伍总数']
    GameTooltip:AddDoubleLine(ICON2 .. label, self.activityCount or 0, 1, 1, 1, 1, 1, 1)
    GameTooltip:Show()
end

function DataBroker:OnInitialize()
    self.globalStorage = Profile:GetGlobalDataBrokerStorage()
    self.profileStorage = Profile:GetProfileDataBrokerStorage()
    local LDB = LibStub('LibDataBroker-1.1')
    local BrokerObject = LDB:NewDataObject('MeetingStone', {
        type = 'data source',
        icon = ADDON_LOGO,
        OnEnter = function(owner)
            local anchor = owner:GetBottom() < GetScreenHeight() / 2 and 'ANCHOR_TOP' or 'ANCHOR_BOTTOM'
            GameTooltip:SetOwner(owner, anchor)
            self:FillTooltip()
            -- 标题居中：先按左对齐排一遍量出两边能匀出多少，再带着左缩进重排一遍。
            local offset = TitleCenterOffset(GameTooltip)
            if offset then
                self:FillTooltip(offset)
            end
        end,

        OnLeave = function()
            GameTooltip:Hide()
        end,

        OnClick = function(owner, button)
            GameTooltip:Hide()
            if button ~= 'RightButton' then
                Addon:Toggle()
            end
        end
    })

    local BrokerPanel = CreateFrame('Button', nil, UIParent, 'BackdropTemplate') do
        BrokerPanel:SetSize(130, PANEL_HEIGHT)--lnui
        -- 存位置时按这个高度算底边（申请摘要伸出来那块不算），见SavePanelPosition。
        BrokerPanel.baseHeight = PANEL_HEIGHT
        BrokerPanel:SetToplevel(true)
        BrokerPanel:SetFrameStrata('HIGH')
        BrokerPanel:SetClampedToScreen(true)
        BrokerPanel:SetBackdrop{
            bgFile = [[Interface\ChatFrame\ChatFrameBackground]],
            edgeFile = [[Interface\Tooltips\UI-Tooltip-Border]],
            edgeSize = 16, tileSize = 16, tile = true,
            insets = {left = 4, right = 4, top = 4, bottom = 4},
        }
        BrokerPanel:SetBackdropColor(0, 0, 0, 0.3)
        BrokerPanel:SetBackdropBorderColor(1, 0.82, 0)
        if BrokerObject.OnEnter then
            BrokerPanel:SetScript('OnEnter', BrokerObject.OnEnter)
            BrokerPanel:SetScript('OnLeave', BrokerObject.OnLeave)
        end
        if BrokerObject.OnClick then
            BrokerPanel:SetScript('OnClick', BrokerObject.OnClick)
            BrokerPanel:RegisterForClicks('anyUp')
        end
        -- 用全账号位置还是本角色位置，改了要重载（Profile:SaveGlobalOption的needReload），这里只选一次。
        if Profile:GetGlobalPanelPos() == true then
            self.panelStorage = self.globalStorage
        else
            self.panelStorage = self.profileStorage
        end
        -- 申请摘要伸出来时按顶边重新挂（见ApplySummaryHeight）：存档的锚点可能是底边，直接加高会往上长。
        BrokerPanel.OnPositionRestored = function(panel)
            self:ApplySummaryHeight()
        end
        MakePanelDraggable(BrokerPanel, self.panelStorage)
        RestorePanelPosition(BrokerPanel, self.panelStorage)
    end

    -- 图标、文字、底下那道光都钉在收起时那26像素里（按顶边挂），摘要伸出来时它们不跟着往下跑。
    local BrokerIcon = BrokerPanel:CreateTexture(nil, 'ARTWORK') do
        BrokerIcon:SetSize(20, 20)
        BrokerIcon:SetPoint('LEFT', BrokerPanel, 'TOPLEFT', 5, -PANEL_HEIGHT / 2)
    end

    local BrokerText = BrokerPanel:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight') do
        BrokerText:SetPoint('CENTER', BrokerPanel, 'TOP', 10, -PANEL_HEIGHT / 2)
        BrokerText:SetText(BrokerObject.text)
    end

    local BrokerFlash = UI:GetClass('AlphaFlash'):New(BrokerPanel) do
        BrokerFlash:Hide()
        BrokerFlash:SetPoint('BOTTOM', BrokerPanel, 'TOP', 0, 2 - PANEL_HEIGHT)
        BrokerFlash:SetPoint('LEFT')
        BrokerFlash:SetPoint('RIGHT')
        BrokerFlash:SetHeight(30)
        BrokerFlash:SetTexture([[INTERFACE\CHATFRAME\ChatFrameTab-NewMessage]])
        BrokerFlash:SetVertexColor(1.00, 0.89, 0.18)
        BrokerFlash:SetBlendMode('ADD')
        BrokerFlash:SetAlpha(0.7)
    end

    -- 申请摘要：第一行申请人数，第二行坦克/治疗/输出三格，每格宽度固定，数字再长也不压到下一格的图标。
    -- 字体跟悬浮窗那行一样（GameFontHighlight），平时藏着，伸出来才显示。
    local Summary = CreateFrame('Frame', nil, BrokerPanel) do
        Summary:SetPoint('TOPLEFT', 4, -(PANEL_HEIGHT - 4))
        Summary:SetPoint('TOPRIGHT', -4, -(PANEL_HEIGHT - 4))
        Summary:SetHeight(SUMMARY_HEIGHT)
        Summary:Hide()

        local Total = Summary:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight')
        Total:SetPoint('TOP', 0, -2)
        Summary.Total = Total

        local cellWidth = (130 - 8) / 3
        Summary.Roles = {}
        for i = 1, 3 do
            local Role = Summary:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight')
            Role:SetPoint('TOPLEFT', (i - 1) * cellWidth + 2, -18)
            Role:SetWidth(cellWidth - 2)
            Role:SetJustifyH('LEFT')
            Role:SetWordWrap(false)
            Summary.Roles[i] = Role
        end
    end

    -- 有新申请时整块边框呼吸：头一次要亮时才建（见UpdateSummaryGlow）。
    self.BrokerIcon = BrokerIcon
    self.BrokerObject = BrokerObject
    self.BrokerPanel = BrokerPanel
    self.BrokerText = BrokerText
    self.BrokerFlash = BrokerFlash
    self.Summary = Summary
    -- 上次写进去的数，变了才改字。
    self.summaryCounts = { total = -1, -1, -1, -1 }

    LDB.RegisterCallback(self, 'LibDataBroker_AttributeChanged_MeetingStone', 'OnDataBrokerChanged')
    LibStub('LibDBIcon-1.0'):Register('MeetingStone', BrokerObject, Profile:GetMinimapDB())

    BrokerObject.text = L['集合石']
    BrokerObject.icon = [[Interface\AddOns\MeetingStoneFoehn\Media\Mark\0]]

    self:RegisterEvent('LFG_LIST_APPLICATION_STATUS_UPDATED', 'UpdateLabel')
    -- 两个都要注册：LFG_LIST_APPLICANT_UPDATED只是某个申请人变了，标签计数要靠列表变化这条。
    self:RegisterEvent('LFG_LIST_APPLICANT_LIST_UPDATED')
    self:RegisterEvent('LFG_LIST_APPLICANT_UPDATED')
    -- UpdateLabel看HasActiveEntryInfo()，活动创建或撤下时标签要在两个计数之间切。
    self:RegisterEvent('LFG_LIST_ACTIVE_ENTRY_UPDATE')
    self:RegisterMessage('MEETINGSTONE_ACTIVITIES_COUNT_UPDATED')
    self:RegisterMessage('MEETINGSTONE_SETTING_CHANGED')
    self:RegisterMessage('MEETINGSTONE_NEW_APPLICANT_STATUS_UPDATE')

    -- 申请摘要只看队长身份和主窗开没开，这几样变了重新判一次显不显示（数在申请人事件里另数）。
    -- 别直接登记RefreshSummary：AceEvent第一个参数是事件名，会被当成recount，换队长、名单变化都白数一遍申请人。
    self:RegisterEvent('PARTY_LEADER_CHANGED', 'OnSummaryCondition')
    self:RegisterEvent('GROUP_ROSTER_UPDATE', 'OnSummaryCondition')
    self:RegisterMessage('MEETINGSTONE_EXTRA_CHANGED')
    MainPanel:HookScript('OnShow', function()
        self:RefreshSummary()
    end)
    MainPanel:HookScript('OnHide', function()
        self:RefreshSummary()
    end)
end

function DataBroker:MEETINGSTONE_SETTING_CHANGED(_, key, value, onUser)
    if key == 'panel' then
        self.BrokerPanel:SetShown(value)
        self:RefreshSummary()
    elseif key == 'panelLock' then
        self.BrokerPanel:SetMovable(not value)
        if value then
            self.BrokerPanel:SetScript('OnDragStart', nil)
            self.BrokerPanel:SetScript('OnDragStop', nil)
        else
            MakePanelDraggable(self.BrokerPanel, self.panelStorage)
        end
    end
end

function DataBroker:OnDataBrokerChanged(_, name, key, value, object)
    if key == 'text' then
        self.BrokerText:SetText(value)
    elseif key == 'flash' then
        self.BrokerFlash:SetShown(value)
    elseif key == 'icon' then
        self.BrokerIcon:SetTexture(value)
    end
end

function DataBroker:MEETINGSTONE_ACTIVITIES_COUNT_UPDATED(_, count)
    self.activityCount = count
    self:UpdateLabel()
end

function DataBroker:LFG_LIST_APPLICANT_LIST_UPDATED(_, hasNewPending, hasNewPendingWithData)
    self:UpdateLabel()
    self:RefreshSummary(true)
end

-- 这个事件一个申请人来一条，成批申请时一帧里来好几十条；每条都重数整张申请人名单是N²。
-- 合并到下一帧处理一次（标签、摘要、熄小地图眼睛一起）。
function DataBroker:LFG_LIST_APPLICANT_UPDATED()
    if self.applicantUpdateQueued then
        return
    end
    self.applicantUpdateQueued = true
    if not self.flushApplicantUpdate then
        self.flushApplicantUpdate = function()
            self.applicantUpdateQueued = nil
            self:OnApplicantUpdated()
        end
    end
    C_Timer.After(0, self.flushApplicantUpdate)
end

function DataBroker:OnApplicantUpdated()
    if select(2, C_LFGList.GetNumApplicants()) == 0 then
        self:SetMinimapButtonGlow(false)
    end
    self:UpdateLabel()
    self:RefreshSummary(true)
end

-- 挂牌或撤牌：标签在两个计数之间切，摘要跟着显/收。
function DataBroker:LFG_LIST_ACTIVE_ENTRY_UPDATE()
    self:UpdateLabel()
    self:RefreshSummary(true)
end

function DataBroker:OnSummaryCondition()
    self:RefreshSummary()
end

function DataBroker:MEETINGSTONE_EXTRA_CHANGED(_, key)
    if key == 'BROKER_APPLICANT_SUMMARY' then
        self:RefreshSummary()
    end
end

function DataBroker:MEETINGSTONE_NEW_APPLICANT_STATUS_UPDATE()
    self:SetMinimapButtonGlow(ApplicantPanel:HasNewPending() and not ApplicantPanel:IsVisible())
    self:UpdateFlash()
    self:UpdateSummaryGlow()
end

-- 悬浮窗申请摘要：悬浮窗显示、主窗关着、挂着队伍、自己是队长（单人挂牌也算，跟自动邀请同一个IsGroupLeader），四样都满足才伸出来。
-- 设置在“界面”分类（BROKER_APPLICANT_SUMMARY，账号级，默认开）。
function DataBroker:IsSummaryWanted()
    if not Profile:GetExtra('BROKER_APPLICANT_SUMMARY') then
        return false
    end
    if not self.BrokerPanel:IsShown() or MainPanel:IsShown() then
        return false
    end
    local active = C_LFGList.HasActiveEntryInfo()
    if issecretvalue(active) or not active then
        return false
    end
    local leader = IsGroupLeader()
    if issecretvalue(leader) or not leader then
        return false
    end
    return true
end

-- 还在申请中的（申请着、已邀请待回）才数职责；拒了、撤了、超时、已进队的不数。
local ACTIVE_APPLICANT_STATUS = { applied = true, invited = true }

-- 总数用暴雪的活跃申请数（第2个返回值，跟悬浮窗那行一个口径）；职责按申请里每个成员勾的职责数，多选的每个都+1，
-- 一个职责都没勾的只进总数。读到secret的一项跳过，不猜。
local function CountApplicants()
    local total = select(2, C_LFGList.GetNumApplicants())
    if issecretvalue(total) or type(total) ~= 'number' then
        total = 0
    end
    local tank, healer, damage = 0, 0, 0
    local applicants = C_LFGList.GetApplicants()
    if type(applicants) == 'table' then
        for i = 1, #applicants do
            local id = applicants[i]
            local info = C_LFGList.GetApplicantInfo(id)
            if info and not issecrettable(info) then
                local status, numMembers = info.applicationStatus, info.numMembers
                if not issecretvalue(status) and ACTIVE_APPLICANT_STATUS[status]
                    and not issecretvalue(numMembers) and type(numMembers) == 'number' then
                    for index = 1, numMembers do
                        local _, _, _, _, _, _, isTank, isHealer, isDamage = C_LFGList.GetApplicantMemberInfo(id, index)
                        if isTank == true then tank = tank + 1 end
                        if isHealer == true then healer = healer + 1 end
                        if isDamage == true then damage = damage + 1 end
                    end
                end
            end
        end
    end
    return total, tank, healer, damage
end

-- 申请摘要那行职责图标：跟管理页“当前团队”同一套游戏图标。
local ROLE_ATLAS = { 'roleicon-tiny-tank', 'roleicon-tiny-healer', 'roleicon-tiny-dps' }

local function SetRoleCount(Summary, counts, i, value)
    if counts[i] ~= value then
        counts[i] = value
        Summary.Roles[i]:SetFormattedText('|A:%s:14:14|a %d', ROLE_ATLAS[i], value)
    end
end

-- recount：申请人名单变了，要重新数。只是显隐条件变了（换队长、开关主窗）时不数，伸出来那一下再数。
-- summaryOpen是“该伸着”（收的过渡里摘要还显示着，不能拿Summary:IsShown()判）。
function DataBroker:RefreshSummary(recount)
    local Summary = self.Summary
    local wanted = self:IsSummaryWanted()
    if not wanted then
        if self.summaryOpen then
            self.summaryOpen = false
            self:SetSummaryExpanded(false)
        end
        self:UpdateSummaryGlow()
        return
    end
    if recount or not self.summaryOpen then
        local counts = self.summaryCounts
        local total, tank, healer, damage = CountApplicants()
        if counts.total ~= total then
            counts.total = total
            Summary.Total:SetFormattedText('%s %d', L['申请人数'], total)
        end
        SetRoleCount(Summary, counts, 1, tank)
        SetRoleCount(Summary, counts, 2, healer)
        SetRoleCount(Summary, counts, 3, damage)
    end
    if not self.summaryOpen then
        self.summaryOpen = true
        Summary:Show()
        self:SetSummaryExpanded(true)
    end
    self:UpdateSummaryGlow()
end

-- 过渡的一帧：摘要淡入淡出，整块高度跟着进度走（按顶边挂，只动底边）。
-- 进度是0的时候是收起那一块，由收尾（DoneSummary）按存档放回去，这里不动锚点。
local function StepSummary(self, value)
    self.summaryProgress = value
    self.Summary:SetAlpha(value)
    if (self.summaryExtra or 0) > 0 or value > 0 then
        self.BrokerPanel:SetHeight(PANEL_HEIGHT + SUMMARY_HEIGHT * value)
    end
end

-- 收到头：摘要藏起来，按存档原样放回去（靠屏幕底边时被夹上去的那段也回到原位）。伸到头不用再做什么。
local function DoneSummary(self, value)
    if value <= 0 then
        self.Summary:Hide()
        self.Summary:SetAlpha(1)
        RestorePanelPosition(self.BrokerPanel, self.panelStorage)
        self.BrokerPanel:SetHeight(PANEL_HEIGHT)
    end
end

function DataBroker:SetSummaryExpanded(expanded)
    self.summaryExtra = expanded and SUMMARY_HEIGHT or 0
    local tween = self.summaryTween
    if not tween then
        tween = UI:NewTween(self.BrokerPanel, self, StepSummary, DoneSummary, 0)
        self.summaryTween = tween
    end
    if expanded then
        -- 伸出：先按存档放回去，RestorePanelPosition末尾调ApplySummaryHeight改成按顶边挂，高度按当前进度。
        RestorePanelPosition(self.BrokerPanel, self.panelStorage)
        -- 刚Show出来的摘要先按当前进度摆好（从收着开始就是全透明），别等下一帧才淡，免得闪一下。
        StepSummary(self, tween:GetValue())
        tween:Run(1, SUMMARY_OPEN_TIME)
    else
        tween:Run(0, SUMMARY_CLOSE_TIME)
    end
end

-- 伸出来时整块改成按顶边挂：先按收起的高度量出顶边和左边，再从那里往下长。靠近屏幕底边时由SetClampedToScreen往上夹，
-- 锚点不动，收起后回到原位。拖动时存的也是收起那一块（SavePanelPosition按baseHeight算底边）。
-- 伸缩过渡里高度按进度（summaryProgress），伸到头就是收起高度+摘要高度。
function DataBroker:ApplySummaryHeight()
    local extra = self.summaryExtra or 0
    if extra <= 0 then
        return
    end
    local panel = self.BrokerPanel
    panel:SetHeight(PANEL_HEIGHT)
    local left, top = panel:GetLeft(), panel:GetTop()
    if left and top then
        panel:ClearAllPoints()
        panel:SetPoint('TOPLEFT', UIParent, 'BOTTOMLEFT', left, top)
    end
    panel:SetHeight(PANEL_HEIGHT + extra * (self.summaryProgress or 0))
end

-- 有新申请、摘要伸着（摘要只在队长、主窗关着时伸）才亮；打开主窗/申请人面板、新申请处理完、不再是队长、收起时都灭。
-- 只开关一个呼吸贴图（AlphaFlash只动透明度），不重画整块。
function DataBroker:UpdateSummaryGlow()
    local on = self.summaryOpen and ApplicantPanel:HasNewPending() and not ApplicantPanel:IsVisible() and true or false
    local glow = self.SummaryGlow
    if not glow then
        if not on then
            return
        end
        local panel = self.BrokerPanel
        glow = UI:GetClass('AlphaFlash'):New(panel)
        glow:EnableMouse(false)
        glow:SetFrameLevel(panel:GetFrameLevel() + 1)
        glow:SetPoint('TOPLEFT', panel, 'TOPLEFT', -GLOW_OUTSET, GLOW_OUTSET)
        glow:SetPoint('BOTTOMRIGHT', panel, 'BOTTOMRIGHT', GLOW_OUTSET, -GLOW_OUTSET)
        glow:SetTexture(GLOW_TEXTURE)
        glow:SetBlendMode('ADD')
        glow:SetVertexColor(1, 0.82, 0)
        glow:SetDuration(1.2)
        glow:SetFromAlpha(0.55)
        glow:SetToAlpha(1)
        glow:Hide()
        self.SummaryGlow = glow
    end
    glow:SetShown(on)
end

function DataBroker:UpdateLabel()
    self.BrokerObject.text = format(
        TEXT_FORMAT,
        C_LFGList.HasActiveEntryInfo() and select(2, C_LFGList.GetNumApplicants()) or select(2, C_LFGList.GetNumApplications()),
        self.activityCount or 0
    )
end

local flashs = {
    {
        flash = function()
            return ApplicantPanel:HasNewPending()
        end,
        shown = function()
            return ApplicantPanel:IsVisible()
        end,
        -- 闪的是“管理活动”那颗页签：登记成页签的是ManagerPanel，申请人列表只是它里面的一块。
        panel = ManagerPanel,
    },
}

function DataBroker:UpdateFlash()
    local flash = false
    local icon = false

    for i, v in ipairs(flashs) do
        local f = v.flash()
        local s = v.shown()

        if v.panel then
            MainPanel:FlashTabByPanel(v.panel, f and not s)
        end

        icon = icon or f
        flash = flash or (f and not s)
    end

    self.BrokerObject.flash = flash
    if icon then
        FlashClientIcon()
    end
end

function DataBroker:SetMinimapButtonGlow(enable)
    -- 这把锁跟暴雪共用同一个名字（LFGList.lua里设的），后写的覆盖先写的。
    -- 第3个参数是眼睛脉冲几次，nil是一直响；暴雪给非队长只响6次，不传就会变成一直响，所以照暴雪给。
    local numPings
    if enable and not UnitIsGroupLeader('player', LE_PARTY_CATEGORY_HOME) then
        numPings = 6
    end
	QueueStatusButton:SetGlowLock("lfglist-applicant", enable, numPings);
end

-- 别为了让提示音走主声道去改暴雪排队眼睛动画的OnLoop脚本：会连带静掉暴雪自己的排队提示音。
-- 申请提示音由ApplicantPanel自己用Master声道播。
