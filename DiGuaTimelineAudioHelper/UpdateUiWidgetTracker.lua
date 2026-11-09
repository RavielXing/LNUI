
local addonName, addonTable = ...

local lastContainedSixSix = false

local frame = CreateFrame("Frame")
frame:RegisterEvent("UPDATE_UI_WIDGET")

frame:SetScript("OnEvent", function(self, event, ...)
    if select(8, GetInstanceInfo()) ~= 2825 then return end

    local current = addonTable.GetTopWidgetText()


    local currentHasSixSix = current and current:find("6/6", 1, true) and true or false

    if lastContainedSixSix and current == nil then

        if addonTable.CustomEncounterBar then
            addonTable.CustomEncounterBar(460693, 5, "首领激活")
        end

        PlaySoundFile(addonTable.GetMediaPath() .. "DaoShu5.ogg", DiGuaTimelineAudioHelper.audioChannel)
        C_Timer.After(1, function()
            PlaySoundFile(addonTable.GetMediaPath() .. "DaoShu4.ogg", DiGuaTimelineAudioHelper.audioChannel)
            C_Timer.After(1, function()
                PlaySoundFile(addonTable.GetMediaPath() .. "DaoShu3.ogg", DiGuaTimelineAudioHelper.audioChannel)
                C_Timer.After(1, function()
                    PlaySoundFile(addonTable.GetMediaPath() .. "DaoShu2.ogg", DiGuaTimelineAudioHelper.audioChannel)
                    C_Timer.After(1, function()
                        PlaySoundFile(addonTable.GetMediaPath() .. "DaoShu1.ogg", DiGuaTimelineAudioHelper.audioChannel)
                    end)
                end)
            end)
        end)
    end

    lastContainedSixSix = currentHasSixSix
end)
