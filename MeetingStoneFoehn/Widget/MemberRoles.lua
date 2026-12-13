BuildEnv(...)

-- 成员列：集合石列表里的成员格（MemberDisplay），以及挂在暴雪枚举更新上的职责、职业图标自绘。

-- 成员格（集合石自己的列表）
MemberDisplay = Addon:NewClass('MemberDisplay', UI:GetClass('ListCell'))

-- 浏览列表成员格的枚举帧。头像上的逃兵三角只在这些帧上藏（见ReplaceGroupRoles）。
-- 别拿“不在LFGListFrame下”来认：建队页的“队伍配置”（CreatePanel）也用这个模板、也走钩子，那里显示的是自己队伍，三角是对的。
local browseEnumerates = {}

function MemberDisplay:Constructor()
    local DataDisplay = CreateFrame('Frame', nil, self, 'LFGListGroupDataDisplayTemplate') do
        DataDisplay:SetPoint('CENTER')
        DataDisplay.RoleCount.DamagerCount:SetWidth(20)
        DataDisplay.RoleCount.HealerCount:SetWidth(18)
        DataDisplay.RoleCount.TankCount:SetWidth(18)
        DataDisplay.PlayerCount.Count:SetWidth(20)
        browseEnumerates[DataDisplay.Enumerate] = true
    end

    self.DataDisplay = DataDisplay
end

-- 显示类型优先用活动对象上存的那份：这条路上GetActivityInfo经常拿不到，只靠它的话整列就不刷新了。
-- categoryID 121得按逐个成员枚举画（职责图标画不出职业和专精），按活动定义判，换队伍不会失效。
-- 121具体是哪一类官方文档没写，它的活动ID跟地下堡是同一批。
local function ResolveDisplayType(activity, activityID)
    local info = GetActivityInfo(activityID)
    if info and info.categoryID == 121 then
        return Enum.LFGListDisplayType.RoleEnumerate, info
    end
    if activity and type(activity.GetDisplayType) == 'function' then
        local dt = activity:GetDisplayType()
        if dt then
            return dt, info
        end
    end
    if info then
        return info.displayType, info
    end
end

-- 显示类型由调用方先算好传进来（MemberDisplay:SetActivity要靠它决定读不读成员表）。
local function LFGListGroupDataDisplay_Update(self, displayType, info, displayData, disabled)
    if not displayType then
        self.RoleCount:Hide()
        self.Enumerate:Hide()
        self.PlayerCount:Hide()
        return
    end
    local maxPlayers = (info and info.maxNumPlayers) or 5
    if displayType == Enum.LFGListDisplayType.RoleCount or displayType == Enum.LFGListDisplayType.HideAll then
        self.RoleCount:Show()
        self.Enumerate:Hide()
        self.PlayerCount:Hide()
        LFGListGroupDataDisplayRoleCount_Update(self.RoleCount, displayData, disabled)
    elseif displayType == Enum.LFGListDisplayType.RoleEnumerate then
        self.RoleCount:Hide()
        self.Enumerate:Show()
        self.PlayerCount:Hide()
        LFGListGroupDataDisplayEnumerate_Update(self.Enumerate, maxPlayers, displayData, disabled, LFG_LIST_GROUP_DATA_ROLE_ORDER)
    elseif displayType == Enum.LFGListDisplayType.ClassEnumerate then
        self.RoleCount:Hide()
        self.Enumerate:Show()
        self.PlayerCount:Hide()
        LFGListGroupDataDisplayEnumerate_Update(self.Enumerate, maxPlayers, displayData, disabled, LFG_LIST_GROUP_DATA_CLASS_ORDER)
    elseif displayType == Enum.LFGListDisplayType.PlayerCount then
        self.RoleCount:Hide()
        self.Enumerate:Hide()
        self.PlayerCount:Show()
        LFGListGroupDataDisplayPlayerCount_Update(self.PlayerCount, displayData, disabled)
    else
        self.RoleCount:Hide()
        self.Enumerate:Hide()
        self.PlayerCount:Hide()
    end
end

function MemberDisplay:SetActivity(activity)
    local resultID = activity:GetID()
    -- 走活动对象的缓存取计数表（过滤器同一轮刚取过那张），别在这另建一张。
    local displayData
    if type(activity.GetMemberCounts) == 'function' then
        displayData = activity:GetMemberCounts()
    else
        displayData = C_LFGList.GetSearchResultMemberCounts(resultID)
    end
    if not displayData then
        self.DataDisplay:Hide()
        return
    end

    -- 别加"签名没变就跳过重画"的守卫：同一支队伍连续渲染时签名不变，下面LFGListGroupDataDisplay_Update
    -- 就一次都不跑，成员列只画第一次。开销大头是现建计数表，上面走GetMemberCounts已经省掉了。
    local disabled = activity:IsDelisted() or activity:IsApplicationFinished() or activity:IsExpired()

    self.resultID = resultID
    -- 给ReplaceGroupRoles备一份整队成员缓存，省得每次重画现读5个成员（每个都要过一次C接口建表）。
    -- 钩子从收到的帧往上找带activity的祖先，DataDisplay和它的父帧（就是这一格，见Constructor）各挂一份：
    -- 父子层级是暴雪模板定的，猜错一级就静默失效。
    -- 只有逐个成员画（RoleEnumerate、ClassEnumerate）才会走到那个钩子；团本这种按职责计数画的用不到成员表，不读，
    -- 格子上照样挂上nil（格子会被别的队伍复用，别留着上一支队的成员）。
    local displayType, info = ResolveDisplayType(activity, activity:GetActivityID())
    local memberRows
    if (displayType == Enum.LFGListDisplayType.RoleEnumerate or displayType == Enum.LFGListDisplayType.ClassEnumerate)
        and type(activity.GetMemberRoles) == 'function' then
        memberRows = activity:GetMemberRoles()
    end
    if self.DataDisplay then
        self.DataDisplay.activity = activity
        self.DataDisplay.memberRows = memberRows
    end
    self.activity = activity
    self.memberRows = memberRows
    LFGListGroupDataDisplay_Update(self.DataDisplay, displayType, info, displayData, disabled)
    self.DataDisplay:Show()
end

-- 成员列自绘（挂在暴雪的枚举更新上）
local IsAddOnLoaded = C_AddOns.IsAddOnLoaded
local wipe = wipe

-- 来自社区
local RoleIconTextures = {
	[1] = "Interface/AddOns/MeetingStoneFoehn/Media/SunUI/TANK.tga",
	[2] = "Interface/AddOns/MeetingStoneFoehn/Media/SunUI/Healer.tga",
	[3] = "Interface/AddOns/MeetingStoneFoehn/Media/SunUI/DPS.tga",
}
local classNameToSpecIcon = {}
local classNameToSpecId = {}
for classID = 1, 13 do
	local classFile = select(2, GetClassInfo(classID)) -- "WARRIOR"
	if classFile then
		for specIndex = 1, 4 do
			local specId, localizedSpecName, _, icon = GetSpecializationInfoForClassID(classID, specIndex)
			if specId and localizedSpecName and icon then
				classNameToSpecIcon[classFile..localizedSpecName] = icon
				classNameToSpecId[classFile..localizedSpecName] = specId
			end
		end
	end
end

-- 下面画职责圈、职业图标和队长王冠，写法来自NDui。
local select = select
local sort = sort

local UnitClass = UnitClass
local UnitGroupRolesAssigned = UnitGroupRolesAssigned
-- 12.1没有GetSearchResultMemberInfo了，只有CVar loadDeprecationFallbacks开着时Blizzard_DeprecatedLFG才补上，
-- 暴雪注释说将来会删。直接读替代接口，字段照那层兼容的写法取。
local C_LFGList_GetSearchResultPlayerInfo = C_LFGList.GetSearchResultPlayerInfo
local hooksecurefunc = hooksecurefunc

local roleCache = {}
-- 一个成员一张条目表，固定这5张轮着用：UpdateGroupRoles每次先清roleCache，条目留在这里，不用每画一行给每个成员新建一张。
local rolePool = { {}, {}, {}, {}, {} }
local roleOrder = {
    ["TANK"] = 1,
    ["HEALER"] = 2,
    ["DAMAGER"] = 3,
}
local roleAtlas = {
    [1] = "groupfinder-icon-role-large-tank",
    [2] = "groupfinder-icon-role-large-heal",
    [3] = "groupfinder-icon-role-large-dps",
}

-- 暴雪加了新专精或职业时Media里会缺图，缺了要退回暴雪自己的图标，不然那格是空白。
-- GetFileIDFromPath不一定查得了插件里的文件，所以先拿一个肯定在的文件试，试不通就整个不查（全当存在），
-- 免得把好文件全判成缺图。
local mediaCheckUsable
local mediaFileCache = {}

local function CanCheckMediaFile()
    if mediaCheckUsable ~= nil then
        return mediaCheckUsable
    end

    if not GetFileIDFromPath then
        mediaCheckUsable = false
        return false
    end

    local probe = "Interface/AddOns/MeetingStoneFoehn/Media/ClassIcon/warrior_flatborder2"
    local fileID = GetFileIDFromPath(probe)
    if fileID == nil or fileID == 0 then
        fileID = GetFileIDFromPath(probe .. ".tga")
    end

    mediaCheckUsable = fileID ~= nil and fileID ~= 0
    return mediaCheckUsable
end

local function MediaFileExists(path)
    if not CanCheckMediaFile() then
        return true
    end

    local cached = mediaFileCache[path]
    if cached ~= nil then
        return cached
    end

    local fileID = GetFileIDFromPath(path)
    if fileID == nil or fileID == 0 then
        fileID = GetFileIDFromPath(path .. ".tga")
    end

    local exists = fileID ~= nil and fileID ~= 0
    mediaFileCache[path] = exists
    return exists
end

local function sortRoleOrder(a, b)
    if a and b then
        return a[1] < b[1]
    end
end

local function GetPartyMemberInfo(index)
    local unit = "player"
    if index > 1 then unit = "party" .. (index - 1) end

    local class = select(2, UnitClass(unit))
    local role = UnitGroupRolesAssigned(unit)
    -- 受限场景里这两个可能是secret：原样交回，UpdateGroupRoles看到secret会把整列交还暴雪。
    -- 必须先判secret再判真假或比较，对secret判真假本身就会报错。
    if issecretvalue(class) or issecretvalue(role) then
        return role, class
    end
    if not class then return end
    if role == "NONE" then role = "DAMAGER" end
    -- 第7个返回值是这人是不是队长（第5、6位是搜索结果那条路的isLeader、locked，这里不占）。
    -- 挂牌后助理或队员打开预创建页看到的也是招募页，第1格的自己不是队长，"第1个就是队长"只对搜索结果成立。
    local isLeader
    if IsInGroup() then
        isLeader = UnitIsGroupLeader(unit)
        if issecretvalue(isLeader) then
            isLeader = nil
        end
    else
        -- 单人挂牌：不在队伍里时UnitIsGroupLeader对自己也是false，但这时只有自己一格，挂牌人就是自己。
        isLeader = index == 1
    end
    return role, class, nil, nil, nil, nil, isLeader and true or false
end

-- 第6个返回值为真表示整张成员表是secret（受限场景），一个字段都不能取。
local function GetSearchResultRoleInfo(resultID, i)
    local info = C_LFGList_GetSearchResultPlayerInfo(resultID, i)
    if not info then
        return
    end
    if issecrettable(info) then
        return nil, nil, nil, nil, nil, true
    end
    return info.assignedRole, info.classFilename, info.className, info.specName, info.isLeader
end

local function GetCorrectRoleInfo(frame, i)
    if frame.resultID then
        return GetSearchResultRoleInfo(frame.resultID, i)
    -- 自己队伍那栏（暴雪招募页）：枚举帧往上两级是LFGListFrame.ApplicationViewer。
    -- 别比全局ApplicationViewerFrame，12.1里没有这个名字，这条分支会永远走不到。
    elseif frame == LFGListFrame.ApplicationViewer then
        return GetPartyMemberInfo(i)
    end
end

-- 传了rows就用（集合石的成员格按队伍成员版本缓存了一份），不传就现读（每次重画5次C调用，每个都建表）。
-- 只有地下城那条路走这里，团本走RoleCount（职责图标）不经过它，所以换板块后调用次数会从上百次变成零。
local function UpdateGroupRoles(self, rows, cachedActivity)
    wipe(roleCache)
    if not self.__owner then
        self.__owner = self:GetParent():GetParent()
    end

    local count = 0
    -- 缓存只在就是这一支队伍时可信：调用方从格子上取的活动对象（别比对表格子，格子会被回收复用），这里只判有没有。
    -- rows[1]得是可读的行；false是受限场景里读不到的占位，拿残缺结果画会少人，直接走下面现读。
    if rows and cachedActivity and type(rows[1]) == 'table' then
        for i = 1, 5 do
            local m = rows[i]
            -- 别用break：中间的false只是第i个读不到，后面的成员还在，break会把后面的人丢掉（点位少画）。
            if m then
                local roleIndex = roleOrder[m.role]
                if roleIndex then
                    count = count + 1
                    roleCache[count] = rolePool[count]
                    roleCache[count][1] = roleIndex
                    roleCache[count][2] = m.class
                    roleCache[count][3] = m.isLeader and true or false
                    roleCache[count][4] = m.specLocalized
                end
            end
        end
        sort(roleCache, sortRoleOrder)
        return true
    end

    for i = 1, 5 do
        local role, class, classCN, spec, _, locked, partyLeader = GetCorrectRoleInfo(self.__owner, i)

        -- 受限场景（副本、战斗）里成员数据可能是secret，当表键直接报错。
        -- 这时整个成员列原样交回暴雪（调用处看返回值早退），我们不画。
        if locked or issecretvalue(role) or issecretvalue(class) or issecretvalue(spec) then
            return false
        end

        local roleIndex = role and roleOrder[role]
        if roleIndex then
            count = count + 1
            roleCache[count] = rolePool[count]
            roleCache[count][1] = roleIndex
            roleCache[count][2] = class
            -- 搜索结果的队长恒在第1格；自己队伍那栏按单位实判（GetPartyMemberInfo的第7个返回值）。
            if partyLeader ~= nil then
                roleCache[count][3] = partyLeader
            else
                roleCache[count][3] = i == 1
            end
            roleCache[count][4] = spec
        end
    end

    sort(roleCache, sortRoleOrder)
    return true
end

-- 那套皮肤用的是它的私有结构（private.WT.misc.lfgList），版本一变就可能取不到；
-- 取不到就当没这功能、退回暴雪那套，别让整个成员列跟着崩。
local function IsWindRoleIconEnabled()
    local priv = WindTools and WindTools[3] and WindTools[3].private
    local lfg = priv and priv.WT and priv.WT.misc and priv.WT.misc.lfgList
    return (lfg and lfg.enable) and true or false
end

local function CheckShowIcons(frame)
    local isLFGList
    while true do
        if frame == LFGListFrame then
            isLFGList = true
            break
        -- There is no such frame named MeetingStoneFrame
        elseif frame == nil then
            isLFGList = false
            break
        end
        frame = frame:GetParent()
    end

    if not isLFGList then
        if not Profile:GetShowClassIco() then
            return "orig"
        elseif IsAddOnLoaded("ElvUI_WindTools") and Profile:GetShowWindClassIco() then
            -- Module LFGList does not initialize when PremadeGroupsFilter is loaded
            if not IsAddOnLoaded("PremadeGroupsFilter") and IsWindRoleIconEnabled() then
                return "wind"
            else
                return "orig"
            end
        else
            return "meet"
        end
    else
        if IsAddOnLoaded("PremadeGroupsFilter") then
            return "orig"
        elseif IsAddOnLoaded("ElvUI_WindTools") and IsWindRoleIconEnabled() then
            return "wind"
        elseif Profile:GetShowClassIco() and not Profile:GetClassIcoMsOnly() then
            return "meet"
        else
            return "orig"
        end
    end
end

-- 从钩子收到的帧往上找带activity的祖先（MemberDisplay:SetActivity挂的缓存），最多找4级，找不到就退回现读。
-- 别写死层级：父子关系是暴雪模板定的，钩子收到的是更内层的枚举帧，差一级缓存就永远取不到。
local function FindCachedMemberRows(frame)
    local f = frame
    for _ = 1, 4 do
        if type(f) ~= 'table' then break end
        if f.activity then
            return f.memberRows, f.activity
        end
        f = f:GetParent()
    end
end

-- 头像三角不能按暴雪这个更新走：它内部用的GetGroupLeaverCountsByRole不带resultID，给的是自己队伍的计数。
-- 浏览列表的逃兵只看“特殊”列和提示框（都按这一队成员的isLeaver），头像上一律不挂。
-- 空槽、读不全、画法早退的各条路都要盖住，所以放在入口、按全部图标藏。
local function HideBrowseLeaverIcons(self)
    for i = 1, #self.Icons do
        local leaver = self.Icons[i].LeaverIcon
        if leaver then
            leaver:Hide()
        end
    end
end

local function ReplaceGroupRoles(self, numPlayers, _, disabled)
    local isBrowse = browseEnumerates[self]
    if isBrowse then
        HideBrowseLeaverIcons(self)
    end

    local flagCheckShowIcons = CheckShowIcons(self)
    if flagCheckShowIcons == "orig" then
        return
    elseif flagCheckShowIcons == "wind" then
        -- 同样是别人的私有模块，取不到就什么也不做（暴雪原样显示），别报错。
        local windModule = WindTools and WindTools[1] and WindTools[1].GetModule and WindTools[1]:GetModule("LFGList")
        if windModule and windModule.UpdateEnumerate then
            windModule:UpdateEnumerate(self)
            -- 它画完可能还会挂回LeaverIcon，调用后再盖一遍。
            if isBrowse then
                HideBrowseLeaverIcons(self)
            end
        end
        return
    end

	local flagCheckShowSpecIcon = Profile:GetShowSpecIco()
	local flagCheckShowSmRoleIcon = Profile:GetShowSmRoleIco()  

    local cachedRows, cachedActivity = FindCachedMemberRows(self)
    if not UpdateGroupRoles(self, cachedRows, cachedActivity) then
        return
    end

    -- 暴雪传进来的numPlayers可能超过模板里的图标数（5个），不夹紧的话下面self.Icons[iconIndex]取到nil就报错。
    if numPlayers > #self.Icons then
        numPlayers = #self.Icons
    end

    for i = 1, 5 do
        local icon = self.Icons[i]
        if not icon.role then
            icon.role = self:CreateTexture(nil, "OVERLAY")
            icon.role:SetSize(24, 24)
            if i == 1 then
                icon.role:SetPoint("RIGHT", -5, -2)
            else
                icon.role:ClearAllPoints()
                icon.role:SetPoint("RIGHT", self.Icons[i - 1].role, "LEFT", 0, 0)
            end
            icon.leader = self:CreateTexture(nil, "OVERLAY")
            icon.leader:SetTexture("Interface\\GroupFrame\\UI-Group-LeaderIcon")
            icon.leader:SetRotation(rad(-15))
        end

        if i > numPlayers then
            icon.role:Hide()
        else
            icon.role:Show()
            icon.role:SetDesaturated(disabled)
            icon.role:SetAlpha(disabled and .5 or 1)
            icon.leader:SetDesaturated(disabled)
            icon.leader:SetAlpha(disabled and .5 or 1)
        end
        icon.leader:Hide()
    end

    local iconIndex = numPlayers
    for i = 1, #roleCache do
        local roleInfo = roleCache[i]
        if roleInfo then
            local icon = self.Icons[iconIndex]
            if flagCheckShowSmRoleIcon then
                icon:SetSize(15, 15)
                icon:SetPoint("TOPLEFT", icon.role, -4, 6)
                icon.leader:SetSize(13, 13)
                icon.leader:SetPoint("TOP", icon.role, 4, 8)
            else
                icon:SetSize(18, 18)
                icon:SetPoint("TOPLEFT", icon.role, -4, 5)
                icon.leader:SetSize(16, 16)
                icon.leader:SetPoint("TOP", icon.role, 4, 8)
            end

            -- 专精图标查不到（“初始”专精：专精接口给不出它的名字和图标，表里没有；还有表里没收的阴阳性称呼）就退到下面画职业图标，
            -- 别SetTexture(nil)留一个空格。只改画法，认不认“初始”还是GroupFilter.IsInitialSpecMember的事，这里不判。
            local specTexture
            if roleInfo[4] and flagCheckShowSpecIcon then
                local specKey = roleInfo[2] .. roleInfo[4]
                local spec_id = classNameToSpecId[specKey]
                local specPath = spec_id and ("Interface/AddOns/MeetingStoneFoehn/Media/SpellIcon/circular_" .. spec_id)
                if specPath and MediaFileExists(specPath) then
                    specTexture = specPath
                else
                    specTexture = classNameToSpecIcon[specKey]
                end
            end
            if specTexture then
                icon.role:SetTexture(specTexture)
                -- 这个槽可能刚画过职业徽章（整张职业图取一块），坐标得清掉，不然专精图标只露一角。
                icon.role:SetTexCoord(0, 1, 0, 1)
            else
                local classPath = "Interface/AddOns/MeetingStoneFoehn/Media/ClassIcon/" .. string.lower(roleInfo[2]) .. "_flatborder2"
                if MediaFileExists(classPath) then
                    icon.role:SetTexture(classPath)
                    icon.role:SetTexCoord(0, 1, 0, 1)      -- 这个贴图可能被上一个槽拿去画过职业徽章，坐标得清掉。
                else
                    local coords = CLASS_ICON_TCOORDS and (CLASS_ICON_TCOORDS[roleInfo[2]] or CLASS_ICON_TCOORDS[string.upper(roleInfo[2])])
                    if coords then
                        icon.role:SetTexture([[Interface\GLUES\CHARACTERCREATE\UI-CharacterCreate-Classes]])
                        icon.role:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
                    else
                        icon.role:SetTexture((classNameToSpecIcon or {})[roleInfo[2] .. tostring(roleInfo[4])])
                    end
                end
            end

            if roleInfo[1] and RoleIconTextures[roleInfo[1]] then
                icon.RoleIconWithBackground:SetAtlas(roleAtlas[roleInfo[1]])
            end
            icon.leader:SetShown(roleInfo[3])
            iconIndex = iconIndex - 1
            -- 人比格子多（活动人数上限给0或偏小）时停下，跟暴雪原函数一样，别去取第0格。
            if iconIndex < 1 then
                break
            end
        end
    end

    for i = 1, iconIndex do
        self.Icons[i].role:SetAtlas(nil)
    end

    -- 空位点摆到自己那个职责圈正中：暴雪把没成员的槽锚在左上（15x15），跟成员圈不齐。
    -- 尺寸上面SetSize已经定死，清锚点不会撑变形。
    for i = 1, iconIndex do
        local icon = self.Icons[i]
        if icon and icon.role then
            icon:ClearAllPoints()
            icon:SetPoint("CENTER", icon.role, "CENTER", 0, 0)
        end
    end
end

function InitMeetingStoneClass()
    local F = "LFGListGroupDataDisplayEnumerate_Update"
    Profile:OnInitialize()

    if not IsAddOnLoaded("ElvUI_WindTools") then
        hooksecurefunc(F, ReplaceGroupRoles)
    else
        -- GetModule带上第二个参数：不带的话找不到会直接报错，中断整个OnInitialize，后面的斜杠命令全注册不上。
        -- 拿不到就退回自己挂钩子，跟本文件其它皮肤分支一样。
        local W, _, E = unpack(WindTools)
        local windModule = W and W.GetModule and W:GetModule("LFGList", true)
        if windModule then
            E:Delay(0, function ()
                if windModule:IsHooked(F) then windModule:Unhook(F) end
                windModule:SecureHook(F, ReplaceGroupRoles)
            end)
        else
            hooksecurefunc(F, ReplaceGroupRoles)
        end
    end
end
