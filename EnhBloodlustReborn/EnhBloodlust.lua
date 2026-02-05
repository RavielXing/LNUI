EnhBloodlust = CreateFrame("frame")
EnhBloodlust:SetScript("OnEvent", function(self, event, ...) if self[event] then return self[event](self, event, ...) end end)

-- 初始化保存变量结构
EnhBloodlustDB = EnhBloodlustDB or {}
EnhBloodlustDB.playOrder = EnhBloodlustDB.playOrder or {}
EnhBloodlustDB.playOrderShort = EnhBloodlustDB.playOrderShort or {}
EnhBloodlustDB.loggedSoundCount = EnhBloodlustDB.loggedSoundCount or 0
EnhBloodlustDB.loggedSoundCountShort = EnhBloodlustDB.loggedSoundCountShort or 0

-- 局部变量
local config = EnhBloodlustConfig
local isPlaying = false
local currentSoundHandle = nil
local originalSoundChannel = 0

-- 急速检测相关变量
local baseHaste = 0
local isMonitoring = false
local hasteCheckTimer = nil
local lastHasteValue = 0
local hasteSpikeDetected = false
local lastBloodlustTime = 0
local COOLDOWN_PERIOD = 120
local isInBloodlust = false

-- 区域检测相关
local allowedInstanceTypes = {
    party = true,    -- 地下城
    raid = true,     -- 团队副本
    arena = true,    -- 竞技场
    pvp = true       -- 战场
}

-- 检查当前区域是否允许播放嗜血提示
local function IsInAllowedZone()
    local instanceType = select(2, IsInInstance())
    return allowedInstanceTypes[instanceType] == true
end

local function UpdateEnhBloodlustDB()
    if EnhBloodlustDB.loggedSoundCount ~= #config.sound then
        EnhBloodlustDB.playOrder = {}
        EnhBloodlustDB.loggedSoundCount = #config.sound
    end
    
    if EnhBloodlustDB.loggedSoundCountShort ~= #config.soundShort then
        EnhBloodlustDB.playOrderShort = {}
        EnhBloodlustDB.loggedSoundCountShort = #config.soundShort
    end
end

local function GetCurrentHaste()
    return GetHaste() or 0
end

local function StartHasteMonitoring()
    if isMonitoring then return end
    
    baseHaste = GetCurrentHaste()
    lastHasteValue = baseHaste
    
    hasteCheckTimer = C_Timer.NewTicker(0.5, function()
        -- 只在允许的区域检测急速变化
        if not IsInAllowedZone() then
            return
        end
        
        if isInBloodlust then
            return
        end
        
        local currentHaste = GetCurrentHaste()
        local hasteChange = currentHaste - lastHasteValue
        
        if not hasteSpikeDetected then
            -- 只检测嗜血（25%+急速提升）
            if hasteChange >= 30 then
                hasteSpikeDetected = true
                
                local duration = 40
                local currentTime = GetTime()
                local timeSinceLast = currentTime - lastBloodlustTime
                
                if timeSinceLast < COOLDOWN_PERIOD then
                    hasteSpikeDetected = false
                else
                    lastBloodlustTime = currentTime
                    isInBloodlust = true
                    
                    -- print(string.format("|cff00ff00增强嗜血:|r 检测到嗜血急速变化 %.1f%%，播放嗜血音乐", hasteChange))
                    
                    EnhBloodlust:BLOODLUST(duration)
                end
            end
        end
        
        lastHasteValue = currentHaste
    end)
    
    isMonitoring = true
end

local function StopHasteMonitoring()
    if hasteCheckTimer then
        hasteCheckTimer:Cancel()
        hasteCheckTimer = nil
    end
    isMonitoring = false
    hasteSpikeDetected = false
end

local function ResetHasteDetection()
    C_Timer.After(45, function()
        local newBaseHaste = GetCurrentHaste()
        
        if newBaseHaste - baseHaste > 10 then
            C_Timer.After(30, function()
                baseHaste = GetCurrentHaste()
                lastHasteValue = baseHaste
                hasteSpikeDetected = false
                isInBloodlust = false
            end)
        else
            baseHaste = newBaseHaste
            lastHasteValue = baseHaste
            hasteSpikeDetected = false
            isInBloodlust = false
        end
    end)
end

local function RefillPlayOrder()
    local soundCount = #config.sound
    
    if soundCount == 0 then
        return false
    end
    
    EnhBloodlustDB.playOrder = {}
    
    for i = 1, soundCount do
        table.insert(EnhBloodlustDB.playOrder, i)
    end
    
    for i = soundCount, 2, -1 do
        local j = math.random(1, i)
        EnhBloodlustDB.playOrder[i], EnhBloodlustDB.playOrder[j] = 
            EnhBloodlustDB.playOrder[j], EnhBloodlustDB.playOrder[i]
    end
    
    return true
end

local function RefillPlayOrderShort()
    local soundCount = #config.soundShort
    
    if soundCount == 0 then
        return false
    end
    
    EnhBloodlustDB.playOrderShort = {}
    
    for i = 1, soundCount do
        table.insert(EnhBloodlustDB.playOrderShort, i)
    end
    
    for i = soundCount, 2, -1 do
        local j = math.random(1, i)
        EnhBloodlustDB.playOrderShort[i], EnhBloodlustDB.playOrderShort[j] = 
            EnhBloodlustDB.playOrderShort[j], EnhBloodlustDB.playOrderShort[i]
    end
    
    return true
end

local function GetNextMusicIndex()
    if config.enableTrueRandomize then
        return math.random(#config.sound)
    end

    if #EnhBloodlustDB.playOrder == 0 then
        if not RefillPlayOrder() then
            return nil
        end
    end
    
    return table.remove(EnhBloodlustDB.playOrder, 1)
end

local function GetNextMusicIndexShort()
    if config.enableTrueRandomize then
        return math.random(#config.soundShort)
    end

    if #EnhBloodlustDB.playOrderShort == 0 then
        if not RefillPlayOrderShort() then
            return nil
        end
    end
    
    return table.remove(EnhBloodlustDB.playOrderShort, 1)
end

local function IncreaseSoundChannel()
    if not config.enableIncreaseChannel then
        return
    end

    originalSoundChannel = tonumber(GetCVar("Sound_NumChannels")) or 20
    SetCVar("Sound_NumChannels", 128)
end

local function RestoreSoundChannel()
    if not config.enableIncreaseChannel then
        return
    end

    SetCVar("Sound_NumChannels", originalSoundChannel)
end

local function StopCurrentSound()
    if currentSoundHandle then
        StopSound(currentSoundHandle)
        RestoreSoundChannel()
        isPlaying = false
        currentSoundHandle = nil
    end
end

EnhBloodlust:RegisterEvent("ADDON_LOADED")
function EnhBloodlust:ADDON_LOADED(e, addon)
    if addon:lower() ~= "enhbloodlustreborn" then return end
    
    UpdateEnhBloodlustDB()
    
    EnhBloodlust:RegisterEvent("PLAYER_REGEN_DISABLED")
    EnhBloodlust:RegisterEvent("PLAYER_REGEN_ENABLED")
    EnhBloodlust:RegisterEvent("PLAYER_ENTERING_WORLD")
    EnhBloodlust:RegisterEvent("ZONE_CHANGED_NEW_AREA") -- 添加区域变化事件
    
    EnhBloodlust:UnregisterEvent("ADDON_LOADED")
end

EnhBloodlust:RegisterEvent("PLAYER_LOGOUT")
function EnhBloodlust:PLAYER_LOGOUT()
    StopCurrentSound()
    StopHasteMonitoring()
end

-- 区域变化时重新检查
EnhBloodlust:RegisterEvent("ZONE_CHANGED_NEW_AREA")
function EnhBloodlust:ZONE_CHANGED_NEW_AREA()
    if IsInAllowedZone() then
        if not isMonitoring then
            StartHasteMonitoring()
        end
    else
        -- 不在允许区域时停止监控
        StopHasteMonitoring()
    end
end

function EnhBloodlust:PLAYER_ENTERING_WORLD()
    C_Timer.After(3, function()
        -- 进入世界时检查当前区域
        if IsInAllowedZone() then
            StartHasteMonitoring()
        else
            StopHasteMonitoring()
        end
    end)
end

function EnhBloodlust:PLAYER_REGEN_DISABLED()
    -- 只在允许区域开始战斗监控
    if IsInAllowedZone() and not isMonitoring then
        StartHasteMonitoring()
    end
end

function EnhBloodlust:BLOODLUST(detectedDuration)
    if isPlaying then return nil end
    
    -- 再次确认当前区域允许播放
    if not IsInAllowedZone() then
        return nil
    end
    
    IncreaseSoundChannel()

    if (config.channel == nil) then
        config.channel = "Master"
    end

    local isShort = false
    local selectedIndex = nil
    local musicData = nil
    local actualDuration = 0
    local cutDuration = 0
    local enableCut = false
    
    if detectedDuration and detectedDuration < 40 then
        isShort = true
    end
    
    if isShort then
        selectedIndex = GetNextMusicIndexShort()
        if selectedIndex then
            musicData = config.soundShort[selectedIndex]
            enableCut = config.enableSoundCutShort
            cutDuration = config.soundCutDurationShort or 15
        end
    else
        selectedIndex = GetNextMusicIndex()
        if selectedIndex then
            musicData = config.sound[selectedIndex]
            enableCut = config.enableSoundCut
            cutDuration = config.soundCutDuration or 40
        end
    end
    
    if not musicData then
        RestoreSoundChannel()
        return nil
    end
    
    local willPlay, soundHandle = PlaySoundFile(musicData[1], config.channel)
    
    if willPlay then
        isPlaying = true
        currentSoundHandle = soundHandle
        
        if enableCut then
            actualDuration = cutDuration
        else
            actualDuration = musicData[2] + 1
        end
        
        C_Timer.After(actualDuration, function()
            StopCurrentSound()
            ResetHasteDetection()
        end)
        
        return selectedIndex
    else
        RestoreSoundChannel()
        isPlaying = false
        currentSoundHandle = nil
        isInBloodlust = false
        hasteSpikeDetected = false
        
        return nil
    end
end
