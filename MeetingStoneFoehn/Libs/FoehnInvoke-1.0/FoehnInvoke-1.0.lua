--[[
FoehnInvoke-1.0：把对象方法改成“下一帧再执行”。

用法：嵌入后对象上多出两张只写的登记表 Invoke 和 InvokeOnce。往里面定义方法，
方法实际装到对象本身上，但调用时不立即执行，而是交给 C_Timer 延后执行。

API
  lib:Embed(target)
      给 target 装上 target.Invoke 和 target.InvokeOnce 两张登记表（每次 Embed 都换成新表），
      并记进 lib.embeds。库升级重新加载时会对 lib.embeds 里的对象再 Embed 一遍。
  function target.Invoke:Name(...) ... end
      target.Name 变成延后版：每调用一次就用 C_Timer.After(0, ...) 排一次，下一帧以
      (self, 当次参数...) 执行原函数。参数原样保留，包括中间和末尾的 nil。
  function target.InvokeOnce:Name(...) ... end
      target.Name 变成合并版：没在排队时用 C_Timer.NewTimer(0.01, ...) 排一次并记住当次的 self 和参数；
      排队期间再调用直接忽略（参数也丢掉，执行时用的是第一次的）。执行前先解除排队状态，
      所以原函数执行中或之后再调用会重新排。每个方法名的排队状态各自独立。

语义要点
  登记表本身始终是空的：读 target.Invoke.Name 得 nil，延后版在 target.Name 上。
  延后版不返回值；原函数的返回值被丢弃。
  C_Timer、unpack 等全局在调用/执行时才取，别的插件事后替换了也能跟上。

错误行为
  往 Invoke 里放非函数：error('You can only Invoke function')，报错位置在赋值那一行。
  往 InvokeOnce 里放非函数：error('You can only InvokeOnce function')，同上。
  原函数执行时出错，错误在定时器回调里抛出，由游戏的错误处理器接手。

示例
  local System = {}
  LibStub('FoehnInvoke-1.0'):Embed(System)
  function System.Invoke:Error(msg) print(msg) end
  System:Error('稍后显示')   -- 下一帧执行 print('稍后显示')
]]
local MAJOR, MINOR = 'FoehnInvoke-1.0', 1
-- 对外错误串，逐字保持。
local ERR_INVOKE = 'You can only Invoke function'
local ERR_INVOKE_ONCE = 'You can only InvokeOnce function'
-- Invoke：排到下一帧
local INVOKE_DELAY = 0
-- InvokeOnce：合并窗口（秒）
local INVOKE_ONCE_DELAY = 0.01
local lib = LibStub:NewLibrary(MAJOR, MINOR)

if not lib then
    return
end

lib.embeds = lib.embeds or {}
-- 一次调用要带到下一帧的东西打成一张表：{参数个数, self, 参数...}。
-- 个数放在表里而不是另开变量，回调闭包就只捕获这一张表，少一个上值对象。
-- select 写在表构造的非末位，只取它的第一个返回值（个数）。
-- 返回 fn 的“每次都排”版本。
local function deferEachCall(fn)
    return function(self, ...)
        local packed = { select('#', ...), self, ... }
        C_Timer.After(INVOKE_DELAY, function()
            fn(unpack(packed, 2, packed[1] + 2))
        end)
    end
end

-- 返回 fn 的“排队期间只算一次”版本；pending 是当前定时器，非空即在排队。
local function deferOnce(fn)
    local pending

    return function(self, ...)

        if pending then
            return
        end

        local packed = { select('#', ...), self, ... }
        pending = C_Timer.NewTimer(INVOKE_ONCE_DELAY, function()
            pending = nil
            fn(unpack(packed, 2, packed[1] + 2))
        end)
    end
end

function lib:Embed(target)
    target.Invoke = setmetatable({}, {
        __newindex = function(_, key, fn)

            if type(fn) ~= 'function' then
                error(ERR_INVOKE, 2)
            end

            target[key] = deferEachCall(fn)
        end,
    })
    target.InvokeOnce = setmetatable({}, {
        __newindex = function(_, key, fn)

            if type(fn) ~= 'function' then
                error(ERR_INVOKE_ONCE, 2)
            end

            target[key] = deferOnce(fn)
        end,
    })
    self.embeds[target] = true
end

-- 库被更高版本覆盖加载时，已经嵌过的对象换上新实现。
for target in pairs(lib.embeds) do
    lib:Embed(target)
end
