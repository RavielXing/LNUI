local _,rematch = ...
local settings = rematch.settings
rematch.roster = {}
local allPets = {}
local allSpecies = {}
local speciesPetIDs = {}
local journalBackup = { search="", collected=nil, notCollected=nil, types={}, sources={} }
local isUpdatingRoster
local uniqueOwnedCount = 0
local waitingForFirstUpdate = true
rematch.events:Register(rematch.roster,"PLAYER_LOGIN",function(self)
    rematch.events:Register(rematch.roster,"NEW_PET_ADDED",rematch.roster.NEW_PET_ADDED)
    rematch.events:Register(rematch.roster,"PET_JOURNAL_PET_DELETED",rematch.roster.PET_JOURNAL_PET_DELETED)
    rematch.events:Register(rematch.roster,"UPDATE_SUMMONPETS_ACTION",rematch.roster.UPDATE_SUMMONPETS_ACTION)
    hooksecurefunc(C_PetJournal,"ReleasePetByID",function(petID)
        rematch.events:Fire("PET_JOURNAL_PET_DELETED",petID)
    end)
end)

function rematch.roster:UPDATE_SUMMONPETS_ACTION(...)
    rematch.events:Unregister(rematch.roster,"UPDATE_SUMMONPETS_ACTION")
    rematch.events:Register(rematch.roster,"PET_JOURNAL_LIST_UPDATE",rematch.roster.PET_JOURNAL_LIST_UPDATE)
    C_PetJournal.ClearSearchFilter()
end

function rematch.roster:NEW_PET_ADDED(...)

    if settings.StickyNewPets then
        rematch.sort:AddStickiedPetID(...)
    end

    rematch.timer:Start(0,rematch.roster.Update)
end

function rematch.roster:PET_JOURNAL_PET_DELETED(...)
    rematch.timer:Start(0,rematch.roster.Update)
end

function rematch.roster:PET_JOURNAL_LIST_UPDATE(...)
    rematch.events:Unregister(rematch.roster,"PET_JOURNAL_LIST_UPDATE")
    rematch.timer:Start(0,rematch.roster.Update)
end

function rematch.roster:Update()

    if isUpdatingRoster or not rematch.main:IsPlayerInWorld() then
        return
    end

    rematch.roster:StartUpdatingRoster()
    --lnui 12.1.7 起宠物手册可能在登录时带着一份空过滤器状态打开，
    --lnui 此时 C_PetJournal.GetNumPets() 返回 0，Rematch 列表就是一片空白（且不报错）。
    --lnui 所以每次取数前都先展开手册，取到完整列表后再还原。
    rematch.roster:ExpandJournal()
    local numPets = C_PetJournal.GetNumPets()

    if numPets == 0 then
        --lnui 过滤器本身失效时，强制恢复默认过滤再取一次
        if C_PetJournal.SetDefaultFilters then
            C_PetJournal.SetDefaultFilters()
        end

        C_PetJournal.ClearSearchFilter()
        numPets = C_PetJournal.GetNumPets()
    end

    uniqueOwnedCount = 0
    wipe(allPets)
    wipe(allSpecies)

    for speciesID,petIDs in pairs(speciesPetIDs) do
        wipe(petIDs)
    end

    for i=1,numPets do
        local petID,speciesID = C_PetJournal.GetPetInfoByIndex(i)
        tinsert(allPets,petID or speciesID)

        if not speciesPetIDs[speciesID] then
            speciesPetIDs[speciesID] = {}
        end

        if petID then
            if #speciesPetIDs[speciesID]==0 then
                uniqueOwnedCount = uniqueOwnedCount + 1
            end

            tinsert(speciesPetIDs[speciesID],petID)
        end
    end

    for speciesID in pairs(speciesPetIDs) do
        tinsert(allSpecies,speciesID)
    end

    rematch.roster:RestoreJournal()
    rematch.filters:ForceUpdate()
    rematch.timer:Start(0,rematch.roster.FinishUpdatingRoster)
end

function rematch.roster:StartUpdatingRoster()
    isUpdatingRoster = true
end

function rematch.roster:FinishUpdatingRoster()
    isUpdatingRoster = nil

    if waitingForFirstUpdate then
        waitingForFirstUpdate = nil
        rematch.events:Fire("REMATCH_PETS_LOADED")
    end

    rematch.events:Fire("REMATCH_PETS_CHANGED")
end

function rematch.roster:GetNumPets()
    return #allPets
end

function rematch.roster:GetNumSpecies()
    return #allSpecies
end

function rematch.roster:GetNumOwned()
    return select(2,C_PetJournal.GetNumPets())
end

function rematch.roster:GetNumUniqueOwned()
    return uniqueOwnedCount
end

function rematch.roster:GetSpeciesPetIDs(speciesID)
    return speciesID and speciesPetIDs[speciesID]
end

hooksecurefunc(C_PetJournal,"SetSearchFilter",function(search)

	if not isUpdatingRoster then
		journalBackup.search = search or ""
	end
end)

hooksecurefunc(C_PetJournal,"ClearSearchFilter",function()

	if not isUpdatingRoster then
		journalBackup.search = ""
	end
end)

function rematch.roster:ExpandJournal()
    journalBackup.collected = C_PetJournal.IsFilterChecked(LE_PET_JOURNAL_FILTER_COLLECTED)
    journalBackup.notCollected = C_PetJournal.IsFilterChecked(LE_PET_JOURNAL_FILTER_NOT_COLLECTED)

    for i=1,C_PetJournal.GetNumPetTypes() do
        journalBackup.types[i] = C_PetJournal.IsPetTypeChecked(i)
    end

    for i=1,C_PetJournal.GetNumPetSources() do
        journalBackup.sources[i] = C_PetJournal.IsPetSourceChecked(i)
    end

    C_PetJournal.ClearSearchFilter()
    C_PetJournal.SetFilterChecked(LE_PET_JOURNAL_FILTER_COLLECTED,true)
    C_PetJournal.SetFilterChecked(LE_PET_JOURNAL_FILTER_NOT_COLLECTED,true)
    C_PetJournal.SetAllPetSourcesChecked(true)
    C_PetJournal.SetAllPetTypesChecked(true)
end

function rematch.roster:RestoreJournal()
    C_PetJournal.SetFilterChecked(LE_PET_JOURNAL_FILTER_COLLECTED,journalBackup.collected)
    C_PetJournal.SetFilterChecked(LE_PET_JOURNAL_FILTER_NOT_COLLECTED,journalBackup.notCollected)

    for i=1,C_PetJournal.GetNumPetSources() do
        C_PetJournal.SetPetSourceChecked(i,journalBackup.sources[i])
    end

    for i=1,C_PetJournal.GetNumPetTypes() do
        C_PetJournal.SetPetTypeFilter(i,journalBackup.types[i])
    end

    C_PetJournal.SetSearchFilter(journalBackup.search)
end

function rematch.roster:IsAnyFilterUsed()

    if journalBackup.search~="" then
        return true
    end

    if not C_PetJournal.IsFilterChecked(LE_PET_JOURNAL_FILTER_COLLECTED) then
        return true
    end

    if not C_PetJournal.IsFilterChecked(LE_PET_JOURNAL_FILTER_NOT_COLLECTED) then
        return true
    end

    for i=1,C_PetJournal.GetNumPetTypes() do
        if not C_PetJournal.IsPetTypeChecked(i) then
            return true
        end
    end

    for i=1,C_PetJournal.GetNumPetSources() do
        if not C_PetJournal.IsPetSourceChecked(i) then
            return true
        end
    end

    return false
end

function rematch.roster:AllPets()
    local i = 0

    return function()
        i = i + 1

        if i <= #allPets then
            return allPets[i]
        end
    end
end

function rematch.roster:AllOwnedPets()
    local i = 0

    return function()
        i = i + 1

        if i <= #allPets then
            if type(allPets[i])=="string" then
                return allPets[i]
            end
        end
    end
end

function rematch.roster:AllSpecies()
    local i = 0

    return function()
        i = i + 1

        if i <= #allSpecies then
            return allSpecies[i]
        end
    end
end

function rematch.roster:AllSpeciesPetIDs(speciesID)
    local i = 0

    return function()
        i = i + 1

        if speciesPetIDs[speciesID] and i<=#speciesPetIDs[speciesID] then
            return speciesPetIDs[speciesID][i]
        end
    end
end
