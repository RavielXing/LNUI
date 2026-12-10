local addonName, EM = ...
_G.EnhancedMenu = EM
EM.funcs = EM.funcs or {}
local F = EM.funcs
local L = EM.L
local LRI = LibStub("LibRealmInfo")
local IsSecret = issecretvalue or function() return false end
local ITEM_ORDER = {"GUILD_INVITE", "COPY_NAME", "SEND_WHO", "ARMORY_URL", "WCL_URL", "RAIDER_IO"}
local ITEM_HANDLERS = {
    GUILD_INVITE = "ConfirmGuildInvite",
    COPY_NAME = "ShowName",
    SEND_WHO = "ShowWho",
    ARMORY_URL = "ShowArmoryURL",
    WCL_URL = "ShowWCLURL",
    RAIDER_IO = "ShowRaiderIO",
}
local UNIT_KINDS = {
    "SELF", "TARGET", "PLAYER", "PARTY", "RAID_PLAYER",
    "FRIEND", "FRIEND_OFFLINE", "COMMUNITIES_GUILD_MEMBER", "COMMUNITIES_WOW_MEMBER", "BN_FRIEND",
}

local function MakeSet(keys)
    local set = {}

    for index = 1, #keys do
        set[keys[index]] = true
    end

    return set
end

local WhichUnits = {}

for _, itemKey in ipairs(ITEM_ORDER) do
    WhichUnits[itemKey] = MakeSet(UNIT_KINDS)
end

WhichUnits.GUILD_INVITE = MakeSet({"TARGET", "PLAYER", "PARTY", "RAID_PLAYER", "FRIEND", "BN_FRIEND"})
WhichUnits.SEND_WHO = MakeSet({"FRIEND"})
WhichUnits.RAIDER_IO = MakeSet(LRI:GetCurrentRegion() == "CN" and {} or UNIT_KINDS)

function F:Run(itemKey, characterName, realmName)
    local handler = F[ITEM_HANDLERS[itemKey]]

    if not handler or type(characterName) ~= "string" or characterName == "" then
        return
    end

    local ok, err = pcall(handler, F, characterName, realmName)

    if not ok then
        geterrorhandler()(err)
    end
end

local function GetAvailableItems(which)
    local canInviteGuild = true

    if CanGuildInvite then
        local ok, result = pcall(CanGuildInvite)
        canInviteGuild = ok and result and true or false
    end

    local items = {}

    for _, itemKey in ipairs(ITEM_ORDER) do
        if WhichUnits[itemKey][which] and (itemKey ~= "GUILD_INVITE" or canInviteGuild) then
            tinsert(items, itemKey)
        end
    end

    return items
end

local function GetBattleNetTargets(accountID)
    local targets = {}
    local friendIndex = accountID and BNGetFriendIndex(accountID)

    if not friendIndex then
        return targets
    end

    local numGameAccounts = C_BattleNet.GetFriendNumGameAccounts(friendIndex) or 0

    for index = 1, numGameAccounts do
        local accountInfo = C_BattleNet.GetFriendGameAccountInfo(friendIndex, index)

        if accountInfo and accountInfo.wowProjectID == 1 and accountInfo.clientProgram == BNET_CLIENT_WOW then
            local characterName = accountInfo.characterName
            local realmName = accountInfo.realmDisplayName or accountInfo.realmName

            if not IsSecret(characterName) and not IsSecret(realmName) then
                if type(characterName) == "string" and characterName ~= "" and type(realmName) == "string" and realmName ~= "" then
                    tinsert(targets, {name = characterName, realm = realmName})
                end
            end
        end
    end

    return targets
end

local function GetTargets(which, contextData)

    if which == "BN_FRIEND" then
        return GetBattleNetTargets(contextData.bnetIDAccount)
    end

    local characterName = contextData.name

    if not characterName then
        local unit = contextData.unit

        if unit then
            local ok, unitName = pcall(UnitName, unit)

            if ok then
                characterName = unitName
            end
        end
    end

    if not characterName and which == "SELF" then
        characterName = UnitName("player")
    end

    if IsSecret(characterName) then
        return
    end

    if type(characterName) ~= "string" or characterName == "" then
        return
    end

    local realmName = contextData.server

    if IsSecret(realmName) then
        realmName = nil
    end

    if type(realmName) ~= "string" or realmName == "" then
        realmName = GetRealmName()
    end

    return {{name = characterName, realm = realmName}}
end

local function AddEnhancedMenu(menuKind, rootDescription, contextData)

    if not contextData then
        return
    end

    local which = contextData.which

    if not which or not WhichUnits.COPY_NAME[which] then
        which = menuKind
    end

    local unit = contextData.unit

    if unit and unit ~= "player" and which ~= "BN_FRIEND" then
        local ok, isPlayer = pcall(UnitIsPlayer, unit)

        if ok and not isPlayer then
            return
        end
    end

    local targets = GetTargets(which, contextData)

    if not targets or #targets == 0 then
        return
    end

    local items = GetAvailableItems(which)

    if #items == 0 then
        return
    end

    rootDescription:CreateDivider()
    rootDescription:CreateTitle(L["ENHANCED_MENU"])

    if #targets == 1 then
        local target = targets[1]

        for _, itemKey in ipairs(items) do
            rootDescription:CreateButton(L[itemKey], function()
                F:Run(itemKey, target.name, target.realm)
            end)
        end
    else
        for _, itemKey in ipairs(items) do
            local submenu = rootDescription:CreateButton(L[itemKey])

            for _, target in ipairs(targets) do
                submenu:CreateButton(format("%s-%s", target.name, target.realm), function()
                    F:Run(itemKey, target.name, target.realm)
                end)
            end
        end
    end
end

if Menu and Menu.ModifyMenu then
    for _, menuKind in ipairs(UNIT_KINDS) do
        Menu.ModifyMenu("MENU_UNIT_" .. menuKind, function(_, rootDescription, contextData)
            AddEnhancedMenu(menuKind, rootDescription, contextData)
        end)
    end
end

local function GetInviteTarget(link)

    if type(link) ~= "string" then
        return
    end

    local target = strmatch(link, "^player:([^:]+)")

    if not target or target == "" or IsSecret(target) then
        return
    end

    return target
end

local function InviteFromChatLink(self, link, _, button)

    if button ~= "LeftButton" or not IsAltKeyDown() then
        return
    end

    local target = GetInviteTarget(link)

    if not target then
        return
    end

    local editBox = self.editBox
    local insertedName = strmatch(target, "^([^%-]+)")

    if editBox then
        local text = editBox:GetText()

        if text == target or (insertedName and text == insertedName) then
            editBox:SetText("")

            if ChatEdit_DeactivateChat then
                ChatEdit_DeactivateChat(editBox)
            else
                editBox:Hide()
            end
        end
    end

    local invite = C_PartyInfo and C_PartyInfo.InviteUnit

    if not invite then
        return
    end

    if securecallfunction then
        pcall(securecallfunction, invite, target)
    else
        pcall(invite, target)
    end
end

local function HookChatFrames()

    if ChatFrameMixin then
        local maxWindows = Constants and Constants.ChatFrameConstants and Constants.ChatFrameConstants.MaxChatWindows or 10

        for index = 1, maxWindows do
            local chatFrame = _G["ChatFrame" .. index]

            if chatFrame and chatFrame.HookScript then
                chatFrame:HookScript("OnHyperlinkClick", InviteFromChatLink)
            end
        end
    elseif ChatFrame_OnHyperlinkShow then
        hooksecurefunc("ChatFrame_OnHyperlinkShow", InviteFromChatLink)
    end
end

HookChatFrames()
