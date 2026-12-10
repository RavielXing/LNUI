U1RegisterAddon("HousingCodex", {
    title = LOCALE_zhCN and "家宅装饰清单" or "家宅裝飾清單",
    defaultEnable = 0,
    minimap = "LibDBIcon10_HousingCodex",
    tags = {TAG_ITEM},
    icon = [[Interface\AddOns\HousingCodex\HC]],
    desc = LOCALE_zhCN and "收集家宅装饰时的最佳伴侣！电视卫士汉化版！" or "收集家宅裝飾時的最佳伴侶！電視衛士漢化版！",
    pics = 1,
	{
        text = LOCALE_zhCN and "配置选项" or "配置選項",
		callback = function()
			-- 打开「选项 - 插件 - Housing Codex」设置页（分类在 ADDON_LOADED 时由 SettingsPanel 注册）
			if InCombatLockdown() then
				print("战斗中无法打开设置界面，请脱战后重试。")

				return
			end

			local settings = HousingCodex and HousingCodex.Settings

			if settings and settings.category then
				Settings.OpenToCategory(settings.category:GetID())
			elseif settings then
				settings:Open()
			elseif SlashCmdList and SlashCmdList["HOUSINGCODEX"] then
				SlashCmdList["HOUSINGCODEX"]("settings")
			else
				print("HousingCodex 未加载：请先在插件列表中启用，然后重载界面。")
			end
		end,
	},
});
