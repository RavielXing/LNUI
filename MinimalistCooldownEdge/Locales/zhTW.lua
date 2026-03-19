-- zhTW.lua (Traditional Chinese)
local L = LibStub("AceLocale-3.0"):NewLocale("MinimalistCooldownEdge", "zhTW")
if not L then return end

-- Core
L["Cannot open options in combat."] = "不能在戰鬥中打開選項。"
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
L["Typography (Cooldown Numbers)"] = "字體（冷卻數字）"
L["Swipe Animation"] = "掃光動畫"
L["Stack Counters / Charges"] = "層數計數器/充能"
L["Maintenance"] = "維護"
L["Danger Zone"] = "危險區域"
L["Style"] = "樣式"
L["Positioning"] = "位置"
L["CooldownManager Viewers"] = "冷卻管理器視圖"
L["MiniCC Frame Types"] = "MiniCC框架類型"

-- Toggles & Settings
L["Enable %s"] = "啓用 %s"
L["Toggle styling for this category."] = "切換此類別樣式。"
L["Font Face"] = "字體"
L["Font"] = "字體"
L["Size"] = "大小"
L["Outline"] = "描邊"
L["Color"] = "顔色"
L["Hide Numbers"] = "隱藏數字"
L["Compact Party / Raid Aura Text"] = "緊湊隊伍/團隊光環文本"
L["Enable Party Aura Text"] = "啓用隊伍光環文本"
L["Enable Raid Aura Text"] = "啓用團隊光環文本"
L["Hide the text entirely (useful if you only want the swipe edge or stacks)."] = "完全隱藏文本（如果只需掃光邊緣或層數時有用）。"
L["Shows styled countdown text on Blizzard CompactPartyFrame buff and debuff icons. Disabling this hides aura countdown text on party frames."] = "在暴雪緊湊隊伍框架的增益/減益圖標上顯示樣式倒計時文本。禁用後隱藏隊伍框架上的光環倒計時文本。"
L["Shows styled countdown text on Blizzard CompactRaidFrame buff and debuff icons. Disabling this hides aura countdown text on raid frames."] = "在暴雪緊湊團隊框架的增益/減益圖標上顯示樣式倒計時文本。禁用後隱藏團隊框架上的光環倒計時文本。"
L["Anchor Point"] = "錨點"
L["Offset X"] = "X偏移"
L["Offset Y"] = "Y偏移"
L["Essential Viewer Size"] = "核心視圖大小"
L["Utility Viewer Size"] = "實用視圖大小"
L["Buff Icon Viewer Size"] = "增益圖標視圖大小"
L["CC Text Size"] = "控場文本大小"
L["Nameplates Text Size"] = "姓名板文本大小"
L["Portraits Text Size"] = "頭像文本大小"
L["Alerts / Overlay Text Size"] = "警報/覆蓋文本大小"
L["Toggle Test Icons"] = "切換測試圖標"
L["Show Swipe Animation"] = "顯示掃光動畫"
L["Shows the dark overlay that sweeps during a cooldown."] = "顯示冷卻期間掃過的暗色覆蓋層。"
L["Show Swipe Edge"] = "顯示掃光邊緣"
L["Shows the white line indicating cooldown progress."] = "顯示指示冷卻進度的白線。"
L["Edge Thickness"] = "邊緣粗細"
L["Scale of the swipe line (1.0 = Default)."] = "掃光線縮放 (1.0 = 默認)。"
L["Swipe Shade Alpha"] = "掃光暗色透明度"
L["0% = transparent, 100% = full dark."] = "0% = 透明，100% = 完全暗色。"
L["Customize Stack Text"] = "自定義層數文本"
L["Take control over the charge counter (e.g., 2 stacks of Conflagrate)."] = "控制充能計數器 (例如：2層燃燒)。"
L["Hide Charge Timers"] = "隱藏充能計時器"
L["Hide timers while charges are restoring (only show timer when all charges are spent)."] = "充能恢複時隱藏計時器 (僅當所有充能消耗完時顯示)。"
L["Hide Stack Text"] = "隱藏層數文本"
L["Hide stacks and charges entirely."] = "完全隱藏層數和充能。"
L["Reset %s"] = "重置 %s"
L["Revert this category to default settings."] = "將該類別恢複爲默認設置。"
L["Toggle MiniCC's built-in test icons using /minicc test."] = "使用 /minicc test 切換 MiniCC 的內置測試圖標。"

-- Outline Values
L["None"] = "無"
L["Thick"] = "粗"
L["Mono"] = "等寬"

-- Anchor Point Values
L["Bottom Right"] = "右下"
L["Bottom Left"] = "左下"
L["Top Right"] = "右上"
L["Top Left"] = "左上"
L["Center"] = "居中"

-- General Tab
L["Factory Reset (All)"] = "恢複出廠設置 (全部)"
L["Resets the entire profile to default values and reloads the UI."] = "將整個配置文件重置爲默認值並重新加載界面。"
L["Import / Export"] = "導入/導出"
L["PROFILE_IMPORT_EXPORT_DESC"] = "將當前AceDB配置文件導出爲可分享的字符串，或導入字符串替換當前配置文件設置。"
L["Export current profile"] = "導出當前配置文件"
L["Generate export"] = "生成導出"
L["Export code"] = "導出代碼"
L["Generate an export string, then click inside this box and copy it with Ctrl+C."] = "生成導出字符串，然後點擊此框內並用 Ctrl+C 複制。"
L["Import profile"] = "導入配置文件"
L["Import code"] = "導入代碼"
L["Paste an exported string here, then click Import."] = "在此粘貼導出的字符串，然後點擊導入。"
L["Import"] = "導入"
L["Importing will overwrite the current profile settings. Continue?"] = "導入將覆蓋當前配置文件設置。是否繼續？"
L["Export string generated. Copy it with Ctrl+C."] = "導出字符串已生成。使用 Ctrl+C 複制。"
L["Profile import completed."] = "配置文件導入完成。"
L["No active profile available."] = "沒有可用的活動配置文件。"
L["Failed to encode export string."] = "編碼導出字符串失敗。"
L["Paste an import string first."] = "請先粘貼導入字符串。"
L["Invalid import string format."] = "導入字符串格式無效。"
L["Failed to decode import string."] = "解碼導入字符串失敗。"
L["Failed to decompress import string."] = "解壓縮導入字符串失敗。"
L["Failed to deserialize import string."] = "反序列化導入字符串失敗。"

-- Banner
L["BANNER_DESC"] = "爲妳的冷卻計時提供極簡配置。從左側選擇壹個類別開始。"

-- Chat Messages
L["%s settings reset."] = "%s 設置已重置。"
L["Profile reset. Reloading UI..."] = "配置文件已重置。正在重新加載界面..."

-- Status Indicators
L["ON"] = "開啓"
L["OFF"] = "關閉"

-- General Dashboard
L["Enable categories styling"] = "啓用類別樣式"
L["LIVE_CONTROLS_DESC"] = "更改即時生效。僅保持妳常用的類別啓用，以獲得更簡潔的設置。"
L["COMPACT_PARTY_AURA_TEXT_DESC"] = "在暴雪緊湊隊伍框架和緊湊團隊框架的增益/減益圖標上顯示樣式倒計時文本。隊伍和團隊可分別開關。此設置獨立于其他類別。"

-- Links
L["Copy this link to open the CurseForge project page in your browser."] = "複制此鏈接以在浏覽器中打開 CurseForge 項目頁面。"
L["Copy this link to view other projects from Anahkas on CurseForge."] = "複制此鏈接以在 CurseForge 上查看 Anahkas 的其他項目。"

-- Help
L["Help & Support"] = "幫助與支持"
L["Project"] = "項目"
L["Useful Addons"] = "實用插件"
L["Support & Feedback"] = "支持與反饋"
L["MCE_HELP_INTRO"] = "快速項目鏈接和壹些值得嘗試的插件。"
L["HELP_SUPPORT_DESC"] = "建議和反饋始終歡迎。\n\n如果發現錯誤或有功能想法，歡迎在 CurseForge 上留言或私信。"
L["HELP_COMPANION_DESC"] = "與 MiniCE 搭配良好的簡潔選擇。"
L["HELP_MINICC_DESC"] = "緊湊型控場追蹤器。MiniCE 也可以爲其文本設置樣式。"
L["Copy this link to open the MiniCC CurseForge page in your browser."] = "複制此鏈接以在浏覽器中打開 MiniCC 的 CurseForge 頁面。"
L["HELP_PVPTAB_DESC"] = "在 PvP 中使 TAB 鍵僅瞄准玩家。非常適合競技場和戰場。"
L["Copy this link to open Smart PvP Tab Targeting on CurseForge."] = "複制此鏈接以在 CurseForge 上打開 Smart PvP Tab Targeting。"

-- Quick Toggles Dashboard
L["QUICK_TOGGLES_DESC"] = "在壹個地方切換妳的主要冷卻類別。"

-- Danger Zone / Maintenance
L["DANGER_ZONE_DESC"] = "此操作無法撤銷。妳的配置文件將被完全重置，界面將重新加載。"
L["MAINTENANCE_DESC"] = "將此類別恢複爲出廠默認設置。其他類別不受影響。"

-- Category Descriptions
L["ACTIONBAR_DESC"] = "自定義主動作條上的冷卻，包括 Bartender4、Dominos 和 ElvUI 動作條。"
L["NAMEPLATE_DESC"] = "樣式化敵方和友方姓名板上顯示的冷卻（Plater、KuiNameplates 等）。"
L["UNITFRAME_DESC"] = "調整玩家、目標和焦點單位框架上的冷卻樣式。"
L["COOLDOWNMANAGER_DESC"] = "冷卻管理器視圖的共享圖標樣式。核心、實用和增益圖標視圖的倒計時文本大小可獨立設置。"
L["MINICC_DESC"] = "爲 MiniCC 冷卻圖標提供專用樣式。支持 MiniCC 控場圖標、姓名板、頭像和覆蓋樣式模塊（當 MiniCC 加載時）。"
L["OTHERS_DESC"] = "其他類別未涵蓋的冷卻的綜合設置（背包、菜單、雜項插件）。"

-- Dynamic Text Colors
L["Dynamic Text Colors"] = "動態文本顔色"
L["Color by Remaining Time"] = "根據剩余時間著色"
L["Dynamically colors the countdown text based on how much time is left."] = "根據剩余時間動態爲倒計時文本著色。"
L["DYNAMIC_COLORS_DESC"] = "根據剩余冷卻時長更改文本顔色。啓用時將覆蓋上方的靜態顔色。"
L["DYNAMIC_COLORS_GENERAL_DESC"] = "將相同的剩余時間阈值應用于每個啓用的 MiniCE 類別，包括緊湊隊伍/團隊光環文本。當暴雪暴露秘密值時，使用午夜安全的時長處理。"
L["Behavior"] = "行爲"
L["Expiring Soon"] = "即將到期"
L["Short Duration"] = "短時長"
L["Long Duration"] = "長時長"
L["Advanced Threshold Settings"] = "高級阈值設置"
L["Threshold Colors"] = "阈值顔色"
L["THRESHOLD_COLORS_DESC"] = "每個區間定義了該剩余時間範圍的截止點和使用的顔色。"
L["Threshold (seconds)"] = "阈值（秒）"
L["Threshold Transition Offset"] = "阈值過渡偏移"
L["Moves the start of each next color band. Negative values switch slightly earlier."] = "移動每個下壹顔色區間的起始點。負值會稍微提前切換。"
L["Beyond Thresholds Color"] = "超出阈值顔色"
L["Default Color"] = "默認顔色"
L["Color used when the remaining time exceeds all thresholds."] = "當剩余時間超過所有阈值時使用的顔色。"

-- Abbreviation
L["Abbreviate Above"] = "縮寫阈值"
L["Abbreviate Above (seconds)"] = "縮寫阈值（秒）"
L["Cooldown numbers above this threshold will be abbreviated (e.g. 5m instead of 300)."] = "高于此阈值的冷卻數字將被縮寫（例如顯示 5m 而不是 300）。"
L["ABBREV_THRESHOLD_DESC"] = "控制冷卻數字何時切換爲縮寫格式。超過此阈值的計時器將顯示縮短的值，如 5m 或 1h。"