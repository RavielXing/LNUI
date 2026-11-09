
local addonName, addonTable = ... 

local frame = CreateFrame("Frame")

addonTable.UnitAbsorbAmountChanged = addonTable.UnitAbsorbAmountChanged or {}

frame:RegisterEvent("UNIT_ABSORB_AMOUNT_CHANGED")

frame:SetScript("OnEvent", function(self, event, unitTarget)
    if event == "UNIT_ABSORB_AMOUNT_CHANGED" then
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2521 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2094 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false 
            and not addonTable.UnitAbsorbAmountChanged[unitTarget]
            then addonTable.CustomEncounterBar(4632783, 32.7, "护盾快打", unitTarget)
            PlaySoundFile(addonTable.GetMediaPath() .. "HuDunKuaiDa.ogg", DiGuaTimelineAudioHelper.audioChannel)
            addonTable.UnitAbsorbAmountChanged[unitTarget] = true 
            C_Timer.After(20, function() addonTable.UnitAbsorbAmountChanged[unitTarget] = nil end) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2923 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not addonTable.UnitAbsorbAmountChanged[unitTarget]
            then addonTable.CustomEncounterBar(132340, 32, "护盾快打", unitTarget)
            PlaySoundFile(addonTable.GetMediaPath() .. "HuDunKuaiDa.ogg", DiGuaTimelineAudioHelper.audioChannel)
            addonTable.UnitAbsorbAmountChanged[unitTarget] = true 
            C_Timer.After(31, function() addonTable.UnitAbsorbAmountChanged[unitTarget] = nil end) end
    end
end)