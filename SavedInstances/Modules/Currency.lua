local SI, L = unpack((select(2, ...)))
local Module = SI:NewModule("Currency", "AceEvent-3.0", "AceTimer-3.0", "AceBucket-3.0")

local ipairs, pairs = ipairs, pairs

local C_Covenants_GetActiveCovenantID = C_Covenants.GetActiveCovenantID
local C_CurrencyInfo_GetCurrencyInfo = C_CurrencyInfo.GetCurrencyInfo
local C_QuestLog_IsQuestFlaggedCompleted = C_QuestLog.IsQuestFlaggedCompleted
local C_Item_GetItemCount = C_Item.GetItemCount
local GetMoney = GetMoney

local currency = {
  81, 
  515, 
  2588, 
  3363, 
  3508, 

  241, 

  391, 
  416, 

  402, 
  697, 
  738, 
  752, 
  776, 
  777, 
  789, 

  823, 
  824, 
  994, 
  1101, 
  1129, 
  1149, 
  1155, 
  1166, 

  1220, 
  1226, 
  1273, 
  1275, 
  1299, 
  1314, 
  1342, 
  1501, 
  1508, 
  1533, 

  1710, 
  1580, 
  1560, 
  1587, 
  1716, 
  1717, 
  1718, 
  1721, 
  1719, 
  1755, 
  1803, 

  1754, 
  1191, 
  1602, 
  1792, 
  1822, 
  1767, 
  1828, 
  1810, 
  1813, 
  1816, 
  1819, 
  1820, 
  1885, 
  1889, 
  1904, 
  1906, 
  1931, 
  1977, 
  1979, 
  2009, 
  2000, 

  2003, 
  2245, 
  2123, 
  2797, 
  2045, 
  2118, 
  2122, 
  2409, 
  2410, 
  2411, 
  2412, 
  2413, 
  2533, 
  2594, 
  2650, 
  2651, 
  2777, 
  2796, 
  2706, 
  2707, 
  2708, 
  2709, 
  2774, 
  2657, 
  2912, 
  2806, 
  2807, 
  2809, 
  2812, 
  2800, 
  3010, 
  2778, 

  3089, 
  2803, 
  2815, 
  3056, 
  3008, 
  2813, 
  2914, 
  2915, 
  2916, 
  2917, 
  3023, 
  3100, 
  3090, 
  3218, 
  3220, 
  3226, 
  3116, 
  3107, 
  3108, 
  3109, 
  3110, 
  3132, 
  3149, 
  3278, 
  3303, 
  3356, 
  3269, 
  3284, 
  3286, 
  3288, 
  3290, 
  3141, 

  3319, 
  3316, 
  3376, 
  3377, 
  3379, 
  3385, 
  3392, 
  3400, 
  3373, 
  3393, 
  3405, 
  3256, 
  3257, 
  3258, 
  3259, 
  3260, 
  3261, 
  3262, 
  3263, 
  3264, 
  3265, 
  3266, 
  3212, 
  3378, 
  3383, 
  3341, 
  3343, 
  3345, 
  3347, 
  3448, 
  3546, 
  3028, 
  3310, 
  3418, 
  3465, 
  3509, 
  3442, 
  3443, 
  3444, 
  3445, 
  3446, 
}
SI.currency = currency

local currencySorted = {}
for _, idx in ipairs(currency) do
  table.insert(currencySorted, idx)
end
table.sort(currencySorted, function(c1, c2)
  local c1_name = C_CurrencyInfo_GetCurrencyInfo(c1).name
  local c2_name = C_CurrencyInfo_GetCurrencyInfo(c2).name
  return c1_name < c2_name
end)
SI.currencySorted = currencySorted

local hiddenCurrency = {}

local specialCurrency = {
  [1129] = { 
    weeklyMax = 3,
    earnByQuest = {
      36058, 
      36054,
      37454,
      37455,
      36056,
      37456,
      37457,
      36057,
      37458,
      37459,
      36055,
      37452,
      37453,
    },
  },
  [1273] = { 
    weeklyMax = 3,
    earnByQuest = {
      43895,
      43896,
      43897,
      43892,
      43893,
      43894,
      43510, 
      47851, 
      47864, 
      47865, 
    },
  },
  [1580] = { 
    weeklyMax = 2,
    earnByQuest = {
      52834, 
      52838, 
      52835, 
      52839, 
      52837, 
      52840, 
    },
  },
  [1755] = { 
    relatedItem = {
      id = 173363, 
    },
  },
}
SI.specialCurrency = specialCurrency

for _, tbl in pairs(specialCurrency) do
  if tbl.earnByQuest then
    for _, questID in ipairs(tbl.earnByQuest) do
      SI.QuestExceptions[questID] = "Regular" 
    end
  end
end

Module.OverrideName = {
  [2409] = L["Loot Whelpling Crest Fragment"], 
  [2410] = L["Loot Drake Crest Fragment"], 
  [2411] = L["Loot Wyrm Crest Fragment"], 
  [2412] = L["Loot Aspect Crest Fragment"], 
  [2413] = L["Loot Spark of Shadowflame"], 
  [2774] = L["Loot Spark of Dreams"], 
  [2800] = L["Loot Spark of Awakening"], 
  [3010] = L["Loot Antique Bronze Bullion"], 
  [3023] = L["Loot Spark of Omens"], 
  [3132] = L["Loot Spark of Fortunes"], 
}

Module.OverrideTexture = {
  [2413] = 5088829, 
  [2774] = 5341573, 
  [2800] = 4693222, 
  [3010] = 4555657, 
  [3023] = 5929759, 
  [3132] = 5929757, 
}

function Module:OnEnable()
  self:RegisterEvent("PLAYER_MONEY", "UpdateCurrency")
  self:RegisterBucketEvent("CURRENCY_DISPLAY_UPDATE", 0.25, "UpdateCurrency")
  self:RegisterEvent("BAG_UPDATE_DELAYED", "UpdateCurrencyItem")

  hooksecurefunc(C_CurrencyInfo, 'RequestCurrencyFromAccountCharacter', function(sourceCharacterGUID, currencyID, quantity)
    for _, t in pairs(SI.db.Toons) do
      if t.GUID == sourceCharacterGUID then
        if t.currency and t.currency[currencyID] then
          local totalQuantityConsumed = C_CurrencyInfo.GetCostToTransferCurrency(currencyID, quantity)

          t.currency[currencyID].amount = t.currency[currencyID].amount - totalQuantityConsumed
        end

        break
      end
    end
  end)
end

function Module:UpdateCurrency()
  if SI.logout then
    return
  end 

  local t = SI.db.Toons[SI.thisToon]
  t.Money = GetMoney()
  t.currency = t.currency or {}

  local covenantID = C_Covenants_GetActiveCovenantID()
  for _, idx in ipairs(currency) do
    local data = C_CurrencyInfo_GetCurrencyInfo(idx)
    if not data.discovered and not hiddenCurrency[idx] then
      t.currency[idx] = nil
    else
      local ci = t.currency[idx] or {}
      ci.amount = data.quantity
      ci.totalMax = data.maxQuantity
      ci.earnedThisWeek = data.quantityEarnedThisWeek
      ci.weeklyMax = data.maxWeeklyQuantity
      if data.useTotalEarnedForMaxQty then
        ci.totalEarned = data.totalEarned
      end
      if specialCurrency[idx] then
        local tbl = specialCurrency[idx]
        if tbl.weeklyMax then
          ci.weeklyMax = tbl.weeklyMax
        end
        if tbl.earnByQuest then
          ci.earnedThisWeek = 0
          for _, questID in ipairs(tbl.earnByQuest) do
            if C_QuestLog_IsQuestFlaggedCompleted(questID) then
              ci.earnedThisWeek = ci.earnedThisWeek + 1
            end
          end
        end
        if tbl.relatedItem then
          ci.relatedItemCount = C_Item_GetItemCount(tbl.relatedItem.id)
        end
      elseif idx == 1822 then 
        ci.amount = ci.amount + 1
        ci.totalMax = ci.totalMax + 1
        if covenantID > 0 then
          ci.covenant = ci.covenant or {}
          ci.covenant[covenantID] = ci.amount
        end
      elseif idx == 1810 or idx == 1813 then 
        if covenantID > 0 then
          ci.covenant = ci.covenant or {}
          ci.covenant[covenantID] = ci.amount
        end
      end
      if ci.weeklyMax == 0 then
        ci.weeklyMax = nil
      end
      if ci.totalMax == 0 then
        ci.totalMax = nil
      end
      if ci.earnedThisWeek == 0 then
        ci.earnedThisWeek = nil
      end
      if ci.totalEarned == 0 then
        ci.totalEarned = nil
      end
      t.currency[idx] = ci
    end
  end
end

function Module:UpdateCurrencyItem()
  if not SI.db.Toons[SI.thisToon].currency then
    return
  end

  for currencyID, tbl in pairs(specialCurrency) do
    if tbl.relatedItem and SI.db.Toons[SI.thisToon].currency[currencyID] then
      SI.db.Toons[SI.thisToon].currency[currencyID].relatedItemCount = C_Item_GetItemCount(tbl.relatedItem.id)
    end
  end
end
