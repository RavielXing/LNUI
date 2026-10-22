local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings

local GetPetInfoByPetID = C_PetJournal.GetPetInfoByPetID
local GetPetInfoBySpeciesID = C_PetJournal.GetPetInfoBySpeciesID

local fillInfoByPetID, fillInfoBySpeciesID, getIDType, fetch, reset, lookup, create

local stats = {
    speciesID="General", customName="General", level="General", xp="General", maxXp="General",
    displayID="General", isFavorite="General", speciesName="General", name="General", icon="General",
    petType="General", creatureID="General", sourceText="General", loreText="General", isWild="General",
    canBattle="General", isTradable="General", isUnique="General", isObtainable="General", npcID="General",
    isValid="Valid", isOwned="Valid",
    health="Stats",maxHealth="Stats", power="Stats", speed="Stats", rarity="Stats", color="Stats",
    isDead="Dead", isInjured="Dead",
    shortHealthStatus="Status",longHealthStatus="Status",
    isRevoked="Other", needsFanfare="Other",
    isSummonable="SummonInfo", summonError="SummonInfo", summonErrorText="SummonInfo",
    isSummoned="IsSummoned",
    abilityList="Abilities", levelList="Abilities",
    usableAbilities="UsableAbilities",
    strongVs="StrongVs",
    toughVs="ToughVs", vulnerableVs="ToughVs",
    count="Count", maxCount="Count", countColor="Count",
    fullLevel="FullLevel",
    suffix="Suffix", petTypeName="Suffix",
    battleOwner="Battle", battleIndex="Battle",
    isSlotted="Slotted",
    breedID="Breed", breedName="Breed", hasBreed="Breed",
    possibleBreedIDs="PossibleBreeds", possibleBreedNames="PossibleBreeds", numPossibleBreeds="PossibleBreeds",
    inTeams="Teams", numTeams="Teams",
    sourceID="Source",
    moveset="Moveset",
    isSpeciesAt25="SpeciesAt25",
    isMovesetAt25="MovesetAt25",
    notes="Notes", hasNotes="Notes",
    isLeveling="IsLeveling",
    expansionID="Expansion", expansionName="Expansion",
    isSpecialType="Special",
    passive="Passive",
    marker="PetMarker",
    tint="Tint",
    formattedName="FormattedName",
    isStickied="Stickied",
}

local funcs = {}
local generalSubFuncs
local reusedTables = {}

function funcs:General()
    local idType = self.idType
    if idType and generalSubFuncs[idType] then
        generalSubFuncs[idType](self)
    else
        self.name = L["Unknown"]
        self.icon = C.UNKNOWN_ICON
    end
end

function funcs:Valid()
    local idType = self.idType
    if idType=="pet" and self.speciesID then
        self.isValid = true
        self.isOwned = true
    elseif (idType=="species" and self.name) or (idType=="leveling" or idType=="ignored" or idType=="random" or idType=="unnotable") or (idType=="link" and self.name) or (idType=="battle" and self.name) then
        self.isValid = true
        self.isOwned = false
    else
        self.isValid = false
        self.isOwned = false
    end
end

function funcs:Stats()
    local idType = self.idType
    local rarity,health,maxHealth,power,speed
    if idType=="pet" then
        health,maxHealth,power,speed,rarity = C_PetJournal.GetPetStats(self.petID)
    elseif idType=="link" then
        rarity,health,power,speed = self.petID:match("battlepet:%d+:%d+:(%d+):(%d+):(%d+):(%d+)")
        if rarity then
            rarity = tonumber(rarity)+1
            health = tonumber(health)
            maxHealth = tonumber(health)
            power = tonumber(power)
            speed = tonumber(speed)
        end
    elseif idType=="battle" then
        local owner = self.battleOwner
        local index = self.battleIndex
        if C_PetBattles.GetPetSpeciesID(owner,index) then
            rarity = C_PetBattles.GetBreedQuality(owner,index)+1
            health = C_PetBattles.GetHealth(owner,index)
            maxHealth = C_PetBattles.GetMaxHealth(owner,index)
            power = C_PetBattles.GetPower(owner,index)
            speed = C_PetBattles.GetSpeed(owner,index)
        end
    end
    if not self.canBattle then -- for non-battle pets, hide all stats except rarity
        health = nil
        maxHealth = nil
        power = nil
        speed = nil
    end
    self.rarity = rarity
    self.health = health
    self.maxHealth = maxHealth
    self.power = power
    self.speed = speed
    if rarity then
        self.color = rematch.utils:GetRarityColor(rarity-1)
    end
end

-- whether a pet isDead or isInjured
function funcs:Dead()
    if self.maxHealth and self.maxHealth > 0 then
        self.isDead = self.health==0
        self.isInjured = self.health<self.maxHealth
    end
end

-- text versions of pet status (health so far)
function funcs:Status()
    local health,maxHealth = self.health,self.maxHealth
    if self.isDead then -- if pet is dead, use 'Dead' text rather than 0%
        self.shortHealthStatus = DEAD
        self.longHealthStatus = format("%s%d/%d (%s)\124r",C.HEX_RED,health,maxHealth,DEAD)
    elseif self.isInjured then -- if not at full life, display a percent instead of a number
        self.shortHealthStatus = format("%d%%",health*100/maxHealth)
        self.longHealthStatus = format("%s%d/%d (%d%%)\124r",C.HEX_RED,health,maxHealth,health*100/maxHealth)
    else -- at full life, display actual health (same as maxHealth)
        self.shortHealthStatus = tostring(maxHealth)
        self.longHealthStatus = tostring(maxHealth)
    end
end

function funcs:Other()
    if self.idType=="pet" then
        local petID = self.petID
        self.isRevoked = C_PetJournal.PetIsRevoked(petID)
        self.needsFanfare = C_PetJournal.PetNeedsFanfare(petID)
    end
end

function funcs:SummonInfo()
    if self.idType=="pet" then
        local isSummonable, error, errorText = C_PetJournal.GetPetSummonInfo(self.petID)
        if not isSummonable and error==Enum.PetJournalError.PetIsDead then
            isSummonable = true -- treating summonable pets that are just dead as summonable
        end
        self.isSummonable = isSummonable
        self.summonError = error
        self.summonErrorText = errorText -- this text is a bit too long for pet card but usable in tooltips
        self.summonShortError = error and C.SUMMON_SHORT_ERRORS[error] or L["Can't Summon"] -- usable for pet card
    end
end

function funcs:IsSummoned()
    self.isSummoned = C_PetJournal.GetSummonedPetGUID() == self.petID
end

function funcs:Abilities()
    if self.speciesID then
        local abilityList = reusedTables[self].abilityList
        local levelList = reusedTables[self].levelList
        C_PetJournal.GetPetAbilityList(self.speciesID,abilityList,levelList)
        self.abilityList = abilityList
        self.levelList = levelList
    end
end

function funcs:UsableAbilities()
    local usableAbilities = reusedTables[self].usableAbilities
    wipe(usableAbilities)
    local level = self.level
    if level and level > 0 then
        local abilityList = self.abilityList
        local levelList = self.levelList
        for i=1,6 do
            local listLevel = levelList[i]
            if listLevel and listLevel <= level then
                usableAbilities[abilityList[i]] = true
            end
        end
    end
    self.usableAbilities = usableAbilities
end

function funcs:StrongVs()
    local strongVs = reusedTables[self].strongVs
    local abilityList = self.abilityList
    wipe(strongVs)
    if abilityList then
        for _,abilityID in ipairs(abilityList) do
            local _,_,_,_,_,_,abilityType,noHints = C_PetBattles.GetAbilityInfoByID(abilityID)
            if not noHints and abilityType then
                strongVs[abilityID] = C.HINTS_OFFENSE[abilityType][1]
            end
        end
    end
    self.strongVs = strongVs
end

function funcs:ToughVs()
    local hint = C.HINTS_DEFENSE[self.petType]
    self.toughVs = hint and hint[2]
    self.vulnerableVs = hint and hint[1]
end

function funcs:Count()
    if self.speciesID then
        local count,maxCount = C_PetJournal.GetNumCollectedInfo(self.speciesID)
        self.count,self.maxCount = count,maxCount
        if not count or count==0 then
            self.countColor = C.HEX_WHITE
        elseif count==maxCount then
            self.countColor = C.HEX_RED
        elseif count<maxCount then
            self.countColor = C.HEX_GREEN
        end
    end
end

function funcs:FullLevel()
    local xp = self.xp
    if xp then
        self.fullLevel = self.level + (xp/self.maxXp)
    else
        self.fullLevel = self.level
    end
end

function funcs:Suffix()
    local petType = self.petType
    if petType then
        self.suffix = PET_TYPE_SUFFIX[petType]
        self.petTypeName = _G["BATTLE_PET_NAME_"..petType]
    end
end

function funcs:Battle()
    if self.idType=="battle" then
       local owner,index = self.petID:match("battle:(%d):(%d)")
       self.battleOwner = tonumber(owner)
       self.battleIndex = tonumber(index)
    end
end

function funcs:Slotted()
    local idType = self.idType
    self.isSlotted = (idType=="pet" and C_PetJournal.PetIsSlotted(self.petID)) or (idType=="battle" and self.battleOwner==1)
end

function funcs:Breed()
    local source = rematch.breedInfo:GetBreedSource()
    local idType = self.idType
    if source and self.isValid and self.canBattle and (idType=="pet" or idType=="link" or idType=="battle") then
        local breedID,breedName
        if source=="BattlePetBreedID" then
            if idType=="pet" or idType=="link" then
                breedID = BPBID_Internal.CalculateBreedID(self.speciesID,self.rarity,self.level,self.maxHealth,self.power,self.speed,false,false)
            elseif idType=="battle" then
                breedID = BPBID_Internal.breedCache[self.battleIndex + (self.battleOwner==2 and 3 or 0)]
            end
        elseif source=="PetTracker" then
            if idType=="pet" and PetTracker and PetTracker.Pet then
                breedID = PetTracker.Pet(self.petID):GetBreed()
            elseif idType=="link" and PetTracker and PetTracker.Predict then
                breedID = PetTracker.Predict:Breed(self.speciesID,self.level,self.rarity,self.maxHealth,self.power,self.speed)
            elseif idType=="battle" and PetTracker and PetTracker.Battle then
                breedID = PetTracker.Battle(self.battleOwner,self.battleIndex):GetBreed()
            end
        end
        if type(breedID)~="number" then
            breedID = 0
            breedName = self.numPossibleBreeds==0 and "NEW" or "???"
        end
        self.breedID = breedID
        self.breedName = breedName or rematch.breedInfo:GetBreedNameByID(breedID)
        self.hasBreed = true
    else
        self.hasBreed = false
    end
end

function funcs:PossibleBreeds()
    local possibleBreedIDs = reusedTables[self].possibleBreedIDs
    local possibleBreedNames = reusedTables[self].possibleBreedNames
    wipe(possibleBreedIDs)
    wipe(possibleBreedNames)
    local source = rematch.breedInfo:GetBreedSource()
    local speciesID = self.speciesID
    if source and type(speciesID)=="number" and self.canBattle then
        local data
        if source=="BattlePetBreedID" then
            if not BPBID_Arrays.BreedsPerSpecies then
                BPBID_Arrays.InitializeArrays()
            end
            data = BPBID_Arrays.BreedsPerSpecies[speciesID]
        elseif source=="PetTracker" then
            data = PetTracker.SpecieBreeds[speciesID]
        end
        if data and type(data)=="table" then
            for _,breed in ipairs(data) do
                tinsert(possibleBreedIDs,breed)
                tinsert(possibleBreedNames,rematch.breedInfo:GetBreedNameByID(breed))
            end
        end
        self.possibleBreedIDs = possibleBreedIDs
        self.possibleBreedNames = possibleBreedNames
        self.numPossibleBreeds = #possibleBreedIDs
    end
end

function funcs:Moveset()
    if type(self.abilityList)=="table" then
        self.moveset = table.concat(self.abilityList,",")
    else
        self.moveset = nil
    end
end

function funcs:SpeciesAt25()
    self.isSpeciesAt25 = rematch.collectionInfo:IsSpeciesAt25(self.speciesID)
end

function funcs:MovesetAt25()
    self.isMovesetAt25 = rematch.collectionInfo:IsMovesetAt25(self.moveset)
end

function funcs:Notes()
    local notes = settings.PetNotes[self.speciesID]
    self.notes = notes
    self.hasNotes = notes and true or false
end

function funcs:Expansion()
    local expansionID = rematch.speciesInfo:GetExpansion(self.speciesID)
    if expansionID then
        self.expansionID = expansionID
        self.expansionName = _G["EXPANSION_NAME"..expansionID]
    end
end

function funcs:Source()
    self.sourceID = rematch.speciesInfo:GetSourceID(self.speciesID)
end

function funcs:Teams()
    local numTeams = rematch.savedTeams and rematch.savedTeams:GetNumTeamsWithPet(self.petID) or 0
    self.inTeams = numTeams > 0
    self.numTeams = numTeams
end

function funcs:Special()
    local idType = self.idType
    self.isSpecialType = idType=="leveling" or idType=="random" or idType=="ignored" or idType=="unnotable"
end

function funcs:Passive()
    local petType = self.petType
    if petType and not self.isSpecialType then
        self.passive = select(5,C_PetBattles.GetAbilityInfoByID(PET_BATTLE_PET_TYPE_PASSIVES[petType])):match("^.-\r\n(.-)\r"):gsub("%[percentage.-%]%%","4%%")
    end
end

function funcs:PetMarker()
    local speciesID = self.speciesID
    if speciesID then
        self.marker = settings.PetMarkers[speciesID]
    end
end

function funcs:Tint()
    if not self.isSummonable and not self.isSpecialType then
        self.tint = self.isOwned and "red" or "grey"
    end
end

function funcs:IsLeveling()
    self.isLeveling = rematch.queue:IsPetLeveling(self.petID)
end

function funcs:FormattedName()
    if settings.ColorPetNames then
        local color = self.color
        self.formattedName = format("%s%s\124r",color and color.hex or C.HEX_WHITE,self.name)
    else
        self.formattedName = self.name
    end
end

function funcs:Stickied()
    self.isStickied = rematch.sort:IsPetIDStickied(self.petID)
end

generalSubFuncs = {
    pet =       function(self)
                    fillInfoByPetID(self,self.petID)
                end,
    species =   function(self)
                    fillInfoBySpeciesID(self,self.petID) -- petID here is a number (speciesID)
                end,
    leveling =  function(self)
                    self.name = L["Leveling Pet"]
                    self.icon = C.LEVELING_ICON
                    self.displayID = "Interface\\Buttons\\talktomequestion_ltblue.m2"
                end,
    ignored =   function(self)
                    self.name = L["Ignored Pet"]
                    self.icon = C.IGNORED_ICON
                    self.displayID = "Interface\\Buttons\\talktomered.m2"
                end,
    link =      function(self)
                    local speciesID,level = self.petID:match("battlepet:(%d+):(%d+):")
                    speciesID = tonumber(speciesID)
                    if speciesID then
                        fillInfoBySpeciesID(self,speciesID)
                        self.level = tonumber(level) -- rarity, health, power and speed comes from Stats
                    end
                end,
    battle =    function(self)
                    local owner = self.battleOwner
                    local index = self.battleIndex
                    if owner==1 then -- for ally battle pets, just use the loaded pet
                        local petID = C_PetJournal.GetPetLoadOutInfo(index)
                        if petID then
                            fillInfoByPetID(self,petID)
                        end
                    elseif owner==2 then
                        local speciesID = C_PetBattles.GetPetSpeciesID(owner,index)
                        if speciesID then
                            fillInfoBySpeciesID(self,speciesID)
                            self.level = C_PetBattles.GetLevel(owner,index)
                            self.displayID = C_PetBattles.GetDisplayID(owner,index)
                        end
                    end
                end,
    random =    function(self)
                    -- petType always defined as 0-10 for random pets
                    local petType = math.min(10,math.max(0,tonumber(self.petID:match("random:(%d+)")) or 0))
                    self.petType = petType
                    -- name is "Random Pet" or "Random Humanoid", "Random Dragonkin", etc
                    local suffix = PET_TYPE_SUFFIX[petType]
                    self.name = suffix and format(L["Random %s"],_G["BATTLE_PET_NAME_"..petType]) or L["Random Pet"]
                    self.icon = suffix and format("Interface\\Icons\\Icon_PetFamily_%s",suffix) or "Interface\\Icons\\INV_Misc_Dice_02"
                    self.displayID = "Interface\\Buttons\\talktomequestionmark.m2"
                end,
    empty =     function(self)
                    self.name = L["Empty Pet Slot"]
                    self.icon = C.EMPTY_ICON
                end,
    unnotable = function(self)
                    self.name = L["Not Notable"]
                    self.icon = C.UNNOTABLE_ICON
                    self.npcID = tonumber(self.petID:match("unnotable:(%d+)"))
                end,
}

function fillInfoByPetID(self,petID)
    local speciesID, customName, speciesName -- prevent a __index lookup if petID is invalid or not renamed
    local canBattle, level, xp, maxXp
    speciesID,customName,level,xp,maxXp,self.displayID,
    self.isFavorite,speciesName,self.icon,self.petType,self.creatureID,
    self.sourceText,self.loreText,self.isWild,canBattle,self.isTradable,
    self.isUnique,self.isObtainable = GetPetInfoByPetID(petID)
    self.name = customName or speciesName
    self.speciesID = speciesID
    self.customName = customName
    self.speciesName = speciesName
    -- canBattle can be false for GetPetInfoByPetID when it can be true for GetPetInfoBySpeciesID (/sigh)
    canBattle = rematch.speciesInfo:CanBattle(speciesID)
    if canBattle then -- only define level and xp for pets that can battle
        self.level = level
        self.xp = xp
        self.maxXp = maxXp
    end
    self.canBattle = canBattle
end

function fillInfoBySpeciesID(self,speciesID)
    local speciesName,icon -- prevent a __index lookup if speciesID is invalid
    speciesName,icon,self.petType,self.creatureID,self.sourceText,
    self.loreText,self.isWild,self.canBattle,self.isTradable,self.isUnique,
    self.isObtainable,self.displayID = GetPetInfoBySpeciesID(speciesID)
    if type(speciesName)=="function" then -- nil everything if
        speciesName = nil
        icon = nil
    end
    self.speciesName = speciesName
    self.name = speciesName
    self.speciesID = speciesID
    self.icon = icon
    if not self.icon then
        self.icon = C.REMATCH_ICON
    end
end

function getIDType(petID,forJournal)
    local idType = type(petID)
    if forJournal then
        if idType=="string" then
            return "pet"
        elseif idType=="number" then
            return "species"
        end
    elseif idType=="string" then
        if petID:match("^BattlePet%-%x%-%x%x%x%x%x%x%x%x%x%x%x%x$") then
            return "pet"
        elseif petID:match("battlepet:%d+:%d+:%d+:%d+:%d+:%d+") then
            return "link"
        elseif petID:match("battle:%d:%d") then
            return "battle"
        elseif petID:match("random:%d+") then
            return "random"
        elseif petID=="ignored" then
            return "ignored"
        elseif petID:match("unnotable:%d+") then
            return "unnotable"
        elseif petID=="empty" then
            return "empty"
        end
    elseif idType=="number" then
        if petID>0 then
            return "species"
        elseif petID==0 then
            return "leveling"
        end
    elseif idType=="nil" then
        return "empty"
    end
    return "unknown" -- if we reached here, no idea what this petID is!
end

function fetch(self,petID,fromJournal)
    if petID~=self.petID or not petID then -- nils are okay (they're unknown; need 'not petID' if nil~=nil)
        reset(self)
        self.petID = petID -- note that .petID property is the one used in the fetch and never changes
        self.idType = getIDType(petID,fromJournal)
    end
    return self -- initially, only the given petID and its idType are known
end

function reset(self)
    wipe(self)
    for _,tbl in pairs(reusedTables[self]) do
        wipe(tbl) -- wipes the reusable tables
    end
    self.Fetch = fetch -- re-establishing these since we wiped self
    self.Reset = reset
    self.Create = create
end

-- the __index metamethod that returns an already-cached result or fetches the result and returns it
function lookup(self,stat)
    local func = stats[stat]
    local fetchedFuncs = reusedTables[self].fetchedFuncs
    if func and not fetchedFuncs[func] and funcs[func] then -- if function for the stat has not been called
        fetchedFuncs[func] = true -- flag it being used
        funcs[func](self) -- and run the func to populate the stat
    end
    return rawget(self,stat) -- and return the value now, either already cached or just-pulled value
end

function create()
    local info = {}
    reusedTables[info] = {
        fetchedFuncs = {}, -- lookup of functions that have been run
        abilityList = {}, -- cached result of C_PetJournal.GetPetAbilityList
        levelList = {}, -- cached result of C_PetJouranl.GetPetAbilityList
        usableAbilities = {}, -- list of abilities the pet can use at their current level
        possibleBreedIDs = {}, -- table of breedIDs possible for a speciesID
        possibleBreedNames = {}, -- table of breedNames possible for a speciesID
        strongVs = {}, -- table of abilities and the petTypes they are strong against
    }
    info.Fetch = fetch -- member functions
    info.Reset = reset
    info.Create = create -- any petInfo can spawn new petInfos if needed
    setmetatable(info,{__index=lookup})
    return info
end

rematch.petInfo = create()
rematch.altInfo = rematch.petInfo:Create()
