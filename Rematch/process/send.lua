local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.send = {}

local incomingTeam 
local outgoingTeam 
local outgoingRecipient 
local outgoingChannel 

rematch.events:Register(rematch.send,"PLAYER_LOGIN",function(self)

	C_ChatInfo.RegisterAddonMessagePrefix("Rematch")
    rematch.events:Register(rematch.send,"CHAT_MSG_ADDON",rematch.send.CHAT_MSG_ADDON)
    rematch.events:Register(rematch.send,"BN_CHAT_MSG_ADDON",rematch.send.CHAT_MSG_ADDON)

    rematch.dialog:Register("SendTeam",{
        title = L["Send Team"],
        accept = L["Send"],
        cancel = CANCEL,
        layout = {"Text","Spacer","TeamWithAbilities","IncludeCheckButtons","Help","EditBox","Feedback"},
        stayOnAccept = true,
        refreshFunc = function(self,info,subject,firstRun)
            if firstRun then
                self.Text:SetText(rematch.utils:GetFormattedTeamName(subject.teamID))
                self.TeamWithAbilities:FillFromTeamID(subject.teamID)
                self.IncludeCheckButtons:Update(subject.teamID)
                self.Help:SetText(L["Enter the name of an online Rematch user:"])
                self.EditBox:SetLabel(L["Send To:"])
                self.EditBox:SetText("")
                self.EditBox:SetEnabled(true)
                self.Feedback:Hide()
                rematch.dialog.AcceptButton:Disable()
            end
        end,
        cancelFunc = function(self,info,subject)
            rematch.send:StopSend()
        end,
        changeFunc = function(self,info,subject)
            local name = self.EditBox:GetText():trim()
            rematch.dialog.AcceptButton:SetEnabled(name:len()>0)
            settings.ExportIncludePreferences = self.IncludeCheckButtons.IncludePreferences:GetChecked()
            settings.ExportIncludeNotes = self.IncludeCheckButtons.IncludeNotes:GetChecked()
        end,
        acceptFunc = function(self,info,subject)
            outgoingChannel = nil
            outgoingRecipient = nil
            self.Feedback:Show()
            self.Feedback:Set("mail",L["Sending, please wait..."])
            local name = self.EditBox:GetText():trim()
            local bnetID = BNet_GetBNetIDAccount(name)
            if bnetID then
                local bnetInfo = C_BattleNet.GetAccountInfoByID(bnetID)
                if bnetInfo then
                    local bnetAccount = bnetInfo.gameAccountInfo.gameAccountID
                    local client = bnetInfo.gameAccountInfo.clientProgram
                    if bnetAccount and client=="WoW" then
                        outgoingChannel = "bnet"
                        outgoingRecipient = bnetAccount
                    end
                end
            end
            if not outgoingRecipient then
                outgoingChannel = "whisper"
                outgoingRecipient = name
            end
            outgoingTeam = rematch.teamStrings:SplitTeamStrings(subject.teamID)
            rematch.send:SendTeam()
         end
    })

    rematch.dialog:Register("ReceiveTeam",{
        title = L["Incoming Rematch Team"],
        accept = SAVE,
        cancel = CANCEL,
        other = L["Load"],
        layouts = {
            Default = {"Text","Spacer","Text2","TeamWithAbilities","CheckButton","GroupSelect"},
            SingleTeamConflict = {"Text","Spacer","Text2","TeamWithAbilities","CheckButton","GroupSelect","Feedback","ConflictRadios"},
            GroupPick = {"GroupPicker"}
        },
        conditions = {
            CheckButton = function(self,info,subject) 
                return rematch.breedInfo:GetBreedSource() and true or false
            end,
        },        
        refreshFunc = function(self,info,subject,firstRun)
            if firstRun then
                local senderName = subject.sender
                if type(senderName)=="number" then
                    local bnetInfo = C_BattleNet.GetGameAccountInfoByID(subject.sender)
                    senderName = bnetInfo and bnetInfo.characterName or L["Someone"]
                end
                self.Text:SetText(format(L["%s%s has sent you a team!"],C.HEX_BLUE,senderName))
                rematch.teamStrings:SidelineTeamString(subject.import,settings.LastSelectedGroup)
                self.Text2:SetText(C.HEX_WHITE..(rematch.savedTeams.sideline.name or ""))
                self.CheckButton:SetText(L["Prioritize Breed For Imports"])
                self.CheckButton.Check.tooltipBody = L["When importing teams, prefer pets that match the breed even if higher levels of other breeds are available."]                
                self.CheckButton:SetChecked(settings.PrioritizeBreedOnImport)
                rematch.dialog.OtherButton.tooltipTitle = L["Only Load This Team"]
                rematch.dialog.OtherButton.tooltipBody = L["This will only load the team and not save it.\n\nThis is for importing teams you intend to use just once. You can still save the team afterwards if you want to keep it."]
                self.TeamWithAbilities:FillFromTeamID("sideline")

                if not settings.ImportRememberOverride then
                    settings.ImportConflictOverwrite = false
                end
                self.ConflictRadios:Update()

                local numGroups,numTeams,numConflicts,numBad = rematch.teamStrings:AnalyzeImport(subject.import)                
                if numConflicts > 0 then
                    self.GroupPicker:SetReturn("SingleTeamConflict")
                    self.Feedback:Set("warning",L["This team has the same name as an existing team"])
                    rematch.dialog:ChangeLayout("SingleTeamConflict")                    
                else
                    self.GroupPicker:SetReturn("Default")
                end
            end
            self.GroupSelect:Fill(rematch.savedTeams.sideline.groupID)
        end,
        changeFunc = function(self,info,subject)
            settings.PrioritizeBreedOnImport = self.CheckButton:GetChecked()
            rematch.teamStrings:SidelineTeamString(subject.import,settings.LastSelectedGroup)
            self.TeamWithAbilities:FillFromTeamID("sideline")
        end,
        acceptFunc = function(self,info,subject)
            rematch.teamStrings:Import(subject.import)
        end,
        otherFunc = function(self,info,subject)
            rematch.teamStrings:LoadOnly(subject.import)
        end
    })

end)

function rematch.send:SendMessage(recipient,message)
    if type(recipient)=="number" then 
        BNSendGameData(recipient,"Rematch",message)
    elseif type(recipient)=="string" then 
        C_ChatInfo.SendAddonMessage("Rematch",message,"WHISPER",recipient)
    end
end

function rematch.send:SendTeam()
    if outgoingRecipient and outgoingChannel and type(outgoingTeam)=="table" and #outgoingTeam>0 then
        rematch.timer:Start(C.SEND_TIMEOUT,rematch.send.Timeout)
        if rematch.dialog:GetOpenDialog()~="SendTeam" then
            return 
        end
        rematch.send:SendMessage(outgoingRecipient,outgoingTeam[1])
        tremove(outgoingTeam,1)
    end
end

function rematch.send:Timeout()
    if rematch.dialog:GetOpenDialog()=="SendTeam" then
        rematch.dialog.Canvas.Feedback:Set("failure",L["No response. This player is not online or doesn't have Rematch enabled."])
    end
end

function rematch.send:StopSend()
    rematch.timer:Stop(rematch.send.Timeout)
    outgoingTeam = nil
    outgoingRecipient = nil
    outgoingChannel = nil
end

function rematch.send:CHAT_MSG_ADDON(prefix,message,_,sender)
    if prefix~="Rematch" then
        return
    end
    local isSending = rematch.dialog:GetOpenDialog()=="SendTeam"

    if isSending and message~="ack" then
        rematch.send:StopSend() 
    end

    if isSending and message=="ack" then 
        rematch.send:SendTeam()
    elseif isSending and message=="ok" then 
        rematch.dialog.Canvas.Feedback:Set("success",L["Team successfully sent!"])
    elseif isSending and message=="busy" then 
        rematch.dialog.Canvas.Feedback:Set("failure",L["They're busy. Try again later."])
    elseif isSending and message=="combat" then 
        rematch.dialog.Canvas.Feedback:Set("failure",L["They're in combat. Try again later."])
    elseif isSending and message=="block" then 
        rematch.dialog.Canvas.Feedback:Set("failure",L["They have team sharing disabled."])
    elseif isSending and message=="error" then 
        rematch.dialog.Canvas.Feedback:Set("failure",L["There was an error. Try again later."])
    
    
    elseif not isSending and settings.DisableShare then
        rematch.send:SendMessage(sender,"block")
    elseif not isSending and InCombatLockdown() then
        rematch.send:SendMessage(sender,"combat")
    elseif rematch.dialog:GetOpenDialog() then
        rematch.send:SendMessage(sender,"busy")
    elseif not isSending then

        if not message:match("^\002") then
            incomingTeam = message:gsub("\003","")
        elseif not incomingTeam then 
            rematch.send:SendMessage(sender,"error") 
            return
        else 
            incomingTeam = incomingTeam..message:gsub("\002",""):gsub("\003","")
        end

        if message:match("\003$") then 
            rematch.send:SendMessage(sender,"ack")
            return
        else 
            local numGroups,numTeams,numConflicts,numBad = rematch.teamStrings:AnalyzeImport(incomingTeam)
            if numTeams==0 or numBad~=0 then 
                rematch.send:SendMessage(sender,"error")
                return
            else 
                rematch.send:SendMessage(sender,"ok")
                rematch.teamStrings:SidelineTeamString(incomingTeam,settings.LastSelectedGroup)
                rematch.dialog:ShowDialog("ReceiveTeam",{sender=sender,import=incomingTeam})
            end
        end
    end
end
