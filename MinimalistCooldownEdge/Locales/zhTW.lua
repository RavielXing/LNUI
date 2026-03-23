-- zhTW.lua (Traditional Chinese)
local L = LibStub("AceLocale-3.0"):NewLocale("MinimalistCooldownEdge", "zhTW")
if not L then return end

-- 核心
L["Cannot open options in combat."] = "戰鬥中無法打開選項。"
L["MiniCC test command is unavailable."] = "MiniCC 測試命令不可用。"

-- 分類名稱
L["Action Bars"] = "動作條"
L["Nameplates"] = "姓名板"
L["Unit Frames"] = "單位框架"
L["Party / Raid Frames"] = "小隊 / 團隊框架"
L["CooldownManager"] = "冷卻管理器"
L["MiniCC"] = "MiniCC"
L["Others"] = "其他"
L["Profiles"] = "配置文件"

-- 分組標題
L["General"] = "常規"
L["Typography (Cooldown Numbers)"] = "字體 (冷卻數字)"
L["Swipe Animation"] = "掃光動畫"
L["Stack Counters / Charges"] = "堆疊計數 / 層數"
L["Maintenance"] = "維護"
L["Danger Zone"] = "危險區域"
L["Style"] = "樣式"
L["Positioning"] = "位置"
L["CooldownManager Viewers"] = "冷卻管理器 查看器"
L["MiniCC Frame Types"] = "MiniCC 框架類型"

-- 開關與設置
L["Enable %s"] = "啟用 %s"
L["Toggle styling for this category."] = "切換此分類的樣式。"
L["Font Face"] = "字體"
L["Font"] = "字體"
L["Size"] = "大小"
L["Outline"] = "描邊"
L["Color"] = "顏色"
L["Hide Numbers"] = "隱藏數字"
L["Only Mine"] = "僅限自身"
L["Compact Party / Raid Aura Text"] = "精簡小隊 / 團隊光環文本"
L["Enable Party Aura Text"] = "啟用小隊光環文本"
L["Enable Raid Aura Text"] = "啟用團隊光環文本"
L["Enables styled countdown text on Party / Raid Frames. When disabled, both party and raid aura text styling are turned off."] = "在小隊/團隊框架上啟用樣式化的倒計時文本。禁用後，小隊和團隊的光環文本樣式都將關閉。"
L["Also apply styled countdown text to Blizzard CompactRaidFrame buff and debuff icons. Requires Party / Raid Frames to be enabled."] = "同時將樣式化倒計時文本應用於暴雪精簡團隊框架的增益和減益圖標。需要啟用小隊/團隊框架。"
L["Hide the text entirely (useful if you only want the swipe edge or stacks)."] = "完全隱藏文本（如果你只想要掃光邊緣或堆疊計數，這很有用）。"
L["Only show cooldown timer text on your own auras. Uses Blizzard's large-aura heuristic instead of a direct sourceUnit check."] = "僅在你自己的光環上顯示冷卻計時器文本。使用暴雪的大型光環啟發式判斷，而不是直接檢查來源單位。"
L["Shows styled countdown text on Blizzard CompactPartyFrame buff and debuff icons. Disabling this hides aura countdown text on party frames."] = "在暴雪精簡小隊框架的增益和減益圖標上顯示樣式化倒計時文本。禁用此選項將隱藏小隊框架上的光環倒計時文本。"
L["Shows styled countdown text on Blizzard CompactRaidFrame buff and debuff icons. Disabling this hides aura countdown text on raid frames."] = "在暴雪精簡團隊框架的增益和減益圖標上顯示樣式化倒計時文本。禁用此選項將隱藏團隊框架上的光環倒計時文本。"
L["Anchor Point"] = "錨點"
L["Offset X"] = "X軸偏移"
L["Offset Y"] = "Y軸偏移"
L["Buff / Debuff Size"] = "增益 / 減益大小"
L["Defensive Buff Size"] = "防禦增益大小"
L["Essential Viewer Size"] = "核心查看器大小"
L["Utility Viewer Size"] = "實用查看器大小"
L["Buff Icon Viewer Size"] = "增益圖標查看器大小"
L["CC Text Size"] = "控場文本大小"
L["Nameplates Text Size"] = "姓名板文本大小"
L["Portraits Text Size"] = "頭像文本大小"
L["Alerts / Overlay Text Size"] = "警報 / 疊加文本大小"
L["Toggle Test Icons"] = "切換測試圖標"
L["Show Swipe Animation"] = "顯示掃光動畫"
L["Shows the dark overlay that sweeps during a cooldown."] = "顯示冷卻期間掃過的暗色覆蓋層。"
L["Show Swipe Edge"] = "顯示掃光邊緣"
L["Shows the white line indicating cooldown progress."] = "顯示指示冷卻進度的白線。"
L["Edge Thickness"] = "邊緣厚度"
L["Scale of the swipe line (1.0 = Default)."] = "掃光線的縮放比例（1.0 = 默認）。"
L["Swipe Shade Alpha"] = "掃光陰影透明度"
L["0% = transparent, 100% = full dark."] = "0% = 透明, 100% = 全黑。"
L["Customize Stack Text"] = "自定義堆疊文本"
L["Take control over the charge counter (e.g., 2 stacks of Conflagrate)."] = "控製充能計數（例如，2層獻祭）。"
L["Hide Charge Timers"] = "隱藏充能計時器"
L["Hide timers while charges are restoring (only show timer when all charges are spent)."] = "充能恢復時隱藏計時器（僅在所有充能消耗殆盡時顯示計時器）。"
L["Hide Stack Text"] = "隱藏堆疊文本"
L["Hide stacks and charges entirely."] = "完全隱藏堆疊數和充能數。"
L["Reset %s"] = "重置 %s"
L["Revert this category to default settings."] = "將此分類恢復為默認設置。"
L["Toggle MiniCC's built-in test icons using /minicc test."] = "使用 /minicc test 切換 MiniCC 內置的測試圖標。"

-- 描邊值
L["None"] = "無"
L["Thick"] = "粗"
L["Mono"] = "單色"

-- 錨點值
L["Bottom Right"] = "右下"
L["Bottom Left"] = "左下"
L["Top Right"] = "右上"
L["Top Left"] = "左上"
L["Center"] = "居中"

-- 常規選項卡
L["Factory Reset (All)"] = "恢復出廠設置 (全部)"
L["Resets the entire profile to default values and reloads the UI."] = "將整個配置文件重置為默認值並重新加載界面。"
L["Import / Export"] = "導入 / 導出"
L["PROFILE_IMPORT_EXPORT_DESC"] = "將活動中的 AceDB 配置文件導出為可分享的字符串，或導入字符串以替換當前配置文件設置。"
L["Export current profile"] = "導出當前配置"
L["Generate export"] = "生成導出"
L["Export code"] = "導出代碼"
L["Generate an export string, then click inside this box and copy it with Ctrl+C."] = "生成一個導出字符串，然後點擊此框內部並使用 Ctrl+C 復製。"
L["Import profile"] = "導入配置"
L["Import code"] = "導入代碼"
L["Paste an exported string here, then click Import."] = "在此處粘貼導出的字符串，然後點擊導入。"
L["Import"] = "導入"
L["Importing will overwrite the current profile settings. Continue?"] = "導入將覆蓋當前配置文件設置。是否繼續？"
L["Export string generated. Copy it with Ctrl+C."] = "導出字符串已生成。使用 Ctrl+C 復製。"
L["Profile import completed."] = "配置文件導入完成。"
L["No active profile available."] = "沒有可用的活動配置文件。"
L["Failed to encode export string."] = "編碼導出字符串失敗。"
L["Paste an import string first."] = "請先粘貼一個導入字符串。"
L["Invalid import string format."] = "無效的導入字符串格式。"
L["Failed to decode import string."] = "解碼導入字符串失敗。"
L["Failed to decompress import string."] = "解壓導入字符串失敗。"
L["Failed to deserialize import string."] = "反序列化導入字符串失敗。"

-- 橫幅
L["BANNER_DESC"] = "您的冷卻計時器極簡配置。在左側選擇一個分類開始。"

-- 聊天信息
L["%s settings reset."] = "%s 設置已重置。"
L["Profile reset. Reloading UI..."] = "配置文件已重置。正在重新加載界面..."

-- 狀態指示器
L["ON"] = "開啟"
L["OFF"] = "關閉"

-- 總覽面板
L["Enable categories styling"] = "啟用分類樣式"
L["LIVE_CONTROLS_DESC"] = "更改即時生效。僅保持啟用您實際使用的分類，以獲得更整潔的設置。"
L["COMPACT_PARTY_AURA_TEXT_DESC"] = "「啟用小隊/團隊框架」是該分類的總開關。啟用「團隊光環文本」會將相同樣式擴展到暴雪團隊框架。"

-- 鏈接
L["Copy this link to open the CurseForge project page in your browser."] = "復製此鏈接以在瀏覽器中打開 CurseForge 項目頁面。"
L["Copy this link to view other projects from Anahkas on CurseForge."] = "復製此鏈接以在 CurseForge 上查看 Anahkas 的其他項目。"

-- 幫助
L["Help & Support"] = "幫助與支持"
L["Project"] = "項目"
L["Useful Addons"] = "實用插件"
L["Support & Feedback"] = "支持與反饋"
L["MCE_HELP_INTRO"] = "快速項目鏈接以及幾個值得一試的插件。"
L["HELP_SUPPORT_DESC"] = "我們始終歡迎您的建議和反饋。\n\n如果您發現錯誤或有功能想法，請隨時在 CurseForge 上留言或發送私信。"
L["HELP_COMPANION_DESC"] = "與 MiniCE 搭配使用的精選插件。"
L["HELP_MINICC_DESC"] = "緊湊型控場追蹤器。MiniCE 也可以為其文本設置樣式。"
L["Copy this link to open the MiniCC CurseForge page in your browser."] = "復製此鏈接以在瀏覽器中打開 MiniCC CurseForge 頁面。"
L["HELP_PVPTAB_DESC"] = "使 TAB 鍵在 PvP 中僅選中玩家。非常適合競技場和戰場。"
L["Copy this link to open Smart PvP Tab Targeting on CurseForge."] = "復製此鏈接以在 CurseForge 上打開 Smart PvP Tab Targeting。"

-- 快速切換面板
L["QUICK_TOGGLES_DESC"] = "在一個地方切換您的主要冷卻分類。"

-- 危險區域 / 維護
L["DANGER_ZONE_DESC"] = "此操作無法撤銷。您的配置文件將被完全重置，界面將重新加載。"
L["MAINTENANCE_DESC"] = "將此分類恢復為出廠默認值。其他分類不受影響。"

-- 分類描述
L["ACTIONBAR_DESC"] = "自定義主動作條上的冷卻計時器，包括 Bartender4、Dominos 和 ElvUI 動作條。"
L["NAMEPLATE_DESC"] = "為敵方和友方姓名板（Plater、KuiNameplates 等）上顯示的冷卻計時器設置樣式。"
L["UNITFRAME_DESC"] = "調整玩家、目標和焦點單位框架上的冷卻計時器樣式。"
L["COOLDOWNMANAGER_DESC"] = "為冷卻管理器查看器設置統一的圖標樣式。倒計時文本大小可以為核心、實用和增益圖標查看器獨立設置。"
L["MINICC_DESC"] = "為 MiniCC 冷卻圖標提供專用樣式。當 MiniCC 加載後，支持 MiniCC 控場圖標、姓名板、頭像以及覆蓋樣式模塊。"
L["OTHERS_DESC"] = "用於其他分類不包含的冷卻計時器（背包、菜單、雜項插件）。"

-- 動態文本顏色
L["Dynamic Text Colors"] = "動態文本顏色"
L["Color by Remaining Time"] = "根據剩余時間著色"
L["Dynamically colors the countdown text based on how much time is left."] = "根據剩余時間動態改變倒計時文本的顏色。"
L["DYNAMIC_COLORS_DESC"] = "根據剩余的冷卻持續時間更改文本顏色。啟用後將覆蓋上面的靜態顏色。"
L["DYNAMIC_COLORS_GENERAL_DESC"] = "將相同的剩余時間閾值應用於每個啟用的 MiniCE 分類，包括精簡小隊/團隊光環文本。當暴雪暴露秘密值時，將使用跨午夜安全的持續時間處理。"
L["Behavior"] = "行為"
L["Expiring Soon"] = "即將結束"
L["Short Duration"] = "短時"
L["Long Duration"] = "長時"
L["Advanced Threshold Settings"] = "高級閾值設置"
L["Threshold Colors"] = "閾值顏色"
L["THRESHOLD_COLORS_DESC"] = "每個波段定義了該剩余時間範圍所使用的截止值和顏色。"
L["Threshold (seconds)"] = "閾值（秒）"
L["Threshold Transition Offset"] = "閾值過渡偏移"
L["Moves the start of each next color band. Negative values switch slightly earlier."] = "移動下一個顏色波段的起始點。負值會使其切換略微提前。"
L["Beyond Thresholds Color"] = "超出閾值顏色"
L["Default Color"] = "默認顏色"
L["Color used when the remaining time exceeds all thresholds."] = "當剩余時間超過所有閾值時使用的顏色。"

-- 縮寫
L["Abbreviate Above"] = "超過後縮寫"
L["Abbreviate Above (seconds)"] = "超過後縮寫（秒）"
L["Cooldown numbers above this threshold will be abbreviated (e.g. 5m instead of 300)."] = "超過此閾值的冷卻數字將被縮寫（例如 5m 而不是 300）。"
L["ABBREV_THRESHOLD_DESC"] = "控製冷卻數字何時切換到縮寫格式。超過此閾值的計時器將顯示為縮短的值，如 5m 或 1h。"