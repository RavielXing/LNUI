-- 12.1起暴雪在受限场景里会把队伍信息标成secret，不能比较、不能当表键，硬读就报错。
-- 其他集合石插件也一样，受限时不处理LFG事件，列表冻住，离开受限再恢复。
BuildEnv(...)

Restriction = Addon:NewModule('Restriction', 'AceEvent-3.0', 'AceTimer-3.0')

-- IsRestricted只认大秘境：ChallengeMode在未完成M+期间Active，队伍信息会变secret。
-- 普通/英雄/团本/地下堡/野外不按Map/Encounter/PvPMatch预冻；首领战、PvP对局另由下面的数据锁（IsDataLocked）
-- 让LfgService整轮不收。真读不到的字段还有Activity里逐个值的secret判断挡着。
local RESTRICTED_TYPE = 'ChallengeMode'
-- 聊天锁那一类，数据锁（IsDataLocked）跟着它走。
local CHAT_TYPE = 'Chat'

-- 受限期间隔这么久补查一次。解除事件偶尔收不到，靠这个自愈，不用玩家重载。只在受限时跑，一次C调用。
local RESCUE_INTERVAL = 5

-- 这套API 12.0.0就有，没有就当不受限。
function Restriction:CanQueryState()
    return Enum and Enum.AddOnRestrictionType and Enum.AddOnRestrictionType.ChallengeMode ~= nil
        and Enum.AddOnRestrictionState and Enum.AddOnRestrictionState.Inactive ~= nil
        and C_RestrictedActions ~= nil
        and (C_RestrictedActions.GetAddOnRestrictionState ~= nil
            or C_RestrictedActions.IsAddOnRestrictionActive ~= nil)
end

-- 现在到底在不在受限。接口/枚举缺失当不受限（false）；读不到值或读到secret不能比才算查不出来（nil，保持原值）。
-- 轮询这条路只认Active：IsAddOnRestrictionActive在事件派发期间恒false；派发里那一下的Activating只由事件参数认，
-- 所以一个停在Activating的状态不会把这里骗住。
function Restriction:QueryRestricted()
    if not self:CanQueryState() then
        return false
    end
    local restrictionType = Enum.AddOnRestrictionType[RESTRICTED_TYPE]
    if not restrictionType then
        return false
    end
    local isActive = C_RestrictedActions.IsAddOnRestrictionActive
    if isActive then
        local ok, active = pcall(isActive, restrictionType)
        if ok and not issecretvalue(active) then
            return active == true
        end
    end
    -- 老客户端没IsAddOnRestrictionActive：回到读状态，Activating也算生效（数据那会儿已经开始变secret）。
    local getState = C_RestrictedActions.GetAddOnRestrictionState
    if not getState then
        return nil
    end
    local ok, state = pcall(getState, restrictionType)
    if not ok or not state or issecretvalue(state) then
        return nil
    end
    return state ~= Enum.AddOnRestrictionState.Inactive
end

-- 受限状态只有这里写：变了就发消息，进了受限排一次补查、出来就取消。
function Restriction:SetRestricted(restricted)
    if restricted == nil or restricted == self.restricted then
        return false
    end
    self.restricted = restricted
    self:SendMessage('MEETINGSTONE_RESTRICTION_CHANGED', restricted)
    if restricted then
        self:ScheduleRescue()
    else
        self:CancelRescue()
    end
    return true
end

function Restriction:ScheduleRescue()
    if not self.rescueTimer then
        self.rescueTimer = self:ScheduleTimer('RescueCheck', RESCUE_INTERVAL)
    end
end

function Restriction:CancelRescue()
    if self.rescueTimer then
        self:CancelTimer(self.rescueTimer)
        self.rescueTimer = nil
    end
end

-- 补查：客户端那边已经解除了、解除事件没送到，靠自己把标志放掉，不用玩家/reload。
function Restriction:RescueCheck()
    self.rescueTimer = nil
    if not self.restricted then
        return
    end
    self:SetRestricted(self:QueryRestricted())
    if self.restricted then
        self:ScheduleRescue()
    end
end

-- 事件是同步的：限制生效前发Activating、解除后发Inactive，参数就是这次变化后的状态。
-- 直接按参数走，别在处理器里重读。别的类型（聊天锁）也走这个事件，顺手把数据锁刷一遍。
-- 聊天锁生效前那一下InChatMessagingLockdown还是假，只靠现读会漏记“锁上了”，解锁时就不发解锁消息：按参数记下。
function Restriction:ADDON_RESTRICTION_STATE_CHANGED(event, restrictionType, state)
    local released = false
    if self:CanQueryState() and state and not issecretvalue(state) then
        local inactive = state == Enum.AddOnRestrictionState.Inactive
        if restrictionType == Enum.AddOnRestrictionType[RESTRICTED_TYPE] then
            released = self:SetRestricted(not inactive) and not self.restricted
        elseif restrictionType == Enum.AddOnRestrictionType[CHAT_TYPE] and not inactive then
            self.dataLocked = true
            return
        end
    end
    self:UpdateDataLock(released)
end

function Restriction:Check()
    local released = false
    if self:SetRestricted(self:QueryRestricted()) then
        released = not self.restricted
    end
    self:UpdateDataLock(released)
    return self.restricted
end

-- 数据锁只在从锁着变成没锁的那一下发消息。大秘境还冻着、或者这次刚发过解除受限的，不再发：
-- 解除受限那条消息各处已经整套补过（重搜、重建列表、作废当前活动），再发一次就是重复补刷。
function Restriction:UpdateDataLock(justReleased)
    local dataLocked = self:IsDataLocked()
    if self.dataLocked and not dataLocked and not self.restricted and not justReleased then
        self:SendMessage('MEETINGSTONE_LFG_DATALOCK_RELEASED')
    end
    self.dataLocked = dataLocked
end

-- LFG数据锁：首领战、大秘境、PvP对局里聊天锁会开，在地下城、团本这类限制通讯的地图上（不打首领）也可能开（12.1.5文档
-- SecretInChatMessagingLockdown的原话），这时GetActiveEntryInfo、GetApplicantInfo、GetSearchResultInfo等五个接口的字段变secret。
-- 所以别按“只有首领战才防”写：读这几个接口的地方一律逐值判secret。浏览列表在锁里整轮不收、单条更新攒到解锁再读
-- （LfgService，跟大秘境那套一样冻住）；申请人列表照常读、读不到的字段逐个清掉，钥石通报锁里不发。
-- 锁解除时发MEETINGSTONE_LFG_DATALOCK_RELEASED，让锁里跳过或读过残缺数据的地方静默补一次。
-- 只是内部消息：不提示、不遮罩、不停自动邀请。查不了就当没锁；返回值是secret就当锁着（只有锁里才会这样）。
function Restriction:IsDataLocked()
    if not (C_ChatInfo and C_ChatInfo.InChatMessagingLockdown) then
        return false
    end
    local ok, locked = pcall(C_ChatInfo.InChatMessagingLockdown)
    if not ok then
        return false
    end
    if issecretvalue(locked) then
        return true
    end
    return locked == true
end

function Restriction:IsRestricted()
    return self.restricted == true
end

-- 点了受限时做不了的操作，用屏幕中间的红字提示（会自己淡掉），不动面板布局，也不往聊天框刷屏。
function Restriction:NotifyBlocked(text)
    if UIErrorsFrame and UIErrorsFrame.AddMessage then
        local color = RED_FONT_COLOR
        UIErrorsFrame:AddMessage(text, color.r, color.g, color.b, 1)
    end
end

function Restriction:OnInitialize()
    self.restricted = false
    self.dataLocked = false

    self:RegisterEvent('ADDON_RESTRICTION_STATE_CHANGED')
    self:RegisterEvent('PLAYER_LOGIN', 'Check')
    self:RegisterEvent('PLAYER_ENTERING_WORLD', 'Check')
    self:RegisterEvent('ZONE_CHANGED_NEW_AREA', 'Check')
    -- 兜底：万一客户端没有上面的事件和API，脱战和切区域时也重算一下。打完首领脱战也会再看一次数据锁。
    self:RegisterEvent('PLAYER_REGEN_ENABLED', 'Check')

    self:Check()
end
