local LibAsync
do
  local _MAJOR = "LibAsync"
  local _MINOR = 5

  if LibStub then
    local lib, minor = LibStub:GetLibrary(_MAJOR, true)

    if lib and minor and minor >= _MINOR then
      return lib
    else
      LibAsync = LibStub:NewLibrary(_MAJOR, _MINOR)
    end
  else
    LibAsync = {}
  end

  LibAsync._MAJOR = _MAJOR
  LibAsync._MINOR = _MINOR
end

local awaitToken = {}
local unpack = unpack or table.unpack

local function pack(...)
  return { n = select("#", ...), ... }
end

local function returnError(message)
  return message
end

function LibAsync:Await(register)

  if type(register) ~= "function" then
    error("LibAsync:Await requires a function.", 2)
  end

  local result = pack(coroutine.yield(awaitToken, register))

  if not result[1] then
    error(result[2] or "LibAsync await failed.", 0)
  end

  return unpack(result, 2, result.n)
end

local bytetoB64 = {
  [0] = "a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p",
        "q", "r", "s", "t", "u", "v", "w", "x", "y", "z", "A", "B", "C", "D", "E", "F",
        "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U", "V",
        "W", "X", "Y", "Z", "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "(", ")"
}

local function getUniqueId(length)
  local s = {}

  for i = 1, 11 do
    tinsert(s, bytetoB64[math.random(0, 63)])
  end

  return table.concat(s)
end

local function createHandler(config)
  local handler = {}
  handler.frame = CreateFrame("Frame")
  handler.update = {}
  handler.size = 0
  local waiting = {}
  local resumeArgs = {}

  local function hasRunnableTasks()

    for _, func in pairs(handler.update) do
      if not waiting[func] then
        return true
      end
    end

    return false
  end

  function handler.Async(self, func, name, singleton)

    if singleton then
      handler.CancelAsync(self, name)
    end

    if not name then
      name = string.format("NIL", handler.size + 1);
    end

    if handler.update[name] then
      name = name..getUniqueId(11)
    end

    if not handler.update[name] then
      handler.update[name] = coroutine.create(func);
      handler.size = handler.size + 1
      handler.frame:Show();
    end
  end

  function handler.CancelAsync(self, name)
    local func = handler.update[name]

    if func then
      waiting[func] = nil
      resumeArgs[func] = nil
      handler.update[name] = nil;
      handler.size = handler.size - 1

      if handler.size == 0 then
        handler.frame:Hide();
      end
    end
  end

  handler.frame:Hide();

  if config.type == "everyFrame" then
    handler.frame:SetScript("OnUpdate", function(self, elapsed)
      local start = debugprofilestop();
      local hasData = true;
      elapsed = elapsed * 1000;
      local maxExecutionTime = ((InCombatLockdown() and IsInInstance()) and config.maxTimeCombat or config.maxTime)

      while (debugprofilestop() - start < max(0.5, maxExecutionTime - elapsed) and hasData) do
        hasData = false;

        for name, func in pairs(handler.update) do
          if not waiting[func] then
            hasData = true;

            if coroutine.status(func) ~= "dead" then
              local ok, yielded, register
              local args = resumeArgs[func]
              resumeArgs[func] = nil

              if args then
                ok, yielded, register = coroutine.resume(func, unpack(args, 1, args.n))
              else
                ok, yielded, register = coroutine.resume(func)
              end

              if not ok then
                config.errorHandler(yielded, debugstack(func), name)
                handler:CancelAsync(name)
              elseif coroutine.status(func) == "dead" then
                handler:CancelAsync(name)
              elseif yielded == awaitToken then
                waiting[func] = true
                local resolved = false

                local function resumeAwait(...)
                  if resolved or handler.update[name] ~= func then return end
                  resolved = true
                  waiting[func] = nil
                  resumeArgs[func] = pack(...)
                  handler.frame:Show()
                end

                local registered, err = xpcall(function()
                  register(function(...)
                    resumeAwait(true, ...)
                  end)
                end, returnError)

                if not registered then
                  resumeAwait(false, err)
                end
              end
            else
              handler:CancelAsync(name);
            end
          end
        end
      end

      if not hasRunnableTasks() then
        handler.frame:Hide()
      end
    end);
  end

  return handler
end

local defaultHandlerConfig = {
  type = "everyFrame",
  maxTime = 40,
  maxTimeCombat = 8,
  errorHandler = geterrorhandler(),
}

function LibAsync:GetHandler(config)
  config = config or defaultHandlerConfig

  return createHandler(config)
end
