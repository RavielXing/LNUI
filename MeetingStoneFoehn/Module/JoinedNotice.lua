BuildEnv(...)

-- 从预创建队伍进了组，在本机聊天框记一行：哪个活动、队长是谁、队伍标题。
-- 开了“自动进组”时暴雪那个“你已经加入了一支队伍”的框会被自动点掉（AutoJoin.lua），同时申请了好几支就不知道进的是哪支。
-- 只走System:Log在本机聊天框打印，不发插件通讯、不发聊天消息。设置页“进组提示”关掉就不打（JOINED_NOTICE，默认开）。
JoinedNotice = {}

-- 只要读得到、不是空串的字符串；secret（聊天锁、受限场景）当读不到。
local function Readable(v)
    if issecretvalue(v) or type(v) ~= 'string' or v == '' then
        return nil
    end
    return v
end

-- 拼那一行。活动名和队长从搜索结果里现读（暴雪的“已加入”框也是这时候读，LFGListInviteDialog_Show）；
-- 标题用事件给的groupName：它是给聊天框用的令牌串（kstringLfgListChat），聊天框认得、显示得出字。
-- 哪样读不到就不写哪样；组名读不到时只剩活动名，活动名也读不到就只说“已进组”。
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

    local text = activityName and format(L['已进组:%s'], activityName) or L['已进组']
    if leader then
        text = text .. '  ' .. format(NarrowColon(LFG_LIST_TOOLTIP_LEADER), leader)
    end
    if title then
        text = text .. '  ' .. format(L['标题:%s'], title)
    end
    return text
end

local frame = CreateFrame('Frame')
frame:RegisterEvent('LFG_LIST_JOINED_GROUP')
frame:SetScript('OnEvent', function(_, _, searchResultID, groupName)
    -- 每次现读，设置页改了不用重载。
    if Profile:GetExtra('JOINED_NOTICE') ~= true then
        return
    end
    System:Log(JoinedNotice.Format(searchResultID, groupName))
end)
JoinedNotice.frame = frame
