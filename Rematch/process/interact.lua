local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.interact = {}
local lastInteract
local pendingInteract
local interactPriority = {"InteractOnMouseover","InteractOnSoftInteract","InteractOnTarget"}
rematch.events:Register(rematch.interact,"PLAYER_LOGIN",function(self)
    rematch.dialog:Register("PromptToLoadDialog",{
        title = L["Prompt To Load"],
        accept = L["Load"],
        cancel = CANCEL,
        layout = {"Text","MultiTeam"},
        prompt = L["Load this team?"],
        refreshFunc = function(self,info,subject,firstRun)

            if firstRun then
                local name = rematch.utils:GetFormattedTargetName(subject)

                if not name or name==C.CACHE_RETRIEVING then
                    name = L["This target"]
                end

                self.Text:SetText(format(L["%s has a saved team"],name))
                self.MultiTeam:SetTeams(rematch.savedTargets:GetTeams(subject))
            end
        end,

        acceptFunc = function(self,info,subject)
            local teamID = self.MultiTeam:GetTeamID()

            if teamID then
                rematch.interact:LoadTeamID(teamID)
            end
        end
    })
    self:Update()
end)

function rematch.interact:Update()
    local foundInteract = false

    for _,var in ipairs(interactPriority) do
        if not settings[var] or foundInteract then
            settings[var] = C.INTERACT_NONE
        elseif settings[var]~=C.INTERACT_NONE then
            foundInteract = true
        end
    end

    if not foundInteract then
        rematch.events:Unregister(self,"REMATCH_TARGET_CHANGED")
    else
        rematch.events:Register(self,"REMATCH_TARGET_CHANGED",self.REMATCH_TARGET_CHANGED)
    end

    if settings.InteractOnMouseover==C.INTERACT_NONE then
        rematch.events:Unregister(self,"UPDATE_MOUSEOVER_UNIT")
    else
        rematch.events:Register(self,"UPDATE_MOUSEOVER_UNIT",self.UPDATE_MOUSEOVER_UNIT)
    end

    if settings.InteractOnSoftInteract==C.INTERACT_NONE then
        rematch.events:Unregister(self,"PLAYER_SOFT_INTERACT_CHANGED")
    else
        rematch.events:Register(self,"PLAYER_SOFT_INTERACT_CHANGED",self.PLAYER_SOFT_INTERACT_CHANGED)
    end
end

function rematch.interact:ShouldInteract(npcID)

    if not npcID then
        return false
    end

    if npcID==lastInteract and not settings.InteractAlways then
        return false
    end

    local teams = rematch.savedTargets[npcID]

    if not teams then
        return false
    end

    if InCombatLockdown() then
        return false
    end

    local currentTeamID = settings.currentTeamID

    if settings.InteractAlways then
        local teams,index = rematch.savedTargets:GetTeams(npcID)

        if index and (settings.InteractAlwaysEvenLoaded or teams[index]~=currentTeamID) then
            return true
        end
    end

    if currentTeamID and tContains(teams,currentTeamID) then
        return false
    end

    return true
end

function rematch.interact:LoadTeamID(teamID)

    if settings.InteractShowAfterLoad and not rematch.frame:IsVisible() then
        rematch.events:Register(self,"REMATCH_TEAM_LOADED",self.AfterTeamLoaded)
    end

    rematch.loadTeam:LoadTeamID(teamID)
end

function rematch.interact:AfterTeamLoaded()

    if not rematch.frame:IsVisible() and settings.InteractShowAfterLoad then
        local anyInjured = false

        for i=1,3 do
            anyInjured = anyInjured or rematch.petInfo:Fetch((rematch.loadouts:GetLoadoutInfo(i))).isInjured
        end

        if anyInjured or not settings.InteractOnlyWhenInjured then
            rematch.frame:Toggle(true)

            for slot=1,3 do
                local petInfo = rematch.petInfo:Fetch(rematch.loadouts:GetLoadoutInfo(slot))

                if petInfo.isInjured then
                    if rematch.miniLoadoutPanel:IsVisible() then
                        rematch.miniLoadoutPanel.Loadouts[slot].InjuredFlash:Play()
                    else
                        rematch.loadoutPanel.Loadouts[slot].Pet.InjuredFlash:Play()
                    end
                end
            end
        end
    end

    rematch.events:Unregister(self,"REMATCH_TEAM_LOADED")
end

function rematch.interact:REMATCH_TARGET_CHANGED()
    local npcID = rematch.targetInfo.currentTarget

    if not rematch.interact:ShouldInteract(npcID) then
        return
    end

    lastInteract = npcID

    if settings.InteractOnTarget==C.INTERACT_PROMPT or pendingInteract==C.INTERACT_PROMPT then
        rematch.dialog:ShowDialog("PromptToLoadDialog",npcID)
    elseif (settings.InteractOnTarget==C.INTERACT_WINDOW or pendingInteract==C.INTERACT_WINDOW) and not rematch.frame:IsVisible() then
        rematch.frame:Toggle(true)
    elseif settings.InteractOnTarget==C.INTERACT_AUTOLOAD or pendingInteract==C.INTERACT_AUTOLOAD then
        local teams,index = rematch.savedTargets:GetTeams(npcID)

        if index and teams[index] then
            rematch.interact:LoadTeamID(teams[index])
        end
    end

    pendingInteract = nil
end

function rematch.interact:UPDATE_MOUSEOVER_UNIT()
    local npcID = rematch.targetInfo:GetUnitNpcID("mouseover")

    if not rematch.interact:ShouldInteract(npcID) then
        return
    end

    local currentTarget = rematch.targetInfo.currentTarget

    if currentTarget and rematch.savedTargets[currentTarget] then
        pendingInteract = settings.InteractOnMouseover

        return
    end

    lastInteract = npcID

    if settings.InteractOnMouseover==C.INTERACT_PROMPT then
        rematch.dialog:ShowDialog("PromptToLoadDialog",npcID)
    elseif settings.InteractOnMouseover==C.INTERACT_WINDOW and not rematch.frame:IsVisible() then
        rematch.frame:Toggle(true)
    elseif settings.InteractOnMouseover==C.INTERACT_AUTOLOAD then
        local teams,index = rematch.savedTargets:GetTeams(npcID)

        if index and teams[index] then
            rematch.interact:LoadTeamID(teams[index])
        end
    end
end

function rematch.interact:PLAYER_SOFT_INTERACT_CHANGED(...)
    local npcID = rematch.targetInfo:GetUnitNpcID("softinteract")

    if not rematch.interact:ShouldInteract(npcID) then
        return
    end

    local currentTarget = rematch.targetInfo.currentTarget

    if currentTarget and rematch.savedTargets[currentTarget] then
        pendingInteract = settings.InteractOnSoftInteract

        return
    end

    lastInteract = npcID

    if settings.InteractOnSoftInteract==C.INTERACT_PROMPT then
        rematch.dialog:ShowDialog("PromptToLoadDialog",npcID)
    elseif settings.InteractOnSoftInteract==C.INTERACT_WINDOW and not rematch.frame:IsVisible() then
        rematch.frame:Toggle(true)
    elseif settings.InteractOnSoftInteract==C.INTERACT_AUTOLOAD then
        local teams,index = rematch.savedTargets:GetTeams(npcID)

        if index and teams[index] then
            rematch.interact:LoadTeamID(teams[index])
        end
    end
end
