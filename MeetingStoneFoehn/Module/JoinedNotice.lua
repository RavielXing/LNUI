BuildEnv(...)

JoinedNotice = {}

local function Readable(v)
    if issecretvalue(v) or type(v) ~= 'string' or v == '' then
        return nil
    end
    return v
end

function JoinedNotice.Format(searchResultID, groupName)
    local activityName, leader
    local info = not issecretvalue(searchResultID) and type(searchResultID) == 'number'
        and C_LFGList.GetSearchResultInfo(searchResultID)
    if type(info) == 'table' and not issecretvalue(info) and not issecrettable(info) then
        local ids = info.activityIDs
        if type(ids) == 'table' and not issecrettable(ids) and not issecretvalue(ids[1]) and type(ids[1]) == 'number' then
            local isWarMode = info.isWarMode
            if issecretvalue(isWarMode) then
                isWarMode = nil
            end
            activityName = Readable(C_LFGList.GetActivityFullName(ids[1], nil, isWarMode))
        end
        leader = Readable(info.leaderName)
    end
    local title = Readable(groupName)

    local text = activityName and format(L['已进组：%s'], activityName) or L['已进组']
    if leader then
        text = text .. '  ' .. format(LFG_LIST_TOOLTIP_LEADER, leader)
    end
    if title then
        text = text .. '  ' .. format(L['标题：%s'], title)
    end
    return text
end

local frame = CreateFrame('Frame')
frame:RegisterEvent('LFG_LIST_JOINED_GROUP')
frame:SetScript('OnEvent', function(_, _, searchResultID, groupName)
    if Profile:GetExtra('JOINED_NOTICE') ~= true then
        return
    end
    System:Log(JoinedNotice.Format(searchResultID, groupName))
end)
JoinedNotice.frame = frame
