local AddonName, Addon = ...

local L = {}

L.Blue = 'Blue'
L.ColorSettings = 'Colors'
L.ColorSettingsTitle = ('%s color configuration settings'):format(AddonName)
L.Desaturate = 'Desaturate'
L.Green = 'Green'
L.oom = 'Out of Mana'
L.oor = 'Out of Range'
L.Opacity = OPACITY
L.Red = 'Red'
L.unusable = 'Unusable'

Addon.L = setmetatable(L, { __index = function(_, k) return k end })
