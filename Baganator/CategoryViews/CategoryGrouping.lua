local addonTable = select(2, ...)

if not Syndicator then
  return
end

local inventorySlots = {
  "INVTYPE_2HWEAPON", _G["INVTYPE_2HWEAPON"],
  "INVTYPE_WEAPON", _G["INVTYPE_WEAPON"],
  "INVTYPE_WEAPONMAINHAND", _G["INVTYPE_WEAPONMAINHAND"],
  "INVTYPE_WEAPONOFFHAND", _G["INVTYPE_WEAPONOFFHAND"],
  "INVTYPE_SHIELD", _G["INVTYPE_SHIELD"],
  "INVTYPE_HOLDABLE", _G["INVTYPE_SHIELD"],
  "INVTYPE_RANGED", _G["INVTYPE_RANGED"],
  "INVTYPE_RANGEDRIGHT", _G["INVTYPE_RANGEDRIGHT"],
  "INVTYPE_THROWN", _G["INVTYPE_THROWN"],
  "INVTYPE_AMMO", _G["INVTYPE_AMMO"],
  "INVTYPE_QUIVER", _G["INVTYPE_QUIVER"],
  "INVTYPE_RELIC", _G["INVTYPE_RELIC"],
  "INVTYPE_HEAD", _G["INVTYPE_HEAD"],
  "INVTYPE_SHOULDER", _G["INVTYPE_SHOULDER"],
  "INVTYPE_CLOAK", _G["INVTYPE_CLOAK"],
  "INVTYPE_CHEST", _G["INVTYPE_CHEST"],
  "INVTYPE_ROBE", _G["INVTYPE_ROBE"],
  "INVTYPE_WRIST", _G["INVTYPE_WRIST"],
  "INVTYPE_HAND", _G["INVTYPE_HAND"],
  "INVTYPE_WAIST", _G["INVTYPE_WAIST"],
  "INVTYPE_LEGS", _G["INVTYPE_LEGS"],
  "INVTYPE_FEET", _G["INVTYPE_FEET"],
  "INVTYPE_NECK", _G["INVTYPE_NECK"],
  "INVTYPE_FINGER", _G["INVTYPE_FINGER"],
  "INVTYPE_TRINKET", _G["INVTYPE_TRINKET"],
  "INVTYPE_BODY", _G["INVTYPE_BODY"],
  "INVTYPE_TABARD", _G["INVTYPE_TABARD"],
  "INVTYPE_PROFESSION_TOOL", _G["INVTYPE_PROFESSION_TOOL"],
  "INVTYPE_PROFESSION_GEAR", _G["INVTYPE_PROFESSION_GEAR"],
  "INVTYPE_BAG", _G["INVTYPE_BAG"],
}
local groupings = {}
local groupingsToLabels = {}
local groupingGetters = {}
do
  groupings["expansion"] = {
    "Midnight",
    "The War Within",
    "Dragonflight",
    "Shadowlands",
    "Battle for Azeroth",
    "Legion",
    "Warlords of Draenor",
    "Mists of Pandaria",
    "Cataclysm",
    "Wrath of the Lich King",
    "The Burning Crusade",
    "Classic",
  }
  groupingsToLabels["expansion"] = {}

  for index, label in ipairs(groupings["expansion"]) do
    groupingsToLabels["expansion"][12 - index] = label
  end

  groupingGetters["expansion"] = function(item)

    if item.expansion then
      return true
    end

    item.expansion = item.expacID or Syndicator.Search.GetExpansion(item) or nil

    return item.expansion ~= nil
  end

  groupings["type"] = {}
  local subTypes = {
    0, 0,
    0, 1,
    0, 2,
    0, 3,
    0, 4,
    0, 5,
    0, 6,
    0, 7,
    0, 9,
    0, 11,
    0, 10,
    0, 8,
    13, 0,
    13, 1,
    12, 0,
    1, 0,
    1, 11,
    1, 1,
    1, 4,
    1, 6,
    1, 7,
    1, 3,
    1, 5,
    1, 2,
    1, 8,
    1, 10,
    1, 9,
    2, 0,
    2, 4,
    2, 7,
    2, 9,
    2, 15,
    2, 13,
    2, 11,
    2, 12,
    2, 19,
    2, 1,
    2, 5,
    2, 8,
    2, 6,
    2, 10,
    2, 2,
    2, 18,
    2, 3,
    2, 16,
    2, 20,
    4, 1,
    4, 2,
    4, 3,
    4, 4,
    4, 6,
    4, 7,
    4, 8,
    4, 9,
    4, 10,
    4, 11,
    4, 5,
    4, 0,
    11, 0,
    11, 1,
    11, 2,
    11, 3,
    6, 0,
    6, 1,
    6, 2,
    6, 3,
    6, 4,
    3, 11,
    3, 0,
    3, 1,
    3, 2,
    3, 3,
    3, 4,
    3, 5,
    3, 6,
    3, 7,
    3, 8,
    3, 9,
    3, 10,
    14, 0,
    8, 0,
    8, 1,
    8, 2,
    8, 3,
    8, 4,
    8, 5,
    8, 6,
    8, 7,
    8, 8,
    8, 9,
    8, 10,
    8, 11,
    8, 12,
    8, 13,
    8, 14,
    7, 19,
    7, 18,
    7, 17,
    7, 2,
    7, 3,
    7, 13,
    7, 1,
    7, 7,
    7, 6,
    7, 5,
    7, 12,
    7, 10,
    7, 4,
    7, 16,
    7, 9,
    7, 8,
    7, 14,
    7, 15,
    7, 0,
    7, 11,
    9, 3,
    9, 4,
    9, 1,
    9, 2,
    9, 8,
    9, 10,
    9, 6,
    9, 11,
    9, 5,
    9, 9,
    9, 7,
    9, 0,
    19, 7,
    19, 0,
    19, 1,
    19, 6,
    19, 8,
    19, 11,
    19, 2,
    19, 12,
    19, 5,
    19, 10,
    19, 3,
    19, 4,
    19, 9,
    19, 13,
    5, 0,
    5, 1,
    5, 2,
    16, 1,
    16, 2,
    16, 3,
    16, 4,
    16, 5,
    16, 6,
    16, 7,
    16, 8,
    16, 9,
    16, 10,
    16, 11,
    16, 12,
    10, 0,
    17, 0,
    17, 1,
    17, 2,
    17, 3,
    17, 4,
    17, 5,
    17, 6,
    17, 7,
    17, 8,
    17, 9,
    15, 5,
    15, 6,
    15, 2,
    15, 3,
    15, 1,
    15, 0,
    15, 4,
    18, 0,
  }
  groupingsToLabels["type"] = {}

  for i = 1, #subTypes, 2 do
    local root = subTypes[i]
    local child = subTypes[i+1]
    local childLabel

    if addonTable.Constants.IsEra then
      childLabel = addonTable.Locales["GROUPING_ERA_" .. root .. "_" .. child]
    end

    if not childLabel then
      childLabel = C_Item.GetItemSubClassInfo(subTypes[i], subTypes[i+1])
    end

    if childLabel then
      table.insert(groupings["type"], childLabel)
      groupingsToLabels["type"][root .. "_" ..  child] = childLabel
    end
  end

  groupingGetters["type"] = function(item)

    if item.type then
      return true
    end

    if not item.classID then
      if Syndicator.Search.GetClassSubClass then
        Syndicator.Search.GetClassSubClass(item)
      elseif item.itemID == Syndicator.Constants.BattlePetCageID then
        local petID = item.itemLink:match("battlepet:(%d+)")
        local itemName, _, petType = C_PetJournal.GetPetInfoBySpeciesID(tonumber(petID))
        item.classID = Enum.ItemClass.Battlepet
        item.subClassID = petType - 1
      else
        local _, _, _, _, _, classID, subClassID = C_Item.GetItemInfoInstant(item.itemID)
        item.classID = classID
        item.subClassID = subClassID
      end
    end

    item.type = item.classID .. "_" .. item.subClassID

    return true
  end

  local qualities = {}
  groupingsToLabels["quality"] = {}

  for quality = 10, 1, -1 do
    local term = _G["ITEM_QUALITY" .. quality .. "_DESC"]

    if term then
      table.insert(qualities, term)
      groupingsToLabels["quality"][quality] = term
    end
  end

  groupings["quality"] = qualities

  groupingGetters["quality"] = function(item)
    return true
  end

  local inventorySlotsForGroupings = {}
  groupingsToLabels["slot"] = {}

  for i = 1, #inventorySlots, 2 do
    local slot = inventorySlots[i]
    local name = inventorySlots[i+1]

    if name then
      table.insert(inventorySlotsForGroupings, name)
      groupingsToLabels["slot"][slot] = name
    end
  end

  groupings["slot"] = inventorySlotsForGroupings

  groupingGetters["slot"] = function(item)

    if item.slot then
      return true
    end

    local _, _, _, slot = C_Item.GetItemInfoInstant(item.itemID)
    item.slot = slot or "NONE"

    return true
  end

  groupings["track"] = {}
  groupingsToLabels["track"] = {}

  groupingGetters["track"] = function()
    return true
  end

  if addonTable.Constants.IsRetail then
    groupingsToLabels["track"] = {
      crafted = addonTable.Locales.CRAFTED,
    }
    local items = {
      adventurer = "|cnIQ3:|Hitem:239050::::::::90:250::2:1:3524:1:28:3024:::::|h[Helm of the Raptor King]|h|r",
      veteran = "|cnIQ4:|Hitem:268202::::::::90:250::4:1:3524:1:28:7360:::::|h[Jaw of the Shackled Goddess]|h|r",
      champion = "|cnIQ4:|Hitem:159644::::::::90:250::23:1:3524:1:28:3025:::::|h[Geti'ikku, Cut of Death]|h|r",
      hero =  "|cnIQ4:|Hitem:193707::::::::90:1473::16:4:12795:13440:6652:12701:1:28:1279:::::|h[Final Grade]|h|r",
      myth = "|cnIQ4:|Hitem:270930::::::::90:250::6:1:3524:1:28:7362:::::|h[Tomb-Creeper's Claw]|h|r",
    }
    local bonusIDToTrack = {
      [7362] = "myth",
    }

    local function CheckBonusIDs(itemLink)
      local _, main = LinkUtil.ExtractLink(itemLink)
      local entries = {strsplit(":", main)}
      local bonusIDCount = tonumber(entries[14])

      if bonusIDCount and bonusIDCount > 0 then
        for i = 15, 14 + bonusIDCount do
          local track = bonusIDToTrack[tonumber(entries[i])]

          if track then
            return track
          end
        end
      end

      return nil
    end

    local order = {
      "crafted", "myth", "hero", "champion", "veteran", "adventurer", "explorer",
    }
    local labelToKey = {}
    local pending = 0
    local loopFinished = false

    local function OnFinished()
      groupings["track"] = {}

      for _, key in ipairs(order) do
        table.insert(groupings["track"], groupingsToLabels["track"][key])
      end
    end

    local frame = CreateFrame("Frame")
    frame:RegisterEvent("PLAYER_LOGIN")
    frame:SetScript("OnEvent", function()
      frame:UnregisterEvent("PLAYER_LOGIN")

      for key, itemLink in pairs(items) do
        local itemID = C_Item.GetItemInfoInstant(itemLink)
        pending = pending + 1
        assert(itemID, "Broken item for upgrade track")
        addonTable.Utilities.LoadItemData(itemID, function()
          pending = pending - 1
          local info = C_Item.GetItemUpgradeInfo(itemLink)
          local label = info and info.trackString

          if label then
            groupingsToLabels["track"][key] = label
            labelToKey[label] = key
          end

          if loopFinished and pending == 0 then
            OnFinished()
          end
        end)
      end

      loopFinished = true

      if pending == 0 then
        OnFinished()
      end
    end)

    groupingGetters["track"] = function(item)

      if item.track then
        return true
      end

      if not C_Item.IsItemDataCachedByID(item.itemID) then
        C_Item.RequestLoadItemDataByID(item.itemID)

        return false
      end

      local info = C_Item.GetItemUpgradeInfo(item.itemLink)
      local label = info and info.trackString

      if label then
        item.track = labelToKey[label]
      end

      if not item.track then
        item.track = CheckBonusIDs(item.itemLink)
      end

      return true
    end
  end
end

BaganatorCategoryViewsCategoryGroupingMixin = {}

function BaganatorCategoryViewsCategoryGroupingMixin:Cancel()
  self:SetScript("OnUpdate", nil)
end

function BaganatorCategoryViewsCategoryGroupingMixin:OnHide()
  self:Cancel()
end

function BaganatorCategoryViewsCategoryGroupingMixin:ApplyGroupings(composed, callback)
  self.start = debugprofilestop()
  self.callback = callback
  self.composed = composed
  self.pending = {}

  for index, details in ipairs(composed.details) do
    if details.group then
      self.pending[index] = {grouping = details.group, items = details.results, details = details}
    end
  end

  self:GroupingResults()
end

function BaganatorCategoryViewsCategoryGroupingMixin:GroupingResults()

  if addonTable.CheckTimeout() then
    self:SetScript("OnUpdate", function()
      addonTable.ReportEntry()
      self:GroupingResults()
    end)

    return
  end

  for index, details in pairs(self.pending) do
    local complete = true

    for _, item in ipairs(details.items) do
      complete = complete and groupingGetters[details.grouping](item)
    end

    if complete then
      self.pending[index] = nil
      local nonResults = {}
      local groups = {}
      details.details.results = nonResults
      local prefix = ""

      if details.details.groupPrefix ~= false then
        prefix = details.details.label .. ": "
      end

      local prevEntry = details.details

      for _, label in ipairs(groupings[details.grouping]) do
        local nextEntry = {
          type = "category",
          label = prefix .. label,
          section = details.details.section,
          source = details.details.source,
          color = details.details.color,
          groupLabel = label,
          auto = true,
          autoIndex = details.details.autoIndex,
          results = {},
          next = prevEntry.next,
        }
        groups[label] = nextEntry.results
        table.insert(self.composed.details, nextEntry)
        prevEntry.next = #self.composed.details
        prevEntry = nextEntry
      end

      local map = groupingsToLabels[details.grouping]
      local key = details.grouping

      for _, item in ipairs(details.items) do
        local location = map[item[key]]

        if groups[location] then
          table.insert(groups[location], item)
        else
          table.insert(nonResults, item)
        end
      end
    end
  end

  if next(self.pending) == nil then
    self:SetScript("OnUpdate", nil)
    local newDetails = {}
    local entry = self.composed.details[self.composed.start]

    while entry do
      table.insert(newDetails, entry)
      local prev = entry
      entry = self.composed.details[entry.next]
      prev.next = #newDetails + 1
    end

    if next(newDetails) then
      newDetails[#newDetails].next = nil
    end

    self.composed.details = newDetails

    if addonTable.Config.Get(addonTable.Config.Options.DEBUG_TIMERS) then
      addonTable.Utilities.DebugOutput("grouping took", debugprofilestop() - self.start)
    end

    self.callback()
  else
    self:SetScript("OnUpdate", function()
      addonTable.ReportEntry()
      self:GroupingResults()
    end)
  end
end

if table.freeze then
  table.freeze(BaganatorCategoryViewsCategoryGroupingMixin)
end
