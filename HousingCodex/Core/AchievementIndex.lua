





local _, addon = ...
local PVP_ACHIEVEMENT_CATEGORY_ID = addon.CONSTANTS.PVP_ACHIEVEMENT_CATEGORY_ID



local CATEGORY_ORDER = {
    [92] = 1,      
    [96] = 2,      
    [97] = 3,      
    [PVP_ACHIEVEMENT_CATEGORY_ID] = 4, 
    [168] = 5,     
    [169] = 6,     
    [201] = 7,     
    [155] = 8,     
    [15117] = 9,   
    [15246] = 10,  
    [15522] = 11,  
    [81] = 12,     
}

local EMPTY = {}  


addon.achievementIndex = {}           
addon.achievementSortedRecords = {}   
addon.achievementHierarchy = {}       
addon.achievementCompletionCache = {} 
addon.achievementIndexBuilt = false
addon.achievementHierarchyBuilt = false


function addon:BuildAchievementIndex()
    if self.achievementIndexBuilt then return end
    if not self.dataLoaded then
        self:Debug("Cannot build achievement index: data not loaded")
        return
    end

    local startTime = debugprofilestop()

    
    wipe(self.achievementIndex)
    wipe(self.achievementSortedRecords)
    wipe(self.achievementCompletionCache)
    self.DecorToAchievementLookup = {}
    self.DecorVendorGateRewards = {}

    local achievementCount = 0
    local decorCount = 0

    
    if self.AchievementSourceData then
        for achievementId, achievementData in pairs(self.AchievementSourceData) do
            local validDecors = {}

            
            if achievementData.decorIds then
                for _, decorId in ipairs(achievementData.decorIds) do
                    if self:ResolveRecord(decorId) then
                        validDecors[decorId] = true
                        decorCount = decorCount + 1
                    end
                    
                    
                    
                    
                    if achievementData.isVendorGate then
                        self.DecorToAchievementLookup[decorId] = achievementId
                    end
                end
            end
            
            if achievementData.isVendorGate and achievementData.rewardDecorIds then
                for _, decorId in ipairs(achievementData.rewardDecorIds) do
                    self.DecorVendorGateRewards[decorId] = true
                end
            end

            
            if next(validDecors) then
                self.achievementIndex[achievementId] = validDecors
                achievementCount = achievementCount + 1
            end
        end
    end

    
    for achievementId, records in pairs(self.achievementIndex) do
        local sorted = {}
        for recordID in pairs(records) do
            sorted[#sorted + 1] = recordID
        end
        table.sort(sorted)
        self.achievementSortedRecords[achievementId] = sorted
    end

    self.achievementIndexBuilt = true

    local elapsedMs = math.floor(debugprofilestop() - startTime)
    self:Debug(string.format("Built achievement index: %d achievements, %d decors in %d ms",
        achievementCount, decorCount, elapsedMs))
end



function addon:GetWoWAchievementCategory(achievementId)
    if not achievementId
        or type(GetAchievementCategory) ~= "function"
        or type(GetCategoryInfo) ~= "function"
    then
        return nil
    end

    local ok, categoryId = pcall(GetAchievementCategory, achievementId)
    if not ok or type(categoryId) ~= "number" then return nil end

    
    
    local visited = {}
    while categoryId and not visited[categoryId] do
        visited[categoryId] = true
        local infoOK, _, parentCategoryId = pcall(GetCategoryInfo, categoryId)
        if not infoOK or type(parentCategoryId) ~= "number" then return nil end
        if parentCategoryId == -1 then return categoryId end
        categoryId = parentCategoryId
    end

    return nil
end


function addon:GetCategoryName(categoryId)
    if not categoryId or type(GetCategoryInfo) ~= "function" then return nil end
    local ok, name = pcall(GetCategoryInfo, categoryId)
    return ok and name or nil
end


function addon:BuildAchievementHierarchy()
    if self.achievementHierarchyBuilt then return end
    if not self.achievementIndexBuilt then
        self:BuildAchievementIndex()
    end
    if not self.achievementIndexBuilt then return end

    local startTime = debugprofilestop()

    
    wipe(self.achievementHierarchy)

    
    for achievementId in pairs(self.achievementIndex) do
        local categoryId = self:GetWoWAchievementCategory(achievementId)

        if categoryId then
            if not self.achievementHierarchy[categoryId] then
                self.achievementHierarchy[categoryId] = {}
            end

            table.insert(self.achievementHierarchy[categoryId], achievementId)
        end
    end

    
    local nameCache = {}
    for _, achievements in pairs(self.achievementHierarchy) do
        for _, achievementId in ipairs(achievements) do
            nameCache[achievementId] = self:GetAchievementName(achievementId) or ""
        end
    end

    
    for _, achievements in pairs(self.achievementHierarchy) do
        table.sort(achievements, function(a, b)
            return nameCache[a] < nameCache[b]
        end)
    end

    self.achievementHierarchyBuilt = true
    self:InvalidateProgressCache()

    local elapsedMs = math.floor(debugprofilestop() - startTime)
    self:Debug(string.format("Built achievement hierarchy in %d ms", elapsedMs))
end


function addon:GetSortedAchievementCategories()
    local categoryIds = {}
    for categoryId in pairs(self.achievementHierarchy) do
        table.insert(categoryIds, categoryId)
    end

    table.sort(categoryIds, function(a, b)
        local orderA = CATEGORY_ORDER[a] or 999
        local orderB = CATEGORY_ORDER[b] or 999
        if orderA == orderB then
            return a < b
        end
        return orderA < orderB
    end)

    return categoryIds
end


function addon:GetAchievementsForCategory(categoryId)
    return self.achievementHierarchy[categoryId] or {}
end


function addon:GetRecordsForAchievement(achievementId)
    return self.achievementSortedRecords[achievementId] or EMPTY
end


function addon:GetAchievementName(achievementId)
    
    if type(GetAchievementInfo) == "function" then
        local ok, _, name = pcall(GetAchievementInfo, achievementId)
        if ok and name then return name end
    end

    
    local achievementData = self.AchievementSourceData and self.AchievementSourceData[achievementId]
    if achievementData and achievementData.achievementName then
        return achievementData.achievementName
    end

    return string.format(self.L["ACHIEVEMENTS_UNKNOWN"], achievementId)
end



function addon:ToggleAchievementTracking(achievementId)
    local trackingType = self.CONSTANTS.TRACKING_TYPE_ACHIEVEMENT
    if not achievementId or not C_ContentTracking or not trackingType then return end
    if C_ContentTracking.IsTracking and C_ContentTracking.IsTracking(trackingType, achievementId) then
        if not C_ContentTracking.StopTracking or not self.CONSTANTS.TRACKING_STOP_MANUAL then return end
        C_ContentTracking.StopTracking(trackingType, achievementId, self.CONSTANTS.TRACKING_STOP_MANUAL)
        self:Print(self.L["ACHIEVEMENTS_TRACKING_STOPPED"])
    elseif C_ContentTracking.StartTracking then
        
        if type(GetAchievementInfo) == "function" and type(ERR_ACHIEVEMENT_WATCH_COMPLETED) == "string" then
            local ok, _, _, _, completed, _, _, _, _, _, _, _, isGuild, wasEarnedByMe = pcall(GetAchievementInfo, achievementId)
            if ok and ((completed and isGuild) or wasEarnedByMe) then
                self:Print(ERR_ACHIEVEMENT_WATCH_COMPLETED)
                return
            end
        end
        local err = C_ContentTracking.StartTracking(trackingType, achievementId)
        self:PrintTrackingResult(err, "ACHIEVEMENTS_TRACKING_STARTED_ACHIEVEMENT", "ACHIEVEMENTS_TRACKING_FAILED", "ACHIEVEMENTS_TRACKING_MAX_REACHED", "ACHIEVEMENTS_TRACKING_ALREADY")
    end
end



function addon:IsAchievementCompleted(achievementId)
    if not achievementId then return nil end

    
    local cached = self.achievementCompletionCache[achievementId]
    if cached ~= nil then return cached end

    
    if not C_AchievementInfo
        or not C_AchievementInfo.IsValidAchievement
        or not C_AchievementInfo.IsValidAchievement(achievementId)
    then
        return nil  
    end

    
    if type(GetAchievementInfo) ~= "function" then return nil end
    local ok, _, _, _, completed = pcall(GetAchievementInfo, achievementId)
    if not ok or completed == nil then return nil end 

    local isComplete = completed == true

    self.achievementCompletionCache[achievementId] = isComplete
    return isComplete
end


function addon:GetAchievementCollectionProgress(achievementId)
    local records = self.achievementIndex[achievementId]
    if not records then return 0, 0 end
    return self:CountOwnedInRecordSet(records)
end

function addon:GetAchievementUniqueCollectionProgress()
    return self:CountOwnedInRecordIndex(self.achievementIndex)
end


function addon:GetCategoryCollectionProgress(categoryId)
    local achievements = self:GetAchievementsForCategory(categoryId)
    local owned, total = 0, 0

    for _, achievementId in ipairs(achievements) do
        local aOwned, aTotal = self:GetAchievementCollectionProgress(achievementId)
        owned = owned + aOwned
        total = total + aTotal
    end

    return owned, total
end

function addon:GetAchievementCount()
    local count = 0
    for _ in pairs(self.achievementIndex) do count = count + 1 end
    return count
end


addon:RegisterWoWEvent("ACHIEVEMENT_EARNED", function(achievementID, alreadyEarned)
    if addon.achievementIndex[achievementID] then
        
        addon.achievementCompletionCache[achievementID] = true

        
        addon:FireEvent("ACHIEVEMENT_COMPLETION_CHANGED", achievementID, true)
    end
end)
