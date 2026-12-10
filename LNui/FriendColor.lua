local _,_,_,mygame = GetBuildInfo()
local _,ns = ...

if FriendsFrame_UpdateFriendButton then
    local classTokens = {}
    for token, loc in pairs(LOCALIZED_CLASS_NAMES_MALE) do classTokens[loc] = token end
    for token, loc in pairs(LOCALIZED_CLASS_NAMES_FEMALE) do classTokens[loc] = token end
    hooksecurefunc("FriendsFrame_UpdateFriendButton", function(friendbutton)
        if not friendbutton.id then return end
        if friendbutton.buttonType == 3 then return end
        local accountInfo = C_BattleNet.GetFriendAccountInfo(friendbutton.id)
        if not accountInfo then return end
        local gameInfo = accountInfo.gameAccountInfo
        local areaName = gameInfo.areaName
        local realmDisplayName = gameInfo.realmDisplayName
        local characterName = gameInfo.characterName
        local bnname = Ambiguate(accountInfo.battleTag,"short")
        local className = gameInfo.className
        local level = gameInfo.characterLevel
        local gamename = gameInfo.wowProjectID
        local rich = gameInfo.richPresence
        local class = characterName and className and classTokens[className]

        if class then
            friendbutton.name:SetText(bnname.."|c"..RAID_CLASS_COLORS[class].colorStr.." ("..characterName..")".."|r    ")
        end

        if realmDisplayName and areaName and gamename == 1 then
            friendbutton.info:SetText(areaName.."-"..realmDisplayName.."-"..level)
        elseif areaName and gamename == 14 then
            local _,fwq = strsplit("-",rich)

            if realmDisplayName then
                friendbutton.info:SetText("CTM".."-"..areaName.."-"..realmDisplayName.."-"..level)
            elseif fwq then
                friendbutton.info:SetText("CTM".."-"..areaName.."-"..fwq.."-"..level)
            end
        elseif areaName and gamename == 11 then
            local _,fwq = strsplit("-",rich)

            if realmDisplayName then
                friendbutton.info:SetText("WLK".."-"..areaName.."-"..realmDisplayName.."-"..level)
            elseif fwq then
                friendbutton.info:SetText("WLK".."-"..areaName.."-"..fwq.."-"..level)
            end
        elseif areaName and gamename == 2 then
            local _,fwq = strsplit("-",rich)

            if realmDisplayName then
                friendbutton.info:SetText("(怀旧60)".."-"..areaName.."-"..realmDisplayName.."-"..level)
            elseif fwq then
                friendbutton.info:SetText("(怀旧60)".."-"..areaName.."-"..fwq.."-"..level)
            end
        end

        if mygame > 90000 then
            if not gamename or gamename == 1 then
                friendbutton.name:SetAlpha(1)
                friendbutton.info:SetAlpha(1)
            else
                friendbutton.name:SetAlpha(.4)
                friendbutton.info:SetAlpha(.4)
            end
        end
    end)
end
