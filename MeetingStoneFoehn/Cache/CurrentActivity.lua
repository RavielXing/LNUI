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

function CurrentActivity:UpdateBySystem(info)
    info.activityID = info.activityIDs and info.activityIDs[1] or nil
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

function CurrentActivity:PeekActive()
    return active
end
