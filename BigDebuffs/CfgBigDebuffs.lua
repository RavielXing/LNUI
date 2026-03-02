U1RegisterAddon("BigDebuffs", {
    title = LOCALE_zhCN and "控制技能提示" or "控製技能提示",
    defaultEnable = 0,
    -- loadConfirm = U1_LOAD_CONFIRM_TAINT,

    tags = { TAG_PVP, },
    icon = [[Interface\Icons\Spell_Nature_HeavyPolymorph2]],
    desc = LOCALE_zhCN and "在头像上提示控制技能图标及其剩余时间。" or "在頭像上提示控製技能圖標及其剩余時間。",
    nopic = 1,

    toggle = function(name, info, enable, justload)
        if(not justload) then
        end
        return true
    end,

    {
        type = 'button',
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function()
            SlashCmdList.BigDebuffs("")
        end,
    },

});
