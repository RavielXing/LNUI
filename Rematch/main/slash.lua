local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
SLASH_REMATCH1 = "/rematch"

SlashCmdList["REMATCH"] = function(msg)
    msg = (msg or ""):trim():lower()

    if msg=="" then
        rematch.frame:Toggle()

        return
    end

    if msg=="refresh" then
        --lnui 手动重建宠物列表，并输出手册与 Rematch 实际取到的数量，方便排查列表空白
        rematch.roster:Update()
        rematch.petsPanel:Update()
        rematch.utils:Write(format("Rematch: 手册 %d 只 / 列表 %d 只", C_PetJournal.GetNumPets(), rematch.roster:GetNumPets()))

        return
    end

    if rematch.loadTeam:LoadTeamByName(msg) then
        return
    end

    if msg=="reset everything" then
        rematch.dialog:Register("ResetEverything",{
            title = L["Reset Everything"],
            accept = YES,
            cancel = NO,
            prompt = L["Reset everything?"],
            layout = {"Icon","Text","Feedback"},
            refreshFunc = function(self,info,subject,firstRun)
                self.Icon:SetTexture("Interface\\ICONS\\Ability_Creature_Cursed_02")
                self.Icon:SetTexCoord(0.075,0.925,0.075,0.925)
                self.Text:SetText(L["This will wipe all settings, teams, queue, etc (absolutely everything), and then reload the UI to start Rematch from scratch."])
                self.Feedback:Set("warning",L["Warning: This cannot be undone!"])
            end,

            acceptFunc = function(self,info,subject)
                wipe(Rematch5Settings)
                wipe(Rematch5SavedTeams)
                wipe(Rematch5SavedGroups)
                wipe(Rematch5SavedTargets)
                ReloadUI()
            end
        })
        rematch.dialog:ShowDialog("ResetEverything")

        return
    end

    if msg=="delete all teams" then
        rematch.dialog:Register("DeleteAllTeams",{
            title = L["Delete All Teams"],
            accept = YES,
            cancel = NO,
            prompt = L["Delete all teams?"],
            layout = {"Icon","Text","Feedback"},
            refreshFunc = function(self,info,subject,firstRun)
                self.Icon:SetTexture("Interface\\ICONS\\Ability_Creature_Cursed_02")
                self.Icon:SetTexCoord(0.075,0.925,0.075,0.925)
                self.Text:SetText(format(L["This will wipe all teams and groups.\n\nAre you sure you want to %sDELETE\124r all teams and groups permanently?"],C.HEX_WHITE))
                self.Feedback:Set("warning",L["Warning: This cannot be undone!"])
            end,

            acceptFunc = function(self,info,subject)
                rematch.savedTeams:Wipe()
                rematch.savedGroups:Wipe()
            end,
        })
        rematch.dialog:ShowDialog("DeleteAllTeams")

        return
    end

    if msg=="targetdata" then
        if not C_PetBattles.IsInBattle() or not rematch.targetInfo.recentTarget then
            rematch.utils:Write(L["Usage: Target an npc to create data for, enter a pet battle, and once in battle with opponent pets displayed, enter:\n\124cffffffff/rematch targetdata"])

            return
        end

        local npcID = rematch.targetInfo.recentTarget
        local npcName = rematch.targetInfo:GetNpcName(npcID)
        local mapID = C_Map.GetBestMapForUnit("player")
        local mapName = C_Map.GetMapInfo(mapID).name
        local result = format("{%d,%d,%d,0,nil,",mapID,npcID,mapID)
        local numPets = C_PetBattles.GetNumPets(Enum.BattlePetOwner.Enemy)

        for i=1,numPets do
            local petInfo = rematch.petInfo:Fetch("battle:2:"..i)
            local speed = petInfo.speed

            if speed and petInfo.petType==3 then
                speed = speed/1.5
            end

            if petInfo.speciesID then
                result=result..format("\"battlepet:%d:%d:%d:%d:%d:%d\"%s",petInfo.speciesID,petInfo.level,petInfo.rarity and petInfo.rarity-1 or 0,petInfo.health,petInfo.power,speed or 0,i<numPets and "," or "")
            end
        end

        result=result..format("}, -- %s, %s",mapName,npcName)
        if TinyPad then
            TinyPad.Insert(result)
        else
            rematch.utils:Write(result)
        end

        return
    end

    if msg=="import options" then
        rematch.dialog:ShowDialog("ImportOptions")

        return
    end

    rematch.utils:Write(format(L["The team named \"%s\" can't be found."],msg))
end
