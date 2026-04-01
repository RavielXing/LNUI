U1PLUG["elong"] = function()
-- ============================================
-- 自动检测嗜血/英勇效果并播放音乐
-- 采用双重确认机制：急速提升 + 新获得嗜血减益ID（3秒窗口）
-- 旧有嗜血减益存在时绝对不会触发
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
    local hasSated = hasSatedDebuff and playerHasSated() -- 确保减益仍然存在
    
    if not hasHaste or not hasSated then
        -- 条件不满足，重置状态
        return
    end
    
    -- 检查确认窗口期（确保减益是新获得的，不是残留的）
    if not satedAcquireTime then
        -- 没有时间戳，说明不是新减益，拒绝触发
        return
    end
    
    local elapsed = GetTime() - satedAcquireTime
    if elapsed > config.confirmWindow then
        -- 减益获取时间太早，可能是残留效果，拒绝触发
        hasSatedDebuff = false
        satedAcquireTime = nil
        return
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
-- 确认计时器 - 修复：不再自动设置时间戳，只等待真正的新减益检测
-- ============================================
function StartConfirmTimer()
    if confirmTimer and not confirmTimer:IsCancelled() then return end
    
    confirmTimer = C_Timer.NewTicker(0.1, function()
        -- 如果已经进入嗜血状态，停止计时器
        if isInBloodlust then
            if confirmTimer then
                confirmTimer:Cancel()
                confirmTimer = nil
            end
            return
        end
        
        -- 持续检查急速条件
        local currentHaste = GetCurrentHaste()
        local hasteChange = currentHaste - baseHaste
        
        if hasteChange >= config.hasteThreshold then
            hasteSpikeDetected = true
        end
        
        -- 关键修复：检查是否检测到"旧"减益存在（playerHasSated为true但hasSatedDebuff为false）
        -- 这意味着玩家身上早就挂着嗜血减益（旧减益），应该立即终止检测并重置
        if not hasSatedDebuff then
            local hasOldSated = playerHasSated()
            if hasOldSated then
                -- 发现旧减益存在，立即终止，防止旧减益+急速提升误触发
                hasteSpikeDetected = false
                if confirmTimer then
                    confirmTimer:Cancel()
                    confirmTimer = nil
                end
                return
            end
        end
        
        -- 双重确认检查：只有 hasSatedDebuff 为 true（通过 UNIT_AURA 或 debuffGainedIsSated 设置）
        -- 且 hasteSpikeDetected 为 true 且时间戳有效时才触发
        if hasteSpikeDetected and hasSatedDebuff and satedAcquireTime then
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
            
            -- 确认窗口过期，重置状态（如果还未触发）
            if not isInBloodlust then
                hasteSpikeDetected = false
                -- 保留 hasSatedDebuff 和 satedAcquireTime，如果它们被设置说明是真新减益
                -- 但下次检测时会因为时间戳过期而被拒绝
            end
        end
    end)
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
        
        -- 修复：检测减益是否已消失，如果消失则重置新减益标记
        if hasSatedDebuff then
            local stillHasSated = playerHasSated()
            if not stillHasSated then
                -- 减益已消失，重置新减益标记，准备下一次检测
                hasSatedDebuff = false
                satedAcquireTime = nil
            end
        end
        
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
                    
                    -- 如果此时已经有新减益标记，立即确认
                    if hasSatedDebuff and satedAcquireTime then
                        ConfirmBloodlust()
                    else
                        -- 启动确认计时器，等待新减益检测
                        StartConfirmTimer()
                    end
                end
            end
        end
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

-- 修复：智能重置逻辑，保留旧减益状态直到减益真正消失
local function ResetHasteDetection()
    -- 立即获取当前状态作为新的基线
    baseHaste = GetCurrentHaste()
    lastHasteValue = baseHaste
    hasteSpikeDetected = false
    isInBloodlust = false
    
    -- 关键修复：检查嗜血减益是否仍然存在
    local stillHasSated = playerHasSated()
    if not stillHasSated then
        -- 只有减益真正消失后才重置新减益标记
        hasSatedDebuff = false
        satedAcquireTime = nil
    end
    -- 如果减益仍然存在，保留 hasSatedDebuff 和 satedAcquireTime
    -- 这样 ConfirmBloodlust 中的时间窗口检查（3秒）会拦截这些旧减益
    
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

-- 修复：UNIT_AURA 事件监听（被动检测嗜血减益）- 只接受新增减益
EnhBloodlust:RegisterEvent("UNIT_AURA")
function EnhBloodlust:UNIT_AURA(unit, updateInfo)
    if unit ~= "player" then return end
    if isInBloodlust or isPlaying then return end
    
    -- 只检查新增的减益
    if updateInfo and updateInfo.addedAuras then
        for _, aura in ipairs(updateInfo.addedAuras) do
            local spellId = aura.spellId
            -- 安全检查：确保 spellId 不是 secret
            if spellId and (not issecretvalue or not issecretvalue(spellId)) then
                if SATED_SPELL_IDS[spellId] then
                    -- 检测到嗜血减益获取（真正的新减益）
                    hasSatedDebuff = true
                    satedAcquireTime = GetTime()
                    
                    -- 如果此时已经检测到急速提升，立即确认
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
        -- 播放失败也重置新减益标记
        hasSatedDebuff = false
        satedAcquireTime = nil
        
        return nil
    end
end

-- 初始化播放顺序
RefillPlayOrder()

end