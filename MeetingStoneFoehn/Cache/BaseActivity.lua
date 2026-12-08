
BuildEnv(...)

BaseActivity = Addon:NewClass('BaseActivity', Object)

BaseActivity:InitAttr{
    'ActivityID',
    'GroupID',
    'VoiceChat',
    -- 语音模式（Enum.LFGEntryVoiceMode）：0无、1旧版、2Discord、3自定义。列表的喇叭图标和提示框那行都按它判。
    'VoiceMode',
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
    -- 队伍备注就是普通文本（活动名等都由暴雪数据给），说明取备注，标题取队伍名。
    -- 下面这些重置一个都不能省：Activity对象从对象池复用，不重置会把上一支队伍的字段带下去，
    -- 过滤器、界面显示都读它们。
    self:SetSummary(title)
    self:SetComment(comment)
    self:SetMinLevel(1)
    -- 12.x没有等级上限这个全局（MAX_PLAYER_LEVEL是nil），写进去也是nil；这里照样清掉，存档的MaxLevel字段跟着写nil。
    self:SetMaxLevel(nil)
end

function BaseActivity:GetName()
    return GetActivityName(self:GetActivityID())
end

function BaseActivity:IsUseHonorLevel()
    return IsUseHonorLevel(self:GetActivityID())
end
