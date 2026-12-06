






local BattleGroundEnemies = BattleGroundEnemies


local Data = select(2, ...)
local GetSpellTexture = C_Spell and C_Spell.GetSpellTexture or GetSpellTexture

local IsCataClassic = WOW_PROJECT_ID == WOW_PROJECT_CATACLYSM_CLASSIC
local isMopClassic = WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC
local GetBattlefieldInstanceRunTime = GetBattlefieldInstanceRunTime

local L = Data.L

local defaultSettings = {
  Enabled = true,
  Parent = "Button",
  ActivePoints = 1,
  Points = {
    {
      Point = "LEFT",
      RelativeFrame = "Button",
      RelativePoint = "RIGHT",
      OffsetX = 0,
    },
  },
  Cooldown = {
    FontSize = 15,
    FontOutline = "OUTLINE", 
    JustifyV = "MIDDLE",
    EnableShadow = true,
    ShadowColor = { 0, 0, 0, 0.8 },
    ShadowOffsetX = 1,
    ShadowOffsetY = -1,
  },
  Text = {
    FontSize = 15,
    FontOutline = "OUTLINE", 
    EnableShadow = true,
    ShadowColor = { 0, 0, 0, 0.8 },
    ShadowOffsetX = 1,
    ShadowOffsetY = -1,
  },
  UseButtonHeightAsHeight = true,
  UseButtonHeightAsWidth = true,
}

local options = function(location)
  return {
    TextSettings = {
      type = "group",
      name = L.Text,
      inline = true,
      order = 4,
      get = function(option)
        return Data.GetOption(location.Text, option)
      end,
      set = function(option, ...)
        return Data.SetOption(location.Text, option, ...)
      end,
      args = Data.AddNormalTextSettings(location.Text, nil, true, true),
    },
    CooldownTextSettings = {
      type = "group",
      name = L.Countdowntext,
      inline = true,
      get = function(option)
        return Data.GetOption(location.Cooldown, option)
      end,
      set = function(option, ...)
        return Data.SetOption(location.Cooldown, option, ...)
      end,
      order = 2,
      args = Data.AddCooldownSettings(location.Cooldown, true, true, true),
    },
  }
end










local function IsFlagBG(mapId)
  return mapId == 92 
    or mapId == 1460 
    or mapId == 206 
    or mapId == 1339 
    or mapId == 112 
    or mapId == 1956 
    or mapId == 397 
    or mapId == 2345 
end

local function IsOrbBG(mapId)
  return mapId == 417 
end






local function GetCarrierButton(unitID)
  local currentMapping = BattleGroundEnemies.ArenaIDToPlayerButton[unitID]
  local playerName = BattleGroundEnemies:GetCanonicalUnitName(unitID)
  if not playerName then
    return currentMapping
  end

  local matchedButton = BattleGroundEnemies.Enemies.Players[playerName]
    or BattleGroundEnemies.Allies.Players[playerName]

  
  
  if not matchedButton then
    return nil
  end

  if currentMapping == matchedButton then
    return matchedButton
  end

  
  
  if currentMapping then
    currentMapping:UpdateEnemyUnitID("Arena", false)
    currentMapping:DispatchEvent("ArenaOpponentHidden")
  end

  local oldArena = matchedButton.UnitIDs and matchedButton.UnitIDs.Arena
  if oldArena and oldArena ~= unitID then
    BattleGroundEnemies.ArenaIDToPlayerButton[oldArena] = nil
  end

  matchedButton:ArenaOpponentShown(unitID)
  return matchedButton
end



local isCheckingOrbs = false
local function CheckAllOrbs()
  if isCheckingOrbs then
    return
  end
  isCheckingOrbs = true

  local ok, err = pcall(function()
    
    
    

    
    
    
    
    
    
    
    
    
    for i = 1, 4 do
      local unitID = "arena" .. i
      if UnitExists(unitID) then
        local battlegroundBuffs = BattleGroundEnemies:GetBattlegroundAuras()
        local button = GetCarrierButton(unitID)
        if button and button.ObjectiveAndRespawn and battlegroundBuffs then
          local spellId = battlegroundBuffs[i - 1]
          if spellId then
            button.ObjectiveAndRespawn.Icon:SetTexture(GetSpellTexture(spellId))
            button.ObjectiveAndRespawn:Show()
          end
        end
      end
    end
  end)

  isCheckingOrbs = false
  if not ok then
    error(err)
  end
end


local isCheckingFlags = false
local function CheckAllFlags()
  if isCheckingFlags then
    return
  end
  isCheckingFlags = true

  local ok, err = pcall(function()
    
    
    

    
    
    
    
    
    
    
    for i = 1, 2 do
      local unitID = "arena" .. i
      if UnitExists(unitID) then
        local battlegroundBuffs = BattleGroundEnemies:GetBattlegroundAuras()
        local button = GetCarrierButton(unitID)
        if button and button.ObjectiveAndRespawn and battlegroundBuffs then
          local spellId = battlegroundBuffs[i - 1]
          if spellId then
            button.ObjectiveAndRespawn.Icon:SetTexture(GetSpellTexture(spellId))
            button.ObjectiveAndRespawn:Show()
          end
        end
      end
    end
  end)

  isCheckingFlags = false
  if not ok then
    error(err)
  end
end




local ReplayPersistedCarriers




function BattleGroundEnemies:RefreshObjectiveCarriers()
  CheckAllOrbs()
  CheckAllFlags()

  
  
  
  
  
  
  if ReplayPersistedCarriers then
    ReplayPersistedCarriers()
  end
end




















local chatFlagCarriers = {}



local chatOrbCarriers = {}













local pendingReplay = false
local MAX_REPLAY_ATTEMPTS = 20 
local replayAttempts = 0




local function PersistChatCarriers()
  local db = BattleGroundEnemies.db
  if not (db and db.global) then
    return
  end
  if not next(chatFlagCarriers) and not next(chatOrbCarriers) then
    db.global.ObjectiveCarriers = nil
    return
  end
  local states = BattleGroundEnemies:GetActiveStates()
  local mapId = states and states.currentMapId
  local flag, orb = {}, {}
  for name, slot in pairs(chatFlagCarriers) do
    flag[name] = slot
  end
  for slot, name in pairs(chatOrbCarriers) do
    orb[slot] = name
  end
  db.global.ObjectiveCarriers = { mapId = mapId, flag = flag, orb = orb }
end

local orbColorToArenaIndex = {
  Blue = 1,
  Purple = 2,
  Green = 3,
  Orange = 4,
}






local ORB_COLOR_CODE_PATTERN = "|c%x%x%x%x%x%x%x%x"









local flagFactionToArenaIndex = {
  Alliance = 1, 
  Horde = 2, 
}

local function GetButtonForCarrier(name)
  
  
  
  
  
  if not name then
    return nil
  end
  local key = BattleGroundEnemies:CanonicalName(name)
  return BattleGroundEnemies.Enemies.Players[key] or BattleGroundEnemies.Allies.Players[key]
end















local function SharedObjectiveArenaSlot(name)
  local btn = GetButtonForCarrier(name)
  if not btn then
    return nil
  end
  local carrierFaction = btn.PlayerIsEnemy and BattleGroundEnemies.EnemyFaction or BattleGroundEnemies.AllyFaction
  return (carrierFaction == 0) and 2 or 1 
end






local function BindChatCarrierToArenaSlot(name, arenaIndex)
  local newButton = GetButtonForCarrier(name)
  if not newButton then
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    return false
  end

  local arenaToken = "arena" .. arenaIndex
  local prevButton = BattleGroundEnemies.ArenaIDToPlayerButton[arenaToken]

  if prevButton == newButton then
    
    
    newButton:ArenaOpponentShown(arenaToken)
    return true
  end

  
  
  if prevButton then
    prevButton:UpdateEnemyUnitID("Arena", false)
    prevButton:DispatchEvent("ArenaOpponentHidden")
  end
  
  local oldArena = newButton.UnitIDs and newButton.UnitIDs.Arena
  if oldArena and oldArena ~= arenaToken then
    BattleGroundEnemies.ArenaIDToPlayerButton[oldArena] = nil
  end

  newButton:ArenaOpponentShown(arenaToken)
  return true
end











local function replaySavedSlot(name, arenaIndex, dropEntry)
  if not UnitName("arena" .. arenaIndex) then
    dropEntry()
    PersistChatCarriers()
    return false
  end
  return not BindChatCarrierToArenaSlot(name, arenaIndex)
end

ReplayPersistedCarriers = function()
  if not pendingReplay then
    return
  end
  replayAttempts = replayAttempts + 1
  local stillPending = false
  for name, arenaIndex in pairs(chatFlagCarriers) do
    if replaySavedSlot(name, arenaIndex, function()
      chatFlagCarriers[name] = nil
    end) then
      stillPending = true
    end
  end
  for arenaIndex, name in pairs(chatOrbCarriers) do
    if replaySavedSlot(name, arenaIndex, function()
      chatOrbCarriers[arenaIndex] = nil
    end) then
      stillPending = true
    end
  end
  if not stillPending or replayAttempts >= MAX_REPLAY_ATTEMPTS then
    pendingReplay = false
    replayAttempts = 0
  end
end





local function UnbindChatCarrier(name, arenaIndex)
  local button = GetButtonForCarrier(name)
  if not button then
    return
  end
  button:UpdateEnemyUnitID("Arena", false)
  button:DispatchEvent("ArenaOpponentHidden")
  if arenaIndex then
    local arenaToken = "arena" .. arenaIndex
    if BattleGroundEnemies.ArenaIDToPlayerButton[arenaToken] == button then
      BattleGroundEnemies.ArenaIDToPlayerButton[arenaToken] = nil
    end
  end
end


local function ClearAllChatFlagCarriers()
  for name, arenaIndex in pairs(chatFlagCarriers) do
    UnbindChatCarrier(name, arenaIndex)
  end
  wipe(chatFlagCarriers)
end


local function ClearAllChatOrbCarriers()
  for arenaIndex, name in pairs(chatOrbCarriers) do
    UnbindChatCarrier(name, arenaIndex)
  end
  wipe(chatOrbCarriers)
end

local function HandleObjectiveChatMessage(msg)
  if not msg or type(msg) ~= "string" then
    return
  end
  if issecretvalue and issecretvalue(msg) then
    return
  end

  
  
  
  
  
  
  
  
  
  
  
  

  
  local pickedUpBy = msg:match("picked up by (.+)%!")
  if pickedUpBy then
    
    
    local faction = msg:match("The (%a+) [Ff]lag was picked up")
    local arenaIndex = faction and flagFactionToArenaIndex[faction]
    if arenaIndex and BindChatCarrierToArenaSlot(pickedUpBy, arenaIndex) then
      chatFlagCarriers[pickedUpBy] = arenaIndex
    end
    return
  end

  
  
  
  
  
  
  
  
  
  
  local crystalCarrier = msg:match("^(.-) has taken the crystal!")
  if crystalCarrier then
    local slot = SharedObjectiveArenaSlot(crystalCarrier)
    if slot and BindChatCarrierToArenaSlot(crystalCarrier, slot) then
      chatFlagCarriers[crystalCarrier] = slot
    end
    return
  end

  
  
  
  
  
  
  
  
  
  local eotsFlagCarrier = msg:match("^(.-) has taken the flag")
  if eotsFlagCarrier then
    local slot = SharedObjectiveArenaSlot(eotsFlagCarrier)
    if slot and BindChatCarrierToArenaSlot(eotsFlagCarrier, slot) then
      chatFlagCarriers[eotsFlagCarrier] = slot
    end
    return
  end

  
  local droppedBy = msg:match("dropped by (.+)%!")
  if droppedBy then
    local arenaIndex = chatFlagCarriers[droppedBy]
    chatFlagCarriers[droppedBy] = nil
    UnbindChatCarrier(droppedBy, arenaIndex)
    return
  end

  
  
  
  
  
  
  local orbCarrierName = msg:match("^(.-) has taken the")
  
  
  local orbColor = msg:match("the " .. ORB_COLOR_CODE_PATTERN .. "(%a+)|r orb")
  if orbCarrierName and orbColor then
    local arenaIndex = orbColorToArenaIndex[orbColor]
    if arenaIndex then
      local prevCarrier = chatOrbCarriers[arenaIndex]
      if prevCarrier and prevCarrier ~= orbCarrierName then
        UnbindChatCarrier(prevCarrier, arenaIndex)
      end
      if BindChatCarrierToArenaSlot(orbCarrierName, arenaIndex) then
        chatOrbCarriers[arenaIndex] = orbCarrierName
      end
      return
    end
  end

  
  
  
  
  
  if msg:find("captured the") or msg:find("returned to its base by") or msg:find("placed at their bases") then
    ClearAllChatFlagCarriers()
    return
  end
  
  
  
  
  
  if msg:find("The flag has been reset") then
    local states = BattleGroundEnemies:GetActiveStates()
    local mapId = states and states.currentMapId
    if mapId == 2345 or mapId == 112 or mapId == 397 or mapId == 1956 then
      ClearAllChatFlagCarriers()
    end
    return
  end
  if msg:find("wins") then
    ClearAllChatFlagCarriers()
    ClearAllChatOrbCarriers()
    return
  end
end

































local STACK_NUM_SLOTS = 4 



local stackConfig = {
  [417] = { mode = "orb", increment = 30, interval = 15 }, 
  [1339] = { mode = "flag", interval = isMopClassic and 60 or 30, blitzInterval = 15 }, 
  [206] = { mode = "flag", interval = isMopClassic and 60 or 30, blitzInterval = 15 }, 
}

if isMopClassic then
  stackConfig[92] = stackConfig[1339]
end




local STACK_ORB_COLOR_TO_INDEX = { Blue = 1, Purple = 2, Green = 3, Orange = 4 }



local STACK_FLAG_WIDGET = 1640

local stackCfg 
local stackMapId
local stackPickup = {} 
local stackAssaultStart 
local stackAllyHasFlag, stackHordeHasFlag = false, false 
local stackFlagInterval 
local stackFlagIntervalSaved = false 





local stackStateTrusted = false
local stackTicker


local function GetStackSV()
  local db = BattleGroundEnemies.db
  if not (db and db.global) then
    return nil
  end
  local saved = db.global.stacksState
  if not saved then
    saved = { pickup = {} }
    db.global.stacksState = saved
  end
  saved.pickup = saved.pickup or {}
  return saved
end

local function StackSaveState()
  local saved = GetStackSV()
  if not saved then
    return
  end
  saved.mapId = stackMapId or 0
  saved.assault = stackAssaultStart or 0
  saved.interval = stackFlagInterval or 0
  
  
  saved.written = time()
  for i = 1, STACK_NUM_SLOTS do
    saved.pickup[i] = stackPickup[i] or 0
  end
end







local function StackRestoreState(mapId)
  local saved = GetStackSV()
  if not (saved and saved.mapId == mapId) then
    return false
  end
  local matchDuration
  if isMopClassic then
    matchDuration = GetBattlefieldInstanceRunTime() / 1000
  else
    matchDuration = C_PvP and C_PvP.GetActiveMatchDuration and C_PvP.GetActiveMatchDuration()
  end
  if not matchDuration or matchDuration == 0 then
    return false
  end
  local now = time()
  
  local function valid(t)
    local elapsed = now - t
    return t > 0 and elapsed >= 0 and elapsed <= matchDuration + 5
  end
  if saved.assault and valid(saved.assault) then
    stackAssaultStart = saved.assault
    
    
    
    if saved.interval and saved.interval > 0 then
      stackFlagInterval = saved.interval
      stackFlagIntervalSaved = true
    end
  end
  if saved.pickup then
    for i = 1, STACK_NUM_SLOTS do
      local t = saved.pickup[i] or 0
      if valid(t) then
        stackPickup[i] = t
      end
    end
  end
  return valid(saved.written or 0)
end

local function StackValue(idx)
  if not stackCfg then
    return nil
  end
  if stackCfg.mode == "flag" then
    
    
    if not stackAssaultStart then
      return nil
    end
    local stacks = math.floor((time() - stackAssaultStart) / stackFlagInterval)
    if stacks < 1 then
      return nil
    end
    return stacks
  end
  local t = stackPickup[idx]
  if not t then
    return nil
  end
  return stackCfg.increment + math.floor((time() - t) / stackCfg.interval) * stackCfg.increment
end






local function PaintStackSlot(idx)
  local button = BattleGroundEnemies.ArenaIDToPlayerButton and BattleGroundEnemies.ArenaIDToPlayerButton["arena" .. idx]
  local f = button and button.ObjectiveAndRespawn
  if not (f and f.AuraText) then
    return
  end
  
  
  
  if not f.AuraText:GetFont() then
    return
  end
  
  
  if f.ActiveRespawnTimer then
    return
  end
  local value = StackValue(idx)
  if not value then
    if f.shownValue ~= false then
      f:HideText()
    end
    return
  end
  local text = (stackCfg.mode == "flag") and tostring(value) or (value .. "%")
  if f.shownValue ~= text then
    f.AuraText:SetText(text)
    f.shownValue = text
  end
end



local function RefreshStackTexts()
  for i = 1, STACK_NUM_SLOTS do
    PaintStackSlot(i)
  end
end




local function MaybeStartStackAssault()
  if stackStateTrusted and stackAllyHasFlag and stackHordeHasFlag and not stackAssaultStart then
    stackAssaultStart = time()
    StackSaveState()
  end
end




local function ResetStackAssault()
  stackAssaultStart = nil
  stackAllyHasFlag, stackHordeHasFlag = false, false
  stackStateTrusted = true
  StackSaveState()
  RefreshStackTexts()
end

local function StackOnFlagChat(event, message)
  if event == "CHAT_MSG_BG_SYSTEM_NEUTRAL" then
    
    if message:find("placed at their bases") or message:find("wins") then
      ResetStackAssault()
    end
    return
  end
  
  
  local allianceChannel = event == "CHAT_MSG_BG_SYSTEM_ALLIANCE"
  if message:find("picked up by") then
    if allianceChannel then
      stackHordeHasFlag = true
    else
      stackAllyHasFlag = true
    end
    MaybeStartStackAssault()
  elseif message:find("dropped by") then
    
    if allianceChannel then
      stackHordeHasFlag = false
    else
      stackAllyHasFlag = false
    end
  elseif message:find("returned to its base by") then
    if allianceChannel then
      stackHordeHasFlag = false
    else
      stackAllyHasFlag = false
    end
    
    
    
    if not stackAllyHasFlag and not stackHordeHasFlag then
      ResetStackAssault()
    end
  elseif message:find("captured the") or message:find("wins") then
    ResetStackAssault()
  end
end

local function StackOnOrbChat(event, message)
  if event == "CHAT_MSG_BG_SYSTEM_NEUTRAL" then
    
    if message:find("wins") then
      for i = 1, STACK_NUM_SLOTS do
        stackPickup[i] = nil
      end
      StackSaveState()
      RefreshStackTexts()
    end
    return
  end
  
  
  
  local coded = message:match("the (" .. ORB_COLOR_CODE_PATTERN .. "%a+|r) orb")
  if coded then
    local color = coded:gsub(ORB_COLOR_CODE_PATTERN, ""):gsub("|r", "")
    local idx = STACK_ORB_COLOR_TO_INDEX[color]
    if idx then
      stackPickup[idx] = time()
      StackSaveState()
      PaintStackSlot(idx)
    end
  end
end



local function StacksOnChat(event, message)
  if not stackCfg or type(message) ~= "string" then
    return
  end
  if issecretvalue and issecretvalue(message) then
    return
  end
  if stackCfg.mode == "flag" then
    StackOnFlagChat(event, message)
  else
    StackOnOrbChat(event, message)
  end
end




local function StacksOnArenaCleared(idx)
  if not stackCfg or stackCfg.mode ~= "orb" or idx > STACK_NUM_SLOTS then
    return
  end
  if not UnitExists("arena" .. idx) then
    stackPickup[idx] = nil
    StackSaveState()
    PaintStackSlot(idx)
  end
end






local function StacksOnArenaSeen(idx)
  if not stackCfg or stackCfg.mode ~= "orb" or idx > STACK_NUM_SLOTS then
    return
  end
  if UnitExists("arena" .. idx) and not stackPickup[idx] then
    stackPickup[idx] = time()
    StackSaveState()
    PaintStackSlot(idx)
  end
end


local function IsStackBlitzMatch()
  local maxPlayers = select(5, GetInstanceInfo()) or 0
  local isSolo = C_PvP and C_PvP.IsSoloRBG and C_PvP.IsSoloRBG() == true
  return maxPlayers < 10 and GetNumGroupMembers() <= 8 and isSolo
end



local function SeedStackHeldFlags()
  stackAllyHasFlag, stackHordeHasFlag = false, false
  local flagInfo = C_UIWidgetManager
    and C_UIWidgetManager.GetDoubleStateIconRowVisualizationInfo
    and C_UIWidgetManager.GetDoubleStateIconRowVisualizationInfo(STACK_FLAG_WIDGET)
  if flagInfo and flagInfo.leftIcons and flagInfo.rightIcons then
    for _, v in pairs(flagInfo.leftIcons) do
      if v.iconState == Enum.IconState.ShowState1 then
        stackAllyHasFlag = true
      end
    end
    for _, v in pairs(flagInfo.rightIcons) do
      if v.iconState == Enum.IconState.ShowState1 then
        stackHordeHasFlag = true
      end
    end
  else
    stackHordeHasFlag = UnitExists("arena1")
    stackAllyHasFlag = UnitExists("arena2")
  end
end






local function ResolveStackFlagInterval(token)
  if stackMapId ~= token or not stackCfg or stackFlagIntervalSaved then
    return
  end
  if (select(5, GetInstanceInfo()) or 0) == 0 then
    C_Timer.After(1, function()
      ResolveStackFlagInterval(token)
    end)
    return
  end
  stackFlagInterval = (IsStackBlitzMatch() and stackCfg.blitzInterval) or stackCfg.interval
  StackSaveState()
end




local function StopStackTracking()
  stackCfg = nil
  stackMapId = nil
  for i = 1, STACK_NUM_SLOTS do
    stackPickup[i] = nil
  end
  stackAssaultStart = nil
  stackAllyHasFlag, stackHordeHasFlag = false, false
  stackFlagIntervalSaved = false
  stackStateTrusted = false
  StackSaveState()
  if stackTicker then
    stackTicker:Cancel()
    stackTicker = nil
  end
  RefreshStackTexts()
end




local function StartStackTracking(mapId, restore)
  stackMapId = mapId
  stackCfg = stackConfig[mapId]
  for i = 1, STACK_NUM_SLOTS do
    stackPickup[i] = nil
  end
  stackAssaultStart = nil
  stackAllyHasFlag, stackHordeHasFlag = false, false
  stackFlagIntervalSaved = false
  stackStateTrusted = false
  stackFlagInterval = stackCfg.interval 
  local restoredThisMatch = false
  if restore then
    restoredThisMatch = StackRestoreState(mapId)
  end
  if stackCfg.mode == "flag" then
    
    
    
    
    
    
    
    SeedStackHeldFlags()
    stackStateTrusted = restoredThisMatch or (not stackAllyHasFlag and not stackHordeHasFlag)
    ResolveStackFlagInterval(mapId)
  else
    
    
    
    for i = 1, STACK_NUM_SLOTS do
      if not stackPickup[i] and UnitExists("arena" .. i) then
        stackPickup[i] = time()
      end
    end
  end
  StackSaveState()
  if not stackTicker then
    stackTicker = C_Timer.NewTicker(1, RefreshStackTexts)
  end
  RefreshStackTexts()
end



local STACK_MAX_MAP_RETRIES = 10
local STACK_MAP_RETRY_INTERVAL = 0.5



local function StacksCheckZone(restore, retryCount)
  local mapId = C_Map.GetBestMapForUnit("player")
  if not mapId then
    retryCount = retryCount or 0
    if retryCount < STACK_MAX_MAP_RETRIES then
      C_Timer.After(STACK_MAP_RETRY_INTERVAL, function()
        StacksCheckZone(restore, retryCount + 1)
      end)
    end
    return
  end
  if stackConfig[mapId] then
    
    
    
    if stackMapId ~= mapId or not restore then
      StartStackTracking(mapId, restore)
    end
  else
    StopStackTracking()
  end
end



local objectiveEventFrame = CreateFrame("Frame")
objectiveEventFrame:RegisterEvent("UPDATE_UI_WIDGET")
objectiveEventFrame:RegisterEvent("UNIT_CLASSIFICATION_CHANGED")
objectiveEventFrame:RegisterEvent("ARENA_OPPONENT_UPDATE")
objectiveEventFrame:RegisterEvent("CHAT_MSG_BG_SYSTEM_NEUTRAL")
objectiveEventFrame:RegisterEvent("CHAT_MSG_BG_SYSTEM_ALLIANCE")
objectiveEventFrame:RegisterEvent("CHAT_MSG_BG_SYSTEM_HORDE")
objectiveEventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
objectiveEventFrame:SetScript("OnEvent", function(self, event, ...)
  if event == "PLAYER_ENTERING_WORLD" then
    local isInitialLogin, isReloadingUi = ...

    
    
    
    
    
    StacksCheckZone(isInitialLogin or isReloadingUi)

    
    
    
    
    
    
    for _, side in ipairs({ BattleGroundEnemies.Allies, BattleGroundEnemies.Enemies }) do
      local list = side and side.PlayerList
      if list then
        for _, btn in ipairs(list) do
          if btn.ObjectiveAndRespawn then
            btn.ObjectiveAndRespawn:Reset()
          end
        end
      end
    end

    
    
    
    
    
    
    
    local db = BattleGroundEnemies.db
    local saved = db and db.global and db.global.ObjectiveCarriers
    local liveMapId = C_Map.GetBestMapForUnit("player")
    if
      isReloadingUi
      and BattleGroundEnemies:IsInPvPInstance()
      and saved
      and saved.mapId
      and saved.mapId == liveMapId
      and UnitIsDeadOrGhost("player")
    then
      wipe(chatFlagCarriers)
      wipe(chatOrbCarriers)
      if saved.flag then
        for name, slot in pairs(saved.flag) do
          chatFlagCarriers[name] = slot
        end
      end
      if saved.orb then
        for slot, name in pairs(saved.orb) do
          chatOrbCarriers[slot] = name
        end
      end
      pendingReplay = next(chatFlagCarriers) ~= nil or next(chatOrbCarriers) ~= nil
      replayAttempts = 0
    else
      
      
      wipe(chatFlagCarriers)
      wipe(chatOrbCarriers)
      pendingReplay = false
      replayAttempts = 0
      if db and db.global then
        db.global.ObjectiveCarriers = nil
      end
    end
    return
  end
  
  
  if not BattleGroundEnemies:IsInPvPInstance() then
    return
  end
  if event == "UPDATE_UI_WIDGET" then
    local widgetInfo = ...
    if not widgetInfo or not widgetInfo.widgetID then
      return
    end
    local id = widgetInfo.widgetID
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    if id == 1683 then
      C_Timer.After(0.1, function()
        if not next(chatOrbCarriers) then
          CheckAllOrbs()
        end
      end)
    elseif id == 1640 or id == 1672 then
      C_Timer.After(0.1, function()
        if not next(chatFlagCarriers) then
          CheckAllFlags()
        end
      end)
    end
  elseif event == "UNIT_CLASSIFICATION_CHANGED" then
    
    
    
    
    
    
    
    
    
    
    
    
    local mapId = BattleGroundEnemies:GetActiveStates() and BattleGroundEnemies:GetActiveStates().currentMapId
    C_Timer.After(0.1, function()
      if IsOrbBG(mapId) and not next(chatOrbCarriers) then
        CheckAllOrbs()
      end
      if IsFlagBG(mapId) and not next(chatFlagCarriers) then
        CheckAllFlags()
      end
    end)
  elseif event == "ARENA_OPPONENT_UPDATE" then
    
    
    
    
    
    
    local unitToken, updateReason = ...
    if unitToken and updateReason == "cleared" then
      local arenaIndex = tonumber(string.match(unitToken, "^arena(%d+)$"))
      if arenaIndex then
        
        
        StacksOnArenaCleared(arenaIndex)

        
        local orbCarrier = chatOrbCarriers[arenaIndex]
        if orbCarrier then
          UnbindChatCarrier(orbCarrier, arenaIndex)
          chatOrbCarriers[arenaIndex] = nil
        end
        for name, slot in pairs(chatFlagCarriers) do
          if slot == arenaIndex then
            UnbindChatCarrier(name, slot)
            chatFlagCarriers[name] = nil
          end
        end
        PersistChatCarriers()

        
        
        
        
        
        
        
        local btn = BattleGroundEnemies.ArenaIDToPlayerButton[unitToken]
        if btn then
          BattleGroundEnemies.ArenaIDToPlayerButton[unitToken] = nil
          btn:UpdateEnemyUnitID("Arena", false)
          if btn.ObjectiveAndRespawn then
            btn.ObjectiveAndRespawn:Reset()
          end
          btn:DispatchEvent("ArenaOpponentHidden")
        end
      end
    elseif unitToken and updateReason == "seen" then
      
      
      
      
      
      local arenaIndex = tonumber(string.match(unitToken, "^arena(%d+)$"))
      if arenaIndex then
        StacksOnArenaSeen(arenaIndex)
      end
    end
    
    local mapId = BattleGroundEnemies:GetActiveStates() and BattleGroundEnemies:GetActiveStates().currentMapId
    C_Timer.After(0.1, function()
      if IsOrbBG(mapId) and not next(chatOrbCarriers) then
        CheckAllOrbs()
      end
      if IsFlagBG(mapId) and not next(chatFlagCarriers) then
        CheckAllFlags()
      end
    end)
  elseif
    event == "CHAT_MSG_BG_SYSTEM_NEUTRAL"
    or event == "CHAT_MSG_BG_SYSTEM_ALLIANCE"
    or event == "CHAT_MSG_BG_SYSTEM_HORDE"
  then
    HandleObjectiveChatMessage(...)
    
    
    
    PersistChatCarriers()
    
    
    
    StacksOnChat(event, ...)
  end
end)

local objectiveAndRespawn = BattleGroundEnemies:NewButtonModule({
  moduleName = "ObjectiveAndRespawn",
  localizedModuleName = L.ObjectiveAndRespawnTimer,
  defaultSettings = defaultSettings,
  options = options,
  events = {
    "UnitDied",
    "UnitRevived",
    "ArenaOpponentShown",
    "ArenaOpponentHidden",
    "UPDATE_UI_WIDGET",
    "PLAYER_ENTERING_WORLD",
    "OnTestmodeEnabled",
    "OnTestmodeDisabled",
    "OnTestmodeTick",
  },
  enabledInThisExpansion = true,
  attachSettingsToButton = false,
  flags = {
    SetZeroWidthWhenDisabled = true,
  },
})

function objectiveAndRespawn:AttachToPlayerButton(playerButton)
  local frame = CreateFrame("frame", nil, playerButton)
  frame:SetFrameLevel(playerButton:GetFrameLevel() + 5)

  frame.Icon = frame:CreateTexture(nil, "BORDER")
  frame.Icon:SetAllPoints()

  frame:SetScript("OnSizeChanged", function(self, width, height)
    BattleGroundEnemies.CropImage(self.Icon, width, height)
  end)
  frame:Hide()

  
  frame:RegisterEvent("UPDATE_UI_WIDGET")
  frame:RegisterEvent("PLAYER_ENTERING_WORLD")

  frame:SetScript("OnEvent", function(self, event, ...)
    if not BattleGroundEnemies:IsInPvPInstance() then
      if event == "PLAYER_ENTERING_WORLD" then
        if self.OrbTicker then
          self.OrbTicker:Cancel()
          self.OrbTicker = nil
        end
        if self.FlagTicker then
          self.FlagTicker:Cancel()
          self.FlagTicker = nil
        end
      end
      return
    end
    if self[event] then
      self[event](self, ...)
    end
  end)

  frame.AuraText = BattleGroundEnemies.MyCreateFontString(frame)
  
  
  
  
  frame.AuraText:SetPoint("CENTER", frame, "CENTER")
  frame.AuraText:SetJustifyH("CENTER")
  frame.AuraText:SetJustifyV("MIDDLE")
  frame.AuraText:SetWordWrap(false)

  frame.Cooldown = BattleGroundEnemies.MyCreateCooldown(frame)
  frame.Cooldown:Hide()

  frame.Cooldown:SetScript("OnCooldownDone", function()
    
    if playerButton.isDead then
      playerButton:PlayerIsAlive()
      
      
      playerButton:UpdateHealth(nil, 1, 0, 100, 1)
    end
  end)

  function frame:Reset()
    self:Hide()
    self.Icon:SetTexture()
    if self.AuraText:GetFont() then
      self:HideText()
    end
    self.ActiveRespawnTimer = false
    self.Cooldown:Clear() 
    
    
    
    
    
    
    
    if self.Cooldown.Text then
      self.Cooldown.Text:SetText("")
    end
  end

  function frame:HideText()
    
    
    
    
    
    if self.AuraText:GetFont() then
      self.AuraText:SetText("")
    end
    self.shownValue = false
  end

  function frame:ApplyAllSettings()
    if not self.config then
      return
    end
    local conf = self.config
    self.AuraText:ApplyFontStringSettings(conf.Text)
    self.Cooldown:ApplyCooldownSettings(conf.Cooldown, true, { 0, 0, 0, 0.75 })

    
    
    

    
    
    
    
    
    
    
    
    
    
    
    
    
    

    
  end

  function frame:UnitRevived()
    
    
    
    local states = BattleGroundEnemies:GetActiveStates()
    local arenaToken = playerButton.UnitIDs and playerButton.UnitIDs.Arena
    if
      arenaToken
      and states
      and (IsFlagBG(states.currentMapId) or IsOrbBG(states.currentMapId))
      and BattleGroundEnemies.ArenaIDToPlayerButton[arenaToken] == playerButton
    then
      return
    end
    frame:Reset()
  end

  function frame:UnitDied()
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    local states = BattleGroundEnemies:GetActiveStates()
    local arenaToken = playerButton.UnitIDs and playerButton.UnitIDs.Arena
    if
      arenaToken
      and states
      and (IsFlagBG(states.currentMapId) or IsOrbBG(states.currentMapId))
      and BattleGroundEnemies.ArenaIDToPlayerButton[arenaToken] == playerButton
    then
      return
    end

    
    self:Show()
    self:SetFrameLevel(playerButton:GetFrameLevel() + 10) 
    self.Icon:SetTexture(GetSpellTexture(8326)) 
    self:HideText()
    self.ActiveRespawnTimer = true

    
    local respawnTime = 26 
    if IsCataClassic then
      respawnTime = 45 
    else
      if states.isSoloRBG then
        if states.currentMapId ~= 2345 then 
          respawnTime = 16 
        end
      end
    end
    self.Cooldown:SetCooldownDuration(respawnTime)
  end

  function frame:ArenaOpponentShown(eventArenaToken)
    self:HideText()

    
    
    
    
    
    
    
    
    
    
    local arenaToken = (playerButton.UnitIDs and playerButton.UnitIDs.Arena) or eventArenaToken
    if not arenaToken then
      return
    end
    local arenaIndex = tonumber(string.match(arenaToken, "arena(%d+)"))
    if not arenaIndex then
      return
    end

    local states = BattleGroundEnemies:GetActiveStates()
    
    
    
    
    
    
    local battlegroundBuffs = BattleGroundEnemies:GetBattlegroundAuras()

    local spellId
    if IsOrbBG(states.currentMapId) and battlegroundBuffs then
      
      spellId = battlegroundBuffs[arenaIndex - 1]
    elseif IsFlagBG(states.currentMapId) and battlegroundBuffs then
      
      
      
      spellId = battlegroundBuffs[arenaIndex - 1]
    end

    
    
    
    
    if spellId and not self.ActiveRespawnTimer then
      self.Icon:SetTexture(GetSpellTexture(spellId))
      self:Show()
    end

    
    
    
    
    
    PaintStackSlot(arenaIndex)
  end

  function frame:ArenaOpponentHidden()
    
    
    
    
    
    
    
    
    
    
    

    self:Reset()

    
    
    
    
    
    
    
    
    
    
    if playerButton.isDead then
      self:UnitDied()
    end
  end

  function frame:PLAYER_ENTERING_WORLD()
    
    local states = BattleGroundEnemies:GetActiveStates()
    
    
    
    if
      states.currentMapId == 206
      or states.currentMapId == 92
      or states.currentMapId == 1460
      or states.currentMapId == 1339
      or states.currentMapId == 112
      or states.currentMapId == 1956
      or states.currentMapId == 397
      or states.currentMapId == 2345
    then
      CheckAllFlags()

      
      
      
      
      
      
      
      if not self.FlagTicker then
        self.FlagTicker = C_Timer.NewTicker(1, function()
          if not next(chatFlagCarriers) then
            CheckAllFlags()
          end
        end)
      end
    elseif states.currentMapId == 417 then
      
      CheckAllOrbs()

      
      
      
      if not self.OrbTicker then
        self.OrbTicker = C_Timer.NewTicker(1, function()
          if not next(chatOrbCarriers) then
            CheckAllOrbs()
          end
        end)
      end
    else
      
      if self.OrbTicker then
        self.OrbTicker:Cancel()
        self.OrbTicker = nil
      end
      if self.FlagTicker then
        self.FlagTicker:Cancel()
        self.FlagTicker = nil
      end
    end
  end

  function frame:UPDATE_UI_WIDGET(widgetInfo)
    if not widgetInfo or not widgetInfo.widgetID then
      return
    end

    local widgetID = widgetInfo.widgetID

    
    
    
    
    
    
    
    
    
    
    
    
    if widgetID == 1640 or widgetID == 1672 then
      if not next(chatFlagCarriers) then
        CheckAllFlags()
      end
    elseif widgetID == 1683 then
      if not next(chatOrbCarriers) then
        CheckAllOrbs()
      end
    end
  end

  
  
  
  
  
  
  local testObjectiveSpells = { 23333, 23335, 8326, 121164 } 
  local testObjectiveStackText = {
    [23333] = "15", 
    [23335] = "15", 
    [121164] = "60%", 
  }

  function frame:OnTestmodeEnabled()
    self.testmodeEnabled = true
  end

  function frame:OnTestmodeDisabled()
    self.testmodeEnabled = false
    self:Reset()
  end

  function frame:OnTestmodeTick()
    if not self.testmodeEnabled then
      self.testmodeEnabled = true
    end
    
    
    
    
    
    
    self:Reset()
    
    local roll = math.random(1, 5)
    if roll >= 4 then
      return
    end

    local spellId = roll == 3 and 8326 or testObjectiveSpells[math.random(1, #testObjectiveSpells)]
    local texture = GetSpellTexture(spellId)
    if not texture or not self.Icon:SetTexture(texture) then
      return
    end
    self:Show()

    if roll == 3 then
      self.ActiveRespawnTimer = true
      self.Cooldown:SetCooldownDuration(16)
    else
      local sample = testObjectiveStackText[spellId]
      if sample then
        self.AuraText:SetText(sample)
        self.shownValue = sample
      end
    end
  end

  playerButton.ObjectiveAndRespawn = frame
  return playerButton.ObjectiveAndRespawn
end
