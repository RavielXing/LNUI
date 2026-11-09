
local addonName, addonTable = ...

local function IsFocusLikeUnit(unit)
    if not unit or unit == "" then return false end
    if not (UnitExists("focus") and UnitCanAttack("player", "focus")) then return false end

    if UnitLevel(unit) ~= UnitLevel("focus") then return false end
    if UnitPowerType(unit) ~= UnitPowerType("focus") then return false end
    if UnitClassification(unit) ~= UnitClassification("focus") then return false end
    if (not not UnitIsLieutenant(unit)) ~= (not not UnitIsLieutenant("focus")) then return false end
    if (not not select(2, UnitCreatureFamily(unit))) ~= (not not select(2, UnitCreatureFamily("focus"))) then return false end
    if (not not UnitSpellTargetName(unit)) ~= (not not UnitSpellTargetName("focus")) then return false end
    return true
end

function addonTable.ShouldWarnInterruptWithFocus(unit)
    local db = DiGuaTimelineAudioHelper
    if db and db.interruptIgnoreFocus then
        if db.focusCastBarEnabled and IsFocusLikeUnit(unit) then
            return false
        end
        return true
    end
    return not UnitExists("focus")
end

function addonTable.FindBestVoice()
    local ttsVoices = C_VoiceChat.GetTtsVoices()
    
    if not ttsVoices then 
        return 0 
    end
    
    for _, v in ipairs(ttsVoices) do
        if v.name and v.name:find("Huihui") then
            return v.voiceID
        end
    end
    
    if ttsVoices[1] and ttsVoices[1].voiceID then
        return ttsVoices[1].voiceID
    end

    return 0
end

function addonTable.GetPlayerRole()
    local spec = GetSpecialization()
    local role = spec and GetSpecializationRole(spec)

    if role and role ~= "NONE" then
        return role
    end

    return UnitGroupRolesAssigned("player")
end

function addonTable.GetPlayerSpecID()
    local specIndex = GetSpecialization()
    if not specIndex then return nil end
    return select(1, GetSpecializationInfo(specIndex))
end

function addonTable.GetPlayerClass()
    return UnitClassBase("player")
end

addonTable.TankSpecExemptions = {
    [66] = true,
    [268] = true,
}

function addonTable.IsNonTankOrExemptTank()
    if UnitGroupRolesAssigned("player") ~= "TANK" then return true end
    return addonTable.TankSpecExemptions[addonTable.GetPlayerSpecID()] == true
end

addonTable.SpecPosition = {
    melee = {
        70, 
        71, 
        72, 
        103, 
        251, 
        252, 
        259, 
        260, 
        261, 
        263, 
        269, 
        577, 
        255, 
        66, 
        73, 
        104, 
        250, 
        268, 
        581, 
        65, 
        270, 
    },
    ranged = {
        62, 
        63, 
        64, 
        102, 
        253, 
        254, 
        258, 
        262, 
        265, 
        266, 
        267, 
        1467, 
        1473, 
        1480, 
        105, 
        256, 
        257, 
        264, 
        1468, 
    },
}

function addonTable.GetSpecPosition(specID)
    if not specID then
        local specIndex = GetSpecialization()
        if not specIndex then return nil end
        specID = select(1, GetSpecializationInfo(specIndex))
    end
    for _, id in ipairs(addonTable.SpecPosition.melee) do
        if id == specID then return "MELEE" end
    end
    for _, id in ipairs(addonTable.SpecPosition.ranged) do
        if id == specID then return "RANGED" end
    end
    return nil
end

function addonTable.PlayAudioSequence(...)
    local args = {...}
    local totalDelay = 0 

    for i = 1, #args, 2 do
        local delay = tonumber(args[i])
        local fileName = args[i+1]

        if delay and fileName then
            totalDelay = totalDelay + delay 
            
            C_Timer.After(totalDelay, function()
                PlaySoundFile(addonTable.GetMediaPath() .. fileName, DiGuaTimelineAudioHelper.audioChannel)
                
            end)
        end
    end
end

local FIXED_DEFAULT_PATH_SOUNDS = {
    ["alarmbeep.ogg"] = true,
    ["jingbao.ogg"]   = true,
    ["bubu.ogg"]      = true,
}

local FIXED_OVERRIDE_EXEMPT_PACK_KEYWORDS = {
    "TTNX", 
    "YAGI", 
}

local function IsFixedOverrideExempt()
    local packName = addonTable.GetVoicePackName and addonTable.GetVoicePackName()
    if not packName then return false end
    local upperName = string.upper(packName)
    for _, keyword in ipairs(FIXED_OVERRIDE_EXEMPT_PACK_KEYWORDS) do
        if string.find(upperName, keyword, 1, true) then return true end
    end
    return false
end

local function IsAddonSoundMuted()
    local db = DiGuaTimelineAudioHelper
    return db ~= nil and db.enabled == false
end

function addonTable.GetSoundFullPath(fileName)
    local path
    if (not IsAddonSoundMuted()) and FIXED_DEFAULT_PATH_SOUNDS[fileName:lower()] and not IsFixedOverrideExempt() then
        local defaultPath = addonTable.GetDefaultMediaPath and addonTable.GetDefaultMediaPath()
        path = defaultPath and (defaultPath .. fileName) or nil
    end
    if not path then
        local mediaPath = addonTable.GetMediaPath()
        if mediaPath == nil and addonTable.GetDefaultMediaPath then
            mediaPath = addonTable.GetDefaultMediaPath()
        end
        path = mediaPath and (mediaPath .. fileName) or nil
    end
    return addonTable.ResolveVoicePackFallback(path) or path
end


local VOICE_PROBE_PRESENT = "DaoShu5.ogg"            
local VOICE_PROBE_ABSENT  = "__DiGuaVoiceProbe__.ogg" 

local voiceProbe = {
    available = false, 
    fn        = nil,   
    name      = nil,   
    attempts  = 0,     
}
local voiceExistCache   = {} 
local voiceResolveCache = {} 

local function ProbeByIsKnownFile(path)
    if type(C_UIFileAsset) ~= "table" or type(C_UIFileAsset.IsKnownFile) ~= "function" then return nil end
    local ok, res = pcall(C_UIFileAsset.IsKnownFile, path)
    if ok and type(res) == "boolean" then return res end
    return nil
end

local function ProbeByIsLooseFile(path)
    if type(C_UIFileAsset) ~= "table" or type(C_UIFileAsset.IsLooseFile) ~= "function" then return nil end
    local ok, res = pcall(C_UIFileAsset.IsLooseFile, path)
    if ok and type(res) == "boolean" then return res end
    return nil
end

local function ProbeByGetFileID(path)
    if type(C_UIFileAsset) ~= "table" or type(C_UIFileAsset.GetFileID) ~= "function" then return nil end
    local ok, res = pcall(C_UIFileAsset.GetFileID, path)
    if not ok then return nil end
    return res ~= nil
end

local function ProbeByGetFileIDFromPath(path)
    if type(GetFileIDFromPath) ~= "function" then return nil end
    local ok, res = pcall(GetFileIDFromPath, path)
    if not ok then return nil end
    return res ~= nil and res ~= 0
end

local VOICE_PROBE_FUNCS = {
    { name = "C_UIFileAsset.IsKnownFile",    fn = ProbeByIsKnownFile },
    { name = "C_UIFileAsset.IsLooseFile",    fn = ProbeByIsLooseFile },
    { name = "C_UIFileAsset.GetFileID",      fn = ProbeByGetFileID },
    { name = "GetFileIDFromPath",            fn = ProbeByGetFileIDFromPath },
}

local function EnsureVoiceFileProbe()
    if voiceProbe.available then return true end
    if voiceProbe.attempts >= 5 then return false end 
    voiceProbe.attempts = voiceProbe.attempts + 1

    local base = addonTable.GetDefaultMediaPath and addonTable.GetDefaultMediaPath()
    if not base then return false end
    local presentPath = base .. VOICE_PROBE_PRESENT
    local absentPath  = base .. VOICE_PROBE_ABSENT

    for _, probe in ipairs(VOICE_PROBE_FUNCS) do
        if probe.fn(presentPath) == true and probe.fn(absentPath) == false then
            voiceProbe.available = true
            voiceProbe.fn = probe.fn
            voiceProbe.name = probe.name
            return true
        end
    end
    return false
end

function addonTable.IsVoiceFileProbeAvailable()
    return EnsureVoiceFileProbe()
end

function addonTable.IsSoundFileExist(fullPath)
    if type(fullPath) ~= "string" or fullPath == "" then return nil end
    local cached = voiceExistCache[fullPath]
    if cached ~= nil then return cached end
    if not EnsureVoiceFileProbe() then return nil end
    local ok, res = pcall(voiceProbe.fn, fullPath)
    if not ok or type(res) ~= "boolean" then return nil end
    voiceExistCache[fullPath] = res
    return res
end

function addonTable.ClearVoiceFallbackCache()
    voiceExistCache = {}
    voiceResolveCache = {}
end

function addonTable.ResolveVoicePackFallback(path)
    if type(path) ~= "string" or path == "" then return nil end

    local packName = addonTable.GetVoicePackName and addonTable.GetVoicePackName()
    if not packName then return nil end                                   
    local packPrefix = "Interface\\AddOns\\" .. packName .. "\\Media\\"
    if path:sub(1, #packPrefix) ~= packPrefix then return nil end         

    local db = DiGuaTimelineAudioHelper
    if db and db.enabled == false then return nil end                    
    if not EnsureVoiceFileProbe() then return nil end                     

    local fileName = path:sub(#packPrefix + 1)
    if fileName == "" or fileName:find("\\", 1, true) then return nil end

    local base = addonTable.GetDefaultMediaPath and addonTable.GetDefaultMediaPath()
    if not base then return nil end
    local basePath = base .. fileName

    local cache = voiceResolveCache[packName]
    if not cache then cache = {}; voiceResolveCache[packName] = cache end
    local decided = cache[fileName]
    if decided == "base" then return basePath end
    if decided == "pack" then return nil end

    if addonTable.IsSoundFileExist(path) ~= false then
        cache[fileName] = "pack"
        return nil
    end
    if addonTable.IsSoundFileExist(basePath) == false then
        cache[fileName] = "pack"
        return nil
    end

    cache[fileName] = "base"
    return basePath
end

if type(PlaySoundFile) == "function" and not addonTable._voiceFallbackPatched then
    local rawPlaySoundFile = PlaySoundFile
    addonTable.RawPlaySoundFile = rawPlaySoundFile
    PlaySoundFile = function(soundFile, ...)
        if type(soundFile) == "string" then
            local ok, resolved = pcall(addonTable.ResolveVoicePackFallback, soundFile)
            if ok and resolved then soundFile = resolved end
        end
        return rawPlaySoundFile(soundFile, ...)
    end
    addonTable._voiceFallbackPatched = true
end

function addonTable.IsMobTargetAndPlayerFingerprintMatch(mobToken)
    local targetToken = mobToken .. "target"
    
    if not UnitExists(targetToken) then
        return false
    elseif not UnitIsPlayer(targetToken) then
        local npcName = UnitName(targetToken) or "未知单位"
        return false
    end

    local sameServer = UnitIsSameServer(targetToken)
    if not sameServer then
        return false
    end
    
    
    local targetPowerID, targetPowerToken = UnitPowerType(targetToken)
    local playerPowerID, playerPowerToken = UnitPowerType("player")
        
    if targetPowerID ~= playerPowerID then
        return false
    end

    local targetIsCasting = (UnitCastingInfo(targetToken) or UnitChannelInfo(targetToken)) and true or false
    local playerIsCasting = (UnitCastingInfo("player") or UnitChannelInfo("player")) and true or false
    
    if targetIsCasting ~= playerIsCasting then
        return false
    end
    
    return true
end


function addonTable.GetTopWidgetText()
    local container = UIWidgetTopCenterContainerFrame
    if not container or not container.widgetFrames then return nil end

    for _, widget in pairs(container.widgetFrames) do
        if widget.Text and widget.Text:GetText() then           
            return widget.Text:GetText()
        end
    end
    return nil
end

local RING_PATH = "Interface\\AddOns\\DiGuaTimelineAudioHelper\\Ring_20px.tga"
local RING_COLOR_NORMAL = {0.4, 1, 0.8, 0.85}
local RING_COLOR_ALARM = {1, 0.2, 0.2, 0.9}

local TargetCircleEndTime = 0
local CurrentCircleIsCastSensitive = false
local activeCircleTimer = nil
local backupHideTimer = nil

local RingFrame = CreateFrame("Frame", "MyCustomCircleTimer", UIParent)
RingFrame:SetSize(120, 120)
RingFrame:SetPoint("CENTER", 0, 0)
RingFrame:Hide()

local bg = RingFrame:CreateTexture(nil, "BACKGROUND")
bg:SetAllPoints()
bg:SetTexture(RING_PATH)
bg:SetVertexColor(0, 0, 0, 0.3)

local cd = CreateFrame("Cooldown", nil, RingFrame, "CooldownFrameTemplate")
cd:SetAllPoints()
cd:SetDrawEdge(false)
cd:SetDrawSwipe(true)
cd:SetSwipeTexture(RING_PATH)
cd:SetSwipeColor(unpack(RING_COLOR_NORMAL))
cd:SetHideCountdownNumbers(true)
cd:SetBlingTexture("")


function addonTable.NormalizeFrameToUIParentCenter(frame)
    local _, _, x, y = frame:GetPoint(1) 
    if type(x) ~= "number" then x = 0 end
    if type(y) ~= "number" then y = 0 end
    local left, bottom = frame:GetLeft(), frame:GetBottom()
    local uiLeft, uiBottom = UIParent:GetLeft(), UIParent:GetBottom()
    if left and bottom and uiLeft and uiBottom then
        x = left + frame:GetWidth() / 2 - uiLeft - UIParent:GetWidth() / 2
        y = bottom + frame:GetHeight() / 2 - uiBottom - UIParent:GetHeight() / 2
    end
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "CENTER", x, y)
    return x, y
end

local RingEditFrame = CreateFrame("Frame", nil, UIParent)
RingEditFrame:SetSize(150, 150)
RingEditFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
RingEditFrame:SetClampedToScreen(true)
RingEditFrame:EnableMouse(false)
RingEditFrame:SetMovable(false)
RingEditFrame:Hide()

RingEditFrame.bg = RingEditFrame:CreateTexture(nil, "BACKGROUND")
RingEditFrame.bg:SetAllPoints()
RingEditFrame.bg:SetColorTexture(0.4, 1, 0.8, 0.25) 

RingEditFrame.text = RingEditFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
RingEditFrame.text:SetPoint("CENTER")
RingEditFrame.text:SetText("倒计时\n圆环")
RingEditFrame.text:SetTextColor(1, 1, 1, 0.9)
RingEditFrame.text:SetJustifyH("CENTER")
RingEditFrame.text:SetSpacing(2)

local function ApplyRingPosition()
    local db = DiGuaTimelineAudioHelper
    local x = db and db.ringX or 0
    local y = db and db.ringY or 0
    RingFrame:ClearAllPoints()
    RingFrame:SetPoint("CENTER", UIParent, "CENTER", x, y)
    RingEditFrame:ClearAllPoints()
    RingEditFrame:SetPoint("CENTER", UIParent, "CENTER", x, y)
end

RingEditFrame:SetScript("OnMouseDown", function(self, button)
    if button == "LeftButton" and self:IsMovable() then
        self:StartMoving()
        self.moving = true
    end
end)
RingEditFrame:SetScript("OnMouseUp", function(self)
    if not self.moving then return end
    self:StopMovingOrSizing()
    self.moving = false
    local x, y = addonTable.NormalizeFrameToUIParentCenter(self)
    DiGuaTimelineAudioHelper = DiGuaTimelineAudioHelper or {}
    DiGuaTimelineAudioHelper.ringX, DiGuaTimelineAudioHelper.ringY = x, y
    ApplyRingPosition() 
    print(string.format("|cff00ff00[DiGua]|r 倒计时圆环新位置已保存 (X: %d, Y: %d)", x, y))
end)

function addonTable.RefreshRingAnchor(isConsoleShown)
    if not DiGuaTimelineAudioHelper then return end
    local edit = isConsoleShown and DiGuaTimelineAudioHelper.ringEnabled == true
    if edit then
        ApplyRingPosition() 
        RingEditFrame:Show()
    else
        RingEditFrame:Hide()
    end
    RingEditFrame:EnableMouse(edit)
    RingEditFrame:SetMovable(edit)
end

local function UpdateRingColor(isAlarm)
    if isAlarm then
        PlaySoundFile(addonTable.GetSoundFullPath("BuBu.ogg"), DiGuaTimelineAudioHelper.audioChannel)
        cd:SetSwipeColor(unpack(RING_COLOR_ALARM))
    else
        cd:SetSwipeColor(unpack(RING_COLOR_NORMAL))
    end
end

local function ForceHideRingFrame()
    RingFrame:Hide()
    CurrentCircleIsCastSensitive = false
    if cd:GetScript("OnUpdate") then
        cd:SetScript("OnUpdate", nil)
    end
    if activeCircleTimer then activeCircleTimer:Cancel(); activeCircleTimer = nil end
    if backupHideTimer then backupHideTimer:Cancel(); backupHideTimer = nil end
end

addonTable.ForceHideRingFrame = ForceHideRingFrame

function addonTable.StartCircleTimerBySeconds(seconds, checkCast, PlayerIsSpellTarget)
    local db = DiGuaTimelineAudioHelper
    if db and db.raidRingDisabled then
        local _, instanceType = GetInstanceInfo()
        if instanceType == "raid" and UnitAffectingCombat("player") then return end
    end

    local duration = tonumber(seconds)
    if not duration or duration <= 0 then return end
    if PlayerIsSpellTarget == nil then PlayerIsSpellTarget = true end

    local startTime = GetTime()
    TargetCircleEndTime = startTime + duration
    CurrentCircleIsCastSensitive = checkCast

    UpdateRingColor(false)

    if DiGuaTimelineAudioHelper.ringEnabled then
        cd:SetCooldown(startTime, duration)
        ApplyRingPosition() 
        RingFrame:Show()
    else
        RingFrame:Hide()
        return
    end

    RingFrame:SetAlphaFromBoolean(PlayerIsSpellTarget, 0.85, 0)

    cd:SetScript("OnUpdate", nil)
    if activeCircleTimer then activeCircleTimer:Cancel() end
    if backupHideTimer then backupHideTimer:Cancel() end

    local hasTriggeredAlarm = false 

    cd:SetScript("OnUpdate", function(self)
        local now = GetTime()
        local remainingCircle = TargetCircleEndTime - now

        if remainingCircle <= 0 then
            self:SetScript("OnUpdate", nil)
        else
            if CurrentCircleIsCastSensitive then
                local _, _, _, _, castEndTime = UnitCastingInfo("player")
                if not castEndTime then
                    _, _, _, _, castEndTime = UnitChannelInfo("player")
                end

                local isDangerous = false
                if castEndTime then
                    local castRemaining = (castEndTime / 1000) - now
                    if castRemaining > remainingCircle then
                        isDangerous = true
                    end
                end

                if isDangerous and not hasTriggeredAlarm then
                    UpdateRingColor(true)  
                    hasTriggeredAlarm = true
                elseif not isDangerous and hasTriggeredAlarm then
                    UpdateRingColor(false) 
                    hasTriggeredAlarm = false
                end
            end
        end
    end)

    activeCircleTimer = C_Timer.NewTimer(duration, ForceHideRingFrame)
    backupHideTimer = C_Timer.NewTimer(15, ForceHideRingFrame)
end



local BAR_PATH = "Interface\\AddOns\\DiGuaTimelineAudioHelper\\Bar_20px.tga"

local BAR_COLOR_NORMAL = {0.4, 1, 0.8, 0.85}
local BAR_COLOR_ALARM = {1, 0.2, 0.2, 0.9}
local TargetBarEndTime = 0
local CurrentBarIsCastSensitive = false
local activeBarTimer = nil
local backupBarHideTimer = nil

local BarFrame = CreateFrame("Frame", "MyCustomBarTimerFrame", UIParent)
BarFrame:SetSize(120, 15)
BarFrame:SetPoint("CENTER", 0, 60)
BarFrame:Hide()

local barBg = BarFrame:CreateTexture(nil, "BACKGROUND")
barBg:SetAllPoints()
barBg:SetTexture(BAR_PATH)
barBg:SetVertexColor(0, 0, 0, 0.3)

local statusBar = CreateFrame("StatusBar", nil, BarFrame)
statusBar:SetAllPoints()
statusBar:SetStatusBarTexture(BAR_PATH)
statusBar:SetStatusBarColor(unpack(BAR_COLOR_NORMAL))
statusBar:SetMinMaxValues(0, 1)
statusBar:SetValue(1)

local function UpdateBarColor(isAlarm)
    if isAlarm then
        PlaySoundFile(addonTable.GetSoundFullPath("BuBu.ogg"), DiGuaTimelineAudioHelper.audioChannel)
        statusBar:SetStatusBarColor(unpack(BAR_COLOR_ALARM))
    else
        statusBar:SetStatusBarColor(unpack(BAR_COLOR_NORMAL))
    end
end

local function ForceHideBarFrame()
    BarFrame:Hide()
    CurrentBarIsCastSensitive = false
    if statusBar:GetScript("OnUpdate") then
        statusBar:SetScript("OnUpdate", nil)
    end
    if activeBarTimer then activeBarTimer:Cancel(); activeBarTimer = nil end
    if backupBarHideTimer then backupBarHideTimer:Cancel(); backupBarHideTimer = nil end
end

function addonTable.StartBarTimerBySeconds(seconds, checkCast, PlayerIsSpellTarget)
    local duration = tonumber(seconds)
    if not duration or duration <= 0 then return end
    if PlayerIsSpellTarget == nil then PlayerIsSpellTarget = true end

    local startTime = GetTime()
    TargetBarEndTime = startTime + duration
    CurrentBarIsCastSensitive = checkCast

    UpdateBarColor(false)

    if DiGuaTimelineAudioHelper.ringEnabled then 
        BarFrame:Show()
    else
        BarFrame:Hide()
        return
    end

    BarFrame:SetAlphaFromBoolean(PlayerIsSpellTarget, 0.85, 0)

    statusBar:SetScript("OnUpdate", nil)
    if activeBarTimer then activeBarTimer:Cancel() end
    if backupBarHideTimer then backupBarHideTimer:Cancel() end

    local hasTriggeredAlarm = false 

    statusBar:SetScript("OnUpdate", function(self)
        local now = GetTime()
        local remainingBar = TargetBarEndTime - now

        if remainingBar <= 0 then
            self:SetValue(0)
            self:SetScript("OnUpdate", nil)
        else
            self:SetValue(remainingBar / duration)

            if CurrentBarIsCastSensitive then
                local _, _, _, _, castEndTime = UnitCastingInfo("player")
                if not castEndTime then
                    _, _, _, _, castEndTime = UnitChannelInfo("player")
                end

                local isDangerous = false
                if castEndTime then
                    local castRemaining = (castEndTime / 1000) - now
                    if castRemaining > remainingBar then
                        isDangerous = true
                    end
                end

                if isDangerous and not hasTriggeredAlarm then
                    UpdateBarColor(true)  
                    hasTriggeredAlarm = true
                elseif not isDangerous and hasTriggeredAlarm then
                    UpdateBarColor(false) 
                    hasTriggeredAlarm = false
                end
            end
        end
    end)

    activeBarTimer = C_Timer.NewTimer(duration, ForceHideBarFrame)
    backupBarHideTimer = C_Timer.NewTimer(15, ForceHideBarFrame)
end

function addonTable.GenerateAllSpecsCodeBlock(unitTarget)
    if not UnitExists(unitTarget) then return end
    
    local spellName, _, _, _, _, _, _, _, spellID = UnitCastingInfo(unitTarget)
    if not spellName then
        spellName, _, _, _, _, _, _, _, spellID = UnitChannelInfo(unitTarget)
    end
    spellName = spellName or "未知法术"
    local spellComment = spellName .. (spellID and (" (" .. spellID .. ")") or "")

    C_Timer.After(0.5, function()
        if not UnitExists(unitTarget) then print("❌ [错误] 0.5秒后怪物血条已消失") return end

        print("🎯 [开始抓取快照] 技能 => " .. spellComment)
        print("--------------------------------------------------")

        local canAttack = UnitCanAttack("player", unitTarget)
        print(" -> 是否可攻击:", canAttack)

        local currentMapID = C_Map.GetBestMapForUnit("player") or 0  
        print(" -> 当前地图ID:", currentMapID)

        local subZoneText = GetSubZoneText() or ""
        print(" -> 当前子区域名字:", subZoneText ~= "" and subZoneText or "无")

        local name = UnitName(unitTarget) or "未知"
        print(" -> 怪物名字:", name)

        local actualLevel = UnitLevel(unitTarget) or 0
        print(" -> 实际等级:", actualLevel)

        local classification = UnitClassification(unitTarget) or "normal"
        print(" -> 分类(精英/普通):", classification)

        local isLieutenant = UnitIsLieutenant(unitTarget)
        print(" -> 是否为中尉(Lieutenant):", isLieutenant)

        local unitPowerType = UnitPowerType(unitTarget) or 0   
        print(" -> 能量类型代码:", unitPowerType)


        local isInside = IsIndoors()
        print(" -> 是否在室内:", isInside)



        local inCombat = UnitAffectingCombat(unitTarget)
        print(" -> 是否在战斗中:", inCombat)

        local keyLevel = C_ChallengeMode.GetActiveKeystoneInfo() or 0
        print(" -> 大秘境层数:", keyLevel)

        local creatureFamily, familyID = UnitCreatureFamily(unitTarget)
        creatureFamily = creatureFamily or "无"
        print(" -> 生物家族:", creatureFamily, "(家族ID:", familyID or "nil", ")")

        local stepInfo = C_ScenarioInfo.GetScenarioStepInfo()
        local stepName = (type(stepInfo) == "table" and stepInfo.title) or "无"
        print(" -> 战役步骤名称:", stepName)

        local actualValue, percentValue, percentValueString = C_ScenarioInfo.GetUnitCriteriaProgressValues("target")
        print(" -> 战役条件进度(数值/百分比/文本):", actualValue, percentValue, percentValueString)

        local currentPercentText = GetTrashProgressString and GetTrashProgressString() or "0%"
        print(" -> 当前小怪进度%:", currentPercentText)

        local hasTarget = UnitExists(unitTarget .. "target")
        print(" -> 目标是否存在(是否有目标):", hasTarget)

        local rawTargetName = UnitSpellTargetName(unitTarget) 
        print(" -> 法术指向目标名字:", rawTargetName)

        local targetRole = UnitGroupRolesAssigned(unitTarget .. "target") or "NONE"
        print(" -> 目标职责(TANK/HEALER/DAMAGER):", targetRole)

        local instName, _, _, _, _, _, _, instanceID = GetInstanceInfo()
        instanceID = instanceID or 0
        print(" -> 副本信息(副本名/ID):", instName, instanceID)

        local boss1Kill = C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false   
        local boss2Kill = C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false
        local boss3Kill = C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false 
        local boss4Kill = C_ScenarioInfo.GetCriteriaInfo(4) and C_ScenarioInfo.GetCriteriaInfo(4).completed or false
        print(" -> Boss击杀状态(1-4号):", boss1Kill, boss2Kill, boss3Kill, boss4Kill)

        print("--------------------------------------------------")

        local combatComment = inCombat and "在战斗中" or "不在战斗中"
        
        local indoorComment = isInside and "在室内" or "在室外"

        local sexComment = "无性别"
        if sex == 2 then sexComment = "男性" elseif sex == 3 then sexComment = "女性" end

        local classifcationComment = "普通怪"
        if classification == "elite" then classifcationComment = "精英怪"
        elseif classification == "rare" then classifcationComment = "稀有怪"
        elseif classification == "rareelite" then classifcationComment = "稀有精英"
        elseif classification == "worldboss" then classifcationComment = "世界Boss" end

        local levelCodeStr = tostring(actualLevel)
        if actualLevel == 90 then
            levelCodeStr = "PLAYER_LEVEL"
        elseif actualLevel == 91 then
            levelCodeStr = "NEXT_PLAYER_LEVEL"
        elseif actualLevel == 92 then
            levelCodeStr = "BOSS_LEVEL"
        elseif actualLevel == -1 then
            levelCodeStr = "-1"
        end

        local spellTargetCodeStr = rawTargetName and "            and UnitSpellTargetName(unitTarget) -- 法术有目标" or "            and not UnitSpellTargetName(unitTarget) -- 法术没目标"
        local hasTargetStr = hasTarget and "UnitExists(unitTarget .. \"target\")" or "not UnitExists(unitTarget .. \"target\")"

        local familyCodeStr = familyID and "            and select(2, UnitCreatureFamily(unitTarget)) -- 是生物家族" or "            and not select(2, UnitCreatureFamily(unitTarget)) -- 不是生物家族"

        print("        if unitTarget and unitTarget:find(\"nameplate\") and UnitCanAttack(\"player\", unitTarget)")
        print("            and select(8, GetInstanceInfo()) == " .. instanceID .. " -- 副本ID (" .. (instName or "未知") .. ")")
        print("            and (C_Map.GetBestMapForUnit(\"player\") or 0) == " .. currentMapID .. " -- 地图ID")
        if subZoneText ~= "" then
            print("            and GetSubZoneText() == \"" .. subZoneText .. "\" -- 子区域 (" .. subZoneText .. ")")
        end
        print("            and IsIndoors() == " .. tostring(isInside) .. " -- " .. indoorComment)
        print("            and UnitLevel(unitTarget) == " .. levelCodeStr .. " -- 怪物等级: " .. actualLevel)
        print("            and UnitPowerType(unitTarget) == " .. unitPowerType)
        print("            and UnitClassification(unitTarget) == \"" .. classification .. "\" -- " .. classifcationComment)
        print("            and UnitIsLieutenant(unitTarget) == " .. tostring(isLieutenant) .. " -- 是否为中尉")
        print("            and UnitAffectingCombat(unitTarget) == " .. tostring(inCombat) .. " -- " .. combatComment)
        

        print(familyCodeStr)
        
        print("            and (C_ScenarioInfo.GetCriteriaInfo(1) and C_ScenarioInfo.GetCriteriaInfo(1).completed or false) == " .. tostring(boss1Kill) .. " -- Boss1")
        print("            and (C_ScenarioInfo.GetCriteriaInfo(2) and C_ScenarioInfo.GetCriteriaInfo(2).completed or false) == " .. tostring(boss2Kill) .. " -- Boss2")
        print("            and (C_ScenarioInfo.GetCriteriaInfo(3) and C_ScenarioInfo.GetCriteriaInfo(3).completed or false) == " .. tostring(boss3Kill) .. " -- Boss3")
        print("            and (C_ScenarioInfo.GetCriteriaInfo(4) and C_ScenarioInfo.GetCriteriaInfo(4).completed or false) == " .. tostring(boss4Kill) .. " -- Boss4")

        print(spellTargetCodeStr)
        print("        then")
        print("            C_Timer.After(0.5, function()")
        print("                    PlaySoundFile(MEDIA_PATH .. \"音频文件名.ogg\", DiGuaTimelineAudioHelper.audioChannel)")
        print("                end")
        print("            end)")
        print("        end")
    end)
end