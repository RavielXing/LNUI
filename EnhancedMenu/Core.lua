local addonName, EM = ...
_G.EnhancedMenu = EM

local ChatFrame_SendTell = ChatFrame_SendTell or ChatFrameUtil.SendTell;

EM.funcs = {}
local F = EM.funcs
local L = EM.L

local LRI = LibStub("LibRealmInfo")

local IsSecret = issecretvalue or function() return false end

local EnhancedMenu_ItemOrder = {"GUILD_INVITE", "COPY_NAME", "SEND_WHO", "ARMORY_URL", "WCL_URL", "RAIDER_IO"}
local EnhancedMenu_Items = {
    ["ENHANCED_MENU"] = L["ENHANCED_MENU"],
    ["GUILD_INVITE"] = L["GUILD_INVITE"],
    ["COPY_NAME"] = L["COPY_NAME"],
    ["SEND_WHO"] = L["SEND_WHO"],
    ["ARMORY_URL"] = L["ARMORY_URL"],
    ["WCL_URL"] = L["WCL_URL"],
    ["RAIDER_IO"] = L["RAIDER_IO"],
}
local EnhancedMenu_Func = {}
local EnhancedMenu_Which = {}

EnhancedMenu_Which["GUILD_INVITE"] = {
    ["PLAYER"] = true,
    ["FRIEND"] = true,
    ["PARTY"] = true,
    ["RAID_PLAYER"] = true,
    ["BN_FRIEND"] = true,
}
EnhancedMenu_Which["COPY_NAME"] = {
    ["SELF"] = true,
    ["TARGET"] = true,
    ["PARTY"] = true,
    ["PLAYER"] = true,
    ["RAID_PLAYER"] = true,
    ["FRIEND"] = true,
    ["FRIEND_OFFLINE"] = true,
    ["COMMUNITIES_GUILD_MEMBER"] = true,
	["COMMUNITIES_WOW_MEMBER"] = true,
    ["BN_FRIEND"] = true,
    -- 敌对阵营玩家走的是独立的 MENU_UNIT_ENEMY_PLAYER 菜单
    ["ENEMY_PLAYER"] = true,
}
EnhancedMenu_Which["SEND_WHO"] = {
    ["FRIEND"] = true,
}
EnhancedMenu_Which["ARMORY_URL"] = {
    ["SELF"] = true,
    ["PARTY"] = true,
    ["PLAYER"] = true,
    ["RAID_PLAYER"] = true,
    ["FRIEND"] = true,
    ["FRIEND_OFFLINE"] = true,
    ["COMMUNITIES_GUILD_MEMBER"] = true,
	["COMMUNITIES_WOW_MEMBER"] = true,
    ["BN_FRIEND"] = true,
    ["ENEMY_PLAYER"] = true,
}
EnhancedMenu_Which["WCL_URL"] = {
    ["SELF"] = true,
    ["PARTY"] = true,
    ["PLAYER"] = true,
    ["RAID_PLAYER"] = true,
    ["FRIEND"] = true,
    ["FRIEND_OFFLINE"] = true,
    ["COMMUNITIES_GUILD_MEMBER"] = true,
	["COMMUNITIES_WOW_MEMBER"] = true,
    ["BN_FRIEND"] = true,
    ["ENEMY_PLAYER"] = true,
}
if LRI:GetCurrentRegion() == "CN" then
	EnhancedMenu_Which["RAIDER_IO"] = {}
else
	EnhancedMenu_Which["RAIDER_IO"] = {
		["SELF"] = true,
		["PARTY"] = true,
		["PLAYER"] = true,
		["RAID_PLAYER"] = true,
		["FRIEND"] = true,
		["FRIEND_OFFLINE"] = true,
		["COMMUNITIES_GUILD_MEMBER"] = true,
		["COMMUNITIES_WOW_MEMBER"] = true,
		["BN_FRIEND"] = true,
		["ENEMY_PLAYER"] = true,
	}
end

local function CanInviteGuild()
	if not CanGuildInvite then
		return true
	end

	local ok, result = pcall(CanGuildInvite)
	return ok and result and true or false
end

local buttons = {}
local function PrepareButtons(which)
    wipe(buttons)

    local i = 0
    local canInvite = CanInviteGuild()
    for _, itemName in ipairs(EnhancedMenu_ItemOrder) do
        if EnhancedMenu_Which[itemName][which] and (itemName ~= "GUILD_INVITE" or canInvite) then
            i = i + 1
            tinsert(buttons, itemName)
        end
    end

    if i ~= 0 then
        return true
    end
end

local EnhancedMenu_Menu = {
"PLAYER","FRIEND","PARTY","RAID_PLAYER","SELF","BN_FRIEND",
"TARGET","FRIEND_OFFLINE","COMMUNITIES_GUILD_MEMBER","COMMUNITIES_WOW_MEMBER",
"ENEMY_PLAYER"
}

-- 菜单里的 name 可能是 "名字-服务器" 形式，统一拆开并规整服务器名
local function ResolveTarget(name, server, unit)
	if unit then
		local ok, unitName, unitRealm = pcall(UnitFullName, unit)
		if ok and type(unitName) == "string" and unitName ~= "" and not IsSecret(unitName) then
			name = unitName
			if not IsSecret(unitRealm) and type(unitRealm) == "string" and unitRealm ~= "" then
				server = unitRealm
			end
		end
	end

	if type(name) ~= "string" or name == "" or IsSecret(name) then
		return
	end

	if IsSecret(server) then
		server = nil
	end

	local splitName, splitRealm = strmatch(name, "^([^%-]+)%-(.+)$")
	if splitName then
		name, server = splitName, splitRealm
	end

	if type(server) ~= "string" or server == "" then
		server = (GetNormalizedRealmName and GetNormalizedRealmName()) or GetRealmName()
	end

	if IsSecret(server) or type(server) ~= "string" then
		return
	end

	server = (server:gsub(" ", ""))
	if server == "" then
		return
	end

	return name, server
end

for _, menuName in pairs(EnhancedMenu_Menu) do
	Menu.ModifyMenu("MENU_UNIT_"..menuName, function(ownerRegion, rootDescription, contextData)
		if not contextData then return end

		local unit = contextData.unit
		local isPlayer = true
		if unit then
			local ok, res = pcall(function() return UnitIsPlayer(unit) == true end)
			isPlayer = not ok or res
		end
		if not isPlayer then return end

		local show = false
		local subInfos = {}
		local name, server = contextData.name, contextData.surname
		if menuName == "BN_FRIEND" then
			local friendIndex = BNGetFriendIndex(contextData.bnetIDAccount)
			local numGameAccounts = C_BattleNet.GetFriendNumGameAccounts(friendIndex)
			for accountIndex = 1, numGameAccounts do
				local gameAccountInfo = C_BattleNet.GetFriendGameAccountInfo(friendIndex, accountIndex)
				if gameAccountInfo["wowProjectID"] == 1 and gameAccountInfo["characterName"] and not IsSecret(gameAccountInfo["characterName"]) and gameAccountInfo["characterName"] ~= "" and gameAccountInfo["realmName"] and not IsSecret(gameAccountInfo["realmName"]) and gameAccountInfo["clientProgram"] == BNET_CLIENT_WOW then
					local info = {}
					info.text = string.format("%s-%s", gameAccountInfo["characterName"], gameAccountInfo["realmName"])
					info.name = gameAccountInfo["characterName"]
					info.server = gameAccountInfo["realmName"]
					tinsert(subInfos, info)
				end
			end
			if #subInfos == 0 then
				return
			elseif #subInfos == 1 then
				name, server = subInfos[1]["name"], subInfos[1]["server"]
			end
		end
		local which = contextData.which
		if not which or not EnhancedMenu_Which["COPY_NAME"][which] then
			which = menuName
		end
		show = PrepareButtons(which)
		if show then
			if #subInfos <= 1 then
				name, server = ResolveTarget(name, server, unit)
				if not name or not server then return end
			elseif server == nil then
				server = GetRealmName()
			end
			rootDescription:CreateDivider()
			rootDescription:CreateTitle(EnhancedMenu_Items["ENHANCED_MENU"])
			for _, info in ipairs(buttons) do
				if #subInfos > 1 then
					local submenu = rootDescription:CreateButton(EnhancedMenu_Items[info])
					for _, subInfo in ipairs(subInfos) do
						submenu:CreateButton(subInfo.text, function() EnhancedMenu_Func[info](subInfo.name, subInfo.server) end)
					end
				else
					rootDescription:CreateButton(EnhancedMenu_Items[info], function() EnhancedMenu_Func[info](name, server) end)
				end
			end
		end
	end)
end

EnhancedMenu_Func["GUILD_INVITE"] = function(name, server)
    if name and server then
        F:ConfirmGuildInvite(name, server)
    end
end
EnhancedMenu_Func["COPY_NAME"] = function(name, server)
    if name and server then
        F:ShowName(name, server)
    end
end
EnhancedMenu_Func["SEND_WHO"] = function(name, server)
    C_FriendList.SetWhoToUi(false)
    C_FriendList.SendWho(string.format("n-%s", name))
end
EnhancedMenu_Func["ARMORY_URL"] = function(name, server)
    if name and server then
        F:ShowArmoryURL(name, server)
    end
end
EnhancedMenu_Func["WCL_URL"] = function(name, server)
    if name and server then
        F:ShowWCLURL(name, server)
    end
end
EnhancedMenu_Func["RAIDER_IO"] = function(name, server)
    if name and server then
        F:ShowRaiderIO(name, server)
    end
end

local function GetNameFromLink(link)
    local _, name, _ = strsplit(":", link)
    if ( name and (strlen(name) > 0) ) then
        name = gsub(name, "([^%s]*)%s+([^%s]*)%s+([^%s]*)", "%3")
        name = gsub(name, "([^%s]*)%s+([^%s]*)", "%2")
    end
    return name
end

local function EnhancedMenu_ChatFrame_OnHyperlinkShow(self, playerString, text, button)
    if(playerString and strsub(playerString, 1, 6) == "player") then
        if IsAltKeyDown() and button == "LeftButton" then
			DEFAULT_CHAT_FRAME.editBox:Hide()
            C_PartyInfo.InviteUnit(GetNameFromLink(playerString))
            return
        end
    end
end

if ChatFrameMixin then
    for i = 1, (Constants.ChatFrameConstants.MaxChatWindows or 10) do
        local chatFrame = _G["ChatFrame" .. i]
        if chatFrame and chatFrame.HookScript then
            chatFrame:HookScript("OnHyperlinkClick", EnhancedMenu_ChatFrame_OnHyperlinkShow)
        end
    end
else
    hooksecurefunc("ChatFrame_OnHyperlinkShow", EnhancedMenu_ChatFrame_OnHyperlinkShow)
end

local function EnhancedMenu_MeetingStone()
	local MeetingStone = LibStub('AceAddon-3.0'):GetAddon('MeetingStone')
	local BrowsePanel = MeetingStone:GetModule('BrowsePanel')
	local ApplicantPanel = MeetingStone:GetModule('ApplicantPanel')
	local Profile = MeetingStone:GetModule('Profile')
	local GUI = LibStub('NetEaseGUI-2.0')
	function BrowsePanel:ToggleActivityMenu(anchor, activity)
    local usable, reason = self:CheckSignUpStatus(activity)

    GUI:ToggleMenu(anchor, {
        {
            text = activity:GetName(), isTitle = true, notCheckable = true
        },
        {
            text = '申请加入',
            func = function()
                self:SignUp(activity)
            end,
            disabled = not usable or activity:IsDelisted() or activity:IsApplication(),
            tooltipTitle = not (activity:IsDelisted() or activity:IsApplication()) and '申请加入',
            tooltipText = reason,
            tooltipWhileDisabled = true,
            tooltipOnButton = true,
        },
        {
            text = WHISPER_LEADER,
            func = function()
                ChatFrame_SendTell(activity:GetLeader())
            end,
            disabled = not activity:GetLeader(),
            tooltipTitle = not activity:IsApplication() and WHISPER,
            tooltipText = not activity:IsApplication() and LFG_LIST_MUST_SIGN_UP_TO_WHISPER,
            tooltipOnButton = true,
            tooltipWhileDisabled = true,
        },
        {
            text = LFG_LIST_REPORT_GROUP_FOR,
            func = function()
                LFGList_ReportListing(activity:GetID(), activity:GetLeader());
                LFGListSearchPanel_UpdateResultList(LFGListFrame.SearchPanel);
            end,
        },
        {
            text = '屏蔽队长',
            func = function()
                local name = activity:GetLeader()
                BrowsePanel.IgnoreLeaderOnly[name] = true
                if MEETINGSTONE_UI_DB.IGNORE_TIPS_LOG then
                    print(name .. " 已加入黑名单")
                end
                BrowsePanel.ActivityList:Refresh()
            end,
        },
        {
            text = '屏蔽同标题玩家',
            hidden = function()
                return not Profile:GetEnableIgnoreTitle()
            end,
            func = function()
                local title = activity:GetSummary()
                if MEETINGSTONE_UI_DB.IGNORE_TIPS_LOG then
                    print('添加过滤：', title)
                end
                BrowsePanel.IgnoreWithTitle[title] = true
                BrowsePanel.ActivityList:Refresh()
            end,
        },
        {
            text = '复制队长名字',
            func = function()
                local name = activity:GetLeader()
                GUI:CallUrlDialog(name)
            end,
        },
		{
            text = '复制队长英雄榜',
            func = function()
                local name = activity:GetLeader()
				local server
				name, server = strsplit('-', name)
				server = server or GetRealmName()
                if name and server then
					F:ShowArmoryURL(name, server)
				end
            end,
        },
		{
            text = '复制队长WCL',
            func = function()
                local name = activity:GetLeader()
				local server
				name, server = strsplit('-', name)
				server = server or GetRealmName()
				if name and server then
					F:ShowWCLURL(name, server)
				end
            end,
        },
        { text = CANCEL },
    }, 'cursor')
	end

	function ApplicantPanel:ToggleEventMenu(button, applicant)
    local name = applicant:GetName()

    GUI:ToggleMenu(button, {
        {
            text = name,
            isTitle = true,
        },
        {
            text = WHISPER,
            func = function()
                ChatFrame_SendTell(name)
            end,
            disabled = not name or not applicant:GetResult(),
        },
        {
            text = LFG_LIST_REPORT_PLAYER,
            func = function()
                LFGList_ReportApplicant(applicant:GetID(), applicant:GetName())
            end,
        },
        {
            text = IGNORE_PLAYER,
            func = function()
                AddIgnore(name)
                C_LFGList.DeclineApplicant(applicant:GetID())
            end,
            disabled = not name,
        },
        {
            text = '复制申请者名字',
            func = function()
                local name = applicant:GetName()
                GUI:CallUrlDialog(name)
            end,
        },
		{
            text = '复制申请者英雄榜',
            func = function()
                local name = applicant:GetName()
				local server
				name, server = strsplit('-', name)
				server = server or GetRealmName()
                if name and server then
					F:ShowArmoryURL(name, server)
				end
            end,
        },
		{
            text = '复制申请者WCL',
            func = function()
                local name = applicant:GetName()
				local server
				name, server = strsplit('-', name)
				server = server or GetRealmName()
				if name and server then
					F:ShowWCLURL(name, server)
				end
            end,
        },
        {
            text = CANCEL,
        },
    }, 'cursor')
	end
end
local msLoaded = false
local frame = CreateFrame("FRAME")
frame:RegisterEvent("ADDON_LOADED")
local function eventHandler(self, event, addOnName)
    if not msLoaded and C_AddOns.IsAddOnLoaded("EnhancedMenu") and C_AddOns.IsAddOnLoaded("MeetingStone") and C_AddOns.IsAddOnLoaded("MeetingStoneEX") then
        EnhancedMenu_MeetingStone()
        msLoaded = true
		self:UnregisterEvent("ADDON_LOADED")
    end
end
frame:SetScript("OnEvent", eventHandler)
