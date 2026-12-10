local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.loadTeam = {}
local loadPlan = {}
local timeout = 0
local loadingTeamID
local startLoad, runLoad, finishLoad
local getExcludePetIDs
local unplanned = {}

function rematch.loadTeam:LoadTeamID(teamID)

    if rematch.loadouts:CantSwapPets() then
        return
    end

    if teamID and rematch.savedTeams[teamID] then
        rematch.rebuild:ValidateTeamID(teamID,true)
        loadingTeamID = teamID
        startLoad(teamID)
    end
end

function rematch.loadTeam:LoadTeamByName(teamName)
    local teamID = rematch.savedTeams:GetTeamIDByName(teamName:trim())

    if teamID then
        rematch.loadTeam:LoadTeamID(teamID)

        return teamID
    end
end

function rematch.loadTeam:UnloadTeam()
    settings.currentTeamID = nil
    rematch.queue:Process()
    rematch.events:Fire("REMATCH_TEAM_LOADED")
end

function rematch.loadTeam:IsTeamLoading()
    return loadingTeamID and true or false
end

function rematch.loadTeam:FindHealthiestPetID(petID,excludePetIDs,allowPetID)
    local bestPetID = petID
    local petInfo = rematch.altInfo:Fetch(petID)

    if settings.LoadHealthiest and petInfo.count>1 then
        local bestHealth = petInfo.health
        local speciesID = petInfo.speciesID
        local maxHealth, power, speed = petInfo.maxHealth, petInfo.power, petInfo.speed

        for ownedPetID in rematch.roster:AllSpeciesPetIDs(speciesID) do
            petInfo = rematch.altInfo:Fetch(ownedPetID)

            if petInfo.speciesID==speciesID and petInfo.isOwned and petInfo.health>bestHealth then
                if (settings.LoadHealthiestAny or (petInfo.maxHealth==maxHealth and petInfo.power==power and petInfo.speed==speed)) and (ownedPetID==petID or not (excludePetIDs and excludePetIDs[ownedPetID]) or ownedPetID==allowPetID) then
                    bestPetID = ownedPetID
                    bestHealth = petInfo.health
                end
            end
        end
    end

    if bestPetID and petID~=bestPetID and excludePetIDs then
        excludePetIDs[bestPetID] = true
    end

    return bestPetID
end

function rematch.loadTeam:AssertHealthiestPet()

    if settings.LoadHealthiest then
        local teamID = settings.currentTeamID
        local team = teamID and rematch.savedTeams[teamID]

        if team then
            local excludePetIDs = {}

            for i=1,3 do
                local petID = C_PetJournal.GetPetLoadOutInfo(i)

                if petID then
                    excludePetIDs[petID] = true
                end
            end

            for i=1,3 do
                local loadedPetID,ability1,ability2,ability3 = rematch.loadouts:GetLoadoutInfo(i)
                local petInfo = rematch.petInfo:Fetch(loadedPetID)

                if petInfo.idType=="pet" and petInfo.isOwned and not petInfo.isLeveling then
                    local newPetID = rematch.loadTeam:FindHealthiestPetID(loadedPetID,excludePetIDs)

                    if newPetID and loadedPetID~=newPetID then
                        rematch.loadouts:SlotPet(i,newPetID)
                        C_PetJournal.SetAbility(i,1,ability1)
                        C_PetJournal.SetAbility(i,2,ability2)
                        C_PetJournal.SetAbility(i,3,ability3)
                        excludePetIDs[newPetID] = true
                    end
                end
            end
        end
    end
end

function startLoad(teamID)
    wipe(loadPlan)
    local team = teamID and rematch.savedTeams[teamID]

    if team then
        local randomRules = C.RANDOM_RULES_LENIENT

        for i=1,3 do
            if rematch.loadouts:GetSpecialPetIDType(team.pets[slot])~="random" then
                randomRules = settings.RandomPetRules
            end
        end

        local excludePetIDs = {}

        for i=1,3 do
            local petID = C_PetJournal.GetPetLoadOutInfo(i)

            if petID then
                excludePetIDs[petID] = true
            end

            local petInfo = rematch.petInfo:Fetch(team.pets[i])

            if petInfo.idType=="pet" then
                excludePetIDs[team.pets[i]] = true
            end
        end

        rematch.queue:Update(teamID)
        local pickIndex = 1
        wipe(unplanned)

        for slot=1,3 do
            local petID = team.pets[slot]
            rematch.loadouts:SetSlotPetID(slot,petID)

            if petID then
                local petInfo = rematch.petInfo:Fetch(petID)

                if petID==0 then
                    local levelingPetID = rematch.queue:GetTopPick(pickIndex)

                    if levelingPetID then
                        tinsert(loadPlan,{slot,levelingPetID})
                        excludePetIDs[levelingPetID] = true
                    elseif settings.QueueRandomWhenEmpty then
                        local levelingPetID = rematch.randomPets:PickRandomPetID({excludePetIDs=excludePetIDs,levelable=(not settings.QueueRandomMaxLevel)})

                        if levelingPetID then
                            tinsert(loadPlan,{slot,levelingPetID})
                            excludePetIDs[levelingPetID] = true
                        end
                    end

                    pickIndex = pickIndex + 1
                elseif petInfo.idType=="pet" and petInfo.isValid and petInfo.isOwned and petInfo.isSummonable then
                    local ability1,ability2,ability3 = rematch.petTags:GetAbilities(team.tags[slot])
                    local allowPetID = rematch.loadouts:GetLoadoutInfo(slot)
                    local healthiestPetID = rematch.loadTeam:FindHealthiestPetID(petID,excludePetIDs,allowPetID)
                    tinsert(loadPlan,{slot,healthiestPetID,ability1,ability2,ability3})
                    excludePetIDs[healthiestPetID] = true
                elseif petInfo.idType=="pet" and not petInfo.isValid then
                    local newPetID = rematch.petTags:FindPetID(team.tags[slot],excludePetIDs)

                    if newPetID then
                        tinsert(loadPlan,{slot,newPetID,ability1,ability2,ability3})
                        excludePetIDs[newPetID] = true
                    end
                elseif petInfo.idType=="random" then
                    local petType = tonumber(petID:match("^random:(%d+)"))
                    local randomPetID = rematch.randomPets:PickRandomPetID({petType=petType,rules=randomRules,excludePetIDs=excludePetIDs})

                    if randomPetID then
                        local petInfo = rematch.petInfo:Fetch(randomPetID)

                        if settings.RandomAbilitiesToo then
                            tinsert(loadPlan,{slot,randomPetID,petInfo.abilityList[1+(random(100)>50 and 3 or 0)],petInfo.abilityList[2+(random(100)>50 and 3 or 0)],petInfo.abilityList[3+(random(100)>50 and 3 or 0)]})
                        else
                            tinsert(loadPlan,{slot,randomPetID})
                        end

                        if settings.WarnWhenRandomNot25 and (not petInfo.level or petInfo.level<25) then
                            unplanned[slot] = {problem=C.UNPLANNED_LOW_LEVEL,petID=randomPetID}
                        end

                        excludePetIDs[randomPetID] = true
                    end
                elseif not settings.DontWarnMissing then
                    unplanned[slot] = {problem=C.UNPLANNED_PET_MISSING,petID=petID}
                end
            end
        end
    end

    timeout = 0
    runLoad()
end

function updatePlan()
    local somethingNeedsLoaded = false

    for _,plan in ipairs(loadPlan) do
        local slot,petID,ability1,ability2,ability3 = unpack(plan)

        if type(slot)~="number" and not (slot==1 or slot==2 or slot==3) then
            plan[1] = "remove"
        else
            local loadedPetID,loadedAbility1,loadedAbility2,loadedAbility3,loadedLocked = C_PetJournal.GetPetLoadOutInfo(slot)

            if loadedLocked then
                plan[1] = "remove"
            else
                if petID and loadedPetID==petID then
                    plan[2] = nil
                end

                if not ability1 or ability1==0 or (ability1 and loadedAbility1==ability1) then
                    plan[3] = nil
                end

                if not ability2 or ability2==0 or (ability2 and loadedAbility2==ability2) then
                    plan[4] = nil
                end

                if not ability3 or ability3==0 or (ability3 and loadedAbility3==ability3) then
                    plan[5] = nil
                end

                if not plan[2] and not plan[3] and not plan[4] and not plan[5] then
                    plan[1] = "remove"
                end
            end
        end
    end

    for i=#loadPlan,1,-1 do
        if loadPlan[i][1]=="remove" then
            tremove(loadPlan,i)
        else
            somethingNeedsLoaded = true
        end
    end

    return somethingNeedsLoaded
end

function runLoad()

    if timeout<C.TEAM_LOAD_TIMEOUT and updatePlan() then
        timeout = timeout + 1

        for _,plan in ipairs(loadPlan) do
            if plan[2] then
                rematch.loadouts:SlotPet(plan[1],plan[2])
            end

            if plan[3] then
                C_PetJournal.SetAbility(plan[1],1,plan[3])
            end

            if plan[4] then
                C_PetJournal.SetAbility(plan[1],2,plan[4])
            end

            if plan[5] then
                C_PetJournal.SetAbility(plan[1],3,plan[5])
            end
        end

        if updatePlan() then
            rematch.timer:Start(C.TEAM_LOAD_WAIT,runLoad)

            return
        end
    end

    finishLoad()
end

function finishLoad()
    settings.currentTeamID = loadingTeamID
    local team = rematch.savedTeams[loadingTeamID]

    if not team then
        return
    end

    for slot=1,3 do
        local petID = team.pets[slot]
        rematch.loadouts:SetSlotPetID(slot,petID)
    end

    if rematch.layout:GetSubview()=="target" and not rematch.loadedTargetPanel:ShouldShowTarget() then
        rematch.frame:Configure()
    end

    if team.notes and settings.ShowNotesOnLoad then
        rematch.cardManager:ShowCard(rematch.notes,loadingTeamID)
    end

    rematch.loadTeam:WarnProblemLoads()
    loadingTeamID = nil
    rematch.events:Fire("REMATCH_TEAM_LOADED",settings.currentTeamID)
end

function rematch.loadTeam:WarnProblemLoads()
    local problem

    for slot=1,3 do
        if unplanned[slot] and unplanned[slot].problem==C.UNPLANNED_PET_MISSING then
            problem = C.UNPLANNED_PET_MISSING
        elseif not problem and unplanned[slot] and unplanned[slot].problem==C.UNPLANNED_LOW_LEVEL then
            problem = C.UNPLANNED_LOW_LEVEL
        end
    end

    if not problem then
        return
    end

    rematch.dialog:Register("ProblemLoad",{
        title = problem==C.UNPLANNED_PET_MISSING and L["Pets are missing"] or L["Low level random pet"],
        accept = OKAY,
        layout = {"Text","TeamWarning","CheckButton"},
        refreshFunc = function(self,info,subject,firstRun)
            self.Text:SetText(problem==C.UNPLANNED_PET_MISSING and L["Pets are missing in the team just loaded."] or L["A low level random pet just loaded."])
            self.CheckButton:SetText(problem==C.UNPLANNED_PET_MISSING and L["Don't Warn About Missing Pets"] or L["Warn For Pets Below Max Level"])
            self.CheckButton:SetChecked(problem==C.UNPLANNED_LOW_LEVEL)

            for i=1,3 do
                local petID

                if unplanned[i] and unplanned[i].problem==problem then
                    self.TeamWarning.Warnings[i]:Show()
                    petID = unplanned[i].petID
                else
                    self.TeamWarning.Warnings[i]:Hide()
                    petID = rematch.loadouts:GetLoadoutInfo(i)
                end

                self.TeamWarning.Pets[i].petID = petID
                self.TeamWarning.Pets[i]:FillPet(petID)
            end
        end,

        acceptFunc = function(self,info,subject)

            if problem==C.UNPLANNED_LOW_LEVEL and not self.CheckButton:GetChecked() then
                settings.WarnWhenRandomNot25 = false
                rematch.frame:Update()
            elseif problem==C.UNPLANNED_PET_MISSING and self.CheckButton:GetChecked() then
                settings.DontWarnMissing = true
                rematch.frame:Update()
            end
        end
    })
    rematch.dialog:ShowDialog("ProblemLoad")
end
