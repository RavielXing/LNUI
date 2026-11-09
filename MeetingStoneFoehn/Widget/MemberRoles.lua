BuildEnv(...)


MemberDisplay = Addon:NewClass('MemberDisplay', UI:GetClass('ListCell'))

function MemberDisplay:Constructor()
    local DataDisplay = CreateFrame('Frame', nil, self, 'LFGListGroupDataDisplayTemplate') do
        DataDisplay:SetPoint('CENTER')
        DataDisplay.RoleCount.DamagerCount:SetWidth(20)
        DataDisplay.RoleCount.HealerCount:SetWidth(18)
        DataDisplay.RoleCount.TankCount:SetWidth(18)
        DataDisplay.PlayerCount.Count:SetWidth(20)
    end

    self.DataDisplay = DataDisplay
end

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

    local disabled = activity:IsDelisted() or activity:IsApplicationFinished()

    self.resultID = resultID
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

local IsAddOnLoaded = C_AddOns.IsAddOnLoaded
local wipe = wipe

local RoleIconTextures = {
	[1] = "Interface/AddOns/MeetingStoneFoehn/Media/SunUI/TANK.tga",
	[2] = "Interface/AddOns/MeetingStoneFoehn/Media/SunUI/Healer.tga",
	[3] = "Interface/AddOns/MeetingStoneFoehn/Media/SunUI/DPS.tga",
}
local classNameToSpecIcon = {}
local classNameToSpecId = {}
for classID = 1, 13 do
	local classFile = select(2, GetClassInfo(classID))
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

local select = select
local sort = sort

local UnitClass = UnitClass
local UnitGroupRolesAssigned = UnitGroupRolesAssigned
local C_LFGList_GetSearchResultPlayerInfo = C_LFGList.GetSearchResultPlayerInfo
local hooksecurefunc = hooksecurefunc

local roleCache = {}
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
    if issecretvalue(class) or issecretvalue(role) then
        return role, class
    end
    if not class then return end
    if role == "NONE" then role = "DAMAGER" end
    local isLeader
    if IsInGroup() then
        isLeader = UnitIsGroupLeader(unit)
        if issecretvalue(isLeader) then
            isLeader = nil
        end
    else
        isLeader = index == 1
    end
    return role, class, nil, nil, nil, nil, isLeader and true or false
end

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
    elseif frame == LFGListFrame.ApplicationViewer then
        return GetPartyMemberInfo(i)
    end
end

local function UpdateGroupRoles(self, rows, cachedActivity)
    wipe(roleCache)
    if not self.__owner then
        self.__owner = self:GetParent():GetParent()
    end

    local count = 0
    if rows and cachedActivity and type(rows[1]) == 'table' then
        for i = 1, 5 do
            local m = rows[i]
            if m then
                local roleIndex = roleOrder[m.role]
                if roleIndex then
                    count = count + 1
                    if not roleCache[count] then roleCache[count] = {} end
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

        if locked or issecretvalue(role) or issecretvalue(class) or issecretvalue(spec) then
            return false
        end

        local roleIndex = role and roleOrder[role]
        if roleIndex then
            count = count + 1
            if not roleCache[count] then roleCache[count] = {} end
            roleCache[count][1] = roleIndex
            roleCache[count][2] = class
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

local function ReplaceGroupRoles(self, numPlayers, _, disabled)
    local flagCheckShowIcons = CheckShowIcons(self)
    if flagCheckShowIcons == "orig" then
        return
    elseif flagCheckShowIcons == "wind" then
        local windModule = WindTools and WindTools[1] and WindTools[1].GetModule and WindTools[1]:GetModule("LFGList")
        if windModule and windModule.UpdateEnumerate then
            return windModule:UpdateEnumerate(self)
        end
        return
    end

	local flagCheckShowSpecIcon = Profile:GetShowSpecIco()
	local flagCheckShowSmRoleIcon = Profile:GetShowSmRoleIco()  

    local cachedRows, cachedActivity = FindCachedMemberRows(self)
    if not UpdateGroupRoles(self, cachedRows, cachedActivity) then
        return
    end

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
                icon.role:SetTexCoord(0, 1, 0, 1)
            else
                local classPath = "Interface/AddOns/MeetingStoneFoehn/Media/ClassIcon/" .. string.lower(roleInfo[2]) .. "_flatborder2"
                if MediaFileExists(classPath) then
                    icon.role:SetTexture(classPath)
                    icon.role:SetTexCoord(0, 1, 0, 1)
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
        end
    end

    for i = 1, iconIndex do
        self.Icons[i].role:SetAtlas(nil)
    end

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
