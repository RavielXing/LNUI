-- ========================================================================================================================
-- 魔兽世界聊天输入框调整与频道切换插件
-- 功能：1. 调整聊天输入框位置 2. TAB键切换频道 3. 频道名缩写 4. 聊天链接鼠标提示
-- ========================================================================================================================

-- 插件名称
local addonName = "lnuichat"

-- ========================================================================================================================
-- 第一部分：聊天输入框位置调整
-- ========================================================================================================================
local function AdjustChatInputPosition()
    -- 获取默认聊天输入框
    local chatInput = DEFAULT_CHAT_FRAME.editBox
    
    -- 保存原始尺寸
    local originalWidth = chatInput:GetWidth()
    local originalHeight = chatInput:GetHeight()
    
    -- 设置新位置 (这里设置为屏幕底部居中，可根据需要修改坐标)
    chatInput:ClearAllPoints()
    chatInput:SetPoint("BOTTOM", ChatFrame1, "BOTTOM", 0, -55)
    
    -- 恢复原始尺寸
    chatInput:SetWidth(originalWidth)
    chatInput:SetHeight(originalHeight)
end

-- ========================================================================================================================
-- 第二部分：TAB频道切换功能
-- ========================================================================================================================
local tabSwitchHooked = false

-- 定义切换函数
local function TabSwitchFunction(self)
    -- 如果输入的是命令（以"/"开头），则不处理
    if strsub(tostring(self:GetText()), 1, 1) == "/" then return end
    
    local currChatType = self:GetAttribute("chatType")
    
    -- 如果当前是私聊或频道，先切换到说话频道
    if ( currChatType == "WHISPER" or currChatType == "CHANNEL" or currChatType == "BN_WHISPER" ) then
        self:SetAttribute("chatType", "SAY")
        ChatEdit_UpdateHeader(self)
        return
    end
    
    -- 频道循环定义
    local cycles = {
        {
            chatType = "SAY",
            use = function(self, editbox) return 1 end,
        },
        {
            chatType = "YELL",
            use = function(self, editbox) return 1 end,
        },
        {
            chatType = "PARTY",
            use = function(self, editbox) return IsInGroup() end,
        },
        {
            chatType = "RAID",
            use = function(self, editbox) return IsInRaid() end,
        },
        {
            chatType = "INSTANCE_CHAT",
            use = function(self, editbox) return select(2, IsInInstance()) == 'pvp' end,
        },
        {
            chatType = "GUILD",
            use = function(self, editbox) return IsInGuild() end,
        },
        {
            chatType = "CHANNEL",
            use = function(self, editbox, currChatType)
                local currNum
                if currChatType ~= "CHANNEL" then
                    currNum = 0
                else
                    currNum = editbox:GetAttribute("channelTarget")
                end
                
                -- 查找可用的频道
                for i = currNum + 1, 10 do
                    local channelNum, channelName = GetChannelName(i)
                    if channelNum > 0 and not channelName:find("local %-") then
                        editbox:SetAttribute("channelTarget", i)
                        return true
                    end
                end
                return false
            end,
        },
        {
            chatType = "SAY",
            use = function(self, editbox) return 1 end,
        },
    }
    
    -- 查找当前频道位置并切换到下一个可用频道
    for i, curr in ipairs(cycles) do
        if curr.chatType == currChatType then
            local startIndex = i + 1
            if currChatType == "CHANNEL" then startIndex = i end
            
            -- 从当前位置开始循环查找
            for j = startIndex, #cycles do
                if cycles[j]:use(self, currChatType) then
                    self:SetAttribute("chatType", cycles[j].chatType)
                    ChatEdit_UpdateHeader(self)
                    return
                end
            end
            
            -- 如果后面没有找到，从头开始找
            for j = 1, i do
                if cycles[j]:use(self, currChatType) then
                    self:SetAttribute("chatType", cycles[j].chatType)
                    ChatEdit_UpdateHeader(self)
                    return
                end
            end
        end
    end
end

-- 初始化TAB切换
local function InitializeTabSwitch()
    if tabSwitchHooked then return end
    
    -- 替换为自定义函数
    ChatEdit_CustomTabPressed = TabSwitchFunction
    tabSwitchHooked = true
end

-- ========================================================================================================================
-- 第三部分：频道名缩写功能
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
-- 第四部分：聊天链接鼠标提示功能
-- ========================================================================================================================
local chatLinkTooltipHooked = false

-- 鼠标进入聊天框的处理函数
local function OnHyperlinkEnter(frame, link, button)
    GameTooltip:SetOwner(frame, "ANCHOR_CURSOR")
    
    if strfind(link, "^item:") then
        -- 物品链接
        GameTooltip:SetHyperlink(link)
    elseif strfind(link, "^spell:") then
        -- 法术链接
        GameTooltip:SetHyperlink(link)
    elseif strfind(link, "^enchant:") then
        -- 附魔链接
        GameTooltip:SetHyperlink(link)
    elseif strfind(link, "^glyph:") then
        -- 雕文链接
        GameTooltip:SetHyperlink(link)
    elseif strfind(link, "^instancelock:") then
        -- 团队副本锁定链接
        GameTooltip:SetHyperlink(link)
    elseif strfind(link, "^trade:") then
        -- 专业技能链接
        GameTooltip:SetHyperlink(link)
    end
    
    GameTooltip:Show()
end

-- 鼠标离开聊天框的处理函数
local function OnHyperlinkLeave(frame, link, button)
    GameTooltip:Hide()
end

-- 钩子聊天框链接提示
local function InitializeChatLinkTooltip()
    if chatLinkTooltipHooked then return end
    
    for i = 1, NUM_CHAT_WINDOWS do
        local chatFrame = _G["ChatFrame"..i]
        if chatFrame then
            -- 钩子超链接事件
            chatFrame:SetScript("OnHyperlinkEnter", OnHyperlinkEnter)
            chatFrame:SetScript("OnHyperlinkLeave", OnHyperlinkLeave)
        end
    end
    
    chatLinkTooltipHooked = true
end

-- ========================================================================================================================
-- 第五部分：统一初始化函数
-- ========================================================================================================================
-- 初始化所有功能
local function InitializeAllFeatures()
    -- 初始化聊天输入框位置调整
    AdjustChatInputPosition()
    
    -- 初始化TAB切换功能
    InitializeTabSwitch()
    
    -- 初始化频道名缩写功能
    InitializeChannelNameAbbreviation()
    
    -- 初始化聊天链接鼠标提示功能
    InitializeChatLinkTooltip()
end

-- ========================================================================================================================
-- 第六部分：事件处理框架
-- ========================================================================================================================
-- 创建主事件处理器
local mainFrame = CreateFrame("Frame")

-- 当玩家进入游戏世界时初始化
mainFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
mainFrame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_ENTERING_WORLD" then
        -- 延迟初始化，确保游戏完全加载
        C_Timer.After(1, InitializeAllFeatures)
    end
end)

-- 插件加载时自动启用
local loadFrame = CreateFrame("Frame")
loadFrame:RegisterEvent("ADDON_LOADED")

loadFrame:SetScript("OnEvent", function(self, event, addonNameLoaded)
    if addonNameLoaded == addonName then
        -- 延迟一点时间确保游戏环境完全准备好
        C_Timer.After(0.5, InitializeAllFeatures)
    end
end)

-- 确保聊天窗口创建时也挂钩功能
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
    if not tabSwitchHooked then
        InitializeTabSwitch()
    end
    if not channelNameHooked then
        InitializeChannelNameAbbreviation()
    end
    if not chatLinkTooltipHooked then
        InitializeChatLinkTooltip()
    end
end)