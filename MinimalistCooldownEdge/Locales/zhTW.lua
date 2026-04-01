-- zhTW.lua (Traditional Chinese)
local L = LibStub("AceLocale-3.0"):NewLocale("MinimalistCooldownEdge", "zhTW")
if not L then return end

-- 核心
L["Cannot open options in combat."] = "戰鬥中無法打開選項。"
L["MiniCC test command is unavailable."] = "MiniCC 測試命令不可用。"

-- 分類名稱
L["Action Bars"] = "動作條"
L["Nameplates"] = "姓名板"
L["Unit Frames"] = "單位框體"
L["CooldownManager"] = "CooldownManager"
L["MiniCC"] = "MiniCC"
L["Others"] = "其他"

-- 分組標題
L["General"] = "常規"
L["Typography (Cooldown Numbers)"] = "字體排版（冷卻數字）"
L["Swipe Animation"] = "掃動動畫"
L["Stack Counters / Charges"] = "層數計數 / 充能"
L["Maintenance"] = "維護"
L["Danger Zone"] = "危險區域"
L["Style"] = "樣式"
L["Positioning"] = "定位"
L["CooldownManager Viewers"] = "CooldownManager 查看器"
L["MiniCC Frame Types"] = "MiniCC 框體類型"

-- 開關與設置
L["Enable %s"] = "啟用 %s"
L["Toggle styling for this category."] = "切換此分類的樣式。"
L["Font Face"] = "字體"
L["Font"] = "字體"
L["Size"] = "大小"
L["Outline"] = "描邊"
L["Color"] = "顏色"
L["Hide Numbers"] = "隱藏數字"
L["Compact Party / Raid Aura Text"] = "緊湊小隊/團隊光環文字"
L["Enable Party Aura Text"] = "啟用小隊光環文字"
L["Enable Raid Aura Text"] = "啟用團隊光環文字"
L["Hide the text entirely (useful if you only want the swipe edge or stacks)."] = "完全隱藏文字（若只需保留掃動邊緣或層數，此選項很有用）。"
L["Shows styled countdown text on Blizzard CompactPartyFrame buff and debuff icons. Disabling this hides aura countdown text on party frames."] = "在暴雪緊湊小隊框體的增益與減益圖標上顯示帶樣式的倒計時文字。禁用後會隱藏小隊框體上的光環倒計時文字。"
L["Shows styled countdown text on Blizzard CompactRaidFrame buff and debuff icons. Disabling this hides aura countdown text on raid frames."] = "在暴雪緊湊團隊框體的增益與減益圖標上顯示帶樣式的倒計時文字。禁用後會隱藏團隊框體上的光環倒計時文字。"
L["Anchor Point"] = "錨點"
L["Offset X"] = "X 偏移"
L["Offset Y"] = "Y 偏移"
L["Essential Viewer Size"] = "Essential 查看器大小"
L["Utility Viewer Size"] = "Utility 查看器大小"
L["Buff Icon Viewer Size"] = "增益圖標查看器大小"
L["CC Text Size"] = "CC 文字大小"
L["Nameplates Text Size"] = "姓名板文字大小"
L["Portraits Text Size"] = "頭像文字大小"
L["Alerts / Overlay Text Size"] = "警報 / 覆蓋層文字大小"
L["Toggle Test Icons"] = "切換測試圖標"
L["Show Swipe Edge"] = "顯示掃動邊緣"
L["Shows the white line indicating cooldown progress."] = "顯示表示冷卻進度的白色線條。"
L["Edge Thickness"] = "邊緣厚度"
L["Scale of the swipe line (1.0 = Default)."] = "掃動線條的縮放比例（1.0 = 默認）。"
L["Customize Stack Text"] = "自定義層數文字"
L["Take control over the charge counter (e.g., 2 stacks of Conflagrate)."] = "接管充能計數器（例如：燃燒的 2 層充能）。"
L["Reset %s"] = "重置 %s"
L["Revert this category to default settings."] = "將此分類恢復為默認設置。"
L["Toggle MiniCC's built-in test icons using /minicc test."] = "使用 /minicc test 切換 MiniCC 內置測試圖標。"

-- 描邊選項
L["None"] = "無"
L["Thick"] = "粗"
L["Mono"] = "單色"

-- 錨點選項
L["Bottom Right"] = "右下"
L["Bottom Left"] = "左下"
L["Top Right"] = "右上"
L["Top Left"] = "左上"
L["Center"] = "居中"

-- 常規標簽頁
L["Factory Reset (All)"] = "恢復出廠設置（全部）"
L["Resets the entire profile to default values and reloads the UI."] = "將整個配置文件重置為默認值並重新加載界面。"
L["Import / Export"] = "導入 / 導出"
L["PROFILE_IMPORT_EXPORT_DESC"] = "將當前 AceDB 配置文件導出為可分享的字符串，或導入字符串以替換當前配置文件設置。"
L["Export current profile"] = "導出當前配置文件"
L["Generate export"] = "生成導出"
L["Export code"] = "導出代碼"
L["Generate an export string, then click inside this box and copy it with Ctrl+C."] = "生成導出字符串後，點擊此框並使用 Ctrl+C 復製。"
L["Import profile"] = "導入配置文件"
L["Import code"] = "導入代碼"
L["Paste an exported string here, then click Import."] = "在此粘貼導出的字符串，然後點擊導入。"
L["Import"] = "導入"
L["Importing will overwrite the current profile settings. Continue?"] = "導入將覆蓋當前配置文件設置。是否繼續？"
L["Export string generated. Copy it with Ctrl+C."] = "導出字符串已生成。請使用 Ctrl+C 復製。"
L["Profile import completed."] = "配置文件導入完成。"
L["No active profile available."] = "當前沒有可用的活動配置文件。"
L["Failed to encode export string."] = "導出字符串編碼失敗。"
L["Paste an import string first."] = "請先粘貼導入字符串。"
L["Invalid import string format."] = "導入字符串格式無效。"
L["Failed to decode import string."] = "導入字符串解碼失敗。"
L["Failed to decompress import string."] = "導入字符串解壓失敗。"
L["Failed to deserialize import string."] = "導入字符串反序列化失敗。"

-- 橫幅
L["BANNER_DESC"] = "為你的冷卻提供極簡配置。選擇左側的分類即可開始。"

-- 聊天消息
L["%s settings reset."] = "%s 設置已重置。"
L["Profile reset. Reloading UI..."] = "配置文件已重置。正在重新加載界面..."

-- 狀態指示
L["ON"] = "開"
L["OFF"] = "關"

-- 總覽面板
L["Enable categories styling"] = "啟用分類樣式"
L["LIVE_CONTROLS_DESC"] = "更改會立即生效。只啟用你真正會用到的分類，讓界面更簡潔。"
L["COMPACT_PARTY_AURA_TEXT_DESC"] = "在暴雪緊湊小隊框體和緊湊團隊框體的增益與減益圖標上顯示帶樣式的倒計時文字。小隊和團隊可分別切換。此功能獨立於「其他」分類。"

-- 鏈接
L["Copy this link to open the CurseForge project page in your browser."] = "復製此鏈接即可在瀏覽器中打開 CurseForge 項目頁面。"
L["Copy this link to view other projects from Anahkas on CurseForge."] = "復製此鏈接即可查看 Anahkas 在 CurseForge 上的其他項目。"

-- 幫助
L["Help & Support"] = "幫助與支持"
L["Project"] = "項目"
L["Useful Addons"] = "實用插件"
L["Support & Feedback"] = "支持與反饋"
L["MCE_HELP_INTRO"] = "這裏有項目的快捷鏈接，以及幾個值得一試的插件。"
L["HELP_SUPPORT_DESC"] = "歡迎隨時提出建議和反饋。\n\n如果你發現了錯誤或有功能想法，歡迎在 CurseForge 留言或發送私信。"
L["HELP_COMPANION_DESC"] = "幾款與 MiniCE 搭配很合適的簡潔插件。"
L["HELP_MINICC_DESC"] = "緊湊型控製效果追蹤器。MiniCE 也能美化它的文字。"
L["Copy this link to open the MiniCC CurseForge page in your browser."] = "復製此鏈接即可在瀏覽器中打開 MiniCC 的 CurseForge 頁面。"
L["HELP_PVPTAB_DESC"] = "讓 TAB 在 PvP 中只選中玩家。非常適合競技場和戰場。"
L["Copy this link to open Smart PvP Tab Targeting on CurseForge."] = "復製此鏈接即可打開 Smart PvP Tab Targeting 的 CurseForge 頁面。"

-- 快速開關面板
L["QUICK_TOGGLES_DESC"] = "在一個地方切換你的主要冷卻分類。"

-- 危險區域 / 維護
L["DANGER_ZONE_DESC"] = "此操作無法撤銷。你的配置文件將被完全重置，並重新加載界面。"
L["MAINTENANCE_DESC"] = "將此分類恢復為出廠默認設置。其他分類不受影響。"

-- 分類描述
L["ACTIONBAR_DESC"] = "自定義主動作條上的冷卻，包括 Bartender4 和 Dominos。"
L["NAMEPLATE_DESC"] = "設置敵對和友方姓名板上顯示的冷卻樣式（Plater、KuiNameplates 等）。"
L["UNITFRAME_DESC"] = "調整玩家、目標和焦點單位框體上的冷卻樣式。"
L["COOLDOWNMANAGER_DESC"] = "為 CooldownManager 查看器提供統一的圖標樣式。倒計時文字大小可分別為 Essential、Utility 和增益圖標查看器單獨設置。"
L["MINICC_DESC"] = "MiniCC 冷卻圖標的專用樣式。加載 MiniCC 時，可支持其控製效果圖標、姓名板、頭像和覆蓋層模塊。"
L["OTHERS_DESC"] = "用於不屬於其他分類的冷卻的匯總分類（背包、菜單、雜項插件）。"

-- 動態文字顏色
L["Dynamic Text Colors"] = "動態文字顏色"
L["Color by Remaining Time"] = "按剩余時間著色"
L["Dynamically colors the countdown text based on how much time is left."] = "根據剩余時間動態改變倒計時文字顏色。"
L["DYNAMIC_COLORS_DESC"] = "根據剩余冷卻時長改變文字顏色。啟用後會覆蓋上方的靜態顏色。"
L["DYNAMIC_COLORS_GENERAL_DESC"] = "將相同的剩余時間閾值應用到所有已啟用的 MiniCE 分類，包括緊湊小隊/團隊光環文字。即使暴雪提供的是隱藏數值，跨越午夜時也能安全處理持續時間。"
L["Expiring Soon"] = "即將結束"
L["Short Duration"] = "短持續時間"
L["Long Duration"] = "長持續時間"
L["Beyond Thresholds"] = "超過閾值"
L["Threshold (seconds)"] = "閾值（秒）"
L["Default Color"] = "默認顏色"
L["Color used when the remaining time exceeds all thresholds."] = "當剩余時間超過所有閾值時使用的顏色。"

-- 縮寫
L["Abbreviate Above"] = "縮寫閾值"
L["Abbreviate Above (seconds)"] = "縮寫閾值（秒）"
L["Cooldown numbers above this threshold will be abbreviated (e.g. 5m instead of 300)."] = "超過此閾值的冷卻數字將被縮寫（例如顯示 5m 而不是 300）。"
L["ABBREV_THRESHOLD_DESC"] = "控製冷卻數字何時切換為縮寫格式。超過此閾值的計時器將顯示縮寫值，如 5m 或 1h。"