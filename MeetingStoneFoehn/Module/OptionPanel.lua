BuildEnv(...)

SettingPanel = Addon:NewModule(CreateFrame('Frame', nil, MainPanel), 'SettingPanel', 'AceEvent-3.0')

local BINDING_KEY = 'MEETINGSTONE_TOGGLE'
local UIScaleTimer = nil
local IsAddOnLoaded = C_AddOns.IsAddOnLoaded

-- 改了要重载的项，名字后面挂这个橙色星号，页底有一行说明。
local RELOAD_MARK = ' |cffff8000*|r'
-- 三列之间的空隙，和页底说明那一行留的高度。
local COLUMN_GAP = 20
local FOOTNOTE_HEIGHT = 20

-- 设置界面库自带的CheckBox把字高写死成18，长名字换行后第二行会被切掉。
-- 这个勾选框让行高跟着字的实际高度走；只给名字长的项用（dialogControl = TWO_LINE_TOGGLE）。
local TWO_LINE_TOGGLE = 'MeetingStoneTwoLineToggle'

local function RegisterTwoLineToggle()
    local AceGUI = LibStub('AceGUI-3.0', true)
    if not AceGUI or AceGUI:GetWidgetVersion(TWO_LINE_TOGGLE) then
        return
    end

    local methods = {}

    -- 宽度由LEFT/RIGHT锚点定，布局改宽度时字会重排，行高得再算一次。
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

    -- 设置页没有三态项，留个空方法给AceConfigDialog调。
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

    -- OnAcquire每次传nil进来清掉说明；这些项都用tooltip，不会传非空说明。留着，免得以后改成inline的项取不到方法。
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

        -- 贴图跟设置界面库那份CheckBox一样，别单独换，不然两种勾选框长得不一样。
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

    -- 三列各是一个子组，每列再按用途分块（inline组，块名就是标题）。
    -- 叶子收到的items[#items]还是叶子自己的键，顶层的get/set照旧按键分流。
    -- 自家容器里改了值只重开自己那一列，所以disabled/hidden依赖的项必须跟被依赖的项在同一列。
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
            -- 左列：窗口在哪、怎么打开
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
                                    return not Profile:GetMinimapDB().hide
                                end,
                                set = function(_, value)
                                    Profile:GetMinimapDB().hide = not value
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
                                    return not Profile:GetSetting('panel')
                                end
                            },
                            globalPanelPos = {
                                type = 'toggle',
                                name = L['悬浮窗位置全角色统一'] .. RELOAD_MARK,
                                width = 'full',
                                order = order(),
                                disabled = function()
                                    return not Profile:GetSetting('panel')
                                end
                            },
                            -- 全账号。改了要当场藏/露按钮、关掉时清缓存，所以不走globalOptions那套，自己写get/set。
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
                                    -- 没设过就按1.0显示，跟MainPanel一致，不然滑条没有位置。
                                    return Profile:GetSetting('uiscale') or DEFAULT_CONFIG.fallback.uiscale
                                end,
                                set = function(info, key)
                                    Profile:SetSetting('uiscale', key)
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
                                -- 这里只管第一个键（框里显示的那个），玩家在暴雪按键设置里配的第二个键留着，跟暴雪那边两格各管各的一样。
                                -- 新键等于原来的第二个键：就只剩这一个键（第二个升成第一个，不再重复绑）。
                                -- 清空（按Esc，key是空串）：只解第一个键，第二个键还在、框里接着显示它，要清再清一次。
                                -- 第二个键先解再绑，是为了让它排在新键后面，GetBindingKey取第一个时拿到的是新键。
                                -- 战斗中不改：改按键在战斗锁定里不保证生效，提示一句，框按get读回原来的键。
                                set = function(info, key)
                                    if InCombatLockdown() then
                                        System:Log(ERR_NOT_IN_COMBAT)
                                        return
                                    end
                                    local first, second = GetBindingKey(BINDING_KEY)
                                    if key ~= '' then
                                        -- 客户端不收的键（SetBinding返回false）：原来的键都不动，聊天框说一句。
                                        if SetBinding(key, BINDING_KEY) == false then
                                            System:Log(L['按键绑定失败：%s']:format(key))
                                            return
                                        end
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
            -- 中列：列表长什么样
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
                            -- 悬停时现读，改了下次悬停就生效，不进SaveGlobalOption的needReload。
                            -- 地下城、团本各一个，只管各自分类（Tooltips.lua），别的分类不出名字。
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
                            -- 全账号，走上面的globalOptions；开菜单时现读，不用重载。
                            enableArmoryLink = {
                                type = 'toggle',
                                name = L['右键菜单显示英雄榜链接'],
                                desc = L['队长和申请人的右键菜单里加“复制英雄榜链接”。WCL链接不受这个开关影响，一直都有。'],
                                width = 'full',
                                order = order(),
                            },
                            -- 置顶悬浮申请队伍：默认开，键在存档根上（Profile:GetExtra/SetExtra，默认值由DEFAULT_CONFIG.extra补齐）。
                            -- 改了实时生效：SetExtra发MEETINGSTONE_EXTRA_CHANGED，BrowsePanel收着切冻结判定并刷新列表，不用重载。
                            pinAppliedGroup = {
                                type = 'toggle',
                                name = L['置顶悬浮申请队伍'],
                                desc = L['已申请的队伍（等待回复、待处理、已邀请未接受）固定在列表顶部一块区域，下拉时不会滚出视野。关闭后恢复普通列表。'],
                                width = 'full',
                                order = order(),
                                get = function() return Profile:GetExtra('PIN_APPLIED_GROUP') end,
                                set = function(_, v) Profile:SetExtra('PIN_APPLIED_GROUP', v and true or false) end,
                            },
                            -- 只有装了老农/163UI的用户能看到这一项（FanList.Enabled），默认开。
                            laonongMarquee = {
                                type = 'toggle',
                                name = L['老农粉丝队伍流光效果'],
                                width = 'full',
                                order = order(),
                                hidden = function()
                                    local FanList = Addon.FanList
                                    return not (FanList and FanList.Enabled())
                                end,
                                get = function() return Profile:GetExtra('LAONONG_MARQUEE') end,
                                set = function(_, v)
                                    Profile:SetExtra('LAONONG_MARQUEE', v and true or false)
                                    local marquee = Addon.LaonongMarquee
                                    if marquee and marquee.Refresh then marquee.Refresh() end
                                end,
                            },
                        },
                    },
                },
            },
            -- 右列：哪些队伍会被藏掉、什么时候出声出字、一次性操作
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
                            -- 存档根上的键（不在角色设置里），默认值由Profile:OnInitialize补齐。
                            -- 只管打不打字，不影响哪些队伍显示，所以改了不用刷新列表。
                            ignoreTipsLog = {
                                type = 'toggle',
                                name = L['显示屏蔽提示'],
                                desc = L['屏蔽了队长或同标题玩家时，聊天框里显示一次提示信息'],
                                width = 'full',
                                order = order(),
                                get = function() return Profile:GetExtra('IGNORE_TIPS_LOG') end,
                                set = function(_, v) Profile:SetExtra('IGNORE_TIPS_LOG', v) end,
                            },
                            -- 进组提示（JoinedNotice.lua）：每次进组现读开关，改了立即生效；不影响列表，不用进LIST_EXTRA。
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
                    -- 存档根上的键，默认值由Profile:OnInitialize补齐；读照旧走LoginInviteGuard.IsEnabled（它在ADDON_LOADED就要读，那时可能还没补）。
                    extraFeature = {
                        type = 'group',
                        name = L['额外功能'],
                        inline = true,
                        order = order(),
                        args = {
                            -- 名字里的\n是手动的：中文在FontString里不一定按字断行，靠自动换行会被整行截掉。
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
                            -- 存档键仍是enableNativeUI（true=新界面，默认true），这一项显示反过来的“用旧版”，读写都取反。
                            -- 自带get/set不走顶层那套，重载提示也在这里弹（顶层set是按SaveGlobalOption的返回值弹的）。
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
                            -- 账号级开关：按当前专精的职责申请。改完立刻生效，不用重载。
                            quickJoin = {
                                type = 'toggle',
                                name = L['双击加入'],
                                desc = L['按当前专精的职责申请；这个职责报不了时，按申请框里勾的职责'],
                                width = 'full',
                                order = order(),
                                get = function() return Profile:GetGlobalOption('quickJoin') == true end,
                                set = function(_, v)
                                    local enabled = v and true or false
                                    Profile:SaveGlobalOption('quickJoin', enabled)
                                    BrowsePanel:SetQuickJoin(enabled)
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
                            -- 申请卡住时的恢复口子（见BrowsePanel:CancelAllApplications）。只清申请，不动自己挂的活动。
                            cancelApplications = {
                                type = 'execute',
                                name = L['强制清空所有申请'],
                                desc = L['用于解除申请队伍状态卡死'],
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

    -- 没写desc的项，悬停时AceConfigDialog只弹一个跟项名一字不差的提示，不弹。
    -- descStyle不是'tooltip'它就不弹（OptionOnMouseOver开头）；用'inline'是因为勾选框按它把desc写在下面，没desc就什么都不写。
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
        -- 新UI在OptionPanelNative.lua；页底的重载说明用同一个星号，传过去，不在那边再定义一份。
        self:BuildNativeOptions(options, RELOAD_MARK)
        return
    end

    -- 每列一个SimpleGroup：AceConfigDialog往它里面填时不套滚动框、不写标题。
    -- 换成BlizOptionsGroup的话，带路径打开会把标题写成“设置 - 列名”。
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

    -- 页顶居中：主面板标题下、页签内容上面那条80高的顶栏（浏览页在这放活动下拉和刷新按钮），三列不占它。
    -- 挂在设置页上，跟着页签显隐。确认以后的事见Profile:ResetAllAndReload；取消什么都不做。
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

    -- 列宽按页面实际宽度三等分，开页时才量（注册前面板还没有尺寸）。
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


function SettingPanel:OnEnable()
end
