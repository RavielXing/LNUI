BuildEnv(...)

Restriction = Addon:NewModule('Restriction', 'AceEvent-3.0')

local RESTRICTED_TYPE = 'ChallengeMode'

function Restriction:CanQueryState()
    return Enum and Enum.AddOnRestrictionType and Enum.AddOnRestrictionType.ChallengeMode ~= nil
        and Enum.AddOnRestrictionState and Enum.AddOnRestrictionState.Inactive ~= nil
        and C_RestrictedActions and C_RestrictedActions.GetAddOnRestrictionState ~= nil
end

function Restriction:IsTypeActive(restrictionType)
    local ok, state = pcall(C_RestrictedActions.GetAddOnRestrictionState, restrictionType)
    if not ok or not state then
        return false
    end
    return state ~= Enum.AddOnRestrictionState.Inactive
end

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

    local dataLocked = self:IsDataLocked()
    if self.dataLocked and not dataLocked and not restricted and not released then
        self:SendMessage('MEETINGSTONE_LFG_DATALOCK_RELEASED')
    end
    self.dataLocked = dataLocked
    return self.restricted
end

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
    self:RegisterEvent('PLAYER_REGEN_ENABLED', 'Check')

    self:Check()
end
