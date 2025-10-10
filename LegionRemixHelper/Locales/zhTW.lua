---@class AddonPrivate
local Private = select(2, ...)

local locales = Private.Locales or {}
Private.Locales = locales
local L = {
    -- UI/Tabs/ArtifactTraitsTabUI.lua
    ["Tabs.ArtifactTraitsTabUI.AutoActivateForSpec"] = "自動激活專精",
    ["Tabs.ArtifactTraitsTabUI.NoArtifactEquipped"] = "未裝備神器",

    -- UI/Tabs/CollectionTabUI.lua
    ["Tabs.CollectionTabUI.CtrlClickPreview"] = "Ctrl+點擊預覽",
    ["Tabs.CollectionTabUI.ShiftClickToLink"] = "Shift+點擊鏈接",
    ["Tabs.CollectionTabUI.NoName"] = "無名字",
    ["Tabs.CollectionTabUI.AltClickVendor"] = "Alt+點擊設置商人路徑點",
    ["Tabs.CollectionTabUI.AltClickAchievement"] = "Alt+點擊查看成就",
    ["Tabs.CollectionTabUI.FilterCollected"] = "已收集",
    ["Tabs.CollectionTabUI.FilterNotCollected"] = "未收集",
    ["Tabs.CollectionTabUI.FilterSources"] = "來源",
    ["Tabs.CollectionTabUI.FilterCheckAll"] = "全選",
    ["Tabs.CollectionTabUI.FilterUncheckAll"] = "全不選",
    ["Tabs.CollectionTabUI.Type"] = "類型",
    ["Tabs.CollectionTabUI.Source"] = "來源",
    ["Tabs.CollectionTabUI.SearchInstructions"] = "搜索",
    ["Tabs.CollectionTabUI.Progress"] = "%d / %d（%.2f%%）",
    ["Tabs.CollectionTabUI.ProgressTooltip"] = "妳的收藏已消耗 %s/%s 青銅幣。\n還需消耗 %s 可收集齊所有物品！",

    -- UI/CollectionsTabUI.lua
    ["CollectionsTabUI.TabTitle"] = "軍團再臨幻境新生",
    ["CollectionsTabUI.ResearchProgress"] = "研究：%s/%s",
    ["CollectionsTabUI.TraitsTabTitle"] = "神器專長",
    ["CollectionsTabUI.CollectionTabTitle"] = "收藏",

    -- UI/QuickActionBarUI.lua
    ["QuickActionBarUI.QuickBarTitle"] = "快捷欄",
    ["QuickActionBarUI.SettingTitlePreview"] = "此處顯示動作欄標題",
    ["QuickActionBarUI.SettingsEditorTitle"] = "編輯動作欄",
    ["QuickActionBarUI.SettingsTitleLabel"] = "動作欄標題：",
    ["QuickActionBarUI.SettingsTitleInput"] = "動作欄名稱",
    ["QuickActionBarUI.SettingsIconLabel"] = "圖標：",
    ["QuickActionBarUI.SettingsIconInput"] = "圖標ID或路徑",
    ["QuickActionBarUI.SettingsIDLabel"] = "動作ID：",
    ["QuickActionBarUI.SettingsIDInput"] = "物品/法術名稱或ID",
    ["QuickActionBarUI.SettingsTypeLabel"] = "動作類型：",
    ["QuickActionBarUI.SettingsTypeInputSpell"] = "法術",
    ["QuickActionBarUI.SettingsTypeInputItem"] = "物品",
    ["QuickActionBarUI.SettingsCheckUsableLabel"] = "僅在可用時顯示：",
    ["QuickActionBarUI.SettingsEditorSave"] = "保存動作欄",
    ["QuickActionBarUI.SettingsEditorNew"] = "新建動作欄",
    ["QuickActionBarUI.SettingsEditorDelete"] = "刪除動作欄",
    ["QuickActionBarUI.SettingsNoActionSaveError"] = "沒有可保存的動作欄。",
    ["QuickActionBarUI.SettingsEditorAction"] = "動作欄 %s",
    ["QuickActionBarUI.SettingsGeneralActionSaveError"] = "保存動作欄時出錯：%s",
    ["QuickActionBarUI.CombatToggleError"] = "The Quick Action Bar cannot be opened or closed in combat.",

    -- UI/ScrappingUI.lua
    ["ScrappingUI.MaxScrappingQuality"] = "最大拆解品質",
    ["ScrappingUI.MinItemLevelDifference"] = "最低物品等級",
    ["ScrappingUI.MinItemLevelDifferenceInstructions"] = "比裝備低 x 級",
    ["ScrappingUI.AutoScrap"] = "自動拆解",

    -- Utils/ArtifactTraitUtils.lua
    ["ArtifactTraitUtils.NoItemEquipped"] = "未裝備物品。",
    ["ArtifactTraitUtils.UnknownTrait"] = "未知專長",
    ["ArtifactTraitUtils.JewelryFormat"] = "|T%s:16|t %s （+%d）",
    ["ArtifactTraitUtils.MaxTriesReached"] = "購買節點時達到最大嘗試次數。",
    ["ArtifactTraitUtils.SettingsCategoryPrefix"] = "神器特質",
    ["ArtifactTraitUtils.SettingsCategoryTooltip"] = "神器特質功能相關設置",
    ["ArtifactTraitUtils.AutoBuy"] = "自動學習節點",
    ["ArtifactTraitUtils.AutoBuyTooltip"] = "當擁有足夠神器能量時，自動學習預設好的天賦。",

    -- Utils/CollectionUtils.lua
    ["CollectionUtils.Sources"] = "來源：",
    ["CollectionUtils.Achievement"] = "成就：",
    ["CollectionUtils.UnknownAchievement"] = "未知成就",
    ["CollectionUtils.UnknownVendor"] = "未知商人",
    ["CollectionUtils.Vendor"] = "商人, ",

    -- Utils/ItemOpenerUtils.lua
    ["ItemOpenerUtils.SettingsCategoryPrefix"] = "自動開啟物品",
    ["ItemOpenerUtils.SettingsCategoryTooltip"] = "自動開啟物品設置選項",
    ["ItemOpenerUtils.AutoItemOpen"] = "自動開啟物品",
    ["ItemOpenerUtils.AutoItemOpenTooltip"] = "獲得特定物品時自動開啟背包中的物品。（此功能仍在開發中）",
    ["ItemOpenerUtils.AutoOpenItemEntryTooltip"] = "在背包中發現%s時自動開啟。",

    -- Utils/QuestUtils.lua
    ["QuestUtils.SettingsCategoryPrefix"] = "自動任務",
    ["QuestUtils.SettingsCategoryTooltip"] = "自動任務功能設置",
    ["QuestUtils.AutoTurnIn"] = "自動交任務",
    ["QuestUtils.AutoTurnInTooltip"] = "與NPC交互時自動交任務。",
    ["QuestUtils.AutoAccept"] = "自動接任務",
    ["QuestUtils.AutoAcceptTooltip"] = "與NPC交互時自動接任務。",

    -- Utils/QuickActionBarUtils.lua
    ["QuickActionBarUtils.SettingsCategoryPrefix"] = "快捷動作欄",
    ["QuickActionBarUtils.SettingsCategoryTooltip"] = "快捷欄功能設置",
    ["QuickActionBarUtils.ActionNotFound"] = "未找到動作",
    ["QuickActionBarUtils.Action"] = "動作 %s",

    -- Utils/ToastUtils.lua
    ["ToastUtils.SettingsCategoryPrefix"] = "提示通知",
    ["ToastUtils.SettingsCategoryTooltip"] = "提示通知功能設置",
    ["ToastUtils.TypeBronze"] = "青銅幣",
    ["ToastUtils.TypeBronzeTooltip"] = "達到新的青銅幣進度時顯示提示。",
    ["ToastUtils.TypeArtifact"] = "神器升級",
    ["ToastUtils.TypeArtifactTooltip"] = "在背包中找到神器升級時顯示提示。",
    ["ToastUtils.TypeUpgrade"] = "物品升級",
    ["ToastUtils.TypeUpgradeTooltip"] = "在背包中找到物品升級時顯示提示。",
    ["ToastUtils.TypeTrait"] = "新專長",
    ["ToastUtils.TypeTraitTooltip"] = "解鎖新神器專長時顯示提示。",
    ["ToastUtils.TypeSound"] = "播放音效",
    ["ToastUtils.TypeSoundTooltip"] = "顯示任何提示時播放音效。",
    ["ToastUtils.TypeGeneral"] = "啟用提示",
    ["ToastUtils.TypeGeneralTooltip"] = "啟用或禁用所有提示通知。",
    ["ToastUtils.TestToast"] = "測試提示",
    ["ToastUtils.TestToastButtonTitle"] = "測試提示通知",
    ["ToastUtils.TestToastTooltip"] = "顯示測試提示通知。",
    ["ToastUtils.TestToastTitle"] = "測試提示通知",
    ["ToastUtils.TestToastDescription"] = "這是壹個測試提示通知。",
    ["ToastUtils.TypeBronzeTitle"] = "新的青銅幣進度！",
    ["ToastUtils.TypeBronzeDescription"] = "妳的青銅幣達到 %d！（%.2f%% 達到上限）",
    ["ToastUtils.TypeArtifactTitle"] = "新的神器升級！",
    ["ToastUtils.TypeArtifactDescription"] = "妳找到了壹個新的神器升級！請檢查妳的背包或快捷動作欄。",
    ["ToastUtils.TypeUpgradeTitle"] = "新的物品升級！",
    ["ToastUtils.TypeUpgradeFallback"] = "未知物品",
    ["ToastUtils.TypeTraitTitle"] = "新專長已解鎖！",
    ["ToastUtils.TypeTraitDescription"] = "新專長：%s",
    ["ToastUtils.TypeTraitFallback"] = "未知專長",

    -- Utils/TooltipUtils.lua
    ["TooltipUtils.Threads"] = "故事",
    ["TooltipUtils.InfinitePower"] = "永恒能量",
    ["TooltipUtils.Estimate"] = " (預估)",
    ["TooltipUtils.SettingsCategoryPrefix"] = "鼠標提示能量",
    ["TooltipUtils.SettingsCategoryTooltip"] = "在鼠標提示上顯示能量功能設置",
    ["TooltipUtils.Activate"] = "激活",
    ["TooltipUtils.ActivateTooltip"] = "在鼠標提示上顯示激活信息",
    ["TooltipUtils.ThreadsInfo"] = "故事信息",
    ["TooltipUtils.ThreadsInfoTooltip"] = "在鼠標提示上顯示故事信息",
    ["TooltipUtils.PowerInfo"] = "能量信息",
    ["TooltipUtils.PowerInfoTooltip"] = "在鼠標提示上顯示能量信息",

    -- Utils/UpdateUtils.lua
    ["UpdateUtils.PatchNotesMessage"] = "妳的版本已從 %s 變更為版本 %s。請查看插件或者到Discord獲取更新說明！",
    ["UpdateUtils.NilVersion"] = "N/A",

    -- Utils/UXUtils.lua
    ["UXUtils.SettingsCategoryPrefix"] = "通用設置",
    ["UXUtils.SettingsCategoryTooltip"] = "插件通用設置",
}
locales["zhTW"] = L
