
local ADDON_NAME, ns = ...
local Class = ns.Class

local HBD = LibStub('HereBeDragons-2.0')
local HBDPins = LibStub('HereBeDragons-Pins-2.0')

local Map = Class('Map', nil, {
    id = 0,
    intro = nil,
    patch = 100000,
    phased = true,
    settings = false,
    secret = false
})

function Map:Initialize(attrs)
    for k, v in pairs(attrs) do self[k] = v end

    self.nodes = {}
    self.groups = {}
    self.fgroups = {}
    self.settings = self.settings or false

    self.focused = {}
    self.hovered = {}

    local patch = (select(4, GetBuildInfo()))
    if patch >= self.patch then
        setmetatable(self.nodes, {
            __newindex = function(nodes, coord, node)
                self:AddNode(coord, node)
            end
        })

        if ns.maps[self.id] then
            error('Map already registered: ' .. self.id)
        end
        ns.maps[self.id] = self
    end
end

function Map:AddNode(coord, node)
    if not ns.IsInstance(node, ns.node.Node) then
        error(format('All nodes must be instances of the Node() class: %d %s',
            coord, tostring(node)))
    end

    if node.fgroup then
        if not self.fgroups[node.fgroup] then
            self.fgroups[node.fgroup] = {}
        end
        local fgroup = self.fgroups[node.fgroup]
        fgroup[#fgroup + 1] = coord
    end

    for _, group in pairs(node.group) do
        if group ~= ns.groups.QUEST then

            if self.settings then ns.CreateGroupOptions(self, group) end

            if not self.groups[group.name] then
                self.groups[#self.groups + 1] = group
                self.groups[group.name] = true
            end
        end
    end

    rawset(self.nodes, coord, node)

    if node.parent then

        local x, y = HandyNotes:getXY(coord)
        local wx, wy = HBD:GetWorldCoordinatesFromZone(x, y, self.id)
        if not (wx and wy) then
            error(
                format('Missing world coords: (%d: %d) => ???', self.id, coord))
        end
        for i, parent in ipairs(node.parent) do

            local px, py = HBD:GetZoneCoordinatesFromWorld(wx, wy, parent.id)
            if not (px and py) then
                error(format('Missing map coords: (%d: %d) => (%d: ???)',
                    self.id, coord, parent.id))
            end
            local map = ns.maps[parent.id] or Map({id = parent.id})
            map.nodes[HandyNotes:getCoord(px, py)] = ns.Clone(node, {
                pois = parent.pois or nil,
                note = parent.note or nil,
                location = parent.location or nil
            })
        end
    end
end

function Map:HasEnabledGroups()
    for i, group in ipairs(self.groups) do
        if group:IsEnabled() then return true end
    end
    return false
end

function Map:CanFocus(node)
    if node.focusable then return true end
    if type(node.pois) == 'table' then return true end
    if node.fgroup then
        for i, coord in ipairs(self.fgroups[node.fgroup]) do
            if type(self.nodes[coord].pois) == 'table' then
                return true
            end
        end
    end
    return false
end

function Map:CanDisplay(node, coord, minimap)

    if node ~= self.intro and not self.phased then return false end

    if not node.minimap and minimap then return false end

    if node.faction and node.faction ~= ns.faction then return false end

    return true
end

function Map:IsNodeEnabled(node, coord, minimap)
    local db = ns.addon.db

    if ns:GetOpt('force_nodes') or ns.dev_force then return true end

    if db.char[self.id .. '_coord_' .. coord] then return false end

    if not self:CanDisplay(node, coord, minimap) then return false end

    for _, group in pairs(node.group) do

        if group:IsEnabled() and group:GetDisplay(self.id) then
            return node:IsEnabled()
        end
    end

    return false
end

function Map:Prepare()
    for coord, node in pairs(self.nodes) do

        if not node._prepared then
            node:Prepare()
            node._prepared = true
        end
    end

    table.sort(self.groups, function(a, b)
        if a.type ~= b.type then return a.type < b.type end
        if a.order ~= b.order then return a.order < b.order end
        local alabel = ns.RenderLinks(a.label, true)
        local blabel = ns.RenderLinks(b.label, true)
        return alabel < blabel
    end)
end

function Map:SetFocus(node, coord, state, hover)
    local attr = hover and 'hovered' or 'focused'
    if node.fgroup then
        for i, coord in ipairs(self.fgroups[node.fgroup]) do
            self[attr][coord] = state
        end
    else
        self[attr][coord] = state
    end
end

function Map:IsFocused(coord) return self.focused[coord] end
function Map:IsHovered(coord) return self.hovered[coord] end

local MinimapPinsKey = ADDON_NAME .. 'MinimapPins'
local MinimapDataProvider = CreateFrame('Frame', ADDON_NAME .. 'MinimapDP')
local MinimapPinTemplate = ADDON_NAME .. 'MinimapPinTemplate'
local MinimapPinMixin = {}

_G[ADDON_NAME .. 'MinimapPinMixin'] = MinimapPinMixin

MinimapDataProvider.facing = GetPlayerFacing()
MinimapDataProvider.pins = {}
MinimapDataProvider.pool = {}
MinimapDataProvider.minimap = true
MinimapDataProvider.updateTimer = 0

function MinimapDataProvider:ReleaseAllPins()
    for i, pin in ipairs(self.pins) do
        if pin.acquired then
            self.pool[pin] = true
            pin.acquired = false
            pin:OnReleased()
            pin:Hide()
        end
    end
end

function MinimapDataProvider:AcquirePin(template, ...)
    local pin = next(self.pool)
    if pin then
        self.pool[pin] = nil
    else
        pin = CreateFrame('Button', ADDON_NAME .. 'Pin' .. (#self.pins + 1),
            Minimap, template)
        pin.provider = self
        pin:OnLoad()
        pin:Hide()
        self.pins[#self.pins + 1] = pin
    end
    pin.acquired = true
    pin:OnAcquired(...)
end

function MinimapDataProvider:RefreshAllData()

    if GetCVar('rotateMinimap') == '1' and self.facing == nil then return end

    HBDPins:RemoveAllMinimapIcons(MinimapPinsKey)
    self:ReleaseAllPins()

    local map = ns.maps[HBD:GetPlayerZone()]
    if not map then return end

    for coord, node in pairs(map.nodes) do
        if node._prepared and map:IsNodeEnabled(node, coord, true) then
            local focused = map:IsFocused(coord)
            local hovered = map:IsHovered(coord)

            if focused or hovered then

                local glow = node:GetGlow(map.id, true, focused)
                if glow then
                    glow[1] = coord
                    glow:Render(self, MinimapPinTemplate)
                end

                if node.pois then
                    for i, poi in ipairs(node.pois) do
                        if poi:IsEnabled() then
                            poi:Render(self, MinimapPinTemplate)
                        end
                    end
                end
            end
        end
    end
end

function MinimapDataProvider:RefreshAllRotations()
    for i, pin in ipairs(self.pins) do
        if pin.acquired then pin:UpdateRotation() end
    end
end

function MinimapDataProvider:OnUpdate()
    local facing = GetPlayerFacing()
    if facing and facing ~= self.facing then
        self.facing = facing
        self:RefreshAllRotations()
        self.updateTimer = 0
    end
end

function MinimapPinMixin:OnLoad()
    self:SetFrameLevel(Minimap:GetFrameLevel() + 3)
    self:SetFrameStrata(Minimap:GetFrameStrata())
    self.minimap = true
end

function MinimapPinMixin:OnAcquired(poi, ...)
    local mapID = HBD:GetPlayerZone()
    local x, y = poi:Draw(self, ...)

    self.label = poi.label
    self.note = poi.note
    self.location = poi.location

    if GetCVar('rotateMinimap') == '1' then self:UpdateRotation() end
    HBDPins:AddMinimapIconMap(MinimapPinsKey, self, mapID, x, y, true)
end

function MinimapPinMixin:OnReleased()
    if self.ticker then
        self.ticker:Cancel()
        self.ticker = nil
    end
end

function MinimapPinMixin:UpdateRotation()

    if self.rotation == nil or self.provider.facing == nil then return end
    self.texture:SetRotation(self.rotation + math.pi * 2 - self.provider.facing)
end

function MinimapPinMixin:OnMouseEnter()
    if self.label then ns.tooltip.RenderPinTooltip(self) end
end

function MinimapPinMixin:OnMouseLeave() GameTooltip:Hide() end

MinimapDataProvider:SetScript('OnUpdate', function()
    if GetCVar('rotateMinimap') == '1' then MinimapDataProvider:OnUpdate() end
end)

ns.addon:RegisterEvent('MINIMAP_UPDATE_ZOOM',
    function(...) MinimapDataProvider:RefreshAllData() end)

ns.addon:RegisterEvent('CVAR_UPDATE', function(_, varname)
    if varname == 'ROTATE_MINIMAP' then MinimapDataProvider:RefreshAllData() end
end)

local WorldMapDataProvider = CreateFromMixins(MapCanvasDataProviderMixin)
local WorldMapPinTemplate = ADDON_NAME .. 'WorldMapPinTemplate'
local WorldMapPinMixin = CreateFromMixins(MapCanvasPinMixin)

function WorldMapPinMixin:SetPassThroughButtons() end

_G[ADDON_NAME .. 'WorldMapPinMixin'] = WorldMapPinMixin

function WorldMapDataProvider:RemoveAllData()
    if self:GetMap() then
        self:GetMap():RemoveAllPinsByTemplate(WorldMapPinTemplate)
    end
end

function WorldMapDataProvider:RefreshAllData(fromOnShow)
    self:RemoveAllData()

    if not self:GetMap() then return end
    local map = ns.maps[self:GetMap():GetMapID()]
    if not map then return end

    for coord, node in pairs(map.nodes) do
        if node._prepared and map:IsNodeEnabled(node, coord, false) then
            local focused = map:IsFocused(coord)
            local hovered = map:IsHovered(coord)

            if focused or hovered then

                local glow = node:GetGlow(map.id, false, focused)
                if glow then
                    glow[1] = coord
                    glow:Render(self:GetMap(), WorldMapPinTemplate)
                end

                if node.pois then
                    for i, poi in ipairs(node.pois) do
                        if poi:IsEnabled() then
                            poi:Render(self:GetMap(), WorldMapPinTemplate)
                        end
                    end
                end
            elseif _G['HandyNotes_ZarPluginsDevelopment'] and
                (ns.IsInstance(node, ns.node.Rare) or
                    ns.IsInstance(node, ns.node.Treasure)) and not node.quest then

                local glow = node:GetGlow(map.id, false)
                if glow then
                    glow[1] = coord
                    glow.r, glow.g, glow.b = 1, 0, 0
                    glow:Render(self:GetMap(), WorldMapPinTemplate)
                end
            end
        end
    end
end

function WorldMapPinMixin:OnLoad()

    self:UseFrameLevelType('PIN_FRAME_LEVEL_MAP_HIGHLIGHT')
end

function WorldMapPinMixin:OnAcquired(poi, ...)
    local _, _, w, h = self:GetParent():GetRect()
    self.parentWidth = w
    self.parentHeight = h

    self.label = poi.label
    self.note = poi.note
    self.location = poi.location

    if (w and h) then
        local x, y = poi:Draw(self, ...)
        self:ApplyCurrentScale()
        self:SetPosition(x, y)
    end
end

function WorldMapPinMixin:OnReleased()
    if self.ticker then
        self.ticker:Cancel()
        self.ticker = nil
    end
end

function WorldMapPinMixin:ApplyFrameLevel()

    MapCanvasPinMixin.ApplyFrameLevel(self)
    self:SetFrameLevel(self:GetFrameLevel() + self.frameOffset)
end

function WorldMapPinMixin:OnMouseEnter()
    if self.label then ns.tooltip.RenderPinTooltip(self) end
end

function WorldMapPinMixin:OnMouseLeave() GameTooltip:Hide() end

local OnEnable = HandyNotes.OnEnable
local OnDisable = HandyNotes.OnDisable

function HandyNotes:OnEnable()
    OnEnable(self)
    if not HandyNotes.db.profile.enabled then return end
    WorldMapFrame:AddDataProvider(WorldMapDataProvider)
end

function HandyNotes:OnDisable()
    OnDisable(self)
    if WorldMapFrame.dataProviders[WorldMapDataProvider] then
        WorldMapFrame:RemoveDataProvider(WorldMapDataProvider)
    end
end

ns.Map = Map
ns.MinimapDataProvider = MinimapDataProvider
ns.WorldMapDataProvider = WorldMapDataProvider
