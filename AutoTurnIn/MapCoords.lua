local _, ptable = ...
local L = ptable.L
local updater
local coordOverlay, coordMouse, coordPlayer
local coordMiniMap
local overlayAnchored
local elapsedSinceLast = 0

local function IsSecretValue(value)
    return issecretvalue and issecretvalue(value)
end

-- 对暴雪地图框体的调用统一走 securecall：从插件上下文直接调 WorldMapFrame 的 Lua 方法，
-- 方法内部写到的地图框体状态会被一并标成 AutoTurnIn，之后地图指针/AreaPOI 提示在
-- Blizzard_UIWidgetTemplate 里对 secret 数值做算术，就报 "execution tainted by 'AutoTurnIn'"。
local function SecureCall(func, ...)
    return AutoTurnIn:SecureCall(func, ...)
end

local function IsWorldMapShown()

    if not WorldMapFrame then
        return false
    end

    local shown = SecureCall(WorldMapFrame.IsShown, WorldMapFrame)

    if IsSecretValue(shown) then
        return nil
    end

    return not not shown
end

local function GetMouseCoord()

    if not WorldMapFrame then
        return nil, nil
    end

    local adjustedX, adjustedY = SecureCall(WorldMapFrame.GetNormalizedCursorPosition, WorldMapFrame)

    if IsSecretValue(adjustedX) or IsSecretValue(adjustedY) then
        return nil, nil
    end

    if adjustedX and adjustedY and adjustedX >= 0 and adjustedY >= 0 and adjustedX <= 1 and adjustedY <= 1 then
        return adjustedX * 100, adjustedY * 100
    end

    return 0, 0
end

local function GetPlayerCoord()
    local map = C_Map.GetBestMapForUnit("player")

    if IsSecretValue(map) or not map then
        return nil, nil
    end

    local pos = C_Map.GetPlayerMapPosition(map, "player")

    if IsSecretValue(pos) or not pos then
        return nil, nil
    end

    local x, y = pos:GetXY()

    if IsSecretValue(x) or IsSecretValue(y) or not x or not y then
        return nil, nil
    end

    return x * 100, y * 100
end

-- 坐标条不再挂到 WorldMapFrame 下面：插件在地图框体下建子框，会把那张框体连带标脏，
-- 之后所有指针和 AreaPOI 提示都在污染上下文里执行。这里改成挂 UIParent，靠锚点定位。
local function EnsureMapOverlay()

    if coordOverlay then
        return
    end

    coordOverlay = CreateFrame("Frame", "AutoTurnIn_CoordOverlay", UIParent)
    coordOverlay:SetSize(260, 16)
    coordOverlay:SetFrameStrata("FULLSCREEN_DIALOG")
    coordOverlay:Hide()
    coordMouse = coordOverlay:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    coordMouse:SetPoint("LEFT", coordOverlay, "LEFT", 0, 0)
    coordMouse:SetJustifyH("LEFT")
    coordPlayer = coordOverlay:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    coordPlayer:SetPoint("RIGHT", coordOverlay, "RIGHT", 0, 0)
    coordPlayer:SetJustifyH("RIGHT")
end

local function AnchorMapOverlay()

    if overlayAnchored or not coordOverlay or not WorldMapFrame then
        return
    end

    local anchor = WorldMapFrame.BorderFrame or WorldMapFrame
    coordOverlay:ClearAllPoints()
    coordOverlay:SetPoint("LEFT", anchor, "BOTTOMLEFT", 2, 10)
    overlayAnchored = true
end

local function EnsureMinimapString()

    if coordMiniMap or not Minimap then
        return
    end

    coordMiniMap = Minimap:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    coordMiniMap:SetPoint("TOP", Minimap, "BOTTOM", 0, -5)
    coordMiniMap:SetJustifyH("CENTER")
end

local function UpdateMapCoords()
    local shown = IsWorldMapShown()

    if shown == false then
        if coordOverlay and coordOverlay:IsShown() then
            coordOverlay:Hide()
        end

        return
    end

    EnsureMapOverlay()
    AnchorMapOverlay()

    if not coordOverlay:IsShown() then
        coordOverlay:Show()
    end

    local mx, my = GetMouseCoord()

    if mx and my then
        coordMouse:SetText(string.format(L["cursor = %04.1f / %04.1f"], mx, my))
    end

    local px, py = GetPlayerCoord()

    if px and py then
        coordPlayer:SetText(string.format(L["you = %04.1f / %04.1f"], px, py))
    end
end

local function UpdateMinimapCoords()
    local px, py = GetPlayerCoord()

    if not (px and py) then
        return
    end

    EnsureMinimapString()

    if not coordMiniMap then
        return
    end

    coordMiniMap:SetText(string.format("%04.1f / %04.1f", px, py))
end

local function OnCoordUpdate(_, elapsed)
    elapsedSinceLast = elapsedSinceLast + elapsed

    if elapsedSinceLast < 0.1 then
        return
    end

    elapsedSinceLast = 0
    local profile = AutoTurnIn.db and AutoTurnIn.db.profile

    if not profile then
        return
    end

    -- 两个坐标功能都关着就一次 WorldMapFrame 都不碰，避免在大地图悬停路径上留插件痕迹
    if not (profile.map_coords or profile.minimap_coords) then
        if coordOverlay and coordOverlay:IsShown() then
            coordOverlay:Hide()
        end

        if coordMiniMap and coordMiniMap:IsShown() then
            coordMiniMap:Hide()
        end

        return
    end

    if profile.map_coords then
        UpdateMapCoords()
    elseif coordOverlay and coordOverlay:IsShown() then
        coordOverlay:Hide()
    end

    if profile.minimap_coords then
        UpdateMinimapCoords()
    elseif coordMiniMap and coordMiniMap:IsShown() then
        coordMiniMap:Hide()
    end
end

local function EnsureUpdater()

    if updater then
        return
    end

    updater = CreateFrame("Frame", "AutoTurnIn_CoordOverlay_Updater", UIParent)
    updater:SetScript("OnUpdate", OnCoordUpdate)
end

function AutoTurnIn:SwitchMapCoords(flag)

    if not flag then
        if coordOverlay and coordOverlay:IsShown() then
            coordOverlay:Hide()
        end

        return
    end

    EnsureUpdater()
    UpdateMapCoords()
end

function AutoTurnIn:SwitchMiniMapCoords(flag)

    if not flag then
        if coordMiniMap and coordMiniMap:IsShown() then
            coordMiniMap:Hide()
        end

        return
    end

    EnsureUpdater()
    UpdateMinimapCoords()

    if coordMiniMap then
        coordMiniMap:Show()
    end
end
