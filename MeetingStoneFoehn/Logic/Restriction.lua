-- Restriction.lua
-- 12.1起暴雪在受限场景里会把队伍信息标成secret，不能比较、不能当表键，硬读就报错。
-- 其他集合石插件也一样，受限时不处理LFG事件，列表冻住，离开受限再恢复。
BuildEnv(...)

Restriction = Addon:NewModule('Restriction', 'AceEvent-3.0')

-- IsRestricted只认大秘境：ChallengeMode在未完成M+期间Active，队伍信息会变secret。
-- 普通/英雄/团本/地下堡/野外不按Map/Encounter/PvPMatch预冻；首领战、PvP对局另由下面的数据锁（IsDataLocked）
-- 让LfgService整轮不收。真读不到的字段还有Activity里逐个值的secret判断挡着。
local RESTRICTED_TYPE = 'ChallengeMode'

-- 这套API 12.0.0就有，没有就当不受限。
function Restriction:CanQueryState()
    return Enum and Enum.AddOnRestrictionType and Enum.AddOnRestrictionType.ChallengeMode ~= nil
        and Enum.AddOnRestrictionState and Enum.AddOnRestrictionState.Inactive ~= nil
        and C_RestrictedActions and C_RestrictedActions.GetAddOnRestrictionState ~= nil
end

-- Activating也算生效：事件在限制真正生效前就发了，那时数据已经开始变secret。
function Restriction:IsTypeActive(restrictionType)
    local ok, state = pcall(C_RestrictedActions.GetAddOnRestrictionState, restrictionType)
    if not ok or not state then
        return false
    end
    return state ~= Enum.AddOnRestrictionState.Inactive
end

-- 即将生效和已解除都会来这个事件，整轮重算。
function Restriction:ADDON_RESTRICTION_STATE_CHANGED()
    self:Check()
end

function Restriction:Check()
    local restricted = false
    if self:CanQueryState() then
        local restrictionType = Enum.AddOnRestrictionType[RESTRICTED_TYPE]
        if restrictionType and self:IsTypeActive(restrictionType) then
            restricted = true
        end
    end

    local released = false
    if restricted ~= self.restricted then
        self.restricted = restricted
        released = not restricted
        self:SendMessage('MEETINGSTONE_RESTRICTION_CHANGED', restricted)
    end

    -- 数据锁只在从锁着变成没锁的那一下发消息。大秘境还冻着、或者这次刚发过解除受限的，不再发：
    -- 解除受限那条消息各处已经整套补过了（重搜、重建列表、作废当前活动），再发一次就是重复补刷。
    local dataLocked = self:IsDataLocked()
    if self.dataLocked and not dataLocked and not restricted and not released then
        self:SendMessage('MEETINGSTONE_LFG_DATALOCK_RELEASED')
    end
    self.dataLocked = dataLocked
    return self.restricted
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
