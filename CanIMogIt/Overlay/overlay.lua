local resetDelay = .3

function CIMI_CheckOverlayIconEnabled()
    if not CanIMogItOptions["showItemIconOverlay"] then
        return false
    end
    return true
end

function CIMI_SetIcon(frame, updateIconFunc, text, unmodifiedText)
    frame.text = tostring(text)
    frame.unmodifiedText = tostring(unmodifiedText)
    if text == nil then
        frame.CIMIIconTexture:SetShown(false)
        frame:SetScript("OnUpdate", updateIconFunc and CIMIOnUpdateFuncMaker(updateIconFunc) or nil);
    elseif text == "" then
        frame.CIMIIconTexture:SetShown(false)
        frame:SetScript("OnUpdate", nil);
    else
        frame.CIMIIconTexture:SetShown(true)
        local icon = CanIMogIt.tooltipOverlayIcons[unmodifiedText]
        frame.CIMIIconTexture:SetTexture(icon, false)
        frame:SetScript("OnUpdate", nil);
    end
    frame.shown = frame.CIMIIconTexture:IsShown()
end

local ICON_MIN_SIZE = 5
local ICON_SIZE = 13
local ICON_MAX_SIZE = 33

local unknownFrameCounter = 1

function CIMI_AddToFrame(parentFrame, updateIconFunc, frameSuffix, overrideIconLocation)
    if parentFrame and not parentFrame.CanIMogItOverlay then
        if parentFrame.GetName then
            frameSuffix = frameSuffix or tostring(parentFrame:GetName())
        elseif parentFrame.GetID then
            frameSuffix = frameSuffix or tostring(parentFrame:GetID())
        end
        if frameSuffix == nil or frameSuffix == "nil" then
            frameSuffix = "Unknown" .. unknownFrameCounter
            unknownFrameCounter = unknownFrameCounter + 1
        end
        local frame = CreateFrame("Frame", "CIMIOverlayFrame_"..frameSuffix, parentFrame)
        parentFrame.CanIMogItOverlay = frame
        frame:SetAllPoints()

        frame.CIMIIconTexture = frame:CreateTexture("CIMITextureFrame", "OVERLAY")
        frame.CIMIIconTexture:SetWidth(ICON_SIZE)
        frame.CIMIIconTexture:SetHeight(ICON_SIZE)
        local iconLocation = overrideIconLocation or (CanIMogItOptions and CanIMogItOptions["iconLocation"]) or "TOPLEFT"
        frame.CIMIIconTexture:SetPoint(unpack(CanIMogIt.ICON_LOCATIONS[iconLocation]))
        frame.timeSinceCIMIIconCheck = 0
        frame:SetScript("OnUpdate", updateIconFunc and CIMIOnUpdateFuncMaker(updateIconFunc) or nil)
        return frame
    end
end

function CIMIOnUpdateFuncMaker(func)
    function CIMIOnUpdate(self, elapsed)
        self.timeSinceCIMIIconCheck = self.timeSinceCIMIIconCheck + elapsed
        if self.timeSinceCIMIIconCheck >= resetDelay then
            self.timeSinceCIMIIconCheck = 0
            func(self)
        end
    end
    return CIMIOnUpdate
end

local function HookItemOverlay(event)
    if event ~= "PLAYER_LOGIN" then return end
end

CanIMogIt.eventFrame:AddSmartEvent(HookItemOverlay, {"PLAYER_LOGIN"})

CanIMogIt.eventFrame.itemOverlayEventFunctions = {}

function CanIMogIt.eventFrame:ItemOverlayEvents(event, ...)
    if not CanIMogIt.Events[event] then return end
    for i, func in ipairs(CanIMogIt.eventFrame.itemOverlayEventFunctions) do
        func(event, ...)
    end
end

function CanIMogIt.eventFrame:AddOverlayEventFunction(func)
    table.insert(CanIMogIt.eventFrame.itemOverlayEventFunctions, func)
end

local timers = {}
local refreshDelay = 0.1

function CanIMogIt.FrameShouldUpdate(timerName, elapsed)
    if type(elapsed) ~= "number" then
        elapsed = refreshDelay
    end
    if timers[timerName] == nil then
        timers[timerName] = 0
    end

    timers[timerName] = timers[timerName] + elapsed
    if timers[timerName] < refreshDelay then return end
    timers[timerName] = 0
    return true
end
