RequestProtection = {}
local RP = RequestProtection
local debug = function() end
local submitRequest, doneRequest --private declaration
local stats = {} --各个函数调用状态
local mirror = {} --事件映射回API
local enteredWorld = IsLoggedIn()

--要保护的函数和对应的事件
local PROTECT_LIST = {

    SetAchievementComparisonUnit = {
        event = "INSPECT_ACHIEVEMENT_READY",
        pattern = "UIParent%.lua:%d-: in function `InspectAchievements'",
        guid_getter = function(...) return UnitGUID(...) end,
        timeout = 120,
        interval = 5,
        clear = "ClearAchievementComparisonUnit"
    },
}

local function scheduleOrBlock(schedule, name, reqFuncOrArgs, callback)
    assert(PROTECT_LIST[name], "This function is not protected.")
    local stat = stats[name]
    if stat.timeout or stat.interval then
        --如果已有调用信息，则入根据是否schedule决定入队列还是返回blocked
        if shedule then
            table.insert(stat.queue, {reqFuncOrArgs, callback})
        else
            RunOnNextFrame(callback, false, "blocked")
        end
    else
        submitRequest(name, reqFuncOrArgs, callback, true)
    end
end

function RP:Schedule(name, reqFuncOrArgs, callback)
    scheduleOrBlock(true, name, reqFuncOrArgs, callback)
end

function RP:Call(name, reqFuncOrArgs, callback)
    scheduleOrBlock(false, name, reqFuncOrArgs, callback)
end

function RP:hook(name, func)
	assert(type(_G[name])=="function", "Bad arg1, string function name expected")
	assert(type(func)=="function", "Bad arg2, function expected")

	self.origins = self.origins or {}
	self.hooks = self.hooks or {}

	if not self.origins[name] then
		self.origins[name] = _G[name]
		_G[name] = function(...) return self.hooks[name](...) end
	end
	self.hooks[name] = func
end

local frame = WW:Frame():RegisterEvent("ADDON_LOADED") --处理InspectFrame报错的问题
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_LEAVING_WORLD")
for _name, define in pairs(PROTECT_LIST) do
    --注册对应的事件
    frame:RegisterEvent(define.event)
    --初始化队列
    stats[_name] = {
        callback = nil, --当前请求的回调函数
        timeout = nil, --距离超时的时间
        interval = nil, --距离下次调用的时间
        queue = {},
        guid, --当前呼叫的名字
    }
    mirror[define.event] = _name

    local o = _G[define.clear]
    _G[define.clear] = function(...) --[[debug(define.clear.." called", ...)]] o(...) end
    --空置清理的API, 下次请求时才清除.
    RP:hook(define.clear, function()
        debug(define.clear, " blocked")
    end)
    --保护各个函数
    RP:hook(_name, function(...)
        debug(_name, "called", ...)
        local stat, define = stats[_name], PROTECT_LIST[_name]
        local manual = debugstack():find(define.pattern)
        --debug(manual and "manual" or "not manual");
        if manual or ( stat.timeout==nil and stat.interval==nil and enteredWorld) then
            local newguid = define.guid_getter(...)
            if stat.guid == newguid then
                --如果两次guid相同，则共用一个，不再发起请求
                return
            end

            if manual then
                doneRequest(_name, false, "interrupted")
            end
            stat.timeout = GetTime() + define.timeout
            stat.interval = nil
            stat.guid = guid
            pcall(RP.origins[define.clear]) --请求之前才调用清理API
            return RP.origins[_name](...)
        end
        --else: blocked
        debug(_name, ", but blocked");
    end)
end

frame:SetScript("OnEvent", function(self, event, ...)
    if event == "ADDON_LOADED" then
        if ...=="Blizzard_InspectUI" then
            if InspectGuildFrame_Update then
                RP:hook("InspectGuildFrame_Update", function()
                    if InspectFrame.unit and GetGuildInfo(InspectFrame.unit) then
                        RP.origins["InspectGuildFrame_Update"]()
                    end
                end);
            end
        elseif ...=="Blizzard_AchievementUI" then
            if AchievementFrameComparison_UpdateStatusBars then
                RP:hook("AchievementFrameComparison_UpdateStatusBars", function(id)
                    if id and id~="summary" then
                        RP.origins["AchievementFrameComparison_UpdateStatusBars"](id)
                    end
                end)
            end
        end
    elseif event=="PLAYER_ENTERING_WORLD" then
        enteredWorld = true
    elseif event=="PLAYER_LEAVING_WORLD" then
        enteredWorld = false
    elseif mirror[event] then
        doneRequest(mirror[event], true, event, ...)
    end
end)

--minimum interval of 0.05 second
local span,next = 0.05, 0
frame:SetScript("OnUpdate", function(self, elapsed)
    if next > span then
        next = 0
        local now = GetTime()
        --循环判断所有保护的函数
        for _name, stat in pairs(stats) do
            if stat.timeout and now >= stat.timeout then
                debug(_name, "timeout")
                --回调timeout
                doneRequest(_name, false, "timeout")
            end
            --可以设置interval为0
            if stat.interval and now >= stat.interval then
                stat.interval = nil
                while stat.timeout == nil and #stat.queue  > 0 do
                    submitRequest(_name, unpack(table.remove(stat.queue, 1)))
                end
            end
        end
    else
        next = next + elapsed
    end
end)

submitRequest = function(name, reqFuncOrArgs, callback, nextFrame)
    local stat, type = stats[name], type(reqFuncOrArgs)
    if type ~= "function" then
        if type == "table" then
            _G[name](unpack(reqFuncOrArgs))
        else
            _G[name](reqFuncOrArgs)
        end
    else
        reqFuncOrArgs(_G[name])
        if not stat.timeout then
            --表示没有实际调用保护函数, 这时回调, 从而保证所有的调用都有回调
            if nextFrame then
                RunOnNextFrame(callback, false, "skip")
            else
                xpcall(function () callback(false, "skip") end, geterrorhandler())
            end
        end
    end
    if stat.timeout then stat.callback = callback end
end

doneRequest = function(_name, success, cause, ...)
    local stat = stats[_name]
    if stat.callback then
        xpcall(function () stat.callback(success, cause) end, geterrorhandler())
        stat.callback = nil
    end
    stat.timeout = nil
    stat.interval = GetTime() + PROTECT_LIST[_name].interval
end
