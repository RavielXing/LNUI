



























local _, MCLcore = ...
local L = MCLcore.L or {}
local Guide = MCL_GUIDE

Guide.StepTracker = Guide.StepTracker or {}
local Tracker = Guide.StepTracker


local WIDTH          = 340   
local MIN_WIDTH      = 260
local MAX_WIDTH      = 720
local PAD            = 8
local HEADER_H       = 28
local SUBTITLE_H     = 24
local NAV_H          = 24
local PROGRESS_H     = 16
local ROW_GAP        = 4
local GUTTER_W       = 20









local C_BAND_DONE    = { 0.105, 0.150, 0.115 }
local C_EDGE_DONE    = { 0.30, 0.68, 0.38 }

local C_WINDOW_BG, C_WINDOW_EDGE, C_HEADER_BG, C_STRIP_BG, C_DETAIL_BG
local C_BAND_CURRENT, C_BAND_PENDING, C_EDGE_CURRENT, C_EDGE_PENDING
local C_TITLE, C_HEADING, C_HEADING_DIM, C_DETAIL, C_ACCENT, C_MUTED

local function RefreshPalette()
    local P = MCL_COLORS
    C_WINDOW_BG    = { MCL_SHADE("SURFACE_SUNKEN", 0.96) }
    C_WINDOW_EDGE  = { MCL_SHADE("BORDER_DEFAULT", 1) }
    C_HEADER_BG    = { MCL_SHADE("SURFACE_HEADER", 1) }
    C_STRIP_BG     = { MCL_SHADE("SURFACE_WINDOW", 1) }
    C_DETAIL_BG    = { MCL_SHADE("SURFACE_PANEL", 0.95) }
    C_BAND_CURRENT = P.SURFACE_ACCENT
    C_BAND_PENDING = P.SURFACE_RAISED
    C_EDGE_CURRENT = P.BORDER_ACCENT_BRIGHT
    C_EDGE_PENDING = P.BORDER_DEFAULT
    C_TITLE        = P.TEXT_ACCENT
    C_HEADING      = P.TEXT_PRIMARY
    C_HEADING_DIM  = P.TEXT_BODY
    C_DETAIL       = P.TEXT_BODY
    C_ACCENT       = P.TEXT_ACCENT
    C_MUTED        = P.TEXT_MUTED
end
RefreshPalette()

local STAR = "|A:PetJournal-FavoritesIcon:12:12|a"


local frame       = nil
local rows        = {}
local mode        = nil    


local activeSteps = nil    
local activeWp    = nil    
local activeMount = nil    
local activeName  = nil    
local manualDone  = {}     
local trackedStep = nil    


local routeMount  = nil    
local routeStops  = nil    
local routeTotal  = 0      
local routeIndex  = 1      
local arrived     = {}     
local routePlan   = nil    
local arriveTicker = nil
local routeTracked = nil   
local routeReturn = nil    


local function HasItem(step)
    if not step.item then return false end
    local count = C_Item.GetItemCount(step.item, true)
    return count >= (step.count or 1)
end

local function HasAura(step)
    if not step.aura then return false end
    local auras = type(step.aura) == "table" and step.aura or { step.aura }
    for _, spellID in ipairs(auras) do
        if C_UnitAuras.GetPlayerAuraBySpellID(spellID) then return true end
    end
    return false
end




local function HasQuest(step)
    if not step.quest then return false end
    local quests = type(step.quest) == "table" and step.quest or { step.quest }
    for _, questID in ipairs(quests) do
        if C_QuestLog.IsQuestFlaggedCompleted(questID) then return true end
    end
    return false
end



local function IsStepDone(index, step, allDone)
    if allDone then return true end
    if manualDone[index] then return true end
    return HasItem(step) or HasAura(step) or HasQuest(step)
end




local function EvaluateSteps()
    if not activeSteps then return nil end

    local allDone = activeWp and select(1, Guide:GetWaypointState(activeWp)) or false

    local done = {}
    for i, step in ipairs(activeSteps) do
        done[i] = IsStepDone(i, step, allDone)
    end

    local lastDone = 0
    for i = #activeSteps, 1, -1 do
        if done[i] then lastDone = i; break end
    end
    for i = 1, lastDone do
        if not done[i] then
            done[i] = true
            manualDone[i] = true    
        end
    end

    local current
    for i = 1, #activeSteps do
        if not done[i] then current = i; break end
    end

    return done, current, allDone
end







local mapStretch = 1




local function Probe(mapID, x1, y1, x2, y2)
    local ok1, _, a = pcall(C_Map.GetWorldPosFromMapPos, mapID, CreateVector2D(x1, y1))
    local ok2, _, b = pcall(C_Map.GetWorldPosFromMapPos, mapID, CreateVector2D(x2, y2))
    if not (ok1 and ok2 and a and b) then return nil end
    local ax, ay = a:GetXY()
    local bx, by = b:GetXY()
    if not ax or not bx then return nil end
    local dx, dy = bx - ax, by - ay
    return math.sqrt(dx * dx + dy * dy)
end

local function SetMapStretch(mapID)
    mapStretch = 1
    if not mapID or not C_Map.GetWorldPosFromMapPos or not CreateVector2D then return end

    local across = Probe(mapID, 0.4, 0.5, 0.6, 0.5)
    local down   = Probe(mapID, 0.5, 0.4, 0.5, 0.6)
    if across and down and across > 0 and down > 0 then
        mapStretch = down / across
    end
end

local function Dist(ax, ay, bx, by)
    local dx = ax - bx
    local dy = (ay - by) * mapStretch
    return math.sqrt(dx * dx + dy * dy)
end












local function TwoOptLoop(path)
    local n = #path
    if n < 4 then return path end

    local improved, guard = true, 0
    while improved and guard < 40 do
        improved = false
        guard = guard + 1

        for i = 1, n - 1 do
            local a = path[i == 1 and n or i - 1]
            for j = i + 1, n do
                
                
                if not (i == 1 and j == n) then
                    local b = path[j == n and 1 or j + 1]
                    local before = Dist(a.x, a.y, path[i].x, path[i].y)
                                 + Dist(path[j].x, path[j].y, b.x, b.y)
                    local after  = Dist(a.x, a.y, path[j].x, path[j].y)
                                 + Dist(path[i].x, path[i].y, b.x, b.y)

                    if after < before - 0.0001 then
                        local lo, hi = i, j
                        while lo < hi do
                            path[lo], path[hi] = path[hi], path[lo]
                            lo, hi = lo + 1, hi - 1
                        end
                        improved = true
                    end
                end
            end
        end
    end
    return path
end




local function RotateToNearest(path, x, y)
    if not x or not y or #path < 2 then return path end

    local best, bestD = 1, math.huge
    for i, stop in ipairs(path) do
        local d = Dist(stop.x, stop.y, x, y)
        if d < bestD then best, bestD = i, d end
    end
    if best == 1 then return path end

    local n = #path
    local rotated = {}
    for k = 0, n - 1 do
        rotated[k + 1] = path[((best - 1 + k) % n) + 1]
    end
    for k = 1, n do path[k] = rotated[k] end
    return path
end




local function BuildRoute(mountData)
    local pool, total = {}, 0
    for _, wp in ipairs(mountData.coords or {}) do
        if wp.x and wp.y then
            total = total + 1
            
            
            
            local spent, doneToday = Guide:GetWaypointState(wp)
            if not spent and not doneToday then
                pool[#pool + 1] = {
                    wp       = wp,
                    m        = wp.m,
                    x        = wp.x,
                    y        = wp.y,
                    name     = wp.n or (mountData.mountName or mountData.name or "?"),
                    hasSteps = wp.steps and #wp.steps > 0,
                }
            end
        end
    end
    if #pool == 0 then return {}, total end

    
    
    local currentMap = Guide:GetCurrentMapID()
    local byMap, order = {}, {}
    for _, s in ipairs(pool) do
        local m = s.m or 0
        if not byMap[m] then byMap[m] = {}; order[#order + 1] = m end
        byMap[m][#byMap[m] + 1] = s
    end
    table.sort(order, function(a, b)
        if a == currentMap then return true end
        if b == currentMap then return false end
        return a < b
    end)

    local px, py
    if currentMap and byMap[currentMap] then
        local pos = C_Map.GetPlayerMapPosition(currentMap, "player")
        if pos then px, py = pos.x * 100, pos.y * 100 end
    end

    local route = {}
    for _, m in ipairs(order) do
        local stops = byMap[m]
        local cx, cy = px, py
        if not cx then
            
            
            local best = stops[1]
            for _, s in ipairs(stops) do
                if s.x < best.x then best = s end
            end
            cx, cy = best.x, best.y
        end

        
        local startX, startY = cx, cy
        SetMapStretch(m)

        local leg = {}
        while #stops > 0 do
            local bi, bd = 1, math.huge
            for i, s in ipairs(stops) do
                local d = Dist(s.x, s.y, cx, cy)
                if d < bd then bi, bd = i, d end
            end
            local pick = table.remove(stops, bi)
            leg[#leg + 1] = pick
            cx, cy = pick.x, pick.y
        end

        TwoOptLoop(leg)
        RotateToNearest(leg, startX, startY)
        for _, stop in ipairs(leg) do route[#route + 1] = stop end

        px, py = nil, nil   
    end

    return route, total
end


local function SetWaypoint(mapID, x, y)
    if not mapID or not x or not y then return false end

    
    if C_Map.CanSetUserWaypointOnMap and not C_Map.CanSetUserWaypointOnMap(mapID) then
        return false
    end

    local point = UiMapPoint.CreateFromCoordinates(mapID, x / 100, y / 100)
    C_Map.SetUserWaypoint(point)
    C_SuperTrack.SetSuperTrackedUserWaypoint(true)

    
    
    
    C_Timer.After(0, function()
        C_Map.SetUserWaypoint(point)
        C_SuperTrack.SetSuperTrackedUserWaypoint(true)
    end)
    return true
end

local function SetWaypointToStep(index, step)
    if not step or not step.x or not step.y then return false end
    if SetWaypoint(step.m or (activeWp and activeWp.m), step.x, step.y) then
        trackedStep = index
        return true
    end
    return false
end

local function SetWaypointToStop(stop)
    if not stop then return false end
    return SetWaypoint(stop.m, stop.x, stop.y)
end





local ARRIVE_YARDS = 40





local function AtStop(stop)
    if not stop then return false end

    local dist = C_Navigation and C_Navigation.GetDistance and C_Navigation.GetDistance()
    if type(dist) == "number" and dist > 0 then
        return dist <= ARRIVE_YARDS
    end

    local map = Guide.GetCurrentMapID and Guide:GetCurrentMapID()
    if not map or map ~= stop.m then return false end
    local pos = C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(map, "player")
    if not pos then return false end
    local px, py = pos:GetXY()
    if not px or not py then return false end
    return math.abs(px * 100 - stop.x) <= 1.0 and math.abs(py * 100 - stop.y) <= 1.0
end




local function NextUnvisited(from)
    for i = from, #(routeStops or {}) do
        local stop = routeStops[i]
        if stop and not arrived[stop.wp] then return i end
    end
    return nil
end



local function RedrawMap()
    if Guide.MapPins and Guide.MapPins.RefreshRoutePath then
        Guide.MapPins:RefreshRoutePath()
    end
    
    if Guide.RouteCompass and Guide.RouteCompass.Refresh then
        Guide.RouteCompass:Refresh()
    end
end




local function ReleaseRows()
    for _, row in ipairs(rows) do
        row:Hide()
    end
end

local function AcquireRow(index)
    if rows[index] then
        rows[index]:Show()
        return rows[index]
    end

    local row = CreateFrame("Button", nil, frame)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    row.band = row:CreateTexture(nil, "BACKGROUND")
    row.band:SetPoint("TOPLEFT")
    row.band:SetPoint("TOPRIGHT")

    row.detailBg = row:CreateTexture(nil, "BACKGROUND")
    row.detailBg:SetPoint("TOPLEFT", row.band, "BOTTOMLEFT")
    row.detailBg:SetPoint("BOTTOMRIGHT")
    row.detailBg:SetColorTexture(unpack(C_DETAIL_BG))

    row.hl = row:CreateTexture(nil, "ARTWORK")
    row.hl:SetAllPoints()
    row.hl:SetColorTexture(MCL_SHADE("HIGHLIGHT_WHITE", 0.06))
    row.hl:Hide()

    
    row.accent = row:CreateTexture(nil, "ARTWORK")
    row.accent:SetPoint("TOPLEFT")
    row.accent:SetPoint("BOTTOMLEFT")
    row.accent:SetWidth(3)

    
    
    
    row.gutter = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.gutter:SetPoint("TOPLEFT", row, "TOPLEFT", 8, -5)
    row.gutter:SetWidth(GUTTER_W - 4)
    row.gutter:SetJustifyH("RIGHT")

    row.heading = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.heading:SetPoint("TOPLEFT", row, "TOPLEFT", 8 + GUTTER_W, -5)
    row.heading:SetPoint("TOPRIGHT", row, "TOPRIGHT", -7, -5)
    row.heading:SetJustifyH("LEFT")
    row.heading:SetWordWrap(true)

    row.detail = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.detail:SetPoint("TOPLEFT", row.band, "BOTTOMLEFT", 8 + GUTTER_W, -3)
    row.detail:SetPoint("TOPRIGHT", row.band, "BOTTOMRIGHT", -7, -3)
    row.detail:SetJustifyH("LEFT")
    row.detail:SetWordWrap(true)
    row.detail:SetTextColor(unpack(C_DETAIL))

    row:SetScript("OnEnter", function(self)
        self.hl:Show()
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if self.kind == "route" then
            GameTooltip:AddLine(self.stop and self.stop.name or "", 1, 1, 1, true)
            GameTooltip:AddLine("|cFF00FF00" .. L["Click to set waypoint"] .. "|r")
            if self.stop and self.stop.hasSteps then
                GameTooltip:AddLine("|cFF888888" .. L["Right-click for this treasure's steps"] .. "|r")
            end
        else
            GameTooltip:AddLine(self.step and self.step.t or "", 1, 1, 1, true)
            if self.step and self.step.x and self.step.y then
                GameTooltip:AddLine("|cFF00FF00" .. L["Click to set waypoint"] .. "|r")
            end
            GameTooltip:AddLine("|cFF888888" .. L["Right-click to tick off"] .. "|r")
        end
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function(self)
        self.hl:Hide()
        GameTooltip:Hide()
    end)
    row:SetScript("OnClick", function(self, button)
        if self.kind == "route" then
            if button == "RightButton" then
                if self.stop and self.stop.hasSteps then
                    
                    
                    local back = routeMount
                    Tracker:Show(routeMount, self.stop.wp)
                    routeReturn = back
                    Tracker:Refresh()
                end
                return
            end
            SetWaypointToStop(self.stop)
            return
        end
        if button == "RightButton" then
            manualDone[self.index] = not manualDone[self.index]
            Tracker:Refresh()
            return
        end
        SetWaypointToStep(self.index, self.step)
    end)

    rows[index] = row
    return row
end


local function LayoutRow(row, yOff, state, number, heading, detail)
    local band, edge, headColor, gutColor
    if state == "done" then
        band, edge, headColor, gutColor = C_BAND_DONE, C_EDGE_DONE, C_HEADING_DIM, C_EDGE_DONE
    elseif state == "current" then
        band, edge, headColor, gutColor = C_BAND_CURRENT, C_EDGE_CURRENT, C_HEADING, C_EDGE_CURRENT
    else
        band, edge, headColor, gutColor = C_BAND_PENDING, C_EDGE_PENDING, C_HEADING_DIM, C_MUTED
    end

    row.band:SetColorTexture(band[1], band[2], band[3], 1)
    row.accent:SetColorTexture(edge[1], edge[2], edge[3], 1)

    
    row.gutter:SetText(state == "done" and "|A:common-icon-checkmark:10:10|a" or (number .. "."))
    row.gutter:SetTextColor(unpack(gutColor))

    row.heading:SetText(heading or "")
    row.heading:SetTextColor(unpack(headColor))
    local headH = math.max(row.heading:GetStringHeight(), 11) + 8
    row.band:SetHeight(headH)

    local total = headH
    if detail and detail ~= "" then
        row.detail:SetText(detail)
        row.detail:Show()
        row.detailBg:Show()
        total = total + math.max(row.detail:GetStringHeight(), 10) + 7
    else
        row.detail:SetText("")
        row.detail:Hide()
        row.detailBg:Hide()
    end

    row:SetHeight(total)
    row:ClearAllPoints()
    
    
    row:SetPoint("TOPLEFT", frame, "TOPLEFT", PAD, yOff)
    row:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -PAD, yOff)
    row:Show()
    return total
end


local function SavePosition()
    if not frame then return end
    local point, _, relPoint, x, y = frame:GetPoint()
    MCL_GUIDE_SETTINGS.stepTrackerAnchor = { point = point, relPoint = relPoint, x = x, y = y }
end

local function MakeStripButton(parent, text, width)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width or 20, NAV_H - 6)
    b.label = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    b.label:SetAllPoints()
    b.label:SetText(text)
    b.label:SetTextColor(unpack(C_ACCENT))
    b:SetScript("OnEnter", function(s) s.label:SetTextColor(unpack(MCL_COLORS.TEXT_PRIMARY)) end)
    b:SetScript("OnLeave", function(s) s.label:SetTextColor(unpack(C_ACCENT)) end)
    return b
end

local function GetFrame()
    if frame then return frame end
    RefreshPalette()

    local f = CreateFrame("Frame", "MCL_GuideStepTracker", UIParent, "BackdropTemplate")
    
    
    f:SetFrameStrata("FULLSCREEN_DIALOG")
    f:SetFrameLevel(700)
    f:SetToplevel(true)
    f:SetSize((MCL_GUIDE_SETTINGS and MCL_GUIDE_SETTINGS.guideWindowWidth) or WIDTH, 160)
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:SetResizable(true)
    
    
    
    if f.SetResizeBounds then
        f:SetResizeBounds(MIN_WIDTH, 80, MAX_WIDTH, 2000)
    end
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        SavePosition()
    end)
    f:Hide()

    f:SetBackdrop({
        bgFile   = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = MCL_PixelEdge(f),
    })
    f:SetBackdropColor(unpack(C_WINDOW_BG))
    f:SetBackdropBorderColor(unpack(C_WINDOW_EDGE))

    
    
    
    
    f.grip = CreateFrame("Button", nil, f)
    f.grip:SetPoint("RIGHT", f, "RIGHT", -1, 0)
    f.grip:SetSize(8, 44)
    f.grip:EnableMouse(true)

    f.gripMark = f.grip:CreateTexture(nil, "OVERLAY")
    f.gripMark:SetPoint("CENTER")
    f.gripMark:SetSize(2, 26)
    f.gripMark:SetColorTexture(MCL_SHADE("BORDER_ACCENT", 0.75))

    f.grip:SetScript("OnEnter", function(self)
        self:GetParent().gripMark:SetColorTexture(MCL_SHADE("BORDER_ACCENT", 1))
    end)
    f.grip:SetScript("OnLeave", function(self)
        if not self.sizing then
            self:GetParent().gripMark:SetColorTexture(MCL_SHADE("BORDER_ACCENT", 0.75))
        end
    end)
    
    
    
    f.grip:RegisterForDrag("LeftButton")
    f.grip:SetScript("OnDragStart", function(self)
        self.sizing = true
        self:GetParent():StartSizing("RIGHT")
    end)
    f.grip:SetScript("OnDragStop", function(self)
        self.sizing = nil
        local parent = self:GetParent()
        parent:StopMovingOrSizing()
        MCL_GUIDE_SETTINGS.guideWindowWidth = math.floor(parent:GetWidth() + 0.5)
        parent.gripMark:SetColorTexture(MCL_SHADE("BORDER_ACCENT", 0.75))
        
        
        Tracker:Refresh()
    end)

    
    f.headerBg = f:CreateTexture(nil, "BACKGROUND")
    f.headerBg:SetPoint("TOPLEFT", 1, -1)
    f.headerBg:SetPoint("TOPRIGHT", -1, -1)
    f.headerBg:SetHeight(HEADER_H)
    f.headerBg:SetColorTexture(unpack(C_HEADER_BG))

    f.brand = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    f.brand:SetPoint("TOP", f, "TOP", 0, -8)
    f.brand:SetText("M C L   G U I D E")
    f.brand:SetTextColor(unpack(C_TITLE))

    
    
    f.close = MakeStripButton(f, "\195\151", 20)   
    f.close:SetPoint("TOPRIGHT", -6, -5)
    f.close.label:SetTextColor(unpack(C_MUTED))
    f.close:SetScript("OnEnter", function(s) s.label:SetTextColor(unpack(MCL_COLORS.TEXT_DANGER)) end)
    f.close:SetScript("OnLeave", function(s) s.label:SetTextColor(unpack(C_MUTED)) end)
    f.close:SetScript("OnClick", function() Tracker:Hide() end)

    
    f.back = MakeStripButton(f, "<", 22)
    f.back:SetPoint("TOPLEFT", 5, -4)
    f.back:SetScript("OnClick", function()
        if routeReturn then Tracker:ShowRoute(routeReturn) end
    end)
    f.back:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(L["Route"], 1, 1, 1)
        GameTooltip:Show()
    end)
    f.back:SetScript("OnLeave", function() GameTooltip:Hide() end)
    f.back:Hide()

    
    f.subBg = f:CreateTexture(nil, "BACKGROUND")
    f.subBg:SetPoint("TOPLEFT", 1, -(HEADER_H + 1))
    f.subBg:SetPoint("TOPRIGHT", -1, -(HEADER_H + 1))
    f.subBg:SetHeight(SUBTITLE_H)
    f.subBg:SetColorTexture(unpack(C_STRIP_BG))

    f.icon = f:CreateTexture(nil, "ARTWORK")
    f.icon:SetSize(16, 16)
    f.icon:SetPoint("LEFT", f.subBg, "LEFT", PAD, 0)
    f.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    
    
    f.status = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.status:SetPoint("RIGHT", f.subBg, "RIGHT", -PAD, 0)
    f.status:SetJustifyH("RIGHT")
    f.status:SetTextColor(unpack(C_MUTED))

    f.subtitle = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.subtitle:SetPoint("LEFT", f.icon, "RIGHT", 6, 0)
    f.subtitle:SetPoint("RIGHT", f.status, "LEFT", -8, 0)
    f.subtitle:SetJustifyH("LEFT")
    f.subtitle:SetWordWrap(false)
    f.subtitle:SetTextColor(unpack(MCL_COLORS.TEXT_PRIMARY))

    
    f.navBg = f:CreateTexture(nil, "BACKGROUND")
    f.navBg:SetPoint("TOPLEFT", 1, -(HEADER_H + SUBTITLE_H + 1))
    f.navBg:SetPoint("TOPRIGHT", -1, -(HEADER_H + SUBTITLE_H + 1))
    f.navBg:SetHeight(NAV_H)
    f.navBg:SetColorTexture(unpack(MCL_COLORS.SURFACE_WINDOW))

    
    
    f.prev = MakeStripButton(f, "<", 22)
    f.prev:SetPoint("LEFT", f.navBg, "LEFT", PAD, 0)
    f.prev:SetScript("OnClick", function()
        if routeIndex > 1 then routeIndex = routeIndex - 1; Tracker:Refresh(); RedrawMap() end
    end)

    f.next = MakeStripButton(f, ">", 22)
    f.next:SetPoint("LEFT", f.prev, "RIGHT", 2, 0)
    f.next:SetScript("OnClick", function()
        if routeIndex < #(routeStops or {}) then routeIndex = routeIndex + 1; Tracker:Refresh(); RedrawMap() end
    end)

    f.position = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.position:SetPoint("LEFT", f.next, "RIGHT", 8, 0)
    f.position:SetJustifyH("LEFT")
    f.position:SetTextColor(unpack(C_MUTED))

    
    f.progress = CreateFrame("StatusBar", nil, f)
    f.progress:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    f.progress:GetStatusBarTexture():SetHorizTile(false)
    f.progress:SetStatusBarColor(0.25, 0.62, 0.32, 1)
    f.progress:SetHeight(PROGRESS_H)
    f.progress:SetPoint("BOTTOMLEFT", PAD, PAD - 2)
    f.progress:SetPoint("BOTTOMRIGHT", -PAD, PAD - 2)
    f.progress:SetMinMaxValues(0, 1)
    f.progress:SetValue(0)

    f.progressBg = f.progress:CreateTexture(nil, "BACKGROUND")
    f.progressBg:SetAllPoints()
    f.progressBg:SetColorTexture(unpack(MCL_COLORS.SURFACE_HOVER))

    f.progressText = f.progress:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    f.progressText:SetPoint("CENTER")
    f.progressText:SetTextColor(unpack(MCL_COLORS.TEXT_PRIMARY))

    local anchor = MCL_GUIDE_SETTINGS and MCL_GUIDE_SETTINGS.stepTrackerAnchor
    if anchor and anchor.point then
        f:SetPoint(anchor.point, UIParent, anchor.relPoint or anchor.point, anchor.x or 0, anchor.y or 0)
    else
        f:SetPoint("CENTER", UIParent, "CENTER", 300, 0)
    end

    f:SetScale((MCL_GUIDE_SETTINGS and MCL_GUIDE_SETTINGS.guideWindowScale) or 1.0)

    frame = f
    return f
end


function Tracker:SetScale(scale)
    scale = math.max(0.5, math.min(scale or 1.0, 2.0))
    MCL_GUIDE_SETTINGS.guideWindowScale = scale
    if frame then frame:SetScale(scale) end
    return scale
end

function Tracker:GetScale()
    return (MCL_GUIDE_SETTINGS and MCL_GUIDE_SETTINGS.guideWindowScale) or 1.0
end

function Tracker:ResetPosition()
    MCL_GUIDE_SETTINGS.stepTrackerAnchor = nil
    MCL_GUIDE_SETTINGS.guideWindowWidth = nil
    if frame then frame:SetWidth(WIDTH) end
    if frame then
        frame:ClearAllPoints()
        frame:SetPoint("CENTER", UIParent, "CENTER", 300, 0)
    end
end



local function ShowNavStrip(show)
    local f = frame
    f.navBg:SetShown(show)
    f.prev:SetShown(show)
    f.next:SetShown(show)
    f.position:SetShown(show)
end

local function ContentTop(navShown)
    return -(HEADER_H + SUBTITLE_H + (navShown and NAV_H or 0) + ROW_GAP + 2)
end



local function SetSubtitle(mountData, suffix)
    local f = frame
    local icon = mountData and mountData.icon
    f.icon:SetShown(icon ~= nil)
    if icon then f.icon:SetTexture(icon) end
    f.subtitle:ClearAllPoints()
    f.subtitle:SetPoint("LEFT", icon and f.icon or f.subBg, icon and "RIGHT" or "LEFT", icon and 6 or PAD, 0)
    f.subtitle:SetPoint("RIGHT", f.status, "LEFT", -8, 0)

    local name = mountData and (mountData.mountName or mountData.name) or ""
    if suffix and suffix ~= "" and suffix ~= name then
        name = name .. "  " .. MCL_HEX("TEXT_MUTED") .. suffix .. "|r"
    end
    f.subtitle:SetText(name)
end

local function SetProgress(done, total)
    local f = frame
    if total and total > 0 then
        f.progress:SetMinMaxValues(0, total)
        f.progress:SetValue(done)
        f.progressText:SetText(string.format("%d / %d", done, total))
        if done >= total then
            f.progress:SetStatusBarColor(0.30, 0.72, 0.38, 1)
        else
            f.progress:SetStatusBarColor(MCL_SHADE("BORDER_ACCENT", 1))
        end
        f.progress:Show()
    else
        f.progress:Hide()
    end
end


local function RefreshSteps()
    local done, current, allDone = EvaluateSteps()
    if not done then return end

    ReleaseRows()
    local f = frame
    f.back:SetShown(routeReturn ~= nil)
    ShowNavStrip(false)

    SetSubtitle(activeMount, activeName)

    local doneCount = 0
    for _, d in ipairs(done) do
        if d then doneCount = doneCount + 1 end
    end
    f.status:SetText(allDone and ("|cFF59B36A" .. L["Complete!"] .. "|r") or "")

    local y = ContentTop(false)
    local lastDetail
    for i, step in ipairs(activeSteps) do
        local row = AcquireRow(i)
        row.kind, row.index, row.step, row.stop = "steps", i, step, nil

        local state = done[i] and "done" or (i == current and "current" or "pending")

        
        
        local detail
        if step.n and step.x and step.y then
            detail = string.format("%s  (%.1f, %.1f)", step.n, step.x, step.y)
        elseif step.x and step.y then
            detail = string.format("(%.1f, %.1f)", step.x, step.y)
        end
        if detail and detail == lastDetail then
            detail = nil
        elseif detail then
            lastDetail = detail
        end

        y = y - LayoutRow(row, y, state, i, step.t or "", detail) - ROW_GAP
    end

    
    
    
    if current and trackedStep and trackedStep ~= current and done[trackedStep] then
        SetWaypointToStep(current, activeSteps[current])
    end

    SetProgress(doneCount, #activeSteps)
    f:SetHeight(math.abs(y) + PROGRESS_H + PAD * 2)
end



local function OutstandingKey(mountData)
    local keys = {}
    for _, wp in ipairs(mountData.coords or {}) do
        if wp.x and wp.y then
            local spent, doneToday = Guide:GetWaypointState(wp)
            if not spent and not doneToday then
                keys[#keys + 1] = string.format("%d:%.1f:%.1f", wp.m or 0, wp.x, wp.y)
            end
        end
    end
    table.sort(keys)
    return table.concat(keys, "|")
end





local announcedDry = {}

local function MountCollected(mountData)
    local mountID = mountData and (mountData.mountID
        or (mountData.spellId and Guide.spellToMount and Guide.spellToMount[mountData.spellId]))
    if not mountID then return false end
    local _, _, _, _, _, _, _, _, _, _, collected = C_MountJournal.GetMountInfoByID(mountID)
    return collected and true or false
end


local function TimeToReset()
    local secs
    if C_DateAndTime and C_DateAndTime.GetSecondsUntilDailyReset then
        local ok, value = pcall(C_DateAndTime.GetSecondsUntilDailyReset)
        if ok then secs = value end
    end
    if (not secs or secs <= 0) and GetQuestResetTime then
        local ok, value = pcall(GetQuestResetTime)
        if ok then secs = value end
    end
    if not secs or secs <= 0 then return nil end
    return SecondsToTime(secs, true), secs
end



local function AnnounceDry(mountData, pretty)
    local key = mountData and (mountData.spellId or mountData.name)
    if not key or announcedDry[key] then return end
    announcedDry[key] = true

    local name = (mountData.mountName or mountData.name or "?")
    if pretty then
        print(("|cFF1FB7EBMCL|r " .. L["No %s today - every rare is done. Next chance in %s."])
            :format(name, pretty))
    else
        print(("|cFF1FB7EBMCL|r " .. L["No %s today - every rare is done."]):format(name))
    end
end




local function RefreshRoute()
    
    
    
    
    
    
    local key = OutstandingKey(routeMount)
    if key ~= routePlan or not routeStops then
        local wasOn = routeStops and routeStops[routeIndex] and routeStops[routeIndex].wp
        routeStops, routeTotal = BuildRoute(routeMount)
        routePlan = key

        
        
        routeIndex = 1
        if wasOn then
            for i, stop in ipairs(routeStops) do
                if stop.wp == wasOn then routeIndex = i; break end
            end
        end
    end

    ReleaseRows()
    local f = frame
    f.back:Hide()

    local remaining = #routeStops
    routeIndex = math.max(1, math.min(routeIndex, math.max(remaining, 1)))

    
    if remaining > 0 and routeStops[routeIndex]
        and arrived[routeStops[routeIndex].wp] then
        routeIndex = NextUnvisited(routeIndex) or NextUnvisited(1) or routeIndex
    end

    SetSubtitle(routeMount)
    ShowNavStrip(remaining > 1)
    if remaining > 1 then
        f.position:SetText(string.format("%d / %d", routeIndex, remaining))
    end
    local gotIt = remaining == 0 and MountCollected(routeMount)
    local resetIn = (remaining == 0 and not gotIt) and TimeToReset() or nil

    if remaining > 0 then
        f.status:SetText(string.format(L["%d to go"], remaining))
    elseif gotIt then
        f.status:SetText("|cFF59B36A" .. L["Complete!"] .. "|r")
    else
        f.status:SetText("|cFFFFD100" .. L["No mount today"] .. "|r")
    end

    local y = ContentTop(remaining > 1)
    local stop = routeStops[routeIndex]

    
    
    if remaining == 0 and not gotIt then
        local row = AcquireRow(1)
        row.kind, row.index, row.step, row.stop = nil, nil, nil, nil
        y = y - LayoutRow(row, y, "done", 1, L["No mount today"],
                          resetIn and string.format(L["Try again in %s"], resetIn)
                                  or L["Try again after the daily reset"]) - ROW_GAP
        AnnounceDry(routeMount, resetIn)
    end

    if stop then
        local row = AcquireRow(1)
        row.kind, row.index, row.step, row.stop = "route", routeIndex, nil, stop

        local heading = stop.name
        if stop.hasSteps then heading = heading .. "  " .. STAR end

        y = y - LayoutRow(row, y, "current", routeIndex, heading,
                          string.format("(%.1f, %.1f)", stop.x, stop.y)) - ROW_GAP

        if routeTracked ~= stop.wp then
            SetWaypointToStop(stop)
            routeTracked = stop.wp
        end
    else
        routeTracked = nil
    end

    SetProgress(routeTotal - remaining, routeTotal)
    f:SetHeight(math.abs(y) + PROGRESS_H + PAD * 2)
end





local mapRedrawPending = false
local function RedrawMapSoon()
    if mapRedrawPending then return end
    if not (Guide.MapPins and Guide.MapPins.RefreshRoutePath) then return end
    mapRedrawPending = true
    C_Timer.After(0, function()
        mapRedrawPending = false
        if mode == "route" then Guide.MapPins:RefreshRoutePath() end
    end)
end

function Tracker:Refresh()
    if mode == "route" then RedrawMapSoon() end
    if Guide.RouteCompass and Guide.RouteCompass.Refresh then
        Guide.RouteCompass:Refresh()
    end
    if not frame or not frame:IsShown() then return end
    if mode == "route" then
        RefreshRoute()
    elseif activeSteps then
        RefreshSteps()
    end
end


function Tracker:Show(mountData, waypoint)
    if not waypoint or not waypoint.steps or #waypoint.steps == 0 then return false end

    local f = GetFrame()

    
    if activeWp ~= waypoint then
        wipe(manualDone)
        trackedStep = nil
    end

    mode        = "steps"
    activeSteps = waypoint.steps
    activeWp    = waypoint
    activeMount = mountData
    activeName  = waypoint.n or ""
    routeReturn = nil

    f:Show()
    RefreshSteps()

    
    local _, current = EvaluateSteps()
    if current then SetWaypointToStep(current, activeSteps[current]) end

    return true
end




local function StartArriveWatch()
    if arriveTicker then return end
    arriveTicker = C_Timer.NewTicker(1, function()
        if not (frame and frame:IsShown() and mode == "route") then
            if arriveTicker then arriveTicker:Cancel(); arriveTicker = nil end
            return
        end
        if MCL_GUIDE_SETTINGS and MCL_GUIDE_SETTINGS.routeAutoAdvance == false then return end

        local stop = routeStops and routeStops[routeIndex]
        if not stop or not AtStop(stop) then return end

        
        
        arrived[stop.wp] = true
        local nextIndex = NextUnvisited(routeIndex + 1) or NextUnvisited(1)
        if nextIndex and nextIndex ~= routeIndex then
            routeIndex = nextIndex
            Tracker:Refresh()
        end
    end)
end

function Tracker:ShowRoute(mountData)
    if not mountData or not mountData.coords or #mountData.coords < 2 then return false end

    local f = GetFrame()

    mode        = "route"
    routeMount  = mountData
    routeStops  = nil
    routePlan   = nil
    routeIndex  = 1
    routeTracked = nil
    routeReturn = nil

    wipe(arrived)
    wipe(announcedDry)

    f:Show()
    RefreshRoute()
    StartArriveWatch()
    RedrawMap()
    return true
end

function Tracker:Hide()
    if frame then frame:Hide() end
    mode        = nil
    activeSteps = nil
    activeWp    = nil
    activeMount = nil
    activeName  = nil
    trackedStep = nil
    routeMount  = nil
    routeStops  = nil
    routePlan   = nil
    routeReturn = nil
    wipe(manualDone)
    wipe(arrived)
    if arriveTicker then
        arriveTicker:Cancel()
        arriveTicker = nil
    end
    RedrawMap()
end

function Tracker:IsShown()
    return frame and frame:IsShown()
end




function Tracker:DebugState()
    return mode, (frame and frame:IsShown()) and true or false,
           routeStops and #routeStops or 0, routeIndex
end

function Tracker:GetRoute()
    if mode ~= "route" or not (frame and frame:IsShown()) then return nil end
    return routeStops, routeIndex, arrived
end





local events = CreateFrame("Frame")
events:RegisterEvent("BAG_UPDATE_DELAYED")
events:RegisterEvent("UNIT_AURA")
events:RegisterEvent("QUEST_TURNED_IN")
events:RegisterEvent("QUEST_LOG_UPDATE")
events:SetScript("OnEvent", function(_, event, unit)
    if event == "UNIT_AURA" and unit ~= "player" then return end
    if not (frame and frame:IsShown()) then return end
    Tracker:Refresh()
end)
