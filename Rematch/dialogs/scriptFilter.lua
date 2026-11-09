local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
rematch.scriptFilter = {}
local settings = rematch.settings

rematch.events:Register(rematch.scriptFilter,"PLAYER_LOGIN",function(self)
    self.petInfo = rematch.petInfo:Create() 
    self.altInfo = rematch.petInfo:Create() 

    if type(settings.ScriptFilters)~="table" then
        settings.ScriptFilters = {}
    end

	if #settings.ScriptFilters==0 then
        tinsert(settings.ScriptFilters,{L["Unnamed Pets"], L["-- Collected pets that still have their original name.\n\nreturn petInfo.isOwned and not petInfo.customName"]})
        tinsert(settings.ScriptFilters,{L["Partially Leveled"], L["-- Pets that have earned some xp in battle.\n\nreturn petInfo.xp and petInfo.xp>0"]})
        tinsert(settings.ScriptFilters,{L["Pets Without Rares"], L["-- Collected battle pets that have no rare version.\n\nif not rares then\n  rares = {}\n  for petID in AllPetIDs() do\n    if select(5,C_PetJournal.GetPetStats(petID))==4 then\n      rares[C_PetJournal.GetPetInfoByPetID(petID)]=true\n    end\n  end\nend\n\nif petInfo.canBattle and petInfo.isOwned and not rares[speciesID] then\n  return true\nend"]})
        tinsert(settings.ScriptFilters,{L["Polished Pet Charms"], L["-- Pets with Polished Pet Charms in their source.\n\nreturn (petInfo.sourceText or \"\"):match(\"item:163036\") and true"]})
        rematch.menus:UpdateScriptFilters()        
	end

    rematch.dialog:Register("ScriptFilterDialog",{
        title = L["Script Filter"],
        width = 320,
        cancel = CANCEL,
        accept = SAVE,
        other = L["Test"],
        stayOnOther = true,
        layouts = {
            Default={"Text","EditBox","MultiLineEditBox","SmallText"},
            Results={"Text","EditBox","MultiLineEditBox","SmallText","Feedback"},
        },
        refreshFunc = function(self,info,subject,firstRun)
            self.Text:SetText(L["New Script Filter"])
            self.EditBox:SetLabel(L["Script Name:"])
            self.SmallText:SetText(L["Script filters create custom filters with Lua code.\nSee /docs/scriptfilters.txt for more information."])
            if firstRun then
                self.EditBox:SetText(subject and settings.ScriptFilters[subject][1] or "")
                self.MultiLineEditBox:SetText(subject and settings.ScriptFilters[subject][2] or "")
                rematch.dialog.AcceptButton:SetEnabled(subject and true)
                rematch.dialog.OtherButton:SetEnabled(subject and true)
            end
        end,
        otherFunc = function(self,info,subject)
            self.Feedback:Set("success","Script ran without errors!")
            rematch.dialog:ChangeLayout("Results")
            rematch.filters:Set("Script","Code",self.MultiLineEditBox:GetText())
            rematch.petsPanel:Update()
            rematch.dialog.Canvas.MultiLineEditBox:SetFocus(true)
        end,
        changeFunc = function(self,info,subject)
            local hasCode = self.MultiLineEditBox:GetText():trim():len()>0
            rematch.dialog.AcceptButton:SetEnabled(hasCode and self.EditBox:GetText():trim():len()>0)
            rematch.dialog.OtherButton:SetEnabled(hasCode)
        end,
        acceptFunc = function(self,info,subject)
            if not subject then 
                tinsert(settings.ScriptFilters,{self.EditBox:GetText():trim(),self.MultiLineEditBox:GetText():trim()})
            elseif settings.ScriptFilters[subject] then 
                settings.ScriptFilters[subject][1] = self.EditBox:GetText():trim()
                settings.ScriptFilters[subject][2] = self.MultiLineEditBox:GetText():trim()
            end
            rematch.menus:UpdateScriptFilters()
            rematch.timer:Start(0,function()
                rematch.filters:Set("Script","Code",settings.ScriptFilters[subject][2])
                rematch.petsPanel:Update()
            end)
        end,
    })

    rematch.dialog:Register("DeleteScriptFilterDialog",{
        title = L["Delete Script Filter"],
        cancel = NO,
        accept = YES,
        layout = {"Text"},
        refreshFunc = function(self,info,subject)
            self.Text:SetText(format(L["\nAre you sure you want to delete the script filter named %s%s\124r?\n\n"],C.HEX_WHITE,settings.ScriptFilters[subject][1]))
        end,
        acceptFunc = function(self,info,subject)
            tremove(settings.ScriptFilters,subject)
            rematch.menus:UpdateScriptFilters()
        end,
    })

    rematch.dialog:Register("ScriptFilterErrorDialog",{
        title = L["Script Filter Error"],
        cancel = OKAY,
        layout = {"Text","Feedback"},
        refreshFunc = function(self,info,subject)
            self.Text:SetText(format(L["%sThe script filter just loaded has the following error and will not be used:"],C.HEX_WHITE))
            self.Feedback:Set("failure",subject)
        end,
    })

end)

local legacyVariables = { "petID", "speciesID", "customName", "level", "xp", "maxXp", "displayID",
	"isFavorite", "name", "icon", "petType", "creatureID", "sourceText", "description", "isWild",
	"canBattle", "abilityList", "levelList" }
local legacyNewVariables = {owned="isOwned", tradable="IsTradable", unique="isUnique", obtainable="isObtainable"}

function rematch.scriptFilter:SetupEnvironment()
    local code = rematch.filters:Get("Script","Code")
    self.environment = {
        print=print, table=table, string=string, format=format, pairs=pairs, ipairs=ipairs, select=select, tonumber=tonumber, tostring=tostring, random=random, type=type,
        C_PetJournal=C_PetJournal, C_PetBattles=C_PetBattles,
        petInfo=self.petInfo, altInfo=self.altInfo,
        AllSpeciesIDs=rematch.roster.AllSpecies, AllPetIDs=rematch.roster.AllOwnedPets, AllPets=rematch.roster.AllPets,
        AllAbilities=self.AllAbilities, 
        GetBreed=self.GetBreed, 
        GetSource=self.GetSource, 
        IsPetLeveling=self.IsPetLeveling, 
    }
    local ok,func = pcall(function() return assert(loadstring(code,"")) end)
    if ok then 
        self.scriptFunc = func
        setfenv(self.scriptFunc,self.environment)
        return true
    else 
        self:CleanupEnvironment() 
        self:HandleError(func) 
        return false
    end    
end

function rematch.scriptFilter:CleanupEnvironment()
    self.environment = nil
    self.scriptFunc = nil
end

function rematch.scriptFilter:HandleError(message)
    message = (message or ""):gsub("^.-string \"\"%]%:",L["line "]) 
    if rematch.dialog:GetOpenDialog()=="ScriptFilterDialog" then 
        rematch.dialog.Canvas.Feedback:Set("failure",message)
        rematch.dialog:ChangeLayout("Results")
    else 
        rematch.dialog:ShowDialog("ScriptFilterErrorDialog",message)
    end
    rematch.filters:Clear("Script")
    rematch.petsPanel:Update()

end

function rematch.scriptFilter:AllAbilities()
    local i = 0
    local petInfo = rematch.petInfo:Fetch(self)
    return function()
        i = i + 1
        if i <= #petInfo.abilityList then
            return petInfo.abilityList[i],petInfo.levelList[i]
        end
    end
end
function rematch.scriptFilter:GetBreed()
    return rematch.petInfo:Fetch(self).breedID
end
function rematch.scriptFilter:GetSource()
    return rematch.petInfo:Fetch(self).sourceID
end
function rematch.scriptFilter:IsPetLeveling()
    return rematch.petInfo:Fetch(self).isLeveling
end

function rematch.scriptFilter:Evaluate(petInfo)
    local env = self.environment
    if not env then 
        return true
    end
    for _,var in ipairs(legacyVariables) do
        env[var] = petInfo[var]
    end
    for oldVar,newVar in pairs(legacyNewVariables) do
        env[oldVar] = petInfo[newVar]
    end
    self.petInfo:Fetch(petInfo.petID)
    if self.scriptFunc then
        local ok,value = pcall(self.scriptFunc)
        if ok then 
            return value
        else 
            self:HandleError(value)
            return true
        end
    end
end
