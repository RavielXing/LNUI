local addonName, addonTable = ...

addonTable.XuChuFaShi = false
addonTable.LuMangJianDuZhe = false
addonTable.PaTeLaNvWang = false
addonTable.AKuErDaWang = false
addonTable.HaiGuShouLieXunMengLong = false
addonTable.XueShiCiKe = false
addonTable.TiMaJiDaWang = false
addonTable.isAudioDebounced = false

local frame = CreateFrame("Frame")
frame:RegisterEvent("CHALLENGE_MODE_START")
frame:RegisterEvent("SCENARIO_CRITERIA_UPDATE")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")

frame:SetScript("OnEvent", function(self, event, criteriaID)
    if event == "SCENARIO_CRITERIA_UPDATE" then


        if criteriaID == 115538 then 
                addonTable.CustomEncounterBar(460693, 26, "首领激活")
                C_Timer.After(21, function()
                    PlaySoundFile(addonTable.GetMediaPath() .. "DaoShu5.ogg", DiGuaTimelineAudioHelper.audioChannel)
                end)
                C_Timer.After(22, function()
                    PlaySoundFile(addonTable.GetMediaPath() .. "DaoShu4.ogg", DiGuaTimelineAudioHelper.audioChannel)
                end)
                C_Timer.After(23, function()
                    PlaySoundFile(addonTable.GetMediaPath() .. "DaoShu3.ogg", DiGuaTimelineAudioHelper.audioChannel)
                end)
                C_Timer.After(24, function()
                    PlaySoundFile(addonTable.GetMediaPath() .. "DaoShu2.ogg", DiGuaTimelineAudioHelper.audioChannel)
                end)
                C_Timer.After(25, function()
                    PlaySoundFile(addonTable.GetMediaPath() .. "DaoShu1.ogg", DiGuaTimelineAudioHelper.audioChannel)
                end)
        elseif criteriaID == 116483 then 
            if not addonTable.isAudioDebounced then
                addonTable.isAudioDebounced = true
                PlaySoundFile(addonTable.GetMediaPath() .. "KuaiKaiJianShang.ogg", DiGuaTimelineAudioHelper.audioChannel)
                
                C_Timer.After(20, function()
                    addonTable.isAudioDebounced = false
                end)
            end

        elseif criteriaID == 115500 then 
            addonTable.XuChuFaShi = true

                        

        elseif criteriaID == 40361 then 
            addonTable.AKuErDaWang = true

        elseif criteriaID == 40365 then 
            addonTable.PaTeLaNvWang = true

        elseif criteriaID == 40367 then 
            addonTable.TiMaJiDaWang = false

        elseif criteriaID == 115501 then 
            addonTable.LuMangJianDuZhe = true

        elseif criteriaID == 40370 or criteriaID == 116488 or criteriaID == 115513 then 
            if C_ChallengeMode.GetActiveKeystoneInfo() and C_ChallengeMode.GetActiveKeystoneInfo() >= 2 and not addonTable.isAudioDebounced then
                addonTable.isAudioDebounced = true
                PlaySoundFile(addonTable.GetMediaPath() .. "DuoQuan.ogg", DiGuaTimelineAudioHelper.audioChannel)
                
                C_Timer.After(4, function()
                    addonTable.isAudioDebounced = false
                end)
            end

        elseif criteriaID == 113952 then 
            PlaySoundFile(addonTable.GetMediaPath() .. "DuoKaiDaQuan.ogg", DiGuaTimelineAudioHelper.audioChannel)
        end

    elseif event == "CHALLENGE_MODE_START" or event == "PLAYER_ENTERING_WORLD" then
        addonTable.XuChuFaShi = false
        addonTable.LuMangJianDuZhe = false
        addonTable.HaiGuShouLieXunMengLong = false
        addonTable.XueShiCiKe = false
        addonTable.TiMaJiDaWang = false
        addonTable.PaTeLaNvWang = false
        addonTable.isAudioDebounced = false
    end
end)