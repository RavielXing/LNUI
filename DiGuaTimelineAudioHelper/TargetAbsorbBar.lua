
local addonName, addonTable = ...

local UNIT = "boss1"            
local WIDTH, HEIGHT = 260, 32   
local POS_X, POS_Y = 0, 223     

local MAX_MODE = "keystone"

local KEYSTONE_BASE_LEVEL = 12       
local KEYSTONE_BASE_VALUE = 5000000  
local KEYSTONE_STEP = 0.09           

local VALUE_MAX = 5000000

local CAPTURE_WINDOW = 0.6
local USE_AURA_TRIGGER = true 

local HIDE_WHEN_NO_SHIELD = true

local DEBUG = false

local POLL_INTERVAL = 0.2

local bar, valueText, percentSign
local peak             
local captureUntil = 0 
local lastSig          
local fullW            
local lastPctOK        
local minW, maxW       
local anchorAllowed = false 
local lastAlphaInfo    
local probeOK = false  

local function StartCapture()
    captureUntil = GetTime() + CAPTURE_WINDOW
end

local function ApplySavedPosition(frame)
    local g = DiGuaTimelineAudioHelper
    local x = (g and g.targetAbsorbX) or POS_X
    local y = (g and g.targetAbsorbY) or POS_Y
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", x, y)
end

local function IsEnabled()
    local g = DiGuaTimelineAudioHelper
    return g ~= nil and g.targetAbsorbBarEnabled == true
end

local function CompareAbsorb(v)
    local ok, greater = pcall(function() return v > 0 end)
    if not ok then return nil end
    if greater then return true end
    return false
end

local keystoneLevel, keystoneValue
local function KeystoneMaxValue()
    local level = KEYSTONE_BASE_LEVEL
    if C_ChallengeMode and C_ChallengeMode.GetActiveKeystoneInfo then
        local ok, l = pcall(function()
            local v = C_ChallengeMode.GetActiveKeystoneInfo()
            if type(v) ~= "number" then return nil end
            if v < 0 then return nil end 
            return v
        end)
        if ok and l and l > 0 then level = l end
    end

    if level ~= keystoneLevel then 
        keystoneLevel = level
        local v = KEYSTONE_BASE_VALUE * (1 + KEYSTONE_STEP) ^ (level - KEYSTONE_BASE_LEVEL)
        if v < 1 then v = 1 end
        keystoneValue = v
    end
    return keystoneValue
end

local function CalibrateFullWidth()
    local ok, w = pcall(function()
        bar:SetMinMaxValues(0, 1)
        bar:SetValue(1)
        return bar:GetStatusBarTexture():GetWidth()
    end)
    if ok and w and w >= WIDTH * 0.5 and w <= WIDTH + 5 then fullW = w end
end

local function TryFillWidth()
    local ok, w = pcall(function()
        local width = bar:GetStatusBarTexture():GetWidth()
        if width < 0 then return 0 end 
        return width
    end)
    if ok and type(w) == "number" then return w end
    return nil
end

local function TrackWidth(w)
    if not w then return end
    if not minW or w < minW then minW = w end
    if not maxW or w > maxW then maxW = w end
end

local function WidthIsTrustworthy()
    return (minW and maxW and (maxW - minW) > 1) and true or false
end

local function TryPercentText(fillW)
    if not fillW or not fullW or fullW <= 0 then return nil end
    local ok, text = pcall(function()
        local p = fillW / fullW * 100
        if p < 0 then p = 0 elseif p > 100 then p = 100 end
        return string.format("%d%%", math.floor(p + 0.5))
    end)
    if ok then return text end
    return nil
end

local probe = CreateFrame("StatusBar", nil, UIParent)
probe:SetSize(100, 10)
probe:SetPoint("CENTER", UIParent, "CENTER", 0, -20000) 
probe:SetStatusBarTexture("Interface\\Buttons\\WHITE8x8")
probe:SetMinMaxValues(0, 1)
probe:SetValue(0)
probe:SetAlpha(0) 
probe:Show()      

local function CalibrateProbe()
    if probeOK then return end
    local ok, w = pcall(function()
        probe:SetMinMaxValues(0, 1)
        probe:SetValue(1)
        return probe:GetStatusBarTexture():GetWidth()
    end)
    if ok and w and w > 95 and w < 105 then probeOK = true end
end

local PCT_OPTIONS = {
    breakpointData = {
        {
            breakpoint = 0,
            abbreviation = "",
            abbreviationIsGlobal = false,
            significandDivisor = 1,
            fractionDivisor = 1,
        },
    },
}
local pctFormatOK 
local function InitPercentFormat()
    if pctFormatOK ~= nil then return end
    pctFormatOK = false
    local ok, sample = pcall(AbbreviateLargeNumbers, 45.2345, PCT_OPTIONS)
    if ok and type(sample) == "string" and not sample:find("%.") and not sample:find(",") then
        pctFormatOK = true
    end
end

local function ProbePercentText(absorb, maxValue)
    if not probeOK then return nil end
    InitPercentFormat()
    local ok, text = pcall(function()
        probe:SetMinMaxValues(0, maxValue or 1)
        probe:SetValue(absorb)
        local w = probe:GetStatusBarTexture():GetWidth()
        if pctFormatOK then return AbbreviateLargeNumbers(w, PCT_OPTIONS) end
        return AbbreviateNumbers(w) 
    end)
    if ok and type(text) == "string" then return text end
    return nil
end

local function Paint()
    if not bar then return end
    local absorb = UnitGetTotalAbsorbs(UNIT) or 0
    local hasShield = CompareAbsorb(absorb) 

    if hasShield == false then
        peak = nil 
    elseif hasShield == true then
        if peak == nil then
            peak = absorb
        else
            local ok, bigger = pcall(function() return absorb > peak end)
            if ok and bigger then peak = absorb end
        end
    elseif captureUntil > GetTime() then
        peak = absorb 
    end

    local maxValue
    if MAX_MODE == "peak" and peak then
        maxValue = peak
    elseif MAX_MODE == "keystone" then
        maxValue = KeystoneMaxValue()
    else
        maxValue = VALUE_MAX or UnitHealthMax(UNIT)
    end

    if not fullW then CalibrateFullWidth() end
    bar:SetMinMaxValues(0, maxValue or 1)
    bar:SetValue(absorb)

    local fillW = TryFillWidth()
    TrackWidth(fillW)

    if not probeOK then CalibrateProbe() end
    local pctText = ProbePercentText(absorb, maxValue)
    if not pctText then pctText = TryPercentText(fillW) end
    if pctText then
        valueText:SetText(pctText)
        if percentSign then percentSign:Show() end
        lastPctOK = true
    else
        valueText:SetText(AbbreviateNumbers(absorb))
        if percentSign then percentSign:Hide() end
        lastPctOK = false
    end

    if not HIDE_WHEN_NO_SHIELD then
        bar:SetAlpha(1)
    elseif hasShield == true then
        bar:SetAlpha(1)
    elseif hasShield == false then
        bar:SetAlpha(0)
    elseif fillW and WidthIsTrustworthy() then
        if fillW > 0.5 then bar:SetAlpha(1) else bar:SetAlpha(0) end
    else
        bar:SetAlpha(absorb)
    end

    if DEBUG then
        local sig = tostring(hasShield) .. "|" .. tostring(peak ~= nil)
            .. "|" .. (captureUntil > GetTime() and "cap" or "-")
            .. "|" .. tostring(lastPctOK) .. "|" .. tostring(fullW)
            .. "|" .. tostring(WidthIsTrustworthy())
        if sig ~= lastSig then
            lastSig = sig
            print("[护盾条] 值类型=" .. (hasShield == nil and "secret" or "普通数字")
                .. "，有盾=" .. tostring(hasShield)
                .. "，学到峰值=" .. tostring(peak ~= nil)
                .. "，采集窗口=" .. (captureUntil > GetTime() and "开" or "关")
                .. "，上限来源=" .. ((MAX_MODE == "peak" and peak) and "峰值" or "兜底")
                .. "，百分比=" .. (lastPctOK and "可用" or "不可用")
                .. "，满格像素=" .. tostring(fullW)
                .. "，当前填充=" .. tostring(fillW)
                .. "，宽度可信=" .. tostring(WidthIsTrustworthy())
                .. "，探针=" .. (probeOK and "可用" or "不可用"))
        end

        local alphaInfo
        local okA, a = pcall(function()
            local alpha = bar:GetAlpha()
            if alpha < 0 then return 0 end 
            return string.format("%.2f", alpha)
        end)
        alphaInfo = (okA and a) or "secret/读不到"
        if alphaInfo ~= lastAlphaInfo then
            lastAlphaInfo = alphaInfo
            print("[护盾条] alpha=" .. alphaInfo
                .. "（护盾值=" .. (hasShield == nil and "secret" or tostring(hasShield))
                .. "，填充宽=" .. tostring(fillW) .. "）")
        end
    end
end

local function Refresh()
    if not bar then return end
    if not IsEnabled() then
        bar:Hide()
        return
    end
    if UnitExists(UNIT) then
        bar:Show()
        Paint()
    else
        bar:Hide() 
    end
end

local function BuildBar()
    bar = CreateFrame("StatusBar", "DiGuaTargetAbsorbBar", UIParent, "BackdropTemplate")
    bar:SetSize(WIDTH, HEIGHT)
    ApplySavedPosition(bar)                 
    bar:SetFrameStrata("MEDIUM")
    bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8x8") 
    bar:SetStatusBarColor(0.34, 0.62, 0.80) 
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(0)
    bar:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    bar:SetBackdropColor(0, 0, 0, 0.35)    
    bar:SetBackdropBorderColor(0, 0, 0, 0.7) 

    valueText = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    valueText:SetPoint("CENTER", bar, "CENTER", 0, 0)
    valueText:SetTextColor(1, 1, 1)
    valueText:SetShadowColor(0, 0, 0, 1)
    valueText:SetShadowOffset(1, -1)

    percentSign = bar:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    percentSign:SetPoint("LEFT", valueText, "RIGHT", 1, 0)
    percentSign:SetText("%")
    percentSign:SetTextColor(1, 1, 1)
    percentSign:SetShadowColor(0, 0, 0, 1)
    percentSign:SetShadowOffset(1, -1)
    percentSign:Hide()

    bar:Hide()
    return bar
end

local moveFrame = CreateFrame("Frame", "DiGuaTargetAbsorbMoveFrame", UIParent, "BackdropTemplate")
moveFrame:SetSize(WIDTH, HEIGHT)
moveFrame:SetClampedToScreen(true)
moveFrame:EnableMouse(false)
moveFrame:SetMovable(false)
moveFrame:SetBackdrop({
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    tile = true,
    tileSize = 16,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
})
moveFrame:SetBackdropColor(0.25, 0.65, 1, 0.4) 
moveFrame.text = moveFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
moveFrame.text:SetPoint("CENTER")
moveFrame.text:SetText("boss1 护盾条")
moveFrame.text:SetTextColor(1, 1, 1, 0.9)
moveFrame.text:SetJustifyH("CENTER")
ApplySavedPosition(moveFrame)
moveFrame:Hide()

moveFrame:SetScript("OnMouseDown", function(self, button)
    if button == "LeftButton" and self:IsMovable() then
        self:StartMoving()
        self.isMoving = true
    end
end)
moveFrame:SetScript("OnMouseUp", function(self)
    if not self.isMoving then return end
    self:StopMovingOrSizing()
    self.isMoving = false
    local x, y = self:GetLeft() or 0, self:GetTop() or 0
    if addonTable.NormalizeFrameToUIParentCenter then
        x, y = addonTable.NormalizeFrameToUIParentCenter(self)
    end
    local g = DiGuaTimelineAudioHelper
    if g then g.targetAbsorbX, g.targetAbsorbY = x, y end
    if bar then ApplySavedPosition(bar) end
    print(string.format("|cff00ff00[DiGua]|r boss1 护盾条新位置已保存 (X: %d, Y: %d)", x, y))
end)

local function ShouldShowAnchor(isConsoleShown)
    if isConsoleShown == nil then
        isConsoleShown = (DiGuaTimelineMainFrame and DiGuaTimelineMainFrame:IsShown()) and true or false
    end
    if isConsoleShown ~= true then return false, "控制台没打开" end
    if not IsEnabled() then return false, "总开关关着" end
    return true, "控制台开着 + 总开关勾着"
end

local function ApplyAnchorVisibility(isConsoleShown)
    local on, reason = ShouldShowAnchor(isConsoleShown)
    if on == anchorAllowed and moveFrame:IsShown() == on then return end
    anchorAllowed = on
    moveFrame:EnableMouse(on)
    moveFrame:SetMovable(on)
    if on then moveFrame:Show() else moveFrame:Hide() end
    if DEBUG then print("[护盾条] 定位框=" .. (on and "显示" or "隐藏") .. "（" .. reason .. "）") end
end

function addonTable.RefreshTargetAbsorbAnchor(isConsoleShown)
    ApplyAnchorVisibility(isConsoleShown)
end

function addonTable.SetTargetAbsorbBarEnabled(on)
    if on then
        Refresh()
    else
        if bar then bar:Hide() end
        peak = nil 
    end
    ApplyAnchorVisibility()
end

local f = CreateFrame("Frame")
f:RegisterUnitEvent("UNIT_ABSORB_AMOUNT_CHANGED", UNIT) 
f:RegisterUnitEvent("UNIT_MAXHEALTH", UNIT)
if MAX_MODE == "peak" then                             
    f:RegisterUnitEvent("UNIT_AURA", UNIT)             
end
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("PLAYER_LOGIN")                        
f:RegisterEvent("PLAYER_REGEN_DISABLED")               
f:RegisterEvent("PLAYER_REGEN_ENABLED")                
f:RegisterEvent("INSTANCE_ENCOUNTER_ENGAGE_UNIT")      
if UNIT == "target" or UNIT == "focus" then            
    f:RegisterEvent("PLAYER_TARGET_CHANGED")
end

f:Show()

local pollAcc = 0
f:SetScript("OnUpdate", function(_, elapsed)
    pollAcc = pollAcc + elapsed
    if pollAcc < POLL_INTERVAL then return end
    pollAcc = 0
    Refresh()
    ApplyAnchorVisibility()
end)

f:SetScript("OnEvent", function(_, event, arg1, arg2)
    if event == "PLAYER_LOGIN" then
        ApplySavedPosition(moveFrame)
        if bar then ApplySavedPosition(bar) end
        return
    end

    if not bar then BuildBar() end

    if event == "UNIT_AURA" then
        if USE_AURA_TRIGGER and MAX_MODE == "peak" then
            local ok, hasHelpful = pcall(function()
                for _, aura in ipairs(arg2.addedAuras) do
                    if aura.isHelpful then return true end
                end
                return false
            end)
            if ok and hasHelpful then
                StartCapture()
                Refresh()
            end
        end
        return
    end

    if event == "PLAYER_REGEN_ENABLED" or event == "INSTANCE_ENCOUNTER_ENGAGE_UNIT" then
        peak = nil
        Refresh()
        return
    end


    Refresh()
end)
