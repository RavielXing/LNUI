












local _, MCLcore = ...
local Guide = MCL_GUIDE

Guide.RouteCompass = Guide.RouteCompass or {}
local Compass = Guide.RouteCompass

local UPDATE_INTERVAL = 0.1   
local EDGE_INSET      = 9     
local INNER_GAP       = 14    

local frame, line, tip, ticker















local mapScaleFor, mapScaleX, mapScaleY = nil, 1, 1

local function WorldPos(map, nx, ny)
    if not (C_Map.GetWorldPosFromMapPos and CreateVector2D) then return nil end
    local ok, _, world = pcall(C_Map.GetWorldPosFromMapPos, map, CreateVector2D(nx, ny))
    if not ok or not world then return nil end
    return world:GetXY()
end

local function Separation(map, x1, y1, x2, y2)
    local ax, ay = WorldPos(map, x1, y1)
    local bx, by = WorldPos(map, x2, y2)
    if not ax or not bx then return nil end
    local dx, dy = bx - ax, by - ay
    return math.sqrt(dx * dx + dy * dy)
end

local function MapScale(map)
    if mapScaleFor == map then return mapScaleX, mapScaleY end

    local across = Separation(map, 0.4, 0.5, 0.6, 0.5)   
    local down   = Separation(map, 0.5, 0.4, 0.5, 0.6)   
    if across and down and across > 0 and down > 0 then
        mapScaleX, mapScaleY = across, down
    else
        mapScaleX, mapScaleY = 1, 1
    end
    mapScaleFor = map
    return mapScaleX, mapScaleY
end

local function DirectionTo(stop)
    if not stop or not stop.m or not stop.x or not stop.y then return nil end

    local map = Guide.GetCurrentMapID and Guide:GetCurrentMapID()
    if not map or map ~= stop.m then return nil end

    local pos = C_Map.GetPlayerMapPosition and C_Map.GetPlayerMapPosition(map, "player")
    if not pos then return nil end
    local px, py = pos:GetXY()
    if not px or not py then return nil end

    local tx, ty = stop.x / 100, stop.y / 100

    
    
    local sx, sy = MapScale(map)
    local vx = (tx - px) * sx
    local vy = -(ty - py) * sy

    local len = math.sqrt(vx * vx + vy * vy)
    
    if len < 0.0005 then return nil end
    vx, vy = vx / len, vy / len

    if GetCVar and GetCVar("rotateMinimap") == "1" then
        local facing = GetPlayerFacing()
        if facing then
            local c, s = math.cos(facing), math.sin(facing)
            vx, vy = vx * c - vy * s, vx * s + vy * c
        end
    end

    return vx, vy
end


local function Build()
    if frame then return frame end

    frame = CreateFrame("Frame", "MCL_RouteCompass", Minimap)
    frame:SetAllPoints(Minimap)
    frame:SetFrameStrata(Minimap:GetFrameStrata())
    frame:SetFrameLevel(Minimap:GetFrameLevel() + 5)
    frame:Hide()

    line = frame:CreateLine(nil, "OVERLAY")
    line:SetThickness(2.5)
    line:SetColorTexture(MCL_SHADE("BORDER_ACCENT", 0.85))

    
    
    tip = frame:CreateTexture(nil, "OVERLAY")
    tip:SetSize(6, 6)
    tip:SetColorTexture(MCL_SHADE("BORDER_ACCENT", 1))

    return frame
end

local function Update()
    local Tracker = Guide.StepTracker
    if not (Tracker and Tracker.GetRoute) then Compass:Stop(); return end

    local stops, current = Tracker:GetRoute()
    local stop = stops and stops[current or 1]
    if not stop then frame:Hide(); return end

    local vx, vy = DirectionTo(stop)
    if not vx then frame:Hide(); return end

    local radius = (Minimap:GetWidth() / 2) - EDGE_INSET
    line:SetStartPoint("CENTER", frame, vx * INNER_GAP, vy * INNER_GAP)
    line:SetEndPoint("CENTER", frame, vx * radius, vy * radius)
    tip:ClearAllPoints()
    tip:SetPoint("CENTER", frame, "CENTER", vx * radius, vy * radius)
    frame:Show()
end


function Compass:Start()
    if MCL_GUIDE_SETTINGS and MCL_GUIDE_SETTINGS.showMinimapRoute == false then
        self:Stop()
        return
    end
    Build()
    if ticker then return end
    ticker = C_Timer.NewTicker(UPDATE_INTERVAL, Update)
    Update()
end

function Compass:Stop()
    if ticker then
        ticker:Cancel()
        ticker = nil
    end
    if frame then frame:Hide() end
end



function Compass:Refresh()
    local Tracker = Guide.StepTracker
    local stops = Tracker and Tracker.GetRoute and Tracker:GetRoute()
    if stops and #stops > 0
        and not (MCL_GUIDE_SETTINGS and MCL_GUIDE_SETTINGS.showMinimapRoute == false) then
        self:Start()
    else
        self:Stop()
    end
end
