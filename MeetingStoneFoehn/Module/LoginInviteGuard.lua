BuildEnv(...)

LoginInviteGuard = {}

local WINDOW = 10
local RELOAD_MARK_TTL = 120

local deadline = 0
local loginPending = false

function LoginInviteGuard.IsEnabled()
    local value = MEETINGSTONE_UI_DB and MEETINGSTONE_UI_DB.AUTO_DECLINE_LOGIN_INVITE
    if value == nil then
        return DEFAULT_CONFIG.extra.AUTO_DECLINE_LOGIN_INVITE
    end
    return value == true
end

local function HidePopups()
    StaticPopup_Hide('PARTY_INVITE')
    if LFGInvitePopup then
        StaticPopupSpecial_Hide(LFGInvitePopup)
    end
end

local function Decline()
    DeclineGroup()
    HidePopups()
    C_Timer.After(0, HidePopups)
    System:Log(format(L['已自动拒绝一个组队邀请（进入游戏%d秒内）'], WINDOW))
end

local function Arm()
    deadline = GetTime() + WINDOW
    if LoginInviteGuard.IsEnabled()
        and (StaticPopup_Visible('PARTY_INVITE') or (LFGInvitePopup and LFGInvitePopup:IsShown())) then
        Decline()
    end
end

local frame = CreateFrame('Frame')
frame:RegisterEvent('ADDON_LOADED')
frame:RegisterEvent('PLAYER_ENTERING_WORLD')
frame:RegisterEvent('LOADING_SCREEN_DISABLED')
frame:RegisterEvent('PARTY_INVITE_REQUEST')
frame:SetScript('OnEvent', function(self, event, ...)
    if event == 'PARTY_INVITE_REQUEST' then
        if deadline == 0 or GetTime() > deadline or not LoginInviteGuard.IsEnabled() then
            return
        end
        Decline()
    elseif event == 'PLAYER_ENTERING_WORLD' then
        local isInitialLogin, isReloadingUi = ...
        if isReloadingUi then
            loginPending = false
            deadline = 0
        elseif isInitialLogin then
            loginPending = true
            Arm()
        else
            loginPending = false
        end
    elseif event == 'LOADING_SCREEN_DISABLED' then
        if loginPending then
            loginPending = false
            Arm()
        end
    elseif event == 'ADDON_LOADED' then
        if ... ~= ADDON_NAME then
            return
        end
        self:UnregisterEvent('ADDON_LOADED')
        local db = MEETINGSTONE_UI_DB
        local mark = type(db) == 'table' and db.RELOAD_AT
        if type(db) == 'table' then
            db.RELOAD_AT = nil
        end
        if IsLoggedIn() then
            local isReload = type(mark) == 'number' and math.abs(GetServerTime() - mark) <= RELOAD_MARK_TTL
            if not isReload then
                Arm()
            end
        end
    end
end)

hooksecurefunc(C_UI, 'Reload', function()
    if type(MEETINGSTONE_UI_DB) == 'table' and LoginInviteGuard.IsEnabled() then
        MEETINGSTONE_UI_DB.RELOAD_AT = GetServerTime()
    end
end)
