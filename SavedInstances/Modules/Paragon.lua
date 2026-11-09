local SI, L = unpack((select(2, ...)))
local Module = SI:NewModule("Paragon", "AceEvent-3.0", "AceTimer-3.0")

local pairs, tinsert = pairs, tinsert

local factionID = {
  1828, 
  1859, 
  1883, 
  1894, 
  1900, 
  1948, 
  2045, 
  2165, 
  2170, 

  2103, 
  2156, 
  2157, 
  2158, 
  2159, 
  2160, 
  2161, 
  2162, 
  2163, 
  2164, 
  2373, 
  2391, 
  2400, 
  2415, 
  2417, 

  2407, 
  2410, 
  2413, 
  2432, 
  2465, 
  2470, 
  2472, 
  2478, 

  2503, 
  2507, 
  2510, 
  2511, 
  2564, 
  2574, 

  2570, 
  2590, 
  2594, 
  2600, 
  2601, 
  2605, 
  2607, 
  2653, 
  2658, 
  2669, 
  2671, 
  2673, 
  2675, 
  2677, 
  2685, 
  2688, 

  2696, 
  2699, 
  2704, 
  2710, 
  2770, 
  2772, 
  2792, 
}

function Module:OnEnable()
  self:RegisterEvent("UPDATE_FACTION")
  self:UPDATE_FACTION()
end

function Module:UPDATE_FACTION()
  local t = SI.db.Toons[SI.thisToon]
  t.Paragon = {}
  for _, faction in pairs(factionID) do
    local currentValue, _, _, hasRewardPending = C_Reputation.GetFactionParagonInfo(faction)
    if currentValue and hasRewardPending then
      tinsert(t.Paragon, faction)
    end
  end
  SI:Debug("Paragon faction update: %d", #t.Paragon)
end

hooksecurefunc("GetQuestReward", function()
  Module:ScheduleTimer("UPDATE_FACTION", 1)
end)
