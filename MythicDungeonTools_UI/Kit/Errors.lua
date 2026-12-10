local _, MDT = ...
local UI = MDT.UI
local handler

function UI.SetErrorHandler(fn)
  handler = fn
end

function UI.GetErrorHandler()
  return handler
end

function UI.ReportError(err)

  if handler then
    handler(tostring(err), debugstack(3) or "")
  else
    geterrorhandler()(err)
  end
end

local function onError(err)
  UI.ReportError(err)

  return err
end

local function results(ok, ...)
  if ok then return ... end
end

function UI.Call(fn, ...)
  return results(xpcall(fn, onError, ...))
end

local function protect(fn)
  if not fn then return nil end

  return function(...) return results(xpcall(fn, onError, ...)) end
end

function UI.Script(frame, script, fn)
  frame:SetScript(script, protect(fn))
end

function UI.HookScript(frame, script, fn)
  frame:HookScript(script, protect(fn))
end
