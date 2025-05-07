local AF = _G.AbstractFramework

local sharedEventHandler = CreateFrame("Frame", "AF_EVENT_HANDLER")
local _RegisterEvent = sharedEventHandler.RegisterEvent
local _RegisterUnitEvent = sharedEventHandler.RegisterUnitEvent
local _UnregisterEvent = sharedEventHandler.UnregisterEvent
local _UnregisterAllEvents = sharedEventHandler.UnregisterAllEvents

local CombatLogGetCurrentEventInfo = CombatLogGetCurrentEventInfo
local cleuDispatcher = CreateFrame("Frame", "AF_CLEU_HANDLER")
cleuDispatcher.eventFuncs = {}

local function DispatchCLEU(_, subevent, ...)
    if cleuDispatcher.eventFuncs[subevent] then
        for fn, obj in pairs(cleuDispatcher.eventFuncs[subevent]) do
            fn(obj, subevent, ...)
        end
    end
end

cleuDispatcher:SetScript("OnEvent", function()
    DispatchCLEU(CombatLogGetCurrentEventInfo())
end)

local function RegisterCLEU(obj, subevent, ...)
    if not cleuDispatcher:IsEventRegistered("COMBAT_LOG_EVENT_UNFILTERED") then
        cleuDispatcher:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
    end

    if not cleuDispatcher.eventFuncs[subevent] then
        cleuDispatcher.eventFuncs[subevent] = {}
    end

    for i = 1, select("#", ...) do
        local fn = select(i, ...)
        cleuDispatcher.eventFuncs[subevent][fn] = obj
    end
end

local function UnregisterCLEU(obj, subevent)
    if not cleuDispatcher.eventFuncs[subevent] then return end

    if subevent then
        for f, o in pairs(cleuDispatcher.eventFuncs[subevent]) do
            if obj == o then
                cleuDispatcher.eventFuncs[subevent][f] = nil
            end
        end
    else
        for _, sub in pairs(cleuDispatcher.eventFuncs) do
            for f, o in pairs(sub) do
                if obj == o then
                    sub[f] = nil
                end
            end
        end
    end

    if AF.IsEmpty(cleuDispatcher.eventFuncs[subevent]) then
        cleuDispatcher.eventFuncs[subevent] = nil
    end

    if AF.IsEmpty(cleuDispatcher.eventFuncs) and cleuDispatcher:IsEventRegistered("COMBAT_LOG_EVENT_UNFILTERED") then
        cleuDispatcher:UnregisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
    end
end

local function RegisterEvent(self, event, ...)
    if not self._eventHandler.eventFuncs[event] then self._eventHandler.eventFuncs[event] = {} end

    for i = 1, select("#", ...) do
        local fn = select(i, ...)
        self._eventHandler.eventFuncs[event][fn] = true
    end

    _RegisterEvent(self._eventHandler, event)
end

local function RegisterUnitEvent(self, event, unit, ...)
    if not self._eventHandler.eventFuncs[event] then self._eventHandler.eventFuncs[event] = {} end

    for i = 1, select("#", ...) do
        local fn = select(i, ...)
        self._eventHandler.eventFuncs[event][fn] = true
    end

    if type(unit) == "table" then
        _RegisterUnitEvent(self._eventHandler, event, unpack(unit))
    else
        _RegisterUnitEvent(self._eventHandler, event, unit)
    end
end

local function UnregisterEvent(self, event, ...)
    if not self._eventHandler.eventFuncs[event] then return end

    if select("#", ...) == 0 then
        self._eventHandler.eventFuncs[event] = nil
        _UnregisterEvent(self._eventHandler, event)
        return
    end

    for i = 1, select("#", ...) do
        local fn = select(i, ...)
        self._eventHandler.eventFuncs[event][fn] = nil
    end

    if AF.IsEmpty(self._eventHandler.eventFuncs[event]) then
        self._eventHandler.eventFuncs[event] = nil
        _UnregisterEvent(self._eventHandler, event)
    end
end

local function UnregisterAllEvents(self)
    wipe(self._eventHandler.eventFuncs)
    _UnregisterAllEvents(self._eventHandler)
end

local function HandleEvent(eventHandler, event, ...)
    if eventHandler.eventFuncs[event] then -- wipe on hide
        for fn in pairs(eventHandler.eventFuncs[event]) do
            fn(eventHandler.owner, event, ...)
        end
    end
end

function AF.AddEventHandler(obj)
    obj.RegisterCLEU = RegisterCLEU
    obj.UnregisterCLEU = UnregisterCLEU

    obj._eventHandler = CreateFrame("Frame")
    obj._eventHandler.owner = obj
    obj._eventHandler.eventFuncs = {}

        obj._eventHandler:SetScript("OnEvent", HandleEvent)

    obj.RegisterEvent = RegisterEvent
    obj.RegisterUnitEvent = RegisterUnitEvent
    obj.UnregisterEvent = UnregisterEvent
    obj.UnregisterAllEvents = UnregisterAllEvents
end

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
    handler:RegisterEvent(...)

    return handler
end