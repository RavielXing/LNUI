
local AddonName, Addon = ...
local L = Addon.L

Addon.Version = (C_AddOns and C_AddOns.GetAddOnMetadata(AddonName, "Version")) or GetAddOnMetadata(AddonName, "Version") or "2.1.3"
Addon.VerNum = tonumber((string.gsub(Addon.Version, "%.", ""))) or 0

Addon.TradeLog = {} 

Addon.Output = {} 
Addon.SetWindow = {} 
Addon.MinimapIcon = {} 
Addon.Calendar = {} 

Addon.AvailableDate = {} 

Addon.Config = { 
	["SendToPublic"] = false,
	["EnableWhisper"] = false,
	["LogDays"] = 90,
	["ShowMinimapIcon"] = true,
	["MinimapIconAngle"] = 345,
	["OutputFramePos"] = {"RIGHT", true, "RIGHT", -20, 0},
	["SetWindowPos"] = {"CENTER", nil, "CENTER", -210, 0},
	["AltList"] = {},
	["SelectName"] = nil,
	["LogEverything"] = false,
	["EnableML"] = true,
	["OnlyThisCharacter"] = false;
	["Mode"] = "ALL";
}

Addon.IgnoreItems = {
	[L["Conjured Crystal Water"]] = true,
	[L["Conjured Cinnamon Roll"]] = true,
	[L["Major Healthstone"]] = true,
}

Addon.DefaultIgnoreItems = {
	[L["Conjured Crystal Water"]] = true,
	[L["Conjured Cinnamon Roll"]] = true,
	[L["Major Healthstone"]] = true,
}

Addon.Frame = CreateFrame("Frame", AddonName .. "Frame")
Addon.Frame:Hide()
