ItemUpgradeTipDataProviderMixin = {}

function ItemUpgradeTipDataProviderMixin:OnLoad()
    self.results = {}
    self.cachedResults = {}
    self.insertedKeys = {}
    self.entriesToProcess = {}
    self.processCountPerUpdate = 200

    self.onEntryProcessed = function(_)
        self:NotifyCacheUsed()
    end
    self.onUpdate = function(_) end
    self.onSearchStarted = function() end
    self.onSearchEnded = function() end
    self.onPreserveScroll = function() end
    self.onResetScroll = function() end
end

function ItemUpgradeTipDataProviderMixin:OnUpdate(elapsed)
    if elapsed >= 0 then
        self:CheckForEntriesToProcess()
    end
end

function ItemUpgradeTipDataProviderMixin:Reset()
    self.cachedResults = self.cachedResults or self.results or {}

    self.results = {}
    self.insertedKeys = {}
    self.entriesToProcess = {}
    self.processingIndex = 0

    self:SetDirty()
end


function ItemUpgradeTipDataProviderMixin:GetTableLayout()
    return {}
end

function ItemUpgradeTipDataProviderMixin:GetRowTemplate()
    return "ItemUpgradeTipResultsRowTemplate"
end

function ItemUpgradeTipDataProviderMixin:GetEntryAt(index)
    return self.cachedResults[index]
end

function ItemUpgradeTipDataProviderMixin:GetCount()
    return #self.cachedResults
end

function ItemUpgradeTipDataProviderMixin:SetOnEntryProcessedCallback(onEntryProcessedCallback)
    self.onEntryProcessed = onEntryProcessedCallback
end

function ItemUpgradeTipDataProviderMixin:SetOnUpdateCallback(onUpdateCallback)
    self.onUpdate = onUpdateCallback
end

function ItemUpgradeTipDataProviderMixin:NotifyCacheUsed()
    self.cacheUsedCount = self.cacheUsedCount + 1
end

function ItemUpgradeTipDataProviderMixin:SetDirty()
    self.isDirty = true
end

function ItemUpgradeTipDataProviderMixin:SetOnPreserveScrollCallback(onPreserveScrollCallback)
    self.onPreserveScroll = onPreserveScrollCallback
end

function ItemUpgradeTipDataProviderMixin:SetOnResetScrollCallback(onResetScrollCallback)
    self.onResetScroll = onResetScrollCallback
end

function ItemUpgradeTipDataProviderMixin:AppendEntries(entries)
    for _, entry in ipairs(entries) do
        table.insert(self.entriesToProcess, entry)
    end
end

function ItemUpgradeTipDataProviderMixin:CheckForEntriesToProcess()
    if #self.entriesToProcess == 0 then
        if self.isDirty then
            self.cachedResults = self.results
            self.onUpdate(self.results)
            self.isDirty = false
        end
        return
    end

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

            self.onEntryProcessed(entry)
        end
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

end

function ItemUpgradeTipDataProviderMixin:UniqueKey(entry)
    return tostring(entry)
end