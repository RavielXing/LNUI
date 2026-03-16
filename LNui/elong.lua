U1PLUG["elong"] = function()
-- ============================================
-- 自动检测嗜血/英勇效果并播放音乐
-- 采用双重确认机制：急速提升 + 嗜血减益ID（感谢 男爵凯恩 @ NGA）
-- ============================================

-- 创建主框架
local EnhBloodlust = CreateFrame("frame")

-- 配置设置
local config = {
    sound = {
        {"Interface/AddOns/LNui/sounds/elong.mp3", 42}
    },
    
    channel = "Master",
    enableIncreaseChannel = true,
    enableSoundCut = true,
    soundCutDuration = 42,
    enableTrueRandomize = false,
    
    -- 嗜血检测阈值
    hasteThreshold = 30,        -- 急速提升阈值（%）
    confirmWindow = 3,          -- 确认窗口期（秒）
}

-- ============================================
-- 嗜血减益ID定义（硬编码，不可添加）
-- ============================================
local SATED_SPELL_IDS = {
    [57723] = true,   -- 筋疲力尽 (部落嗜血)
    [57724] = true,   -- 心满意足 (联盟英勇)
    [80354] = true,   -- 时空错位 (法师时间扭曲)
    [95809] = true,   -- 疯狂 (猎人宠物远古狂乱)
    [160455] = true,  -- 疲倦 (德鲁伊嗜血)
    [264689] = true,  -- 疲倦 (经典版)
    [390435] = true,  -- 筋疲力尽 (DF版本)
}

-- ============================================
-- 局部变量
-- ============================================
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
-- 修复：冷却期改为与音乐时长相等（42秒），而不是120秒
local COOLDOWN_PERIOD = config.soundCutDuration or 42
local isInBloodlust = false

-- 嗜血减益检测变量
local hasSatedDebuff = false
local satedAcquireTime = nil
local confirmTimer = nil
local previousDebuffs = nil

-- ============================================
-- 核心检测函数
-- ============================================

-- 获取当前急速值
local function GetCurrentHaste()
    return GetHaste() or 0
end

-- 获取减益快照
local function GetDebuffSnapshot()
    return C_UnitAuras.GetUnitAuras("player", "HARMFUL", 20,
        Enum.UnitAuraSortRule and Enum.UnitAuraSortRule.ExpirationOnly,
        Enum.UnitAuraSortDirection and Enum.UnitAuraSortDirection.Reverse) or {}
end

-- 检查玩家是否有嗜血减益
local function playerHasSated()
    for spellId in pairs(SATED_SPELL_IDS) do
        if C_UnitAuras.GetPlayerAuraBySpellID(spellId) then
            return true, spellId
        end
    end
    return false, nil
end

-- 检查减益列表中是否有新获得的嗜血减益（避免使用secret值作为表索引）
local function debuffGainedIsSated(prev, curr)
    if not prev or not curr then return false end
    
    -- 收集之前存在的嗜血减益 spellId（使用数组存储，避免表索引）
    local prevSatedList = {}
    for _, aura in ipairs(prev) do
        local spellId = aura.spellId
        -- 安全检查：确保 spellId 不是 secret
        if spellId and (not issecretvalue or not issecretvalue(spellId)) then
            if SATED_SPELL_IDS[spellId] then
                table.insert(prevSatedList, spellId)
            end
        end
    end
    
    -- 检查当前减益中是否有新出现的嗜血减益
    for _, aura in ipairs(curr) do
        local spellId = aura.spellId
        -- 安全检查：确保 spellId 不是 secret
        if spellId and (not issecretvalue or not issecretvalue(spellId)) then
            if SATED_SPELL_IDS[spellId] then
                -- 线性搜索：检查是否存在于之前的列表中（避免使用表索引）
                local isNew = true
                for _, prevSpellId in ipairs(prevSatedList) do
                    if prevSpellId == spellId then
                        isNew = false
                        break
                    end
                end
                if isNew then
                    return true
                end
            end
        end
    end
    return false
end

-- 双重确认机制：触发播放
local function ConfirmBloodlust()
    if isInBloodlust or isPlaying then return end
    
    -- 再次确认两个条件都满足
    local hasHaste = hasteSpikeDetected
    local hasSated = playerHasSated()
    
    if not hasHaste or not hasSated then
        -- 条件不满足，重置状态
        return
    end
    
    -- 检查确认窗口期（避免残留减益误触发）
    if satedAcquireTime then
        local elapsed = GetTime() - satedAcquireTime
        if elapsed > config.confirmWindow then
            -- 减益获取时间太早，可能是残留效果
            hasSated = false
            hasSatedDebuff = false
            return
        end
    end
    
    -- 通过双重确认，触发嗜血
    lastBloodlustTime = GetTime()
    isInBloodlust = true
    
    -- 清理确认计时器
    if confirmTimer then
        confirmTimer:Cancel()
        confirmTimer = nil
    end
    
    EnhBloodlust:BLOODLUST()
end

-- ============================================
-- 急速监控
-- ============================================

local function StartHasteMonitoring()
    if isMonitoring then return end
    
    baseHaste = GetCurrentHaste()
    lastHasteValue = baseHaste
    previousDebuffs = GetDebuffSnapshot()

    hasteCheckTimer = C_Timer.NewTicker(0.5, function()
        -- 如果已经在嗜血状态，不再检测
        if isInBloodlust then
            return
        end
        
        local currentHaste = GetCurrentHaste()
        local hasteChange = currentHaste - lastHasteValue
        
        -- 更新上一帧急速值
        lastHasteValue = currentHaste
        
        -- 更新减益快照用于对比
        local currentDebuffs = GetDebuffSnapshot()
        
        -- 检查是否有新获得的嗜血减益（被动检测）
        if not hasSatedDebuff and debuffGainedIsSated(previousDebuffs, currentDebuffs) then
            if playerHasSated() then
                hasSatedDebuff = true
                satedAcquireTime = GetTime()
                
                -- 如果此时已经检测到急速提升，立即确认
                if hasteSpikeDetected then
                    ConfirmBloodlust()
                else
                    -- 启动确认计时器，等待急速检测
                    StartConfirmTimer()
                end
            end
        end
        
        previousDebuffs = currentDebuffs
        
        -- 主动检测急速提升
        if not hasteSpikeDetected then
            -- 检测急速尖峰（30%+提升）
            if hasteChange >= config.hasteThreshold then
                -- 检查冷却期
                local currentTime = GetTime()
                local timeSinceLast = currentTime - lastBloodlustTime
                
                if timeSinceLast >= COOLDOWN_PERIOD then
                    hasteSpikeDetected = true
                    
                    -- 如果此时已经有减益标记，立即确认
                    if hasSatedDebuff then
                        ConfirmBloodlust()
                    else
                        -- 启动确认计时器，等待减益检测
                        StartConfirmTimer()
                    end
                end
            end
        end
    end)
    
    isMonitoring = true
end

-- 确认计时器
function StartConfirmTimer()
    if confirmTimer and not confirmTimer:IsCancelled() then return end
    
    confirmTimer = C_Timer.NewTicker(0.1, function()
        -- 持续检查两个条件
        local currentHaste = GetCurrentHaste()
        local hasteChange = currentHaste - baseHaste
        
        -- 更新条件状态
        if hasteChange >= config.hasteThreshold then
            hasteSpikeDetected = true
        end
        
        if not hasSatedDebuff then
            if playerHasSated() then
                hasSatedDebuff = true
                if not satedAcquireTime then
                    satedAcquireTime = GetTime()
                end
            end
        end
        
        -- 双重确认检查
        if hasteSpikeDetected and hasSatedDebuff then
            ConfirmBloodlust()
            if confirmTimer then
                confirmTimer:Cancel()
                confirmTimer = nil
            end
            return
        end
    end, 30) -- 3秒确认期（30 * 0.1秒）
    
    -- 3秒后清理
    C_Timer.After(config.confirmWindow, function()
        if confirmTimer then
            confirmTimer:Cancel()
            confirmTimer = nil
            
            -- 确认窗口过期，重置状态
            if not isInBloodlust then
                hasteSpikeDetected = false
                hasSatedDebuff = false
                satedAcquireTime = nil
            end
        end
    end)
end

local function StopHasteMonitoring()
    if hasteCheckTimer then
        hasteCheckTimer:Cancel()
        hasteCheckTimer = nil
    end
    isMonitoring = false
    hasteSpikeDetected = false
end

-- 修复：简化重置逻辑，确保音乐结束后立即重置所有状态，准备下一次检测
local function ResetHasteDetection()
    -- 立即获取当前状态作为新的基线
    baseHaste = GetCurrentHaste()
    lastHasteValue = baseHaste
    hasteSpikeDetected = false
    hasSatedDebuff = false
    satedAcquireTime = nil
    isInBloodlust = false
    -- 重要：立即更新减益快照，确保下一次检测是干净的
    previousDebuffs = GetDebuffSnapshot()
end

-- ============================================
-- 音乐播放功能
-- ============================================

local function RefillPlayOrder()
    local soundCount = #config.sound
    if soundCount == 0 then return false end
    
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
        if not RefillPlayOrder() then return nil end
    end
    return table.remove(playOrder, 1)
end

local function IncreaseSoundChannel()
    if not config.enableIncreaseChannel then return end
    originalSoundChannel = tonumber(GetCVar("Sound_NumChannels")) or 20
    SetCVar("Sound_NumChannels", 128)
end

local function RestoreSoundChannel()
    if not config.enableIncreaseChannel then return end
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

-- ============================================
-- 事件处理
-- ============================================

EnhBloodlust:SetScript("OnEvent", function(self, event, ...)
    if self[event] then
        return self[event](self, event, ...)
    end
end)

-- 初始化
EnhBloodlust:RegisterEvent("PLAYER_ENTERING_WORLD")
function EnhBloodlust:PLAYER_ENTERING_WORLD()
    C_Timer.After(3, function()
        StartHasteMonitoring()
        previousDebuffs = GetDebuffSnapshot()
    end)
end

-- 新增：UNIT_AURA 事件监听（被动检测嗜血减益）
EnhBloodlust:RegisterEvent("UNIT_AURA")
function EnhBloodlust:UNIT_AURA(unit, updateInfo)
    if unit ~= "player" then return end
    if isInBloodlust or isPlaying then return end
    
    -- 检查新增减益
    if updateInfo and updateInfo.addedAuras then
        for _, aura in ipairs(updateInfo.addedAuras) do
            local spellId = aura.spellId
            -- 安全检查：确保 spellId 不是 secret
            if spellId and (not issecretvalue or not issecretvalue(spellId)) then
                if SATED_SPELL_IDS[spellId] then
                    -- 检测到嗜血减益获取
                    hasSatedDebuff = true
                    satedAcquireTime = GetTime()
                    
                    -- 如果急速尖峰已标记，立即确认
                    if hasteSpikeDetected then
                        ConfirmBloodlust()
                    else
                        -- 否则启动确认计时器等待急速检测
                        StartConfirmTimer()
                    end
                    return
                end
            end
        end
    end
end

-- 战斗事件
EnhBloodlust:RegisterEvent("PLAYER_REGEN_DISABLED")
function EnhBloodlust:PLAYER_REGEN_DISABLED()
    if not isMonitoring then
        StartHasteMonitoring()
    end
    previousDebuffs = GetDebuffSnapshot()
end

EnhBloodlust:RegisterEvent("PLAYER_REGEN_ENABLED")
function EnhBloodlust:PLAYER_REGEN_ENABLED()
    -- 战斗结束不做特殊处理，继续监控
end

-- 登出清理
EnhBloodlust:RegisterEvent("PLAYER_LOGOUT")
function EnhBloodlust:PLAYER_LOGOUT()
    StopCurrentSound()
    StopHasteMonitoring()
end

-- ============================================
-- 主要功能：播放嗜血音乐
-- ============================================

function EnhBloodlust:BLOODLUST()
    if isPlaying then return nil end
    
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
            actualDuration = config.soundCutDuration or 42
        else
            actualDuration = musicData[2] + 1
        end
        
        -- 音乐播放结束后立即重置检测状态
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
        hasSatedDebuff = false
        satedAcquireTime = nil
        
        return nil
    end
end

-- 初始化播放顺序
RefillPlayOrder()

end