
local addonName, addonTable = ...

local nameplateTexts = {}

local ASSASSIN_COUNT, ASSASSIN_WINDOW = 4, 2.0
local assassinCount, assassinBatchStart = 0, 0

local function DisplayNameplateText(u, textToDisplay)
    if not (DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.nameplateTotemTextEnabled) then
        return
    end

    local plate = C_NamePlate.GetNamePlateForUnit(u)
    if not plate then return end

    if not nameplateTexts[plate] then
        local fontString = plate:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        fontString:SetFont(STANDARD_TEXT_FONT, 45, "OUTLINE")
        fontString:SetTextColor(1, 1, 1, 1)
        fontString:SetShadowColor(0, 0, 0, 1)
        fontString:SetPoint("TOP", plate, "BOTTOM", 0, 0)
        
        nameplateTexts[plate] = fontString
    end

    local textObj = nameplateTexts[plate]
    textObj:SetText(textToDisplay or "")
    textObj:Show()
end

function addonTable.SetNameplateTotemTextEnabled(enabled)
    if enabled then return end
    for plate, textObj in pairs(nameplateTexts) do
        if textObj and textObj.Hide then textObj:Hide() end
    end
end

local frame = CreateFrame("Frame")

frame:RegisterEvent("NAME_PLATE_UNIT_ADDED")
frame:RegisterEvent("NAME_PLATE_UNIT_REMOVED")

frame:SetScript("OnEvent", function(self, event, ...)
    if event == "NAME_PLATE_UNIT_ADDED" then

        local unitTarget = ... 
        





        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1762 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004 
            and (GetSubZoneText() == "达哈基圣墓" or GetSubZoneText() == "達哈茲之墓") 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player") + 1
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and select(2, UnitCreatureFamily(unitTarget)) 
            then 
            addonTable.HaiGuShouLieXunMengLong = true
            end



        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1762 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004 
            and (GetSubZoneText() == "达哈基圣墓" or GetSubZoneText() == "達哈茲之墓")
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "elite" 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            then
            local now = GetTime()
            if now - assassinBatchStart > ASSASSIN_WINDOW then
                assassinBatchStart, assassinCount = now, 0 
            end
            assassinCount = assassinCount + 1
            if assassinCount >= ASSASSIN_COUNT then
                assassinBatchStart, assassinCount = now, 0 
                addonTable.XueShiCiKe = true
                C_Timer.After(9.7, function()
                    PlaySoundFile(addonTable.GetMediaPath() .. "WuMiaoHouAOE.ogg", DiGuaTimelineAudioHelper.audioChannel)
                end)
                if UnitGroupRolesAssigned("player") ~= "DAMAGER" then
                    addonTable.CustomEncounterBar(1394887, 8.4, "坦克流血", unitTarget)
                end
                addonTable.CustomEncounterBar(132334, 15.7, "大怪吸血", unitTarget)
            end
            end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2825 
            and (C_Map.GetBestMapForUnit("player") or 0) == 2513 
            and IsIndoors() == false 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "normal" 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false 
            then
            
            DisplayNameplateText(unitTarget, "图\n腾")

            if not addonTable.isAudioDebounced then
                addonTable.isAudioDebounced = true
                
                PlaySoundFile(addonTable.GetMediaPath() .. "ZhuanHuoTuTeng.ogg", DiGuaTimelineAudioHelper.audioChannel)
                
                local debounceInterval = 2.0 
                C_Timer.After(debounceInterval, function()
                    addonTable.isAudioDebounced = false
                end)
            end
        end

        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 2923 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "normal" 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and C_ChallengeMode.GetActiveKeystoneInfo() 
            and C_ChallengeMode.GetActiveKeystoneInfo() >= 2
            then
            
            DisplayNameplateText(unitTarget, "图\n腾")

            if not addonTable.isAudioDebounced then
                addonTable.isAudioDebounced = true
                
                PlaySoundFile(addonTable.GetMediaPath() .. "ZhuanHuoTuTeng.ogg", DiGuaTimelineAudioHelper.audioChannel)
                
                local debounceInterval = 2.0 
                C_Timer.After(debounceInterval, function()
                    addonTable.isAudioDebounced = false
                end)
            end

        end
        
        if unitTarget and unitTarget:find("nameplate") and UnitCanAttack("player", unitTarget) 
            and select(8, GetInstanceInfo()) == 1762 
            and (C_Map.GetBestMapForUnit("player") or 0) == 1004 
            and IsIndoors() == true 
            and UnitLevel(unitTarget) == UnitLevel("player")
            and UnitPowerType(unitTarget) == 1
            and UnitClassification(unitTarget) == "normal" 
            and not select(2, UnitCreatureFamily(unitTarget)) 
            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false 
            and addonTable.GetEncounterID() == 0
            then
            
            DisplayNameplateText(unitTarget, "图\n腾")

            if not addonTable.isAudioDebounced then
                addonTable.isAudioDebounced = true
                
                PlaySoundFile(addonTable.GetMediaPath() .. "ZhuanHuoTuTeng.ogg", DiGuaTimelineAudioHelper.audioChannel)
                
                local debounceInterval = 2.0 
                C_Timer.After(debounceInterval, function()
                    addonTable.isAudioDebounced = false
                end)
            end
        end

    elseif event == "NAME_PLATE_UNIT_REMOVED" then
        local unitTarget = ...
        local plate = C_NamePlate.GetNamePlateForUnit(unitTarget)
        if plate and nameplateTexts[plate] then
            nameplateTexts[plate]:Hide()
        end
    end
end)