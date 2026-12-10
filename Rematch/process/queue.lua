local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.queue = {}
local queueLookup = {}
local timeout = 0
local blingPetID
local topPicks = {}
local excludePetIDs = {}
rematch.events:Register(rematch.queue,"PLAYER_LOGIN",function(self)
    rematch.events:Register(self,"REMATCH_PETS_CHANGED",self.Process)
    rematch.events:Register(self,"REMATCH_PETS_LOADED",self.REMATCH_PETS_LOADED)
    rematch.events:Register(self,"PET_JOURNAL_PET_DELETED",self.PET_JOURNAL_PET_DELETED)
    rematch.events:Register(self,"NEW_PET_ADDED",self.NEW_PET_ADDED)
end)

function rematch.queue:Update(teamID)

    if not rematch.main:IsPlayerInWorld() then
        return
    end

    local preferences = rematch.preferences:GetCurrentPreferences(teamID)
    wipe(queueLookup)

    for index,info in ipairs(settings.LevelingQueue) do
        if not info.petID then
            info.petID = "delete"
        elseif queueLookup[info.petID] then
            info.petID = "delete"
        else
            queueLookup[info.petID] = index
        end
    end

    local invalidPetFound = false

    for index=#settings.LevelingQueue,1,-1 do
        local info = settings.LevelingQueue[index]

        if info.petID=="delete" then
            tremove(settings.LevelingQueue,index)
        else
            local petInfo = rematch.petInfo:Fetch(info.petID)

            if petInfo.level==25 then
                tremove(settings.LevelingQueue,index)
            else
                if not petInfo.isValid then
                    if not invalidPetFound then
                        invalidPetFound = true
                        wipe(excludePetIDs)

                        for _,queueInfo in ipairs(settings.LevelingQueue) do
                            excludePetIDs[queueInfo.petID] = true
                        end
                    end

                    local newPetID = rematch.petTags:FindPetID(info.petTag,excludePetIDs)

                    if newPetID then
                        info.petID = newPetID
                    else
                    end
                end

                info.preferred = rematch.preferences:IsPetPreferred(info.petID,preferences)
            end
        end
    end

    rematch.queue:UpdateTopPicks()

    if settings.QueueActiveSort then
        rematch.queue:SortQueue(C.QUEUE_SORT_ALL)
    end
end

function rematch.queue:UpdateTopPicks()
    wipe(topPicks)
    local pick = 1

    for _,info in ipairs(settings.LevelingQueue) do
        if info.preferred then
            topPicks[pick] = info.petID
            pick = pick + 1

            if pick > 3 then
                return
            end
        end
    end

    for _,info in ipairs(settings.LevelingQueue) do
        if not info.preferred and rematch.petInfo:Fetch(info.petID).isSummonable then
            topPicks[pick] = info.petID
            pick = pick + 1

            if pick > 3 then
                return
            end
        end
    end
end

local function runProcess()
    local pickIndex = 1
    local petSlotted = false
    local firstSlotted

    for slot=1,3 do
        if rematch.loadouts:GetSpecialSlotType(slot)=="leveling" then
            local petID = rematch.queue:GetTopPick(pickIndex)
            local petInfo = rematch.petInfo:Fetch(petID)

            if petInfo.isOwned and petInfo.isSummonable then
                if rematch.loadouts:GetLoadoutInfo(slot)~=petID then
                    rematch.loadouts:SlotPet(slot,petID,0,true)
                    petSlotted = true

                    if pickIndex==1 then
                        firstSlotted = petID
                    end
                end

                pickIndex = pickIndex + 1
            end
        end
    end

    if rematch.frame:IsVisible() then
        rematch.frame:Update()
    end

    if blingPetID then
        if rematch.queuePanel:IsVisible() and rematch.queue:IsPetLeveling(blingPetID) then
            rematch.queuePanel.List:BlingData(rematch.queue:GetPetIndex(blingPetID))
        end

        blingPetID = nil
    end

    if petSlotted and timeout>0 then
        timeout = timeout - 1
        rematch.timer:Start(C.QUEUE_PROCESS_WAIT,runProcess)
    end

    if firstSlotted and firstSlotted~=settings.LastToastedPetID then
        settings.LastToastedPetID = firstSlotted
        rematch.toast:ToastLevelingPet(firstSlotted)
    end
end

local function startProcess()
    rematch.queue:Update()
    timeout = C.QUEUE_PROCESS_TIMEOUT
    runProcess()
end

function rematch.queue:Process()

    if rematch.main:IsPlayerInWorld() then
        rematch.timer:Start(0,startProcess)
    else
        rematch.queue:CancelProcess()
    end
end

function rematch.queue:ProcessNow()
    rematch.queue:CancelProcess()

    if rematch.main:IsPlayerInWorld() then
        startProcess()
    end
end

function rematch.queue:CancelProcess()
    rematch.timer:Stop(startProcess)
    rematch.timer:Stop(runProcess)
end

function rematch.queue:BlingPetID(petID)
    blingPetID = petID
end

function rematch.queue:IsPetLeveling(petID)
    return (petID and queueLookup[petID]) and true or false
end

function rematch.queue:GetPetIndex(petID)
    return petID and queueLookup[petID]
end

function rematch.queue:GetTopPick(index)
    return topPicks[index]
end

function rematch.queue:PetIDCanLevel(petID)
    local petInfo = rematch.altInfo:Fetch(petID)

    return petInfo.isOwned and petInfo.canBattle and petInfo.level and petInfo.level<25
end

function rematch.queue:AddPetID(petID)
    rematch.queue:InsertPetID(petID,#settings.LevelingQueue+1)
end

function rematch.queue:InsertPetID(petID,index)
    assert(type(index)=="number" and index>=1 and index<=(#settings.LevelingQueue+1),"Invalid index ("..(index or "nil")..") in queue:InsertPetID(index)")

    if rematch.queue:PetIDCanLevel(petID) then
        if rematch.queue:IsPetLeveling(petID) then
            rematch.queue:MoveIndex(rematch.queue:GetPetIndex(petID),index)
        else
            tinsert(settings.LevelingQueue,index,{petID=petID,petTag=rematch.petTags:Create(petID,"Q"),added=rematch.utils:GetDateTime()})
        end

        rematch.queue:Process()
    end
end

function rematch.queue:RemovePetID(petID)
    local index = rematch.queue:GetPetIndex(petID)

    if index then
        tremove(settings.LevelingQueue,index)
    end

    rematch.queue:Process()
end

function rematch.queue:MoveIndex(oldIndex,newIndex)
    local queueSize = #settings.LevelingQueue
    assert(type(oldIndex)=="number" and oldIndex>=1 and oldIndex<=queueSize,"Invalid oldIndex ("..(oldIndex or "nil")..") in queue:MoveIndex(oldIndex,newIndex)")
    assert(type(newIndex)=="number" and newIndex>=1 and newIndex<=(queueSize+1),"Invalid newIndex ("..(newIndex or "nil")..") in queue:MoveIndex(oldIndex,newIndex)")
    local deleteIndex = newIndex<oldIndex and oldIndex+1 or oldIndex
    tinsert(settings.LevelingQueue,newIndex,CopyTable(settings.LevelingQueue[oldIndex]))
    tremove(settings.LevelingQueue,deleteIndex)
    rematch.queue:Process()
end

local petWeights = {}
local petNames = {}

local function fillSortWeights(sort)
    wipe(petWeights)
    wipe(petNames)

    for _,info in ipairs(settings.LevelingQueue) do
        local petID = info.petID
        local petInfo = rematch.petInfo:Fetch(petID)
        local weight = (petInfo.isOwned and 1 or 0) * 10000000

        if sort==C.QUEUE_SORT_TEAMS or (sort==C.QUEUE_SORT_ALL and settings.QueueSortInTeamsFirst) then
            weight = weight + (petInfo.inTeams and 1 or 0) * 1000000
        end

        if sort==C.QUEUE_SORT_FAVORITES or (sort==C.QUEUE_SORT_ALL and settings.QueueSortFavoritesFirst) then
            weight = weight + (petInfo.isFavorite and 1 or 0) * 100000
        end

        if sort==C.QUEUE_SORT_RARITY or (sort==C.QUEUE_SORT_ALL and settings.QueueSortRaresFirst) then
            weight = weight + (petInfo.rarity or 0) * 10000
        end

        if sort==C.QUEUE_SORT_ASC or (sort==C.QUEUE_SORT_ALL and settings.QueueSortOrder==C.QUEUE_SORT_ASC) then
            weight = weight + (9999-floor((petInfo.fullLevel or 0)*100))
        end

        if sort==C.QUEUE_SORT_MID or (sort==C.QUEUE_SORT_ALL and settings.QueueSortOrder==C.QUEUE_SORT_MID) then
            weight = weight + (9999-floor((abs(10.5-petInfo.fullLevel)*100)))
        end

        if sort==C.QUEUE_SORT_DESC or (sort==C.QUEUE_SORT_ALL and settings.QueueSortOrder==C.QUEUE_SORT_DESC) then
            weight = weight + floor((petInfo.fullLevel or 0)*100)
        end

        petWeights[petID] = weight
        petNames[petID] = petInfo.name
    end
end

local function shouldSwap(e1,e2)

    if petWeights[e1]~=petWeights[e2] then
        return petWeights[e1] < petWeights[e2]
    elseif settings.QueueSortByNameToo then
        return petNames[e1] > petNames[e2]
    else
        return false
    end
end

function rematch.queue:SortQueue(sort)
    fillSortWeights(sort)
    local queue = settings.LevelingQueue

    for i=2,#queue do
        local petID = queue[i].petID
        local petTag = queue[i].petTag
        local preferred = queue[i].preferred
        local added = queue[i].added
        local j = i-1

        while j>0 and shouldSwap(queue[j].petID,petID) do
            queue[j+1].petID = queue[j].petID
            queue[j+1].petTag = queue[j].petTag
            queue[j+1].preferred = queue[j].preferred
            queue[j+1].added = queue[j].added
            j = j-1
        end

        queue[j+1].petID = petID
        queue[j+1].petTag = petTag
        queue[j+1].preferred = preferred
        queue[j+1].added = added
    end
end

function rematch.queue:REMATCH_PETS_LOADED()
    local queue = settings.LevelingQueue
    local excludePetIDs = {}
    local validFound = false
    local invalidFound = false

    for index,info in ipairs(queue) do
        local petInfo = rematch.petInfo:Fetch(queue[index].petID)

        if petInfo.idType=="species" then
            local petID = rematch.petTags:FindPetID(info.petTag,excludePetIDs)

            if petID then
                excludePetIDs[petID] = true
                info.petID = petID
            end
        elseif petInfo.isValid then
            validFound = true
        else
            info.invalid = true
            invalidFound = true
        end
    end

    if validFound and invalidFound then
        for index=#queue,1,-1 do
            if queue[index].invalid then
                tremove(queue,index)
            end
        end
    elseif invalidFound then
        for index,info in ipairs(queue) do
            local speciesID = rematch.petTags:GetSpecies(info.petTag)

            if speciesID then
                local petID = rematch.petTags:FindPetID(info.petTag,excludePetIDs)

                if petID then
                    excludePetIDs[petID] = true
                    info.petID = petID
                end
            end
        end
    end

    for _,info in ipairs(settings.LevelingQueue) do
        info.isValid = nil
    end

    rematch.queue:Process()
    rematch.events:Register(rematch.queue,"PET_JOURNAL_LIST_UPDATE",rematch.queue.Process)
end

function rematch.queue:PET_JOURNAL_PET_DELETED(petID)

    for index=#settings.LevelingQueue,1,-1 do
        local info = settings.LevelingQueue[index]

        if info.petID==petID then
            tremove(settings.LevelingQueue,index)
        end
    end
end

local speciesInQueue = {}

function rematch.queue:FillQueue(fillMore,countOnly)
    local count = 0
    wipe(speciesInQueue)

    if not fillMore then
        for _,info in ipairs(settings.LevelingQueue) do
            local petID = info.petID
            local petInfo = rematch.petInfo:Fetch(petID)
            speciesInQueue[petInfo.speciesID] = true
        end
    end

    for _,petID in ipairs(rematch.filters:RunFilters()) do
        local petInfo = rematch.petInfo:Fetch(petID)
        local speciesID = petInfo.speciesID

        if speciesID and not speciesInQueue[speciesID] and not rematch.queue:IsPetLeveling(petID) and rematch.queue:PetIDCanLevel(petID) and (fillMore or not rematch.collectionInfo:IsSpeciesAt25(speciesID)) then
            if not countOnly then
                rematch.queue:AddPetID(petID)
            end

            speciesInQueue[speciesID] = true
            count = count + 1
        end
    end

    return count
end

function rematch.queue:ExportQueue()
    local result = ""

    for index,info in ipairs(settings.LevelingQueue) do
        result = result..info.petTag..(index==#settings.LevelingQueue and "" or ",")
    end

    return result
end

function rematch.queue:AnalyzeImport(import)
    local numNew = 0
    local numOld = 0
    local numCant = 0
    local numBad = 0
    local excludePetIDs = {}

    if type(import)~="string" or import:trim()=="" then
        return
    end

    for petTag in import:gmatch("[^,]+") do
        local speciesID = rematch.petTags:GetSpecies(petTag)

        if speciesID then
            local petID = rematch.petTags:FindPetID(petTag,excludePetIDs)
            local petInfo = rematch.petInfo:Fetch(petID)

            if not petInfo.isValid or not petInfo.level then
                numBad = numBad + 1
            else
                if petInfo.level==25 then
                    numCant = numCant + 1
                elseif not petInfo.isOwned then
                    numCant = numCant + 1
                elseif rematch.queue:IsPetLeveling(petID) then
                    numOld = numOld + 1
                else
                    numNew = numNew + 1
                    excludePetIDs[petID] = true
                end
            end
        else
            numBad = numBad + 1
        end
    end

    return numNew,numOld,numCant,numBad
end

function rematch.queue:ImportQueue(import)
    local excludePetIDs = {}

    if not import or import=="" then
        return
    end

    for petTag in import:gmatch("[^,]+") do
        local speciesID = rematch.petTags:GetSpecies(petTag)

        if speciesID then
            local petID = rematch.petTags:FindPetID(petTag,excludePetIDs)
            excludePetIDs[petID] = true
            local petInfo = rematch.petInfo:Fetch(petID)

            if petInfo.isValid and petInfo.level and petInfo.level<25 and petInfo.isOwned and not rematch.queue:IsPetLeveling(petID) then
                rematch.queue:AddPetID(petID)
            end
        end
    end
end

function rematch.queue:NEW_PET_ADDED(petID)

    if settings.QueueAutoLearn then
        local petInfo = rematch.petInfo:Fetch(petID)

        if petInfo.canBattle and petInfo.level and petInfo.level<25 then
            local newSpeciesID = petInfo.speciesID
            local newFormattedName = petInfo.formattedName
            local isRare = petInfo.rarity==4
            local isAnyAt25 = rematch.collectionInfo:IsSpeciesAt25(newSpeciesID)

            if not isAnyAt25 and settings.QueueAutoLearnOnly then
                for _,info in ipairs(settings.LevelingQueue) do
                    local speciesID = rematch.petTags:GetSpecies(info.petTag)

                    if speciesID==newSpeciesID then
                        isAnyAt25 = true
                    end
                end
            end

            if (not settings.QueueAutoLearnOnly or not isAnyAt25) and (not settings.QueueAutoLearnRare or isRare) then
                rematch.queue:AddPetID(petID)
                rematch.utils:WriteSystem(format(L["%s has also been added to your leveling queue!"],newFormattedName))
            end
        end
    end
end
