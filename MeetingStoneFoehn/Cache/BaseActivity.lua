
BuildEnv(...)

BaseActivity = Addon:NewClass('BaseActivity', Object)

BaseActivity:InitAttr{
    'ActivityID',
    'GroupID',
    'VoiceChat',
    'ItemLevel',
    'HonorLevel',
    'Name',

    'Summary',
    'Comment',
    'MinLevel',
    'MaxLevel',

    'Leader',
}

function BaseActivity:GetCode()
    return GetActivityCode(self:GetActivityID())
end

function BaseActivity:UpdateCustomData(comment, title)
    self:SetSummary(title)
    self:SetComment(comment)
    self:SetMinLevel(1)
    self:SetMaxLevel(nil)
end

function BaseActivity:GetName()
    return GetActivityName(self:GetActivityID())
end

function BaseActivity:IsUseHonorLevel()
    return IsUseHonorLevel(self:GetActivityID())
end

function BaseActivity:GetLeaderFullName()
    return GetFullName(self:GetLeader())
end
