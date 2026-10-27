-- 浏览页的过滤增强：赛季和职业面板、职责过滤、成员和分数勾选、行右键菜单、粉丝图标。
-- 整段包在Run()里，等存档和面板就绪后由文件末尾的加载门调起。屏蔽快捷键不在这里，在BlockList.lua末尾。
BuildEnv(...)

local function Run()
    -- Addon、GUI在Main.lua加载时就放进命名空间了；FanList只有这个函数里用，取成局部，别往共享命名空间里写。
    local FanList = Addon.FanList

    -- 各职业没选专精时客户端给的占位专精（Initial），名字是本地化的（简中“初始”），不能写死，
    -- 所以按职业取一次GetSpecializationInfoForClassID的第5项。职业列表会话内不变，提前取好，别逐条问GetClassInfo。
    local CLASS_ID_BY_FILE = {}
    local INITIAL_SPEC_NAME = {}
    for classID = 1, GetNumClasses() do
        local _, classFile = GetClassInfo(classID)
        CLASS_ID_BY_FILE[classFile] = classID
        local initialName = select(2, GetSpecializationInfoForClassID(classID, 5))
        if initialName and initialName ~= '' then
            INITIAL_SPEC_NAME[classID] = initialName
        end
    end

    -- 这里一次装好赛季和职业面板、职责过滤、大秘境按钮和粉丝图标，中途任何一步抛错后面就全装不上，
    -- 界面上还看不出断在哪，改的时候留意顺序。
    local BrowsePanel = Addon:GetModule('BrowsePanel')
    local MainPanel = Addon:GetModule('MainPanel')
    local Profile = Addon:GetModule('Profile')

    -- 屏蔽数据初始化
    -- 名单怎么存、老存档怎么转都在Profile:NormBlockList，翻成过滤器要的两个map在Profile:RebuildBlockMaps，
    -- 登录后调一次（这时本服名多半拿到了）。存档全局要等ADDON_LOADED之后才填好，所以不能在文件作用域跑。
    -- 存档根上那几个开关的默认值由Profile:OnInitialize补齐（Profile:GetExtra），不在这里补。
    local function InitSavedData()
        Profile:RebuildBlockMaps()
    end

    -- 归一那步在ADDON_LOADED时跑，那时存档可能还没填全；登录后再过一遍（幂等，好的存档直接空转），
    -- 保证下面读到的和存档里的是同一份。
    if not Profile.blockMap or not next(Profile.blockMap) then
        Profile:NormBlockList()
    end
    InitSavedData()

    -- 职责过滤
    -- 同职过滤拿玩家自己的职责去比，别写死'DAMAGER'：那样治疗和坦克勾了会把同职业输出的队也一起藏掉。
    -- takeover是新面板上开着人数区间的职责（GroupFilter.GetRoleTakeover）：那几项主面板的开关不参与，
    -- 人数由新面板判，同一个量只在一处下结论。“多选-或”只在剩下的旧开关之间起作用。
    local NO_TAKEOVER = {}
    local function CheckJobsFilter(data, tcount, hcount, dcount, ignore_same_job, activity, takeover)
        takeover = takeover or NO_TAKEOVER
        if ignore_same_job and MEETINGSTONE_UI_DB.FILTER_JOB then
            local _, myclass = UnitClass("player")
            -- 全局GetSpecialization在12.1只由兼容层（CVar loadDeprecationFallbacks）补上，走C_SpecializationInfo。
            local spec = C_SpecializationInfo.GetSpecialization()
            local roleFn = GetSpecializationRole or (C_SpecializationInfo and C_SpecializationInfo.GetSpecializationRole)
            local myrole = spec and roleFn and roleFn(spec)
            local roles = activity:GetMemberRoles()
            for i = 1, activity:GetNumMembers() do
                local entry = roles[i]
                if myrole and entry and entry.role == myrole and entry.class == myclass then
                    return false
                end
            end
        end
        local useTank = MEETINGSTONE_UI_DB.FILTER_TANK and not takeover.TANK
        local useHealer = MEETINGSTONE_UI_DB.FILTER_HEALTH and not takeover.HEALER
        local useDamage = MEETINGSTONE_UI_DB.FILTER_DAMAGE and not takeover.DAMAGER
        if MEETINGSTONE_UI_DB.FILTER_MULTY then
            local show = false
            if not useTank and not useHealer and not useDamage then
                show = true
            end
            if useTank and data.TANK < tcount then
                show = true
            end
            if useHealer and data.HEALER < hcount then
                show = true
            end
            if useDamage and data.DAMAGER < dcount then
                show = true
            end
            return show
        else
            if useTank and data.TANK >= tcount then
                return false
            end
            if useHealer and data.HEALER >= hcount then
                return false
            end
            if useDamage and data.DAMAGER >= dcount then
                return false
            end
            return true
        end
    end
    local function CheckPVPJobsFilter(data, hcount, dcount)
        if MEETINGSTONE_UI_DB.FILTER_HEALTH and data.HEALER >= hcount then
            return false
        end
        if (MEETINGSTONE_UI_DB.FILTER_TANK or MEETINGSTONE_UI_DB.FILTER_DAMAGE) and data.TANK + data.DAMAGER >= dcount then
            return false
        end
        return true
    end

    -- 组合过滤器
    -- 过滤器是单槽位（Filter.lua的RegisterFilter直接self.filter = method），直接注册会把核心那个（阵营判断+activity:Match）整个顶掉。
    -- 核心在面板初始化时就注册好了，这里取一次原函数存着就够。
    local origActivityFilter = BrowsePanel.ActivityList.filter
    BrowsePanel.ActivityList:RegisterFilter(function(activity, ...)
        local leader = activity:GetLeader()
        if leader == nil then
            return false
        end
        local leaderKey = Profile:BlockKey(leader)
        if leaderKey and BrowsePanel.IgnoreLeaderOnly[leaderKey] then
            -- 条目在用户点屏蔽时就写进去了（菜单、Ctrl点、最近玩友），这里不用再补。
            return false
        end

        -- 我申请过、被对方拒了的队伍。得放在下面“已申请的永远显示”前面：被拒的队伍IsApplication()也是真，放后面永远走不到。
        -- 好友的队伍也一样藏。
        if GroupFilter.IsDeclinedHidden(activity) then
            return false
        end

        -- 免过滤判定必须放在核心过滤器之前，放后面拦不住核心那套阵营+Match。
        -- 自己开的、已在队里、已申请的永远显示，把自己那条藏起来没意义。
        if activity:IsSelf() or activity:IsInActivity() or activity:IsApplication() then
            return true
        end
        -- 活动类型这道门谁都不能绕：选地下城就不该冒出团本。
        local activityItem = BrowsePanel.ActivityDropdown:GetItem()
        local categoryId = activityItem and activityItem.categoryId
        if categoryId and categoryId ~= activity:GetCategoryID() then
            return false
        end

        -- 好友的队伍不免过滤，跟普通队伍一样走下面全部判断；通过了靠排序排在前面（Activity:UpdateSortValue的好友档）。
        -- 不设“好友队伍永远显示”开关：服务端按0分先砍掉的队伍，插件这边也拿不回来，免也免不全。

        -- 先跑核心的过滤器（阵营判断+activity:Match），参数原样透传，核心不通过就直接否掉。
        if origActivityFilter and not origActivityFilter(activity, ...) then
            return false
        end
        -- 队长大秘境评分只管地下城。不靠成员计数，放在下面那段外头，计数读不到时照样判。
        if categoryId == 2 and not GroupFilter.ScorePasses(activity, GroupFilter.GetConfig(GroupFilter.DUNGEON)) then
            return false
        end
        -- 队长PVP评分同理，只管竞技场和评级战场。
        if GroupFilter.IsPvpCategory(categoryId)
            and not GroupFilter.PvpScorePasses(activity, GroupFilter.GetConfig(GroupFilter.PVP)) then
            return false
        end
        -- 副本勾选、团本难度勾选、BOSS过滤也不靠成员计数，计数读不到时照样判。
        if categoryId == 2 and BrowsePanel.SeasonFilter and not BrowsePanel.SeasonFilter[activity:GetGroupID()] then
            return false
        end
        if categoryId == 3 then
            -- 团本面板按活动勾（一个难度一个活动），跟大秘境的SeasonFilter各管一个分类，互不影响。
            if BrowsePanel.RaidFilter and not BrowsePanel.RaidFilter[activity:GetActivityID()] then
                return false
            end
            if not GroupFilter.BossPasses(activity, GroupFilter.GetConfig(GroupFilter.RAID)) then
                return false
            end
        end
        local data = activity:GetMemberCounts()
        if data then
            -- 上面已经按activityItem.categoryId挡过分类（activityItem为空时categoryId也为空，同样挡一次）。
            if not activityItem then
                return
            end
            local activityId = activityItem.activityId
            local groupId = activity:GetGroupID()

            -- 开头已按分类挡过（自定义搜索文本混进来的别的分类也在那挡了），这里不会为真，只当保险留着。
            if categoryId ~= activity:GetCategoryID() then
                return false
            end
            -- 分类编号：任务1，地下堡121，地下城2，团队3，竞技场4，评级9，自定义6。
            if categoryId == 2 then
                local config = GroupFilter.GetConfig(GroupFilter.DUNGEON)
                if not GroupFilter.CountsPass(data, config) or not GroupFilter.LustPasses(activity, config) then
                    return false
                end
                if not CheckJobsFilter(data, 1, 1, 3, true, activity, GroupFilter.GetRoleTakeover(2)) then
                    return false
                end
            elseif categoryId == 3 then
                if not GroupFilter.CountsPass(data, GroupFilter.GetConfig(GroupFilter.RAID)) then
                    return false
                end
                if not CheckJobsFilter(data, 2, 6, 22, nil, activity, GroupFilter.GetRoleTakeover(3)) then
                    return false
                end
            elseif GroupFilter.IsPvpCategory(categoryId) then
                -- PVP面板上开着人数的话由它判，主面板三个开关那套老判定整个让开（见GroupFilter.GetRoleTakeover）。
                if not GroupFilter.CountsPass(data, GroupFilter.GetConfig(GroupFilter.PVP)) then
                    return false
                end
                if not next(GroupFilter.GetRoleTakeover(categoryId)) then
                    if categoryId == 9 then
                        if not CheckPVPJobsFilter(data, 3, 7) then
                            return false
                        end
                    elseif activityId == 6 then
                        if not CheckPVPJobsFilter(data, 1, 2) then
                            return false
                        end
                    elseif activityId == 7 then
                        if not CheckPVPJobsFilter(data, 1, 3) then
                            return false
                        end
                    end
                end
            else
                for i, v in ipairs(GetCurrentSeasonDungeons()) do
                    if groupId == v then
                        if not CheckJobsFilter(data, 1, 1, 3, true, activity) then
                            return false
                        end
                    end
                end
            end
        end

        -- 同标题屏蔽一直开着，设置页没有开关：不想用的人不去屏蔽标题就行。
        local title = activity:GetSummary()
        if BrowsePanel.IgnoreWithTitle[title] then
            local isNew = Profile:Block(leader, Profile.BLOCK_TITLE)
            if isNew and MEETINGSTONE_UI_DB.IGNORE_TIPS_LOG then
                System:Log(string.format(L['因为标题「%s」在屏蔽列表里, 队长 %s 已被自动加入屏蔽名单'], title, leader))
            end
            return false
        end
        if leaderKey and BrowsePanel.IgnoreWithLeader[leaderKey] then
            return false
        end

        if MEETINGSTONE_UI_DB['SCORE'] then
            if not activity:GetLeaderScore() or activity:GetLeaderScore() < MEETINGSTONE_UI_DB['SCORE'] then
                return false
            end
        end

        local roles = activity:GetMemberRoles()
        for i = 1, activity:GetNumMembers() do
            local entry = roles[i]
            local class = entry and entry.class
            -- 专精名等于本职业的初始占位专精（还没选专精）时，跳过这条活动。
            local initialSpec = class and INITIAL_SPEC_NAME[CLASS_ID_BY_FILE[class]]
            if entry and initialSpec and entry.specLocalized == initialSpec then
                return false
            end
        end

        -- 职业过滤在团队副本面板上不显示，团本也就不按它判，不然存档里选着的专精会变成看不见的过滤。
        -- 上面“初始”专精那条不是职业过滤的一部分，团本照样判。
        if categoryId ~= 3 and not GroupFilter.SpecPasses(activity, GroupFilter.GetConfig(GroupFilter.SPEC)) then
            return false
        end
        -- 核心过滤器（origActivityFilter）上面已经跑过同参数的Match，这里不重复跑。
        return origActivityFilter ~= nil or activity:Match(...)
    end)

    -- 赛季和职业面板
    -- 左边一列是副本，勾掉哪个就不显示哪个；右边一列是人数、嗜血、队长评分；下面是职业过滤（需要、不要，每个职业一行）。
    -- 活动类型是团队副本时整块换成团队副本面板（见UpdateSeasonFilterMode）：上面团本格，中间BOSS过滤，下面人数，
    -- 职业过滤不显示，团本也不按它判。竞技场、评级战场换成PVP面板：上面人数和队长PVP评分占满一行，下面还是同一块职业过滤。
    -- 尺寸：Inset比面板左右共窄10、上下各让出26（SimplePanelTemplate），内容离Inset边10。
    -- 宽度按当前模式的内容实测算（UpdateSeasonPanelWidth），大秘境不低于PANEL_MIN_WIDTH、团队副本和PVP不低于RAID_PANEL_MIN_WIDTH，
    -- 英文客户端字长就跟着变宽；高度按行数算。
    local PANEL_MIN_WIDTH = 380
    local RAID_PANEL_MIN_WIDTH = 280
    local INSET_WIDTH_PAD = 10
    local INSET_HEIGHT_PAD = 26 + 26
    local CONTENT_MARGIN = 10
    local SECTION_GAP = 8
    local DUNGEON_ROW_HEIGHT = 20
    local DUNGEON_COLUMN_WIDTH = 160
    -- 新过滤行的行距：行高22，留4的空。
    local EXTRA_ROW_HEIGHT = 26
    -- 职业过滤：需要、不要那行和每个职业一行的高度；圆点16加字前3的空，每列后面再留SPEC_COLUMN_GAP。
    local MODE_ROW_HEIGHT = 24
    local SPEC_ROW_HEIGHT = 20
    local RADIO_WIDTH = 16 + 3
    local SPEC_COLUMN_GAP = 8
    -- 集合石自建CheckBox的勾选框宽22，字在它右边2处开始。
    local CHECK_TEXT_LEFT = 22 + 2

    function BrowsePanel:CreateSeasonFilterPanel()
        local Dungeons = GetCurrentSeasonDungeons()
        local panel = CreateFrame('Frame', nil, self, 'SimplePanelTemplate')

        do
            GUI:Embed(panel, 'Refresh')

            panel:SetPoint('TOPLEFT', MainPanel, 'TOPRIGHT', 0, -30)
            panel:SetFrameLevel(self.ActivityList:GetFrameLevel() + 5)
            panel:EnableMouse(true)

            local closeButton = CreateFrame('Button', nil, panel, 'UIPanelCloseButton')
            do
                closeButton:SetPoint('TOPRIGHT', 0, -1)
            end

            local Label = panel:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
            do
                Label:SetPoint('TOPLEFT', 5, -10)
                Label:SetText(L['大秘境-条件过滤'])
            end
            panel.Label = Label
            panel:HookScript('OnShow', function()
                -- 建面板时专精表还没取到，职业过滤是空的，这时再建一次。
                if self.specSectionEmpty then
                    self:BuildSpecSection()
                    self:UpdateSeasonFilterMode(true)
                else
                    self:UpdateSeasonFilterMode()
                end
            end)
        end
        self.SeasonFilterPanel = panel
        panel:SetShown(false)

        self.FilterChecks = {}

        for i, groupId in ipairs(Dungeons) do
            if not self.SeasonFilter then
                self.SeasonFilter = {}
            end
            local groupInfo = C_LFGList.GetActivityGroupInfo(groupId)
            local v = groupInfo or ""

            local Box = Addon:GetClass('CheckBox'):New(panel.Inset)
            Box.Check:SetText(v)
            local text = v
            Box:SetCallback('OnChanged', function(box)
                if not self.SeasonFilter then
                    self.SeasonFilter = {}
                end
                self.SeasonFilter[groupId] = box.Check:GetChecked()
                if not box.Check:GetChecked() then
                    local clear = true
                    for k, v2 in pairs(self.SeasonFilter) do
                        if v2 then
                            clear = false
                            break
                        end
                    end
                    if clear then
                        self.SeasonFilter = nil
                    end
                end
                self.ActivityList:InvalidateFilter()
                self.ActivityList:Refresh()
            end)
            Box.dungeonName = v
            -- 副本只占左边一列，右边留给人数那几行。名字太长（英文客户端）就截断，悬停看全名。
            Box:SetWidth(DUNGEON_COLUMN_WIDTH)
            if i == 1 then
                Box:SetPoint('TOPLEFT', CONTENT_MARGIN, -CONTENT_MARGIN)
            else
                Box:SetPoint('TOPLEFT', self.FilterChecks[i - 1], 'BOTTOMLEFT')
            end
            -- 设了宽度的字默认居中，要靠左得自己设。
            local label = Box.Check:GetFontString()
            label:SetWidth(DUNGEON_COLUMN_WIDTH - CHECK_TEXT_LEFT - 2)
            label:SetJustifyH('LEFT')
            label:SetWordWrap(false)
            Box.Check:HookScript('OnEnter', function(check)
                if label:IsTruncated() then
                    GameTooltip:SetOwner(check, 'ANCHOR_RIGHT')
                    GameTooltip:SetText(v)
                    GameTooltip:Show()
                end
            end)
            Box.Check:HookScript('OnLeave', GameTooltip_Hide)

            table.insert(self.FilterChecks, Box)
        end

        -- 建面板这会儿名单可能是手写兜底（顺序和内容都可能不对），真名单到了就把面板重建一遍。
        AddSeasonDungeonsListener(function()
            if not self.SeasonFilterPanel then
                return
            end
            local fresh = GetCurrentSeasonDungeons()
            if #fresh == #Dungeons then
                local same = true
                for i, groupId in ipairs(fresh) do
                    if groupId ~= Dungeons[i] then
                        same = false
                        break
                    end
                end
                if same then
                    return
                end
            end
            local checked = {}
            for _, box in ipairs(self.FilterChecks) do
                if box.dungeonName and box.Check:GetChecked() then
                    checked[box.dungeonName] = true
                end
            end
            self.SeasonFilterPanel:Hide()
            self.SeasonFilterPanel = nil
            self.FilterChecks = {}
            self.SeasonFilter = nil
            self:CreateSeasonFilterPanel()
            for i, box in ipairs(self.FilterChecks) do
                if checked[box.dungeonName] then
                    box.Check:SetChecked(true)
                    self.SeasonFilter = self.SeasonFilter or {}
                    self.SeasonFilter[fresh[i]] = true
                end
            end
            self.ActivityList:InvalidateFilter()
            self.ActivityList:Refresh()
        end)

        -- 职业过滤接在副本列和右边那列里较高的那个底下，副本少的赛季也不会压到右边。
        -- PVP模式下接在PVP那块底下：垫块的高度和分割线的位置换模式时重设（UpdateSeasonFilterMode）。
        self:BuildDungeonExtra()
        self:BuildPvpExtra()
        self.seasonTopHeight = math.max(#Dungeons * DUNGEON_ROW_HEIGHT, self.DungeonExtra:GetHeight())
        local spacer = CreateFrame('Frame', nil, panel.Inset)
        spacer:SetPoint('TOPLEFT', CONTENT_MARGIN, -CONTENT_MARGIN)
        spacer:SetSize(1, self.seasonTopHeight)
        self.SpecSpacer = spacer
        -- 上半区和职业过滤之间一条横线，跟申请人过滤面板的分段线一个样子，画在两块中间的空当里，不占高度。
        -- 每个面板只画一次：职业过滤会单独重建（BuildSpecSection），线不跟着重建，就叠不出第二条；换模式只挪不重画。
        self.SpecSeparator = ApplicantFilterPanel.CreateSeparator(panel.Inset,
            -(CONTENT_MARGIN + self.seasonTopHeight + SECTION_GAP / 2))
        self:BuildSpecSection()

        self.SeasonFilter = nil
        local ResetFilterButton = CreateFrame('Button', nil, panel, 'UIPanelButtonTemplate')
        do
            ResetFilterButton:SetSize(160, 22)
            ResetFilterButton:SetPoint('BOTTOM', panel, 'BOTTOM', 0, 3)
            ResetFilterButton:SetText(L['重置'])
            -- 只清当前模式看得见的：团队副本面板上按重置，不该去动藏起来的职业过滤；PVP面板上按，不动大秘境的副本勾选和人数。
            -- 职业过滤大秘境和PVP两个面板共用一份，哪边重置都清。
            ResetFilterButton:SetScript('OnClick', function()
                if panel.mode == 'raid' then
                    for _, box in ipairs(self.RaidChecks) do
                        box:Clear()
                    end
                    self.RaidFilter = nil
                    self:ResetGroupFilter(GroupFilter.RAID, self.RaidExtra)
                    self:RefreshRaidBossChecks()
                else
                    if panel.mode == 'pvp' then
                        self:ResetGroupFilter(GroupFilter.PVP, self.PvpExtra)
                    else
                        for i, box in ipairs(self.FilterChecks) do
                            box:Clear()
                        end
                        self.SeasonFilter = nil
                        self:ResetGroupFilter(GroupFilter.DUNGEON, self.DungeonExtra)
                    end
                    local spec = GroupFilter.GetConfig(GroupFilter.SPEC)
                    wipe(spec.specs)
                    spec.mode = DEFAULT_CONFIG.extra.SPEC_FILTER.mode
                    self:RefreshSpecChecks()
                end
                self:UpdateTakeover()
                self:UpdateLustWarning()
                self.ActivityList:InvalidateFilter()
                self.ActivityList:Refresh()
            end)
        end

        self:BuildRaidSection()
        self:BuildRaidExtra()
        self:BuildRaidBossBlock()
        self:UpdateSeasonFilterMode(true)
    end

    -- 圆点连字一共多宽，后面再留一列的空。
    local function RadioWidth(radio)
        return RADIO_WIDTH + math.ceil(radio.label:GetStringWidth()) + SPEC_COLUMN_GAP
    end

    -- 职业过滤：需要、不要两个圈，下面每个职业一行（职业圈＋各专精的圈），样式跟申请人过滤一样，判定在GroupFilter.SpecPasses。
    -- 圈的亮暗每次都按配置重算（RefreshSpecChecks）：职业圈是推出来的，点一个专精会连带它变。
    -- 每行按自己那几个专精的字宽往右排，不按“第几个专精”对齐：按列对齐会被“野兽控制”“恶魔学识”这种长名字把整列撑宽，
    -- 德鲁伊四个专精那行再按四列铺开，整块就宽出去了。职业名那一列仍然对齐；整块宽度取最宽的一行。
    -- 专精表还没取到（一个职业都没有）时先空着，记specSectionEmpty，面板显示时再建。
    function BrowsePanel:BuildSpecSection()
        local panel = self.SeasonFilterPanel
        if self.SpecSection then
            self.SpecSection:Hide()
        end
        local t = ApplicantFilter.GetSpecTable()
        local config = GroupFilter.GetConfig(GroupFilter.SPEC)
        -- 存档里有、表里没有的专精（暴雪删了或改了编号）清掉：面板上看不见，留着会让过滤一直开着。
        if next(t.specInfo) then
            for specID in pairs(config.specs) do
                if not t.specInfo[specID] then
                    config.specs[specID] = nil
                end
            end
        end

        local CreateRadio = ApplicantFilterPanel.CreateRadio
        local section = CreateFrame('Frame', nil, panel.Inset)
        section:SetPoint('TOPLEFT', self.SpecSpacer, 'BOTTOMLEFT', 0, -SECTION_GAP)

        local need = CreateRadio(section, L['需要'])
        need:SetPoint('TOPLEFT', 0, 0)
        need:SetScript('OnClick', function()
            self:UpdateSpecFilter(function(c) c.mode = 'need' end)
        end)
        local avoid = CreateRadio(section, L['不要'])
        avoid:SetPoint('TOPLEFT', RadioWidth(need) + SPEC_COLUMN_GAP, 0)
        avoid:SetScript('OnClick', function()
            self:UpdateSpecFilter(function(c) c.mode = 'avoid' end)
        end)

        local classRadios, specRadios, rows = {}, {}, {}
        local classWidth = 0
        for _, class in ipairs(t.classes) do
            local color = RAID_CLASS_COLORS[class.classFile]
            local radio = CreateRadio(section, color and format('|c%s%s|r', color.colorStr, class.name) or class.name)
            radio:SetScript('OnClick', function()
                self:UpdateSpecFilter(function(c) ApplicantFilter.ToggleSpecs(c.specs, class.specs) end)
            end)
            classRadios[class] = radio
            classWidth = math.max(classWidth, RadioWidth(radio))
            local row = { radio = radio, specs = {}, widths = {} }
            for i, specID in ipairs(class.specs) do
                local specRadio = CreateRadio(section, t.specInfo[specID].name)
                specRadio:SetScript('OnClick', function()
                    self:UpdateSpecFilter(function(c) c.specs[specID] = not c.specs[specID] or nil end)
                end)
                specRadios[specID] = specRadio
                row.specs[i] = specRadio
                row.widths[i] = RadioWidth(specRadio)
            end
            rows[#rows + 1] = row
        end
        local width = 0
        for _, row in ipairs(rows) do
            local rowWidth = classWidth
            for _, w in ipairs(row.widths) do
                rowWidth = rowWidth + w
            end
            row.width = rowWidth
            width = math.max(width, rowWidth)
        end
        for r, row in ipairs(rows) do
            local y = -(MODE_ROW_HEIGHT + (r - 1) * SPEC_ROW_HEIGHT)
            row.radio:SetPoint('TOPLEFT', 0, y)
            local x = classWidth
            for i, specRadio in ipairs(row.specs) do
                specRadio:SetPoint('TOPLEFT', x, y)
                x = x + row.widths[i]
            end
        end
        section:SetSize(math.max(width, RadioWidth(need) + SPEC_COLUMN_GAP + RadioWidth(avoid)),
            MODE_ROW_HEIGHT + #rows * SPEC_ROW_HEIGHT)

        self.SpecSection = section
        self.specRadios = { need = need, avoid = avoid, classes = classRadios, specs = specRadios }
        self.specSectionEmpty = #t.classes == 0
        self:RefreshSpecChecks()
    end

    -- 改职业过滤的唯一入口：改完重画圆点、对一遍嗜血那行的红字，再刷列表。
    function BrowsePanel:UpdateSpecFilter(change)
        change(GroupFilter.GetConfig(GroupFilter.SPEC))
        self:RefreshSpecChecks()
        self:UpdateLustWarning()
        self.ActivityList:InvalidateFilter()
        self.ActivityList:Refresh()
    end

    function BrowsePanel:RefreshSpecChecks()
        local radios = self.specRadios
        if not radios then
            return
        end
        local config = GroupFilter.GetConfig(GroupFilter.SPEC)
        radios.need:SetChecked(config.mode == 'need')
        radios.avoid:SetChecked(config.mode == 'avoid')
        for class, radio in pairs(radios.classes) do
            radio:SetChecked(ApplicantFilter.AllSelected(config.specs, class.specs))
        end
        for specID, radio in pairs(radios.specs) do
            radio:SetChecked(config.specs[specID] == true)
        end
    end

    -- 面板宽度按当前模式算：大秘境取上半区（副本列＋右列）和职业过滤里宽的那个，不低于PANEL_MIN_WIDTH；
    -- 团队副本取团本区和下面那几行里宽的那个，不低于RAID_PANEL_MIN_WIDTH。团本这边要的宽度短得多，
    -- 两种模式合用一个宽度的话，团本面板左右会空出一大截。PVP没有副本列，取PVP那块和职业过滤里宽的那个，下限跟团本一样。
    function BrowsePanel:UpdateSeasonPanelWidth()
        local inner, minWidth
        local mode = self.SeasonFilterPanel.mode
        if mode == 'raid' then
            inner = math.max(self.raidSectionNeedWidth, self.RaidBossBlock.needWidth, self.RaidExtra.needWidth)
            minWidth = RAID_PANEL_MIN_WIDTH
        elseif mode == 'pvp' then
            inner = math.max(self.PvpExtra.needWidth, self.SpecSection:GetWidth())
            minWidth = RAID_PANEL_MIN_WIDTH
        else
            inner = math.max(DUNGEON_COLUMN_WIDTH + self.DungeonExtra.needWidth, self.SpecSection:GetWidth())
            minWidth = PANEL_MIN_WIDTH
        end
        self.SeasonFilterPanel:SetWidth(math.max(minWidth, inner + CONTENT_MARGIN * 2 + INSET_WIDTH_PAD))
    end

    -- 团本区：每个团本一行，普通、英雄、史诗三格横排，某个难度没有活动就空着那格。
    -- 勾选存在self.RaidFilter[activityId]，跟SeasonFilter一样只在本次登录有效，一个都没勾就是nil。
    local RAID_HEADER_HEIGHT = 18
    local RAID_ROW_HEIGHT = 22
    local RAID_COLUMN_WIDTH = 45
    -- 团本名和难度格之间至少留的空。
    local RAID_NAME_GAP = 8
    local RAID_COLUMN_TITLES = { PLAYER_DIFFICULTY1, PLAYER_DIFFICULTY2, PLAYER_DIFFICULTY6 }

    function BrowsePanel:SetRaidFilter(activityId, checked)
        if checked then
            self.RaidFilter = self.RaidFilter or {}
            self.RaidFilter[activityId] = true
        elseif self.RaidFilter then
            self.RaidFilter[activityId] = nil
            if not next(self.RaidFilter) then
                self.RaidFilter = nil
            end
        end
        self.ActivityList:InvalidateFilter()
        self.ActivityList:Refresh()
    end

    -- 建在当前面板上；名单变了（换赛季、登录时数据晚到）就整块重建，旧的那块藏掉。
    function BrowsePanel:BuildRaidSection()
        local panel = self.SeasonFilterPanel
        if self.RaidSection then
            self.RaidSection:Hide()
        end
        local raids = GetCurrentSeasonRaids()
        local section = CreateFrame('Frame', nil, panel.Inset)
        section:SetPoint('TOPLEFT', CONTENT_MARGIN, -CONTENT_MARGIN)
        section:SetPoint('TOPRIGHT', -CONTENT_MARGIN, -CONTENT_MARGIN)

        for column, title in ipairs(RAID_COLUMN_TITLES) do
            local text = section:CreateFontString(nil, 'ARTWORK', 'GameFontNormalSmall')
            text:SetPoint('TOP', section, 'TOPRIGHT', -(3.5 - column) * RAID_COLUMN_WIDTH, 0)
            text:SetText(title)
        end

        self.RaidChecks = {}
        local listed = {}
        -- 最长的团本名多宽，面板宽度要用。名字两头都锚着，GetStringWidth量到的可能是截断后的宽，用不受宽度限制的那个。
        local nameWidth = 0
        for i, raid in ipairs(raids) do
            local y = -(RAID_HEADER_HEIGHT + (i - 1) * RAID_ROW_HEIGHT)
            local name = section:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
            name:SetPoint('TOPLEFT', 2, y - 5)
            name:SetPoint('RIGHT', section, 'RIGHT', -3 * RAID_COLUMN_WIDTH, 0)
            name:SetJustifyH('LEFT')
            name:SetWordWrap(false)
            name:SetText(raid.name or '')
            nameWidth = math.max(nameWidth, math.ceil(name:GetUnboundedStringWidth()))
            for column = 1, 3 do
                local activityId = raid[column]
                if activityId then
                    listed[activityId] = true
                    local box = Addon:GetClass('CheckBox'):New(section)
                    box:SetSize(22, 20)
                    box:SetPoint('TOPLEFT', section, 'TOPRIGHT', -(4 - column) * RAID_COLUMN_WIDTH + (RAID_COLUMN_WIDTH - 22) / 2, y)
                    box.Check:SetChecked(self.RaidFilter and self.RaidFilter[activityId] or false)
                    box:SetCallback('OnChanged', function(b)
                        self:SetRaidFilter(activityId, b.Check:GetChecked())
                    end)
                    table.insert(self.RaidChecks, box)
                end
            end
        end
        local height = RAID_HEADER_HEIGHT + #raids * RAID_ROW_HEIGHT
        if #raids == 0 then
            local empty = section:CreateFontString(nil, 'ARTWORK', 'GameFontDisableSmall')
            empty:SetPoint('TOPLEFT', 2, -RAID_HEADER_HEIGHT - 5)
            empty:SetText(L['暂无'])
            nameWidth = math.ceil(empty:GetUnboundedStringWidth())
            height = height + RAID_ROW_HEIGHT
        end
        section:SetHeight(height)
        self.raidSectionNeedWidth = 2 + nameWidth + RAID_NAME_GAP + 3 * RAID_COLUMN_WIDTH

        -- 名单上已经没有的活动不能还勾着：勾着看不见的格子，会把团本列表整片挡掉。
        if self.RaidFilter then
            for activityId in pairs(self.RaidFilter) do
                if not listed[activityId] then
                    self.RaidFilter[activityId] = nil
                end
            end
            if not next(self.RaidFilter) then
                self.RaidFilter = nil
            end
        end

        self.RaidSection = section
        self.raidSectionHeight = height
    end

    -- 三个面板上的新过滤行。人数三行都有；嗜血、队长大秘境评分只在大秘境，队长PVP评分只在PVP。团本的BOSS过滤不是这种行，见BuildRaidBossBlock。
    -- “过滤已拒绝队伍”在通用过滤面板上（BrowsePanel.lua），这两个面板没有。
    -- 跟着面板一起建（大秘境名单到了整个面板重建时也重建），值都从存档读，重建不丢。
    -- 这些行不进FilterChecks：团队副本模式下FilterChecks整个藏掉，这些行由各自的extra框管显隐。
    local ROLE_ROW_TEXT = { tank = L['坦克人数'], healer = L['治疗人数'], damage = L['输出人数'] }

    -- 改了一行：写回存档，主面板那几个开关的置灰和嗜血那行的红字跟着对一遍，再刷列表。
    function BrowsePanel:OnGroupFilterChanged()
        self:UpdateTakeover()
        self:UpdateLustWarning()
        self.ActivityList:InvalidateFilter()
        self.ActivityList:Refresh()
    end

    local function AddRangeRow(self, extra, key, field, text, maxValue, tooltip)
        local row = Addon:GetClass('RangeCheckRow'):New(extra)
        row:SetHeight(22)
        row:SetPoint('TOPLEFT', 0, -#extra.rows * EXTRA_ROW_HEIGHT)
        row:SetPoint('RIGHT')
        row:SetText(text)
        row:SetMinMaxValues(0, maxValue)
        row:SetTooltip(text, tooltip)
        local config = GroupFilter.GetConfig(key)
        row:SetValues(config[field .. 'On'], config[field .. 'Min'], config[field .. 'Max'])
        row:SetCallback('OnChanged', function(r)
            local c = GroupFilter.GetConfig(key)
            -- 空框存false（不限）：存nil的话/reload后GetConfig会按默认值补回去，重置时pairs也遍历不到。
            local on, low, high = r:GetValues()
            if low == nil then
                low = false
            end
            if high == nil then
                high = false
            end
            c[field .. 'On'], c[field .. 'Min'], c[field .. 'Max'] = on, low, high
            self:OnGroupFilterChanged()
        end)
        row.field = field
        table.insert(extra.rows, row)
        return row
    end

    local function AddCheckRow(self, extra, text, checked, onChanged, tooltip)
        local box = Addon:GetClass('CheckBox'):New(extra)
        box:SetHeight(20)
        box:SetPoint('TOPLEFT', 0, -#extra.rows * EXTRA_ROW_HEIGHT - 1)
        box:SetPoint('RIGHT')
        box.Check:SetText(text)
        box.Check:SetChecked(checked and true or false)
        box.Check:SetHitRectInsets(0, -120, 0, 0)
        GUI:Embed(box.Check, 'Tooltip')
        box.Check:SetTooltipAnchor('ANCHOR_RIGHT')
        box.Check:SetTooltip(text, tooltip)
        box:SetCallback('OnChanged', function(b)
            onChanged(b.Check:GetChecked() and true or false)
            self:OnGroupFilterChanged()
        end)
        table.insert(extra.rows, box)
        return box
    end

    local function AddRoleRows(self, extra, key, maxValue)
        for _, item in ipairs(GroupFilter.ROLES) do
            local text = ROLE_ROW_TEXT[item.key]
            AddRangeRow(self, extra, key, item.key, text, maxValue,
                format(L['只显示%s在这个范围内的队伍。空着的一边不限；没选职责的人不计入；读不到人数时不隐藏。'], text))
        end
    end

    -- 一组行建完后对齐：区间行的标签宽取这组里最宽的字（多留2），数字框就都从同一处开始；
    -- 顺带算出这组最少要多宽（needWidth），面板宽度按它定。勾选行的字没设宽，量出来多长就占多长。
    local function FinishExtra(extra)
        local labelWidth = 0
        for _, row in ipairs(extra.rows) do
            if row.field then
                labelWidth = math.max(labelWidth, row:GetTextWidth() + 2)
            end
        end
        local needWidth = 0
        for _, row in ipairs(extra.rows) do
            if row.field then
                row:SetLabelWidth(labelWidth)
                needWidth = math.max(needWidth, row:GetWidthFor(labelWidth))
            else
                needWidth = math.max(needWidth, CHECK_TEXT_LEFT + math.ceil(row.Check:GetFontString():GetStringWidth()))
            end
        end
        extra.needWidth = needWidth
        extra:SetHeight(#extra.rows * EXTRA_ROW_HEIGHT)
    end

    -- 队长大秘境评分：从通用过滤搬过来，还是那种两行的框（勾选框带字一行，两个数字框一行）。字有七个，
    -- 做成单行那样数字框跟在字后面，右列就太宽了。高度跟FilterBox一样按60算，不按EXTRA_ROW_HEIGHT，
    -- 所以不进extra.rows（FinishExtra只认区间行和勾选行），接在那几行底下，建完把高和宽另外加给右列。
    -- 存在这组配置（key）的scoreOn、scoreMin、scoreMax，0或空那端不限，判定在GroupFilter.ScorePasses。
    -- PVP面板的队长PVP评分是同一个框，存PVP_GROUP_FILTER，判定在GroupFilter.PvpScorePasses。
    -- 大秘境框默认0-9999（打开就是这两个数），PVP框的默认值仍在PVP配置里，不在这里写。
    local SCORE_BOX_MAX = 9999
    local SCORE_BOX_HEIGHT = 60
    -- 第二行：勾选框22宽的缩进，两个60宽的数字框，中间“-”两边各空5（FilterBox.lua），“-”按8算。
    local SCORE_BOX_INPUT_WIDTH = 22 + 60 + 5 + 8 + 5 + 60

    -- 填框时数字框会一路发OnValueChanged，FilterBox跟着按数字重算勾选、发OnChanged，
    -- 不挡的话填到一半就把“有数就勾上”写回存档，存着的“关”会被冲成“开”。所以先挡住，最后再按存档设勾选。
    local function FillScoreBox(box, config)
        box.filling = true
        box.MinBox:SetText(config.scoreMin and tostring(config.scoreMin) or '')
        box.MaxBox:SetText(config.scoreMax and tostring(config.scoreMax) or '')
        box.Check:SetChecked(config.scoreOn and true or false)
        box.filling = nil
    end

    local function AddScoreBox(self, extra, key, text)
        local box = Addon:GetClass('FilterBox'):New(extra)
        box:SetPoint('TOPLEFT', 0, -#extra.rows * EXTRA_ROW_HEIGHT)
        box:SetPoint('RIGHT')
        box.Check:SetText(text)
        box.MinBox:SetMinMaxValues(0, SCORE_BOX_MAX)
        box.MaxBox:SetMinMaxValues(0, SCORE_BOX_MAX)
        box.MinBox:SetValueStep(1)
        box.MaxBox:SetValueStep(1)
        FillScoreBox(box, GroupFilter.GetConfig(key))
        -- FilterBox只要框里有非0数就自动勾（默认0-9999时，点一下框再失焦就勾了）。评分框只在值真变了才自动勾：
        -- 程序填框、失焦没改数都不动；玩家改数/清空照旧。lastMin/lastMax记当前值。
        local baseUpdateCheck = box.UpdateCheck
        box.lastMin, box.lastMax = box.MinBox:GetNumber(), box.MaxBox:GetNumber()
        function box:UpdateCheck()
            local low, high = self.MinBox:GetNumber(), self.MaxBox:GetNumber()
            if low == self.lastMin and high == self.lastMax then
                return
            end
            self.lastMin, self.lastMax = low, high
            baseUpdateCheck(self)
        end
        box:SetCallback('OnChanged', function(b)
            if b.filling then
                return
            end
            local c = GroupFilter.GetConfig(key)
            -- 空框存false（不限，存nil的话/reload后会被补回默认值），填了0就存0（0也是不限，但框里要能留住这个0）。
            local low, high = b.MinBox:GetNumber(), b.MaxBox:GetNumber()
            c.scoreOn = b.Check:GetChecked() and true or false
            c.scoreMin = b.MinBox:GetText() ~= '' and low or false
            c.scoreMax = b.MaxBox:GetText() ~= '' and high or false
            self:OnGroupFilterChanged()
        end)
        extra.ScoreBox = box
        extra.needWidth = math.max(extra.needWidth, SCORE_BOX_INPUT_WIDTH,
            CHECK_TEXT_LEFT + math.ceil(box.Check:GetFontString():GetStringWidth()))
        extra:SetHeight(#extra.rows * EXTRA_ROW_HEIGHT + SCORE_BOX_HEIGHT)
    end

    -- 大秘境面板右边那列，从副本列右边开始。
    function BrowsePanel:BuildDungeonExtra()
        local panel = self.SeasonFilterPanel
        local extra = CreateFrame('Frame', nil, panel.Inset)
        extra.rows = {}
        extra:SetPoint('TOPLEFT', CONTENT_MARGIN + DUNGEON_COLUMN_WIDTH, -CONTENT_MARGIN)
        extra:SetPoint('TOPRIGHT', -CONTENT_MARGIN, -CONTENT_MARGIN)
        AddRoleRows(self, extra, GroupFilter.DUNGEON, 5)
        local config = GroupFilter.GetConfig(GroupFilter.DUNGEON)
        extra.LustRow = AddCheckRow(self, extra, L['过滤无嗜血/英勇队伍'], config.lustOn, function(checked)
            GroupFilter.GetConfig(GroupFilter.DUNGEON).lustOn = checked
        end, L['按成员职业判断（萨满、法师、猎人、唤魔师），不代表一定开得出。成员读不到时不隐藏。'])
        FinishExtra(extra)
        AddScoreBox(self, extra, GroupFilter.DUNGEON, L['队长大秘境评分'])
        self.DungeonExtra = extra
    end

    -- PVP面板上半区：没有副本列，占满一行。人数一组配置管2v2、3v3、评级战场，评级战场一队10人，框的上限按10给。
    local PVP_MAX_MEMBERS = 10

    function BrowsePanel:BuildPvpExtra()
        local panel = self.SeasonFilterPanel
        local extra = CreateFrame('Frame', nil, panel.Inset)
        extra.rows = {}
        extra:SetPoint('TOPLEFT', CONTENT_MARGIN, -CONTENT_MARGIN)
        extra:SetPoint('TOPRIGHT', -CONTENT_MARGIN, -CONTENT_MARGIN)
        AddRoleRows(self, extra, GroupFilter.PVP, PVP_MAX_MEMBERS)
        FinishExtra(extra)
        AddScoreBox(self, extra, GroupFilter.PVP, L['队长PVP评分'])
        self.PvpExtra = extra
    end

    -- 团本格下面那几行（人数）。锚点在UpdateSeasonFilterMode里挂：团本区换赛季会整块重建，得跟着新的那块走。
    local RAID_EXTRA_GAP = 10

    function BrowsePanel:BuildRaidExtra()
        local panel = self.SeasonFilterPanel
        local extra = CreateFrame('Frame', nil, panel.Inset)
        extra.rows = {}
        AddRoleRows(self, extra, GroupFilter.RAID, 40)
        FinishExtra(extra)
        self.RaidExtra = extra
    end

    -- 团本BOSS过滤：团本格和人数那几行中间。先一行标题，括号里那句是说给玩家的：击杀记录是挂牌带的，不一定是团长本人的CD。
    -- 再按GetSeasonRaidBosses（冒险指南现取，取不到用Data.lua的兜底表）每个团本一行团本名、每个首领一个勾选框，顺序照列表；
    -- 只有一个首领的团本（基希克斯破封、潮缚石窟）列表里没有。
    -- 勾选存RAID_GROUP_FILTER.bosses，键是dungeonEncounterID，换客户端语言也认得；判定在GroupFilter.BossPasses。
    -- 列表里一个团本都没有时整块高0，人数那几行直接接在团本格下面。
    -- 列表换了（换赛季、冒险指南晚到）整块重建，旧的那块藏掉；block.version记着建的时候是哪一版（见UpdateSeasonFilterMode）。
    local BOSS_TEXT_HEIGHT = 18
    local BOSS_ROW_HEIGHT = 20
    local BOSS_MODE_HEIGHT = 20

    -- 勾选框的说明跟着已击杀/未击杀变：同一句话不能两种模式都用。
    local function BossTooltipText(config)
        if config.bossKilled then
            return L['勾上后只显示挂牌里这个首领已经击杀的队伍，勾了几个就要几个都击杀。击杀记录读不到时不隐藏。']
        end
        return L['勾上后只显示挂牌里这个首领还没击杀的队伍，勾了几个就要几个都没击杀。击杀记录读不到时不隐藏。']
    end

    function BrowsePanel:BuildRaidBossBlock()
        local panel = self.SeasonFilterPanel
        if self.RaidBossBlock then
            self.RaidBossBlock:Hide()
        end
        local raids, version = GetSeasonRaidBosses()
        local block = CreateFrame('Frame', nil, panel.Inset)
        local config = GroupFilter.GetConfig(GroupFilter.RAID)
        local checks = {}
        local y, needWidth = 0, 0
        local function AddText(text, fontObject)
            local fs = block:CreateFontString(nil, 'ARTWORK', fontObject)
            fs:SetPoint('TOPLEFT', 2, -y - 3)
            fs:SetJustifyH('LEFT')
            fs:SetText(text)
            needWidth = math.max(needWidth, 2 + math.ceil(fs:GetUnboundedStringWidth()))
            y = y + BOSS_TEXT_HEIGHT
        end
        if #raids > 0 then
            AddText(L['BOSS过滤（注意团长不一定用自己CD）'], 'GameFontNormalSmall')
            -- 已击杀/未击杀放在标题下面、团本名上面。
            local CreateRadio = ApplicantFilterPanel.CreateRadio
            local killedRadio = CreateRadio(block, L['已击杀'])
            local notKilledRadio = CreateRadio(block, L['未击杀'])
            local killedWidth = math.ceil(killedRadio.label:GetStringWidth())
            killedRadio:SetPoint('TOPLEFT', 0, -y)
            notKilledRadio:SetPoint('TOPLEFT', killedWidth + 30, -y)
            killedRadio:SetChecked(config.bossKilled == true)
            notKilledRadio:SetChecked(config.bossKilled ~= true)
            local function SetBossKilled(value)
                GroupFilter.GetConfig(GroupFilter.RAID).bossKilled = value and true or false
                self:RefreshRaidBossChecks()
                self:OnGroupFilterChanged()
            end
            killedRadio:SetScript('OnClick', function() SetBossKilled(true) end)
            notKilledRadio:SetScript('OnClick', function() SetBossKilled(false) end)
            block.killedRadio, block.notKilledRadio = killedRadio, notKilledRadio
            needWidth = math.max(needWidth, 2 + killedWidth + 30 + 19
                + math.ceil(notKilledRadio.label:GetStringWidth()))
            y = y + BOSS_MODE_HEIGHT
        end
        for _, raid in ipairs(raids) do
            AddText(format(L['%s：'], C_LFGList.GetActivityGroupInfo(raid.groupId) or raid.name or ''), 'GameFontHighlightSmall')
            for _, boss in ipairs(raid.bosses) do
                local name = GroupFilter.BossName(boss)
                local box = Addon:GetClass('CheckBox'):New(block)
                box:SetHeight(BOSS_ROW_HEIGHT)
                box:SetPoint('TOPLEFT', 0, -y)
                box:SetPoint('RIGHT')
                box.Check:SetText(name)
                box.Check:SetChecked(config.bosses[boss.id] == true)
                local textWidth = math.ceil(box.Check:GetFontString():GetStringWidth())
                box.Check:SetHitRectInsets(0, -(2 + textWidth), 0, 0)
                GUI:Embed(box.Check, 'Tooltip')
                box.Check:SetTooltipAnchor('ANCHOR_RIGHT')
                box.Check:SetTooltip(name, BossTooltipText(config))
                box:SetCallback('OnChanged', function(b)
                    GroupFilter.GetConfig(GroupFilter.RAID).bosses[boss.id] = b.Check:GetChecked() and true or nil
                    self:OnGroupFilterChanged()
                end)
                box.bossId = boss.id
                checks[#checks + 1] = box
                needWidth = math.max(needWidth, CHECK_TEXT_LEFT + textWidth)
                y = y + BOSS_ROW_HEIGHT
            end
        end
        block:SetHeight(y)
        block.needWidth = needWidth
        block.checks = checks
        block.version = version
        self.RaidBossBlock = block
    end

    -- 勾选框按存档重画（重置/切模式以后），说明也跟着模式换。
    function BrowsePanel:RefreshRaidBossChecks()
        local config = GroupFilter.GetConfig(GroupFilter.RAID)
        local bosses = config.bosses
        local desc = BossTooltipText(config)
        for _, box in ipairs(self.RaidBossBlock.checks) do
            box.Check:SetChecked(bosses[box.bossId] == true)
            box.Check:SetTooltip(box.Check:GetText(), desc)
        end
        local block = self.RaidBossBlock
        if block.killedRadio then
            block.killedRadio:SetChecked(config.bossKilled == true)
            block.notKilledRadio:SetChecked(config.bossKilled ~= true)
        end
    end

    -- 重置：这组的勾选全关、数字回到默认值；老存档里已经没有控件的键（Boss击杀数的bossOn那几个）清掉。
    function BrowsePanel:ResetGroupFilter(key, extra)
        local config = GroupFilter.GetConfig(key)
        local defaults = DEFAULT_CONFIG.extra[key]
        for k in pairs(config) do
            local v = defaults[k]
            -- 子表（团本的bosses）给一张新的空表：把DEFAULT_CONFIG里那张交出去，之后勾选就直接改到默认值上了。
            if type(v) == 'table' then
                v = {}
            end
            config[k] = v
        end
        for _, row in ipairs(extra.rows) do
            if row.field then
                row:SetValues(config[row.field .. 'On'], config[row.field .. 'Min'], config[row.field .. 'Max'])
            end
        end
        if extra.LustRow then
            extra.LustRow.Check:SetChecked(config.lustOn)
        end
        if extra.ScoreBox then
            FillScoreBox(extra.ScoreBox, config)
        end
    end

    -- 嗜血那行：只在“职业过滤不要四个嗜血职业的全部专精＋过滤无嗜血”这个组合下标红、换说明（见GroupFilter.IsLustContradiction）。
    -- 换字体对象而不是SetTextColor：按钮换状态时会按字体对象重设颜色，直接改色一悬停就没了。
    function BrowsePanel:UpdateLustWarning()
        local row = self.DungeonExtra and self.DungeonExtra.LustRow
        if not row then
            return
        end
        local warn = GroupFilter.IsLustContradiction()
        if row.lustWarning == warn then
            return
        end
        row.lustWarning = warn
        local check = row.Check
        check:SetNormalFontObject(warn and 'GameFontRedSmall' or 'GameFontHighlightSmall')
        check:SetHighlightFontObject(warn and 'GameFontRedSmall' or 'GameFontNormalSmall')
        if warn then
            check:SetTooltip(L['过滤无嗜血/英勇队伍'], L['你同时在职业过滤里选了不要萨满、法师、猎人、唤魔师的全部专精，再过滤无嗜血就一个队伍都不剩。'])
        else
            check:SetTooltip(L['过滤无嗜血/英勇队伍'], L['按成员职业判断（萨满、法师、猎人、唤魔师），不代表一定开得出。成员读不到时不隐藏。'])
        end
    end

    -- 主面板“坦克”“治疗”“输出”三个开关：当前分类的新面板上开着同一职责的人数区间时置灰，
    -- 判定也不算它们（CheckJobsFilter的takeover），存档里的勾选不动。三项都被接管时“多选-或”没有作用对象，也置灰。
    local TAKEOVER_SWITCHES = {
        { role = 'TANK', db = 'FILTER_TANK', field = 'tank' },
        { role = 'HEALER', db = 'FILTER_HEALTH', field = 'healer' },
        { role = 'DAMAGER', db = 'FILTER_DAMAGE', field = 'damage' },
    }

    function BrowsePanel:UpdateTakeover()
        local boxes = self.MemberFilterBoxes
        if not boxes then
            return
        end
        local item = self.ActivityDropdown:GetItem()
        local categoryId = item and item.categoryId
        local takeover = GroupFilter.GetRoleTakeover(categoryId)
        local pvp = GroupFilter.IsPvpCategory(categoryId)
        local panelName = categoryId == 3 and L['团队副本'] or pvp and L['PVP'] or L['大秘境']
        -- PVP面板开一行就三项全接管（GroupFilter.GetRoleTakeover），说明不点名是哪一行。
        local pvpText = pvp and format(L['%s面板上开着人数过滤，这一项暂时不生效'], panelName)
        local taken = 0
        for _, sw in ipairs(TAKEOVER_SWITCHES) do
            local box = boxes[sw.db]
            if takeover[sw.role] then
                taken = taken + 1
                box:Disable()
                box:SetTooltip(L['说明'], pvpText or format(L['%s面板的「%s」开着，这一项暂时不生效'], panelName, ROLE_ROW_TEXT[sw.field]))
            else
                box:Enable()
                box:SetTooltip(L['说明'], box.defaultTooltip)
            end
        end
        local multy = boxes.FILTER_MULTY
        if taken == #TAKEOVER_SWITCHES then
            multy:Disable()
            multy:SetTooltip(L['说明'], pvpText or format(L['%s面板上三个人数都开着，这一项暂时不生效'], panelName))
        else
            multy:Enable()
            multy:SetTooltip(L['说明'], multy.defaultTooltip)
        end
    end

    -- 三种模式：团队副本（分类3）是raid，竞技场和评级战场（分类4、9）是pvp，别的分类一律dungeon（自定义PvP也算），
    -- 所以按钮写什么、点开就是什么。各模式各存各的勾选，切来切去都还在。force：上半区刚重建过，没切模式也要重新锚、重算高度。
    local MODE_TEXT = {
        dungeon = { button = L['大秘境'], tooltip = L['大秘过滤'], title = L['大秘境-条件过滤'] },
        raid = { button = L['团队副本'], tooltip = L['团本过滤'], title = L['团队副本-条件过滤'] },
        pvp = { button = L['PVP'], tooltip = L['PVP过滤'], title = L['PVP-条件过滤'] },
    }

    local function SeasonFilterModeFor(categoryId)
        if categoryId == 3 then
            return 'raid'
        elseif GroupFilter.IsPvpCategory(categoryId) then
            return 'pvp'
        end
        return 'dungeon'
    end

    function BrowsePanel:UpdateSeasonFilterMode(force)
        local panel = self.SeasonFilterPanel
        if not panel then
            return
        end
        local item = self.ActivityDropdown:GetItem()
        local mode = SeasonFilterModeFor(item and item.categoryId)
        -- 团本模式下BOSS过滤的列表换过版本（冒险指南这次才读到、或者读到的跟兜底表不一样）就重建那块，再按新高度重排。
        if mode == 'raid' and self.RaidBossBlock.version ~= select(2, GetSeasonRaidBosses()) then
            self:BuildRaidBossBlock()
            force = true
        end
        local text = MODE_TEXT[mode]
        local button = self.SeasonFilterButton
        if button then
            button:SetText(text.button)
            button:SetTooltip(text.tooltip)
        end
        self:UpdateTakeover()
        if panel.mode == mode and not force then
            return
        end
        panel.mode = mode
        panel.Label:SetText(text.title)
        local raid, pvp = mode == 'raid', mode == 'pvp'
        -- 副本框和右列只在大秘境；分割线和职业过滤大秘境、PVP都有，团队副本面板上不显示。
        for _, box in ipairs(self.FilterChecks) do
            box:SetShown(mode == 'dungeon')
        end
        self.DungeonExtra:SetShown(mode == 'dungeon')
        self.PvpExtra:SetShown(pvp)
        self.SpecSection:SetShown(not raid)
        self.SpecSeparator:SetShown(not raid)
        self.RaidSection:SetShown(raid)
        self.RaidExtra:SetShown(raid)
        self.RaidBossBlock:SetShown(raid)

        self:UpdateSeasonPanelWidth()
        if raid then
            -- 团本格 → BOSS过滤 → 人数，各隔RAID_EXTRA_GAP；BOSS过滤那块高0时不多隔。
            local block = self.RaidBossBlock
            local blockGap = block:GetHeight() > 0 and RAID_EXTRA_GAP or 0
            block:ClearAllPoints()
            block:SetPoint('TOPLEFT', self.RaidSection, 'BOTTOMLEFT', 0, -RAID_EXTRA_GAP)
            block:SetPoint('TOPRIGHT', self.RaidSection, 'BOTTOMRIGHT', 0, -RAID_EXTRA_GAP)
            self.RaidExtra:ClearAllPoints()
            self.RaidExtra:SetPoint('TOPLEFT', block, 'BOTTOMLEFT', 0, -blockGap)
            self.RaidExtra:SetPoint('TOPRIGHT', block, 'BOTTOMRIGHT', 0, -blockGap)
            panel:SetHeight(INSET_HEIGHT_PAD + CONTENT_MARGIN * 2
                + self.raidSectionHeight + RAID_EXTRA_GAP + block:GetHeight() + blockGap + self.RaidExtra:GetHeight())
        else
            -- 职业过滤接在垫块底下，垫块跟当前上半区一样高；那条线跟着挪到两块中间。
            local top = pvp and self.PvpExtra:GetHeight() or self.seasonTopHeight
            self.SpecSpacer:SetHeight(top)
            ApplicantFilterPanel.PlaceSeparator(self.SpecSeparator, -(CONTENT_MARGIN + top + SECTION_GAP / 2))
            panel:SetHeight(INSET_HEIGHT_PAD + CONTENT_MARGIN * 2 + top + SECTION_GAP + self.SpecSection:GetHeight())
        end
        self:UpdateLustWarning()
    end

    -- 成员和分数勾选
    -- 建好的框按存档键挂在MemberFilterBoxes上，置灰时要找回来（UpdateTakeover）。
    -- 开关存在存档根上，读写走Profile:GetExtra/SetExtra；改了以后列表由BrowsePanel收MEETINGSTONE_EXTRA_CHANGED去刷。
    local function CreateMemberFilter(self, point, MainPanel, x, text, DB_Name, tooltip)
        local TCount = GUI:GetClass('CheckBox'):New(self)
        do
            TCount:SetSize(24, 24)
            TCount:SetPoint(point, MainPanel, x, 3)
            TCount:SetText(text)
            TCount:SetChecked(Profile:GetExtra(DB_Name))
            TCount:SetScript('OnClick', function()
                Profile:SetExtra(DB_Name, not Profile:GetExtra(DB_Name))
            end)
        end
        if tooltip then
            GUI:Embed(TCount, 'Tooltip')
            TCount:SetTooltip(L["说明"], tooltip)
            TCount:SetTooltipAnchor("ANCHOR_BOTTOMRIGHT")
            -- 置灰时也要能看说明。
            TCount:SetMotionScriptsWhileDisabled(true)
            TCount.defaultTooltip = tooltip
        end
        self.MemberFilterBoxes = self.MemberFilterBoxes or {}
        self.MemberFilterBoxes[DB_Name] = TCount
    end

    -- SCORE开着时存分数下限（数字），关了存false；读的地方nil和false一样都当关。
    -- 放在底栏“同职过滤”右边，锚在它的字后面：字多长（英文、繁中）都跟着往右排，不会叠上去。
    -- 右下角的活动总数左边界接在这个框的字后面（见下），受限时那句黄字太长就截断，不跟它叠。
    local function CreateScoreFilter(self, text, score)
        local DB_Name = 'SCORE'
        local filterScoreCheckBox = GUI:GetClass('CheckBox'):New(self)
        do
            filterScoreCheckBox:SetSize(24, 24)
            filterScoreCheckBox:SetPoint('LEFT', self.MemberFilterBoxes.FILTER_JOB.Text, 'RIGHT', 10, 0)
            filterScoreCheckBox:SetText(text)
            filterScoreCheckBox:SetChecked(Profile:GetExtra(DB_Name))
            filterScoreCheckBox:SetScript("OnClick", function()
                if Profile:GetExtra(DB_Name) then
                    Profile:SetExtra(DB_Name, false)
                else
                    Profile:SetExtra(DB_Name, score)
                end
            end)
            GUI:Embed(filterScoreCheckBox, 'Tooltip')
            filterScoreCheckBox:SetTooltip(L["说明"], L["过滤队长是0分的队伍, 可能有助于减少广告"])
            filterScoreCheckBox:SetTooltipAnchor("ANCHOR_TOPLEFT")
        end
        self.ActivityTotals:SetPoint('LEFT', filterScoreCheckBox.Text, 'RIGHT', 10, 0)
        self.ActivityTotals:SetWordWrap(false)
    end

    function BrowsePanel:CreateSeasonFilterButton()
        self.RefreshButton:SetPoint('TOPRIGHT', MainPanel, 'TOPRIGHT', -180, -38)
        local button = CreateFrame('Button', nil, self, 'UIMenuButtonStretchTemplate')
        do
            GUI:Embed(button, 'Tooltip')
            button:SetTooltipAnchor('ANCHOR_RIGHT')
            button:SetTooltip(L['大秘过滤'])
            button:SetSize(83, 31)
            button:SetPoint('LEFT', self.RefreshButton, 'RIGHT', 0, 0)
            button:SetText(L['大秘境'])
            button:SetNormalFontObject('GameFontNormal')
            button:SetHighlightFontObject('GameFontHighlight')
            button:SetDisabledFontObject('GameFontDisable')

            button:SetScript('OnClick', function()
                self:UpdateSeasonFilterMode()
                self:SwitchPanel(self.SeasonFilterPanel)
            end)
        end
        self.SeasonFilterButton = button
        self:UpdateSeasonFilterMode()
        self.AdvButton:SetPoint('LEFT', button, 'RIGHT', 0, 0)
        self.AdvButton:SetScript('OnClick', function()
            self:SwitchPanel(self.AdvFilterPanel)
        end)

        CreateMemberFilter(self, 'BOTTOMLEFT', MainPanel, 70, L['坦克'], 'FILTER_TANK', L["隐藏已有坦克职业的队伍，允许多选"])
        CreateMemberFilter(self, 'BOTTOMLEFT', MainPanel, 130, L['治疗'], 'FILTER_HEALTH', L["隐藏已有治疗职业的队伍，允许多选"])
        CreateMemberFilter(self, 'BOTTOMLEFT', MainPanel, 190, L['输出'], 'FILTER_DAMAGE', L["隐藏输出职业满的队伍，允许多选"])
        CreateMemberFilter(self, 'BOTTOMLEFT', MainPanel, 250, L['多选-"或"条件'], 'FILTER_MULTY',
            L['勾选时，显示需求任意一个左侧打钩职责的队伍。\n不勾选时，只显示同时需求左侧打钩职责的队伍。'])

        CreateMemberFilter(self, 'BOTTOM', MainPanel, 80, L['同职过滤'], 'FILTER_JOB',
            string.format(L["五人副本时，隐藏已有同职责%s的队伍"], UnitClass("player")))
        CreateScoreFilter(self, L['过滤队长0分队伍'], 1)
        self:UpdateTakeover()
        -- 这格留空：这排的框都直接锚在MainPanel上，没有谁锚着它。
    end

    function BrowsePanel:InitSeasonFilter()
        self:CreateSeasonFilterPanel()
        self:CreateSeasonFilterButton()
        -- 只登记一次：大秘境名单到了会把整个面板重建，那条路里CreateSeasonFilterPanel自己会重建团本区。
        AddSeasonRaidsListener(function()
            if not self.SeasonFilterPanel then
                return
            end
            self:BuildRaidSection()
            self:UpdateSeasonFilterMode(true)
            self.ActivityList:InvalidateFilter()
            self.ActivityList:Refresh()
        end)
    end

    -- 行右键菜单
    function BrowsePanel:ToggleActivityMenu(anchor, activity)
        local usable, reason = self:CheckSignUpStatus(activity)

        GUI:ToggleMenu(anchor, {
            {
                text = activity:GetName(), isTitle = true, notCheckable = true
            },
            {
                text = L['申请加入'],
                func = function()
                    self:SignUp(activity)
                end,
                disabled = not usable or activity:IsDelisted() or activity:IsApplication(),
                -- 标题跟菜单项同字，只在有原因可说（申请不了）时带上，能申请时悬停什么都不弹。
                tooltipTitle = reason and not (activity:IsDelisted() or activity:IsApplication()) and L['申请加入'],
                tooltipText = reason,
                tooltipWhileDisabled = true,
                tooltipOnButton = true,
            },
            {
                text = WHISPER_LEADER,
                func = function()
                    -- 同申请人右键的密语：先用新接口，旧名只在暴雪兼容层里有。
                    (ChatFrameUtil and ChatFrameUtil.SendTell or ChatFrame_SendTell)(activity:GetLeader())
                end,
                disabled = not activity:GetLeader(), -- or not activity:IsApplication(),
                tooltipTitle = not activity:IsApplication() and WHISPER,
                tooltipText = not activity:IsApplication() and LFG_LIST_MUST_SIGN_UP_TO_WHISPER,
                tooltipOnButton = true,
                tooltipWhileDisabled = true,
            },
            {
                text = LFG_LIST_REPORT_GROUP_FOR,
                func = function()
                    -- 只打开举报框，跟暴雪自己的右键菜单一样。别顺手刷新暴雪那张藏着的搜索页：
                    -- 刷的不是我们的列表，还会以插件身份改写暴雪搜索页的字段，受限时排序回调还会比较secret。
                    LFGList_ReportListing(activity:GetID(), activity:GetLeader());
                end,
            },
            {
                text = L['屏蔽队长'],
                func = function()
                    Profile:Block(activity:GetLeader(), Profile.BLOCK_LEADER, L['队长'])
                end,
            },
            {
                text = L['屏蔽同标题玩家'],
                func = function()
                    local title = activity:GetSummary() -- or activity:GetComment()
                    -- 拿不到标题就别往下走：secret会被清成nil，nil当表键会直接报“table index is nil”。
                    -- 判空和提示都在Profile:BlockTitle里，Shift+左键走同一条路。
                    if not title or title == '' then
                        return
                    end
                    if MEETINGSTONE_UI_DB.IGNORE_TIPS_LOG then
                        print(L['添加过滤：'], title)
                    end
                    Profile:BlockTitle(title)
                end,
            },
            {
                text = L['复制队长名字'],
                func = function()
                    local name = activity:GetLeader()
                    GUI:CallUrlDialog(name)
                end,
            },
            { text = CANCEL },
        }, 'cursor')
    end

    -- 列表右边那几个面板一次只开一个。
    function BrowsePanel:SwitchPanel(panel)
        local list = {
            self.SeasonFilterPanel,
            self.AdvFilterPanel,
        }
        for i, v in ipairs(list) do
            if v == panel then
                v:SetShown(not v:IsShown())
            else
                v:SetShown(false)
            end
        end
    end


    BrowsePanel:InitSeasonFilter()

    -- 粉丝图标
    -- 队伍里有人在粉丝名单上（名单来自整合包）就给列表那行挂图标。
    -- 没装整合包时整段不装（FanList.Enabled）：图标列不包、每行不判粉丝、悬停提示不挂。之后整合包才加载的，
    -- FanList那边收到ADDON_LOADED再回调这里补装；名单就绪那一下会重画可见行，图标会出来。
    local function InstallLaonong()
        local LAONONG_ICON = [[Interface\AddOns\MeetingStone\Media\laonong]]

        -- 名单版本：名单就绪时加1，让就绪前算出来的空结果自动作废，不用整张清空。
        local laonongVersion = 1

        local laonongCache = setmetatable({}, {__mode = "k"})

        -- 粉丝名单要登录后过一会儿才填好，没好之前查不到人不算数，不能记进缓存，
        -- 不然那些行会一直停在好友或战网图标上，永远轮不到粉丝图标。
        local donatorsReady = false

        -- 名单就绪只会走到一次：顺手把当前可见的那几行重画一遍，让登录时先画出来的旧图标当场纠正。
        -- 别调Refresh()，它会把列表滚回顶部；buttons是公开接口，FireFormat只重算这一行。
        local function SetDonatorsReady()
            if donatorsReady then return end
            donatorsReady = true
            laonongVersion = laonongVersion + 1
            if FanList then FanList.Invalidate() end
            if not BrowsePanel or not BrowsePanel.ActivityList then return end
            local buttons = BrowsePanel.ActivityList.buttons
            if not buttons then return end
            for i = 1, #buttons do
                local row = buttons[i]
                if row then row:FireFormat() end
            end
        end

        -- 延迟调整合包的粉丝表接口填players，避免初始化冲突。
        C_Timer.After(8, function()
            if type(U1Donators) ~= "table" then
                SetDonatorsReady()
                return
            end
            if type(U1Donators.players) == "table" then
                local n = 0
                for _ in pairs(U1Donators.players) do n = n + 1; break end
                if n > 0 then
                    SetDonatorsReady()
                    return
                end
            end
            pcall(function()
                local f
                if U1Donators.CreateFrame then f = U1Donators:CreateFrame() end
                if f then f:Hide() end
            end)
            -- 名单到这会儿要么本来就填好了，要么刚补填过，之后的判断可以记缓存了。
            SetDonatorsReady()
        end)

        local function HasLaonongFan(activity)
            if not activity then return false end
            -- 缓存键用队伍成员版本号，别用revision：年龄字段每秒把revision推一次，用它等于每秒给每一行重算一遍，
            -- 每次白读一张GetSearchResultInfo大表。成员名单本来就按rosterVersion缓存，按revision重算也不会更新鲜。
            local rev
            if activity.GetRosterVersion then rev = activity:GetRosterVersion() end
            rev = rev or 0
            local cache = laonongCache[activity]
            -- 缓存一直有效，直到队伍成员变了（rosterVersion变）或名单就绪（version变）。
            if cache then
                if cache.rev == rev and cache.version == laonongVersion then return cache.fan end
            else
                cache = { rev = rev, version = laonongVersion, fan = false }
                laonongCache[activity] = cache
            end
            -- 名单还没好时结果不算数，但也要按这支队记一次，不记的话每次重画都要把整队成员重查一遍。
            if not donatorsReady then
                return false
            end

            -- 成员名单走FanList（和tooltip共用一份缓存，一趟读全队），这里只做判定。
            -- 队员名不带服务器，只能按名字查；队长的名字单独补一次，粉丝自己开的队才不会漏。
            local names = FanList.GetMemberNames(activity)
            -- 每次重算都从没有开始：只置真不置假的话，粉丝退队后图标一直挂着。
            cache.fan = false
            if names then
                for i = 1, #names do
                    if FanList.IsFanName(names[i]) then
                        cache.fan = true
                        break
                    end
                end
            end
            -- 成员表里队长那条不一定有名字；粉丝自己开的队要单独查一次队长，不然永远不亮。
            -- 队长名也可能不带服务器，IsFan 会按玩家本服补，同服队长照样能认出来。
            local leader = activity.GetLeader and activity:GetLeader()
            if leader and FanList.IsFan(leader) then
                cache.fan = true
            end
            -- 名单读全了才记版本。受限时成员读不到，残缺结果记下来的话，离开受限后只要这条结果没再刷新，
            -- 图标就一直不出来。FanList那层也是同一条规矩：残缺结果不留档。
            -- 已经是粉丝的队（队长命中）可以先记，成员表缺名字不妨碍这个结论。
            local numMembers = activity.GetNumMembers and activity:GetNumMembers()
            if cache.fan or (names and not issecretvalue(numMembers) and type(numMembers) == 'number' and #names >= numMembers) then
                cache.rev, cache.version = rev, laonongVersion
            else
                cache.rev = nil
            end
            return cache.fan
        end

        -- 包装图标列的iconHandler：粉丝图标高于好友，低于自己、队伍、已申请、金牌、银牌。
        local oldIconHandler = BrowsePanel.ActivityList.sortButtons[1].iconHandler
        BrowsePanel.ActivityList.sortButtons[1].iconHandler = function(activity)
            if activity:IsUnusable() then return end

            -- 自己、队伍、已申请、金牌、银牌沿用原图标。
            if activity:IsSelf() or activity:IsInActivity() or activity:IsApplication()
                or activity:IsGoldLeader() or activity:IsSilverLeader() then
                return oldIconHandler(activity)
            end

            -- 粉丝图标优先于好友和战网图标（同一个人两个身份时也走这里）。字体色不归它管，
            -- 蓝色是核心在标题列按好友身份给的（IsAnyFriend），两边互不影响。
            if HasLaonongFan(activity) then
                return LAONONG_ICON, 0, 1, 0, 1
            end

            return oldIconHandler(activity)
        end

        -- 粉丝图标的tooltip。核心在同一个事件上挂了金银牌导师的tooltip，一个事件名只能存一个回调，
        -- 所以先把原回调取出来，在新回调里接着调。
        local ActivityList = BrowsePanel.ActivityList
        local origGridEnter = ActivityList.events and ActivityList.events['OnGridEnter_@']
        ActivityList:SetCallback('OnGridEnter_@', function(view, button, activity)
            if origGridEnter then
                origGridEnter(view, button, activity)
            end
            if activity:IsSelf() or activity:IsInActivity() or activity:IsApplication() then return end
            if activity:IsGoldLeader() or activity:IsSilverLeader() then return end
            if HasLaonongFan(activity) then
                GameTooltip:SetOwner(button.Icon, 'ANCHOR_RIGHT')
                GameTooltip:SetText(L['老农粉丝'], 1, 0.82, 0)
                GameTooltip:Show()
            end
        end)
    end
    FanList.OnEnabled(InstallLaonong)
end

-- 加载门：Run()要等存档全局加载、BrowsePanel.ActivityList建好，怎么等见Main.lua的Addon:OnLoadedReady。
Addon:OnLoadedReady(Run)
