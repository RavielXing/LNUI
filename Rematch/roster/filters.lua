local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.filters = {}
local filterGroups = {
    {"Search",SEARCH},
    {"Stats",L["Stats"]},
    {"Collected",COLLECTED},
    {"Favorite",L["Favorites"]},
    {"Types",L["Types"]},
    {"Strong",L["Strong Vs"]},
    {"Tough",L["Tough Vs"]},
    {"Sources",L["Sources"]},
    {"Rarity",RARITY},
    {"Breed",L["Breed"]},
    {"Level",LEVEL},
    {"Marker",L["Pet Marker"]},
    {"Other",OTHER},
    {"Similar",L["Similar"]},
    {"Script",L["Script"]},
    {"Moveset",L["Moveset"]},
    {"Expansion",EXPANSION_FILTER_TEXT},
    {"Sort",L["Sort"]},
}
local otherGroups = {
    {"Leveling",L["Leveling"]},
    {"Tradable",L["Tradable"]},
    {"Battle",L["Battle"]},
    {"Quantity",L["Quantity"]},
    {"Team",L["Team"]},
    {"Moveset",L["Moveset"]},
    {"HasNotes",L["Notes"]},
    {"Hidden",L["Hidden"]},
    {"CurrentZone",L["Zone"]},
}
local filteredPetList = {}
local filtersUsed = {}
_filtersUsed = filtersUsed
local dirty = true
local strongVsCache = rematch.odTable:Create()
local strongNeeded = {}
local searchRelevance = {}
local abilityRelevance = rematch.odTable:Create()
local sortStats = {}
local favoritesCache = {}
local searchStats = {
    [PET_BATTLE_STAT_HEALTH:lower()]="Health", [PET_BATTLE_STAT_POWER:lower()]="Power",
	[PET_BATTLE_STAT_SPEED:lower()]="Speed", [LEVEL:lower()]="Level", ["health"]="Health", ["power"]="Power",
	["speed"]="Speed", ["level"]="Level", ["h"]="Health", ["p"]="Power", ["s"]="Speed", ["l"]="Level"
}
local currentZone
rematch.filters.funcs = {}
rematch.filters.preFuncs = {}
rematch.filters.postFuncs = {}
rematch.events:Register(rematch.filters,"PLAYER_LOGIN",function(self)

    if type(settings.Filters)~="table" then
        settings.Filters = {}
    end

    for _,info in pairs(filterGroups) do
        if not settings.Filters[info[1]] or type(settings.Filters[info[1]])~="table" then
            settings.Filters[info[1]] = {}
        end
    end
end)

function rematch.filters:Set(filterGroup,key,value)
    assert(filterGroup,"invalid filterGroup")

    if value==false then
        value = nil
    end

    settings.Filters[filterGroup][key] = value
    dirty = true
end

function rematch.filters:Get(filterGroup,key)
    return settings.Filters[filterGroup][key]
end

function rematch.filters:IsClear(filterGroup)

    if filterGroup=="Sort" and not settings.ResetSortWithFilters then
        return true
    end

    return (not next(settings.Filters[filterGroup])) and true
end

function rematch.filters:HasJust(filterGroup,key)
    local found = false

    for k,v in pairs(settings.Filters[filterGroup]) do
        if k~=key then
            return false
        else
            found = true
        end
    end

    return found
end

function rematch.filters:Clear(filterGroup)

    if filterGroup and settings.Filters[filterGroup] then
        wipe(settings.Filters[filterGroup])
    end

    dirty = true
end

function rematch.filters:ClearAll()

    for _,info in ipairs(filterGroups) do
        if info[1]=="Sort" and not settings.ResetSortWithFilters then
        elseif info[1]=="Search" and settings.ResetExceptSearch then
        else
            rematch.filters:Clear(info[1])
        end
    end

    dirty = true
end

function rematch.filters:ForceUpdate()
    dirty = true
end

function rematch.filters:IsAllClear()

    for _,info in ipairs(filterGroups) do
        if not rematch.filters:IsClear(info[1]) then
            return false
        end
    end

    return true
end

function rematch.filters:GetFilterList(filters)
    local list = ""

    if not filters then
        filters = settings.Filters
    end

    for _,info in ipairs(filterGroups) do
        local filterGroup,filterName = info[1],info[2]

        if filterName and filterGroup and filters[filterGroup] then
            if filterGroup=="Sort" and not settings.ResetSortWithFilters then
            elseif next(filters[filterGroup]) then
                if filterGroup=="Other" then
                    for _,other in ipairs(otherGroups) do
                        local otherGroup,otherName = other[1],other[2]

                        if filters.Other[otherGroup] then
                            list = list..otherName..", "
                        end
                    end
                else
                    list = list..filterName..", "
                end
            end
        end
    end

    list = list:gsub(", $","")

    return list,list==SEARCH
end

function rematch.filters:SetSimilarFilter(speciesID)
    rematch.filters:ClearAll()
    local abilityList = rematch.petInfo:Fetch(speciesID).abilityList

    if abilityList then
        for _,abilityID in pairs(abilityList) do
            rematch.filters:Set("Similar",abilityID,true)
        end
    end
end

function rematch.filters:SetMovesetFilter(speciesID)
    rematch.filters:ClearAll()
    local moveset = rematch.petInfo:Fetch(speciesID).moveset

    if moveset then
        rematch.filters:Set("Moveset",moveset,true)
    end
end

function rematch.filters:SetSearch(text)
    rematch.filters:Clear("Search")
    rematch.filters:Clear("Stats")

    if not text or text:len()==0 then
        return
    end

    settings.Filters.RawSearchText = text
    text = text:gsub("(%w+[<>=]%d+)",rematch.filters.ParseStatOperators)
    text = text:gsub("(%w+=%d+%-%d)",rematch.filters.ParseStatRange)
    text = text:gsub("([<>=]%d+)",rematch.filters.ParseLegacyLevelOperators)
    text = text:gsub("(%d+%-%d+)",rematch.filters.ParseLegacyLevelRange)
    text = text:trim()

    if text:len()>0 then
        local pattern = rematch.utils:DesensitizeText(text)

        if pattern:match("^\".-\"$") then
            pattern = "^"..pattern:gsub("^\"",""):gsub("\"$","").."$"
        end

        rematch.filters:Set("Search","Pattern",pattern)
        rematch.filters:Set("Search","Length",text:len())
    end
end

function rematch.filters.ParseLegacyLevelOperators(capture)
    local operator,value = capture:match("^([<>=])(%d+)$")
    value = tonumber(value)

    if operator and value then
        if operator=="=" then rematch.filters:Set("Stats","Level",{value,value}) return "" end
        if operator=="<" then rematch.filters:Set("Stats","Level",{1,value-1}) return "" end
        if operator==">" then rematch.filters:Set("Stats","Level",{value+1,25}) return "" end
    end
end

function rematch.filters.ParseLegacyLevelRange(capture)
    local low,high = capture:match("^(%d+)%-(%d+)$")
    low = tonumber(low)
    high = tonumber(high)
    if low and high then rematch.filters:Set("Stats","Level",{low,high}) return "" end
end

function rematch.filters.ParseStatOperators(capture)
    local stat,operator,value = capture:match("^(%w+)([<>=])(%d+)$")
    value = tonumber(value)

    if stat and value then
        stat = searchStats[(stat or ""):lower()]

        if stat then
            if operator=="=" then rematch.filters:Set("Stats",stat,{value,value}) return "" end
            if operator=="<" then rematch.filters:Set("Stats",stat,{1,value-1}) return "" end
            if operator==">" then rematch.filters:Set("Stats",stat,{value+1,9999}) return "" end
        end
    end
end

function rematch.filters.ParseStatRange(capture)
    local stat,low,high = capture:match("^(%w+)=(%d+)%-(%d+)")
    low = tonumber(low)
    high = tonumber(high)

    if low and high then
        stat = searchStats[(stat or ""):lower()]
        if stat then rematch.filters:Set("Stats",stat,{low,high}) return "" end
    end
end

function rematch.filters.funcs:Collected(petInfo)
    local idType = petInfo.idType

    if self.Owned and idType=="pet" then
        return false
    elseif self.Missing and idType=="species" then
        return false
    end

    return true
end

function rematch.filters.funcs:Favorite(petInfo)
    return petInfo.isFavorite
end

function rematch.filters.funcs:Types(petInfo)
    return self[petInfo.petType]
end

function rematch.filters.funcs:Strong(petInfo)

    if not settings.StrongVsLevel then
        local speciesID = petInfo.speciesID

        if not speciesID then
            return false
        elseif strongVsCache[speciesID]==nil then
            wipe(strongNeeded)

            for petType in pairs(self) do
                strongNeeded[petType] = true
            end

            for abilityID,strongVsType in pairs(petInfo.strongVs) do
                strongNeeded[strongVsType] = nil
            end

            if next(strongNeeded) then
                strongVsCache[speciesID] = false
            else
                strongVsCache[speciesID] = true
            end
        end

        return strongVsCache[speciesID]
    else
        if not petInfo.isOwned then
            return false
        end

        wipe(strongNeeded)

        for petType in pairs(self) do
            strongNeeded[petType] = true
        end

        for abilityID,strongVsType in pairs(petInfo.strongVs) do
            if petInfo.usableAbilities[abilityID] then
                strongNeeded[strongVsType] = nil
            end
        end

        return not next(strongNeeded)
    end
end

function rematch.filters.funcs:Tough(petInfo)
    return self[petInfo.toughVs]
end

function rematch.filters.funcs:Rarity(petInfo)
    return self[petInfo.rarity]
end

function rematch.filters.funcs:Expansion(petInfo)
    return self[petInfo.expansionID]
end

function rematch.filters.funcs:Level(petInfo)

    if not petInfo.canBattle then
        return false
    end

    if self.MovesetNot25 and petInfo.isMovesetAt25 then
        return false
    end

    if self.Without25s and petInfo.isSpeciesAt25 then
        return false
    end

    if self[1] or self[2] or self[3] or self[4] then
        local level = petInfo.level or 0

        if self[1] and level>0 and level<8 then
            return true
        end

        if self[2] and level>7 and level<15 then
            return true
        end

        if self[3] and level>14 and level<25 then
            return true
        end

        if self[4] and level==25 then
            return true
        end

        return false
    end

    return true
end

function rematch.filters.funcs:Sources(petInfo)
    return self[petInfo.sourceID]
end

function rematch.filters.funcs:Breed(petInfo)
    local breed = petInfo.breedID

    if breed==0 then
        breed = 13
    end

    return self[breed]
end

function rematch.filters.funcs:Similar(petInfo)
    local abilityList = petInfo.abilityList
    local numMatches = 0

    if abilityList then
        for _,abilityID in pairs(abilityList) do
            if self[abilityID] then
                numMatches = numMatches + 1

                if numMatches==C.SIMILIAR_FILTER_THRESHHOLD then
                    return true
                end
            end
        end
    end

    return false
end

function rematch.filters.funcs:Moveset(petInfo)
    return self[petInfo.moveset]
end

function rematch.filters.preFuncs:Script()
    rematch.scriptFilter:SetupEnvironment()
end

function rematch.filters.funcs:Script(petInfo)
    return rematch.scriptFilter:Evaluate(petInfo)
end

function rematch.filters.funcs:Marker(petInfo)
    local marker = petInfo.marker or 9

    return self[marker]
end

function rematch.filters.funcs:Other(petInfo)
    local otherFuncs = rematch.filters.otherFuncs

    for key,value in pairs(self) do
        if otherFuncs[key] and not otherFuncs[key](self,petInfo,value) then
            return false
        end
    end

    return true
end

rematch.filters.otherFuncs = {}

function rematch.filters.otherFuncs:Leveling(petInfo,value)

    if value=="Leveling" and not petInfo.isLeveling then
        return false
    elseif value=="NotLeveling" and petInfo.isLeveling then
        return false
    end

    return true
end

function rematch.filters.otherFuncs:Tradable(petInfo,value)

    if value=="Tradable" and not petInfo.isTradable then
        return false
    elseif value=="NotTradable" and petInfo.isTradable then
        return false
    end

    return true
end

function rematch.filters.otherFuncs:Battle(petInfo,value)

    if value=="Battle" and not petInfo.canBattle then
        return false
    elseif value=="NotBattle" and petInfo.canBattle then
        return false
    end

    return true
end

function rematch.filters.otherFuncs:Quantity(petInfo,value)
    local count = petInfo.count or 0

    if value=="Qty3" and count<3 then
        return false
    elseif value=="Qty2" and count<2 then
        return false
    elseif value=="Qty1" and count~=1 then
        return false
    end

    return true
end

function rematch.filters.otherFuncs:Team(petInfo,value)

    if value=="InTeam" and not petInfo.inTeams then
        return false
    elseif value=="NotInTeam" and petInfo.inTeams then
        return false
    end

    return true
end

function rematch.filters.otherFuncs:Moveset(petInfo,value)
    local moveset = petInfo.moveset

    if not petInfo.canBattle or not moveset then
        return false
    end

    local isUnique = rematch.collectionInfo:IsMovesetUnique(moveset)

    if value=="UniqueMoveset" and not isUnique then
        return false
    elseif value=="SharedMoveset" and isUnique then
        return false
    end

    return true
end

function rematch.filters.otherFuncs:HasNotes(petInfo)
    return petInfo.hasNotes
end

function rematch.filters.otherFuncs:Hidden(petInfo)
    local speciesID = petInfo.speciesID

    return speciesID and settings.HiddenPets[speciesID] or false
end

function rematch.filters.otherFuncs:CurrentZone(petInfo)

    if not currentZone then
        rematch.events:Register(rematch.filters,"ZONE_CHANGED_NEW_AREA",rematch.filters.ZONE_CHANGED_NEW_AREA)
        currentZone = GetRealZoneText() or ""
    end

    if currentZone~="" and petInfo.sourceText and petInfo.sourceText:match(GetRealZoneText()) then
        return true
    else
        return false
    end
end

function rematch.filters:ZONE_CHANGED_NEW_AREA()

    if rematch.filters:Get("Other","CurrentZone") then
        rematch.timer:Start(1,rematch.filters.UpdateCurrentZone)
    else
        rematch.events:Unregister(rematch.filters,"ZONE_CHANGED_NEW_AREA")
        currentZone = nil
    end
end

function rematch.filters:UpdateCurrentZone()
    currentZone = GetRealZoneText() or ""
    rematch.filters:ForceUpdate()

    if rematch.petsPanel:IsVisible() then
        rematch.petsPanel:Update()
    end
end

function rematch.filters.funcs:Stats(petInfo)

    if not petInfo.isOwned or not petInfo.canBattle then
        return
    end

    if self.Level then
        local level,low,high = petInfo.level,self.Level[1],self.Level[2]
        if level<low or level>high then return false end
    end

    if self.Health then
        local health,low,high = petInfo.maxHealth,self.Health[1],self.Health[2]
        if health<low or health>high then return false end
    end

    if self.Power then
        local power,low,high = petInfo.power,self.Power[1],self.Power[2]
        if power<low or power>high then return false end
    end

    if self.Speed then
        local speed,low,high = petInfo.speed,self.Speed[1],self.Speed[2]
        if speed<low or speed>high then return false end
    end

    return true
end

function rematch.filters.postFuncs:Search()
    wipe(searchRelevance)
    wipe(abilityRelevance)
end

function rematch.filters.funcs:Search(petInfo)
    local pattern = self.Pattern
    local length = self.Length
    local match = rematch.utils.match
    local speciesID = petInfo.speciesID

    if not petInfo or not petInfo.name then
        return false
    end

    if match(self,pattern,petInfo.customName) then
        searchRelevance[petInfo.petID] = petInfo.customName:len()==length and 1 or 2

        return true
    end

    if searchRelevance[speciesID]~=nil then
        return searchRelevance[speciesID]
    end

    if match(self,pattern,petInfo.speciesName) then
        searchRelevance[speciesID] = petInfo.speciesName:len()==length and 3 or 4

        return true
    end

    if match(self,pattern,petInfo.notes) then
        searchRelevance[speciesID] = petInfo.notes:len()==length and 5 or 6

        return true
    end

    if petInfo.abilityList then
        for _,abilityID in ipairs(petInfo.abilityList) do
            local searchAbilityID = abilityRelevance[abilityID]

            if searchAbilityID then
                searchRelevance[speciesID] = searchAbilityID

                return true
            elseif searchAbilityID==nil then
                local _,name,_,_,description = C_PetBattles.GetAbilityInfoByID(abilityID)

                if match(self,pattern,name) then
                    local relevance = name:len()==length and 7 or 8
                    searchRelevance[speciesID] = relevance
                    abilityRelevance[abilityID] = relevance

                    return true
                end

                if match(self,pattern,description) then
                    local relevance = name:len()==length and 9 or 10
                    searchRelevance[speciesID] = relevance
                    abilityRelevance[abilityID] = relevance

                    return true
                end
            end

            abilityRelevance[abilityID] = false
        end
    end

    if match(self,pattern,petInfo.sourceText) then
        searchRelevance[speciesID] = petInfo.sourceText:len()==length and 11 or 12

        return true
    end

    searchRelevance[speciesID] = false

    return false
end

function rematch.filters:PreRun()
    wipe(filtersUsed)

    for _,info in ipairs(filterGroups) do
        if not rematch.filters:IsClear(info[1]) then
            tinsert(filtersUsed,info[1])
        end
    end

    rematch.petInfo:Reset()

    for _,filterGroup in ipairs(filtersUsed) do
        local func = rematch.filters.preFuncs[filterGroup]

        if func then
            func(settings.Filters[filterGroup])
        end
    end

    wipe(filteredPetList)
    rematch.sort:PrepareSort()
end

function rematch.filters:PostRun()

    for _,filterGroup in ipairs(filtersUsed) do
        local func = rematch.filters.postFuncs[filterGroup]

        if func then
            func(settings.Filters[filterGroup])
        end
    end

    rematch.sort:Cleanup()
    dirty = false
end

function rematch.filters:Evaluate(petInfo)

    if settings.HideNonBattlePets and not petInfo.canBattle then
        return false
    end

    if settings.AllowHiddenPets then
        local speciesID = petInfo.speciesID

        if speciesID and settings.HiddenPets[speciesID] and not rematch.filters:Get("Other","Hidden") then
            return false
        end
    end

    for _,filterGroup in ipairs(filtersUsed) do
        local func = rematch.filters.funcs[filterGroup]

        if func then
            if not func(settings.Filters[filterGroup],petInfo) then
                return false
            end
        end
    end

    return true
end

function rematch.filters:RunFilters(force)

    if not dirty and not force then
        return filteredPetList
    end

    rematch.filters:PreRun()

    for petID in rematch.roster:AllPets() do
        local petInfo = rematch.petInfo:Fetch(petID)

        if rematch.filters:Evaluate(petInfo) then
            tinsert(filteredPetList,petID)
            rematch.sort:AddSortValues(petID)
        end
    end

    rematch.sort:RunSort(filteredPetList)
    rematch.filters:PostRun()

    return filteredPetList
end

function rematch.filters:GetSearchRelevance()

    if not rematch.filters:IsClear("Search") then
        return searchRelevance
    end
end

function rematch.filters:SetSort(sortLevel,sortKey)

    if sortLevel==1 then
        if sortKey==C.SORT_DEFAULT_LEVEL_1 then
            settings.Filters.Sort[sortLevel] = nil
        else
            settings.Filters.Sort[sortLevel] = sortKey
        end

        settings.Filters.Sort[2] = nil
        settings.Filters.Sort[3] = nil
        settings.Filters.Sort[-2] = nil
        settings.Filters.Sort[-3] = nil
    end

    if sortLevel==2 then
        if sortKey==C.SORT_DEFAULT_LEVEL_2 then
            settings.Filters.Sort[sortLevel] = nil
        else
            settings.Filters.Sort[sortLevel] = sortKey
        end

        settings.Filters.Sort[3] = nil
        settings.Filters.Sort[-3] = nil
    end

    if sortLevel==3 then
        if sortKey==C.SORT_DEFAULT_LEVEL_3 then
            settings.Filters.Sort[sortLevel] = nil
        else
            settings.Filters.Sort[sortLevel] = sortKey
        end
    end

    if not rematch.filters:IsSortKeyAvailable(2,rematch.filters:GetSort(2)) then
        rematch.filters:SetSort(2,rematch.filters:GetFirstAvailableSort())
    end

    if not rematch.filters:IsSortKeyAvailable(3,rematch.filters:GetSort(3)) then
        rematch.filters:SetSort(3,rematch.filters:GetFirstAvailableSort())
    end

    dirty = true
end

function rematch.filters:GetSort(sortLevel)
    local sortKey = settings.Filters.Sort[sortLevel]

    if sortLevel==1 and not sortKey then
        return C.SORT_DEFAULT_LEVEL_1
    elseif sortLevel==2 and not sortKey then
        return C.SORT_DEFAULT_LEVEL_2
    elseif sortLevel==3 and not sortKey then
        return C.SORT_DEFAULT_LEVEL_3
    else
        return sortKey
    end
end

function rematch.filters:IsSortKeyAvailable(sortLevel,sortKey)

    if sortLevel==2 and sortKey==rematch.filters:GetSort(1) then
        return false
    elseif sortLevel==3 and (sortKey==rematch.filters:GetSort(1) or sortKey==rematch.filters:GetSort(2)) then
        return false
    else
        return true
    end
end

function rematch.filters:GetFirstAvailableSort()

    for sortKey=1,4 do
        local found = false

        for sortLevel=1,3 do
            if rematch.filters:GetSort(sortLevel)==sortKey then
                found = true
            end
        end

        if not found then
            return sortKey
        end
    end
end

function rematch.filters:LoadFavoriteFilter(filters)

    for _,filterInfo in pairs(filterGroups) do
        local filterGroup = filterInfo[1]
        rematch.filters:Clear(filterGroup)
        local savedGroup = filters[filterGroup]

        if not savedGroup then
            filters[filterGroup] = {}
        elseif type(savedGroup)=="table" then
            settings.Filters[filterGroup] = CopyTable(savedGroup)
        else
            settings.Filters[filterGroup] = savedGroup
        end
    end
end
