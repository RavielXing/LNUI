local _, U1 = ...
U1.start_timestamp = debugprofilestop()
U1.get_timestamp = function() return DEBUG_MODE and format(" (+%.3f)", (debugprofilestop() - U1.start_timestamp)/1000) or "" end
U1_WOW10 = select(4, GetBuildInfo()) >= 100000
U1PlayerName = UnitName("player")
U1PlayerGuid = UnitGUID("player")
U1PlayerClass = select(2, UnitClass("player"))

function InterfaceOptions_AddCategory(frame, addOn, position)
	frame.OnCommit = frame.okay;
	frame.OnDefault = frame.default;
	frame.OnRefresh = frame.refresh;

	if frame.parent then
		local category = Settings.GetCategory(frame.parent);
		local subcategory, layout = Settings.RegisterCanvasLayoutSubcategory(category, frame, frame.name, frame.name);
		subcategory.ID = frame.name;

		return subcategory, category;
	else
		local category, layout = Settings.RegisterCanvasLayoutCategory(frame, frame.name, frame.name);
		category.ID = frame.name;
		Settings.RegisterAddOnCategory(category);

		return category;
	end
end

local function _u1NormalizeAddonName(name)

	if type(name) == "number" then
		local n = C_AddOns.GetAddOnInfo(name)

		return n and n:lower() or nil
	end

	if type(name) == "string" then return name:lower() end
end

-- lnui: 受保护插件(插件中心/老农工具箱)不允许被关闭,统一在此纠正状态,返回 true 表示该插件受保护
U1KeepProtectedEnabled = function(name)
	local n = _u1NormalizeAddonName(name)
	local info = n and U1GetAddonInfo and U1GetAddonInfo(n)
	if not info or not info.protected then return false end
	-- lnui: 作者标记"版本更新暂时禁用"的插件优先,不受保护限制
	if info.temporarilyForceDisable then return false end
	if U1DB and U1DB.addons then U1DB.addons[n] = 1 end
	if C_AddOns.GetAddOnEnableState(n, U1PlayerGuid) < 2 then U1EnableAddOn(n) end

	return true
end

U1DisableAddOn = function(name)
	-- lnui: 受保护插件不允许被关闭,所有停用路径在此拦截
	if U1KeepProtectedEnabled(name) then return end
	C_AddOns.DisableAddOn(name, U1PlayerGuid)

	if U1DB and U1DB.shareAddonEnable and U1Profiles then
		local n = _u1NormalizeAddonName(name)
		if n then U1Profiles:SyncToSharedProfile(n, 0) end
	end
end

U1EnableAddOn = function(name)
	C_AddOns.EnableAddOn(name, U1PlayerGuid)

	if U1DB and U1DB.shareAddonEnable and U1Profiles then
		local n = _u1NormalizeAddonName(name)
		if n then U1Profiles:SyncToSharedProfile(n, 1) end
	end
end

-- lnui: 12.1.7 起，插件自己按钮的脚本里调重载会被拦下（聊天框提示“插件导致界面行为失效”），
-- 只有暴雪 StaticPopup 的按钮回调可以。导入流程已改为走确认框，这里只留给 /rl 等入口使用。
local function u1DoReload()
	if type(UIReload) == "function" then pcall(UIReload) end
	if type(ConsoleExec) == "function" then pcall(ConsoleExec, "ReloadUI") end
	if type(ReloadUI) == "function" then pcall(ReloadUI) end
end

U1ReloadUI = u1DoReload
local f01 = CreateFrame("Frame")
f01:RegisterEvent("VARIABLES_LOADED")
f01:SetScript("OnEvent", function(self)

    if U1DBG and not U1DBG.bossGuide9 then
        U1DBG.bossGuide9 = true

        if not U1IsAddonEnabled("AbyBossGuide") then
            CoreScheduleTimer(false, 3, U1LoadAddOn, "AbyBossGuide")
        end
    end

    u1debug = DEBUG_MODE and CoreDebug or noop

    if U1DB and U1DB.configs then
        -- lnui: 额外设置已并入老农设置,姓名板距离选项的配置路径随之变为 !!!163ui!!!
        local c = U1DB.configs["!!!163ui!!!/cvar_nameplateMaxDistance"]

        if c == "0" or c == "nil" then
            U1DB.configs["!!!163ui!!!/cvar_nameplateMaxDistance"] = "60"
        end
    end

    local dist = GetCVar("nameplateMaxDistance")

    if not dist or dist == "0" or dist == "nil" or dist == 0 then
        SetCVar("nameplateMaxDistance", 60)
    end

    SetCVar("scriptErrors", DEBUG_MODE and 1 or 0)
    self:UnregisterAllEvents()
end)

SetCVar("predictedHealth", "1")
local sum = 0 for i = 1, C_AddOns.GetNumAddOns() do sum = sum + C_AddOns.GetAddOnEnableState(i, U1PlayerGuid) end
U1.restoreFromDisableAll = sum == 2
local localeMetaTable = {__newindex = function(t, k, v) rawset(t, k, v==true and k or v) end}

function NewLocale()
    local loc = GetLocale();

    return setmetatable({[loc]=true}, localeMetaTable);
end

U1.L = NewLocale()
local L = U1.L
U1.CN = GetLocale():sub(1, 2) == "zh"
local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("VARIABLES_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("PLAYER_LOGOUT")
U1.eventframe = f

function normalize(num, min, max)
    return (num < min and min) or (num > max and max) or num;
end

function U1Message(text, r, g, b, chatFrame)
    local LNicon = "|TInterface/AddOns/!!!163UI!!!/Textures/UI2-logo-small.blp:20|t"
    (chatFrame or DEFAULT_CHAT_FRAME):AddMessage(LNicon .. L["|cffcd1a1c【爱不易】|r- "] .. text, r, g, b);
end

local allChatFrameFuncs = {}

local function runAllFuncs()
    local frames = {}
    local min_pos = 999999999999

    for _, chatFrameName in pairs(CHAT_FRAMES) do
        local frame = _G[chatFrameName];

        if frame then
            tinsert(frames, frame)
            frame._aby_cf_func_pos = frame._aby_cf_func_pos or 1
            min_pos = min(min_pos, frame._aby_cf_func_pos)
        end
    end

    for i = min_pos, #allChatFrameFuncs do
        local func = allChatFrameFuncs[i]
        local a1,a2,a3,a4,a5,a6,a7,a8 = unpack(func[3], 1, func[2])

        for _, frame in ipairs(frames) do
            if frame._aby_cf_func_pos <= i then
                (func[1])(frame, a1,a2,a3,a4,a5,a6,a7,a8)
                frame._aby_cf_func_pos = i + 1
            end
        end
    end
end

function WithAllAndFutureChatFrames(func, ...)
    if not func then return end
    local args = {}
    local args_len = select("#", ...)

    for i = 1, args_len do
        args[i] = select(i, ...)
    end

    local num = #allChatFrameFuncs + 1
    allChatFrameFuncs[#allChatFrameFuncs + 1] = { func, args_len, args}
    runAllFuncs()
end

hooksecurefunc("FCF_OpenTemporaryWindow", function()
    runAllFuncs()
end)

function WithAllChatFrameOnce(func, ...)

    for _, chatFrameName in pairs(CHAT_FRAMES) do
        local frame = _G[chatFrameName];
        if frame then func(frame, ...) end
    end
end

function WithAllChatFrameCheckLoading(loading, func, ...)

    if loading then
        return WithAllAndFutureChatFrames(func, ...)
    else
        return WithAllChatFrameOnce(func, ...)
    end
end

local playSoundFileOrigin = PlaySoundFile
PlaySoundFile = function(file, channel, ...)
    if not file then return end

    if type(file) == "number" and file < 500000 then
        return PlaySound(file, channel, false)
    else
        return playSoundFileOrigin(file, channel, ...)
    end
end

if not oisv then return end

local function checkActionBarButtonEventsFrame(test)

    for k, frame in pairs(ActionBarButtonEventsFrame.frames) do
        if frame == test then break end
        print("----- oisv", frame:GetName(), "----")
        oisv(frame)
    end
end

local happened = false
hooksecurefunc("StartChargeCooldown", function(self)
    if happened then return end

    if self:GetName() and issecurevariable(self:GetName()) and not issecurevariable(self, "chargeCooldown") then
        happened = true
        print("StartChargeCooldown Taint", self:GetName(), debugstack())
        print("============ oisv =============")
        oisv(self)
        print("============ events =============")
        dump(events[self])
        checkActionBarButtonEventsFrame(self)
    end
end)
