local _, EM = ...
local L = EM.L
local F = EM.funcs
local LRI = LibStub("LibRealmInfo")
local IsSecret = issecretvalue or function() return false end
local COPY_POPUP = "ENHANCED_MENU_COPY_URL"
local GUILD_POPUP = "ENHANCED_MENU_CONFIRM_GUILD_INVITE"
local realmCache = {}

local function Encode(text)
    return (text:gsub("[^A-Za-z0-9%-%._~]", function(character)
        return format("%%%02X", character:byte())
    end))
end

local function ToSlug(name)
    return (name:lower():gsub("'", ""):gsub("%s+", "-"))
end

local function ToLocaleSlug(locale)
    return ((locale or "enUS"):lower():gsub("^(%a%a)(%a%a)$", "%1-%2"))
end

local function GetRegion()
    local region = LRI:GetCurrentRegion()

    if region then
        return region
    end

    local locale = GetLocale()

    if locale == "zhCN" then
        return "CN"
    elseif locale == "koKR" then
        return "KR"
    elseif locale == "zhTW" then
        return "TW"
    end

    return "US"
end

local function ResolveRealm(realmName)

    if type(realmName) ~= "string" then
        return
    end

    realmName = strtrim(realmName)

    if realmName == "" then
        return
    end

    local cached = realmCache[realmName]

    if cached then
        return cached
    end

    local ok, id, name, nameForAPI, rules, locale, battlegroup, region, timezone, connections, englishName = pcall(LRI.GetRealmInfo, LRI, realmName)
    local info

    if ok and name then
        info = {
            name = name,
            nameForAPI = nameForAPI or name,
            locale = locale or GetLocale(),
            region = region or GetRegion(),
            englishName = englishName,
            webSlug = ToSlug(englishName or name),
        }
    else
        local region = GetRegion()
        info = {
            name = realmName,
            nameForAPI = (realmName:gsub("[%s%-]", "")),
            locale = GetLocale(),
            region = region,
            webSlug = region == "CN" and Encode(ToSlug(realmName)) or ToSlug(realmName),
        }
    end

    realmCache[realmName] = info

    return info
end

local function GetCharacterLinks(characterName, realmName)

    if type(characterName) ~= "string" or characterName == "" or IsSecret(characterName) then
        return
    end

    if type(realmName) ~= "string" or IsSecret(realmName) then
        return
    end

    local realm = ResolveRealm(realmName)

    if not realm then
        return
    end

    local region = realm.region
    local regionPath = region:lower()
    local encodedName = Encode(characterName)
    local armory

    if region == "CN" then
        armory = format("https://wow.blizzard.cn/character/#/%s/%s", realm.webSlug, encodedName)
    else
        armory = format("https://worldofwarcraft.com/%s/character/%s/%s/%s", ToLocaleSlug(realm.locale), regionPath, realm.webSlug, encodedName)
    end

    return {
        armory = armory,
        raiderIO = format("https://raider.io/characters/%s/%s/%s", regionPath, realm.webSlug, encodedName),
        nameForAPI = realm.nameForAPI,
    }
end

local function ShowError(text)
    UIErrorsFrame:AddMessage(text, 1, 0.1, 0.1)
end

local function ShowCopyPopup(text)

    if not text then
        return
    end

    StaticPopup_Show(COPY_POPUP, nil, nil, text)
end

local function ShowNamePopup(characterName, realmName)

    if type(characterName) ~= "string" or characterName == "" or IsSecret(characterName) then
        ShowError(L["TARGET_UNAVAILABLE"])

        return
    end

    if type(realmName) == "string" and realmName ~= "" and not IsSecret(realmName) then
        ShowCopyPopup(format("%s-%s", characterName, realmName))
    else
        ShowCopyPopup(characterName)
    end
end

local function GetPopupEditBox(frame)
    return frame.editBox or frame.EditBox
end

StaticPopupDialogs[COPY_POPUP] = {
    text = L["PRESS_TO_COPY"],
    button1 = CLOSE,
    hasEditBox = true,
    editBoxWidth = 260,
    maxLetters = 0,
    whileDead = true,
    hideOnEscape = true,
    OnShow = function(self, data)
        local editBox = GetPopupEditBox(self)

        if not editBox then
            return
        end

        editBox:SetText(data or self.text_arg2 or self.text_arg1 or "")
        editBox:SetFocus()
        editBox:HighlightText()

        if not self.copyKeyHooked then
            self.copyKeyHooked = true
            editBox:HookScript("OnKeyDown", function(_, key)

                if key == "C" and IsControlKeyDown() then
                    C_Timer.After(0.1, function()
                        StaticPopup_Hide(COPY_POPUP)
                        UIErrorsFrame:AddMessage(L["COPIED_TO_CLIP"], 1, 1, 1)
                    end)
                end
            end)
        end
    end,

    EditBoxOnEscapePressed = function(self)
        self:GetParent():Hide()
    end,
}

function F:ShowArmoryURL(characterName, realmName)
    local links = GetCharacterLinks(characterName, realmName)

    if links then
        ShowCopyPopup(links.armory)
    else
        ShowNamePopup(characterName, realmName)
    end
end

function F:ShowWCLURL(characterName, realmName)

    if type(characterName) ~= "string" or characterName == "" or IsSecret(characterName) or IsSecret(realmName) then
        ShowNamePopup(characterName, realmName)

        return
    end

    local realm = ResolveRealm(realmName)

    if not realm then
        ShowNamePopup(characterName, realmName)

        return
    end

    local region = realm.region:lower()
    ShowCopyPopup(format("https://%s.warcraftlogs.com/character/%s/%s/%s", region, region, realmName, characterName))
end

function F:ShowRaiderIO(characterName, realmName)
    local links = GetCharacterLinks(characterName, realmName)

    if links then
        ShowCopyPopup(links.raiderIO)
    else
        ShowNamePopup(characterName, realmName)
    end
end

function F:ShowName(characterName, realmName)

    if type(characterName) ~= "string" or characterName == "" or IsSecret(characterName) or IsSecret(realmName) then
        ShowError(L["TARGET_UNAVAILABLE"])

        return
    end

    local links = GetCharacterLinks(characterName, realmName)
    local fullName = characterName

    if links then
        fullName = format("%s-%s", characterName, links.nameForAPI)
    elseif type(realmName) == "string" and realmName ~= "" then
        fullName = format("%s-%s", characterName, realmName)
    end

    if SendMailNameEditBox and SendMailNameEditBox:IsVisible() then
        SendMailNameEditBox:SetText(fullName)
        SendMailNameEditBox:HighlightText()
    else
        ShowCopyPopup(fullName)
    end
end

function F:ShowWho(characterName)

    if type(characterName) ~= "string" or characterName == "" or IsSecret(characterName) then
        return
    end

    C_FriendList.SetWhoToUi(true)
    C_FriendList.SendWho(format("n-%s", characterName))
end

local function InviteToGuild(fullName)
    local guildInfo = C_GuildInfo
    local invite = guildInfo and (guildInfo.Invite or guildInfo.InvitePlayer) or GuildInvite

    if not invite then
        return
    end

    if securecallfunction then
        pcall(securecallfunction, invite, fullName)
    else
        pcall(invite, fullName)
    end
end

StaticPopupDialogs[GUILD_POPUP] = {
    text = "",
    button1 = YES,
    button2 = NO,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    OnAccept = function() end,
}

function F:ConfirmGuildInvite(characterName, realmName)

    if type(characterName) ~= "string" or characterName == "" or IsSecret(characterName) or IsSecret(realmName) then
        ShowError(L["TARGET_UNAVAILABLE"])

        return
    end

    local playerName = UnitName("player")

    if playerName and not IsSecret(playerName) and characterName == playerName then
        return
    end

    local links = GetCharacterLinks(characterName, realmName)
    local displayRealm = links and links.nameForAPI or realmName

    if type(displayRealm) ~= "string" or displayRealm == "" then
        displayRealm = GetRealmName()
    end

    local fullName = format("%s-%s", characterName, displayRealm)
    StaticPopupDialogs[GUILD_POPUP].text = format(CHAT_GUILD_INVITE_SEND or "", fullName)
    StaticPopupDialogs[GUILD_POPUP].OnAccept = function()
        InviteToGuild(fullName)
    end

    StaticPopup_Show(GUILD_POPUP)
end
