if not (GetLocale() == "zhTW") then
    return
end

local _, AddOn = ...
local L = AddOn.L
L = L or {}

L["Click to toggle window"] = "點擊打開窗口"
L["Debug"] = "排錯"
L["Default Whisper Message"] = "義父，[item]能賞賜給孩兒嗎?"
L["Hide minimap button"] = "隱藏小地圖圖標"
L["ILvl"] = "裝等"
L["Item"] = "裝備"
L["Looter"] = "拾取者"
L["Looter Eq"] = "拾取者的裝備"
L["Minimum itemlevel allowed"] = "最低允許的裝等"
L["Minimum itemlevels lower"] = "顯示低於你裝等多少的裝備"
L["Toggle Window"] = "打開窗口"
L["Whisper"] = "私聊"
L["Whisper Message"] = "私聊發送的信息（用[item]來表示你需要的裝備，|cff19CCF9編輯完畢後請按回車保存。|r）"
L["Open loot window after encounter"] = "在戰鬥結束後打開窗口"
L["Right-click to lock Minimap Button"] = "右擊鎖定小地圖圖標"
L["MINIMAP_ICON_TOOLTIP1"] = "單擊以切換窗口"
L["MINIMAP_ICON_TOOLTIP2"] = "右鍵單擊打開你要這裝備嗎？選項面板"
L["OPTIONS_DONT_CHECK_ISITEMUPGRADE"] =
"為您顯示所有項目（如果選中，則可以看到項目級別以下的項目）"
L["OPTIONS_SHOW_EVERYWHERE"] = "顯示在所有地方（不僅在實例中）"
L["OPTIONS_CHECK_TRANSMOG"] = "驗證項目是否可傳輸（需要CanIMogIt插件）"
L["OPTIONS_CHECK_TRANSMOG_OTHER_SOURCES"] = "還顯示從其他來源學習的項目（需要CanIMogIt插件）"
L["OPTIONS_CHECK_CHAT_SHOW_LOOT_FRAME"] = "當可分類物品從任何暴徒（不僅是老板）手中掉落時，顯示戰利品框"
L["CanIMogIt"] = "幻化"
L["SELECT_OPTION_DISABLED"] = "默認"
L["SELECT_OPTION_ONLY_DUNGEON_RAID"] = "僅在地牢或突襲中"
L["SELECT_OPTION_EVERYWHERE"] = "所有地方"
L["OPTIONS_CHECK_MOUNTS"] = "檢查坐騎"
L["OPTIONS_CHECK_TOYS"] = "檢查玩具"
L["OPTIONS_CHECK_PETS"] = "檢查寵物"