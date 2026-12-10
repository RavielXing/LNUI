local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.randomPets = {}
local randomPetIDs = {}

function rematch.randomPets:PickRandomPetID(info)

    if type(info)=="string" and info:match("^random:") then
        local petType = tonumber(info:match("^random:(%d+)"))

        if type(petType)=="number" and petType>=1 and petType<=10 then
            info = {petType=petType}
        end
    end

    if type(info)~="table" then
        info = {}
    end

    local bestWeight = 0
    wipe(randomPetIDs)

    if not info.rules then
        info.rules = settings.RandomPetRules
    end

    for petID in rematch.roster:AllOwnedPets() do
        if not info.excludePetIDs or not info.excludePetIDs[petID] then
            local weight = rematch.randomPets:GetPetIDWeight(petID,info)

            if weight and weight > bestWeight then
                wipe(randomPetIDs)
                tinsert(randomPetIDs,petID)
                bestWeight = weight
            elseif weight==bestWeight then
                tinsert(randomPetIDs,petID)
            end
        end
    end

    if #randomPetIDs > 0 then
        return randomPetIDs[random(#randomPetIDs)],bestWeight
    end
end

function rematch.randomPets:GetPetIDWeight(petID,info)

    if not info then
        info = {}
    end

    local petInfo = rematch.altInfo:Fetch(petID)

    if petInfo.canBattle and not petInfo.isDead and petInfo.speciesID~=1426 and petInfo.isSummonable then
        if info.rules==C.RANDOM_RULES_STRICT and (petInfo.inTeams or petInfo.isInjured) then
            return nil
        end

        local weight = petInfo.health==petInfo.maxHealth and 2 or petInfo.health>0 and 1 or 0

        if info.toughVs then
            weight = weight + 10*(petInfo.toughVs==info.toughVs and 1 or 0)
        end

        if info.strongVs and petInfo.vulnerableVs~=info.toughVs then
            local strongCount = 0

            for k,v in pairs(petInfo.strongVs) do
                if v==info.strongVs then
                    if settings.PickAggressiveCounters then
                        strongCount = strongCount + 1
                    else
                        strongCount = 1
                    end
                end
            end

            weight = weight + 100*ceil(strongCount/2)
        end

        if info.rules==C.RANDOM_RULES_LENIENT or not petInfo.inTeams then
            weight = weight + 1000
        end

        if petInfo.rarity then
            weight = weight + 10000*petInfo.rarity
        end

        if petInfo.level then
            local levelWeight = petInfo.level

            if info.levelable and settings.QueueRandomWhenEmpty and not settings.QueueRandomMaxLevel then
                if petInfo.isSummonable and rematch.queue:PetIDCanLevel(petID) then
                    levelWeight = rematch.preferences:IsPetPreferred(petID) and 25 or 1
                else
                    levelWeight = 0
                end
            end

            weight = weight + 100000*levelWeight
        end

        if info.petType and tonumber(info.petType) and info.petType>=1 and info.petType<=10 then
            weight = weight + 10000000*(petInfo.petType==info.petType and 1 or 0)
        end

        return weight
    else
        return nil
    end
end

local toughCounts = {}
local counterAbilities = {}

function rematch.randomPets:PickCounter(speciesID,info)
    local petInfo = rematch.petInfo:Fetch(speciesID)

    if not petInfo.speciesID then
        local petID = rematch.randomPets:PickRandomPetID(info)

        return petID, rematch.petTags:Create(petID)
    end

    local strongVs = petInfo.petType
    wipe(toughCounts)

    for _,abilityID in ipairs(petInfo.abilityList) do
        local _,_,_,_,_,_,abilityType,noHints = C_PetBattles.GetAbilityInfoByID(abilityID)

        if not noHints and abilityType then
            toughCounts[abilityType] = (toughCounts[abilityType] or 0)+1
        end
    end

    local toughMax, toughVs = 0

    for abilityType,count in pairs(toughCounts) do
        if count > toughMax then
            toughVs = abilityType
            toughMax = count
        elseif count==toughMax and random(100)>50 then
            toughVs = abilityType
        end
    end

    if not info then
        info = {}
    end

    info.strongVs = strongVs
    info.toughVs = toughVs
    info.rules = C.RANDOM_RULES_LENIENT
    local petID = self:PickRandomPetID(info)
    local petInfo = rematch.petInfo:Fetch(petID)
    wipe(counterAbilities)

    for i,abilityID in ipairs(petInfo.abilityList) do
        if petInfo.strongVs[abilityID]==strongVs then
            if i>3 then
                if not counterAbilities[i-3] or random(100)>40 then
                    counterAbilities[i-3] = abilityID
                end
            else
                counterAbilities[i] = abilityID
            end
        end
    end

    return petID, rematch.petTags:Create(petID,counterAbilities[1] or 0,counterAbilities[2] or 0,counterAbilities[3] or 0)
end

local opponents = {}
local chosenPets = {}

function rematch.randomPets:BuildCounterTeam(npcID)

    if not npcID then
        npcID = rematch.targetInfo.recentTarget
    end

    rematch.savedTeams:Reset("counter")
    wipe(chosenPets)
    local team = rematch.savedTeams.counter
    team.name = C.COUNTER_TEAM_NAME

    if npcID then
        team.targets = {npcID}
    end

    local numPets = rematch.targetInfo:GetNumPets(npcID)
    local opponents = rematch.targetInfo:GetNpcPets(npcID)

    for slot=1,3 do
        local counterPetID

        if numPets==3 then
            counterPetID = opponents[slot]
        elseif numPets==2 then
            counterPetID = slot==3 and opponents[2] or opponents[1]
        elseif numPets==1 then
            counterPetID = opponents[1]
        end

        local speciesID = counterPetID and rematch.petInfo:Fetch(counterPetID).speciesID
        local petID,petTag = rematch.randomPets:PickCounter(speciesID,{excludePetIDs=chosenPets})
        team.pets[slot] = petID
        team.tags[slot] = petTag

        if petID then
            chosenPets[petID] = true
        end
    end
end
