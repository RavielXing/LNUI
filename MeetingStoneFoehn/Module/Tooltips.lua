local pairs = pairs
local ipairs = ipairs
local type = type
local format = format

local C_Timer = C_Timer

BuildEnv(...)

local HIDDEN_TITLE_TEXT = rawget(_G, 'CENSORED_LFG_GROUP_NAME') or L['招募内容已隐藏']
local HIDDEN_COMMENT_TEXT = rawget(_G, 'CENSORED_LFG_COMMENT') or L['说明已被隐藏']

local tooltipRoles = {}
local tooltipRoleEntry = {}
local tooltipExtraRoles = {}

local function ClearTooltipCache()
    for k in pairs(tooltipRoles) do
        tooltipRoles[k] = nil
    end
    for k in pairs(tooltipRoleEntry) do
        tooltipRoleEntry[k] = nil
    end
    for i = #tooltipExtraRoles, 1, -1 do
        tooltipExtraRoles[i] = nil
    end
end

local FanList = Addon.FanList

local LEAVER_ICON = '|A:groupfinder-icon-leaver:12:12|a'
local LEAVER_MARK = ' ' .. LEAVER_ICON

local function HasLeaver(rows)
    for i = 1, (rows and #rows or 0) do
        local m = rows[i]
        if m and m.isLeaver then
            return true
        end
    end
    return false
end

local function HasListedMember(rows, needRole)
    for i = 1, (rows and #rows or 0) do
        local m = rows[i]
        if m and (not needRole or (m.class and m.role)) then
            return true
        end
    end
    return false
end

local function GetSpecNameBySpecID(specID)
    return select(2, GetSpecializationInfoByID(specID, UnitSex('player')))
end

local function HookTooltipHide(tooltip)
    if not tooltip or tooltip.__msHideHooked then return end
    tooltip.__msHideHooked = true
    tooltip:HookScript('OnHide', function(self)
        self.__msId = nil
        self.__msActivity = nil
    end)
end

local function IsShowingActivity(tooltip, activity)
    return tooltip.__msId == activity:GetID() and tooltip.__msActivity == activity
        and tooltip.__msRoster == activity:GetRosterVersion() and tooltip.__msRev == activity:GetRevision()
        and tooltip:IsShown()
end

local function GetLaonongFanNames(activity)
    return FanList.GetFanNamesText(activity)
end

local function MemberDisplayName(m)
    local name = m.name
    if issecretvalue(name) or type(name) ~= 'string' then
        return nil
    end
    local dash = name:find('-', 1, true)
    if dash then
        name = name:sub(1, dash - 1)
    end
    if name == '' then
        return nil
    end
    return name
end

local function LeaverNamesText(rows)
    local text
    for i = 1, (rows and #rows or 0) do
        local m = rows[i]
        local name = m and m.isLeaver and MemberDisplayName(m)
        if name then
            local color = RAID_CLASS_COLORS[m.class]
            if color then
                name = color:WrapTextInColorCode(name)
            end
            text = text and (text .. L['、'] .. name) or name
        end
    end
    return text
end

local MEMBER_NAME_ROLES = { 'TANK', 'HEALER', 'DAMAGER' }
local MEMBER_NAME_ROLE_FIXED = { TANK = true, HEALER = true, DAMAGER = true }

local LIST_BLOCK_MARK = ' |cffff2020×|r'

local function IsBlockedName(name)
    if type(name) ~= 'string' or issecretvalue(name) then
        return false
    end
    local key = Profile:BlockKey(name)
    if not key then
        return false
    end
    local _, withLeader, leaderOnly = Profile:GetBlockMaps()
    return leaderOnly[key] == true or withLeader[key] == true
end

local function ListNote(name)
    if type(name) ~= 'string' or issecretvalue(name) then
        return nil, false
    end
    if FollowList.IsFollowed(name) then
        local note = FollowList.GetNote(Profile:BlockKey(name))
        return note ~= '' and note or nil, true
    end
    if IsBlockedName(name) then
        local stored = Profile:BlockedNames(name)
        if stored then
            for n in pairs(stored) do
                local note = Profile:GetBlockNote(n)
                if note ~= '' then
                    return note, false
                end
            end
        end
    end
    return nil, false
end

local function AddMemberNameLine(tooltip, m, showLeaver)
    local text = '      ' .. (MemberDisplayName(m) or m.classLocalized or '?')
    if m.specLocalized then
        text = text .. '（' .. m.specLocalized .. '）'
    end
    local memberName = m.name
    if type(memberName) == 'string' and not issecretvalue(memberName) then
        if FollowList.IsFollowed(memberName) then
            text = text .. ' ' .. FollowList.MARK
        elseif IsBlockedName(memberName) then
            text = text .. LIST_BLOCK_MARK
        end
    end
    if showLeaver and m.isLeaver then
        text = text .. LEAVER_MARK
    end
    local color = RAID_CLASS_COLORS[m.class] or NORMAL_FONT_COLOR
    tooltip:AddLine(text, color.r, color.g, color.b)
end

local nameDrawnClass = {}
local nameDrawnSpec = {}

local function ClearDrawn(t)
    for k in pairs(t) do
        t[k] = nil
    end
end

local function AddRoleNameLines(tooltip, rows, role, showLeaver)
    ClearDrawn(nameDrawnClass)
    local count = 0
    for i = 1, #rows do
        local m = rows[i]
        if m and m.class and m.role == role then
            count = count + 1
        end
    end
    if count == 0 then
        return
    end
    tooltip:AddLine(format(L['%s（%d）：'], _G[role] or role, count))
    for i = 1, #rows do
        local m = rows[i]
        if m and m.class and m.role == role and not nameDrawnClass[m.class] then
            local class = m.class
            nameDrawnClass[class] = true
            ClearDrawn(nameDrawnSpec)
            for j = i, #rows do
                local n = rows[j]
                if n and n.class == class and n.role == role then
                    local spec = n.specLocalized or ''
                    if not nameDrawnSpec[spec] then
                        nameDrawnSpec[spec] = true
                        for k = j, #rows do
                            local x = rows[k]
                            if x and x.class == class and x.role == role and (x.specLocalized or '') == spec then
                                AddMemberNameLine(tooltip, x, showLeaver)
                            end
                        end
                    end
                end
            end
        end
    end
end

local function AddMemberNameLines(tooltip, rows, showLeaver)
    for i = 1, #MEMBER_NAME_ROLES do
        AddRoleNameLines(tooltip, rows, MEMBER_NAME_ROLES[i], showLeaver)
    end
    for i = 1, #rows do
        local m = rows[i]
        local role = m and m.class and m.role
        if role and not MEMBER_NAME_ROLE_FIXED[role] then
            local first = true
            for j = 1, i - 1 do
                local prev = rows[j]
                if prev and prev.class and prev.role == role then
                    first = false
                    break
                end
            end
            if first then
                AddRoleNameLines(tooltip, rows, role, showLeaver)
            end
        end
    end
end

local function AddRoleClassBlock(tooltip, role)
    local entries = tooltipRoles[role]
    if not entries then
        return
    end
    local count = 0
    for i = 1, #entries do
        count = count + entries[i].count
    end
    tooltip:AddLine(format(L['%s（%d）：'], _G[role] or role, count))
    for i = 1, #entries do
        local entry = entries[i]
        local text = '   '
        if entry.count > 1 then
            text = text .. entry.count .. ' '
        else
            text = text .. '   '
        end
        text = text .. entry.name
        if entry.spec then
            text = text .. '（' .. entry.spec .. '）'
        end
        if entry.leaver then
            text = text .. LEAVER_MARK
        end
        tooltip:AddLine(text, entry.color.r, entry.color.g, entry.color.b)
    end
end

local WAR_MODE_MARK = '|A:pvptalents-warmode-swords:14:14|a'

function MainPanel:OpenActivityTooltip(activity, tooltip)
    if not tooltip then
        tooltip = self.GameTooltip
        HookTooltipHide(tooltip)
        self:CancelTooltipHide()
        if IsShowingActivity(tooltip, activity) then
            return
        end
        tooltip.__msId = activity:GetID()
        tooltip.__msActivity = activity
        tooltip.__msRoster = activity:GetRosterVersion()
        tooltip.__msRev = activity:GetRevision()
        tooltip:SetOwner(self, 'ANCHOR_NONE')
        tooltip:SetPoint('TOPLEFT', self, 'TOPRIGHT', 1, -10)
    end
    tooltip:AddHeader(activity:GetName(), 1, 1, 1)

    local playstyle = GEMERALPLAYSTYLE[activity:GetGeneralPlaystyle()]
    if playstyle then
        tooltip:AddLine(playstyle, GREEN_FONT_COLOR.r, GREEN_FONT_COLOR.g, GREEN_FONT_COLOR.b, true)
    end

    if activity:IsTitleHidden() then
        tooltip:AddLine(HIDDEN_TITLE_TEXT, RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b, true)
        tooltip:AddLine(HIDDEN_COMMENT_TEXT, GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b, true)
    else
        local summary = activity:GetSummary()
        if not issecretvalue(summary) and summary and summary ~= '' then
            tooltip:AddLine(summary, 1, 1, 1, true)
        end

        local comment = activity:GetComment()
        if not issecretvalue(comment) and comment and comment ~= '' then
            tooltip:AddLine(comment, GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b, true)
        end
    end

    if activity:ShowsWarMode() then
        tooltip:AddLine(WAR_MODE_MARK .. ' ' .. PVP_LABEL_WAR_MODE, RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b)
    end
    if activity:IsAutoAccept() then
        tooltip:AddLine(LFG_LIST_TOOLTIP_AUTO_ACCEPT, LIGHTBLUE_FONT_COLOR.r, LIGHTBLUE_FONT_COLOR.g, LIGHTBLUE_FONT_COLOR.b)
    end

    tooltip:AddSepatator()

    if activity:GetLeader() then
        local leaderText = activity:GetLeaderText()
        if FollowList.IsFollowed(activity:GetLeader()) then
            leaderText = leaderText .. ' ' .. FollowList.MARK
        end
        tooltip:AddLine(format(LFG_LIST_TOOLTIP_LEADER, leaderText))
        local note = ListNote(activity:GetLeader())
        if note then
            tooltip:AddLine(format(L['名单备注：%s'], note),
                GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b, true)
        end

        local pvpRating = activity:GetLeaderPvpRating()
        if issecretvalue(pvpRating) then pvpRating = 0 end
        if pvpRating > 0 then
            tooltip:AddLine(format(L['队长PvP 等级：|cffffffff%s|r'], pvpRating))
        end

        local score = activity:GetLeaderScore() or 0
        if activity:IsMythicPlusActivity() or score > 0 then
            local color = GetDungeonScoreRarityHex(score)
            tooltip:AddLine(format(L['队长大秘评分：%s'], WrapTextInColorCode(score, color)))
            local info = activity:GetLeaderScoreInfo()
            if info and info.mapScore and info.mapScore > 0 then
                local color = GetSpecificDungeonOverallScoreRarityHex(info.mapScore)
                local levelText = format(info.finishedSuccess and L['|cff00ff00%d层|r'] or L['|cff7f7f7f%d层|r'],
                    info.bestRunLevel or 0)
                tooltip:AddLine(format(L['队长当前副本: %s / %s'], WrapTextInColorCode(info.mapScore, color), levelText))
            else
                tooltip:AddLine(format(L['队长当前副本: |cff7f7f7f 无信息|r']))
            end
        end
        tooltip:AddSepatator()
    end

    local requiredScore = activity:GetMythicPlusRating() or 0
    if requiredScore > 0 then
        tooltip:AddLine(format(GROUP_FINDER_MYTHIC_RATING_REQ_TOOLTIP, requiredScore))
    end
    if activity:GetItemLevel() > 0 then
        tooltip:AddLine(format(LFG_LIST_TOOLTIP_ILVL, activity:GetItemLevel()))
    end
    if activity:IsUseHonorLevel() and activity:GetHonorLevel() > 0 then
        tooltip:AddLine(format(LFG_LIST_TOOLTIP_HONOR_LEVEL, activity:GetHonorLevel()))
    end
    if activity:GetVoiceChat() then
        tooltip:AddLine(format(L['语音聊天：|cffffffff%s|r'], activity:GetVoiceChat()), nil, nil, nil, true)
    end
    if activity:GetAge() > 0 then
        tooltip:AddLine(string.format(LFG_LIST_TOOLTIP_AGE, SecondsToTime(activity:GetAge(), false, false, 1, false)))
    end

    local numMembers = activity:GetNumMembers()
    if numMembers and numMembers > 0 then
        tooltip:AddLine(format(L['成员：%s'], '|cffffffff' .. numMembers .. '|r'))
    end

    local category = activity:GetCategoryID()
    local showName = false
    if category == 2 then
        showName = Profile:GetMemberNameInTooltipDungeon()
    elseif category == 3 then
        showName = Profile:GetMemberNameInTooltipRaid()
    end
    local showLeaver = category == 2
    local rows = FanList.GetMembers(activity)
    if activity:GetDisplayType() == Enum.LFGListDisplayType.ClassEnumerate then
        if HasListedMember(rows) then
            tooltip:AddSepatator()
        end
        for i = 1, (rows and #rows or 0) do
            local m = rows[i]
            if m then
                local classColor = RAID_CLASS_COLORS[m.class] or NORMAL_FONT_COLOR
                tooltip:AddLine(string.format(LFG_LIST_TOOLTIP_CLASS_ROLE,
                    showName and MemberDisplayName(m) or m.classLocalized,
                    m.specLocalized or _G[m.role] or UNKNOWN) .. (showLeaver and m.isLeaver and LEAVER_MARK or ''),
                    classColor.r, classColor.g, classColor.b)
            end
        end
    else
        if showName then
            if HasListedMember(rows, true) then
                tooltip:AddSepatator()
                AddMemberNameLines(tooltip, rows, showLeaver)
            end
        else
            ClearTooltipCache()
            for i = 1, (rows and #rows or 0) do
                local m = rows[i]
                if m and m.class and m.role then
                    local entries = tooltipRoles[m.role]
                    if not entries then
                        entries = {}
                        tooltipRoles[m.role] = entries
                        if not MEMBER_NAME_ROLE_FIXED[m.role] then
                            tooltipExtraRoles[#tooltipExtraRoles + 1] = m.role
                        end
                    end
                    local leaver = showLeaver and m.isLeaver
                    local key = m.role .. '|' .. m.class .. '|' .. (m.specLocalized or '') .. (leaver and '|leaver' or '')
                    local entry = tooltipRoleEntry[key]
                    if entry then
                        entry.count = entry.count + 1
                    else
                        entry = {
                            class = m.class,
                            count = 1,
                            name = m.classLocalized or '?',
                            spec = m.specLocalized,
                            leaver = leaver,
                            color = RAID_CLASS_COLORS[m.class] or NORMAL_FONT_COLOR,
                        }
                        tooltipRoleEntry[key] = entry
                        local pos = #entries + 1
                        for j = #entries, 1, -1 do
                            if entries[j].class == m.class then
                                pos = j + 1
                                break
                            end
                        end
                        table.insert(entries, pos, entry)
                    end
                end
            end

            if next(tooltipRoles) then
                tooltip:AddSepatator()
            end
            for i = 1, #MEMBER_NAME_ROLES do
                AddRoleClassBlock(tooltip, MEMBER_NAME_ROLES[i])
            end
            for i = 1, #tooltipExtraRoles do
                AddRoleClassBlock(tooltip, tooltipExtraRoles[i])
            end
        end
    end

    if activity:IsAnyFriend() and activity:GetNumMembers() ~= 0 then
        tooltip:AddSepatator()
        tooltip:AddLine(LFG_LIST_TOOLTIP_FRIENDS_IN_GROUP)
        local bNetFriends, charFriends, guildMates = C_LFGList.GetSearchResultFriends(activity:GetID())
        local friendText = ''
        if type(bNetFriends) == 'table' and type(charFriends) == 'table'
            and type(guildMates) == 'table' then
            friendText = LFGListSearchEntryUtil_GetFriendList(activity:GetID()) or ''
        end
        local leader = activity:GetLeader()
        local leaderShort = activity:GetLeaderShort()
        if leader and leaderShort and not friendText:find(leaderShort, 1, true)
            and IsFriendOfLeader(leader) then
            friendText = friendText ~= '' and (friendText .. ', ' .. leaderShort) or leaderShort
        end
        tooltip:AddLine(friendText, 1, 1, 1, true)
    end

    local laonongText = GetLaonongFanNames(activity)
    if laonongText then
        tooltip:AddSepatator()
        tooltip:AddLine(L['|TInterface/AddOns/!!!163UI!!!/Textures/UI2-icon.blp:20:20:0:0|t |cff19CCF9老农粉丝：|r'] .. laonongText,
            1, 0.82, 0, true)
    end

    local completedEncounters = C_LFGList.GetSearchResultEncounterInfo(activity:GetID())
    if completedEncounters and #completedEncounters > 0 then
        tooltip:AddSepatator()
        tooltip:AddLine(LFG_LIST_BOSSES_DEFEATED)
        for i = 1, #completedEncounters do
            tooltip:AddLine(completedEncounters[i], RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b)
        end
    end

    if activity:IsDelisted() then
        tooltip:AddSepatator()
        tooltip:AddLine(LFG_LIST_ENTRY_DELISTED, RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b, true)
    end

    if showLeaver and HasLeaver(rows) then
        tooltip:AddSepatator()
        local names = LeaverNamesText(rows)
        tooltip:AddLine(names and format(L['逃兵：%s'], names) or MYTHIC_PLUS_DESERTER_GROUP_WARNING,
            RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b, true)
    end

    tooltip:Show()
end

local FACTION_STRINGS = { [0] = '|cff00ff00' .. FACTION_HORDE .. '|r', [1] = '|cff00ff00' .. FACTION_ALLIANCE .. '|r' }

function MainPanel:OpenApplicantTooltip(applicant)
    local GameTooltip = self.GameTooltip
    self:CancelTooltipHide()
    GameTooltip.__msId = nil
    local name = applicant:GetName()
    local class = applicant:GetClass()
    local level = applicant:GetLevel()
    local localizedClass = applicant:GetLocalizedClass()
    local itemLevel = applicant:GetItemLevel()
    local comment = applicant:GetMsg()
    local useHonorLevel = applicant:IsUseHonorLevel()
    local specId = applicant:GetSpecID()

    GameTooltip:SetOwner(self, 'ANCHOR_NONE')
    GameTooltip:SetPoint('TOPLEFT', self, 'TOPRIGHT', 0, 0)

    if issecretvalue(name) then name = '?' end
    if issecretvalue(class) then class = nil end
    if issecretvalue(specId) then specId = nil end
    if name then
        local classTextColor = class and RAID_CLASS_COLORS[class] or NORMAL_FONT_COLOR
        GameTooltip:AddHeader(name, classTextColor.r, classTextColor.g, classTextColor.b)
        local classSpecializationName = localizedClass
        if specId then
            local specName = GetSpecNameBySpecID(specId)
            if specName then
                classSpecializationName = CLUB_FINDER_LOOKING_FOR_CLASS_SPEC:format(specName, classSpecializationName)
            end
        end
        GameTooltip:AddLine(string.format(UNIT_TYPE_LEVEL_TEMPLATE, level, classSpecializationName), 1, 1, 1)
    else
        GameTooltip:AddHeader(UnitName('none'), NORMAL_FONT_COLOR.r, NORMAL_FONT_COLOR.g, NORMAL_FONT_COLOR.b)
    end
    local listNote, followed = ListNote(name)
    if followed then
        local line = FollowList.MARK
        if listNote then
            line = line .. ' ' .. format(L['名单备注：%s'], listNote)
        end
        GameTooltip:AddLine(line, GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b)
    elseif IsBlockedName(name) then
        local line = L['在你的屏蔽名单里']
        if listNote then
            line = line .. ' ' .. format(L['名单备注：%s'], listNote)
        end
        GameTooltip:AddLine(line, RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b)
    end
    GameTooltip:AddLine(string.format(LFG_LIST_ITEM_LEVEL_CURRENT, itemLevel), 1, 1, 1)
    if useHonorLevel then
        GameTooltip:AddLine(string.format(LFG_LIST_HONOR_LEVEL_CURRENT_PVP, applicant:GetHonorLevel()), 1, 1, 1)
    end
    if applicant:IsLeaverShown() then
        GameTooltip:AddLine(LEAVER_ICON .. ' ' .. MYTHIC_PLUS_DESERTER, RED_FONT_COLOR.r, RED_FONT_COLOR.g, RED_FONT_COLOR.b)
    end

    if U1AddDonatorTitle then
        U1AddDonatorTitle(GameTooltip, name)
    end

    local score = applicant:GetDungeonScore() or 0
    if applicant:IsMythicPlusActivity() or score > 0 then
        local color = GetDungeonScoreRarityHex(score)
        GameTooltip:AddLine(format(L['大秘评分：%s'], WrapTextInColorCode(score, color)))
        local info = applicant:GetBestDungeonScore()
        if type(info) ~= 'table' or issecrettable(info) then info = nil end
        local mapScore = info and info.mapScore
        if issecretvalue(mapScore) or type(mapScore) ~= 'number' then mapScore = 0 end
        local finishedSuccess = info and info.finishedSuccess
        if issecretvalue(finishedSuccess) then finishedSuccess = false end
        local bestRunLevel = info and info.bestRunLevel
        if issecretvalue(bestRunLevel) or type(bestRunLevel) ~= 'number' then bestRunLevel = 0 end
        if mapScore > 0 then
            local color = GetSpecificDungeonOverallScoreRarityHex(mapScore)
            local levelText = format(finishedSuccess and L['|cff00ff00%d层|r'] or L['|cff7f7f7f%d层|r'], bestRunLevel)
            GameTooltip:AddLine(format(L['当前副本: %s / %s'], WrapTextInColorCode(mapScore, color), levelText))
        else
            GameTooltip:AddLine(format(L['当前副本: |cff7f7f7f 无信息|r']))
        end
    end

    if comment and comment ~= '' then
        GameTooltip:AddLine(' ')
        GameTooltip:AddLine(comment, GREEN_FONT_COLOR.r, GREEN_FONT_COLOR.g, GREEN_FONT_COLOR.b, true)
    end

    GameTooltip:Show()
end

local TOOLTIP_HIDE_DELAY = 0.1

function MainPanel:CancelTooltipHide()
    self.tooltipHideSerial = (self.tooltipHideSerial or 0) + 1
end

function MainPanel:CloseTooltip()
    self:CancelTooltipHide()
    local serial = self.tooltipHideSerial
    C_Timer.After(TOOLTIP_HIDE_DELAY, function()
        if self.tooltipHideSerial ~= serial then
            return
        end
        self.GameTooltip:Hide()
        self.GameTooltip.__msId = nil
    end)
end

local TOOLTIP_ENTER_DELAY = 0.05

function MainPanel:CancelActivityTooltipQueue()
    self.tooltipQueueSerial = (self.tooltipQueueSerial or 0) + 1
    self.tooltipQueueActivity, self.tooltipQueueRow = nil, nil
end

function MainPanel:QueueActivityTooltip(row, activity)
    local leaverCell = self.leaverTooltipCell
    if leaverCell and leaverCell:GetParent() == row then
        return
    end
    if IsShowingActivity(self.GameTooltip, activity) then
        self:CancelTooltipHide()
        self:CancelActivityTooltipQueue()
        return
    end
    if self.tooltipQueueActivity == activity and self.tooltipQueueRow == row then
        return
    end
    self:CancelActivityTooltipQueue()
    local serial = self.tooltipQueueSerial
    self.tooltipQueueActivity, self.tooltipQueueRow = activity, row
    C_Timer.After(TOOLTIP_ENTER_DELAY, function()
        if self.tooltipQueueSerial ~= serial then
            return
        end
        self.tooltipQueueActivity, self.tooltipQueueRow = nil, nil
        if not row.isEntered or not row:IsVisible() then
            return
        end
        self:OpenActivityTooltip(activity)
    end)
end

function MainPanel:OpenRecentPlayerTooltip(player)
    local manager = player:GetManager()
    local tooltip = self.GameTooltip
    self:CancelTooltipHide()
    tooltip.__msId = nil
    tooltip:SetOwner(self, 'ANCHOR_NONE')
    tooltip:SetPoint('TOPLEFT', self, 'TOPRIGHT', 1, -10)

    tooltip:SetText(manager:GetName())
    tooltip:AddLine(player:GetNameText())
    tooltip:AddLine(player:GetNotes(), 1, 1, 1, true)
    tooltip:Show()
end
