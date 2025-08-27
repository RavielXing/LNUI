--[[
    界面功能增强插件
    提供网格对齐、快速重载界面、自动填充删除确认文本等功能
]]

-- 使用局部变量避免全局命名空间污染
local _, ns = ...
local f -- 网格帧引用

-- 重载界面命令
SlashCmdList["RELOADUI"] = function() 
    ReloadUI() 
end
SLASH_RELOADUI1 = "/rl"
SLASH_RELOADUI2 = "/aa"

-- 自动填充删除确认对话框
local function setupDeleteConfirmDialogs()
    hooksecurefunc(StaticPopupDialogs["DELETE_GOOD_ITEM"], "OnShow", function(s)
        if s and s.GetEditBox then
            s:GetEditBox():SetText(DELETE_ITEM_CONFIRM_STRING)
        end
    end)
    
    hooksecurefunc(StaticPopupDialogs["DELETE_GOOD_QUEST_ITEM"], "OnShow", function(s)
        if s and s.GetEditBox then
            s:GetEditBox():SetText(DELETE_ITEM_CONFIRM_STRING)
        end
    end)
end

-- 安全地执行初始化函数
local function safeSetup()
    pcall(setupDeleteConfirmDialogs)
end

-- 网格对齐功能
SLASH_EA1 = "/ab"
SlashCmdList["EA"] = function()
    if f and f:IsShown() then
        f:Hide()
    else
        -- 创建网格帧
        f = CreateFrame('Frame', nil, UIParent)
        f:SetAllPoints(UIParent)
        f:SetFrameStrata("BACKGROUND")
        
        local w = GetScreenWidth() / 64
        local h = GetScreenHeight() / 36
        
        -- 创建垂直线
        for i = 0, 64 do
            local texture = f:CreateTexture(nil, 'BACKGROUND')
            if i == 32 then
                texture:SetColorTexture(1, 0, 0, 0.5) -- 中央红线
            else
                texture:SetColorTexture(0, 0, 0, 0.5) -- 普通黑线
            end
            texture:SetPoint('TOPLEFT', f, 'TOPLEFT', i * w - 1, 0)
            texture:SetPoint('BOTTOMRIGHT', f, 'BOTTOMLEFT', i * w + 1, 0)
        end
        
        -- 创建水平线
        for i = 0, 36 do
            local texture = f:CreateTexture(nil, 'BACKGROUND')
            if i == 18 then
                texture:SetColorTexture(1, 0, 0, 0.5) -- 中央红线
            else
                texture:SetColorTexture(0, 0, 0, 0.5) -- 普通黑线
            end
            texture:SetPoint('TOPLEFT', f, 'TOPLEFT', 0, -i * h + 1)
            texture:SetPoint('BOTTOMRIGHT', f, 'TOPRIGHT', 0, -i * h - 1)
        end
        
        f:Show()
    end
end

-- 添加宏伟宝库奖励按钮
local function addVaultButton()
    if not PVEFrame then return end
    
    local button = CreateFrame("Button", "AddUISaveButton", PVEFrame.NineSlice, "UIPanelButtonTemplate")
    button:SetText(LOCALE_zhCN and "宏伟宝库奖励" or "宏偉寶庫獎勵")
    button:SetSize(110, 22)
    button:SetPoint("TOPLEFT", 57, 0)
    button:SetScript("OnClick", function()
        if WeeklyRewardsFrame and WeeklyRewardsFrame:IsShown() then
            HideUIPanel(WeeklyRewardsFrame)
        else
            -- 确保相关插件已加载
            if not IsAddOnLoaded("Blizzard_WeeklyRewards") then
                LoadAddOn("Blizzard_WeeklyRewards")
            end
            if WeeklyRewardsFrame then
                WeeklyRewardsFrame:Show()
            end
        end
    end)
end

-- 安全初始化
local function init()
    safeSetup()
    
    -- 延迟执行以确保相关UI已加载
    C_Timer.After(1, function()
        addVaultButton()
        
        -- 移动盟约/驭龙术图标（已注释，需要时取消注释）
        -- if ExpansionLandingPageMinimapButton then
        --     ExpansionLandingPageMinimapButton:ClearAllPoints()
        --     ExpansionLandingPageMinimapButton:SetPoint("BOTTOMLEFT", Minimap, "BOTTOMLEFT", -10, 25)
        --     ExpansionLandingPageMinimapButton:SetSize(36, 36)
        -- end
    end)
end

-- 注册事件处理
local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:SetScript("OnEvent", function(self, event, addonName)
    if event == "ADDON_LOADED" then
        init()
        self:UnregisterEvent("ADDON_LOADED")
    end
end)