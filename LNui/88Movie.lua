U1PLUG["88Movie"] = function()
-- 过场动画“看过”记录存放在战网账号级存档中，同一战网下所有角色共享，lnui
LNuiMovieDB = LNuiMovieDB or {}
LNuiMovieDB.movie = LNuiMovieDB.movie or {}
LNuiMovieDB.scene = LNuiMovieDB.scene or {}

local movieSeen = LNuiMovieDB.movie
local sceneSeen = LNuiMovieDB.scene

-- 这几个动画永不拦截：萨格拉斯之墓开场、破碎海滩双方开场，拦了会卡剧情和任务
local neverFilter = {
    [486] = true,
    [487] = true,
    [488] = true,
    [489] = true,
    [490] = true,
}

local IsEncounterInProgress = IsEncounterInProgress or (C_InstanceEncounter and C_InstanceEncounter.IsEncounterInProgress)

local lastNotice = 0

-- 父选项关掉后立刻失效，不用重载界面，lnui
local function IsEnabled()
    if not U1GetCfgValue then return true end

    return U1GetCfgValue("LNui", "88Movie", true) ~= false
end

-- 子选项没存过值时按默认值走，lnui
local function GetOption(name, default)
    if not U1GetCfgValue then return default end

    local value = U1GetCfgValue("LNui", "88Movie/" .. name, true)

    if value == nil then return default end

    return value
end

local function NotifySkipped()
    -- 连续跳多个动画时只提示一次，免得刷屏，lnui
    if GetTime() - lastNotice < 3 then return end

    lastNotice = GetTime()
    U1Message(LOCALE_zhCN and "已跳过过场动画！" or "已跳過過場動畫！", 0.2, 1.0, 0.2)
end

-- 预渲染动画：新版客户端 StopMovie 可能受限，逐级兜底；只隐藏会留下声音，lnui
local function StopMovie()
    if not MovieFrame then return end

    if type(MovieFrame.StopMovie) == "function" then
        pcall(MovieFrame.StopMovie, MovieFrame)
    end

    if not MovieFrame:IsShown() then return end

    if GameMovieFinished then
        pcall(GameMovieFinished)
    end

    MovieFrame:Hide()
end

-- 真实过场用 StopCinematic，可取消的场景用 CancelScene，接口缺失就返回 false，lnui
local function TryStopCinematic()
    if type(StopCinematic) ~= "function" then return false end

    pcall(StopCinematic)

    return true
end

local function TryCancelScene()
    if type(CanCancelScene) ~= "function" or type(CancelScene) ~= "function" then return false end

    local ok, canCancel = pcall(CanCancelScene)

    if not ok or not canCancel then return false end

    pcall(CancelScene)

    return true
end

-- 首选方式停不掉时换另一种，最后兜底旧接口，lnui
local function StopScene(realFirst)
    if realFirst then
        if TryStopCinematic() then return end

        if TryCancelScene() then return end
    else
        if TryCancelScene() then return end

        if TryStopCinematic() then return end
    end

    if CinematicFrame_CancelCinematic then
        pcall(CinematicFrame_CancelCinematic)
        return
    end

    if CinematicFrame then CinematicFrame:Hide() end
end

-- 窗口偶尔比事件晚一步弹出，补一次检查，lnui
local function RetryMovie()
    C_Timer.After(0.25, function()
        if MovieFrame and MovieFrame:IsShown() then StopMovie() end
    end)
end

-- 首选方式没停掉，就换另一种再试一次，lnui
local function RetryScene(realFirst)
    C_Timer.After(0.25, function()
        if not (CinematicFrame and CinematicFrame:IsShown()) then return end

        StopScene(not realFirst)
    end)
end

-- 只认地下城和团本：场景战役受暴雪保护，要塞也不算副本
local function InInstanceRestricted()
    local isInstance, instanceType = IsInInstance()

    if not isInstance or instanceType == "scenario" then return false end

    if C_Garrison and C_Garrison.IsOnGarrisonMap then
        local ok, onGarrison = pcall(C_Garrison.IsOnGarrisonMap, C_Garrison)

        if ok and onGarrison then return false end
    end

    return true
end

-- 三条判定：Boss 战斗中、副本内、仅第一次播放，命中任意一条才跳，lnui
local function AllowSkip(seenTable, id)
    local allow = false

    if GetOption("skipInFight", true) and IsEncounterInProgress and IsEncounterInProgress() then
        allow = true
    end

    if not allow and GetOption("skipInInstance", true) and InInstanceRestricted() then
        allow = true
    end

    -- 第一次照常放完并记下，防止剧情或任务因为跳过而卡住，lnui
    if allow and GetOption("onlyFirstTime", true) and not seenTable[id] then
        seenTable[id] = true
        allow = false
    end

    return allow
end

-- 引擎过场没有编号，用地图加子区域做标识，取不到就放弃，lnui
local function SceneKey()
    local mapID = C_Map.GetBestMapForUnit("player")

    if not mapID then return end

    return mapID .. (GetSubZoneText() or "")
end

-- 帧挂在全局上，反复开关功能时不重复注册事件，lnui
LNuiMovieWatcher = LNuiMovieWatcher or CreateFrame("Frame")
LNuiMovieWatcher:RegisterEvent("PLAY_MOVIE")
LNuiMovieWatcher:RegisterEvent("CINEMATIC_START")
LNuiMovieWatcher:RegisterEvent("PLAYER_ENTERING_WORLD")
LNuiMovieWatcher:SetScript("OnEvent", function(_, event, arg1)
    if not IsEnabled() then return end

    if event == "PLAY_MOVIE" then
        if not arg1 or neverFilter[arg1] then return end

        if AllowSkip(movieSeen, arg1) then
            StopMovie()
            RetryMovie()
            NotifySkipped()
        end
    elseif event == "CINEMATIC_START" then
        local key = SceneKey()

        -- 取不到地图就不动手，免得误杀剧情，lnui
        if not key then return end

        if AllowSkip(sceneSeen, key) then
            StopScene(arg1 ~= false)
            RetryScene(arg1 ~= false)
            NotifySkipped()
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        -- 进图瞬间开始的过场可能早于本插件加载，补一次检查，lnui
        C_Timer.After(0.3, function()
            if not IsEnabled() then return end
            if not (CinematicFrame and CinematicFrame:IsShown()) then return end

            local key = SceneKey()

            if not key then return end

            if AllowSkip(sceneSeen, key) then
                StopScene(CinematicFrame.isRealCinematic and true or false)
                NotifySkipped()
            end
        end)
    end
end)
end
