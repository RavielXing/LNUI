local addonName, addonTable = ...
local INSTANCE_JINJI = 1762
local INSTANCE_LIEDU = 3004
local RAID_DIFFICULTY_HEROIC = 15
local RAID_DIFFICULTY_MYTHIC = 16

local function IsMythicPlusActive()
    if not (C_ChallengeMode and C_ChallengeMode.GetActiveKeystoneInfo) then return false end
    local keystoneLevel = C_ChallengeMode.GetActiveKeystoneInfo()

    return keystoneLevel ~= nil and keystoneLevel >= 2
end

local function ShouldAutoSkip()
    local db = DiGuaTimelineAudioHelper
    if db and db.cinematicSkipEnabled == false then return false end
    local difficultyID = select(3, GetInstanceInfo())
    local instanceID   = select(8, GetInstanceInfo())

    if instanceID == INSTANCE_JINJI then
        return IsMythicPlusActive()
    end

    if instanceID == INSTANCE_LIEDU then
        return difficultyID == RAID_DIFFICULTY_HEROIC
            or difficultyID == RAID_DIFFICULTY_MYTHIC
    end

    return false
end

local function StopRealCinematic()
    if type(StopCinematic) ~= "function" then return false end
    StopCinematic()

    return true
end

local function CancelSceneIfPossible()

    if type(CanCancelScene) ~= "function" or type(CancelScene) ~= "function" then
        return false
    end

    if CanCancelScene() then
        CancelScene()

        return true
    end

    return false
end

local function SkipCinematic(canBeCancelled)

    if canBeCancelled == false then
        return CancelSceneIfPossible() or StopRealCinematic()
    end

    return StopRealCinematic() or CancelSceneIfPossible()
end

local function SkipMovie()
    if not MovieFrame then return false end
    if type(MovieFrame.IsShown) == "function" and not MovieFrame:IsShown() then return false end

    if type(MovieFrame.StopMovie) == "function" then
        local ok = pcall(MovieFrame.StopMovie, MovieFrame)
        if ok then return true end
    end

    MovieFrame:Hide()

    return true
end

local function NotifySkipped()
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("CINEMATIC_START")
frame:RegisterEvent("PLAY_MOVIE")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function(self, event, canBeCancelled)
    if not ShouldAutoSkip() then return end

    if event == "CINEMATIC_START" then
        if SkipCinematic(canBeCancelled) then NotifySkipped() end
    elseif event == "PLAY_MOVIE" then
        if SkipMovie() then NotifySkipped() end
    elseif event == "PLAYER_ENTERING_WORLD" then
        C_Timer.After(0.3, function()
            if not ShouldAutoSkip() then return end

            if CinematicFrame and CinematicFrame:IsShown() then
                if SkipCinematic(CinematicFrame.isRealCinematic) then NotifySkipped() end
            end
        end)
    end
end)

addonTable.SkipCurrentCinematic = function() return SkipCinematic(true) end
