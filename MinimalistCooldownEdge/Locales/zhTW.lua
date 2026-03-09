-- zhTW.lua (Traditional Chinese)
local L = LibStub("AceLocale-3.0"):NewLocale("MinimalistCooldownEdge", "zhTW")
if not L then return end

L["Cannot open options in combat."] = "不能在戰鬥中打開選項。"

-- Category Names
L["Action Bars"] = "動作條"
L["Nameplates"] = "姓名板"
L["Unit Frames"] = "單位框體"
L["CooldownManager"] = "冷卻管理器"
L["Others"] = "其他"

-- Group Headers
L["General"] = "通用"
L["State"] = "狀態"
L["Typography (Cooldown Numbers)"] = "字體（冷卻數字）"
L["Swipe Animation"] = "掃過動畫"
L["Stack Counters / Charges"] = "層數計數/充能"
L["Maintenance"] = "維護"
L["Performance & Detection"] = "性能與檢測"
L["Danger Zone"] = "危險區域"
L["Style"] = "樣式"
L["Positioning"] = "位置"
L["CooldownManager Viewers"] = "冷卻管理器視圖"

-- Toggles & Settings
L["Enable %s"] = "啟用 %s"
L["Toggle styling for this category."] = "切換此類別的樣式。"
L["Font Face"] = "字體"
L["Game Default"] = "遊戲默認"
L["Font"] = "字體"
L["Size"] = "大小"
L["Outline"] = "描邊"
L["Color"] = "顏色"
L["Hide Numbers"] = "隱藏數字"
L["Hide the text entirely (useful if you only want the swipe edge or stacks)."] = "完全隱藏文本（如果您只想顯示掃過邊緣或層數，則很有用）。"
L["Anchor Point"] = "錨點"
L["Offset X"] = "X偏移"
L["Offset Y"] = "Y偏移"
L["Essential Viewer Size"] = "重要視圖大小"
L["Utility Viewer Size"] = "實用視圖大小"
L["Buff Icon Viewer Size"] = "增益圖標視圖大小"
L["Show Swipe Edge"] = "顯示掃過邊緣"
L["Shows the white line indicating cooldown progress."] = "顯示指示冷卻進度的白線。"
L["Edge Thickness"] = "邊緣厚度"
L["Scale of the swipe line (1.0 = Default)."] = "掃過線的縮放（1.0 = 默認）。"
L["Customize Stack Text"] = "自定義層數文本"
L["Take control over the charge counter (e.g., 2 stacks of Conflagrate)."] = "控製充能計數器（例如，燃燒的2層）。"
L["Reset %s"] = "重置 %s"
L["Revert this category to default settings."] = "將此類別恢復為默認設置。"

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
L["Scan Depth"] = "掃描深度"
L["How deep the addon looks into UI frames to find cooldowns."] = "插件在UI框架中查找冷卻的深度。"
L["Factory Reset (All)"] = "恢復出廠設置（全部）"
L["Resets the entire profile to default values and reloads the UI."] = "將整個配置文件重置為默認值並重新加載UI。"

-- Banner
L["BANNER_DESC"] = "您的冷卻簡約配置。從左側選擇一個類別開始。"

-- Scan Depth Help
L["SCAN_DEPTH_HELP"] = "\n|cff00ff00< 10|r : 高效（默認UI）\n|cfffff56910 - 15|r : 中等（Bartender， Dominos）\n|cffffa500> 15|r : 深度（ElvUI，復雜框架）"

-- Chat Messages
L["%s settings reset."] = "%s 設置已重置。"
L["Profile reset. Reloading UI..."] = "配置文件已重置。正在重載UI..."
L["Global Scan Depth changed. A /reload is recommended."] = "全局掃描深度已更改。建議執行 /reload。"

-- Status Indicators
L["ON"] = "開啟"
L["OFF"] = "關閉"
L["Category Status"] = "類別狀態"

-- Tools
L["Tools"] = "工具"
L["Force Refresh"] = "強製刷新"
L["Force a full rescan of all cooldown frames."] = "強製重新掃描所有冷卻框架。"
L["Full refresh completed."] = "完全刷新完成。"

-- Links
L["Links"] = "鏈接"
L["LINKS_DESC"] = "有用的項目鏈接，用於更新、更新日誌和下載。"
L["CurseForge URL"] = "CurseForge網址"
L["Copy this link to open the CurseForge project page in your browser."] = "復製此鏈接以在瀏覽器中打開CurseForge項目頁面。"
L["Developer Page"] = "開發者頁面"
L["Copy this link to view other projects from Anahkas on CurseForge."] = "復製此鏈接以查看Anahkas在CurseForge上的其他項目。"

-- Help
L["Help"] = "幫助"
L["Project Information"] = "項目信息"
L["Development Status"] = "開發狀態"
L["HELP_ABOUT_DESC"] = "MinimalistCooldownEdge是一個輕量級的冷卻樣式插件，專註於清晰度、性能和簡潔界面。"
L["HELP_DEVELOPMENT_DESC"] = "此插件仍在積極開發中，並會不斷改進。"
L["HELP_FEEDBACK_DESC"] = "歡迎提出建議、反饋和評論，這將有助於塑造未來的改進。"

-- Quick Toggles Dashboard
L["Quick Toggles"] = "快速開關"
L["QUICK_TOGGLES_DESC"] = "一覽啟用或禁用類別。更改即時生效。"

-- Danger Zone / Maintenance
L["DANGER_ZONE_DESC"] = "此操作無法撤銷。您的配置文件將被完全重置，UI將重新加載。"
L["MAINTENANCE_DESC"] = "將此類別恢復為出廠默認設置。其他類別不受影響。"

-- Category Descriptions
L["ACTIONBAR_DESC"] = "自定義主動作條上的冷卻，包括Bartender4、Dominos和ElvUI動作條。"
L["NAMEPLATE_DESC"] = "樣式化敵方和友方姓名板上顯示的冷卻（Plater， KuiNameplates等）。"
L["UNITFRAME_DESC"] = "調整玩家、目標、焦點單位框體上的冷卻樣式。"
L["COOLDOWNMANAGER_DESC"] = "冷卻管理器視圖的共享圖標樣式。可以為重要視圖、實用視圖和增益圖標視圖獨立設置倒計時文字大小。"
L["OTHERS_DESC"] = "其他不屬於上述類別的冷卻的統稱（背包、菜單、雜項插件）。"

-- Dynamic Text Colors
L["Dynamic Text Colors"] = "動態文本顏色"
L["Color by Remaining Time"] = "按剩余時間著色"
L["Dynamically colors the countdown text based on how much time is left."] = "根據剩余時間動態更改倒計時文本顏色。"
L["DYNAMIC_COLORS_DESC"] = "根據剩余冷卻時長更改文本顏色。啟用後將覆蓋上面的靜態顏色。"
L["Expiring Soon"] = "即將結束"
L["Short Duration"] = "短持續時間"
L["Long Duration"] = "長持續時間"
L["Beyond Thresholds"] = "超出閾值"
L["Threshold (seconds)"] = "閾值（秒）"
L["Default Color"] = "默認顏色"
L["Color used when the remaining time exceeds all thresholds."] = "當剩余時間超過所有閾值時使用的顏色。"