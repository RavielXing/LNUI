
local addonName, addonTable = ...


local RAID_VOICE_ENCOUNTERS = {
    [3470] = true, 
    [3455] = true, 
    [3492] = true, 
}

addonTable.AudioTimeline = {

    [2139] = { 
        interval = 65, 
        startOffset = 0, 
        alerts = {
            [18] = "DaoShu3.ogg",
            [19] = "DaoShu2.ogg",
            [20] = "DaoShu1.ogg",
            [21] = "AnQuan.ogg",
            [46] = "DaoShu3.ogg",
            [47] = "DaoShu2.ogg",
            [48] = "DaoShu1.ogg",
            [49] = "AnQuan.ogg",
        }
    },

    [2142] = { 
        interval = 999, 
        startOffset = 0, 
        alerts = {
            [33] = "ZhuanHuoXiaoGuai.ogg",

        }
    },


    [2606] = { 
        interval = 40, 
        startOffset = 0, 
        alerts = {
            [13]  = "ZhuanHuoDaGuai.ogg",
        }
    },

    [3103] = { 
        interval = 57, 
        startOffset = 0, 
        alerts = {
            [14]  = "ZhunBeiXiaoGuai.ogg",
        }
    },

    [3105] = { 
        interval = 999, 
        startOffset = 0, 
        alerts = {
            [35]  = "DianMen.ogg",
            [92]  = "DianMen.ogg",
            [147]  = "DianMen.ogg",
            [205]  = "DianMen.ogg",
        }
    },
    


    [3209] = { 
        interval = 65, 
        startOffset = 0, 
        alerts = {
            [15]  = "WuMiaoHouAOE.ogg",
            [17]  = "DaoShu3.ogg",
            [18]  = "DaoShu2.ogg",
            [19]  = "DaoShu1.ogg",
            [20]  = "XiaoXinJiTui.ogg",
            [23]  = "TanKeJieQuan.ogg",
            [40]  = "WuMiaoHouAOE.ogg",
            [42]  = "DaoShu3.ogg",
            [43]  = "DaoShu2.ogg",
            [44]  = "DaoShu1.ogg",
            [45]  = "XiaoXinJiTui.ogg",
            [48]  = "TanKeJieQuan.ogg",
        }
    },

    [3285] = { 
        interval = 70, 
        startOffset = 0, 
        alerts = {
            [15]  = "DuoQuan.ogg",
            [51]  = "DuoQuan.ogg",
        }
    },




    [3286] = { 
        interval = 50, 
        startOffset = 0, 
        alerts = {
            [35]  = { circle = 3 },
        }
    },




    [3287] = { 
        interval = 53, 
        startOffset = 0, 
        alerts = {
            [24]  = { file = "KuaiKaiJianShang.ogg", role = {"HEALER", "DAMAGER"} },
        }
    },


    [3456] = { 
        interval = 999, 
        startOffset = 0, 
        alerts = {
            [0]  = "ZhunBeiAOE.ogg",
            [2]  = "ZhuYiDuoQuan.ogg",
            [28] = "ZhuYiJieQuan.ogg",
        }
    },

    [3470] = { 
        interval = 999, 
        startOffset = 0, 
        alerts = {
            [2]  = "ZhuYiDuoQuan.ogg",
            [22] = { file = "QuSanMoFa.ogg", role = "HEALER" },
        }
    },






    [3455] = { 
        [16] = { 
            interval = 999, 
            startOffset = 0, 
            alerts = {
                [20]   = { circle = 4 }, 
                [104]  = { circle = 4 }, 
                [188]  = { circle = 4 }, 
                [266]  = { file = "GeRenJianShang.ogg", role = {"HEALER", "DAMAGER"} }, 
                [272]  = { circle = 4 }, 
                [300]  = { file = "GeRenJianShang.ogg", role = {"HEALER", "DAMAGER"} }, 
                [356]  = { circle = 4 }, 
                [357]  = { file = "GeRenJianShang.ogg", role = {"HEALER", "DAMAGER"} }, 
            }
        },
    },

    [3492] = { 
        [15] = { 
            interval = 999, 
            startOffset = 0, 
            alerts = {
                [24]  = "FenTanShangHai.ogg", 
                [35]  = "DuoKaiDaQuan.ogg", 
                [87]  = "DuoKaiDaQuan.ogg", 
                [118] = "FenTanShangHai.ogg", 
                [150] = "DaoShu5.ogg", 
                [151] = "DaoShu4.ogg", 
                [152] = "DaoShu3.ogg", 
                [153] = "DaoShu2.ogg", 
                [154] = "DaoShu1.ogg", 
                [156] = "YiShangJieShu.ogg", 
                [188] = "ZhunBeiLaXian.ogg", 
                [195] = { file = "GeRenJianShang.ogg", role = {"HEALER", "DAMAGER"} }, 
                [300] = "DaoShu5.ogg", 
                [301] = "DaoShu4.ogg", 
                [302] = "DaoShu3.ogg", 
                [303] = "DaoShu2.ogg", 
                [304] = "DaoShu1.ogg", 
                [305] = "YiShangJieShu.ogg", 
                [330] = { file = "GeRenJianShang.ogg", role = {"HEALER", "DAMAGER"} }, 
                [412] = "ZhuYiDuoBo.ogg", 
                [426] = "DaoShu5.ogg", 
                [427] = "DaoShu4.ogg", 
                [428] = "DaoShu3.ogg", 
                [429] = "DaoShu2.ogg", 
                [430] = "DaoShu1.ogg", 
                [451] = { file = "ZhuanHuoDaGuai.ogg", role = {"DAMAGER", "TANK"} }, 
                [467] = "ZhuYiDuoBo.ogg", 
                [472] = { file = "GeRenJianShang.ogg", role = {"HEALER", "DAMAGER"} }, 
                [474] = "ChangDiQieHuan.ogg", 
                [476] = "DaoShu5.ogg", 
                [477] = "DaoShu4.ogg", 
                [478] = "DaoShu3.ogg", 
                [479] = "DaoShu2.ogg", 
                [480] = "DaoShu1.ogg", 
                [511] = { file = "ZhuanHuoDaGuai.ogg", role = {"DAMAGER", "TANK"} }, 
                [517] = "ZhuYiDuoBo.ogg", 
                [537] = "DaoShu5.ogg", 
                [538] = "DaoShu4.ogg", 
                [539] = "DaoShu3.ogg", 
                [540] = "DaoShu2.ogg", 
                [541] = "DaoShu1.ogg", 
                [561] = "ZhuYiDuoBo.ogg", 
                [568] = { file = "BaoFaYaoShui.ogg", role = {"DAMAGER", "TANK"} }, 
                [589] = "DaoShu5.ogg", 
                [590] = "DaoShu4.ogg", 
                [591] = "DaoShu3.ogg", 
                [592] = "DaoShu2.ogg", 
                [593] = "DaoShu1.ogg", 
                [594] = "YiShangJieShu.ogg", 
            }
        },

    },




    [3379] = { 
            [16] = { 
                interval = 999, 
                startOffset = 0, 
                alerts = {
                    [33]   = "DaoShu3.ogg", 
                    [34]   = "DaoShu2.ogg", 
                    [35]   = "DaoShu1.ogg", 

                    [79]   = "DaoShu3.ogg", 
                    [80]   = "DaoShu2.ogg", 
                    [81]   = "DaoShu1.ogg", 

                    [93]   = { file = "GeRenJianShang.ogg", role = {"HEALER", "DAMAGER"} }, 

                    [143]   = "DaoShu3.ogg", 
                    [144]   = "DaoShu2.ogg", 
                    [145]   = "DaoShu1.ogg", 

                    [187]   = "DaoShu3.ogg", 
                    [188]   = "DaoShu2.ogg", 
                    [189]   = "DaoShu1.ogg", 

                    [253]   = "DaoShu3.ogg", 
                    [254]   = "DaoShu2.ogg", 
                    [255]   = "DaoShu1.ogg", 

                    [363]   = "DaoShu3.ogg", 
                    [364]   = "DaoShu2.ogg", 
                    [365]   = "DaoShu1.ogg", 

                    [370]   = { file = "GeRenJianShang.ogg", role = {"HEALER", "DAMAGER"} }, 

                    [407]   = "DaoShu3.ogg", 
                    [408]   = "DaoShu2.ogg", 
                    [409]   = "DaoShu1.ogg", 
                }
            },
        },




}

local function ResolveDifficultyData(bossData)
    if bossData.interval ~= nil then return bossData end

    local _, _, difficultyID = GetInstanceInfo()

    return difficultyID and bossData[difficultyID] or nil
end

local startTime = 0
local currentEncounterID = 0
local lastPlayedSecond = -1

local frame = CreateFrame("Frame")

local function OnUpdate(self, elapsed)
    if startTime == 0 or currentEncounterID == 0 then return end

    local now = GetTime()
    local currentSecond = math.floor(now - startTime)
    if currentSecond < 0 or currentSecond == lastPlayedSecond then return end
    lastPlayedSecond = currentSecond

    local bossData = addonTable.AudioTimeline[currentEncounterID]
    if not bossData then return end

    bossData = ResolveDifficultyData(bossData)
    if not bossData then return end

    if DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.raidVoiceDisabled
        and RAID_VOICE_ENCOUNTERS[currentEncounterID] then
        return
    end

    local relativeTime = now - startTime - bossData.startOffset
    if relativeTime >= 0 then
        local moduloTime = relativeTime % bossData.interval
        
        local playerRole = UnitGroupRolesAssigned("player")

        for triggerTime, alert in pairs(bossData.alerts) do
            if moduloTime >= triggerTime and moduloTime < (triggerTime + 0.8) then
                local soundFile, requiredRole, circleCfg, circleCheckCast, extraFunc = nil, nil, nil, nil, nil

                if type(alert) == "table" then
                    soundFile       = alert.file
                    requiredRole    = alert.role
                    circleCfg       = alert.circle        
                    circleCheckCast = alert.circleCheckCast
                    extraFunc       = alert.func          
                else
                    soundFile = alert
                end

                local roleMatched = false
                if not requiredRole then
                    roleMatched = true
                elseif type(requiredRole) == "string" then
                    roleMatched = (requiredRole == playerRole)
                elseif type(requiredRole) == "table" then
                    for _, r in ipairs(requiredRole) do
                        if r == playerRole then
                            roleMatched = true
                            break
                        end
                    end
                end

                if roleMatched then
                    if soundFile then
                        local potionOnCD = soundFile == "BaoFaYaoShui.ogg"
                            and addonTable.IsBurstPotionOnCooldown
                            and addonTable.IsBurstPotionOnCooldown()
                        if not potionOnCD then
                            PlaySoundFile(addonTable.GetMediaPath() .. soundFile, DiGuaTimelineAudioHelper.audioChannel)
                        end
                    end

                    local circleSeconds, circleCheck = nil, nil
                    if type(circleCfg) == "table" then
                        circleSeconds, circleCheck = circleCfg.seconds, circleCfg.checkCast
                    else
                        circleSeconds, circleCheck = circleCfg, circleCheckCast
                    end
                    if circleSeconds and addonTable.StartCircleTimerBySeconds then
                        addonTable.StartCircleTimerBySeconds(circleSeconds, circleCheck)
                    end

                    if type(extraFunc) == "function" then
                        local ok, err = pcall(extraFunc)
                        if not ok then
                            print("|cffffd100[DiGua]|r 时间轴自定义函数出错: " .. tostring(err))
                        end
                    end
                end
                break 
            end
        end
    end
end

frame:RegisterEvent("ENCOUNTER_START")
frame:RegisterEvent("ENCOUNTER_END")

local function SafeRegisterAuras()
    C_Timer.After(0.5, function()
        if not DiGuaTimelineAudioHelper.bossVoiceEnabled then
            if addonTable.RegisterNormalAuras then
                addonTable.RegisterNormalAuras()
            end
        end
    end)
end

frame:SetScript("OnEvent", function(self, event, encounterID)
    if event == "ENCOUNTER_START" then
        if not DiGuaTimelineAudioHelper.bossVoiceEnabled then
            if addonTable.UnregisterNormalAuras then
                addonTable.UnregisterNormalAuras()
            end
            return
        end

        currentEncounterID = encounterID
        startTime = GetTime()
        lastPlayedSecond = -1
        frame:SetScript("OnUpdate", OnUpdate)

    elseif event == "ENCOUNTER_END" then
        startTime = 0
        currentEncounterID = 0
        frame:SetScript("OnUpdate", nil)

        if not DiGuaTimelineAudioHelper.bossVoiceEnabled then
            if not InCombatLockdown() then
                SafeRegisterAuras()
            else
                self:RegisterEvent("PLAYER_REGEN_ENABLED")
            end
        end

    elseif event == "PLAYER_REGEN_ENABLED" then
        SafeRegisterAuras()
        self:UnregisterEvent("PLAYER_REGEN_ENABLED")
    end
end)

function addonTable.GetStartTime() return startTime end
function addonTable.GetEncounterID() return currentEncounterID end
