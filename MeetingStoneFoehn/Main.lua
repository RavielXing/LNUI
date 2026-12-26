BuildEnv(...)

-- 默认设置。整合包要改默认值就改这里，玩家自己改过的不受影响。
-- account和character：存档只存跟默认不一样的值，改了默认，没改过这一项的玩家都会跟着变。
-- extra：存在MEETINGSTONE_UI_DB根上。开关（不是表的那些）第一次加载时由Profile:OnInitialize写进存档，读写走Profile:GetExtra/SetExtra；
--        过滤配置（是表的那些）第一次用时由GetExtraConfig写进去。改了默认只对新装的玩家有效。
-- fallback：不进存档，每次读的时候用。
-- 运行时别改这张表：存档库一直拿着它的引用，改了就等于改了默认值。
DEFAULT_CONFIG = {
    -- MEETINGSTONE_UI_DB.global，全账号共用
    account = {
        ActivityProfiles  = {
            Voice     = nil,
            VoiceSoft = nil,
        },
        globalPanelPos    = false,
        showclassico      = true,
        showspecico       = true,
        showSmRoleIco     = true,
        classIcoMsOnly    = true,
        showWindClassIco  = false,
        enableLeaderColor = true,
        -- 队伍提示里的队员行：显示名字（专精）还是职业（专精）。地下城（分类2）、团本（分类3）各一个开关，
        -- 别的分类不出名字（Tooltips.lua）。每次悬停现读，改了不用重载。
        memberNameInTooltipDungeon = true,
        memberNameInTooltipRaid    = true,
        -- 拆开之前的那一个开关。只给Profile:OnInitialize搬一次值用，不删、不再写。
        memberNameInTooltip = false,
        -- 队长、申请人右键菜单里的“复制英雄榜链接”。只管英雄榜，WCL那项始终有。开菜单时现读，改了不用重载。
        enableArmoryLink  = true,
        -- 双击申请：按职责小窗里勾的职责申请。账号级；老存档的MEETINGSTONE_UI_E_POINTS.QuickJoin由Profile搬一次。
        quickJoin         = true,
        -- 浏览页地下城分类的“队伍钥石”按钮。关了按钮和右侧窗都不出现，也不收发钥石消息（Logic/PartyKeystone.lua）。
        enablePartyKeystone = false,
        filters           = {},
        -- “39人停止”的老开关；保留默认值给老存档，但不再读、不再写。
        -- 默认值留着、玩家存档里已有的值不删（跟上面memberNameInTooltip一样）。
        autoInviteStopAt39 = false,
        -- 各挂牌上次用的自动邀请开关，键跟ActivityProfiles一样（菜单项的text）。
        -- 单独一张表：别的分叉认得ActivityProfiles里的字段，往里塞新键它们读不到，还会整条覆盖掉
        autoInviteByActivity = {},
        -- 设置页上这几项存在账号里：读写还是Profile:GetSetting/SetSetting，键名不变，按名字分流到这里。
        -- 界面缩放没有默认值，没设过按fallback.uiscale（1.0）算。
        -- 老角色存档里的同名键不删、不再读写；第一次加载新版时把当时登录那个角色的值搬过来一次（Profile.lua的MoveSettingsToAccount）。
        accountSettings   = {
            panel     = true,
            panelLock = false,
            sound     = true,
            packedPvp = true,
        },
        -- 小地图图标（LibDBIcon的存档表：hide显隐、minimapPos位置）存在账号里，位置也统一。
        -- 不想全账号同一个位置的，在设置页关掉“显示小地图图标”。
        accountMinimap    = {
            hide       = false,
            minimapPos = 192.68,
        },
    },
    -- MEETINGSTONE_CHARACTER_DB.profile，每个角色一份
    -- 悬浮窗显示/锁定、界面缩放、提示音、PvP整合和小地图图标存在账号里；角色存档里的旧键留着不删。
    character = {
        settings           = {
            storage           = { point = 'TOP', x = 0, y = 0 },
            AUTO_JOIN            = true,
            AUTO_INVITE_JOIN     = false,
            ONLY_SHOW_SELF_GROUP = false,
        },
        searchHistoryList  = {},
        createHistoryList  = {},
        searchInputHistory = {},
        recent             = {},
        -- 浏览页底栏的坦克、治疗、输出、多选-或，每个角色一份。读写走Profile:GetRoleFilter/SetRoleFilter。
        -- 老存档在账号根上（MEETINGSTONE_UI_DB.FILTER_*），每个角色第一次加载时继承一次（Profile:OnInitialize）。
        -- 同职过滤（FILTER_JOB）、队长0分（SCORE）还在下面extra里，账号共用。
        roleFilters        = {
            FILTER_TANK   = false,
            FILTER_HEALTH = false,
            FILTER_DAMAGE = false,
            FILTER_MULTY  = false,
        },
    },
    -- 原扩展的开关，直接存在MEETINGSTONE_UI_DB根上
    extra = {
        IGNORE_TIPS_LOG = false,
        MODIFIER_BLOCK  = false,
        -- 设置页“过滤与屏蔽”：内置的NGA封神榜屏蔽名单（Logic/MarkedPlayers.lua），默认开；关掉只停提醒，不改名单。
        NGA_MARKED_PLAYERS = true,
        -- 坦克、治疗、输出、多选-或搬去character.roleFilters了，账号根上的老键留着不删（老版本、别的分叉还在读），也不再写。
        FILTER_JOB      = false,
        SCORE           = false,
        -- 大秘境面板的职业过滤，按专精存。specs是选中的专精（specID → true），职业圈按它推出来，不另存。
        -- mode：need只留队里有选中专精的，avoid藏掉队里有选中专精的，默认avoid，跟申请人过滤一样。
        SPEC_FILTER = {
            mode  = 'avoid',
            specs = {},
        },
        -- 浏览页大秘境、团队副本、PVP三个面板上那几行过滤，默认全关；区间的数只是打开面板时框里显示的初值。
        -- 队长大秘境评分只在地下城分类；框里默认0-9999（等于不限），手清空也是不限。
        DUNGEON_GROUP_FILTER = {
            tankOn   = false, tankMin   = 0, tankMax   = 1,
            healerOn = false, healerMin = 0, healerMax = 1,
            damageOn = false, damageMin = 0, damageMax = 3,
            lustOn   = false,
            -- 过滤有逃兵队伍（GroupFilter.LeaverPasses），默认关。老存档里的brezOn不再读，面板重置时清掉。
            leaverOn = false,
            scoreOn  = false, scoreMin  = 0, scoreMax   = 9999,
        },
        RAID_GROUP_FILTER = {
            tankOn   = false, tankMin   = 0, tankMax   = 2,
            healerOn = false, healerMin = 0, healerMax = 6,
            damageOn = false, damageMin = 0, damageMax = 22,
            -- BOSS过滤：勾上的首领（dungeonEncounterID → true）；bossKilled=false看“未击杀”，true看“已击杀”，
            -- 勾几个就要几个都满足，一个没勾就不过滤，击杀记录读不到不隐藏（GroupFilter.BossPasses）。
            -- 老存档里那行Boss击杀数的bossOn、bossMin、bossMax不读，面板重置时清掉。
            bosses   = {},
            bossKilled = false,
        },
        -- PVP面板（竞技场、练习赛、战场、评级战场共用；队长PVP评分只在竞技场、评级战场判）。区间初值按3v3一队里各职责最多可能有几个人给：打开一行不改数，正常的3v3队一个都不藏。
        -- 队长PVP评分框默认0-9999（等于不限），手清空也是不限；判定在GroupFilter.PvpScorePasses。
        PVP_GROUP_FILTER = {
            tankOn   = false, tankMin   = 0, tankMax   = 1,
            healerOn = false, healerMin = 0, healerMax = 2,
            damageOn = false, damageMin = 0, damageMax = 3,
            scoreOn  = false, scoreMin  = 0, scoreMax   = 9999,
        },
        -- 设置页“额外功能”：登录或换角色进入游戏后一段时间内自动拒绝普通组队邀请（LoginInviteGuard.lua），默认关。
        AUTO_DECLINE_LOGIN_INVITE = false,
        -- 上面那个的秒数（1到120的整数），默认10。读走LoginInviteGuard.GetWindow，缺键、乱填都按这个默认。
        AUTO_DECLINE_LOGIN_WINDOW = 10,
        -- 设置页“额外功能”：进组后在本机聊天框记一行活动名、队长、标题（JoinedNotice.lua），默认开。全账号一个，老存档缺键补true。
        JOINED_NOTICE = false,
        -- 过滤已拒绝队伍，开关在通用过滤面板上，全账号一个，所有分类都生效。哪些队伍拒过我不存档，只看这次登录里暴雪给的申请状态。
        HIDE_DECLINED = false,
        -- 过滤所有写了说明的队伍，也在通用过滤面板上，全账号一个，所有分类都生效。只看写没写，不看写了什么（GroupFilter.IsDescribedHidden）。
        HIDE_DESCRIBED = false,
        -- 过滤所有包含初始职业的队伍：队里有人还没选专精（客户端显示“初始”）就藏。也在通用过滤面板上，全账号一个，所有分类都生效，
        -- 团本也判；默认开（GroupFilter.IsInitialSpecHidden）。
        HIDE_INITIAL_SPEC = true,
        -- 浏览页“置顶悬浮申请队伍”（设置页开关，默认开）：已申请的队伍（GetSortPin==0）固定在列表顶部一块区域，下拉时不滚出视野。
        -- 关了恢复普通列表，已申请的队伍仍在最上面、跟着列表滚，并在这一块末尾画一条金色分隔线。
        -- BrowsePanel收MEETINGSTONE_EXTRA_CHANGED实时切换，不用重载。
        PIN_APPLIED_GROUP = true,
        -- 老农粉丝的金色跑马灯（设置页叫“老农粉丝队伍流光效果”），浏览页和申请人列表都用（BrowseFanIcon.lua），默认开；没装老农时设置页不显示这一项。
        LAONONG_MARQUEE = true,
        -- 设置页“界面”：悬浮窗申请摘要（DataBroker.lua）。队长挂着队伍、主窗关着时悬浮窗往下伸出申请人数和三个职责数，默认开。
        BROKER_APPLICANT_SUMMARY = true,
        -- 设置页“界面”：平滑动画效果。悬浮窗申请摘要、右侧面板、下拉菜单展开收起时带过渡，关了就是瞬变。默认开，改了当场生效。
        SMOOTH_ANIMATIONS = true,
        -- 设置页“界面”：使用文字版刷新按钮。查找队伍页搜索框右边的刷新按钮从方形图标换成带字的，默认关。
        -- BrowsePanel收MEETINGSTONE_EXTRA_CHANGED当场换，不用重载。
        TEXT_REFRESH_BUTTON = true,--lnui
        -- 设置页“界面”：使用其他字体（Module/Fonts.lua）。开关默认关；路径是空串时等于跟随游戏，关着时路径留着。改了当场生效。
        CUSTOM_FONT_ENABLED = false,
        CUSTOM_FONT_PATH = '',
        -- 设置页“列表显示”：保留过期队伍（LfgService:ExpireActivity）。开着时过期/下架/满员的队伍置灰留在原位，刷新、重新搜索后清空，默认关。
        KEEP_EXPIRED_GROUPS = false,
        -- 管理活动页的申请人过滤。specs是选中的专精（specID → true），职责圈、职业圈都按它推出来，不另存。
        -- mode：need只留选中的，avoid藏掉选中的，默认avoid。declineLog：自动拒绝时要不要在聊天框出一行，面板上不放开关。
        APPLICANT_FILTER = {
            mode        = 'avoid',
            specs       = {},
            scoreOn     = false,
            scoreMin    = 0,
            scoreMax    = 9999,
            -- 装等过滤：两端都含，0和9999只是框里的初值。老存档缺这三个键由ApplicantFilter.GetConfig补。
            itemLevelOn  = false,
            itemLevelMin = 0,
            itemLevelMax = 9999,
            -- 本副本最高限时层数 ≥ 这个数才放行，≥2才生效，0/1是不生效（没有单独的开关，面板圆点亮不亮就看它）。只在挂牌是地下城时判（ApplicantFilter.Judge）。
            timedLevelMin = 0,
            autoDecline = false,
            declineLog  = false,
        },
    },
    fallback = {
        uiscale        = 1.0,
        lastSearchCode = '6-0-0-0',
    },
}

-- 存档根上的配置表（DEFAULT_CONFIG.extra里是表的那几项：申请人过滤、浏览页三组过滤、专精过滤），ApplicantFilter、GroupFilter的GetConfig共用。
-- 没有就建，缺的键按默认补上；以后加字段，老存档缺的也在这里补。DEFAULT_CONFIG运行时不能改：子表（specs、bosses）另复制一份再放进去，
-- 直接把默认的那张塞进存档的话，勾一下就改到默认值上了。默认表里有mode的（申请人过滤、专精过滤）只认need和avoid，别的值改回默认。
function GetExtraConfig(key)
    local defaults = DEFAULT_CONFIG.extra[key]
    local config = MEETINGSTONE_UI_DB[key]
    if type(config) ~= 'table' then
        config = {}
        MEETINGSTONE_UI_DB[key] = config
    end
    for k, v in pairs(defaults) do
        if config[k] == nil then
            if type(v) == 'table' then
                local copy = {}
                for k2, v2 in pairs(v) do
                    copy[k2] = v2
                end
                v = copy
            end
            config[k] = v
        end
    end
    if defaults.mode ~= nil and config.mode ~= 'need' and config.mode ~= 'avoid' then
        config.mode = defaults.mode
    end
    return config
end

local IsAddOnLoaded = C_AddOns.IsAddOnLoaded
local DisableAddOn = C_AddOns.DisableAddOn

Addon = LibStub('AceAddon-3.0'):NewAddon('MeetingStone', 'AceEvent-3.0', 'FoehnModule-1.0', 'FoehnClass-1.0', 'AceHook-3.0')

UI = LibStub('FoehnUI-1.0')

function Addon:OnInitialize()
    -- toggle为真是允许切换（排队眼睛左键、换队长警告里的“编辑招募”），为假是保证打开（眼睛右键“查看队伍”、
    -- 挂着牌又撤不了时的任务与场景找组、标题被屏蔽后的“编辑”）。没挂牌时的任务找组不走这里（暴雪直接PVEFrame_ShowFrame），
    -- 由QuestFindGroup.lua另外接。这是后置钩子，暴雪已经开过或关过PVEFrame，这里一律收起，改由自家面板接：
    -- 要切换就切换，要打开而面板已经开着就保持开着。
    self:SecureHook('LFGListUtil_OpenBestWindow', function(toggle)
        -- 自己挂的队标题被暴雪屏蔽、还没处理时，这次窗口归暴雪：屏蔽提示框的“编辑”紧接着要进暴雪创建页的编辑模式，
        -- 收起PVEFrame编辑页就无处可去（控件交还见CreatePanel的OpenEditMode钩子）。
        -- 判据跟暴雪创建页自己用的一样，处理完它变假，下面照常。
        if C_LFGList.IsCensoredActiveEntryUnresolved() then
            return
        end
        -- 战斗中插件收不了UI面板：12.1的HideUIPanel会拦下非安全调用并提示“插件阻止了界面操作”，
        -- 收不掉还开自家面板就是两个窗口叠着。这次窗口归暴雪，脱战后再点就照常。
        if InCombatLockdown() then
            return
        end
        HideUIPanel(PVEFrame)
        if toggle or not MainPanel:IsShown() then
            self:Toggle()
        end
    end)

    local lfgTooManyDialog = _G.StaticPopupDialogs['LFG_LIST_ENTRY_EXPIRED_TOO_MANY_PLAYERS']
    -- 只在简中客户端换成插件这句（说清楚是人数到上限自动解散）；暴雪原文本来就有各语言版本，别的语言照用暴雪的。
    if lfgTooManyDialog and lfgTooManyDialog.text and GetLocale() == 'zhCN' then
        lfgTooManyDialog.text = L['你的队伍成员已经达到当前队伍类型的人数上限，队伍已经自动撤下。']
    end
    InitMeetingStoneClass()

    -- 小地图图标隐藏后有人打不开面板，留着/ms和/meetingstone命令兜底。
    SlashCmdList["MeetingStone"] = function(msg)
        Addon:CheckLevel()
        MainPanel:Show()
    end;
    _G["SLASH_MeetingStone1"] = "/ms";
    _G["SLASH_MeetingStone2"] = "/meetingstone";
end

function Addon:OnEnable()
    -- 各文件用Addon:OnReady登记的就绪回调，到这儿存档和模块都好了。
    -- 要放在RaidBuilder那条早退之前：那条会弹窗让人重载，不重载的话高级过滤初始化、Ctrl点击屏蔽这些就一直不生效。
    self:RunReadyHooks()

    if IsAddOnLoaded('RaidBuilder') then
        DisableAddOn('RaidBuilder')
        UI:CallWarningDialog(L.FoundRaidBuilder, true, nil, ReloadUI)
        return
    end

    Profile:SaveLastVersion()
end

function Addon:Toggle()
    Addon:CheckLevel()
    if MainPanel:IsShown() then
        Addon:HideModule('MainPanel')
    else
        if ApplicantPanel:HasNewPending() then
            MainPanel:SelectPanel(ManagerPanel)
        elseif C_LFGList.HasActiveEntryInfo() then
            MainPanel:SelectPanel(ManagerPanel)
        end

        Addon:ShowModule('MainPanel')
    end
end

function Addon:CheckLevel()
    local level = UnitLevel("player")
    if level<50 then
        print(L['11.0后等级低于50级无法使用集合石'])
    end
end

-- 要等存档和模块都就绪才能跑的代码在这里登记，OnEnable时统一执行。
-- 不能用IsLoggedIn()判断：装了AddonLoader时插件是登录后才加载的，那时它已经为真，但存档还没读。
function Addon:OnReady(fn)
    if type(fn) ~= 'function' then
        return
    end
    if self.ready then
        fn()
        return
    end
    self.readyHooks = self.readyHooks or {}
    self.readyHooks[#self.readyHooks + 1] = fn
end

-- 整段增强（BrowseFilter的过滤面板、BlockList的屏蔽快捷键）的加载门：先等本插件的ADDON_LOADED，再登记到OnReady。
-- 要等存档全局加载、BrowsePanel.ActivityList建好；IsLoggedIn()保证不了（装了AddonLoader时插件是登录后才加载的，那时它早就为真，存档还没读）。
-- 每次调用自己建一个框，各等各的（同一事件按登记先后收）。
-- 插件名是第三个形参，OnEvent回调是(self, event, ...)。拿第二个去比ADDON_NAME永远不等，整段增强会静默不装。
function Addon:OnLoadedReady(fn)
    local loader = CreateFrame('Frame')
    loader:RegisterEvent('ADDON_LOADED')
    loader:SetScript('OnEvent', function(frame, event, addonName)
        if addonName ~= ADDON_NAME then
            return
        end
        frame:UnregisterEvent('ADDON_LOADED')
        Addon:OnReady(fn)
    end)
end

function Addon:RunReadyHooks()
    self.ready = true
    -- 先取出再清空登记表：回调里要是又有人OnReady，那时ready已经为真，会当场跑掉，不会往置了nil的表里写。
    local hooks = self.readyHooks
    self.readyHooks = nil
    if not hooks then
        return
    end
    for i = 1, #hooks do
        -- 逐个pcall，一个挂了不拖累后面的。但错误一定要报出来：这些钩子装的是过滤面板、Ctrl屏蔽、高级过滤初始化这类整段增强，
        -- 挂掉时界面上什么都不缺，只是功能不见了，从现象看不出是这里。
        local ok, err = pcall(hooks[i])
        if not ok then
            local msg = format(L['有一项功能没能装上（第%d项），错误:%s'], i, tostring(err))
            print('|cffff2020[' .. L['集合石'] .. ']|r ' .. msg)
            geterrorhandler()(err)
        end
    end
end