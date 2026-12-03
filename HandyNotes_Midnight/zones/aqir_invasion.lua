
local ADDON_NAME, ns = ...
local L = ns.locale

local Hourly = {
    GetText = function()
        local into = GetServerTime() % 3600

        if into < 600 then
            return ns.color.Green(L['aqir_invasion_running'])
        end
        return format('%s %s', L['starts_in'],
            ns.color.Orange(ns.FormatCountdown(3600 - into)))
    end
}

local AQIR_INVASION_AREA_POIS = {
    [8812] = {interval = Hourly},
    [8813] = {interval = Hourly},
    [9026] = {interval = Hourly},
    [9027] = {interval = Hourly},
    [9045] = {interval = Hourly}
}

ns.hooks.areapoievent.Add(ns.groups.MISC, AQIR_INVASION_AREA_POIS)
