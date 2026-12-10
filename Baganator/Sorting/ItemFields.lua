local addonTable = select(2, ...)
local keysMapping = {}
addonTable.sortItemFieldMap = keysMapping
local sorted = {
  classID = {
    18,
    0,
    5,
    6,
    2,
    4,
    11,
    3,
    8,
    16,
    1,
    7,
    19,
    9,
    10,
    12,
    13,
    14,
    15,
    17,
  },
  weaponSubClassID = {
    0,
    4,
    7,
    9,
    15,
    13,
    11,
    12,
    19,
    1,
    5,
    8,
    6,
    10,
    2,
    18,
    3,
    16,
    17,
    14,
    20,
  },
  armorSubClassID = {
    6,
    7,
    8,
    9,
    10,
    11,
    4,
    3,
    2,
    1,
    0,
    5,
  },
  invSlotID = {
    17,
    13,
    21,
    14,
    23,
    26,
    22,
    15,
    25,
    24,
    27,
    28,
    1,
    3,
    16,
    5,
    20,
    9,
    10,
    6,
    7,
    8,
    2,
    11,
    12,
    4,
    19,
    29,
    30,
    18,
    31,
    32,
    33,
    34,
    0,
  },
  tradegoodSubClassID = {
    18,
    1,
    4,
    7,
    6,
    5,
    12,
    16,
    10,
    9,
    8,
    11,
    0,
    2,
    3,
    13,
    14,
    15,
    17,
  },
}
local sortedMap = {}

for key, list in pairs(sorted) do
  local map = {}

  for index, entry in ipairs(list) do
    map[entry] = index
  end

  sortedMap[key] = map
end

keysMapping["expansion"] = function(self)
  return Syndicator.Search.GetExpansion(self) or nil
end

keysMapping["invertedExpansion"] = function(self)
  return self.expansion and -self.expansion
end

keysMapping["itemLevelRaw"] = function(self)

  if C_Item.IsItemDataCachedByID(self.itemID) then
    local itemLevel = C_Item.GetDetailedItemLevelInfo(self.itemLink)

    return itemLevel or -1
  elseif self.classID ~= -1 then
    C_Item.RequestLoadItemDataByID(self.itemID)
  else
    return 0
  end
end

keysMapping["invertedItemLevelRaw"] = function(self)
  return self.itemLevelRaw and -self.itemLevelRaw
end

if addonTable.Constants.IsRetail then
  keysMapping["invertedItemLevelEquipment"] = function(self)

    if Syndicator.Utilities.IsEquipment(self.itemLink) then
      if C_Item.IsItemDataCachedByID(self.itemID) then
        return -addonTable.Utilities.ExtractItemLevel(self.itemLink)
      else
        C_Item.RequestLoadItemDataByID(self.itemID)
      end
    else
      return 0
    end
  end
else
  keysMapping["invertedItemLevelEquipment"] = function(self)

    if Syndicator.Utilities.IsEquipment(self.itemLink) then
      return self.itemLevelRaw and -self.itemLevelRaw
    else
      return 0
    end
  end
end

if C_TradeSkillUI and C_TradeSkillUI.GetItemReagentQualityByItemInfo then
  keysMapping["craftingQuality"] = function(self)
    return C_TradeSkillUI.GetItemReagentQualityByItemInfo(self.itemID) or -1
  end

  keysMapping["invertedCraftingQuality"] = function(self)
    return self.craftingQuality and -self.craftingQuality
  end
else
  keysMapping["craftingQuality"] = function()
    return -1
  end

  keysMapping["invertedCraftingQuality"] = function(self)
    return -self.craftingQuality
  end
end

keysMapping["itemName"] = function(self)

  if C_Item.IsItemDataCachedByID(self.itemID) then
    return C_Item.GetItemNameByID(self.itemID) or ""
  elseif self.classID ~= -1 then
    C_Item.RequestLoadItemDataByID(self.itemID)
  else
    return ""
  end
end

keysMapping["invertedQuality"] = function(self)
  return -self.quality
end

keysMapping["invertedItemID"] = function(self)
  return -self.itemID
end

keysMapping["invertedItemCount"] = function(self)
  return -self.itemCount
end

keysMapping["sortedClassID"] = function(self)
  return sortedMap.classID[self.classID] or (self.classID + 200)
end

keysMapping["sortedSubClassID"] = function(self)

  if self.classID == Enum.ItemClass.Weapon then
    return sortedMap.weaponSubClassID[self.subClassID] or (self.subClassID + 200)
  elseif self.classID == Enum.ItemClass.Armor then
    return sortedMap.armorSubClassID[self.subClassID] or (self.subClassID + 200)
  elseif self.classID == Enum.ItemClass.Tradegoods then
    return sortedMap.tradegoodSubClassID[self.subClassID] or (self.subClassID + 200)
  else
    return self.subClassID
  end
end

keysMapping["sortedInvSlotID"] = function(self)
  return sortedMap.invSlotID[self.invSlotID] or (self.invSlotID + 200)
end

keysMapping["specialSplitting"] = function()
  return 0
end
