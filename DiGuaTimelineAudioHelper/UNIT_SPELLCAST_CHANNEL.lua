local addonName, addonTable = ...

local frame = CreateFrame("Frame")
addonTable.SpellChannelStart = addonTable.SpellChannelStart or {}
addonTable.SpellChannelCounter = addonTable.SpellChannelCounter or {}
addonTable.JinHuaAudioLock = nil 
frame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START")
frame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_STOP")
frame:SetScript("OnEvent", function(self, event, ...)
    if event == "UNIT_SPELLCAST_CHANNEL_START" then
        local unitTarget = ...

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2993 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and select(2, UnitCreatureFamily(unitTarget)) 
            and not UnitSpellTargetName(unitTarget) then
            addonTable.SpellCastCounter = addonTable.SpellCastCounter or {}

            local previousCount = addonTable.SpellCastCounter[unitTarget] or 0
            addonTable.SpellCastCounter[unitTarget] = 0
            
            
            return end
        
        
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
            and not UnitSpellTargetName(unitTarget) then
            PlaySoundFile(addonTable.GetMediaPath() .. "AOE.ogg", DiGuaTimelineAudioHelper.audioChannel) end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2993 
            and ((C_Map.GetBestMapForUnit("player") or 0) == 2589 or (C_Map.GetBestMapForUnit("player") or 0) == 2590) 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and UnitSpellTargetName(unitTarget) 
            then
                if not addonTable.JinHuaAudioLock then
                    addonTable.JinHuaAudioLock = true
                    PlaySoundFile(addonTable.GetMediaPath() .. "KongDuanXiaoGuai.ogg", DiGuaTimelineAudioHelper.audioChannel)
                    C_Timer.After(1.5, function() addonTable.JinHuaAudioLock = nil end)
                end
                addonTable.SpellChannelStart[unitTarget] = GetTime() end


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
            and UnitSpellTargetName(unitTarget) then
            addonTable.SpellCastCounter = addonTable.SpellCastCounter or {}

            local previousCount = addonTable.SpellCastCounter[unitTarget] or 0
            addonTable.SpellCastCounter[unitTarget] = 0
            
            
            return end



        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2993 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2590 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false 
            and not UnitSpellTargetName(unitTarget)
            then addonTable.CustomEncounterBar(5764925, 23.5, "注意射线", unitTarget)
            PlaySoundFile(addonTable.GetMediaPath() .. "ZhuYiSheXian.ogg", DiGuaTimelineAudioHelper.audioChannel) end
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
            and addonTable.SpellChannelCounter[unitTarget] == nil
            then addonTable.CustomEncounterBar(535414, 20, "注意躲圈", unitTarget)
            addonTable.SpellChannelCounter[unitTarget] = true
            PlaySoundFile(addonTable.GetMediaPath() .. "ZhuYiDuoQuan.ogg", DiGuaTimelineAudioHelper.audioChannel)
            C_Timer.After(10, function() addonTable.SpellChannelCounter[unitTarget] = nil end) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and addonTable.ShouldWarnInterruptWithFocus(unitTarget)
            and select(8, GetInstanceInfo()) == 2521 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2095 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            then PlaySoundFile(addonTable.GetMediaPath() .. "KongDuanXiaoGuai.ogg", DiGuaTimelineAudioHelper.audioChannel) end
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
            addonTable.SpellCastCounter = addonTable.SpellCastCounter or {}

            local previousCount = addonTable.SpellCastCounter[unitTarget] or 0
            addonTable.SpellCastCounter[unitTarget] = 0
            
            
            return end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2521 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2094 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and not UnitSpellTargetName(unitTarget) 
            and addonTable.SpellChannelCounter[unitTarget] == nil
            then addonTable.SpellChannelCounter[unitTarget] = true
            addonTable.CustomEncounterBar(460952, 26.6, "控断小怪", unitTarget, "ff8000")
            PlaySoundFile(addonTable.GetMediaPath() .. "KongDuanXiaoGuai.ogg", DiGuaTimelineAudioHelper.audioChannel) 
            C_Timer.After(26, function() addonTable.SpellChannelCounter[unitTarget] = nil end) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2521 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2094 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then 
                addonTable.CustomEncounterBar(237589, 19.2, "闪电涌流", unitTarget)
                C_Timer.After(0.3, function() 

                if addonTable.IsMobTargetAndPlayerFingerprintMatch(unitTarget) == true
                then
                    if UnitGroupRolesAssigned("player") ~= "TANK" and addonTable.PlayerSpellStatus.spells[58984] == true then
                        PlaySoundFile(addonTable.GetMediaPath() .. "YingDun.ogg", DiGuaTimelineAudioHelper.audioChannel)
                    else
                        PlaySoundFile(addonTable.GetMediaPath() .. "KuaiKaiJianShang.ogg", DiGuaTimelineAudioHelper.audioChannel)
                    end 
                end                   

                end)
            end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2521 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2094 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false 
            and UnitSpellTargetName(unitTarget)
            then
                addonTable.CustomEncounterBar(237589, 19.2, "闪电涌流", unitTarget)
                C_Timer.After(0.3, function() 
                    if addonTable.IsMobTargetAndPlayerFingerprintMatch(unitTarget) == true
                    then
                        if UnitGroupRolesAssigned("player") ~= "TANK" and addonTable.PlayerSpellStatus.spells[58984] == true then
                            PlaySoundFile(addonTable.GetMediaPath() .. "YingDun.ogg", DiGuaTimelineAudioHelper.audioChannel)
                        else
                            PlaySoundFile(addonTable.GetMediaPath() .. "KuaiKaiJianShang.ogg", DiGuaTimelineAudioHelper.audioChannel)
                        end 
                    end  
                end)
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
            then
            addonTable.SpellCastCounter = addonTable.SpellCastCounter or {}

            local previousCount = addonTable.SpellCastCounter[unitTarget] or 0
            addonTable.SpellCastCounter[unitTarget] = 0

            if addonTable.IsMobTargetAndPlayerFingerprintMatch(unitTarget) == true
            then
                if UnitGroupRolesAssigned("player") ~= "TANK" and addonTable.PlayerSpellStatus.spells[58984] == true then
                    PlaySoundFile(addonTable.GetMediaPath() .. "YingDun.ogg", DiGuaTimelineAudioHelper.audioChannel)
                else
                    if UnitGroupRolesAssigned("player") ~= "TANK" then addonTable.StartCircleTimerBySeconds(4) end
                    PlaySoundFile(addonTable.GetMediaPath() .. "KuaiKaiJianShang.ogg", DiGuaTimelineAudioHelper.audioChannel)
                end 
            end
            return end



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
            addonTable.SpellCastCounter = addonTable.SpellCastCounter or {}

            local previousCount = addonTable.SpellCastCounter[unitTarget] or 0
            addonTable.SpellCastCounter[unitTarget] = 0
            
            
            return end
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
            then addonTable.CustomEncounterBar(840194, 20.6, "准备AOE", unitTarget)
            PlaySoundFile(addonTable.GetMediaPath() .. "ZhunBeiAOE.ogg", DiGuaTimelineAudioHelper.audioChannel) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2923 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2572 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then PlaySoundFile(addonTable.GetMediaPath() .. "HuDunKaiQi.ogg", DiGuaTimelineAudioHelper.audioChannel) end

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
            and UnitGroupRolesAssigned("player") ~= "HEALER"
            then PlaySoundFile(addonTable.GetMediaPath() .. "BeiMianKuaiDa.ogg", DiGuaTimelineAudioHelper.audioChannel) end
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
            then PlaySoundFile(addonTable.GetMediaPath() .. "ZhuYiDuoBi.ogg", DiGuaTimelineAudioHelper.audioChannel) end
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1762 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004 
            and (GetSubZoneText() == "达哈基圣墓" or GetSubZoneText() == "達哈茲之墓") 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and addonTable.ShouLieYueJiAudioLock == nil
            then
                addonTable.ShouLieYueJiAudioLock = true
                PlaySoundFile(addonTable.GetMediaPath() .. "DuoKaiTouQian.ogg", DiGuaTimelineAudioHelper.audioChannel)
                C_Timer.After(1, function() addonTable.ShouLieYueJiAudioLock = nil end)
                return
            end
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1762 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then PlaySoundFile(addonTable.GetMediaPath() .. "DuoKaiTouQian.ogg", DiGuaTimelineAudioHelper.audioChannel) end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1762 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            and addonTable.ShouLieYueJiAudioLock == nil
            then
                addonTable.ShouLieYueJiAudioLock = true
                PlaySoundFile(addonTable.GetMediaPath() .. "DuoKaiTouQian.ogg", DiGuaTimelineAudioHelper.audioChannel)
                C_Timer.After(1, function() addonTable.ShouLieYueJiAudioLock = nil end)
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
            then PlaySoundFile(addonTable.GetMediaPath() .. "ZhuYiJiuRen.ogg", DiGuaTimelineAudioHelper.audioChannel) end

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
            and UnitSpellTargetName(unitTarget) 
            then addonTable.CustomEncounterBar(1386548, 23, "注意踩圈", unitTarget)
            PlaySoundFile(addonTable.GetMediaPath() .. "ZhuYiCaiQuan.ogg", DiGuaTimelineAudioHelper.audioChannel) end
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2859 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2500 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and not UnitSpellTargetName(unitTarget) 
            and addonTable.SpellCastStartTime[unitTarget]
            then addonTable.SpellCastDuration[unitTarget] = GetTime() - addonTable.SpellCastStartTime[unitTarget]
            if (addonTable.SpellCastDuration[unitTarget] or 0) > 1.75 then 
                addonTable.SpellCastStartTime[unitTarget] = nil
                addonTable.CustomEncounterBar(5764902, 26.7, "五码分散", unitTarget)
                if UnitGroupRolesAssigned("player") == "DAMAGER" and addonTable.PlayerSpellStatus.spells[58984] == true then
                    PlaySoundFile(addonTable.GetMediaPath() .. "YingDun.ogg", DiGuaTimelineAudioHelper.audioChannel)
                else
                    PlaySoundFile(addonTable.GetMediaPath() .. "WuMaFenSan.ogg", DiGuaTimelineAudioHelper.audioChannel)
                end 
            end
            end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2859 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2500 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and not UnitSpellTargetName(unitTarget) 
            and UnitAffectingCombat(unitTarget) == true 
            and addonTable.SpellCastStartTime[unitTarget]
            then
                addonTable.CustomEncounterBar(136016, 31.6, "注意躲圈", unitTarget)
                addonTable.SpellCastDuration[unitTarget] = GetTime() - addonTable.SpellCastStartTime[unitTarget]
                if addonTable.SpellCastDuration[unitTarget] <= 1.75 then
                    PlaySoundFile(addonTable.GetMediaPath() .. "ZhuYiDuoQuan.ogg", DiGuaTimelineAudioHelper.audioChannel)
                end
            end
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2859 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2500 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitIsLieutenant(unitTarget) == false 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false 
            and not UnitSpellTargetName(unitTarget) 
            then PlaySoundFile(addonTable.GetMediaPath() .. "DuoKaiTouQian.ogg", DiGuaTimelineAudioHelper.audioChannel) end

        if unitTarget == "boss2" and UnitCanAttack("player", unitTarget) 
            and addonTable.GetEncounterID() == 3199
            and UnitExists("focus") 
            and select(8, GetInstanceInfo()) == 2859 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2500 
            and IsIndoors() == false 
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitIsLieutenant(unitTarget) == false 
            and not UnitSpellTargetName(unitTarget) 
            and UnitGroupRolesAssigned("player") ~= "HEALER"
            then addonTable.GuangMangJianCounter = 0 end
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
            then addonTable.SpellCastCounter = addonTable.SpellCastCounter or {}

            local previousCount = addonTable.SpellCastCounter[unitTarget] or 0
            addonTable.SpellCastCounter[unitTarget] = 0
            
            
            return end
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1877 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1038 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and not UnitSpellTargetName(unitTarget) 
            then addonTable.CustomEncounterBar(133580, 25.5, "控断小怪", unitTarget, "ff8000")
            PlaySoundFile(addonTable.GetMediaPath() .. "KongDuanXiaoGuai.ogg", DiGuaTimelineAudioHelper.audioChannel) return end


        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1877 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1043 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "normal" 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == true 
            and not UnitSpellTargetName(unitTarget) 
            then PlaySoundFile(addonTable.GetMediaPath() .. "DaDuanXiaoGuai.ogg", DiGuaTimelineAudioHelper.audioChannel) end
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2813 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2433 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false 
            and UnitSpellTargetName(unitTarget) 
            then addonTable.CustomEncounterBar(7301939, 24.4, "召唤小怪", unitTarget)
            PlaySoundFile(addonTable.GetMediaPath() .. "ZhaoHuanXiaoGuai.ogg", DiGuaTimelineAudioHelper.audioChannel) end


    elseif event == "UNIT_SPELLCAST_CHANNEL_STOP" then
        local unitTarget = ...

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2993 
            and ((C_Map.GetBestMapForUnit("player") or 0) == 2589 or (C_Map.GetBestMapForUnit("player") or 0) == 2590) 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 0
            and UnitClassification(unitTarget) == "elite" 
            and UnitAffectingCombat(unitTarget) == true 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and UnitSpellTargetName(unitTarget) 
            and addonTable.SpellChannelStart[unitTarget] 
            then 
                local duration = GetTime() - addonTable.SpellChannelStart[unitTarget]
                if duration > 5.9 then
                    PlaySoundFile(addonTable.GetMediaPath() .. "HuDunKuaiDa.ogg", DiGuaTimelineAudioHelper.audioChannel)
                end
                addonTable.SpellChannelStart[unitTarget] = nil
            end

        
    end

end)