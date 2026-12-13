U1RegisterAddon("TrinketMenu", {
    title = LOCALE_zhCN and "饰品管理" or "飾品管理",
    defaultEnable = 0,
    load = "LOGIN",
    secure = 1,
    pics = 1,
    minimap = "TrinketMenu_IconFrame",
    tags = { TAG_ITEM },
    icon = [[Interface\Icons\INV_Jewelry_Talisman_13]],
    desc = LOCALE_zhCN and "显示两个饰品按钮。" or "顯示兩個飾品按鈕。",
    toggle = function(name, info, enable, justload)

        if U1IsInitComplete() then
            if not InCombatLockdown() then
                -- lnui: 登录后热载时 PLAYER_LOGIN 不会再触发，先补一次初始化，避免配置表为空报错
                if TrinketMenu and TrinketMenu.OnLoginInit and not TrinketMenu.Initialized then
                    TrinketMenu.OnLoginInit(TrinketMenu_MainFrame)
                end

                local frame = TrinketMenu_MainFrame

                if not enable then
                    if TrinketMenuPerOptions then
                        TrinketMenuPerOptions.userHide = false;
                    end

                    frame:Hide()
                else
                    frame:Show()
                    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
                end
            end
        end
    end,

    {
        text = LOCALE_zhCN and "配置选项" or "配置選項",
        callback = function(cfg, v, loading) SlashCmdList["TrinketMenuCOMMAND"]("opt") end,
    },
    {
        text = LOCALE_zhCN and "重置位置" or "重置位置",
        callback = function(cfg, v, loading) SlashCmdList["TrinketMenuCOMMAND"]("reset") end,
    },
});
