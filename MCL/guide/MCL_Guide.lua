










MCL_GUIDE = MCL_GUIDE or {}
local Guide = MCL_GUIDE
local _, MCLcore = ...
local L = MCLcore.L or {}

Guide.ready         = false
Guide.mountLookup   = {}    
Guide.zoneMounts    = {}    
Guide.spellToMount  = {}    
Guide.mountToSpell  = {}    
Guide.collectedNames = {}   
Guide.unobtainableSpells = {}  
Guide.mapAliases    = {}    


MCL_GUIDE_SETTINGS = MCL_GUIDE_SETTINGS or {}

local DEFAULT_SETTINGS = {
    showZonePanel      = false,
    showMapPins        = false,--lnui
    showRarePins       = false,--lnui
    showGuideStar      = true,
    showStepMarkers    = true,
    routeAutoAdvance   = true,
    showRoutePath      = true,
    showMinimapRoute   = true,
    guideWindowWidth   = nil,
    guideWindowScale   = 1.0,
    rareMountAlerts    = false,--lnui
    rareAlertAnchor    = nil,
    rareAlertScale     = 0.7,
    rareAlertSound     = false,--lnui      -- play a cue when a mount rare shows up
    rareClearWaypoint  = true,
    showLegendTab      = false,--lnui      -- show the "MCL Mounts" legend tab on the world map
    showRepInTooltip   = true,
    hideCollected      = true,
    mapPinScale        = 1.0,
    showChildMapPins   = false,
    zonePanelFlyout    = "DOWN",
    zonePanelAnchor    = nil,
    debugShowAll       = false,
    debugShowSpent     = false,
    stepTrackerAnchor  = nil,
}

local function ApplyDefaults()
    for k, v in pairs(DEFAULT_SETTINGS) do
        if MCL_GUIDE_SETTINGS[k] == nil then
            MCL_GUIDE_SETTINGS[k] = v
        end
    end
end


local function BuildSpellMountMap()
    local ids = C_MountJournal.GetMountIDs()
    if not ids then return end
    for _, mid in ipairs(ids) do
        local name, spellID, _, _, _, _, _, _, _, _, isCollected = C_MountJournal.GetMountInfoByID(mid)
        if spellID then
            Guide.mountToSpell[mid] = spellID
            
            
            local existing = Guide.spellToMount[spellID]
            if not existing then
                Guide.spellToMount[spellID] = mid
            elseif isCollected then
                Guide.spellToMount[spellID] = mid
            end
            
            
            if isCollected and name then
                Guide.collectedNames[name:lower()] = true
            end
        end
    end
end





local function BuildUnobtainableSet()
    Guide.unobtainableSpells = {}
    if not MCLcore or not MCLcore.mountList or not MCLcore.mountList[17] then return end
    local unobt = MCLcore.mountList[17]
    if not unobt.categories then return end
    for _, catData in pairs(unobt.categories) do
        if catData.mounts then
            for _, rawId in ipairs(catData.mounts) do
                local spellId = nil
                if type(rawId) == "string" and rawId:sub(1, 1) == "m" then
                    
                    local mountID = tonumber(rawId:sub(2))
                    if mountID then
                        spellId = Guide.mountToSpell[mountID]
                    end
                elseif type(rawId) == "number" then
                    
                    if Guide.spellToMount[rawId] then
                        spellId = rawId
                    else
                        
                        local sid = Guide.mountToSpell[rawId]
                        if sid then
                            spellId = sid
                        else
                            
                            local ok, mid = pcall(C_MountJournal.GetMountFromItem, rawId)
                            if ok and mid and mid ~= 0 then
                                spellId = Guide.mountToSpell[mid]
                            end
                            
                            if not spellId and C_MountJournal.GetMountFromSpell then
                                ok, mid = pcall(C_MountJournal.GetMountFromSpell, rawId)
                                if ok and mid and mid ~= 0 then
                                    spellId = Guide.mountToSpell[mid]
                                end
                            end
                        end
                    end
                end
                if spellId then
                    Guide.unobtainableSpells[spellId] = true
                end
            end
        end
    end
end






local function BuildMapAliases()
    Guide.mapAliases = {}
    if not MCL_GUIDE_DATA or not MCL_GUIDE_DATA.mapEquivalents then return end
    for _, group in ipairs(MCL_GUIDE_DATA.mapEquivalents) do
        for _, mid in ipairs(group) do
            local aliases = Guide.mapAliases[mid]
            if not aliases then
                aliases = {}
                Guide.mapAliases[mid] = aliases
            end
            for _, other in ipairs(group) do
                if other ~= mid then
                    table.insert(aliases, other)
                end
            end
        end
    end
end


function Guide:GetMapAliases(mapID)
    return (mapID and self.mapAliases[mapID]) or {}
end


local function BuildMountLookup()
    if not MCL_GUIDE_DATA or not MCL_GUIDE_DATA.mounts then return end

    for spellId, data in pairs(MCL_GUIDE_DATA.mounts) do
        local record = {}
        
        for k, v in pairs(data) do
            record[k] = v
        end
        record.spellId = spellId
        record.mountID = Guide.spellToMount[spellId]

        
        if record.mountID then
            local name, _, icon, _, _, _, _, _, _, _, isCollected = C_MountJournal.GetMountInfoByID(record.mountID)
            record.mountName  = name
            record.icon       = icon
            record.isCollected = isCollected
        end

        
        if MCL_GUIDE_REP_DATA and MCL_GUIDE_REP_DATA[spellId] then
            local repRaw = MCL_GUIDE_REP_DATA[spellId]
            record.rep = type(repRaw) == "table" and repRaw[1] or repRaw
            
            local fid = record.rep.factionId
            if fid and MCL_GUIDE_REP_VENDORS and MCL_GUIDE_REP_VENDORS[fid] then
                record.vendorInfo = MCL_GUIDE_REP_VENDORS[fid]
                
                local vi = record.vendorInfo
                if vi.m and vi.x and vi.y then
                    if not record.coords then record.coords = {} end
                    
                    local hasVendorCoord = false
                    for _, wp in ipairs(record.coords) do
                        if wp.m == vi.m and wp.n == vi.npc then
                            hasVendorCoord = true
                            break
                        end
                    end
                    if not hasVendorCoord then
                        table.insert(record.coords, { m = vi.m, x = vi.x, y = vi.y, n = vi.npc })
                    end
                end
            end
        end

        
        if not record.vendorInfo and record.mountID and MCL_GUIDE_VENDOR_DATA then
            local vdRaw = MCL_GUIDE_VENDOR_DATA[record.mountID]
            local vd = vdRaw and (type(vdRaw) == "table" and vdRaw[1] or vdRaw) or nil
            if vd then
                record.vendorInfo = vd
                
                if vd.m and vd.x and vd.y then
                    if not record.coords then record.coords = {} end
                    local hasVendorCoord = false
                    for _, wp in ipairs(record.coords) do
                        if wp.m == vd.m and wp.n == vd.npc then
                            hasVendorCoord = true
                            break
                        end
                    end
                    if not hasVendorCoord then
                        table.insert(record.coords, { m = vd.m, x = vd.x, y = vd.y, n = vd.npc })
                    end
                end
            end
        end

        
        if MCL_GUIDE_ACHIEVEMENT_DATA and MCL_GUIDE_ACHIEVEMENT_DATA.bySpell then
            local achId = MCL_GUIDE_ACHIEVEMENT_DATA.bySpell[spellId]
            if achId then
                
                record.achievementId = type(achId) == "table" and achId[1] or achId
            end
        end
        
        if not record.achievementId and record.itemId and MCL_GUIDE_ACHIEVEMENT_DATA and MCL_GUIDE_ACHIEVEMENT_DATA.byItem then
            local achId = MCL_GUIDE_ACHIEVEMENT_DATA.byItem[record.itemId]
            if achId then
                record.achievementId = achId
            end
        end

        
        if Guide.unobtainableSpells[spellId] then
            record.isUnobtainable = true
        end

        Guide.mountLookup[spellId] = record

        
        
        
        
        if record.coords and not record.isUnobtainable then
            for _, wp in ipairs(record.coords) do
                if wp.m and wp.x and wp.y then
                    if not Guide.zoneMounts[wp.m] then
                        Guide.zoneMounts[wp.m] = {}
                    end
                    local found = false
                    for _, sid in ipairs(Guide.zoneMounts[wp.m]) do
                        if sid == spellId then found = true; break end
                    end
                    if not found then
                        table.insert(Guide.zoneMounts[wp.m], spellId)
                    end
                end
            end
        end
    end

    
    if MCL_GUIDE_DATA.zones then
        for mapID, spells in pairs(MCL_GUIDE_DATA.zones) do
            if not Guide.zoneMounts[mapID] then
                Guide.zoneMounts[mapID] = {}
            end
            for _, sid in ipairs(spells) do
                if not Guide.unobtainableSpells[sid] then
                    local found = false
                    for _, existing in ipairs(Guide.zoneMounts[mapID]) do
                        if existing == sid then found = true; break end
                    end
                    if not found then
                        table.insert(Guide.zoneMounts[mapID], sid)
                    end
                end
            end
        end
    end

    
    
    
    
    if MCL_GUIDE_REP_DATA and MCL_GUIDE_REP_VENDORS then
        for spellId, repRaw in pairs(MCL_GUIDE_REP_DATA) do
            local repInfo = type(repRaw) == "table" and repRaw[1] or repRaw
            local fid = repInfo.factionId
            local vendor = fid and MCL_GUIDE_REP_VENDORS[fid]
            if not vendor then
                
            else
                local vendorMapID = vendor.m

                
                if not Guide.mountLookup[spellId] then
                    
                    local mountID = Guide.spellToMount[spellId]
                    if mountID then
                        local name, _, icon, _, _, _, _, _, _, _, isCollected = C_MountJournal.GetMountInfoByID(mountID)
                        local record = {
                            spellId     = spellId,
                            mountID     = mountID,
                            mountName   = name,
                            name        = name or ("Mount " .. spellId),
                            icon        = icon,
                            isCollected = isCollected,
                            method      = "VENDOR",
                            cat         = "REP",
                            rep         = repInfo,
                            vendorInfo  = vendor,
                            coords      = {
                                { m = vendorMapID, x = vendor.x, y = vendor.y, n = vendor.npc },
                            },
                        }

                        
                        if MCL_GUIDE_ACHIEVEMENT_DATA and MCL_GUIDE_ACHIEVEMENT_DATA.bySpell then
                            local achId = MCL_GUIDE_ACHIEVEMENT_DATA.bySpell[spellId]
                            if achId then
                                record.achievementId = type(achId) == "table" and achId[1] or achId
                            end
                        end

                        Guide.mountLookup[spellId] = record
                    end
                end

                
                
                local rec = Guide.mountLookup[spellId]
                if rec and vendorMapID and not Guide.unobtainableSpells[spellId] then
                    if not Guide.zoneMounts[vendorMapID] then
                        Guide.zoneMounts[vendorMapID] = {}
                    end
                    
                    local found = false
                    for _, sid in ipairs(Guide.zoneMounts[vendorMapID]) do
                        if sid == spellId then found = true; break end
                    end
                    if not found then
                        table.insert(Guide.zoneMounts[vendorMapID], spellId)
                    end
                end
            end
        end
    end

    
    
    if MCL_GUIDE_QUEST_DATA then
        for mountID, questEntry in pairs(MCL_GUIDE_QUEST_DATA) do
            local spellId = Guide.mountToSpell[mountID]
            if spellId then
                local rec = Guide.mountLookup[spellId]
                if rec then
                    
                    rec.questInfo = questEntry
                    
                    if questEntry.m and questEntry.x and questEntry.y then
                        if not rec.coords then rec.coords = {} end
                        local hasQuestCoord = false
                        for _, wp in ipairs(rec.coords) do
                            if wp.m == questEntry.m and wp.n == questEntry.npc then
                                hasQuestCoord = true
                                break
                            end
                        end
                        if not hasQuestCoord then
                            table.insert(rec.coords, { m = questEntry.m, x = questEntry.x, y = questEntry.y, n = questEntry.npc })
                        end
                    end
                else
                    
                    local name, _, icon, _, _, _, _, _, _, _, isCollected = C_MountJournal.GetMountInfoByID(mountID)
                    if name then
                        local newRec = {
                            spellId     = spellId,
                            mountID     = mountID,
                            mountName   = name,
                            name        = name,
                            icon        = icon,
                            isCollected = isCollected,
                            method      = "QUEST",
                            cat         = "QUEST",
                            questInfo   = questEntry,
                        }
                        if questEntry.m and questEntry.x and questEntry.y then
                            newRec.coords = {
                                { m = questEntry.m, x = questEntry.x, y = questEntry.y, n = questEntry.npc },
                            }
                        end

                        
                        if MCL_GUIDE_ACHIEVEMENT_DATA and MCL_GUIDE_ACHIEVEMENT_DATA.bySpell then
                            local achId = MCL_GUIDE_ACHIEVEMENT_DATA.bySpell[spellId]
                            if achId then
                                newRec.achievementId = type(achId) == "table" and achId[1] or achId
                            end
                        end

                        Guide.mountLookup[spellId] = newRec
                    end
                end

                
                if questEntry.m and not Guide.unobtainableSpells[spellId] then
                    local qMapID = questEntry.m
                    if not Guide.zoneMounts[qMapID] then
                        Guide.zoneMounts[qMapID] = {}
                    end
                    local found = false
                    for _, sid in ipairs(Guide.zoneMounts[qMapID]) do
                        if sid == spellId then found = true; break end
                    end
                    if not found then
                        table.insert(Guide.zoneMounts[qMapID], spellId)
                    end
                end
            end
        end
    end

    
    
    
    
    if MCL_GUIDE_VENDOR_DATA then
        for mountID, vendorRaw in pairs(MCL_GUIDE_VENDOR_DATA) do
            
            local vendorList
            if vendorRaw[1] and type(vendorRaw[1]) == "table" then
                vendorList = vendorRaw  
            elseif vendorRaw.npc then
                vendorList = { vendorRaw }  
            else
                vendorList = {}
            end

            local spellId = Guide.mountToSpell[mountID]
            if spellId then
                
                
                local canonicalMountID = Guide.spellToMount[spellId] or mountID
                if not Guide.mountLookup[spellId] then
                    
                    local name, _, icon, _, _, _, _, _, _, _, isCollected = C_MountJournal.GetMountInfoByID(canonicalMountID)
                    if name then
                        local record = {
                            spellId     = spellId,
                            mountID     = canonicalMountID,
                            mountName   = name,
                            name        = name,
                            icon        = icon,
                            isCollected = isCollected,
                            method      = "VENDOR",
                            cat         = "VENDOR",
                            vendorInfo  = vendorList,
                        }
                        
                        local coords = {}
                        for _, ve in ipairs(vendorList) do
                            if ve.m and ve.x and ve.y then
                                coords[#coords + 1] = { m = ve.m, x = ve.x, y = ve.y, n = ve.npc }
                            end
                        end
                        if #coords > 0 then
                            record.coords = coords
                        end

                        
                        if MCL_GUIDE_ACHIEVEMENT_DATA and MCL_GUIDE_ACHIEVEMENT_DATA.bySpell then
                            local achId = MCL_GUIDE_ACHIEVEMENT_DATA.bySpell[spellId]
                            if achId then
                                record.achievementId = type(achId) == "table" and achId[1] or achId
                            end
                        end

                        Guide.mountLookup[spellId] = record
                    end
                else
                    
                    
                    local rec = Guide.mountLookup[spellId]
                    for _, ve in ipairs(vendorList) do
                        if ve.m and ve.x and ve.y then
                            if not rec.coords then rec.coords = {} end
                            local hasCoord = false
                            for _, wp in ipairs(rec.coords) do
                                if wp.m == ve.m and wp.n == ve.npc then
                                    hasCoord = true
                                    break
                                end
                            end
                            if not hasCoord then
                                table.insert(rec.coords, { m = ve.m, x = ve.x, y = ve.y, n = ve.npc })
                            end
                        end
                    end
                end
            end

            
            if spellId and Guide.mountLookup[spellId] and not Guide.unobtainableSpells[spellId] then
                for _, ve in ipairs(vendorList) do
                    local vendorMapID = ve.m
                    if vendorMapID then
                        if not Guide.zoneMounts[vendorMapID] then
                            Guide.zoneMounts[vendorMapID] = {}
                        end
                        local found = false
                        for _, sid in ipairs(Guide.zoneMounts[vendorMapID]) do
                            if sid == spellId then found = true; break end
                        end
                        if not found then
                            table.insert(Guide.zoneMounts[vendorMapID], spellId)
                        end
                    end
                end
            end
        end
    end
end



function Guide:GetAllChildMapIDs(mapID, maxDepth)
    maxDepth = maxDepth or 5
    local children = {}
    local seen = {}
    local function recurse(mid, depth)
        if depth > maxDepth then return end
        local info = C_Map.GetMapChildrenInfo(mid)
        if not info then return end
        for _, child in ipairs(info) do
            if not seen[child.mapID] then
                seen[child.mapID] = true
                table.insert(children, child.mapID)
                recurse(child.mapID, depth + 1)
            end
        end
    end
    recurse(mapID, 1)
    return children
end












local playerFactionIndex   
function Guide:IsUnavailableOnChar(mountID)
    if not mountID then return false end

    local _, _, _, _, _, _, _, isFactionSpecific, faction, shouldHideOnChar =
        C_MountJournal.GetMountInfoByID(mountID)

    
    
    local locked = MCLcore.factionLockedMounts and MCLcore.factionLockedMounts[mountID]
    if locked ~= nil then
        isFactionSpecific, faction = true, locked
    end

    
    
    
    
    
    
    
    
    
    
    
    local trustHideFlag = true
    if MCLcore.C and MCLcore.C.IsForever and MCLcore.C.IsForever() then
        local section = self.MapPins and self.MapPins.GetSectionInfo
            and self.MapPins:GetSectionInfo(mountID)
        trustHideFlag = (section == "Class")
    end
    if shouldHideOnChar == true and trustHideFlag then
        return true
    end

    
    
    if playerFactionIndex == nil then
        local fg = UnitFactionGroup("player")
        if fg == "Horde" then
            playerFactionIndex = 0
        elseif fg == "Alliance" then
            playerFactionIndex = 1
        else
            playerFactionIndex = -1   
        end
    end
    if playerFactionIndex < 0 then return false end
    return isFactionSpecific == true and faction ~= nil and faction ~= playerFactionIndex
end





function Guide:IsHiddenByPlayer(mountID)
    if not mountID then return false end

    local F = MCLcore and MCLcore.Function
    if F and F.CheckIfHidden and F:CheckIfHidden("m" .. mountID) then
        return true
    end

    local hidden = MCL_SETTINGS and MCL_SETTINGS.hiddenCategories
    if hidden and next(hidden) and self.MapPins and self.MapPins.GetSectionInfo then
        local section, category = self.MapPins:GetSectionInfo(mountID)
        if section and category and hidden[section .. ":" .. category] then
            return true
        end
    end

    return false
end

function Guide:GetMountsForZone(mapID, includeChildren)
    if not mapID then return {} end

    
    local mapIDs = { mapID }
    
    
    for _, aliasID in ipairs(self:GetMapAliases(mapID)) do
        table.insert(mapIDs, aliasID)
    end
    if includeChildren then
        for _, childID in ipairs(self:GetAllChildMapIDs(mapID)) do
            table.insert(mapIDs, childID)
        end
    end

    local seen = {}
    local results = {}
    local n = 0
    for _, mid in ipairs(mapIDs) do
        local spells = self.zoneMounts[mid]
        if spells then
            for _, spellId in ipairs(spells) do
                if not seen[spellId] then
                    seen[spellId] = true
                    local rec = self.mountLookup[spellId]
                    if rec and type(rec) == "table" then
                        
                        
                        
                        local checkID = Guide.spellToMount[spellId] or rec.mountID
                        if checkID then
                            if IsMountCollected then
                                rec.isCollected = IsMountCollected(checkID)
                            else
                                local _, _, _, _, _, _, _, _, _, _, collected = C_MountJournal.GetMountInfoByID(checkID)
                                rec.isCollected = collected
                            end
                        end
                        
                        
                        if not rec.isCollected then
                            local mName = rec.mountName or rec.name
                            if mName and Guide.collectedNames[mName:lower()] then
                                rec.isCollected = true
                            end
                        end
                        
                        local isUnobtainable = rec.isUnobtainable
                        if not isUnobtainable and Guide.unobtainableSpells[spellId] then
                            isUnobtainable = true
                            rec.isUnobtainable = true
                        elseif not isUnobtainable and rec.mountID and Guide.MapPins and Guide.MapPins.GetSectionInfo then
                            local section = Guide.MapPins:GetSectionInfo(rec.mountID)
                            if section == "Unobtainable" then
                                isUnobtainable = true
                                rec.isUnobtainable = true
                                Guide.unobtainableSpells[spellId] = true
                            end
                        end
                        
                        
                        local isUnavailable = Guide:IsUnavailableOnChar(checkID)
                        local debugAll = MCL_GUIDE_SETTINGS.debugShowAll
                        if not debugAll and isUnavailable then
                            
                        elseif not debugAll and Guide:IsHiddenByPlayer(checkID) then
                            
                            
                        elseif not debugAll and rec.isCollected == true then
                            
                        elseif not debugAll and isUnobtainable then
                            
                        else
                            n = n + 1
                            results[n] = rec
                        end
                    end
                end
            end
        end
    end
    
    for i = #results, n + 1, -1 do
        results[i] = nil
    end
    
    if n > 1 then
        table.sort(results, function(a, b)
            if not a or not b then return false end
            local aCol = (a.isCollected == true)
            local bCol = (b.isCollected == true)
            if aCol ~= bCol then
                return not aCol
            end
            return (a.mountName or a.name or "") < (b.mountName or b.name or "")
        end)
    end
    return results
end


function Guide:GetCurrentMapID()
    return C_Map.GetBestMapForUnit("player")
end


local METHOD_LABELS = {
    NPC        = L["Rare / NPC Drop"],
    BOSS       = L["Boss Drop"],
    ZONE       = L["Zone Drop"],
    USE        = L["Container / Use"],
    FISHING    = L["Fishing"],
    ARCH       = L["Archaeology"],
    SPECIAL    = L["Special"],
    MINING     = L["Mining"],
    COLLECTION = L["Collection"],
    VENDOR     = L["Vendor"],
    QUEST      = L["Quest"],
    Treasure   = L["Treasure"],
    Chest      = L["Chest"],
    Dungeon    = L["Dungeon"],
    ["Grand Hunt"] = L["Grand Hunt"],
}

function Guide:GetMethodText(method)
    return METHOD_LABELS[method] or method or L["Unknown"]
end














function Guide:GetWaypointState(wp)
    if not wp then return false, false end
    local spent = wp.q and C_QuestLog.IsQuestFlaggedCompleted(wp.q) or false
    local doneToday = wp.dq and C_QuestLog.IsQuestFlaggedCompleted(wp.dq) or false
    return spent, doneToday
end





function Guide:IsWaypointActive(wp)
    if MCL_GUIDE_SETTINGS and MCL_GUIDE_SETTINGS.debugShowSpent then return true end
    local spent = self:GetWaypointState(wp)
    return not spent
end


local DIFF_LABELS = {
    [2]  = L["Heroic"],
    [14] = L["Normal"],
    [15] = L["Heroic"],
    [16] = L["Mythic"],
    [17] = L["LFR"],
    [23] = L["Mythic+"],
    [24] = L["Timewalking"],
    [33] = L["TW Raid"],
}

function Guide:GetDifficultyText(difficulties)
    if not difficulties or #difficulties == 0 then return nil end
    local parts = {}
    for _, d in ipairs(difficulties) do
        table.insert(parts, DIFF_LABELS[d] or tostring(d))
    end
    return table.concat(parts, ", ")
end


local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
frame:RegisterEvent("ZONE_CHANGED")

frame:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_LOGIN" then
        ApplyDefaults()
        
        C_Timer.After(4, function()
            BuildSpellMountMap()
            BuildUnobtainableSet()
            BuildMapAliases()
            BuildMountLookup()
            Guide.ready = true

            local mountCount = 0
            for _ in pairs(Guide.mountLookup) do mountCount = mountCount + 1 end
            local zoneCount = 0
            for _ in pairs(Guide.zoneMounts) do zoneCount = zoneCount + 1 end

            
            if Guide.MapPins and Guide.MapPins.RefreshPins then
                Guide.MapPins:RefreshPins()
            end
        end)

    elseif event == "ZONE_CHANGED_NEW_AREA" or event == "ZONE_CHANGED" then
        if not Guide.ready then return end
        
        C_Timer.After(0.5, function()
            if Guide.MapPins and Guide.MapPins.RefreshPins then
                Guide.MapPins:RefreshPins()
            end
        end)
    end
end)
