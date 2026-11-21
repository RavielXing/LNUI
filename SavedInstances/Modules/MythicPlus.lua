local SI, L = unpack((select(2, ...)))
local Module = SI:NewModule("MythicPlus", "AceEvent-3.0", "AceBucket-3.0")

local ipairs, sort, strsplit, tonumber, wipe = ipairs, sort, strsplit, tonumber, wipe

local C_ChallengeMode_GetMapUIInfo = C_ChallengeMode.GetMapUIInfo
local C_ChatInfo_SendChatMessage = C_ChatInfo.SendChatMessage
local C_Container_GetContainerItemID = C_Container.GetContainerItemID
local C_Container_GetContainerItemLink = C_Container.GetContainerItemLink
local C_Container_GetContainerNumSlots = C_Container.GetContainerNumSlots
local C_MythicPlus_GetCurrentSeasonValues = C_MythicPlus.GetCurrentSeasonValues
local C_MythicPlus_GetRewardLevelFromKeystoneLevel = C_MythicPlus.GetRewardLevelFromKeystoneLevel
local C_MythicPlus_GetRunHistory = C_MythicPlus.GetRunHistory
local C_MythicPlus_RequestMapInfo = C_MythicPlus.RequestMapInfo
local C_WeeklyRewards_CanClaimRewards = C_WeeklyRewards.CanClaimRewards
local C_WeeklyRewards_GetActivities = C_WeeklyRewards.GetActivities
local C_WeeklyRewards_GetNumCompletedDungeonRuns = C_WeeklyRewards.GetNumCompletedDungeonRuns
local C_WeeklyRewards_HasAvailableRewards = C_WeeklyRewards.HasAvailableRewards
local CreateFrame = CreateFrame

local StaticPopup_Show = StaticPopup_Show

local Enum_WeeklyRewardChestThresholdType_Activities = Enum.WeeklyRewardChestThresholdType.Activities
local WEEKLY_REWARDS_HEROIC, WEEKLY_REWARDS_MYTHIC = WEEKLY_REWARDS_HEROIC, WEEKLY_REWARDS_MYTHIC
local WeeklyRewardsUtil_MythicLevel = WeeklyRewardsUtil.MythicLevel

local ItemLevelsBySeason = {
  [108] = {
    ["HEROIC"] = 118,
    ["MYTHIC"] = 131,
  },
  [117] = {
    ["HEROIC"] = 243,
    ["MYTHIC"] = 256,
  },
  [120] = {
    ["HEROIC"] = 289,
    ["MYTHIC"] = 302,
  },
}

local KeystoneAbbrev = {
  [556] = L["POS"],

  [438] = L["VP"],
  [456] = L["TOTT"],
  [507] = L["GB"],

  [2] = L["TJS"],

  [161] = L["SR"],
  [165] = L["SBG"],
  [166] = L["GD"],
  [168] = L["EB"],
  [169] = L["ID"],

  [197] = L["EOA"],
  [198] = L["DHT"],
  [199] = L["BRH"],
  [200] = L["HOV"],
  [206] = L["NL"],
  [207] = L["VOTW"],
  [208] = L["MOS"],
  [209] = L["ARC"],
  [210] = L["COS"],
  [227] = L["LOWR"],
  [233] = L["COEN"],
  [234] = L["UPPR"],
  [239] = L["SEAT"],

  [244] = L["AD"],
  [245] = L["FH"],
  [246] = L["TD"],
  [247] = L["ML"],
  [248] = L["WM"],
  [249] = L["KR"],
  [250] = L["TOS"],
  [251] = L["UNDR"],
  [252] = L["SOTS"],
  [353] = L["SIEGE"],
  [369] = L["YARD"],
  [370] = L["WORK"],

  [375] = L["MISTS"],
  [376] = L["NW"],
  [377] = L["DOS"],
  [378] = L["HOA"],
  [379] = L["PF"],
  [380] = L["SD"],
  [381] = L["SOA"],
  [382] = L["TOP"],
  [391] = L["STRT"],
  [392] = L["GMBT"],

  [399] = L["RLP"],
  [400] = L["TNO"],
  [401] = L["TAV"],
  [402] = L["AA"],
  [403] = L["ULD"],
  [404] = L["NELT"],
  [405] = L["BH"],
  [406] = L["HOI"],
  [463] = L["FALL"],
  [464] = L["RISE"],

  [499] = L["PSF"],
  [500] = L["ROOK"],
  [501] = L["SV"],
  [502] = L["COT"],
  [503] = L["ARAK"],
  [504] = L["DFC"],
  [505] = L["DAWN"],
  [506] = L["BREW"],
  [525] = L["FLOOD"],
  [542] = L["EDA"],

  [557] = L["WS"],
  [558] = L["MT"],
  [559] = L["NPX"],
  [560] = L["MC"],
  [584] = L["BV"],
  [585] = L["VSA"],
  [586] = L["DON"],
  [587] = L["MR"],
  [588] = L["AOF"],
}
SI.KeystoneAbbrev = KeystoneAbbrev

function Module:OnEnable()
  self:RegisterEvent("BAG_UPDATE_DELAYED", "RefreshMythicKeyInfo")

  self:RegisterBucketEvent("CHALLENGE_MODE_COMPLETED", 5, C_MythicPlus_RequestMapInfo)

  self:RegisterBucketEvent({
    "WEEKLY_REWARDS_UPDATE",
    "CHALLENGE_MODE_MAPS_UPDATE",
  }, 1, "RefreshMythicWeeklyBestInfo")

  C_MythicPlus_RequestMapInfo()

  self:RefreshMythicKeyInfo()
  self:RefreshMythicWeeklyBestInfo()
end

function Module:ProcessKey(itemLink, targetTable)
  local _, _, _, mapID, mapLevel = strsplit(":", itemLink)
  mapID = tonumber(mapID)
  mapLevel = tonumber(mapLevel)

  targetTable.link = itemLink
  targetTable.mapID = mapID
  targetTable.level = mapLevel
  targetTable.ResetTime = SI:GetNextWeeklyResetTime()
end

function Module:RefreshMythicKeyInfo()
  local t = SI.db.Toons[SI.thisToon]
  t.MythicKey = wipe(t.MythicKey or {})
  t.TimewornMythicKey = wipe(t.TimewornMythicKey or {})
  for bagID = 0, 4 do
    for invID = 1, C_Container_GetContainerNumSlots(bagID) do
      local itemID = C_Container_GetContainerItemID(bagID, invID)
      if itemID and (itemID == 180653 or itemID == 186159) then
        self:ProcessKey(C_Container_GetContainerItemLink(bagID, invID), t.MythicKey)
      elseif itemID and itemID == 187786 then
        self:ProcessKey(C_Container_GetContainerItemLink(bagID, invID), t.TimewornMythicKey)
      end
    end
  end
end

do
  local function activityCompare(left, right)
    return left.index < right.index
  end

  local function runCompare(left, right)
    if left.level == right.level then
      return left.mapChallengeModeID < right.mapChallengeModeID
    else
      return left.level > right.level
    end
  end

  function Module:RefreshMythicWeeklyBestInfo()
    local t = SI.db.Toons[SI.thisToon]

    t.MythicKeyBest = wipe(t.MythicKeyBest or {})
    t.MythicKeyBest.threshold = wipe(t.MythicKeyBest.threshold or {})
    t.MythicKeyBest.rewardWaiting = SI.playerLevel >= SI.maxLevel and (C_WeeklyRewards_HasAvailableRewards() or C_WeeklyRewards_CanClaimRewards())
    t.MythicKeyBest.ResetTime = SI:GetNextWeeklyResetTime()

    local activities = C_WeeklyRewards_GetActivities(Enum_WeeklyRewardChestThresholdType_Activities)
    sort(activities, activityCompare)

    local lastCompletedIndex = 0
    for i, activityInfo in ipairs(activities) do
      t.MythicKeyBest.threshold[i] = activityInfo.threshold
      if activityInfo.progress >= activityInfo.threshold then
        lastCompletedIndex = i
      end
    end

    if lastCompletedIndex == 0 then
      return
    end
    t.MythicKeyBest.lastCompletedIndex = lastCompletedIndex

    local runHistory = C_MythicPlus_GetRunHistory(false, true)
    sort(runHistory, runCompare)
    for i = 1, #runHistory do
      runHistory[i].name = C_ChallengeMode_GetMapUIInfo(runHistory[i].mapChallengeModeID)
      runHistory[i].rewardLevel = C_MythicPlus_GetRewardLevelFromKeystoneLevel(runHistory[i].level)
    end

    local numHeroic, numMythic = C_WeeklyRewards_GetNumCompletedDungeonRuns()
    local _, _, rewardSeasonID = C_MythicPlus_GetCurrentSeasonValues()
    for i = 1, numMythic do
      runHistory[#runHistory + 1] = {
        name = WEEKLY_REWARDS_MYTHIC:format(WeeklyRewardsUtil_MythicLevel),
        rewardLevel = ItemLevelsBySeason[rewardSeasonID] and ItemLevelsBySeason[rewardSeasonID].MYTHIC or 0,
        level = "M",
      }
    end
    for i = 1, numHeroic do
      runHistory[#runHistory + 1] = {
        name = WEEKLY_REWARDS_HEROIC,
        rewardLevel = ItemLevelsBySeason[rewardSeasonID] and ItemLevelsBySeason[rewardSeasonID].HEROIC or 0,
        level = "H",
      }
    end

    t.MythicKeyBest.runHistory = runHistory

    for index = 1, lastCompletedIndex do
      if runHistory[activities[index].threshold] then
        t.MythicKeyBest[index] = runHistory[activities[index].threshold].level
      end
    end
  end
end

function Module:Keys(index)
  local target = SI.db.Tooltip.KeystoneReportTarget
  SI:Debug("Key report target: %s", target)

  if target == "EXPORT" then
    self:ExportKeys(index)
  else
    local dialog = StaticPopup_Show("SAVEDINSTANCES_REPORT_KEYS", target, nil, target)
    if dialog then
      dialog.data2 = index
    end
  end
end

function Module:KeyData(index, action)
  local cpairs = SI.cpairs

  for toon, t in cpairs(SI.db.Toons, true) do
    if t[index] and t[index].link then
      local toonName
      if SI.db.Tooltip.ShowServer then
        toonName = toon
      else
        local tname, tserver = toon:match("^(.*) [-] (.*)$")
        toonName = tname
      end

      action(toonName, t[index].link)
    end
  end
end

function Module:ReportKeys(target, index)
  self:KeyData(index, function(toon, key)
    C_ChatInfo_SendChatMessage(toon .. " - " .. key, target)
  end)
end

function Module:ExportKeys(index)
  if not self.KeyExportWindow then
    local f = CreateFrame("Frame", nil, UIParent, "DialogBoxFrame")
    f:SetSize(700, 450)
    f:SetPoint("CENTER")
    f:SetFrameStrata("HIGH")
    f:SetMovable(true)
    f:EnableMouse(true)
    f:SetClampedToScreen(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    self.KeyExportWindow = f

    local sf = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    sf:SetPoint("TOP", 0, -16)
    sf:SetPoint("BOTTOM", f, "BOTTOM", 0, 50)
    sf:SetPoint("LEFT", 16, 0)
    sf:SetPoint("RIGHT", -36, 0)

    local st = CreateFrame("EditBox", nil, sf)
    st:SetSize(sf:GetSize())
    st:SetMultiLine(true)
    st:SetFontObject("ChatFontNormal")
    st:SetScript("OnEscapePressed", function()
      f:Hide()
    end)
    sf:SetScrollChild(st)
    self.KeyExportText = st
  end

  local keys = ""
  self:KeyData(index, function(toon, key)
    keys = keys .. toon .. " - " .. key .. "\n"
  end)

  self.KeyExportText:SetText(keys)
  self.KeyExportText:HighlightText()

  self.KeyExportWindow:Show()
end

StaticPopupDialogs["SAVEDINSTANCES_REPORT_KEYS"] = {
  preferredIndex = 1,
  text = L["Are you sure you want to report all your keys to %s?"],
  button1 = OKAY,
  button2 = CANCEL,
  OnAccept = function(self, target, index)
    Module:ReportKeys(target, index)
  end,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
  enterClicksFirstButton = false,
  showAlert = true,
}
