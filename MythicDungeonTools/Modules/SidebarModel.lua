local _, MDT = ...
local UI = MDT.UI
local Model = {}
MDT.SidebarModel = Model
local MAX_PORTRAITS = 7

function Model.FormatPercent(value, total, precise)
  local percent = total > 0 and value / total * 100 or 0

  return string.format(precise and "%.2f%%" or "%.1f%%", percent)
end

function Model.ForcesTone(current, max)
  local percent = max > 0 and current / max * 100 or 0
  if percent >= 102 and current - max > 8 then return "warn" end
  if percent >= 100 then return "ok" end

  return "text.normal"
end

function Model.FormatForcesTotal(current, max)
  local percent = max > 0 and current / max * 100 or 0

  return string.format("%d/%d (%.2f%%)", current, max, percent)
end

function Model.SummarizePull(pull, ctx)
  local forces, health, baseHealth, isBoss = 0, 0, 0, false
  local portraits, byKey = {}, {}

  for enemyIdx, clones in pairs(pull) do
    local enemy = tonumber(enemyIdx) and ctx.enemies[enemyIdx]

    if enemy then
      for _, cloneIdx in pairs(clones) do
        local clone = enemy.clones[cloneIdx]

        if clone then
          local count = clone.count or enemy.count
          forces = forces + count
          health = health + ctx.healthOf(enemy)
          baseHealth = baseHealth + (enemy.health or 0)
          isBoss = isBoss or enemy.isBoss == true
          local key = enemyIdx.."\1"..count
          local entry = byKey[key]

          if not entry then
            entry = {
              enemyIdx = enemyIdx, cloneIdx = cloneIdx, npcId = enemy.id, displayId = enemy.displayId, quantity = 0, count = count,
              name = enemy.name, level = enemy.level, creatureType = enemy.creatureType, baseHealth = enemy.health,
              ignoreFortified = enemy.ignoreFortified, isBoss = enemy.isBoss == true,
            }
            byKey[key] = entry
            portraits[#portraits + 1] = entry
          end

          entry.quantity = entry.quantity + 1
          entry.cloneIdx = math.min(entry.cloneIdx, cloneIdx)
        end
      end
    end
  end

  table.sort(portraits, function(a, b)
    if a.count ~= b.count then return a.count > b.count end

    return a.enemyIdx < b.enemyIdx
  end)

  for i = #portraits, MAX_PORTRAITS + 1, -1 do portraits[i] = nil end

  return forces, portraits, isBoss, health, baseHealth
end

function Model.PullCasters(pull, enemies)
  local casters = {}

  for enemyIdx, clones in pairs(pull) do
    local enemy = tonumber(enemyIdx) and enemies[enemyIdx]

    if enemy and enemy.spells then
      local cloneIdxs = {}

      for _, cloneIdx in pairs(clones) do
        if enemy.clones[cloneIdx] then cloneIdxs[#cloneIdxs + 1] = cloneIdx end
      end

      table.sort(cloneIdxs)
      local count = #cloneIdxs
      local spellIds = {}

      for spellId, spell in pairs(enemy.spells) do
        if spell.interruptible then spellIds[#spellIds + 1] = spellId end
      end

      table.sort(spellIds)

      local function entry(stands, cloneIdx)
        return {
          enemyIdx = enemyIdx, name = enemy.name, displayId = enemy.displayId, iconTexture = enemy.iconTexture,
          count = stands, cloneIdx = not enemy.isBoss and cloneIdx or nil, spellIds = spellIds,
        }
      end

      if count > 0 and #spellIds == 1 then
        casters[#casters + 1] = entry(count, count == 1 and cloneIdxs[1] or nil)
      elseif #spellIds > 1 then
        for _, cloneIdx in ipairs(cloneIdxs) do casters[#casters + 1] = entry(1, cloneIdx) end
      end
    end
  end

  table.sort(casters, function(a, b)
    if a.count ~= b.count then return a.count > b.count end
    if a.enemyIdx ~= b.enemyIdx then return a.enemyIdx < b.enemyIdx end

    return (a.cloneIdx or 0) < (b.cloneIdx or 0)
  end)

  return casters
end

function Model.PullInterrupts(pull, enemies)
  local casters = {}

  for _, caster in ipairs(Model.PullCasters(pull, enemies)) do
    for _, spellId in ipairs(caster.spellIds) do casters[spellId] = (casters[spellId] or 0) + caster.count end
  end

  local list = {}
  for spellId, count in pairs(casters) do list[#list + 1] = { spellId = spellId, casters = count } end
  table.sort(list, function(a, b)
    if a.casters ~= b.casters then return a.casters > b.casters end

    return a.spellId < b.spellId
  end)

  return list
end

function Model.LivePresetIdx(ctx)
  if not ctx.liveActive or not ctx.livePresetUID then return nil end

  for idx, preset in ipairs(ctx.presets) do
    if preset.uid == ctx.livePresetUID then return idx end
  end
end

function Model.PullItems(pulls, ctx)
  local total = ctx.totalForces
  local items = {}
  local cumulative, completed = 0, false

  for index, pull in ipairs(pulls) do
    local forces, portraits, isBoss, health, baseHealth = Model.SummarizePull(pull, ctx)
    local previous = cumulative
    cumulative = cumulative + forces
    local r, g, b = ctx.pullColor(index)
    local pullText = ""

    if forces > 0 then
      pullText = "+"..(ctx.useForcesCount and tostring(forces) or Model.FormatPercent(forces, total, ctx.preciseForcesPercent))
    end

    local cumulativeText = ctx.useForcesCount and tostring(cumulative) or Model.FormatPercent(cumulative, total, ctx.preciseForcesPercent)
    local healthText = ctx.showHealth and health > 0 and ctx.formatHealth(health) or nil
    local completes = not completed and total > 0 and previous < total and cumulative >= total and index < #pulls
    if completes then completed = true end
    local sigParts = { index, UI.Color.ToHex({ r, g, b }), pullText, cumulativeText, healthText or "", isBoss and "B" or "", completes and "C" or "" }
    for _, portrait in ipairs(portraits) do sigParts[#sigParts + 1] = tostring(portrait.displayId).."x"..portrait.quantity end
    items[#items + 1] = {
      kind = "pull", key = index, sig = table.concat(sigParts, "|"),
      index = index, color = { r, g, b }, portraits = portraits, isBoss = isBoss,
      forces = forces, cumulative = cumulative, pullText = pullText, cumulativeText = cumulativeText, healthText = healthText,
      health = health, baseHealth = baseHealth, completes = completes,
    }
  end

  return items, cumulative
end

function Model.Build(preset, ctx)
  local total = ctx.totalForces
  local pullItems, cumulative = Model.PullItems(preset.value.pulls, ctx)
  local items = pullItems
  items[#items + 1] = { kind = "newPull", key = "new" }
  local isLiveRoute = ctx.liveActive and preset.uid ~= nil and preset.uid == ctx.livePresetUID
  local shareBlocked = ctx.liveActive and "live" or not ctx.inGroup and "noGroup" or ctx.busy and "busy" or nil
  local liveBlocked = not ctx.liveActive and (not ctx.inGroup and "noGroup" or ctx.busy and "busy") or nil
  local createdBy = type(preset.createdBy) == "table" and preset.createdBy or nil
  local header = {
    author = createdBy and createdBy.name or nil,
    authorColor = ctx.authorColor(createdBy),
    route = preset.text or "",
    isLiveRoute = isLiveRoute,
    level = ctx.level,
    forces = {
      current = cumulative, max = total, text = Model.FormatForcesTotal(cumulative, total),
      tone = Model.ForcesTone(cumulative, total),
    },
    actions = {
      canDelete = ctx.presetIdx ~= 1 and not ctx.liveActive,
      canShare = shareBlocked == nil,
      canLive = liveBlocked == nil,
      shareBlocked = shareBlocked,
      liveBlocked = liveBlocked,
      livePresetIdx = Model.LivePresetIdx(ctx),
      liveActive = ctx.liveActive,
      canSetLive = ctx.liveActive and not isLiveRoute,
      canReturnToLive = ctx.liveActive and not isLiveRoute,
    },
  }

  return { header = header, items = items }
end

function Model.MovePulls(pulls, indices, slot)
  local order = {}
  for i = 1, #pulls do order[i] = i end
  local newOrder, changed = UI.ListMath.Reorder(order, indices, slot)
  local moving = {}
  for _, index in ipairs(indices) do moving[index] = true end
  local newPulls, newSelection = {}, {}

  for position, index in ipairs(newOrder) do
    newPulls[position] = pulls[index]
    if moving[index] then newSelection[#newSelection + 1] = position end
  end

  return newPulls, newSelection, changed
end

local function contains(list, value)

  for _, entry in ipairs(list) do
    if entry == value then return true end
  end

  return false
end

function Model.DeletePulls(pulls, selection, anchor)
  local keep

  for index = anchor, 1, -1 do
    if not contains(selection, index) then keep = index break end
  end

  if not keep then
    for index = anchor, #pulls do
      if not contains(selection, index) then keep = index break end
    end
  end

  local remaining, removedBelowKeep = {}, 0

  for index, pull in ipairs(pulls) do
    local lastOne = #remaining == 0 and index == #pulls

    if contains(selection, index) and not lastOne then
      if keep and index < keep then removedBelowKeep = removedBelowKeep + 1 end
    else
      remaining[#remaining + 1] = pull
    end
  end

  local nextPull = keep and (keep - removedBelowKeep) or 1

  return remaining, math.max(1, math.min(nextPull, #remaining))
end

function Model.PullMenuItems(ctx, actions, L)
  local index, maxPulls = ctx.index, ctx.maxPulls
  local selection = ctx.selection

  if #selection > 1 then
    return {
      { text = L["Pull Drop Insert before"], onSelect = function() actions.insertBefore(index) end },
      { text = L["Pull Drop Insert after"], onSelect = function() actions.insertAfter(index) end },
      { text = L["Pull Drop Merge"], onSelect = function() actions.merge(selection, index) end },
      { kind = "separator" },
      { text = L["Pull Drop Clear Pulls"], onSelect = function() actions.clear(selection) end },
      { text = L["Pull Drop Reset Preset"], onSelect = actions.resetPreset },
      maxPulls > 1 and { text = L["Pull Drop Delete"], textColor = "warn", onSelect = function() actions.delete(selection, index) end } or false,
    }
  end

  local notFirst, notLast = index ~= 1, index < maxPulls

  return {
    notFirst and { text = L["Pull Drop Move up"], onSelect = function() actions.moveUp(index) end } or false,
    notLast and { text = L["Pull Drop Move down"], onSelect = function() actions.moveDown(index) end } or false,
    { text = L["Pull Drop Insert before"], onSelect = function() actions.insertBefore(index) end },
    { text = L["Pull Drop Insert after"], onSelect = function() actions.insertAfter(index) end },
    notFirst and { text = L["Pull Drop Merge up"], onSelect = function() actions.mergeUp(index) end } or false,
    notLast and { text = L["Pull Drop Merge down"], onSelect = function() actions.mergeDown(index) end } or false,
    { kind = "separator" },
    { text = L["Pull Drop Clear Pull"], onSelect = function() actions.clear({ index }) end },
    { text = L["Pull Drop Reset Preset"], onSelect = actions.resetPreset },
    maxPulls > 1 and { text = L["Pull Drop Delete"], textColor = "warn", onSelect = function() actions.delete({ index }, index) end } or false,
  }
end

function Model.IsAuthoredBy(createdBy, player)
  return type(createdBy) == "table" and player ~= nil and createdBy.name == player.name and createdBy.realm == player.realm
end

function Model.RouteGroups(ctx)
  local groups = { live = {}, routes = {} }
  local others = {}

  for idx, preset in ipairs(ctx.presets) do
    if preset.value ~= 0 then
      local createdBy = type(preset.createdBy) == "table" and preset.createdBy or nil
      local entry = {
        idx = idx, name = preset.text or "", author = createdBy and createdBy.name or nil,
        authorColor = ctx.authorColor(createdBy), level = preset.difficulty or ctx.level,
        isCurrent = idx == ctx.presetIdx,
        isLive = ctx.liveActive and preset.uid ~= nil and preset.uid == ctx.livePresetUID,
      }
      local mine = ctx.customRouteOrder or idx == 1 or not createdBy or Model.IsAuthoredBy(createdBy, ctx.player)
      local group = entry.isLive and groups.live or mine and groups.routes or others
      group[#group + 1] = entry
    end
  end

  for _, entry in ipairs(others) do groups.routes[#groups.routes + 1] = entry end

  return groups
end

local function canMove(entry) return entry.idx ~= 1 end

function Model.RouteListItems(groups, query)
  local needle = query and query:lower() or ""
  local items = {}

  for _, name in ipairs({ "live", "routes" }) do
    local group = groups[name]
    local movable = 0

    for _, entry in ipairs(group) do
      if canMove(entry) then movable = movable + 1 end
    end

    local dragGroup = name ~= "live" and needle == "" and movable > 1 and name or nil

    for _, entry in ipairs(group) do
      local haystack = (entry.name.." "..(entry.author or "")):lower()

      if needle == "" or haystack:find(needle, 1, true) then
        local entryGroup = canMove(entry) and dragGroup or nil
        items[#items + 1] = {
          kind = "route", key = entry.idx,
          sig = table.concat({ entry.name, entry.author or "", tostring(entry.isCurrent), tostring(entry.isLive), entryGroup or "" }, "|"),
          idx = entry.idx, name = entry.name, author = entry.author, authorColor = entry.authorColor,
          isCurrent = entry.isCurrent, isLive = entry.isLive, dragGroup = entryGroup,
        }
      end
    end
  end

  return items
end
