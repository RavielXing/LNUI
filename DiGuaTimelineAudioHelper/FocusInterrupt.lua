local addonName, addonTable = ...
local frame = CreateFrame("Frame")

local lastPlayTime, PLAY_DEBOUNCE = 0, 0.8
local BAR_HEIGHT = 40 
local BAR_WIDTH = 240 
local BAR_FONT_SIZE = 20 

local castTimeFormatter = C_StringUtil and C_StringUtil.CreateNumericRuleFormatter and C_StringUtil.CreateNumericRuleFormatter()
if castTimeFormatter then
    castTimeFormatter:SetBreakpoints({
        { threshold = 0, step = 0.1, format = "%.1f" }, 
        { threshold = 1, step = 1, format = "%d" },     
    })
end

local CastBar = CreateFrame("Frame", "DiGuaFocusCastBarFrame", UIParent, "BackdropTemplate")
CastBar:SetSize(BAR_WIDTH, BAR_HEIGHT)
CastBar:SetPoint("CENTER", UIParent, "CENTER", 0, 260)
CastBar:SetClampedToScreen(true)
CastBar:EnableMouse(false)
CastBar:SetMovable(false)
CastBar:Hide()
CastBar:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", tile = true, tileSize = 16, edgeSize = 10, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
CastBar:SetBackdropColor(0, 0, 0, 0.7)
CastBar:SetBackdropBorderColor(0.3, 0.3, 0.3, 0.9)

local barFill = CreateFrame("StatusBar", nil, CastBar)
barFill:SetPoint("LEFT", CastBar, "LEFT", 4 + (BAR_HEIGHT - 5) + 1, 0) 
barFill:SetPoint("RIGHT", CastBar, "RIGHT", 0, 0)
barFill:SetPoint("TOP", CastBar, "TOP", 0, -1)
barFill:SetPoint("BOTTOM", CastBar, "BOTTOM", 0, 1)
barFill:SetStatusBarTexture("Interface\\Buttons\\WHITE8x8")
barFill:GetStatusBarTexture():SetDrawLayer("BACKGROUND")
barFill:SetStatusBarColor(0.35, 1, 0.35, 0.9)

local barName = barFill:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
barName:SetFont(STANDARD_TEXT_FONT, BAR_FONT_SIZE, "OUTLINE") 
barName:SetPoint("LEFT", CastBar, "LEFT", 42, 0)
barName:SetJustifyH("LEFT")
barName:SetTextColor(1, 1, 1, 1)

local barTime = barFill:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
barTime:SetFont(STANDARD_TEXT_FONT, BAR_FONT_SIZE, "OUTLINE") 
barTime:SetPoint("RIGHT", CastBar, "RIGHT", -8, 0)
barTime:SetJustifyH("RIGHT")
barTime:SetTextColor(1, 1, 1, 1)

local barIcon = CastBar:CreateTexture(nil, "ARTWORK")
barIcon:SetSize(BAR_HEIGHT - 5, BAR_HEIGHT - 5)
barIcon:SetPoint("LEFT", CastBar, "LEFT", 4, 0)
barIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
barIcon:SetDrawLayer("ARTWORK", 7)
barIcon:SetTexture(132117)

local MoveFrame = CreateFrame("Frame", "DiGuaFocusCastBarMoveFrame", UIParent, "BackdropTemplate")
MoveFrame:SetSize(BAR_WIDTH, BAR_HEIGHT)
MoveFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 260)
MoveFrame:SetClampedToScreen(true)
MoveFrame:EnableMouse(false)
MoveFrame:SetMovable(false)
MoveFrame:Hide()
MoveFrame:SetBackdrop({ bgFile = "Interface\\Tooltips\\UI-Tooltip-Background", tile = true, tileSize = 16, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
MoveFrame:SetBackdropColor(0.25, 0.65, 1, 0.4)
MoveFrame.text = MoveFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
MoveFrame.text:SetPoint("CENTER")
MoveFrame.text:SetText("焦点特定技能施法条")
MoveFrame.text:SetTextColor(1, 1, 1, 0.9)
MoveFrame.text:SetDrawLayer("OVERLAY", 7)
MoveFrame.text:SetJustifyH("CENTER")

local castingActive, placeholderActive = false, false

local function GetFocusCastInfo()
    local duration = UnitCastingDuration("focus")
    if duration then
        local name, _, texture = UnitCastingInfo("focus")
        return name, texture, duration
    end
    duration = UnitChannelDuration("focus")
    if duration then
        local name, _, texture = UnitChannelInfo("focus")
        return name, texture, duration
    end
    return nil, nil, nil
end

local function EndFocusCastDisplay()
    castingActive = false
    CastBar:Hide()
    if placeholderActive then MoveFrame:Show() else MoveFrame:Hide() end
end

local function UpdateFocusCastBar()
    if not castingActive then return end
    local name, texture, duration = GetFocusCastInfo()
    if not duration then
        EndFocusCastDisplay()
        return
    end
    barName:SetText(name or "") 
    if texture then barIcon:SetTexture(texture) end
    if barFill.SetTimerDuration then
        barFill:SetTimerDuration(duration) 
    else
        barFill:SetMinMaxValues(0, duration:GetTotalDuration())
        barFill:SetValue(duration:GetElapsedDuration())
    end
    if castTimeFormatter and duration.FormatRemainingDuration then
        barTime:SetText(duration:FormatRemainingDuration(castTimeFormatter)) 
    else
        barTime:SetText(duration:GetRemainingDuration()) 
    end
    barFill:SetStatusBarColor(0.35, 1, 0.35, 0.9)
end

local function ShowFocusCastBar()
    castingActive = true
    if not (DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.focusCastBarEnabled) then return end
    MoveFrame:Hide()
    CastBar:Show()
    UpdateFocusCastBar()
end

local function HideFocusCastBar()
    EndFocusCastDisplay()
end

function addonTable.RefreshFocusCastBarState(isConsoleShown)
    if not DiGuaTimelineAudioHelper then return end
    placeholderActive = isConsoleShown and DiGuaTimelineAudioHelper.focusCastBarEnabled
    MoveFrame:EnableMouse(placeholderActive)
    MoveFrame:SetMovable(placeholderActive)
    if castingActive then
        MoveFrame:Hide()
    elseif placeholderActive then
        MoveFrame:Show()
    else
        MoveFrame:Hide()
    end
end

MoveFrame:SetScript("OnMouseDown", function(self, button)
    if button == "LeftButton" and self:IsMovable() then
        self:StartMoving()
        self.isMoving = true
    end
end)
MoveFrame:SetScript("OnMouseUp", function(self)
    if not self.isMoving then return end
    self:StopMovingOrSizing()
    self.isMoving = false
    local x, y = addonTable.NormalizeFrameToUIParentCenter(self)
    if DiGuaTimelineAudioHelper then
        DiGuaTimelineAudioHelper.focusCastBarX, DiGuaTimelineAudioHelper.focusCastBarY = x, y
    end
    CastBar:ClearAllPoints()
    CastBar:SetPoint("CENTER", UIParent, "CENTER", x, y)
    print(string.format("|cff00ff00[DiGua]|r 焦点特定技能施法条新位置已保存 (X: %d, Y: %d)", x, y))
end)

CastBar:SetScript("OnUpdate", function(self, elapsed)
    self._t = (self._t or 0) + elapsed
    if self._t < 0.05 then return end
    self._t = 0
    UpdateFocusCastBar()
end)

local positionFrame = CreateFrame("Frame")
positionFrame:RegisterEvent("PLAYER_LOGIN")
positionFrame:SetScript("OnEvent", function()
    if not DiGuaTimelineAudioHelper then return end
    if DiGuaTimelineAudioHelper.focusCastBarX and DiGuaTimelineAudioHelper.focusCastBarY then
        local x, y = DiGuaTimelineAudioHelper.focusCastBarX, DiGuaTimelineAudioHelper.focusCastBarY
        CastBar:ClearAllPoints()
        CastBar:SetPoint("CENTER", UIParent, "CENTER", x, y)
        MoveFrame:ClearAllPoints()
        MoveFrame:SetPoint("CENTER", UIParent, "CENTER", x, y)
    end
    if addonTable.RefreshFocusCastBarState then
        addonTable.RefreshFocusCastBarState(DiGuaTimelineMainFrame and DiGuaTimelineMainFrame:IsShown() or false)
    end
end)

local function PlayFocusInterruptSound()
    if not (DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.focusCastBarEnabled) then return end
    ShowFocusCastBar()
    if addonTable.IsInterruptOnCooldown and addonTable.IsInterruptOnCooldown() then return end
    local now = GetTime()
    if now - lastPlayTime < PLAY_DEBOUNCE then return end
    lastPlayTime = now
    PlaySoundFile(addonTable.GetMediaPath() .. "JiaoDianDaDuan.ogg", DiGuaTimelineAudioHelper.audioChannel)
end

frame:RegisterEvent("UNIT_SPELLCAST_START")
frame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START")
frame:SetScript("OnEvent", function(self, event, unitTarget)
    if event ~= "UNIT_SPELLCAST_START" and event ~= "UNIT_SPELLCAST_CHANNEL_START" then return end
    if unitTarget == "focus" then HideFocusCastBar() end
    if unitTarget == "focus" and UnitCanAttack("player", "focus")
        and select(8, GetInstanceInfo()) == 2993
        and (C_Map.GetBestMapForUnit("player") or 0) == 2588
        and IsIndoors() == false
        and UnitLevel("focus") == UnitLevel("player")
        and UnitPowerType("focus") == 0
        and UnitClassification("focus") == "elite"
        and UnitIsLieutenant("focus") == false
        and not select(2, UnitCreatureFamily("focus"))
        and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false
        and not UnitSpellTargetName("focus")
    then PlayFocusInterruptSound() return end

    if unitTarget == "focus" and UnitCanAttack("player", "focus")
        and select(8, GetInstanceInfo()) == 2521
        and (C_Map.GetBestMapForUnit("player") or 0) == 2094
        and IsIndoors() == false
        and UnitLevel("focus") == UnitLevel("player") + 1
        and UnitPowerType("focus") == 0
        and UnitClassification("focus") == "elite"
        and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true
        and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true
        and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false
        and UnitSpellTargetName("focus")
        and UnitGroupRolesAssigned("player") ~= "HEALER"
    then PlayFocusInterruptSound() return end

    if unitTarget == "focus" and UnitCanAttack("player", "focus")
        and select(8, GetInstanceInfo()) == 2521
        and (C_Map.GetBestMapForUnit("player") or 0) == 2095
        and IsIndoors() == true
        and UnitLevel("focus") == UnitLevel("player")
        and UnitPowerType("focus") == 0
        and UnitClassification("focus") == "elite"
        and not select(2, UnitCreatureFamily("focus"))
        and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false
        and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false
        and UnitSpellTargetName("focus")
    then PlayFocusInterruptSound() return end


    if unitTarget == "focus" and UnitCanAttack("player", "focus")
        and select(8, GetInstanceInfo()) == 2923
        and UnitLevel("focus") == UnitLevel("player")
        and UnitPowerType("focus") == 1
        and UnitClassification("focus") == "elite"
        and not select(2, UnitCreatureFamily("focus"))
        and not UnitSpellTargetName("focus")
        and UnitGroupRolesAssigned("player") ~= "HEALER"
    then PlayFocusInterruptSound() return end


    if unitTarget == "focus" and UnitCanAttack("player", "focus")
        and select(8, GetInstanceInfo()) == 2923
        and UnitLevel("focus") == UnitLevel("player") + 1
        and UnitPowerType("focus") == 0
        and UnitClassification("focus") == "elite"
        and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false
        and not UnitSpellTargetName("focus")
        and addonTable.XuChuFaShi == false
        and UnitGroupRolesAssigned("player") ~= "HEALER"
    then PlayFocusInterruptSound() return end

    if unitTarget == "focus" and UnitCanAttack("player", "focus")
        and select(8, GetInstanceInfo()) == 2923
        and (C_Map.GetBestMapForUnit("player") or 0) == 2572
        and IsIndoors() == false
        and UnitLevel("focus") == UnitLevel("player")
        and UnitPowerType("focus") == 1
        and UnitClassification("focus") == "elite"
        and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false
        and not UnitSpellTargetName("focus")
        and UnitGroupRolesAssigned("player") ~= "HEALER"
    then PlayFocusInterruptSound() return end

    if unitTarget == "focus" and UnitCanAttack("player", "focus")
        and select(8, GetInstanceInfo()) == 2923
        and (C_Map.GetBestMapForUnit("player") or 0) == 2572
        and IsIndoors() == false
        and UnitLevel("focus") == UnitLevel("player")
        and UnitPowerType("focus") == 1
        and UnitClassification("focus") == "elite"
        and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true
        and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false
        and not UnitSpellTargetName("focus")
        and UnitGroupRolesAssigned("player") ~= "HEALER"
    then PlayFocusInterruptSound() return end

    if unitTarget == "focus" and UnitCanAttack("player", "focus")
        and select(8, GetInstanceInfo()) == 1762
        and (C_Map.GetBestMapForUnit("player") or 0) == 1004
        and UnitLevel("focus") == UnitLevel("player") + 1
        and UnitPowerType("focus") == 0
        and UnitClassification("focus") == "elite"
        and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == false
        and not UnitSpellTargetName("focus")
        and UnitGroupRolesAssigned("player") ~= "HEALER"
    then PlayFocusInterruptSound() return end

    if unitTarget == "focus" and UnitCanAttack("player", "focus")
        and select(8, GetInstanceInfo()) == 2859
        and (C_Map.GetBestMapForUnit("player") or 0) == 2500
        and IsIndoors() == false
        and UnitLevel("focus") == UnitLevel("player")
        and UnitPowerType("focus") == 0
        and UnitClassification("focus") == "elite"
        and not select(2, UnitCreatureFamily("focus"))
        and not UnitSpellTargetName("focus")
        and UnitGroupRolesAssigned("player") ~= "HEALER"
        and C_ChallengeMode.GetActiveKeystoneInfo()
        and C_ChallengeMode.GetActiveKeystoneInfo() >= 12
    then PlayFocusInterruptSound() return end

    if unitTarget == "focus" and UnitCanAttack("player", "focus")
        and select(8, GetInstanceInfo()) == 2859
        and (C_Map.GetBestMapForUnit("player") or 0) == 2500
        and IsIndoors() == false
        and UnitLevel("focus") == UnitLevel("player")
        and UnitPowerType("focus") == 1
        and UnitClassification("focus") == "elite"
        and not select(2, UnitCreatureFamily("focus"))
        and not UnitSpellTargetName("focus")
        and UnitGroupRolesAssigned("player") ~= "HEALER"
        and C_ChallengeMode.GetActiveKeystoneInfo()
        and C_ChallengeMode.GetActiveKeystoneInfo() >= 12
    then PlayFocusInterruptSound() return end


    if unitTarget == "focus" and UnitCanAttack("player", "focus")
        and select(8, GetInstanceInfo()) == 2825 
        and IsIndoors() == false 
        and UnitLevel("focus") == UnitLevel("player")
        and UnitPowerType("focus") == 0
        and UnitClassification("focus") == "elite" 
        and not select(2, UnitCreatureFamily("focus")) 
        and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false 
        and not UnitSpellTargetName("focus") 
        and UnitGroupRolesAssigned("player") ~= "HEALER"
    then PlayFocusInterruptSound() return end


    if unitTarget == "focus" and UnitCanAttack("player", "focus")
        and select(8, GetInstanceInfo()) == 2825
        and (C_Map.GetBestMapForUnit("player") or 0) == 2514
        and IsIndoors() == false
        and UnitLevel("focus") == UnitLevel("player")
        and UnitPowerType("focus") == 0
        and UnitClassification("focus") == "elite"
        and select(2, UnitCreatureFamily("focus"))
        and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true
        and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == false
        and not UnitSpellTargetName("focus")
        and UnitGroupRolesAssigned("player") ~= "HEALER"
    then PlayFocusInterruptSound() return end

    if unitTarget == "focus" and UnitCanAttack("player", "focus")
        and select(8, GetInstanceInfo()) == 2825 
        and (C_Map.GetBestMapForUnit("player") or 0) == 2513 
        and IsIndoors() == false 
        and UnitLevel("focus") == UnitLevel("player")
        and UnitPowerType("focus") == 0
        and UnitClassification("focus") == "elite" 
        and not select(2, UnitCreatureFamily("focus")) 
        and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == true 
        and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == true 
        and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == false 
        and UnitSpellTargetName("focus") 
        and UnitGroupRolesAssigned("player") ~= "HEALER"
    then PlayFocusInterruptSound() return end

end)
