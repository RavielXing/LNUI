U1PLUG["elong"] = function()
local EnhBloodlust = CreateFrame("frame")
local config = {
    sound = {
        {"Interface/AddOns/LNui/sounds/elong.mp3", 42}
    },
    channel = "Master",
    enableIncreaseChannel = true,
    enableSoundCut = true,
    soundCutDuration = 42,
    enableTrueRandomize = false,
    cooldown = 42,
}
local SATED_SPELL_IDS = {
    [57723] = true,
    [57724] = true,
    [80354] = true,
    [95809] = true,
    [160455] = true,
    [264689] = true,
    [390435] = true,
}
local isPlaying = false
local currentSoundHandle = nil
local originalSoundChannel = 0
local hasSated = false
local lastTriggerTime = 0
local playOrder = {}
local isLoginSyncDone = false
local satedRemoveTimer = nil

local function IncreaseSoundChannel()
    if not config.enableIncreaseChannel then return end
    originalSoundChannel = tonumber(C_CVar.GetCVar("Sound_NumChannels")) or 20

    if originalSoundChannel < 128 then
        C_CVar.SetCVar("Sound_NumChannels", 128)
    end
end

local function RestoreSoundChannel()
    if not config.enableIncreaseChannel then return end
    C_CVar.SetCVar("Sound_NumChannels", originalSoundChannel)
end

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

local function StopCurrentSound()

    if currentSoundHandle then
        StopSound(currentSoundHandle)
        RestoreSoundChannel()
        isPlaying = false
        currentSoundHandle = nil
    end
end

local function CheckHasSatedDebuff()

    for spellId in pairs(SATED_SPELL_IDS) do
        local aura = C_UnitAuras.GetPlayerAuraBySpellID(spellId)

        if aura then
            return true
        end
    end

    return false
end

local function TriggerBloodlust()
    local currentTime = GetTime()

    if currentTime - lastTriggerTime < config.cooldown then
        return false
    end

    if isPlaying then
        return false
    end

    if not CheckHasSatedDebuff() then
        return false
    end

    lastTriggerTime = currentTime
    IncreaseSoundChannel()
    local selectedIndex = GetNextMusicIndex()

    if not selectedIndex then
        RestoreSoundChannel()

        return false
    end

    local musicData = config.sound[selectedIndex]

    if not musicData then
        RestoreSoundChannel()

        return false
    end

    local willPlay, soundHandle = PlaySoundFile(musicData[1], config.channel)

    if willPlay then
        isPlaying = true
        currentSoundHandle = soundHandle
        local duration = config.enableSoundCut and config.soundCutDuration or (musicData[2] + 1)
        C_Timer.After(duration, function()
            StopCurrentSound()
        end)

        return true
    else
        RestoreSoundChannel()

        return false
    end
end

EnhBloodlust:SetScript("OnEvent", function(self, event, ...)

    if self[event] then
        return self[event](self, event, ...)
    end
end)

EnhBloodlust:RegisterEvent("PLAYER_ENTERING_WORLD")

function EnhBloodlust:PLAYER_ENTERING_WORLD()
    isLoginSyncDone = false

    if satedRemoveTimer then
        satedRemoveTimer:Cancel()
        satedRemoveTimer = nil
    end

    C_Timer.After(2, function()
        hasSated = CheckHasSatedDebuff()

        if hasSated then
            lastTriggerTime = GetTime()
        end

        isLoginSyncDone = true
    end)
end

local lastAuraCheck = 0
EnhBloodlust:RegisterEvent("UNIT_AURA")

function EnhBloodlust:UNIT_AURA(event, unit)
    if unit ~= "player" then return end
    local now = GetTime()
    if now - lastAuraCheck < 0.1 then return end
    lastAuraCheck = now
    local currentHasSated = CheckHasSatedDebuff()

    if not isLoginSyncDone then
        hasSated = currentHasSated

        return
    end

    if currentHasSated and not hasSated then
        if satedRemoveTimer then
            satedRemoveTimer:Cancel()
            satedRemoveTimer = nil
        end

        hasSated = true
        TriggerBloodlust()
    elseif not currentHasSated and hasSated then
        if not satedRemoveTimer then
            satedRemoveTimer = C_Timer.NewTimer(1.0, function()

                if not CheckHasSatedDebuff() then
                    hasSated = false
                    StopCurrentSound()
                end

                satedRemoveTimer = nil
            end)
        end
    end
end

EnhBloodlust:RegisterEvent("PLAYER_LOGOUT")

function EnhBloodlust:PLAYER_LOGOUT()

    if satedRemoveTimer then
        satedRemoveTimer:Cancel()
        satedRemoveTimer = nil
    end

    StopCurrentSound()
end

RefillPlayOrder()
end