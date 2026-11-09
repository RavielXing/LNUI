
local addonName, addonTable = ...

addonTable.PlayerSpellStatus = {
    spells = {} 
}

addonTable.InterruptCooldowns = {
    [259] = { ["脚踢"] = { name = "脚踢", spellID = 1766, cooldown = 15 } },  
    [260] = { ["脚踢"] = { name = "脚踢", spellID = 1766, cooldown = 15 } },  
    [261] = { ["脚踢"] = { name = "脚踢", spellID = 1766, cooldown = 15 } },  

    [71] = { ["拳击"] = { name = "拳击", spellID = 6552, cooldown = 15 } },   
    [72] = { ["拳击"] = { name = "拳击", spellID = 6552, cooldown = 15 } },   
    [73] = { ["拳击"] = { name = "拳击", spellID = 6552, cooldown = 15 } },   

    [62] = { ["法术反制"] = { name = "法术反制", spellID = 2139, cooldown = 25 } },  
    [63] = { ["法术反制"] = { name = "法术反制", spellID = 2139, cooldown = 25 } },  
    [64] = { ["法术反制"] = { name = "法术反制", spellID = 2139, cooldown = 25 } },  

    [253] = { ["反制射击"] = { name = "反制射击", spellID = 147362, cooldown = 24 } },  
    [254] = { ["反制射击"] = { name = "反制射击", spellID = 147362, cooldown = 24 } },  
    [255] = { ["压制"] = { name = "压制", spellID = 187707, cooldown = 15 } }, 

    [262] = { ["风剪"] = { name = "风剪", spellID = 57994, cooldown = 12 } },  
    [263] = { ["风剪"] = { name = "风剪", spellID = 57994, cooldown = 12 } },  
    [264] = { ["风剪"] = { name = "风剪", spellID = 57994, cooldown = 30 } },  

    [102] = { ["日光术"] = { name = "日光术", spellID = 78675, cooldown = 60 } },  
    [103] = { ["迎头痛击"] = { name = "迎头痛击", spellID = 106839, cooldown = 15 } },  
    [104] = { ["迎头痛击"] = { name = "迎头痛击", spellID = 106839, cooldown = 15 } },  

    [66] = { ["责难"] = { name = "责难", spellID = 96231, cooldown = 15 } },   
    [70] = { ["责难"] = { name = "责难", spellID = 96231, cooldown = 15 } },   

    [258] = { ["沉默"] = { name = "沉默", spellID = 15487, cooldown = 30 } },  

    [250] = { ["心灵冰冻"] = { name = "心灵冰冻", spellID = 47528, cooldown = 15 } },  
    [251] = { ["心灵冰冻"] = { name = "心灵冰冻", spellID = 47528, cooldown = 15 } },  
    [252] = { ["心灵冰冻"] = { name = "心灵冰冻", spellID = 47528, cooldown = 15 } },  

    [577] = { ["瓦解"] = { name = "瓦解", spellID = 183752, cooldown = 15 } },  
    [581] = { ["瓦解"] = { name = "瓦解", spellID = 183752, cooldown = 15 } },  
    [1480] = { ["瓦解"] = { name = "瓦解", spellID = 183752, cooldown = 15 } }, 

    [1467] = { ["镇压"] = { name = "镇压", spellID = 351338, cooldown = 20 } },  
    [1473] = { ["镇压"] = { name = "镇压", spellID = 351338, cooldown = 18 } },  

    [265] = { ["法术封锁"] = { name = "法术封锁", spellID = 119910, cooldown = 24 } },  
    [266] = { ["法术封锁"] = { name = "法术封锁", spellID = 119910, cooldown = 24 }, ["投掷飞斧"] = { name = "投掷飞斧", spellID = 119914, cooldown = 30 } },  
    [267] = { ["法术封锁"] = { name = "法术封锁", spellID = 119910, cooldown = 24 } },  

    [268] = { ["切喉手"] = { name = "切喉手", spellID = 116705, cooldown = 15 } },  
    [269] = { ["切喉手"] = { name = "切喉手", spellID = 116705, cooldown = 15 } },  
}

local RACE_SPELL_CONFIG = {
    ["Dwarf"] = {
        [20594] = { name = "石像形态", cooldown = 120 },
    },
    ["NightElf"] = {
        [58984] = { name = "影遁", cooldown = 120 },
    },
}

local COMMON_SPELL_CONFIG = {
    {
        ids = { 1236616, 1236998, 1236994 },
        name = "爆发药水",
        cooldown = 300,
        onReady = function()
            local keystoneLevel = C_ChallengeMode.GetActiveKeystoneInfo()
            if keystoneLevel and keystoneLevel >= 2 then
                PlaySoundFile(addonTable.GetMediaPath() .. "BaoFaYaoShuiHaoLe.ogg", DiGuaTimelineAudioHelper.audioChannel)
            end
        end
    },
}

local myMonitoredSpells = {} 
local activeTimers = {}

local function UpdateSpellStatus(spellID, isAvailable)
    addonTable.PlayerSpellStatus.spells[spellID] = isAvailable
    if addonTable.OnPlayerSpellStatusChanged then
        addonTable.OnPlayerSpellStatusChanged(spellID, isAvailable)
    end
end

local registeredInterrupts = {} 

local function UnregisterInterrupts()
    for spellID in pairs(registeredInterrupts) do
        registeredInterrupts[spellID] = nil
        myMonitoredSpells[spellID] = nil
        if activeTimers[spellID] then
            activeTimers[spellID]:Cancel()
            activeTimers[spellID] = nil
        end
        UpdateSpellStatus(spellID, true)
    end
end

local function RegisterInterrupts()
    local specIndex = GetSpecialization()
    if not specIndex then return end
    local specID = select(1, GetSpecializationInfo(specIndex))
    local interruptSpells = addonTable.InterruptCooldowns[specID]
    if not interruptSpells then return end 
    for _, cfg in pairs(interruptSpells) do
        local id = cfg.spellID
        if not registeredInterrupts[id] then
            registeredInterrupts[id] = true
            myMonitoredSpells[id] = { ids = { id }, cooldown = cfg.cooldown, name = cfg.name }
            UpdateSpellStatus(id, true)
        end
    end
end

function addonTable.IsInterruptOnCooldown()
    local specIndex = GetSpecialization()
    if not specIndex then return false end
    local specID = select(1, GetSpecializationInfo(specIndex))
    local interruptSpells = addonTable.InterruptCooldowns[specID]
    if not interruptSpells then return false end
    for _, cfg in pairs(interruptSpells) do
        if addonTable.PlayerSpellStatus.spells[cfg.spellID] ~= false then
            return false 
        end
    end
    return true
end

function addonTable.IsBurstPotionOnCooldown()
    for _, config in ipairs(COMMON_SPELL_CONFIG) do
        if config.name == "爆发药水" then
            for _, id in ipairs(config.ids) do
                if addonTable.PlayerSpellStatus.spells[id] == false then
                    return true
                end
            end
        end
    end
    return false
end

local EventListener = CreateFrame("Frame")
EventListener:RegisterEvent("PLAYER_LOGIN")
EventListener:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
EventListener:RegisterEvent("CHALLENGE_MODE_START")
EventListener:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")

EventListener:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_LOGIN" then
        for _, config in ipairs(COMMON_SPELL_CONFIG) do
            for _, spellID in ipairs(config.ids) do
                myMonitoredSpells[spellID] = config
                UpdateSpellStatus(spellID, true)
            end
        end

        local _, raceFile = UnitRace("player")
        local currentRaceSpells = RACE_SPELL_CONFIG[raceFile]
        if currentRaceSpells then
            for spellID, config in pairs(currentRaceSpells) do
                config.ids = { spellID }
                myMonitoredSpells[spellID] = config
                UpdateSpellStatus(spellID, true)
            end
        end

        RegisterInterrupts()

    elseif event == "PLAYER_SPECIALIZATION_CHANGED" then
        UnregisterInterrupts()
        RegisterInterrupts()

    elseif event == "CHALLENGE_MODE_START" then
        for spellID, timer in pairs(activeTimers) do
            if timer and not timer:IsCancelled() then
                timer:Cancel() 
            end
            activeTimers[spellID] = nil
        end
        for spellID in pairs(myMonitoredSpells) do
            UpdateSpellStatus(spellID, true)
        end

    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        local unitTarget, _, spellID = ...
        if unitTarget ~= "player" and unitTarget ~= "pet" then return end

        local config = myMonitoredSpells[spellID]
        if config then
            if not addonTable.PlayerSpellStatus.spells[spellID] then return end

            for _, id in ipairs(config.ids) do
                UpdateSpellStatus(id, false)
                if activeTimers[id] then
                    activeTimers[id]:Cancel()
                    activeTimers[id] = nil
                end
            end

            local primaryID = config.ids[1]
            activeTimers[primaryID] = C_Timer.NewTimer(config.cooldown, function()
                for _, id in ipairs(config.ids) do
                    UpdateSpellStatus(id, true)
                    activeTimers[id] = nil
                end

                if config.onReady then
                    config.onReady()
                end
            end)
        end
    end
end)