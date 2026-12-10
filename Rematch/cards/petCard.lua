local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.petCard = RematchPetCard
rematch.events:Register(rematch.petCard,"PLAYER_LOGIN",function(self)
    self.Title:SetText(L["Pet Card"])
    rematch.cardManager:Register("PetCard",self,{
        update = self.Update,
        lockUpdate = self.UpdateLock,
        pinUpdate = self.UpdatePinButton,
        shouldShow = self.ShouldShow
    })
	local font,size,flag = self.Content.Top.Name:GetFont()
	self.Content.Top.Name:SetFont(font,size+1,flag)
    self.Content.Front.Stats.AltFlipHelp.Text:SetFontObject("GameFontHighlightSmall")
    self.Content.Front.Stats.AltFlipHelp.Text:SetTextColor(0.6,0.6,0.6)
    self.Content.Back.Racial.DamageTaken:SetText(L["Damage\nTaken"])
	self.Content.Back.Racial.StrongFrom:SetText(L["from"])
	self.Content.Back.Racial.WeakFrom:SetText(L["from"])
	self.Content.Back.Racial.StrongAbilities:SetText(L["abilities"])
	self.Content.Back.Racial.WeakAbilities:SetText(L["abilities"])
    local breedSource,breedSourceName = rematch.breedInfo:GetBreedSource()

    if breedSource then
        self.Content.Front.Stats.BreedTable.Title:SetText(breedSource=="PetTracker" and L["Possible Breeds"] or L["Stats as \124cff0070ddRare\124r level 25"])
        self.Content.Front.Stats.BreedTable.Footer:SetText(format(L["All breed data pulled from %s%s\124r"],C.HEX_WHITE,breedSourceName))
        self.Content.Front.Stats.BreedTable.NoBreeds:SetText(L["No known breeds :("])
    end

    self.Content.Front.Stats.Buttons = {}
    self.heights = {
        chrome = C.PET_CARD_CHROME_HEIGHT,
    }
    self:Configure()
    hooksecurefunc("SetItemRef",self.SetItemRef)
    rematch.menus:Register("AbilityMenu",{
        {title=rematch.petCard.GetAbilityNameByID},
        {text=L["Find Pets With This Ability"], func=rematch.petCard.FindPetsWithAbility},
    })
end)

function rematch.petCard:GetAbilityNameByID(abilityID)
    return (select(2,C_PetBattles.GetAbilityInfoByID(abilityID)))
end

function rematch.petCard:FindPetsWithAbility(abilityID)
    local abilityName = rematch.petCard:GetAbilityNameByID(abilityID)

    if abilityName then
        rematch.layout:SummonView("pets")
        local exactSearch = '"'..abilityName..'"'
        rematch.filters:SetSearch(exactSearch)
        rematch.petsPanel.Top.SearchBox:SetText(exactSearch)
        rematch.petsPanel:Update()
    end
end

function rematch.petCard:Update(petID)

    if petID then
        self.petID = petID
    end

    self:ResetHeights()
    local petInfo = rematch.petInfo:Fetch(self.petID)

    if not petInfo.name then
        rematch.petCard:Hide()
    end

    if petInfo.isSpecialType then
        self.hardFlip = false
        self.softFlip = false
    end

    self.Content.Top:Update()
    self.Content.Back.Source:Update()
    self.Content.Back.Racial:Update()
    self.Content.Back.Lore:Update()
    self.Content.Front.Abilities:Update()
    self.Content.Front.Stats:UpdateBottom()
    self.Content.Front.Stats:UpdateTop()
    self.Content.Front.Stats:UpdateArt()
    self.Content.Front.Stats:UpdateModel()
    self:UpdateSearchHits()
    local backHeight = self.heights.chrome + self.heights.top + self.heights.source + self.heights.lore + self.heights.racial
    local frontHeight = self.heights.chrome + self.heights.top + self.heights.statsTop + self.heights.statsBottom + self.heights.abilities
    self:SetHeight(max(backHeight,frontHeight))
    self:FlipCard()
    self:UpdatePinButton()
end

function rematch.petCard:FlipCard()
    local petInfo = rematch.petInfo:Fetch(self.petID)
    local isFlipKeyUsed = self:IsFlipKeyUsed()

    if not petInfo.isSpecialType and (isFlipKeyUsed or self.softFlip or self.hardFlip) and not (isFlipKeyUsed and self.hardFlip) then
        self.Content.Front:Hide()
        self.Content.Back:Show()
    else
        self.Content.Back:Hide()
        self.Content.Front:Show()
    end

    self.FlipButton:SetShown(not petInfo.isSpecialType and self.hardFlip)
end

function rematch.petCard:MODIFIER_STATE_CHANGED(key,down)

    if self:IsFlipKeyUsed(key) then
        self:FlipCard()
    end
end

function rematch.petCard:Configure()

    if settings.PetCardMinimized then
        self.MinimizeButton:SetIcon("maximize")
        self.Content.Top:SetHeight(C.PET_CARD_TOP_MINIMIZED_HEIGHT)
        self.Content.Top.PetIcon:SetSize(C.PET_CARD_TOP_ICON_MINIMIZED_SIZE,C.PET_CARD_TOP_ICON_MINIMIZED_SIZE)
        self.Content.Top.TypeIcon:SetSize(C.PET_CARD_TOP_ICON_MINIMIZED_SIZE,C.PET_CARD_TOP_ICON_MINIMIZED_SIZE)
        self.Content.Top.PetIcon:SetPoint("TOPLEFT",4,-3)
        self.Content.Front.Abilities:SetHeight(C.PET_CARD_ABILITIES_MINIMIZED_HEIGHT)

        for i=1,6 do
            self.Content.Front.Abilities.Buttons[i]:SetHeight(28)
            self.Content.Front.Abilities.Buttons[i].Icon:SetSize(24,24)
            self.Content.Front.Abilities.Buttons[i].Border:SetSize(28,28)
            self.Content.Front.Abilities.Buttons[i].TypeDecal:SetSize(40,28)
        end
    else
        self.MinimizeButton:SetIcon("minimize")
        self.Content.Top:SetHeight(C.PET_CARD_TOP_NORMAL_HEIGHT)
        self.Content.Top.PetIcon:SetSize(C.PET_CARD_TOP_ICON_NORMAL_SIZE,C.PET_CARD_TOP_ICON_NORMAL_SIZE)
        self.Content.Top.TypeIcon:SetSize(C.PET_CARD_TOP_ICON_NORMAL_SIZE,C.PET_CARD_TOP_ICON_NORMAL_SIZE)
        self.Content.Top.PetIcon:SetPoint("TOPLEFT",4,-4)
        self.Content.Front.Abilities:SetHeight(C.PET_CARD_ABILITIES_NORMAL_HEIGHT)

        for i=1,6 do
            self.Content.Front.Abilities.Buttons[i]:SetHeight(32)
            self.Content.Front.Abilities.Buttons[i].Icon:SetSize(28,28)
            self.Content.Front.Abilities.Buttons[i].Border:SetSize(32,32)
            self.Content.Front.Abilities.Buttons[i].TypeDecal:SetSize(46,32)
        end
    end
end

function rematch.petCard:UpdatePinButton()
    local isPinned = rematch.cardManager:IsCardPinned(self)
    self.PinButton:SetShown(isPinned)

    if isPinned then
        self.FlipButton:SetPoint("TOPLEFT",self.PinButton,"TOPRIGHT")
    else
        self.FlipButton:SetPoint("TOPLEFT",1,-1)
    end
end

function rematch.petCard:UpdateLock()

    if rematch.bottombar:IsVisible() then
        rematch.bottombar:Update()
    end

    if rematch.petsPanel:IsVisible() then
        rematch.petsPanel.List:Select("PetCard",rematch.petCard:IsVisible() and rematch.cardManager:IsCardLocked(rematch.petCard) and rematch.petCard.petID)
    end

    if rematch.queuePanel:IsVisible() then
        rematch.queuePanel.List:Select("PetCard",rematch.petCard:IsVisible() and rematch.cardManager:IsCardLocked(rematch.petCard) and rematch.queue:GetPetIndex(rematch.petCard.petID))
    end

    if rematch.cardManager:IsCardLocked(rematch.petCard) then
        local petID = rematch.petCard.petID
        local petInfo = rematch.petInfo:Fetch(petID)

        if petInfo.needsFanfare then
            rematch.petCard.Content.Front.Stats.PetModel:StartUnwrapAnimation(function()
                C_PetJournal.ClearFanfare(petID)
                rematch.frame:Update()
                rematch.timer:Start(0.5,rematch.frame.Update,rematch.frame)
            end)
        end
    end
end

function rematch.petCard.Content.Top:Update()
    local petInfo = rematch.petInfo:Fetch(rematch.petCard.petID)
    self.Back:SetDesaturated(not petInfo.isOwned)
    self.Name:SetText(petInfo.name)
    self.PetIcon:SetTexture(petInfo.icon)
    self.TypeIcon:SetTexture(petInfo.suffix and "Interface\\Icons\\Icon_PetFamily_"..petInfo.suffix or petInfo.icon)

    if settings.ColorPetNames and petInfo.color then
        self.Name:SetTextColor(petInfo.color.r,petInfo.color.g,petInfo.color.b)
    else
        self.Name:SetTextColor(1,0.82,0)
    end

    rematch.petCard.heights.top = settings.PetCardMinimized and C.PET_CARD_TOP_MINIMIZED_HEIGHT or C.PET_CARD_TOP_NORMAL_HEIGHT
end

function rematch.petCard.Content.Front.Abilities:Update()
    local petInfo = rematch.petInfo:Fetch(rematch.petCard.petID)
    self.Back:SetDesaturated(not petInfo.isOwned)
    local altText

    if petInfo.idType=="leveling" then
        altText = L["When this team loads, your current leveling pet will go in this spot."]
    elseif petInfo.idType=="ignored" then
        altText = L["When this team loads, this spot will be ignored."]
    elseif petInfo.idType=="random" then
        altText = L["When this team loads, a random high level pet will go in this spot."]
    elseif petInfo.idType=="unnotable" then
        altText = L["The pets for this target are not recorded due to this target not being notable."]
    elseif not petInfo.canBattle then
        altText = BATTLE_PET_CANNOT_BATTLE
    end

    self.AltText:SetShown(altText and true or false)

    if altText then
        self.AltText:SetText(altText)

        for i=1,6 do
            self.Buttons[i]:Hide()
        end
    else
        local abilityList = petInfo.abilityList
        local teamID,teamAbility1,teamAbility2,teamAbility3 = rematch.petCard:GetTeamInfo()
        local buttonIndex = 1

        for i=1,6 do
            local abilityID = abilityList[i]

            if abilityID then
                local button = self.Buttons[buttonIndex]
                local _,name,icon,_,_,_,petType = C_PetBattles.GetAbilityInfoByID(abilityID)

                if name and icon then
                    button.abilityID = abilityID
                    button.Name:SetText(name)
                    button.Icon:SetTexture(icon)

                    if petType then
                        local x = ((petType-1)%4)*0.25
                        local y = floor((petType-1)/4)*0.25
                        button.TypeDecal:SetTexCoord(x,x+0.25,y,y+0.171875)
                        button.TypeDecal:Show()
                    else
                        button.TypeDecal:Hide()
                    end

                    button:Show()

                    if teamID then
                        local compareAbility = (i-1)%3==0 and teamAbility1 or (i-1)%3==1 and teamAbility2 or (i-1)%3==2 and teamAbility3
                        rematch.petCard:DimAbility(button,compareAbility and compareAbility~=0 and not (abilityID==compareAbility))
                    else
                        rematch.petCard:DimAbility(button,false)
                    end
                else
                    button.abilityID = nil
                    button:Hide()
                end

                buttonIndex = buttonIndex + 1
            end
        end

        for i=buttonIndex,6 do
            self.Buttons[i].abilityID = nil
            self.Buttons[i]:Hide()
        end

        self.Buttons[1]:SetPoint("TOPLEFT",rematch.utils:GetSize(abilityList)<=3 and 63 or 4,-4)
    end

    rematch.petCard.heights.abilities = settings.PetCardMinimized and C.PET_CARD_ABILITIES_MINIMIZED_HEIGHT or C.PET_CARD_ABILITIES_NORMAL_HEIGHT
end

function rematch.petCard:DimAbility(button,dim)

    if dim then
        button:SetAlpha(0.5)
        button.Name:SetTextColor(0.5,0.5,0.5)
        button.Icon:SetDesaturated(true)
        button.Icon:SetVertexColor(0.5,0.5,0.5)
        button.TypeDecal:SetDesaturated(true)
    else
        button:SetAlpha(1)
        button.Name:SetTextColor(1,0.82,0.5)
        button.Icon:SetDesaturated(false)
        button.Icon:SetVertexColor(1,1,1)
        button.TypeDecal:SetDesaturated(false)
    end
end

function rematch.petCard.Content.Front.Stats:UpdateTop()
    local petInfo = rematch.petInfo:Fetch(rematch.petCard.petID)
    local xoff,yoff = C.PET_CARD_STAT_LEFT_MARGIN,-C.PET_CARD_STAT_TOP_MARGIN

    if petInfo.customName then
        self.SpeciesName:SetText(petInfo.speciesName)
        yoff = yoff - self.SpeciesName:GetStringHeight() - 2
        self.SpeciesName:Show()
    else
        self.SpeciesName:Hide()
    end

    rematch.petCard:ReleaseStatButtons()

    for index,info in ipairs(rematch.petCardStats) do
        if info.isWide and rematch.utils:Evaluate(info.show,rematch.petCard,petInfo) then
            local button = rematch.petCard:CreateStatButton(button,index,petInfo)
            button:SetPoint("TOPLEFT",xoff,yoff)
            button:Show()
            yoff = yoff - C.PET_CARD_STAT_HEIGHT - 1
        end
    end

    local numStats = 0

    for index,info in ipairs(rematch.petCardStats) do
        if not info.isWide and rematch.utils:Evaluate(info.show,rematch.petCard,petInfo) then
            numStats = numStats + 1
        end
    end

    local numRows = numStats

    if settings.PetCardMinimized then
        numRows = ceil(numStats/2)
        local heights = rematch.petCard.heights
        local minHeight = (heights.source + heights.lore + heights.racial) - (heights.statsBottom + heights.abilities - yoff)

        if numRows*C.PET_CARD_STAT_HEIGHT < minHeight then
            numRows = floor(minHeight/(C.PET_CARD_STAT_HEIGHT+1))
        end
    end

    local restartYOff = yoff
    local minYOff = yoff
    local row = 1

    for index,info in ipairs(rematch.petCardStats) do
        if not info.isWide and rematch.utils:Evaluate(info.show,rematch.petCard,petInfo) then
            local button = rematch.petCard:CreateStatButton(button,index,petInfo)
            button:SetPoint("TOPLEFT",xoff,yoff)
            button:Show()
            yoff = yoff - C.PET_CARD_STAT_HEIGHT - 1
            minYOff = min(yoff,minYOff)
            row = row + 1

            if row > numRows then
                row = 1
                xoff = xoff + C.PET_CARD_STAT_WIDTH_MEDIUM + C.PET_CARD_STAT_PADDING
                yoff = restartYOff
            end
        end
    end

    local height = 0

    if petInfo.isSpecialType then
        height = settings.PetCardMinimized and 64 or C.PET_CARD_MIN_MODEL_HEIGHT
    elseif minYOff~=-C.PET_CARD_STAT_TOP_MARGIN then
        if not settings.PetCardMinimized then
            height = max(-minYOff,C.PET_CARD_MIN_MODEL_HEIGHT)
        else
            height = -minYOff
        end
    end

    rematch.petCard.heights.statsTop = floor(height+0.5)
end

function rematch.petCard.Content.Front.Stats:UpdateBottom()
    local petInfo = rematch.petInfo:Fetch(rematch.petCard.petID)
    local xoff,yoff = C.PET_CARD_STAT_LEFT_MARGIN,C.PET_CARD_STAT_BOTTOM_MARGIN

    if petInfo.xp and petInfo.maxXp and petInfo.level and petInfo.level<25 then
        self.XpBar:SetPoint("BOTTOMLEFT",xoff+2,yoff+2)
        self.XpBar:Show()
        rematch.utils:UpdateStatusBar(self.XpBar.Bar,petInfo.xp,petInfo.maxXp,C.PET_CARD_STATUS_BAR_WIDTH,C.XP_BAR_COLOR.r,C.XP_BAR_COLOR.g,C.XP_BAR_COLOR.b)
        self.XpBar.Text:SetText(format("XP: %d/%d (%s)",petInfo.xp,petInfo.maxXp,floor(petInfo.xp*100/petInfo.maxXp+0.5).."%"))
        self.XpBar.Text:SetShown(settings.PetCardAlwaysShowHPXPText)
        yoff = yoff + 14
    else
        self.XpBar:Hide()
    end

    if petInfo.isInjured or (settings.PetCardAlwaysShowHPBar and petInfo.maxHealth and petInfo.maxHealth>0) then
        self.HpBar:SetPoint("BOTTOMLEFT",xoff+2,yoff+2)
        self.HpBar:Show()
        rematch.utils:UpdateStatusBar(self.HpBar.Bar,petInfo.health,petInfo.maxHealth,C.PET_CARD_STATUS_BAR_WIDTH,C.HP_BAR_COLOR.r,C.HP_BAR_COLOR.g,C.HP_BAR_COLOR.b)
        self.HpBar.Text:SetText(format("HP: %d/%d %s",petInfo.health,petInfo.maxHealth,petInfo.health==0 and format("%s(%s)\124r",C.HEX_RED,DEAD) or format("(%d%%)",floor(petInfo.health*100/petInfo.maxHealth+0.5))))
        self.HpBar.Text:SetShown(settings.PetCardAlwaysShowHPXPText)
        yoff = yoff + 14
    else
        self.HpBar:Hide()
    end

    if not settings.HideMenuHelp and settings.PetCardFlipKey and settings.PetCardFlipKey~="None" and not petInfo.isSpecialType and not settings.PetCardMinimized then
        self.AltFlipHelp:SetPoint("BOTTOMLEFT",xoff,yoff)
        self.AltFlipHelp.Text:SetText(format(L["Hold [%s] to view more about this pet."],settings.PetCardFlipKey))
        self.AltFlipHelp:Show()
        local flipHeight = self.AltFlipHelp.Text:GetStringHeight()
        self.AltFlipHelp:SetHeight(flipHeight+2)
        yoff = yoff + flipHeight + 2
    else
        self.AltFlipHelp:Hide()
    end

    local possibleBreedList = rematch.petCard:GetPossibleBreedList(petInfo)

    if possibleBreedList and not settings.PetCardMinimized and not settings.PetCardHidePossibleBreeds then
        self.PossibleBreeds:SetPoint("BOTTOMLEFT",xoff,yoff+2)
        self.PossibleBreeds.Text:SetText(possibleBreedList)
        self.PossibleBreeds:Show()
        local possibleBreedsHeight = self.PossibleBreeds.Text:GetStringHeight()
        self.PossibleBreeds:SetHeight(possibleBreedsHeight+4)
        yoff = yoff + possibleBreedsHeight + 4
    else
        self.PossibleBreeds:Hide()
    end

    local collectedList = rematch.petCard:GetCollectedList(petInfo)

    if collectedList and not settings.PetCardMinimized and not settings.PetCardCompactCollected then
        self.Collected:SetPoint("BOTTOMLEFT",xoff,yoff+2)
        self.Collected.Text:SetText(collectedList)
        self.Collected:Show()
        local collectedHeight = self.Collected.Text:GetStringHeight()
        self.Collected:SetHeight(collectedHeight+4)
        yoff = yoff + collectedHeight + 4
    else
        self.Collected:Hide()
    end

    rematch.petCard.heights.statsBottom = floor((yoff==C.PET_CARD_STAT_BOTTOM_MARGIN and 0 or yoff)+0.5)
end

function rematch.petCard.Content.Front.Stats:UpdateArt()
    local petInfo = rematch.petInfo:Fetch(rematch.petCard.petID)

    if petInfo.level and petInfo.canBattle then
        self.LevelPennant:Show()
        self.Level:Show()
        self.LevelLabel:Show()
        self.LevelPennant:SetVertexColor(petInfo.color.r,petInfo.color.g,petInfo.color.b)
        self.Level:SetText(petInfo.level)
    else
        self.LevelPennant:Hide()
        self.Level:Hide()
        self.LevelLabel:Hide()
    end

    local heights = rematch.petCard.heights
    local frontHeight = heights.statsTop + heights.statsBottom + heights.abilities
    local backHeight = heights.source + heights.lore + heights.racial
    local statsHeight = frontHeight - heights.abilities + (backHeight>frontHeight and (backHeight-frontHeight) or 0) + 5
    local statsWidth = floor(self:GetWidth()+0.5)
    heights.fullStats = statsHeight
    local bgSize = min(statsWidth,statsHeight)
    local expansionCoords = petInfo.expansionID and C.EXPANSION_BG_TEXCOORDS[petInfo.expansionID]

    if settings.PetCardBackground=="Expansion" and expansionCoords and bgSize > 32 then
        local left,right,top,bottom = expansionCoords[1],expansionCoords[2],expansionCoords[3],expansionCoords[4]

        if bgSize < 125 then
            self.ExpansionBackground:SetHeight(bgSize)
            self.ExpansionBackground:SetTexCoord(left,right,top,(bottom-top) * (bgSize/125) + top)
        else
            self.ExpansionBackground:SetHeight(125)
            self.ExpansionBackground:SetTexCoord(left,right,top,bottom)
        end

        self.ExpansionBackground:Show()
    else
        self.ExpansionBackground:Hide()
    end

    if (settings.PetCardBackground=="Icon" or settings.PetCardBackground=="Portrait") and bgSize > 32 then
        if settings.PetCardBackground=="Icon" or petInfo.isSpecialType then
            self.PetBackground:SetTexture(petInfo.icon)
        else
            SetPortraitTextureFromCreatureDisplayID(self.PetBackground,petInfo.displayID)
        end

        self.FadeMask:SetSize(bgSize,bgSize)
        self.PetBackground:SetSize(bgSize,bgSize)
        self.PetBackground:Show()
    else
        self.PetBackground:Hide()
    end

    if settings.PetCardBackground=="Type" and petInfo.petType and petInfo.suffix and bgSize>32 then
        self.TypeBackground:SetTexture("Interface\\PetBattles\\PetIcon-"..petInfo.suffix)
        self.TypeBackground:SetSize(bgSize,bgSize)
        self.TypeBackground:Show()
    else
        self.TypeBackground:Hide()
    end
end

function rematch.petCard.Content.Front.Stats:UpdateModel()
    local petInfo = rematch.petInfo:Fetch(rematch.petCard.petID)
    local modelHeight = rematch.petCard.heights.fullStats - rematch.petCard.heights.statsBottom - 6
    local modelWidth = max(min(modelHeight,floor(self:GetWidth()+0.5)),C.PET_CARD_MIN_MODEL_WIDTH)

    if not petInfo.displayID or settings.PetCardMinimized then
        self.PetModel:Hide()
        self.AltModel:Hide()
        self.displayID = nil
    elseif petInfo.petID~=self.petID or petInfo.displayID~=self.displayID or type(self.displayID)=="string" then
        self.petID = petInfo.petID
        self.displayID = petInfo.displayID

        if petInfo.speciesID then
            self.PetModel:SetSize(modelWidth,modelHeight)
            local modelSceneID = C_PetJournal.GetPetModelSceneInfoBySpeciesID(petInfo.speciesID)
            self.PetModel:TransitionToModelSceneID(modelSceneID,CAMERA_TRANSITION_TYPE_IMMEDIATE,CAMERA_MODIFICATION_TYPE_MAINTAIN,false)
            local actor = self.PetModel:GetActorByTag("unwrapped")

            if actor then
                actor:SetModelByCreatureDisplayID(petInfo.displayID)
                actor:SetAnimation(0,-1)
            end

            self.AltModel:Hide()
            self.PetModel:Show()
            self.PetModel:PrepareForFanfare(petInfo.needsFanfare)
        elseif type(petInfo.displayID)=="string" then
            self.AltModel:SetSize(modelWidth,modelHeight)
            self.AltModel:SetModel(petInfo.displayID)
            self.AltModel:SetCamDistanceScale(0.45)
            self.AltModel:SetPosition(0,0,0.25)
            self.PetModel:Hide()
            self.AltModel:Show()
        end
    end
end

function rematch.petCard.Content.Back.Racial:Update()
    local petInfo = rematch.petInfo:Fetch(rematch.petCard.petID)

    if not petInfo.petType or petInfo.isSpecialType then
        return 0
    end

    self.TypeName:SetText(petInfo.petTypeName)
    self.TypeIcon:SetTexture("Interface\\PetBattles\\PetIcon-"..petInfo.suffix)
    self.StrongType:SetTexture("Interface\\PetBattles\\PetIcon-"..PET_TYPE_SUFFIX[C.HINTS_DEFENSE[petInfo.petType][1]])
    self.WeakType:SetTexture("Interface\\PetBattles\\PetIcon-"..PET_TYPE_SUFFIX[C.HINTS_DEFENSE[petInfo.petType][2]])
    local notMinimized = not settings.PetCardMinimized
    self.TypeName:SetShown(notMinimized)
    self.TypeIcon:SetShown(notMinimized)
    self.TypeNameDoodadLeft:SetShown(notMinimized)
    self.TypeNameDoodadRight:SetShown(notMinimized)
    self.Racial:SetShown(notMinimized)
    self.Back:SetDesaturated(not petInfo.isOwned)
    local height

    if settings.PetCardMinimized then
        height = floor(C.PET_CARD_RACIAL_MINIMIZED_HEIGHT+0.5)
    else
        self.Racial:SetText(settings.PetCardMinimized and "" or petInfo.passive)
        height = floor((C.PET_CARD_RACIAL_NORMAL_HEIGHT + self.Racial:GetStringHeight())+0.5)
    end

    self:SetHeight(height)
    rematch.petCard.heights.racial = height
end

function rematch.petCard.Content.Back.Source:Update()
    local petInfo = rematch.petInfo:Fetch(rematch.petCard.petID)
    local sourceText = petInfo.sourceText
    local sourceLength = (sourceText or ""):len()

    if sourceLength>0 then
        sourceText = sourceText:gsub("\124n$","")

        if settings.PetCardMinimized then
            sourceText = sourceText:gsub("\124n"," ")
        end
    end

    if sourceLength>300 or settings.PetCardMinimized then
        self.Text:SetFontObject("GameFontHighlightSmall")

        if sourceLength>500 then
            sourceText = sourceText:sub(1,500).."..."
        end
    else
        self.Text:SetFontObject("GameFontHighlight")
    end

    if not settings.PetCardShowExpansionStat and petInfo.expansionName then
        local padchar = settings.PetCardMinimized and " " or "\n"
        sourceText = sourceText..padchar.."\124cffffd200Expansion: "..rematch.utils:GetFormattedExpansionName(petInfo.expansionID)
    end

    if petInfo.isSpecialType then
        sourceText = nil
    elseif not petInfo.isObtainable then
        sourceText = L["This is an opponent pet."]
    end

    self.Text:SetText(sourceText)
    local height = floor((sourceText and self.Text:GetStringHeight()+C.PET_CARD_STAT_TOP_MARGIN*2+4 or 0)+0.5)
    self:SetHeight(height)
    rematch.petCard.heights.source = height
end

function rematch.petCard.Content.Back.Lore:Update()
    local petInfo = rematch.petInfo:Fetch(rematch.petCard.petID)
    local loreText = petInfo.loreText
    self.Text:SetFontObject(settings.BoringLoreFont and "SystemFont_Med1" or "RematchPetCardLoreFont")
    self.Text:SetText(loreText)
    self.Back:SetDesaturated(not petInfo.isOwned)

    if petInfo.isObtainable then
        self.Back:SetVertexColor(1,1,1)
    else
        self.Back:SetVertexColor(0.25,0.25,0.25)
    end

    local height = floor(((loreText and loreText:len()>0) and self.Text:GetStringHeight()+C.PET_CARD_STAT_TOP_MARGIN*2 or 0)+0.5)

    for _,doodad in pairs(self.CornerDoodads) do
        doodad:SetShown(height>20)
        doodad:SetDesaturated(not petInfo.isOwned)
    end

    rematch.petCard.heights.lore = height
end

function rematch.petCard:ResetHeights()
    self.heights.top = 0
    self.heights.source = 0
    self.heights.lore = 0
    self.heights.racial = 0
    self.heights.abilities = 0
    self.heights.statsTop = 0
    self.heights.statsBottom = 0
end

function rematch.petCard:IsFlipKeyUsed(key)
    local flipKey = settings.PetCardFlipKey

    if not key then
        key = (IsAltKeyDown() and "ALT") or (IsShiftKeyDown() and "SHIFT") or (IsControlKeyDown() and "CTRL")
    end

    if flipKey=="None" then
        return false
    elseif flipKey=="Alt" then
        return key=="LALT" or key=="RALT" or key=="ALT"
    elseif flipKey=="Shift" then
        return key=="LSHIFT" or key=="RSHIFT" or key=="SHIFT"
    elseif flipKey=="Ctrl" then
        return key=="LCTRL" or key=="RCTRL" or key=="CTRL"
    end
end

function rematch.petCard:ShouldShow(subject)
    local petInfo = rematch.petInfo:Fetch(subject)

    return petInfo.idType~="empty" and petInfo.idType~="unknown" and type(petInfo.name)=="string"
end

function rematch.petCard:GetPossibleBreedList(petInfo)

    if petInfo and petInfo.isObtainable and petInfo.canBattle and rematch.breedInfo:GetBreedSource() then
        local list

        if not petInfo.possibleBreedNames or #petInfo.possibleBreedNames==0 then
            list = UNKNOWN
        else
            list = table.concat(petInfo.possibleBreedNames,rematch.breedInfo:GetBreedFormat()==C.BREED_FORMAT_ICONS and " " or ", ")
        end

        return format("%s: \124cffe5e5e5%s",L["Possible Breeds"],list)
    end
end

local collectedPets = {}

function rematch.petCard:GetCollectedList(petInfo)

    if petInfo and petInfo.count and petInfo.isObtainable then
        local collected = petInfo.countColor..format(ITEM_PET_KNOWN,petInfo.count,petInfo.maxCount)

        if not petInfo.canBattle or petInfo.count==0 then
            return collected
        end

        wipe(collectedPets)

        for petID in rematch.roster:AllOwnedPets() do
            local altInfo = rematch.altInfo:Fetch(petID)

            if altInfo.speciesID==petInfo.speciesID then
                if altInfo.breedName then
					tinsert(collectedPets,format("%s%d %s",altInfo.color.hex,altInfo.level,altInfo.breedName))
				else
					tinsert(collectedPets,format("%s%s %d",altInfo.color.hex,LEVEL,altInfo.level))
				end
			end
        end

		return format("%s: %s",collected,table.concat(collectedPets,rematch.breedInfo:GetBreedFormat()==C.BREED_FORMAT_ICONS and " " or ", "))
    end
end

function rematch.petCard:ReleaseStatButtons()

    for _,button in ipairs(self.Content.Front.Stats.Buttons) do
        button.isUsed = nil
        button:Hide()
    end
end

function rematch.petCard:GetStatButton()
    local parent = self.Content.Front.Stats

    for _,button in ipairs(parent.Buttons) do
        if not button.isUsed then
            button.isUsed = true

            return button
        end
    end

    local button = CreateFrame("Button",nil,parent,"RematchPetCardStatTemplate")
    tinsert(parent.Buttons,button)
    button.isUsed = true

    return button
end

function rematch.petCard:CreateStatButton(button,statIndex,petInfo)
    local button = rematch.petCard:GetStatButton()
    local info = rematch.petCardStats[statIndex]
    assert(type(info)=="table","Malformed stat at index "..(statIndex or "nil"))
    button:SetID(statIndex)
    button.Icon:SetTexture(rematch.utils:Evaluate(info.icon,rematch.petCard,petInfo))
    local left,right,top,bottom = 0,1,0,1

    if info.iconCoords then
        if type(info.iconCoords)=="function" then
            left,right,top,bottom = info.iconCoords(rematch.petCard,petInfo)
        elseif type(info.iconCoords)=="table" and #info.iconCoords==4 then
            left,right,top,bottom = info.iconCoords[1],info.iconCoords[2],info.iconCoords[3],info.iconCoords[4]
        end
    end

    button.Icon:SetTexCoord(left,right,top,bottom)
    button.Text:SetWidth(0)
    button.Text:SetText(rematch.utils:Evaluate(info.value,rematch.petCard,petInfo))
    local textWidth = button.Text:GetStringWidth()

    if textWidth > 175 then
        button.Text:SetWidth(175)
    end

    button:SetWidth(max(C.PET_CARD_STAT_WIDTH_MEDIUM,20+min(textWidth,175)+2))

    return button
end

function rematch.petCard:ShowBreedTable(parent)
    local btable = rematch.petCard.Content.Front.Stats.BreedTable
    local petInfo = rematch.petInfo:Fetch(self.petID)
    local breedTable = rematch.breedInfo:GetBreedTable(petInfo.speciesID)
    local petBreed = petInfo.breedID

	for _,row in ipairs(btable.Rows) do
		row:Hide()
	end

    btable.Highlight:Hide()

    for index,info in ipairs(breedTable) do
        if not btable.Rows[index] then
            btable.Rows[index] = CreateFrame("Frame",nil,btable,"RematchBreedTableRowTemplate")
            btable.Rows[index]:SetPoint("TOPLEFT",8,-50-(index-1)*16)
        end

		local row = btable.Rows[index]
		row.Breed:SetText(rematch.breedInfo:GetBreedNameByID(info[1]))
		row.Health:SetText(info[2])
		row.Power:SetText(info[3])
		row.Speed:SetText(info[4])

        if petBreed==info[1] then
            btable.Highlight:SetPoint("TOPLEFT",row,2,0)
            btable.Highlight:SetPoint("BOTTOMRIGHT",row,-2,0)
            btable.Highlight:Show()
        end

        row:Show()
    end

    if #breedTable==0 then
        btable.NoBreeds:Show()
        btable:SetHeight(32+87)
    else
        btable.NoBreeds:Hide()
        btable:SetHeight(16*#breedTable+87)
    end

    btable:ClearAllPoints()
    local corner,opposite = rematch.utils:GetCorner(rematch.utils:GetFrameForReference(parent),UIParent)
    btable:SetPoint(corner,parent,opposite)
    btable:Show()
end

function rematch.petCard:HideBreedTable()
    rematch.petCard.Content.Front.Stats.BreedTable:Hide()
end

function rematch.petCard.PinButton:OnClick()
    rematch.cardManager:Unpin(self:GetParent())
end

function rematch.petCard.FlipButton:OnClick()
    rematch.petCard.hardFlip = false
    rematch.petCard:Update()
end

function rematch.petCard.MinimizeButton:OnClick()
    settings.PetCardMinimized = not settings.PetCardMinimized
    self:GetParent():Configure()
    self:GetParent():Update()
end

function rematch.petCard:OnMouseDown()
    rematch.cardManager.OnMouseDown(self)
end

function rematch.petCard:OnMouseUp()
    rematch.cardManager.OnMouseUp(self)
end

function rematch.petCard:OnDoubleClick()
    self.MinimizeButton:OnClick()
end

function rematch.petCard:OnShow()
    rematch.events:Register(self,"MODIFIER_STATE_CHANGED",self.MODIFIER_STATE_CHANGED)
end

function rematch.petCard:OnHide()
    rematch.events:Unregister(self,"MODIFIER_STATE_CHANGED")
    self.softFlip = false
    self.hardFlip = false
    rematch.petCard:UpdateLock()
end

function rematch.petCard.Content.Front.Stats.PossibleBreeds:OnEnter()
    self.Highlight:Show()
    rematch.petCard:ShowBreedTable(self)
end

function rematch.petCard.Content.Front.Stats.PossibleBreeds:OnLeave()
    self.Highlight:Hide()
    rematch.petCard:HideBreedTable()
end

function rematch.petCard:UpdateSearchHits()
    local petInfo = rematch.petInfo:Fetch(self.petID)
    self.Content.Top.PetIcon.SearchHit:SetShown(self:IsPetNameSearchHit(petInfo))
    self.Content.Top.TypeIcon.SearchHit:SetShown(self:IsPetTypeSearchHit(petInfo))
    local abilityList = petInfo.abilityList

    if abilityList then
        for i=1,#abilityList do
            self.Content.Front.Abilities.Buttons[i].SearchHit:SetShown(self:IsAbilitySearchHit(petInfo,abilityList[i]))
        end
    end
end

function rematch.petCard:IsPetNameSearchHit(petInfo)
    local pattern = rematch.filters:Get("Search","Pattern")

    if pattern then
        if petInfo.speciesName and petInfo.speciesName:match(pattern) then
            return true
        elseif petInfo.customName and petInfo.customName:match(pattern) then
            return true
        elseif petInfo.sourceText and petInfo.sourceText:match(pattern) then
            return true
        end
    end

    return false
end

function rematch.petCard:IsPetTypeSearchHit(petInfo)

    if petInfo.petType and rematch.filters:Get("Types",petInfo.petType) then
        return true
    elseif petInfo.toughVs and rematch.filters:Get("Tough",petInfo.toughVs) then
        return true
    end

    return false
end

function rematch.petCard:IsAbilitySearchHit(petInfo,abilityID)

    if not abilityID then
        return false
    end

    local pattern = rematch.filters:Get("Search","Pattern")
    local _,name,_,_,description,_,petType,noHints = C_PetBattles.GetAbilityInfoByID(abilityID)

    if pattern then
        if name and name:match(pattern) then
            return true
        elseif description and description:match(pattern) then
            return true
        end
    end

    if petInfo.strongVs and petInfo.strongVs[abilityID] and rematch.filters:Get("Strong",petInfo.strongVs[abilityID]) then
        return true
    elseif rematch.filters:Get("Similar",abilityID) then
        return true
    end

    return false
end

function rematch.petCard:GetTeamInfo()

    if self:IsVisible() then
        local relativeTo = rematch.cardManager:GetRelativeTo(rematch.petCard)
        local teamID = relativeTo and relativeTo.teamID
        local team = teamID and rematch.savedTeams[teamID]

        if team then
            for i=1,3 do
                if team.pets[i]==self.petID then
                    return teamID,rematch.petTags:GetAbilities(team.tags[i])
                end
            end

            return teamID
        end
    end
end

function rematch.petCard.SetItemRef(link,text,button)

    if settings.PetCardForLinks and not IsModifiedClick("CHATLINK") and link:match("battlepet:%d+:%d+:%d+:%d+:%d+:%d+:.+") then
		FloatingBattlePetTooltip:Hide()
        local petID = link:match("(BattlePet-%d-[^:]+)")
        local petInfo = rematch.petInfo:Fetch(petID)

        if petInfo.isOwned then
            link = petID
        end

        if not rematch.petCard:IsVisible() or rematch.petCard.petID~=link then
            rematch.cardManager:SetItemRefMode(rematch.petCard)
            rematch.cardManager:ShowCard(rematch.petCard,link)
        else
            rematch.cardManager:HideCard(rematch.petCard)
        end
    end
end
