local _, MDT = ...
local UI = MDT.UI or {}
MDT.UI = UI
local Selection = {}
UI.Selection = Selection

function Selection.Contains(selection, index)

  for _, entry in ipairs(selection) do
    if entry == index then return true end
  end

  return false
end

local function copy(selection)
  local result = {}
  for i, entry in ipairs(selection) do result[i] = entry end

  return result
end

function Selection.Click(selection, index, mods)

  if mods.button == "RightButton" then
    if mods.shift or mods.ctrl or Selection.Contains(selection, index) then return copy(selection) end
    if #selection == 1 then return { index } end
    local result = copy(selection)
    result[#result + 1] = index

    return result
  end

  if mods.ctrl then
    local result = {}

    for _, entry in ipairs(selection) do
      if entry ~= index then result[#result + 1] = entry end
    end

    if #result == #selection then result[#result + 1] = index end

    return result
  end

  if mods.shift and #selection > 0 then
    local result = copy(selection)
    local anchor = selection[#selection]
    local step = index <= anchor and -1 or 1

    for i = anchor, index, step do
      if not Selection.Contains(result, i) then result[#result + 1] = i end
    end

    return result
  end

  return { index }
end
