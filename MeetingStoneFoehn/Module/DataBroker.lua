
BuildEnv(...)

DataBroker = Addon:NewModule('DataBroker', 'AceEvent-3.0')

local ICON1 = [[|TInterface\AddOns\MeetingStoneFoehn\Media\DataBroker:12:12:0:0:128:32:0:32:0:32|t]]
local ICON2 = [[|TInterface\AddOns\MeetingStoneFoehn\Media\DataBroker:12:12:0:0:128:32:32:65:0:32|t]]
local TEXT_FORMAT = format('%s %%d   %s %%d', ICON1, ICON2)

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

function DataBroker:OnInitialize()
    self.profile = Profile:GetCharacterDB().profile
    self.globalStorage = Profile:GetGlobalDataBrokerStorage()
    self.profileStorage = Profile:GetProfileDataBrokerStorage()
    local LDB = LibStub('LibDataBroker-1.1')
    local BrokerObject = LDB:NewDataObject('MeetingStone', {
        type = 'data source',
        icon = ADDON_LOGO,
        OnEnter = function(owner)
            local anchor = owner:GetBottom() < GetScreenHeight() / 2 and 'ANCHOR_TOP' or 'ANCHOR_BOTTOM'
            GameTooltip:SetOwner(owner, anchor)
            GameTooltip:SetText(L['集合石'])
            if C_LFGList.HasActiveEntryInfo() then
                GameTooltip:AddDoubleLine(ICON1 .. L['申请人数'], (select(2, C_LFGList.GetNumApplicants())), 1, 1, 1, 1, 1, 1)
            else
                GameTooltip:AddDoubleLine(ICON1 .. L['申请中活动'], (select(2, C_LFGList.GetNumApplications())), 1, 1, 1, 1, 1, 1)
            end
            local item = BrowsePanel:GetCurrentActivity()
            local label = item and format(L['“%s”总数'], item.text) or L['活动总数']
            GameTooltip:AddDoubleLine(ICON2 .. label, self.activityCount or 0, 1, 1, 1, 1, 1, 1)

            GameTooltip:Show()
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
    LibStub('LibDBIcon-1.0'):Register('MeetingStone', BrokerObject, self.profile.minimap)

    BrokerObject.text = L['集合石']
    BrokerObject.icon = [[Interface\AddOns\MeetingStoneFoehn\Media\Mark\0]]

    self:RegisterEvent('LFG_LIST_APPLICATION_STATUS_UPDATED', 'UpdateLabel')
    self:RegisterEvent('LFG_LIST_APPLICANT_LIST_UPDATED')
    self:RegisterEvent('LFG_LIST_APPLICANT_UPDATED')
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
    local numPings
    if enable and not UnitIsGroupLeader('player', LE_PARTY_CATEGORY_HOME) then
        numPings = 6
    end
	QueueStatusButton:SetGlowLock("lfglist-applicant", enable, numPings);
end

