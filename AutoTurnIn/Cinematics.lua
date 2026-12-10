local _, ptable = ...
local L = ptable.L

function AutoTurnIn:CinematickHooks()
    self:RegisterEvent("CINEMATIC_START")
    self:RegisterEvent("PLAY_MOVIE")
end

local function shouldSkipVideo(flag)
    return ((flag == 2 and IsInInstance()) or flag == 3)
end

local deferFrame = CreateFrame("Frame")
deferFrame:Hide()
deferFrame:SetScript("OnEvent", function()
    deferFrame:UnregisterEvent("PLAYER_REGEN_ENABLED")
    local profile = AutoTurnIn.db and AutoTurnIn.db.profile

    if not profile then
        return
    end

    if AutoTurnIn.defer.cinematic then
        AutoTurnIn.defer.cinematic = false

        if shouldSkipVideo(profile.skip_cinematics) then
            AutoTurnIn:SecureCall(CinematicFrame_CancelCinematic)
            AutoTurnIn:Print(L["cinematic skipped"])
        end
    end

    local movieId = AutoTurnIn.defer.movieId

    if movieId then
        AutoTurnIn.defer.movieId = nil

        if shouldSkipVideo(profile.skip_movies) then
            AutoTurnIn.db.skippedMovieId = movieId
            AutoTurnIn:SecureCall(GameMovieFinished)
            AutoTurnIn:Print(L["movie skipped. Replay avaialbe with /au replay"])
        end
    end
end)

function AutoTurnIn:CINEMATIC_START()
    local profile = AutoTurnIn.db and AutoTurnIn.db.profile

    if not profile then
        return
    end

    if shouldSkipVideo(profile.skip_cinematics) then
        if InCombatLockdown() then
            AutoTurnIn.defer.cinematic = true
            deferFrame:RegisterEvent("PLAYER_REGEN_ENABLED")

            return
        end

        AutoTurnIn:SecureCall(CinematicFrame_CancelCinematic)
        self:Print(L["cinematic skipped"])
    end
end

function AutoTurnIn:PLAY_MOVIE(...)
    local profile = AutoTurnIn.db and AutoTurnIn.db.profile

    if not profile then
        return
    end

    if shouldSkipVideo(profile.skip_movies) then
        local _, movieId = ...

        if InCombatLockdown() then
            AutoTurnIn.defer.movieId = movieId
            deferFrame:RegisterEvent("PLAYER_REGEN_ENABLED")

            return
        end

        AutoTurnIn.db.skippedMovieId = movieId
        AutoTurnIn:SecureCall(GameMovieFinished)
        self:Print(L["movie skipped. Replay avaialbe with /au replay"])
    end
end

function AutoTurnIn:DEPRECATED_CinematickHooks()
    self:Print(L["CinematickHooks HOOKED"])
    CinematicFrame:HookScript("OnShow", function()
        if ((AutoTurnIn.db.profile.skip_cinematics == 2 and IsInInstance()) or AutoTurnIn.db.profile.skip_cinematics == 3)
        	and CinematicFrame:IsShown()
        	and CinematicFrame.closeDialog
        	and CinematicFrameCloseDialogConfirmButton
        then
            CinematicFrameCloseDialog:Hide()
            CinematicFrameCloseDialogConfirmButton:Click()
        end
    end)

    CinematicFrame:HookScript("OnKeyDown", function(_, key)
        if AutoTurnIn.db.profile.skip_cinematics > 1
        	and key == "ESCAPE"
        	and CinematicFrame:IsShown()
        	and CinematicFrame.closeDialog
        	and CinematicFrameCloseDialogConfirmButton
        then
            CinematicFrameCloseDialog:Hide()
        end
    end)

    CinematicFrame:HookScript("OnKeyUp", function(_, key)
        if AutoTurnIn.db.profile.skip_cinematics > 1
        	and (key == "SPACE" or key == "ESCAPE" or key == "ENTER")
        	and CinematicFrame:IsShown()
        	and CinematicFrame.closeDialog
        	and CinematicFrameCloseDialogConfirmButton
        then
            CinematicFrameCloseDialogConfirmButton:Click()
        end
    end)

    MovieFrame:HookScript("OnShow", function()
        if ((AutoTurnIn.db.profile.skip_movies == 2 and IsInInstance()) or AutoTurnIn.db.profile.skip_movies == 3)
        	and MovieFrame:IsShown()
        	and MovieFrame.CloseDialog
        	and MovieFrame.CloseDialog.ConfirmButton
        then
            MovieFrame.CloseDialog.ConfirmButton:Click()
        end
    end)

    MovieFrame:HookScript("OnKeyUp", function(_, key)
        if AutoTurnIn.db.profile.skip_movies > 1
	        and (key == "SPACE" or key == "ESCAPE" or key == "ENTER")
	        and MovieFrame:IsShown()
	        and MovieFrame.CloseDialog
	        and MovieFrame.CloseDialog.ConfirmButton
     	then
            MovieFrame.CloseDialog.ConfirmButton:Click()
        end
    end)
end
