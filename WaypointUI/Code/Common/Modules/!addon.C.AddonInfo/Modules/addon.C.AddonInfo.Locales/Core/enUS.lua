-- Base Localization
-- Languages with no translations will default to this:

---@class addon
local addon = select(2, ...)
local L = addon.C.AddonInfo.Locales

--------------------------------

L.enUS = {}
local NS = L.enUS; L.enUS = NS

--------------------------------

function NS:Load()
	--------------------------------
	-- WAYPOINT SYSTEM
	--------------------------------

	do
		-- WAYPOINT
		L["WaypointSystem - Waypoint - Distance - Prefix"] = ""
		L["WaypointSystem - Waypoint - Distance - Suffix"] = " 码"


		-- PINPOINT
		L["WaypointSystem - Pinpoint - Quest - Complete"] = "准备上交"
	end

	--------------------------------
	-- CONFIG
	--------------------------------

	do
		L["Config - Appearance"] = "外观"
		L["Config - Appearance - Title"] = "外观"
		L["Config - Appearance - Title - Subtext"] = "自定义用户界面的外观。"
		L["Config - Appearance - WaypointSystem - Type"] = "确定"
		L["Config - Appearance - WaypointSystem - Type - Both"] = "全部"
		L["Config - Appearance - WaypointSystem - Type - Waypoint"] = "导航点"
		L["Config - Appearance - WaypointSystem - Type - Pinpoint"] = "指针点"
		L["Config - Appearance - WaypointSystem - Waypoint"] = "导航点"
		L["Config - Appearance - WaypointSystem - Pinpoint"] = "指针点"
		L["Config - Appearance - WaypointSystem - WaypointScale"] = "导航点 尺寸"
		L["Config - Appearance - WaypointSystem - PinpointScale"] = "指针点 尺寸"
		L["Config - Appearance - WaypointSystem - PinpointDetail"] = "显示扩展信息"
		L["Config - Appearance - WaypointSystem - PinpointDetail - Description"] = "包括其他信息，如姓名/描述。"
	end
end

NS:Load()
