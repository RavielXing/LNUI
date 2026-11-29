
BuildEnv(...)

DataBroker = Addon:NewModule('DataBroker', 'AceEvent-3.0')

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
end

local function MakePanelDraggable(frame, storage)
    frame:SetMovable(true)
    frame:SetScript('OnDragStart', function(f)
        f:StartMoving()
    end)
    frame:SetScript('OnDragStop', function(f)
        f:StopMovingOrSizing()
        SavePanelPosition(f, storage)
    end)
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
        GameTooltip:AddDoubleLine(ICON1 .. L['申请中活动'], (select(2, C_LFGList.GetNumApplications())), 1, 1, 1, 1, 1, 1)
    end
    local item = BrowsePanel:GetCurrentActivity()
    local label = item and format(L['“%s”总数'], item.text) or L['活动总数']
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
        BrokerPanel:SetSize(130, 26)--lnui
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
        MakePanelDraggable(BrokerPanel, self.panelStorage)
        RestorePanelPosition(BrokerPanel, self.panelStorage)
    end

    local BrokerIcon = BrokerPanel:CreateTexture(nil, 'ARTWORK') do
        BrokerIcon:SetSize(20, 20)
        BrokerIcon:SetPoint('LEFT', 5, 0)
    end

    local BrokerText = BrokerPanel:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight') do
        BrokerText:SetPoint('CENTER', 10, 0)
        BrokerText:SetText(BrokerObject.text)
    end

    local BrokerFlash = UI:GetClass('AlphaFlash'):New(BrokerPanel) do
        BrokerFlash:Hide()
        BrokerFlash:SetPoint('BOTTOM', 0, 2)
        BrokerFlash:SetPoint('LEFT')
        BrokerFlash:SetPoint('RIGHT')
        BrokerFlash:SetHeight(30)
        BrokerFlash:SetTexture([[INTERFACE\CHATFRAME\ChatFrameTab-NewMessage]])
        BrokerFlash:SetVertexColor(1.00, 0.89, 0.18)
        BrokerFlash:SetBlendMode('ADD')
        BrokerFlash:SetAlpha(0.7)
    end

    self.BrokerIcon = BrokerIcon
    self.BrokerObject = BrokerObject
    self.BrokerPanel = BrokerPanel
    self.BrokerText = BrokerText
    self.BrokerFlash = BrokerFlash

    LDB.RegisterCallback(self, 'LibDataBroker_AttributeChanged_MeetingStone', 'OnDataBrokerChanged')
    LibStub('LibDBIcon-1.0'):Register('MeetingStone', BrokerObject, Profile:GetMinimapDB())

    BrokerObject.text = L['集合石']
    BrokerObject.icon = [[Interface\AddOns\MeetingStoneFoehn\Media\Mark\0]]

    self:RegisterEvent('LFG_LIST_APPLICATION_STATUS_UPDATED', 'UpdateLabel')
    -- 两个都要注册：LFG_LIST_APPLICANT_UPDATED只是某个申请人变了，标签计数要靠列表变化这条。
    self:RegisterEvent('LFG_LIST_APPLICANT_LIST_UPDATED')
    self:RegisterEvent('LFG_LIST_APPLICANT_UPDATED')
    -- UpdateLabel看HasActiveEntryInfo()，活动创建或撤下时标签要在两个计数之间切。
    self:RegisterEvent('LFG_LIST_ACTIVE_ENTRY_UPDATE', 'UpdateLabel')
    self:RegisterMessage('MEETINGSTONE_ACTIVITIES_COUNT_UPDATED')
    self:RegisterMessage('MEETINGSTONE_SETTING_CHANGED')
    self:RegisterMessage('MEETINGSTONE_NEW_APPLICANT_STATUS_UPDATE')
end

function DataBroker:MEETINGSTONE_SETTING_CHANGED(_, key, value, onUser)
    if key == 'panel' then
        self.BrokerPanel:SetShown(value)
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
end

function DataBroker:LFG_LIST_APPLICANT_UPDATED()
    if select(2, C_LFGList.GetNumApplicants()) == 0 then
        self:SetMinimapButtonGlow(false)
    end
    self:UpdateLabel()
end

function DataBroker:MEETINGSTONE_NEW_APPLICANT_STATUS_UPDATE()
    self:SetMinimapButtonGlow(ApplicantPanel:HasNewPending() and not ApplicantPanel:IsVisible())
    self:UpdateFlash()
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