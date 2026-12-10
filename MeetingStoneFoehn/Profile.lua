-- 存档门面：设置项、全局开关、活动配置、历史记录、最近玩友都从这里取。
-- 屏蔽名单的读写在Logic\BlockMeta.lua，这里只转调。
BuildEnv(...)
Profile = Addon:NewModule('Profile', 'AceEvent-3.0')
-- 存档版本。没有这个标记或者比它小的老存档，除了屏蔽名单一律换成默认，不逐项迁移；以后要再整份重置一次就把数加1。
-- 别拿插件版本号字符串比大小：tonumber('1.0.1')是nil。
-- 账号那两份（MEETINGSTONE_UI_DB、MEETINGSTONE_UI_E_POINTS）和角色那份（MEETINGSTONE_CHARACTER_DB）各记各的标记：
-- 角色存档每个角色一份，第一次登录哪个角色，就重置哪个角色的。
local SAVE_VERSION = 1
-- 对外留着的只读常量：仓库里没人读，外部插件可能按这个名字取，不删。
Profile.SAVE_VERSION = SAVE_VERSION
-- 屏蔽名单要留着。IGNORE_LIST是现在的格式；filters是更老的格式，NormBlockList会把它并进IGNORE_LIST再删掉，
-- 这里先删了它，还没归一过的老名单就丢了。关注名单（FOLLOW_LIST，FollowList.lua）跟屏蔽名单一样是玩家攒的名单，也留着；
-- 说明模板（DESC_TEMPLATES，Module\DescriptionTemplates.lua）是玩家自己写的文字，同样留着。
local KEEP_ACCOUNT_KEYS = { IGNORE_LIST = true, filters = true, FOLLOW_LIST = true, DESC_TEMPLATES = true }
-- 设置页「恢复全部默认设置」点了确认只在账号存档根上记这个标记、重载界面，清理留到下次加载在下面做，范围跟老存档重置一样，只多留最近玩友。
-- 不当场清：重载下线时还可能有人往存档里写（主面板OnHide记坐标、最近玩友在MEETINGSTONE_DB_SHUTDOWN里落盘），清完又被写回一部分。
local RESET_ALL_KEY = 'RESET_ALL_PENDING'
-- 要在建存档库之前跑：存档库建好以后手里拿着存档的子表，这时再清就清不干净。
-- 清的时候原表原地清（wipe），不换新表。
-- 存档全局一律经_G读写：这个文件跑在共享环境表里，直接赋值会写进环境表而不是真_G，
-- 存档库按_G[名字]取存档，取不到就另建一张，写进去的版本标记和之后的设置全都不进存档。
local function ResetOldSaves()
    local db = _G.MEETINGSTONE_UI_DB

    if type(db) ~= 'table' then
        db = {}
        _G.MEETINGSTONE_UI_DB = db
    end

    -- 标记不在KEEP_ACCOUNT_KEYS里，清的时候一起清掉，只生效一次。
    local resetAll = db[RESET_ALL_KEY] == true

    if resetAll or (tonumber(db.saveVersion) or 0) < SAVE_VERSION then
        for key in pairs(db) do
            if not KEEP_ACCOUNT_KEYS[key] then
                db[key] = nil
            end
        end

        db.saveVersion = SAVE_VERSION

        if type(_G.MEETINGSTONE_UI_E_POINTS) == 'table' then
            wipe(_G.MEETINGSTONE_UI_E_POINTS)
        end
    end

    local cdb = _G.MEETINGSTONE_CHARACTER_DB

    if type(cdb) ~= 'table' then
        cdb = {}
        _G.MEETINGSTONE_CHARACTER_DB = cdb
    end

    -- 角色存档只拿得到当前角色这份：重载回来还是点按钮的那个角色，别的角色的不动。
    if resetAll or (tonumber(cdb.saveVersion) or 0) < SAVE_VERSION then
        -- 恢复全部默认留着最近玩友（备注存在每条记录里，一起留）；老存档升级照旧全清。
        -- 这时存档库还没建，最近玩友在profiles[配置名].recent，配置名不一定是角色名，每份配置的都留，profileKeys跟着留才对得上。
        local recents, profileKeys

        if resetAll and type(cdb.profiles) == 'table' then
            for name, profile in pairs(cdb.profiles) do
                if type(profile) == 'table' and type(profile.recent) == 'table' then
                    recents = recents or {}
                    recents[name] = profile.recent
                end
            end

            profileKeys = cdb.profileKeys
        end

        wipe(cdb)
        cdb.saveVersion = SAVE_VERSION

        if recents then
            cdb.profiles = {}

            for name, recent in pairs(recents) do
                cdb.profiles[name] = { recent = recent }
            end

            if type(profileKeys) == 'table' then
                cdb.profileKeys = profileKeys
            end
        end
    end
end

-- 存档根上的开关（DEFAULT_CONFIG.extra里不是表的那些：大秘境面板的FILTER_JOB、浏览页底下的SCORE、IGNORE_TIPS_LOG、MODIFIER_BLOCK、
-- HIDE_DECLINED、HIDE_DESCRIBED、HIDE_INITIAL_SPEC、AUTO_DECLINE_LOGIN_INVITE、JOINED_NOTICE、PIN_APPLIED_GROUP、LAONONG_MARQUEE）缺的默认值，在OnInitialize一次补齐，别等哪个面板先跑：
-- HIDE_INITIAL_SPEC、JOINED_NOTICE、PIN_APPLIED_GROUP、LAONONG_MARQUEE默认是true，IGNORE_TIPS_LOG默认false；没补的时候读到nil都当成关，但补的时候要写对。是表的那几项（过滤配置）走GetExtraConfig。
local function FillExtraDefaults()
    local db = _G.MEETINGSTONE_UI_DB

    for key, value in pairs(DEFAULT_CONFIG.extra) do
        if type(value) ~= 'table' and db[key] == nil then
            db[key] = value
        end
    end
end

-- 提示框队员名字拆成地下城、团本两个开关：老开关开着两个都开，关着（或没有）就不写，让各自的默认值生效。
-- 判“拆分后的开关写没写过”不能看值：AceDB建库时把默认值rawset进了global（copyDefaults），rawget也拿到false。
-- 所以另记一个标记，它不在默认表里，写进去就一直留在存档里；有标记就不再搬，玩家之后关掉拆分后的开关不会被老开关打开。
local MEMBER_NAME_SPLIT_KEY = 'memberNameInTooltipSplit'

local function SplitMemberNameOption(global)

    if global[MEMBER_NAME_SPLIT_KEY] then
        return
    end

    if global.memberNameInTooltip == true then
        global.memberNameInTooltipDungeon = true
        global.memberNameInTooltipRaid = true
    end

    global[MEMBER_NAME_SPLIT_KEY] = true
end

-- 双击申请从MEETINGSTONE_UI_E_POINTS.QuickJoin搬到账号存档（DEFAULT_CONFIG.account.quickJoin）。
-- 老存档第一次加载时搬一次；标记不在默认表里，之后玩家再改就不搬了。
local QUICK_JOIN_MIGRATED_KEY = 'quickJoinMigrated'

local function MigrateQuickJoin(global)

    if global[QUICK_JOIN_MIGRATED_KEY] then
        return
    end

    local points = _G.MEETINGSTONE_UI_E_POINTS

    if type(points) == 'table' and points.QuickJoin ~= nil then
        global.quickJoin = points.QuickJoin == true
    end

    global[QUICK_JOIN_MIGRATED_KEY] = true
end

-- 浏览页底栏的坦克、治疗、输出、多选-或改存角色：每个角色第一次加载时，把账号根上现在的值继承一次，
-- 之后各改各的。跟上面一样不能拿“角色里有没有这个键”判：AceDB把默认的false rawset进了roleFilters，所以按角色存档里的标记判，
-- 有标记就不再继承，改成false以后重载、换角色再回来都不会被账号的值盖回去。账号根上的老键只读，不删、不再写。
local ROLE_FILTER_KEYS = { 'FILTER_TANK', 'FILTER_HEALTH', 'FILTER_DAMAGE', 'FILTER_MULTY' }
local ROLE_FILTER_INHERITED_KEY = 'roleFiltersInherited'

local function InheritRoleFilters(profile, account)

    if profile[ROLE_FILTER_INHERITED_KEY] then
        return
    end

    local filters = profile.roleFilters

    for _, key in ipairs(ROLE_FILTER_KEYS) do
        if type(account[key]) == 'boolean' then
            filters[key] = account[key]
        end
    end

    profile[ROLE_FILTER_INHERITED_KEY] = true
end

-- 设置页上这几项存在账号里，按键名分流：这几个键读写账号的accountSettings，别的键（AUTO_JOIN等）还在角色里。
-- 小地图图标整张表（accountMinimap）也搬了，走GetMinimapDB。
local ACCOUNT_SETTING_KEYS = { panel = true, panelLock = true, uiscale = true, sound = true, packedPvp = true }
-- 搬没搬过记在账号存档里（不在默认表里，写进去就一直在）：只搬一次，之后换哪个角色都读账号的，不再拿角色的值盖。
-- 不跟SAVE_VERSION走：加版本号会把角色设置整份清掉。恢复全部默认会把这个标记连同两张新表一起清掉，重载后再搬一次，那时角色这份也清过了，搬到的是默认值。
local SETTINGS_MOVED_KEY = 'settingsMovedToAccount'

local function MoveSettingsToAccount(global, profile)

    if global[SETTINGS_MOVED_KEY] then
        return
    end

    -- 角色的默认表里已经没有这几个键，读到的是老存档里真存下的值；没存的（当时等于默认）是nil，账号这边的默认值一样，不用搬。
    local settings = profile.settings

    if type(settings) == 'table' then
        for key in pairs(ACCOUNT_SETTING_KEYS) do
            if settings[key] ~= nil then
                global.accountSettings[key] = settings[key]
            end
        end
    end

    local minimap = profile.minimap

    if type(minimap) == 'table' then
        for key, value in pairs(minimap) do
            global.accountMinimap[key] = value
        end
    end

    global[SETTINGS_MOVED_KEY] = true
end

function Profile:OnInitialize()
    -- 会被调两次：InitMeetingStoneClass提前调一次（那时就要用存档），AceAddon后面再调一次。
    -- 只能建一份存档库：同一份存档上两个实例各写各的，下线时互相覆盖，能把整张recent表冲掉。
    if self.gdb then
        return
    end

    ResetOldSaves()
    -- 默认值在Main.lua开头的DEFAULT_CONFIG里。
    self.gdb = LibStub('AceDB-3.0'):New('MEETINGSTONE_UI_DB', { global = DEFAULT_CONFIG.account }, true)
    self.cdb = LibStub('AceDB-3.0'):New('MEETINGSTONE_CHARACTER_DB', { profile = DEFAULT_CONFIG.character })
    self:NormBlockList()
    FillExtraDefaults()
    SplitMemberNameOption(self.gdb.global)
    MigrateQuickJoin(self.gdb.global)
    -- LNUI版：老存档里AUTO_JOIN还停在旧默认false，第一次加载时改成开。
    local lnuiProfile = self.cdb.profile

    if not lnuiProfile.autoJoinDefaultOn then
        lnuiProfile.autoJoinDefaultOn = true

        if lnuiProfile.settings.AUTO_JOIN == false then
            lnuiProfile.settings.AUTO_JOIN = true
        end
    end

    InheritRoleFilters(self.cdb.profile, _G.MEETINGSTONE_UI_DB)
    MoveSettingsToAccount(self.gdb.global, self.cdb.profile)
    -- 老字段继续写：别的版本、别的模块还在读它。
    self.cdb.profile.version = ADDON_VERSION
    self.cdb.RegisterCallback(self, 'OnDatabaseShutdown')
end

-- 设置页「恢复全部默认设置」确认以后调：记标记、重载，下次加载由ResetOldSaves清。黑/白名单（KEEP_ACCOUNT_KEYS）和最近玩友留着。
function Profile:ResetAllAndReload()
    _G.MEETINGSTONE_UI_DB[RESET_ALL_KEY] = true
    ReloadUI()
end

function Profile:OnEnable()
    local settings = {
        'panel',
        'panelLock',
        'sound',
        'packedPvp',
    }

    for _, key in ipairs(settings) do
        self:SetSetting(key, self:GetSetting(key), true)
    end
end

-- 存档根上的开关统一入口。读：缺键按DEFAULT_CONFIG.extra补上并写回（OnInitialize已经补过一遍，这里防的是之后被写成nil）。
-- 写：写存档，发MEETINGSTONE_EXTRA_CHANGED（键、值），要跟着刷的界面自己收（浏览列表在BrowsePanel）。
-- 热路径上的读（过滤器每条结果都判）可以照旧直接读MEETINGSTONE_UI_DB，默认值已经在OnInitialize补齐了。
function Profile:GetExtra(key)
    local db = _G.MEETINGSTONE_UI_DB
    local value = db[key]

    if value == nil then
        value = DEFAULT_CONFIG.extra[key]
        db[key] = value
    end

    return value
end

function Profile:SetExtra(key, value)
    _G.MEETINGSTONE_UI_DB[key] = value
    self:SendMessage('MEETINGSTONE_EXTRA_CHANGED', key, value)
end

-- 浏览页底栏的坦克、治疗、输出、多选-或，每个角色一份（存档在角色的roleFilters里）。
-- 写的时候照旧发MEETINGSTONE_EXTRA_CHANGED（键名不变），浏览列表还是BrowsePanel那条LIST_EXTRA去刷。
function Profile:GetRoleFilter(key)
    return self.cdb.profile.roleFilters[key] == true
end

function Profile:SetRoleFilter(key, value)
    value = value and true or false
    self.cdb.profile.roleFilters[key] = value
    self:SendMessage('MEETINGSTONE_EXTRA_CHANGED', key, value)
end

-- 过滤器热路径用：每条搜索结果都判，直接读这张表，不走方法。这张表的引用整个会话不变（插件不切配置），值是现读的。
function Profile:GetRoleFilters()
    return self.cdb.profile.roleFilters
end

-- 设置表：ACCOUNT_SETTING_KEYS里的键在账号，别的在角色。
function Profile:SettingsFor(key)

    if ACCOUNT_SETTING_KEYS[key] then
        return self.gdb.global.accountSettings
    end

    return self.cdb.profile.settings
end

function Profile:GetSetting(key)
    return self:SettingsFor(key)[key]
end

function Profile:SetSetting(key, value, force)
    local settings = self:SettingsFor(key)

    if force or settings[key] ~= value then
        settings[key] = value
        self:SendMessage('MEETINGSTONE_SETTING_CHANGED', key, value, true)
        self:SendMessage('MEETINGSTONE_SETTING_CHANGED_' .. key, value, true)
    end
end

-- 键由调用方传，必须跟CreatePanel恢复时读的菜单项text（activityItem.text）一样，否则存了取不回。
-- 别用GetName()当键：分类113的text是“名字 短名”，1574号活动的是“11层”，都跟GetName()对不上。
-- 字段名也照读取方写：PvpRating（小写p）和DungeonScore。
function Profile:SaveActivityProfile(activity, key)
    self.gdb.global.ActivityProfiles.Voice = activity:GetVoiceChat()
    self.gdb.global.ActivityProfiles[key or activity:GetName()] = {
        ItemLevel    = activity:GetItemLevel(),
        Summary      = activity:GetSummary(),
        MinLevel     = activity:GetMinLevel(),
        MaxLevel     = activity:GetMaxLevel(),
        PvpRating    = activity:GetPvpRating(),
        DungeonScore = activity:GetMythicPlusRating(),
        HonorLevel   = activity:GetHonorLevel(),
    }
end

-- 主键是菜单项text（存也用它），取不到再试活动名：老存档是按活动名存的，不能让那些设置丢了。
-- activityId是稳的，拼出来的活动名也稳。
function Profile:GetActivityProfile(activityType, activityId)
    local profiles = self.gdb.global.ActivityProfiles
    local profile = profiles[activityType]

    if not profile and activityId then
        profile = profiles[GetActivityName(activityId)]
    end

    return profile, profiles.Voice
end

-- 语言筛选、portal（大区门户）、脏话过滤都是玩家自己的客户端设置，插件不碰：
-- 搜索时照读玩家那份语言筛选（见LfgService:Search），不替他改。
-- 按挂牌记住的自动邀请开关；没记过返回nil，调用方沿用当前开关。
function Profile:GetActivityAutoInvite(key)

    if type(key) ~= 'string' then
        return nil
    end

    return self.gdb.global.autoInviteByActivity[key]
end

function Profile:SetActivityAutoInvite(key, enabled)

    if type(key) ~= 'string' then
        return
    end

    self.gdb.global.autoInviteByActivity[key] = not not enabled
end

function Profile:GetGlobalOption(key)
    return self.gdb.global[key]
end

-- 屏蔽名单（三条平行数组的读写和老存档归一）在Logic\BlockMeta.lua，方法还挂在Profile上。
-- 那边不碰存档库，只认那三张表。
-- 全局开关（建面板时取一次，之后靠SaveGlobalOption改）
function Profile:GetGlobalPanelPos()
    return self:GetGlobalOption('globalPanelPos')
end

function Profile:GetGlobalDataBrokerStorage()

    if not self.gdb.global.dataBrokerStorage then
        self.gdb.global.dataBrokerStorage = self.cdb.profile.settings.storage
    end

    return self.gdb.global.dataBrokerStorage
end

function Profile:GetProfileDataBrokerStorage()
    return self.cdb.profile.settings.storage
end

function Profile:GetShowClassIco()
    return self:GetGlobalOption('showclassico')
end

function Profile:GetClassIcoMsOnly()
    return self:GetGlobalOption('classIcoMsOnly')
end

function Profile:GetShowSpecIco()
    return self:GetGlobalOption('showspecico')
end

function Profile:GetShowSmRoleIco()
    return self:GetGlobalOption('showSmRoleIco')
end

function Profile:GetShowWindClassIco()
    return self:GetGlobalOption('showWindClassIco')
end

function Profile:GetEnableLeaderColor()
    return self:GetGlobalOption('enableLeaderColor')
end

function Profile:GetMemberNameInTooltipDungeon()
    return self:GetGlobalOption('memberNameInTooltipDungeon')
end

function Profile:GetMemberNameInTooltipRaid()
    return self:GetGlobalOption('memberNameInTooltipRaid')
end

function Profile:SaveGlobalOption(key, value)
    local needReload = {
        ['showclassico']     = true,
        ['classIcoMsOnly']   = true,
        ['showWindClassIco'] = true,
        ['globalPanelPos']    = true,
    }
    self.gdb.global[key] = value

    if key == 'globalPanelPos' then
        if value == true then
            local pos = DEFAULT_CONFIG.fallback.globalStorage
            self.gdb.global.dataBrokerStorage = { point = pos.point, x = pos.x, y = pos.y }
        else
            self.cdb.profile.settings.storage = self.gdb.global.dataBrokerStorage
        end
    end

    return needReload[key] == true
end

function Profile:GetCharacterDB()
    return self.cdb
end

-- 小地图图标的存档表，交给LibDBIcon（它读hide、拖动时写minimapPos），全账号一份。
function Profile:GetMinimapDB()
    return self.gdb.global.accountMinimap
end

-- 搜索/创建的历史记录
function Profile:GetLastSearchCode()
    return self.cdb.profile.lastSearchCode or DEFAULT_CONFIG.fallback.lastSearchCode
end

-- 只记“上次选择”，下拉框选中时就记；搜索历史另由SaveSearchHistory在真发出搜索时记。
function Profile:SetLastSearchCode(searchValue)
    self.cdb.profile.lastSearchCode = searchValue
end

function Profile:SaveSearchHistory(searchValue)
    local list = self.cdb.profile.searchHistoryList
    tDeleteItem(list, searchValue)
    tinsert(list, 1, searchValue)
    RefreshHistoryMenuTable(ACTIVITY_FILTER_BROWSE)
end

function Profile:SaveCreateHistory(searchValue)
    local list = self.cdb.profile.createHistoryList
    tDeleteItem(list, searchValue)
    tinsert(list, 1, searchValue)
    RefreshHistoryMenuTable(ACTIVITY_FILTER_CREATE)
end

function Profile:GetHistoryList(isCreator)

    if isCreator then
        return self.cdb.profile.createHistoryList
    else
        return self.cdb.profile.searchHistoryList
    end
end

function Profile:ClearHistory()
    wipe(self.cdb.profile.createHistoryList)
    wipe(self.cdb.profile.searchHistoryList)
    wipe(self.cdb.profile.searchInputHistory)
    RefreshHistoryMenuTable(ACTIVITY_FILTER_BROWSE)
    RefreshHistoryMenuTable(ACTIVITY_FILTER_CREATE)
end

function Profile:GetRecentDB(activityCode)

    if not self.cdb.profile.recent[activityCode] then
        self.cdb.profile.recent[activityCode] = {}
    end

    return self.cdb.profile.recent[activityCode]
end

function Profile:SetRecentDB(activityCode, db)
    self.cdb.profile.recent[activityCode] = db
end

function Profile:IterateRecentDB()
    return pairs(self.cdb.profile.recent)
end

function Profile:OnDatabaseShutdown()
    self:SendMessage('MEETINGSTONE_DB_SHUTDOWN')
end

-- 老字段照旧写：别的分支还在读它。
function Profile:SaveLastVersion()
    self.gdb.global.version = ADDON_VERSION
    self.cdb.profile.version = ADDON_VERSION
end

function Profile:GetFilters(categoryId)
    return self.gdb.global.filters[categoryId] or {}
end

function Profile:SetFilters(categoryId, filters)
    self.gdb.global.filters[categoryId] = filters
    self:SendMessage('MEETINGSTONE_FILTERS_UPDATE')
end
