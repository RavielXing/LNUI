-- 浏览页刷新按钮左边的“队友钥石”按钮：悬停出GameTooltip，左键发自己的钥匙，右键同步队友。
-- 数据全由PartyKeystone给，这里只管显示；别的钥石插件的框一概不碰。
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
    local button = UI:CreatePressButton(BrowsePanel)
    do
        button:SetSize(83, 31)
        -- 从左到右：队友钥石、大秘境、通用过滤、刷新；大秘境按钮稍后才建，先挂通用过滤左侧兜底，
        -- CreateSeasonFilterButton里建好大秘境按钮后会再把自己锚到它左边。
        local anchor = BrowsePanel.SeasonFilterButton or BrowsePanel.AdvButton
        button:SetPoint('RIGHT', anchor, 'LEFT', 0, 0)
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
    -- 按钮只在地下城分类露出来，浏览页切活动类型时跟着判一次。
    self:RegisterMessage('MEETINGSTONE_BROWSE_ACTIVITY_CHANGED', 'UpdateButton')

    BrowsePanel:HookScript('OnHide', function()
        self:HideTooltip()
    end)
    -- 浏览页重新打开时活动下拉可能已经恢复好了，但不会为此再发一次活动切换消息，这里补判一次。
    BrowsePanel:HookScript('OnShow', function()
        self:UpdateButton()
    end)

    self:UpdateButton()
end

-- 只在地下城分类、开关开着、不在团队时露出来；没组队也显示，左键能发“说”。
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

-- GameTooltip是全局共用的：名单变动、换分类、关开关都会走到这里，那时它可能正挂在背包、头像这些别处，
-- 只收自己挂出来的那次。
-- 上次点击失败的那句红字只陪这一次悬停：移开就清，过几分钟再悬停不再挂着旧原因。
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
    -- 没数据的人：请求等够了还没回就是“未响应”，跟“无钥石”（对方明确说没有）分开。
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
