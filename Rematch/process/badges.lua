local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.badges = {}
local badges = {}
rematch.events:Register(rematch.badges,"PLAYER_LOGIN",function(self)
    self:RegisterBadge("pets","leveling","Interface\\AddOns\\Rematch\\textures\\badges-borderless",{0.375,0.5,0.125,0.25},
        function(self,petID)
            return not self.forQueue and (not settings.HideLevelingBadges or rematch.petHerder:GetActionID()=="leveling") and rematch.petInfo:Fetch(petID).isLeveling
        end
    )

    self:RegisterBadge("pets","team","Interface\\AddOns\\Rematch\\textures\\badges-borderless",{0.5,0.625,0.125,0.25},
        function(self,petID)
            return not settings.HideTeamBadges and rematch.petInfo.inTeams
        end
    )

    self:RegisterBadge("pets","marker","Interface\\AddOns\\Rematch\\textures\\badges-borderless",
        function(self,petID)
            local marker = rematch.petInfo:Fetch(petID).marker

            if marker and marker>=1 and marker<=8 then
                return (marker-1)*0.125,marker*0.125,0.25,0.375
            end
        end,

        function(self,petID)
            local actionID = rematch.petHerder:GetActionID()

            return (not settings.HideMarkerBadges or (actionID and actionID:match("marker"))) and rematch.petInfo:Fetch(petID).marker
        end
    )

    self:RegisterBadge("pets","new","Interface\\AddOns\\Rematch\\textures\\badges-borderless",{0.625,0.75,0.75,0.875},
        function(self,petID)
            return rematch.petInfo:Fetch(petID).isStickied
        end
    )

    self:RegisterBadge("pets","cage","Interface\\AddOns\\Rematch\\textures\\badges-borderless",{0.875,1,0.75,0.875},
        function(self,petID)

            if rematch.petHerder:GetActionID()=="cage" then
                local petInfo = rematch.petInfo:Fetch(petID)

                return petInfo.isTradable and not petInfo.isInjured and not petInfo.isSlotted and (not petInfo.inTeams or rematch.dialog.Canvas.CheckButton:GetChecked())
            end
        end
    )

    self:RegisterBadge("groups","preferences","Interface\\AddOns\\Rematch\\textures\\badges-borderless",{0.75,0.875,0.125,0.25},
        function(self,groupID)

            if not settings.HidePreferenceBadges then
                local group = groupID and rematch.savedGroups[groupID]

                return group and group.preferences
            end
        end
    )

    self:RegisterBadge("teams","targets","Interface\\AddOns\\Rematch\\textures\\badges-borderless",{0.375,0.5,0.375,0.5},
        function(self,teamID)

            if not settings.HideTargetBadges then
                local team = teamID and rematch.savedTeams[teamID]

                return team and team.targets
            end
        end
    )

    self:RegisterBadge("teams","preferences","Interface\\AddOns\\Rematch\\textures\\badges-borderless",{0.75,0.875,0.125,0.25},
        function(self,teamID)

            if not settings.HidePreferenceBadges then
                local team = teamID and rematch.savedTeams[teamID]

                return team and team.preferences
            end
        end
    )

    self:RegisterBadge("targets","teams","Interface\\AddOns\\Rematch\\textures\\badges-borderless",{0.5,0.625,0.125,0.25},
        function(self,npcID)
            return not settings.HideTeamBadges and rematch.savedTargets[npcID]
        end
    )
end)

function rematch.badges:RegisterBadge(list,name,icon,coords,callback)
    assert(type(list)=="string" and list:len()>0,"Invalid list name: "..(list or "nil"))
    assert(type(name)=="string" and name:len()>0,"Invalid badge name: "..(name or "nil"))
    assert(type(callback)=="function","Invalid callback function for "..name.." badge")

    if not badges[list] then
        badges[list] = {}
    end

    rematch.badges:UnregisterBadge(list,name,true)
    tinsert(badges[list],{
        name = name,
        icon = icon or C.UNKNOWN_ICON,
        coords = coords,
        callback = callback
    })
end

function rematch.badges:UnregisterBadge(list,name,noUpdate)

    for i=#badges[list],1,-1 do
        if badges[list][i].name==name then
            tremove(badges[list],i)
        end
    end

    if not noUpdate and rematch.frame:IsVisible() then
        rematch.frame:Update()
    end
end

function rematch.badges:AddBadges(array,list,id,anchorPoint,relativeTo,relativePoint,xoff,yoff,xdir)
    rematch.badges:ClearBadges(array)
    local arrayIndex = 1
    local parent = array[1]:GetParent()
    local width = 0

    for _,info in ipairs(badges[list]) do
        if info.callback(parent,id) then
            if not array[arrayIndex] then
                array[arrayIndex] = parent:CreateTexture(nil,"ARTWORK")
                array[arrayIndex]:SetSize(C.BADGE_SIZE,C.BADGE_SIZE)
            end

            local badge = array[arrayIndex]
            badge:SetTexture(type(info.icon)=="function" and info.icon(parent,id) or info.icon)
            local x1,x2,y1,y2

            if type(info.coords)=="function" then
                x1,x2,y1,y2 = info.coords(parent,id)
            elseif type(info.coords)=="table" then
                x1,x2,y1,y2 = info.coords[1],info.coords[2],info.coords[3],info.coords[4]
            end

            if x1 and x2 and y1 and y2 then
                badge:SetTexCoord(x1,x2,y1,y2)
            else
                badge:SetTexCoord(0,1,0,1)
            end

            badge:ClearAllPoints()
            badge:SetPoint(anchorPoint,relativeTo,relativePoint,xoff,yoff)
            badge:Show()
            width = width + C.BADGE_SIZE + 1
            xoff = xoff + (C.BADGE_SIZE + 1)*xdir
            arrayIndex = arrayIndex + 1
        end
    end

    return width
end

function rematch.badges:ClearBadges(array)

    for _,badge in ipairs(array) do
        badge:Hide()
    end
end
