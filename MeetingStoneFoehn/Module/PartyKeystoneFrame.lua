BuildEnv(...)

PartyKeystoneFrame = Addon:NewModule('PartyKeystoneFrame', 'AceEvent-3.0')

local function ReasonText(reason)
    if reason == 'party' then
        return L['需要先组队']
    elseif reason == 'cooldown' then
        return L['操作太频繁，稍后再试']
    elseif reason == 'send' then
        return L['发送失败，稍后再试']
    elseif reason == 'lockdown' then
        return L['当前场景不能请求队友钥石']
    end
end

function PartyKeystoneFrame:OnInitialize()
    local button = CreateFrame('Button', nil, BrowsePanel, 'UIMenuButtonStretchTemplate')
    do
        button:SetSize(83, 31)
        button:SetPoint('RIGHT', BrowsePanel.RefreshButton, 'LEFT', 0, 0)
        button:SetText(L['队友钥石'])
        button:SetNormalFontObject('GameFontNormal')
        button:SetHighlightFontObject('GameFontHighlight')
        button:SetDisabledFontObject('GameFontDisable')
        button:RegisterForClicks('AnyUp')
        button:SetScript('OnEnter', function()
            self:ShowTooltip()
        end)
        button:SetScript('OnLeave', function()
            self:HideTooltip()
        end)
        button:SetScript('OnClick', function(_, mouse)
            self:OnClick(mouse)
        end)
    end
    self.Button = button

    self:RegisterMessage('MEETINGSTONE_PARTY_KEYSTONE_UPDATED', 'OnKeystoneUpdated')
    self:RegisterMessage('MEETINGSTONE_PARTY_KEYSTONE_ROSTER', 'OnRosterChanged')
    self:RegisterMessage('MEETINGSTONE_PARTY_KEYSTONE_OPTION', 'OnOptionChanged')
    self:RegisterMessage('MEETINGSTONE_BROWSE_ACTIVITY_CHANGED', 'UpdateButton')

    BrowsePanel:HookScript('OnHide', function()
        self:HideTooltip()
    end)
    BrowsePanel:HookScript('OnShow', function()
        self:UpdateButton()
    end)

    self:UpdateButton()
end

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
        self:HideTooltip()
        return
    end
    button:Enable()
end

function PartyKeystoneFrame:ShowTooltip()
    if not self.Button:IsShown() then
        return
    end
    self.hovering = true
    self:RenderTooltip()
end

function PartyKeystoneFrame:HideTooltip()
    self.hovering = false
    self.status = nil
    if GameTooltip:GetOwner() == self.Button then
        GameTooltip:Hide()
    end
end

function PartyKeystoneFrame:RenderTooltip()
    if not self.hovering or not self.Button:IsShown() then
        return
    end
    local tooltip = GameTooltip
    tooltip:SetOwner(self.Button, 'ANCHOR_RIGHT')
    tooltip:SetText(L['队友钥石'])
    tooltip:AddLine(L['左键发送本人钥石信息'], 0.8, 0.8, 0.8)
    tooltip:AddLine(L['右键同步钥石信息'], 0.8, 0.8, 0.8)

    local roster = PartyKeystone:GetRoster()
    local missing = PartyKeystone:IsReplyOverdue() and L['未响应'] or L['未知']
    for _, member in ipairs(roster) do
        local key = PartyKeystone:Get(member.fullName)
        local dungeon, level
        if not key then
            dungeon, level = missing, ''
        elseif key.level == 0 then
            dungeon, level = L['无钥石'], ''
        else
            local name = C_ChallengeMode.GetMapUIInfo(key.mapID)
            if type(name) ~= 'string' or issecretvalue(name) or name == '' then
                name = L['未知地下城']
            end
            dungeon, level = name, '+' .. key.level
        end
        tooltip:AddLine(format('%s  %s  %s', member.name, dungeon, level), 1, 1, 1)
    end

    if self.status then
        tooltip:AddLine(self.status, 1, 0.2, 0.2)
    end
    tooltip:Show()
end

function PartyKeystoneFrame:OnClick(mouse)
    local ok, reason
    if mouse == 'LeftButton' then
        ok, reason = PartyKeystone:AnnounceOwnKey(true)
    elseif mouse == 'RightButton' then
        ok, reason = PartyKeystone:Request()
    else
        return
    end
    self.status = ok and nil or ReasonText(reason)
    self:RenderTooltip()
end

function PartyKeystoneFrame:OnKeystoneUpdated()
    self:RenderTooltip()
end

function PartyKeystoneFrame:OnRosterChanged()
    self:UpdateButton()
    self:RenderTooltip()
end

function PartyKeystoneFrame:OnOptionChanged()
    self:UpdateButton()
    if not PartyKeystone:IsFeatureOn() then
        self:HideTooltip()
    end
end
