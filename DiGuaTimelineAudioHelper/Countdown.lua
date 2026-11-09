local _, addonTable = ...
local Countdown = {}
addonTable.Countdown = Countdown 

local ticker = nil

function Countdown:Stop()
    if ticker then
        ticker:Cancel()
        ticker = nil
    end
end

function Countdown:PlayReadyCheckVoice()
    if C_AddOns.IsAddOnLoaded("DBM-Core") or C_AddOns.IsAddOnLoaded("BigWigs") then
        return 
    end
    local _, battleTag = BNGetInfo()
    if battleTag and battleTag:find("简繁") then
        return
    end
    local channel = DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.audioChannel or "Master"
    local path = addonTable.GetMediaPath() .. "JiuWeiQueRen.ogg"
    PlaySoundFile(path, channel)
end

function Countdown:Start(timeRemaining)
    if C_AddOns.IsAddOnLoaded("DBM-Core") or C_AddOns.IsAddOnLoaded("BigWigs") then
        return 
    end

    local currentMediaPath = addonTable.GetMediaPath()
    self:Stop() 

    local totalSeconds = math.ceil(timeRemaining)
    if totalSeconds <= 0 then return end

    local function PlayVoice(num)
        local channel = DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.audioChannel or "Master"
        local path = currentMediaPath .. "DaoShu" .. num .. ".ogg"
        PlaySoundFile(path, channel)
    end

    local currentTick = totalSeconds - 1

    local isTenSec = DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.tenSecCountDown
    if (isTenSec and totalSeconds <= 10) or (not isTenSec and totalSeconds <= 5) then
        PlayVoice(totalSeconds)
    end

    if totalSeconds > 1 then
        ticker = C_Timer.NewTicker(1, function()
            if currentTick > 0 then
                if isTenSec then
                    if currentTick <= 10 then
                        PlayVoice(currentTick)
                    end
                else
                    if currentTick <= 5 then
                        PlayVoice(currentTick)
                    end
                end
                
                currentTick = currentTick - 1
            else
                self:Stop()
            end
        end, totalSeconds - 1)
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("START_PLAYER_COUNTDOWN")
frame:RegisterEvent("CANCEL_PLAYER_COUNTDOWN")
frame:RegisterEvent("READY_CHECK") 

frame:SetScript("OnEvent", function(_, event, ...)
    if event == "START_PLAYER_COUNTDOWN" then
        local _, timeRemaining = ...
        Countdown:Start(timeRemaining)
    elseif event == "CANCEL_PLAYER_COUNTDOWN" then
        Countdown:Stop()
    elseif event == "READY_CHECK" then
        Countdown:PlayReadyCheckVoice()
    end
end)