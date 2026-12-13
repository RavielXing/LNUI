BuildEnv(...)

-- 设置页“额外功能”里那个开关：登录或换角色进入游戏后一段时间内（秒数在设置页填，默认见DEFAULT_CONFIG），普通组队邀请一律拒掉（好友、公会也拒）。
-- 只管PARTY_INVITE_REQUEST。集合石的申请和邀请走的是C_LFGList那条路（LFGListInviteDialog），不发这个事件，碰不到；
-- 集合石自己也从不发普通组队邀请。
LoginInviteGuard = {}

-- 秒数的范围；存档缺键或乱填时用DEFAULT_CONFIG.extra里的默认值。
local MIN_WINDOW, MAX_WINDOW = 1, 120
-- 重载标记多久内算数。重载要是中途崩了，标记会留到下次登录，太旧的不认，免得把那次登录当成重载。
local RELOAD_MARK_TTL = 120

-- 窗口截止的GetTime()，0就是没开窗。window是这次开窗用的秒数（开窗时读一次，聊天提示也用它）。
local deadline = 0
local window = 0
-- 登录/换角色进来时记一笔：进世界先开一次窗，等加载画面收了（玩家真正看见场景）再按那一刻重开一次。
-- 只对这一次登录有效，换地图、/reload都不走。
local loginPending = false

function LoginInviteGuard.IsEnabled()
    local value = MEETINGSTONE_UI_DB and MEETINGSTONE_UI_DB.AUTO_DECLINE_LOGIN_INVITE
    if value == nil then
        return DEFAULT_CONFIG.extra.AUTO_DECLINE_LOGIN_INVITE
    end
    return value == true
end

-- 设置页填的秒数。ADDON_LOADED就要读，那时Profile可能还没补默认值，所以直接读存档：
-- 缺键、不是数就用默认，小数取整，夹到1到120。
function LoginInviteGuard.GetWindow()
    local value = MEETINGSTONE_UI_DB and MEETINGSTONE_UI_DB.AUTO_DECLINE_LOGIN_WINDOW
    if type(value) ~= 'number' or value ~= value then
        value = DEFAULT_CONFIG.extra.AUTO_DECLINE_LOGIN_WINDOW
    end
    return math.min(MAX_WINDOW, math.max(MIN_WINDOW, math.floor(value)))
end

-- 普通邀请弹的是PARTY_INVITE；邀请带职责时弹的是LFGInvitePopup（GameEvent.HandlePartyInviteRequest），两个都收。
-- 暴雪自己处理邀请取消时也是这两句（GameEvent.HandlePartyInviteCancel）。
local function HidePopups()
    StaticPopup_Hide('PARTY_INVITE')
    if LFGInvitePopup then
        StaticPopupSpecial_Hide(LFGInvitePopup)
    end
end

-- 每拒一条在聊天框说一句，不带名字：邀请人名字可能是secret，也不读。
local function Decline()
    DeclineGroup()
    HidePopups()
    -- 弹框的是暴雪那边的事件处理，正常比我们先跑；万一这回排在后面，下一帧再收一次。
    C_Timer.After(0, HidePopups)
    System:Log(format(L['已自动拒绝一个组队邀请（进入游戏%d秒内）'], window))
end

-- 开窗时已经挂着的邀请（加载屏里就收到的，或者晚加载之前收到的）也一起拒。
-- 秒数在这里读一次：设置页改了不伸缩已经开着的窗，下次登录或换角色才按新值。
local function Arm()
    window = LoginInviteGuard.GetWindow()
    deadline = GetTime() + window
    if LoginInviteGuard.IsEnabled()
        and (StaticPopup_Visible('PARTY_INVITE') or (LFGInvitePopup and LFGInvitePopup:IsShown())) then
        Decline()
    end
end

local frame = CreateFrame('Frame')
frame:RegisterEvent('ADDON_LOADED')
frame:RegisterEvent('PLAYER_LOGIN')
frame:RegisterEvent('PLAYER_ENTERING_WORLD')
frame:RegisterEvent('LOADING_SCREEN_DISABLED')
frame:RegisterEvent('PARTY_INVITE_REQUEST')
frame:SetScript('OnEvent', function(self, event, ...)
    if event == 'PARTY_INVITE_REQUEST' then
        -- 事件参数一个都不读：邀请人名字可能是secret，也用不着。
        if deadline == 0 or GetTime() > deadline or not LoginInviteGuard.IsEnabled() then
            return
        end
        Decline()
    elseif event == 'PLAYER_LOGIN' then
        -- AddonLoader可能在本插件加载前就把PLAYER_LOGIN发完了；这条只兜底“先进世界、后加载”的那半段。
        if loginPending then
            loginPending = false
            Arm()
        end
    elseif event == 'PLAYER_ENTERING_WORLD' then
        -- isInitialLogin：登录和换角色进入时是真，/reload和普通换地图、传送都是假。
        local isInitialLogin, isReloadingUi = ...
        if isReloadingUi then
            -- /reload不开窗；加载时万一开过也在这里关掉。
            loginPending = false
            deadline = 0
        elseif isInitialLogin then
            -- 进世界和玩家看见场景差几秒（加载画面还要收），两处都开，取更晚的那个。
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
        -- 装了AddonLoader时集合石登录后才加载（toc里的X-LoadOn-Always: delayed），进入世界那个事件已经过去了，
        -- 只能在这里判：没有新鲜的重载标记就算登录或换角色。窗口从加载这一刻起算，拿不到进入世界的时刻。
        if IsLoggedIn() then
            local isReload = type(mark) == 'number' and math.abs(GetServerTime() - mark) <= RELOAD_MARK_TTL
            if not isReload then
                Arm()
            end
        else
            -- 加载时还没登录：等PLAYER_LOGIN，别让ADDON_LOADED这条唯一入口漏掉。
            loginPending = true
        end
    end
end)

-- 重载前记一笔，存档跟着重载一起写盘，晚加载那条路靠它认出这次是重载。/reload和插件列表的“重载界面”都走C_UI.Reload。
-- 开关关着就不记：关着的话重载完也不会拒，用不上。
hooksecurefunc(C_UI, 'Reload', function()
    if type(MEETINGSTONE_UI_DB) == 'table' and LoginInviteGuard.IsEnabled() then
        MEETINGSTONE_UI_DB.RELOAD_AT = GetServerTime()
    end
end)
