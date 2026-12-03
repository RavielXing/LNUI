
local _, Addon = ...

local ShadowUIParent = Addon:CreateHiddenFrame('Frame', nil, UIParent)

ShadowUIParent:SetAllPoints(UIParent)

Addon.ShadowUIParent = ShadowUIParent
