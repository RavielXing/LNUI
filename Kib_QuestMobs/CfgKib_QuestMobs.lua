U1RegisterAddon("Kib_QuestMobs", {
    title = LOCALE_zhCN and "任务怪物标记" or "任務怪物標記",
    defaultEnable = 1,
    load = "LOGIN", --不然剛看到的怪物沒有標記

    tags = { TAG_MAPQUEST },
    icon = [[Interface\AddOns\Kib_QuestMobs\media\questicon_1]],
    nopic = 1,

    desc = LOCALE_zhCN and "説明`在当前任务所涉及的NPC怪物头上加个大叹号。注意必须开启姓名版才能生效，因爲这个图标是依附在姓名版上的，姓名版不显示的时候自然也没有标记。" or "説明`在當前任務所涉及的NPC怪物頭上加個大嘆號。注意必須開啟姓名版才能生效，因爲這個圖標是依附在姓名版上的，姓名版不顯示的時候自然也沒有標記。",

    toggle = function(name, info, enable, justload)
        if justload then
            for _, v in ipairs(Kib_TransConfigsTo163()) do
                info[#info+1] = v
            end
            U1DeepInitConfigs(name, info)
            for i=1, #info do
                if info[i].var then
                    U1CfgCallBack(info[i], nil, false)
                end
            end
        end
        return true
    end,

    {
        text = LOCALE_zhCN and "重置选项" or "重置選項",
        lower = false,
        reload = 1,
        confirm = LOCALE_zhCN and "设置将丢弃并重载界麵，是否确定?" or "設置將丟棄並重載界麵，是否確定?",
        callback = function(cfg, v, loading)
            local info = U1GetAddonInfo("Kib_QuestMobs")
            for i=1, #info do
                if info[i].var then
                    U1DB.configs[info[i]._path] = nil
                end
            end
            ReloadUI()
        end
    }
});
