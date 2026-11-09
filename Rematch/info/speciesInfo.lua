local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.speciesInfo = {}


local speciesMovesets = rematch.odTable:Create(function(self)
    for speciesID in rematch.roster:AllSpecies() do
        self[speciesID] = rematch.petInfo:Fetch(speciesID).moveset
    end
end,true)

local sourceIDs = rematch.odTable:Create(function(self)
    rematch.roster:StartUpdatingRoster()
    rematch.roster:ExpandJournal()
    for sourceID=1,C_PetJournal.GetNumPetSources() do 
        for i=1,C_PetJournal.GetNumPetSources() do
            C_PetJournal.SetPetSourceChecked(i,i==sourceID)
        end
        for i=1,C_PetJournal.GetNumPets() do
            local _,speciesID = C_PetJournal.GetPetInfoByIndex(i)
            if not self[speciesID] then
                self[speciesID] = sourceID
            end
        end
    end
    rematch.roster:RestoreJournal() 
    rematch.timer:Start(0,rematch.roster.FinishUpdatingRoster)
end,true)

local expansionRanges = {
    [0] = {39,128}, 
    [1] = {130,186}, 
    [2] = {187,258}, 
    [3] = {259,343}, 
    [4] = {346,1365}, 
    [5] = {1384,1693}, 
    [6] = {1699,2163}, 
    [7] = {2165,2872}, 
    [8] = {2878,3255}, 
    [9] = {3256,4421}, 
    [10] = {4422,9999}, 
}

 local expansionOutliers = {
    [1563] = 0, 
    [191] = 1, 
    [1073] = 1, 
    [1351] = 2, 
    [220] = 3, 
    [255] = 3, 
    [231] = 4, 
    [1386] = 4, 
    [1943] = 4, 
    [115] = 5, 
    [1725] = 5, 
    [1730] = 5, 
    [1740] = 5, 
    [1741] = 5, 
    [1761] = 5, 
    [1764] = 5, 
    [1765] = 5, 
    [1766] = 5, 
    [1828] = 5, 
    [2143] = 7, 
    [2157] = 7, 
    [2798] = 8, 
    [4436] = 9, 
    [4437] = 9, 
    [4548] = 9, 
    [4579] = 9, 
    [4580] = 9, 
    [3525] = 10, 
    [3547] = 10, 
    [3550] = 10, 
}

local function getExpansionIndex(speciesID,index)
    if index>=0 and index<=#expansionRanges then
        local low = expansionRanges[index][1]
        local high = expansionRanges[index][2]
        if speciesID<low then 
            return getExpansionIndex(speciesID,index-1)
        elseif speciesID>high then 
            return getExpansionIndex(speciesID,index+1)
        else
            return index
        end
    end
    return nil 
end

local speciesCantBattle = rematch.odTable:Create(function(self)
    for speciesID in rematch.roster:AllSpecies() do
        local canBattle = select(8,C_PetJournal.GetPetInfoBySpeciesID(speciesID))
        if not canBattle then
            self[speciesID] = true
        end
    end
end,true)

function rematch.speciesInfo:GetMoveset(speciesID)
    speciesMovesets:Start()
    return speciesMovesets[speciesID]
end

function rematch.speciesInfo:GetAllMovesets()
    speciesMovesets:Start()
    return speciesMovesets
end

function rematch.speciesInfo:GetSourceID(speciesID)
    sourceIDs:Start()
    return sourceIDs[speciesID]
end

function rematch.speciesInfo:GetAllSourceID()
    sourceIDs:Start()
    return sourceIDs
end

function rematch.speciesInfo:GetExpansion(speciesID)
    if expansionOutliers[speciesID] then
        return expansionOutliers[speciesID] 
    elseif type(speciesID)=="number" and speciesID>0 then
        return getExpansionIndex(speciesID,4) 
    else
        return false
    end
end

function rematch.speciesInfo:CanBattle(speciesID)
    if speciesID then
        local cantBattle = speciesCantBattle[speciesID]
        return not cantBattle
    end
end
