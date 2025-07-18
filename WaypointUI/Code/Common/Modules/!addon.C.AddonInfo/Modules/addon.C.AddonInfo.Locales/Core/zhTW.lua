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
		L["Config - General - Title - Subtext"] = "自定義全局設置。"
		L["Config - General - Preferences"] = "偏好設置"
		L["Config - General - Preferences - Meter"] = "單位使用米，而不是碼"
		L["Config - General - Preferences - Meter - Description"] = "將度量單位更改為公製。"
		L["Config - General - Reset"] = "重置"
		L["Config - General - Reset - Button"] = "重置為默認設置"
		L["Config - General - Reset - Confirm"] = "你確定要重置所有設置嗎？"
		L["Config - General - Reset - Confirm - Yes"] = "確定"
		L["Config - General - Reset - Confirm - No"] = "取消"

		L["Config - WaypointSystem"] = "路徑點"
		L["Config - WaypointSystem - Title"] = "路徑點"
		L["Config - WaypointSystem - Title - Subtext"] = "管理在世界狀態時，任務目標點的行為。"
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
		L["Config - WaypointSystem - Waypoint - Footer - Type"] = "附加信息"
		L["Config - WaypointSystem - Waypoint - Footer - Type - Both"] = "所有"
		L["Config - WaypointSystem - Waypoint - Footer - Type - Distance"] = "距離"
		L["Config - WaypointSystem - Waypoint - Footer - Type - ETA"] = "到達時間"
		L["Config - WaypointSystem - Waypoint - Footer - Type - None"] = "無"
		L["Config - WaypointSystem - Pinpoint"] = "標記點"
		L["Config - WaypointSystem - Pinpoint - Info"] = "顯示信息"
		L["Config - WaypointSystem - Pinpoint - Info - Extended"] = "顯示擴展信息"
		L["Config - WaypointSystem - Pinpoint - Info - Extended - Description"] = "包含擴展的信息，例如名稱和描述。"
		L["Config - WaypointSystem - Navigator"] = "導航"
		L["Config - WaypointSystem - Navigator - Enable"] = "顯示"
		L["Config - WaypointSystem - Navigator - Enable - Description"] = "當路徑點或標記點位於屏幕外，導航將會指示其方向。"

		L["Config - Appearance"] = "外觀"
		L["Config - Appearance - Title"] = "外觀"
		L["Config - Appearance - Title - Subtext"] = "自定義用戶界面的外觀。"
		L["Config - Appearance - Waypoint"] = "路徑點"
		L["Config - Appearance - Waypoint - Scale"] = "路徑點大小"
		L["Config - Appearance - Waypoint - Scale - Description"] = "路徑點的大小會跟隨距離變化。此選項用於調整整體大小。"
		L["Config - Appearance - Waypoint - Scale - Min"] = "最小百分比"
		L["Config - Appearance - Waypoint - Scale - Min - Description"] = "可縮小到的最小百分比。"
		L["Config - Appearance - Waypoint - Scale - Max"] = "最大百分比"
		L["Config - Appearance - Waypoint - Scale - Max - Description"] = "可放大到的最大百分比。"
		L["Config - Appearance - Waypoint - Beam"] = "顯示光束"
		L["Config - Appearance - Waypoint - Beam - Alpha"] = "透明度"
		L["Config - Appearance - Waypoint - Footer"] = "顯示信息文本"
		L["Config - Appearance - Waypoint - Footer - Scale"] = "大小"
		L["Config - Appearance - Waypoint - Footer - Alpha"] = "信息文本透明度"
		L["Config - Appearance - Pinpoint"] = "標記點"
		L["Config - Appearance - Pinpoint - Scale"] = "標記點大小"
		L["Config - Appearance - Navigator"] = "導航"
		L["Config - Appearance - Navigator - Scale"] = "大小"
		L["Config - Appearance - Navigator - Alpha"] = "透明度"
		L["Config - Appearance - Visual"] = "視覺"
		L["Config - Appearance - Visual - UseCustomColor"] = "使用自定義顏色"
		L["Config - Appearance - Visual - UseCustomColor - Color"] = "顏色"
		L["Config - Appearance - Visual - UseCustomColor - TintIcon"] = "圖標染色"
		L["Config - Appearance - Visual - UseCustomColor - Reset"] = "重置"
		L["Config - Appearance - Visual - UseCustomColor - Quest - Complete - Default"] = "普通任務"
		L["Config - Appearance - Visual - UseCustomColor - Quest - Complete - Repeatable"] = "重復任務"
		L["Config - Appearance - Visual - UseCustomColor - Quest - Complete - Important"] = "重要任務"
		L["Config - Appearance - Visual - UseCustomColor - Quest - Incomplete"] = "未完成任務"
		L["Config - Appearance - Visual - UseCustomColor - Neutral"] = "通用路徑點"

		L["Config - Audio"] = "音效"
		L["Config - Audio - Title"] = "音效"
		L["Config - Audio - Title - Subtext"] = "管理Waypoint UI的音效選項。"
		L["Config - Audio - General"] = "通用"
		L["Config - Audio - General - EnableGlobalAudio"] = "啟用音效"
		L["Config - Audio - Customize"] = "Customize"
		L["Config - Audio - Customize - UseCustomAudio"] = "使用自定義音頻"
		L["Config - Audio - Customize - UseCustomAudio - Sound ID"] = "聲音ID"
		L["Config - Audio - Customize - UseCustomAudio - Sound ID - Placeholder"] = "自定義ID"
		L["Config - Audio - Customize - UseCustomAudio - Preview"] = "預覽"
		L["Config - Audio - Customize - UseCustomAudio - Reset"] = "重置"
		L["Config - Audio - Customize - UseCustomAudio - WaypointShow"] = "顯示路徑點"
		L["Config - Audio - Customize - UseCustomAudio - PinpointShow"] = "顯示標記點"

		L["Config - About"] = "關於"
		L["Config - About - Contributors"] = "貢獻者"
		L["Config - About - Developer"] = "開發者"
		L["Config - About - Developer - AdaptiveX"] = "自適應X"
	end

	--------------------------------
	-- CONTRIBUTORS
	--------------------------------

	do
		L["Contributors - ZamestoTV"] = "ZamestoTV"
		L["Contributors - ZamestoTV - Description"] = "翻譯者 — 俄語"
		L["Contributors - huchang47"] = "huchang47"
		L["Contributors - huchang47 - Description"] = "翻譯者 — 簡體中文"
		L["Contributors - BlueNightSky"] = "BlueNightSky"
		L["Contributors - BlueNightSky - Description"] = "翻譯者 — 繁體中文"
		L["Contributors - Crazyyoungs"] = "Crazyyoungs"
		L["Contributors - Crazyyoungs - Description"] = "翻譯者 — 韓語"
		L["Contributors - Klep"] = "Klep"
		L["Contributors - Klep - Description"] = "翻譯者 — 法語"
		L["Contributors - y45853160"] = "y45853160"
		L["Contributors - y45853160 - Description"] = "編碼者 — 修復Bug"
		L["Contributors - lemieszek"] = "lemieszek"
		L["Contributors - lemieszek - Description"] = "編碼者 — 修復Bug"
	end
end

NS:Load()
