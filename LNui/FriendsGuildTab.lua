--[[------------------------------------------------------------
好友面板公会按钮简化版
---------------------------------------------------------------]]
local addonName = "FriendsGuildTab"

-- 使用局部变量提高性能
local LoadMicroButtonTextures = LoadMicroButtonTextures
local CoreUIEnableTooltip = CoreUIEnableTooltip
local MicroButton_KioskModeDisable = MicroButton_KioskModeDisable
local MicroButtonTooltipText = MicroButtonTooltipText
local IsCommunitiesUIDisabledByTrialAccount = IsCommunitiesUIDisabledByTrialAccount
local Kiosk = Kiosk

-- 插件主函数
U1PLUG[addonName] = function()
    local tabs = FriendsFrame.numTabs
    local buttonName = "FriendsFrameTab_OpenGuild"
    
    -- 创建按钮
    local button = WW:Button(buttonName, FriendsFrame, "MainMenuBarMicroButton")
        :LEFT("$parentTab"..tabs, "RIGHT", 4, 0)
        :SetScript("OnClick", ToggleGuildFrame)
        :SetScript("OnShow", MicroButton_KioskModeDisable)
        :un()

    -- 加载按钮纹理
    LoadMicroButtonTextures(button, "GuildCommunities")
    
    -- 设置工具提示
    button.tooltipAnchorPoint = "ANCHOR_BOTTOMLEFT"
    
    -- 固定中文提示文本
    CoreUIEnableTooltip(button, MicroButtonTooltipText(LOOKINGFORGUILD, "TOGGLEGUILDTAB"), "小功能: 好友面板工会按钮")

    -- 处理特殊账户状态
    if IsCommunitiesUIDisabledByTrialAccount() then
        button:Disable()
        button.disabledTooltip = ERR_RESTRICTED_ACCOUNT_TRIAL
    end
    
    -- 处理Kiosk模式
    if Kiosk.IsEnabled() then
        button:Disable()
    end
end