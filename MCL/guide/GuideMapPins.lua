









local _, MCLcore = ...
local L = MCLcore.L or {}
local Guide = MCL_GUIDE

Guide.MapPins = Guide.MapPins or {}
local Pins = Guide.MapPins


Pins.activeWaypoint = nil    
Pins.dataPins = {}           


function Pins:PinMount(mountData)
    if not mountData or not mountData.coords then return end

    
    
    
    
    local currentMap = Guide:GetCurrentMapID()
    local best, bestFallback = nil, nil

    for _, wp in ipairs(mountData.coords) do
        if wp.x and wp.y then
            local spent, doneToday = Guide:GetWaypointState(wp)
            if not spent then
                if doneToday then
                    if not bestFallback or wp.m == currentMap then
                        bestFallback = wp
                    end
                elseif wp.m == currentMap then
                    best = wp
                    break
                elseif not best then
                    best = wp
                end
            end
        end
    end

    best = best or bestFallback

    if not best then
        
        print("|cFF1FB7EBMCL|r " .. string.format(L["Guide: No exact coordinates available for %s"], mountData.mountName or mountData.name))
        return
    end

    
    local mapPoint = UiMapPoint.CreateFromCoordinates(best.m, best.x / 100, best.y / 100)
    C_Map.SetUserWaypoint(mapPoint)
    C_SuperTrack.SetSuperTrackedUserWaypoint(true)
    
    
    
    C_Timer.After(0, function()
        C_Map.SetUserWaypoint(mapPoint)
        C_SuperTrack.SetSuperTrackedUserWaypoint(true)
    end)

    self.activeWaypoint = {
        mapID   = best.m,
        x       = best.x,
        y       = best.y,
        spellId = mountData.spellId,
        name    = mountData.mountName or mountData.name,
    }

    
    local npcInfo = best.n and (" — " .. best.n) or ""
    print("|cFF1FB7EBMCL|r " .. string.format(L["Guide: Waypoint set for %s%s at %s"], mountData.mountName or mountData.name, npcInfo, string.format("%.1f, %.1f", best.x, best.y)))
end


function Pins:ClearWaypoint()
    if self.activeWaypoint then
        C_Map.ClearUserWaypoint()
        self.activeWaypoint = nil
    end
end




Pins._sectionCache = nil

function Pins:GetSectionInfo(journalMountID)
    if not journalMountID then return nil, nil end

    
    if not self._sectionCache then
        self._sectionCache = {}
        if MCLcore and MCLcore.sectionNames then
            for _, section in ipairs(MCLcore.sectionNames) do
                if section.mounts and section.mounts.categories then
                    for _, catData in pairs(section.mounts.categories) do
                        if catData.mounts then
                            for _, rawId in ipairs(catData.mounts) do
                                local resolved
                                if type(rawId) == "string" and rawId:sub(1, 1) == "m" then
                                    resolved = tonumber(rawId:sub(2))
                                elseif type(rawId) == "number" then
                                    
                                    local ok, name = pcall(C_MountJournal.GetMountInfoByID, rawId)
                                    if ok and name then
                                        resolved = rawId
                                    else
                                        
                                        local mid = C_MountJournal.GetMountFromItem(rawId)
                                        if mid and mid ~= 0 then
                                            resolved = mid
                                        elseif C_MountJournal.GetMountFromSpell then
                                            mid = C_MountJournal.GetMountFromSpell(rawId)
                                            if mid and mid ~= 0 then resolved = mid end
                                        end
                                    end
                                end
                                if resolved and not self._sectionCache[resolved] then
                                    self._sectionCache[resolved] = {
                                        section  = section.name,
                                        category = catData.name,
                                    }
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    local info = self._sectionCache[journalMountID]
    if info then
        return info.section, info.category
    end
    return nil, nil
end









local MINI_CARD_WIDTH = 320
local miniCardFrame = nil
local miniCardLines = {}   







local COLOR_COLLECTED   = { 0.30, 1.00, 0.30 }
local COLOR_UNCOLLECTED = { 1.00, 0.40, 0.40 }
local COLOR_ACH_DONE    = { 0.30, 1.00, 0.30 }
local COLOR_HINT        = { 0.45, 0.65, 0.45 }
local COLOR_QUEST       = { 1.00, 0.90, 0.30 }
local COLOR_DESC        = { 0.85, 0.85, 0.30 }
local COLOR_ITEM        = { 0.60, 0.80, 1.00 }
local COLOR_BMAH        = { 0.90, 0.70, 0.30 }
local COLOR_DIFF        = { 0.90, 0.65, 0.30 }

local COLOR_TITLE, COLOR_METHOD, COLOR_LABEL, COLOR_VALUE, COLOR_GOLD
local COLOR_REP, COLOR_ACH, COLOR_NOTE, COLOR_ORIGIN, COLOR_SEPARATOR
local COLOR_SOURCE, COLOR_SECTION_HDR

local function RefreshCardPalette()
    local P = MCL_COLORS
    COLOR_TITLE       = P.TEXT_ACCENT
    COLOR_METHOD      = P.TEXT_ACCENT
    COLOR_SECTION_HDR = P.TEXT_ACCENT
    COLOR_LABEL       = P.TEXT_LABEL
    COLOR_VALUE       = P.TEXT_VALUE
    COLOR_GOLD        = P.TEXT_GOLD
    COLOR_REP         = P.TEXT_ACCENT_BRIGHT
    COLOR_ACH         = P.TEXT_HIGHLIGHT
    COLOR_NOTE        = P.TEXT_BODY
    COLOR_ORIGIN      = P.TEXT_MUTED
    COLOR_SOURCE      = P.TEXT_MUTED
    COLOR_SEPARATOR   = P.DIVIDER
end
RefreshCardPalette()





local pinNotesCache = nil

local function BuildPinNotesCache()
    if pinNotesCache then return end
    pinNotesCache = { byMountID = {}, byKey = {} }
    if not MCLcore or not MCLcore.mountNotes then return end
    for ref, note in pairs(MCLcore.mountNotes) do
        if not note or note == "" then 
        else
            
            local numRef = (type(ref) == "number") and ref or tonumber(ref)
            if numRef then
                pinNotesCache.byKey[numRef] = note
            end
            
            local jid = nil
            if type(ref) == "string" and string.sub(ref, 1, 1) == "m" then
                jid = tonumber(string.sub(ref, 2))
            elseif numRef then
                
                local ok, mid = pcall(C_MountJournal.GetMountFromItem, numRef)
                if ok and mid and mid ~= 0 then
                    jid = mid
                end
            end
            if jid then
                pinNotesCache.byMountID[jid] = note
            end
        end
    end
end


local function GetPinMountNote(data)
    BuildPinNotesCache()
    if not pinNotesCache then return nil end

    
    if data.mountID and pinNotesCache.byMountID[data.mountID] then
        return pinNotesCache.byMountID[data.mountID]
    end

    
    if data.itemId and pinNotesCache.byKey[data.itemId] then
        return pinNotesCache.byKey[data.itemId]
    end

    
    if data.spellId and pinNotesCache.byKey[data.spellId] then
        return pinNotesCache.byKey[data.spellId]
    end

    return nil
end


local function CleanNoteText(text)
    if not text then return nil end
    
    text = text:gsub("%{%{npc:%d+,([^}]+)%}%}", "%1")
    
    text = text:gsub("%{%{m:(%d+),%s*([%d%.]+),%s*([%d%.]+)%}%}", function(mapId, x, y)
        
        local mapInfo = C_Map.GetMapInfo(tonumber(mapId))
        local zoneName = mapInfo and mapInfo.name
        if zoneName then
            return zoneName .. " (" .. x .. ", " .. y .. ")"
        end
        return "(" .. x .. ", " .. y .. ")"
    end)
    
    text = text:gsub("%{%{m:%d+,([^}]+)%}%}", "%1")
    
    text = text:gsub("%{%{item:(%d+)%}%}", function(id)
        local itemName = C_Item.GetItemInfo(tonumber(id))
        if itemName then return "[" .. itemName .. "]" end
        return "[Item " .. id .. "]"
    end)
    return text
end


local function FormatGold(copperAmount)
    if not copperAmount or copperAmount <= 0 then return nil end
    local gold = math.floor(copperAmount / 10000)
    if gold >= 1000 then
        return string.format("%s,%03dg", math.floor(gold / 1000), gold % 1000)
    elseif gold >= 1 then
        return tostring(gold) .. "g"
    else
        return tostring(copperAmount) .. "c"
    end
end


local function GetMiniCard()
    if miniCardFrame then return miniCardFrame end

    local f = CreateFrame("Frame", "MCL_MiniMountCard", UIParent, "BackdropTemplate")
    f:SetFrameStrata("TOOLTIP")
    f:SetFrameLevel(9000)
    f:SetClampedToScreen(true)
    f:EnableMouse(false)
    f:SetSize(MINI_CARD_WIDTH, 100)
    f:Hide()

    f:SetBackdrop({
        bgFile   = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(f),
    })
    f:SetBackdropColor(MCL_SHADE("SURFACE_SUNKEN", 0.96))
    f:SetBackdropBorderColor(MCL_SHADE("BORDER_ACCENT_DIM", 0.80))

    
    f.accent = f:CreateTexture(nil, "OVERLAY")
    f.accent:SetHeight(1)
    f.accent:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -1)
    f.accent:SetPoint("TOPRIGHT", f, "TOPRIGHT", -1, -1)
    f.accent:SetColorTexture(MCL_SHADE("BORDER_ACCENT", 0.60))

    
    f.headerBg = f:CreateTexture(nil, "BACKGROUND", nil, 1)
    f.headerBg:SetPoint("TOPLEFT", f, "TOPLEFT", 1, -2)
    f.headerBg:SetPoint("TOPRIGHT", f, "TOPRIGHT", -1, -2)
    f.headerBg:SetHeight(36)
    f.headerBg:SetColorTexture(MCL_SHADE("SURFACE_WINDOW", 0.98))

    
    f.mountIcon = f:CreateTexture(nil, "ARTWORK")
    f.mountIcon:SetSize(28, 28)
    f.mountIcon:SetPoint("TOPLEFT", f, "TOPLEFT", 8, -6)

    
    f.mountName = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    f.mountName:SetPoint("LEFT", f.mountIcon, "RIGHT", 8, 1)
    f.mountName:SetPoint("RIGHT", f, "RIGHT", -80, 0)
    f.mountName:SetJustifyH("LEFT")
    f.mountName:SetWordWrap(false)

    
    f.collectedBadge = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.collectedBadge:SetPoint("RIGHT", f, "RIGHT", -8, 0)
    f.collectedBadge:SetPoint("TOP", f, "TOP", 0, -6)
    f.collectedBadge:SetJustifyH("RIGHT")

    
    f.headerSep = f:CreateTexture(nil, "OVERLAY")
    f.headerSep:SetHeight(1)
    f.headerSep:SetPoint("TOPLEFT", f, "TOPLEFT", 6, -38)
    f.headerSep:SetPoint("TOPRIGHT", f, "TOPRIGHT", -6, -38)
    f.headerSep:SetColorTexture(COLOR_SEPARATOR[1], COLOR_SEPARATOR[2], COLOR_SEPARATOR[3], 0.50)

    f.contentStartY = -42

    
    f.separators = {}

    miniCardFrame = f
    return f
end


local function AcquireLine(card, index)
    if miniCardLines[index] then
        miniCardLines[index]:Show()
        return miniCardLines[index]
    end
    local fs = card:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    miniCardLines[index] = fs
    return fs
end

local function HideLinesFrom(startIdx)
    for i = startIdx, #miniCardLines do
        miniCardLines[i]:Hide()
    end
end


local function AddInfoRow(card, lineIdx, yOff, label, value, labelColor, valueColor)
    local fs = AcquireLine(card, lineIdx)
    fs:ClearAllPoints()
    fs:SetPoint("TOPLEFT", card, "TOPLEFT", 10, yOff)
    fs:SetWidth(MINI_CARD_WIDTH - 20)
    local lHex = string.format("%02X%02X%02X", labelColor[1]*255, labelColor[2]*255, labelColor[3]*255)
    local vHex = string.format("%02X%02X%02X", valueColor[1]*255, valueColor[2]*255, valueColor[3]*255)
    fs:SetText("|cFF" .. lHex .. label .. ":|r  |cFF" .. vHex .. value .. "|r")
    local h = math.max(fs:GetStringHeight(), 12)
    return lineIdx + 1, yOff - h - 2
end


local function AddTextLine(card, lineIdx, yOff, text, color, indent)
    local fs = AcquireLine(card, lineIdx)
    fs:ClearAllPoints()
    fs:SetPoint("TOPLEFT", card, "TOPLEFT", indent or 10, yOff)
    fs:SetWidth(MINI_CARD_WIDTH - (indent or 10) - 10)
    fs:SetTextColor(color[1], color[2], color[3], 1)
    fs:SetText(text)
    local h = math.max(fs:GetStringHeight(), 12)
    return lineIdx + 1, yOff - h - 2
end


local function AddDivider(card, yOff, sepIndex)
    if not card.separators[sepIndex] then
        local tex = card:CreateTexture(nil, "ARTWORK")
        tex:SetHeight(1)
        card.separators[sepIndex] = tex
    end
    local tex = card.separators[sepIndex]
    tex:SetColorTexture(COLOR_SEPARATOR[1], COLOR_SEPARATOR[2], COLOR_SEPARATOR[3], 0.40)
    tex:ClearAllPoints()
    tex:SetPoint("TOPLEFT", card, "TOPLEFT", 10, yOff - 3)
    tex:SetPoint("TOPRIGHT", card, "TOPRIGHT", -10, yOff - 3)
    tex:Show()
    return yOff - 8
end

local function HideDividersFrom(startIdx)
    for i = startIdx, #(miniCardFrame and miniCardFrame.separators or {}) do
        if miniCardFrame.separators[i] then miniCardFrame.separators[i]:Hide() end
    end
end



local ShowStepMarkers, ReleaseStepMarkers, GetStepMarkerRects


local function PopulateMiniCard(card, data, waypoint)
    
    
    
    
    RefreshCardPalette()
    card:SetBackdropColor(MCL_SHADE("SURFACE_SUNKEN", 0.96))
    card:SetBackdropBorderColor(MCL_SHADE("BORDER_ACCENT_DIM", 0.80))
    card.accent:SetColorTexture(MCL_SHADE("BORDER_ACCENT", 0.60))
    card.headerBg:SetColorTexture(MCL_SHADE("SURFACE_WINDOW", 0.98))
    card.headerSep:SetColorTexture(COLOR_SEPARATOR[1], COLOR_SEPARATOR[2], COLOR_SEPARATOR[3], 0.50)

    
    if data.icon then
        card.mountIcon:SetTexture(data.icon)
        card.mountIcon:SetDesaturated(data.isCollected == true)
    else
        card.mountIcon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
    end
    card.mountIcon:Show()

    card.mountName:SetText(data.mountName or data.name or "Unknown")
    card.mountName:SetTextColor(COLOR_TITLE[1], COLOR_TITLE[2], COLOR_TITLE[3])

    if data.isCollected then
        card.collectedBadge:SetText("|cFF4CE04C" .. L["Collected"] .. "|r")
    else
        card.collectedBadge:SetText("|cFFFF6666" .. L["Not Collected"] .. "|r")
    end
    card.collectedBadge:Show()

    local li  = 1   
    local y   = card.contentStartY
    local sep = 1   

    
    local apiDesc, apiSource
    if data.mountID then
        local _, description, source = C_MountJournal.GetMountInfoExtraByID(data.mountID)
        apiDesc   = description and description ~= "" and description or nil
        apiSource = source and source ~= "" and source or nil
    end

    if apiDesc then
        li, y = AddTextLine(card, li, y, "\"" .. apiDesc .. "\"", COLOR_DESC, 10)
        y = y - 2
    end

    
    if apiDesc then
        y = AddDivider(card, y, sep); sep = sep + 1
    end

    
    local methodText = Guide:GetMethodText(data.method)
    if methodText and methodText ~= "Unknown" then
        li, y = AddInfoRow(card, li, y, L["Source"], methodText, COLOR_LABEL, COLOR_METHOD)
    end

    
    if data.chance then
        local chanceText = "1/" .. tostring(data.chance)
        if data.chance <= 20 then
            chanceText = chanceText .. "  " .. L["(rare!)"]
        end
        li, y = AddInfoRow(card, li, y, L["Drop Chance"], chanceText, COLOR_LABEL, COLOR_VALUE)
    end

    
    if data.lockBossName then
        li, y = AddInfoRow(card, li, y, L["Boss"], data.lockBossName, COLOR_LABEL, COLOR_GOLD)
    end

    
    if data.instanceDifficulties then
        local diffText = Guide:GetDifficultyText(data.instanceDifficulties)
        if diffText then
            li, y = AddInfoRow(card, li, y, L["Difficulty"], diffText, COLOR_LABEL, COLOR_DIFF)
        end
    end

    
    
    
    local npcName = waypoint and waypoint.n
    if not npcName and data.coords then
        for _, wp in ipairs(data.coords) do
            if wp.n then
                npcName = wp.n
                break
            end
        end
    end
    if npcName then
        li, y = AddInfoRow(card, li, y, L["NPC"], npcName, COLOR_LABEL, COLOR_VALUE)
    end

    
    
    
    local wpSpent, doneToday = Guide:GetWaypointState(waypoint)
    if doneToday then
        li, y = AddInfoRow(card, li, y, L["Status"], L["Already defeated today"], COLOR_LABEL, COLOR_ACH_DONE)
    elseif wpSpent then
        li, y = AddInfoRow(card, li, y, L["Status"], L["Already looted"], COLOR_LABEL, COLOR_ACH_DONE)
    end

    
    if data.itemId then
        local itemName, itemLink = C_Item.GetItemInfo(data.itemId)
        if itemName then
            li, y = AddInfoRow(card, li, y, L["Item"], itemLink or itemName, COLOR_LABEL, COLOR_ITEM)
        end
    end

    
    if data.rep then
        local repInfo = data.rep
        local label = repInfo.renown and L["Renown"] or L["Reputation"]
        local text = repInfo.factionName or L["Unknown"]
        if repInfo.levelName then
            text = text .. " — " .. repInfo.levelName
        end
        local liveText = Guide.Reputation and Guide.Reputation:GetStandingText(repInfo) or nil
        if liveText then
            text = text .. "  (" .. liveText .. ")"
        end
        li, y = AddInfoRow(card, li, y, label, text, COLOR_LABEL, COLOR_REP)
    end

    
    if data.vendorInfo then
        local vi = data.vendorInfo
        if vi[1] and type(vi[1]) == "table" then vi = vi[1] end
        local vendorText = vi.npc or L["Vendor"]
        if vi.x and vi.y then
            vendorText = vendorText .. string.format("  (%.1f, %.1f)", vi.x, vi.y)
        end
        li, y = AddInfoRow(card, li, y, L["Vendor"], vendorText, COLOR_LABEL, { 0.80, 0.70, 1.00 })
    end

    
    if data.spellId and MCL_GUIDE_CURRENCY_DATA then
        local costData = MCL_GUIDE_CURRENCY_DATA[data.spellId]
        if costData then
            local parts = {}
            for _, entry in ipairs(costData) do
                if entry.type == "gold" then
                    local gs = FormatGold(entry.amount)
                    if gs then table.insert(parts, gs) end
                elseif entry.type == "currency" and entry.id then
                    local info = C_CurrencyInfo.GetCurrencyInfo(entry.id)
                    if info and info.name then
                        local icon = info.iconFileID and ("|T" .. info.iconFileID .. ":14:14|t ") or ""
                        local current = info.quantity or 0
                        local needed = entry.amount
                        local progressColor = current >= needed and "4CE04C" or "FF6666"
                        local costStr = icon .. info.name .. "  |cFF" .. progressColor .. tostring(current) .. " / " .. tostring(needed) .. "|r"
                        table.insert(parts, costStr)
                    else
                        table.insert(parts, tostring(entry.amount) .. " " .. L["Currency"])
                    end
                end
            end
            if #parts > 0 then
                li, y = AddInfoRow(card, li, y, L["Cost"], table.concat(parts, ", "), COLOR_LABEL, COLOR_GOLD)
            end
        end
    end

    
    if data.achievementId then
        local _, achName, _, achCompleted = GetAchievementInfo(data.achievementId)
        if achName then
            local achColor = achCompleted and COLOR_ACH_DONE or COLOR_ACH
            local achStatus = achCompleted and (" " .. L["(Done)"]) or ""
            li, y = AddInfoRow(card, li, y, L["Achievement"], achName .. achStatus, COLOR_LABEL, achColor)
        end
    end

    
    if data.questInfo then
        local qi = data.questInfo
        local questText = qi.quest or L["Quest"]
        if qi.npc then
            questText = questText .. "  " .. string.format(L["(from %s)"], qi.npc)
        end
        li, y = AddInfoRow(card, li, y, L["Quest"], questText, COLOR_LABEL, COLOR_QUEST)
    end

    
    if data.blackMarket then
        li, y = AddInfoRow(card, li, y, L["BMAH"], L["Available on Black Market AH"], COLOR_LABEL, COLOR_BMAH)
    end

    
    local sec, cat = Pins:GetSectionInfo(data.mountID)
    if sec then
        local origin = L[sec]
        if cat then origin = origin .. " > " .. L[cat] end
        li, y = AddInfoRow(card, li, y, L["Origin"], origin, COLOR_LABEL, COLOR_ORIGIN)
    end

    
    
    
    if waypoint and waypoint.steps and #waypoint.steps > 0 then
        y = AddDivider(card, y, sep); sep = sep + 1
        li, y = AddTextLine(card, li, y, L["Extra Steps:"], COLOR_SECTION_HDR, 10)
        local anyLocated = false
        for i, step in ipairs(waypoint.steps) do
            li, y = AddTextLine(card, li, y, i .. ". " .. (step.t or ""), COLOR_NOTE, 14)
            if step.x and step.y then anyLocated = true end
        end
        if anyLocated then
            li, y = AddTextLine(card, li, y, L["Numbered markers on the map show these spots."], COLOR_HINT, 14)
        end
        li, y = AddTextLine(card, li, y, L["Left-click for a step-by-step tracker."], COLOR_HINT, 14)
    end

    
    local note = GetPinMountNote(data)
    if note then
        y = AddDivider(card, y, sep); sep = sep + 1

        li, y = AddTextLine(card, li, y, L["How to Get:"], COLOR_SECTION_HDR, 10)

        
        local cleanNote = CleanNoteText(note)
        if cleanNote then
            cleanNote = cleanNote:gsub("^\n+", "")
            cleanNote = cleanNote:gsub("\n\n+", "\n\n")
        end

        
        local MAX_NOTE_LEN = 500
        if cleanNote and #cleanNote > MAX_NOTE_LEN then
            
            local cutPoint = cleanNote:find("%.", MAX_NOTE_LEN - 60)
            if cutPoint and cutPoint <= MAX_NOTE_LEN + 20 then
                cleanNote = cleanNote:sub(1, cutPoint) .. " ..."
            else
                cleanNote = cleanNote:sub(1, MAX_NOTE_LEN) .. "..."
            end
        end

        if cleanNote and cleanNote ~= "" then
            
            local paragraphs = {}
            for para in (cleanNote .. "\n"):gmatch("([^\n]+)\n") do
                local trimmed = para:match("^%s*(.-)%s*$")
                if trimmed and trimmed ~= "" then
                    table.insert(paragraphs, trimmed)
                end
            end
            if #paragraphs == 0 then
                
                li, y = AddTextLine(card, li, y, cleanNote, COLOR_NOTE, 14)
            else
                for i, para in ipairs(paragraphs) do
                    li, y = AddTextLine(card, li, y, para, COLOR_NOTE, 14)
                    if i < #paragraphs then
                        y = y - 3  
                    end
                end
            end
        end
    end

    
    do
        local debugParts = {}
        if data.mountID then table.insert(debugParts, L["Mount"] .. ": " .. tostring(data.mountID)) end
        if data.spellId then table.insert(debugParts, L["Spell"] .. ": " .. tostring(data.spellId)) end
        if data.itemId  then table.insert(debugParts, L["Item"] .. ": " .. tostring(data.itemId))  end
        if #debugParts > 0 then
            li, y = AddTextLine(card, li, y, table.concat(debugParts, "  |  "), {0.45, 0.45, 0.45}, 10)
        end
    end

    
    y = AddDivider(card, y, sep); sep = sep + 1
    li, y = AddTextLine(card, li, y, L["Click to set waypoint | Right-click for mount card"], COLOR_HINT, 10)
    
    if data.coords and #data.coords > 1 then
        li, y = AddTextLine(card, li, y, L["Shift-click to route the whole set"], COLOR_HINT, 10)
    end

    
    HideLinesFrom(li)
    HideDividersFrom(sep)

    
    local totalHeight = math.abs(y) + 10
    card:SetHeight(math.max(totalHeight, 60))
end








local CARD_GAP = 5
local CARD_ANCHORS = {
    { point = "BOTTOMLEFT",  rel = "TOPRIGHT",    xs =  1, ys = -1 },
    { point = "BOTTOMRIGHT", rel = "TOPLEFT",     xs = -1, ys = -1 },
    { point = "TOPLEFT",     rel = "BOTTOMRIGHT", xs =  1, ys =  1 },
    { point = "TOPRIGHT",    rel = "BOTTOMLEFT",  xs = -1, ys =  1 },
}

local function RectOverlap(l1, b1, r1, t1, l2, b2, r2, t2)
    local w = math.min(r1, r2) - math.max(l1, l2)
    local h = math.min(t1, t2) - math.max(b1, b2)
    if w <= 0 or h <= 0 then return 0 end
    return w * h
end

local function PositionMiniCard(card, pinFrame)
    card:ClearAllPoints()

    local pl, pb = pinFrame:GetLeft(), pinFrame:GetBottom()
    if not pl or not pb then
        
        card:SetPoint("BOTTOMLEFT", pinFrame, "TOPRIGHT", CARD_GAP, -CARD_GAP)
        return
    end

    local ps = pinFrame:GetEffectiveScale()
    local cs = card:GetEffectiveScale()
    local pL, pB = pl * ps, pb * ps
    local pR = (pl + pinFrame:GetWidth()) * ps
    local pT = (pb + pinFrame:GetHeight()) * ps

    local cw, ch = card:GetWidth() * cs, card:GetHeight() * cs
    local gap    = CARD_GAP * cs

    local us = UIParent:GetEffectiveScale()
    local sw, sh = UIParent:GetWidth() * us, UIParent:GetHeight() * us

    local markers = GetStepMarkerRects and GetStepMarkerRects() or nil

    local best, bestScore
    for _, a in ipairs(CARD_ANCHORS) do
        
        local l = (a.xs > 0) and (pR + gap) or (pL - gap - cw)
        
        
        local b = (a.ys < 0) and (pT - gap) or (pB + gap - ch)
        local r, t = l + cw, b + ch

        local score = 0
        if markers then
            for _, m in ipairs(markers) do
                score = score + RectOverlap(l, b, r, t, m.l, m.b, m.r, m.t)
            end
        end
        
        
        score = score + ((cw * ch) - RectOverlap(l, b, r, t, 0, 0, sw, sh)) * 2

        if not bestScore or score < bestScore then
            best, bestScore = a, score
            if score == 0 then break end
        end
    end

    best = best or CARD_ANCHORS[1]
    card:SetPoint(best.point, pinFrame, best.rel,
        CARD_GAP * best.xs, CARD_GAP * best.ys)
end

local function ShowMiniCard(pinFrame, data, waypoint)
    local card = GetMiniCard()
    PopulateMiniCard(card, data, waypoint)
    
    if ShowStepMarkers then ShowStepMarkers(waypoint) end
    PositionMiniCard(card, pinFrame)
    card:Show()
end

local function HideMiniCard()
    if miniCardFrame then
        miniCardFrame:Hide()
    end
    if ReleaseStepMarkers then ReleaseStepMarkers() end
end






local PIN_SIZE = 26
local PIN_STYLES = {
    
    NPC              = { PIN_SIZE, 0.64, 0.21, 0.93, L["Rare"],     0.78, 0.43, 1.00 },
    BOSS             = { PIN_SIZE, 0.90, 0.49, 0.13, L["Boss"],     1.00, 0.65, 0.20 },
    ZONE             = { PIN_SIZE, 0.64, 0.21, 0.93, L["Zone"],     0.78, 0.43, 1.00 },
    VENDOR           = { PIN_SIZE, 0.85, 0.72, 0.26, L["Vendor"], 1.00, 0.84, 0.30 },
    QUEST            = { PIN_SIZE, 0.98, 0.82, 0.00, L["Quest"],   1.00, 0.90, 0.30 },
    FISHING          = { PIN_SIZE, 0.30, 0.70, 0.90, L["Fish"],     0.40, 0.80, 1.00 },
    USE              = { PIN_SIZE, 0.50, 0.80, 0.50, L["Loot"],     0.55, 0.90, 0.55 },
    SPECIAL          = { PIN_SIZE, 0.90, 0.80, 0.20, L["Special"],0.95, 0.85, 0.30 },
    MINING           = { PIN_SIZE, 0.70, 0.55, 0.35, L["Mining"], 0.80, 0.65, 0.40 },
    COLLECTION       = { PIN_SIZE, 0.40, 0.75, 0.95, L["Collect"],0.50, 0.85, 1.00 },
    ARCH             = { PIN_SIZE, 0.75, 0.60, 0.40, L["Arch"],     0.85, 0.70, 0.45 },
    Treasure         = { PIN_SIZE, 0.85, 0.65, 0.13, L["Treasure"], 0.95, 0.75, 0.20 },
    Chest            = { PIN_SIZE, 0.85, 0.65, 0.13, L["Chest"],    0.95, 0.75, 0.20 },
    Dungeon          = { PIN_SIZE, 0.90, 0.49, 0.13, L["Dungeon"],  1.00, 0.65, 0.20 },
    ["Grand Hunt"]   = { PIN_SIZE, 0.64, 0.21, 0.93, L["Grand Hunt"], 0.78, 0.43, 1.00 },
    Reputation       = { PIN_SIZE, 0.20, 0.70, 0.50, L["Reputation"], 0.30, 0.85, 0.60 },
    ParagonReputation= { PIN_SIZE, 0.20, 0.70, 0.50, L["Reputation"], 0.30, 0.85, 0.60 },
}
local DEFAULT_STYLE  = { PIN_SIZE, 0.50, 0.50, 0.50, "",       0.60, 0.60, 0.60 }


local SLIDE_DURATION      = 0.18   
local SLIDE_DISTANCE_MULT = 1.4    


local CLUSTER_OVERLAP_MULT = 1.5   
local SPREAD_RADIUS_MULT   = 2.2   


local FindClusterPins, SpreadCluster, CollapseCluster, CollapseClusterImmediate
local spreadCluster = {}           
local spreadActive  = false
local clusterCollapseTimer = nil
local COLLAPSE_DIST_MULT   = 4.0   


local collapseAnchorPin = nil      
local collapseThreshMult = COLLAPSE_DIST_MULT
local singleSlidePin = nil         
local distanceWatcher = CreateFrame("Frame")
distanceWatcher:Hide()
distanceWatcher:SetScript("OnUpdate", function()
    local anchor = collapseAnchorPin
    if not anchor or not anchor:IsShown() then
        
        anchor = singleSlidePin
    end
    if not anchor then distanceWatcher:Hide() return end

    
    local pinScale = anchor:GetEffectiveScale()
    local pcx, pcy = anchor:GetCenter()
    if not pcx then distanceWatcher:Hide() return end
    local screenCX = pcx * pinScale
    local screenCY = pcy * pinScale
    local pinW = anchor:GetWidth() * pinScale
    local threshold = pinW * collapseThreshMult
    local threshSq = threshold * threshold

    
    local cx, cy = GetCursorPosition()
    local dx = cx - screenCX
    local dy = cy - screenCY

    if (dx * dx + dy * dy) > threshSq then
        if spreadActive then
            CollapseCluster()
        elseif singleSlidePin then
            HideMiniCard()
            singleSlidePin:ResetSingleSlide()
            singleSlidePin = nil
        end
        distanceWatcher:Hide()
    end
end)
















local FALLBACK_WQ_LEVEL = 2400   
local function CanvasLevel(canvas, offset)
    local wq
    local map = WorldMapFrame
    if map and map.GetPinFrameLevelsManager then
        local ok, mgr = pcall(map.GetPinFrameLevelsManager, map)
        if ok and mgr and mgr.GetValidFrameLevel then
            local ok2, lvl = pcall(mgr.GetValidFrameLevel, mgr, "PIN_FRAME_LEVEL_WORLD_QUEST")
            if ok2 and type(lvl) == "number" then wq = lvl end
        end
    end
    return (wq or FALLBACK_WQ_LEVEL) - 5 + offset
end


local pinPool = {}
local activePins = {}

local MCL_GuidePinMixin = {}

function MCL_GuidePinMixin:OnLoad()
    local canvas = self:GetParent()
    if canvas and canvas.GetFrameStrata then
        self:SetFrameStrata(canvas:GetFrameStrata())
    end
    self:SetFrameLevel(CanvasLevel(canvas, 2))
end

function MCL_GuidePinMixin:OnAcquired(mountData, waypoint)
    self.mountData = mountData
    self.waypoint  = waypoint

    
    
    if not self.visual then
        self.visual = CreateFrame("Button", nil, self)
        self.visual:EnableMouse(false)
        self.visual:RegisterForClicks("LeftButtonUp", "RightButtonDown")
        
        
        
        if self.visual.SetPropagateMouseClicks then
            self.visual:SetPropagateMouseClicks(false)
        end
        if self.visual.SetPropagateMouseMotion then
            self.visual:SetPropagateMouseMotion(false)
        end
    end
    self:SetScript("OnUpdate", nil)
    self._slidOut = false
    self._inCluster = false
    self:EnableMouse(true)                
    self.visual:EnableMouse(false)
    self.visual:SetScript("OnEnter", nil)
    self.visual:SetScript("OnLeave", nil)
    self.visual:SetScript("OnClick", nil)

    local style = PIN_STYLES[mountData.method]
    if not style then
        
        if mountData.rep then
            style = PIN_STYLES["Reputation"]
        elseif mountData.vendorInfo then
            style = PIN_STYLES["VENDOR"]
        end
    end
    style = style or DEFAULT_STYLE
    local scale = MCL_GUIDE_SETTINGS and MCL_GUIDE_SETTINGS.mapPinScale or 2.0
    local pinSize = math.floor(style[1] * scale + 0.5)

    
    self:SetSize(pinSize, pinSize)
    self.visual:SetSize(pinSize, pinSize)
    self.visual:ClearAllPoints()
    self.visual:SetPoint("CENTER")

    
    local bdr = math.max(2, math.floor(1.5 * scale + 0.5))
    if not self.borderTop then
        self.borderTop    = self.visual:CreateTexture(nil, "OVERLAY")
        self.borderBottom = self.visual:CreateTexture(nil, "OVERLAY")
        self.borderLeft   = self.visual:CreateTexture(nil, "OVERLAY")
        self.borderRight  = self.visual:CreateTexture(nil, "OVERLAY")
        self.borderTop:SetColorTexture(MCL_SHADE("HIGHLIGHT_WHITE", 1))
        self.borderBottom:SetColorTexture(MCL_SHADE("HIGHLIGHT_WHITE", 1))
        self.borderLeft:SetColorTexture(MCL_SHADE("HIGHLIGHT_WHITE", 1))
        self.borderRight:SetColorTexture(MCL_SHADE("HIGHLIGHT_WHITE", 1))
    end
    self.borderTop:ClearAllPoints()
    self.borderTop:SetPoint("TOPLEFT")
    self.borderTop:SetPoint("TOPRIGHT")
    self.borderTop:SetHeight(bdr)

    self.borderBottom:ClearAllPoints()
    self.borderBottom:SetPoint("BOTTOMLEFT")
    self.borderBottom:SetPoint("BOTTOMRIGHT")
    self.borderBottom:SetHeight(bdr)

    self.borderLeft:ClearAllPoints()
    self.borderLeft:SetPoint("TOPLEFT", self.visual, "TOPLEFT", 0, -bdr)
    self.borderLeft:SetPoint("BOTTOMLEFT", self.visual, "BOTTOMLEFT", 0, bdr)
    self.borderLeft:SetWidth(bdr)

    self.borderRight:ClearAllPoints()
    self.borderRight:SetPoint("TOPRIGHT", self.visual, "TOPRIGHT", 0, -bdr)
    self.borderRight:SetPoint("BOTTOMRIGHT", self.visual, "BOTTOMRIGHT", 0, bdr)
    self.borderRight:SetWidth(bdr)

    local br, bg, bb = style[2], style[3], style[4]
    self.borderTop:SetVertexColor(br, bg, bb)
    self.borderBottom:SetVertexColor(br, bg, bb)
    self.borderLeft:SetVertexColor(br, bg, bb)
    self.borderRight:SetVertexColor(br, bg, bb)

    
    if not self.icon then
        self.icon = self.visual:CreateTexture(nil, "ARTWORK")
    end
    self.icon:ClearAllPoints()
    self.icon:SetPoint("TOPLEFT", self.visual, "TOPLEFT", bdr, -bdr)
    self.icon:SetPoint("BOTTOMRIGHT", self.visual, "BOTTOMRIGHT", -bdr, bdr)

    if mountData.icon then
        self.icon:SetTexture(mountData.icon)
    else
        self.icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
    end

    
    if not self.badge then
        self.badge = self.visual:CreateFontString(nil, "OVERLAY")
        self.badge:SetPoint("BOTTOM", self.visual, "BOTTOM", 0, -2)
    end
    local badgeFontSize = math.max(9, math.floor(9 * scale + 0.5))
    self.badge:SetFont(STANDARD_TEXT_FONT, badgeFontSize, "OUTLINE")
    local label = style[5]
    if label and label ~= "" then
        self.badge:SetText(label)
        self.badge:SetTextColor(style[6], style[7], style[8], 1)
        self.badge:Show()
    else
        self.badge:SetText("")
        self.badge:Hide()
    end

    
    
    
    
    if not self.guideStar then
        self.guideStar = self.visual:CreateTexture(nil, "OVERLAY", nil, 2)
    end
    local hasSteps = waypoint and waypoint.steps and #waypoint.steps > 0
        and MCL_GUIDE_SETTINGS.showGuideStar ~= false
    if hasSteps then
        
        
        local starSize = math.max(24, math.floor(pinSize * 0.90 + 0.5))
        self.guideStar:ClearAllPoints()
        self.guideStar:SetPoint("CENTER", self.visual, "TOPRIGHT", -3, -3)
        self.guideStar:SetSize(starSize, starSize)
        if not self.guideStar:SetAtlas("PetJournal-FavoritesIcon") then
            self.guideStar:SetTexture("Interface\\Common\\FavoritesIcon")
        end
        self.guideStar:Show()
    else
        self.guideStar:Hide()
    end

    
    
    
    
    
    
    local spent, doneToday = Guide:GetWaypointState(waypoint)
    if mountData.isCollected or doneToday or spent then
        self.icon:SetDesaturated(true)
        self.icon:SetAlpha(0.5)
        self.borderTop:SetAlpha(0.4)
        self.borderBottom:SetAlpha(0.4)
        self.borderLeft:SetAlpha(0.4)
        self.borderRight:SetAlpha(0.4)
        if self.badge then self.badge:SetAlpha(0.5) end
        self.guideStar:SetAlpha(0.5)
    else
        self.icon:SetDesaturated(false)
        self.icon:SetAlpha(1.0)
        self.borderTop:SetAlpha(1.0)
        self.borderBottom:SetAlpha(1.0)
        self.borderLeft:SetAlpha(1.0)
        self.borderRight:SetAlpha(1.0)
        if self.badge then self.badge:SetAlpha(1.0) end
        self.guideStar:SetAlpha(1.0)
    end

    
    local dotSize = math.max(6, math.floor(6 * scale + 0.5))
    if not self.dot then
        self.dot = self:CreateTexture(nil, "ARTWORK")
        self.dot:SetPoint("CENTER")
    end
    self.dot:SetSize(dotSize, dotSize)
    self.dot:SetColorTexture(br, bg, bb, 0.9)
    self.dot:Hide()

    
    if not self.line then
        self.line = self:CreateLine(nil, "BACKGROUND")
        self.line:SetThickness(2)
    end
    self.line:SetColorTexture(br, bg, bb, 0.45)
    self.line:ClearAllPoints()
    self.line:SetStartPoint("CENTER", self)          
    self.line:SetEndPoint("CENTER", self.visual)     
    self.line:Hide()
end

function MCL_GuidePinMixin:OnReleased()
    self.mountData = nil
    self.waypoint = nil
    self:SetScript("OnUpdate", nil)
    self._slidOut = false
    self._inCluster = false
    self._singleSlide = false
    self:EnableMouse(true)
    if self.visual then
        self.visual:EnableMouse(false)
        self.visual:SetScript("OnEnter", nil)
        self.visual:SetScript("OnLeave", nil)
        self.visual:SetScript("OnClick", nil)
        self.visual:ClearAllPoints()
        self.visual:SetPoint("CENTER")
    end
    if self.dot then self.dot:Hide() end
    if self.line then self.line:Hide() end
    if self.guideStar then self.guideStar:Hide() end
end




local function HasOtherPinsUnderneath(self)
    local scale = self:GetEffectiveScale()
    local cx, cy = self:GetCenter()
    if not cx then return false end
    cx, cy = cx * scale, cy * scale
    local half = (self:GetWidth() * scale) / 2

    local scrollChild = WorldMapFrame and WorldMapFrame.ScrollContainer
                        and WorldMapFrame.ScrollContainer.Child
    if not scrollChild then return false end

    local children = { scrollChild:GetChildren() }
    for _, child in ipairs(children) do
        if child ~= self and not child.mountData
           and child:IsShown() and child:IsMouseEnabled() then
            local cw, ch = child:GetWidth(), child:GetHeight()
            
            if cw < 100 and ch < 100 then
                local cs = child:GetEffectiveScale()
                local ccx, ccy = child:GetCenter()
                if ccx then
                    ccx, ccy = ccx * cs, ccy * cs
                    local cHalf = (cw * cs) / 2
                    local dx = cx - ccx
                    local dy = cy - ccy
                    if (dx * dx + dy * dy) < ((half + cHalf) * (half + cHalf)) then
                        return true
                    end
                end
            end
        end
    end
    return false
end

function MCL_GuidePinMixin:OnMouseEnter()
    if not self.mountData then return end

    
    if self._singleSlide or self._inCluster then
        if clusterCollapseTimer then
            clusterCollapseTimer:Cancel()
            clusterCollapseTimer = nil
        end
        return
    end

    
    if clusterCollapseTimer then
        clusterCollapseTimer:Cancel()
        clusterCollapseTimer = nil
    end

    
    if spreadActive then
        CollapseClusterImmediate()
    end

    
    local cluster = FindClusterPins(self)

    if #cluster <= 1 then
        
        if not HasOtherPinsUnderneath(self) then
            ShowMiniCard(self, self.mountData, self.waypoint)
            return
        end

        
        self._singleSlide = true
        singleSlidePin = self
        self.visual:EnableMouse(true)
        self.visual:SetScript("OnEnter", function()
            ShowMiniCard(self.visual, self.mountData, self.waypoint)
        end)
        self.visual:SetScript("OnLeave", function()
            HideMiniCard()
        end)
        self.visual:SetScript("OnClick", function(_, button)
            self:OnClick(button)
        end)

        
        collapseAnchorPin = self
        distanceWatcher:Show()

        self:SlideVisual(-1, 0, self:GetWidth() * SLIDE_DISTANCE_MULT, function()
            
            self:EnableMouse(false)
        end)
    else
        
        SpreadCluster(cluster, self)
    end
end

function MCL_GuidePinMixin:OnMouseLeave()
    HideMiniCard()

    if self._inCluster then
        
        return
    end

    if self._singleSlide then
        
        return
    end

    self:SlideVisualBack()
end

function MCL_GuidePinMixin:ResetSingleSlide()
    if not self._singleSlide then return end
    self._singleSlide = false
    singleSlidePin = nil
    collapseAnchorPin = nil
    distanceWatcher:Hide()
    self:EnableMouse(true)
    self.visual:EnableMouse(false)
    self.visual:SetScript("OnEnter", nil)
    self.visual:SetScript("OnLeave", nil)
    self.visual:SetScript("OnClick", nil)
    self:SlideVisualBack()
end


function MCL_GuidePinMixin:SlideVisual(dx, dy, dist, onComplete)
    if self._slidOut then return end
    self._slidOut = true
    self._slideDist = dist
    self._slideDX = dx
    self._slideDY = dy

    if self.dot then self.dot:Show() end
    if self.line then self.line:Show() end

    local elapsed = 0
    local vis = self.visual
    self:SetScript("OnUpdate", function(_, dt)
        elapsed = elapsed + dt
        local t = math.min(elapsed / SLIDE_DURATION, 1)
        t = 1 - (1 - t) * (1 - t)  

        local offset = dist * t
        vis:ClearAllPoints()
        vis:SetPoint("CENTER", self, "CENTER", dx * offset, dy * offset)

        if t >= 1 then
            self:SetScript("OnUpdate", nil)
            if onComplete then onComplete() end
        end
    end)
end

function MCL_GuidePinMixin:SlideVisualBack()
    if not self._slidOut then return end
    self._slidOut = false

    local startDist = self._slideDist or 0
    local dx = self._slideDX or -1
    local dy = self._slideDY or 0

    if startDist == 0 then
        if self.dot then self.dot:Hide() end
        return
    end

    local elapsed = 0
    local vis = self.visual
    self:SetScript("OnUpdate", function(_, dt)
        elapsed = elapsed + dt
        local t = math.min(elapsed / SLIDE_DURATION, 1)
        t = t * t  

        local offset = startDist * (1 - t)
        vis:ClearAllPoints()
        vis:SetPoint("CENTER", self, "CENTER", dx * offset, dy * offset)

        if t >= 1 then
            self:SetScript("OnUpdate", nil)
            vis:ClearAllPoints()
            vis:SetPoint("CENTER")
            if self.dot then self.dot:Hide() end
            if self.line then self.line:Hide() end
        end
    end)
end



FindClusterPins = function(hoveredPin)
    local hx, hy = hoveredPin._canvasX, hoveredPin._canvasY
    if not hx then return { hoveredPin } end
    local comp = hoveredPin:GetScale()
    if comp <= 0 then comp = 1 end
    local threshold = hoveredPin:GetWidth() * comp * CLUSTER_OVERLAP_MULT
    local threshSq  = threshold * threshold
    local cluster = {}
    for _, pin in ipairs(activePins) do
        if pin:IsShown() and pin._canvasX then
            local ddx = pin._canvasX - hx
            local ddy = pin._canvasY - hy
            if (ddx * ddx + ddy * ddy) <= threshSq then
                cluster[#cluster + 1] = pin
            end
        end
    end
    return cluster
end

SpreadCluster = function(cluster, triggerPin)
    spreadActive = true
    wipe(spreadCluster)

    local n = #cluster
    local refPin  = cluster[1]
    local dist    = refPin:GetWidth() * SPREAD_RADIUS_MULT

    
    collapseAnchorPin = refPin
    distanceWatcher:Show()

    
    for i, pin in ipairs(cluster) do
        pin._inCluster = true
        spreadCluster[#spreadCluster + 1] = pin

        
        pin:EnableMouse(false)

        
        pin.visual:EnableMouse(true)
        pin.visual:SetFrameLevel(pin:GetFrameLevel() + 1)

        
        pin.visual:SetScript("OnEnter", function()
            if clusterCollapseTimer then
                clusterCollapseTimer:Cancel()
                clusterCollapseTimer = nil
            end
            ShowMiniCard(pin.visual, pin.mountData, pin.waypoint)
        end)
        pin.visual:SetScript("OnLeave", function()
            HideMiniCard()
        end)
        pin.visual:SetScript("OnClick", function(_, button)
            pin:OnClick(button)
        end)

        
        local angle = (math.pi / 2) + (math.pi * (i - 1)) / math.max(n - 1, 1)
        local dx = math.cos(angle)
        local dy = math.sin(angle)
        pin:SlideVisual(dx, dy, dist)
    end

    
    if triggerPin and triggerPin.visual and triggerPin.mountData then
        ShowMiniCard(triggerPin.visual, triggerPin.mountData, triggerPin.waypoint)
    end
end

CollapseCluster = function()
    spreadActive = false
    distanceWatcher:Hide()
    for _, pin in ipairs(spreadCluster) do
        pin._inCluster = false
        pin:EnableMouse(true)
        pin.visual:EnableMouse(false)
        pin.visual:SetScript("OnEnter", nil)
        pin.visual:SetScript("OnLeave", nil)
        pin.visual:SetScript("OnClick", nil)
        pin:SlideVisualBack()
    end
    wipe(spreadCluster)
end

CollapseClusterImmediate = function()
    spreadActive = false
    distanceWatcher:Hide()
    if clusterCollapseTimer then
        clusterCollapseTimer:Cancel()
        clusterCollapseTimer = nil
    end
    for _, pin in ipairs(spreadCluster) do
        pin._inCluster = false
        pin._slidOut = false
        pin:SetScript("OnUpdate", nil)
        pin:EnableMouse(true)
        pin.visual:EnableMouse(false)
        pin.visual:SetScript("OnEnter", nil)
        pin.visual:SetScript("OnLeave", nil)
        pin.visual:SetScript("OnClick", nil)
        if pin.visual then
            pin.visual:ClearAllPoints()
            pin.visual:SetPoint("CENTER")
        end
        if pin.dot then pin.dot:Hide() end
        if pin.line then pin.line:Hide() end
        if pin.guideStar then pin.guideStar:Hide() end
    end
    wipe(spreadCluster)
end

function MCL_GuidePinMixin:OnClick(button)
    if not self.mountData then return end
    if button == "RightButton" then
        HideMiniCard()
        
        if Guide.MapPanel and Guide.MapPanel.ShowMountCard then
            Guide.MapPanel:ShowMountCard(self.mountData)
        elseif MCLcore and MCLcore.MountCard and MCLcore.MountCard.Show then
            local mountID = self.mountData.mountID
            if mountID then
                local card = MCLcore.MountCard.Show({
                    mountID = mountID,
                    id      = mountID,
                }, WorldMapFrame)
                if card then
                    card:ClearAllPoints()
                    card:SetPoint("TOPLEFT", WorldMapFrame, "TOPRIGHT", 4, 0)
                    card:SetFrameStrata("FULLSCREEN_DIALOG")
                    card:SetFrameLevel(500)
                end
            end
        end
    else
        
        
        
        if IsShiftKeyDown() and Guide.StepTracker
           and self.mountData.coords and #self.mountData.coords > 1 then
            if Guide.StepTracker:ShowRoute(self.mountData) then
                HideMiniCard()
                return
            end
        end

        
        
        
        local wp = self.waypoint
        if wp and wp.steps and #wp.steps > 0 and Guide.StepTracker then
            if Guide.StepTracker:Show(self.mountData, wp) then
                HideMiniCard()
                return
            end
        end
        Pins:PinMount(self.mountData)
    end
end


local dataProvider = nil




local ZOOM_DAMPING = 0.25

local function ReleasePins()
    HideMiniCard()
    
    if spreadActive then
        CollapseClusterImmediate()
    end
    for _, pin in ipairs(activePins) do
        pin:Hide()
        pin:ClearAllPoints()
        pin:SetScript("OnUpdate", nil)
        pin._slidOut = false
        pin._inCluster = false
        pin:EnableMouse(true)
        if pin.visual then
            pin.visual:EnableMouse(false)
            pin.visual:SetScript("OnEnter", nil)
            pin.visual:SetScript("OnLeave", nil)
            pin.visual:SetScript("OnClick", nil)
            pin.visual:ClearAllPoints()
            pin.visual:SetPoint("CENTER")
        end
        if pin.dot then pin.dot:Hide() end
        if pin.line then pin.line:Hide() end
        if pin.guideStar then pin.guideStar:Hide() end
        pin.mountData = nil
        pin:SetScale(1)
        table.insert(pinPool, pin)
    end
    wipe(activePins)
end

local function AcquirePin(canvas)
    local pin = table.remove(pinPool)
    if not pin then
        pin = CreateFrame("Button", nil, canvas)

        
        for k, v in pairs(MCL_GuidePinMixin) do
            pin[k] = v
        end
        pin:OnLoad()

        pin:RegisterForClicks("LeftButtonUp", "RightButtonDown")
        pin:SetScript("OnEnter", pin.OnMouseEnter)
        pin:SetScript("OnLeave", pin.OnMouseLeave)
        pin:SetScript("OnClick", pin.OnClick)

        
        
        
        
        
        
        
    end
    
    
    pin:SetFrameStrata(canvas:GetFrameStrata())
    pin:SetFrameLevel(CanvasLevel(canvas, 2))
    pin:Show()
    table.insert(activePins, pin)
    return pin
end










local function GetPinScaleCompensation(canvas)
    local canvasScale = canvas and canvas:GetScale() or 1
    if canvasScale <= 0 then canvasScale = 1 end
    local exponent = 1 - ZOOM_DAMPING
    return 1 / (canvasScale ^ exponent)
end








local stepMarkerPool    = {}
local activeStepMarkers = {}
local STEP_MARKER_COLOR = { 0.95, 0.75, 0.20 }   

ReleaseStepMarkers = function()
    for _, mk in ipairs(activeStepMarkers) do
        mk:Hide()
        mk:ClearAllPoints()
        table.insert(stepMarkerPool, mk)
    end
    wipe(activeStepMarkers)
end



GetStepMarkerRects = function()
    if #activeStepMarkers == 0 then return nil end
    local rects = {}
    for _, mk in ipairs(activeStepMarkers) do
        local l, b = mk:GetLeft(), mk:GetBottom()
        if l and b then
            local s  = mk:GetEffectiveScale()
            local cx = (l + mk:GetWidth() / 2) * s
            local halfW = math.max(mk:GetWidth() * s, mk.label:GetStringWidth() * s) / 2
            local labelH = mk.label:GetText() ~= "" and (mk.label:GetStringHeight() * s + s) or 0
            rects[#rects + 1] = {
                l = cx - halfW,
                r = cx + halfW,
                b = b * s - labelH,
                t = (b + mk:GetHeight()) * s,
            }
        end
    end
    return rects
end

local function AcquireStepMarker(canvas)
    local mk = table.remove(stepMarkerPool)
    if not mk then
        mk = CreateFrame("Frame", nil, canvas)
        mk:EnableMouse(false)

        mk.border = mk:CreateTexture(nil, "BACKGROUND")
        mk.border:SetAllPoints()
        mk.border:SetColorTexture(MCL_SHADE("SURFACE_SUNKEN", 0.95))

        mk.fill = mk:CreateTexture(nil, "ARTWORK")
        mk.fill:SetPoint("TOPLEFT", 1, -1)
        mk.fill:SetPoint("BOTTOMRIGHT", -1, 1)
        mk.fill:SetColorTexture(STEP_MARKER_COLOR[1], STEP_MARKER_COLOR[2], STEP_MARKER_COLOR[3], 0.95)

        mk.num = mk:CreateFontString(nil, "OVERLAY")
        mk.num:SetPoint("CENTER")
        mk.num:SetTextColor(unpack(MCL_COLORS.TEXT_INVERSE))

        mk.label = mk:CreateFontString(nil, "OVERLAY")
        mk.label:SetPoint("TOP", mk, "BOTTOM", 0, -1)
        mk.label:SetTextColor(STEP_MARKER_COLOR[1], STEP_MARKER_COLOR[2], STEP_MARKER_COLOR[3], 1)
    end
    mk:SetParent(canvas)
    mk:SetFrameStrata(canvas:GetFrameStrata())
    mk:SetFrameLevel(CanvasLevel(canvas, 1))   
    mk:Show()
    table.insert(activeStepMarkers, mk)
    return mk
end



local function CollectStepSpots(steps)
    if not steps then return nil end
    local spots = {}
    for i, step in ipairs(steps) do
        if step.x and step.y then
            spots[#spots + 1] = { i = i, x = step.x, y = step.y, n = step.n, m = step.m }
        end
        if step.spots then
            for _, alt in ipairs(step.spots) do
                spots[#spots + 1] = { i = i, x = alt.x, y = alt.y, n = alt.n, m = alt.m }
            end
        end
    end
    if #spots == 0 then return nil end
    return spots
end

ShowStepMarkers = function(waypoint)
    ReleaseStepMarkers()

    if not waypoint then return end
    if MCL_GUIDE_SETTINGS.showStepMarkers == false then return end
    local spots = CollectStepSpots(waypoint.steps)
    if not spots then return end
    if not MCL_GUIDE_SETTINGS or not MCL_GUIDE_SETTINGS.showMapPins then return end
    if not WorldMapFrame or not WorldMapFrame:IsShown() then return end

    local canvas = WorldMapFrame:GetCanvas()
    local mapID  = WorldMapFrame:GetMapID()
    if not canvas or not mapID then return end

    local cw, ch  = canvas:GetWidth(), canvas:GetHeight()
    local comp    = GetPinScaleCompensation(canvas)
    local scale   = MCL_GUIDE_SETTINGS.mapPinScale or 2.0
    local size    = math.max(12, math.floor(11 * scale + 0.5))
    local numSize = math.max(8, math.floor(7 * scale + 0.5))
    local lblSize = math.max(8, math.floor(7 * scale + 0.5))

    for _, sp in ipairs(spots) do
        
        
        if sp.x and sp.y and (sp.m or waypoint.m) == mapID then
            local mk = AcquireStepMarker(canvas)
            mk:SetSize(size, size)
            mk:SetScale(comp)
            mk.num:SetFont(STANDARD_TEXT_FONT, numSize, "OUTLINE")
            mk.num:SetText(tostring(sp.i))
            mk.label:SetFont(STANDARD_TEXT_FONT, lblSize, "OUTLINE")
            mk.label:SetText(sp.n or "")

            local px = (sp.x / 100) * cw
            local py = -(sp.y / 100) * ch
            mk._canvasX, mk._canvasY = px, py
            mk:SetPoint("CENTER", canvas, "TOPLEFT", px / comp, py / comp)
        end
    end
end


local function UpdatePinScales()
    local canvas = activePins[1] and activePins[1]:GetParent()
                   or activeStepMarkers[1] and activeStepMarkers[1]:GetParent()
    if not canvas then return end
    local comp = GetPinScaleCompensation(canvas)
    for _, pin in ipairs(activePins) do
        pin:SetScale(comp)
        
        
        pin:ClearAllPoints()
        pin:SetPoint("CENTER", canvas, "TOPLEFT",
            pin._canvasX / comp, pin._canvasY / comp)
    end
    for _, mk in ipairs(activeStepMarkers) do
        mk:SetScale(comp)
        mk:ClearAllPoints()
        mk:SetPoint("CENTER", canvas, "TOPLEFT",
            mk._canvasX / comp, mk._canvasY / comp)
    end
end





local routeLines = {}
local routeLayer = nil












local function GetRouteLayer(canvas)
    if not routeLayer then
        routeLayer = CreateFrame("Frame", nil, canvas)
    end
    routeLayer:SetParent(canvas)
    routeLayer:SetAllPoints(canvas)
    routeLayer:SetFrameStrata(canvas:GetFrameStrata())
    routeLayer:SetFrameLevel(CanvasLevel(canvas, 4))
    routeLayer:Show()
    return routeLayer
end

local function ReleaseRouteLines()
    for _, line in ipairs(routeLines) do
        line:Hide()
    end
end

local function AcquireRouteLine(layer, index)
    local line = routeLines[index]
    if not line then
        line = layer:CreateLine(nil, "OVERLAY")
        routeLines[index] = line
    end
    line:Show()
    return line
end

local lastRouteDraw = {}

local function DrawRoutePath(canvas, mapID, canvasWidth, canvasHeight, scaleComp)
    lastRouteDraw = { mapID = mapID, reason = nil, stops = 0, drawn = 0 }

    if MCL_GUIDE_SETTINGS.showRoutePath == false then
        lastRouteDraw.reason = "setting off"
        return
    end

    local Tracker = Guide.StepTracker
    if not (Tracker and Tracker.GetRoute) then
        lastRouteDraw.reason = "tracker has no GetRoute"
        return
    end
    local stops, current, arrived = Tracker:GetRoute()
    if not stops then
        lastRouteDraw.reason = "no route on screen"
        return
    end
    lastRouteDraw.stops = #stops
    lastRouteDraw.current = current
    if #stops < 2 then
        lastRouteDraw.reason = "route has fewer than two stops"
        return
    end

    local layer = GetRouteLayer(canvas)

    local drawn = 0
    
    
    for i = 1, #stops do
        local a, b = stops[i], stops[i + 1] or stops[1]
        
        
        
        if a and b and a.m == mapID and b.m == mapID
            and a.x and a.y and b.x and b.y then
            drawn = drawn + 1
            local line = AcquireRouteLine(layer, drawn)

            line:SetStartPoint("TOPLEFT", layer,
                (a.x / 100) * canvasWidth, -(a.y / 100) * canvasHeight)
            line:SetEndPoint("TOPLEFT", layer,
                (b.x / 100) * canvasWidth, -(b.y / 100) * canvasHeight)

            
            
            
            
            
            line:SetThickness(2.5 * scaleComp)

            local walked = arrived and a.wp and arrived[a.wp]
            if i == current then
                line:SetColorTexture(MCL_SHADE("BORDER_ACCENT", 0.95))
            elseif walked then
                line:SetColorTexture(MCL_SHADE("BORDER_ACCENT", 0.45))
            else
                line:SetColorTexture(MCL_SHADE("BORDER_ACCENT", 0.50))
            end
        end
    end

    for i = drawn + 1, #routeLines do
        routeLines[i]:Hide()
    end

    lastRouteDraw.drawn = drawn
    if drawn == 0 then
        lastRouteDraw.reason = "no leg had both ends on this map"
    end
end







function Pins:RefreshRoutePath()
    if not Guide.ready then return end
    if not WorldMapFrame or not WorldMapFrame:IsShown() then return end

    local mapID = WorldMapFrame:GetMapID()
    local canvas = WorldMapFrame:GetCanvas()
    if not mapID or not canvas then return end

    ReleaseRouteLines()
    DrawRoutePath(canvas, mapID, canvas:GetWidth(), canvas:GetHeight(),
                  GetPinScaleCompensation(canvas))
end


function Pins:RouteDebug()
    print("|cFF1FB7EBMCL|r route path:")

    
    
    local Tracker = Guide.StepTracker
    if Tracker and Tracker.DebugState then
        local mode, shown, count, index = Tracker:DebugState()
        print(("  window: mode=%s shown=%s stops=%d index=%s"):format(
            tostring(mode), tostring(shown), count or 0, tostring(index)))
    else
        print("  window: |cFFFF6666StepTracker not loaded|r")
    end

    
    self:RefreshRoutePath()

    
    
    
    if Tracker and Tracker.GetRoute then
        local stops = Tracker:GetRoute()
        if stops then
            for i, stop in ipairs(stops) do
                print(("    %2d. %-28s m=%s (%.1f, %.1f)"):format(
                    i, stop.name or "?", tostring(stop.m), stop.x or 0, stop.y or 0))
            end
            if #stops >= 2 then
                print(("    closing leg: %s -> %s"):format(
                    stops[#stops].name or "?", stops[1].name or "?"))
            end
        end
    end

    local d = lastRouteDraw or {}
    print(("  map: %s   stops: %d   current: %s"):format(
        tostring(d.mapID), d.stops or 0, tostring(d.current)))
    print(("  legs drawn: %d"):format(d.drawn or 0))
    if d.reason then
        print(("  |cFFFFD100%s|r"):format(d.reason))
    end
    print(("  setting: %s   map open: %s"):format(
        tostring(MCL_GUIDE_SETTINGS.showRoutePath ~= false),
        tostring(WorldMapFrame and WorldMapFrame:IsShown())))
    if routeLayer then
        print(("  layer: strata=%s level=%d shown=%s"):format(
            routeLayer:GetFrameStrata(), routeLayer:GetFrameLevel(),
            tostring(routeLayer:IsShown())))
    else
        print("  layer: not created yet")
    end
end


local function PlacePin(canvas, rec, fx, fy, canvasWidth, canvasHeight, scaleComp, wp)
    local pin = AcquirePin(canvas)
    pin:OnAcquired(rec, wp)

    
    pin:SetScale(scaleComp)

    
    local px = fx * canvasWidth
    local py = -fy * canvasHeight
    pin._canvasX = px
    pin._canvasY = py

    
    
    pin:SetPoint("CENTER", canvas, "TOPLEFT",
        px / scaleComp, py / scaleComp)
end




local function IsRarePin(rec)
    if rec.method == "NPC" then return true end
    if rec.coords then
        for _, wp in ipairs(rec.coords) do
            if wp.dq then return true end
        end
    end
    return false
end


function Pins:RefreshPins()
    if not Guide.ready then return end
    if not WorldMapFrame or not WorldMapFrame:IsShown() then return end

    ReleasePins()
    ReleaseRouteLines()

    if not MCL_GUIDE_SETTINGS.showMapPins then return end

    local mapID = WorldMapFrame:GetMapID()
    if not mapID then return end

    local canvas = WorldMapFrame:GetCanvas()
    if not canvas then return end

    local canvasWidth  = canvas:GetWidth()
    local canvasHeight = canvas:GetHeight()
    local scaleComp = GetPinScaleCompensation(canvas)

    local showChildren = MCL_GUIDE_SETTINGS.showChildMapPins

    
    
    local childMapSet = {}
    for _, childID in ipairs(Guide:GetAllChildMapIDs(mapID)) do
        childMapSet[childID] = true
    end

    
    
    
    
    local aliasMapSet = {}
    for _, aliasID in ipairs(Guide:GetMapAliases(mapID)) do
        aliasMapSet[aliasID] = true
    end

    
    local mounts = Guide:GetMountsForZone(mapID, showChildren)
    for _, rec in ipairs(mounts) do
        
        
        if IsRarePin(rec) and MCL_GUIDE_SETTINGS.showRarePins == false then
            
        elseif rec.coords then
            for _, wp in ipairs(rec.coords) do
                
                
                if wp.x and wp.y and Guide:IsWaypointActive(wp) then
                    if wp.m == mapID or aliasMapSet[wp.m] then
                        
                        PlacePin(canvas, rec, wp.x / 100, wp.y / 100,
                                 canvasWidth, canvasHeight, scaleComp, wp)
                    elseif childMapSet[wp.m] then
                        
                        local continentID, worldPos = C_Map.GetWorldPosFromMapPos(wp.m,
                            CreateVector2D(wp.x / 100, wp.y / 100))
                        if continentID and worldPos then
                            local _, vec = C_Map.GetMapPosFromWorldPos(continentID, worldPos, mapID)
                            if vec then
                                local fx, fy = vec:GetXY()
                                if fx >= 0 and fx <= 1 and fy >= 0 and fy <= 1 then
                                    PlacePin(canvas, rec, fx, fy,
                                             canvasWidth, canvasHeight, scaleComp, wp)
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    
    DrawRoutePath(canvas, mapID, canvasWidth, canvasHeight, scaleComp)
end


local function ResyncCollectedAndRefresh()
    if MCLcore and MCLcore.MountCache and MCLcore.MountCache.InvalidateCollected then
        MCLcore.MountCache:InvalidateCollected()
    end
    Pins:RefreshPins()
    if Guide.ZonePanel and Guide.ZonePanel.Refresh then
        Guide.ZonePanel:Refresh()
    end
end


local hookFrame = CreateFrame("Frame")
hookFrame:RegisterEvent("PLAYER_LOGIN")
hookFrame:RegisterEvent("NEW_MOUNT_ADDED")
hookFrame:RegisterEvent("QUEST_TURNED_IN")
hookFrame:SetScript("OnEvent", function(_, event)
    if event == "NEW_MOUNT_ADDED" then
        
        
        C_Timer.After(0.1, ResyncCollectedAndRefresh)
        return
    end

    if event == "QUEST_TURNED_IN" then
        
        
        
        if WorldMapFrame and WorldMapFrame:IsShown() then
            C_Timer.After(0.2, function()
                Pins:RefreshPins()
                if Guide.ZonePanel and Guide.ZonePanel.Refresh then
                    Guide.ZonePanel:Refresh()
                end
            end)
        end
        return
    end

    
    
    
    
    
    C_Timer.After(6, ResyncCollectedAndRefresh)

    
    if WorldMapFrame then
        hooksecurefunc(WorldMapFrame, "OnMapChanged", function()
            C_Timer.After(0.1, function()
                Pins:RefreshPins()
            end)
        end)

        WorldMapFrame:HookScript("OnShow", function()
            C_Timer.After(0.1, function()
                Pins:RefreshPins()
            end)
        end)

        WorldMapFrame:HookScript("OnHide", function()
            HideMiniCard()
            ReleasePins()
            
            if MCLcore and MCLcore.MountCard and MCLcore.MountCard.Hide then
                MCLcore.MountCard.Hide()
            end
        end)

        
        local canvas = WorldMapFrame:GetCanvas()
        if canvas then
            hooksecurefunc(canvas, "SetScale", function()
                UpdatePinScales()
            end)
        end
    end
end)
