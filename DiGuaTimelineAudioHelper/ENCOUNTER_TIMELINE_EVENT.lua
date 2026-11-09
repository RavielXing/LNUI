
local addonName, addonTable = ...

local eventCounter = 0
local windowStartTime = 0
local triggerOccurrences = 0
local lastEncounterID = 0
local totalEventCount = 0          
local startTriggerScheduled = false 
local openScheduled = false         

local frame = CreateFrame("Frame")
frame:RegisterEvent("ENCOUNTER_TIMELINE_EVENT_ADDED")

local function OpenJuDuWeiSuo()
    openScheduled = false

    if not (addonTable.GetEncounterID and addonTable.GetEncounterID() == 3457) then
        return
    end

    addonTable.JuDuWeiSuo = true
    addonTable.JuDuWeiSuoCounter = 0
    C_Timer.After(13, function()
        addonTable.JuDuWeiSuo = false
    end)
end

frame:SetScript("OnEvent", function(self, event)

    local encID = addonTable.GetEncounterID and addonTable.GetEncounterID()

    if encID ~= lastEncounterID then
        eventCounter = 0
        windowStartTime = 0
        triggerOccurrences = 0
        totalEventCount = 0
        startTriggerScheduled = false
        openScheduled = false
        lastEncounterID = encID
    end

    local now = GetTime()

    if encID == 3457 then
        totalEventCount = totalEventCount + 1

        if not startTriggerScheduled then
            startTriggerScheduled = true
            local startTime = addonTable.GetStartTime and addonTable.GetStartTime() or 0
            local base = (startTime > 0) and startTime or now 
            local delay = math.max(0, 13 - (now - base))
            C_Timer.After(delay, OpenJuDuWeiSuo)
        end

        if totalEventCount % 5 == 0 and not openScheduled then
            openScheduled = true
            C_Timer.After(21, OpenJuDuWeiSuo)
        end

        if (now - windowStartTime) > 0.2 then
            windowStartTime = now
            eventCounter = 1
        else
            eventCounter = eventCounter + 1
        end

        if eventCounter == 5 then
            triggerOccurrences = triggerOccurrences + 1

            if triggerOccurrences > 1 then
                PlaySoundFile(addonTable.GetMediaPath() .. "DuoKaiChongFeng.ogg", DiGuaTimelineAudioHelper.audioChannel)
                C_Timer.After(4.6, function() 
                    PlaySoundFile(addonTable.GetMediaPath() .. "DuoKaiTouQian.ogg", DiGuaTimelineAudioHelper.audioChannel)
                end)
            end

            eventCounter = 0
            windowStartTime = 0
        end
        return
    end


    if encID == 3456 then
        if (now - windowStartTime) > 0.5 then
            windowStartTime = now
            eventCounter = 1
        else
            eventCounter = eventCounter + 1
        end


        if eventCounter == 3 then
            triggerOccurrences = triggerOccurrences + 1
            local triggerID = triggerOccurrences


            C_Timer.After(26, function()
                if addonTable.GetEncounterID and addonTable.GetEncounterID() == 3456 then
                    PlaySoundFile(addonTable.GetMediaPath() .. "ZhuYiDuoQuan.ogg", DiGuaTimelineAudioHelper.audioChannel)
                else
                end
            end)

            eventCounter = 0
            windowStartTime = 0
        end
        return
    end





    if encID == 3201 then
        if (now - windowStartTime) > 1 then
            windowStartTime = now
            eventCounter = 1
        else
            eventCounter = eventCounter + 1
        end

        if eventCounter == 5 then
            C_Timer.After(12, function()
                if addonTable.GetEncounterID and addonTable.GetEncounterID() == 3201 then
                    PlaySoundFile(addonTable.GetMediaPath() .. "ComboComboZhuYiJianShang.ogg", DiGuaTimelineAudioHelper.audioChannel)
                end
            end)

            C_Timer.After(45, function()
                if addonTable.GetEncounterID and addonTable.GetEncounterID() == 3201 then
                    PlaySoundFile(addonTable.GetMediaPath() .. "ComboComboZhuYiJianShang.ogg", DiGuaTimelineAudioHelper.audioChannel)
                end
            end)

            C_Timer.After(77, function()
                if addonTable.GetEncounterID and addonTable.GetEncounterID() == 3201 then
                    PlaySoundFile(addonTable.GetMediaPath() .. "ComboComboZhuYiJianShang.ogg", DiGuaTimelineAudioHelper.audioChannel)
                end
            end)

            eventCounter = 0
            windowStartTime = 0
        end
        return
    end








end)