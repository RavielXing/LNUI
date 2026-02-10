U1PLUG["elong"] = function()
-- ============================================
-- 增强嗜血音乐提示插件 - 简化版
-- 自动检测嗜血/英勇效果并播放音乐
-- ============================================

-- 创建主框架
local EnhBloodlust = CreateFrame("frame")

-- 配置设置 (只保留短音效)
local config = {
    sound = {
        {"Interface/AddOns/LNui/sounds/elong.mp3", 40}
    },
    
    channel = "Master",
    enableIncreaseChannel = true,
    enableSoundCut = true,
    soundCutDuration = 15,
    enableTrueRandomize = false
}

-- 局部变量
local isPlaying = false
local currentSoundHandle = nil
local originalSoundChannel = 0

-- 播放顺序管理
local playOrder = {}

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
            -- 只检测嗜血（30%+急速提升）
            if hasteChange >= 30 then
                hasteSpikeDetected = true
                
                local currentTime = GetTime()
                local timeSinceLast = currentTime - lastBloodlustTime
                
                if timeSinceLast < COOLDOWN_PERIOD then
                    hasteSpikeDetected = false
                else
                    lastBloodlustTime = currentTime
                    isInBloodlust = true
                    
                    -- 触发嗜血音乐播放
                    EnhBloodlust:BLOODLUST()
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
    
    playOrder = {}
    
    for i = 1, soundCount do
        table.insert(playOrder, i)
    end
    
    for i = soundCount, 2, -1 do
        local j = math.random(1, i)
        playOrder[i], playOrder[j] = playOrder[j], playOrder[i]
    end
    
    return true
end

local function GetNextMusicIndex()
    if config.enableTrueRandomize then
        return math.random(#config.sound)
    end

    if #playOrder == 0 then
        if not RefillPlayOrder() then
            return nil
        end
    end
    
    return table.remove(playOrder, 1)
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

-- 事件处理器
EnhBloodlust:SetScript("OnEvent", function(self, event, ...)
    if self[event] then
        return self[event](self, event, ...)
    end
end)

-- 初始化播放顺序
EnhBloodlust:RegisterEvent("PLAYER_ENTERING_WORLD")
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

-- 区域变化事件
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

-- 战斗开始/结束事件
EnhBloodlust:RegisterEvent("PLAYER_REGEN_DISABLED")
function EnhBloodlust:PLAYER_REGEN_DISABLED()
    -- 只在允许区域开始战斗监控
    if IsInAllowedZone() and not isMonitoring then
        StartHasteMonitoring()
    end
end

EnhBloodlust:RegisterEvent("PLAYER_REGEN_ENABLED")
function EnhBloodlust:PLAYER_REGEN_ENABLED()
    -- 战斗结束后不需要特殊处理，继续监控
end

-- 登出时清理
EnhBloodlust:RegisterEvent("PLAYER_LOGOUT")
function EnhBloodlust:PLAYER_LOGOUT()
    StopCurrentSound()
    StopHasteMonitoring()
end

-- 主要功能：播放嗜血音乐
function EnhBloodlust:BLOODLUST()
    if isPlaying then return nil end
    
    -- 再次确认当前区域允许播放
    if not IsInAllowedZone() then
        return nil
    end
    
    IncreaseSoundChannel()

    local selectedIndex = GetNextMusicIndex()
    local musicData = nil
    local actualDuration = 0
    
    if selectedIndex then
        musicData = config.sound[selectedIndex]
    end
    
    if not musicData then
        RestoreSoundChannel()
        return nil
    end
    
    local willPlay, soundHandle = PlaySoundFile(musicData[1], config.channel)
    
    if willPlay then
        isPlaying = true
        currentSoundHandle = soundHandle
        
        if config.enableSoundCut then
            actualDuration = config.soundCutDuration or 15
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

-- 初始化播放顺序
RefillPlayOrder()

end