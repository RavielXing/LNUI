









local Data = select(2, ...)


local BattleGroundEnemies = BattleGroundEnemies
local L = Data.L


local pairs = pairs
local type = type

local CreateFrame = CreateFrame
local InCombatLockdown = InCombatLockdown
local UnitGUID = UnitGUID
local UnitRace = UnitRace
local GetClassColor = C_ClassColor and C_ClassColor.GetClassColor
local UsesClassicArenaSpec = WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC or Data.IsBurningCrusade
local GetArenaOpponentSpec = GetArenaOpponentSpec
local GetSpecializationInfoByID = GetSpecializationInfoByID
local GetRandomTableValue = GetRandomTableValue


local math_huge = math.huge
local math_max = math.max
local math_random = math.random
local table_insert = table.insert
local table_remove = table.remove












local testEvents = {
  
  function(mainFrame, playerButton)
    if playerButton.isDead then
      return
    end

    
    local oldFlagholder = mainFrame.Testmode.holdsFlag
    if oldFlagholder then
      oldFlagholder:DispatchEvent("ArenaOpponentHidden")
    end

    playerButton:ArenaOpponentShown()

    mainFrame.Testmode.holdsFlag = playerButton
    mainFrame.Testmode.hasFlag = true
  end,
  
  function(mainFrame, playerButton)
    if playerButton.isDead then
      return
    end
    
    if (BattleGroundEnemies.Testmode.PlayerCountTestmode or 5) > 5 then
      return
    end
    
    if playerButton.Trinket and playerButton.Trinket.TrinketCheck and BattleGroundEnemies.Testmode.RandomTrinkets then
      local randomTrinket =
        BattleGroundEnemies.Testmode.RandomTrinkets[math_random(1, #BattleGroundEnemies.Testmode.RandomTrinkets)]
      playerButton.Trinket:TrinketCheck(randomTrinket)
    end
  end,
  
  function(mainFrame, playerButton)
    if playerButton.isDead then
      return
    end
    
    local scp = playerButton.SpecClassPriority
    if scp and scp.config and scp.config.showHighestPriority then
      
      local testCCSpells = {
        { spellId = 118, duration = 8, priority = 7 }, 
        { spellId = 853, duration = 6, priority = 8 }, 
        { spellId = 5782, duration = 8, priority = 7 }, 
        { spellId = 408, duration = 6, priority = 8 }, 
        { spellId = 8122, duration = 8, priority = 7 }, 
        { spellId = 15487, duration = 4, priority = 5 }, 
      }
      local cc = testCCSpells[math_random(1, #testCCSpells)]
      local icon = C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(cc.spellId)
        or GetSpellTexture and GetSpellTexture(cc.spellId)
      if icon then
        local currentTime = GetTime()
        wipe(scp.PriorityAuras)
        scp.PriorityAuras[1] = {
          spellId = cc.spellId,
          icon = icon,
          expirationTime = currentTime + cc.duration,
          duration = cc.duration,
          Priority = cc.priority,
        }
        scp:Update()
      end
    end
  end,
  
  function(mainFrame, playerButton)
    playerButton:UNIT_POWER_FREQUENT()
    if playerButton.isDead then
      return
    end
  end,
  
  function(mainFrame, playerButton)
    playerButton:UNIT_HEALTH()
  end,
  
  function(mainFrame, playerButton)
    if playerButton.Target then
      playerButton:IsNoLongerTarging(playerButton.Target)
    end

    local oppositeMainFrame = playerButton:GetOppositeMainFrame()
    if oppositeMainFrame then 
      local randomPlayer = GetRandomTableValue(oppositeMainFrame.Players)

      if randomPlayer then
        playerButton:IsNowTargeting(randomPlayer)
      end
    end
  end,
  
  function(mainFrame, playerButton)
    playerButton:UpdateRaidTargetIcon(math_random(1, 8))
  end,
  function(mainFrame, playerButton)
    playerButton:UpdateRange(not playerButton.wasInRange)
  end,
}













local function CreateMainFrame(playerType)
  
  
  
  
  

  
  local mainframe =
    CreateFrame("Button", "BGE" .. playerType, UIParent, "SecureActionButtonTemplate, SecureHandlerEnterLeaveTemplate")

  mainframe:SetAttribute("type4", "macro")
  mainframe:SetAttribute("type5", "macro")
  mainframe:RegisterForClicks(GetCVarBool("ActionButtonUseKeyDown") and "AnyDown" or "AnyUp")

  SecureHandlerWrapScript(
    mainframe,
    "OnClick",
    mainframe,
    [[

		local maxUnits = self:GetAttribute("maxUnits")
		local playerIndex = self:GetAttribute("playerIndex")
		local nextPlayerIndex

		if button == "Button4" then
			nextPlayerIndex = playerIndex -1
			if nextPlayerIndex <1 then
				nextPlayerIndex = maxUnits
			end
		else
			nextPlayerIndex = playerIndex + 1
			if nextPlayerIndex >maxUnits then
				nextPlayerIndex = 1
			end
		end

		-- 12.0.5: secret-named players have their playerName attribute set to nil,
		-- so skip any index whose name is nil and walk until we find one or
		-- loop back to start. If none of the slots have a usable name, bail
		-- (no-op click) rather than concatenating nil and erroring.
		local nextTargetName = self:GetAttribute("playerName"..nextPlayerIndex)
		if not nextTargetName then
			local scanned = 0
			while scanned < maxUnits do
				nextPlayerIndex = nextPlayerIndex + 1
				if nextPlayerIndex > maxUnits then nextPlayerIndex = 1 end
				nextTargetName = self:GetAttribute("playerName"..nextPlayerIndex)
				if nextTargetName then break end
				scanned = scanned + 1
			end
		end

		if nextTargetName then
			self:SetAttribute("macrotext",'/cleartarget\n' ..
					'/targetexact ' ..
					nextTargetName)
			self:SetAttribute("playerIndex", nextPlayerIndex)
		end
	]]
  )

  mainframe.Players = {} 
  mainframe.PlayerList = {} 
  mainframe.CurrentPlayerOrder = {} 
  mainframe.InactivePlayerButtons = {} 
  mainframe.NewPlayersDetails = {} 
  mainframe.PlayerType = playerType
  mainframe.PlayerSources = {}
  mainframe.NumPlayers = 0
  mainframe.Counter = {}
  mainframe.Testmode = {
    holdsFlag = false,
    hasFlag = false,
  }

  mainframe:SetScript("OnEvent", function(self, event, ...)
    
    
    if not BattleGroundEnemies:IsInPvPInstance() then
      return
    end
    self[event](self, ...)
  end)

  function mainframe:InitializeAllPlayerSources()
    for sourceName in pairs(BattleGroundEnemies.consts.PlayerSources) do
      mainframe.PlayerSources[sourceName] = {}
    end
  end

  mainframe:InitializeAllPlayerSources()

  function mainframe:RemoveAllPlayersFromAllSources()
    
    
    
    
    
    
    
    
    
    
    self:InitializeAllPlayerSources()
    self.RealPlayerCount = nil
    self:AfterPlayerSourceUpdate()
  end

  function mainframe:RemoveAllPlayersFromSource(source)
    self:BeforePlayerSourceUpdate(source)
    self:AfterPlayerSourceUpdate()
  end

  function mainframe:BeforePlayerSourceUpdate(source)
    self.PlayerSources[source] = {}
  end

  function mainframe:AddPlayerToSource(source, playerT)
    if playerT.name then
      if playerT.name == "" then
        return
      end
    else
      
      if not playerT.additionalData then
        return
      end
      if not playerT.additionalData.PlayerArenaUnitID then
        return
      end
    end

    if not playerT.classToken or playerT.classToken == "" then
      return
    end

    table_insert(self.PlayerSources[source], playerT)
  end

  function mainframe:FindPlayerInSource(source, playerT)
    local playerSource = self.PlayerSources[source]
    local targetName = playerT.name
    if not targetName then
      return
    end
    for i = 1, #playerSource do
      local playerData = playerSource[i]
      if playerData.name == targetName then
        return playerData
      end
    end
  end

  local function findBattleFieldScoreByName(scoreTables, playerName)
    local playerKey = BattleGroundEnemies:CanonicalName(playerName)
    if type(playerKey) ~= "string" or (issecretvalue and issecretvalue(playerKey)) then
      return nil
    end

    for i = 1, #scoreTables do
      local scoreInfo = scoreTables[i]
      local scoreName = scoreInfo and scoreInfo.name
      if
        type(scoreName) == "string"
        and not (issecretvalue and issecretvalue(scoreName))
        and BattleGroundEnemies:CanonicalName(scoreName) == playerKey
      then
        return scoreInfo
      end
    end
  end

  function mainframe:AfterPlayerSourceUpdate()
    
    
    
    
    
    
    
    

    local newPlayers = {} 
    if self.PlayerType == BattleGroundEnemies.consts.PlayerTypes.Enemies then
      if BattleGroundEnemies:IsTestmodeActive() then
        newPlayers = self.PlayerSources[BattleGroundEnemies.consts.PlayerSources.FakePlayers]
      else
        local scoreboardEnemies = self.PlayerSources[BattleGroundEnemies.consts.PlayerSources.Scoreboard]
        local numScoreboardEnemies = #scoreboardEnemies
        local addScoreBoardPlayers = false
        if BattleGroundEnemies:GetActiveStates().isInArena then
          
          local arenaEnemies = self.PlayerSources[BattleGroundEnemies.consts.PlayerSources.ArenaPlayers]
          local numArenaEnemies = #arenaEnemies

          if numArenaEnemies > 0 then
            for i = 1, numArenaEnemies do
              local arenaEnemy = arenaEnemies[i]
              local playerName = arenaEnemy.name or arenaEnemy.additionalData.PlayerArenaUnitID
              local t = Mixin({}, arenaEnemy)
              t.name = playerName

              
              
              
              
              local scoreInfo = arenaEnemy.name and findBattleFieldScoreByName(scoreboardEnemies, arenaEnemy.name)
              if scoreInfo then
                t.raceName = scoreInfo.raceName
                t.classToken = scoreInfo.classToken
                t.additionalData = Mixin({}, t.additionalData)
                t.additionalData.PlayerClassColor = nil
              end
              table.insert(newPlayers, t)
            end
          else
            addScoreBoardPlayers = true
            
          end
        else 
          if numScoreboardEnemies > 0 then
            addScoreBoardPlayers = true
          end
        end
        if addScoreBoardPlayers then
          for i = 1, numScoreboardEnemies do
            local scoreboardEnemy = scoreboardEnemies[i]
            table.insert(newPlayers, {
              name = scoreboardEnemy.name,
              raceName = scoreboardEnemy.raceName,
              classToken = scoreboardEnemy.classToken,
              specName = scoreboardEnemy.talentSpec,
              realmName = scoreboardEnemy.realmName, 
              additionalData = {
                className = scoreboardEnemy.className, 
                roleAssigned = scoreboardEnemy.roleAssigned, 
                faction = scoreboardEnemy.faction, 
                honorLevel = scoreboardEnemy.honorLevel,
                
                level = scoreboardEnemy.level or 0,
                sex = scoreboardEnemy.sex,
                guid = scoreboardEnemy.guid,
                englishRace = scoreboardEnemy.englishRace,
                realmName = scoreboardEnemy.realmName, 
              },
            })
          end
        end
      end
    else 
      local groupMembers = self.PlayerSources[BattleGroundEnemies.consts.PlayerSources.GroupMembers]
      local numGroupMembers = #groupMembers
      local addWholeGroup = false
      if BattleGroundEnemies:IsTestmodeActive() then
        
        
        
        
        
        
        
        
        local fakeAllies = self.PlayerSources[BattleGroundEnemies.consts.PlayerSources.FakePlayers]
        for i = 1, #fakeAllies do
          table.insert(newPlayers, fakeAllies[i])
        end
        if type(BattleGroundEnemies.UserButton) == "table" and BattleGroundEnemies.UserButton.PlayerDetails then
          table.insert(newPlayers, groupMembers[numGroupMembers]) 
        end
      else
        addWholeGroup = true
      end
      if addWholeGroup then
        
        for i = 1, numGroupMembers do
          table.insert(newPlayers, groupMembers[i])
        end
      end
    end
    self:BeforePlayerUpdate()
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    for i = 1, #newPlayers do
      local newPlayer = newPlayers[i]
      local name = newPlayer.name
      local raceName = newPlayer.raceName
      local classToken = newPlayer.classToken
      local specName = newPlayer.specName
      local additionalData = newPlayer.additionalData
      local realmName = newPlayer.realmName
      self:CreateOrUpdatePlayerDetails(name, raceName, classToken, specName, realmName, additionalData)
    end

    self:SetPlayerCount(#newPlayers)
    self:CreateOrRemovePlayerButtons()

    
    
    
    
    
    
    
    

    
    if not BattleGroundEnemies:IsTestmodeActive() then
      if #newPlayers == 0 then
        if not InCombatLockdown() then
          self:Hide()
        end
      elseif self.enabled and not self:IsShown() then
        if not InCombatLockdown() then
          self:Show()
        end
      end
    end
  end

  function mainframe:OnTestmodeTick()
    for name, playerButton in pairs(self.Players) do
      if playerButton.PlayerDetails.isFakePlayer then
        local numEvents = #testEvents
        local randomEvent = testEvents[math_random(1, numEvents)]
        randomEvent(self, playerButton)
        playerButton:UNIT_HEALTH()

        playerButton:DispatchEvent("OnTestmodeTick")
      end
    end
  end

  function mainframe:OnTestmodeEnabled()
    for playerName, playerButton in pairs(self.Players) do
      playerButton:DispatchEvent("OnTestmodeEnabled")
    end
    self.ActiveProfile:Show()

    if self.CurrentPlayerOrder[1] then
      BattleGroundEnemies:HandleTargetChanged(self.CurrentPlayerOrder[1])
    end
    if self.CurrentPlayerOrder[2] then
      BattleGroundEnemies:HandleFocusChanged(self.CurrentPlayerOrder[2])
    end
  end

  function mainframe:OnTestmodeDisabled()
    for playerName, playerButton in pairs(self.Players) do
      playerButton:DispatchEvent("OnTestmodeDisabled")
    end
    self:RemoveAllPlayersFromSource(BattleGroundEnemies.consts.PlayerSources.FakePlayers)
    self.ActiveProfile:Hide()
  end

  function mainframe:Enable()
    if InCombatLockdown() then
      return BattleGroundEnemies:QueueForUpdateAfterCombat(mainframe, "CheckEnableState")
    end

    if not BattleGroundEnemies:IsTestmodeActive() then
      if self.PlayerType == BattleGroundEnemies.consts.PlayerTypes.Enemies then
        self:RegisterEvent("NAME_PLATE_UNIT_ADDED")
        self:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
        self:RegisterEvent("UNIT_NAME_UPDATE")
      end

      BattleGroundEnemies:CheckForArenaEnemies()
    end
    self.enabled = true
    
    if (self.NumPlayers or 0) > 0 then
      self:Show()
    end
  end

  function mainframe:Disable()
    if InCombatLockdown() then
      return BattleGroundEnemies:QueueForUpdateAfterCombat(mainframe, "CheckEnableState")
    end
    self:UnregisterAllEvents()

    self.enabled = false
    self:Hide()
  end

  function mainframe:NoActivePlayercountProfile()
    local hadProfile = self.playerCountConfig
    self.playerCountConfig = false
    if hadProfile and Data.UpdateCombatLogDRRegistration then
      Data.UpdateCombatLogDRRegistration()
    end
    self:Disable()
  end

  function mainframe:ApplyPlayerCountProfileSettings()
    if InCombatLockdown() then
      return BattleGroundEnemies:QueueForUpdateAfterCombat(self, "ApplyPlayerCountProfileSettings")
    end

    local conf = self.playerCountConfig
    if not conf then
      return
    end

    self:SetPlayerCountJustifyV(conf.BarVerticalGrowdirection)

    self.ActiveProfile:ApplyFontStringSettings(BattleGroundEnemies.db.profile.PlayerCount.Text)

    self.ActiveProfile:SetText(
      L[self.PlayerType]
        .. ": "
        .. BattleGroundEnemies:GetPlayerCountConfigNameLocalized(
          self.playerCountConfig,
          self.playerTypeConfig.CustomPlayerCountConfigsEnabled
        )
    )

    self:SortPlayers(true) 

    self:UpdatePlayerCountText()
    self:CheckEnableState()
  end

  function mainframe:SelectPlayerCountProfile(forceUpdate)
    self.playerTypeConfig = BattleGroundEnemies.db.profile[self.PlayerType]
    local maxNumPlayers

    
    
    
    
    
    
    
    
    
    if BattleGroundEnemies:IsTestmodeActive() then
      maxNumPlayers = BattleGroundEnemies.Testmode.PlayerCountTestmode or 10
    elseif BattleGroundEnemies.states.real.isInArena then
      
      
      maxNumPlayers = math_max(self.RealPlayerCount or 0, self.NumPlayers or 0)
    elseif BattleGroundEnemies.states.real.isInBattleground then
      
      
      
      
      
      
      
      local instanceMaxPlayers = BattleGroundEnemies:GetCorrectedMaxPlayers()
      if instanceMaxPlayers and instanceMaxPlayers > 0 then
        if instanceMaxPlayers > 40 then
          
          
          
          
          
          
          
          maxNumPlayers = 40
        else
          maxNumPlayers = instanceMaxPlayers
        end
      else
        
        
        
        
        
        
        
        
        
        return self:NoActivePlayercountProfile()
      end
    else
      
      
      
      
      
      
      
      return self:NoActivePlayercountProfile()
    end
    if not maxNumPlayers then
      return
    end
    if maxNumPlayers == 0 then
      return self:NoActivePlayercountProfile()
    end

    if maxNumPlayers > 40 then
      return self:NoActivePlayercountProfile()
    end

    local playerCountConfigs
    if self.playerTypeConfig.CustomPlayerCountConfigsEnabled then
      playerCountConfigs = self.playerTypeConfig.customPlayerCountConfigs
    else
      playerCountConfigs = self.playerTypeConfig.playerCountConfigs
    end

    local foundProfilesForPlayerCount = {}
    for i = 1, #playerCountConfigs do
      local playerCountProfile = playerCountConfigs[i]
      local minPlayerCount = playerCountProfile.minPlayerCount
      local maxPlayerCount = playerCountProfile.maxPlayerCount

      if maxNumPlayers <= maxPlayerCount and maxNumPlayers >= minPlayerCount then
        table.insert(foundProfilesForPlayerCount, playerCountProfile)
      end
    end

    if #foundProfilesForPlayerCount == 0 then
      self:NoActivePlayercountProfile()
      
      
      
      
      
      
      
      
      
      
      
      
      if
        self.playerTypeConfig.Enabled
        and self.playerTypeConfig.CustomPlayerCountConfigsEnabled
        and not self._warnedNoCustomProfile
      then
        self._warnedNoCustomProfile = true
        BattleGroundEnemies:Information(
          "Custom "
            .. self.PlayerType
            .. " profiles are on, but none cover the current size of "
            .. maxNumPlayers
            .. " players. Add or widen a custom "
            .. self.PlayerType
            .. " profile in the options to show frames at this size."
        )
      end
      return
    end

    if #foundProfilesForPlayerCount > 1 then
      local overlappingProfilesString = ""
      for i = 1, #foundProfilesForPlayerCount do
        local overlappingIndexShownName =
          BattleGroundEnemies:GetPlayerCountConfigNameLocalized(foundProfilesForPlayerCount[i])
        overlappingProfilesString = overlappingProfilesString .. "and " .. overlappingIndexShownName
      end
      self:NoActivePlayercountProfile()
      BattleGroundEnemies:Information(
        "Found multiple player count profiles fitting the current player count for "
          .. self.PlayerType
          .. " please check your settings and make sure they don't overlap"
      )
      BattleGroundEnemies:Information("The following profiles are overlapping: " .. overlappingProfilesString)

      return
    end

    if forceUpdate or foundProfilesForPlayerCount[1] ~= self.playerCountConfig then
      self.playerCountConfig = foundProfilesForPlayerCount[1]
      if Data.UpdateCombatLogDRRegistration then
        Data.UpdateCombatLogDRRegistration()
      end
      self:ApplyPlayerCountProfileSettings()
    end
  end

  
  
  
  
  
  
  
  
  
  
  
  function mainframe:ShouldBeEnabled()
    return (
      BattleGroundEnemies.enabled
      and self.playerTypeConfig
      and self.playerTypeConfig.Enabled
      and self.playerCountConfig
      and self.playerCountConfig.Enabled
    )
        and true
      or false
  end

  function mainframe:CheckEnableState()
    if self:ShouldBeEnabled() then
      self:Enable()
    else
      self:Disable()
    end
  end

  function mainframe:SetRealPlayerCount(realCount)
    local oldCount = self.RealPlayerCount
    self.RealPlayerCount = realCount
    if not oldCount or oldCount ~= realCount then
      self:SelectPlayerCountProfile()
    end
    self:UpdatePlayerCountText()
  end

  function mainframe:SetPlayerCount(count)
    local oldCount = self.NumPlayers
    self.NumPlayers = count
    if not oldCount or oldCount ~= count then
      self:SelectPlayerCountProfile()
    end
    self:UpdatePlayerCountText()
  end

  function mainframe:UpdatePlayerCountText()
    self.PlayerCount:ApplyFontStringSettings(BattleGroundEnemies.db.profile.PlayerCount.Text)
    local maxNumPlayers = math_max(self.RealPlayerCount or 0, self.NumPlayers or 0)

    local isEnemy = self.PlayerType == BattleGroundEnemies.consts.PlayerTypes.Enemies

    if not self.playerCountConfig or not self.playerCountConfig.PlayerCount.Enabled then
      self.PlayerCount:Hide()
      return
    end

    
    
    
    
    
    
    
    if BattleGroundEnemies.EnemyFaction == nil then
      self.PlayerCount:Hide()
      return
    end

    self.PlayerCount:Show()
    self.PlayerCount:SetText(
      format(
        isEnemy == (BattleGroundEnemies.EnemyFaction == 0) and PLAYER_COUNT_HORDE or PLAYER_COUNT_ALLIANCE,
        maxNumPlayers
      )
    )
  end

  function mainframe:GetPlayerbuttonByUnitID(unitID, requestedPlayerType)
    
    return BattleGroundEnemies:GetPlayerbuttonByUnitID(unitID, requestedPlayerType)
  end

  function mainframe:SetPlayerCountJustifyV(direction)
    if direction == "downwards" then
      self.PlayerCount:SetJustifyV("BOTTOM")
    else
      self.PlayerCount:SetJustifyV("TOP")
    end
  end

  function mainframe:SetupButtonForNewPlayer(playerDetails)
    local playerButton = self.InactivePlayerButtons[#self.InactivePlayerButtons]
    if playerButton then 
      table_remove(self.InactivePlayerButtons, #self.InactivePlayerButtons)
      
      playerButton.MyTarget:Hide() 
      playerButton.MyFocus:Hide() 

      for moduleName, moduleFrameOnButton in pairs(BattleGroundEnemies.ButtonModules) do
        if playerButton[moduleName] and playerButton[moduleName].Reset then
          playerButton[moduleName]:Reset()
        end
      end

      
      
      playerButton.isDead = false

      if playerButton.UnitIDs then
        wipe(playerButton.UnitIDs.TargetedByEnemy)
        playerButton:UpdateTargetIndicators()
        playerButton:DeleteActiveUnitID()
      end
    else 
      self.buttonCounter = (self.buttonCounter or 0) + 1
      playerButton = BattleGroundEnemies:CreatePlayerButton(self, self.buttonCounter)
    end

    playerButton.UnitIDs = { TargetedByEnemy = {}, HasAllyUnitID = false }
    playerButton.unitID = nil
    playerButton.unit = nil
    playerButton.RaidTargetIconIndex = nil

    playerButton.powerBarUsedHeight = 0

    playerButton.PlayerDetails = playerDetails
    playerButton:PlayerDetailsChanged()

    self.Target = nil

    local TimeSinceLastOnUpdate = 0
    
    
    
    
    
    
    
    
    local UpdatePeriod = 0.3 

    
    
    
    if playerButton.PlayerIsEnemy then
      playerButton:SetAlpha(0.55)
      playerButton:UpdateRange(false)
      if playerButton.PlayerDetails.isFakePlayer then
        playerButton:SetScript("OnUpdate", nil)
      else
        playerButton:SetScript("OnUpdate", function(self, elapsed)
          TimeSinceLastOnUpdate = TimeSinceLastOnUpdate + elapsed
          if TimeSinceLastOnUpdate > UpdatePeriod then
            if BattleGroundEnemies.states.userIsAlive and not BattleGroundEnemies.betweenRounds then
              playerButton:UpdateAll()
            end
            TimeSinceLastOnUpdate = 0
          end
        end)
      end
    else
      playerButton:UpdateRange(true)
      if playerButton.PlayerDetails.isFakePlayer then
        playerButton:SetScript("OnUpdate", nil)
      else
        playerButton:SetScript("OnUpdate", function(self, elapsed)
          TimeSinceLastOnUpdate = TimeSinceLastOnUpdate + elapsed
          if TimeSinceLastOnUpdate > UpdatePeriod then
            if BattleGroundEnemies.states.userIsAlive and not BattleGroundEnemies.betweenRounds then
              
              
              playerButton:UpdateAll()
            end
            TimeSinceLastOnUpdate = 0
          end
        end)
      end
    end

    playerButton:Show()

    local pname = playerButton.PlayerDetails and playerButton.PlayerDetails.PlayerName
    if pname then
      self.Players[pname] = playerButton
    end
    table_insert(self.PlayerList, playerButton)

    
    
    
    
    
    
    
    

    return playerButton
  end

  function mainframe:RemovePlayer(playerButton)
    if playerButton == BattleGroundEnemies.UserButton then
      
      
      
      
      
      
      
      
      
      
      
      
      if self:ShouldBeEnabled() then
        return
      end
      BattleGroundEnemies.UserButton = false
    end 

    
    
    
    
    
    
    
    

    local targetEnemyButton = playerButton.Target
    if targetEnemyButton then 
      playerButton:IsNoLongerTarging(targetEnemyButton)
    end

    if playerButton.SpecClassPriority then
      playerButton.SpecClassPriority:SetLiveCCUnit(nil)
    end

    if InCombatLockdown() then
      playerButton.pendingHide = true
      BattleGroundEnemies:RegisterEvent("PLAYER_REGEN_ENABLED")
    else
      playerButton:Hide()
    end

    playerButton.position = nil
    table_insert(self.InactivePlayerButtons, playerButton)
    local pname = playerButton.PlayerDetails and playerButton.PlayerDetails.PlayerName
    if pname then
      self.Players[pname] = nil
    end
    for i = #self.PlayerList, 1, -1 do
      if self.PlayerList[i] == playerButton then
        table_remove(self.PlayerList, i)
        break
      end
    end
  end

  function mainframe:RemoveAllPlayers()
    for playerName, playerButton in pairs(self.Players) do
      self:RemovePlayer(playerButton)
    end
    self:SortPlayers()
  end

  function mainframe:GetPrevioiusPlayer()
    local currentTarget = BattleGroundEnemies.currentTarget

    local currentTargetIndex
    for i = 1, #self.CurrentPlayerOrder do
      local player = self.CurrentPlayerOrder[i]
      if player == currentTarget then
        currentTargetIndex = i
        break
      end
    end
    local newTargetIndex = (currentTargetIndex or 0) - 1
    if newTargetIndex < 1 then
      newTargetIndex = #self.CurrentPlayerOrder
    end
    return newTargetIndex, self.CurrentPlayerOrder[newTargetIndex]
  end

  function mainframe:GetNextPlayer()
    local currentTarget = BattleGroundEnemies.currentTarget

    local currentTargetIndex
    for i = 1, #self.CurrentPlayerOrder do
      local player = self.CurrentPlayerOrder[i]
      if player == currentTarget then
        currentTargetIndex = i
        break
      end
    end
    local newTargetIndex = (currentTargetIndex or 0) + 1
    if newTargetIndex > #self.CurrentPlayerOrder then
      newTargetIndex = 0
    end
    return newTargetIndex, self.CurrentPlayerOrder[newTargetIndex]
  end

  function mainframe:SetUpBindings(orderedPlayers)
    local maxPlayers = #orderedPlayers
    self:SetAttribute("maxUnits", maxPlayers)
    for j = 1, maxPlayers do
      local pname = orderedPlayers[j].PlayerDetails.PlayerName
      self:SetAttribute("playerName" .. j, pname or nil)
    end

    self:SetAttribute("playerIndex", 1)

    if BattleGroundEnemies.db.profile.EnableMouseWheelPlayerTargeting then
      
      mainframe:EnableMouseWheel(true)
      mainframe:SetAttribute(
        "_onenter",
        [[
				self:SetBindingClick(true, "MOUSEWHEELUP",self:GetName(), "Button4")
				self:SetBindingClick(true, "MOUSEWHEELDOWN",self:GetName(), "Button5")
			]]
      )
      
      mainframe:SetAttribute(
        "_onleave",
        [[
				self:ClearBindings()
			]]
      )
    else
      mainframe:EnableMouseWheel(false)
      mainframe:SetAttribute("_onenter", nil)
      
      mainframe:SetAttribute("_onleave", nil)
    end

    
  end

  function mainframe:ButtonPositioning(orderedPlayers, forceRepositioning)
    local config = self.playerCountConfig
    if not config then
      return
    end
    local columns = config.BarColumns

    local barWidth = config.BarWidth

    local verticalSpacing = config.BarVerticalSpacing
    local horizontalSpacing = config.BarHorizontalSpacing

    local growDownwards = (config.BarVerticalGrowdirection == "downwards")
    local growRightwards = (config.BarHorizontalGrowdirection == "rightwards")

    local playerCount = #orderedPlayers

    local rowsPerColumn = math.ceil(playerCount / columns)

    local offsetX, offsetY

    local point, offsetDirectionX, offsetDirectionY =
      Data.Helpers.getContainerAnchorPointForConfig(growRightwards, growDownwards)

    self:SetScale(config.Framescale)
    self:ClearAllPoints()

    local scale = self:GetEffectiveScale()

    self:SetPoint(point, UIParent, "BOTTOMLEFT", config.Position_X / scale, config.Position_Y / scale)

    local column = 1
    local row = 1
    local columnHeight = 0
    local maxColumnHeight = 0
    local firstButtonHeight
    local hasVariableHeights = false

    for i = 1, playerCount do
      local playerButton = orderedPlayers[i]
      if playerButton then 
        if column > 1 then
          offsetX = (column - 1) * (barWidth + horizontalSpacing) * offsetDirectionX
        else
          offsetX = 0
        end

        offsetY = columnHeight * offsetDirectionY

        playerButton:ClearAllPoints()
        playerButton:SetPoint(point, self, point, offsetX, offsetY)

        
        if forceRepositioning or not playerButton.position or playerButton.playerCountConfig ~= config then
          playerButton:ApplyButtonSettings()
        end
        playerButton.position = i
        local buttonHeight = playerButton:GetHeight()
        firstButtonHeight = firstButtonHeight or buttonHeight
        hasVariableHeights = hasVariableHeights or buttonHeight ~= firstButtonHeight
        maxColumnHeight = math.max(maxColumnHeight, columnHeight + buttonHeight)

        if row < rowsPerColumn then
          columnHeight = columnHeight + buttonHeight + verticalSpacing
          row = row + 1
        else
          column = column + 1
          row = 1
          columnHeight = 0
        end
      end
    end
    if playerCount > 0 then
      if hasVariableHeights then
        self:SetSize(barWidth, maxColumnHeight)
        return
      end
      local lastButton = orderedPlayers[playerCount]
      local firstButton = orderedPlayers[1]

      local topButton
      local bottomButton

      if growDownwards then
        topButton = firstButton
        bottomButton = lastButton
      else
        topButton = lastButton
        bottomButton = firstButton
      end
      self:SetSize(barWidth, topButton:GetTop() - bottomButton:GetBottom())
    end
  end

  function mainframe:BeforePlayerUpdate()
    wipe(self.NewPlayersDetails)
    
    
    
    
    
    
    
    
    
    
    for i = 1, #self.PlayerList do
      self.PlayerList[i].status = 2
    end
  end

  function mainframe:CreateOrUpdatePlayerDetails(name, race, classToken, specName, realmName, additionalData)
    local spec = false
    if specName then
      
      
      if (issecretvalue and issecretvalue(specName)) or specName ~= "" then
        spec = specName
      end
    end
    local specData
    if classToken and spec and not (issecretvalue and issecretvalue(spec)) then
      local t = Data.Classes[classToken]
      if t then
        specData = t[spec]
      end
    end

    local playerName = BattleGroundEnemies:CanonicalName(name)
    local arenaSlot = additionalData and additionalData.PlayerArenaUnitID
    if arenaSlot and name == arenaSlot then
      
      
      playerName = arenaSlot
    end

    local playerDetails = {
      
      
      
      
      
      PlayerName = playerName,
      PlayerClass = string.upper(classToken), 
      PlayerClassColor = (CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS)[classToken] or { r = 0.5, g = 0.5, b = 0.5 },
      PlayerRace = race or "Unknown", 
      PlayerSpecName = spec, 
      
      
      
      
      
      
      PlayerSpecNameScoreboard = spec,
      PlayerRole = (specData and specData.roleID) 
        or (additionalData and additionalData.groupRole) 
        or (additionalData and additionalData.roleAssigned), 
      PlayerLevel = false,
      isFakePlayer = false, 
      PlayerArenaUnitID = nil, 
      realmName = realmName, 
    }
    if additionalData then
      Mixin(playerDetails, additionalData)
    end

    
    
    
    
    
    
    
    
    local playerButton
    if name then
      
      
      
      local btn = self.Players[playerName]
      
      
      
      
      if btn and btn.status ~= 1 then
        playerButton = btn
      end
    end
    if not playerButton and arenaSlot and self.PlayerList then
      
      
      
      
      
      for i = 1, #self.PlayerList do
        local btn = self.PlayerList[i]
        if btn.status ~= 1 and btn.PlayerDetails and btn.PlayerDetails.PlayerArenaUnitID == arenaSlot then
          playerButton = btn
          break
        end
      end
    end
    
    
    
    
    
    
    
    if playerButton and playerButton.PlayerDetails then
      local pd = playerButton.PlayerDetails
      
      
      
      
      local oldArenaSlot = pd.PlayerArenaUnitID
      local exactArenaSlotStillOwnsRow = BattleGroundEnemies.states.real.isInArena
        and oldArenaSlot
        and BattleGroundEnemies:GetCanonicalUnitName(oldArenaSlot) == playerDetails.PlayerName
      if
        oldArenaSlot
        and not playerDetails.PlayerArenaUnitID
        and (not BattleGroundEnemies.states.real.isInArena or exactArenaSlotStillOwnsRow)
      then
        playerDetails.PlayerArenaUnitID = oldArenaSlot
      end
    end

    
    
    
    
    do
      local history = BattleGroundEnemies.db
        and BattleGroundEnemies.db.global
        and BattleGroundEnemies.db.global.PlayerHistory
        and BattleGroundEnemies.db.global.PlayerHistory[playerDetails.PlayerName]
      if history then
        
        
        local specStillEmpty = playerDetails.PlayerSpecName == nil
          or playerDetails.PlayerSpecName == false
          or (issecretvalue and issecretvalue(playerDetails.PlayerSpecName))
        if history.lastSpec and specStillEmpty then
          playerDetails.PlayerSpecName = history.lastSpec
          playerDetails._PlayerSpecNameSource = "harvest"
          if classToken then
            local t = Data.Classes[classToken]
            local sd = t and t[history.lastSpec]
            local roleStillEmpty = playerDetails.PlayerRole == nil
              or (issecretvalue and issecretvalue(playerDetails.PlayerRole))
            if sd and sd.roleID and roleStillEmpty then
              playerDetails.PlayerRole = sd.roleID
              playerDetails._PlayerRoleSource = "harvest"
            end
          end
        end
      end
    end

    if playerButton then 
      local currentDetails = playerButton.PlayerDetails
      local detailsChanged = false

      
      
      
      
      for k, v in pairs(playerDetails) do
        local cv = currentDetails[k]
        if not (issecretvalue and (issecretvalue(v) or issecretvalue(cv))) then
          if v ~= cv then
            detailsChanged = true
            break
          end
        end
      end

      if not detailsChanged then
        for k, v in pairs(currentDetails) do
          local pv = playerDetails[k]
          if not (issecretvalue and (issecretvalue(v) or issecretvalue(pv))) then
            if v ~= pv then
              detailsChanged = true
              break
            end
          end
        end
      end
      
      
      
      
      local oldName = currentDetails and currentDetails.PlayerName
      local newName = playerDetails.PlayerName
      if oldName and self.Players[oldName] == playerButton and oldName ~= newName then
        self.Players[oldName] = nil
      end
      if newName then
        self.Players[newName] = playerButton
      end

      
      
      
      
      
      
      
      
      local oldSpecPresent = type(currentDetails and currentDetails.PlayerSpecNameScoreboard) == "string"
      local newSpecPresent = type(playerDetails.PlayerSpecNameScoreboard) == "string"
      if oldSpecPresent ~= newSpecPresent then
        detailsChanged = true
      end

      
      
      
      if arenaSlot then
        detailsChanged = true
      end

      playerButton.PlayerDetails = playerDetails

      if detailsChanged then
        playerButton:PlayerDetailsChanged()
      end

      playerButton.status = 1 

      
      
      
    else
      table.insert(self.NewPlayersDetails, playerDetails)

      
      
      
      
      
      
      
      
      
      
      
    end
  end

  function mainframe:CreateOrRemovePlayerButtons()
    local inCombat = InCombatLockdown()
    local existingPlayersCount = 0
    
    local snapshot = {}
    for i = 1, #self.PlayerList do
      snapshot[i] = self.PlayerList[i]
    end
    for i = 1, #snapshot do
      local playerButton = snapshot[i]
      if playerButton.status == 2 then 
        if inCombat then
          return BattleGroundEnemies:QueueForUpdateAfterCombat(self, "AfterPlayerSourceUpdate")
        else
          self:RemovePlayer(playerButton)
        end
      else 
        playerButton.status = 2
        existingPlayersCount = existingPlayersCount + 1
      end
    end

    for i = 1, #self.NewPlayersDetails do
      local playerDetails = self.NewPlayersDetails[i]
      if inCombat then
        return BattleGroundEnemies:QueueForUpdateAfterCombat(self, "AfterPlayerSourceUpdate")
      else
        local playerButton = self:SetupButtonForNewPlayer(playerDetails)
        playerButton.status = 2
      end
    end
    self:SortPlayers(false)
  end

  do
    local BlizzardsSortOrder = {}
    for i = 1, #CLASS_SORT_ORDER do 
      BlizzardsSortOrder[CLASS_SORT_ORDER[i]] = i 
    end

    
    
    
    
    
    
    
    
    
    
    local function buildRoleTiers()
      local parts = { strsplit("_", BattleGroundEnemies.db.profile.RoleSortingOrder or "HEALER_TANK_DAMAGER") }
      local tiers = {}
      local t = 0
      for i = 1, #parts do
        local role = parts[i]
        if role == "TANK" then
          t = t + 1
          tiers.MAINTANK = t
          t = t + 1
          tiers.MAINASSIST = t
          t = t + 1
          tiers.TANK = t
        elseif role == "HEALER" then
          t = t + 1
          tiers.HEALER = t
        elseif role == "DAMAGER" then
          t = t + 1
          tiers.DAMAGER = t
        end
      end
      
      t = t + 1
      tiers.NONE = t
      return tiers
    end

    
    
    
    
    
    
    
    
    local function effectiveRole(details)
      local raid = details.raidRole
      if raid == "MAINTANK" or raid == "MAINASSIST" then
        return raid
      end
      local role = details.groupRole
      if not (issecretvalue and issecretvalue(role)) and role and role ~= "NONE" then
        return role
      end
      role = details.PlayerRole
      if not (issecretvalue and issecretvalue(role)) and role then
        return role
      end
      return "NONE"
    end

    local function PlayerSortingByRoleClassName(playerA, playerB, tiers) 
      local detailsA = playerA.PlayerDetails
      local detailsB = playerB.PlayerDetails

      local roleA = effectiveRole(detailsA)
      local roleB = effectiveRole(detailsB)
      local tierA = tiers[roleA] or tiers.NONE
      local tierB = tiers[roleB] or tiers.NONE
      if tierA ~= tierB then
        return tierA < tierB
      end

      
      
      
      local classA = BlizzardsSortOrder[detailsA.PlayerClass] or math_huge
      local classB = BlizzardsSortOrder[detailsB.PlayerClass] or math_huge
      if classA ~= classB then
        return classA < classB
      end

      
      local nameA = detailsA.PlayerName
      local nameB = detailsB.PlayerName
      if nameA and nameB and nameA ~= nameB then
        return nameA < nameB
      elseif nameA and not nameB then
        return true
      elseif nameB and not nameA then
        return false
      end

      
      return tostring(playerA) < tostring(playerB)
    end

    local function PlayerSortingByClassName(playerA, playerB)
      local detailsA = playerA.PlayerDetails
      local detailsB = playerB.PlayerDetails

      
      
      
      
      local classA = BlizzardsSortOrder[detailsA.PlayerClass] or math_huge
      local classB = BlizzardsSortOrder[detailsB.PlayerClass] or math_huge
      if classA ~= classB then
        return classA < classB
      end

      
      
      
      local nameA = detailsA.PlayerName
      local nameB = detailsB.PlayerName
      if nameA and nameB and nameA ~= nameB then
        return nameA < nameB
      elseif nameA and not nameB then
        return true
      elseif nameB and not nameA then
        return false
      end

      
      return tostring(playerA) < tostring(playerB)
    end

    local function PlayerSortingByArenaUnitID(playerA, playerB) 
      if not (playerA and playerB) then
        return
      end
      local detailsPlayerA = playerA.PlayerDetails
      local detailsPlayerB = playerB.PlayerDetails
      if not (detailsPlayerA.PlayerArenaUnitID and detailsPlayerB.PlayerArenaUnitID) then
        return
      end
      if tonumber(detailsPlayerA.PlayerArenaUnitID:match("%d+$")) < tonumber(detailsPlayerB.PlayerArenaUnitID:match("%d+$")) then
        return true
      end
    end

    local function CRFSort_Group_(playerA, playerB) 
      if not (playerA and playerB) then
        return
      end
      local detailsPlayerA = playerA.PlayerDetails
      local detailsPlayerB = playerB.PlayerDetails
      if not (detailsPlayerA.unitID and detailsPlayerB.unitID) then
        if detailsPlayerA.PlayerName < detailsPlayerB.PlayerName then
          return true
        end 
      end
      if detailsPlayerA.unitID == "player" then
        return true
      elseif detailsPlayerB.unitID == "player" then
        return false
      else
        return detailsPlayerA.unitID < detailsPlayerB.unitID 
      end
    end

    function mainframe:SortPlayers(forceRepositioning)
      local newPlayerOrder = {}
      for i = 1, #self.PlayerList do
        table.insert(newPlayerOrder, self.PlayerList[i])
      end

      local function byName(a, b)
        local nameA = a.PlayerDetails.PlayerName or ""
        local nameB = b.PlayerDetails.PlayerName or ""
        if nameA ~= nameB then
          return nameA < nameB
        end
        return tostring(a) < tostring(b)
      end
      local profile = BattleGroundEnemies.db.profile
      if self.PlayerType == BattleGroundEnemies.consts.PlayerTypes.Allies then
        local mode = profile.AllySorting or "ROLE"
        if mode == "NAME" then
          table.sort(newPlayerOrder, byName)
        elseif mode == "CLASS" then
          table.sort(newPlayerOrder, PlayerSortingByClassName)
        else
          local tiers = buildRoleTiers()
          table.sort(newPlayerOrder, function(playerA, playerB)
            return PlayerSortingByRoleClassName(playerA, playerB, tiers)
          end)
        end
      elseif BattleGroundEnemies.states.real.isInArena then
        
        local allHaveSlots = true
        for i = 1, #newPlayerOrder do
          if not newPlayerOrder[i].PlayerDetails.PlayerArenaUnitID then
            allHaveSlots = false
            break
          end
        end
        table.sort(newPlayerOrder, allHaveSlots and PlayerSortingByArenaUnitID or PlayerSortingByClassName)
      else
        table.sort(newPlayerOrder, profile.EnemySorting == "NAME" and byName or PlayerSortingByClassName)
      end

      local orderChanged = false
      for i = 1, math_max(#newPlayerOrder, #self.CurrentPlayerOrder) do 
        local playerButton = newPlayerOrder[i]
        local needsInitialLayout = self.playerCountConfig and playerButton and not playerButton.position
        if playerButton ~= self.CurrentPlayerOrder[i] or needsInitialLayout then
          orderChanged = true
          break
        end
      end

      if orderChanged or forceRepositioning then
        local inCombat = InCombatLockdown()
        if inCombat then
          return BattleGroundEnemies:QueueForUpdateAfterCombat(self, "AfterPlayerSourceUpdate")
        end
        self:ButtonPositioning(newPlayerOrder, forceRepositioning)
        self:SetUpBindings(newPlayerOrder)
        self.CurrentPlayerOrder = newPlayerOrder
      end
    end
  end

  mainframe:SetClampedToScreen(true)
  mainframe:SetMovable(true)
  mainframe:SetUserPlaced(true)
  mainframe:SetResizable(true)
  mainframe:SetToplevel(true)

  mainframe.PlayerCount = BattleGroundEnemies.MyCreateFontString(mainframe)
  mainframe.PlayerCount:SetPoint("BOTTOMLEFT", mainframe, "TOPLEFT")
  mainframe.PlayerCount:SetPoint("BOTTOMRIGHT", mainframe, "TOPRIGHT")
  mainframe.PlayerCount:SetHeight(30)
  mainframe.PlayerCount:SetJustifyH("LEFT")
  mainframe.PlayerCount:SetJustifyV("MIDDLE")

  mainframe.ActiveProfile = BattleGroundEnemies.MyCreateFontString(mainframe)
  mainframe.ActiveProfile:SetPoint("BOTTOMLEFT", mainframe.PlayerCount, "TOPLEFT")
  mainframe.ActiveProfile:SetPoint("BOTTOMRIGHT", mainframe.PlayerCount, "TOPRIGHT")
  mainframe.ActiveProfile:SetHeight(30)
  mainframe.ActiveProfile:SetJustifyH("LEFT")
  mainframe.ActiveProfile:SetJustifyV("MIDDLE")
  mainframe.ActiveProfile:Hide()

  return mainframe
end


BattleGroundEnemies.Allies = CreateMainFrame(BattleGroundEnemies.consts.PlayerTypes.Allies)




BattleGroundEnemies.Allies.tokenToButton = {}






function BattleGroundEnemies.Allies:GetAllyButtonByUnitID(unitID)
  if not unitID then
    return nil
  end
  
  
  
  
  
  
  
  local isPlayer = UnitIsPlayer(unitID)
  if isPlayer == false then
    return nil
  end
  local direct = self.tokenToButton[unitID]
  if direct then
    return direct
  end
  local name = BattleGroundEnemies:GetCanonicalUnitName(unitID)
  if name then
    local btn = self.Players[name]
    if btn then
      return btn
    end
  end
  return nil
end


function BattleGroundEnemies.Allies:AddNameplateTarget(allyButton, enemyButton)
  if not allyButton or not allyButton.UnitIDs or not enemyButton then
    return
  end

  self.NameplateTargetMap = self.NameplateTargetMap or {}
  self.NameplateTargetMap[allyButton] = self.NameplateTargetMap[allyButton] or {}
  self.NameplateTargetMap[allyButton][enemyButton] = true

  
  allyButton.UnitIDs.TargetedByEnemy[enemyButton] = true
  allyButton:DispatchEvent("UpdateTargetIndicators")
end

function BattleGroundEnemies.Allies:RemoveNameplateTarget(allyButton, enemyButton)
  if not self.NameplateTargetMap or not self.NameplateTargetMap[allyButton] or not enemyButton then
    return
  end

  self.NameplateTargetMap[allyButton][enemyButton] = nil

  if allyButton.UnitIDs and allyButton.UnitIDs.TargetedByEnemy then
    allyButton.UnitIDs.TargetedByEnemy[enemyButton] = nil
    allyButton:DispatchEvent("UpdateTargetIndicators")
  end
end

function BattleGroundEnemies.Allies:AddArenaTarget(allyButton, enemyButton)
  if not allyButton or not allyButton.UnitIDs or not enemyButton then
    return
  end

  self.ArenaTargetMap = self.ArenaTargetMap or {}
  self.ArenaTargetMap[allyButton] = self.ArenaTargetMap[allyButton] or {}
  self.ArenaTargetMap[allyButton][enemyButton] = true

  allyButton.UnitIDs.TargetedByEnemy[enemyButton] = true
  allyButton:DispatchEvent("UpdateTargetIndicators")
end

function BattleGroundEnemies.Allies:RemoveArenaTarget(allyButton, enemyButton)
  if not self.ArenaTargetMap or not self.ArenaTargetMap[allyButton] or not enemyButton then
    return
  end

  self.ArenaTargetMap[allyButton][enemyButton] = nil

  if allyButton.UnitIDs and allyButton.UnitIDs.TargetedByEnemy then
    allyButton.UnitIDs.TargetedByEnemy[enemyButton] = nil
    allyButton:DispatchEvent("UpdateTargetIndicators")
  end
end


BattleGroundEnemies.Enemies = CreateMainFrame(BattleGroundEnemies.consts.PlayerTypes.Enemies)
BattleGroundEnemies.Enemies.Counter = {}

function BattleGroundEnemies.Allies:AddGroupMember(name, isLeader, isAssistant, classToken, unitID, raidRole)
  local raceName = UnitRace(unitID)
  local GUID = UnitGUID(unitID)

  if not GUID or type(GUID) ~= "string" or (issecretvalue and issecretvalue(GUID)) then
    return
  end

  if name and raceName and classToken then
    
    
    local specName = BattleGroundEnemies.scoreboardSpecByName[BattleGroundEnemies:CanonicalName(name)]
    local groupRole = UnitGroupRolesAssigned(unitID) 

    self:AddPlayerToSource(BattleGroundEnemies.consts.PlayerSources.GroupMembers, {
      name = name,
      raceName = raceName,
      classToken = classToken,
      specName = specName,
      additionalData = {
        isGroupLeader = isLeader,
        isGroupAssistant = isAssistant,
        GUID = GUID,
        unitID = unitID,
        groupRole = groupRole, 
        
        
        
        
        raidRole = raidRole,
      },
    })
  end

  if isLeader then
    self.groupLeader = name
  end
  if isAssistant then
    table_insert(self.assistants, name)
  end
end

function BattleGroundEnemies.Allies:UpdateAllUnitIDs()
  
  wipe(self.tokenToButton)
  for allyName, allyButton in pairs(self.Players) do
    if allyButton then
      local unitID
      local targetUnitID
      if allyButton.PlayerDetails.PlayerName ~= BattleGroundEnemies.UserDetails.PlayerName then
        local unit = allyButton.PlayerDetails.unitID
        
        if unit then
          unitID = unit
          targetUnitID = unitID .. "target"

          

          if allyButton.unit ~= unitID then
            

            local targetButton = allyButton.Target
            if targetButton then
              
              targetButton:IsNoLongerTarging(targetButton)
              targetButton:IsNowTargeting(targetButton)
            end

            if InCombatLockdown() then 
              
              BattleGroundEnemies:QueueForUpdateAfterCombat(
                BattleGroundEnemies[allyButton.PlayerType],
                "UpdateAllUnitIDs"
              )
            else
              allyButton.unit = unitID
              allyButton:SetAttribute("unit", unitID)
              BattleGroundEnemies.Allies:SortPlayers()
            end
          end

          allyButton:UpdateUnitID(unitID, targetUnitID)
          
          if C_PvP.RequestCrowdControlSpell and unitID then
            C_PvP.RequestCrowdControlSpell(unitID)
          end
          
          
          local cached = BattleGroundEnemies._ccSpellCache and BattleGroundEnemies._ccSpellCache[unitID]
          if cached and allyButton.Trinket then
            allyButton.Trinket:DisplayTrinket(cached.spellId, cached.itemID)
          end
        elseif allyButton.SpecClassPriority then
          
          
          allyButton.SpecClassPriority:SetLiveCCUnit(nil)
        end
        
      else
        unitID = "player"
        targetUnitID = "target"
        BattleGroundEnemies.UserButton = allyButton

        

        if allyButton.unit ~= unitID then
          

          local targetButton = allyButton.Target
          if targetButton then
            
            targetButton:IsNoLongerTarging(targetButton)
            targetButton:IsNowTargeting(targetButton)
          end

          if InCombatLockdown() then 
            
            BattleGroundEnemies:QueueForUpdateAfterCombat(
              BattleGroundEnemies[allyButton.PlayerType],
              "UpdateAllUnitIDs"
            )
          else
            allyButton.unit = unitID
            allyButton:SetAttribute("unit", unitID)
            BattleGroundEnemies.Allies:SortPlayers()
          end
        end

        allyButton:UpdateUnitID(unitID, targetUnitID)
        if C_PvP.RequestCrowdControlSpell and unitID then
          C_PvP.RequestCrowdControlSpell(unitID)
        end
        local cached = BattleGroundEnemies._ccSpellCache and BattleGroundEnemies._ccSpellCache[unitID]
        if cached and allyButton.Trinket then
          allyButton.Trinket:DisplayTrinket(cached.spellId, cached.itemID)
        end
      end
    end

    
    
    
    if allyButton and allyButton.unit then
      self.tokenToButton[allyButton.unit] = allyButton
    end
  end
end

function BattleGroundEnemies.Enemies:CreateArenaEnemies()
  if not BattleGroundEnemies.states.real.isInArena then
    return
  end

  
  
  
  
  
  local opponentCount = (GetNumArenaOpponentSpecs and GetNumArenaOpponentSpecs()) or 0
  if opponentCount == 0 then
    opponentCount = (GetNumArenaOpponents and GetNumArenaOpponents()) or 0
  end
  if opponentCount == 0 then
    return 
  end
  self:SetRealPlayerCount(opponentCount)
  if not self:ShouldBeEnabled() then
    self:RemoveAllPlayersFromAllSources()
    return
  end

  local source = BattleGroundEnemies.consts.PlayerSources.ArenaPlayers
  self:BeforePlayerSourceUpdate(source)
  for i = 1, opponentCount do
    local unitID = "arena" .. i
    local name = BattleGroundEnemies:GetCanonicalUnitName(unitID)
    local displayName = UnitName(unitID) 
    local _, classToken = UnitClass(unitID)
    if UsesClassicArenaSpec and not classToken then
      local specID, gender = GetArenaOpponentSpec(i)
      if specID and specID > 0 then
        local _, _, _, _, _, class = GetSpecializationInfoByID(specID, gender)
        classToken = classToken or (class and string.upper(class))
      end
    end
    local classTokenIsSecret = issecretvalue and issecretvalue(classToken)
    local classColor
    if classTokenIsSecret and GetClassColor then
      classColor = GetClassColor(classToken)
    end
    if classTokenIsSecret or not classToken then
      classToken = "UNKNOWN"
    end
    self:AddPlayerToSource(source, {
      name = name,
      classToken = classToken,
      additionalData = {
        PlayerArenaUnitID = unitID,
        SecretDisplayName = displayName,
        PlayerClassColor = classColor,
      },
    })
  end

  self:AfterPlayerSourceUpdate()

  for playerName, playerButton in pairs(self.Players) do
    local playerDetails = playerButton.PlayerDetails
    if playerDetails.PlayerArenaUnitID then
      playerButton:UpdateAll(playerDetails.PlayerArenaUnitID)
    end
  end
end

function BattleGroundEnemies.Enemies:UNIT_NAME_UPDATE(unitID)
  BattleGroundEnemies:CheckForArenaEnemies()
end

function BattleGroundEnemies.Enemies:NAME_PLATE_UNIT_ADDED(unitID)
  
  
  if not BattleGroundEnemies.IsEnemyUnit(unitID) then
    return
  end

  
  local idx = unitID and tonumber(unitID:match("nameplate(%d+)"))
  if idx then
    BattleGroundEnemies.maxNameplateIndex = math.max(BattleGroundEnemies.maxNameplateIndex or 0, idx)
  end
  local enemyButton = self:GetPlayerbuttonByUnitID(unitID, "Enemies")
  if enemyButton then
    enemyButton:UpdateEnemyUnitID("Nameplate", unitID)
  else
    
    
    
    local enemies = self
    C_Timer.After(0.1, function()
      if UnitExists(unitID) and BattleGroundEnemies.IsEnemyUnit(unitID) then
        local btn = enemies:GetPlayerbuttonByUnitID(unitID, "Enemies")
        if btn then
          btn:UpdateEnemyUnitID("Nameplate", unitID)
        end
      end
    end)
  end
end

function BattleGroundEnemies.Enemies:NAME_PLATE_UNIT_REMOVED(unitID)
  
  
  
  
  
  if self.PlayerList then
    for i = 1, #self.PlayerList do
      local btn = self.PlayerList[i]
      if btn.UnitIDs and btn.UnitIDs.Nameplate == unitID then
        btn:UpdateEnemyUnitID("Nameplate", false)
        return
      end
    end
  end
end


local function UpdateUnitIDForToken(self, tokenKey, unitID)
  if not self.Players then
    return
  end

  local button = self:GetPlayerbuttonByUnitID(unitID, "Enemies")

  
  

  local previousButtonKey = tokenKey .. "Button" 

  if self[previousButtonKey] and self[previousButtonKey] ~= button then
    self[previousButtonKey]:UpdateEnemyUnitID(tokenKey, nil)
    self[previousButtonKey] = nil
  end

  if button then
    button:UpdateEnemyUnitID(tokenKey, unitID)
    self[previousButtonKey] = button
  end
end

function BattleGroundEnemies.Enemies:PLAYER_FOCUS_CHANGED()
  
  
  UpdateUnitIDForToken(self, "FocusTarget", "focustarget")
end

function BattleGroundEnemies.Enemies:UPDATE_MOUSEOVER_UNIT()
  
  
  
  
  
  UpdateUnitIDForToken(self, "Mouseover", "mouseover")
end








function BattleGroundEnemies.Enemies:PLAYER_SOFT_ENEMY_CHANGED()
  UpdateUnitIDForToken(self, "SoftEnemy", "softenemy")
end

function BattleGroundEnemies.Enemies:PLAYER_TARGET_CHANGED()
  UpdateUnitIDForToken(self, "TargetTarget", "targettarget")
end

function BattleGroundEnemies.Enemies:AddGroupTarget(button, sourceUnit, targetUnitID)
  self.GroupTargetMap = self.GroupTargetMap or {}
  self.GroupTargetMap[button] = self.GroupTargetMap[button] or {}
  self.GroupTargetMap[button][sourceUnit] = targetUnitID

  button:UpdateEnemyUnitID("GroupTarget", targetUnitID)
end

function BattleGroundEnemies.Enemies:RemoveGroupTarget(button, sourceUnit)
  if not self.GroupTargetMap or not self.GroupTargetMap[button] then
    return
  end
  self.GroupTargetMap[button][sourceUnit] = nil

  local nextUnitID = next(self.GroupTargetMap[button]) and select(2, next(self.GroupTargetMap[button]))
  
  
  button:UpdateEnemyUnitID("GroupTarget", nextUnitID, true)
end

function BattleGroundEnemies.Enemies:AddNameplateTarget(button, sourceUnit, targetUnitID)
  self.NameplateTargetMap = self.NameplateTargetMap or {}
  self.NameplateTargetMap[button] = self.NameplateTargetMap[button] or {}
  self.NameplateTargetMap[button][sourceUnit] = targetUnitID

  button:UpdateEnemyUnitID("NameplateTarget", targetUnitID)
end

function BattleGroundEnemies.Enemies:RemoveNameplateTarget(button, sourceUnit)
  if not self.NameplateTargetMap or not self.NameplateTargetMap[button] then
    return
  end
  self.NameplateTargetMap[button][sourceUnit] = nil

  local nextUnitID = next(self.NameplateTargetMap[button]) and select(2, next(self.NameplateTargetMap[button]))
  
  button:UpdateEnemyUnitID("NameplateTarget", nextUnitID, true)
end

function BattleGroundEnemies.Enemies:AddArenaTarget(button, sourceUnit, targetUnitID)
  self.ArenaTargetMap = self.ArenaTargetMap or {}
  self.ArenaTargetMap[button] = self.ArenaTargetMap[button] or {}
  self.ArenaTargetMap[button][sourceUnit] = targetUnitID

  button:UpdateEnemyUnitID("ArenaTarget", targetUnitID)
end

function BattleGroundEnemies.Enemies:RemoveArenaTarget(button, sourceUnit)
  if not self.ArenaTargetMap or not self.ArenaTargetMap[button] then
    return
  end
  self.ArenaTargetMap[button][sourceUnit] = nil

  local nextUnitID = next(self.ArenaTargetMap[button]) and select(2, next(self.ArenaTargetMap[button]))
  
  button:UpdateEnemyUnitID("ArenaTarget", nextUnitID, true)
end

function BattleGroundEnemies.Enemies:AddGroupPetTarget(button, sourceUnit, targetUnitID)
  self.GroupPetTargetMap = self.GroupPetTargetMap or {}
  self.GroupPetTargetMap[button] = self.GroupPetTargetMap[button] or {}
  self.GroupPetTargetMap[button][sourceUnit] = targetUnitID

  button:UpdateEnemyUnitID("GroupPetTarget", targetUnitID)
end

function BattleGroundEnemies.Enemies:RemoveGroupPetTarget(button, sourceUnit)
  if not self.GroupPetTargetMap or not self.GroupPetTargetMap[button] then
    return
  end
  self.GroupPetTargetMap[button][sourceUnit] = nil

  local nextUnitID = next(self.GroupPetTargetMap[button]) and select(2, next(self.GroupPetTargetMap[button]))
  
  button:UpdateEnemyUnitID("GroupPetTarget", nextUnitID, true)
end

function BattleGroundEnemies.Enemies:UNIT_TARGET(unitID)
  
  if unitID == "target" then
    UpdateUnitIDForToken(self, "TargetTarget", "targettarget")
    return
  end

  if unitID == "pet" then
    UpdateUnitIDForToken(self, "PetTarget", "pettarget")
    return
  end

  if unitID == "focus" then
    UpdateUnitIDForToken(self, "FocusTarget", "focustarget")
    return
  end

  
  local targetUnitID = unitID .. "target"

  if string.find(unitID, "^arena%d") then
    local button = self:GetPlayerbuttonByUnitID(targetUnitID, "Enemies")
    self.ArenaTargets = self.ArenaTargets or {}
    local oldButton = self.ArenaTargets[unitID]
    if oldButton and oldButton ~= button then
      self:RemoveArenaTarget(oldButton, unitID)
    end
    if button then
      self:AddArenaTarget(button, unitID, targetUnitID)
      self.ArenaTargets[unitID] = button
    else
      self.ArenaTargets[unitID] = nil
    end
    return
  end

  if string.find(unitID, "^nameplate%d") then
    local button = self:GetPlayerbuttonByUnitID(targetUnitID, "Enemies")
    self.NameplateTargets = self.NameplateTargets or {}
    local oldButton = self.NameplateTargets[unitID]
    if oldButton and oldButton ~= button then
      self:RemoveNameplateTarget(oldButton, unitID)
    end
    if button then
      self:AddNameplateTarget(button, unitID, targetUnitID)
      self.NameplateTargets[unitID] = button
    else
      self.NameplateTargets[unitID] = nil
    end
    return
  end

  if not (string.find(unitID, "^raid") or string.find(unitID, "^party")) then
    return
  end

  
  local button = self:GetPlayerbuttonByUnitID(targetUnitID, "Enemies")

  self.UnitTargets = self.UnitTargets or {}
  local oldButton = self.UnitTargets[unitID]

  if oldButton and oldButton ~= button then
    self:RemoveGroupTarget(oldButton, unitID)
  end

  if button then
    self:AddGroupTarget(button, unitID, targetUnitID)
    self.UnitTargets[unitID] = button
  else
    self.UnitTargets[unitID] = nil
  end
end

BattleGroundEnemies.Enemies:RegisterEvent("PLAYER_FOCUS_CHANGED")
BattleGroundEnemies.Enemies:RegisterEvent("UPDATE_MOUSEOVER_UNIT")
if BattleGroundEnemies.Enemies.RegisterEvent then
  pcall(function()
    BattleGroundEnemies.Enemies:RegisterEvent("PLAYER_SOFT_ENEMY_CHANGED")
  end)
end
BattleGroundEnemies.Enemies:RegisterEvent("PLAYER_TARGET_CHANGED")
BattleGroundEnemies.Enemies:RegisterEvent("UNIT_TARGET")







function BattleGroundEnemies.Enemies:UNIT_DIED()
  if not self.PlayerList then
    return
  end
  for i = 1, #self.PlayerList do
    local btn = self.PlayerList[i]
    local uid = btn.unitID
    if uid and UnitExists(uid) and UnitIsDeadOrGhost(uid) then
      btn:PlayerIsDead()
    end
  end
end

BattleGroundEnemies.Enemies:RegisterEvent("UNIT_DIED")
