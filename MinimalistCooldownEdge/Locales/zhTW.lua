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

-- Group Headers
L["General"] = "常規"
L["Typography (Cooldown Numbers)"] = "字體（冷卻數字）"
L["Swipe Animation"] = "掃描動畫"
L["Stack Counters / Charges"] = "層數計數/充能"
L["Maintenance"] = "維護"
L["Danger Zone"] = "危險區域"
L["Style"] = "樣式"
L["Positioning"] = "定位"
L["CooldownManager Viewers"] = "冷卻管理器查看器"
L["MiniCC Frame Types"] = "MiniCC框架類型"

-- Toggles & Settings
L["Enable %s"] = "啟用 %s"
L["Toggle styling for this category."] = "切換此分類的樣式。"
L["Font Face"] = "字體"
L["Font"] = "字體"
L["Size"] = "大小"
L["Outline"] = "描邊"
L["Color"] = "顏色"
L["Hide Numbers"] = "隱藏數字"
L["Hide the text entirely (useful if you only want the swipe edge or stacks)."] = "完全隱藏文字（如果你只想要掃描邊緣或層數時有用）。"
L["Anchor Point"] = "錨點"
L["Offset X"] = "X偏移"
L["Offset Y"] = "Y偏移"
L["Essential Viewer Size"] = "必要查看器大小"
L["Utility Viewer Size"] = "實用查看器大小"
L["Buff Icon Viewer Size"] = "增益圖標查看器大小"
L["CC Text Size"] = "CC文字大小"
L["Nameplates Text Size"] = "姓名板文字大小"
L["Portraits Text Size"] = "頭像文字大小"
L["Alerts / Overlay Text Size"] = "警報/覆蓋文字大小"
L["Toggle Test Icons"] = "切換測試圖標"
L["Show Swipe Edge"] = "顯示掃描邊緣"
L["Shows the white line indicating cooldown progress."] = "顯示指示冷卻進度的白線。"
L["Edge Thickness"] = "邊緣厚度"
L["Scale of the swipe line (1.0 = Default)."] = "掃描線的縮放比例（1.0 = 默認）。"
L["Customize Stack Text"] = "自定義層數文字"
L["Take control over the charge counter (e.g., 2 stacks of Conflagrate)."] = "控製充能計數器（例如，燃燒的2層）。"
L["Reset %s"] = "重置 %s"
L["Revert this category to default settings."] = "將此分類恢復為默認設置。"
L["Toggle MiniCC's built-in test icons using /minicc test."] = "使用/minicc test切換MiniCC內置的測試圖標。"

-- Outline Values
L["None"] = "無"
L["Thick"] = "粗"
L["Mono"] = "單色"

-- Anchor Point Values
L["Bottom Right"] = "右下"
L["Bottom Left"] = "左下"
L["Top Right"] = "右上"
L["Top Left"] = "左上"
L["Center"] = "居中"

-- General Tab
L["Factory Reset (All)"] = "恢復出廠設置（全部）"
L["Resets the entire profile to default values and reloads the UI."] = "將整個配置文件重置為默認值並重新加載UI。"

-- Banner
L["BANNER_DESC"] = "極簡配置你的冷卻。選擇左側的分類開始。"

-- Chat Messages
L["%s settings reset."] = "%s 設置已重置。"
L["Profile reset. Reloading UI..."] = "配置文件已重置。正在重新加載UI..."

-- Status Indicators
L["ON"] = "開"
L["OFF"] = "關"

-- General Dashboard
L["Enable categories styling"] = "啟用分類樣式"
L["LIVE_CONTROLS_DESC"] = "更改立即生效。只保留你積極使用的分類啟用，以獲得更簡潔的設置。"

-- Links
L["Copy this link to open the CurseForge project page in your browser."] = "復製此鏈接在瀏覽器中打開CurseForge項目頁面。"
L["Copy this link to view other projects from Anahkas on CurseForge."] = "復製此鏈接在CurseForge上查看Anahkas的其他項目。"

-- Help
L["Help & Support"] = "幫助與支持"
L["Project"] = "項目"
L["Useful Addons"] = "有用的插件"
L["Support & Feedback"] = "支持與反饋"
L["MCE_HELP_INTRO"] = "快速項目鏈接和一些值得嘗試的插件。"
L["HELP_SUPPORT_DESC"] = "始終歡迎建議和反饋。\n\n如果你發現錯誤或有功能想法，請隨時在CurseForge上留言或發送私信。"
L["HELP_COMPANION_DESC"] = "與MiniCE搭配良好的簡潔選擇。"
L["HELP_MINICC_DESC"] = "緊湊的CC追蹤器。MiniCE也可以樣式化其文字。"
L["Copy this link to open the MiniCC CurseForge page in your browser."] = "復製此鏈接在瀏覽器中打開MiniCC的CurseForge頁面。"
L["HELP_PVPTAB_DESC"] = "使TAB鍵僅在PvP中目標玩家。非常適合競技場和戰場。"
L["Copy this link to open Smart PvP Tab Targeting on CurseForge."] = "復製此鏈接在CurseForge上打開Smart PvP Tab Targeting。"

-- Quick Toggles Dashboard
L["QUICK_TOGGLES_DESC"] = "從一個地方切換你的主要冷卻分類。"

-- Danger Zone / Maintenance
L["DANGER_ZONE_DESC"] = "此操作無法撤銷。你的配置文件將被完全重置，UI將重新加載。"
L["MAINTENANCE_DESC"] = "將此分類恢復為出廠默認值。其他分類不受影響。"

-- Category Descriptions
L["ACTIONBAR_DESC"] = "自定義主要動作條上的冷卻，包括Bartender4、Dominos和ElvUI動作條。"
L["NAMEPLATE_DESC"] = "樣式化顯示在敵友姓名板上的冷卻（Plater、KuiNameplates等）。"
L["UNITFRAME_DESC"] = "調整玩家、目標和焦點單位框架上的冷卻樣式。"
L["COOLDOWNMANAGER_DESC"] = "CooldownManager查看器的共享圖標樣式。可以為必要、實用和增益圖標查看器獨立設置倒計時文字大小。"
L["MINICC_DESC"] = "MiniCC冷卻圖標的專用樣式。當加載MiniCC時，支持MiniCC的控製技能圖標、姓名板、頭像和覆蓋樣式模塊。"
L["OTHERS_DESC"] = "不屬其他分類的冷卻的總稱（背包、菜單、雜項插件）。"

-- Dynamic Text Colors
L["Dynamic Text Colors"] = "動態文字顏色"
L["Color by Remaining Time"] = "根據剩余時間著色"
L["Dynamically colors the countdown text based on how much time is left."] = "根據剩余時間動態著色倒計時文字。"
L["DYNAMIC_COLORS_DESC"] = "根據剩余冷卻時間改變文字顏色。啟用時覆蓋上述靜態顏色。"
L["Expiring Soon"] = "即將結束"
L["Short Duration"] = "短持續時間"
L["Long Duration"] = "長持續時間"
L["Beyond Thresholds"] = "超出閾值"
L["Threshold (seconds)"] = "閾值（秒）"
L["Default Color"] = "默認顏色"
L["Color used when the remaining time exceeds all thresholds."] = "剩余時間超出所有閾值時使用的顏色。"