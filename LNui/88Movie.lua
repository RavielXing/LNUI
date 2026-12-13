U1PLUG["88Movie"] = function()
-- 过场动画“看过”记录存放在战网账号级存档中，同一战网下所有角色共享，lnui
LNuiMovieDB = LNuiMovieDB or {}
LNuiMovieDB.movie = LNuiMovieDB.movie or {}
LNuiMovieDB.scene = LNuiMovieDB.scene or {}

local movieSeen = LNuiMovieDB.movie
local sceneSeen = LNuiMovieDB.scene

-- 本次登录中正在正常播放、还没记为“看过”的动画
local playingMovie
local playingScene

local function PrintSkipped()
    print("|TInterface/AddOns/!!!163UI!!!/Textures/UI2-logo-small:20|t|cff19CCF9[老农整合包]:|r 已跳过看过的动画！")
end

-- 引擎内动画没有编号，改用客户端提供的动画名称做标识，取不到就返回 nil
local function GetSceneName()
    if not (C_Cinematic and C_Cinematic.GetCurrentCinematicSummary) then
        return
    end

    local name = C_Cinematic.GetCurrentCinematicSummary()

    if type(name) == "string" and name ~= "" then
        return name
    end
end

local skipAllAnimations = CreateFrame("Frame")
skipAllAnimations:RegisterEvent("PLAY_MOVIE")
skipAllAnimations:RegisterEvent("STOP_MOVIE")
skipAllAnimations:RegisterEvent("CINEMATIC_START")
skipAllAnimations:RegisterEvent("CINEMATIC_STOP")
skipAllAnimations:SetScript("OnEvent", function(_, event, movieID)

    if event == "PLAY_MOVIE" then
        if movieID and movieSeen[movieID] then
            if MovieFrame and MovieFrame.StopMovie then
                MovieFrame:StopMovie()
            end

            PrintSkipped()
        elseif movieID then
            playingMovie = movieID
        end
    elseif event == "STOP_MOVIE" then
        if playingMovie then
            movieSeen[playingMovie] = true
            playingMovie = nil
        end
    elseif event == "CINEMATIC_START" then
        local name = GetSceneName()

        if name and sceneSeen[name] then
            if CinematicFrame_CancelCinematic then
                CinematicFrame_CancelCinematic()
            elseif C_Cinematic and C_Cinematic.StopCinematic then
                C_Cinematic.StopCinematic()
            end

            PrintSkipped()
        elseif name then
            playingScene = name
        end
    elseif event == "CINEMATIC_STOP" then
        if playingScene then
            sceneSeen[playingScene] = true
            playingScene = nil
        end
    end
end)
end