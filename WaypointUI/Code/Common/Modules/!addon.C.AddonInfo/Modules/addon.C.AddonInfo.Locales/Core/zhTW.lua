-- ♡ Translation // BlueNightSky

---@class addon
local addon = select(2, ...)
local L = addon.C.AddonInfo.Locales

--------------------------------

L.zhTW = {}
local NS = L.zhTW; L.zhTW = NS

--------------------------------

function NS:Load()
	if GetLocale() ~= "zhTW" then
		return
	end

	--------------------------------
	-- GENERAL
	--------------------------------

	do

	end

	--------------------------------
	-- WAYPOINT SYSTEM
	--------------------------------

	do
		-- PINPOINT
		L["WaypointSystem - Pinpoint - Quest - Complete"] = "可交任務"
	end

	--------------------------------
	-- SLASH COMMAND
	--------------------------------

	do
		L["SlashCommand - /way - Map ID - Prefix"] = "當前地圖ID: "
		L["SlashCommand - /way - Map ID - Suffix"] = ""
		L["SlashCommand - /way - Position - Axis (X) - Prefix"] = "X: "
		L["SlashCommand - /way - Position - Axis (X) - Suffix"] = ""
		L["SlashCommand - /way - Position - Axis (Y) - Prefix"] = ", Y: "
		L["SlashCommand - /way - Position - Axis (Y) - Suffix"] = ""
	end

	--------------------------------
	-- CONFIG
	--------------------------------

	do
		L["Config - General"] = "通用"
		L["Config - General - Title"] = "通用"
		L["Config - General - Title - Subtext"] = "自定義通用設置。"
		L["Config - General - Preferences"] = "偏愛"
		L["Config - General - Preferences - Meter"] = "使用米而不是碼"
		L["Config - General - Preferences - Meter - Description"] = "將度量單位更改為公制。"
		L["Config - General - Reset"] = "重置"
		L["Config - General - Reset - Button"] = "重置為默認值"
		L["Config - General - Reset - Confirm"] = "您確定要重置所有設置嗎？"
		L["Config - General - Reset - Confirm - Yes"] = "確認"
		L["Config - General - Reset - Confirm - No"] = "取消"

		L["Config - WaypointSystem"] = "路徑點"
		L["Config - WaypointSystem - Title"] = "路徑點"
		L["Config - WaypointSystem - Title - Subtext"] = "管理世界標記和世界目標銷的行為。"
		L["Config - WaypointSystem - Type"] = "啟用"
		L["Config - WaypointSystem - Type - Both"] = "所有"
		L["Config - WaypointSystem - Type - Waypoint"] = "路徑點"
		L["Config - WaypointSystem - Type - Pinpoint"] = "標記點"
		L["Config - WaypointSystem - General"] = "通用"
		L["Config - WaypointSystem - General - Transition Distance"] = "標記點距離"
		L["Config - WaypointSystem - General - Transition Distance - Description"] = "標記點顯示的最大距離。"
		L["Config - WaypointSystem - General - Hide Distance"] = "最小距離"
		L["Config - WaypointSystem - General - Hide Distance - Description"] = "超出距離後隱藏路徑點和標記點。"
		L["Config - WaypointSystem - Waypoint"] = "路徑點"
		L["Config - WaypointSystem - WaypointFooterType"] = "附加信息"
		L["Config - WaypointSystem - WaypointFooterType - Both"] = "全部"
		L["Config - WaypointSystem - WaypointFooterType - Distance"] = "距離"
		L["Config - WaypointSystem - WaypointFooterType - ETA"] = "到達時間"
		L["Config - WaypointSystem - WaypointFooterType - None"] = "沒有"
		L["Config - WaypointSystem - WaypointFooterOpacity"] = "透明度"
		L["Config - WaypointSystem - WaypointScale"] = "路徑點大小"
		L["Config - WaypointSystem - WaypointScale - Description"] = "路徑點的大小會跟隨距離變化。此選項用於調整整體大小。"
		L["Config - WaypointSystem - WaypointMinScale"] = "最小%"
		L["Config - WaypointSystem - WaypointMinScale - Description"] = "可縮小到的最小百分比。"
		L["Config - WaypointSystem - WaypointMaxScale"] = "最大%"
		L["Config - WaypointSystem - WaypointMaxScale - Description"] = "可放大到的最大百分比。"
		L["Config - WaypointSystem - Pinpoint"] = "標記點"
		L["Config - WaypointSystem - PinpointScale"] = "標記點大小"
		L["Config - WaypointSystem - PinpointDetail"] = "顯示擴展信息"
		L["Config - WaypointSystem - PinpointDetail - Description"] = "包含額外的信息，例如名稱/描述。"

		L["Config - Appearance"] = "外觀"
		L["Config - Appearance - Title"] = "外觀"
		L["Config - Appearance - Title - Subtext"] = "自定義用戶界面的外觀。"

		L["Config - Audio"] = "音頻"
		L["Config - Audio - Title"] = "音頻"
		L["Config - Audio - Title - Subtext"] = "Waypoint UI音頻效果的配置。"
		L["Config - Audio - General"] = "通用"
		L["Config - Audio - General - EnableGlobalAudio"] = "啟用音頻"

		L["Config - About"] = "關於"
		L["Config - About - Contributors"] = "貢獻者"
		L["Config - About - Developer"] = "開發者"
	end

	--------------------------------
	-- CONTRIBUTORS
	--------------------------------

	do
		L["Contributors - ZamestoTV - Description"] = "翻譯員-俄語"
		L["Contributors - huchang47 - Description"] = "翻譯員-中文（簡體）"
		L["Contributors - BlueNightSky - Description"] = "翻譯員-中文（繁體）"
		L["Contributors - Crazyyoungs — Description"] = "翻譯員-韓語"
		L["Contributors - y45853160 - Description"] = "代碼--Beta Bug修復"
	end
end

NS:Load()
