-- Restriction.lua
-- 12.1起暴雪在受限场景里会把队伍信息标成secret，不能比较、不能当表键，硬读就报错。
-- 其他集合石插件也一样，受限时不处理LFG事件，列表冻住，离开受限再恢复。
BuildEnv(...)

Restriction = Addon:NewModule('Restriction', 'AceEvent-3.0')

-- 只认会影响LFG数据的几类：副本首领、大秘境、PvP、受限地图、聊天受限。
-- Combat不算：野外随时进战斗，冻住列表纯属添乱，真读不了数据还有逐个值的secret判断挡着。
local RESTRICTED_TYPES = { 'Encounter', 'ChallengeMode', 'PvPMatch', 'Map', 'Chat' }

local function InChatMessagingLockdown()
    local ci = C_ChatInfo
    if ci and ci.InChatMessagingLockdown then
        local ok, locked = pcall(ci.InChatMessagingLockdown)
        return ok and locked == true
    end
    return false
end

-- 这套API 12.0.0就有，没有就只看聊天受限那个布尔。
function Restriction:CanQueryState()
    return Enum and Enum.AddOnRestrictionType and Enum.AddOnRestrictionType.Chat ~= nil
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

-- 即将生效和已解除都会来这个事件，不逐类记账，整轮重算。
function Restriction:ADDON_RESTRICTION_STATE_CHANGED()
    self:Check()
end

function Restriction:Check()
    local restricted = InChatMessagingLockdown()
    if self:CanQueryState() then
        for i = 1, #RESTRICTED_TYPES do
            local restrictionType = Enum.AddOnRestrictionType[RESTRICTED_TYPES[i]]
            if restrictionType and self:IsTypeActive(restrictionType) then
                restricted = true
                break
            end
        end
    end

    if restricted ~= self.restricted then
        self.restricted = restricted
        self:SendMessage('MEETINGSTONE_RESTRICTION_CHANGED', restricted)
    end
    return self.restricted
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

    self:RegisterEvent('ADDON_RESTRICTION_STATE_CHANGED')
    self:RegisterEvent('PLAYER_LOGIN', 'Check')
    self:RegisterEvent('PLAYER_ENTERING_WORLD', 'Check')
    self:RegisterEvent('ZONE_CHANGED_NEW_AREA', 'Check')
    -- 兜底：万一客户端没有上面的事件和API，脱战和切区域时也重算一下。
    self:RegisterEvent('PLAYER_REGEN_ENABLED', 'Check')

    self:Check()
end
