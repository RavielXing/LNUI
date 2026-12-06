




local _, addon = ...

local CURRENT_DB_VERSION = 9

local LOCALES_USING_SYSTEM_FONT_BY_DEFAULT = {
    zhCN = true,
    zhTW = true,
    koKR = true,
}

local V9_SYSTEM_FONT_DEFAULTS = {
    zhTW = true,
    koKR = true,
}

local function ApplyLocaleFontDefault(db, localeDefaults)
    if type(db.settings) ~= "table" then
        db.settings = {}
    end
    localeDefaults = localeDefaults or LOCALES_USING_SYSTEM_FONT_BY_DEFAULT
    if localeDefaults[GetLocale()] then
        db.settings.useCustomFont = false
    end
end

local defaults = {
    version = CURRENT_DB_VERSION,
    framePosition = { point = "TOPLEFT", relativePoint = "TOPLEFT", xOfs = 100, yOfs = -100 },
    frameSize = { width = 912, height = 800 },
    preview = {
        width = 500,     
    },
    browser = {
        lastTab = "DECOR",
        tileSize = 168,
        sortType = 0,  
        filters = {
            showCollected = true,
            showUncollected = true,
            trackableState = "all",
            showWishlistOnly = false,
            showPlacedOnly = false,
            hideShopItems = false,
            currencyFilter = {},  
            indoors = true,
            outdoors = true,
            dyeable = false,
            firstAcquisition = false,
            tagFilters = {},  
        },
        quests = {
            selectedQuestID = nil,
            selectedRecordID = nil,   
            selectedExpansionKey = nil,
            completionFilter = "all",  
            expandedZones = {},       
        },
        achievements = {
            selectedCategory = nil,
            selectedAchievementID = nil,
            selectedRecordID = nil,   
            completionFilter = "all",  
        },
        renown = {
            selectedExpansion = nil,
            completionFilter = "all",  
        },
        drops = {
            selectedCategory = nil,
            completionFilter = "all",  
        },
        pvp = {
            selectedCategory = nil,
            completionFilter = "all",  
        },
        vendors = {
            selectedExpansionKey = nil,
            completionFilter = "all",  
            currencyFilter = {},        
            expandedZones = {},
        },
        professions = {
            completionFilter = "all",  
        },
    },
    whatsNew = {
        lastSeenVersion = nil,
        dismissCount = 0,
        dontShowForVersion = nil,
        hasSeenWelcome = false,
    },
    wishlist = {},
    hiddenDecor = {},
    placementBudget = {
        plotsByID = {},
        knownPlots = {},
    },
    placementBudgetQuarantine = {},
    collectionHistory = {},
    settings = {
        showCollectedIndicator = true,
        useCustomFont = true,
        debugMode = false,
        ldbShowUnique = true,
        ldbShowRooms = false,
        ldbShowTotalOwned = false,
        ldbShowTotal = true,
        ldbShowPercent = false,
        showMinimapButton = true,
        showVendorDecorIndicators = false,  -- Show decor icons on vendor items --lnui
        showVendorOwnedCheckmark = false,   -- Show checkmark on owned decor at vendors --lnui
        showContainerDecorIndicators = false,  -- Show decor icons in bags/bank --lnui
        showContainerOwnedCheckmark = false,   -- Show checkmark on owned decor in bags/bank --lnui
        showVendorMapPins = false,  -- Show vendor pins on world map，lnui
        treasureHuntWaypoints = true,
        showZoneOverlay = false,       -- Show zone overlay on world map --lnui
        zoneOverlayMinimized = false,
        zoneOverlayPosition = "topLeft",
        zoneOverlayAlpha = 0.9,
        includeCollectedVendorDecor = false,
        zoneOverlayPreviewScale = 1.0,
        vendorPinAlpha = 1.0,
        vendorPinScale = 1.0,
        autoRotatePreview = true,
        useTomTom = false,
        showVendorTooltips = false,           -- Show decor progress in vendor NPC tooltips --lnui
        onlyShowLearnedSilvermoonProfessionVendors = true,
    },
    wishlistUI = {
        tileSize = 152,      
        position = nil,      
        size = { width = 1200, height = 940 },  
        groupBySource = false, 
    },
    endeavors = {
        enabled = true,
        showHouseXP = true,
        showEndeavorProgress = true,
        showXPText = false,
        showEndeavorText = false,
        showXPPct = false,
        showEndeavorPct = false,
        scale = "normal",
    },
}

local function MigrateDB(db)
    
    if db.version < 2 then
        
        if db.preview then
            db.preview.position = nil
            db.preview.height = nil
            
            db.preview.width = 400
        end
        db.version = 2
    end

    
    
    if db.version < 3 then
        local width = db.preview and db.preview.width
        if width == 400 or width == 600 then
            db.preview.width = 500
        end
        db.version = 3
    end

    
    if db.version < 4 then
        local pos = db.framePosition

        
        if pos and not pos.point then
            pos.point = "CENTER"
        end

        if pos and pos.point == "CENTER" then
            local size = db.frameSize or { width = 1200, height = 800 }
            local screenW = GetScreenWidth()
            local screenH = GetScreenHeight()

            
            local centerX = (screenW / 2) + (pos.xOfs or 0)
            local centerY = (screenH / 2) + (pos.yOfs or 0)

            
            local topLeftX = centerX - (size.width / 2)
            local topLeftY = centerY + (size.height / 2)

            db.framePosition = {
                point = "TOPLEFT",
                relativePoint = "TOPLEFT",
                xOfs = topLeftX,
                yOfs = topLeftY - screenH,
            }
        end
        db.version = 4
    end

    
    if db.version < 5 then
        if db.settings then
            if db.settings.ldbShowText == false then
                db.settings.ldbShowUnique = false
                db.settings.ldbShowTotalOwned = false
                db.settings.ldbShowTotal = false
            end
            db.settings.ldbShowText = nil
        end
        db.version = 5
    end

    
    if db.version < 6 then
        if db.endeavors then
            db.endeavors.scale = "normal"
        end
        db.version = 6
    end

    
    if db.version < 7 then
        db.characters = nil  
        db.version = 7
    end

    
    
    
    if db.version < 8 then
        ApplyLocaleFontDefault(db, { zhCN = true })
        db.version = 8
    end

    
    
    if db.version < 9 then
        ApplyLocaleFontDefault(db, V9_SYSTEM_FONT_DEFAULTS)
        db.version = 9
    end

    return db
end



local function SanitizeDB(db)
    db.options = nil
    db.characters = nil
    db.extractedVendorInfo = nil
    db.extractedNPCLocations = nil

    if db.settings then
        db.settings.toggleKeybind = nil
        db.settings.previewAutoOpen = nil
        db.settings.showFullyCollectedVendorsOnMap = nil
        db.settings.showMidnightDrops = nil
    end

    if db.preview then
        db.preview.isOpen = nil
    end

    if db.minimap then
        db.minimap.showInCompartment = nil
    end

    local browser = db.browser
    if browser then
        browser.category = nil
        if browser.quests then browser.quests.expandedExpansions = nil end
        if browser.filters then
            browser.filters.collectionState = nil
            browser.filters.searchText = nil
        end
        if browser.achievements then browser.achievements.searchText = nil end
    end
end

function addon:InitializeDB()
    if not HousingCodexDB then
        HousingCodexDB = CopyTable(defaults)
        ApplyLocaleFontDefault(HousingCodexDB)
    else
        
        if type(HousingCodexDB.version) ~= "number" then
            HousingCodexDB.version = 0
        end

        
        if HousingCodexDB.version < CURRENT_DB_VERSION then
            HousingCodexDB = MigrateDB(HousingCodexDB)
        end

        
        self:MergeDefaults(HousingCodexDB, defaults)
    end

    
    SanitizeDB(HousingCodexDB)

    self.db = HousingCodexDB
    self:Debug("Database initialized (version " .. self.db.version .. ")")
end


function addon:SaveFramePosition(frame, dbKey)
    if not frame or not dbKey then return end

    local point, _, relativePoint, xOfs, yOfs = frame:GetPoint()
    if not point then return end

    self.db[dbKey] = self.db[dbKey] or {}
    self.db[dbKey].position = {
        point = point,
        relativePoint = relativePoint or "CENTER",
        xOfs = xOfs or 0,
        yOfs = yOfs or 0,
    }
end

function addon:RestoreFramePosition(frame, dbKey)
    if not frame or not dbKey then return false end

    local data = self.db[dbKey]
    if not data or not data.position then return false end

    local pos = data.position
    frame:ClearAllPoints()
    frame:SetPoint(pos.point, UIParent, pos.relativePoint, pos.xOfs, pos.yOfs)
    return true
end


function addon:IsWishlisted(recordID)
    return self.db.wishlist[recordID] == true
end

function addon:SetWishlisted(recordID, wishlisted)
    local wasWishlisted = self:IsWishlisted(recordID)

    if wishlisted then
        self.db.wishlist[recordID] = true
    else
        self.db.wishlist[recordID] = nil
    end

    if wasWishlisted ~= wishlisted then
        self:FireEvent("WISHLIST_CHANGED", recordID, wishlisted)
    end
end

function addon:GetWishlistCount()
    local wishlist = self.db and self.db.wishlist
    if type(wishlist) ~= "table" then return 0 end
    local count = 0
    for _, isWishlisted in pairs(wishlist) do
        if isWishlisted == true then count = count + 1 end
    end
    return count
end

function addon:ToggleWishlist(recordID)
    local isWishlisted = not self:IsWishlisted(recordID)
    self:SetWishlisted(recordID, isWishlisted)
    return isWishlisted
end
