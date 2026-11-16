
local BattleGroundEnemies = BattleGroundEnemies
local After = C_Timer.After

local currentDBVersion = 2

local function MergeTableDeep(destination, source)
  for k, v in pairs(source) do
    if type(v) == "table" and type(destination[k]) == "table" then
      MergeTableDeep(destination[k], v)
    else
      if type(v) == type(destination[k]) then
        destination[k] = v
      end
    end
  end
end

function BattleGroundEnemies:SetCurrentDbVerion(profile)
  profile.dbVersion = currentDBVersion
end

function BattleGroundEnemies:UpgradeProfile(profile, profileName)
  local didStuff = false
  local beSilent = not profile.dbVersion
  if not profile.dbVersion or profile.dbVersion < 1 then

    local maxSizes = { 5, 15, 40 }
    local minSizes = { 1, 6, 16 }

    local playerTypes = { "Allies", "Enemies" }

    for i = 1, #playerTypes do
      local playerType = playerTypes[i]
      for j = 1, #maxSizes do
        if profile[playerType] then
          local oldSettings = profile[playerType][tostring(maxSizes[j])]
          if oldSettings then
            profile[playerType].playerCountConfigs = profile[playerType].playerCountConfigs or {}
            profile[playerType].playerCountConfigs[j] = profile[playerType].playerCountConfigs[j] or {}

            oldSettings.minPlayerCount = minSizes[j]
            oldSettings.maxPlayerCount = maxSizes[j]

            MergeTableDeep(profile[playerType].playerCountConfigs[j], oldSettings)
            profile[playerType][tostring(maxSizes[j])] = nil
            didStuff = true
          end
        end
      end
    end
  end

  if not profile.dbVersion or profile.dbVersion < 2 then

    self.db:ResetProfile(nil, true)

    After(20, function()
      if not beSilent then
        BattleGroundEnemies:Information(
          "profile "
            .. profileName
            .. " is not compatible with the current version of BattleGroundEnemies due to the fact that many options got merged into a single one its not possible to convert it. It has been reset to default settings"
        )
      end
    end)
  end

  self:SetCurrentDbVerion(profile)

  if didStuff then
    After(20, function()
      if not beSilent then
        BattleGroundEnemies:Information("profile " .. profileName .. " saved varaibles upgraded to new format")
      end
    end)
  end
  return didStuff
end

function BattleGroundEnemies:UpgradeProfiles(db)

  self:UpgradeProfile(db.profile, db:GetCurrentProfile())
end
