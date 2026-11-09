
local _,rematch = ...
rematch.localization = setmetatable({},{__index=function(self,key) return key end})

local L = rematch.localization

L["TAB_PETS"] = "Pets"
L["TAB_TEAMS"] = "Teams"
L["TAB_TARGETS"] = "Targets"
L["TAB_QUEUE"] = "Queue"
L["TAB_OPTIONS"] = "Options"
L["TOTAL_PETS"] = "Total Pets"
L["UNIQUE_PETS"] = "Unique Pets"
L["FILTER"] = "Filter"
L["TYPEBAR_TAB_TYPE"] = "Pet Type"
L["TYPEBAR_TAB_STRONG_VS"] = "Strong Vs"
L["TYPEBAR_TAB_TOUGH_VS"] = "Tough Vs"