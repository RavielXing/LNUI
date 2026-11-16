
local addonTable = select(2, ...)

local frame = CreateFrame("Frame")

local prevInstanceDifficulty
local timewalking = {
  [24] = true,
  [29] = true,
  [33] = true,
  [34] = true,
  [232] = true,
}

frame:SetScript("OnEvent", function()
  local _, _, instanceDifficulty = GetInstanceInfo()
  if instanceDifficulty ~= prevInstanceDifficulty and timewalking[prevInstanceDifficulty] or timewalking[instanceDifficulty] then
    Baganator.API.RequestItemButtonsRefresh()
  end
  prevInstanceDifficulty = instanceDifficulty
end)
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
