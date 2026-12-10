local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.cardManager = {}
local cardInfo = {}
local anchorExceptions = {}

function rematch.cardManager:Register(cardname,frame,def)
    assert(type(cardname)=="string" and cardname:len()>0,"Invalid card cardname: '"..(cardname or "nil"))
    assert(not cardInfo[frame],"Frame for card "..cardname.." already registered.")
    assert(type(def.update)=="function","Attempt to register a cardManager without an update function.")

    for _,info in pairs(cardInfo) do
        assert(info.cardname~=cardname,"Card cardname "..cardname.." already registered.")
    end

    cardInfo[frame] = {
        cardname = cardname,
        update = def.update,
        lockUpdate = def.lockUpdate,
        pinUpdate = def.pinUpdate,
        shouldShow = def.shouldShow,
        noAnchor = def.noAnchor,
        noHide = def.noHide,
        noEscape = def.noEscape,
        clickableElements = {},
        savedvarCanPin = cardname.."CanPin",
        savedvarIsPinned = cardname.."IsPinned",
        savedvarXPos = cardname.."XPos",
        savedvarYPos = cardname.."YPos",
        savedvarItemRefXPos = cardname.."ItemRefXPos",
        savedvarItemRefYPos = cardname.."ItemRefYPos",
        timer = function()

            if cardInfo[frame].enteredSubject then
                frame:Show()
                def.update(frame,cardInfo[frame].enteredSubject)
                rematch.cardManager:UnlockCard(frame)
                rematch.cardManager:AnchorCard(frame)
            end
        end
    }
    frame.escButton = CreateFrame("Button",nil,frame)
    frame.escButton:SetScript("OnKeyDown",function(self,key) rematch.cardManager.OnKeyDown(self,self:GetParent(),key) end)
    rematch.cardManager:AddClickableElements(cardInfo[frame].clickableElements,frame)
    rematch.cardManager:UnlockCard(frame,true)
    frame:HookScript("OnHide",function(self)
        cardInfo[self].itemRefMode = nil
    end)
end

function rematch.cardManager:AddClickableElements(clickableElements,frame)

    if frame:IsMouseEnabled() then
        tinsert(clickableElements,frame)
    end

    for _,child in pairs({frame:GetChildren()}) do
        rematch.cardManager:AddClickableElements(clickableElements,child)
    end
end

function rematch.cardManager:AddClickableElementToCard(frame,element)
    local clickableElements = cardInfo[frame] and cardInfo[frame].clickableElements

    if clickableElements and element then
        tinsert(clickableElements,element)
    end
end

function rematch.cardManager:OnEnter(frame,relativeTo,subject)
    local behavior = settings.CardBehavior
    local info = cardInfo[frame]

    if not info or (info.shouldShow and not info.shouldShow(self,subject)) then
        return
    end

    info.enteredRelativeTo = relativeTo
    info.enteredSubject = subject

    if rematch.utils:GetUIJustChanged() then
        return
    end

    local frameNotLocked = not (frame:IsVisible() and info.locked)

    if behavior==C.MOUSE_SPEED_SLOW and frameNotLocked then
        rematch.timer:Start(C.CARD_MANAGER_DELAY_SLOW,info.timer)
    elseif behavior==C.MOUSE_SPEED_NORMAL and frameNotLocked then
        rematch.timer:Start(C.CARD_MANAGER_DELAY_NORMAL,info.timer)
    elseif behavior==C.MOUSE_SPEED_FAST and frameNotLocked then
        frame:Show()
        info.update(frame,info.enteredSubject)
        rematch.cardManager:UnlockCard(frame)
        rematch.cardManager:AnchorCard(frame)
    end
end

function rematch.cardManager:OnLeave(frame)
    local behavior = settings.CardBehavior
    local info = cardInfo[frame]

    if not info then
        return
    end

    info.enteredRelativeTo = nil
    info.enteredSubject = nil

    if behavior==C.MOUSE_SPEED_NORMAL or behavior==C.MOUSE_SPEED_SLOW then
        if not frame:IsVisible() and rematch.timer:IsRunning(info.timer) then
            rematch.timer:Stop(info.timer)
        elseif frame:IsVisible() and not info.locked then
            frame:Hide()
        end
    elseif behavior==C.MOUSE_SPEED_FAST then
        if frame:IsVisible() and not info.locked then
            frame:Hide()
        end
    end
end

function rematch.cardManager:OnClick(frame,relativeTo,subject)
    local behavior = settings.CardBehavior
    local info = cardInfo[frame]
    local isVisible = frame:IsVisible()

    if frame==rematch.petCard and rematch.utils:HandleSpecialPetClicks(subject) then
        return
    end

    if not info or (info.shouldShow and not info.shouldShow(frame,subject)) then
        return
    end

    if isVisible and info.lockedSubject==subject and info.itemRefMode then
        frame:Hide()

        return
    end

    if behavior==C.MOUSE_SPEED_NORMAL or behavior==C.MOUSE_SPEED_SLOW or behavior==C.MOUSE_SPEED_FAST then
        if not isVisible then
            if rematch.timer:IsRunning(info.timer) then
                rematch.timer:Stop(info.timer)
            end

            info.lockedRelativeTo = relativeTo
            info.lockedSubject = subject
            frame:Show()
            info.update(frame,subject)
            rematch.cardManager:LockCard(frame)
            rematch.cardManager:AnchorCard(frame)
        elseif isVisible and info.locked and (not info.lockedSubject or info.lockedSubject==subject) then
            info.update(frame,subject)
            rematch.cardManager:UnlockCard(frame)

            return
        elseif isVisible and info.locked and (subject~=info.lockedSubject) then
            info.lockedRelativeTo = relativeTo
            info.lockedSubject = subject
            info.update(frame,subject)
            rematch.cardManager:AnchorCard(frame)

            if info.lockUpdate then
                info.lockUpdate(frame)
            end
        elseif isVisible and not info.locked then
            rematch.cardManager:LockCard(frame)
        elseif isVisible and info.locked then
            rematch.cardManager:UnlockCard(frame)
        end
    end

    if behavior==C.MOUSE_SPEED_CLICK then
        if isVisible and (not info.lockedSubject or subject==info.lockedSubject) then
            frame:Hide()
        elseif isVisible and subject~=info.lockedSubject then
            info.lockedRelativeTo = relativeTo
            info.lockedSubject = subject
            info.update(frame,subject)
            rematch.cardManager:AnchorCard(frame)

            if info.lockUpdate then
                info.lockUpdate(frame)
            end
        elseif not isVisible then
            info.lockedRelativeTo = relativeTo
            info.lockedSubject = subject
            frame:Show()
            info.update(frame,subject)
            rematch.cardManager:LockCard(frame)
            rematch.cardManager:AnchorCard(frame)
        end
    end
end

function rematch.cardManager:OnKeyDown(frame,key)
    local info = cardInfo[frame]

    if info.locked and key==GetBindingKey("TOGGLEGAMEMENU") and not rematch.utils:Evaluate(info.noEscape,self,info.lockedSubject) then
        frame:Hide()
        self:SetPropagateKeyboardInput(false)
    else
        self:SetPropagateKeyboardInput(true)
    end
end

function rematch.cardManager:OnMouseDown()
    self:StartMoving()
end

function rematch.cardManager:OnMouseUp()
    local info = cardInfo[self]
    self:StopMovingOrSizing()

    if (info.pinUpdate and settings[info.savedvarCanPin]) or info.itemRefMode then
        local xpos,ypos = self:GetCenter()
        self:ClearAllPoints()
        self:SetPoint("CENTER",UIParent,"BOTTOMLEFT",xpos,ypos)

        if info.itemRefMode then
            settings[info.savedvarItemRefXPos] = xpos
            settings[info.savedvarItemRefYPos] = ypos
        else
            settings[info.savedvarXPos] = xpos
            settings[info.savedvarYPos] = ypos
            settings[info.savedvarIsPinned] = true
            info.pinUpdate(self)
        end
    end
end

function rematch.cardManager:LockCard(frame,force)
    local info = cardInfo[frame]

    if not info.locked or force then
        frame:SetAlpha(1)
        info.lockedRelativeTo = info.enteredRelativeTo
        info.lockedSubject = info.enteredSubject
        info.locked = true

        for _,element in ipairs(cardInfo[frame].clickableElements) do
            element:EnableMouse(true)
        end

        if info.lockUpdate then
            info.lockUpdate(frame)
        end
    end
end

function rematch.cardManager:UnlockCard(frame,force)
    local info = cardInfo[frame]

    if info.locked or force then
        frame:SetAlpha(0)
        info.lockedRelativeTo = nil
        info.lockedSubject = nil
        info.locked = false

        for _,element in ipairs(cardInfo[frame].clickableElements) do
            element:EnableMouse(false)
        end

        if info.lockUpdate then
            info.lockUpdate(frame)
        end
    end
end

function rematch.cardManager:Unpin(frame)
    local info = cardInfo[frame]
    settings[info.savedvarIsPinned] = false
    self:AnchorCard(frame)

    if info.pinUpdate then
        info.pinUpdate(frame)
    end
end

function rematch.cardManager:IsCardLocked(frame)
    return cardInfo[frame].locked
end

function rematch.cardManager:IsCardPinned(frame)
    local info = cardInfo[frame]

    return info.pinUpdate and settings[info.savedvarCanPin] and settings[info.savedvarIsPinned] and not info.itemRefMode
end

function rematch.cardManager:GetRelativeTo(frame)
    local info = cardInfo[frame]

    return info.enteredRelativeTo
end

function rematch.cardManager:SetItemRefMode(frame)
    cardInfo[frame].itemRefMode = true
end

function rematch.cardManager:AddAnchorException(frame,relativeTo,...)

    if cardInfo[frame] then
        if not anchorExceptions[frame] then
            anchorExceptions[frame] = {}
        end

        anchorExceptions[frame][relativeTo] = {...}
    end
end

function rematch.cardManager:AnchorCard(frame)
    local info = cardInfo[frame]

    if info.noAnchor then
        return
    end

    frame:ClearAllPoints()

    if info.itemRefMode then
        local x,y = settings[info.savedvarItemRefXPos],settings[info.savedvarItemRefYPos]
        frame:SetPoint("CENTER",UIParent,(x and y) and "BOTTOMLEFT" or "CENTER",x or 0,y or 0)
    elseif rematch.cardManager:IsCardPinned(frame) and settings[info.savedvarXPos] and settings[info.savedvarYPos] then
        frame:SetPoint("CENTER",UIParent,"BOTTOMLEFT",settings[info.savedvarXPos],settings[info.savedvarYPos])
    else
        if not info.enteredRelativeTo then
        end

        local relativeTo = info.locked and info.lockedRelativeTo or info.enteredRelativeTo

        if relativeTo and anchorExceptions[frame] and anchorExceptions[frame][relativeTo] then
            frame:SetPoint(unpack(anchorExceptions[frame][relativeTo]))
        elseif relativeTo then
            local corner,opposite = rematch.utils:GetCorner(rematch.utils:GetFrameForReference(relativeTo),UIParent)
            frame:SetPoint(corner,relativeTo,opposite,0,(corner=="TOPLEFT" or corner=="TOPRIGHT") and 24 or 0)
        else
            frame:SetPoint("CENTER")
        end
    end
end

function rematch.cardManager:HideCard(frame)
    local info = cardInfo[frame]

    if info.timer and rematch.timer:IsRunning(info.timer) then
        rematch.timer:Stop(info.timer)
    end

    frame:Hide()
end

function rematch.cardManager:HideAllCards()

    for frame,info in pairs(cardInfo) do
        if not rematch.utils:Evaluate(info.noHide,self,info.lockedSubject) then
            rematch.cardManager:HideCard(frame)
        end
    end
end

function rematch.cardManager:ShowCard(frame,subject)
    local info = cardInfo[frame]
    rematch.cardManager:HideCard(frame)
    info.lockedSubject = subject
    rematch.cardManager:OnClick(frame,rematch.frame,subject)
end
