U1RegisterAddon("SimpleInterruptAnnounce", {
    title = LOCALE_zhCN and "打断提醒通报" or "打斷提醒通報",
    defaultEnable = 0,
    tags = { TAG_COMBATINFO },
    icon = [[Interface\Icons\Ability_Physical_Taunt]],
    desc = LOCALE_zhCN and "SimpleInterruptAnnounce成功打断施法通报插件，在你成功的打断目标施法后通报到小队，团队或自身，显示被打断的目标名字和被打断的法术名字以及链接。插件设置：esc-选项-插件-SimpleInterruptAnnounce。" or "SimpleInterruptAnnounce成功打斷施法通報插件，在你成功的打斷目標施法後通報到小隊，團隊或自身，顯示被打斷的目標名字和被打斷的法術名字以及鏈接。插件設置：esc-選項-插件-SimpleInterruptAnnounce。",

    {
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function(cfg, v, loading)
			Settings.OpenToCategory(U1GetSettingCategoryIDByName("SimpleInterruptAnnounce"))
        end
    }

});

U1RegisterAddon("SimpleInterruptAnnounce_Config", { protected = 1, hide = 1 })
