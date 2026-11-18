BuildEnv(...)

ApplicantPanel = Addon:NewModule(CreateFrame('Frame', nil, ManagerPanel), 'ApplicantPanel', 'AceEvent-3.0', 'AceTimer-3.0',
    'AceBucket-3.0')

local function IsFanApplicant(applicant)
    if not Addon.FanList.Enabled() then
        return false
    end
    local playerName = applicant:GetName()
    return not issecretvalue(playerName) and Addon.FanList.IsFan(playerName)
end

local function IsBlockedApplicant(applicant)
    local name = applicant:GetName()
    if issecretvalue(name) then
        return false
    end
    local key = Profile:BlockKey(name)
    if not key then
        return false
    end
    local _, withLeader, leaderOnly = Profile:GetBlockMaps()
    return leaderOnly[key] == true or withLeader[key] == true
end

local function IsFanRowApplicant(applicant)
    if not applicant or IsBlockedApplicant(applicant) then
        return false
    end
    return IsFanApplicant(applicant)
end

local function _PartySortHandler(applicant)
    local numMembers = applicant:GetNumMembers()
    if issecretvalue(numMembers) then numMembers = 1 end
    return numMembers > 1 and format('%08x', applicant:GetID()) or nil
end

local LEAVER_MARK = '|A:groupfinder-icon-leaver:14:14|a '

local APPLICANT_LIST_HEADER = {
    {
        key = 'Icon',
        text = '@',
        style = 'ICON:20:20',
        width = 28,
        enableMouse = true,
        iconHandler = function(applicant)
            if IsBlockedApplicant(applicant) then
                return [[Interface\DialogFrame\UI-Dialog-Icon-AlertNew]], 0, 1, 0, 1
            end
            local rel = applicant:GetRelationship()
            if issecretvalue(rel) then rel = nil end
            if rel then
                return [[Interface\AddOns\MeetingStoneFoehn\Media\Icons]], 0, 0.125, 0, 1
            end
            if IsFanApplicant(applicant) then
                return [[Interface\AddOns\MeetingStoneFoehn\Media\laonong]], 0, 1, 0, 1
            end
        end
    },
    {
        key = 'Name',
        text = L['角色名'],
        width = 123,
        style = 'LEFT',
        showHandler = function(applicant)
            local result = applicant:GetResult()
            if issecretvalue(result) then result = false end
            local class = applicant:GetClass()
            if issecretvalue(class) then class = "WARRIOR" end
            local color = result and RAID_CLASS_COLORS[class] or GRAY_FONT_COLOR
            local name = applicant:GetShortName()
            if name and applicant:IsLeaverShown() then
                name = LEAVER_MARK .. name
            end
            return name, color.r, color.g, color.b
        end
    },
    {
        key = 'Role',
        text = L['职责'],
        width = 38,
        class = Addon:GetClass('RoleItem'),
        formatHandler = function(grid, applicant)
            grid:SetMember(applicant)
        end,
        sortHandler = function(applicant)
            local roleID = applicant:GetRoleID()
            if issecretvalue(roleID) then roleID = nil end
            return _PartySortHandler(applicant) or roleID or ''
        end
    },
    {
        key = 'Class',
        text = L['职业'],
        width = 38,
        style = 'ICON:18:18',
        iconHandler = function(applicant)
            local flagCheckShowSpecIcon = Profile:GetShowSpecIco()
            local class = applicant:GetClass()
            if issecretvalue(class) then class = "WARRIOR" end
            if type(class) ~= 'string' then
                return nil
            end
            local icon = "Interface/AddOns/MeetingStoneFoehn/Media/ClassIcon/" .. string.lower(class) .. "_flatborder2"

            local specID = applicant:GetSpecID()
            if issecretvalue(specID) then specID = nil end

            if specID and flagCheckShowSpecIcon then
                icon = "Interface/AddOns/MeetingStoneFoehn/Media/SpellIcon/circular_" .. string.lower(specID)
            end
            return icon
        end,
        sortHandler = function(applicant)
            local class = applicant:GetClass()
            if issecretvalue(class) then class = "" end
            return _PartySortHandler(applicant) or class
        end
    },
    {
        key = 'FactionGroup',
        text = L['阵营'],
        width = 40,
        style = 'ICON:18:18',		
        iconHandler = function(applicant)
            local factionIndex = applicant:GetFactionIndex()
            if issecretvalue(factionIndex) then factionIndex = 1 end
            if factionIndex == 0 then
                return "|TInterface/FriendsFrame/PlusManz-horde:18:18:0:0|t"
            else
                return "|TInterface/FriendsFrame/PlusManz-alliance:18:18:0:0|t"
            end
        end,
        sortHandler = function(applicant)
            local factionIndex = applicant:GetFactionIndex()
            if issecretvalue(factionIndex) then factionIndex = 0 end
            return _PartySortHandler(applicant) or tostring(factionIndex)
        end
    },
    {
        key = 'Level',
        text = L['等级或分数'],
        width = 40 + 50 + 50,
        showHandler = function(applicant)
            local score = applicant:GetDungeonScore()
            if issecretvalue(score) then score = 0 end
            local isMythicPlus = applicant:IsMythicPlusActivity()
            if issecretvalue(isMythicPlus) then isMythicPlus = false end

            if isMythicPlus or score > 0 then
                local result = applicant:GetResult()
                if issecretvalue(result) then result = false end

                if result and score > 0 then
                    local colorAll = GetDungeonScoreRarityHex(score)
                    local scoreText
                    local info = applicant:GetBestDungeonScore()

                    local mapScore = info and info.mapScore
                    if issecretvalue(mapScore) then mapScore = 0 end
                    local finishedSuccess = info and info.finishedSuccess
                    if issecretvalue(finishedSuccess) then finishedSuccess = false end
                    local bestRunLevel = info and info.bestRunLevel
                    if issecretvalue(bestRunLevel) then bestRunLevel = 0 end

                    if info and mapScore > 0 then
                        local color = GetSpecificDungeonOverallScoreRarityHex(mapScore)
                        local levelText = format(finishedSuccess and L["|cff00ff00%d层|r"] or L["|cff7f7f7f%d层|r"], bestRunLevel or 0)
                        scoreText = format("%s / %s / %s ", WrapTextInColorCode(score, colorAll), WrapTextInColorCode(mapScore, color), WrapTextInColorCode(levelText, color))
                    else
                        scoreText = format("%s / %s", WrapTextInColorCode(score, colorAll), L["|cff7f7f7f无|r"])
                    end
                    return scoreText
                else
                    return NONE, GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b
                end
            end
          
            local pvPRating = applicant:GetPvPRating()
            if issecretvalue(pvPRating) then pvPRating = nil end
            return pvPRating or '-'
        end,
        sortHandler = function(applicant)
            local score = applicant:GetDungeonScore()
            if issecretvalue(score) then score = 0 end
            local pvPRating = applicant:GetPvPRating()
            if issecretvalue(pvPRating) or type(pvPRating) ~= 'number' then pvPRating = 0 end
            local isMythicPlus = applicant:IsMythicPlusActivity()
            if issecretvalue(isMythicPlus) then isMythicPlus = false end

            if isMythicPlus or score > 0 then
                return _PartySortHandler(applicant) or format('%06d', max(0, 99999 - floor(score)))
            else
                return _PartySortHandler(applicant) or format('%06d', max(0, 99999 - floor(pvPRating)))
            end
        end
    },
    {
        key = 'ItemLevel',
        text = L['装等'],
        width = 52,
        showHandler = function(applicant)
            local result = applicant:GetResult()
            if issecretvalue(result) then result = false end
            local itemLevel = applicant:GetItemLevel()
            if issecretvalue(itemLevel) then itemLevel = 0 end

            if result then
                return itemLevel
            else
                return itemLevel, GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b
            end
        end,
        sortHandler = function(applicant)
            local itemLevel = applicant:GetItemLevel()
            if issecretvalue(itemLevel) then itemLevel = 0 end
            return _PartySortHandler(applicant) or tostring(9999 - itemLevel)
        end
    },
    {
        key = 'Msg',
        text = L['描述'],
        width = 243,
        style = 'LEFT',
        showHandler = function(applicant)
            local result = applicant:GetResult()
            if issecretvalue(result) then result = false end
            if result then
                return applicant:GetMsg()
            else
                return applicant:GetMsg(), GRAY_FONT_COLOR.r, GRAY_FONT_COLOR.g, GRAY_FONT_COLOR.b
            end
        end,
    },
    {
        key = 'Option',
        text = L['操作'],
        width = 130,
        class = Addon:GetClass('OperationGrid'),
        formatHandler = function(grid, applicant)
            local activity = CurrentActivity:GetActive()
            if not activity then
                return
            end
            grid:SetMember(applicant, activity:GetActivityID())
        end
    }
}

function ApplicantPanel:OnInitialize()
    self:SetPoint('TOPRIGHT')
    self:SetPoint('BOTTOMRIGHT')
    self:SetPoint('TOPLEFT', CreatePanel, 'TOPRIGHT', 8, 0)

    local ApplicantList = UI:GetClass('DataGridView'):New(self) do
        ApplicantList:SetAllPoints(true)
        ApplicantList:InitHeader(APPLICANT_LIST_HEADER, 'CENTER')
        ApplicantList:SetItemHeight(32)
        ApplicantList:SetItemClass(Addon:GetClass('ApplicantItem'))
        ApplicantList:SetItemSpacing(0)
        ApplicantList:SetHeaderPoint('BOTTOMLEFT', ApplicantList, 'TOPLEFT', -2, 2)
        ApplicantList:SetGroupHandle(function(applicant)
            return applicant:GetID()
        end)
        ApplicantList:SetCallback('OnRoleClick', function(_, _, applicant, role)
            if not CanManageApplicants() then
                return
            end
            C_LFGList.SetApplicantMemberRole(applicant:GetID(), applicant:GetIndex(), role)
        end)
        ApplicantList:SetCallback('OnInviteClick', function(_, grid, applicant)
            if not CanManageApplicants() then
                return
            end
            if self:Invite(applicant:GetID(), applicant:GetNumMembers()) then
                grid.Option:SetSpinner(true)
            end
        end)
        ApplicantList:SetCallback('OnDeclineClick', function(_, grid, applicant)
            if not CanManageApplicants() then
                return
            end
            self:Decline(applicant:GetID(), applicant:GetStatus())
            grid.Option:SetSpinner(true)
        end)
        ApplicantList:SetCallback('OnItemEnter', function(_, _, applicant)
            MainPanel:OpenApplicantTooltip(applicant)
        end)
        ApplicantList:SetCallback('OnItemLeave', function()
            MainPanel:CloseTooltip()
        end)
        ApplicantList:SetCallback('OnGridEnter_Icon', function(_, button, applicant)
            if IsBlockedApplicant(applicant) then
                GameTooltip:SetOwner(button.Icon, 'ANCHOR_RIGHT')
                GameTooltip:SetText(L['在你的屏蔽名单里'], 1, 0.82, 0)
                GameTooltip:Show()
                return
            end
            local rel = applicant:GetRelationship()
            if issecretvalue(rel) then rel = nil end
            if rel then return end
            if IsFanApplicant(applicant) then
                GameTooltip:SetOwner(button.Icon, 'ANCHOR_RIGHT')
                GameTooltip:SetText(L['老农粉丝'], 1, 0.82, 0)
                GameTooltip:Show()
            end
        end)
        ApplicantList:SetCallback('OnGridLeave_Icon', GameTooltip_Hide)
        ApplicantList:SetCallback('OnItemMenu', function(_, button, applicant)
            self:ToggleEventMenu(button, applicant)
        end)
        ApplicantList:SetCallback('OnItemGrouped', function(_, button, _, _, endButton, startButton)
            if startButton and startButton ~= button then
                button:SetBlockRange(nil)
            else
                button:SetBlockRange(endButton or button)
            end
        end)
    end

    self.ApplicantList = ApplicantList

    local function InstallApplicantMarquee()
        local origFormatted = ApplicantList:GetCallback('OnItemFormatted')
        ApplicantList:SetCallback('OnItemFormatted', function(view, row, applicant)
            if origFormatted then
                origFormatted(view, row, applicant)
            end
            local marquee = Addon.LaonongMarquee
            if marquee then
                marquee.Apply(row, IsFanRowApplicant(applicant))
            end
        end)
    end
    if Addon.FanList then
        Addon.FanList.OnEnabled(InstallApplicantMarquee)
    end

    self.applicantList = {}
    self.buildList = {}
    self.dirtyApplicants = {}
    self.allDirty = true
    self.shownApplicants = {}
    self.listMembers = {}

    self:RegisterBucketEvent('LFG_LIST_APPLICANT_UPDATED', 0.2, 'LFG_LIST_APPLICANT_UPDATED_BUCKET')
    self:RegisterEvent('LFG_LIST_APPLICANT_LIST_UPDATED')
    self:RegisterEvent('LFG_LIST_ACTIVE_ENTRY_UPDATE', function()
        if not C_LFGList.HasActiveEntryInfo() then
            self:ClearNewPendingIfIdle()
        end
        self:MarkAllApplicantsDirty()
        self:UpdateApplicantsList()
    end)
    self:RegisterMessage('MEETINGSTONE_RESTRICTION_CHANGED', function(_, restricted)
        if not restricted then
            self.dataLockTouched = nil
            self:MarkAllApplicantsDirty()
            self:UpdateApplicantsList()
            self:SendMessage('MEETINGSTONE_APPLICANTS_SETTLED')
        end
    end)
    self:RegisterMessage('MEETINGSTONE_LFG_DATALOCK_RELEASED', function()
        if not self.dataLockTouched then
            return
        end
        self.dataLockTouched = nil
        self:MarkAllApplicantsDirty()
        self:UpdateApplicantsList()
        self:SendMessage('MEETINGSTONE_APPLICANTS_SETTLED')
    end)
    self:RegisterMessage('MEETINGSTONE_APPLICANT_FILTER_CHANGED', function()
        self:UpdateApplicantsList()
        self:SendMessage('MEETINGSTONE_APPLICANTS_SETTLED')
    end)
    self:RegisterMessage('MEETINGSTONE_BLOCK_CHANGED', function()
        self.ApplicantList:Refresh()
    end)
    self:RegisterMessage('MEETINGSTONE_PERMISSION_UPDATE', function()
        local canManage = CanManageApplicants() and true or false
        if canManage ~= self.canManage then
            self.canManage = canManage
            self.ApplicantList:Refresh()
        end
    end)

    self:SetScript('OnShow', self.OnShow)
end

local readOnlyObjects = setmetatable({}, { __mode = 'v' })

local function ForgetReadOnly(id)
    if id == nil then
        wipe(readOnlyObjects)
        return
    end
    for j = 1, MAX_RAID_MEMBERS do
        readOnlyObjects[id * 1000 + j] = nil
    end
end

local function GetReadOnly(id, j, info, activityID, isMythicPlusActivity)
    local key = id * 1000 + j
    local applicant = readOnlyObjects[key]
    if Applicant.CanReuse(applicant, info) and applicant:GetActivityID() == activityID
        and applicant:IsMythicPlusActivity() == isMythicPlusActivity then
        return applicant
    end
    applicant = Applicant:New(id, j, activityID, isMythicPlusActivity, info)
    readOnlyObjects[key] = applicant
    return applicant
end

function ApplicantPanel:MarkAllApplicantsDirty()
    self.allDirty = true
    wipe(self.dirtyApplicants)
    ForgetReadOnly()
end

function ApplicantPanel:IsListStale(id)
    return self.allDirty == true or self.dirtyApplicants[id] == true
end

function ApplicantPanel:LFG_LIST_APPLICANT_UPDATED_BUCKET(ids)
    if type(ids) == 'table' then
        for id in pairs(ids) do
            self.dirtyApplicants[id] = true
            ForgetReadOnly(id)
        end
    else
        self.allDirty = true
        ForgetReadOnly()
    end
    self:UpdateApplicantsList()
    self:ClearNewPendingIfIdle()
end

function ApplicantPanel:LFG_LIST_APPLICANT_LIST_UPDATED(_, hasNewPending, hasNewPendingWithData)
    if hasNewPending and hasNewPendingWithData and CanManageApplicants() then
        self.hasNewPending = true
        if Profile:GetSetting("sound") then
            PlaySound(SOUNDKIT and SOUNDKIT.UI_GROUP_FINDER_RECEIVE_APPLICATION or 47615, "Master", false)
        end
    else
        self:ClearNewPendingIfIdle(true)
    end
    self:UpdateApplicantsList()
    self:SendMessage('MEETINGSTONE_NEW_APPLICANT_STATUS_UPDATE')
    self:SendMessage('MEETINGSTONE_APPLICANTS_SETTLED')
end

function ApplicantPanel:OnShow()
    self:ClearNewPending()
    if self.rebuildOnShow then
        self:MarkAllApplicantsDirty()
        self:UpdateApplicantsList()
    end
end

function ApplicantPanel:HasNewPending()
    return self.hasNewPending
end

function ApplicantPanel:ClearNewPending()
    self.hasNewPending = false
    self:SendMessage('MEETINGSTONE_NEW_APPLICANT_STATUS_UPDATE')
end

function ApplicantPanel:ClearNewPendingIfIdle(quiet)
    if not self.hasNewPending then
        return
    end
    local numActive = select(2, C_LFGList.GetNumApplicants())
    if issecretvalue(numActive) or numActive ~= 0 then
        return
    end
    self.hasNewPending = false
    if not quiet then
        self:SendMessage('MEETINGSTONE_NEW_APPLICANT_STATUS_UPDATE')
    end
end

local function _SortApplicants(applicant1, applicant2)
    local new1 = applicant1:IsNew()
    local new2 = applicant2:IsNew()
    if issecretvalue(new1) then new1 = false end
    if issecretvalue(new2) then new2 = false end

    if new1 ~= new2 then
        return new2
    end

    local order1 = applicant1:GetOrderID()
    local order2 = applicant2:GetOrderID()
    if issecretvalue(order1) then order1 = 0 end
    if issecretvalue(order2) then order2 = 0 end
    if order1 ~= order2 then
        return order1 < order2
    end
    local id1, id2 = applicant1:GetID(), applicant2:GetID()
    if id1 ~= id2 then
        return id1 < id2
    end
    return applicant1:GetIndex() < applicant2:GetIndex()
end
  
local function SafeValue(value, fallback)
    if value == nil or issecretvalue(value) then
        return fallback
    end
    return value
end

local function GetMembers(out, id, info, activityID, isMythicPlusActivity, forced, readOnly)
    wipe(out)
    local reread = false
    local numMembers = SafeValue(info.numMembers, 1)
    for j = 1, numMembers do
        local applicant = Applicant:Peek(id, j)
        if forced or not Applicant.CanReuse(applicant, info) then
            if readOnly then
                applicant = GetReadOnly(id, j, info, activityID, isMythicPlusActivity)
            else
                applicant = Applicant:Get(id, j, activityID, isMythicPlusActivity, info)
            end
            reread = true
        end
        out[j] = applicant
    end
    return reread
end

local function IsMythicPlusEntry(activityID)
    return SafeValue(IsMythicPlusActivity(activityID), false) and true or false
end

function ApplicantPanel:ReadMembers(out, id, info, entry)
    local activityID = entry.activityIDs[1]
    return GetMembers(out, id, info, activityID, IsMythicPlusEntry(activityID), self:IsListStale(id), true)
end

function ApplicantPanel:UpdateApplicantsList()
    if Restriction:IsDataLocked() then
        self.dataLockTouched = true
    end
    if not self:IsVisible() then
        self.rebuildOnShow = true
        return
    end
    self.rebuildOnShow = nil

    local list = wipe(self.buildList)
    local dirty = self.dirtyApplicants
    local allDirty = self.allDirty
    local activityID, isMythicPlusActivity
    local count = 0
    local reread = false
    local hidden = 0

    local applicants = C_LFGList.GetApplicants()
    local rebuilt = applicants and C_LFGList.HasActiveEntryInfo()
    local partial

    if rebuilt then
        local info = C_LFGList.GetActiveEntryInfo()
        activityID = info.activityIDs[1]
        isMythicPlusActivity = IsMythicPlusEntry(activityID)
        local filterConfig = ApplicantFilter.GetConfig()
        local filterOn = ApplicantFilter.IsActive(filterConfig)
        local members = self.listMembers

        for i = 1, #applicants do
            local id = applicants[i]
            local applicantInfo = C_LFGList.GetApplicantInfo(id)
            if not applicantInfo or issecrettable(applicantInfo) then
                partial = partial or {}
                partial[id] = true
            else
                if GetMembers(members, id, applicantInfo, activityID, isMythicPlusActivity, allDirty or dirty[id]) then
                    reread = true
                end
                if issecretvalue(applicantInfo.numMembers) then
                    partial = partial or {}
                    partial[id] = true
                end
                if filterOn and ApplicantFilter.Judge(members, filterConfig) == ApplicantFilter.HIT then
                    hidden = hidden + #members
                else
                    for j = 1, #members do
                        count = count + 1
                        list[count] = members[j]
                    end
                end
            end
        end

        table.sort(list, _SortApplicants)
    end
    ManagerPanel:SetApplicantFilterCount(hidden)

    if rebuilt then
        self.allDirty = nil
        wipe(dirty)
        if partial then
            for id in pairs(partial) do
                dirty[id] = true
            end
        end
    end

    local numGroup = GetNumGroupMembers(LE_PARTY_CATEGORY_HOME)
    local numInvited = SafeValue(C_LFGList.GetNumInvitedApplicantMembers(), 0)
    local shown = self.shownApplicants
    local changed = reread or count ~= #shown
    if not changed and (numGroup ~= self.shownNumGroup or numInvited ~= self.shownNumInvited) then
        changed = true
    end
    if not changed then
        for i = 1, count do
            if shown[i] ~= list[i] then
                changed = true
                break
            end
        end
    end
    if changed then
        for i = 1, count do
            shown[i] = list[i]
        end
        for i = #shown, count + 1, -1 do
            shown[i] = nil
        end
        self.shownNumGroup, self.shownNumInvited = numGroup, numInvited
        self.applicantList, self.buildList = list, self.applicantList
        self.ApplicantList:SetItemList(list)
        self.ApplicantList:Refresh()
    end
end

local function GroupSize()
    local n = GetNumGroupMembers(LE_PARTY_CATEGORY_HOME)
    if issecretvalue(n) then n = 1 end
    return math.max(n, 1)
end

function ApplicantPanel:GroupSize()
    return GroupSize()
end

function ApplicantPanel:Invite(id, numMembers)
    if issecretvalue(numMembers) then numMembers = 1 end
    local numInvited = C_LFGList.GetNumInvitedApplicantMembers()
    if issecretvalue(numInvited) then numInvited = 0 end

    if not IsInRaid(LE_PARTY_CATEGORY_HOME) and
        GroupSize() + numMembers + numInvited > MAX_PARTY_MEMBERS + 1 and InCombatLockdown() then
        Restriction:NotifyBlocked(ERR_NOT_IN_COMBAT)
    elseif not IsInRaid(LE_PARTY_CATEGORY_HOME) and
        GroupSize() + numMembers + numInvited > MAX_PARTY_MEMBERS + 1 and not ApplicantAuto:ConvertForInvite() then
        local dialog = StaticPopup_Show('LFG_LIST_INVITING_CONVERT_TO_RAID')
        if dialog then
            dialog.data = id
        end
    else
        C_LFGList.InviteApplicant(id)
        return true
    end
end

function ApplicantPanel:Decline(id, status)
    if issecretvalue(status) then status = "" end
    if status ~= 'applied' and status ~= 'invited' then
        C_LFGList.RemoveApplicant(id)
    else
        C_LFGList.DeclineApplicant(id)
    end
end

function ApplicantPanel:ToggleEventMenu(button, applicant)
    local name = applicant:GetName()
    if issecretvalue(name) then name = "" end
    local result = applicant:GetResult()
    if issecretvalue(result) then result = false end

    local menu = {
        {
            text = name,
            isTitle = true,
        },
        {
            text = WHISPER,
            func = function()
                (ChatFrameUtil and ChatFrameUtil.SendTell or ChatFrame_SendTell)(name)
            end,
            disabled = not name or not result,
        },
        {
            text = LFG_LIST_REPORT_PLAYER,
            func = function()
                local reportID = applicant:GetID()
                if issecretvalue(reportID) then reportID = 0 end
                local reportName = applicant:GetName()
                if issecretvalue(reportName) then reportName = "" end
                LFGList_ReportApplicant(reportID, reportName)
            end;
        },
        {
            text = IGNORE_PLAYER,
            func = function()
                Profile:Block(name, Profile.BLOCK_LEADER, L['玩家'])
                if CanManageApplicants() then
                    C_LFGList.DeclineApplicant(applicant:GetID())
                end
            end,
            disabled = not name,
        },
        {
            text = L['复制申请者名字'],
            func = function()
                local copyName = applicant:GetName()
                if issecretvalue(copyName) then copyName = "" end
                UI:CallUrlDialog(copyName)
            end,
        },
    }
    CharacterLink.AppendMenuItems(menu, applicant:GetName(), L['复制申请人英雄榜链接'], L['复制申请人WCL链接'])
    tinsert(menu, { text = CANCEL })
    UI:ToggleMenu(button, menu, 'cursor')
end

function ApplicantPanel:UpdateAutoInvite()
    return ApplicantAuto:UpdateAutoInvite()
end

function ApplicantPanel:QueueAutoDecline()
    return ApplicantAuto:QueueAutoDecline()
end
