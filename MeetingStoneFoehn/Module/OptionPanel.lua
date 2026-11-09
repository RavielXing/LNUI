BuildEnv(...)

SettingPanel = Addon:NewModule(CreateFrame('Frame', nil, MainPanel), 'SettingPanel', 'AceEvent-3.0')

local BINDING_KEY = 'MEETINGSTONE_TOGGLE'
local UIScaleTimer = nil
local IsAddOnLoaded = C_AddOns.IsAddOnLoaded

local RELOAD_MARK = ' |cffff8000*|r'
local COLUMN_GAP = 20
local FOOTNOTE_HEIGHT = 20
local NAV_WIDTH = 150
local NAV_ITEM_HEIGHT = 32

local TWO_LINE_TOGGLE = 'MeetingStoneTwoLineToggle'

local function RegisterTwoLineToggle()
    local AceGUI = LibStub('AceGUI-3.0', true)
    if not AceGUI or AceGUI:GetWidgetVersion(TWO_LINE_TOGGLE) then
        return
    end

    local methods = {}

    local function UpdateHeight(self)
        local height = math.max(24, math.ceil(self.text:GetStringHeight()) + 2)
        if self.desc and self.desc:IsShown() then
            height = height + math.ceil(self.desc:GetStringHeight()) + 2
        end
        self:SetHeight(height)
    end

    function methods:OnAcquire()
        self:SetValue(false)
        self:SetDisabled(nil)
        self:SetDescription(nil)
        self:SetWidth(200)
    end

    function methods:OnWidthSet()
        UpdateHeight(self)
    end

    function methods:SetLabel(label)
        self.text:SetText(label)
        UpdateHeight(self)
    end

    function methods:SetValue(value)
        self.checked = value and true or false
        self.check:SetShown(self.checked)
    end

    function methods:GetValue()
        return self.checked
    end

    function methods:SetTriState()
    end

    function methods:SetDisabled(disabled)
        self.disabled = disabled
        if disabled then
            self.frame:Disable()
            self.text:SetTextColor(0.5, 0.5, 0.5)
        else
            self.frame:Enable()
            self.text:SetTextColor(1, 1, 1)
        end
    end

    function methods:SetDescription(desc)
        if desc and desc ~= '' then
            if not self.desc then
                local f = self.frame:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
                f:SetJustifyH('LEFT')
                f:SetJustifyV('TOP')
                f:SetPoint('TOPLEFT', self.text, 'BOTTOMLEFT', 0, -2)
                f:SetPoint('RIGHT', self.frame, 'RIGHT', 0, 0)
                self.desc = f
            end
            self.desc:Show()
            self.desc:SetText(desc)
        elseif self.desc then
            self.desc:SetText('')
            self.desc:Hide()
        end
        UpdateHeight(self)
    end

    local function Constructor()
        local frame = CreateFrame('Button', nil, UIParent)
        frame:Hide()
        frame:EnableMouse(true)
        frame:SetScript('OnEnter', function(f) f.obj:Fire('OnEnter') end)
        frame:SetScript('OnLeave', function(f) f.obj:Fire('OnLeave') end)
        frame:SetScript('OnClick', function(f)
            local self = f.obj
            if self.disabled then
                return
            end
            self:SetValue(not self.checked)
            PlaySound(self.checked and 856 or 857)
            self:Fire('OnValueChanged', self.checked)
        end)

        local checkbg = frame:CreateTexture(nil, 'ARTWORK')
        checkbg:SetSize(24, 24)
        checkbg:SetPoint('TOPLEFT')
        checkbg:SetTexture(130755)

        local check = frame:CreateTexture(nil, 'OVERLAY')
        check:SetAllPoints(checkbg)
        check:SetTexture(130751)

        local highlight = frame:CreateTexture(nil, 'HIGHLIGHT')
        highlight:SetTexture(130753)
        highlight:SetBlendMode('ADD')
        highlight:SetAllPoints(checkbg)

        local text = frame:CreateFontString(nil, 'OVERLAY', 'GameFontHighlight')
        text:SetJustifyH('LEFT')
        text:SetJustifyV('TOP')
        text:SetPoint('TOPLEFT', checkbg, 'TOPRIGHT', 4, 0)
        text:SetPoint('RIGHT', frame, 'RIGHT', 0, 0)

        local widget = {
            frame     = frame,
            checkbg   = checkbg,
            check     = check,
            highlight = highlight,
            text      = text,
            type      = TWO_LINE_TOGGLE,
        }
        for method, func in pairs(methods) do
            widget[method] = func
        end
        return AceGUI:RegisterAsWidget(widget)
    end

    AceGUI:RegisterWidgetType(TWO_LINE_TOGGLE, Constructor, 1)
end

function SettingPanel:OnInitialize()
    RegisterTwoLineToggle()
    UI:Embed(self, 'Owner')
    MainPanel:RegisterPanel(L['设置'], self, 3)


    self.db = Profile:GetCharacterDB()

    local order
    do
        local index = 0
        function order()
            index = index + 1
            return index
        end
    end

    local globalOptions = {
        ['showclassico']      = true,
		['showspecico']      = true,
		['showSmRoleIco']      = true,
        ['classIcoMsOnly']    = true,
        ['showWindClassIco']  = true,
        ['enableLeaderColor'] = true,
        ['memberNameInTooltipDungeon'] = true,
        ['memberNameInTooltipRaid'] = true,
        ['enableArmoryLink']  = true,
        ['globalPanelPos']    = true,
    }

    local options = {
        type = 'group',
        name = L['设置'],
        get = function(items)
            local item = items[#items]

            if globalOptions[item] == true then
                return Profile:GetGlobalOption(item)
            else
                return Profile:GetSetting(item)
            end
        end,
        set = function(items, value)
            local item = items[#items]

            if globalOptions[item] == true then
                if Profile:SaveGlobalOption(item, value) then
                    UI:CallWarningDialog(L['需要重载UI！'], true, nil, ReloadUI)
                end
            else
                Profile:SetSetting(item, value)
            end
        end,
        args = {
            col1 = {
                type = 'group',
                name = '',
                order = order(),
                args = {
                    ui = {
                        type = 'group',
                        name = L['界面'],
                        inline = true,
                        order = order(),
                        args = {
                            minimap = {
                                type = 'toggle',
                                name = L['显示小地图图标'],
                                width = 'full',
                                order = order(),
                                get = function()
                                    return not self.db.profile.minimap.hide
                                end,
                                set = function(_, value)
                                    self.db.profile.minimap.hide = not value
                                    if value then
                                        LibStub('LibDBIcon-1.0'):Show('MeetingStone')
                                    else
                                        LibStub('LibDBIcon-1.0'):Hide('MeetingStone')
                                    end
                                end
                            },
                            panel = {
                                type = 'toggle',
                                name = L['显示悬浮窗'],
                                desc = L['也可以用/ms、/meetingstone打开集合石'],
                                width = 'full',
                                order = order(),
                            },
                            panelLock = {
                                type = 'toggle',
                                name = L['锁定悬浮窗'],
                                width = 'full',
                                order = order(),
                                disabled = function()
                                    return not self.db.profile.settings.panel
                                end
                            },
                            globalPanelPos = {
                                type = 'toggle',
                                name = L['悬浮窗位置全角色统一'] .. RELOAD_MARK,
                                width = 'full',
                                order = order(),
                                disabled = function()
                                    return not self.db.profile.settings.panel
                                end
                            },
                            enablePartyKeystone = {
                                type = 'toggle',
                                name = L['显示队友钥石按钮'],
                                desc = L['浏览页地下城分类下，刷新按钮左边加一个“队友钥石”按钮，悬停能看到小队成员的钥石。关掉后按钮不出现，也不收发钥石消息。'],
                                width = 'full',
                                order = order(),
                                get = function() return Profile:GetGlobalOption('enablePartyKeystone') == true end,
                                set = function(_, v)
                                    Profile:SaveGlobalOption('enablePartyKeystone', v and true or false)
                                    PartyKeystone:OnOptionChanged()
                                end,
                            },
                            uiScale = {
                                type = 'range',
                                name = L['界面缩放比例'],
                                width = 'full',
                                order = order(),
                                min = 0.5,
                                max = 2.0,
                                step = 0.1,
                                get = function()
                                    return self.db.profile.settings.uiscale or DEFAULT_CONFIG.fallback.uiscale
                                end,
                                set = function(info, key)
                                    self.db.profile.settings.uiscale = key
                                    if (UIScaleTimer ~= nil) then
                                        UIScaleTimer:Cancel()
                                    end
                                    UIScaleTimer = C_Timer.NewTimer(0.5, function() MainPanel:SetScale(key) end)
                                end
                            },
                            key = {
                                type = 'keybinding',
                                name = L['打开/关闭集合石组团按键设置'],
                                width = 'full',
                                order = order(),
                                get = function()
                                    return GetBindingKey(BINDING_KEY)
                                end,
                                set = function(info, key)
                                    if InCombatLockdown() then
                                        System:Log(ERR_NOT_IN_COMBAT)
                                        return
                                    end
                                    local first, second = GetBindingKey(BINDING_KEY)
                                    if key ~= '' then
                                        SetBinding(key, BINDING_KEY)
                                    end
                                    if first and first ~= key then
                                        SetBinding(first, nil)
                                    end
                                    if second and second ~= key then
                                        SetBinding(second, nil)
                                        SetBinding(second, BINDING_KEY)
                                    end
                                    SaveBindings(GetCurrentBindingSet())
                                end,
                                confirm = function(info, key)
                                    local action = GetBindingAction(key)
                                    if action ~= '' and action ~= BINDING_KEY then
                                        return L['按键已绑定到|cffffd100%s|r，你确定要覆盖吗？']:format(_G
                                            ['BINDING_NAME_' .. action] or action)
                                    end
                                end
                            },
                        },
                    },
                },
            },
            col2 = {
                type = 'group',
                name = '',
                order = order(),
                args = {
                    list = {
                        type = 'group',
                        name = L['列表显示'],
                        inline = true,
                        order = order(),
                        args = {
                            showclassico = {
                                type = 'toggle',
                                name = L['显示职业图标'] .. RELOAD_MARK,
                                width = 'full',
                                order = order(),
                            },
                            showspecico = {
                                type = 'toggle',
                                name = L['显示专精图标'],
                                hidden = function()
                                    return not Profile:GetShowClassIco()
                                end,
                                width = 'full',
                                order = order(),
                            },
                            showSmRoleIco = {
                                type = 'toggle',
                                name = L['显示小职责图标'],
                                hidden = function()
                                    return not Profile:GetShowClassIco()
                                end,
                                width = 'full',
                                order = order(),
                            },
                            classIcoMsOnly = {
                                type = 'toggle',
                                name = L['只在集合石上显示职业图标'] .. RELOAD_MARK,
                                hidden = function()
                                    return not Profile:GetShowClassIco()
                                end,
                                width = 'full',
                                order = order(),
                            },
                            enableLeaderColor = {
                                type = 'toggle',
                                name = L['显示队长职业颜色'],
                                width = 'full',
                                order = order(),
                            },
                            memberNameInTooltipDungeon = {
                                type = 'toggle',
                                name = L['地下城提示框显示队员名字'],
                                desc = L['悬停地下城队伍时，队员那列显示角色名（专精）而不是职业'],
                                width = 'full',
                                order = order(),
                            },
                            memberNameInTooltipRaid = {
                                type = 'toggle',
                                name = L['团本提示框显示队员名字'],
                                desc = L['开启后每名队员单独一行，团队人数多时提示框会比较长'],
                                width = 'full',
                                order = order(),
                            },
                            showWindClassIco = {
                                type = 'toggle',
                                name = L['显示Wind职业图标'] .. RELOAD_MARK,
                                width = 'full',
                                order = order(),
                                hidden = function()
                                    return not IsAddOnLoaded("ElvUI_WindTools")
                                end,
                                disabled = function()
                                    return not IsAddOnLoaded("ElvUI_WindTools")
                                end
                            },
                            enableArmoryLink = {
                                type = 'toggle',
                                name = L['右键菜单显示英雄榜链接'],
                                desc = L['队长和申请人的右键菜单里加“复制英雄榜链接”。WCL链接不受这个开关影响，一直都有。'],
                                width = 'full',
                                order = order(),
                            },
                            pinAppliedGroup = {
                                type = 'toggle',
                                name = L['置顶悬浮申请队伍'],
                                desc = L['已申请的队伍（等待回复、待处理、已邀请未接受）固定在列表顶部一块区域，下拉时不会滚出视野。关闭后恢复普通列表。'],
                                width = 'full',
                                order = order(),
                                get = function() return Profile:GetExtra('PIN_APPLIED_GROUP') end,
                                set = function(_, v) Profile:SetExtra('PIN_APPLIED_GROUP', v and true or false) end,
                            },
                        },
                    },
                },
            },
            col3 = {
                type = 'group',
                name = '',
                order = order(),
                args = {
                    filter = {
                        type = 'group',
                        name = L['过滤与屏蔽'],
                        inline = true,
                        order = order(),
                        args = {
                            packedPvp = {
                                type = 'toggle',
                                name = L['活动类型过滤器整合PvP活动'],
                                width = 'full',
                                order = order(),
                            },
                            modifierBlock = {
                                type = 'toggle',
                                name = L['启用Ctrl/Shift屏蔽队伍快捷键'],
                                desc = L['Ctrl+左键屏蔽队长 / Shift+左键屏蔽同标题队伍'],
                                width = 'full',
                                order = order(),
                                get = function() return Profile:GetExtra('MODIFIER_BLOCK') end,
                                set = function(_, v) Profile:SetExtra('MODIFIER_BLOCK', v) end,
                            },
                        },
                    },
                    notice = {
                        type = 'group',
                        name = L['通知'],
                        inline = true,
                        order = order(),
                        args = {
                            sound = {
                                type = 'toggle',
                                name = L['启用活动申请提示音'],
                                width = 'full',
                                order = order(),
                            },
                            ignoreTipsLog = {
                                type = 'toggle',
                                name = L['显示屏蔽提示'],
                                desc = L['屏蔽了队长或同标题玩家时，聊天框里显示一次提示信息'],
                                width = 'full',
                                order = order(),
                                get = function() return Profile:GetExtra('IGNORE_TIPS_LOG') end,
                                set = function(_, v) Profile:SetExtra('IGNORE_TIPS_LOG', v) end,
                            },
                            joinedNotice = {
                                type = 'toggle',
                                name = L['进组提示'],
                                desc = L['进组后在本机聊天框显示活动名、队长和标题；只自己看得到，不发聊天消息。'],
                                width = 'full',
                                order = order(),
                                get = function() return Profile:GetExtra('JOINED_NOTICE') end,
                                set = function(_, v) Profile:SetExtra('JOINED_NOTICE', v and true or false) end,
                            },
                        },
                    },
                    extraFeature = {
                        type = 'group',
                        name = L['额外功能'],
                        inline = true,
                        order = order(),
                        args = {
                            autoDeclineLoginInvite = {
                                type = 'toggle',
                                dialogControl = TWO_LINE_TOGGLE,
                                name = L['自动拒绝进入游戏10秒内的所有\n非集合石组队邀请（防广告脚本）'],
                                desc = L['登录或换角色进入游戏后的10秒内生效，/reload和普通换地图不算。好友、公会的邀请也会拒掉。只拒普通组队邀请，集合石的申请和邀请不受影响。'],
                                width = 'full',
                                order = order(),
                                get = function() return LoginInviteGuard.IsEnabled() end,
                                set = function(_, v) Profile:SetExtra('AUTO_DECLINE_LOGIN_INVITE', v and true or false) end,
                            },
                        },
                    },
                    other = {
                        type = 'group',
                        name = L['其他'],
                        inline = true,
                        order = order(),
                        args = {
                            enableNativeUI = {
                                type = 'toggle',
                                name = L['使用旧版集合石UI'] .. RELOAD_MARK,
                                desc = L['打开后主窗恢复旧版集合石界面；默认关闭，新界面是默认方案；/reload生效。'],
                                width = 'full',
                                order = order(),
                                get = function()
                                    return not Profile:GetGlobalOption('enableNativeUI')
                                end,
                                set = function(_, value)
                                    if Profile:SaveGlobalOption('enableNativeUI', not value) then
                                        UI:CallWarningDialog(L['需要重载UI！'], true, nil, ReloadUI)
                                    end
                                end,
                            },
                            clearhistory = {
                                type = 'execute',
                                name = L['清理最近创建及搜索列表'],
                                width = 'full',
                                order = order(),
                                confirm = function()
                                    return L['你确定要清理最近创建及搜索列表吗？']
                                end,
                                func = function()
                                    Profile:ClearHistory()
                                end
                            },
                            cancelApplications = {
                                type = 'execute',
                                name = L['强制清空所有申请'],
                                desc = L['取消身上所有的队伍申请，自己挂的活动不受影响。申请卡住、一直显示正在申请时用。'],
                                width = 'full',
                                order = order(),
                                confirm = function()
                                    return L['你确定要取消所有的队伍申请吗？']
                                end,
                                func = function()
                                    BrowsePanel:CancelAllApplications()
                                end
                            },
                        },
                    },
                },
            },
        }
    }

    local function NoBareTooltip(group)
        for _, option in pairs(group.args) do
            if option.type == 'group' then
                NoBareTooltip(option)
            elseif option.desc == nil and option.descStyle == nil then
                option.descStyle = 'inline'
            end
        end
    end
    NoBareTooltip(options)

    LibStub('AceConfigRegistry-3.0'):RegisterOptionsTable('MeetingStone', options)

    if UI.native then
        self:BuildNativeOptions(options)
        return
    end

    local columns = {}
    for i, path in ipairs({ 'col1', 'col2', 'col3' }) do
        local group = LibStub('AceGUI-3.0'):Create('SimpleGroup')
        group.frame:ClearAllPoints()
        group.frame:SetParent(self)
        group.frame:Show()
        if i == 1 then
            group.frame:SetPoint('TOPLEFT', 0, 0)
        else
            group.frame:SetPoint('TOPLEFT', columns[i - 1].group.frame, 'TOPRIGHT', COLUMN_GAP, 0)
        end
        columns[i] = { group = group, path = path }
    end

    local resetAllButton = CreateFrame('Button', nil, self, 'UIPanelButtonTemplate')
    resetAllButton:SetPoint('TOP', MainPanel, 'TOP', 0, -40)
    resetAllButton:SetText(L['恢复全部默认设置'])
    resetAllButton:SetSize(math.max(200, math.ceil(resetAllButton:GetFontString():GetStringWidth()) + 40), 22)
    resetAllButton:SetScript('OnClick', function()
        UI:CallMessageDialog(L['所有设置恢复默认，最近搜索、最近创建和面板位置一起清掉，黑/白名单和最近玩友保留。点确定后界面会重载，不能撤销。'],
            function(accepted)
                if accepted then
                    Profile:ResetAllAndReload()
                end
            end)
    end)

    local footnote = self:CreateFontString(nil, 'ARTWORK', 'GameFontDisableSmall')
    footnote:SetPoint('BOTTOMLEFT', 4, (FOOTNOTE_HEIGHT - 10) / 2)
    footnote:SetText(RELOAD_MARK:sub(2) .. ' ' .. L['改动后需要重载界面'])

    self:HookScript('OnShow', function()
        local width = (self:GetWidth() - COLUMN_GAP * 2) / 3
        for _, column in ipairs(columns) do
            if width > 0 then
                column.group:SetWidth(width)
            end
            LibStub('AceConfigDialog-3.0'):Open('MeetingStone', column.group, column.path)
        end
    end)
    self:HookScript('OnHide', function()
        for _, column in ipairs(columns) do
            column.group:ReleaseChildren()
        end
    end)
end

local function SortedArgs(group)
    local list = {}
    for key, option in pairs(group.args or {}) do
        list[#list + 1] = {
            key = key,
            option = option,
            order = type(option.order) == 'number' and option.order or 0,
        }
    end
    table.sort(list, function(a, b)
        if a.order == b.order then
            return a.key < b.key
        end
        return a.order < b.order
    end)
    return list
end

function SettingPanel:OptionNode(path)
    local node = self.options
    for i = 1, #path do
        node = node and node.args and node.args[path[i]]
    end
    return node
end

function SettingPanel:OptionGetter(path)
    local node, getter = self.options, self.options.get
    for i = 1, #path do
        node = node and node.args and node.args[path[i]]
        if not node then
            return nil
        end
        if node.get then
            getter = node.get
        end
    end
    return getter
end

function SettingPanel:OptionSetter(path)
    local node, setter = self.options, self.options.set
    for i = 1, #path do
        node = node and node.args and node.args[path[i]]
        if not node then
            return nil
        end
        if node.set then
            setter = node.set
        end
    end
    return setter
end

function SettingPanel:OptionMember(path, member)
    local node, value = self.options, nil
    for i = 1, #path do
        node = node and node.args and node.args[path[i]]
        if not node then
            return nil
        end
        if node[member] ~= nil then
            value = node[member]
        end
    end
    return value
end

function SettingPanel:OptionValue(path)
    local getter = self:OptionGetter(path)
    return getter and getter(path)
end

function SettingPanel:OptionSet(path, value)
    local setter = self:OptionSetter(path)
    if setter then
        setter(path, value)
    end
end

function SettingPanel:OptionFlag(path, flag)
    local value = self:OptionMember(path, flag)
    if type(value) == 'function' then
        return value(path)
    end
    return value
end

function SettingPanel:OptionText(path, field)
    local node = self:OptionNode(path)
    local value = node and node[field]
    if type(value) == 'function' then
        value = value(path)
    end
    return value
end

function SettingPanel:NativeWidget(key, create)
    local widget = self.nativeWidgets[key]
    if not widget then
        widget = create()
        self.nativeWidgets[key] = widget
    end
    local shown = self.nativeShown
    shown[#shown + 1] = widget
    widget:ClearAllPoints()
    widget:Show()
    return widget
end

function SettingPanel:BeginNativeLayout()
    local shown = self.nativeShown
    for i = #shown, 1, -1 do
        shown[i]:Hide()
        shown[i] = nil
    end
    local colors = self.nativeLabelColor
    for key, row in pairs(self.nativeRowByPath) do
        local color = colors[row.label]
        row.label:SetTextColor(color[1], color[2], color[3])
        self.nativeRowByPath[key] = nil
    end
    self.nativeContent:SetWidth(math.max(1, self.nativeScroll:GetWidth() - 24))
end

function SettingPanel:EndNativeLayout(y, offset)
    local scroll = self.nativeScroll
    self.nativeContent:SetHeight(math.max(1, y))
    scroll:UpdateScrollChildRect()
    scroll:SetVerticalScroll(math.min(offset or 0, scroll:GetVerticalScrollRange() or 0))
end

function SettingPanel:CancelNativeSearch()
    local box = self.nativeSearchBox
    if not box then
        return
    end
    box:ClearFocus()
    if box:GetText() ~= '' then
        box:SetText('')
    elseif self.nativeSearching then
        self.nativeSearchText = ''
        self:SearchNativeOptions()
    end
end

function SettingPanel:RefreshNative()
    if self.nativeSearching then
        self:RenderNativeSearchResults(true)
    else
        self:RenderNativeCategory(self.nativeCategory, true)
    end
end

function SettingPanel:AddNativeSection(key, name, y)
    local content = self.nativeContent
    local header = self:NativeWidget('section:' .. key, function()
        return content:CreateFontString(nil, 'ARTWORK', 'GameFontNormalLarge')
    end)
    header:SetPoint('TOPLEFT', 0, -y)
    header:SetText(name)
    y = y + 26

    local line = self:NativeWidget('line:' .. key, function()
        local texture = content:CreateTexture(nil, 'ARTWORK')
        texture:SetColorTexture(1, 1, 1, 0.08)
        texture:SetHeight(1)
        return texture
    end)
    line:SetPoint('TOPLEFT', 0, -y)
    line:SetPoint('RIGHT', content, 'RIGHT', 0, 0)
    return y + 10
end

function SettingPanel:AddNativeDescription(key, desc, y, indent)
    if not desc or desc == '' then
        return y
    end
    local content = self.nativeContent
    local f = self:NativeWidget('desc:' .. key, function()
        local fs = content:CreateFontString(nil, 'ARTWORK', 'GameFontDisableSmall')
        fs:SetJustifyH('LEFT')
        fs:SetJustifyV('TOP')
        return fs
    end)
    f:SetWidth(content:GetWidth() - (indent or 0))
    f:SetPoint('TOPLEFT', indent or 0, -y)
    f:SetText(desc)
    local height = f.GetStringHeight and f:GetStringHeight() or 14
    return y + math.max(14, math.ceil(height)) + 6
end

function SettingPanel:AddNativeToggle(option, path, key, y)
    local content = self.nativeContent
    local name = self:OptionText(path, 'name') or path[#path]
    if type(name) == 'string' then
        name = name:gsub('[\r\n]+', ' ')
    end
    local desc = self:OptionText(path, 'desc')
    local disabled = self:OptionFlag(path, 'disabled')

    local box = self:NativeWidget('option:' .. key, function()
        local check = UI:GetClass('CheckBox'):New(content)
        check.Text:SetJustifyH('LEFT')
        check:SetScript('OnClick', function()
            self:OptionSet(path, check:GetChecked() and true or false)
            self:RefreshNative()
        end)
        return check
    end)
    box:SetPoint('TOPLEFT', 0, -y)
    box:SetText(name)
    box.Text:SetWidth(math.max(40, content:GetWidth() - 30))
    self:RegisterNativeRow(key, box.Text, y)
    box:SetChecked(self:OptionValue(path) and true or false)
    box:SetEnabled(not disabled)
    if disabled then
        box.Text:SetTextColor(0.5, 0.5, 0.5)
    end

    local labelHeight = box.Text.GetStringHeight and box.Text:GetStringHeight() or 14
    y = y + math.max(24, math.ceil(labelHeight) + 8)
    return self:AddNativeDescription(key, desc, y, 24) + 8
end

function SettingPanel:AddNativeExecute(option, path, key, y)
    local content = self.nativeContent
    local name = self:OptionText(path, 'name') or path[#path]
    local desc = self:OptionText(path, 'desc')
    local disabled = self:OptionFlag(path, 'disabled')

    local button = self:NativeWidget('option:' .. key, function()
        local b = CreateFrame('Button', nil, content, 'UIPanelButtonTemplate')
        b:SetHeight(22)
        b:SetScript('OnClick', function()
            local confirm = option.confirm
            if type(confirm) == 'function' then
                confirm = confirm()
            end
            if confirm then
                UI:CallMessageDialog(confirm, function(accepted)
                    if accepted then
                        option.func()
                    end
                end)
            else
                option.func()
            end
        end)
        return b
    end)
    button:SetPoint('TOPLEFT', 0, -y)
    button:SetText(name)
    button:SetWidth(math.max(160, math.ceil(button:GetFontString():GetStringWidth()) + 30))
    self:RegisterNativeRow(key, button:GetFontString(), y)
    button:SetEnabled(not disabled)

    y = y + 26
    return self:AddNativeDescription(key, desc, y, 0) + 8
end

function SettingPanel:AddNativeRange(option, path, key, y)
    local content = self.nativeContent
    local labelText = self:OptionText(path, 'name') or path[#path]
    local desc = self:OptionText(path, 'desc')
    local disabled = self:OptionFlag(path, 'disabled')

    local slider = self:NativeWidget('option:' .. key, function()
        self.nativeSliderIndex = (self.nativeSliderIndex or 0) + 1
        local sliderName = 'MeetingStoneSettingSlider' .. self.nativeSliderIndex
        local s = CreateFrame('Slider', sliderName, content, 'UISliderTemplateWithLabels')
        s:SetObeyStepOnDrag(true)
        s.labelText = _G[sliderName .. 'Text']
        s.lowText = _G[sliderName .. 'Low']
        s.highText = _G[sliderName .. 'High']
        s.valueText = s:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
        s.valueText:SetPoint('RIGHT', s, 'RIGHT', -4, 14)
        s:SetScript('OnValueChanged', function(_, value)
            if not s.syncing then
                self:OptionSet(path, value)
            end
            s.valueText:SetText(string.format('%.1f', value))
        end)
        return s
    end)
    slider:SetPoint('TOPLEFT', 0, -y)
    slider:SetWidth(content:GetWidth())
    slider.syncing = true
    slider:SetMinMaxValues(option.min or 0, option.max or 1)
    slider:SetValueStep(option.step or 1)
    slider:SetValue(self:OptionValue(path) or option.min or 0)
    slider.syncing = nil
    slider.valueText:SetText(string.format('%.1f', slider:GetValue()))
    if disabled then
        slider:Disable()
    else
        slider:Enable()
    end

    if slider.labelText then
        slider.labelText:SetText(labelText)
        self:RegisterNativeRow(key, slider.labelText, y)
    end
    if slider.lowText then
        slider.lowText:SetText(tostring(option.min or 0))
    end
    if slider.highText then
        slider.highText:SetText(tostring(option.max or 1))
    end

    y = y + 48
    return self:AddNativeDescription(key, desc, y, 0) + 8
end

local BINDING_IGNORE = {
    BUTTON1 = true, BUTTON2 = true, UNKNOWN = true,
    LSHIFT = true, LCTRL = true, LALT = true,
    RSHIFT = true, RCTRL = true, RALT = true,
}

function SettingPanel:AddNativeKeybinding(option, path, key, y)
    local content = self.nativeContent
    local name = self:OptionText(path, 'name') or path[#path]
    local desc = self:OptionText(path, 'desc')
    local disabled = self:OptionFlag(path, 'disabled')

    local label = self:NativeWidget('label:' .. key, function()
        return content:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight')
    end)
    label:SetPoint('TOPLEFT', 0, -y)
    label:SetText(name)
    self:RegisterNativeRow(key, label, y)

    local button = self:NativeWidget('option:' .. key, function()
        local b = CreateFrame('Button', nil, content, 'UIPanelButtonTemplate')
        b:SetSize(180, 22)

        local function ShowCurrent()
            local current = self:OptionValue(path)
            b:SetText((current and current ~= '') and current or L['未绑定'])
        end
        b.ShowCurrent = ShowCurrent

        local function StopCapture()
            b.waiting = false
            b:EnableKeyboard(false)
            b:EnableMouseWheel(false)
            if b.EnableGamePadButton then
                b:EnableGamePadButton(false)
            end
            b:UnlockHighlight()
        end
        b.StopCapture = StopCapture

        local function Capture(k)
            if k == 'ESCAPE' then
                k = ''
            else
                if BINDING_IGNORE[k] then
                    return
                end
                if IsShiftKeyDown() then
                    k = 'SHIFT-' .. k
                end
                if IsControlKeyDown() then
                    k = 'CTRL-' .. k
                end
                if IsAltKeyDown() then
                    k = 'ALT-' .. k
                end
            end
            StopCapture()
            self:OptionSet(path, k)
            ShowCurrent()
        end

        b:SetScript('OnClick', function()
            if b.waiting then
                StopCapture()
                ShowCurrent()
            else
                b.waiting = true
                b:EnableKeyboard(true)
                b:EnableMouseWheel(true)
                if b.EnableGamePadButton then
                    b:EnableGamePadButton(true)
                end
                b:LockHighlight()
                b:SetText(L['按任意键设置按键'])
            end
        end)
        b:SetScript('OnKeyDown', function(_, k)
            if b.waiting then
                Capture(k)
            end
        end)
        b:SetScript('OnMouseWheel', function(_, delta)
            if b.waiting then
                Capture(delta >= 0 and 'MOUSEWHEELUP' or 'MOUSEWHEELDOWN')
            end
        end)
        return b
    end)
    button:SetPoint('TOPRIGHT', content, 'TOPRIGHT', 0, -y)
    if button.waiting then
        button.StopCapture()
    end
    button.ShowCurrent()
    button:SetEnabled(not disabled)

    y = y + 26
    return self:AddNativeDescription(key, desc, y, 0) + 8
end

function SettingPanel:AddNativeOption(option, path, y)
    if self:OptionFlag(path, 'hidden') then
        return y
    end

    local key = table.concat(path, '.')
    local bottom = y
    if option.type == 'toggle' then
        bottom = self:AddNativeToggle(option, path, key, y)
    elseif option.type == 'execute' then
        bottom = self:AddNativeExecute(option, path, key, y)
    elseif option.type == 'range' then
        bottom = self:AddNativeRange(option, path, key, y)
    elseif option.type == 'keybinding' then
        bottom = self:AddNativeKeybinding(option, path, key, y)
    end
    return bottom
end

function SettingPanel:AddNativeGroup(path, y)
    local group = self:OptionNode(path)
    if not group then
        return y
    end
    for _, entry in ipairs(SortedArgs(group)) do
        local childPath = {}
        for i = 1, #path do
            childPath[i] = path[i]
        end
        childPath[#childPath + 1] = entry.key

        if entry.option.type == 'group' then
            if not self:OptionFlag(childPath, 'hidden') then
                local name = self:OptionText(childPath, 'name')
                if name and name ~= '' then
                    y = self:AddNativeSection(table.concat(childPath, '.'), name, y)
                end
                y = self:AddNativeGroup(childPath, y)
            end
        else
            y = self:AddNativeOption(entry.option, childPath, y)
        end
    end
    return y
end

function SettingPanel:RenderNativeCategory(index, keepScroll)
    local category = self.nativeCategories and self.nativeCategories[index]
    if not category or not self.nativeContent then
        return
    end

    local offset = keepScroll and self.nativeScroll:GetVerticalScroll() or 0
    self:BeginNativeLayout()
    local y = self:AddNativeGroup(category.path, 0)
    self:EndNativeLayout(y, offset)

    for i, item in ipairs(self.nativeNav) do
        if i == index then
            item.text:SetTextColor(1, 0.82, 0)
            item.bar:Show()
        else
            item.text:SetTextColor(1, 1, 1)
            item.bar:Hide()
        end
    end
end

function SettingPanel:RegisterNativeRow(key, label, y)
    if not label then
        return
    end
    if not self.nativeLabelColor[label] then
        local r, g, b = label:GetTextColor()
        self.nativeLabelColor[label] = { r or 1, g or 1, b or 1 }
    end
    self.nativeRowByPath[key] = { label = label, y = y }
end

local function PlainText(text)
    return (tostring(text):gsub('|c%x%x%x%x%x%x%x%x', ''):gsub('|r', ''):gsub('|T.-|t', ''))
end

function SettingPanel:BuildNativeSearchIndex()
    local entries = {}
    local function walk(path, node, category)
        if not node or not node.args then
            return
        end
        for _, item in ipairs(SortedArgs(node)) do
            local key, child = item.key, item.option
            local childPath = {}
            for i = 1, #path do
                childPath[i] = path[i]
            end
            childPath[#childPath + 1] = key
            if child.type == 'group' then
                walk(childPath, child, category)
            elseif child.type == 'toggle' or child.type == 'execute' or child.type == 'range' or child.type == 'keybinding' then
                local name = self:OptionText(childPath, 'name') or key
                local desc = self:OptionText(childPath, 'desc') or ''
                entries[#entries + 1] = {
                    path = childPath,
                    key = table.concat(childPath, '.'),
                    category = category,
                    text = PlainText(tostring(name) .. '\n' .. tostring(desc)):lower(),
                }
            end
        end
    end
    for i, category in ipairs(self.nativeCategories or {}) do
        walk(category.path, self:OptionNode(category.path), i)
    end
    self.nativeSearchEntries = entries
end

function SettingPanel:SearchNativeOptions()
    local query = self.nativeSearchText
    if not query or query == '' then
        self.nativeSearchMatches = nil
        self.nativeSearching = false
        self:RenderNativeCategory(self.nativeCategory)
        return
    end

    local matches = {}
    for _, entry in ipairs(self.nativeSearchEntries or {}) do
        if entry.text:find(query, 1, true) then
            matches[entry.key] = true
        end
    end
    self.nativeSearchMatches = matches
    self.nativeSearching = true
    self:RenderNativeSearchResults()
end

function SettingPanel:RenderNativeSearchResults(keepScroll)
    if not self.nativeContent then
        return
    end
    local offset = keepScroll and self.nativeScroll:GetVerticalScroll() or 0
    self:BeginNativeLayout()

    local content = self.nativeContent
    local matches = self.nativeSearchMatches or {}
    local y = 0
    for i, category in ipairs(self.nativeCategories or {}) do
        local header
        for _, entry in ipairs(self.nativeSearchEntries or {}) do
            if entry.category == i and matches[entry.key] and not self:OptionFlag(entry.path, 'hidden') then
                local option = self:OptionNode(entry.path)
                if option then
                    if not header then
                        header = self:NativeWidget('category:' .. i, function()
                            return content:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
                        end)
                        header:SetPoint('TOPLEFT', 0, -y)
                        header:SetText(category.name)
                        y = y + 24
                    end
                    y = self:AddNativeOption(option, entry.path, y)
                end
            end
        end
        if header then
            y = y + 8
        end
    end
    if y == 0 then
        local empty = self:NativeWidget('empty', function()
            return content:CreateFontString(nil, 'ARTWORK', 'GameFontDisable')
        end)
        empty:SetPoint('TOPLEFT', 0, 0)
        empty:SetText(L['没有匹配项'])
        y = 20
    end
    self:EndNativeLayout(y, offset)
end

function SettingPanel:BuildNativeOptions(options)
    self.options = options
    self.nativeCategories = {
        { name = L['界面'], path = { 'col1', 'ui' } },
        { name = L['列表显示'], path = { 'col2', 'list' } },
        { name = L['过滤与屏蔽'], path = { 'col3', 'filter' } },
        { name = L['通知'], path = { 'col3', 'notice' } },
        { name = L['额外功能'], path = { 'col3', 'extraFeature' } },
        { name = L['其他'], path = { 'col3', 'other' } },
    }
    self.nativeCategory = 1
    self.nativeSearching = false
    self.nativeWidgets = {}
    self.nativeShown = {}
    self.nativeRowByPath = {}
    self.nativeLabelColor = {}

    local nav = CreateFrame('Frame', nil, self)
    nav:SetPoint('TOPLEFT', 0, -5)
    nav:SetPoint('BOTTOMLEFT', 0, 5)
    nav:SetWidth(NAV_WIDTH)
    self.nativeNav = {}

    local function SelectCategory(index)
        if self.nativeSearching then
            self.nativeCategory = index
            self:CancelNativeSearch()
            return
        end
        if self.nativeCategory == index then
            return
        end
        self.nativeCategory = index
        self:RenderNativeCategory(index)
    end

    for i, category in ipairs(self.nativeCategories) do
        local index = i
        local button = CreateFrame('Button', nil, nav)
        button:SetSize(NAV_WIDTH, 28)
        button:SetPoint('TOPLEFT', 0, -(i - 1) * NAV_ITEM_HEIGHT)
        if not UI:IsArtMissing('menuNative') then
            button:SetHighlightTexture([[Interface\Buttons\WHITE8X8]], 'ADD')
            local highlight = button:GetHighlightTexture()
            highlight:SetVertexColor(1, 1, 1, 0.06)
            highlight:SetAllPoints(button)
        else
            button:SetHighlightTexture([[Interface\QuestFrame\UI-QuestTitleHighlight]], 'ADD')
        end

        local text = button:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
        text:SetPoint('LEFT', 14, 0)
        text:SetText(category.name)
        text:SetTextColor(1, 1, 1)

        local bar = button:CreateTexture(nil, 'ARTWORK')
        bar:SetColorTexture(0.85, 0.7, 0.25, 1)
        bar:SetSize(3, 18)
        bar:SetPoint('LEFT', 0, 0)
        bar:Hide()

        local divider = nav:CreateTexture(nil, 'ARTWORK')
        divider:SetColorTexture(0.65, 0.65, 0.65, 0.28)
        divider:SetHeight(1)
        divider:SetPoint('BOTTOMLEFT', button, 'BOTTOMLEFT', 14, 0)
        divider:SetPoint('BOTTOMRIGHT', button, 'BOTTOMRIGHT', -8, 0)

        button:SetScript('OnClick', function()
            SelectCategory(index)
        end)

        self.nativeNav[i] = { button = button, text = text, bar = bar }
    end

    local pane = CreateFrame('Frame', nil, self)
    pane:SetPoint('TOPLEFT', nav, 'TOPRIGHT', 16, 0)
    pane:SetPoint('BOTTOMRIGHT', self, 'BOTTOMRIGHT', 0, 5)

    local separator = self:CreateTexture(nil, 'ARTWORK')
    separator:SetColorTexture(0.62, 0.47, 0.22, 1)
    separator:SetWidth(2)
    separator:SetPoint('TOPLEFT', nav, 'TOPRIGHT', 8, 0)
    separator:SetPoint('BOTTOMLEFT', nav, 'BOTTOMRIGHT', 8, 0)

    local scroll = CreateFrame('ScrollFrame', nil, pane, 'UIPanelScrollFrameTemplate')
    scroll:SetPoint('TOPLEFT', 12, -12)
    scroll:SetPoint('BOTTOMRIGHT', -26, 12)
    scroll:EnableMouseWheel(true)

    local content = CreateFrame('Frame', nil, scroll)
    content:SetPoint('TOPLEFT')
    content:SetSize(100, 1)
    scroll:SetScrollChild(content)
    scroll:SetScript('OnMouseWheel', function(_, delta)
        local bar = scroll.ScrollBar
        if bar then
            bar:SetValue(bar:GetValue() - delta * 24)
        end
    end)
    scroll:SetScript('OnSizeChanged', function()
        if self:IsVisible() then
            self:RefreshNative()
        end
    end)

    self.nativeScroll = scroll
    self.nativeContent = content

    local resetAllButton = CreateFrame('Button', nil, self, 'UIPanelButtonTemplate')
    resetAllButton:SetPoint('TOP', MainPanel, 'TOP', 0, -40)
    resetAllButton:SetText(L['恢复全部默认设置'])
    resetAllButton:SetSize(math.max(200, math.ceil(resetAllButton:GetFontString():GetStringWidth()) + 40), 22)
    resetAllButton:SetScript('OnClick', function()
        UI:CallMessageDialog(L['所有设置恢复默认，最近搜索、最近创建和面板位置一起清掉，黑/白名单和最近玩友保留。点确定后界面会重载，不能撤销。'],
            function(accepted)
                if accepted then
                    Profile:ResetAllAndReload()
                end
            end)
    end)

    local searchBox = UI:CreateNativeSearchBox(self)
    searchBox:SetSize(220, 26)
    searchBox:SetPoint('TOPRIGHT', MainPanel, 'TOPRIGHT', -20, -38)
    searchBox:HookScript('OnTextChanged', function()
        self.nativeSearchText = searchBox:GetQuery()
        self:SearchNativeOptions()
    end)
    self.nativeSearchBox = searchBox
    self:BuildNativeSearchIndex()

    local footnote = self:CreateFontString(nil, 'ARTWORK', 'GameFontDisableSmall')
    footnote:SetPoint('BOTTOMRIGHT', -8, -24)
    footnote:SetJustifyH('RIGHT')
    footnote:SetTextColor(1, 1, 1, 1)
    if footnote.SetDrawLayer then
        footnote:SetDrawLayer('OVERLAY')
    end
    footnote:SetText(RELOAD_MARK:sub(2) .. ' ' .. L['改动后需要重载界面'])

    self:HookScript('OnShow', function()
        self:RenderNativeCategory(self.nativeCategory)
    end)
    self:HookScript('OnHide', function()
        self:CancelNativeSearch()
    end)
end



function SettingPanel:OnEnable()
end
