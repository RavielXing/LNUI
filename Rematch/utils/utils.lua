local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.utils = {}

function rematch.utils:Write(...)
    print(format("%sRematch:\124r",C.HEX_GOLD),...)
end

function rematch.utils:WriteSystem(text)

    for i=1,NUM_CHAT_WINDOWS do
        local frame = _G["ChatFrame"..i]

        if frame and frame:IsEventRegistered("CHAT_MSG_SYSTEM") then
            local color = C_ChatInfo.GetColorForChatType("SYSTEM")
            frame:AddMessage(text,color.r,color.g,color.b)
        end
    end
end

local locale = GetLocale()
local useAltSensitivity = locale=="ruRU" or locale=="deDE"
local useUnaccent = locale=="frFR" or locale=="deDE" or locale=="itIT" or locale=="esES" or locale=="esMX" or locale=="ptPT" or locale=="ptBR"
local accentMap = {
    ["à"]="a", ["á"]="a", ["â"]="a", ["ã"]="a", ["ä"]="a", ["ç"]="c", ["è"]="e",
    ["é"]="e", ["ê"]="e", ["ë"]="e", ["ì"]="i", ["í"]="i", ["î"]="i", ["ï"]="i",
    ["ñ"]="n", ["ò"]="o", ["ó"]="o", ["ô"]="o", ["õ"]="o", ["ö"]="o", ["ù"]="u",
    ["ú"]="u", ["û"]="u", ["ü"]="u", ["ý"]="y", ["ÿ"]="y", ["À"]="A", ["Á"]="A",
    ["Â"]="A", ["Ã"]="A", ["Ä"]="A", ["Ç"]="C", ["È"]="E", ["É"]="E", ["Ê"]="E",
    ["Ë"]="E", ["Ì"]="I", ["Í"]="I", ["Î"]="I", ["Ï"]="I", ["Ñ"]="N", ["Ò"]="O",
    ["Ó"]="O", ["Ô"]="O", ["Õ"]="O", ["Ö"]="O", ["Ù"]="U", ["Ú"]="U", ["Û"]="U",
    ["Ü"]="U", ["Ý"]="Y"
}

local function literal(c) return "%"..c end

local function caseinsensitive(c) return format("[%s%s]",c:lower(),c:upper()) end

local function unaccent(c) return accentMap[c] or c end

function rematch.utils:DesensitizeText(text)

	if type(text)=="string" then
        text = text:trim()

        if useUnaccent and text:match("[\128-\244]") then
            text = text:gsub("[%z\1-\127\194-\244][\128-\191]*",unaccent)
        end

		if useAltSensitivity then
			return text:gsub("[%(%)%.%%%+%-%*%?%[%]%^%$]",literal):lower()
		else
			return text:gsub("[%(%)%.%%%+%-%*%?%[%]%^%$]",literal):gsub("%a",caseinsensitive)
		end
	else
        return ""
    end
end

function rematch.utils:match(pattern,...)

	if type("pattern")=="string" then
		for i=1,select("#",...) do
			local candidate = select(i,...)

			if type(candidate)=="string" then
                if useUnaccent and candidate:match("[\128-\244]") then
                    candidate = candidate:gsub("[%z\1-\127\194-\244][\128-\191]*",unaccent)
                end

				if useAltSensitivity and candidate:lower():match(pattern) then
					return true
				elseif candidate:match(pattern) then
					return true
				end
			end
		end
	end

	return false
end

function rematch.utils:GetBadgeAsText(index,size,borderless)
    size = size or 0
    local left = index%8*32
    local top = floor(index/8)*32
    local file = format("Interface\\AddOns\\Rematch\\textures\\badges-%s",borderless and "borderless" or "borders")

    return format("\124T%s:%d:%d:0:0:256:256:%d:%d:%d:%d\124t",file,size,size,left,left+32,top,top+32)
end

function rematch.utils:PetTypeAsText(petType,size,borderless)

    if not size then
        size = 16
    end

	local pattern = "\124TInterface\\PetBattles\\PetIcon-%s:%d:%d:0:0:128:256:102:63:129:168\124t"

    if borderless then
        pattern = "\124TInterface\\Icons\\Pet_Type_%s:%d:%d\124t"
    end

	local suffix = PET_TYPE_SUFFIX[petType]

	return suffix and format(pattern,suffix,size,size) or "?"
end

function rematch.utils:IconAsText(icon,size)

    if not size then
        size = 16
    end

    return format("\124T%s:%d:%d:0:0:64:64:5:59:5:59\124t",icon,size,size)
end

local digitsOut = {}
local digitsIn = "0123456789ABCDEFGHIJKLMNOPQRSTUV"

function rematch.utils:ToBase32(number)
	number = tonumber(number)

	if number then
		wipe(digitsOut)
		number = math.abs(floor(number))

		repeat
			local digit = (number%32) + 1
			number = floor(number/32)
			tinsert(digitsOut,1,digitsIn:sub(digit,digit))
		until number==0

		return table.concat(digitsOut,"")
	end
end

function rematch.utils:HexToRGB(hex)

    if not hex or hex:len()~=6 then
        return 0.9,0.9,0.9
    else
        local r = tonumber(hex:sub(1,2),16)/255
        local g = tonumber(hex:sub(3,4),16)/255
        local b = tonumber(hex:sub(5,6),16)/255

        return r or 0.9,g or 0.9,b or 0.9
    end
end

function rematch.utils:GetIDType(id)

    if type(id)=="string" then
        return (id:match("(.-):.+"))
    end
end

function rematch.utils:GetFormattedMarkerName(marker)

    if marker and C.MARKER_COLORS[marker] and _G["RAID_TARGET_"..marker] then
        return "\124cff"..C.MARKER_COLORS[marker]..(settings.PetMarkerNames[marker] or _G["RAID_TARGET_"..marker])
    end
end

function rematch.utils:GetFormattedTeamName(teamID)
    local team = rematch.savedTeams[teamID]

    if team then
        local group = rematch.savedGroups[team.groupID]
        local color = group and (settings.ColorTeamNames and group.color) or "E8E8E8"

        return format("\124cff%s%s\124r",color,team.name or "")
    end
end

function rematch.utils:GetFormattedGroupName(groupID)
    local group = rematch.savedGroups[groupID]

    if group then
        local color = group.color or "FFD200"

        return format("\124cff%s%s\124r",color,group.name or "")
    end
end

function rematch.utils:GetFormattedTargetName(targetID)
    local name = rematch.targetInfo:GetNpcName(targetID)

    if name==C.CACHE_RETRIEVING then
        return name
    else
        local expansionID = rematch.targetInfo:GetExpansionID(targetID)
        local color = expansionID and (settings.ColorTargetNames and C.EXPANSION_COLORS[expansionID]) or "E8E8E8"

        return format("\124cff%s%s\124r",color,name or "")
    end
end

function rematch.utils:GetFormattedHeaderName(headerID)
    local name = rematch.targetInfo:GetHeaderName(headerID)
    local expansionID = rematch.targetInfo:GetHeaderExpansionID(headerID)
    local color = expansionID and C.EXPANSION_COLORS[expansionID] or "FFD200"

    return format("\124cff%s%s\124r",color,name or "")
end

function rematch.utils:GetFormattedPlaceholderName(placeholderID)
    local color = "808080"
    local name = placeholderID
    local groupID = tonumber(placeholderID)

    if groupID then
        if groupID==C.FAVORITE_TEAMS_GROUPID then
            name = L["No favorite teams"]
        elseif groupID==C.UNGROUPED_TEAMS_GROUPID then
            name = L["No ungrouped teams"]
        else
            name = L["No teams in this group"]
        end
    end

    return format("\124cff%s%s\124r",color,name)
end

function rematch.utils:GetFormattedExpansionName(expansionID)
    local color = expansionID and C.EXPANSION_COLORS[expansionID] or "E8E8E8"

    return format("\124cff%s%s\124r",color,_G["EXPANSION_NAME"..expansionID] or UNKNOWN)
end

function rematch.utils:GetFormattedActionName(actionID)

    if actionID=="cage" then
        return L["Cage Pet (Without Confirmation)"]
    elseif actionID=="favorite" then
        return L["Set/Remove Favorite"]
    elseif actionID=="leveling" then
        return L["Add/Remove From Leveling Queue"]
    elseif actionID=="marker:0" then
        return L["Remove Pet Tags"]
    elseif type(actionID)=="string" then
        local markerIndex = actionID:match("marker:(.+)")

        if tonumber(markerIndex) then
            return format(L["Set/Remove Pet Tag: %s"],rematch.utils:GetFormattedMarkerName(tonumber(markerIndex)))
        end
    end

    return actionID
end

function rematch.utils:SetDimText(fontstring,dim,r,g,b)

    if not r then
        r,g,b = 1,0.82,0
    end

    if dim then
        fontstring:SetTextColor(0.5,0.5,0.5)
    else
        fontstring:SetTextColor(r,g,b)
    end
end

function rematch.utils:TableInsertDistinct(otable,value,noNils)

    if value==nil and noNils then
        return
    end

    for _,candidate in ipairs(otable) do
        if candidate==value then
            return
        end
    end

    tinsert(otable,value)
end

function rematch.utils:TableRemoveByValue(otable,value)

    for i=#otable,1,-1 do
        if otable[i]==value then
            tremove(otable,i)
        end
    end
end

function rematch.utils:TableMoveValueAfter(otable,value,after)

    if value==after then
        return
    end

    rematch.utils:TableRemoveByValue(otable,value)

    if after==C.TOP_OF_LIST then
        table.insert(otable,1,value)

        return
    end

    for index,candidate in ipairs(otable) do
        if candidate==after then
            table.insert(otable,index+1,value)

            return
        end
    end
end

function rematch.utils:GetIndexByValue(otable,value)

    for index,candidate in ipairs(otable) do
        if candidate==value then
            return index
        end
    end
end

function rematch.utils:GetSize(utable)
    local count = 0

    if type(utable)=="function" then
        for id in utable() do
            count = count + 1
        end
    elseif type(utable)=="table" then
        for id in pairs(utable) do
            count = count + 1
        end
    end

    return count
end

function rematch.utils:AreSame(utable1,utable2,forTeams)
    local utype1 = type(utable1)
    local utype2 = type(utable2)

    if utype1~=utype2 then
        return false
    elseif utype1~="table" then
        return utable1==utable2
    end

    for k,v in pairs(utable1) do
        if forTeams and k=="teamID" then
        elseif forTeams and k=="name" then
            if not self:AreSame((v or ""):lower(),(utable2[k] or ""):lower()) then
                return false
            end
        elseif not self:AreSame(v,utable2[k]) then
            return false
        end
    end

    for k,v in pairs(utable2) do
        if forTeams and k=="teamID" then
        elseif forTeams and k=="name" then
            if not self:AreSame((v or ""):lower(),(utable1[k] or ""):lower()) then
                return false
            end
        elseif not self:AreSame(v,utable1[k]) then
            return false
        end
    end

    return true
end

function rematch.utils:AnyEquals(value,...)

    for i=1,select("#",...) do
        if value and value==select(i,...) then
            return true
        end
    end

    return false
end

local uiJustChanged = false

function rematch.utils:SetUIJustChanged()
    uiJustChanged = true
    rematch.timer:Start(0.05,rematch.utils.ResetUIJustChanged)
end

function rematch.utils:ResetUIJustChanged()
    uiJustChanged = false
end

function rematch.utils:GetUIJustChanged()
    return uiJustChanged
end

function rematch.utils:GetCorner(frame,reference)
    local fx,fy = frame:GetCenter()
    local fScale = frame:GetEffectiveScale()
    local rx,ry = reference:GetCenter()
    local rScale = reference:GetEffectiveScale()
    fx = fx*fScale
    fy = fy*fScale
    rx = rx*rScale
    ry = ry*rScale
	ry=ry*1.2

	if fx<rx and fy<ry then
		return "BOTTOMLEFT","TOPRIGHT"
	elseif fx<rx and fy>ry then
		return "TOPLEFT","BOTTOMRIGHT"
	elseif fx>rx and fy>ry then
		return "TOPRIGHT","BOTTOMLEFT"
	else
		return "BOTTOMRIGHT","TOPLEFT"
	end
end

function rematch.utils:GetFrameForReference(startingFrame)
    local frame = startingFrame

    while frame do
        frame = frame:GetParent()

        if frame and (frame==rematch.frame or frame==rematch.dialog) then
            return frame
        end
    end

    return startingFrame
end

local currentMenuID = 0

function rematch.utils:GetNewMenuID()
    currentMenuID = currentMenuID + 1

    return currentMenuID
end

function rematch.utils:GetBuffIndex(spellID)
    local index = 0
    local buff

    repeat
        index = index + 1
        buff = C_UnitAuras.GetBuffDataByIndex("player",index)

        if buff and buff.spellId==spellID then
            return index
        end

    until not buff
end

function rematch.utils:GetItemBuff(itemID)
    local buffName, spellID = C_Item.GetItemSpell(itemID)

    if buffName and C_UnitAuras.GetPlayerAuraBySpellID(spellID) then
        return buffName, spellID
    end
end

local rarityColors = CopyTable(ITEM_QUALITY_COLORS)
rarityColors[Enum.ItemQuality.Rare].r = 0.125
rarityColors[Enum.ItemQuality.Rare].g = 0.56422
rarityColors[Enum.ItemQuality.Rare].b = 0.99166
rarityColors[Enum.ItemQuality.Rare].hex = "\124cff2090fd"

function rematch.utils:GetRarityColor(rarity)
    return rarity and rarityColors[rarity] or rarityColors[Enum.ItemQuality.Common]
end

function rematch.utils:UpdateStatusBar(statusbar,value,maxValue,width,r,g,b)
    local percent = value and maxValue and maxValue>0 and value/maxValue or 0

    if percent==0 then
        statusbar:Hide()
    else
        statusbar:Show()
        statusbar:SetWidth(percent*width)
        statusbar:SetVertexColor(r or 0,g or 0,b or 0)
    end
end

local spoolFunc

function rematch.utils:SpoolText(editbox,text,highlight)

    if spoolFunc then
        rematch.timer:Stop(spoolFunc)
    end

    editbox:SetText("")
    editbox:ClearFocus()
    local maxLines = #text

    if maxLines==0 then
        return
    end

    local pleaseWait = editbox:GetParent().PleaseWait

    if pleaseWait then
        pleaseWait.Text:SetText(L["Please Wait..."])
    end

    if maxLines>10 and pleaseWait then
        pleaseWait:Show()
    end

    local chunkSize = C.EXPORT_CHUNK_FAST
    local totalWidth = 0

    for _,line in ipairs(text) do
        totalWidth = totalWidth + line:len()
    end

    local averageWidth = totalWidth/maxLines

    if averageWidth > 200 then
        chunkSize = C.EXPORT_CHUNK_SLOW
    elseif totalWidth/maxLines > 50 then
        chunkSize = C.EXPORT_CHUNK_MEDIUM
    end

    spoolFunc = function(firstRun)

        if not firstRun and not editbox:IsVisible() then
            return
        end

        if pleaseWait then
            rematch.utils:UpdateStatusBar(pleaseWait.Bar,maxLines-#text,maxLines,196,1,0.82,0)
        end

        local lines = ""

        for i=1,chunkSize do
            local line = text[1]

            if line then
                lines = lines..line.."\n"
                tremove(text,1)
            end
        end

        editbox:Insert(lines)

        if #text>0 then
            rematch.timer:Start(0,spoolFunc)

            return
        end

        if pleaseWait then
            pleaseWait:Hide()
        end

        editbox:SetCursorPosition(0)

        if highlight then
            editbox:HighlightText()
        end

        editbox:SetFocus(true)
    end

    spoolFunc(true)
end

function rematch.utils:UpdateStatusBar(statusbar,value,maxValue,width,r,g,b)
    local percent = value and maxValue and maxValue>0 and value/maxValue or 0

    if percent==0 then
        statusbar:Hide()
    else
        statusbar:Show()
        statusbar:SetWidth(percent*width)
        statusbar:SetVertexColor(r or 0,g or 0,b or 0)
    end
end

function rematch.utils:HideWidgets()
    rematch.tooltip:Hide()
    rematch.menus:Hide()
    rematch.cardManager:HideAllCards()
    rematch.miniLoadoutPanel.AbilityFlyout:Hide()
    rematch.loadoutPanel.AbilityFlyout:Hide()
    rematch.dragFrame:Hide()
end

function rematch.utils:TintTexture(texture,tint)

    if not tint then
        texture:SetDesaturated(false)
        texture:SetVertexColor(1,1,1)
    elseif tint=="red" then
        texture:SetDesaturated(true)
        texture:SetVertexColor(1,0.25,0.25)
    elseif tint=="grey" then
        texture:SetDesaturated(true)
        texture:SetVertexColor(0.75,0.75,0.75)
    end
end

function rematch.utils:GetBadgeCoordsByPetType(petType)

    if petType and petType>=1 and petType<=10 then
        local x = (petType-1)%8
        local y = floor((petType-1)/8)

        return x/8,(x+1)/8,y/8,(y+1)/8
    else
        return 0.25,.375,0.125,0.25
    end
end

function rematch.utils:IsPetOnCursor()
    local cursorType,petID = GetCursorInfo()

    return cursorType=="battlepet" and true or false
end

function rematch.utils:GetPetCursorInfo(includeLevelingInfo)
    local cursorType,petID = GetCursorInfo()
    local canLevel,alreadyQueued,queueIndex

    if cursorType=="battlepet" and petID then
        if includeLevelingInfo then
            canLevel = rematch.queue:PetIDCanLevel(petID)
            alreadyQueued = rematch.queue:IsPetLeveling(petID)
            queueIndex = rematch.queue:GetPetIndex(petID)

            return petID,canLevel,alreadyQueued,queueIndex
        else
            return petID
        end
    end

    return false
end

function rematch.utils:GetBattlePetID(petID)

    if C_PetBattles.IsInBattle() and C_PetJournal.PetIsSlotted(petID) then
        for i=1,3 do
            local slottedPetID = C_PetJournal.GetPetLoadOutInfo(i)

            if petID==slottedPetID then
                return "battle:1:"..i
            end
        end
    end

    return petID
end

function rematch.utils:IsJournalLocked()
    return (C_PetBattles.GetPVPMatchmakingInfo() or not C_PetJournal.IsJournalUnlocked()) and true or false
end

function rematch.utils:IsJournalUnlocked()
    return not rematch.utils:IsJournalLocked()
end

function rematch.utils:HandleSpecialPetClicks(petID)

    if SpellIsTargeting() then
        local petInfo = rematch.petInfo:Fetch(petID)

        if petInfo.idType=="pet" and petInfo.isOwned then
            C_PetJournal.SpellTargetBattlePet(petID)
        end

        return true
    end

    if IsModifiedClick("CHATLINK") then
        local petInfo = rematch.petInfo:Fetch(petID)

        if AuctionHouseFrame and AuctionHouseFrame.SearchBar.SearchBox:IsVisible() and petInfo.speciesName then
            AuctionHouseFrame.SearchBar.SearchBox:SetText(petInfo.speciesName)
        elseif petInfo.isOwned and petInfo.idType=="pet" then
            ChatEdit_InsertLink(C_PetJournal.GetBattlePetLink(petID))
        end

        return true
    end
end

function rematch.utils:HandleSpecialAbilityClicks(abilityID,petID)

    if abilityID and IsModifiedClick("CHATLINK") and C_PetBattles.GetAbilityInfoByID(abilityID) then
        local petInfo = rematch.petInfo:Fetch(petID)
        local link = GetBattlePetAbilityHyperlink(abilityID,petInfo.maxHealth or 100,petInfo.power or 0,petInfo.speed or 0)

        if link then
            ChatEdit_InsertLink(link)
        end

        return true
    end
end

function rematch.utils:Evaluate(expression,info,subject)

    if type(expression)=="function" then
        return expression(info,subject)
    else
        return expression
    end
end

function rematch.utils:GetDateTime()
    return tonumber(date("%Y%m%d%H%M%S"))
end
