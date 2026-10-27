BuildEnv(...)

ApplicantPanel = Addon:NewModule(CreateFrame('Frame', nil, ManagerPanel), 'ApplicantPanel', 'AceEvent-3.0', 'AceTimer-3.0',
    'AceBucket-3.0')

--------------------------------------------------------------------------------
-- 列定义
--------------------------------------------------------------------------------
-- 粉丝判定跟浏览页、tooltip同一份（Logic/FanList.lua，挂在Addon.FanList上）。secret名字先挡掉，IsFan里要比较字符串。
-- 没装整合包时整套关掉（FanList.Enabled），连名字都不读。
local function IsFanApplicant(applicant)
    if not Addon.FanList.Enabled() then
        return false
    end
    local playerName = applicant:GetName()
    return not issecretvalue(playerName) and Addon.FanList.IsFan(playerName)
end

-- 申请人在不在自己的屏蔽名单里（点名屏蔽的、被同标题传染的都算，屏蔽名单面板里两种都列着）。
-- 键跟浏览页过滤同一个Profile:BlockKey；名字读不到（secret、nil）就当不在。只打标记，拒不拒由队长定。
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

local function _PartySortHandler(applicant)
    local numMembers = applicant:GetNumMembers()
    if issecretvalue(numMembers) then numMembers = 1 end
    return numMembers > 1 and format('%08x', applicant:GetID()) or nil
end

local APPLICANT_LIST_HEADER = {
    {
        key = 'Icon',
        text = '@',
        style = 'ICON:20:20',
        width = 30,
        iconHandler = function(applicant)
            -- 屏蔽过的人排在好友、粉丝前面：同时是好友也先提醒“屏蔽过”。
            if IsBlockedApplicant(applicant) then
                return [[Interface\DialogFrame\UI-Dialog-Icon-AlertNew]], 0, 1, 0, 1
            end
            local rel = applicant:GetRelationship()
            if issecretvalue(rel) then rel = nil end
            if rel then
                return [[Interface\AddOns\MeetingStone\Media\Icons]], 0, 0.125, 0, 1
            end
            -- 粉丝图标
            if IsFanApplicant(applicant) then
                return [[Interface\AddOns\MeetingStone\Media\laonong]], 0, 1, 0, 1
            end
        end
    },
    {
        key = 'Name',
        text = L['角色名'],
        width = 125,
        style = 'LEFT',
        showHandler = function(applicant)
            local result = applicant:GetResult()
            if issecretvalue(result) then result = false end
            local class = applicant:GetClass()
            if issecretvalue(class) then class = "WARRIOR" end
            local color = result and RAID_CLASS_COLORS[class] or GRAY_FONT_COLOR
            return applicant:GetShortName(), color.r, color.g, color.b
        end
    },
    {
        key = 'Role',
        text = L['职责'],
        width = 40,
        class = Addon:GetClass('RoleItem'),
        formatHandler = function(grid, applicant)
            grid:SetMember(applicant)
        end,
        sortHandler = function(applicant)
            local roleID = applicant:GetRoleID()
            if issecretvalue(roleID) then roleID = nil end
            -- 同一列的键必须都是字符串：组队申请那边是%08x串，混进数字或nil一比较就报错。
            return _PartySortHandler(applicant) or roleID or ''
        end
    },
    {
        key = 'Class',
        text = L['职业'],
        width = 40,
        style = 'ICON:18:18',
        iconHandler = function(applicant)
            local flagCheckShowSpecIcon = Profile:GetShowSpecIco()
            local class = applicant:GetClass()
            if issecretvalue(class) then class = "WARRIOR" end
            local icon = "Interface/AddOns/MeetingStone/Media/ClassIcon/" .. string.lower(class) .. "_flatborder2"

            local specID = applicant:GetSpecID()
            if issecretvalue(specID) then specID = nil end

            if specID and flagCheckShowSpecIcon then
                icon = "Interface/AddOns/MeetingStone/Media/SpellIcon/circular_" .. string.lower(specID)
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
            -- 评分只在确实是数字时才写进对象（Applicant.lua），非PvP挂牌或接口没返回时是nil。
            local pvPRating = applicant:GetPvPRating()
            if issecretvalue(pvPRating) or type(pvPRating) ~= 'number' then pvPRating = 0 end
            local isMythicPlus = applicant:IsMythicPlusActivity()
            if issecretvalue(isMythicPlus) then isMythicPlus = false end

            -- 键是字符串、按字典序比，必须定宽且非负，不然2000分会排在2400前面、500排在900前面。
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
        width = 219,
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
            -- 活动可能已经解散或过期，拿不到就跳过这次SetMember，别把0或nil当活动id传进去。
            local activity = CreatePanel:GetCurrentActivity()
            if not activity then
                return
            end
            grid:SetMember(applicant, activity:GetActivityID())
        end
    }
}

--------------------------------------------------------------------------------
-- 建面板
--------------------------------------------------------------------------------
function ApplicantPanel:OnInitialize()
    self:SetPoint('TOPRIGHT')
    self:SetPoint('BOTTOMRIGHT')
    self:SetPoint('TOPLEFT', CreatePanel, 'TOPRIGHT', 8, 0)

    local ApplicantList = GUI:GetClass('DataGridView'):New(self) do
        ApplicantList:SetAllPoints(true)
        -- 第二个参数：表头字一律居中，数据格各列还按自己的style。
        ApplicantList:InitHeader(APPLICANT_LIST_HEADER, 'CENTER')
        ApplicantList:SetItemHeight(32)
        ApplicantList:SetItemClass(Addon:GetClass('ApplicantItem'))
        ApplicantList:SetItemSpacing(0)
        ApplicantList:SetHeaderPoint('BOTTOMLEFT', ApplicantList, 'TOPLEFT', -2, 2)
        ApplicantList:SetSingularAdapter(true)
        ApplicantList:SetGroupHandle(function(applicant)
            return applicant:GetID()
        end)
        ApplicantList:SetEngine('scrollbox')
        -- 不是队长/助理时这几个按钮本来就不给（Items.lua）；万一点到了（权限刚变、行还没重画），也什么都不发。
        ApplicantList:SetCallback('OnRoleClick', function(_, _, applicant, role)
            if not CanManageApplicants() then
                return
            end
            C_LFGList.SetApplicantMemberRole(applicant:GetID(), applicant:GetIndex(), role)
        end)
        -- 按钮的转圈由这里在真发出去以后再开（第2个参数是那一格）：被权限拦下、弹了转团框的不转，
        -- 不然按钮一直灰着转圈，要等下一次重画。
        ApplicantList:SetCallback('OnInviteClick', function(_, grid, applicant)
            if not CanManageApplicants() then
                return
            end
            if self:Invite(applicant:GetID(), applicant:GetNumMembers()) then
                grid:SetSpinner(true)
            end
        end)
        ApplicantList:SetCallback('OnDeclineClick', function(_, grid, applicant)
            if not CanManageApplicants() then
                return
            end
            self:Decline(applicant:GetID(), applicant:GetStatus())
            grid:SetSpinner(true)
        end)
        ApplicantList:SetCallback('OnItemEnter', function(_, _, applicant)
            MainPanel:OpenApplicantTooltip(applicant)
        end)
        ApplicantList:SetCallback('OnItemLeave', function()
            MainPanel:CloseTooltip()
        end)
        -- 粉丝图标悬浮提示
        ApplicantList:SetCallback('OnGridEnter_Icon', function(_, button, applicant)
            if IsBlockedApplicant(applicant) then
                GameTooltip:SetOwner(button.Icon, 'ANCHOR_RIGHT')
                GameTooltip:SetText(L['在你的屏蔽名单里'], 1, 0.82, 0)
                GameTooltip:Show()
                return
            end
            local rel = applicant:GetRelationship()
            if issecretvalue(rel) then rel = nil end
            if rel then return end -- 好友图标有自己的tooltip逻辑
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
        ApplicantList:SetCallback('OnItemGrouped', function(_, button, _, endButton, startButton)
            -- 组的第一行给endButton（这一组最后一个可见行），组内其余行给startButton。
            -- 斑马纹在ApplicantItem:SetID里按行号画，这里只管把一个申请人的整块圈出来。
            if endButton then
                button:SetBlockRange(endButton)
            else
                button:SetBackground(startButton == button)
            end
        end)
    end


    self.ApplicantList = ApplicantList

    -- 申请者列表：逐条事件攒一个窗口再刷，只重读被改动过的申请人。
    self.applicantList = {}
    self.dirtyApplicants = {}
    self.allDirty = true
    -- 上次真正推给列表的那串对象（用来判要不要重画），以及当时的组队和已邀请人数。
    self.shownApplicants = {}
    -- 自动邀请的两本账：在途（已发出、C侧还没计上）和本次挂牌期间试过的。
    self.autoInvitePending = {}
    self.autoInviteTried = {}
    -- 申请人过滤：本次挂牌自动拒过的申请（只拒一次），和几处判定共用的成员暂存表。
    self.autoDeclined = {}
    self.listMembers = {}
    self.declineMembers = {}
    self.inviteMembers = {}

    -- 点名攒批晚0.2秒，名单事件和自动拒绝是即时的，这0.2秒里可能拿没标脏的列表旧对象判。
    -- 要错判得同时满足好几样：变的正好在复用六项以外、0.2秒内排到、判定结果还得不同。
    -- 概率太窄，先不处理；真要处理，就在点名时另挂一个不攒批的，只标脏、清只读缓存。
    self:RegisterBucketEvent('LFG_LIST_APPLICANT_UPDATED', 0.2, 'LFG_LIST_APPLICANT_UPDATED_BUCKET')
    self:RegisterEvent('LFG_LIST_APPLICANT_LIST_UPDATED')
    self:RegisterEvent('LFG_LIST_ACTIVE_ENTRY_UPDATE', function()
        -- 挂牌撤了，自动拒绝、自动邀请的账都作废：申请人编号在不同挂牌之间可能重复用。
        if not C_LFGList.HasActiveEntryInfo() then
            wipe(self.autoDeclined)
            self.autoDeclineStopped = nil
            wipe(self.autoInvitePending)
            wipe(self.autoInviteTried)
            self.autoInviteRaidHinted = nil
            self:ClearNewPendingIfIdle()
        end
        self:MarkAllApplicantsDirty()
        self:UpdateApplicantsList()
    end)
    -- 受限期间自动邀请整轮跳过；解除时暴雪不保证再发名单事件，等不到的话这批人一直没人邀（直到超时）。
    -- 所以解除那一下补一轮，能不能真邀仍由UpdateAutoInvite自己重查（开关、队长、受限、空位）。
    -- 列表也整表重建一次：受限期间重建的行（名字清成nil、整表secret被跳过的条目）不会自己恢复，要等下一条申请人事件。
    self:RegisterMessage('MEETINGSTONE_RESTRICTION_CHANGED', function(_, restricted)
        if not restricted then
            self:MarkAllApplicantsDirty()
            self:UpdateApplicantsList()
            self:UpdateAutoInvite()
            self:QueueAutoDecline()
        end
    end)
    -- 条件放宽了，原来被过滤挡下的人可能该邀了，自动邀请也补一轮（它自己会查开关、队长、受限、空位）。
    self:RegisterMessage('MEETINGSTONE_APPLICANT_FILTER_CHANGED', function()
        self:UpdateApplicantsList()
        self:UpdateAutoInvite()
        self:QueueAutoDecline()
    end)
    -- 屏蔽名单改了，图标列的屏蔽标记跟着变。只要重画行，不用重读申请人；面板关着时列表在显示时自己会刷。
    self:RegisterMessage('MEETINGSTONE_BLOCK_CHANGED', function()
        self.ApplicantList:Refresh()
    end)
    -- 当上/卸掉队长、助理（ManagerPanel:UpdateUseable发的）：行上的邀请、拒绝、职责按钮跟着重画。只在真变了时刷。
    self:RegisterMessage('MEETINGSTONE_PERMISSION_UPDATE', function()
        local canManage = CanManageApplicants() and true or false
        if canManage ~= self.canManage then
            self.canManage = canManage
            self.ApplicantList:Refresh()
        end
    end)
    -- 自动拒绝要是被暴雪拦了（要求硬件事件），不会报Lua错，只发这两个事件。收到就停这次挂牌的自动拒。
    self:RegisterEvent('ADDON_ACTION_BLOCKED', 'OnAutoDeclineBlocked')
    self:RegisterEvent('ADDON_ACTION_FORBIDDEN', 'OnAutoDeclineBlocked')

    self:SetScript('OnShow', self.OnShow)
end

--------------------------------------------------------------------------------
-- 事件和新申请提示
--------------------------------------------------------------------------------
-- 自动拒绝、自动邀请另建的只读对象（GetMembers的readOnly那条路用），弱值存一份，跟列表那份（Applicant._Objects）分开。
-- 面板关着时列表那份一直是空的，不存的话自动拒绝每拒一个、下一轮从头扫，前面放行的人每轮都要New一遍。
-- 命中条件：同一个(id, 成员位)、挂牌的活动没变、Applicant.CanReuse（暴雪那六项全等、上次没有secret、名字读到了），跟列表复用同一条判据。
-- 失效：点名改过的申请人（APPLICANT_UPDATED那个桶）按编号清；桶拿不到编号、挂牌变了、整表作废时全清。
-- 只拿来判定，不往这些对象上写东西，也不放进列表的缓存。
local readOnlyObjects = setmetatable({}, { __mode = 'v' })

local function ForgetReadOnly(id)
    if id == nil then
        wipe(readOnlyObjects)
        return
    end
    -- 一条申请最多MAX_RAID_MEMBERS个成员位；弱表被回收过的位置是空的，所以按上限清，不按“清到第一个空位为止”。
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

-- 列表那份对象（Applicant._Objects）这时候可能过期：被点名改过，或者整表作废了，而列表还没重建。
-- 两样标记只在列表真重建时（面板开着）清，所以面板开着时这里基本总是假；面板关着时被点名的人一直算过期，到下次打开面板为止。
-- 点名可能是六项以外的东西变了（专精、装等、好友……），这时六项照样相等，不看这个就会拿关面板前的旧对象去判。
function ApplicantPanel:IsListStale(id)
    return self.allDirty == true or self.dirtyApplicants[id] == true
end

function ApplicantPanel:LFG_LIST_APPLICANT_UPDATED_BUCKET(ids)
    -- 只读缓存在这里就清，不等列表刷新：面板关着时UpdateApplicantsList直接返回，脏标记要等打开才用。
    if type(ids) == 'table' then
        for id in pairs(ids) do
            self.dirtyApplicants[id] = true
            ForgetReadOnly(id)
        end
    else
        -- 拿不到id就整表重读，顶多费点，不能漏刷新。
        self.allDirty = true
        ForgetReadOnly()
    end
    self:UpdateApplicantsList()
    self:ClearNewPendingIfIdle()
end

-- “有新申请”只在这里点亮，之后的名单事件（别人撤回、重拉）不改它；熄灭只有两条路：打开面板（ClearNewPending）、
-- 活跃申请数变成0（ClearNewPendingIfIdle）。跟暴雪招募页的发光一个规矩（LFGList.lua的APPLICANT_LIST_UPDATED/APPLICANT_UPDATED）。
function ApplicantPanel:LFG_LIST_APPLICANT_LIST_UPDATED(_, hasNewPending, hasNewPendingWithData)
    if hasNewPending and hasNewPendingWithData and CanManageApplicants() then
        self.hasNewPending = true
        if Profile:GetSetting("sound") then
            -- 走主声道，免得被“界面音效”音量压小。47615是UI_GROUP_FINDER_RECEIVE_APPLICATION的号。
            PlaySound(SOUNDKIT and SOUNDKIT.UI_GROUP_FINDER_RECEIVE_APPLICATION or 47615, "Master", false)
        end
    else
        self:ClearNewPendingIfIdle(true)
    end
    -- 不把整张表标脏：这个事件管的是名单和顺序，没变的行由UpdateApplicantsList逐项比对后复用
    -- （状态变化会走APPLICANT_UPDATED那个桶点名）。
    self:UpdateApplicantsList()
    self:SendMessage('MEETINGSTONE_NEW_APPLICANT_STATUS_UPDATE')
    self:UpdateAutoInvite()
    self:QueueAutoDecline()
end

function ApplicantPanel:OnShow()
    self:ClearNewPending()
    -- 面板关着时只记账不重建，打开时补一次。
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

-- 活跃申请数（第2个返回值）变成0就熄灭。读到secret就不动，等下次。quiet：调用方自己会发状态消息。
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

--------------------------------------------------------------------------------
-- 列表刷新
--------------------------------------------------------------------------------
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
    return order1 < order2
end
  
-- secret值不能比较或拼接，读到就换成普通值。
local function SafeValue(value, fallback)
    if value == nil or issecretvalue(value) then
        return fallback
    end
    return value
end

-- 把一条申请的成员对象取齐放进out（多人申请每人一个）。forced为真一律重读，否则暴雪那六项没变就复用旧对象。
-- 返回这次有没有重读过。列表、自动拒绝、自动邀请都走这里，取法一样。
-- readOnly：自动拒绝、自动邀请用，列表那份用不上时走上面的只读缓存，要重读就另建对象，不改列表缓存里那份。
-- 缓存里的对象被别处改过，列表下次拿它比六项会以为没变，那一行就不重画了。
-- readOnly时forced的意思是“列表那份过期了，别用”（调用方传IsListStale）：只读缓存照样按六项判复用，它在点名时已经按编号清过。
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

function ApplicantPanel:UpdateApplicantsList()
    if not self:IsVisible() then
        -- 面板没开着就只记账，等打开时补。
        self.rebuildOnShow = true
        return
    end
    self.rebuildOnShow = nil

    local list = wipe(self.applicantList)
    local dirty = self.dirtyApplicants
    local allDirty = self.allDirty
    local activityID, isMythicPlusActivity
    local count = 0
    local reread = false
    -- 被申请人过滤藏掉的人数，显示在管理页右上角。
    local hidden = 0

    local applicants = C_LFGList.GetApplicants()
    -- 有挂牌、拿到了名单，才算按标记真重建过一遍，下面才清标记。
    -- 人数是secret的申请只重建了第一个成员位（SafeValue退成1），后面的成员位还是旧对象，记下来，它的标记留着。
    -- 自动拒绝、自动邀请靠这两样标记认列表那份过没过期（IsListStale），没重建就清掉的话，它们会拿旧对象去判。
    local rebuilt = applicants and C_LFGList.HasActiveEntryInfo()
    local partial

    if rebuilt then
        local info = C_LFGList.GetActiveEntryInfo()
        isMythicPlusActivity = SafeValue(info.isMythicPlusActivity, false)
        activityID = info.activityIDs[1]
        local filterConfig = ApplicantFilter.GetConfig()
        local filterOn = ApplicantFilter.IsActive(filterConfig)
        local members = self.listMembers

        for i = 1, #applicants do
            local id = applicants[i]
            local applicantInfo = C_LFGList.GetApplicantInfo(id)
            -- 刚撤回的人可能已经拿不到信息，受限场景里整张表可能是secret（另外三处判定也这样挡）。
            -- 这条这一轮不进列表，标记留着（记进partial），下次能读到时按新数据重建。
            if not applicantInfo or issecrettable(applicantInfo) then
                partial = partial or {}
                partial[id] = true
            else
                -- 点名改过的（APPLICANT_UPDATED那个桶）和整表作废时一律重读；其余的拿暴雪这张新表跟旧对象比，
                -- 六项全等就复用，省掉重读和构造开销。
                if GetMembers(members, id, applicantInfo, activityID, isMythicPlusActivity, allDirty or dirty[id]) then
                    reread = true
                end
                if issecretvalue(applicantInfo.numMembers) then
                    partial = partial or {}
                    partial[id] = true
                end
                -- 判成命中的整条申请不进列表，按人头计数；判不了的照常显示，宁可多显示也不误藏。
                -- 过滤条件改了不用另外标记重画：藏掉的人一变，下面比对象那步自然看得出来。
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

    -- 判要不要重画，逐个比对象、不拼字符串：有行被重读过（重读必改revision）、条数变了、顺序或身份变了、
    -- 组队人数或已邀请人数变了（操作列显示跟它们有关）。对象字段只在构造函数里变，而构造一跑revision就变，
    -- 所以比对象就够了。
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
        self.ApplicantList:SetItemList(list)
        self.ApplicantList:Refresh()
    end
end

--------------------------------------------------------------------------------
-- 邀请和拒绝
--------------------------------------------------------------------------------
-- 队伍现在占了几个位置。单人挂牌时GetNumGroupMembers返回0，可挂牌的人自己也占一个。
-- 必须定义在Invite之前：local函数从声明那行起才可见，写在后面的话Invite里查的是全局，拿到nil。
local function GroupSize()
    local n = GetNumGroupMembers(LE_PARTY_CATEGORY_HOME)
    if issecretvalue(n) then n = 1 end
    return math.max(n, 1)
end

function ApplicantPanel:Invite(id, numMembers)
    if issecretvalue(numMembers) then numMembers = 1 end
    local numInvited = C_LFGList.GetNumInvitedApplicantMembers()
    if issecretvalue(numInvited) then numInvited = 0 end

    if not IsInRaid(LE_PARTY_CATEGORY_HOME) and
        GroupSize() + numMembers + numInvited > MAX_PARTY_MEMBERS + 1 then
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

--------------------------------------------------------------------------------
-- 右键菜单
--------------------------------------------------------------------------------
function ApplicantPanel:ToggleEventMenu(button, applicant)
    local name = applicant:GetName()
    if issecretvalue(name) then name = "" end
    local result = applicant:GetResult()
    if issecretvalue(result) then result = false end

    GUI:ToggleMenu(button, {
        {
            text = name,
            isTitle = true,
        },
        {
            text = WHISPER,
            func = function()
                -- 旧名只在暴雪兼容层里有（loadDeprecationFallbacks关了或兼容层移除就是nil），先用新接口。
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
                -- 存档和浏览列表过滤读的内存表一起写，他挂的队马上就藏，不用/reload。
                Profile:Block(name, Profile.BLOCK_LEADER, L['玩家'])
                -- 不是队长/助理时只屏蔽，不拒（拒了暴雪也不认）。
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
                GUI:CallUrlDialog(copyName)
            end,
        },
        {
            text = CANCEL,
        },
    }, 'cursor')
end

--------------------------------------------------------------------------------
-- 自动邀请
--------------------------------------------------------------------------------
-- 单轮最多邀几个、还有空位时下一轮的间隔、在途邀请多久没结果就算没成。
local AUTO_INVITE_PER_PASS = 3
local AUTO_INVITE_GAP = 0.3
local AUTO_INVITE_TIMEOUT = 8

-- 摘掉不用再等的在途邀请：拿到结果的、离开名单的、等太久的。
-- 顺带把“试过”里已经离开名单的清掉，他撤了再申请还能被邀。
function ApplicantPanel:SettleAutoInvite(applicants)
    local now = GetTime()
    local pending = self.autoInvitePending
    local tried = self.autoInviteTried
    local seen = {}
    for _, id in ipairs(applicants) do
        seen[id] = true
    end

    for id, rec in pairs(pending) do
        if not seen[id] then
            pending[id] = nil
        else
            local info = C_LFGList.GetApplicantInfo(id)
            local status = info and info.applicationStatus
            if issecretvalue(status) then
                status = nil
            end
            if status and status ~= 'applied' then
                -- C侧已经受理（invited等）或已经给了结果。
                pending[id] = nil
            elseif now - rec.t > AUTO_INVITE_TIMEOUT then
                -- 等这么久还没消息就当没成，记进“试过”，不再对同一条反复发。
                pending[id] = nil
                tried[id] = true
            end
        end
    end

    for id in pairs(tried) do
        if not seen[id] then
            tried[id] = nil
        end
    end
end

function ApplicantPanel:UpdateAutoInvite()
    -- 管理权跟管理页、自动拒绝、提示音同一套（CanManageApplicants），自动邀请只取其中队长那一半：
    -- IsGroupLeader＝单人挂牌的自己，或组队时UnitIsGroupLeader('player', LE_PARTY_CATEGORY_HOME)。助理不自动邀。
    if not (Profile:GetSetting('AUTO_INVITE_JOIN') and IsGroupLeader()) then
        -- 关了开关或不再是队长：账目作废，别把这次的状态带到下一次挂牌。
        wipe(self.autoInvitePending)
        wipe(self.autoInviteTried)
        self.autoInviteRaidHinted = nil
        return
    end
    -- 受限场景里申请人信息是secret，不发邀请；解除时由MEETINGSTONE_RESTRICTION_CHANGED补一轮。
    if Restriction:IsRestricted() then
        return
    end

    local applicants = C_LFGList.GetApplicants() or {}
    self:SettleAutoInvite(applicants)

    -- 可邀空位＝人数上限－当前队伍人数－C侧已邀－在途（刚发出、C侧还没计上的）。
    local activity = CreatePanel:GetCurrentActivity()
    local activityInfo = activity and GetActivityInfo(activity:GetActivityID())
    if not activityInfo then
        return
    end
    local numAllowed = activityInfo.maxNumPlayers
    if issecretvalue(numAllowed) then
        numAllowed = 0
    end
    if numAllowed == 0 then
        numAllowed = MAX_RAID_MEMBERS
    end

    local numInvited = C_LFGList.GetNumInvitedApplicantMembers()
    if issecretvalue(numInvited) then
        numInvited = 0
    end
    local pendingCount = 0
    for _, rec in pairs(self.autoInvitePending) do
        pendingCount = pendingCount + rec.n
    end

    local free = numAllowed - GroupSize() - numInvited - pendingCount
    if free <= 0 then
        return
    end
    -- 团本挂牌、队伍还是小队时，小队最多5人，超出的邀请发不出去。不自动转团，塞不下的人跳过、
    -- 不记“试过”（转团后还会邀），聊天框提示一次请手动转团。
    local partyFree = free
    if not IsInRaid(LE_PARTY_CATEGORY_HOME) then
        partyFree = MAX_PARTY_MEMBERS + 1 - GroupSize() - numInvited - pendingCount
    end

    local sent = 0
    for _, id in ipairs(applicants) do
        if sent >= AUTO_INVITE_PER_PASS or free <= 0 then
            break
        end
        if not self.autoInvitePending[id] and not self.autoInviteTried[id] and self:CheckCanInvite(id)
            and self:PassesApplicantFilter(id) then
            local info = C_LFGList.GetApplicantInfo(id)
            local numMembers = info and info.numMembers
            if issecretvalue(numMembers) or type(numMembers) ~= 'number' or numMembers < 1 then
                numMembers = 1
            end
            -- 整组塞得下才邀：只剩一个空位时邀双人组就超员了。塞不下的不记“试过”，等有空位再说。
            if numMembers <= free and numMembers > partyFree then
                if not self.autoInviteRaidHinted then
                    self.autoInviteRaidHinted = true
                    System:Log(L['小队已满，自动邀请暂停：请手动转为团队，转团后会继续邀请'])
                end
            elseif numMembers <= free then
                -- 先记账再邀：同一轮后面几个用的是准数，不会超员；失败也不重试。
                self.autoInvitePending[id] = { n = numMembers, t = GetTime() }
                self.autoInviteTried[id] = true
                C_LFGList.InviteApplicant(id)
                free = free - numMembers
                partyFree = partyFree - numMembers
                sent = sent + 1
            end
        end
    end

    -- 还有空位就过一小会儿再来一轮。这不是固定节流，是等C侧把已邀人数更新上来。
    if sent > 0 and free > 0 then
        self:ScheduleTimer('UpdateAutoInvite', AUTO_INVITE_GAP)
    end
end

function ApplicantPanel:CheckCanInvite(id)
    local applicantInfo = C_LFGList.GetApplicantInfo(id)
    -- 申请人刚撤回时可能已经拿不到信息；受限场景里整张表可能是secret。
    if not applicantInfo or issecrettable(applicantInfo) then
        return
    end
    local status = applicantInfo.applicationStatus
    local numMembers = applicantInfo.numMembers
    if issecretvalue(numMembers) then numMembers = 1 end
    if issecretvalue(status) then status = "" end
    
    -- 活动可能已经解散或过期，拿不到人数上限就当这次不能邀请。
    local activity = CreatePanel:GetCurrentActivity()
    local activityInfo = activity and GetActivityInfo(activity:GetActivityID())
    if not activityInfo then
        return
    end
    local numAllowed = activityInfo.maxNumPlayers;
    if issecretvalue(numAllowed) then numAllowed = 0 end
    
    if numAllowed == 0 then
        numAllowed = MAX_RAID_MEMBERS
    end

    local currentCount = GroupSize()
    local numInvited = C_LFGList.GetNumInvitedApplicantMembers()
    if issecretvalue(numInvited) then numInvited = 0 end

    if numMembers + currentCount + numInvited > numAllowed then
        return
    elseif status == 'applied' then
        return true
    end
end

-- 申请人过滤开着时，自动邀请只邀判成放行的：命中的不邀（刚藏掉又被邀进来，或者跟自动拒绝抢同一个人），
-- 判不了的也不邀，自动的事宁可少做。没开过滤就不拦。
function ApplicantPanel:PassesApplicantFilter(id)
    local config = ApplicantFilter.GetConfig()
    if not ApplicantFilter.IsActive(config) then
        return true
    end
    local entry = C_LFGList.GetActiveEntryInfo()
    local info = C_LFGList.GetApplicantInfo(id)
    if not entry or not info or issecrettable(info) then
        return false
    end
    GetMembers(self.inviteMembers, id, info, entry.activityIDs[1], SafeValue(entry.isMythicPlusActivity, false), self:IsListStale(id), true)
    return ApplicantFilter.Judge(self.inviteMembers, config) == ApplicantFilter.PASS
end

--------------------------------------------------------------------------------
-- 自动拒绝
--------------------------------------------------------------------------------
-- 一次拒一个，拒完隔这么久再看下一个。
local AUTO_DECLINE_GAP = 0.2

-- 事件回调里只排队，真拒在定时器里。面板关着也照样跑：不挂在列表刷新那条链上，那条链面板不可见时直接返回。
function ApplicantPanel:QueueAutoDecline()
    -- 面板开着正在改条件时先停，关面板时会再发一次变更消息把这里叫起来。
    if self.autoDeclineTimer or self.autoDeclineStopped or ApplicantFilterPanel:IsHoldingAutoDecline() then
        return
    end
    local config = ApplicantFilter.GetConfig()
    if not config.autoDecline or not ApplicantFilter.IsActive(config) then
        return
    end
    self.autoDeclineTimer = self:ScheduleTimer('RunAutoDecline', AUTO_DECLINE_GAP)
end

-- 挑出现在该自动拒绝的申请：还在等回复（applied、没有待定状态）、判成命中、成员里没有好友或公会、这次挂牌没拒过。
-- 状态每次现读，不用缓存里的对象（可能停在面板上次刷新时）；读到secret一律跳过。
-- first为真时返回第一个的编号和成员；否则返回一共多少人（打开自动拒绝前的确认框要显示）。
function ApplicantPanel:FindDeclineTargets(first)
    -- 受限时挂牌信息也可能是secret，确认框那条路不经过RunAutoDecline的检查，这里自己挡。
    local entry = not Restriction:IsRestricted() and C_LFGList.HasActiveEntryInfo() and C_LFGList.GetActiveEntryInfo()
    if not entry then
        return not first and 0 or nil
    end
    local activityID = entry.activityIDs[1]
    local isMythicPlusActivity = SafeValue(entry.isMythicPlusActivity, false)
    local config = ApplicantFilter.GetConfig()
    local members = self.declineMembers
    local total = 0
    for _, id in ipairs(C_LFGList.GetApplicants() or {}) do
        local info = not self.autoDeclined[id] and C_LFGList.GetApplicantInfo(id)
        if info and not issecrettable(info) then
            local status, pending, numMembers = info.applicationStatus, info.pendingApplicationStatus, info.numMembers
            if not issecretvalue(status) and not issecretvalue(pending) and not issecretvalue(numMembers)
                and status == 'applied' and pending == nil and type(numMembers) == 'number' then
                GetMembers(members, id, info, activityID, isMythicPlusActivity, self:IsListStale(id), true)
                if ApplicantFilter.Judge(members, config) == ApplicantFilter.HIT and not ApplicantFilter.HasRelation(members) then
                    if first then
                        return id, members
                    end
                    total = total + numMembers
                end
            end
        end
    end
    if not first then
        return total
    end
end

function ApplicantPanel:RunAutoDecline()
    -- 定时器句柄留到最后才清：拒绝时暴雪可能当场发名单事件，那次排队看到句柄还在，就不会再排出第二个。
    local declined = false
    local config = ApplicantFilter.GetConfig()
    if config.autoDecline and ApplicantFilter.IsActive(config) and not self.autoDeclineStopped
        and not ApplicantFilterPanel:IsHoldingAutoDecline() and not Restriction:IsRestricted() and CanManageApplicants() then
        local id, members = self:FindDeclineTargets(true)
        if id then
            local name = members[1] and members[1]:GetName()
            -- 先记账再拒：同一条申请只拒一次，出错也不重试。
            self.autoDeclined[id] = true
            self.autoDeclining = true
            local ok = pcall(C_LFGList.DeclineApplicant, id)
            self.autoDeclining = nil
            if ok and not self.autoDeclineStopped then
                declined = true
                if config.declineLog and name then
                    System:Log(format(L['已自动拒绝申请人：%s'], name))
                end
            elseif not self.autoDeclineStopped then
                self:StopAutoDecline()
            end
        end
    end
    self.autoDeclineTimer = nil
    if declined then
        self:QueueAutoDecline()
    end
end

function ApplicantPanel:StopAutoDecline()
    self.autoDeclineStopped = true
    System:Log(L['自动拒绝没能执行，这次挂牌不再自动拒绝'])
end

-- 事件当场发的话，autoDeclining还是真；万一晚一拍才到，就按被拦的函数名认。
function ApplicantPanel:OnAutoDeclineBlocked(_, _, func)
    if self.autoDeclineStopped then
        return
    end
    if self.autoDeclining or (type(func) == 'string' and func:find('DeclineApplicant', 1, true)) then
        self:StopAutoDecline()
    end
end
