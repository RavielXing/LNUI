local _, MDT = ...
local UI = MDT.UI
local REFERENCE_HEIGHT = 1440
local Root = CreateFrame("Frame", "MDTUIRoot", UIParent)
Root:SetAllPoints(UIParent)
UI.Root = Root
local userScale = 1
local resizeListeners = {}

function UI.OnRootResized(fn)
  resizeListeners[#resizeListeners + 1] = fn

  return function()

    for index, listener in ipairs(resizeListeners) do
      if listener == fn then table.remove(resizeListeners, index) return end
    end
  end
end

function UI.CursorInRoot()
  local x, y = GetCursorPosition()
  local scale = Root:GetEffectiveScale()

  return x / scale, y / scale
end

local function applyScale()
  local target = 768 / REFERENCE_HEIGHT * userScale
  local parentScale = UIParent:GetEffectiveScale()
  if not parentScale or parentScale <= 0 or math.abs(Root:GetEffectiveScale() / target - 1) < 1e-4 then return false end
  Root:SetScale(target / parentScale)
  UI.Pixel.Refresh()

  return true
end

function UI.ClampUserScale(scale)
  return type(scale) == "number" and scale == scale and math.min(3, math.max(0.5, scale)) or 1
end

function UI.SetUserScale(scale)
  userScale = UI.ClampUserScale(scale)

  return userScale, applyScale()
end

applyScale()
Root:RegisterEvent("UI_SCALE_CHANGED")
Root:RegisterEvent("DISPLAY_SIZE_CHANGED")
UI.Script(Root, "OnEvent", function()
  if not applyScale() then UI.Pixel.Refresh() end
end)

UI.Script(Root, "OnSizeChanged", function()
  if applyScale() then return end
  for _, fn in ipairs({ unpack(resizeListeners) }) do UI.Call(fn) end
end)
