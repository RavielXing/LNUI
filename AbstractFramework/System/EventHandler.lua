local AF = select(2, ...)

local sharedEventHandler = CreateFrame("Frame", "AF_EVENT_HANDLER")
local _RegisterEvent = sharedEventHandler.RegisterEvent
local _RegisterUnitEvent = sharedEventHandler.RegisterUnitEvent
local _UnregisterEvent = sharedEventHandler.UnregisterEvent
local _UnregisterAllEvents = sharedEventHandler.UnregisterAllEvents


local CombatLogGetCurrentEventInfo = CombatLogGetCurrentEventInfo
local cleuDispatcher = CreateFrame("Frame", "AF_CLEU_HANDLER")
cleuDispatcher.eventCallbacks = {}

local function DispatchCLEU(timestamp, subevent, ...)
    local callbacks = cleuDispatcher.eventCallbacks[subevent]
    if callbacks then
        for obj, fn in pairs(callbacks) do
            fn(obj, timestamp, subevent, ...)
        end
    end
end

cleuDispatcher:SetScript("OnEvent", function()
    DispatchCLEU(CombatLogGetCurrentEventInfo())
end)

local function RegisterCLEU(obj, subevent, callback)
    if not cleuDispatcher:IsEventRegistered("COMBAT_LOG_EVENT_UNFILTERED") then
        cleuDispatcher:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
    end

    if not cleuDispatcher.eventCallbacks[subevent] then
        cleuDispatcher.eventCallbacks[subevent] = {}
    end

    cleuDispatcher.eventCallbacks[subevent][obj] = callback
end

local function UnregisterCLEU(obj, subevent)
    if not cleuDispatcher.eventCallbacks[subevent] then return end

    cleuDispatcher.eventCallbacks[subevent][obj] = nil

    if AF.IsEmpty(cleuDispatcher.eventCallbacks[subevent]) then
        cleuDispatcher.eventCallbacks[subevent] = nil
    end

    if AF.IsEmpty(cleuDispatcher.eventCallbacks) and cleuDispatcher:IsEventRegistered("COMBAT_LOG_EVENT_UNFILTERED") then
        cleuDispatcher:UnregisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
    end
end

local function UnregisterAllCLEU(obj)
    for subevent, objTable in pairs(cleuDispatcher.eventCallbacks) do
        objTable[obj] = nil

        if AF.IsEmpty(objTable) then
            cleuDispatcher.eventCallbacks[subevent] = nil
        end
    end

    if AF.IsEmpty(cleuDispatcher.eventCallbacks) and cleuDispatcher:IsEventRegistered("COMBAT_LOG_EVENT_UNFILTERED") then
        cleuDispatcher:UnregisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
    end
end


local function RegisterEvent(self, event, ...)
    if not self._eventHandler.eventCallbacks[event] then self._eventHandler.eventCallbacks[event] = {} end

    for i = 1, select("#", ...) do
        local fn = select(i, ...)
        self._eventHandler.eventCallbacks[event][fn] = true
    end

    _RegisterEvent(self._eventHandler, event)
end

local function RegisterUnitEvent(self, event, unit, ...)
    if not self._eventHandler.eventCallbacks[event] then self._eventHandler.eventCallbacks[event] = {} end

    for i = 1, select("#", ...) do
        local fn = select(i, ...)
        self._eventHandler.eventCallbacks[event][fn] = true
    end

    if type(unit) == "table" then
        _RegisterUnitEvent(self._eventHandler, event, unpack(unit))
    else
        _RegisterUnitEvent(self._eventHandler, event, unit)
    end
end

local function UnregisterEvent(self, event, ...)
    if not self._eventHandler.eventCallbacks[event] then return end

    if select("#", ...) == 0 then
        self._eventHandler.eventCallbacks[event] = nil
        _UnregisterEvent(self._eventHandler, event)
        return
    end

    for i = 1, select("#", ...) do
        local fn = select(i, ...)
        self._eventHandler.eventCallbacks[event][fn] = nil
    end

    if AF.IsEmpty(self._eventHandler.eventCallbacks[event]) then
        self._eventHandler.eventCallbacks[event] = nil
        _UnregisterEvent(self._eventHandler, event)
    end
end

local function UnregisterAllEvents(self)
    wipe(self._eventHandler.eventCallbacks)
    _UnregisterAllEvents(self._eventHandler)
end

local function RegisterEventOnce(self, event, ...)
    local func = {...}
    local function OneTimeCallback(obj, event, ...)
        UnregisterEvent(obj, event, OneTimeCallback)
        for _, fn in next, func do
            fn(obj, event, ...)
        end
    end
    RegisterEvent(self, event, OneTimeCallback)
end

local function IsEventRegistered(self, event)
    return self._eventHandler:IsEventRegistered(event)
end

local function HandleEvent(eventHandler, event, ...)
    if eventHandler.eventCallbacks[event] then 
        for fn in next, eventHandler.eventCallbacks[event] do
            fn(eventHandler.owner, event, ...)
        end
    end
end













function AF.AddEventHandler(obj)
    if not AF.isRetail then
        obj.RegisterCLEU = RegisterCLEU
        obj.UnregisterCLEU = UnregisterCLEU
        obj.UnregisterAllCLEU = UnregisterAllCLEU
    end

    obj._eventHandler = CreateFrame("Frame")
    obj._eventHandler.owner = obj
    obj._eventHandler.eventCallbacks = {}

        obj._eventHandler:SetScript("OnEvent", HandleEvent)

    obj.RegisterEvent = RegisterEvent
    obj.RegisterUnitEvent = RegisterUnitEvent
    obj.UnregisterEvent = UnregisterEvent
    obj.UnregisterAllEvents = UnregisterAllEvents
    obj.RegisterEventOnce = RegisterEventOnce
    obj.IsEventRegistered = IsEventRegistered
end

AF.AddEventHandler(AF)


local AF_BasicEventHandlerMixin = {}

function AF_BasicEventHandlerMixin:RegisterEvent(...)
    for i = 1, select("#", ...) do
        local event = select(i, ...)
        _RegisterEvent(self, event)
    end
end

function AF.AddSimpleEventHandler(frame)
    frame:SetScript("OnEvent", function(self, event, ...)
        if self[event] then
            self[event](self, ...)
        end
    end)
    Mixin(frame, AF_BasicEventHandlerMixin)
end


function AF.CreateSimpleEventHandler(...)
    local handler = CreateFrame("Frame")

    handler:SetScript("OnEvent", function(self, event, ...)
        if self[event] then
            self[event](self, ...)
        end
    end)

    Mixin(handler, AF_BasicEventHandlerMixin)
    if select("#", ...) > 0 then
        handler:RegisterEvent(...)
    end

    return handler
end


function AF.CreateBasicEventHandler(onEventFunc, ...)
    local handler = CreateFrame("Frame")
    handler:SetScript("OnEvent", onEventFunc)

    Mixin(handler, AF_BasicEventHandlerMixin)
    if select("#", ...) > 0 then
        handler:RegisterEvent(...)
    end

    return handler
end