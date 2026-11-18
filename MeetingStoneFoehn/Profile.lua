BuildEnv(...)

Profile = Addon:NewModule('Profile', 'AceEvent-3.0')

local SAVE_VERSION = 1
Profile.SAVE_VERSION = SAVE_VERSION
local KEEP_ACCOUNT_KEYS = { IGNORE_LIST = true, filters = true, FOLLOW_LIST = true }
local RESET_ALL_KEY = 'RESET_ALL_PENDING'

local function ResetOldSaves()
    local db = _G.MEETINGSTONE_UI_DB
    if type(db) ~= 'table' then
        db = {}
        _G.MEETINGSTONE_UI_DB = db
    end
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
    if resetAll or (tonumber(cdb.saveVersion) or 0) < SAVE_VERSION then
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

local function FillExtraDefaults()
    local db = _G.MEETINGSTONE_UI_DB
    for key, value in pairs(DEFAULT_CONFIG.extra) do
        if type(value) ~= 'table' and db[key] == nil then
            db[key] = value
        end
    end
end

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

local ACCOUNT_SETTING_KEYS = { panel = true, panelLock = true, uiscale = true, sound = true, packedPvp = true }
local SETTINGS_MOVED_KEY = 'settingsMovedToAccount'
local function MoveSettingsToAccount(global, profile)
    if global[SETTINGS_MOVED_KEY] then
        return
    end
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
    if self.gdb then
        return
    end

    ResetOldSaves()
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

    self.cdb.profile.version = ADDON_VERSION

    self.cdb.RegisterCallback(self, 'OnDatabaseShutdown')
end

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

function Profile:GetRoleFilter(key)
    return self.cdb.profile.roleFilters[key] == true
end

function Profile:SetRoleFilter(key, value)
    value = value and true or false
    self.cdb.profile.roleFilters[key] = value
    self:SendMessage('MEETINGSTONE_EXTRA_CHANGED', key, value)
end

function Profile:GetRoleFilters()
    return self.cdb.profile.roleFilters
end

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

function Profile:GetActivityProfile(activityType, activityId)
    local profiles = self.gdb.global.ActivityProfiles
    local profile = profiles[activityType]
    if not profile and activityId then
        profile = profiles[GetActivityName(activityId)]
    end
    return profile, profiles.Voice
end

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

function Profile:GetMinimapDB()
    return self.gdb.global.accountMinimap
end

function Profile:GetLastSearchCode()
    return self.cdb.profile.lastSearchCode or DEFAULT_CONFIG.fallback.lastSearchCode
end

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
