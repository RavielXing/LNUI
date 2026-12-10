function Auctionator.Variables.GetRegionalRulesetName()

  if C_GameRules.IsGameRuleActive(Enum.GameRule.PvPRuleset) and C_GameRules.IsGameRuleActive(Enum.GameRule.RPRuleset) then
    return "RPPvP"
  elseif C_GameRules.IsGameRuleActive(Enum.GameRule.PvPRuleset) then
    return "PvP"
  elseif C_GameRules.IsGameRuleActive(Enum.GameRule.RPRuleset) then
    return "RP"
  elseif C_GameRules.IsGameRuleActive(Enum.GameRule.HardcoreRuleset) then
    return "HC"
  else
    return "PvE"
  end
end

local function GetFaction()

  if Auctionator.Constants.IsForever then
    return " " .. (UnitFactionGroup("player"))
  else
    return""
  end
end

function Auctionator.Variables.GetConnectedRealmRoot()

  if RegionalUniqueNamesEnabled and RegionalUniqueNamesEnabled() then
    return Auctionator.Variables.GetRegionalRulesetName() .. GetFaction()
  end

  local currentRealm = GetNormalizedRealmName()
  local connections = GetAutoCompleteRealms()
  table.sort(connections)

  if connections[1] ~= nil then
    return connections[1] .. GetFaction()
  else
    return currentRealm .. GetFaction()
  end
end
