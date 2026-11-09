local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
rematch.textureDrag = {}


local isDragging 
local dragSource 

rematch.events:Register(rematch.textureDrag,"PLAYER_LOGIN",function(self)
    self.eventFrame = CreateFrame("Frame",nil,rematch.frame)
    self.eventFrame:SetScript("OnShow",function() self:Start() end)
    self.eventFrame:SetScript("OnHide",function() self:Stop() end)
end)

function rematch.textureDrag:Start()
    rematch.events:Register(self,"GLOBAL_MOUSE_DOWN",self.GLOBAL_MOUSE_DOWN)
    rematch.events:Register(self,"GLOBAL_MOUSE_UP",self.GLOBAL_MOUSE_UP)
end

function rematch.textureDrag:Stop()
    rematch.events:Unregister(self,"GLOBAL_MOUSE_DOWN")
    rematch.events:Unregister(self,"GLOBAL_MOUSE_UP")
    isDragging = nil
    dragSource = nil
end

function rematch.textureDrag:GLOBAL_MOUSE_DOWN(button)
    if button=="LeftButton" and not GetCursorInfo() then
        local focus = GetMouseFoci()[1]
        if focus and not focus:IsForbidden() and focus:GetObjectType()=="Texture" and focus.draggable then
            isDragging = true
            dragSource = focus
        end
    end
end

function rematch.textureDrag:GLOBAL_MOUSE_UP()
    if self:IsDragging() and GetCursorInfo() then 
        local focus = GetMouseFoci()[1]
        if focus then
            if focus:GetObjectType()=="Texture" then
                focus = focus:GetParent() 
            end
            local onReceive = focus:GetScript("OnReceiveDrag")
            if onReceive then
                onReceive(focus)
            end
        end
    end
    isDragging = nil
    dragSource = nil
end

function rematch.textureDrag:IsDragging()
    return isDragging and dragSource~=GetMouseFoci()[1]
end
