
local addonName, addonTable = ... 

local WarningFrame = CreateFrame("Frame")
addonTable.JuDuWeiSuo = false
addonTable.JuDuWeiSuoCounter = 0
WarningFrame:RegisterEvent("ENCOUNTER_WARNING")
WarningFrame:RegisterEvent("RAID_BOSS_EMOTE")

WarningFrame:SetScript("OnEvent", function(self, event, ...)
    if event ~= "RAID_BOSS_EMOTE" and event ~= "ENCOUNTER_WARNING" then return end

    local encounterWarningInfo = ...
    
        
        
        
        
        


    if event == "RAID_BOSS_EMOTE" then
        encounterWarningInfo = {
            text = encounterWarningInfo, 
            severity = 0,
            duration = 0,
            targetName = nil
        }
    end

    if not encounterWarningInfo then return end

    local currentEncounterID = addonTable.GetEncounterID()
    if not DiGuaTimelineAudioHelper.bossVoiceEnabled and currentEncounterID ~= 0 then return end
    local MEDIA_PATH = addonTable.GetMediaPath() or addonTable.GetDefaultMediaPath()
    local currentMap = C_Map.GetBestMapForUnit("player")


    local severity = encounterWarningInfo.severity or 0
    local duration = encounterWarningInfo.duration or 0
    local targetName = encounterWarningInfo.targetName


    if currentEncounterID == 3497 and severity == 1 and duration == 3 and targetName then 
            addonTable.StartCircleTimerBySeconds(6.9)
        return
    end


    if currentEncounterID == 3420 and severity == 1 then 
            addonTable.StartCircleTimerBySeconds(7.9)
        return
    end

    if currentEncounterID == 3420 and severity == 2 then 
            addonTable.StartCircleTimerBySeconds(9.9)
        return
    end


    if currentEncounterID == 3421 and severity == 1 and duration == 3.5 and targetName then 
            addonTable.StartCircleTimerBySeconds(11.9)
        return
    end

    if currentMap == 2514 and currentEncounterID == 0 and severity == 2 and duration == 5 and not targetName 
    and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
    and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
    and (GetSubZoneText() == "漫长寒冬" or GetSubZoneText() == "恆常凜冬") 
    then
        addonTable.CustomEncounterBar(135857, 50, "强风")
        PlaySoundFile(MEDIA_PATH .. "KuaiZhaoYanTi.ogg", DiGuaTimelineAudioHelper.audioChannel)
        C_Timer.After(14.5, function()
            if currentEncounterID == 0 then
                PlaySoundFile(MEDIA_PATH .. "ChuiFengJieShu.ogg", DiGuaTimelineAudioHelper.audioChannel)
            end
        end)
        return
    end


    if currentEncounterID == 3429 and severity == 1 and targetName then 
            addonTable.StartCircleTimerBySeconds(4.9)
        return
    end



    if currentEncounterID == 3457 and severity == 2 then 
        C_Timer.After(3.9, function()
            PlaySoundFile(MEDIA_PATH .. "LaDuanLianXian.ogg", DiGuaTimelineAudioHelper.audioChannel)
        end)  
        return
    end

    if currentEncounterID == 3285 and severity == 2 then 
        C_Timer.After(4, function()
            PlaySoundFile(MEDIA_PATH .. "DuoQiu.ogg", DiGuaTimelineAudioHelper.audioChannel)
        end)  
        return
    end



    if currentEncounterID == 3285 and severity == 0 then 
            addonTable.StartCircleTimerBySeconds(7)
        return
    end




    if currentEncounterID == 2623 and severity == 1 and targetName then
        local class = UnitClassBase("player")
        if class == "WARRIOR" or class == "ROGUE" or class == "DEATHKNIGHT" or class == "HUNTER" or class == "PALADIN" then
            addonTable.StartCircleTimerBySeconds(5.9)
        end
        return
    end


    if currentEncounterID == 2623 and severity == 1 and not targetName then 
        local class = UnitClassBase("player")
        local spec = GetSpecialization()
        local role = spec and GetSpecializationRole(spec)

        if role ~= "TANK" and class ~= "WARRIOR" and class ~= "ROGUE" and class ~= "DEATHKNIGHT" and class ~= "HUNTER" and class ~= "PALADIN" then
            addonTable.StartCircleTimerBySeconds(4.9, true)
            C_Timer.After(1.9, function()
                PlaySoundFile(MEDIA_PATH .. "DaoShu3.ogg", DiGuaTimelineAudioHelper.audioChannel)
            end)  
            C_Timer.After(2.9, function()
                PlaySoundFile(MEDIA_PATH .. "DaoShu2.ogg", DiGuaTimelineAudioHelper.audioChannel)
            end)  
            C_Timer.After(3.9, function()
                PlaySoundFile(MEDIA_PATH .. "DaoShu1.ogg", DiGuaTimelineAudioHelper.audioChannel)
            end)  
            C_Timer.After(4.9, function()
                PlaySoundFile(MEDIA_PATH .. "AnQuan.ogg", DiGuaTimelineAudioHelper.audioChannel)
            end)
        end
        return
    end

    if currentEncounterID == 2923 and severity == 0 then
        addonTable.StartCircleTimerBySeconds(6)
        C_Timer.After(4, function()
            PlaySoundFile(MEDIA_PATH .. "KuaiKaiJianShang.ogg", DiGuaTimelineAudioHelper.audioChannel)
        end)        
        return
    end

    if currentEncounterID == 2609 and severity == 1 then
        addonTable.StartCircleTimerBySeconds(4.4)
        C_Timer.After(1.5, function()
            PlaySoundFile(MEDIA_PATH .. "DaoShu3.ogg", DiGuaTimelineAudioHelper.audioChannel)
        end)
        C_Timer.After(2.5, function()
            PlaySoundFile(MEDIA_PATH .. "DaoShu2.ogg", DiGuaTimelineAudioHelper.audioChannel)
        end)
        C_Timer.After(3.5, function()
            PlaySoundFile(MEDIA_PATH .. "DaoShu1.ogg", DiGuaTimelineAudioHelper.audioChannel)
        end)
        return
    end


    if currentEncounterID == 2139 and severity == 1 then
        local function SafePlay(soundFile)
            if addonTable.GetEncounterID() == 2139 then
                PlaySoundFile(MEDIA_PATH .. soundFile, DiGuaTimelineAudioHelper.audioChannel)
            end
        end
        C_Timer.After(4.9, function()
            SafePlay("DaoShu3.ogg")
        end)
        C_Timer.After(5.9, function()
            SafePlay("DaoShu2.ogg")
        end)
        C_Timer.After(6.9, function()
            SafePlay("DaoShu1.ogg")
        end)
        addonTable.StartCircleTimerBySeconds(7.9)
        return
    end



    if currentEncounterID == 2142 and severity == 1 then
        addonTable.StartCircleTimerBySeconds(3.9)
        local function SafePlay(soundFile)
            if addonTable.GetEncounterID() == 2142 then
                PlaySoundFile(MEDIA_PATH .. soundFile, DiGuaTimelineAudioHelper.audioChannel)
            end
        end
        C_Timer.After(0.9, function()
            SafePlay("DaoShu3.ogg")
        end)
        C_Timer.After(1.9, function()
            SafePlay("DaoShu2.ogg")
        end)
        C_Timer.After(2.9, function()
            SafePlay("DaoShu1.ogg")
        end)
        return
    end



    if currentEncounterID == 2140 and severity == 2 and not targetName then
        local class = UnitClassBase("player")
        local spec = GetSpecialization()
        local role = spec and GetSpecializationRole(spec)

        if role ~= "TANK" and class ~= "WARRIOR" and class ~= "ROGUE" and class ~= "DEATHKNIGHT" and class ~= "HUNTER" and class ~= "PALADIN" then
            local function SafePlay(soundFile)
                if addonTable.GetEncounterID() == 2140 then
                    PlaySoundFile(MEDIA_PATH .. soundFile, DiGuaTimelineAudioHelper.audioChannel)
                end
            end
            local function SafeCircle()
                if addonTable.GetEncounterID() == 2140 then
                    addonTable.StartCircleTimerBySeconds(3.9, true)
                end
            end
            C_Timer.After(6.4, function()
                SafeCircle()
                SafePlay("ZhunBeiChenMo.ogg")
            end)
            C_Timer.After(7.4, function()
                SafePlay("DaoShu3.ogg")
            end)
            C_Timer.After(8.4, function()
                SafePlay("DaoShu2.ogg")
            end)
            C_Timer.After(9.4, function()
                SafePlay("DaoShu1.ogg")
            end)
            C_Timer.After(10.5, function()
                SafePlay("AnQuan.ogg")
            end)
            C_Timer.After(14.81, function()
                SafeCircle()
                SafePlay("ZhunBeiChenMo.ogg")
            end)
            C_Timer.After(15.81, function()
                SafePlay("DaoShu3.ogg")
            end)
            C_Timer.After(16.81, function()
                SafePlay("DaoShu2.ogg")
            end)
            C_Timer.After(17.81, function()
                SafePlay("DaoShu1.ogg")
            end)
            C_Timer.After(18.91, function()
                SafePlay("AnQuan.ogg")
            end)
        end
        return
    end

    if currentEncounterID == 2143 and severity == 1 and not targetName then
        local function SafePlay(soundFile)
            if addonTable.GetEncounterID() == 2143 then
                PlaySoundFile(MEDIA_PATH .. soundFile, DiGuaTimelineAudioHelper.audioChannel)
            end
        end
        C_Timer.After(3, function()
            SafePlay("DaoShu3.ogg")
        end)
        C_Timer.After(4, function()
            SafePlay("DaoShu2.ogg")
        end)
        C_Timer.After(5, function()
            SafePlay("DaoShu1.ogg")
        end)
        return
    end

    if currentEncounterID == 3208 and severity == 2 then
        local function SafePlay(soundFile)
            if addonTable.GetEncounterID() == 3208 then
                PlaySoundFile(MEDIA_PATH .. soundFile, DiGuaTimelineAudioHelper.audioChannel)
            end
        end

        C_Timer.After(9, function()
            SafePlay("DaoShu3.ogg")
        end)

        C_Timer.After(10, function()
            SafePlay("DaoShu2.ogg")
        end)

        C_Timer.After(11, function()
            SafePlay("DaoShu1.ogg")
        end)
        
        C_Timer.After(12, function()
            SafePlay("AnQuan.ogg")
        end)
        return
    end


    if currentEncounterID == 3103 and severity == 2 then
        local function SafePlay(soundFile)
            if addonTable.GetEncounterID() == 3103 then
                PlaySoundFile(MEDIA_PATH .. soundFile, DiGuaTimelineAudioHelper.audioChannel)
            end
        end
        C_Timer.After(3.9, function()
            SafePlay("YiShangJieDuan.ogg")
        end)

        C_Timer.After(16, function()
            SafePlay("DaoShu3.ogg")
        end)

        C_Timer.After(17, function()
            SafePlay("DaoShu2.ogg")
        end)

        C_Timer.After(18, function()
            SafePlay("DaoShu1.ogg")
        end)
        
        C_Timer.After(19, function()
            SafePlay("YiShangJieShu.ogg")
        end)
        return
    end


    if currentEncounterID == 3101 and severity == 1 then
        if addonTable.SuppressBossHealthDisplay then addonTable.SuppressBossHealthDisplay(5) end
        local function SafePlay(soundFile)
            if addonTable.GetEncounterID() == 3101 then
                PlaySoundFile(MEDIA_PATH .. soundFile, DiGuaTimelineAudioHelper.audioChannel)
            end
        end


        C_Timer.After(1, function()
            SafePlay("YiShangJieDuan.ogg")
        end)

        C_Timer.After(6, function()
            SafePlay("KuaiKaiJianShang.ogg")
        end)
        C_Timer.After(19, function()
            SafePlay("DaoShu3.ogg")
        end)

        C_Timer.After(20, function()
            SafePlay("DaoShu2.ogg")
        end)

        C_Timer.After(21, function()
            SafePlay("DaoShu1.ogg")
        end)

        C_Timer.After(22, function()
            SafePlay("YiShangJieShu.ogg")
        end)
        
        C_Timer.After(24, function()
            if UnitGroupRolesAssigned("player") == "DAMAGER" then
                SafePlay("ZhuanHuoDaGuai.ogg")
            end
        end)
        return
    end

    if currentEncounterID == 3200 and severity == 2 then
        local function SafePlay(soundFile)
            if addonTable.GetEncounterID() == 3200 then
                PlaySoundFile(MEDIA_PATH .. soundFile, DiGuaTimelineAudioHelper.audioChannel)
            end
        end

        C_Timer.After(9, function()
            SafePlay("DaoShu5.ogg")
        end)

        C_Timer.After(10, function()
            SafePlay("DaoShu4.ogg")
        end)

        C_Timer.After(11, function()
            SafePlay("DaoShu3.ogg")
        end)

        C_Timer.After(12, function()
            SafePlay("DaoShu2.ogg")
        end)

        C_Timer.After(13, function()
            SafePlay("DaoShu1.ogg")
        end)

        C_Timer.After(14, function()
            SafePlay("AnQuan.ogg")
        end)
        
        return
    end

end)