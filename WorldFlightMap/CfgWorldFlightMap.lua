U1RegisterAddon("WorldFlightMap", {
    title = LOCALE_zhCN and "世界飞行地图" or "世界飛行地圖",
    tags = { TAG_MAPQUEST },
    desc = LOCALE_zhCN and "替换暴雪默认的飞行地图界面，使用带任务标记的普通世界地图。" or "替換暴雪默認的飛行地圖界面，使用帶任務標記的普通世界地圖。",
    load = "NORMAL",
    defaultEnable = 1,
    pics = 1,
    icon = [[Interface\Icons\Icon_PetFamily_Flying]],

    toggle = function(name, info, enable, justload)
        if justload or not WorldFlightMap then return end
        WorldFlightMap:SetEnabled(enable and true or false)
    end
});

U1RegisterAddon("!WorldFlightMapLoader", { hide = 1, protected = 1, load = "NORMAL" });
