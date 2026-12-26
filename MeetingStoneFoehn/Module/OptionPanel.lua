BuildEnv(...)

SettingPanel = Addon:NewModule(CreateFrame('Frame', nil, MainPanel), 'SettingPanel', 'AceEvent-3.0')

local BINDING_KEY = 'MEETINGSTONE_TOGGLE'
local UIScaleTimer = nil
local IsAddOnLoaded = C_AddOns.IsAddOnLoaded

-- 改了要重载的项，名字后面挂这个橙色星号，页底有一行说明。
local RELOAD_MARK = ' |cffff8000*|r'

-- col1：窗口在哪、怎么打开
local function BuildUiColumn(order)
    return {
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
                    -- 存档根上的键（BROKER_APPLICANT_SUMMARY，账号级），改了当场收/伸（DataBroker收MEETINGSTONE_EXTRA_CHANGED）。
                    brokerApplicantSummary = {
                        type = 'toggle',
                        name = L['悬浮窗显示申请摘要'],
                        desc = L['自己是队长、挂着队伍、集合石主窗关着时，悬浮窗往下伸出申请人数和坦克/治疗/输出人数；有新申请时边框发亮。'],
                        width = 'full',
                        order = order(),
                        disabled = function()
                            return not Profile:GetSetting('panel')
                        end,
                        get = function() return Profile:GetExtra('BROKER_APPLICANT_SUMMARY') end,
                        set = function(_, v) Profile:SetExtra('BROKER_APPLICANT_SUMMARY', v and true or false) end,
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
                        name = L['显示队伍钥石按钮'],
                        desc = L['浏览页地下城分类下，右上角加一个“队伍钥石”按钮，点开右侧窗能看小队成员的钥石，点图标传送到副本或在队伍频道播报。关掉后按钮不出现，也不收发钥石消息。'],
                        width = 'full',
                        order = order(),
                        get = function() return Profile:GetGlobalOption('enablePartyKeystone') == true end,
                        set = function(_, v)
                            Profile:SaveGlobalOption('enablePartyKeystone', v and true or false)
                            PartyKeystone:OnOptionChanged()
                        end,
                    },
                    -- 存档根上的键（SMOOTH_ANIMATIONS，账号级）。改了当场生效：直接告诉FoehnUI，关掉时正在跑的过渡落到终点。
                    smoothAnimations = {
                        type = 'toggle',
                        name = L['平滑动画效果'],
                        desc = L['悬浮窗申请摘要、右侧过滤面板、下拉菜单展开和收起时带过渡；关掉就直接出现和消失。'],
                        width = 'full',
                        order = order(),
                        get = function() return Profile:GetExtra('SMOOTH_ANIMATIONS') end,
                        set = function(_, v)
                            v = v and true or false
                            Profile:SetExtra('SMOOTH_ANIMATIONS', v)
                            UI:SetAnimationsEnabled(v)
                        end,
                    },
                    -- 存档根上的键（TEXT_REFRESH_BUTTON，账号级），改了当场换（BrowsePanel收MEETINGSTONE_EXTRA_CHANGED）。
                    textRefreshButton = {
                        type = 'toggle',
                        name = L['使用文字版刷新按钮'],
                        desc = L['查找队伍页搜索框右边的刷新按钮换成带文字的，冷却时文字变成剩余秒数。'],
                        width = 'full',
                        order = order(),
                        get = function() return Profile:GetExtra('TEXT_REFRESH_BUTTON') end,
                        set = function(_, v) Profile:SetExtra('TEXT_REFRESH_BUTTON', v and true or false) end,
                    },
                    -- 存档根上的两个键（CUSTOM_FONT_ENABLED、CUSTOM_FONT_PATH，账号级），改了当场换（Module/Fonts.lua收MEETINGSTONE_EXTRA_CHANGED）。
                    -- 关着时下拉灰掉、选的字体留着。下拉点开才扫字体（onMenuOpening），之前只有跟随游戏、存着的那个、自定义字体…。
                    customFont = {
                        type = 'toggle',
                        name = L['使用其他字体'],
                        desc = L['集合石自己的界面换成右边选的字体，改了马上生效。列表里没有的字体，选“自定义字体…”填路径。'],
                        width = 'full',
                        order = order(),
                        get = function() return Profile:GetExtra('CUSTOM_FONT_ENABLED') end,
                        set = function(_, v) Profile:SetExtra('CUSTOM_FONT_ENABLED', v and true or false) end,
                    },
                    customFontPath = {
                        type = 'select',
                        name = '',
                        -- 跟开关同一行时不显示，只给搜索用：搜“字体”时下拉跟开关一起出来。
                        desc = L['选择字体'],
                        inline = true,
                        dropdownWidth = 200,
                        maxItems = 30,
                        order = order(),
                        values = function() return (Fonts:MenuValues()) end,
                        sorting = function() return select(2, Fonts:MenuValues()) end,
                        onMenuOpening = function() return Fonts:LoadList() end,
                        disabled = function() return not Profile:GetExtra('CUSTOM_FONT_ENABLED') end,
                        get = function() return Fonts:SelectedValue() end,
                        set = function(_, v) Fonts:Choose(v) end,
                    },
                    -- boxed：整行（标题、滑条、两端刻度、下面的输入框）围一圈细边框，排在“界面”最前面当总设置看。
                    uiScale = {
                        type = 'range',
                        name = L['界面缩放比例'],
                        width = 'full',
                        boxed = true,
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
                            UIScaleTimer = C_Timer.NewTimer(0.5, function() MainPanel:SetUIScale(key) end)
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
                                    System:Log(L['按键绑定失败:%s']:format(key))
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
    }
end

-- col2：列表长什么样
local function BuildListColumn(order)
    return {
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
                        desc = L['队长和申请人的右键菜单里加“复制英雄榜链接”。'],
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
                    -- 存档根上的键（KEEP_EXPIRED_GROUPS，账号级，默认关）。关掉时LfgService当场拿掉留着的过期行。
                    keepExpiredGroups = {
                        type = 'toggle',
                        name = L['保留过期队伍'],
                        desc = L['队伍过期、下架或满员后不从列表里消失，整行置灰留在原位、不能申请；点刷新或重新搜索后清空。'],
                        width = 'full',
                        order = order(),
                        get = function() return Profile:GetExtra('KEEP_EXPIRED_GROUPS') end,
                        set = function(_, v) Profile:SetExtra('KEEP_EXPIRED_GROUPS', v and true or false) end,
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
    }
end

-- col3：哪些队伍会被藏掉、什么时候出声出字、一次性操作
local function BuildFilterColumn(order)
    return {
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
                        name = L['队伍类型过滤器整合PvP队伍'],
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
                    -- 这是国服正式服名单；非国服/非正式服客户端连设置项带按钮都不显示，也不参与过滤。
                    ngaMarked = GetCurrentRegionName() == 'CN' and WOW_PROJECT_ID == 1 and {
                        type = 'toggle',
                        name = L['启用NGA封神榜屏蔽名单'],
                        width = 'full',
                        order = order(),
                        get = function() return Profile:GetExtra('NGA_MARKED_PLAYERS') ~= false end,
                        set = function(_, v)
                            Profile:SetExtra('NGA_MARKED_PLAYERS', v and true or false)
                            if v and MarkedPlayers then
                                MarkedPlayers:Refresh()
                            end
                        end,
                        button = {
                            text = L['查看名单'],
                            func = function() ShowMarkedPlayers() end,
                        },
                    } or nil,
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
                        name = L['启用队伍申请提示音'],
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
                        desc = L['进组后在本机聊天框显示队伍类型、队长和标题；只自己看得到，不发聊天消息。'],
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
                    -- 一句话中间嵌秒数框：“☐ 自动拒绝进入游戏后 [10] 秒内所有非集合石邀请”，name是框前那半句、suffix是框后那半句。
                    -- 秒数账号级（AUTO_DECLINE_LOGIN_WINDOW），开关没勾时框灰掉、值留着；范围和默认归LoginInviteGuard管。
                    -- 秒数改了下次登录或换角色才按新值（LoginInviteGuard开窗时读一次）。
                    autoDeclineLoginInvite = {
                        type = 'toggle',
                        name = L['自动拒绝进入游戏后'],
                        suffix = L['秒内所有非集合石邀请'],
                        desc = L['用于防广告邀请脚本，登录或换角色进入游戏后生效；/reload和换地图不算。好友、公会的邀请也会拒掉。只拒普通组队邀请，集合石所属邀请不受影响。'],
                        width = 'full',
                        order = order(),
                        get = function() return LoginInviteGuard.IsEnabled() end,
                        set = function(_, v) Profile:SetExtra('AUTO_DECLINE_LOGIN_INVITE', v and true or false) end,
                        number = {
                            min = 1,
                            max = 120,
                            get = function() return LoginInviteGuard.GetWindow() end,
                            set = function(v) Profile:SetExtra('AUTO_DECLINE_LOGIN_WINDOW', v) end,
                        },
                    },
                },
            },
            other = {
                type = 'group',
                name = L['其他'],
                inline = true,
                order = order(),
                args = {
                    -- 账号级开关：按职责小窗里勾的职责申请。改完立刻生效，不用重载。
                    quickJoin = {
                        type = 'toggle',
                        name = L['双击加入'],
                        desc = L['按职责小窗里勾的职责申请'],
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
    }
end

function SettingPanel:OnInitialize()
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

    -- 分col1/col2/col3三个子组，每组再按用途分块（inline组，块名就是标题），设置页左边的分类就是这些块；
    -- 路径名OptionPanelNative.lua里写死了几处（排最前、固定底栏），改名要一起改。
    -- 叶子收到的items[#items]还是叶子自己的键，顶层的get/set照旧按键分流。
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
                    UI:CallMessageDialog(L['这一项重载界面后生效，现在重载吗？'], function(accepted)
                        if accepted then
                            ReloadUI()
                        end
                    end)
                end
            else
                Profile:SetSetting(item, value)
            end
        end,
        args = {
            col1 = BuildUiColumn(order),
            col2 = BuildListColumn(order),
            col3 = BuildFilterColumn(order),
        }
    }

    -- 渲染在OptionPanelNative.lua；页底的重载说明用同一个星号，传过去，不在那边再定义一份。
    self:BuildNativeOptions(options, RELOAD_MARK)
end
