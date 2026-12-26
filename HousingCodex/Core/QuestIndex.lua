local _, addon = ...

local ZONE_TO_EXPANSION = addon.ZONE_TO_EXPANSION
local EMPTY = {}

local EXPANSION_ORDER = addon.CONSTANTS.EXPANSION_ORDER

addon.questIndex = {}
addon.questSortedRecords = {}
addon.questHierarchy = {}
addon.questTitleCache = {}
addon.questIndexBuilt = false
addon.pendingQuestLoads = {}
addon.questAllZones = {}

local function ParseQuestID(sourceText)
    if not sourceText or sourceText == "" then return nil end

    if LinkUtil and LinkUtil.ExtractLink then
        local linkType, linkOptions = LinkUtil.ExtractLink(sourceText)
        if linkType == "quest" and linkOptions then
            local linkID = linkOptions:match("^(%d+)")
            if linkID then
                return tonumber(linkID)
            end
        end
    end

    local questID = sourceText:match("|Hquest:(%d+)[:|]")
    if questID then
        return tonumber(questID)
    end

    questID = sourceText:match("Quest:%s*(%d+)")
    if questID then
        return tonumber(questID)
    end

    return nil
end

local indexedFaction

local function GetQuestFaction()
    local faction = UnitFactionGroup("player")
    if type(issecretvalue) == "function" and issecretvalue(faction) then return nil end
    if faction == "Alliance" or faction == "Horde" then return faction end
end

local function ResolveQuestKey(entry)
    if entry.questIdsByFaction then
        return entry.questIdsByFaction[indexedFaction] or entry.questName
    end
    return entry.questId
        or (entry.questName and addon.QuestIdOverrides and addon.QuestIdOverrides[entry.questName])
        or entry.questName
end

local function GetFirstQuest(entry)
    for _, other in ipairs(entry.otherQuests or EMPTY) do
        if other.faction and other.faction == indexedFaction then return other end
    end
    return entry
end

function addon:GetQuestKeyForRecord(recordID, currentKey)
    local current = self.questIndex[currentKey]
    if current and current[recordID] then return currentKey end
    local entry = self.DecorToQuestLookup and self.DecorToQuestLookup[recordID]
    return entry and ResolveQuestKey(GetFirstQuest(entry))
end

local function RequestQuestTitle(questID)
    if not questID or addon.questTitleCache[questID] or addon.pendingQuestLoads[questID] then
        return
    end
    if C_QuestLog and C_QuestLog.RequestLoadQuestByID then
        addon.pendingQuestLoads[questID] = true
        C_QuestLog.RequestLoadQuestByID(questID)
    end
end

function addon:BuildQuestIndex()
    if not self.dataLoaded then
        self:Debug("Cannot build quest index: data not loaded")
        return
    end

    self.buildingQuestIndex = true
    indexedFaction = GetQuestFaction()

    local startTime = debugprofilestop()

    wipe(self.questIndex)
    wipe(self.questSortedRecords)
    wipe(self.questAllZones)
    wipe(self.questTitleCache)
    self.questTitleFallback = {}
    wipe(self.pendingQuestLoads)

    local questCount = 0
    local scrapedCount = 0

    local function IndexQuest(recordID, questData)
        local questKey = ResolveQuestKey(questData)
        if not questKey then return end
        if not self.questIndex[questKey] then
            self.questIndex[questKey] = {}
            questCount = questCount + 1
        end
        self.questIndex[questKey][recordID] = true

        if questData.questName then
            if type(questKey) == "number" then
                self.questTitleFallback[questKey] = questData.questName
            else
                self.questTitleCache[questKey] = questData.questName
            end
        end

        if type(questKey) == "number" then
            RequestQuestTitle(questKey)
        end

        scrapedCount = scrapedCount + 1
    end

    if self.DecorToQuestLookup then
        for recordID, questData in pairs(self.DecorToQuestLookup) do
            if self:ResolveRecord(recordID) then
                IndexQuest(recordID, GetFirstQuest(questData))
                for _, other in ipairs(questData.otherQuests or EMPTY) do
                    if not other.faction then IndexQuest(recordID, other) end
                end
            end
        end
    end

    if self.QuestSourceData then
        for zoneName, quests in pairs(self.QuestSourceData) do
            local expansionKey = ZONE_TO_EXPANSION[zoneName] or "QUESTS_UNKNOWN_EXPANSION"
            for _, questInfo in ipairs(quests) do
                local questKey = ResolveQuestKey(questInfo)
                if questKey and self.questIndex[questKey] then
                    local zoneEntry = { zoneName = zoneName, expansionKey = expansionKey }

                    local allZones = self.questAllZones[questKey]
                    if not allZones then
                        allZones = {}
                        self.questAllZones[questKey] = allZones
                    end
                    table.insert(allZones, zoneEntry)
                end
            end
        end
    end

    local indexedRecords = {}
    for _, records in pairs(self.questIndex) do
        for recordID in pairs(records) do
            indexedRecords[recordID] = true
        end
    end

    local parsedCount = 0
    for recordID, record in pairs(self.decorRecords) do
        if not indexedRecords[recordID] and record.sourceText and record.sourceText ~= "" then
            local questID = ParseQuestID(record.sourceText)
            if questID then
                if not self.questIndex[questID] then
                    self.questIndex[questID] = {}
                    questCount = questCount + 1
                    RequestQuestTitle(questID)
                    parsedCount = parsedCount + 1
                end
                self.questIndex[questID][recordID] = true
            end
        end
    end

    for questKey, records in pairs(self.questIndex) do
        local sorted = {}
        for recordID in pairs(records) do
            sorted[#sorted + 1] = recordID
        end
        table.sort(sorted)
        self.questSortedRecords[questKey] = sorted
    end

    self.buildingQuestIndex = false

    self:ResetZoneIndex()

    local elapsedMs = math.floor(debugprofilestop() - startTime)
    self:Debug(string.format("Built quest index: %d quests (%d scraped, %d parsed) in %d ms",
        questCount, scrapedCount, parsedCount, elapsedMs))
end

function addon:BuildQuestHierarchy()
    local startTime = debugprofilestop()

    wipe(self.questHierarchy)

    local function InsertIntoHierarchy(questKey, zoneName, expansionKey)
        if not self.questHierarchy[expansionKey] then
            self.questHierarchy[expansionKey] = {
                order = EXPANSION_ORDER[expansionKey] or 0,
                zones = {},
            }
        end
        if not self.questHierarchy[expansionKey].zones[zoneName] then
            self.questHierarchy[expansionKey].zones[zoneName] = {}
        end
        table.insert(self.questHierarchy[expansionKey].zones[zoneName], questKey)
    end

    for questKey in pairs(self.questIndex) do
        local zones = self.questAllZones[questKey]
        if zones then
            for _, zoneEntry in ipairs(zones) do
                InsertIntoHierarchy(questKey, zoneEntry.zoneName, zoneEntry.expansionKey)
            end
        else
            InsertIntoHierarchy(questKey, addon.L["QUESTS_UNKNOWN_ZONE"], "QUESTS_UNKNOWN_EXPANSION")
        end
    end

    local function GetQuestLevel(questKey)
        if type(questKey) ~= "number" then return 0 end
        if not C_QuestLog or not C_QuestLog.GetQuestDifficultyLevel then return 0 end
        return C_QuestLog.GetQuestDifficultyLevel(questKey) or 0
    end

    local function GetTitle(questKey) return addon:GetQuestTitle(questKey) end
    for _, expData in pairs(self.questHierarchy) do
        for _, quests in pairs(expData.zones) do
            local levels = {}
            for _, questKey in ipairs(quests) do levels[questKey] = GetQuestLevel(questKey) end
            local titleKeys = addon:GetNameSortKeys(quests, GetTitle)
            table.sort(quests, function(a, b)
                if levels[a] ~= levels[b] then return levels[a] < levels[b] end
                if titleKeys[a] ~= titleKeys[b] then return titleKeys[a] < titleKeys[b] end
                return tostring(a) < tostring(b)
            end)
        end
    end

    self.questIndexBuilt = true
    self:InvalidateProgressCache()

    local elapsedMs = math.floor(debugprofilestop() - startTime)
    self:Debug(string.format("Built quest hierarchy in %d ms", elapsedMs))
end

local function RefreshFactionQuests()
    if not addon.dataLoaded or not addon.questIndexBuilt or addon.buildingQuestIndex then return end
    local faction = GetQuestFaction()
    if not faction or faction == indexedFaction then return end
    addon:BuildQuestIndex()
    addon:BuildQuestHierarchy()
    addon:FireEvent(addon.Events.QUEST_FACTION_CHANGED)
end

addon:RegisterWoWEvent("NEUTRAL_FACTION_SELECT_RESULT", function(success)
    if success then RefreshFactionQuests() end
end)
addon:RegisterWoWEvent("PLAYER_ENTERING_WORLD", RefreshFactionQuests)

function addon:GetSortedExpansions()
    local expansions = {}
    for expansionKey in pairs(self.questHierarchy) do
        table.insert(expansions, expansionKey)
    end

    table.sort(expansions, function(a, b)
        local orderA = EXPANSION_ORDER[a] or 0
        local orderB = EXPANSION_ORDER[b] or 0
        return orderA > orderB
    end)

    return expansions
end

function addon:GetSortedZones(expansionKey)
    local expData = self.questHierarchy[expansionKey]
    if not expData then return {} end

    local zones = {}
    for zoneName in pairs(expData.zones) do
        table.insert(zones, zoneName)
    end

    self:SortByName(zones,
        function(zoneName) return self:GetLocalizedZoneName(zoneName) end,
        function(zoneName) return zoneName end)
    return zones
end

function addon:GetQuestsForZone(expansionKey, zoneName)
    local expData = self.questHierarchy[expansionKey]
    if not expData or not expData.zones[zoneName] then return {} end
    return expData.zones[zoneName]
end

function addon:GetRecordsForQuest(questKey)
    return self.questSortedRecords[questKey] or EMPTY
end

function addon:GetQuestCollectionProgress(questKey)
    local records = self.questIndex[questKey]
    if not records then return 0, 0 end
    return self:CountOwnedInRecordSet(records)
end

local function CountOwnedInQuests(questKeys, seen)
    local owned, total = 0, 0
    for _, questKey in ipairs(questKeys) do
        local qOwned, qTotal = addon:CountOwnedInRecordSet(addon.questIndex[questKey] or EMPTY, seen)
        owned = owned + qOwned
        total = total + qTotal
    end
    return owned, total
end

function addon:GetZoneCollectionProgress(expansionKey, zoneName)
    return CountOwnedInQuests(self:GetQuestsForZone(expansionKey, zoneName), {})
end

function addon:GetExpansionCollectionProgress(expansionKey)
    local expData = self.questHierarchy[expansionKey]
    if not expData then return 0, 0 end

    local owned, total = 0, 0
    local seen = {}
    for _, questKeys in pairs(expData.zones) do
        local zoneOwned, zoneTotal = CountOwnedInQuests(questKeys, seen)
        owned = owned + zoneOwned
        total = total + zoneTotal
    end

    return owned, total
end

function addon:GetQuestUniqueCollectionProgress()
    return self:CountOwnedInRecordIndex(self.questIndex)
end

function addon:GetQuestTitle(questKey)
    if not questKey then return nil end

    local cached = self.questTitleCache[questKey]
    if cached then return cached end

    if type(questKey) == "string" then
        local title = self.questTitleLocale[questKey] or questKey
        self.questTitleCache[questKey] = title
        return title
    end

    if C_QuestLog and C_QuestLog.GetTitleForQuestID then
        local title = C_QuestLog.GetTitleForQuestID(questKey)
        if title and title ~= "" then
            self.questTitleCache[questKey] = title
            return title
        end
    end

    local fallback = self.questTitleFallback and self.questTitleFallback[questKey]
    if fallback then return fallback end

    return string.format(self.L["QUESTS_UNKNOWN_QUEST"], questKey)
end

function addon:GetQuestCount()
    local count = 0
    for _ in pairs(self.questIndex) do count = count + 1 end
    return count
end

addon:RegisterWoWEvent("QUEST_DATA_LOAD_RESULT", function(questID, success)
    if not addon.pendingQuestLoads[questID] then return end
    addon.pendingQuestLoads[questID] = nil

    if success and C_QuestLog and C_QuestLog.GetTitleForQuestID then
        local title = C_QuestLog.GetTitleForQuestID(questID)
        if title and title ~= "" then
            addon.questTitleCache[questID] = title
        end
    end

    if not next(addon.pendingQuestLoads) and addon.questIndexBuilt and not addon.buildingQuestIndex then
        addon:BuildQuestHierarchy()
        addon:FireEvent("QUEST_ALL_TITLES_LOADED")
    end
end)
