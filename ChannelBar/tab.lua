-- ========================================================================================================================
-- 频道名缩写功能
-- ========================================================================================================================
local channelNameHooked = false
local originalAddMessageFuncs = {}

-- 检查是否为可处理的文本类型
local function IsTextProcessable(text)
    -- 首先检查类型
    if type(text) ~= "string" then
        return false
    end
    
    -- 检查是否为"秘密值"
    if issecretvalue and issecretvalue(text) then
        return false
    end
    
    -- 检查是否为空字符串
    if text == "" then
        return false
    end
    
    return true
end

-- 处理频道缩写
local function ProcessChannelAbbreviation(text)
    if not IsTextProcessable(text) then
        return text  -- 返回原始文本，不进行处理
    end
    
    local PATTERNS = {
        { "%[(%d+)%. 大脚世界频道%]", "[世界]" },
        { "%[(%d+)%. 综合.-%]", "[综合]" },
        { "%[(%d+)%. 交易.-%]", "[交易]" },
        { "%[(%d+)%. 本地防务.-%]", "[防务]" },
        { "%[(%d+)%. 寻求组队.-%]", "[组队]" },
        { "%[(%d+)%. General.-%]", "[综合]" },
        { "%[(%d+)%. Trade.-%]", "[交易]" },
        { "%[(%d+)%. LocalDefense.-%]", "[防务]" },
        { "%[(%d+)%. LookingForGroup.-%]", "[组队]" },
        { "%[(%d+)%. GuildRecruitment.-%]", "[招人]" },
        { "%[(%d+)%. 世界防务%]", "[世界]" },
    }
    
    local modifiedText = text
    for _, pattern in ipairs(PATTERNS) do
        modifiedText = modifiedText:gsub(pattern[1], pattern[2])
    end
    
    return modifiedText
end

-- 初始化频道名缩写
local function InitializeChannelNameAbbreviation()
    if channelNameHooked then return end
    
    -- 启用缩写
    for i = 1, NUM_CHAT_WINDOWS do
        if i ~= 2 then  -- 跳过战斗记录框
            local chatFrame = _G["ChatFrame" .. i]
            if chatFrame and not originalAddMessageFuncs[i] then
                originalAddMessageFuncs[i] = chatFrame.AddMessage
                
                -- 替换为自定义函数
                chatFrame.AddMessage = function(frame, text, ...)
                    -- 安全处理：只处理可操作的文本
                    local modifiedText = ProcessChannelAbbreviation(text)
                    return originalAddMessageFuncs[i](frame, modifiedText, ...)
                end
            end
        end
    end
    channelNameHooked = true
end

-- ========================================================================================================================
-- 事件处理
-- ========================================================================================================================
-- 创建事件处理器
local eventFrame = CreateFrame("Frame")

-- 初始化所有功能
local function InitializeAllFeatures()
    -- 初始化频道名缩写功能
    InitializeChannelNameAbbreviation()
end

-- 当玩家进入游戏世界时初始化
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_ENTERING_WORLD" then
        -- 延迟初始化，确保游戏完全加载
        C_Timer.After(1, InitializeAllFeatures)
        self:UnregisterEvent("PLAYER_ENTERING_WORLD")
    end
end)

-- ========================================================================================================================
-- 插件加载时自动启用
-- ========================================================================================================================
-- 插件加载后立即初始化
local loadFrame = CreateFrame("Frame")
loadFrame:RegisterEvent("ADDON_LOADED")

loadFrame:SetScript("OnEvent", function(self, event, addonName)
    if addonName == "TabChannelSwitcher" then
        -- 延迟一点时间确保游戏环境完全准备好
        C_Timer.After(0.5, InitializeAllFeatures)
        self:UnregisterEvent("ADDON_LOADED")
    end
end)

-- 确保聊天窗口创建时也挂钩
local chatFrameHook = CreateFrame("Frame")
chatFrameHook:RegisterEvent("CHAT_MSG_CHANNEL")
chatFrameHook:RegisterEvent("CHAT_MSG_SAY")
chatFrameHook:RegisterEvent("CHAT_MSG_YELL")
chatFrameHook:RegisterEvent("CHAT_MSG_GUILD")
chatFrameHook:RegisterEvent("CHAT_MSG_PARTY")
chatFrameHook:RegisterEvent("CHAT_MSG_RAID")

chatFrameHook:SetScript("OnEvent", function(self, event, ...)
    -- 这些事件只是用来确保功能正常工作
    -- 当聊天频道活动时，确保我们的函数被正确挂钩
    if not channelNameHooked then
        InitializeChannelNameAbbreviation()
    end
end)

-- 重新加载UI后重新初始化
local reloadHook = CreateFrame("Frame")
reloadHook:RegisterEvent("PLAYER_LOGOUT")
reloadHook:SetScript("OnEvent", function(self, event)
    -- 在登出时不需要做特殊处理
    -- 但我们可以添加一个重新加载时的处理
end)