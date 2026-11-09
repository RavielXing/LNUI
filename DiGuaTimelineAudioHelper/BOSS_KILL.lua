local addonName, addonTable = ...

local frame = CreateFrame("Frame")
frame:RegisterEvent("BOSS_KILL")

frame:SetScript("OnEvent", function(self, event, encounterID, encounterName)
    if encounterID == 3101 then
        PlaySoundFile(addonTable.GetMediaPath() .. "HuoQuWeiZhuang.ogg", DiGuaTimelineAudioHelper.audioChannel)
    end
end)