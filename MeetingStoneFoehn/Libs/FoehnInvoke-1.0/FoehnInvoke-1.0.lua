
local MAJOR, MINOR = 'FoehnInvoke-1.0', 1

local ERR_INVOKE = 'You can only Invoke function'
local ERR_INVOKE_ONCE = 'You can only InvokeOnce function'

local INVOKE_DELAY = 0
local INVOKE_ONCE_DELAY = 0.01

local lib = LibStub:NewLibrary(MAJOR, MINOR)
if not lib then
    return
end

lib.embeds = lib.embeds or {}

local function deferEachCall(fn)
    return function(self, ...)
        local packed = { select('#', ...), self, ... }
        C_Timer.After(INVOKE_DELAY, function()
            fn(unpack(packed, 2, packed[1] + 2))
        end)
    end
end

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

for target in pairs(lib.embeds) do
    lib:Embed(target)
end
