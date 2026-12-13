local L = LibStub("AceLocale-3.0"):NewLocale("MinimalistCooldownEdge", "zhTW")
if not L then return end

L["ForeverAuras"] = true
L["FOREVERAURAS_DESC"] = "為 ForeverAuras 圖示倒數設定樣式，包括複製體。倒數可見性與滑動動畫仍由 ForeverAuras 控制。"

L["Shrink text to fit icons"] = true
L["FIT_TEXT_DESC"] = "將設定的文字大小視為最大值，並在小圖示上縮小計時器文字。使用固定的短計時器樣本以呈現可讀且穩定的尺寸。較長的計時器格式可能會超出小圖示範圍。"

L["MINIAURAS_COUNTDOWN_COLORS_NOTICE"] = "MiniAuras 擁有倒數閾值顏色。請在 MiniAuras > 雜項 > 倒數顏色 中設定。"
L["MYDRS_SWIPE_ALPHA_DESC"] = "0% = 透明，100% = 全黑。在此分類啟用時取代 MyDRs 冷卻滑動透明度設定；100% 與 MyDRs 自身繪製的滑動效果一致。"
L["MINIAURAS_SWIPE_ALPHA_DESC"] = "0% = 透明，100% = 全黑。適用於所有 MiniAuras 模組群組；80% 與 MiniAuras 自身繪製的滑動效果一致。"
L["SHACKLED_SWIPE_ALPHA_DESC"] = "0% = 透明，100% = 全黑。Shackled 繪製的是暴雪預設的普通滑動效果，因此這裡只是重新為其著色。"

-- 核心
L["Show login messages"] = true
L["LOGIN_MESSAGES_DESC"] = "在登入時或插件載入時於聊天框顯示 MiniCE 的插件相容性提示。停用這些訊息不會影響衝突保護功能。"
L["MiniAuras test command is unavailable."] = true
L["MyDRs test command is unavailable."] = true
L["Toggle MyDRs' built-in test icons using /mydrs test."] = true
L["sArena slash command is unavailable."] = true

-- 分類名稱
L["Action Bars"] = "動作列"
L["Nameplates"] = "姓名板"
L["Unit Frames"] = "單位框架"
L["Player Auras"] = "玩家光環"
L["Party / Raid Frames"] = "小隊 / 團隊框架"
L["CooldownManager"] = true
L["CooldownManagerCentered"] = true
L["HealerCC"] = true
L["MiniAuras"] = true
L["MyDRs"] = true
L["sArena"] = true
L["TellMeWhen"] = true
L["Shackled"] = true
L["Profiles"] = "設定檔"
L["ShinyAuras"] = true
L["Dominos"] = true
L["ElvUI"] = true

-- 群組標題
L["General"] = "一般"
L["Typography (Cooldown Numbers)"] = "字體排版（冷卻數字）"
L["Swipe Animation"] = "滑動動畫"
L["Swipe Edge"] = "滑動邊緣"
L["Stack Counters / Charges"] = "堆疊計數器 / 充能"
L["Maintenance"] = "維護"
L["Danger Zone"] = "危險區域"
L["Style"] = "樣式"
L["Positioning"] = "定位"
L["CooldownManager Viewers"] = "CooldownManager 檢視器"
L["MiniAuras Frame Types"] = "MiniAuras 框架類型"
L["MiniAuras Module Groups"] = "MiniAuras 模組群組"
L["sArena Cooldown Types"] = "sArena 冷卻類型"
L["Aura Targets"] = "光環目標"
L["Buff Styling"] = "增益樣式"
L["Debuff Styling"] = "減益樣式"
L["External Defensive Buffs Styling"] = "外部防禦增益樣式"

-- 開關與設定
L["Enable %s"] = "啟用 %s"
L["Toggle styling for this category."] = "切換此分類的樣式。"
L["Style Buffs"] = "增益樣式"
L["Style Debuffs"] = "減益樣式"
L["Style External Defensive Buffs"] = "外部防禦增益樣式"
L["Style Blizzard's default player buff buttons."] = "為暴雪預設的玩家增益按鈕設定樣式。"
L["Style Blizzard's default player debuff buttons."] = "為暴雪預設的玩家減益按鈕設定樣式。"
L["Style Blizzard's external defensive buff buttons."] = "為暴雪的外部防禦增益按鈕設定樣式。"
L["Enable Stance Button Styling"] = "啟用姿態按鈕樣式"
L["Styles Blizzard stance button cooldowns using the Action Bars settings. Threshold colors are never applied to stance buttons."] = "使用動作列設定為暴雪姿態按鈕冷卻設定樣式。閾值顏色永遠不會套用於姿態按鈕。"
L["Font Face"] = "字型"
L["Font"] = "字型"
L["Size"] = "大小"
L["Outline"] = "描邊"
L["Color"] = "顏色"
L["Hide Numbers"] = "隱藏數字"
L["Timer Inside Icon"] = "計時器在圖示內"
L["Place the aura timer in the center of the icon instead of Blizzard's default outside position."] = "將光環計時器放置在圖示中央，而非暴雪預設的外部位置。"
L["Hide Swipe"] = "隱藏滑動"
L["Only Mine (Timer Text)"] = "僅自己（計時器文字）"
L["Aura Visibility"] = "光環可見性"
L["Only My Debuffs"] = "僅我的減益"
L["Only My Buffs"] = "僅我的增益"
L["Disable fading/blinking"] = "停用漸隱/閃爍"
L["Compact Party / Raid Aura Text"] = "精簡小隊 / 團隊光環文字"
L["Enable Party Aura Text"] = "啟用小隊光環文字"
L["Enable Raid Aura Text"] = "啟用團隊光環文字"
L["Enables styled countdown text on Party / Raid Frames. When disabled, both party and raid aura text styling are turned off."] = "在小隊 / 團隊框架上啟用樣式化倒數文字。停用時，小隊與團隊光環文字樣式均會關閉。"
L["Also apply styled countdown text to Blizzard CompactRaidFrame buff and debuff icons. Requires Party / Raid Frames to be enabled."] = "同時將樣式化倒數文字套用至暴雪 CompactRaidFrame 增益與減益圖示。需要啟用小隊 / 團隊框架。"
L["Hide the text entirely (useful if you only want the swipe edge or stacks)."] = "完全隱藏文字（如果你只需要滑動邊緣或堆疊則很有用）。"
L["Hide the swipe animation for this frame group (countdown text still shows)."] = "隱藏此框架群組的滑動動畫（倒數文字仍會顯示）。"
L["Only show cooldown timer text on your own auras. Uses Blizzard's large-aura heuristic instead of a direct sourceUnit check."] = "僅在你自己的光環上顯示冷卻計時器文字。使用暴雪的大型光環啟發式判斷，而非直接的 sourceUnit 檢查。"
L["UNITFRAME_ONLY_MINE_DESC"] = "僅顯示你施放的光環的冷卻計時器文字。MiniCE 在 WoW 12.1 的目標/焦點容器使用暴雪的玩家過濾器；相容的插件與舊版框架使用其群組中繼資料或大型光環後備方案。"
L["UNITFRAME_ONLY_MINE_DEBUFFS_DESC"] = "隱藏其他玩家施放於目標與焦點框架上的減益。MiniCE 在 WoW 12.1 擁有這些光環容器，因此暴雪自身的減益過濾器不再能觸及它們。"
L["UNITFRAME_ONLY_MINE_BUFFS_DESC"] = "隱藏其他玩家施放於目標與焦點框架上的增益。MiniCE 在 WoW 12.1 擁有這些光環容器，因此暴雪自身的增益過濾器不再能觸及它們。"
L["Debuffs Directly Below the Frame"] = "減益直接在框架下方"
L["UNITFRAME_DEBUFFS_BELOW_FRAME_DESC"] = "在暴雪目標與焦點框架正下方的一列開始顯示減益。"
L["Buff Placement"] = "增益位置"
L["Follow Blizzard's Setting"] = "跟隨暴雪設定"
L["Always Above the Frame"] = "始終在框架上方"
L["Below Debuffs"] = "在減益下方"
L["Cast Bar"] = "施法條"
L["Reposition Cast Bar"] = "重新定位施法條"
L["UNITFRAME_CASTBAR_REPOSITION_DESC"] = "將目標與焦點施法條錨定在最後一列增益/減益下方。MiniCE 在 WoW 12.1 擁有這些光環容器，因此暴雪的施法條否則會固定在框架上並與其重疊。"
L["Keeps player aura buttons fully opaque when they are close to expiring."] = "當玩家光環按鈕即將到期時保持完全不透明。"
L["Shows styled countdown text on Blizzard CompactPartyFrame buff and debuff icons. Disabling this hides aura countdown text on party frames."] = "在暴雪 CompactPartyFrame 增益與減益圖示上顯示樣式化倒數文字。停用此項將隱藏小隊框架上的光環倒數文字。"
L["Shows styled countdown text on Blizzard CompactRaidFrame buff and debuff icons. Disabling this hides aura countdown text on raid frames."] = "在暴雪 CompactRaidFrame 增益與減益圖示上顯示樣式化倒數文字。停用此項將隱藏團隊框架上的光環倒數文字。"
L["When a CooldownManager slot is temporarily showing aura time, use a dedicated buff color instead of remaining-time threshold colors."] = "當 CooldownManager 欄位暫時顯示光環時間時，使用專用的增益顏色，而非剩餘時間閾值顏色。"
L["Applied while the slot is showing aura duration. When the aura ends and the slot switches back to cooldown time, threshold colors resume."] = "在欄位顯示光環持續時間時套用。當光環結束且欄位切換回冷卻時間時，閾值顏色恢復。"
L["Anchor Point"] = "錨點"
L["Offset X"] = "X 偏移"
L["Offset Y"] = "Y 偏移"
L["Buff / Debuff Size"] = "增益 / 減益大小"
L["Defensive Buff Size"] = "防禦增益大小"
L["Use Buff Color"] = "使用增益顏色"
L["Buff Color"] = "增益顏色"
L["Essential Viewer"] = "核心檢視器"
L["Utility Viewer"] = "功能檢視器"
L["Buff Icon Viewer"] = "增益圖示檢視器"
L["Essential Viewer Size"] = "核心檢視器大小"
L["Utility Viewer Size"] = "功能檢視器大小"
L["Buff Icon Viewer Size"] = "增益圖示檢視器大小"
L["Essential Viewer Stack Size"] = "核心檢視器堆疊大小"
L["Utility Viewer Stack Size"] = "功能檢視器堆疊大小"
L["Buff Icon Viewer Stack Size"] = "增益圖示檢視器堆疊大小"
L["CC Text Size"] = "控場文字大小"
L["CC Frames Text Size"] = "控場框架文字大小"
L["CC / Friendly Frames Text Size"] = "控場 / 友方框架文字大小"
L["Raid Frame Auras Text Size"] = "團隊框架光環文字大小"
L["Class Icon Text Size"] = "職業圖示文字大小"
L["DR Cooldown Text Size"] = "遞減冷卻文字大小"
L["Nameplates Text Size"] = "姓名板文字大小"
L["Portraits Text Size"] = "頭像文字大小"
L["Alerts / Overlay Text Size"] = "警報 / 覆蓋層文字大小"
L["Alerts / Trackers / Custom Auras Text Size"] = "警報 / 追蹤器 / 自訂光環文字大小"
L["Trinket / Racial Text Size"] = "飾品 / 種族文字大小"
L["Toggle Test Icons"] = "切換測試圖示"
L["Show Test Frames"] = "顯示測試框架"
L["Hide Test Frames"] = "隱藏測試框架"
L["Show Swipe Animation"] = "顯示滑動動畫"
L["Shows the dark overlay that sweeps during a cooldown."] = "顯示冷卻期間掃過的深色覆蓋層。"
L["Show Swipe Edge"] = "顯示滑動邊緣"
L["Shows the white line indicating cooldown progress."] = "顯示指示冷卻進度的白線。"
L["Edge Thickness"] = "邊緣厚度"
L["Scale of the swipe line (1.0 = Default)."] = "滑動線條的縮放（1.0 = 預設）。"
L["Swipe Shade Alpha"] = "滑動陰影透明度"
L["0% = transparent, 100% = full dark."] = "0% = 透明，100% = 全黑。"
L["Reverse Swipe"] = "反轉滑動"
L["Reverse the swipe direction so the shade fills in the opposite direction."] = "反轉滑動方向，使陰影從相反方向填充。"
L["Customize Stack Text"] = "自訂堆疊文字"
L["Take control over the charge counter (e.g., 2 stacks of Conflagrate)."] = "控制充能計數器（例如，2 層燃燒）。"
L["Hide Charge Timers"] = "隱藏充能計時器"
L["Hide timers while charges are restoring (only show timer when all charges are spent)."] = "在充能恢復時隱藏計時器（僅在所有充能耗盡時顯示計時器）。"
L["Hide Stack Text"] = "隱藏堆疊文字"
L["Hide stacks and charges entirely."] = "完全隱藏堆疊與充能。"
L["Reset %s"] = "重設 %s"
L["Revert this category to default settings."] = "將此分類還原為預設設定。"
L["Toggle MiniAuras' built-in test icons using /miniauras test."] = "使用 /miniauras test 切換 MiniAuras 的內建測試圖示。"
L["MiniAuras text settings are grouped by module family so similar widgets share the same countdown size."] = "MiniAuras 文字設定依模組系列分組，以便類似的介面元素共用相同的倒數大小。"
L["Applies to MiniAuras CC module (enemy crowd controls)."] = "適用於 MiniAuras 控場模組（敵方群體控制）。"
L["Applies to MiniAuras CC, Friendly CDs, and Friendly Indicators modules."] = "適用於 MiniAuras 控場、友方冷卻與友方指示器模組。"
L["Applies to the MiniAuras Raid Frame Auras module."] = "適用於 MiniAuras 團隊框架光環模組。"
L["Applies to MiniAuras portrait icons."] = "適用於 MiniAuras 頭像圖示。"
L["Applies to MiniAuras Alerts, Healer CC, Kick Timer, Precognition, Trinkets, and Custom Auras modules."] = "適用於 MiniAuras 警報、治療控場、打斷計時器、預判、飾品與自訂光環模組。"
L["Show sArena test frames using /sarena test."] = "使用 /sarena test 顯示 sArena 測試框架。"
L["Hide sArena test frames using /sarena hide."] = "使用 /sarena hide 隱藏 sArena 測試框架。"

-- 描邊值
L["None"] = "無"
L["Thick"] = "粗"
L["Mono"] = "等寬"

-- 錨點值
L["Bottom Right"] = "右下"
L["Bottom Left"] = "左下"
L["Top Right"] = "右上"
L["Top Left"] = "左上"
L["Center"] = "中央"
L["Top"] = "頂部"
L["Bottom"] = "底部"
L["Left"] = "左側"
L["Right"] = "右側"

-- 一般分頁
L["Factory Reset (All)"] = "恢復原廠設定（全部）"
L["Resets the entire profile to default values and reloads the UI."] = "將整個設定檔重設為預設值並重新載入介面。"
L["Import / Export"] = "匯入 / 匯出"
L["PROFILE_IMPORT_EXPORT_DESC"] = "將作用中的 AceDB 設定檔匯出為可分享的字串，或匯入字串以取代目前的設定檔設定。"
L["Export current profile"] = "匯出目前設定檔"
L["Generate export"] = "產生匯出"
L["Export code"] = "匯出代碼"
L["Generate an export string, then click inside this box and copy it with Ctrl+C."] = "產生匯出字串，然後點擊此框內部並使用 Ctrl+C 複製。"
L["Import profile"] = "匯入設定檔"
L["Import code"] = "匯入代碼"
L["Paste an exported string here, then click Import."] = "在此貼上匯出的字串，然後點擊匯入。"
L["Import"] = "匯入"
L["Importing will overwrite the current profile settings. Continue?"] = "匯入將覆寫目前的設定檔設定。是否繼續？"
L["Export string generated. Copy it with Ctrl+C."] = "匯出字串已產生。使用 Ctrl+C 複製。"
L["Profile import completed."] = "設定檔匯入完成。"
L["No active profile available."] = "沒有可用的作用中設定檔。"
L["Failed to encode export string."] = "匯出字串編碼失敗。"
L["Paste an import string first."] = "請先貼上匯入字串。"
L["Invalid import string format."] = "匯入字串格式無效。"
L["Failed to decode import string."] = "匯入字串解碼失敗。"
L["Failed to decompress import string."] = "匯入字串解壓縮失敗。"
L["Failed to deserialize import string."] = "匯入字串反序列化失敗。"
L["Import string is too large."] = "匯入字串過大。"
L["Import profile contains invalid data."] = "匯入設定檔包含無效資料。"
L["Failed to apply imported profile."] = "套用匯入的設定檔失敗。"

-- 橫幅
L["BANNER_DESC"] = "極簡的冷卻設定。在左側選擇一個分類開始。"

-- 聊天訊息
L["%s settings reset."] = "%s 設定已重設。"
L["Profile reset. Reloading UI..."] = "設定檔已重設。正在重新載入介面..."
L["Some changes require a UI reload to be fully applied.\n\nReload the interface now?"] = "某些變更需要重新載入介面才能完全生效。\n\n現在重新載入介面嗎？"

-- 狀態指示
L["ON"] = "開"
L["OFF"] = "關"
L["Retired"] = "已退役"

-- 一般儀表板
L["Enable categories styling"] = "啟用分類樣式"
L["Addon Integrations"] = "插件整合"
L["LIVE_CONTROLS_DESC"] = "變更立即生效。僅保留你實際使用的分類以獲得較簡潔的設定。"
L["COMPACT_PARTY_AURA_TEXT_DESC"] = "啟用小隊 / 團隊框架可作為此分類的主開關。啟用團隊光環文字會將相同樣式延伸至暴雪團隊框架。"
L["PARTY_RAID_FRAMES_RETIRED_DESC"] = "小隊 / 團隊框架支援已退役。自暴雪 Patch 12.0.5 起，MiniCE 不再掛鉤或設定精簡小隊與團隊框架的樣式。"
L["PARTY_RAID_FRAMES_AURAS_TITLE"] = "開發中的新插件：Raid Frame Auras"
L["PARTY_RAID_FRAMES_AURAS_DESC"] = "Raid Frame Auras 現已在 CurseForge 上推出。它與 MiniCE 保持獨立，因為它使用自己的覆蓋框架，而非設定暴雪現有圖示的樣式，這使其更適合作為獨立插件。"
L["ADDON_INTEGRATIONS_DESC"] = "啟用或停用將外部冷卻路由至 MiniCE 分類的選用插件橋接。"
L["Routes ShinyAuras cooldowns through the Unit Frames category. Disable this if you want ShinyAuras to keep its native countdowns untouched."] = "透過單位框架分類路由 ShinyAuras 冷卻。如果你希望 ShinyAuras 保持其原生倒數不變，請停用此項。"
L["Routes supported Dominos action bar cooldowns through the Action Bars category. Disable this if you want Dominos to keep its native cooldown styling untouched."] = "透過動作列分類路由支援的 Dominos 動作列冷卻。如果你希望 Dominos 保持其原生冷卻樣式不變，請停用此項。"
L["Routes supported Bartender4 action bar cooldowns through the Action Bars category. Disable this if you want Bartender4 to keep its native cooldown styling untouched."] = "透過動作列分類路由支援的 Bartender4 動作列冷卻。如果你希望 Bartender4 保持其原生冷卻樣式不變，請停用此項。"
L["Routes supported ElvUI action bar, unit frame, and nameplate cooldowns through MiniCE categories. Disable this if you want ElvUI to keep its native cooldown styling untouched."] = "透過 MiniCE 分類路由支援的 ElvUI 動作列、單位框架與姓名板冷卻。如果你希望 ElvUI 保持其原生冷卻樣式不變，請停用此項。"
L["CooldownManagerCentered also styles %s. This may add a small performance cost. Disable CMC timer fonts if you want MiniCE to remain the only owner of those viewer timers."] = "CooldownManagerCentered 也會為 %s 設定樣式。這可能會增加少量效能成本。如果你希望 MiniCE 保持為這些檢視器計時器的唯一擁有者，請停用 CMC 計時器字型。"

-- 連結
L["Copy this link to open the CurseForge project page in your browser."] = "複製此連結以在瀏覽器中開啟 CurseForge 專案頁面。"
L["Copy this link to open Raid Frame Auras on CurseForge."] = "複製此連結以在 CurseForge 上開啟 Raid Frame Auras。"
L["Copy this link to view other projects from Anahkas on CurseForge."] = "複製此連結以在 CurseForge 上查看 Anahkas 的其他專案。"

-- 說明
L["Help & Support"] = "說明與支援"
L["Project"] = "專案"
L["Useful Addons"] = "實用插件"
L["Support & Feedback"] = "支援與回饋"
L["MCE_HELP_INTRO"] = "快速專案連結以及幾個值得一試的插件。"
L["HELP_SUPPORT_DESC"] = "建議與回饋始終歡迎。\n\n如果你發現錯誤或有功能想法，請隨時在 CurseForge 上留言或傳送私訊。"
L["HELP_COMPANION_DESC"] = "與 MiniCE 搭配良好的精選插件。"
L["HELP_MINIAURAS_DESC"] = "自訂光環、群體控制、冷卻與 PvP 顯示套件。MiniCE 也可以為其冷卻文字設定樣式。"
L["Copy this link to open the MiniAuras CurseForge page in your browser."] = "複製此連結以在瀏覽器中開啟 MiniAuras 的 CurseForge 頁面。"
L["HELP_PVPTAB_DESC"] = "在 PvP 中讓 TAB 僅選取玩家。非常適合競技場與戰場。"
L["Copy this link to open Smart PvP Tab Targeting on CurseForge."] = "複製此連結以在 CurseForge 上開啟 Smart PvP Tab Targeting。"
L["HELP_ARENADR_DESC"] = "在競技場中直接在姓名板上追蹤敵方遞減。"
L["Copy this link to open ArenaDR Nameplates on CurseForge."] = "複製此連結以在 CurseForge 上開啟 ArenaDR Nameplates。"

-- 快速切換儀表板
L["QUICK_TOGGLES_DESC"] = "在同一個地方切換你的主要冷卻分類。"

-- 危險區域 / 維護
L["DANGER_ZONE_DESC"] = "此操作無法復原。你的設定檔將被完全重設，介面將重新載入。"
L["MAINTENANCE_DESC"] = "將此分類還原為原廠預設值。其他分類不受影響。"

-- 分類描述
L["ACTIONBAR_DESC"] = "為動作列上的冷卻設定樣式。"
L["NAMEPLATE_DESC"] = "為敵方與友方姓名板上的冷卻設定樣式。"
L["UNITFRAME_DESC"] = "為目標、焦點與支援的單位框架上的光環冷卻設定樣式。"
L["BETTERBLIZZFRAMES_UNITFRAME_CONFLICT_WARNING"] = "BetterBlizzFrames 已啟用，因此 MiniCE 的單位框架樣式已被停用以防止可能的衝突。專用的 BetterBlizzFrames 適配器即將推出。"
L["BETTERBLIZZPLATES_NAMEPLATE_CONFLICT_WARNING"] = "BetterBlizzPlates 已啟用，因此 MiniCE 的姓名板樣式已被停用以防止可能的衝突。"
L["PLAYERAURA_DESC"] = "為暴雪玩家增益與減益冷卻設定樣式。"
L["COOLDOWNMANAGER_DESC"] = "為 CooldownManager 圖示冷卻設定樣式。"
L["HEALERCC_DESC"] = "為友方與敵方 HealerCC 警報冷卻設定樣式。"
L["MINIAURAS_DESC"] = "為 MiniAuras 冷卻圖示設定樣式。"
L["MYDRS_DESC"] = "為 MyDRs 遞減圖示冷卻設定樣式。MyDRs 保留其自身的遞減狀態標籤（50% / 免疫）。"
L["SARENA_DESC"] = "為 sArena_Reloaded 冷卻計時器設定樣式。"
L["TELLMEWHEN_DESC"] = "為 TellMeWhen 冷卻文字與滑動邊緣設定樣式。"
L["TELLMEWHEN_TIMER_OPTIONS_NOTICE"] = "計時器可見性、計時器文字、陰影方向與 GCD 顯示仍由 TellMeWhen 控制。滑動邊緣可見性與厚度在此處控制。"
L["TELLMEWHEN_EDGE_SCALE_DESC"] = "當 MiniCE 啟用 TellMeWhen 滑動邊緣時縮放該邊緣。"
L["SHACKLED_DESC"] = "為 Shackled 的敵方控場追蹤器圖示冷卻設定樣式。Shackled 繪製自己的剩餘時間文字；MiniCE 接管其字型、大小、顏色與滑動效果。"

-- 動態文字顏色
L["Dynamic Text Colors"] = "動態文字顏色"
L["Color by Remaining Time"] = "依剩餘時間著色"
L["Dynamically colors the countdown text based on how much time is left."] = "根據剩餘時間動態為倒數文字著色。"
L["DYNAMIC_COLORS_DESC"] = "根據剩餘冷卻持續時間變更文字顏色。啟用時覆寫上方的靜態顏色。"
L["DYNAMIC_COLORS_GENERAL_DESC"] = "剩餘時間閾值可以依作用中的 MiniCE 分類允許或封鎖。當暴雪揭露秘密值時使用 Midnight 安全的持續時間處理。"
L["Allow Threshold Colors"] = "允許閾值顏色"
L["Allows the global \"Color by Remaining Time\" thresholds to override this category's static text color."] = "允許全域「依剩餘時間著色」閾值覆寫此分類的靜態文字顏色。"
L["Behavior"] = "行為"
L["Expiring Soon"] = "即將到期"
L["Short Duration"] = "短持續時間"
L["Long Duration"] = "長持續時間"
L["Advanced Threshold Settings"] = "進階閾值設定"
L["Threshold Colors"] = "閾值顏色"
L["THRESHOLD_COLORS_DESC"] = "每個區間定義該剩餘時間範圍使用的截止值與顏色。"
L["Threshold (seconds)"] = "閾值（秒）"
L["Threshold Transition Offset"] = "閾值過渡偏移"
L["Moves the start of each next color band. Negative values switch slightly earlier."] = "移動每個下一個顏色區間的起點。負值會稍微提前切換。"
L["Beyond Thresholds Color"] = "超出閾值顏色"
L["Default Color"] = "預設顏色"
L["Color used when the remaining time exceeds all thresholds."] = "當剩餘時間超過所有閾值時使用的顏色。"

-- 縮寫
L["Abbreviate Above"] = "縮寫閾值"
L["Abbreviate Above (seconds)"] = "縮寫閾值（秒）"
L["Cooldown numbers above this threshold will be abbreviated (e.g. 5m instead of 300)."] = "超過此閾值的冷卻數字將被縮寫（例如 5m 而非 300）。"
L["Show Tenths Below (seconds)"] = "顯示小數閾值（秒）"
L["Cooldown numbers below this threshold will show one decimal place (e.g. 8.7). Set 0 to disable."] = "低於此閾值的冷卻數字將顯示一位小數（例如 8.7）。設為 0 以停用。"
L["ABBREV_THRESHOLD_DESC"] = "控制冷卻數字何時切換為縮寫格式。超過此閾值的計時器顯示縮短值，如 5m 或 1h。"

-- 效能警告
L["PERF_WARNING_DESC"] = "此功能可能影響效能並導致 FPS 下降。僅在效能強勁的配置上使用。"

-- 字型選項
L["Game Default"] = "遊戲預設"