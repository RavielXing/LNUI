-- ========================================================================================================================
-- 魔兽世界聊天增强
-- 功能：1. 调整聊天输入框位置 2. TAB键切换频道 3. 聊天链接鼠标提示 4. 聊天内容复制窗口（跨角色历史，战斗中不记录）
-- ========================================================================================================================

-- ========================================================================================================================
-- 第一部分：聊天复制模块 (ChatCopy) - 支持跨角色历史
-- ========================================================================================================================

local ChatCopy = {}

-- 配置常量
local COPY_FRAME_WIDTH = 760
local COPY_FRAME_HEIGHT = 460
local COPY_TEXT_PADDING = 20
local COPY_TEXT_FONT_SIZE_DELTA = 1
local COPY_TEXT_LINE_SPACING = 2
local MAX_COMBAT_LOG_VISIBLE = 200
local TITLE_BAR_HEIGHT = 24
local MAX_HISTORY_MESSAGES = 300          -- 最多保存多少条聊天记录

-- 窗口背景样式
local FRAME_BACKDROP = {
    bgFile = "Interface/Tooltips/UI-Tooltip-Background",
    edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
    edgeSize = 12,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
}

-- 本地化工具函数（若无本地化可直接返回key）
local function L(key, ...)
    local localeTable = {
        ["UI_COPY_TITLE"] = "|cff19CCF9聊天复制|r",
        ["UI_COPY_TITLE_HINT"] = "鼠标选择聊天内容后，按 |cff00ff00Ctrl+C|r 复制",
        ["UI_COPY_TOOLTIP_TITLE"] = "复制聊天内容",
        ["MSG_COPY_EMPTY"] = "没有可复制的聊天内容！",
        ["MSG_COPY_DISABLED"] = "当前无法使用复制功能！",   -- 新增提示
    }
    return string.format(localeTable[key] or key, ...)
end

-- 打印消息
local function PrintMessage(key, ...)
    local LNicon = "|TInterface/AddOns/!!!163UI!!!/Textures/UI2-logo-small.blp:20|t"  -- 老农图标
    print(LNicon .. "|cff19CCF9[老农整合包]:|r " .. L(key, ...))
end

-- 清理聊天消息的格式化标记（颜色/链接/图标等） - 使用 string.gsub 避免污点索引错误
local function StripChatMarkup(text)
    if type(text) ~= "string" then
        return ""
    end

    -- 创建无污点副本（连接空字符串）
    local output = "" .. text
    -- 使用全局函数 string.gsub 而非方法调用，防止索引污点字符串
    output = string.gsub(output, "||", "\001")
    output = string.gsub(output, "|[cC]%x%x%x%x%x%x%x%x", "")
    output = string.gsub(output, "|[rR]", "")
    output = string.gsub(output, "|[Hh].-|[Hh](.-)|[Hh]", "%1")
    output = string.gsub(output, "|[Tt].-|[Tt]", "")
    output = string.gsub(output, "|[Aa].-|[Aa]", "")
    output = string.gsub(output, "|.", "")
    output = string.gsub(output, "\001", "|")
    return output
end

-- 数值限制
local function Clamp(value, minValue, maxValue)
    return math.max(minValue, math.min(value, maxValue))
end

-- 获取当前选中的聊天框
local function GetSelectedChatFrame()
    if SELECTED_CHAT_FRAME then
        return SELECTED_CHAT_FRAME
    end
    return DEFAULT_CHAT_FRAME or _G.ChatFrame1
end

-- 计算编辑框目标高度
local function GetEditBoxTargetHeight(editBox, minHeight)
    local lineCount = editBox:GetNumLines()
    local _, fontHeight = editBox:GetFont()
    fontHeight = type(fontHeight) == "number" and fontHeight or 14

    local lineSpacing = type(editBox.GetSpacing) == "function" and (editBox:GetSpacing() or 0) or 0
    local byLines = lineCount * fontHeight + math.max(0, lineCount - 1) * lineSpacing + COPY_TEXT_PADDING
    return math.max(minHeight or 1, byLines)
end

-- 创建/获取复制窗口
function ChatCopy:EnsureCopyFrame()
    if self.copyFrame then
        return self.copyFrame
    end

    -- 主窗口
    local frame = CreateFrame("Frame", "ChatCopyFrame", UIParent, "BackdropTemplate")
    frame:SetSize(COPY_FRAME_WIDTH, COPY_FRAME_HEIGHT)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 20)
    frame:SetBackdrop(FRAME_BACKDROP)
    frame:SetBackdropColor(0, 0, 0, 0.84)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:Hide()

    -- 标题栏
    local titleBar = CreateFrame("Frame", nil, frame)
    titleBar:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -4)
    titleBar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -4)
    titleBar:SetHeight(TITLE_BAR_HEIGHT)
    titleBar.bg = titleBar:CreateTexture(nil, "BACKGROUND")
    titleBar.bg:SetAllPoints()
    titleBar.bg:SetColorTexture(1, 1, 1, 0.08)

    titleBar.divider = titleBar:CreateTexture(nil, "ARTWORK")
    titleBar.divider:SetPoint("BOTTOMLEFT", titleBar, "BOTTOMLEFT", 0, 0)
    titleBar.divider:SetPoint("BOTTOMRIGHT", titleBar, "BOTTOMRIGHT", 0, 0)
    titleBar.divider:SetHeight(1)
    titleBar.divider:SetColorTexture(1, 1, 1, 0.14)

    -- 标题栏拖动
    titleBar:EnableMouse(true)
    titleBar:RegisterForDrag("LeftButton")
    titleBar:SetScript("OnDragStart", function() frame:StartMoving() end)
    titleBar:SetScript("OnDragStop", function() frame:StopMovingOrSizing() end)

    -- 标题文本
    frame.title = titleBar:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.title:SetPoint("LEFT", titleBar, "LEFT", 10, 0)
    frame.title:SetJustifyH("LEFT")
    frame.title:SetText(string.format("%s - %s", L("UI_COPY_TITLE"), L("UI_COPY_TITLE_HINT")))

    -- 关闭按钮
    local closeButton = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    closeButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -3, -3)
    closeButton:SetScript("OnClick", function() frame:Hide() end)

    -- 滚动框
    local scrollFrame = CreateFrame("ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -(TITLE_BAR_HEIGHT + 16))
    scrollFrame:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -32, 16)
    scrollFrame:EnableMouseWheel(true)

    -- 编辑框（显示复制内容）
    local textWidth = COPY_FRAME_WIDTH - 16 - 32 - COPY_TEXT_PADDING
    local editBox = CreateFrame("EditBox", nil, scrollFrame)
    editBox:SetMultiLine(true)
    editBox:SetAutoFocus(false)
    editBox:SetFontObject(ChatFontNormal)
    local fontPath, fontSize, fontFlags = editBox:GetFont()
    if fontPath and fontSize then
        editBox:SetFont(fontPath, fontSize + COPY_TEXT_FONT_SIZE_DELTA, fontFlags)
    end
    if type(editBox.SetSpacing) == "function" then
        editBox:SetSpacing(COPY_TEXT_LINE_SPACING)
    end
    editBox:SetJustifyH("LEFT")
    editBox:SetJustifyV("TOP")
    editBox:SetMaxLetters(0)
    editBox:SetPoint("TOPLEFT", scrollFrame, "TOPLEFT", 0, 0)
    editBox:SetWidth(textWidth)
    editBox:SetHeight(1)
    editBox:SetTextInsets(4, 4, 4, 4)
    editBox:EnableKeyboard(true)
    editBox:EnableMouse(true)
    editBox:SetTextColor(1, 1, 1, 1)
    editBox:SetHighlightColor(1, 0.84, 0.15, 0.45)
    if type(editBox.SetCursorColor) == "function" then
        editBox:SetCursorColor(1, 0.84, 0.15, 0.95)
    end

    -- 禁止编辑（只读）
    editBox:SetScript("OnTextChanged", function(self, userInput)
        if not userInput or frame.isApplyingReadOnly then return end
        frame.isApplyingReadOnly = true
        self:SetText(frame.readOnlyText or "")
        frame.isApplyingReadOnly = false
    end)
    -- ESC关闭窗口
    editBox:SetScript("OnEscapePressed", function() frame:Hide() end)

    -- 滚动框鼠标滚轮
    scrollFrame:SetScript("OnMouseWheel", function(self, delta)
        local current = self:GetVerticalScroll()
        local step = 36
        local maxScroll = math.max(0, editBox:GetHeight() - self:GetHeight())
        local nextScroll = current - delta * step
        self:SetVerticalScroll(Clamp(nextScroll, 0, maxScroll))
    end)

    scrollFrame:SetScrollChild(editBox)

    -- 保存引用
    frame.titleBar = titleBar
    frame.scrollFrame = scrollFrame
    frame.editBox = editBox
    self.copyFrame = frame

    return frame
end

-- 显示复制内容窗口（修改后：延迟滚动并强制更新滚动子矩形）
function ChatCopy:ShowCopyText(text)
    local frame = self:EnsureCopyFrame()
    frame.readOnlyText = text or ""
    frame.isApplyingReadOnly = true
    frame.editBox:SetText(frame.readOnlyText)
    frame.isApplyingReadOnly = false

    -- 自适应高度
    local targetHeight = GetEditBoxTargetHeight(frame.editBox, frame.scrollFrame:GetHeight())
    frame.editBox:SetHeight(targetHeight)

    -- 重置光标位置
    frame.editBox:SetCursorPosition(0)

    -- 延迟一帧滚动到底部，确保布局完成并更新滚动子矩形
    C_Timer.After(0, function()
        if not frame:IsShown() then return end
        -- 强制更新滚动子矩形
        if frame.scrollFrame.UpdateScrollChildRect then
            frame.scrollFrame:UpdateScrollChildRect()
        end
        local maxScroll = math.max(0, frame.editBox:GetHeight() - frame.scrollFrame:GetHeight())
        frame.scrollFrame:SetVerticalScroll(maxScroll)
    end)

    frame:Show()
    frame:Raise()
end

-- ==================== 跨角色聊天历史存储 ====================

-- 历史消息列表引用（指向 ChannelBarHistoryDB.messages）
local historyMessages = nil

-- 判断是否处于限制区域（所有实例中均限制，仅主城和野外可用）
function ChatCopy:IsRestricted()
    -- 任何实例内均禁止（地下城、团队副本、战场、竞技场、大秘境、地下堡、追随者地下城等）
    local inInstance = IsInInstance()
    if inInstance then
        return true
    end
    -- 额外检查大秘境（尽管大秘境也属于实例，但保留以防万一）
    if C_ChallengeMode and C_ChallengeMode.IsChallengeModeActive and C_ChallengeMode.IsChallengeModeActive() then
        return true
    end
    -- 检查是否在场景战役中（追随者地下城通常作为场景战役）
    if C_Scenario and C_Scenario.IsInScenario and C_Scenario.IsInScenario() then
        return true
    end
    return false
end

-- 注册所有聊天事件
function ChatCopy:RegisterChatEvents()
    if self.eventFrame then return end

    local eventFrame = CreateFrame("Frame")
    local events = {
        "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_WHISPER", "CHAT_MSG_WHISPER_INFORM",
        "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER",
        "CHAT_MSG_RAID_WARNING", "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER",
        "CHAT_MSG_GUILD", "CHAT_MSG_OFFICER", "CHAT_MSG_CHANNEL", "CHAT_MSG_EMOTE",
        "CHAT_MSG_TEXT_EMOTE", "CHAT_MSG_SYSTEM", "CHAT_MSG_MONSTER_SAY", "CHAT_MSG_MONSTER_YELL",
        "CHAT_MSG_MONSTER_EMOTE", "CHAT_MSG_MONSTER_WHISPER",
        "CHAT_MSG_ACHIEVEMENT", "CHAT_MSG_GUILD_ACHIEVEMENT",
        "CHAT_MSG_BG_SYSTEM_NEUTRAL", "CHAT_MSG_BG_SYSTEM_ALLIANCE", "CHAT_MSG_BG_SYSTEM_HORDE",
        "CHAT_MSG_FILTERED",
    }
    for _, event in ipairs(events) do
        eventFrame:RegisterEvent(event)
    end
    eventFrame:SetScript("OnEvent", function(self, event, ...)
        ChatCopy:OnChatEvent(event, ...)
    end)

    self.eventFrame = eventFrame
end

-- 聊天事件处理：格式化并保存到历史（战斗中不记录，且只记录玩家聊天）
function ChatCopy:OnChatEvent(event, text, sender, language, channelName, channelNumber, ...)
    -- 新增：如果处于限制区域（大秘境全程 或 副本内且战斗中），不记录
    if self:IsRestricted() then
        return
    end
    -- 原有战斗中不记录
    if UnitAffectingCombat("player") then
        return
    end

    if not historyMessages then return end

    -- 仅记录玩家之间的聊天内容（白名单）
    local allowedEvents = {
        ["CHAT_MSG_SAY"] = true,
        ["CHAT_MSG_YELL"] = true,
        ["CHAT_MSG_WHISPER"] = true,
        ["CHAT_MSG_WHISPER_INFORM"] = true,
        ["CHAT_MSG_PARTY"] = true,
        ["CHAT_MSG_PARTY_LEADER"] = true,
        ["CHAT_MSG_RAID"] = true,
        ["CHAT_MSG_RAID_LEADER"] = true,
        ["CHAT_MSG_RAID_WARNING"] = true,
        ["CHAT_MSG_INSTANCE_CHAT"] = true,
        ["CHAT_MSG_INSTANCE_CHAT_LEADER"] = true,
        ["CHAT_MSG_GUILD"] = true,
        ["CHAT_MSG_OFFICER"] = true,
        ["CHAT_MSG_CHANNEL"] = true,
        ["CHAT_MSG_EMOTE"] = true,
        ["CHAT_MSG_TEXT_EMOTE"] = true,
    }
    if not allowedEvents[event] then
        return
    end

    local timestamp = date("%H:%M:%S")
    local prefix = ""
    local body = ""

    -- 根据事件类型构造格式
    if event == "CHAT_MSG_SAY" then
        prefix = "[说]"
        body = string.format("%s: %s", sender, text)
    elseif event == "CHAT_MSG_YELL" then
        prefix = "[喊]"
        body = string.format("%s: %s", sender, text)
    elseif event == "CHAT_MSG_WHISPER" then
        prefix = "[密]"
        body = string.format("%s: %s", sender, text)
    elseif event == "CHAT_MSG_WHISPER_INFORM" then
        prefix = "[密]"
        body = string.format("-> %s: %s", sender, text)
    elseif event == "CHAT_MSG_PARTY" or event == "CHAT_MSG_PARTY_LEADER" then
        prefix = "[队]"
        body = string.format("%s: %s", sender, text)
    elseif event == "CHAT_MSG_RAID" or event == "CHAT_MSG_RAID_LEADER" then
        prefix = "[团]"
        body = string.format("%s: %s", sender, text)
    elseif event == "CHAT_MSG_RAID_WARNING" then
        prefix = "[团警]"
        body = text
    elseif event == "CHAT_MSG_INSTANCE_CHAT" or event == "CHAT_MSG_INSTANCE_CHAT_LEADER" then
        prefix = "[副]"
        body = string.format("%s: %s", sender, text)
    elseif event == "CHAT_MSG_GUILD" then
        prefix = "[会]"
        body = string.format("%s: %s", sender, text)
    elseif event == "CHAT_MSG_OFFICER" then
        prefix = "[官]"
        body = string.format("%s: %s", sender, text)
    elseif event == "CHAT_MSG_CHANNEL" then
        local channelPrefix = channelName or ("频道" .. (channelNumber or "?"))
        prefix = string.format("[%s]", channelPrefix)
        body = string.format("%s: %s", sender, text)
    elseif event == "CHAT_MSG_EMOTE" then
        prefix = "[表情]"
        body = string.format("%s %s", sender, text)
    elseif event == "CHAT_MSG_TEXT_EMOTE" then
        prefix = "[文本表情]"
        body = string.format("%s %s", sender, text)
    elseif event == "CHAT_MSG_SYSTEM" then
        prefix = "[系统]"
        body = text
    elseif event:find("^CHAT_MSG_MONSTER") then
        prefix = "[怪物]"
        body = string.format("%s: %s", sender or "未知", text)
    elseif event == "CHAT_MSG_ACHIEVEMENT" or event == "CHAT_MSG_GUILD_ACHIEVEMENT" then
        prefix = "[成就]"
        body = text
    elseif event == "CHAT_MSG_BG_SYSTEM_NEUTRAL" or event == "CHAT_MSG_BG_SYSTEM_ALLIANCE" or event == "CHAT_MSG_BG_SYSTEM_HORDE" then
        prefix = "[战场]"
        body = text
    elseif event == "CHAT_MSG_FILTERED" then
        prefix = "[过滤]"
        body = text
    else
        prefix = "[聊天]"
        body = string.format("%s: %s", sender or "未知", text)
    end

    local line = string.format("[%s] %s %s", timestamp, prefix, body)
    line = StripChatMarkup(line)

    table.insert(historyMessages, line)
    if #historyMessages > MAX_HISTORY_MESSAGES then
        table.remove(historyMessages, 1)
    end

    -- 如果复制窗口已打开，自动更新内容并滚动到底部显示新消息
    if self.copyFrame and self.copyFrame:IsShown() then
        local frame = self.copyFrame
        C_Timer.After(0, function()
            if not frame:IsShown() then return end
            -- 更新只读文本为最新历史记录
            frame.readOnlyText = ChatCopy:BuildCopyText() or ""
            frame.isApplyingReadOnly = true
            frame.editBox:SetText(frame.readOnlyText)
            frame.isApplyingReadOnly = false
            -- 重新计算编辑框高度
            local targetHeight = GetEditBoxTargetHeight(frame.editBox, frame.scrollFrame:GetHeight())
            frame.editBox:SetHeight(targetHeight)
            -- 强制更新滚动子矩形
            if frame.scrollFrame.UpdateScrollChildRect then
                frame.scrollFrame:UpdateScrollChildRect()
            end
            -- 滚动到底部
            local maxScroll = math.max(0, frame.editBox:GetHeight() - frame.scrollFrame:GetHeight())
            frame.scrollFrame:SetVerticalScroll(maxScroll)
        end)
    end
end

-- 从历史记录构建要复制的文本
function ChatCopy:BuildCopyText()
    if not historyMessages or #historyMessages == 0 then
        return nil
    end
    return table.concat(historyMessages, "\n")
end

-- 从历史记录复制
function ChatCopy:CopyFromFrame(chatFrame, copyAll)
    -- 如果处于限制区域，禁止复制并提示
    if self:IsRestricted() then
        PrintMessage("MSG_COPY_DISABLED")
        return
    end
    local copyText = self:BuildCopyText()
    if not copyText then
        PrintMessage("MSG_COPY_EMPTY")
        return
    end
    self:ShowCopyText(copyText)
end

-- 初始化复制模块（需在ADDON_LOADED后调用）
function ChatCopy:Init()
    if self.initialized then return end

    -- 确保账号共享变量存在
    if not ChannelBarHistoryDB then
        ChannelBarHistoryDB = { messages = {} }
    elseif not ChannelBarHistoryDB.messages then
        ChannelBarHistoryDB.messages = {}
    end
    historyMessages = ChannelBarHistoryDB.messages

    -- 注册聊天事件
    self:RegisterChatEvents()
    -- 保留原有事件注册
    self:RegisterEvents()

    self.initialized = true
end

-- 原有的空事件注册
function ChatCopy:RegisterEvents()
    if self.eventFrame then return end

    local eventFrame = CreateFrame("Frame")
    eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
    eventFrame:SetScript("OnEvent", function() end)

    self.eventFrame = eventFrame
end

-- 暴露全局接口
_G.ChatCopy = ChatCopy

-- ========================================================================================================================
-- 第二部分：聊天输入框位置调整
-- ========================================================================================================================
local function AdjustChatInputPosition()
    -- 获取默认聊天输入框
    local chatInput = DEFAULT_CHAT_FRAME.editBox
    
    -- 保存原始尺寸
    local originalWidth = chatInput:GetWidth()
    local originalHeight = chatInput:GetHeight()
    
    -- 设置新位置 (这里设置为吸附聊天框底部居中，可根据需要修改坐标)
    chatInput:ClearAllPoints()
    chatInput:SetPoint("BOTTOM", ChatFrame1, "BOTTOM", 0, -55)
    
    -- 恢复原始尺寸
    chatInput:SetWidth(originalWidth)
    chatInput:SetHeight(originalHeight)
end

-- ========================================================================================================================
-- 第三部分：TAB频道切换功能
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
local addonName = "lnuichat"

-- 初始化所有功能
local function InitializeAllFeatures()
    -- 初始化聊天复制模块
    ChatCopy:Init()
    
    -- 初始化聊天输入框位置调整
    AdjustChatInputPosition()
    
    -- 初始化TAB切换功能
    InitializeTabSwitch()
    
    -- 初始化聊天链接鼠标提示功能
    InitializeChatLinkTooltip()
    
    -- 设置聊天输入框Alt+方向键模式
    ChatFrame1EditBox:SetAltArrowKeyMode(false)

    -- 初始化聊天表情模块
    LNUIChatEmote.Init()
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
    if not chatLinkTooltipHooked then
        InitializeChatLinkTooltip()
    end
end)

-- ========================================================================================================================
-- 第七部分：聊天表情模块
-- ========================================================================================================================

LNUIChatEmote = LNUIChatEmote or {}

-- 表情数据
local emotes = {
    --原版暴雪提供的8个图标
    {"{rt1}", [=[Interface\TargetingFrame\UI-RaidTargetingIcon_1]=]},
    {"{rt2}", [=[Interface\TargetingFrame\UI-RaidTargetingIcon_2]=]},
    {"{rt3}", [=[Interface\TargetingFrame\UI-RaidTargetingIcon_3]=]},
    {"{rt4}", [=[Interface\TargetingFrame\UI-RaidTargetingIcon_4]=]},
    {"{rt5}", [=[Interface\TargetingFrame\UI-RaidTargetingIcon_5]=]},
    {"{rt6}", [=[Interface\TargetingFrame\UI-RaidTargetingIcon_6]=]},
    {"{rt7}", [=[Interface\TargetingFrame\UI-RaidTargetingIcon_7]=]},
    {"{rt8}", [=[Interface\TargetingFrame\UI-RaidTargetingIcon_8]=]},
    --自定义表情
    {"{天使}", [=[Interface\Addons\ChannelBar\Media\Emotion\Angel]=]},
    {"{生气}", [=[Interface\Addons\ChannelBar\Media\Emotion\Angry]=]},
    {"{大笑}", [=[Interface\Addons\ChannelBar\Media\Emotion\Biglaugh]=]},
    {"{鼓掌}", [=[Interface\Addons\ChannelBar\Media\Emotion\Clap]=]},
    {"{酷}", [=[Interface\Addons\ChannelBar\Media\Emotion\Cool]=]},
    {"{哭}", [=[Interface\Addons\ChannelBar\Media\Emotion\Cry]=]},
    {"{可爱}", [=[Interface\Addons\ChannelBar\Media\Emotion\Cutie]=]},
    {"{鄙视}", [=[Interface\Addons\ChannelBar\Media\Emotion\Despise]=]},
    {"{美梦}", [=[Interface\Addons\ChannelBar\Media\Emotion\Dreamsmile]=]},
    {"{尴尬}", [=[Interface\Addons\ChannelBar\Media\Emotion\Embarrass]=]},
    {"{邪恶}", [=[Interface\Addons\ChannelBar\Media\Emotion\Evil]=]},
    {"{兴奋}", [=[Interface\Addons\ChannelBar\Media\Emotion\Excited]=]},
    {"{晕}", [=[Interface\Addons\ChannelBar\Media\Emotion\Faint]=]},
    {"{打架}", [=[Interface\Addons\ChannelBar\Media\Emotion\Fight]=]},
    {"{流感}", [=[Interface\Addons\ChannelBar\Media\Emotion\Flu]=]},
    {"{呆}", [=[Interface\Addons\ChannelBar\Media\Emotion\Freeze]=]},
    {"{皱眉}", [=[Interface\Addons\ChannelBar\Media\Emotion\Frown]=]},
    {"{致敬}", [=[Interface\Addons\ChannelBar\Media\Emotion\Greet]=]},
    {"{鬼脸}", [=[Interface\Addons\ChannelBar\Media\Emotion\Grimace]=]},
    {"{龇牙}", [=[Interface\Addons\ChannelBar\Media\Emotion\Growl]=]},
    {"{开心}", [=[Interface\Addons\ChannelBar\Media\Emotion\Happy]=]},
    {"{心}", [=[Interface\Addons\ChannelBar\Media\Emotion\Heart]=]},
    {"{恐惧}", [=[Interface\Addons\ChannelBar\Media\Emotion\Horror]=]},
    {"{生病}", [=[Interface\Addons\ChannelBar\Media\Emotion\Ill]=]},
    {"{无辜}", [=[Interface\Addons\ChannelBar\Media\Emotion\Innocent]=]},
    {"{功夫}", [=[Interface\Addons\ChannelBar\Media\Emotion\Kongfu]=]},
    {"{花痴}", [=[Interface\Addons\ChannelBar\Media\Emotion\Love]=]},
    {"{邮件}", [=[Interface\Addons\ChannelBar\Media\Emotion\Mail]=]},
    {"{化妆}", [=[Interface\Addons\ChannelBar\Media\Emotion\Makeup]=]},
    {"{沉思}", [=[Interface\Addons\ChannelBar\Media\Emotion\Meditate]=]},
    {"{可怜}", [=[Interface\Addons\ChannelBar\Media\Emotion\Miserable]=]},
    {"{好}", [=[Interface\Addons\ChannelBar\Media\Emotion\Okay]=]},
    {"{漂亮}", [=[Interface\Addons\ChannelBar\Media\Emotion\Pretty]=]},
    {"{吐}", [=[Interface\Addons\ChannelBar\Media\Emotion\Puke]=]},
    {"{握手}", [=[Interface\Addons\ChannelBar\Media\Emotion\Shake]=]},
    {"{喊}", [=[Interface\Addons\ChannelBar\Media\Emotion\Shout]=]},
    {"{闭嘴}", [=[Interface\Addons\ChannelBar\Media\Emotion\Shuuuu]=]},
    {"{害羞}", [=[Interface\Addons\ChannelBar\Media\Emotion\Shy]=]},
    {"{睡觉}", [=[Interface\Addons\ChannelBar\Media\Emotion\Sleep]=]},
    {"{微笑}", [=[Interface\Addons\ChannelBar\Media\Emotion\Smile]=]},
    {"{吃惊}", [=[Interface\Addons\ChannelBar\Media\Emotion\Suprise]=]},
    {"{失败}", [=[Interface\Addons\ChannelBar\Media\Emotion\Surrender]=]},
    {"{流汗}", [=[Interface\Addons\ChannelBar\Media\Emotion\Sweat]=]},
    {"{流泪}", [=[Interface\Addons\ChannelBar\Media\Emotion\Tear]=]},
    {"{悲剧}", [=[Interface\Addons\ChannelBar\Media\Emotion\Tears]=]},
    {"{想}", [=[Interface\Addons\ChannelBar\Media\Emotion\Think]=]},
    {"{偷笑}", [=[Interface\Addons\ChannelBar\Media\Emotion\Titter]=]},
    {"{猥琐}", [=[Interface\Addons\ChannelBar\Media\Emotion\Ugly]=]},
    {"{胜利}", [=[Interface\Addons\ChannelBar\Media\Emotion\Victory]=]},
    {"{雷锋}", [=[Interface\Addons\ChannelBar\Media\Emotion\Volunteer]=]},
    {"{委屈}", [=[Interface\Addons\ChannelBar\Media\Emotion\Wronged]=]},
    {"{老农}", [=[Interface\Addons\ChannelBar\Media\Emotion\laonong]=]}
}

-- 局部变量
local EmoteTableFrame = nil
local fmtstring = nil
local customEmoteStartIndex = 9

-- 过滤器函数
local function ChatEmoteFilter(self, event, msg, ...)
    -- 默认启用，如果需要配置开关，可以检查全局变量
    for i = customEmoteStartIndex, #emotes do
        if msg:find(emotes[i][1]) then
            msg = msg:gsub(emotes[i][1], string.format(fmtstring, emotes[i][2]), 1)
        end
    end
    return false, msg, ...
end

-- 表情图标点击事件
local function EmoteIconMouseUp(frame, button)
    if button == "LeftButton" then
        local chatFrame = GetCVar("chatStyle") == "im" and SELECTED_CHAT_FRAME or DEFAULT_CHAT_FRAME
        local eb = chatFrame and chatFrame.editBox
        if eb then
            eb:Insert(frame.text)
            eb:Show()
            eb:SetFocus()
        end
    end
    LNUIChatEmote.Toggle() -- 点击后关闭表情面板
end

function LNUIChatEmote.Init()
    if EmoteTableFrame then return end -- 避免重复创建

    -- 设置默认配置（可以从全局变量读取，这里硬编码）
    local iconSize = 20 -- 聊天中显示的图标大小
    local listIconSize = 20 -- 表情选择列表中图标的大小
    local offsetX = 290
    local offsetY = 55

    -- 获取聊天框字体大小，用于确定图标大小，如果没有则用默认
    local chatFrame = DEFAULT_CHAT_FRAME
    local _, fontSize = chatFrame:GetFont()
    iconSize = math.max(floor(fontSize or 14), iconSize)

    fmtstring = string.format("\124T%%s:%d\124t", iconSize)

    -- 创建表情选择框架
    EmoteTableFrame = CreateFrame("Frame", "LNUIChatEmoteFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    EmoteTableFrame:SetMovable(true)
    EmoteTableFrame:RegisterForDrag("LeftButton")
    EmoteTableFrame:SetScript("OnDragStart", EmoteTableFrame.StartMoving)
    EmoteTableFrame:SetScript("OnDragStop", EmoteTableFrame.StopMovingOrSizing)
    EmoteTableFrame:EnableMouse(true)
    EmoteTableFrame:SetWidth((listIconSize + 6) * 12 + 10)
    EmoteTableFrame:SetHeight((listIconSize + 6) * 5 + 10)
    EmoteTableFrame:SetPoint("BOTTOM", ChatFrame1EditBox, "BOTTOM", offsetX, offsetY)
    EmoteTableFrame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        tileSize = 16,
        edgeSize = 16,
        insets = {left = 3, right = 3, top = 3, bottom = 3}
    })
    EmoteTableFrame:SetBackdropColor(0.05, 0.05, 0.05, 0.8)
    EmoteTableFrame:SetBackdropBorderColor(0.3, 0.3, 0.3)
    EmoteTableFrame:SetFrameStrata("DIALOG")
    EmoteTableFrame:Hide()

    -- 创建表情图标按钮
    local row, col = 1, 1
    for i = 1, #emotes do
        local text = emotes[i][1]
        local texture = emotes[i][2]
        local icon = CreateFrame("Frame", nil, EmoteTableFrame)
        icon:SetWidth(listIconSize + 6)
        icon:SetHeight(listIconSize + 6)
        icon.text = text
        icon.texture = icon:CreateTexture(nil, "ARTWORK")
        icon.texture:SetTexture(texture)
        icon.texture:SetAllPoints(icon)
        icon:Show()
        icon:SetPoint("TOPLEFT",
            5 + (col - 1) * (listIconSize + 6),
            -5 - (row - 1) * (listIconSize + 6)
        )
        icon:SetScript("OnMouseUp", EmoteIconMouseUp)
        icon:EnableMouse(true)
        col = col + 1
        if col > 12 then
            row = row + 1
            col = 1
        end
    end

    -- 注册消息过滤器
    ChatFrame_AddMessageEventFilter("CHAT_MSG_CHANNEL", ChatEmoteFilter)
    ChatFrame_AddMessageEventFilter("CHAT_MSG_SAY", ChatEmoteFilter)
    ChatFrame_AddMessageEventFilter("CHAT_MSG_YELL", ChatEmoteFilter)
    ChatFrame_AddMessageEventFilter("CHAT_MSG_RAID", ChatEmoteFilter)
    ChatFrame_AddMessageEventFilter("CHAT_MSG_RAID_LEADER", ChatEmoteFilter)
    ChatFrame_AddMessageEventFilter("CHAT_MSG_PARTY", ChatEmoteFilter)
    ChatFrame_AddMessageEventFilter("CHAT_MSG_PARTY_LEADER", ChatEmoteFilter)
    ChatFrame_AddMessageEventFilter("CHAT_MSG_GUILD", ChatEmoteFilter)
    ChatFrame_AddMessageEventFilter("CHAT_MSG_AFK", ChatEmoteFilter)
    ChatFrame_AddMessageEventFilter("CHAT_MSG_DND", ChatEmoteFilter)
    ChatFrame_AddMessageEventFilter("CHAT_MSG_INSTANCE_CHAT", ChatEmoteFilter)
    ChatFrame_AddMessageEventFilter("CHAT_MSG_INSTANCE_CHAT_LEADER", ChatEmoteFilter)
    ChatFrame_AddMessageEventFilter("CHAT_MSG_WHISPER", ChatEmoteFilter)
    ChatFrame_AddMessageEventFilter("CHAT_MSG_WHISPER_INFORM", ChatEmoteFilter)
    ChatFrame_AddMessageEventFilter("CHAT_MSG_BN_WHISPER", ChatEmoteFilter)
    ChatFrame_AddMessageEventFilter("CHAT_MSG_BN_WHISPER_INFORM", ChatEmoteFilter)
    ChatFrame_AddMessageEventFilter("CHAT_MSG_COMMUNITIES_CHANNEL", ChatEmoteFilter)
end

function LNUIChatEmote.Toggle()
    if EmoteTableFrame then
        if EmoteTableFrame:IsShown() then
            EmoteTableFrame:Hide()
        else
            EmoteTableFrame:Show()
        end
    else
        -- 如果未初始化，先初始化再显示
        LNUIChatEmote.Init()
        EmoteTableFrame:Show()
    end
end