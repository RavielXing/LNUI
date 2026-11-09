AuctionatorDataProviderMixin = {}

function AuctionatorDataProviderMixin:OnLoad()
  self.results = {}
  self.cachedResults = {}
  self.insertedKeys = {}
  self.entriesToProcess = {}
  self.processCountPerUpdate = 200
  self.presetSort = {key = nil, direction = nil}

  self.searchCompleted = false

  self.onEntryProcessed = function(_)
    self:NotifyCacheUsed()
  end
  self.onUpdate = function() end
  self.onSearchStarted = function() end
  self.onSearchEnded = function() end
  self.onPreserveScroll = function() end
  self.onResetScroll = function() end
end

function AuctionatorDataProviderMixin:OnUpdate(elapsed)
  if elapsed >= 0 then
    self:CheckForEntriesToProcess()
  end
end

function AuctionatorDataProviderMixin:Reset()
  self.cachedResults = self.cachedResults or self.results or {}

  self.results = {}
  self.insertedKeys = {}
  self.entriesToProcess = {}
  self.processingIndex = 0

  self.searchCompleted = false
  self:SetDirty()
end

function AuctionatorDataProviderMixin:UniqueKey(entry)
end

function AuctionatorDataProviderMixin:Sort(fieldName, sortDirection)
end

function AuctionatorDataProviderMixin:SetPresetSort(fieldName, sortDirection)
  self.presetSort.key = fieldName
  self.presetSort.direction = sortDirection
end

function AuctionatorDataProviderMixin:ClearSort()
  self:SetPresetSort(nil, nil)
  table.sort(self.results, function(left, right)
    return left.sortingIndex < right.sortingIndex
  end)
  self:SetDirty()
end


function AuctionatorDataProviderMixin:GetTableLayout()
  return {}
end

function AuctionatorDataProviderMixin:GetColumnHideStates()
  return nil
end

function AuctionatorDataProviderMixin:GetRowTemplate()
  return "AuctionatorResultsRowTemplate"
end

function AuctionatorDataProviderMixin:GetEntryAt(index)

  return self.cachedResults[index]
end

function AuctionatorDataProviderMixin:GetCount()
  return #self.cachedResults
end

function AuctionatorDataProviderMixin:SetOnEntryProcessedCallback(onEntryProcessedCallback)
  self.onEntryProcessed = onEntryProcessedCallback
end

function AuctionatorDataProviderMixin:SetOnUpdateCallback(onUpdateCallback)
  self.onUpdate = onUpdateCallback
end

function AuctionatorDataProviderMixin:SetOnSearchStartedCallback(onSearchStartedCallback)
  self.onSearchStarted = onSearchStartedCallback
end

function AuctionatorDataProviderMixin:SetOnSearchEndedCallback(onSearchEndedCallback)
  self.onSearchEnded = onSearchEndedCallback
end

function AuctionatorDataProviderMixin:NotifyCacheUsed()
  self.cacheUsedCount = self.cacheUsedCount + 1
end

function AuctionatorDataProviderMixin:SetDirty()
  self.isDirty = true
end

function AuctionatorDataProviderMixin:SetOnPreserveScrollCallback(onPreserveScrollCallback)
  self.onPreserveScroll = onPreserveScrollCallback
end

function AuctionatorDataProviderMixin:SetOnResetScrollCallback(onResetScrollCallback)
  self.onResetScroll = onResetScrollCallback
end

function AuctionatorDataProviderMixin:AppendEntries(entries, isLastSetOfResults)
  Auctionator.Debug.Message("AuctionatorDataProviderMixin:AppendEntries()", #entries)

  self.searchCompleted = isLastSetOfResults
  self.announcedCompletion = false

  for _, entry in ipairs(entries) do
    table.insert(self.entriesToProcess, entry)
  end
end

function AuctionatorDataProviderMixin:CheckForEntriesToProcess()
  if #self.entriesToProcess == 0 then
    if self.isDirty then
      self.cachedResults = self.results
      self.onUpdate(self.results)
      self.isDirty = false
    end

    if not self.announcedCompletion and self.searchCompleted then
      self.announcedCompletion = true
      self.onSearchEnded()
    end
    return
  end

  Auctionator.Debug.Message("AuctionatorDataProviderMixin:CheckForEntriesToProcess()")

  local processCount = 0
  local entry
  local key

  self.cacheUsedCount = 0

  while processCount < self.processCountPerUpdate + self.cacheUsedCount and self.processingIndex < #self.entriesToProcess do
    self.processingIndex = self.processingIndex + 1
    entry = self.entriesToProcess[self.processingIndex]

    key = self:UniqueKey(entry)
    if self.insertedKeys[key] == nil then
      processCount = processCount + 1
      self.insertedKeys[key] = entry
      table.insert(self.results, entry)

      entry.sortingIndex = #self.results

      self.onEntryProcessed(entry)
    end
  end

  if self.presetSort.key ~= nil and self.presetSort.direction ~= nil then
    self:Sort(self.presetSort.key, self.presetSort.direction)
  end

  local resetQueue = false
  if self.processingIndex == #self.entriesToProcess then
    self.entriesToProcess = {}
    self.processingIndex = 0
    resetQueue = true
  end

  self.cachedResults = self.results
  self.onUpdate(self.results)
  self.isDirty = false

  if resetQueue and self.searchCompleted then
    self.onSearchEnded()
    self.announcedCompletion = true
  end
end

local function WrapCSVParameter(parameter)
  if type(parameter) == "string" then
    return "\"" .. string.gsub(parameter, "\"", "") .. "\""
  else
    return tostring(parameter)
  end
end

function AuctionatorDataProviderMixin:GetCSV(callback)
  if self:GetCount() == 0 then
    callback("")
  end

  local csvResult = ""

  local layout = self:GetTableLayout()

  for index, column in ipairs(layout) do
    csvResult = csvResult .. WrapCSVParameter(column.headerText)

    if index ~= #layout then
      csvResult = csvResult ..  ","
    end
  end
  csvResult = csvResult .. "\n"

  local function DoRows(start, finish)
    finish = math.min(finish, self:GetCount())

    local index = start
    while index <= finish do
      local row = self.results[index]
      for column, cell in ipairs(layout) do
        csvResult = csvResult .. WrapCSVParameter(row[cell.headerParameters[1]])

        if column ~= #layout then
          csvResult = csvResult .. ","
        end
      end

      if index ~= self:GetCount() then
        csvResult = csvResult .. "\n"
      end

      index = index + 1
    end

    if finish < self:GetCount() then
      C_Timer.After(0, function()
        DoRows(finish + 1, (finish - start) + finish + 1)
      end)
    else
      callback(csvResult)
    end
  end

  DoRows(1, 50)
end
