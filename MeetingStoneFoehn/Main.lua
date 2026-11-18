
BuildEnv(...)

DEFAULT_CONFIG = {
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
        memberNameInTooltipDungeon = true,
        memberNameInTooltipRaid    = true,
        memberNameInTooltip = false,
        enableArmoryLink  = true,
        quickJoin         = true,
        enablePartyKeystone = false,
        filters           = {},
        autoInviteStopAt39 = false,
        autoInviteByActivity = {},
        accountSettings   = {
            panel     = true,
            panelLock = false,
            sound     = true,
            packedPvp = true,
        },
        accountMinimap    = {
            hide       = false,
            minimapPos = 192.68,
        },
    },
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
        roleFilters        = {
            FILTER_TANK   = false,
            FILTER_HEALTH = false,
            FILTER_DAMAGE = false,
            FILTER_MULTY  = false,
        },
    },
    extra = {
        IGNORE_TIPS_LOG = false,
        MODIFIER_BLOCK  = false,
        FILTER_JOB      = false,
        SCORE           = false,
        SPEC_FILTER = {
            mode  = 'avoid',
            specs = {},
        },
        DUNGEON_GROUP_FILTER = {
            tankOn   = false, tankMin   = 0, tankMax   = 1,
            healerOn = false, healerMin = 0, healerMax = 1,
            damageOn = false, damageMin = 0, damageMax = 3,
            lustOn   = false,
            leaverOn = false,
            scoreOn  = false, scoreMin  = 0, scoreMax   = 9999,
        },
        RAID_GROUP_FILTER = {
            tankOn   = false, tankMin   = 0, tankMax   = 2,
            healerOn = false, healerMin = 0, healerMax = 6,
            damageOn = false, damageMin = 0, damageMax = 22,
            bosses   = {},
            bossKilled = false,
        },
        PVP_GROUP_FILTER = {
            tankOn   = false, tankMin   = 0, tankMax   = 1,
            healerOn = false, healerMin = 0, healerMax = 2,
            damageOn = false, damageMin = 0, damageMax = 3,
            scoreOn  = false, scoreMin  = 0, scoreMax   = 9999,
        },
        AUTO_DECLINE_LOGIN_INVITE = false,
        JOINED_NOTICE = false,
        HIDE_DECLINED = false,
        HIDE_DESCRIBED = false,
        HIDE_INITIAL_SPEC = true,
        PIN_APPLIED_GROUP = true,
        LAONONG_MARQUEE = true,
        APPLICANT_FILTER = {
            mode        = 'avoid',
            specs       = {},
            scoreOn     = false,
            scoreMin    = 0,
            scoreMax    = 9999,
            itemLevelOn  = false,
            itemLevelMin = 0,
            itemLevelMax = 9999,
            timedLevelMin = 0,
            autoDecline = false,
            declineLog  = false,
        },
    },
    fallback = {
        uiscale        = 1.0,
        lastSearchCode = '6-0-0-0',
        globalStorage  = { point = 'CENTER', x = 0, y = 0 },
    },
}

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
    self:SecureHook('LFGListUtil_OpenBestWindow', function(toggle)
        if C_LFGList.IsCensoredActiveEntryUnresolved() then
            return
        end
        if InCombatLockdown() then
            return
        end
        HideUIPanel(PVEFrame)
        if toggle or not MainPanel:IsShown() then
            self:Toggle()
        end
    end)

    local lfgTooManyDialog = _G.StaticPopupDialogs['LFG_LIST_ENTRY_EXPIRED_TOO_MANY_PLAYERS']
    if lfgTooManyDialog and lfgTooManyDialog.text and GetLocale() == 'zhCN' then
        lfgTooManyDialog.text = L['你的队伍成员已经达到当前活动的人数上限，活动已经自动解散。']
    end
    InitMeetingStoneClass()

    SlashCmdList["MeetingStone"] = function(msg)
        Addon:CheckLevel()
        MainPanel:Show()
    end;
    _G["SLASH_MeetingStone1"] = "/ms";
    _G["SLASH_MeetingStone2"] = "/meetingstone";
end

function Addon:OnEnable()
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
    local hooks = self.readyHooks
    self.readyHooks = nil
    if not hooks then
        return
    end
    for i = 1, #hooks do
        local ok, err = pcall(hooks[i])
        if not ok then
            local msg = format(L['有一项功能没能装上（第%d项），错误：%s'], i, tostring(err))
            print('|cffff2020[' .. L['集合石'] .. ']|r ' .. msg)
            geterrorhandler()(err)
        end
    end
end