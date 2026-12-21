--lnui 好友联系人面板：战网好友职业着色与信息行，职业图标与阵营图标
local _,_,_,mygame = GetBuildInfo()

if FriendsFrame_UpdateFriendButton then
    local classTokens = {}

    for token, loc in pairs(LOCALIZED_CLASS_NAMES_MALE) do classTokens[loc] = token end
    for token, loc in pairs(LOCALIZED_CLASS_NAMES_FEMALE) do classTokens[loc] = token end

    local FACTION_TEX = {
        Alliance = "Interface\\FriendsFrame\\PlusManz-Alliance",
        Horde = "Interface\\FriendsFrame\\PlusManz-Horde",
    }

    local function ResolveClass(classID, className, classFilename)
        if classFilename and classFilename ~= "" and RAID_CLASS_COLORS[classFilename] then
            return classFilename
        end

        if classID and classID > 0 then
            local _, token = GetClassInfo(classID)
            if token then return token end
        end

        if className then
            return classTokens[className] or (RAID_CLASS_COLORS[className] and className or nil)
        end
    end

    local function SameProjectOnline(gi)
        if not (gi and gi.isOnline) then return false end
        if gi.clientProgram ~= BNET_CLIENT_WOW then return false end
        return gi.wowProjectID == WOW_PROJECT_ID or gi.wowProjectID == nil
    end

    hooksecurefunc("FriendsFrame_UpdateFriendButton", function(friendbutton)
        if not friendbutton.id then return end

        local btype = friendbutton.buttonType
        local classFile
        local faction
        local accountInfo, gameInfo, info

        if btype == FRIENDS_BUTTON_TYPE_BNET then
            accountInfo = C_BattleNet.GetFriendAccountInfo(friendbutton.id)
            gameInfo = accountInfo and accountInfo.gameAccountInfo

            if gameInfo and SameProjectOnline(gameInfo) then
                classFile = ResolveClass(gameInfo.classID, gameInfo.className, gameInfo.classFilename)
                faction = gameInfo.factionName
            end

            if gameInfo then
                local areaName = gameInfo.areaName
                local realmDisplayName = gameInfo.realmDisplayName
                local characterName = gameInfo.characterName
                local bnname = Ambiguate(accountInfo.battleTag, "short")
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
            end
        elseif btype == FRIENDS_BUTTON_TYPE_WOW then
            info = C_FriendList.GetFriendInfoByIndex(friendbutton.id)

            if info and info.connected then
                classFile = ResolveClass(nil, info.className)
                faction = info.faction
            end
        end

        local logo = friendbutton.gameIcon
        local icon = friendbutton._lnuiClassIcon

        if classFile and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[classFile] then
            if not icon then
                icon = friendbutton:CreateTexture(nil, "OVERLAY")
                friendbutton._lnuiClassIcon = icon

                if logo then
                    icon:SetAllPoints(logo)
                else
                    icon:SetPoint("LEFT", friendbutton, "LEFT", 5, 0)
                    icon:SetSize(22, 22)
                end
            end

            if friendbutton._lnuiClassIconClass ~= classFile then
                friendbutton._lnuiClassIconClass = classFile
                local coords = CLASS_ICON_TCOORDS[classFile]
                icon:SetTexture("Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES")
                icon:SetTexCoord(unpack(coords))
                icon:SetDesaturated(false)
            end

            icon:SetAlpha(1)
            icon:Show()

            if btype == FRIENDS_BUTTON_TYPE_BNET and logo then
                logo:SetAlpha(0)
                friendbutton._lnuiLogoOff = true
            end
        else
            if icon then icon:Hide() end

            if friendbutton._lnuiLogoOff and logo then
                logo:SetAlpha(1)
            end
            friendbutton._lnuiLogoOff = nil
        end

        local factionIcon = friendbutton._lnuiFactionIcon

        if faction and FACTION_TEX[faction] then
            if not factionIcon then
                factionIcon = friendbutton:CreateTexture(nil, "OVERLAY")
                friendbutton._lnuiFactionIcon = factionIcon
                factionIcon:SetSize(24, 24)
            end

            factionIcon:ClearAllPoints()

            local anchorTo = icon or logo

            if anchorTo then
                factionIcon:SetPoint("RIGHT", anchorTo, "LEFT", -4, 0)
            else
                factionIcon:SetPoint("LEFT", friendbutton, "LEFT", 28, 0)
            end

            if friendbutton._lnuiFaction ~= faction then
                friendbutton._lnuiFaction = faction
                factionIcon:SetTexture(FACTION_TEX[faction])
                factionIcon:SetDesaturated(false)
            end

            factionIcon:SetAlpha(1)
            factionIcon:Show()
        else
            if factionIcon then factionIcon:Hide() end
            friendbutton._lnuiFaction = nil
        end
    end)
end
