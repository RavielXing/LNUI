U1RegisterAddon("Details", {
    title = LOCALE_zhCN and "Details伤害统计" or "Details傷害統計",
    defaultEnable = 0,
    load = "NORMAL",
    minimap = "LibDBIcon10_Details",
    tags = { TAG_RAID },
    icon = [[Interface\AddOns\Details\images\minimap]],
    desc = LOCALE_zhCN and "强大的伤害统计插件，https://wow.curseforge.com/projects/details" or "強大的傷害統計插件，https://wow.curseforge.com/projects/details",
    pics = 0,
    weakConflicts = { "Skada" },

    toggle = function(name, info, enable, justload)
        if justload then
            if GameCooltipFrame1 then GameCooltipFrame1:Hide() end
            if GameCooltipFrame2 then GameCooltipFrame2:Hide() end
        end
    end,

	{
		type = "text",
        text = "|cffFF2D2D启用插件后需要重新载入介面。|r",       
	},

    {
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function(cfg, v, loading)
            local _detalhes, _ = _G._detalhes, nil
            local lower_instance = _detalhes:GetLowerInstanceNumber()
            if (not lower_instance) then
                local instance = _detalhes:GetInstance (1)
                _detalhes.CriarInstancia (_, _, 1)
                _detalhes:OpenOptionsWindow (instance)
            else
                _detalhes:OpenOptionsWindow (_detalhes:GetInstance (lower_instance))
            end
        end,
    },

    {
        text = LOCALE_zhCN and "切换窗口显示" or "切換窗口顯示",
        callback = function(cfg, v, loading)
            local _detalhes = _G._detalhes
            _detalhes:ToggleWindows()
        end,
    },
})

U1RegisterAddon("Details_3DModelsPaths", { title = LOCALE_zhCN and "3D模型列表模块" or "3D模型列表模塊", load = "NORMAL", protected = 1, hide = 1 });
U1RegisterAddon("Details_DataStorage", { title = LOCALE_zhCN and "信息存储模块" or "信息存儲模塊", load = "NORMAL", protected = 1, hide = 1 });
U1RegisterAddon("Details_EncounterDetails", { title = LOCALE_zhCN and "首领模块" or "首領模塊", load = "NORMAL", });
U1RegisterAddon("Details_RaidCheck", { title = LOCALE_zhCN and "团队检查模块" or "團隊檢查模塊", load = "NORMAL", });
U1RegisterAddon("Details_Streamer", {
    title = LOCALE_zhCN and "主播模块" or "主播模塊",
    load = "NORMAL",
    optionsAfterVar = 1,
    {
        text = LOCALE_zhCN and "显示主播模块窗口" or "顯示主播模塊窗口",
        callback = function(cfg, v, loading)
            SlashCmdList.STREAMER("")
        end,
    },
});
U1RegisterAddon("Details_TinyThreat", { title = LOCALE_zhCN and "威胁值模块" or "威脅值模塊", load = "NORMAL", });
U1RegisterAddon("Details_Vanguard", { title = LOCALE_zhCN and "坦克模块" or "坦克模塊", load = "NORMAL", });
U1RegisterAddon("Details_Compare2", { title = LOCALE_zhCN and "对比模块" or "對比模塊", load = "NORMAL", }); --如果没有load就会报错SetPoint
U1RegisterAddon("Details_DeathGraphs", { title = LOCALE_zhCN and "进阶死亡纪录" or "進階死亡紀錄", load = "NORMAL", });
U1RegisterAddon("Details_Elitism", { title = LOCALE_zhCN and "可避免伤害分析" or "可避免傷害分析", load = "NORMAL", });
U1RegisterAddon("Details_TWW", { title = LOCALE_zhCN and "TWW皮肤" or "TWW皮膚", load = "NORMAL", });
