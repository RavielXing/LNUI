
local addonName, addonTable = ...

local frame = CreateFrame("Frame")
addonTable.SpellCastSuccessTriggered = addonTable.SpellCastSuccessTriggered or {}

frame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
frame:SetScript("OnEvent", function(self, event, ...)
    if event == "UNIT_SPELLCAST_SUCCEEDED" then
        local unitTarget = ...

        local MEDIA_PATH = addonTable.GetMediaPath and addonTable.GetMediaPath() or ""
        local audioChannel = DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.audioChannel or "Master"

        
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2859 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2500 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and not UnitCreatureFamily(unitTarget)
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and not UnitSpellTargetName(unitTarget)
            then 
                local startTime = addonTable.SpellCastStartTime and addonTable.SpellCastStartTime[unitTarget]

                if startTime then
                    addonTable.SpellCastDuration[unitTarget] = GetTime() - startTime
                    if addonTable.SpellCastDuration[unitTarget] >= 2.5 then
                        addonTable.SpellCastDuration[unitTarget] = nil
                    end
                end
            end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2923 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2572 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and addonTable.SpellCastStartTime[unitTarget] 
            then
            addonTable.SpellCastStartTime[unitTarget] = GetTime() - addonTable.SpellCastStartTime[unitTarget]            
            local duration = addonTable.SpellCastStartTime[unitTarget]
            if duration < 1.1 then
                PlaySoundFile(MEDIA_PATH .. "JiNu.ogg", DiGuaTimelineAudioHelper.audioChannel)
            end
            addonTable.SpellCastStartTime[unitTarget] = nil
            end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2923 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2572 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then addonTable.SpellCastSuccessTriggered[unitTarget] = true 
            C_Timer.After(4, function() addonTable.SpellCastSuccessTriggered[unitTarget] = nil end) end 
            
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2813 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2433 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") == "HEALER"
            then addonTable.CustomEncounterBar(132887, 6.5, "驱散魔法", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "QuSanMoFa.ogg", DiGuaTimelineAudioHelper.audioChannel) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2813 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2434 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and UnitSpellTargetName(unitTarget) 
            and addonTable.SpellCastStartTime[unitTarget] 
            then
                addonTable.SpellCastStartTime[unitTarget] = GetTime() - addonTable.SpellCastStartTime[unitTarget]
                if addonTable.SpellCastStartTime[unitTarget] <= 1.6 then
                    local class = UnitClassBase("player")
                    if class == "DRUID" or class == "EVOKER" or class == "MAGE" or class == "SHAMAN" then
                        addonTable.CustomEncounterBar(136122, 25.5, "驱散诅咒", unitTarget)
                        PlaySoundFile(MEDIA_PATH .. "QuSanZuZhou.ogg", DiGuaTimelineAudioHelper.audioChannel)
                    end
                end
            end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1877 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1038 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player") + 2
            and UnitPowerType(unitTarget) == 3
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then 
                local startTime = addonTable.SpellCastStartTime and addonTable.SpellCastStartTime[unitTarget]

                if startTime then
                    addonTable.SpellCastDuration[unitTarget] = GetTime() - startTime
                    if addonTable.SpellCastDuration[unitTarget] >= 2.4 and addonTable.SpellCastDuration[unitTarget] <= 2.6 then
                        PlaySoundFile(MEDIA_PATH .. "MuBiaoZhuanHuan.ogg", DiGuaTimelineAudioHelper.audioChannel)
                    end
                end
            end









        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1762 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004 
            and (GetSubZoneText() == "达哈基圣墓" or GetSubZoneText() == "達哈茲之墓") 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            then 
                local startTime = addonTable.SpellCastStartTime and addonTable.SpellCastStartTime[unitTarget]
                if startTime then
                    addonTable.SpellCastDuration[unitTarget] = GetTime() - startTime
                    if addonTable.SpellCastDuration[unitTarget] >= 2.9 and addonTable.SpellCastDuration[unitTarget] <= 3.1 then
                        addonTable.TiMaJiDaWang = true
                    end
                end
            end









        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1762 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            then addonTable.SpellCastSuccessTriggered[unitTarget] = true 
            C_Timer.After(0.5, function() addonTable.SpellCastSuccessTriggered[unitTarget] = nil end) end 
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1762 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            then 
                local startTime = addonTable.SpellCastStartTime and addonTable.SpellCastStartTime[unitTarget]
                if startTime then
                    addonTable.SpellCastDuration[unitTarget] = GetTime() - startTime
                    if addonTable.SpellCastDuration[unitTarget] >= 3.4 and addonTable.SpellCastDuration[unitTarget] <= 3.6 then
                        local class = UnitClassBase("player")
                        if class == "DRUID" or class == "EVOKER" or class == "MAGE" or class == "SHAMAN" then
                            PlaySoundFile(MEDIA_PATH .. "QuSanZuZhou.ogg", DiGuaTimelineAudioHelper.audioChannel)
                        end                        
                    end
                end
            end
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1762 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then 
                local startTime = addonTable.SpellCastStartTime and addonTable.SpellCastStartTime[unitTarget]

                if startTime then
                    addonTable.SpellCastDuration[unitTarget] = GetTime() - startTime
                    if addonTable.SpellCastDuration[unitTarget] >= 4.9 and addonTable.SpellCastDuration[unitTarget] <= 5.1 then
                        addonTable.SpellCastCounter[unitTarget] = true
                    end
                end
            end
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1877 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1038 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and UnitIsLieutenant(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then addonTable.SpellCastSuccessTriggered[unitTarget] = true 
            C_Timer.After(0.5, function() addonTable.SpellCastSuccessTriggered[unitTarget] = nil end) end 
        
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1877 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1043 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == true 
            and UnitSpellTargetName(unitTarget) 
            then PlaySoundFile(MEDIA_PATH .. "ZhuYiDuoQuan.ogg", DiGuaTimelineAudioHelper.audioChannel) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2813 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2435 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then PlaySoundFile(MEDIA_PATH .. "JiNu.ogg", DiGuaTimelineAudioHelper.audioChannel) end
        
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2825 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2513 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and not UnitSpellTargetName(unitTarget) 
            and addonTable.SpellCastStartTime[unitTarget] 
            then 
                addonTable.SpellCastStartTime[unitTarget] = GetTime() - addonTable.SpellCastStartTime[unitTarget]
                if addonTable.SpellCastStartTime[unitTarget] >= 2.5 then
                    addonTable.SpellCastSuccessTriggered[unitTarget] = true
                else
                    addonTable.SpellCastSuccessTriggered[unitTarget] = nil
                end
                return end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2825 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2513 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and not UnitSpellTargetName(unitTarget) 
            and addonTable.SpellCastStartTime[unitTarget] 
            then
            addonTable.SpellCastStartTime[unitTarget] = GetTime() - addonTable.SpellCastStartTime[unitTarget]
            
            local duration = addonTable.SpellCastStartTime[unitTarget]

            if duration < 3.5 then
                C_Timer.After(1.5, function() PlaySoundFile(MEDIA_PATH .. "KuaiKaiJianShang.ogg", DiGuaTimelineAudioHelper.audioChannel) end)
            end

            addonTable.SpellCastStartTime[unitTarget] = nil
            end
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2923 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2572 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then addonTable.SpellCastSuccessTriggered[unitTarget] = true end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2825 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2513 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitIsLieutenant(unitTarget) == false 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            then addonTable.SpellCastSuccessTriggered[unitTarget] = true 
            C_Timer.After(0.5, function() addonTable.SpellCastSuccessTriggered[unitTarget] = nil end) end 


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 3004 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2609 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == -1 
            and not UnitSpellTargetName(unitTarget) 
            and addonTable.GetEncounterID() == 3420
            and addonTable.SpellCastStartTime[unitTarget] 
            then
                addonTable.SpellCastStartTime[unitTarget] = GetTime() - addonTable.SpellCastStartTime[unitTarget]
                local duration = addonTable.SpellCastStartTime[unitTarget]
                if duration >= 3.4 and duration <= 3.6 then
                    PlaySoundFile(MEDIA_PATH .. "ZhuYiDuoFeng.ogg", DiGuaTimelineAudioHelper.audioChannel)
                end
                addonTable.SpellCastStartTime[unitTarget] = nil
            end
    end
end)