
local addonName, addonTable = ...

addonTable.Boss2623EngageCount = 0

local frame = CreateFrame("Frame")
frame:RegisterEvent("INSTANCE_ENCOUNTER_ENGAGE_UNIT")
frame:RegisterEvent("ENCOUNTER_START")
frame:RegisterEvent("ENCOUNTER_END")

local wasActive = {
    boss2 = false,
    boss3 = false,
}

frame:SetScript("OnEvent", function(self, event, ...)
    if event == "ENCOUNTER_START" then
        local encounterID = ...
        wasActive.boss2 = false
        wasActive.boss3 = false
        if encounterID == 2623 then 
            addonTable.Boss2623EngageCount = 0

            addonTable.CustomEncounterBar(135809, 19, "左侧放火", nil, "00ff00")
            addonTable.CustomEncounterBar(135809, 40, "门口放火", nil, "00ff00")
            addonTable.CustomEncounterBar(135809, 65, "右侧放火", nil, "00ff00")
            addonTable.CustomEncounterBar(135809, 88, "阳台放火", nil, "00ff00")
            addonTable.CustomEncounterBar(135809, 112, "左侧放火", nil, "00ff00")
            addonTable.CustomEncounterBar(135809, 142, "门口放火", nil, "00ff00")
            addonTable.CustomEncounterBar(135809, 161, "右侧放火", nil, "00ff00")
        end
        return
    end

    if event == "ENCOUNTER_END" then
        wasActive.boss2 = false
        wasActive.boss3 = false
        addonTable.Boss2623EngageCount = 0
        return
    end

    if event == "INSTANCE_ENCOUNTER_ENGAGE_UNIT" then

        if addonTable.GetEncounterID and addonTable.GetEncounterID() == 2623 then
            addonTable.Boss2623EngageCount = (addonTable.Boss2623EngageCount or 0) + 1
            if addonTable.Boss2623EngageCount == 3 then
                PlaySoundFile(addonTable.GetMediaPath() .. "JieDuanZhuanHuan.ogg", DiGuaTimelineAudioHelper.audioChannel)
            end
        end

        if addonTable.GetEncounterID() ~= 3208 then return end

        local targets = { "boss2", "boss3" }

        for _, unitToken in ipairs(targets) do
            local isActive = UnitExists(unitToken)

            if wasActive[unitToken] and not isActive then
                
                PlaySoundFile(addonTable.GetMediaPath() .. "ZhuYiJieQuan.ogg", DiGuaTimelineAudioHelper.audioChannel)
            end

            wasActive[unitToken] = isActive
        end
    end
end)