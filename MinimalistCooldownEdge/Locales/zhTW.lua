-- zhTW.lua (Traditional Chinese)
local L = LibStub("AceLocale-3.0"):NewLocale("MinimalistCooldownEdge", "zhTW")
if not L then return end

-- Core
L["Cannot open options in combat."] = "戰鬥中無法打開選項。"
L["MiniCC test command is unavailable."] = "MiniCC測試命令不可用。"

-- Category Names
L["Action Bars"] = "動作條"
L["Nameplates"] = "姓名板"
L["Unit Frames"] = "單位框架"
L["CooldownManager"] = "冷卻管理器"
L["MiniCC"] = "MiniCC"
L["Others"] = "其他"
L["Profiles"] = "配置文件"

-- Group Headers
L["General"] = "常規"
L["Typography (Cooldown Numbers)"] = "字體樣式（冷卻數字）"
L["Swipe Animation"] = "掃光動畫"
L["Stack Counters / Charges"] = "層數計數/充能"
L["Maintenance"] = "維護"
L["Danger Zone"] = "危險區域"
L["Style"] = "樣式"
L["Positioning"] = "位置"
L["CooldownManager Viewers"] = "冷卻管理器查看器"
L["MiniCC Frame Types"] = "MiniCC框架類型"

-- Toggles & Settings
L["Enable %s"] = "啟用%s"
L["Toggle styling for this category."] = "切換此類別樣式的啟用狀態。"
L["Font Face"] = "字體"
L["Font"] = "字體"
L["Size"] = "大小"
L["Outline"] = "描邊"
L["Color"] = "顏色"
L["Hide Numbers"] = "隱藏數字"
L["Compact Party / Raid Aura Text"] = "緊湊隊伍/團隊光環文字"
L["Enable Party Aura Text"] = "啟用隊伍光環文字"
L["Enable Raid Aura Text"] = "啟用團隊光環文字"
L["Hide the text entirely (useful if you only want the swipe edge or stacks)."] = "完全隱藏文字（如果你只想顯示掃光邊緣或層數時有用）。"
L["Shows styled countdown text on Blizzard CompactPartyFrame buff and debuff icons. Disabling this hides aura countdown text on party frames."] = "在暴雪緊湊隊伍框架的增益和減益圖標上顯示樣式化的倒計時文字。禁用此項將隱藏隊伍框架上的光環倒計時文字。"
L["Shows styled countdown text on Blizzard CompactRaidFrame buff and debuff icons. Disabling this hides aura countdown text on raid frames."] = "在暴雪緊湊團隊框架的增益和減益圖標上顯示樣式化的倒計時文字。禁用此項將隱藏團隊框架上的光環倒計時文字。"
L["Anchor Point"] = "錨點"
L["Offset X"] = "X偏移"
L["Offset Y"] = "Y偏移"
L["Essential Viewer Size"] = "基礎查看器大小"
L["Utility Viewer Size"] = "實用查看器大小"
L["Buff Icon Viewer Size"] = "增益圖標查看器大小"
L["CC Text Size"] = "控場文字大小"
L["Nameplates Text Size"] = "姓名板文字大小"
L["Portraits Text Size"] = "頭像文字大小"
L["Alerts / Overlay Text Size"] = "警報/覆蓋文字大小"
L["Toggle Test Icons"] = "切換測試圖標"
L["Show Swipe Edge"] = "顯示掃光邊緣"
L["Shows the white line indicating cooldown progress."] = "顯示表示冷卻進度的白色線條。"
L["Edge Thickness"] = "邊緣厚度"
L["Scale of the swipe line (1.0 = Default)."] = "掃光線的縮放比例（1.0=默認）。"
L["Customize Stack Text"] = "自定義層數文字"
L["Take control over the charge counter (e.g., 2 stacks of Conflagrate)."] = "控製充能計數（例如，燃燒的2層）。"
L["Reset %s"] = "重置%s"
L["Revert this category to default settings."] = "將此類別恢復為默認設置。"
L["Toggle MiniCC's built-in test icons using /minicc test."] = "使用/minicc test切換MiniCC內置測試圖標。"

-- Outline Values
L["None"] = "無"
L["Thick"] = "粗"
L["Mono"] = "單色"

-- Anchor Point Values
L["Bottom Right"] = "右下"
L["Bottom Left"] = "左下"
L["Top Right"] = "右上"
L["Top Left"] = "左上"
L["Center"] = "中心"

-- General Tab
L["Factory Reset (All)"] = "恢復出廠設置（全部）"
L["Resets the entire profile to default values and reloads the UI."] = "重置整個配置文件為默認值並重新加載界面。"
L["Import / Export"] = "導入/導出"
L["PROFILE_IMPORT_EXPORT_DESC"] = "將當前AceDB配置文件導出為可分享的字符串，或導入字符串以替換當前配置文件設置。"
L["Export current profile"] = "導出當前配置文件"
L["Generate export"] = "生成導出"
L["Export code"] = "導出代碼"
L["Generate an export string, then click inside this box and copy it with Ctrl+C."] = "生成導出字符串，然後點擊此框並使用Ctrl+C復製。"
L["Import profile"] = "導入配置文件"
L["Import code"] = "導入代碼"
L["Paste an exported string here, then click Import."] = "在此粘貼導出的字符串，然後點擊導入。"
L["Import"] = "導入"
L["Importing will overwrite the current profile settings. Continue?"] = "導入將覆蓋當前配置文件設置。是否繼續？"
L["Export string generated. Copy it with Ctrl+C."] = "導出字符串已生成。使用Ctrl+C復製。"
L["Profile import completed."] = "配置文件導入完成。"
L["No active profile available."] = "沒有可用的活動配置文件。"
L["Failed to encode export string."] = "編碼導出字符串失敗。"
L["Paste an import string first."] = "請先粘貼導入字符串。"
L["Invalid import string format."] = "無效的導入字符串格式。"
L["Failed to decode import string."] = "解碼導入字符串失敗。"
L["Failed to decompress import string."] = "解壓縮導入字符串失敗。"
L["Failed to deserialize import string."] = "反序列化導入字符串失敗。"

-- Banner
L["BANNER_DESC"] = "Minimalist冷卻配置。從左側選擇類別開始。"

-- Chat Messages
L["%s settings reset."] = "%s設置已重置。"
L["Profile reset. Reloading UI..."] = "配置文件已重置。正在重載界面..."

-- Status Indicators
L["ON"] = "開"
L["OFF"] = "關"

-- General Dashboard
L["Enable categories styling"] = "啟用類別樣式"
L["LIVE_CONTROLS_DESC"] = "更改即時生效。僅保留你實際使用的類別以獲得更簡潔的設置。"
L["COMPACT_PARTY_AURA_TEXT_DESC"] = "在暴雪緊湊隊伍框架和緊湊團隊框架的增益和減益圖標上顯示樣式化的倒計時文字。隊伍和團隊可單獨切換。此設置獨立於其他類別。"

-- Links
L["Copy this link to open the CurseForge project page in your browser."] = "復製此鏈接以在瀏覽器中打開CurseForge項目頁面。"
L["Copy this link to view other projects from Anahkas on CurseForge."] = "復製此鏈接以在CurseForge上查看Anahkas的其他項目。"

-- Help
L["Help & Support"] = "幫助與支持"
L["Project"] = "項目"
L["Useful Addons"] = "實用插件"
L["Support & Feedback"] = "支持與反饋"
L["MCE_HELP_INTRO"] = "快速項目鏈接和幾個值得嘗試的插件。"
L["HELP_SUPPORT_DESC"] = "歡迎提供建議和反饋。\n\n如果你發現bug或有功能想法，歡迎在CurseForge上留言或私信。"
L["HELP_COMPANION_DESC"] = "與MiniCE搭配良好的簡潔選擇。"
L["HELP_MINICC_DESC"] = "緊湊控場追蹤器。MiniCE也可以為其文字設置樣式。"
L["Copy this link to open the MiniCC CurseForge page in your browser."] = "復製此鏈接以在瀏覽器中打開MiniCC的CurseForge頁面。"
L["HELP_PVPTAB_DESC"] = "使TAB鍵在PvP中僅選擇玩家。適用於競技場和戰場。"
L["Copy this link to open Smart PvP Tab Targeting on CurseForge."] = "復製此鏈接以在CurseForge上打開Smart PvP Tab Targeting。"

-- Quick Toggles Dashboard
L["QUICK_TOGGLES_DESC"] = "從一個位置切換你的主要冷卻類別。"

-- Danger Zone / Maintenance
L["DANGER_ZONE_DESC"] = "此操作無法撤消。你的配置文件將被完全重置，界面將重新加載。"
L["MAINTENANCE_DESC"] = "將此類別恢復為出廠默認設置。其他類別不受影響。"

-- Category Descriptions
L["ACTIONBAR_DESC"] = "自定義你的主動作條上的冷卻樣式，包括Bartender4、Dominos和ElvUI動作條。"
L["NAMEPLATE_DESC"] = "設置敵人和友好姓名板上顯示的冷卻樣式（Plater、KuiNameplates等）。"
L["UNITFRAME_DESC"] = "調整玩家、目標和焦點單位框架上的冷卻樣式。"
L["COOLDOWNMANAGER_DESC"] = "冷卻管理器查看器的共享圖標樣式。倒計時文字大小可為基礎、實用和增益圖標查看器獨立設置。"
L["MINICC_DESC"] = "MiniCC冷卻圖標的專用樣式。支持MiniCC的控場圖標、姓名板、頭像和覆蓋樣式模塊（當MiniCC加載時）。"
L["OTHERS_DESC"] = "不屬於其他類別的冷卻的匯總（背包、菜單、雜項插件）。"

-- Dynamic Text Colors
L["Dynamic Text Colors"] = "動態文字顏色"
L["Color by Remaining Time"] = "根據剩余時間著色"
L["Dynamically colors the countdown text based on how much time is left."] = "根據剩余時間動態為倒計時文字著色。"
L["DYNAMIC_COLORS_DESC"] = "根據剩余冷卻時間改變文字顏色。啟用時覆蓋上方的靜態顏色。"
L["DYNAMIC_COLORS_GENERAL_DESC"] = "將相同的剩余時間閾值應用於每個啟用的MiniCE類別，包括緊湊隊伍/團隊光環文字。當暴雪暴露秘密值時，使用午夜安全的持續時間處理。"
L["Expiring Soon"] = "即將結束"
L["Short Duration"] = "短時"
L["Long Duration"] = "長時"
L["Beyond Thresholds"] = "超出閾值"
L["Threshold (seconds)"] = "閾值（秒）"
L["Default Color"] = "默認顏色"
L["Color used when the remaining time exceeds all thresholds."] = "當剩余時間超出所有閾值時使用的顏色。"

-- Abbreviation
L["Abbreviate Above"] = "縮寫閾值"
L["Abbreviate Above (seconds)"] = "縮寫閾值（秒）"
L["Cooldown numbers above this threshold will be abbreviated (e.g. 5m instead of 300)."] = "超過此閾值的冷卻數字將被縮寫（例如顯示5m而不是300）。"
L["ABBREV_THRESHOLD_DESC"] = "控製冷卻數字何時切換到縮寫格式。超過此閾值的計時器顯示縮短的值，如5m或1h。"