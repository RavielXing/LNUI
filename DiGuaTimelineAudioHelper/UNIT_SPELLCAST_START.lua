local addonName, addonTable = ...

local frame = CreateFrame("Frame")
addonTable.SpellCastCounter = addonTable.SpellCastCounter or {}
addonTable.SpellCastStartTime = addonTable.SpellCastStartTime or {}
addonTable.SpellCastAudioTriggered = nil
addonTable.DuoKaiTouQianLock = nil 
addonTable.CaiJueChongJiLock = nil 
addonTable.SpellCastDuration = addonTable.SpellCastDuration or {}
addonTable.HasCastFearRoar = addonTable.HasCastFearRoar or {} 


frame:RegisterEvent("UNIT_SPELLCAST_START")
frame:SetScript("OnEvent", function(self, event, ...)
    if event == "UNIT_SPELLCAST_START" then
        local unitTarget = ...
        












        local MEDIA_PATH = addonTable.GetMediaPath and addonTable.GetMediaPath() or ""
        local audioChannel = DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.audioChannel or "Master"


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2993 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and select(2, UnitCreatureFamily(unitTarget)) 
            and not UnitSpellTargetName(unitTarget) 
            then
            addonTable.SpellCastCounter[unitTarget] = (addonTable.SpellCastCounter[unitTarget] or 0) + 1
            local currentCount = addonTable.SpellCastCounter[unitTarget]

            if currentCount % 2 == 1 then
                if addonTable.IsNonTankOrExemptTank() then
                    addonTable.CustomEncounterBar(132274, 24, "准备诱捕", unitTarget)
                    PlaySoundFile(MEDIA_PATH .. "ZhunBeiYouBu.ogg", DiGuaTimelineAudioHelper.audioChannel)
                end
                C_Timer.After(4.2, function()
                    if UnitGroupRolesAssigned("player") == "HEALER" and UnitExists(unitTarget) then                        
                    end
                end)
                
            else
                if not addonTable.DuoKaiTouQianLock then
                    addonTable.DuoKaiTouQianLock = true
                    addonTable.CustomEncounterBar(135798, 23.5, "躲开头前", unitTarget)
                    PlaySoundFile(MEDIA_PATH .. "DuoKaiTouQian.ogg", audioChannel)
                    C_Timer.After(1.5, function() addonTable.DuoKaiTouQianLock = nil end)
                end
            end
            
            return
            end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2993 
            and ((C_Map.GetBestMapForUnit("player") or 0) == 2588 or (C_Map.GetBestMapForUnit("player") or 0) == 2590) 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") ~= "DAMAGER"
            and addonTable.SpellCastAudioTriggered == nil
            then
                addonTable.SpellCastAudioTriggered = true
                addonTable.CustomEncounterBar(132109, 23, "坦克尖刺", unitTarget)
                PlaySoundFile(MEDIA_PATH .. "TanKeJianCi.ogg", DiGuaTimelineAudioHelper.audioChannel)
                C_Timer.After(1, function() addonTable.SpellCastAudioTriggered = nil end)
            end
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2993 
            and ((C_Map.GetBestMapForUnit("player") or 0) == 2588 or (C_Map.GetBestMapForUnit("player") or 0) == 2590) 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and not UnitSpellTargetName(unitTarget)
            then addonTable.CustomEncounterBar(132334, 23, "准备吸奶盾", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "ZhunBeiXiNaiDun.ogg", DiGuaTimelineAudioHelper.audioChannel) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2993 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2589 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") ~= "DAMAGER"
            then addonTable.CustomEncounterBar(136067, 28, "坦克尖刺", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "TanKeJianCi.ogg", DiGuaTimelineAudioHelper.audioChannel) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2993 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2589 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then
            if UnitGroupRolesAssigned("player") ~= "TANK" then addonTable.StartCircleTimerBySeconds(3) end
            addonTable.CustomEncounterBar(6238561, 28, "准备AOE", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "ZhunBeiAOE.ogg", DiGuaTimelineAudioHelper.audioChannel) end
        
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2993 
            and ((C_Map.GetBestMapForUnit("player") or 0) == 2589 or (C_Map.GetBestMapForUnit("player") or 0) == 2590) 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget)
            and addonTable.SpellCastCounter[unitTarget] == nil
            and C_ChallengeMode.GetActiveKeystoneInfo() 
            and C_ChallengeMode.GetActiveKeystoneInfo() >= 12
            then PlaySoundFile(MEDIA_PATH .. "QunTiZhongDu.ogg", DiGuaTimelineAudioHelper.audioChannel)
            addonTable.SpellCastCounter[unitTarget] = true
            C_Timer.After(7, function() if addonTable.SpellCastCounter[unitTarget] then addonTable.SpellCastCounter[unitTarget] = nil end end) end



        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2993 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2590 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and not UnitSpellTargetName(unitTarget)
            then
            addonTable.SpellCastCounter[unitTarget] = (addonTable.SpellCastCounter[unitTarget] or 0) + 1
            local currentCount = addonTable.SpellCastCounter[unitTarget]

            if currentCount % 2 == 1 then
                addonTable.CustomEncounterBar(132211, 36, "准备小怪", unitTarget)

                C_Timer.After(2, function()
                    if UnitExists(unitTarget) and UnitGroupRolesAssigned("player") ~= "TANK" then
                        addonTable.StartCircleTimerBySeconds(5)
                    end
                end)

                PlaySoundFile(MEDIA_PATH .. "ZhunBeiXiaoGuai.ogg", DiGuaTimelineAudioHelper.audioChannel)
            else
                addonTable.CustomEncounterBar(5764921, 36.9, "注意躲圈", unitTarget)
                C_Timer.After(1.1, function() PlaySoundFile(MEDIA_PATH .. "ZhuYiDuoQuan.ogg", DiGuaTimelineAudioHelper.audioChannel) end)                
            end
            
            return
            end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2993 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2590 
            and IsIndoors() == true
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and UnitSpellTargetName(unitTarget) 
            then addonTable.CustomEncounterBar(5764918, 36.6, "坦克头前", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "TanKeTouQian.ogg", DiGuaTimelineAudioHelper.audioChannel) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2993 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2589 
            and addonTable.GetEncounterID() == 3457
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 2
            and UnitPowerType(unitTarget) == 3
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and addonTable.JuDuWeiSuo == true
            and UnitGroupRolesAssigned("player") ~= "HEALER"
            then
                addonTable.JuDuWeiSuoCounter = (addonTable.JuDuWeiSuoCounter or 0) + 1
                if addonTable.JuDuWeiSuoCounter == 1 then
                    PlaySoundFile(MEDIA_PATH .. "YiDaDuan.ogg", DiGuaTimelineAudioHelper.audioChannel)
                elseif addonTable.JuDuWeiSuoCounter == 2 then
                    PlaySoundFile(MEDIA_PATH .. "ErDaDuan.ogg", DiGuaTimelineAudioHelper.audioChannel)
                elseif addonTable.JuDuWeiSuoCounter == 3 then
                    PlaySoundFile(MEDIA_PATH .. "SanDaDuan.ogg", DiGuaTimelineAudioHelper.audioChannel)
                    addonTable.JuDuWeiSuo = false
                end
                return
            end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2521 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2095 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            then PlaySoundFile(MEDIA_PATH .. "TanKeJianCi.ogg", DiGuaTimelineAudioHelper.audioChannel) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2521 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2095 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and not addonTable.CaiJueChongJiLock 
            then 
                addonTable.CaiJueChongJiLock = true
                C_Timer.After(4, function() addonTable.CaiJueChongJiLock = nil end)
                C_Timer.After(0.1, function() 
                    if UnitExists(unitTarget) and UnitExists(unitTarget .. "target") then
                        addonTable.CustomEncounterBar(136025, 28, "准备AOE", unitTarget)
                        if UnitGroupRolesAssigned("player") ~= "TANK" then addonTable.StartCircleTimerBySeconds(3.5) end
                        PlaySoundFile(MEDIA_PATH .. "ZhunBeiAOE.ogg", DiGuaTimelineAudioHelper.audioChannel)
                        C_Timer.After(3.3, function() 
                            if UnitExists(unitTarget) then
                                PlaySoundFile(MEDIA_PATH .. "ZhuYiDuoQuan.ogg", DiGuaTimelineAudioHelper.audioChannel) 
                            end
                        end)
                    end
                end)
            end

        
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2521 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2095 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and addonTable.SpellCastAudioTriggered == nil
            then C_Timer.After(0.1, function() if UnitExists(unitTarget) and not UnitExists(unitTarget .. "target") 
            then addonTable.SpellCastAudioTriggered = true
            addonTable.CustomEncounterBar(237517, 21, "躲开冲锋", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "DuoKaiChongFeng.ogg", DiGuaTimelineAudioHelper.audioChannel)
            C_Timer.After(10, function() addonTable.SpellCastAudioTriggered = nil end) end end) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2521 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2094 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then addonTable.CustomEncounterBar(136050, 35.2, "准备点名", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "ZhunBeiDianMing.ogg", DiGuaTimelineAudioHelper.audioChannel)
            C_Timer.After(1.4, function() if UnitExists(unitTarget) and UnitGroupRolesAssigned("player") == "HEALER" 
            then PlaySoundFile(MEDIA_PATH .. "QuSanMoFa.ogg", DiGuaTimelineAudioHelper.audioChannel) end end) end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2521 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2094 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            then
            if addonTable.SpellCastCounter[unitTarget] == nil then
                PlaySoundFile(MEDIA_PATH .. "DuoKaiTouQian.ogg", DiGuaTimelineAudioHelper.audioChannel)
                return
            end
            addonTable.SpellCastCounter[unitTarget] = (addonTable.SpellCastCounter[unitTarget] or 0) + 1
            local currentCount = addonTable.SpellCastCounter[unitTarget]
            if currentCount % 2 == 1 then
                if UnitGroupRolesAssigned("player") ~= "DAMAGER" then
                    PlaySoundFile(MEDIA_PATH .. "TanKeJianCi.ogg", DiGuaTimelineAudioHelper.audioChannel)
                end                
            else
                PlaySoundFile(MEDIA_PATH .. "DuoKaiTouQian.ogg", DiGuaTimelineAudioHelper.audioChannel)
            end            
            return
            end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2521 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2094 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") ~= "HEALER"
            then addonTable.CustomEncounterBar(1387354, 15, "打断大怪", unitTarget) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2521 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2094 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and addonTable.SpellCastAudioTriggered == nil
            then 
                C_Timer.After(0.2, function()
                    if UnitExists(unitTarget) and UnitExists(unitTarget .. "target") then
                        addonTable.CustomEncounterBar(460698, 25.5, "准备AOE", unitTarget)
                        if UnitGroupRolesAssigned("player") ~= "TANK" then addonTable.StartCircleTimerBySeconds(3.5) end
                        PlaySoundFile(MEDIA_PATH .. "ZhunBeiAOE.ogg", DiGuaTimelineAudioHelper.audioChannel)                    
                        addonTable.SpellCastAudioTriggered = true
                        C_Timer.After(25, function() addonTable.SpellCastAudioTriggered = nil end)
                    end
                end)
            end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2521 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2094 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and addonTable.GetEncounterID() == 0
            then C_Timer.After(0.2, function() if UnitExists(unitTarget) and not UnitExists(unitTarget .. "target") 
            then PlaySoundFile(MEDIA_PATH .. "DuoKaiDaQuan.ogg", DiGuaTimelineAudioHelper.audioChannel) end end) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2521 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2094 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            and addonTable.GetEncounterID() ~= 0
            and UnitGroupRolesAssigned("player") ~= "HEALER"
            then
            
            addonTable.SpellCastCounter[unitTarget] = (addonTable.SpellCastCounter[unitTarget] or 0) + 1
            local currentCount = addonTable.SpellCastCounter[unitTarget]
            
            local interruptSounds = {
                [1] = "YiDaDuan.ogg",   
                [2] = "ErDaDuan.ogg",   
                [0] = "SanDaDuan.ogg",  
            }
            
            local currentRound = currentCount % 3
            local soundFile = interruptSounds[currentRound]
            
            if soundFile then
                PlaySoundFile(MEDIA_PATH .. soundFile, audioChannel or DiGuaTimelineAudioHelper.audioChannel)
            end
            
            return
            end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and addonTable.ShouldWarnInterruptWithFocus(unitTarget)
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
            and UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") ~= "HEALER"
            then addonTable.CustomEncounterBar(463562, 18.2, "打断大怪", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "DaDuanDaGuai.ogg", DiGuaTimelineAudioHelper.audioChannel) end
        
       
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2521 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2094 
            and UnitLevel(unitTarget) == UnitLevel("player") + 2
            and UnitPowerType(unitTarget) == 3
            and UnitAffectingCombat(unitTarget) == true 
            and addonTable.GetEncounterID() == 2623
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") ~= "DAMAGER"
            then PlaySoundFile(MEDIA_PATH .. "TanKeJianCi.ogg", DiGuaTimelineAudioHelper.audioChannel) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1877 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1038 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") ~= "DAMAGER"
            then addonTable.CustomEncounterBar(132318, 21.9, "坦克尖刺", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "TanKeJianCi.ogg", DiGuaTimelineAudioHelper.audioChannel) end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1877 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1038 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then
                if UnitGroupRolesAssigned("player") ~= "TANK" then addonTable.StartCircleTimerBySeconds(4) end
                addonTable.CustomEncounterBar(132358, 31.5, "小心击退", unitTarget)
                PlaySoundFile(MEDIA_PATH .. "XiaoXinJiTui.ogg", DiGuaTimelineAudioHelper.audioChannel) 
                C_Timer.After(1, function()
                    if UnitExists(unitTarget) then
                        PlaySoundFile(MEDIA_PATH .. "DaoShu3.ogg", DiGuaTimelineAudioHelper.audioChannel) 
                        
                        C_Timer.After(1, function()
                            if UnitExists(unitTarget) then
                                PlaySoundFile(MEDIA_PATH .. "DaoShu2.ogg", DiGuaTimelineAudioHelper.audioChannel) 
                                
                                C_Timer.After(1, function()
                                    if UnitExists(unitTarget) then
                                        PlaySoundFile(MEDIA_PATH .. "DaoShu1.ogg", DiGuaTimelineAudioHelper.audioChannel) 
                                    else
                                    end
                                end)
                            else
                            end
                        end)
                    else
                    end
                end)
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
            then addonTable.SpellCastStartTime[unitTarget] = GetTime() end



        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1877 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1038 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then C_Timer.After(0.5, function() if UnitExists(unitTarget) and not UnitExists(unitTarget .. "target") 
            then addonTable.SpellCastCounter[unitTarget] = true
            addonTable.CustomEncounterBar(796637, 21.8, "躲开头前", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "DuoKaiTouQian.ogg", DiGuaTimelineAudioHelper.audioChannel) end end) end
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1877 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1038 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and addonTable.SpellCastCounter[unitTarget] == true
            then
                addonTable.CustomEncounterBar(2011146, 27.8, "召唤小怪", unitTarget)
                C_Timer.After(0.5, function()
                    if UnitExists(unitTarget) and UnitExists(unitTarget .. "target") then 
                        PlaySoundFile(MEDIA_PATH .. "ZhaoHuanXiaoGuai.ogg", DiGuaTimelineAudioHelper.audioChannel)   
                    end
                end)
            end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1877 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1038 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and addonTable.GetEncounterID() == 0
            then PlaySoundFile(MEDIA_PATH .. "DuoKaiTouQian.ogg", DiGuaTimelineAudioHelper.audioChannel) end
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1877 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1038 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and addonTable.GetEncounterID() ~= 0
            and addonTable.GetSpecPosition() == "MELEE" 
            then PlaySoundFile(MEDIA_PATH .. "JinZhanDaQuan.ogg", DiGuaTimelineAudioHelper.audioChannel) end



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
            then C_Timer.After(1.3, function() if UnitExists(unitTarget) and not UnitExists(unitTarget .. "target")
            then PlaySoundFile(MEDIA_PATH .. "ZhuYiDuoQuan.ogg", DiGuaTimelineAudioHelper.audioChannel) end end) end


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
            then C_Timer.After(1.6, function() if UnitExists(unitTarget) and not addonTable.SpellCastSuccessTriggered[unitTarget]
            then PlaySoundFile(MEDIA_PATH .. "AOE.ogg", DiGuaTimelineAudioHelper.audioChannel) end end) end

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
            and UnitGroupRolesAssigned("player") ~= "DAMAGER"
            then addonTable.CustomEncounterBar(132287, 24, "坦克尖刺", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "TanKeJianCi.ogg", DiGuaTimelineAudioHelper.audioChannel) end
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
            and not UnitSpellTargetName(unitTarget) 
            then
                if UnitGroupRolesAssigned("player") ~= "TANK" then addonTable.StartCircleTimerBySeconds(3.5) end
                addonTable.CustomEncounterBar(5764923, 26.7, "准备AOE", unitTarget)
                PlaySoundFile(MEDIA_PATH .. "ZhunBeiAOE.ogg", DiGuaTimelineAudioHelper.audioChannel) 
                C_Timer.After(0.5, function()
                    if UnitExists(unitTarget) then
                        C_Timer.After(1, function()
                            if UnitExists(unitTarget) then
                                PlaySoundFile(MEDIA_PATH .. "DaoShu2.ogg", DiGuaTimelineAudioHelper.audioChannel) 
                                
                                C_Timer.After(1, function()
                                    if UnitExists(unitTarget) then
                                        PlaySoundFile(MEDIA_PATH .. "DaoShu1.ogg", DiGuaTimelineAudioHelper.audioChannel) 
                                    else
                                    end
                                end)
                            else
                            end
                        end)
                    else
                    end
                end)
            
            end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1877 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1043 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == true 
            and not UnitSpellTargetName(unitTarget) 
            then C_Timer.After(2, function() if UnitExists(unitTarget)
            then PlaySoundFile(MEDIA_PATH .. "BaMaFenSan.ogg", DiGuaTimelineAudioHelper.audioChannel) 
            addonTable.CustomEncounterBar(7264184, 20.1, "八码分散", unitTarget)
            end end) end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1877 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1038 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") ~= "DAMAGER"            
            then PlaySoundFile(MEDIA_PATH .. "TanKeJianCi.ogg", DiGuaTimelineAudioHelper.audioChannel) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and addonTable.ShouldWarnInterruptWithFocus(unitTarget)
            and select(8, GetInstanceInfo()) == 2923 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") ~= "HEALER"
            and addonTable.XuChuFaShi == false
            and C_ChallengeMode.GetActiveKeystoneInfo()
            and C_ChallengeMode.GetActiveKeystoneInfo() >= 2
            then PlaySoundFile(MEDIA_PATH .. "AnYingJianYu.ogg", DiGuaTimelineAudioHelper.audioChannel) end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2923 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            and addonTable.XuChuFaShi == false
            and C_ChallengeMode.GetActiveKeystoneInfo() 
            and C_ChallengeMode.GetActiveKeystoneInfo() >= 2
            then addonTable.CustomEncounterBar(4914670, 19, "注意点名", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "ZhuYiDianMing.ogg", DiGuaTimelineAudioHelper.audioChannel) end
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2923 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2574 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and addonTable.XuChuFaShi == true
            then
            addonTable.SpellCastCounter[unitTarget] = (addonTable.SpellCastCounter[unitTarget] or 0) + 1
            local currentCount = addonTable.SpellCastCounter[unitTarget]

            if currentCount % 2 == 1 then

                C_Timer.After(1.1, function() 
                    if UnitExists(unitTarget) then
                        addonTable.CustomEncounterBar(613397, 32.2, "转火宝珠", unitTarget)
                        PlaySoundFile(MEDIA_PATH .. "ZhuanHuoBaoZhu.ogg", DiGuaTimelineAudioHelper.audioChannel) 
                    end
                end)
            else
                if UnitGroupRolesAssigned("player") ~= "TANK" then
                    addonTable.StartCircleTimerBySeconds(3)
                end
                addonTable.CustomEncounterBar(237589, 32.1, "注意躲圈", unitTarget)
                PlaySoundFile(MEDIA_PATH .. "ZhunBeiAOE.ogg", audioChannel)
                C_Timer.After(2.8, function() 
                    if UnitExists(unitTarget) then                        
                        PlaySoundFile(MEDIA_PATH .. "ZhuYiDuoQuan.ogg", DiGuaTimelineAudioHelper.audioChannel) 
                    end
                end)
            end
            
            return
            end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2923 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2574 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            then addonTable.CustomEncounterBar(236171, 33.2, "注意点名", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "ZhuYiDianMing.ogg", DiGuaTimelineAudioHelper.audioChannel) end
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2923 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2574 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and addonTable.LuMangJianDuZhe == true
            then C_Timer.After(0.2, function() if UnitExists(unitTarget) and UnitExists(unitTarget .. "target") 
            then addonTable.CustomEncounterBar(6035322, 35.3, "准备拉人", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "ZhunBeiLaRen.ogg", DiGuaTimelineAudioHelper.audioChannel) end end) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2923 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2574 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then C_Timer.After(0.2, function() if UnitExists(unitTarget) and not UnitExists(unitTarget .. "target") 
            then PlaySoundFile(MEDIA_PATH .. "ZhuYiDuoQuan.ogg", DiGuaTimelineAudioHelper.audioChannel) end end) end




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
            then addonTable.SpellCastStartTime[unitTarget] = GetTime() end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and addonTable.ShouldWarnInterruptWithFocus(unitTarget)
            and select(8, GetInstanceInfo()) == 2923 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2572 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") ~= "HEALER"
            then C_Timer.After(1.2, function() if addonTable.SpellCastSuccessTriggered[unitTarget] == nil 
            then PlaySoundFile(MEDIA_PATH .. "DaDuanXiaoGuai.ogg", DiGuaTimelineAudioHelper.audioChannel) end end) end
            

 
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2923 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2572 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then addonTable.CustomEncounterBar(1127958, 22, "躲开冲锋", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "DuoKaiChongFeng.ogg", DiGuaTimelineAudioHelper.audioChannel) return end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2923 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2572 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") ~= "DAMAGER"
            then addonTable.CustomEncounterBar(1127958, 23, "坦克击退", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "TanKeJiTui.ogg", DiGuaTimelineAudioHelper.audioChannel) return end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and addonTable.ShouldWarnInterruptWithFocus(unitTarget)
            and select(8, GetInstanceInfo()) == 2923 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2572 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") ~= "HEALER"
            then PlaySoundFile(MEDIA_PATH .. "DaDuanXiaoGuai.ogg", DiGuaTimelineAudioHelper.audioChannel) return end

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
            and UnitSpellTargetName(unitTarget) 
            and addonTable.SpellCastSuccessTriggered[unitTarget] == nil
            then             
                addonTable.SpellCastCounter[unitTarget] = (addonTable.SpellCastCounter[unitTarget] or 0) + 1
                local currentCount = addonTable.SpellCastCounter[unitTarget]                
                if currentCount % 2 == 1 then
                    addonTable.CustomEncounterBar(4622488, 25.6, "分摊伤害", unitTarget)
                    PlaySoundFile(MEDIA_PATH .. "FenTanShangHai.ogg", DiGuaTimelineAudioHelper.audioChannel)
                    C_Timer.After(4.9, function() 
                        if UnitExists(unitTarget) then
                            PlaySoundFile(MEDIA_PATH .. "DuoKaiDaQuan.ogg", DiGuaTimelineAudioHelper.audioChannel)
                        end
                    end)
                else
                    if UnitGroupRolesAssigned("player") ~= "TANK" then
                        PlaySoundFile(MEDIA_PATH .. "ZhuYiDianMing.ogg", DiGuaTimelineAudioHelper.audioChannel)
                    end
                end         
            return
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
            and UnitSpellTargetName(unitTarget) 
            and addonTable.SpellCastSuccessTriggered[unitTarget] == true
            and UnitGroupRolesAssigned("player") ~= "DAMAGER"
            then PlaySoundFile(MEDIA_PATH .. "TanKeJianCi.ogg", DiGuaTimelineAudioHelper.audioChannel) end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2923 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2573 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then
                addonTable.HasCastFearRoar[unitTarget] = true
                C_Timer.After(0.5, function()
                    if UnitExists(unitTarget) and not UnitExists(unitTarget .. "target") then
                        addonTable.StartCircleTimerBySeconds(4)
                        addonTable.CustomEncounterBar(136185, 30, "准备击退", unitTarget)
                        PlaySoundFile(MEDIA_PATH .. "ZhunBeiJiTui.ogg", DiGuaTimelineAudioHelper.audioChannel)
                        C_Timer.After(1, function()
                            if UnitExists(unitTarget) then
                                PlaySoundFile(MEDIA_PATH .. "DaoShu3.ogg", DiGuaTimelineAudioHelper.audioChannel) 
                                C_Timer.After(1, function()
                                    if UnitExists(unitTarget) then
                                        PlaySoundFile(MEDIA_PATH .. "DaoShu2.ogg", DiGuaTimelineAudioHelper.audioChannel) 
                                        
                                        C_Timer.After(1, function()
                                            if UnitExists(unitTarget) then
                                                PlaySoundFile(MEDIA_PATH .. "DaoShu1.ogg", DiGuaTimelineAudioHelper.audioChannel) 
                                            else
                                            end
                                        end)
                                    else
                                    end
                                end)
                            else
                            end
                        end)                        
                    end
                end)
            end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2923 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2573 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") ~= "DAMAGER"
            and addonTable.HasCastFearRoar[unitTarget] == true 
            then PlaySoundFile(MEDIA_PATH .. "TanKeJianCi.ogg", DiGuaTimelineAudioHelper.audioChannel) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1762 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            and not addonTable.SpellCastAudioTriggered
            then
                addonTable.CustomEncounterBar(132154, 24, "躲开头前", unitTarget)
                PlaySoundFile(MEDIA_PATH .. "DuoKaiTouQian.ogg", DiGuaTimelineAudioHelper.audioChannel) 
                addonTable.SpellCastAudioTriggered = true
                C_Timer.After(1, function()
                    addonTable.SpellCastAudioTriggered = nil
                end) 
            end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1762 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and UnitExists(unitTarget .. "target")
            then
                addonTable.CustomEncounterBar(2576091, 24, "准备AOE", unitTarget)
                PlaySoundFile(MEDIA_PATH .. "ZhuYiJiaoXia.ogg", DiGuaTimelineAudioHelper.audioChannel)
                C_Timer.After(1, function()
                    if UnitExists(unitTarget) then
                        if UnitGroupRolesAssigned("player") ~= "TANK" then
                            addonTable.StartCircleTimerBySeconds(3)
                        end
                        PlaySoundFile(MEDIA_PATH .. "ZhunBeiAOE.ogg", DiGuaTimelineAudioHelper.audioChannel)
                    end
                end)            
            end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1762 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and not UnitExists(unitTarget .. "target")
            then PlaySoundFile(MEDIA_PATH .. "JiNu.ogg", DiGuaTimelineAudioHelper.audioChannel) end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and addonTable.ShouldWarnInterruptWithFocus(unitTarget)
            and select(8, GetInstanceInfo()) == 1762 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") ~= "HEALER"
            then addonTable.CustomEncounterBar(615099, 24, "打断大怪", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "DaDuanDaGuai.ogg", DiGuaTimelineAudioHelper.audioChannel) end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1762 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004 
            and (GetSubZoneText() == "达哈基圣墓" or GetSubZoneText() == "達哈茲之墓")
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and C_ChallengeMode.GetActiveKeystoneInfo() 
            and C_ChallengeMode.GetActiveKeystoneInfo() >= 12
            then PlaySoundFile(MEDIA_PATH .. "DaDuanXiaoGuai.ogg", DiGuaTimelineAudioHelper.audioChannel) return end
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1762 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004 
            and (GetSubZoneText() == "达哈基圣墓" or GetSubZoneText() == "達哈茲之墓") 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then PlaySoundFile(MEDIA_PATH .. "JinZhanDaQuan.ogg", DiGuaTimelineAudioHelper.audioChannel) return end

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
            and not UnitSpellTargetName(unitTarget) 
            and addonTable.HaiGuShouLieXunMengLong == true
            and addonTable.PaTeLaNvWang == false
            then PlaySoundFile(MEDIA_PATH .. "ZhunBeiJiNu.ogg", DiGuaTimelineAudioHelper.audioChannel) end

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
            and not UnitSpellTargetName(unitTarget) 
            and addonTable.XueShiCiKe == true
            and addonTable.AKuErDaWang == false
            then 
            addonTable.CustomEncounterBar(132334, 25.3, "大怪吸血", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "DaGuaiXiXue.ogg", DiGuaTimelineAudioHelper.audioChannel)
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
            then addonTable.SpellCastStartTime[unitTarget] = GetTime() end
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
            and addonTable.TiMaJiDaWang == true
            then PlaySoundFile(MEDIA_PATH .. "ZhuYiDianMing.ogg", DiGuaTimelineAudioHelper.audioChannel) return end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1762 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004 
            and (GetSubZoneText() == "荣耀亡者大厅" or GetSubZoneText() == "先王之堂") 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and not UnitIsDeadOrGhost(unitTarget) 
            then
            if UnitGroupRolesAssigned("player") ~= "TANK" then
                addonTable.StartCircleTimerBySeconds(2)
            end
            addonTable.CustomEncounterBar(451169, 11, "准备AOE", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "ZhunBeiAOE.ogg", DiGuaTimelineAudioHelper.audioChannel)
            
            C_Timer.After(8, function()
                if UnitExists(unitTarget) and not UnitIsDeadOrGhost(unitTarget) then
                    PlaySoundFile(MEDIA_PATH .. "DaoShu3.ogg", DiGuaTimelineAudioHelper.audioChannel)
                    
                    C_Timer.After(1, function()
                        if UnitExists(unitTarget) and not UnitIsDeadOrGhost(unitTarget) then
                            PlaySoundFile(MEDIA_PATH .. "DaoShu2.ogg", DiGuaTimelineAudioHelper.audioChannel)
                            
                            C_Timer.After(1, function()
                                if UnitExists(unitTarget) and not UnitIsDeadOrGhost(unitTarget) then
                                    PlaySoundFile(MEDIA_PATH .. "DaoShu1.ogg", DiGuaTimelineAudioHelper.audioChannel)
                                else
                                end
                            end)
                        else
                        end
                    end)
                else
                end
            end)
            end
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1762 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004 
            and (GetSubZoneText() == "不朽肉身密室" or GetSubZoneText() == "永存之室") 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            and addonTable.GetEncounterID() == 0
            then addonTable.CustomEncounterBar(236399, 23.1, "准备救人", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "ZhunBeiJiuRen.ogg", DiGuaTimelineAudioHelper.audioChannel) end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1762 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "normal" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and addonTable.GetEncounterID() == 2142 
            then PlaySoundFile(MEDIA_PATH .. "DaDuanXiaoGuai.ogg", DiGuaTimelineAudioHelper.audioChannel) end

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
            then addonTable.SpellCastStartTime[unitTarget] = GetTime() end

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
            and not addonTable.SpellCastAudioTriggered
            then
                PlaySoundFile(MEDIA_PATH .. "ZhuYiDuoQuan.ogg", DiGuaTimelineAudioHelper.audioChannel) 
                addonTable.SpellCastAudioTriggered = true
                C_Timer.After(1, function()
                    addonTable.SpellCastAudioTriggered = nil
                end) 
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
            then addonTable.SpellCastStartTime[unitTarget] = GetTime() end



        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1762 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == -1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(4) and C_ScenarioInfo.GetCriteriaInfo(4).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then addonTable.CustomEncounterBar(1022945, 22, "注意点名", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "ZhuYiDianMing.ogg", DiGuaTimelineAudioHelper.audioChannel) end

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
            then 
                if addonTable.SpellCastCounter[unitTarget] == true then
                    if UnitGroupRolesAssigned("player") ~= "DAMAGER" then
                        addonTable.CustomEncounterBar(6035321, 20.3, "坦克尖刺", unitTarget)
                        PlaySoundFile(MEDIA_PATH .. "TanKeJianCi.ogg", DiGuaTimelineAudioHelper.audioChannel)
                    end
                else
                    C_Timer.After(2.1, function()
                        if UnitExists(unitTarget) then
                            if addonTable.SpellCastSuccessTriggered[unitTarget] == nil then 
                                if UnitGroupRolesAssigned("player") ~= "DAMAGER" then
                                    addonTable.CustomEncounterBar(6035321, 24.3, "坦克尖刺", unitTarget)
                                    PlaySoundFile(MEDIA_PATH .. "TanKeJianCi.ogg", DiGuaTimelineAudioHelper.audioChannel)
                                end
                            end
                        end
                    end)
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
            then 
                C_Timer.After(2.1, function()
                    if addonTable.SpellCastSuccessTriggered[unitTarget] == true then
                        C_Timer.After(0.4, function()
                            if UnitExists(unitTarget) and addonTable.ShiXueFeiFuAudioLock == nil then
                                if UnitGroupRolesAssigned("player") == "HEALER" then
                                    addonTable.ShiXueFeiFuAudioLock = true
                                    addonTable.CustomEncounterBar(1033474, 17, "单刷流血", unitTarget)
                                    PlaySoundFile(MEDIA_PATH .. "DanShuaLiuXue.ogg", DiGuaTimelineAudioHelper.audioChannel)
                                    C_Timer.After(1, function() addonTable.ShiXueFeiFuAudioLock = nil end)
                                end
                            end
                        end)
                    end 
                end)
            end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and addonTable.ShouldWarnInterruptWithFocus(unitTarget)
            and select(8, GetInstanceInfo()) == 2859 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2500 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and not UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") ~= "HEALER"
            and C_ChallengeMode.GetActiveKeystoneInfo() 
            and C_ChallengeMode.GetActiveKeystoneInfo() >= 12
            then PlaySoundFile(MEDIA_PATH .. "DaDuanJianYu.ogg", DiGuaTimelineAudioHelper.audioChannel) end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2859 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2500 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and UnitSpellTargetName(unitTarget) 
            then addonTable.SpellCastCounter[unitTarget] = true                
            if UnitGroupRolesAssigned("player") ~= "DAMAGER" 
            then PlaySoundFile(MEDIA_PATH .. "TanKeJianCi.ogg", DiGuaTimelineAudioHelper.audioChannel) end end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and UnitCanAttack("player", unitTarget)
            and select(8, GetInstanceInfo()) == 2859 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2500 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and not UnitSpellTargetName(unitTarget) then
            C_Timer.After(0.5, function() if not UnitExists(unitTarget .. "target") 
            then PlaySoundFile(MEDIA_PATH .. "DuoKaiTouQian.ogg", DiGuaTimelineAudioHelper.audioChannel) return end end) end
        

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and UnitCastingInfo(unitTarget)
            and select(8, GetInstanceInfo()) == 2859 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2500 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and not UnitCreatureFamily(unitTarget)
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and not UnitSpellTargetName(unitTarget) 
            then addonTable.SpellCastStartTime[unitTarget] = GetTime() end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and UnitCastingInfo(unitTarget) 
            and select(8, GetInstanceInfo()) == 2859 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2500 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and not UnitCreatureFamily(unitTarget)
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and not UnitSpellTargetName(unitTarget)
            and (addonTable.SpellCastDuration[unitTarget] or 0) <= 1.75
            then 

            C_Timer.After(0.5, function()
                local targetUnit = unitTarget .. "target"
                local exists = UnitExists(targetUnit)
                
                if exists then
                    if addonTable.SpellCastCounter[unitTarget] == true then
                        addonTable.CustomEncounterBar(7291441, 33.9, "小心击退", unitTarget)
                        PlaySoundFile(MEDIA_PATH .. "XiaoXinJiTui.ogg", DiGuaTimelineAudioHelper.audioChannel)
                        C_Timer.After(0.5, function()
                            if UnitExists(unitTarget) then  
                                if UnitGroupRolesAssigned("player") ~= "TANK" then
                                    addonTable.StartCircleTimerBySeconds(2)
                                end
                                PlaySoundFile(MEDIA_PATH .. "DaoShu2.ogg", DiGuaTimelineAudioHelper.audioChannel)

                                C_Timer.After(1, function()
                                    if UnitExists(unitTarget) then
                                        PlaySoundFile(MEDIA_PATH .. "DaoShu1.ogg", DiGuaTimelineAudioHelper.audioChannel)
                                    else
                                    end
                                end)
                            else
                            end
                        end)
                        addonTable.SpellCastCounter[unitTarget] = nil
                    else
                        addonTable.CustomEncounterBar(132862, 32.1, "准备AOE", unitTarget)
                        PlaySoundFile(MEDIA_PATH .. "ZhunBeiAOE.ogg", DiGuaTimelineAudioHelper.audioChannel)
                    end
                end
            end)
            end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2859 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2500 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and not UnitSpellTargetName(unitTarget) 
            then addonTable.SpellCastStartTime[unitTarget] = GetTime() end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and addonTable.ShouldWarnInterruptWithFocus(unitTarget)
            and select(8, GetInstanceInfo()) == 2859 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2500 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and not UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") ~= "HEALER"
            and C_ChallengeMode.GetActiveKeystoneInfo() 
            and C_ChallengeMode.GetActiveKeystoneInfo() >= 12
            and not addonTable.MiLuanJianJiaoLock 
            then
                addonTable.MiLuanJianJiaoLock = true
                C_Timer.After(4, function() addonTable.MiLuanJianJiaoLock = nil end)
                C_Timer.After(0.5, function() if UnitExists(unitTarget) and not UnitExists(unitTarget .. "target") 
                then PlaySoundFile(MEDIA_PATH .. "DaDuanXiaoGuai.ogg", DiGuaTimelineAudioHelper.audioChannel) end end)
            end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2859 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2500 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(4) and C_ScenarioInfo.GetCriteriaInfo(4).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            then
                addonTable.SpellCastCounter = addonTable.SpellCastCounter or {}

                local previousCount = addonTable.SpellCastCounter[unitTarget] or 0
                addonTable.SpellCastCounter[unitTarget] = 0
                if UnitGroupRolesAssigned("player") ~= "DAMAGER" then
                    addonTable.CustomEncounterBar(252175, 27.2, "坦克击飞", unitTarget)
                    PlaySoundFile(MEDIA_PATH .. "TanKeJiFei.ogg", DiGuaTimelineAudioHelper.audioChannel)
                end
            end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2859 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2500 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(4) and C_ScenarioInfo.GetCriteriaInfo(4).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then
                addonTable.SpellCastCounter[unitTarget] = (addonTable.SpellCastCounter[unitTarget] or 0) + 1
                local currentCount = addonTable.SpellCastCounter[unitTarget]                
                if currentCount % 2 == 1 then
                    addonTable.CustomEncounterBar(236999, 27.9, "召唤小怪", unitTarget)
                    PlaySoundFile(MEDIA_PATH .. "ZhaoHuanXiaoGuai.ogg", DiGuaTimelineAudioHelper.audioChannel)
                else
                    addonTable.CustomEncounterBar(136016, 26.7, "准备中毒", unitTarget)
                    PlaySoundFile(MEDIA_PATH .. "ZhunBeiZhongDu.ogg", DiGuaTimelineAudioHelper.audioChannel)
                end         
            return
            end

        if unitTarget == "boss2" and UnitCanAttack("player", unitTarget) 
            and addonTable.GetEncounterID() == 3199
            and UnitExists("focus") 
            and select(8, GetInstanceInfo()) == 2859 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2500 
            and IsIndoors() == false 
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitIsLieutenant(unitTarget) == false 
            and UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") ~= "HEALER" 
            then
                local encID = addonTable.GetEncounterID()
                if addonTable.GuangMangJianEnc ~= encID then
                    addonTable.GuangMangJianEnc = encID
                    addonTable.GuangMangJianCounter = 0
                end
                addonTable.GuangMangJianCounter = (addonTable.GuangMangJianCounter or 0) + 1
                if addonTable.GuangMangJianCounter % 2 == 1 then
                    PlaySoundFile(MEDIA_PATH .. "YiDaDuan.ogg", DiGuaTimelineAudioHelper.audioChannel)
                else
                    PlaySoundFile(MEDIA_PATH .. "ErDaDuan.ogg", DiGuaTimelineAudioHelper.audioChannel)
                end
                return
            end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2813 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2433 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") ~= "DAMAGER"
            then
            addonTable.SpellCastCounter[unitTarget] = (addonTable.SpellCastCounter[unitTarget] or 0) + 1
            local currentCount = addonTable.SpellCastCounter[unitTarget]
            
            if currentCount % 2 == 1 then
            else
                addonTable.CustomEncounterBar(132357, 24, "坦克尖刺", unitTarget)
                PlaySoundFile(MEDIA_PATH .. "TanKeJianCi.ogg", audioChannel)
            end
            
            return
            end
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2813 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2433 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") == "TANK"
            and addonTable.DuanXinYaoGaoLock == nil 
            then
            addonTable.DuanXinYaoGaoLock = true
            PlaySoundFile(MEDIA_PATH .. "ZhunBeiZhongDu.ogg", DiGuaTimelineAudioHelper.audioChannel)
            C_Timer.After(3, function() addonTable.DuanXinYaoGaoLock = nil end) end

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
            then
            PlaySoundFile(MEDIA_PATH .. "ZhuYiDianMing.ogg", DiGuaTimelineAudioHelper.audioChannel)
            local remain = 1.8
            local ok, value = pcall(function()
                local _, _, _, _, endTimeMS = UnitCastingInfo(unitTarget)
                if endTimeMS == nil then
                    _, _, _, _, endTimeMS = UnitChannelInfo(unitTarget)
                end
                if endTimeMS == nil then return nil end
                local seconds = (endTimeMS / 1000) - GetTime()
                if seconds > 0 then return seconds end
                return nil
            end)
            if ok and value then remain = value end

            local canCompare, isMine = pcall(function() return PlayerIsSpellTarget(unitTarget) == true end)
            if not canCompare then
                addonTable.StartCircleTimerBySeconds(remain, false, PlayerIsSpellTarget(unitTarget))
            elseif isMine then
                addonTable.StartCircleTimerBySeconds(remain, false)
            end
            end 

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2813 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2434 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and UnitIsLieutenant(unitTarget) == true 
            then if UnitGroupRolesAssigned("player") ~= "TANK" then addonTable.StartCircleTimerBySeconds(2) end
            addonTable.CustomEncounterBar(1305149, 22.7, "准备AOE", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "ZhunBeiAOE.ogg", DiGuaTimelineAudioHelper.audioChannel) return end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2813 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2434 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and UnitIsLieutenant(unitTarget) == false 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then C_Timer.After(0.4, function() if UnitExists(unitTarget) and UnitExists(unitTarget .. "target")
            then PlaySoundFile(MEDIA_PATH .. "ZhuYiDuoQuan.ogg", DiGuaTimelineAudioHelper.audioChannel) end end) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2813 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2434 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and UnitIsLieutenant(unitTarget) == false 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == true 
            and not UnitSpellTargetName(unitTarget) 
            then C_Timer.After(0.4, function() if UnitExists(unitTarget) and UnitExists(unitTarget .. "target")
            then PlaySoundFile(MEDIA_PATH .. "ZhuYiDuoQuan.ogg", DiGuaTimelineAudioHelper.audioChannel) end end) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2813 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2434 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and UnitIsLieutenant(unitTarget) == false 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and not UnitSpellTargetName(unitTarget) 
            then C_Timer.After(0.4, function() if UnitExists(unitTarget) and not UnitExists(unitTarget .. "target")
            then PlaySoundFile(MEDIA_PATH .. "DaGuaiQiangHua.ogg", DiGuaTimelineAudioHelper.audioChannel) end end) end

                

                        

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
            then
                addonTable.SpellCastStartTime[unitTarget] = GetTime()
                C_Timer.After(0.6, function() 
                    if addonTable.IsMobTargetAndPlayerFingerprintMatch(unitTarget) == true then
                        if UnitGroupRolesAssigned("player") ~= "TANK" and addonTable.PlayerSpellStatus.spells[58984] == true then
                            PlaySoundFile(MEDIA_PATH .. "YingDun.ogg", DiGuaTimelineAudioHelper.audioChannel)
                        else
                        end
                    end
                end)
            end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2813 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2434 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false 
            and UnitIsLieutenant(unitTarget) == true 
            and UnitSpellTargetName(unitTarget) 
            then PlaySoundFile(MEDIA_PATH .. "ZhuYiSheXian.ogg", DiGuaTimelineAudioHelper.audioChannel) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2825 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2514 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then
            addonTable.SpellCastCounter[unitTarget] = (addonTable.SpellCastCounter[unitTarget] or 0) + 1
            local currentCount = addonTable.SpellCastCounter[unitTarget]
            if currentCount % 2 == 1 then
                C_Timer.After(1.6, function() 
                    if UnitExists(unitTarget) and UnitGroupRolesAssigned("player") ~= "HEALER" then
                        addonTable.CustomEncounterBar(2101983, 24.2, "转火图腾", unitTarget)
                        PlaySoundFile(MEDIA_PATH .. "ZhuanHuoTuTeng.ogg", DiGuaTimelineAudioHelper.audioChannel)
                    end
                end)       
            else
                addonTable.CustomEncounterBar(3154546, 25.5, "准备AOE", unitTarget)
                PlaySoundFile(MEDIA_PATH .. "ZhunBeiAOE.ogg", audioChannel)
            end            
            return
            end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and addonTable.ShouldWarnInterruptWithFocus(unitTarget)
            and select(8, GetInstanceInfo()) == 2825 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2514 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitIsLieutenant(unitTarget) == false 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") ~= "HEALER"
            then PlaySoundFile(MEDIA_PATH .. "DaDuanXiaoGuai.ogg", DiGuaTimelineAudioHelper.audioChannel) end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and addonTable.ShouldWarnInterruptWithFocus(unitTarget)
            and select(8, GetInstanceInfo()) == 2825 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2514 
            and GetSubZoneText() == "迫近风暴" 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitIsLieutenant(unitTarget) == false 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then PlaySoundFile(MEDIA_PATH .. "DaDuanXiaoGuai.ogg", DiGuaTimelineAudioHelper.audioChannel) end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and addonTable.ShouldWarnInterruptWithFocus(unitTarget)
            and select(8, GetInstanceInfo()) == 2825 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2514 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") ~= "HEALER"
            then PlaySoundFile(MEDIA_PATH .. "DaDuanXiaoGuai.ogg", DiGuaTimelineAudioHelper.audioChannel) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2825 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2514 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then C_Timer.After(0.5, function() if UnitExists(unitTarget) and UnitExists(unitTarget .. "target")
            then addonTable.CustomEncounterBar(236209, 18, "准备定身", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "ZhunBeiDingShen.ogg", DiGuaTimelineAudioHelper.audioChannel) end end) end



        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2825 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2514 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then C_Timer.After(0.5, function() if UnitExists(unitTarget) and not UnitExists(unitTarget .. "target")
            then addonTable.CustomEncounterBar(132318, 28.7, "近战大圈", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "JinZhanDaQuan.ogg", DiGuaTimelineAudioHelper.audioChannel) end end) end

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
            then addonTable.SpellCastStartTime[unitTarget] = GetTime() end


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
            and addonTable.SpellCastSuccessTriggered[unitTarget] == nil
            then if UnitGroupRolesAssigned("player") ~= "TANK" then addonTable.StartCircleTimerBySeconds(3) end
            addonTable.CustomEncounterBar(463283, 23.1, "准备AOE", unitTarget)
            PlaySoundFile(MEDIA_PATH .. "ZhunBeiAOE.ogg", DiGuaTimelineAudioHelper.audioChannel) end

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
            and addonTable.SpellCastSuccessTriggered[unitTarget] == true
            then PlaySoundFile(MEDIA_PATH .. "ZhuYiDuoQuan.ogg", DiGuaTimelineAudioHelper.audioChannel) end



        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and addonTable.ShouldWarnInterruptWithFocus(unitTarget)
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
            then
                C_Timer.After(2.6, function()
                    if UnitExists(unitTarget) and UnitCastingInfo(unitTarget) and addonTable.SpellCastSuccessTriggered[unitTarget] == nil then
                        PlaySoundFile(MEDIA_PATH .. "DaDuanXiaoGuai.ogg", DiGuaTimelineAudioHelper.audioChannel)
                    end
                end)
            end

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
            then
            addonTable.SpellCastStartTime[unitTarget] = GetTime()
            addonTable.SpellCastCounter[unitTarget] = (addonTable.SpellCastCounter[unitTarget] or 0) + 1
            local currentCount = addonTable.SpellCastCounter[unitTarget]
            
            local currentRound = currentCount % 3
            
            if currentRound == 1 or currentRound == 0 then
                addonTable.CustomEncounterBar(451165, 15.8, "注意点名", unitTarget)
                PlaySoundFile(MEDIA_PATH .. "ZhuYiDianMing.ogg", DiGuaTimelineAudioHelper.audioChannel)
            elseif currentRound == 2 then
                addonTable.CustomEncounterBar(135829, 32, "准备小怪", unitTarget)
                PlaySoundFile(MEDIA_PATH .. "ZhunBeiXiaoGuai.ogg", DiGuaTimelineAudioHelper.audioChannel)
            end
            
            return
            end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 3004 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2609 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == -1 
            and not UnitSpellTargetName(unitTarget) 
            and addonTable.GetEncounterID() == 3420
            then addonTable.SpellCastStartTime[unitTarget] = GetTime() end
    end
end)



