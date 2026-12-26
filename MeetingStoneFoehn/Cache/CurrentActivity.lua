-- 自己挂牌的活动：从创建面板的表单（FromAddon）或GetActiveEntryInfo（FromSystem）转出来，比BaseActivity多几个玩家自己填的字段。
BuildEnv(...)

CurrentActivity = Addon:NewClass('CurrentActivity', BaseActivity)

CurrentActivity:InitAttr{
    'PrivateGroup',
	'QuestID',
	'MythicPlusRating',
	'PvpRating',
	'CrossFactionGroup',
    'GeneralPlaystyle'
}

function CurrentActivity:FromAddon(data)
    local obj = CurrentActivity:New()
    obj:_FromAddon(data)
    return obj
end

function CurrentActivity:FromSystem(info)
    local obj = CurrentActivity:New()
    obj:UpdateBySystem(info)
    return obj
end

function CurrentActivity:_FromAddon(data)
    for k, v in pairs(data) do
        local func = self['Set' .. k]
        if type(func) == 'function' then
            func(self, v)
        end
    end
end

-- 受限场景（首领战等）里GetActiveEntryInfo会按字段变secret（name、requiredItemLevel会，numMembers同一时刻不会），
-- 清法跟Activity:Update一样：文本清成nil，计数和评分清成0，布尔清成false。activityIDs官方标了NeverSecret，照常读。
-- hadSecret表示这份是拿残缺数据建的：创建面板不拿它回填表单，离开受限时整份作废重建。
function CurrentActivity:UpdateBySystem(info)
    info.activityID = info.activityIDs and info.activityIDs[1] or nil
    -- questID也算进hadSecret：锁里清成nil的话任务挂牌会被当普通团队（自动邀请的任务队判断、按任务查人数上限都靠它）。
    local questSecret = issecretvalue(info.questID)
    local questID = info.questID
    if questSecret or questID == 0 then questID = nil end
    local itemLevel = info.requiredItemLevel
    local honorLevel = info.requiredHonorLevel
    local dungeonScore = info.requiredDungeonScore
    local pvpRating = info.requiredPvpRating
    local voiceChat = info.voiceChat
    local comment = info.comment
    local name = info.name
    local privateGroup = info.privateGroup
    local crossFaction = info.isCrossFactionListing
    local playstyle = info.generalPlaystyle

    self.hadSecret = questSecret or issecretvalue(itemLevel) or issecretvalue(honorLevel) or issecretvalue(dungeonScore)
        or issecretvalue(pvpRating) or issecretvalue(voiceChat) or issecretvalue(comment)
        or issecretvalue(name) or issecretvalue(privateGroup) or issecretvalue(crossFaction)
        or issecretvalue(playstyle)

    if issecretvalue(itemLevel) then itemLevel = 0 end
    if issecretvalue(honorLevel) then honorLevel = 0 end
    if issecretvalue(dungeonScore) then dungeonScore = 0 end
    if issecretvalue(pvpRating) then pvpRating = 0 end
    if issecretvalue(voiceChat) then voiceChat = nil end
    if issecretvalue(comment) then comment = nil end
    if issecretvalue(name) then name = nil end
    if issecretvalue(privateGroup) then privateGroup = false end
    if issecretvalue(crossFaction) then crossFaction = false end
    if issecretvalue(playstyle) then playstyle = 0 end

    self:SetActivityID(info.activityID)
    self:SetQuestID(questID)
    self:SetItemLevel(itemLevel)
    self:SetHonorLevel(honorLevel)
    self:SetMythicPlusRating(dungeonScore)
    self:SetPvpRating(pvpRating)
    self:SetVoiceChat(voiceChat)
    self:UpdateCustomData(comment, name)
    self:SetPrivateGroup(privateGroup)
    self:SetCrossFactionGroup(crossFaction)
    self:SetGeneralPlaystyle(playstyle)
end

function CurrentActivity:GetCreateArguments(autoAccept)
    local createData = {
		activityIDs = { self:GetActivityID() },
		questID = self:GetQuestID(),
		isAutoAccept = autoAccept,
		isCrossFactionListing = self:GetCrossFactionGroup(),
		isPrivateGroup = self:GetPrivateGroup(),
		playstyle = 1,
		requiredDungeonScore = self:GetMythicPlusRating(),
		requiredItemLevel = self:GetItemLevel(),
		requiredPvpRating = self:GetPvpRating(),
        generalPlaystyle = self:GetGeneralPlaystyle()
	};
    return createData	
end
  
-- 当前挂牌的缓存
-- 当前活动只在挂牌变化时才变，但申请者列表每行重画都要取一次，每次重建对象、再解一遍备注太亏，所以按版本号缓存一份。
-- 这里不收事件，作废由收挂牌事件的那几处调InvalidateActive：创建面板（挂牌变动、受限解除、数据锁解除）、申请人列表和最近玩友（挂牌变动）。
-- 存在文件局部里，不挂在类上：类表是每个CurrentActivity对象的__index，挂上去对象也能读到。
local activeRevision = 0
local active

function CurrentActivity:InvalidateActive()
    activeRevision = activeRevision + 1
end

function CurrentActivity:GetActive()
    if not C_LFGList.HasActiveEntryInfo() then
        active = nil
        return
    end

    if not active or active.entryRevision ~= activeRevision then
        active = CurrentActivity:FromSystem(C_LFGList.GetActiveEntryInfo())
        active.entryRevision = activeRevision
    end
    return active
end

-- 手里那份，不重建、不看版本：创建面板离开受限时拿它看是不是残缺版（hadSecret），再决定要不要作废。
function CurrentActivity:PeekActive()
    return active
end
