local MCL, MCLcore = ...;


MCLcore.Frames = MCLcore.Frames or {};
MCLcore.MountCard = {};

local MountCard = MCLcore.MountCard;
local MCL_functions = MCLcore.Functions or {};
local L = MCLcore.L or {};


local function GetMountCardDimensions()
    local width = 400  
    local height
    
    
    if MCL_mainFrame then
        height = MCL_mainFrame:GetHeight()
    
    elseif MCL_SETTINGS and MCL_SETTINGS.frameHeight then
        height = MCL_SETTINGS.frameHeight
    
    else
        height = 600  
    end
    
    return width, height
end


local MCL_MountCard = nil


local hoverTimer = nil
local currentHoveredMount = nil
local currentAnchorFrame = nil


MCLcore.MountCard.Display = MCLcore.MountCard.Display or {}



local tradingPostLookup = nil
local function GetTradingPostInfo(journalID)
    if not MCLcore.tradingPostData then return nil end
    if not tradingPostLookup then
        tradingPostLookup = {}
        for ref, data in pairs(MCLcore.tradingPostData) do
            local jid = nil
            if type(ref) == "string" and string.sub(ref, 1, 1) == "m" then
                jid = tonumber(string.sub(ref, 2))
            elseif type(ref) == "number" then
                jid = C_MountJournal.GetMountFromItem(ref)
            end
            if jid and data then
                tradingPostLookup[jid] = data
            end
        end
    end
    return tradingPostLookup[journalID]
end


local mountNotesLookup = nil
local function GetMountNote(journalID)
    if not MCLcore.mountNotes then return nil end
    
    if not mountNotesLookup then
        mountNotesLookup = {}
        for ref, note in pairs(MCLcore.mountNotes) do
            local jid = nil
            if type(ref) == "string" and string.sub(ref, 1, 1) == "m" then
                jid = tonumber(string.sub(ref, 2))
            elseif type(ref) == "number" then
                jid = C_MountJournal.GetMountFromItem(ref)
            elseif type(ref) == "string" and tonumber(ref) then
                jid = C_MountJournal.GetMountFromItem(tonumber(ref))
            end
            if jid and note and note ~= "" then
                mountNotesLookup[jid] = note
            end
        end
    end
    return mountNotesLookup[journalID]
end




local function GetMountInfo(mountID)
    if not mountID then
        return nil
    end
    
    
    local actualMountID = mountID
    if type(mountID) == "string" and string.sub(mountID, 1, 1) == "m" then
        actualMountID = tonumber(string.sub(mountID, 2))
    elseif type(mountID) == "number" and mountID > 100000 then
        
        actualMountID = C_MountJournal.GetMountFromItem(mountID)
    end
    
    if not actualMountID then
        return nil
    end
    
    local mountName, spellID, icon, isActive, isUsable, sourceType, isFavorite, 
          isFactionSpecific, faction, shouldHideOnChar, isCollected, mountID_returned = 
          C_MountJournal.GetMountInfoByID(actualMountID)
    
    if not mountName then
        return nil
    end
    
    local creatureDisplayID, description, source, isSelfMount, mountTypeID, uiModelSceneID = 
          C_MountJournal.GetMountInfoExtraByID(actualMountID)
    
    return {
        mountID = actualMountID,
        name = mountName,
        spellID = spellID,
        icon = icon,
        isActive = isActive,
        isUsable = isUsable,
        sourceType = sourceType,
        isFavorite = isFavorite,
        isFactionSpecific = isFactionSpecific,
        faction = faction,
        shouldHideOnChar = shouldHideOnChar,
        isCollected = isCollected,
        creatureDisplayID = creatureDisplayID,
        description = description,
        source = source,
        isSelfMount = isSelfMount,
        mountTypeID = mountTypeID,
        uiModelSceneID = uiModelSceneID
    }
end




local function GetMountSourceDetails(mountInfo, mountData)
    if not mountInfo then
        return {}
    end
    
    local details = {
        vendor = "Unknown",
        zone = "Unknown", 
        cost = "",
        method = "Unknown"
    }
    
    
    if mountData and mountData.section and mountData.category then
        local section = mountData.section
        local category = mountData.category
        
        
        if category == "Vendor" or category == "Guild Vendor" or category == "Kun-Lai Vendor" then
            details.method = category
            details.vendor = string.format(L["Available from %s"], category)
        elseif category == "Achievement" then
            details.method = L["Achievement"]
            details.vendor = L["Achievement Reward"]
        elseif category == "Reputation" or category == "Paragon Reputation" then
            details.method = category
            details.vendor = string.format(L["%s Reward"], category)
        elseif category == "Dungeon Drop" then
            details.method = L["Dungeon"]
            details.vendor = L["Dungeon Drop"]
        elseif category == "Raid Drop" then
            details.method = L["Raid"]
            details.vendor = L["Raid Drop"]
        elseif category == "Rare Spawn" then
            details.method = L["Rare Spawn"]
            details.vendor = L["Rare Mob Drop"]
        elseif category == "Treasures" then
            details.method = L["Treasure"]
            details.vendor = L["Treasure Chest"]
        elseif category == "Adventures" then
            details.method = L["Mission Table"]
            details.vendor = L["Mission Table Reward"]
        elseif category == "Zone" then
            details.method = L["Zone Drop"]
            details.vendor = L["Zone Activity"]
        elseif category == "Daily Activities" then
            details.method = L["Daily"]
            details.vendor = L["Daily Activity"]
        elseif category == "Tormentors" then
            details.method = L["Event"]
            details.vendor = L["Tormentors of Torghast"]
        elseif category == "Maw Assaults" then
            details.method = L["Event"]
            details.vendor = L["Maw Assault"]
        elseif category == "Covenant Feature" then
            details.method = L["Covenant"]
            details.vendor = L["Covenant Feature"]
        elseif string.find(category, "Night Fae") or string.find(category, "Kyrian") or 
               string.find(category, "Necrolord") or string.find(category, "Venthyr") then
            details.method = L["Covenant"]
            details.vendor = string.format(L["%s Covenant"], category)
        elseif category == "TradingPostTBA" or category == "Future Trading Post" then
            details.method = L["Trading Post"]
            details.vendor = L["Future Trading Post (Datamined)"]
        else
            details.method = category
            details.vendor = category
        end
        
        
        if section == "SL" then
            details.zone = L["Shadowlands"]
        elseif section == "DF" then
            details.zone = L["Dragon Isles"]
        elseif section == "TWW" then
            details.zone = L["Khaz Algar"]
        elseif section == "BFA" then
            details.zone = L["Kul Tiras / Zandalar"]
        elseif section == "Legion" then
            details.zone = L["Broken Isles"]
        elseif section == "WoD" then
            details.zone = L["Draenor"]
        elseif section == "Mists" then
            details.zone = L["Pandaria"]
        elseif section == "Cata" then
            details.zone = L["Cataclysm Zones"]
        elseif section == "Wrath" then
            details.zone = L["Northrend"]
        elseif section == "BC" then
            details.zone = L["Outland"]
        elseif section == "Classic" then
            details.zone = L["Eastern Kingdoms / Kalimdor"]
        elseif section == "Holiday" then
            details.zone = L["Holiday Event"]
        elseif section == "Promotion" then
            details.zone = L["Promotional"]
        elseif section == "Other" then
            details.zone = L["Various"]
        else
            details.zone = section
        end
    end
    
    
    if mountInfo.source then
        local source = mountInfo.source
        
        
        if details.vendor == L["Unknown"] then
            local vendorPatterns = {
                "Sold by ([^,%.]+)",
                "Available from ([^,%.]+)",
                "Purchased from ([^,%.]+)",
                "Vendor: ([^,%.]+)",
                "from ([^,%.]+)"
            }
            
            for _, pattern in ipairs(vendorPatterns) do
                local vendorMatch = string.match(source, pattern)
                if vendorMatch then
                    details.vendor = vendorMatch:gsub("^%s*(.-)%s*$", "%1") 
                    details.method = L["Vendor"]
                    break
                end
            end
        end
        
        
        if details.zone == L["Unknown"] then
            local zonePatterns = {
                "in ([^,%.]+)",
                "from ([^,%.]+)",
                "at ([^,%.]+)",
                "Zone: ([^,%.]+)"
            }
            
            for _, pattern in ipairs(zonePatterns) do
                local zoneMatch = string.match(source, pattern)
                if zoneMatch and not string.find(zoneMatch:lower(), "vendor") and not string.find(zoneMatch:lower(), "sold") then
                    details.zone = zoneMatch:gsub("^%s*(.-)%s*$", "%1") 
                    break
                end
            end
        end
        
        
        if details.method == L["Unknown"] then
            if string.find(source:lower(), "drop") then
                details.method = L["Drop"]
            elseif string.find(source:lower(), "achievement") then
                details.method = L["Achievement"]
            elseif string.find(source:lower(), "reputation") then
                details.method = L["Reputation"]
            elseif string.find(source:lower(), "quest") then
                details.method = L["Quest"]
            elseif string.find(source:lower(), "rare") then
                details.method = L["Rare Spawn"]
            elseif string.find(source:lower(), "treasure") then
                details.method = L["Treasure"]
            elseif string.find(source:lower(), "dungeon") then
                details.method = L["Dungeon"]
            elseif string.find(source:lower(), "raid") then
                details.method = L["Raid"]
            elseif details.vendor ~= L["Unknown"] then
                details.method = L["Vendor"]
            end
        end
        
        
        local costPatterns = {
            "(%d+%s*gold)",
            "(%d+g)",
            "(%d+%s*honor)",
            "(%d+%s*conquest)",
            "(%d+%s*[%w%s]+points?)",
            "Cost: ([^,%.]+)"
        }
        
        for _, pattern in ipairs(costPatterns) do
            local costMatch = string.match(source, pattern)
            if costMatch then
                details.cost = costMatch:gsub("^%s*(.-)%s*$", "%1") 
                break
            end
        end
        
        
        if details.cost and string.find(details.cost, "Interface\\") then
            
            local numericCost = string.match(details.cost, "(%d+)")
            local iconPath = string.match(details.cost, "(Interface\\[^%s]+)")
            
            if numericCost then
                
                if iconPath then
                    if string.find(iconPath:lower(), "gold") then
                        details.cost = numericCost .. " " .. L["Gold"]
                    elseif string.find(iconPath:lower(), "honor") then
                        details.cost = numericCost .. " " .. L["Honor"]
                    elseif string.find(iconPath:lower(), "conquest") then
                        details.cost = numericCost .. " " .. L["Conquest"]
                    elseif string.find(iconPath:lower(), "azerite") then
                        details.cost = numericCost .. " " .. L["Residual Memories"]
                    elseif string.find(iconPath:lower(), "currency") then
                        details.cost = numericCost .. " " .. L["Currency"]
                    else
                        
                        details.cost = numericCost
                    end
                else
                    details.cost = numericCost
                end
            else
                
                details.cost = ""
            end
        end
    end
    
    return details
end




local function CreateSectionHeader(parent, text, yOffset, currentOpacity, parentWidth)
    
    local headerWidth = parentWidth and (parentWidth - 40) or (400 - 40)  
    
    local header = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    header:SetSize(headerWidth, 25)
    header:SetPoint("TOP", parent, "TOP", 0, yOffset)
    
    
    local opacity = currentOpacity or (MCL_SETTINGS and MCL_SETTINGS.opacity) or 0.95
    
    
    header:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(header),
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    header:SetBackdropColor(MCL_SHADE("SURFACE_PANEL", opacity))
    header:SetBackdropBorderColor(MCL_SHADE("BORDER_DEFAULT", 0.6))
    
    local headerText = header:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    headerText:SetPoint("LEFT", header, "LEFT", 8, 0)
    headerText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
    headerText:SetText(text)
    
    return header
end




function MountCard:CreateMountCard()
    if MCL_MountCard then
        return MCL_MountCard  
    end
    
    
    local cardWidth, cardHeight = GetMountCardDimensions()
    
    
    local f = CreateFrame("Frame", "MCL_MountCard", UIParent, "BackdropTemplate")
    f:SetSize(cardWidth, cardHeight)  
    
    
    if MCLcore.C and MCLcore.C.UIScale then f:SetScale(MCLcore.C.UIScale()) end
    f:SetFrameStrata("HIGH")
    f:SetFrameLevel(100)
    f:SetMovable(false)  
    f:EnableMouse(true)
    
    
    
    
    
    
    
    
    
    f:Hide()  
    
    
    local currentOpacity = (MCL_SETTINGS and MCL_SETTINGS.opacity) or 0.95
    f:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(f),
    })
    f:SetBackdropColor(MCL_SHADE("SURFACE_SUNKEN", currentOpacity))
    f:SetBackdropBorderColor(MCL_SHADE("BORDER_SUBTLE", 0.8))
    
    
    f.headerBar = CreateFrame("Frame", nil, f, "BackdropTemplate")
    f.headerBar:SetPoint("TOPLEFT", f, "TOPLEFT", 0, 0)
    f.headerBar:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, 0)
    f.headerBar:SetHeight(32)
    f.headerBar:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
    })
    f.headerBar:SetBackdropColor(MCL_SHADE("SURFACE_WINDOW", 0.98))
    f.headerBar:SetFrameLevel(f:GetFrameLevel() + 2)
    
    
    f.headerAccent = f.headerBar:CreateTexture(nil, "OVERLAY")
    f.headerAccent:SetHeight(1)
    f.headerAccent:SetPoint("BOTTOMLEFT", f.headerBar, "BOTTOMLEFT", 0, 0)
    f.headerAccent:SetPoint("BOTTOMRIGHT", f.headerBar, "BOTTOMRIGHT", 0, 0)
    f.headerAccent:SetColorTexture(MCL_SHADE("BORDER_ACCENT", 0.6))
    
    
    f.titleFrame = CreateFrame("Button", nil, f.headerBar)
    f.titleFrame:SetPoint("TOPLEFT", f.headerBar, "TOPLEFT", 0, 0)
    f.titleFrame:SetPoint("BOTTOMRIGHT", f.headerBar, "BOTTOMRIGHT", 0, 0)
    f.titleFrame:SetFrameLevel(f.headerBar:GetFrameLevel() + 1)
    
    
    f.mountIcon = f.titleFrame:CreateTexture(nil, "ARTWORK")
    f.mountIcon:SetSize(24, 24)
    f.mountIcon:SetPoint("LEFT", f.titleFrame, "LEFT", 10, 0)
    
    
    f.mountName = f.titleFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    f.mountName:SetPoint("LEFT", f.mountIcon, "RIGHT", 8, 0)
    f.mountName:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

    
    f.reportBtn = CreateFrame("Button", nil, f.headerBar)
    f.reportBtn:SetSize(55, 20)
    f.reportBtn:SetPoint("RIGHT", f.headerBar, "RIGHT", -8, 0)
    f.reportBtn:SetFrameLevel(f.titleFrame:GetFrameLevel() + 5)
    f.reportBtn:EnableMouse(true)
    f.reportBtn:RegisterForClicks("AnyUp")

    f.reportBtnText = f.reportBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.reportBtnText:SetAllPoints(f.reportBtn)
    f.reportBtnText:SetText("|TInterface\\HELPFRAME\\HelpIcon-Bug:12:12|t " .. L["Report"])
    f.reportBtnText:SetTextColor(unpack(MCL_COLORS.TEXT_DANGER))
    f.reportBtnText:SetJustifyH("RIGHT")

    f.reportBtn:SetScript("OnEnter", function(self)
        f.reportBtnText:SetTextColor(unpack(MCL_COLORS.TEXT_DANGER))
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:AddLine(L["Report Issue"], 1, 0.4, 0.4)
        GameTooltip:AddLine(L["Click to copy a pre-filled report URL for this mount"], 0.6, 0.6, 0.6)
        GameTooltip:Show()
    end)
    f.reportBtn:SetScript("OnLeave", function(self)
        f.reportBtnText:SetTextColor(unpack(MCL_COLORS.TEXT_DANGER))
        GameTooltip:Hide()
    end)
    f.reportBtn:SetScript("OnClick", function(self)
        local url = "https://discord.gg/ak2gma8enk"
        if f.copyEditBox then
            f.copyEditBox:SetText(url)
            f.copyPopup:Show()
            f.copyEditBox:SetFocus()
            f.copyEditBox:HighlightText()
        end
        f.reportBtnText:SetTextColor(unpack(MCL_COLORS.TEXT_SUCCESS))
        f.reportBtnText:SetText("|TInterface\\HELPFRAME\\HelpIcon-Bug:12:12|t " .. L["Copied!"])
        C_Timer.After(1.5, function()
            f.reportBtnText:SetTextColor(unpack(MCL_COLORS.TEXT_DANGER))
            f.reportBtnText:SetText("|TInterface\\HELPFRAME\\HelpIcon-Bug:12:12|t " .. L["Report"])
        end)
    end)

    
    f.wowheadBtn = CreateFrame("Button", nil, f.headerBar)
    f.wowheadBtn:SetSize(70, 20)
    f.wowheadBtn:SetPoint("RIGHT", f.reportBtn, "LEFT", -6, 0)
    f.wowheadBtn:SetFrameLevel(f.titleFrame:GetFrameLevel() + 5)
    f.wowheadBtn:EnableMouse(true)
    f.wowheadBtn:RegisterForClicks("AnyUp")

    f.wowheadBtnText = f.wowheadBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.wowheadBtnText:SetAllPoints(f.wowheadBtn)
    f.wowheadBtnText:SetText("|TInterface\\HELPFRAME\\HelpIcon-KnowledgeBase:12:12|t " .. L["Wowhead"])
    f.wowheadBtnText:SetTextColor(unpack(MCL_COLORS.TEXT_WARNING))
    f.wowheadBtnText:SetJustifyH("RIGHT")

    f.wowheadBtn:SetScript("OnEnter", function(self)
        f.wowheadBtnText:SetTextColor(unpack(MCL_COLORS.TEXT_HIGHLIGHT))
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:AddLine(L["Wowhead"], 1, 0.82, 0)
        GameTooltip:AddLine(L["Click to copy Wowhead URL"], 0.6, 0.6, 0.6)
        GameTooltip:Show()
    end)
    f.wowheadBtn:SetScript("OnLeave", function(self)
        f.wowheadBtnText:SetTextColor(unpack(MCL_COLORS.TEXT_WARNING))
        GameTooltip:Hide()
    end)
    f.wowheadBtn:SetScript("OnClick", function(self)
        local card = f
        local mountID = card.currentMountID
        if mountID then
            local url = "https://www.wowhead.com/mount/" .. mountID
            if card.copyEditBox then
                card.copyEditBox:SetText(url)
                card.copyPopup:Show()
                card.copyEditBox:SetFocus()
                card.copyEditBox:HighlightText()
            end
            f.wowheadBtnText:SetTextColor(unpack(MCL_COLORS.TEXT_SUCCESS))
            f.wowheadBtnText:SetText("|TInterface\\HELPFRAME\\HelpIcon-KnowledgeBase:12:12|t " .. L["Copied!"])
            C_Timer.After(1.5, function()
                f.wowheadBtnText:SetTextColor(unpack(MCL_COLORS.TEXT_WARNING))
                f.wowheadBtnText:SetText("|TInterface\\HELPFRAME\\HelpIcon-KnowledgeBase:12:12|t " .. L["Wowhead"])
            end)
        end
    end)

    
    f.copyHint = f.titleFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.copyHint:SetPoint("RIGHT", f.wowheadBtn, "LEFT", -8, 0)
    f.copyHint:SetText(L["Click to copy"])
    f.copyHint:SetTextColor(MCL_SHADE("TEXT_MUTED", 0))

    
    f.copyPopup = CreateFrame("Frame", nil, f, "BackdropTemplate")
    f.copyPopup:SetSize(cardWidth - 20, 36)
    f.copyPopup:SetPoint("TOP", f.titleFrame, "BOTTOM", 0, -2)
    f.copyPopup:SetFrameStrata("DIALOG")
    f.copyPopup:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(f.copyPopup),
        insets = { left = 1, right = 1, top = 1, bottom = 1 },
    })
    f.copyPopup:SetBackdropColor(unpack(MCL_COLORS.SURFACE_PANEL))
    f.copyPopup:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT))
    f.copyPopup:EnableMouse(true)
    f.copyPopup:Hide()

    
    local copyLabel = f.copyPopup:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    copyLabel:SetPoint("LEFT", f.copyPopup, "LEFT", 6, 0)
    copyLabel:SetText(L["Ctrl+C:"])
    copyLabel:SetTextColor(unpack(MCL_COLORS.TEXT_MUTED))

    
    f.copyEditBox = CreateFrame("EditBox", nil, f.copyPopup)
    f.copyEditBox:SetPoint("LEFT", copyLabel, "RIGHT", 4, 0)
    f.copyEditBox:SetPoint("RIGHT", f.copyPopup, "RIGHT", -8, 0)
    f.copyEditBox:SetHeight(20)
    f.copyEditBox:SetFontObject("ChatFontNormal")
    f.copyEditBox:SetAutoFocus(false)
    f.copyEditBox:SetScript("OnEscapePressed", function()
        f.copyPopup:Hide()
    end)
    f.copyEditBox:SetScript("OnEditFocusLost", function()
        C_Timer.After(0.1, function()
            if f.copyPopup:IsShown() and not f.copyEditBox:HasFocus() then
                f.copyPopup:Hide()
            end
        end)
    end)

    f.titleFrame:SetScript("OnEnter", function(self)
        f.copyHint:SetTextColor(MCL_SHADE("TEXT_MUTED", 0.8))
    end)
    f.titleFrame:SetScript("OnLeave", function(self)
        if not f.copyPopup:IsShown() then
            f.copyHint:SetTextColor(MCL_SHADE("TEXT_MUTED", 0))
        end
    end)
    f.titleFrame:SetScript("OnClick", function(self)
        local name = f.mountName:GetText()
        if name and name ~= "" then
            if ChatEdit_GetActiveWindow() then
                ChatEdit_InsertLink(name)
                
                f.copyHint:SetTextColor(unpack(MCL_COLORS.TEXT_SUCCESS))
                f.copyHint:SetText(L["Linked!"])
                C_Timer.After(1, function()
                    f.copyHint:SetText(L["Click to copy"])
                    if f.titleFrame:IsMouseOver() then
                        f.copyHint:SetTextColor(MCL_SHADE("TEXT_MUTED", 0.8))
                    else
                        f.copyHint:SetTextColor(MCL_SHADE("TEXT_MUTED", 0))
                    end
                end)
            else
                
                f.copyEditBox:SetText(name)
                f.copyPopup:Show()
                f.copyEditBox:SetFocus()
                f.copyEditBox:HighlightText()
            end
        end
    end)
    
    
    f.headerFrame = CreateFrame("Frame", nil, f)
    f.headerFrame:SetSize(cardWidth - 20, 1)
    f.headerFrame:SetPoint("TOP", f.titleFrame, "BOTTOM", 0, -5)
    f.headerFrame:EnableMouse(false)
    
    
    f.scrollFrame = CreateFrame("ScrollFrame", nil, f)
    f.scrollFrame:SetPoint("TOPLEFT", f.headerFrame, "BOTTOMLEFT", 0, -10)
    f.scrollFrame:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -10, 10)
    
    
    f.scrollChild = CreateFrame("Frame", nil, f.scrollFrame)
    f.scrollChild:SetSize(cardWidth - 20, cardHeight - 80)
    f.scrollFrame:SetScrollChild(f.scrollChild)

    
    f.scrollFrame:EnableMouseWheel(true)
    f.scrollFrame:SetScript("OnMouseWheel", function(self, delta)
        local current = self:GetVerticalScroll()
        local maxScroll = self:GetVerticalScrollRange()
        local step = 40
        local newScroll = current - (delta * step)
        newScroll = math.max(0, math.min(newScroll, maxScroll))
        self:SetVerticalScroll(newScroll)
    end)

    
    f.scrollChild:EnableMouseWheel(true)
    f.scrollChild:SetScript("OnMouseWheel", function(self, delta)
        local sf = self:GetParent()
        if sf and sf.GetVerticalScroll then
            local current = sf:GetVerticalScroll()
            local maxScroll = sf:GetVerticalScrollRange()
            local step = 40
            local newScroll = current - (delta * step)
            newScroll = math.max(0, math.min(newScroll, maxScroll))
            sf:SetVerticalScroll(newScroll)
        end
    end)
    
    
    f.isPinned = false
    f.currentMountID = nil
    f.currentAnchorFrame = nil
    
    
    f:SetScript("OnEnter", function(self)
        
        if not MCL_mainFrame or not MCL_mainFrame:IsVisible() then
            self:Hide()
            return
        end
        
        if hoverTimer then
            hoverTimer:Cancel()
            hoverTimer = nil
        end
    end)
    
    
    
    local function setupMainFrameHook()
        if MCL_mainFrame and not MCL_mainFrame.mountCardHooked then
            local originalHide = MCL_mainFrame:GetScript("OnHide")
            MCL_mainFrame:SetScript("OnHide", function(self)
                
                if MCL_MountCard and MCL_MountCard:IsVisible() then
                    MCL_MountCard:Hide()
                end
                
                if originalHide then
                    originalHide(self)
                end
            end)
            MCL_mainFrame.mountCardHooked = true
            return true
        end
        return false
    end
    
    
    if not setupMainFrameHook() then
        
        local eventFrame = CreateFrame("Frame")
        eventFrame:RegisterEvent("ADDON_LOADED")
        eventFrame:RegisterEvent("PLAYER_LOGIN")
        eventFrame:SetScript("OnEvent", function(self, event, addonName)
            if (event == "ADDON_LOADED" and addonName == "MCL") or 
               event == "PLAYER_LOGIN" or MCL_mainFrame then
                if setupMainFrameHook() then
                    self:UnregisterEvent("ADDON_LOADED")
                    self:UnregisterEvent("PLAYER_LOGIN")
                    self:SetScript("OnEvent", nil)
                end
            end
        end)
    end
    
    
    f.ensureHook = setupMainFrameHook
    
    
    MCL_MountCard = f
    return f
end




function MountCard:CreateMountCardContent(parentFrame, mountData)
    if not parentFrame or not mountData then
        return
    end
    
    
    
    local children = {parentFrame:GetChildren()}
    for _, child in ipairs(children) do
        child:Hide()
        child:ClearAllPoints()
        child:SetParent(nil)
    end
    
    
    local regions = {parentFrame:GetRegions()}
    for _, region in ipairs(regions) do
        region:Hide()
        region:ClearAllPoints()
        region:SetParent(nil)
    end
    
    
    local card = MCL_MountCard
    if card and card.titleFrame then
        
        local titleChildren = {card.titleFrame:GetChildren()}
        for _, child in ipairs(titleChildren) do
            if child ~= card.mountIcon and child ~= card.mountName then
                child:Hide()
                child:SetParent(nil)
            end
        end
        
        local titleRegions = {card.titleFrame:GetRegions()}
        for _, region in ipairs(titleRegions) do
            if region ~= card.mountIcon and region ~= card.mountName then
                region:Hide()
                region:SetParent(nil)
            end
        end
    end
    
    
    local mountInfo = GetMountInfo(mountData.mountID or mountData.id)
    if not mountInfo then
        
        local errorText = parentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        errorText:SetPoint("CENTER", parentFrame, "CENTER", 0, 0)
        errorText:SetText(L["Mount information not available"])
        errorText:SetTextColor(unpack(MCL_COLORS.TEXT_DANGER))
        print("MCL Debug: No mountInfo found for ID:", mountData.mountID or mountData.id)
        return
    end
    
    
    local sourceDetails = GetMountSourceDetails(mountInfo, mountData)
    
    
    local card = MCL_MountCard
    if card and card.titleFrame then
        
        if card.mountIcon then
            card.mountIcon:SetTexture(nil)
        end
        if card.mountName then
            card.mountName:SetText("")
        end
        
        
        if card.mountIcon then
            if mountInfo.icon then
                card.mountIcon:SetTexture(mountInfo.icon)
            end
        end
        
        
        if card.mountName then
            card.mountName:SetText(mountInfo.name or "Unknown Mount")
        end
    end
    
    
    if card then
        card.currentMountData = mountData
    end

    local yOffset = 0   
    local contentHeight = 10  
    local contentWidth = parentFrame:GetWidth() - 20 

    
    local notesExpanded = card and card.notesExpanded or false
    
    
    if mountInfo.description and mountInfo.description ~= "" then
        local descriptionText = parentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        descriptionText:SetPoint("TOPLEFT", parentFrame, "TOPLEFT", 10, yOffset)  
        descriptionText:SetPoint("TOPRIGHT", parentFrame, "TOPRIGHT", -10, yOffset)  
        descriptionText:SetText(mountInfo.description)
        
        descriptionText:SetTextColor(unpack(MCL_COLORS.TEXT_HIGHLIGHT))
        descriptionText:SetJustifyH("LEFT")
        descriptionText:SetWordWrap(true)
        
        local textHeight = descriptionText:GetStringHeight()
        yOffset = yOffset - (textHeight + 10)  
        contentHeight = contentHeight + (textHeight + 10)
    end

    
    local tpInfo = GetTradingPostInfo(mountInfo.mountID)
    if tpInfo then
        local tpText = ""
        local tpColor = {0.4, 0.78, 0.95, 1} 

        if tpInfo.type == "purchase" then
            if tpInfo.cost and tpInfo.month then
                tpText = tpInfo.cost .. " Trader's Tender - " .. tpInfo.month
            elseif tpInfo.cost then
                tpText = tpInfo.cost .. " Trader's Tender"
            elseif tpInfo.month then
                tpText = string.format(L["Trading Post - %s"], tpInfo.month)
            end
            tpColor = {0.3, 0.85, 0.4, 1} 
        elseif tpInfo.type == "log" then
            if tpInfo.month then
                tpText = string.format(L["Traveler's Log Reward - %s"], tpInfo.month)
            else
                tpText = L["Traveler's Log Reward"]
            end
            tpColor = {0.9, 0.75, 0.3, 1} 
        elseif tpInfo.type == "yearly" then
            if tpInfo.month then
                tpText = string.format(L["Yearly Bonus Reward - %s"], tpInfo.month)
            else
                tpText = L["Yearly Bonus Reward"]
            end
            tpColor = {0.85, 0.55, 0.9, 1} 
        elseif tpInfo.type == "datamined" then
            tpText = L["Upcoming - Not Yet Available"]
            tpColor = {0.6, 0.6, 0.6, 1} 
        end

        if tpText ~= "" then
            local tpLabel = parentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            tpLabel:SetPoint("TOPLEFT", parentFrame, "TOPLEFT", 10, yOffset)
            tpLabel:SetPoint("TOPRIGHT", parentFrame, "TOPRIGHT", -10, yOffset)
            tpLabel:SetText(tpText)
            tpLabel:SetTextColor(unpack(tpColor))
            tpLabel:SetJustifyH("LEFT")

            local tpHeight = tpLabel:GetStringHeight()
            yOffset = yOffset - (tpHeight + 8)
            contentHeight = contentHeight + (tpHeight + 8)
        end
    end
    
    
    local mountNote = GetMountNote(mountInfo.mountID)
    if mountNote then
        
        yOffset = yOffset - 2

        
        local function CreateWaypointButton(parent, wpMapId, wpX, wpY, xPos, yPos)
            local zoneInfo = C_Map.GetMapInfo(wpMapId)
            local zoneName = zoneInfo and zoneInfo.name or ("Map " .. wpMapId)

            local wpBtn = CreateFrame("Button", nil, parent, "BackdropTemplate")
            wpBtn:SetSize(160, 18)
            wpBtn:SetPoint("TOPLEFT", parent, "TOPLEFT", xPos, yPos)
            wpBtn:SetBackdrop({
                bgFile = "Interface\\Buttons\\WHITE8x8",
                edgeFile = "Interface\\Buttons\\WHITE8x8",
                edgeSize = MCL_PixelEdge(wpBtn),
            })
            wpBtn:SetBackdropColor(MCL_SHADE("SURFACE_ACCENT", 0.9))
            wpBtn:SetBackdropBorderColor(MCL_SHADE("BORDER_ACCENT", 0.5))

            local wpText = wpBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            wpText:SetPoint("CENTER")
            wpText:SetText(string.format("%s (%.1f, %.1f)", zoneName, wpX, wpY))
            wpText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

            local textWidth = wpText:GetStringWidth()
            wpBtn:SetSize(textWidth + 16, 18)

            wpBtn:SetScript("OnEnter", function(self)
                self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT_BRIGHT))
                self:SetBackdropColor(MCL_SHADE("SURFACE_ACCENT", 1))
            end)
            wpBtn:SetScript("OnLeave", function(self)
                self:SetBackdropBorderColor(MCL_SHADE("BORDER_ACCENT", 0.5))
                self:SetBackdropColor(MCL_SHADE("SURFACE_ACCENT", 0.9))
            end)
            wpBtn:SetScript("OnClick", function()
                if TomTom and TomTom.AddWaypoint then
                    TomTom:AddWaypoint(wpMapId, wpX / 100, wpY / 100, {
                        title = zoneName,
                        persistent = false,
                        minimap = true,
                        world = true,
                    })
                else
                    local vector = CreateVector2D(wpX / 100, wpY / 100)
                    C_Map.SetUserWaypoint(UiMapPoint.CreateFromVector2D(wpMapId, vector))
                    C_SuperTrack.SetSuperTrackedUserWaypoint(true)
                end
                OpenWorldMap(wpMapId)
                wpText:SetTextColor(unpack(MCL_COLORS.TEXT_SUCCESS))
                C_Timer.After(1.5, function()
                    wpText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
                end)
            end)

            return wpBtn
        end

        
        local function GetItemLink(itemId)
            local itemName, itemLink = C_Item.GetItemInfo(itemId)
            if itemLink then
                return itemLink
            end
            
            return "|cffffd100[Item " .. itemId .. "]|r"
        end

        
        local function EstimateItemWidth(itemId)
            local itemName = C_Item.GetItemInfo(itemId)
            if itemName then
                
                local measureFs = parentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                local link = select(2, C_Item.GetItemInfo(itemId)) or ("[" .. itemName .. "]")
                measureFs:SetText(link)
                local w = measureFs:GetStringWidth()
                measureFs:Hide()
                measureFs:SetText("")
                return math.max(w + 2, 20)
            end
            
            return 160
        end

        
        local pendingItemLoads = 0

        
        local function CreateItemLinkText(parent, itemId, xPos, yPos)
            local btn = CreateFrame("Button", nil, parent)
            btn:SetPoint("TOPLEFT", parent, "TOPLEFT", xPos, yPos)

            local fs = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            fs:SetPoint("LEFT", btn, "LEFT", 0, 0)

            local function UpdateLink()
                local link = GetItemLink(itemId)
                fs:SetText(link)
                local w = fs:GetStringWidth()
                btn:SetSize(math.max(w + 2, 20), 16)
            end

            UpdateLink()

            
            local itemName = C_Item.GetItemInfo(itemId)
            if not itemName then
                pendingItemLoads = pendingItemLoads + 1
                local item = Item:CreateFromItemID(itemId)
                item:ContinueOnItemLoad(function()
                    UpdateLink()
                    pendingItemLoads = pendingItemLoads - 1
                    
                    if pendingItemLoads <= 0 and card and card.currentMountData then
                        C_Timer.After(0.05, function()
                            if card and card.currentMountData then
                                MountCard:CreateMountCardContent(parentFrame, card.currentMountData)
                            end
                        end)
                    end
                end)
            end

            
            btn.estimatedWidth = EstimateItemWidth(itemId)

            
            btn:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetItemByID(itemId)
                GameTooltip:Show()
            end)
            btn:SetScript("OnLeave", function()
                GameTooltip:Hide()
            end)

            return btn
        end

        
        local lines = {}
        for line in (mountNote .. "\n"):gmatch("([^\n]*)\n") do
            table.insert(lines, line)
        end

        
        local nonEmptyTotal = 0
        for _, ln in ipairs(lines) do
            local t = ln:match("^%s*(.-)%s*$") or ""
            if t ~= "" then nonEmptyTotal = nonEmptyTotal + 1 end
        end

        if not notesExpanded then
            
            local instrBtn = CreateFrame("Button", nil, parentFrame, "BackdropTemplate")
            instrBtn:SetSize(contentWidth, 24)
            instrBtn:SetPoint("TOPLEFT", parentFrame, "TOPLEFT", 10, yOffset)
            instrBtn:SetBackdrop({
                bgFile = "Interface\\Buttons\\WHITE8x8",
                edgeFile = "Interface\\Buttons\\WHITE8x8",
                edgeSize = MCL_PixelEdge(instrBtn),
            })
            instrBtn:SetBackdropColor(MCL_SHADE("SURFACE_RAISED", 0.9))
            instrBtn:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT_DIM))

            local instrIcon = instrBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            instrIcon:SetPoint("LEFT", instrBtn, "LEFT", 8, 0)
            instrIcon:SetText("|cFF66AADD\226\150\186|r")  

            local instrLabel = instrBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            instrLabel:SetPoint("LEFT", instrIcon, "RIGHT", 4, 0)
            instrLabel:SetText(L["Instructions"])
            instrLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

            local instrCount = instrBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            instrCount:SetPoint("RIGHT", instrBtn, "RIGHT", -8, 0)
            instrCount:SetText("|cFF556677(" .. nonEmptyTotal .. " lines)|r")

            instrBtn:SetScript("OnClick", function()
                if card then
                    card.notesExpanded = true
                    MountCard:CreateMountCardContent(parentFrame, card.currentMountData)
                end
            end)
            instrBtn:SetScript("OnEnter", function(self)
                self:SetBackdropBorderColor(MCL_SHADE("BORDER_ACCENT", 0.9))
                self:SetBackdropColor(MCL_SHADE("SURFACE_ACCENT", 1))
                instrLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
            end)
            instrBtn:SetScript("OnLeave", function(self)
                self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT_DIM))
                self:SetBackdropColor(MCL_SHADE("SURFACE_RAISED", 0.9))
                instrLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
            end)

            yOffset = yOffset - 28
            contentHeight = contentHeight + 28
        else
            

        for _, line in ipairs(lines) do
            local trimmed = line:match("^%s*(.-)%s*$") or ""
            if trimmed == "" then
                yOffset = yOffset - 4
                contentHeight = contentHeight + 4
            elseif trimmed:find("%{%{m:%d") or trimmed:find("%{%{item:%d") then
                
                
                
                local xOff = 10
                local lineExtraHeight = 0
                local remaining = trimmed
                local templateCount = 0
                while remaining and remaining ~= "" do
                    
                    local wpStart = remaining:find("%{%{m:%d")
                    local itemStart = remaining:find("%{%{item:%d")
                    
                    local nextType = nil
                    if wpStart and (not itemStart or wpStart < itemStart) then
                        nextType = "waypoint"
                    elseif itemStart then
                        nextType = "item"
                    end
                    
                    if nextType == "waypoint" then
                        local pre, mapIdStr, xStr, yStr, post = remaining:match("^(.-)%{%{m:(%d+),%s*([%d%.]+),%s*([%d%.]+)%}%}(.*)$")
                        if pre then
                            local preText = pre:match("^%s*(.-)%s*$") or ""
                            if preText ~= "" then
                                
                                local textFs = parentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                                textFs:SetText(preText)
                                textFs:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
                                local preWidth = textFs:GetStringWidth()
                                if xOff + preWidth > contentWidth - 30 then
                                    xOff = 20
                                    yOffset = yOffset - 16
                                    lineExtraHeight = lineExtraHeight + 16
                                end
                                
                                local availWidth = contentWidth - xOff - 10
                                textFs:SetPoint("TOPLEFT", parentFrame, "TOPLEFT", xOff, yOffset - 2)
                                if preWidth > availWidth then
                                    textFs:SetPoint("RIGHT", parentFrame, "RIGHT", -10, 0)
                                    textFs:SetWordWrap(true)
                                    textFs:SetJustifyH("LEFT")
                                    local textHeight = textFs:GetStringHeight()
                                    if textHeight > 14 then
                                        local extra = textHeight - 14
                                        yOffset = yOffset - extra
                                        lineExtraHeight = lineExtraHeight + extra
                                    end
                                    
                                    xOff = 10
                                    yOffset = yOffset - 16
                                    lineExtraHeight = lineExtraHeight + 16
                                else
                                    xOff = xOff + preWidth + 4
                                end
                            end

                            local wpMapId = tonumber(mapIdStr)
                            local wpX = tonumber(xStr)
                            local wpY = tonumber(yStr)
                            if wpMapId and wpX and wpY then
                                if xOff > contentWidth - 170 then
                                    xOff = 10
                                    yOffset = yOffset - 20
                                    lineExtraHeight = lineExtraHeight + 20
                                end
                                local btn = CreateWaypointButton(parentFrame, wpMapId, wpX, wpY, xOff, yOffset)
                                xOff = xOff + btn:GetWidth() + 4
                            end
                            templateCount = templateCount + 1
                            remaining = post
                        else
                            remaining = nil
                        end
                    elseif nextType == "item" then
                        local pre, itemIdStr, post = remaining:match("^(.-)%{%{item:(%d+)%}%}(.*)$")
                        if pre then
                            local preText = pre:match("^%s*(.-)%s*$") or ""
                            if preText ~= "" then
                                local textFs = parentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                                textFs:SetText(preText)
                                textFs:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
                                local preWidth = textFs:GetStringWidth()
                                if xOff + preWidth > contentWidth - 30 then
                                    xOff = 20
                                    yOffset = yOffset - 16
                                    lineExtraHeight = lineExtraHeight + 16
                                end
                                
                                local availWidth = contentWidth - xOff - 10
                                textFs:SetPoint("TOPLEFT", parentFrame, "TOPLEFT", xOff, yOffset - 2)
                                if preWidth > availWidth then
                                    textFs:SetPoint("RIGHT", parentFrame, "RIGHT", -10, 0)
                                    textFs:SetWordWrap(true)
                                    textFs:SetJustifyH("LEFT")
                                    local textHeight = textFs:GetStringHeight()
                                    if textHeight > 14 then
                                        local extra = textHeight - 14
                                        yOffset = yOffset - extra
                                        lineExtraHeight = lineExtraHeight + extra
                                    end
                                    
                                    xOff = 10
                                    yOffset = yOffset - 16
                                    lineExtraHeight = lineExtraHeight + 16
                                else
                                    xOff = xOff + preWidth + 4
                                end
                            end

                            local itemId = tonumber(itemIdStr)
                            if itemId then
                                
                                local estWidth = EstimateItemWidth(itemId)
                                if xOff + estWidth > contentWidth - 10 then
                                    xOff = 20
                                    yOffset = yOffset - 18
                                    lineExtraHeight = lineExtraHeight + 18
                                end
                                local itemBtn = CreateItemLinkText(parentFrame, itemId, xOff, yOffset)
                                xOff = xOff + math.max(itemBtn:GetWidth(), estWidth) + 4
                            end
                            templateCount = templateCount + 1
                            remaining = post
                        else
                            remaining = nil
                        end
                    else
                        
                        local tail = remaining:match("^%s*(.-)%s*$") or ""
                        
                        tail = tail:gsub("^[%.,:;]%s*", "")
                        if tail ~= "" then
                            
                            xOff = 20
                            yOffset = yOffset - 16
                            lineExtraHeight = lineExtraHeight + 16
                            local textFs = parentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                            textFs:SetPoint("TOPLEFT", parentFrame, "TOPLEFT", xOff, yOffset - 2)
                            textFs:SetPoint("RIGHT", parentFrame, "RIGHT", -10, 0)
                            textFs:SetText(tail)
                            textFs:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))  
                            textFs:SetJustifyH("LEFT")
                            textFs:SetWordWrap(true)
                            local tailHeight = textFs:GetStringHeight()
                            if tailHeight > 14 then
                                lineExtraHeight = lineExtraHeight + (tailHeight - 14)
                            end
                        end
                        remaining = nil
                    end
                end
                local lineHeight = 18 + lineExtraHeight
                yOffset = yOffset - lineHeight - 4  
                contentHeight = contentHeight + lineHeight + 4
            else
                
                local noteLabel = parentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                noteLabel:SetPoint("TOPLEFT", parentFrame, "TOPLEFT", 10, yOffset)
                noteLabel:SetText("|cFF8888AA\226\128\162|r")  
                noteLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

                local noteText = parentFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                noteText:SetPoint("TOPLEFT", noteLabel, "TOPRIGHT", 4, 0)
                noteText:SetPoint("RIGHT", parentFrame, "RIGHT", -10, 0)
                noteText:SetText(trimmed)
                noteText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
                noteText:SetJustifyH("LEFT")
                noteText:SetWordWrap(true)

                local noteHeight = noteText:GetStringHeight()
                yOffset = yOffset - (noteHeight + 4)
                contentHeight = contentHeight + (noteHeight + 4)
            end
        end
        
        yOffset = yOffset - 4
        local collapseBtn = CreateFrame("Button", nil, parentFrame, "BackdropTemplate")
        collapseBtn:SetSize(contentWidth, 24)
        collapseBtn:SetPoint("TOPLEFT", parentFrame, "TOPLEFT", 10, yOffset)
        collapseBtn:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = MCL_PixelEdge(collapseBtn),
        })
        collapseBtn:SetBackdropColor(MCL_SHADE("SURFACE_RAISED", 0.9))
        collapseBtn:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT_DIM))

        local collapseIcon = collapseBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        collapseIcon:SetPoint("LEFT", collapseBtn, "LEFT", 8, 0)
        collapseIcon:SetText("|cFF66AADD\226\150\188|r")  

        local collapseLabel = collapseBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        collapseLabel:SetPoint("LEFT", collapseIcon, "RIGHT", 4, 0)
        collapseLabel:SetText(L["Collapse Instructions"])
        collapseLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

        collapseBtn:SetScript("OnClick", function()
            if card then
                card.notesExpanded = false
                MountCard:CreateMountCardContent(parentFrame, card.currentMountData)
            end
        end)
        collapseBtn:SetScript("OnEnter", function(self)
            self:SetBackdropBorderColor(MCL_SHADE("BORDER_ACCENT", 0.9))
            self:SetBackdropColor(MCL_SHADE("SURFACE_ACCENT", 1))
            collapseLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT_BRIGHT))
        end)
        collapseBtn:SetScript("OnLeave", function(self)
            self:SetBackdropBorderColor(unpack(MCL_COLORS.BORDER_ACCENT_DIM))
            self:SetBackdropColor(MCL_SHADE("SURFACE_RAISED", 0.9))
            collapseLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
        end)

        yOffset = yOffset - 28
        contentHeight = contentHeight + 32

        end 

        
        yOffset = yOffset - 4
        contentHeight = contentHeight + 4
    end
    
    
    local mainContentFrame = CreateFrame("Frame", nil, parentFrame)
    mainContentFrame:SetSize(contentWidth, 80)
    mainContentFrame:SetPoint("TOPLEFT", parentFrame, "TOPLEFT", 10, yOffset)  
    
    
    local detailsFrame = CreateFrame("Frame", nil, mainContentFrame)
    detailsFrame:SetPoint("TOPLEFT", mainContentFrame, "TOPLEFT", 0, 0)  
    detailsFrame:SetPoint("BOTTOMRIGHT", mainContentFrame, "BOTTOMRIGHT", 0, 10)  
    
    local detailsYOffset = -5
    
    
    local guideDropInfo = nil
    if MCL_GUIDE and MCL_GUIDE.mountLookup and mountInfo.spellID then
        guideDropInfo = MCL_GUIDE.mountLookup[mountInfo.spellID]
    end

    
    local guideItemId = guideDropInfo and guideDropInfo.itemId
    if not guideItemId and MCL_GUIDE_DATA and MCL_GUIDE_DATA.mounts and mountInfo.spellID then
        local raw = MCL_GUIDE_DATA.mounts[mountInfo.spellID]
        if raw then guideItemId = raw.itemId end
    end

    
    local hasGuideRep = MCL_GUIDE_GET_REP_INFO and mountInfo.spellID and MCL_GUIDE_GET_REP_INFO(mountInfo.spellID)
    local hasGuideCurrency = MCL_GUIDE_CURRENCY_DATA and (
        (mountInfo.spellID and MCL_GUIDE_CURRENCY_DATA[mountInfo.spellID])
        or (guideItemId and MCL_GUIDE_CURRENCY_DATA[guideItemId])
    )
    local hasGuideQuest = MCL_GUIDE_QUEST_DATA and mountInfo.mountID and MCL_GUIDE_QUEST_DATA[mountInfo.mountID]
    if not guideDropInfo and not hasGuideRep and not hasGuideCurrency and not hasGuideQuest then
        local blizzardSourceText = "Unknown"
        if mountInfo and mountInfo.mountID then
            local _, description, source, _, mountTypeID, _, _, _, _ = C_MountJournal.GetMountInfoExtraByID(mountInfo.mountID)
            if source and source ~= "" then
                blizzardSourceText = source
            end
        end
        
        if blizzardSourceText ~= "Unknown" then
            local sourceText = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            sourceText:SetPoint("TOPLEFT", detailsFrame, "TOPLEFT", 0, detailsYOffset)
            sourceText:SetPoint("TOPRIGHT", detailsFrame, "TOPRIGHT", 0, detailsYOffset)
            sourceText:SetText(blizzardSourceText)
            sourceText:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
            sourceText:SetJustifyH("LEFT")
            sourceText:SetWordWrap(true)
            
            detailsYOffset = detailsYOffset - 18
        end
    end
    
    
    
    

    
    local GUIDE_METHOD_LABELS = {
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
    }

    if guideDropInfo then

        
        
        local repVendorWillShow = false
        if MCL_GUIDE_GET_REP_INFO and mountInfo.spellID then
            local repCheck = MCL_GUIDE_GET_REP_INFO(mountInfo.spellID)
            if repCheck and repCheck.vendorName and repCheck.vendorMapId then
                repVendorWillShow = true
            end
        end

        
        if guideDropInfo.method then
            local methodLabel = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            methodLabel:SetPoint("TOPLEFT", detailsFrame, "TOPLEFT", 0, detailsYOffset)
            methodLabel:SetText(L["Source:"])
            methodLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

            local methodValue = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            methodValue:SetPoint("LEFT", methodLabel, "RIGHT", 4, 0)
            methodValue:SetText(GUIDE_METHOD_LABELS[guideDropInfo.method] or guideDropInfo.method or L["Unknown"])
            methodValue:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
            detailsYOffset = detailsYOffset - 16
        end

        
        if guideDropInfo.chance and guideDropInfo.chance > 0 then
            local chanceLabel = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            chanceLabel:SetPoint("TOPLEFT", detailsFrame, "TOPLEFT", 0, detailsYOffset)
            chanceLabel:SetText(L["Drop Rate:"])
            chanceLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

            local pct = (1 / guideDropInfo.chance) * 100
            local chanceStr
            if pct >= 1 then
                chanceStr = string.format("1/%d (%d%%)", guideDropInfo.chance, pct)
            elseif pct >= 0.1 then
                chanceStr = string.format("1/%d (%.1f%%)", guideDropInfo.chance, pct)
            else
                chanceStr = string.format("1/%d (%.2f%%)", guideDropInfo.chance, pct)
            end

            local chanceValue = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            chanceValue:SetPoint("LEFT", chanceLabel, "RIGHT", 4, 0)
            chanceValue:SetText(chanceStr)
            
            if pct >= 10 then
                chanceValue:SetTextColor(unpack(MCL_COLORS.TEXT_SUCCESS))
            elseif pct >= 1 then
                chanceValue:SetTextColor(unpack(MCL_COLORS.TEXT_HIGHLIGHT))
            elseif pct >= 0.1 then
                chanceValue:SetTextColor(unpack(MCL_COLORS.TEXT_WARNING))
            else
                chanceValue:SetTextColor(unpack(MCL_COLORS.TEXT_DANGER))
            end
            detailsYOffset = detailsYOffset - 16
        end

        
        if not repVendorWillShow then
            do
                local npcDisplayName = guideDropInfo.lockBossName
                if not npcDisplayName and guideDropInfo.coords and guideDropInfo.coords[1] then
                    npcDisplayName = guideDropInfo.coords[1].n
                end
                if npcDisplayName then
                    local npcLabel = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                    npcLabel:SetPoint("TOPLEFT", detailsFrame, "TOPLEFT", 0, detailsYOffset)
                    npcLabel:SetText(L["NPC:"])
                    npcLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

                    local npcValue = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                    npcValue:SetPoint("LEFT", npcLabel, "RIGHT", 4, 0)
                    npcValue:SetText(npcDisplayName)
                    npcValue:SetTextColor(unpack(MCL_COLORS.TEXT_BODY))
                    detailsYOffset = detailsYOffset - 16
                end
            end

            
            
            
            local hasInstanceCoords = guideDropInfo.coords and guideDropInfo.coords[1] and guideDropInfo.coords[1].i
            local isBossWithoutCoords = guideDropInfo.lockBossName and not (guideDropInfo.coords and guideDropInfo.coords[1])
            local isInstanceMount = hasInstanceCoords or isBossWithoutCoords
            if not isInstanceMount then
            
            if guideDropInfo.coords and guideDropInfo.coords[1] and guideDropInfo.coords[1].m then
                local zoneMapInfo = C_Map.GetMapInfo(guideDropInfo.coords[1].m)
                if zoneMapInfo and zoneMapInfo.name then
                    local zoneLabel = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                    zoneLabel:SetPoint("TOPLEFT", detailsFrame, "TOPLEFT", 0, detailsYOffset)
                    zoneLabel:SetText(L["Zone:"])
                    zoneLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

                    local zoneValue = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                    zoneValue:SetPoint("LEFT", zoneLabel, "RIGHT", 4, 0)
                    zoneValue:SetText(zoneMapInfo.name)
                    zoneValue:SetTextColor(unpack(MCL_COLORS.TEXT_BODY))
                    detailsYOffset = detailsYOffset - 16
                end
            end

            
            if guideDropInfo.coords and guideDropInfo.coords[1] then
                local c = guideDropInfo.coords[1]
                if c.x and c.y then
                    local coordLabel = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                    coordLabel:SetPoint("TOPLEFT", detailsFrame, "TOPLEFT", 0, detailsYOffset)
                    coordLabel:SetText(L["Coords:"])
                    coordLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

                    local coordValue = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                    coordValue:SetPoint("LEFT", coordLabel, "RIGHT", 4, 0)
                    coordValue:SetText(string.format("%.1f, %.1f", c.x, c.y))
                    coordValue:SetTextColor(unpack(MCL_COLORS.TEXT_BODY))

                    
                    if c.m and c.m > 0 then
                        MCLcore.Widgets:CreateWaypointButton({
                            parent = detailsFrame,
                            mapID  = c.m,
                            x      = c.x,
                            y      = c.y,
                            title  = guideDropInfo.name or "Mount",
                            anchor = { "LEFT", coordValue, "RIGHT", 12, 0 },
                        })
                    end

                    detailsYOffset = detailsYOffset - 16
                end
            end
            end 
        end 
    end 

    
    
    
    if MCL_GUIDE_GET_REP_INFO and mountInfo.spellID then
        local rep = MCL_GUIDE_GET_REP_INFO(mountInfo.spellID)
        if rep then
            detailsYOffset = detailsYOffset - 6

            
            local facLabel = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            facLabel:SetPoint("TOPLEFT", detailsFrame, "TOPLEFT", 0, detailsYOffset)
            facLabel:SetText(rep.isFriendship and "Friendship:" or rep.isRenown and "Renown:" or "Reputation:")
            facLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

            local facValue = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            facValue:SetPoint("LEFT", facLabel, "RIGHT", 4, 0)
            facValue:SetText(rep.factionName)
            facValue:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
            detailsYOffset = detailsYOffset - 16

            
            local reqLabel = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            reqLabel:SetPoint("TOPLEFT", detailsFrame, "TOPLEFT", 0, detailsYOffset)
            reqLabel:SetText(L["Required:"])
            reqLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

            local reqValue = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            reqValue:SetPoint("LEFT", reqLabel, "RIGHT", 4, 0)
            reqValue:SetText(rep.requiredText)
            reqValue:SetTextColor(unpack(MCL_COLORS.TEXT_HIGHLIGHT))

            
            local curLabel = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            curLabel:SetPoint("LEFT", reqValue, "RIGHT", 16, 0)
            curLabel:SetText(L["Current:"])
            curLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

            local curValue = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            curValue:SetPoint("LEFT", curLabel, "RIGHT", 4, 0)
            curValue:SetText(rep.currentText)
            if rep.isMet then
                curValue:SetTextColor(unpack(MCL_COLORS.TEXT_SUCCESS))
            else
                curValue:SetTextColor(unpack(MCL_COLORS.TEXT_DANGER))
            end
            detailsYOffset = detailsYOffset - 16

            
            if rep.vendorName and rep.vendorMapId and rep.vendorX and rep.vendorY then
                local vLabel = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                vLabel:SetPoint("TOPLEFT", detailsFrame, "TOPLEFT", 0, detailsYOffset)
                vLabel:SetText(L["Vendor:"])
                vLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

                local vValue = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                vValue:SetPoint("LEFT", vLabel, "RIGHT", 4, 0)
                vValue:SetText(string.format("%s (%.1f, %.1f)", rep.vendorName, rep.vendorX, rep.vendorY))
                vValue:SetTextColor(unpack(MCL_COLORS.TEXT_BODY))

                
                MCLcore.Widgets:CreateWaypointButton({
                    parent = detailsFrame,
                    mapID  = rep.vendorMapId,
                    x      = rep.vendorX,
                    y      = rep.vendorY,
                    title  = rep.vendorName or "Vendor",
                    anchor = { "LEFT", vValue, "RIGHT", 12, 0 },
                })

                detailsYOffset = detailsYOffset - 16
            end
        end
    end

    
    
    
    
    local repVendorShown = false
    if MCL_GUIDE_GET_REP_INFO and mountInfo.spellID then
        local repCheck = MCL_GUIDE_GET_REP_INFO(mountInfo.spellID)
        if repCheck and repCheck.vendorName then
            repVendorShown = true
        end
    end
    
    local guideVendorShown = guideDropInfo and guideDropInfo.method == "VENDOR"

    if not repVendorShown and not guideVendorShown and MCL_GUIDE_VENDOR_DATA and mountInfo.mountID then
        local vdRaw = MCL_GUIDE_VENDOR_DATA[mountInfo.mountID]
        
        local vendorList
        if vdRaw then
            if vdRaw[1] and type(vdRaw[1]) == "table" then
                vendorList = vdRaw  
            elseif vdRaw.npc then
                vendorList = { vdRaw }  
            end
        end

        if vendorList then
            
            local playerFaction = UnitFactionGroup("player")  
            local filtered = {}
            for _, vd in ipairs(vendorList) do
                if vd.npc and vd.npc ~= "" then
                    if not vd.faction or vd.faction == "" or vd.faction == playerFaction then
                        filtered[#filtered + 1] = vd
                    end
                end
            end
            
            if #filtered == 0 then filtered = vendorList end

            for _, vd in ipairs(filtered) do
                if vd.npc and vd.npc ~= "" then
                    detailsYOffset = detailsYOffset - 6

                    
                    local vLabel = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                    vLabel:SetPoint("TOPLEFT", detailsFrame, "TOPLEFT", 0, detailsYOffset)
                    local labelText = "Vendor:"
                    if vd.faction and vd.faction ~= "" then
                        labelText = vd.faction .. " Vendor:"
                    end
                    vLabel:SetText(labelText)
                    vLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

                    local vValue = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                    vValue:SetPoint("LEFT", vLabel, "RIGHT", 4, 0)
                    if vd.x and vd.y then
                        vValue:SetText(string.format("%s (%.1f, %.1f)", vd.npc, vd.x, vd.y))
                    else
                        vValue:SetText(vd.npc)
                    end
                    vValue:SetTextColor(unpack(MCL_COLORS.TEXT_BODY))

                    
                    if vd.m and vd.x and vd.y then
                        MCLcore.Widgets:CreateWaypointButton({
                            parent = detailsFrame,
                            mapID  = vd.m,
                            x      = vd.x,
                            y      = vd.y,
                            title  = vd.npc or "Vendor",
                            anchor = { "LEFT", vValue, "RIGHT", 12, 0 },
                        })
                    end

                    detailsYOffset = detailsYOffset - 16

                    
                    if vd.zone and vd.zone ~= "" then
                        local vzLabel = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                        vzLabel:SetPoint("TOPLEFT", detailsFrame, "TOPLEFT", 0, detailsYOffset)
                        vzLabel:SetText(L["Location:"])
                        vzLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

                        local vzValue = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                        vzValue:SetPoint("LEFT", vzLabel, "RIGHT", 4, 0)
                        vzValue:SetText(vd.zone)
                        vzValue:SetTextColor(unpack(MCL_COLORS.TEXT_BODY))
                        detailsYOffset = detailsYOffset - 16
                    end
                end
            end
        end
    end

    
    
    
    
    if MCL_GUIDE_QUEST_DATA and mountInfo.mountID then
        local qd = MCL_GUIDE_QUEST_DATA[mountInfo.mountID]
        if qd and qd.quest and qd.quest ~= "" then
            detailsYOffset = detailsYOffset - 6

            
            local qLabel = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            qLabel:SetPoint("TOPLEFT", detailsFrame, "TOPLEFT", 0, detailsYOffset)
            qLabel:SetText(L["Quest:"])
            qLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

            
            local qBtn = CreateFrame("Button", nil, detailsFrame)
            qBtn:SetPoint("LEFT", qLabel, "RIGHT", 4, 0)
            local qBtnText = qBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
            qBtnText:SetPoint("LEFT", qBtn, "LEFT", 0, 0)
            qBtnText:SetText(qd.quest)
            qBtnText:SetTextColor(unpack(MCL_COLORS.TEXT_GOLD))
            qBtn:SetSize(qBtnText:GetStringWidth() + 4, 14)

            qBtn:SetScript("OnEnter", function(self)
                qBtnText:SetTextColor(unpack(MCL_COLORS.TEXT_HIGHLIGHT))
                GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT")
                if qd.questId then
                    GameTooltip:SetHyperlink(string.format("quest:%d", qd.questId))
                else
                    GameTooltip:AddLine(qd.quest, 1, 0.82, 0)
                end
                GameTooltip:Show()
            end)
            qBtn:SetScript("OnLeave", function(self)
                qBtnText:SetTextColor(unpack(MCL_COLORS.TEXT_GOLD))
                GameTooltip:Hide()
            end)

            
            if qd.questId then
                local completed = C_QuestLog.IsQuestFlaggedCompleted(qd.questId)
                if completed then
                    local qCheck = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                    qCheck:SetPoint("LEFT", qBtn, "RIGHT", 4, 0)
                    qCheck:SetText("|cFF00FF00\226\156\147|r")
                end
            end

            detailsYOffset = detailsYOffset - 16

            
            if qd.npc and qd.npc ~= "" then
                local qnLabel = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                qnLabel:SetPoint("TOPLEFT", detailsFrame, "TOPLEFT", 0, detailsYOffset)
                qnLabel:SetText(L["Quest Giver:"])
                qnLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

                local qnValue = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                qnValue:SetPoint("LEFT", qnLabel, "RIGHT", 4, 0)
                if qd.x and qd.y then
                    qnValue:SetText(string.format("%s (%.1f, %.1f)", qd.npc, qd.x, qd.y))
                else
                    qnValue:SetText(qd.npc)
                end
                qnValue:SetTextColor(unpack(MCL_COLORS.TEXT_BODY))

                
                if qd.m and qd.x and qd.y then
                    MCLcore.Widgets:CreateWaypointButton({
                        parent = detailsFrame,
                        mapID  = qd.m,
                        x      = qd.x,
                        y      = qd.y,
                        title  = qd.npc or "Quest Giver",
                        anchor = { "LEFT", qnValue, "RIGHT", 12, 0 },
                        style  = "quest",
                    })
                end

                detailsYOffset = detailsYOffset - 16
            end

            
            if qd.zone and qd.zone ~= "" then
                local qzLabel = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                qzLabel:SetPoint("TOPLEFT", detailsFrame, "TOPLEFT", 0, detailsYOffset)
                qzLabel:SetText(L["Quest Zone:"])
                qzLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

                local qzValue = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                qzValue:SetPoint("LEFT", qzLabel, "RIGHT", 4, 0)
                qzValue:SetText(qd.zone)
                qzValue:SetTextColor(unpack(MCL_COLORS.TEXT_BODY))
                detailsYOffset = detailsYOffset - 16
            end
        end
    end

    
    
    
    if MCL_GUIDE_CURRENCY_DATA then
        local costList = mountInfo.spellID and MCL_GUIDE_CURRENCY_DATA[mountInfo.spellID]
        
        if not costList and guideItemId then
            costList = MCL_GUIDE_CURRENCY_DATA[guideItemId]
        end
        if costList and #costList > 0 then
            do
                detailsYOffset = detailsYOffset - 6

                
                local costHeader = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                costHeader:SetPoint("TOPLEFT", detailsFrame, "TOPLEFT", 0, detailsYOffset)
                costHeader:SetText(L["Cost:"])
                costHeader:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))
                local headerWidth = costHeader:GetStringWidth() or 30
                local costInlineOffset = headerWidth + 6

                for i, cost in ipairs(costList) do
                    local costName = "?"
                    local costIcon = nil
                    local playerHas = 0
                    local required = cost.amount or 0

                    if cost.type == "currency" and cost.id > 0 then
                        
                        local info = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo(cost.id)
                        if info then
                            costName = info.name or ("Currency " .. cost.id)
                            costIcon = info.iconFileID
                            playerHas = info.quantity or 0
                        else
                            costName = "Currency " .. cost.id
                        end
                    elseif cost.type == "item" and cost.id > 0 then
                        
                        local itemName, _, _, _, _, _, _, _, _, itemTexture = C_Item.GetItemInfo(cost.id)
                        costName = itemName or (string.format(L["Item %d"], cost.id))
                        costIcon = itemTexture
                        playerHas = C_Item.GetItemCount(cost.id, true) or 0
                    elseif cost.type == "gold" then
                        costName = L["Gold"]
                        costIcon = "Interface\\MoneyFrame\\UI-GoldIcon"
                        playerHas = (GetMoney() or 0)
                    end

                    
                    local rowLeftOffset = (i == 1) and costInlineOffset or costInlineOffset

                    
                    local rowAnchorOffset = rowLeftOffset
                    if costIcon then
                        local icon = detailsFrame:CreateTexture(nil, "ARTWORK")
                        icon:SetSize(14, 14)
                        icon:SetPoint("TOPLEFT", detailsFrame, "TOPLEFT", rowLeftOffset, detailsYOffset)
                        icon:SetTexture(costIcon)
                        rowAnchorOffset = rowLeftOffset + 16
                    end

                    
                    local nameStr = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                    nameStr:SetPoint("TOPLEFT", detailsFrame, "TOPLEFT", rowAnchorOffset, detailsYOffset)
                    nameStr:SetText(costName)
                    nameStr:SetTextColor(unpack(MCL_COLORS.TEXT_BODY))

                    
                    local isMet = playerHas >= required
                    local displayHas, displayNeed
                    if cost.type == "gold" then
                        displayHas = math.floor(playerHas / 10000)
                        displayNeed = math.floor(required / 10000)
                    else
                        displayHas = playerHas
                        displayNeed = required
                    end

                    local amtStr = detailsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                    amtStr:SetPoint("LEFT", nameStr, "RIGHT", 6, 0)
                    amtStr:SetText(displayHas .. " / " .. displayNeed)
                    if isMet then
                        amtStr:SetTextColor(unpack(MCL_COLORS.TEXT_SUCCESS))
                    else
                        amtStr:SetTextColor(unpack(MCL_COLORS.TEXT_DANGER))
                    end

                    detailsYOffset = detailsYOffset - 16
                end
            end
        end
    end

    
    
    
    if MCL_GUIDE_ACHIEVEMENT_DATA and mountInfo.spellID then
        
        if not MCL_GUIDE_ACHIEVEMENT_DATA._spellCache and MCL_GUIDE_ACHIEVEMENT_DATA.byAchievement then
            MCL_GUIDE_ACHIEVEMENT_DATA._spellCache = {}
            for achIdKey, achData in pairs(MCL_GUIDE_ACHIEVEMENT_DATA.byAchievement) do
                if achData.itemId and achData.itemId ~= 0 then
                    local mID = C_MountJournal.GetMountFromItem(achData.itemId)
                    if mID then
                        local _, sID = C_MountJournal.GetMountInfoByID(mID)
                        if sID then
                            MCL_GUIDE_ACHIEVEMENT_DATA._spellCache[sID] = achIdKey
                        end
                    end
                elseif achData.mountId then
                    
                    local _, sID = C_MountJournal.GetMountInfoByID(achData.mountId)
                    if sID then
                        MCL_GUIDE_ACHIEVEMENT_DATA._spellCache[sID] = achIdKey
                    end
                end
            end
        end

        local achId = nil
        
        if MCL_GUIDE_ACHIEVEMENT_DATA._spellCache then
            achId = MCL_GUIDE_ACHIEVEMENT_DATA._spellCache[mountInfo.spellID]
        end
        
        if not achId and MCL_GUIDE_ACHIEVEMENT_DATA.bySpell then
            local val = MCL_GUIDE_ACHIEVEMENT_DATA.bySpell[mountInfo.spellID]
            achId = type(val) == "table" and val[1] or val
        end
        if achId then
            local _, achName, _, achCompleted, _, _, _, achDesc, _, achIcon = GetAchievementInfo(achId)
            if achName then
                detailsYOffset = detailsYOffset - 6

                
                local achBtn = CreateFrame("Button", nil, detailsFrame)
                achBtn:SetPoint("TOPLEFT", detailsFrame, "TOPLEFT", 0, detailsYOffset)
                achBtn:SetPoint("RIGHT", detailsFrame, "RIGHT", 0, 0)
                achBtn:SetHeight(16)
                achBtn:EnableMouse(true)
                achBtn:SetFrameLevel(detailsFrame:GetFrameLevel() + 10)

                local achLabel = achBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                achLabel:SetPoint("LEFT", achBtn, "LEFT", 0, 0)
                achLabel:SetText(L["Achievement:"])
                achLabel:SetTextColor(unpack(MCL_COLORS.TEXT_ACCENT))

                local achValue = achBtn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
                achValue:SetPoint("LEFT", achLabel, "RIGHT", 4, 0)
                achValue:SetText(achName)
                if achCompleted then
                    achValue:SetTextColor(unpack(MCL_COLORS.TEXT_SUCCESS))
                else
                    achValue:SetTextColor(unpack(MCL_COLORS.TEXT_HIGHLIGHT))
                end

                achBtn:SetScript("OnClick", function()
                    
                    print("|cFF1FB7EBMCL|r Opening achievement: " .. (achName or "?") .. " (ID: " .. achId .. ")")
                    
                    if not AchievementFrame then
                        if C_AddOns and C_AddOns.LoadAddOn then
                            C_AddOns.LoadAddOn("Blizzard_AchievementUI")
                        elseif LoadAddOn then
                            LoadAddOn("Blizzard_AchievementUI")
                        end
                    end
                    
                    if AchievementFrame then
                        if not AchievementFrame:IsShown() then
                            ShowUIPanel(AchievementFrame)
                        end
                        if AchievementFrame_SelectAchievement then
                            AchievementFrame_SelectAchievement(achId)
                        end
                    else
                        print("|cFF1FB7EBMCL|r Error: Could not load AchievementFrame")
                    end
                end)
                achBtn:SetScript("OnEnter", function(self)
                    achValue:SetTextColor(unpack(MCL_COLORS.TEXT_PRIMARY))
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")

                    
                    GameTooltip:AddLine(achName, 1, 1, 1)
                    if achCompleted then
                        GameTooltip:AddLine(L["Achievement completed"], 0.3, 0.85, 0.4)
                    else
                        GameTooltip:AddLine(L["Achievement in progress"], 0.9, 0.9, 0.2)
                    end
                    if achDesc and achDesc ~= "" then
                        GameTooltip:AddLine(" ")
                        GameTooltip:AddLine(achDesc, 1, 0.82, 0, true)
                    end

                    
                    local numCriteria = GetAchievementNumCriteria(achId)
                    if numCriteria and numCriteria > 0 then
                        GameTooltip:AddLine(" ")
                        
                        if numCriteria > 4 then
                            for i = 1, numCriteria, 2 do
                                local name1, _, completed1 = GetAchievementCriteriaInfo(achId, i)
                                local r1, g1, b1 = 0.6, 0.6, 0.6
                                if completed1 then r1, g1, b1 = 0.3, 0.85, 0.4 end

                                if i + 1 <= numCriteria then
                                    local name2, _, completed2 = GetAchievementCriteriaInfo(achId, i + 1)
                                    local r2, g2, b2 = 0.6, 0.6, 0.6
                                    if completed2 then r2, g2, b2 = 0.3, 0.85, 0.4 end
                                    GameTooltip:AddDoubleLine(name1 or "?", name2 or "?", r1, g1, b1, r2, g2, b2)
                                else
                                    GameTooltip:AddLine(name1 or "?", r1, g1, b1)
                                end
                            end
                        else
                            for i = 1, numCriteria do
                                local name, _, completed = GetAchievementCriteriaInfo(achId, i)
                                if completed then
                                    GameTooltip:AddLine((name or "?"), 0.3, 0.85, 0.4)
                                else
                                    GameTooltip:AddLine((name or "?"), 0.6, 0.6, 0.6)
                                end
                            end
                        end
                    end

                    GameTooltip:AddLine(" ")
                    GameTooltip:AddLine("|cFF00FF00" .. L["Click to view achievement"] .. "|r")
                    GameTooltip:Show()
                end)
                achBtn:SetScript("OnLeave", function()
                    if achCompleted then
                        achValue:SetTextColor(unpack(MCL_COLORS.TEXT_SUCCESS))
                    else
                        achValue:SetTextColor(unpack(MCL_COLORS.TEXT_HIGHLIGHT))
                    end
                    GameTooltip:Hide()
                end)

                detailsYOffset = detailsYOffset - 16
            end
        end
    end

    
    local detailsUsedHeight = math.abs(detailsYOffset) + 10
    if detailsUsedHeight < 80 then detailsUsedHeight = 80 end
    mainContentFrame:SetHeight(detailsUsedHeight)
    yOffset = yOffset - detailsUsedHeight
    contentHeight = contentHeight + detailsUsedHeight
    
    
    if not notesExpanded then
    yOffset = yOffset - 5  
    contentHeight = contentHeight + 5
    
    
    local modelHeight = 450 
    
    local modelFrame = CreateFrame("Frame", nil, parentFrame, "BackdropTemplate")
    modelFrame:SetSize(parentFrame:GetWidth() - 20, modelHeight) 
    modelFrame:SetPoint("TOPLEFT", parentFrame, "TOPLEFT", 10, yOffset)  
    modelFrame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(modelFrame)
    })
    modelFrame:SetBackdropColor(MCL_SHADE("SURFACE_SUNKEN", 0.6))
    modelFrame:SetBackdropBorderColor(MCL_SHADE("BORDER_SUBTLE", 0.5))
    
    
    local mountModel = CreateFrame("PlayerModel", nil, modelFrame)
    
    mountModel:SetSize(modelFrame:GetWidth(), modelFrame:GetHeight())
    mountModel:SetPoint("CENTER", modelFrame, "CENTER", 0, 0)
    
    
    if mountInfo.creatureDisplayID and mountInfo.creatureDisplayID > 0 then
        
        mountModel:ClearModel()
        mountModel:SetDisplayInfo(0)
        
        
        C_Timer.After(0.1, function()
            mountModel:SetDisplayInfo(mountInfo.creatureDisplayID)
            
            
            mountModel:RefreshCamera()
                        
            
            mountModel:SetCamera(2)
            
            
            mountModel:SetSize(modelFrame:GetWidth(), modelFrame:GetHeight())
            
            
            mountModel:SetPosition(0, 0, 0)
            
            
            mountModel:SetFacing(0)

            
            mountModel:RefreshCamera()
        end)
        
        
        local isDragging = false
        local isPanning = false
        local lastCursorX, lastCursorY = 0, 0
        local posX, posY, posZ = 0, 0, 0
        
        
        mountModel:EnableMouse(true)
        mountModel:SetScript("OnMouseDown", function(self, button)
            if button == "LeftButton" then
                isDragging = true
                lastCursorX = select(1, GetCursorPosition())
            elseif button == "RightButton" then
                isPanning = true
                lastCursorX, lastCursorY = GetCursorPosition()
            end
            if isDragging or isPanning then
                self:SetScript("OnUpdate", function(self)
                    local currentX, currentY = GetCursorPosition()
                    if isDragging then
                        local deltaX = currentX - lastCursorX
                        local sensitivity = 0.01
                        local currentFacing = self:GetFacing()
                        self:SetFacing(currentFacing + (deltaX * sensitivity))
                        lastCursorX = currentX
                    end
                    if isPanning then
                        local scale = UIParent:GetEffectiveScale()
                        local deltaX = (currentX - lastCursorX) / scale
                        local deltaY = (currentY - lastCursorY) / scale
                        local panSpeed = 0.01
                        posY = posY + deltaX * panSpeed   
                        posZ = posZ + deltaY * panSpeed    
                        self:SetPosition(posX, posY, posZ)
                        lastCursorX, lastCursorY = currentX, currentY
                    end
                end)
            end
        end)
        
        mountModel:SetScript("OnMouseUp", function(self, button)
            if button == "LeftButton" then
                isDragging = false
            elseif button == "RightButton" then
                isPanning = false
            elseif button == "MiddleButton" then
                
                posX, posY, posZ = 0, 0, 0
                currentZoom = 1.0
                self:SetPosition(0, 0, 0)
                self:SetFacing(0)
                self:SetCamDistanceScale(1.0)
            end
            if not isDragging and not isPanning then
                self:SetScript("OnUpdate", nil)
            end
        end)
        
        
        mountModel:SetScript("OnLeave", function(self)
            isDragging = false
            isPanning = false
            self:SetScript("OnUpdate", nil)
        end)
        
        
        local currentZoom = 1.0
        local zoomMin, zoomMax, zoomStep = 0.3, 3.0, 0.15
        mountModel:EnableMouseWheel(true)
        mountModel:SetScript("OnMouseWheel", function(self, delta)
            currentZoom = currentZoom - (delta * zoomStep)
            currentZoom = math.max(zoomMin, math.min(zoomMax, currentZoom))
            self:SetCamDistanceScale(currentZoom)
        end)
        
        
        local modelControlsText = modelFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        modelControlsText:SetPoint("BOTTOM", mountModel, "BOTTOM", 0, -25)
        modelControlsText:SetText(L["LMB: rotate | RMB: pan | Scroll: zoom | MMB: reset"])
        modelControlsText:SetTextColor(MCL_SHADE("TEXT_ACCENT", 0.8))
    else
        
        local largeIconFrame = CreateFrame("Frame", nil, modelFrame)
        largeIconFrame:SetSize(128, 128)
        largeIconFrame:SetPoint("CENTER", modelFrame, "CENTER", 0, 0)
        
        local largeIcon = largeIconFrame:CreateTexture(nil, "ARTWORK")
        largeIcon:SetPoint("CENTER", largeIconFrame, "CENTER", 0, 0)
        largeIcon:SetSize(120, 120)
        largeIcon:SetTexture(mountInfo.icon)
        
        
        local noModelText = modelFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        noModelText:SetPoint("BOTTOM", largeIconFrame, "BOTTOM", 0, -15)
        noModelText:SetText(L["3D Model not available"])
        noModelText:SetTextColor(MCL_SHADE("TEXT_ACCENT", 0.8))
    end
    
    yOffset = yOffset - modelHeight
    contentHeight = contentHeight + modelHeight
    end 
    
    
    parentFrame:SetHeight(contentHeight + 40)
end




function MountCard:ShowMountCard(mountData, anchorFrame)
    if not mountData then
        return
    end

    
    if not MCL_mainFrame or not MCL_mainFrame:IsVisible() then
        return
    end
    
    local card = self:CreateMountCard()
    if not card then
        return
    end
    
    
    card.currentMountID = mountData.mountID or mountData.id
    card.currentAnchorFrame = anchorFrame
    card.notesExpanded = false  
    
    
    card:ClearAllPoints()
    card:SetPoint("TOPLEFT", MCL_mainFrame, "TOPRIGHT", 10, 0)
    
    
    self:CreateMountCardContent(card.scrollChild, mountData)
    
    
    if card.ensureHook then
        card.ensureHook()
    end
    
    
    card:Show()
    
    return card
end




function MountCard:HideMountCard()
    if MCL_MountCard then
        MCL_MountCard:Hide()
    end
end




function MountCard:ResizeMountCard()
    if not MCL_MountCard then
        return
    end
    
    
    local cardWidth, cardHeight = GetMountCardDimensions()
    
    
    MCL_MountCard:SetSize(cardWidth, cardHeight)
    
    
    if MCL_MountCard.titleFrame then
        MCL_MountCard.titleFrame:SetSize(cardWidth - 20, 30)
    end
    
    if MCL_MountCard.headerFrame then
        MCL_MountCard.headerFrame:SetSize(cardWidth - 20, 1)
    end
    
    if MCL_MountCard.scrollChild then
        MCL_MountCard.scrollChild:SetSize(cardWidth - 20, cardHeight - 80)
    end
end




function MountCard:IsMountCardVisible()
    return MCL_MountCard and MCL_MountCard:IsVisible()
end




function MountCard:ShowMountCardOnHover(mountData, anchorFrame, delay)
    
    if not MCL_SETTINGS or not MCL_SETTINGS.enableMountCardHover then
        return
    end

    
    if not MCL_mainFrame or not MCL_mainFrame:IsVisible() then
        return
    end
    
    
    if hoverTimer then
        hoverTimer:Cancel()
        hoverTimer = nil
    end
    
    
    currentHoveredMount = mountData
    currentAnchorFrame = anchorFrame
    
    
    local showDelay = delay or 0.2  
    
    
    if showDelay <= 0.05 then
        self:ShowMountCard(mountData, anchorFrame)
        return
    end
    
    hoverTimer = C_Timer.NewTimer(showDelay, function()
        
        if currentHoveredMount and currentHoveredMount.mountID == mountData.mountID
           and MCL_mainFrame and MCL_mainFrame:IsVisible() then
            self:ShowMountCard(mountData, anchorFrame)
        end
        hoverTimer = nil
    end)
end




function MountCard:ShowMountCardInstant(mountData, anchorFrame)
    return self:ShowMountCardOnHover(mountData, anchorFrame, 0)
end




function MountCard:HideMountCardOnHover()
    
    if hoverTimer then
        hoverTimer:Cancel()
        hoverTimer = nil
    end
    
    
    currentHoveredMount = nil
    currentAnchorFrame = nil
    
    
    self:HideMountCard()
end




function MountCard:ToggleMountCard(mountData, anchorFrame)
    if self:IsMountCardVisible() and MCL_MountCard.currentMountID == (mountData.mountID or mountData.id) then
        self:HideMountCard()
    else
        self:ShowMountCard(mountData, anchorFrame)
    end
end


MCLcore.MountCard.Show = function(mountData, anchorFrame)
    return MountCard:ShowMountCard(mountData, anchorFrame)
end

MCLcore.MountCard.Hide = function()
    return MountCard:HideMountCard()
end

MCLcore.MountCard.Toggle = function(mountData, anchorFrame)
    return MountCard:ToggleMountCard(mountData, anchorFrame)
end

MCLcore.MountCard.ShowOnHover = function(mountData, anchorFrame, delay)
    return MountCard:ShowMountCardOnHover(mountData, anchorFrame, delay)
end

MCLcore.MountCard.ShowInstant = function(mountData, anchorFrame)
    return MountCard:ShowMountCardInstant(mountData, anchorFrame)
end

MCLcore.MountCard.HideOnHover = function()
    return MountCard:HideMountCardOnHover()
end

MCLcore.MountCard.Resize = function()
    return MountCard:ResizeMountCard()
end

MCLcore.MountCard.IsVisible = function()
    return MountCard:IsMountCardVisible()
end
