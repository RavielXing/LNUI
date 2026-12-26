BuildEnv(...)

ApplicantPanel = Addon:NewModule(CreateFrame('Frame', nil, ManagerPanel), 'ApplicantPanel', 'AceEvent-3.0', 'AceTimer-3.0',
    'AceBucket-3.0')

-- 列定义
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

-- 灯表示“这个人是粉丝”，图标表示“他跟你的关系”：好友/公会也照亮，只有屏蔽不亮（屏蔽是明确的负面操作）。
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

-- 逃跑者（暴雪叫“钥石逃亡者”）的图标，挂在名字列文字前面（不占@列），一个汉字大小（14×14）。
local LEAVER_MARK = '|A:groupfinder-icon-leaver:14:14|a '

-- 列宽：左栏193；描述243、@28、角色名123、职责38、职业38，其余列不动，总宽832。
local APPLICANT_LIST_HEADER = {
    {
        key = 'Icon',
        text = '@',
        style = 'ICON:20:20',
        width = 28,
        -- 格子要接鼠标，下面OnGridEnter_Icon的小提示才会出；不接的话鼠标事件全落到整行上。
        enableMouse = true,
        iconHandler = function(applicant)
            -- 屏蔽过的人排在好友、粉丝前面：同时是好友也先提醒“屏蔽过”。
            if IsBlockedApplicant(applicant) then
                return [[Interface\DialogFrame\UI-Dialog-Icon-AlertNew]], 0, 1, 0, 1
            end
            local rel = applicant:GetRelationship()
            if issecretvalue(rel) then rel = nil end
            if rel then
                return [[Interface\AddOns\MeetingStoneFoehn\Media\Icons]], 0, 0.125, 0, 1
            end
            -- 粉丝图标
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
            if issecretvalue(class) then class = nil end
            local color = GRAY_FONT_COLOR
            if result and class and RAID_CLASS_COLORS[class] then
                color = RAID_CLASS_COLORS[class]
            end
            local name = applicant:GetShortName()
            -- 逃跑者在名字前面挂暴雪那个图标（暴雪申请人行也是图标在名字左边），只在挂的是地下城时挂（Applicant:IsLeaverShown）。
            -- 名字还没读到时不挂，免得一行只有个图标；名字颜色不变。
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
            -- 同一列的键必须都是字符串：组队申请那边是%08x串，混进数字或nil一比较就报错。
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
            -- 职业可能还在向服务器要（暴雪申请人行同样按nil处理），这时不画图标，等下次重画。
            if issecretvalue(class) or type(class) ~= 'string' then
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
            -- 活动可能已经解散或过期，拿不到就跳过这次。
            if CurrentActivity:GetActive() then
                grid:SetMember(applicant)
            end
        end
    }
}

-- 建面板
function ApplicantPanel:OnInitialize()
    self:SetPoint('TOPRIGHT')
    self:SetPoint('BOTTOMRIGHT')
    self:SetPoint('TOPLEFT', CreatePanel, 'TOPRIGHT', 8, 0)

    local ApplicantList = UI:GetClass('DataGridView'):New(self) do
        ApplicantList:SetAllPoints(true)
        -- 第二个参数：表头字一律居中，数据格各列还按自己的style。
        ApplicantList:InitHeader(APPLICANT_LIST_HEADER, 'CENTER')
        ApplicantList:SetItemHeight(32)
        ApplicantList:SetItemClass(Addon:GetClass('ApplicantItem'))
        ApplicantList:SetItemSpacing(0)
        ApplicantList:SetHeaderPoint('BOTTOMLEFT', ApplicantList, 'TOPLEFT', -4, 2)
        -- 管理队伍页表头右缘的偏移。
        ApplicantList:SetHeaderRightExtra(29)
        -- 管理页不管有没有滑条，表头都按同一个右缘算宽度。
        ApplicantList:SetHeaderWidthFollowBar(true)
        ApplicantList:SetGroupHandle(function(applicant)
            return applicant:GetID()
        end)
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
        -- 实参：列表、这一行、这一行的申请人（ItemButton:FireHandler插的）、奇偶标记、endButton、startButton。
        -- 组首行只给endButton（这一组最后一个可见行），组内其余行给startButton。
        -- 斑马纹在ApplicantItem:SetID里按行号画，这里只定组首和块尾，每次整组重设。
        ApplicantList:SetCallback('OnItemGrouped', function(_, button, _, _, endButton, startButton)
            if startButton and startButton ~= button then
                button:SetBlockRange(nil)
            else
                button:SetBlockRange(endButton or button)
            end
        end)
    end

    self.ApplicantList = ApplicantList

    -- 粉丝那一行套浏览页同款金色跑马灯。表格每画一行都发OnItemFormatted（滚动、换页、名单变动都会画），
    -- 所以灯挂在这上面按“这一行现在是谁”现判：是粉丝就点亮，不是就藏，不靠别处记得去关。
    -- 非老农用户整段不装（连挂钩都不加）：不然每画一行都要先过屏蔽名单判断才轮到FanList.Enabled。
    local function InstallApplicantMarquee()
        local origFormatted = ApplicantList:GetCallback('OnItemFormatted')
        ApplicantList:SetCallback('OnItemFormatted', function(view, row, applicant)
            if origFormatted then
                origFormatted(view, row, applicant)
            end
            -- 灯的实现放在Widget/FanMarquee.lua（跟浏览页共用一份），这里只在运行时取。
            local marquee = Addon.LaonongMarquee
            if marquee then
                marquee.Apply(row, IsFanRowApplicant(applicant))
            end
        end)
    end
    if Addon.FanList then
        Addon.FanList.OnEnabled(InstallApplicantMarquee)
    end

    -- 申请者列表：逐条事件攒一个窗口再刷，只重读被改动过的申请人。
    -- 两张表轮换：applicantList是交给列表的那张（列表按表头原地排它、行号就是它的下标，提示框、选中、邀请、拒绝都按行号回它取对象），
    -- 重建一律写进buildList；判成要重画才换过去，不重画就不碰列表手里那张，免得表被重排了行却没重画、行号指到别人。
    self.applicantList = {}
    self.buildList = {}
    self.dirtyApplicants = {}
    self.allDirty = true
    -- 上次真正推给列表的那串对象（用来判要不要重画），以及当时的组队和已邀请人数。
    self.shownApplicants = {}
    -- 列表重建时取成员用的暂存表。自动邀请、自动拒绝的账和暂存表在ApplicantAuto.lua。
    self.listMembers = {}

    -- 点名攒批晚0.2秒，名单事件和自动拒绝是即时的，这0.2秒里可能拿没标脏的列表旧对象判。
    -- 要错判得同时满足好几样：变的正好在复用六项以外、0.2秒内排到、判定结果还得不同。
    -- 概率太窄，先不处理；真要处理，就在点名时另挂一个不攒批的，只标脏、清只读缓存。
    self:RegisterBucketEvent('LFG_LIST_APPLICANT_UPDATED', 0.2, 'LFG_LIST_APPLICANT_UPDATED_BUCKET')
    self:RegisterEvent('LFG_LIST_APPLICANT_LIST_UPDATED')
    -- 挂牌撤了：新申请提示看要不要熄。自动邀请、自动拒绝的账由ApplicantAuto自己收这个事件作废。
    self:RegisterEvent('LFG_LIST_ACTIVE_ENTRY_UPDATE', function()
        -- 当前挂牌缓存由创建面板/最近玩友收同一个事件时作废，AceEvent派发先后没保证；这里要重画操作列，先自己作废一次（只涨版本号）。
        CurrentActivity:InvalidateActive()
        if not C_LFGList.HasActiveEntryInfo() then
            self:ClearNewPendingIfIdle()
        end
        self:MarkAllApplicantsDirty()
        self:UpdateApplicantsList()
    end)
    -- 下面几处先重建列表，再发MEETINGSTONE_APPLICANTS_SETTLED让自动邀请、自动拒绝重判（ApplicantAuto收）。
    -- 顺序由这里定：消息是同步派发的，发的时候列表已经按新数据重建完、过期标记已经清了（IsListStale），不靠两边注册事件的先后。
    -- 受限期间自动邀请整轮跳过；解除时暴雪不保证再发名单事件，等不到的话这批人一直没人邀（直到超时）。
    -- 所以解除那一下补一轮，能不能真邀仍由自动邀请自己重查（开关、队长、受限、空位）。
    -- 列表也整表重建一次：受限期间重建的行（名字清成nil、整表secret被跳过的条目）不会自己恢复，要等下一条申请人事件。
    self:RegisterMessage('MEETINGSTONE_RESTRICTION_CHANGED', function(_, restricted)
        if not restricted then
            self.dataLockTouched = nil
            CreatePanel:RebuildTaintedActivity()
            self:MarkAllApplicantsDirty()
            self:UpdateApplicantsList()
            self:SendMessage('MEETINGSTONE_APPLICANTS_SETTLED')
        end
    end)
    -- 首领战/PvP对局不冻结，但聊天锁里申请人字段照样是secret：整表secret的条目没进列表（partial），名字、职业读不到的行是残缺的，
    -- 过滤开着时判不了的人也没邀、没拒。锁解除时照上面补一次：整表重建，再让自动邀请、自动拒绝各按真数据重判一轮。
    -- 两本自动邀请的账不动（在途、试过照旧算）。锁里没碰过申请人就不补；大秘境解除时上面已经补过、标记清了，不重复。
    self:RegisterMessage('MEETINGSTONE_LFG_DATALOCK_RELEASED', function()
        if not self.dataLockTouched then
            return
        end
        self.dataLockTouched = nil
        CreatePanel:RebuildTaintedActivity()
        self:MarkAllApplicantsDirty()
        self:UpdateApplicantsList()
        self:SendMessage('MEETINGSTONE_APPLICANTS_SETTLED')
    end)
    -- 条件放宽了，原来被过滤挡下的人可能该邀了，自动邀请也补一轮（它自己会查开关、队长、受限、空位）。
    self:RegisterMessage('MEETINGSTONE_APPLICANT_FILTER_CHANGED', function()
        self:UpdateApplicantsList()
        self:SendMessage('MEETINGSTONE_APPLICANTS_SETTLED')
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

    self:SetScript('OnShow', self.OnShow)
end

-- 事件和新申请提示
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
    self:SendMessage('MEETINGSTONE_APPLICANTS_SETTLED')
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

-- 列表刷新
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
    -- 平局（同一条申请的几个人orderID一样；受限时全清成0）：按申请编号、再按成员位排，
    -- 不然table.sort不保证先后，一组人会被拆开、组内谁在第一行（邀请/拒绝按钮那行）每次重排都可能变。
    local id1, id2 = applicant1:GetID(), applicant2:GetID()
    if id1 ~= id2 then
        return id1 < id2
    end
    return applicant1:GetIndex() < applicant2:GetIndex()
end
  
-- secret值不能比较或拼接，读到就换成普通值。
local function SafeValue(value, fallback)
    if issecretvalue(value) or value == nil then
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

-- 挂的是不是大秘境：按活动编号查活动定义（GetActivityInfoTable）。GetActiveEntryInfo那张表（LfgEntryData）没有isMythicPlusActivity，
-- 从它取恒为nil→false，大秘境挂牌里0分的申请人分数列显示“-”而不是灰的“无”，提示框也少了评分两行。
local function IsMythicPlusEntry(activityID)
    return SafeValue(IsMythicPlusActivity(activityID), false) and true or false
end

-- 自动邀请、自动拒绝取成员走这里（只读那条路），跟列表同一个GetMembers；列表那份过期没过期由这边的标记认（IsListStale）。
-- entry是GetActiveEntryInfo()那张表，活动编号从它取、是不是大秘境按编号查，跟列表重建时同一个取法。
function ApplicantPanel:ReadMembers(out, id, info, entry)
    local activityID = entry.activityIDs[1]
    return GetMembers(out, id, info, activityID, IsMythicPlusEntry(activityID), self:IsListStale(id), true)
end

function ApplicantPanel:UpdateApplicantsList()
    -- 申请人事件都走这里（面板关着也先到这）：锁里来过就记一笔，锁解除时补刷（见MEETINGSTONE_LFG_DATALOCK_RELEASED）。
    if Restriction:IsDataLocked() then
        self.dataLockTouched = true
    end
    if not self:IsVisible() then
        -- 面板没开着就只记账，等打开时补。
        self.rebuildOnShow = true
        return
    end
    self.rebuildOnShow = nil

    -- 写进草稿表，别动列表手里那张（见OnInitialize）。
    local list = wipe(self.buildList)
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
        activityID = info.activityIDs[1]
        isMythicPlusActivity = IsMythicPlusEntry(activityID)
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
        -- 换表和重画是一起的：草稿交给列表，列表原来那张下次当草稿。
        self.applicantList, self.buildList = list, self.applicantList
        self.ApplicantList:SetItemList(list)
        self.ApplicantList:Refresh()
    end
end

-- 邀请和拒绝
-- 队伍现在占了几个位置。单人挂牌时GetNumGroupMembers返回0，可挂牌的人自己也占一个。
-- 必须定义在Invite之前：local函数从声明那行起才可见，写在后面的话Invite里查的是全局，拿到nil。
local function GroupSize()
    local n = GetNumGroupMembers(LE_PARTY_CATEGORY_HOME)
    if issecretvalue(n) then n = 1 end
    return math.max(n, 1)
end

-- 自动邀请算空位也用这个（ApplicantAuto.lua）。
function ApplicantPanel:GroupSize()
    return GroupSize()
end

function ApplicantPanel:Invite(id, numMembers)
    if issecretvalue(numMembers) then numMembers = 1 end
    local numInvited = C_LFGList.GetNumInvitedApplicantMembers()
    if issecretvalue(numInvited) then numInvited = 0 end

    -- 会超出小队：自动邀请开着时直接转团再邀（ApplicantAuto:ConvertForInvite），关着照旧弹暴雪的转团框。
    -- 任务挂牌（上限40）还在小队时，会让小队占满5人的这一下就得先转：小队满5服务端就按“人数到上限”撤牌。
    -- 战斗中两条都不走：转团框是插件弹的，点“邀请”时ConfirmConvertToRaid跑在插件染过的调用链里，战斗中照样被拦。
    local partyCap = ApplicantAuto:QuestPartyLimit() or MAX_PARTY_MEMBERS + 1
    local overParty = not IsInRaid(LE_PARTY_CATEGORY_HOME) and GroupSize() + numMembers + numInvited > partyCap
    if overParty and InCombatLockdown() then
        Restriction:NotifyBlocked(ERR_NOT_IN_COMBAT)
    elseif overParty and not ApplicantAuto:ConvertForInvite() then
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

-- 右键菜单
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
                -- 跟拒绝按钮同一条路：已结束的（取消、超时、已拒）是移除，不是拒绝。
                if CanManageApplicants() then
                    self:Decline(applicant:GetID(), applicant:GetStatus())
                end
            end,
            disabled = not name,
        },
        {
            text = L['复制申请者名字'],
            func = function()
                local copyName = applicant:GetName()
                if issecretvalue(copyName) then copyName = "" end
                UI:CallUrlDialog(copyName, L['请按<|cff00ff00Ctrl+C|r>复制角色名称'])
            end,
        },
    }
    CharacterLink.AppendMenuItems(menu, applicant:GetName(), L['复制申请人英雄榜链接'], L['复制申请人WCL链接'])
    tinsert(menu, { text = CANCEL })
    UI:ToggleMenu(button, menu, 'cursor')
end

-- 自动邀请、自动拒绝
-- 自动邀请/拒绝的方法在ApplicantAuto；这两个老名字保留转发，外部宿主、皮肤按旧名调用不断。
function ApplicantPanel:UpdateAutoInvite()
    return ApplicantAuto:UpdateAutoInvite()
end

function ApplicantPanel:QueueAutoDecline()
    return ApplicantAuto:QueueAutoDecline()
end
