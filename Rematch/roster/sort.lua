local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.sort = {}
local activeSorts = {C.SORT_NAME,C.SORT_LEVEL,C.SORT_RARITY}
local ascendingSorts = {true,true,true}
local petInfoSorts = {"speciesName","level","rarity"}
local favorites = {}
local listFavoritesFirst = false
local searchRelevance
local sortRelevance = {}
local sortValues = { {},{},{},{} }
local petInfoStats = {
    [C.SORT_NAME] = "speciesName",
    [C.SORT_LEVEL] = "level",
    [C.SORT_RARITY] = "rarity",
    [C.SORT_TYPE] = "petType",
    [C.SORT_HEALTH] = "maxHealth",
    [C.SORT_POWER] = "power",
    [C.SORT_SPEED] = "speed",
    [C.SORT_TEAMS] = "numTeams",
}
local stickiedPetIDs = {}
local stickiedStaging = {}

function rematch.sort:PrepareSort()

    for _,v in ipairs(sortValues) do
        wipe(v)
    end

    wipe(favorites)
    wipe(sortRelevance)
    local nameSorted = false

    for sortLevel=1,3 do
        local sort = rematch.filters:GetSort(sortLevel)
        activeSorts[sortLevel] = sort

        if sort==C.SORT_NAME then
            nameSorted = true
            ascendingSorts[sortLevel] = not settings.Filters.Sort[-sortLevel]
        elseif sort==C.SORT_TYPE then
            ascendingSorts[sortLevel] = not settings.Filters.Sort[-sortLevel]
        else
            ascendingSorts[sortLevel] = settings.Filters.Sort[-sortLevel] or false
        end

        if sort==C.SORT_NAME and settings.SortByNickname then
            petInfoSorts[sortLevel] = "name"
        else
            petInfoSorts[sortLevel] = petInfoStats[sort]
        end
    end

    if not nameSorted then
        activeSorts[4] = C.SORT_NAME
        ascendingSorts[4] = true
        petInfoSorts[4] = settings.SortByNickname and "name" or "speciesName"
    else
        activeSorts[4] = nil
        ascendingSorts[4] = nil
        petInfoSorts[4] = nil
    end

    listFavoritesFirst = not settings.Filters.Sort.FavoritesNotFirst
    searchRelevance = not settings.DontSortByRelevance and rematch.filters:GetSearchRelevance()
end

function rematch.sort:Cleanup()

    for _,v in ipairs(sortValues) do
        wipe(v)
    end
end

function rematch.sort:AddSortValues(petID)
    local petInfo = rematch.petInfo:Fetch(petID)

    for sortLevel=1,#activeSorts do
        sortValues[sortLevel][petID] = petInfo[petInfoSorts[sortLevel]]
    end

    if listFavoritesFirst and petInfo.isFavorite then
        favorites[petID] = true
    end

    if searchRelevance then
        local relevance = searchRelevance[petID] or searchRelevance[petInfo.speciesID]

        if relevance then
            sortRelevance[petID] = relevance
        end
    end
end

function rematch.sort:RunSort(list)
    table.sort(list,rematch.sort.SortFunc)

    if C_PetJournal.GetNumPetsNeedingFanfare()>0 then
        for _,petID in ipairs(list) do
            if rematch.petInfo:Fetch(petID).needsFanfare then
                rematch.sort:AddStickiedPetID(petID)
            end
        end
    end

    if stickiedPetIDs then
        rematch.sort:MoveStickiedPetsToTop(list)
    end
end

function rematch.sort:MoveStickiedPetsToTop(list)

    if #list<=1 then
        return
    end

    wipe(stickiedStaging)

    for i=#list,1,-1 do
        if stickiedPetIDs[list[i]] then
            tinsert(stickiedStaging,list[i])
            tremove(list,i)
        end
    end

    for _,petID in ipairs(stickiedStaging) do
        tinsert(list,1,petID)
    end
end

function rematch.sort:ClearStickiedPetIDs()
    local wasStickied = type(stickiedPetIDs)=="table"
    stickiedPetIDs = nil

    return wasStickied
end

function rematch.sort:AddStickiedPetID(petID)

    if not stickiedPetIDs then
        stickiedPetIDs = {}
    end

    stickiedPetIDs[petID] = true
end

function rematch.sort:IsPetIDStickied(petID)
    return (stickiedPetIDs and petID and stickiedPetIDs[petID]) and true or false
end

function rematch.sort.SortFunc(pet1,pet2)
    local o1,o2 = type(pet1)=="string", type(pet2)=="string"

    if o1 and not o2 then
        return true
    elseif o2 and not o1 then
        return false
    end

    if searchRelevance then
        local r1,r2 = sortRelevance[pet1],sortRelevance[pet2]
        if r1 and not r2 then return true
        elseif r2 and not r1 then return false
        elseif r1~=r2 then
            return r1<r2
        end
    end

    if listFavoritesFirst then
        local f1,f2 = favorites[pet1],favorites[pet2]
        if f1 and not f2 then return true
        elseif f2 and not f1 then return false
        end
    end

    for sortLevel=1,#activeSorts do
        local s1,s2 = sortValues[sortLevel][pet1],sortValues[sortLevel][pet2]
        if s1 and not s2 then return true
        elseif s2 and not s1 then return false
        elseif s1~=s2 then
            if ascendingSorts[sortLevel] then
                return s1<s2
            else
                return s1>s2
            end
        end
    end

    return pet1<pet2
end
