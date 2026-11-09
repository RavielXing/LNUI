
local addonName, addonTable = ...

local frame = CreateFrame("Frame")

local BLOODLUST_DEBUFFS = {
    [57723] = true,  
    [57724] = true,  
    [80354] = true,  
    [95809] = true,  
    [160455] = true, 
    [264689] = true, 
    [390435] = true, 
}

local isBloodlustActive = false 
local savedInstanceID = nil 
local lastBloodlustOpenSoundTime = 0 

local function CheckPlayerHasDebuff()
    for spellID in pairs(BLOODLUST_DEBUFFS) do
        local aura = C_UnitAuras.GetPlayerAuraBySpellID(spellID)
        if aura then
            return true
        end
    end
    return false
end

frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("UNIT_AURA")
frame:RegisterEvent("CHALLENGE_MODE_START") 
frame:RegisterEvent("PLAYER_DIFFICULTY_CHANGED") 

frame:SetScript("OnEvent", function(self, event, ...)
    local _, instanceType = GetInstanceInfo()
    if instanceType == "raid" then
        if not CheckPlayerHasDebuff() then
            isBloodlustActive = false
            savedInstanceID = nil
        end
        return 
    end

    if event == "UNIT_AURA" then
        local unit = ...
        if unit ~= "player" then return end
        
        local hasDebuffRightNow = CheckPlayerHasDebuff()
        
        local MEDIA_PATH = addonTable.GetMediaPath and addonTable.GetMediaPath() or ""
        local audioChannel = DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.audioChannel or "Master"
        
        if hasDebuffRightNow and not isBloodlustActive then
            isBloodlustActive = true
            local _, _, _, _, _, _, _, currentInstanceID = GetInstanceInfo()
            savedInstanceID = currentInstanceID
            if DiGuaTimelineAudioHelper.bloodlustOpenSound
                and (GetTime() - lastBloodlustOpenSoundTime) >= 570
                and savedInstanceID == currentInstanceID
                and C_ChallengeMode.GetActiveKeystoneInfo() and C_ChallengeMode.GetActiveKeystoneInfo() >= 2 then
                lastBloodlustOpenSoundTime = GetTime()
                PlaySoundFile(MEDIA_PATH .. "ShiXueKaiQi.ogg", audioChannel)
            end
            
        elseif not hasDebuffRightNow and isBloodlustActive then
            C_Timer.After(0.4, function()
                if CheckPlayerHasDebuff() then return end
                
                if isBloodlustActive then
                    local _, freshInstanceType, _, _, _, _, _, freshInstanceID = GetInstanceInfo()
                    if freshInstanceType == "raid" then return end
                    
                    if savedInstanceID == freshInstanceID and C_ChallengeMode.GetActiveKeystoneInfo() and C_ChallengeMode.GetActiveKeystoneInfo() >= 2 then
                        PlaySoundFile(MEDIA_PATH .. "ShiXueHaoLe.ogg", audioChannel)
                    end
                    
                    isBloodlustActive = false
                    savedInstanceID = nil 
                end
            end)
        end

    elseif event == "CHALLENGE_MODE_START" or event == "PLAYER_DIFFICULTY_CHANGED" then
        if not CheckPlayerHasDebuff() then
            isBloodlustActive = false
            savedInstanceID = nil
        end
        
    elseif event == "ADDON_LOADED" then
        local loadedAddon = ...
        if loadedAddon ~= addonName then return end
        
        if CheckPlayerHasDebuff() then
            isBloodlustActive = true
            local _, _, _, _, _, _, _, currentInstanceID = GetInstanceInfo()
            savedInstanceID = currentInstanceID
        else
            isBloodlustActive = false
            savedInstanceID = nil
        end
        self:UnregisterEvent("ADDON_LOADED")
    end
end)