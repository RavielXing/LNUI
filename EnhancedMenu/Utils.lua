local _, EM = ...
local L = EM.L
local F = EM.funcs

local LRI = LibStub("LibRealmInfo")

local IsSecret = issecretvalue or function() return false end

StaticPopupDialogs["ENHANCED_MENU_COPY_URL"] = {
    text = L["PRESS_TO_COPY"],
    button1 = CLOSE,
    whileDead = true,
    hideOnEscape = true,
    hasEditBox = true,
    editBoxWidth = 250,
    maxLetters = 0,
    EditBoxOnEscapePressed = function(self)
        self:GetParent():Hide()
    end,
    OnShow = function(self, data)
        local editBox = self.EditBox or self.editBox
        local value = data or self.data or self.text_arg1 or self.text_arg2 or ""
        editBox:SetText(value)
        editBox:HighlightText()
        editBox:SetScript("OnKeyDown", function(_, key)
            if key == "C" and IsControlKeyDown() then
                C_Timer.After(.1, function()
                    editBox:GetParent():Hide()
                    UIErrorsFrame:AddMessage(L["COPIED_TO_CLIP"])
                end)
            end
        end)
    end,
}

function F:ShowArmoryURL(characterName, realmName)
	if IsSecret(characterName) or IsSecret(realmName) then
		StaticPopup_Show("ENHANCED_MENU_COPY_URL", nil, nil, string.format("%s-%s", characterName, realmName))
		return
	end

    local id, name, nameForAPI, rules, locale, battlegroup, region, timezone, connectedIDs, englishName, englishNameForAPI = LRI:GetRealmInfo(realmName)

    if not name then
        StaticPopup_Show("ENHANCED_MENU_COPY_URL", nil, nil, string.format("%s-%s", characterName, realmName))
        return
    end

    region = strlower(region)

    locale = strlower(strsub(locale, 1, 2).."-"..strsub(locale, 3, 4))
    realmName = string.gsub(englishName, "'", "")
    realmName = strlower(string.gsub(realmName, " ", "-"))

    local armory
    if LRI:GetCurrentRegion() == "CN" then
        armory = "https://wow.blizzard.cn/character/#/"..realmName.."/"..characterName
    else
        armory = "https://worldofwarcraft.com/"..locale.."/character/"..region.."/"..realmName.."/"..characterName
    end
    StaticPopup_Show("ENHANCED_MENU_COPY_URL", nil, nil, armory)
end

function F:ShowWCLURL(characterName, realmName)
	if IsSecret(characterName) or IsSecret(realmName) then
		StaticPopup_Show("ENHANCED_MENU_COPY_URL", nil, nil, string.format("%s-%s", characterName, realmName))
		return
	end

    local id, name, nameForAPI, rules, locale, battlegroup, region, timezone, connectedIDs, englishName, englishNameForAPI = LRI:GetRealmInfo(realmName)

    if not name then
        StaticPopup_Show("ENHANCED_MENU_COPY_URL", nil, nil, string.format("%s-%s", characterName, realmName))
        return
    end

    region = strlower(region)
    local wcl = "https://"..region..".warcraftlogs.com/character/"..region.."/"..realmName.."/"..characterName
    StaticPopup_Show("ENHANCED_MENU_COPY_URL", nil, nil, wcl)
end

function F:ShowRaiderIO(characterName, realmName)
	if IsSecret(characterName) or IsSecret(realmName) then
		StaticPopup_Show("ENHANCED_MENU_COPY_URL", nil, nil, string.format("%s-%s", characterName, realmName))
		return
	end

    local id, name, nameForAPI, rules, locale, battlegroup, region, timezone, connectedIDs, englishName, englishNameForAPI = LRI:GetRealmInfo(realmName)

    if not name then
        StaticPopup_Show("ENHANCED_MENU_COPY_URL", nil, nil, string.format("%s-%s", characterName, realmName))
        return
    end

    region = strlower(region)
    realmName = string.gsub(englishName, "'", "")
    realmName = strlower(string.gsub(realmName, " ", "-"))

    local rio = "https://raider.io/characters/"..region.."/"..realmName.."/"..characterName
    StaticPopup_Show("ENHANCED_MENU_COPY_URL", nil, nil, rio)
end

function F:ShowName(characterName, realmName)
	local fullName
	if IsSecret(characterName) or IsSecret(realmName) then
		fullName = string.format("%s-%s", characterName, realmName)
	else
		local _, name, nameForAPI = LRI:GetRealmInfo(realmName)
		fullName = string.format("%s-%s", characterName, nameForAPI or realmName)
	end

    if not IsSecret(fullName) and SendMailNameEditBox and SendMailNameEditBox:IsVisible() then
        SendMailNameEditBox:SetText(fullName)
        SendMailNameEditBox:HighlightText()
    else
        StaticPopup_Show("ENHANCED_MENU_COPY_URL", nil, nil, fullName)
    end
end

StaticPopupDialogs["ENHANCED_MENU_CONFIRM_GUILD_INVITE"] = {
    text = "",
    button1 = YES,
    button2 = NO,
    OnAccept = function() end,
    timeout = 0,
    whileDead = 1,
    hideOnEscape = 1,
}
function F:ConfirmGuildInvite(characterName, realmName)
    if IsSecret(characterName) or IsSecret(realmName) then
        C_GuildInfo.Invite(string.format("%s-%s", characterName, realmName))
        return
    end

    local _, name, nameForAPI = LRI:GetRealmInfo(realmName)
    local fullName = string.format("%s-%s", characterName, nameForAPI or realmName)

    StaticPopupDialogs["ENHANCED_MENU_CONFIRM_GUILD_INVITE"].text = CHAT_GUILD_INVITE_SEND .. "\n" .. fullName
    StaticPopupDialogs["ENHANCED_MENU_CONFIRM_GUILD_INVITE"].OnAccept = function() GuildInvite(fullName) end
    StaticPopup_Show("ENHANCED_MENU_CONFIRM_GUILD_INVITE")
end
