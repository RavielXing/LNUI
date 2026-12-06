






local Data = select(2, ...)

Data.Helpers = {}

local tAppendAll = tAppendAll
local strjoin = strjoin
local tostringall = tostringall

Data.print = function(...)
  DEFAULT_CHAT_FRAME:AddMessage(strjoin(" ", tostringall(...)))
end



















Data.Helpers.permgen = function(inputArr)
  local result = {}

  local function permute(arr, current)
    if #arr == 0 then
      table.insert(result, current)
    else
      for i = 1, #arr do
        local newArr = {}
        for j = 1, #arr do
          if j ~= i then
            table.insert(newArr, arr[j])
          end
        end
        local newCurrent = { unpack(current) }
        table.insert(newCurrent, arr[i])
        permute(newArr, newCurrent)
      end
    end
  end

  permute(inputArr, {})
  return result
end





function Data.Helpers.AreOverlappingRanges(rangeA, rangeB)
  if rangeA.min > rangeB.max then
    return false
  end
  if rangeA.max < rangeB.min then
    return false
  end

  return true
end





function Data.Helpers.NumberIsInRange(number, range)
  if number < range.min then
    return false
  end
  if number > range.max then
    return false
  end

  return true
end

local oppositeHorizontalPoints = {
  TOPLEFT = "TOPRIGHT",
  LEFT = "RIGHT",
  BOTTOMLEFT = "BOTTOMRIGHT",
  TOPRIGHT = "TOPLEFT",
  RIGHT = "LEFT",
  BOTTOMRIGHT = "BOTTOMLEFT",
}

function Data.Helpers.getOppositeHorizontalPoint(point)
  if oppositeHorizontalPoints[point] then
    return oppositeHorizontalPoints[point]
  end
end

local oppositeHorizontalDirections = {
  leftwards = "rightwards",
  rightwards = "leftwards",
}

function Data.Helpers.getOppositeDirection(direction)
  if oppositeHorizontalDirections[direction] then
    return oppositeHorizontalDirections[direction]
  end
end

function Data.Helpers.getContainerAnchorPointForConfig(growRightwards, growDownwards)
  local pointX, pointY, offsetDirectionX, offsetDirectionY
  if growRightwards then
    pointX = "LEFT"
    offsetDirectionX = 1
  else
    pointX = "RIGHT"
    offsetDirectionX = -1
  end

  if growDownwards then
    pointY = "TOP"
    offsetDirectionY = -1
  else
    pointY = "BOTTOM"
    offsetDirectionY = 1
  end
  local point = pointY .. pointX

  return point, offsetDirectionX, offsetDirectionY
end

function Data.Helpers.JoinArrays(...)
  local result = {}
  for i = 1, select("#", ...) do
    local array = select(i, ...)
    tAppendAll(result, array)
  end
  return result
end
