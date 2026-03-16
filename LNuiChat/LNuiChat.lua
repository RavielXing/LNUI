-- ========================================================================================================================
-- 功能：1. 调整聊天输入框位置 2. TAB键切换频道 3. 聊天链接鼠标提示 4. 聊天内容复制窗口（跨角色历史，战斗中不记录）
-- ========================================================================================================================

-- 局部化常用全局函数/变量
local string_gsub, table_insert, table_concat, date, type, tostring, print, pcall, ipairs, pairs, select, math, strsub, time, difftime =
      string.gsub, table.insert, table.concat, date, type, tostring, print, pcall, ipairs, pairs, select, math, string.sub, time, difftime
local GetChannelName = GetChannelName
local UnitAffectingCombat = UnitAffectingCombat
local IsInInstance = IsInInstance
local IsInGroup = IsInGroup
local IsInRaid = IsInRaid
local IsInGuild = IsInGuild
local GetCVar = GetCVar
local ChatFrame_AddMessageEventFilter = ChatFrame_AddMessageEventFilter
local ChatEdit_UpdateHeader = ChatEdit_UpdateHeader
local ChatFrame_OpenChat = ChatFrame_OpenChat
local DEFAULT_CHAT_FRAME = DEFAULT_CHAT_FRAME
local SELECTED_CHAT_FRAME = SELECTED_CHAT_FRAME
local C_Timer = C_Timer
local C_ChallengeMode = C_ChallengeMode
local C_Scenario = C_Scenario
local C_PartyInfo = C_PartyInfo
local C_ChatInfo = C_ChatInfo
local GetTime = GetTime
local NUM_CHAT_WINDOWS = NUM_CHAT_WINDOWS or 10

-- ========================================================================================================================
-- 第一部分：聊天复制模块 (ChatCopy) - 支持跨角色历史，带时间戳
-- 12.0 限制：副本/大秘境/场景战役中禁用聊天读取功能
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
local MAX_HISTORY_MESSAGES = 300

local FRAME_BACKDROP = {
    bgFile = "Interface/Tooltips/UI-Tooltip-Background",
    edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
    edgeSize = 12,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
}

-- 本地化工具函数
local function L(key, ...)
    local localeTable = {
        ["UI_COPY_TITLE"] = "|cff19CCF9聊天复制|r",
        ["UI_COPY_TITLE_HINT"] = "鼠标选择聊天内容后，按 |cff00ff00Ctrl+C|r 复制",
        ["UI_COPY_TOOLTIP_TITLE"] = "复制聊天内容",
        ["MSG_COPY_EMPTY"] = "没有可复制的聊天内容！",
        ["MSG_COPY_DISABLED"] = "当前无法使用复制功能！",
        ["MSG_COPY_RESTRICTED"] = "副本/大秘境中无法使用复制功能！",
        ["MSG_HISTORY_RESTORED"] = "已恢复 %d 条近期聊天记录！",
    }
    return string.format(localeTable[key] or key, ...)
end

local function PrintMessage(key, ...)
    local LNicon = "|TInterface/AddOns/LNuiChat/Media/Emotion/laonong:20|t"
    print(LNicon .. "|cff19CCF9[老农聊天条]:|r " .. L(key, ...))
end

-- 清理聊天消息的格式化标记（避免污点索引）
local function StripChatMarkup(text)
    if type(text) ~= "string" then
        return ""
    end

    local success, output = pcall(function()
        local result = "" .. text
        result = string_gsub(result, "||", "\001")
        result = string_gsub(result, "|[cC]%x%x%x%x%x%x%x%x", "")
        result = string_gsub(result, "|[rR]", "")
        result = string_gsub(result, "|[Hh].-|[Hh](.-)|[Hh]", "%1")
        result = string_gsub(result, "|[Tt].-|[Tt]", "")
        result = string_gsub(result, "|[Aa].-|[Aa]", "")
        result = string_gsub(result, "|.", "")
        result = string_gsub(result, "\001", "|")
        return result
    end)
    
    if not success then
        return ""
    end
    return output
end

local function Clamp(value, minValue, maxValue)
    return math.max(minValue, math.min(value, maxValue))
end

local function GetSelectedChatFrame()
    return SELECTED_CHAT_FRAME or DEFAULT_CHAT_FRAME or _G.ChatFrame1
end

local function GetEditBoxTargetHeight(editBox, minHeight)
    local lineCount = editBox:GetNumLines()
    local _, fontHeight = editBox:GetFont()
    fontHeight = type(fontHeight) == "number" and fontHeight or 14
    local lineSpacing = (type(editBox.GetSpacing) == "function" and (editBox:GetSpacing() or 0)) or 0
    local byLines = lineCount * fontHeight + math.max(0, lineCount - 1) * lineSpacing + COPY_TEXT_PADDING
    return math.max(minHeight or 1, byLines)
end

-- 12.0 新增：严格的环境限制检查
function ChatCopy:IsRestricted()
    -- 基础实例检查
    if IsInInstance() then
        return true
    end
    
    -- 大秘境检查（12.0 重点限制区域）
    if C_ChallengeMode and C_ChallengeMode.IsChallengeModeActive and C_ChallengeMode.IsChallengeModeActive() then
        return true
    end
    
    -- 场景战役检查
    if C_Scenario and C_Scenario.IsInScenario and C_Scenario.IsInScenario() then
        return true
    end
    
    -- 战场或竞技场检查
    local inInstance, instanceType = IsInInstance()
    if inInstance and (instanceType == "pvp" or instanceType == "arena") then
        return true
    end
    
    return false
end

function ChatCopy:EnsureCopyFrame()
    if self.copyFrame then
        return self.copyFrame
    end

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
    titleBar:EnableMouse(true)
    titleBar:RegisterForDrag("LeftButton")
    titleBar:SetScript("OnDragStart", function() frame:StartMoving() end)
    titleBar:SetScript("OnDragStop", function() frame:StopMovingOrSizing() end)

    frame.title = titleBar:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.title:SetPoint("LEFT", titleBar, "LEFT", 10, 0)
    frame.title:SetJustifyH("LEFT")
    frame.title:SetText(string.format("%s - %s", L("UI_COPY_TITLE"), L("UI_COPY_TITLE_HINT")))

    local closeButton = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    closeButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -3, -3)
    closeButton:SetScript("OnClick", function() frame:Hide() end)

    local scrollFrame = CreateFrame("ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", frame, "TOPLEFT", 16, -(TITLE_BAR_HEIGHT + 16))
    scrollFrame:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -32, 16)
    scrollFrame:EnableMouseWheel(true)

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

    editBox:SetScript("OnTextChanged", function(self, userInput)
        if not userInput or frame.isApplyingReadOnly then return end
        frame.isApplyingReadOnly = true
        self:SetText(frame.readOnlyText or "")
        frame.isApplyingReadOnly = false
    end)
    editBox:SetScript("OnEscapePressed", function() frame:Hide() end)

    scrollFrame:SetScript("OnMouseWheel", function(self, delta)
        local current = self:GetVerticalScroll()
        local step = 36
        local maxScroll = math.max(0, editBox:GetHeight() - self:GetHeight())
        local nextScroll = current - delta * step
        self:SetVerticalScroll(Clamp(nextScroll, 0, maxScroll))
    end)

    scrollFrame:SetScript("OnEnter", function()
        -- 12.0 安全提示：在限制环境中显示警告
        if ChatCopy:IsRestricted() then
            GameTooltip:SetOwner(scrollFrame, "ANCHOR_CURSOR")
            GameTooltip:AddLine(L("MSG_COPY_RESTRICTED"), 1, 0, 0)
            GameTooltip:Show()
        end
    end)
    
    scrollFrame:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    scrollFrame:SetScrollChild(editBox)

    frame.titleBar = titleBar
    frame.scrollFrame = scrollFrame
    frame.editBox = editBox
    self.copyFrame = frame

    return frame
end

function ChatCopy:ShowCopyText(text)
    local frame = self:EnsureCopyFrame()
    frame.readOnlyText = text or ""
    frame.isApplyingReadOnly = true
    frame.editBox:SetText(frame.readOnlyText)
    frame.isApplyingReadOnly = false

    local targetHeight = GetEditBoxTargetHeight(frame.editBox, frame.scrollFrame:GetHeight())
    frame.editBox:SetHeight(targetHeight)
    frame.editBox:SetCursorPosition(0)

    C_Timer.After(0, function()
        if not frame:IsShown() then return end
        if frame.scrollFrame.UpdateScrollChildRect then
            frame.scrollFrame:UpdateScrollChildRect()
        end
        local maxScroll = math.max(0, frame.editBox:GetHeight() - frame.scrollFrame:GetHeight())
        frame.scrollFrame:SetVerticalScroll(maxScroll)
    end)

    frame:Show()
    frame:Raise()
end

-- ==================== 跨角色聊天历史存储（带时间戳） ====================
local historyMessages = nil

-- 检查消息是否在10分钟内
local function IsMessageRecent(msgData)
    if not msgData or not msgData.timestamp then return false end
    local now = time()
    return difftime(now, msgData.timestamp) <= HISTORY_TIME_LIMIT
end

-- 格式化消息用于显示（增强容错性）
local function FormatMessageForDisplay(msgData)
    if not msgData then return nil end

    -- 防御性编程：确保是表且包含必要字段
    if type(msgData) ~= "table" then
        return nil
    end
    
    if not msgData.timestamp or not msgData.text then
        return nil
    end
    
    if type(msgData.timestamp) ~= "number" or type(msgData.text) ~= "string" then
        return nil
    end

    local timeStr = date("%H:%M:%S", msgData.timestamp)
    return string.format("[%s] %s", timeStr, msgData.text)
end

function ChatCopy:RegisterChatEvents()
    if self.eventFrame then return end

    local eventFrame = CreateFrame("Frame")
    local events = {
        "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_WHISPER", "CHAT_MSG_WHISPER_INFORM",
        "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER",
        "CHAT_MSG_RAID_WARNING", "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER",
        "CHAT_MSG_GUILD", "CHAT_MSG_OFFICER", "CHAT_MSG_CHANNEL", "CHAT_MSG_EMOTE",
        "CHAT_MSG_TEXT_EMOTE",
    }
    
    for _, event in ipairs(events) do
        eventFrame:RegisterEvent(event)
    end
    
    eventFrame:SetScript("OnEvent", function(self, event, ...)
        ChatCopy:OnChatEvent(event, ...)
    end)
    self.eventFrame = eventFrame
end

-- 事件处理表
local eventHandlers = {
    CHAT_MSG_SAY                 = {prefix = "[说]", format = "%s: %s"},
    CHAT_MSG_YELL                = {prefix = "[喊]", format = "%s: %s"},
    CHAT_MSG_WHISPER             = {prefix = "[密]", format = "%s: %s"},
    CHAT_MSG_WHISPER_INFORM      = {prefix = "[密]", format = "-> %s: %s"},
    CHAT_MSG_PARTY               = {prefix = "[队]", format = "%s: %s"},
    CHAT_MSG_PARTY_LEADER        = {prefix = "[队]", format = "%s: %s"},
    CHAT_MSG_RAID                = {prefix = "[团]", format = "%s: %s"},
    CHAT_MSG_RAID_LEADER         = {prefix = "[团]", format = "%s: %s"},
    CHAT_MSG_RAID_WARNING        = {prefix = "[团警]", format = "%s"},
    CHAT_MSG_INSTANCE_CHAT       = {prefix = "[副]", format = "%s: %s"},
    CHAT_MSG_INSTANCE_CHAT_LEADER= {prefix = "[副]", format = "%s: %s"},
    CHAT_MSG_GUILD               = {prefix = "[会]", format = "%s: %s"},
    CHAT_MSG_OFFICER             = {prefix = "[官]", format = "%s: %s"},
    CHAT_MSG_EMOTE               = {prefix = "[表情]", format = "%s %s"},
    CHAT_MSG_TEXT_EMOTE          = {prefix = "[文本表情]", format = "%s %s"},
}

-- 使用安全的字符串处理
function ChatCopy:OnChatEvent(event, text, sender, language, channelName, channelNumber, ...)
    -- 严格的环境限制检查
    if self:IsRestricted() then
        return
    end
    
    -- 战斗状态检查
    if UnitAffectingCombat("player") then
        return
    end
    
    if not historyMessages then return end

    local success, result = pcall(function()
        local timestamp = time()
        local handler = eventHandlers[event]
        local prefix, body

        if event == "CHAT_MSG_CHANNEL" then
            local channelPrefix = channelName or ("频道" .. (channelNumber or "?"))
            prefix = "[" .. channelPrefix .. "]"
            body = string.format("%s: %s", tostring(sender or ""), tostring(text or ""))
        elseif handler then
            prefix = handler.prefix
            body = string.format(handler.format, tostring(sender or ""), tostring(text or ""))
        else
            return nil
        end

        local line = string.format("%s %s", prefix, body)
        line = StripChatMarkup(line)
        
        -- 返回带时间戳的数据结构
        return {
            timestamp = timestamp,
            text = line,
            rawText = text,  -- 保存原始文本用于可能的恢复显示
        }
    end)
    
    if not success or not result then
        return
    end
    
    table_insert(historyMessages, result)
    
    -- 限制历史大小
    if #historyMessages > MAX_HISTORY_MESSAGES then
        table.remove(historyMessages, 1)
    end

    -- 若窗口已打开，实时更新
    if self.copyFrame and self.copyFrame:IsShown() then
        self:UpdateCopyFrameContent()
    end
end

function ChatCopy:UpdateCopyFrameContent()
    local frame = self.copyFrame
    if not frame then return end
    
    C_Timer.After(0, function()
        if not frame:IsShown() then return end

        if self:IsRestricted() then
            frame:Hide()
            PrintMessage("MSG_COPY_RESTRICTED")
            return
        end
        
        frame.readOnlyText = self:BuildCopyText() or ""
        frame.isApplyingReadOnly = true
        frame.editBox:SetText(frame.readOnlyText)
        frame.isApplyingReadOnly = false
        
        local targetHeight = GetEditBoxTargetHeight(frame.editBox, frame.scrollFrame:GetHeight())
        frame.editBox:SetHeight(targetHeight)
        
        if frame.scrollFrame.UpdateScrollChildRect then
            frame.scrollFrame:UpdateScrollChildRect()
        end
        
        local maxScroll = math.max(0, frame.editBox:GetHeight() - frame.scrollFrame:GetHeight())
        frame.scrollFrame:SetVerticalScroll(maxScroll)
    end)
end

function ChatCopy:BuildCopyText()
    if not historyMessages or #historyMessages == 0 then
        return nil
    end
    
    local lines = {}
    for _, msgData in ipairs(historyMessages) do
        local formatted = FormatMessageForDisplay(msgData)
        if formatted then
            table_insert(lines, formatted)
        end
    end
    
    return table_concat(lines, "\n")
end

function ChatCopy:CopyFromFrame(chatFrame, copyAll)
    if self:IsRestricted() then
        PrintMessage("MSG_COPY_RESTRICTED")
        return
    end
    
    local copyText = self:BuildCopyText()
    if not copyText then
        PrintMessage("MSG_COPY_EMPTY")
        return
    end
    
    self:ShowCopyText(copyText)
end

function ChatCopy:Init()
    if self.initialized then return end

    if not _G.LNuiChatDB then
        _G.LNuiChatDB = {}
    end
    if not _G.LNuiChatDB.history then
        _G.LNuiChatDB.history = {}
    end
    if _G.LNuiChatDB.hasMoved == nil then
        _G.LNuiChatDB.hasMoved = false
    end
    
    historyMessages = _G.LNuiChatDB.history

    if historyMessages then
        for i = #historyMessages, 1, -1 do
            local msg = historyMessages[i]
            -- 如果不是表，或者缺少必要字段，或者字段类型不对，则删除
            if type(msg) ~= "table" 
               or not msg.timestamp 
               or not msg.text 
               or type(msg.timestamp) ~= "number"
               or type(msg.text) ~= "string" then
                table.remove(historyMessages, i)
            end
        end
    end
    -- ===== 清洗结束 =====

    self:RegisterChatEvents()
    self.initialized = true
    -- 注意：移除了 RestoreRecentHistory 的调用
end
_G.ChatCopy = ChatCopy

-- ========================================================================================================================
-- 第二部分：聊天输入框位置调整
-- ========================================================================================================================

-- 全局函数：更新聊天输入框位置
function _G.LNuiChat_UpdateInputPosition()
    local chatInput = DEFAULT_CHAT_FRAME.editBox
    if not chatInput then return end
    
    local hasMoved = false
    if _G.LNuiChatDB and _G.LNuiChatDB.hasMoved then
        hasMoved = true
    end
    
    -- 获取聊天框的宽度，用于自适应调整
    local chatFrameWidth = _G.ChatFrame1 and _G.ChatFrame1:GetWidth() or 0
    
    chatInput:ClearAllPoints()
    
    local offsetY = hasMoved and -35 or -55
    chatInput:SetPoint("BOTTOM", _G.ChatFrame1, "BOTTOM", -5, offsetY)
    
    -- 根据聊天框宽度调整输入框宽度（留一些边距）
    if chatFrameWidth > 100 then
        -- 设置宽度为聊天框宽度减去边距，确保美观
        local targetWidth = chatFrameWidth - 0
        chatInput:SetWidth(targetWidth)
    end
    
    -- 保持原始高度
    local originalHeight = chatInput:GetHeight()
    chatInput:SetHeight(originalHeight)
end

-- 保持旧函数名兼容
local function AdjustChatInputPosition()
    _G.LNuiChat_UpdateInputPosition()
end

-- ========================================================================================================================
-- 第三部分：TAB频道切换功能
-- ========================================================================================================================
local tabSwitchHooked = false

-- 修正：统一 use 函数签名
local cycles = {
    {
        chatType = "SAY",
        use = function(cycleEntry, editbox) 
            return true 
        end
    },
    --大喊
    {
        chatType = "YELL",
        use = function(cycleEntry, editbox)
            return true
        end
    },
    --小队
    {
        chatType = "PARTY",
        use = function(cycleEntry, editbox)
            return IsInGroup()
        end
    },
    --团队
    {
        chatType = "RAID",
        use = function(cycleEntry, editbox)
            return IsInRaid()
        end
    },
    --战场/竞技场
    {
        chatType = "INSTANCE_CHAT",
        use = function(cycleEntry, editbox)
            local inInstance, instanceType = IsInInstance()
            return inInstance and instanceType == "pvp"
        end
    },
    --公会
    {
        chatType = "GUILD",
        use = function(cycleEntry, editbox)
            return IsInGuild()
        end
    },
    --密语（悄悄话）
    {
        chatType = "WHISPER",
        use = function(cycleEntry, editbox)
            -- 检查是否已有密语目标
            local tellTarget = editbox:GetAttribute("tellTarget")
            if tellTarget and tellTarget ~= "" then
                return true
            end
            -- 尝试使用上次密语的目标
            if ChatEdit_GetLastTellTarget then
                local lastTarget = ChatEdit_GetLastTellTarget()
                if lastTarget and lastTarget ~= "" then
                    editbox:SetAttribute("tellTarget", lastTarget)
                    return true
                end
            end
            return false
        end
    },
    --战网密语（BN）
    {
        chatType = "BN_WHISPER",
        use = function(cycleEntry, editbox)
            local tellTarget = editbox:GetAttribute("tellTarget")
            if tellTarget and tellTarget ~= "" then
                return true
            end
            if ChatEdit_GetLastBNTellTarget then
                local lastTarget = ChatEdit_GetLastBNTellTarget()
                if lastTarget and lastTarget ~= "" then
                    editbox:SetAttribute("tellTarget", lastTarget)
                    return true
                end
            end
            return false
        end
    },
    --频道（大脚世界频道）
    {
        chatType = "CHANNEL",
        use = function(cycleEntry, editbox)
            local currChatType = editbox:GetAttribute("chatType")
            local currNum
            if currChatType ~= "CHANNEL" then
                currNum = IsShiftKeyDown() and 21 or 0
            else
                currNum = editbox:GetAttribute("channelTarget")
            end
            local h, r, step = currNum + 1, 20, 1
            if IsShiftKeyDown() then
                h, r, step = currNum - 1, 1, -1
            end
            for i = h, r, step do
                local channelNum, channelName = GetChannelName(i)
                if channelNum and channelNum > 0 and channelName and channelName:find("大脚世界频道") then
                    editbox:SetAttribute("channelTarget", i)
                    return true
                end
            end
            return false
        end
    },
    { 
        chatType = "SAY",            
        use = function(cycleEntry, editbox) 
            return true 
        end 
    },  -- 循环回起始
}

local function TabSwitchFunction(self)
    local text = tostring(self:GetText() or "")
    if strsub(text, 1, 1) == "/" then return end

    local currChatType = self:GetAttribute("chatType")
    
    -- 查找当前chatType在cycles中的位置
    for i, curr in ipairs(cycles) do
        if curr.chatType == currChatType then
            -- 从下一个位置开始搜索，CHANNEL特殊处理保持索引
            local startIndex = (currChatType == "CHANNEL") and i or (i + 1)
            
            -- 向后查找
            for j = startIndex, #cycles do
                -- 修正参数传递：cycles[j] 作为第一个参数，editbox作为第二个参数
                if cycles[j].use(cycles[j], self) then
                    self:SetAttribute("chatType", cycles[j].chatType)
                    ChatEdit_UpdateHeader(self)
                    return
                end
            end
            
            -- 循环到开头继续查找
            for j = 1, i do
                if cycles[j].use(cycles[j], self) then
                    self:SetAttribute("chatType", cycles[j].chatType)
                    ChatEdit_UpdateHeader(self)
                    return
                end
            end
        end
    end
end

local function InitializeTabSwitch()
    if tabSwitchHooked then return end

    if type(ChatEdit_CustomTabPressed) == "function" or ChatEdit_CustomTabPressed == nil then
        ChatEdit_CustomTabPressed = TabSwitchFunction
        tabSwitchHooked = true
    end
end

-- ========================================================================================================================
-- 第四部分：聊天链接鼠标提示功能
-- ========================================================================================================================
local chatLinkTooltipHooked = false

local function OnHyperlinkEnter(frame, link, button)
    if not link or type(link) ~= "string" then return end
    
    GameTooltip:SetOwner(frame, "ANCHOR_CURSOR")

    local success = pcall(function()
        if link:find("^item:") or link:find("^spell:") or link:find("^enchant:") or
           link:find("^glyph:") or link:find("^instancelock:") or link:find("^trade:") or
           link:find("^unit:") or link:find("^achievement:") then
            GameTooltip:SetHyperlink(link)
        end
    end)
    
    if success then
        GameTooltip:Show()
    else
        GameTooltip:Hide()
    end
end

local function OnHyperlinkLeave()
    GameTooltip:Hide()
end

local function InitializeChatLinkTooltip()
    if chatLinkTooltipHooked then return end
    
    for i = 1, NUM_CHAT_WINDOWS do
        local chatFrame = _G["ChatFrame"..i]
        if chatFrame then
            pcall(function()
                chatFrame:SetScript("OnHyperlinkEnter", OnHyperlinkEnter)
                chatFrame:SetScript("OnHyperlinkLeave", OnHyperlinkLeave)
            end)
        end
    end
    chatLinkTooltipHooked = true
end

-- ========================================================================================================================
-- 第五部分：聊天表情模块
-- ========================================================================================================================
_G.LNuiChatEmote = _G.LNuiChatEmote or {}

local emotes = {
    {"{rt1}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_1"},
    {"{rt2}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_2"},
    {"{rt3}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_3"},
    {"{rt4}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_4"},
    {"{rt5}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_5"},
    {"{rt6}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_6"},
    {"{rt7}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_7"},
    {"{rt8}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_8"},
    {"{天使}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Angel"},
    {"{生气}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Angry"},
    {"{大笑}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Biglaugh"},
    {"{鼓掌}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Clap"},
    {"{酷}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Cool"},
    {"{哭}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Cry"},
    {"{可爱}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Cutie"},
    {"{鄙视}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Despise"},
    {"{美梦}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Dreamsmile"},
    {"{尴尬}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Embarrass"},
    {"{邪恶}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Evil"},
    {"{兴奋}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Excited"},
    {"{晕}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Faint"},
    {"{打架}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Fight"},
    {"{流感}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Flu"},
    {"{呆}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Freeze"},
    {"{皱眉}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Frown"},
    {"{致敬}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Greet"},
    {"{鬼脸}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Grimace"},
    {"{龇牙}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Growl"},
    {"{开心}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Happy"},
    {"{心}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Heart"},
    {"{恐惧}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Horror"},
    {"{生病}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Ill"},
    {"{无辜}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Innocent"},
    {"{功夫}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Kongfu"},
    {"{花痴}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Love"},
    {"{邮件}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Mail"},
    {"{化妆}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Makeup"},
    {"{沉思}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Meditate"},
    {"{可怜}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Miserable"},
    {"{好}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Okay"},
    {"{漂亮}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Pretty"},
    {"{吐}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Puke"},
    {"{握手}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Shake"},
    {"{喊}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Shout"},
    {"{闭嘴}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Shuuuu"},
    {"{害羞}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Shy"},
    {"{睡觉}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Sleep"},
    {"{微笑}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Smile"},
    {"{吃惊}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Suprise"},
    {"{失败}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Surrender"},
    {"{流汗}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Sweat"},
    {"{流泪}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Tear"},
    {"{悲剧}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Tears"},
    {"{想}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Think"},
    {"{偷笑}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Titter"},
    {"{猥琐}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Ugly"},
    {"{胜利}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Victory"},
    {"{雷锋}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Volunteer"},
    {"{委屈}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Wronged"},
    {"{老农}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\laonong"},
}

local EmoteTableFrame = nil
local fmtstring = nil
local customEmoteStartIndex = 1
local emotePatterns = {}

-- 构建替换表
local function BuildEmotePatterns(iconSize)
    local patterns = {}
    for i = customEmoteStartIndex, #emotes do
        patterns[emotes[i][1]] = string.format("\124T%s:%d\124t", emotes[i][2], iconSize)
    end
    return patterns
end

local function ChatEmoteFilter(self, event, msg, ...)
    if not fmtstring or not msg then return false, msg, ... end

    local success, result = pcall(function()
        return string_gsub(msg, "({[^}]+})", function(match)
            return emotePatterns[match] or match
        end)
    end)
    
    if success then
        return false, result, ...
    else
        return false, msg, ...
    end
end

local function EmoteIconMouseUp(frame, button)
    if button == "LeftButton" then
        local chatStyle = GetCVar("chatStyle")
        local chatFrame = chatStyle == "im" and SELECTED_CHAT_FRAME or DEFAULT_CHAT_FRAME
        local eb = chatFrame and chatFrame.editBox
        if eb then
            eb:Insert(frame.text)
            eb:Show()
            eb:SetFocus()
        end
    end
    _G.LNuiChatEmote.Toggle()
end

function _G.LNuiChatEmote.Init()
    if EmoteTableFrame then return end

    local iconSize = 20
    local listIconSize = 20
    local offsetX = 290
    local offsetY = 55

    local chatFrame = DEFAULT_CHAT_FRAME
    local _, fontSize = chatFrame:GetFont()
    iconSize = math.max(math.floor(fontSize or 14), iconSize)
    fmtstring = string.format("\124T%%s:%d\124t", iconSize)
    emotePatterns = BuildEmotePatterns(iconSize)

    EmoteTableFrame = CreateFrame("Frame", "LNuiChatEmoteFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    EmoteTableFrame:SetMovable(true)
    EmoteTableFrame:RegisterForDrag("LeftButton")
    EmoteTableFrame:SetScript("OnDragStart", EmoteTableFrame.StartMoving)
    EmoteTableFrame:SetScript("OnDragStop", EmoteTableFrame.StopMovingOrSizing)
    EmoteTableFrame:EnableMouse(true)
    EmoteTableFrame:SetWidth((listIconSize + 6) * 12 + 10)
    EmoteTableFrame:SetHeight((listIconSize + 6) * 5 + 10)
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

    local filterEvents = {
        "CHAT_MSG_CHANNEL", "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER",
        "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_GUILD", "CHAT_MSG_AFK", "CHAT_MSG_DND",
        "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER", "CHAT_MSG_WHISPER", "CHAT_MSG_WHISPER_INFORM",
        "CHAT_MSG_BN_WHISPER", "CHAT_MSG_BN_WHISPER_INFORM", "CHAT_MSG_COMMUNITIES_CHANNEL",
    }
    
    for _, event in ipairs(filterEvents) do
        pcall(function()
            ChatFrame_AddMessageEventFilter(event, ChatEmoteFilter)
        end)
    end
end

function _G.LNuiChatEmote.Toggle()
    if not EmoteTableFrame then
        _G.LNuiChatEmote.Init()
    end

    -- 动态调整锚点：优先依附于频道条（_G.LNuiChat）上方，否则回退到输入框下方
    EmoteTableFrame:ClearAllPoints()

    local channelBar = _G.LNuiChat or _G.ChannelBar
    if channelBar then
        EmoteTableFrame:SetPoint("BOTTOM", channelBar, "TOP", 250, 5)
    else
        local editBox = _G.ChatFrame1EditBox or (DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.editBox)
        if editBox then
            EmoteTableFrame:SetPoint("BOTTOM", editBox, "BOTTOM", 290, 55)
        else
            EmoteTableFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        end
    end

    if EmoteTableFrame:IsShown() then
        EmoteTableFrame:Hide()
    else
        EmoteTableFrame:Show()
    end
end

-- ========================================================================================================================
-- 第六部分：密语粘性设置
-- 默认取消粘性，但可以通过设置界面开启
-- ========================================================================================================================
local function InitializeWhisperSticky()
    -- 等待数据库初始化
    C_Timer.After(0.1, function()
        if not _G.LNuiChatDB then
            _G.LNuiChatDB = {}
        end
        
        -- 默认值为 false（取消粘性），除非用户明确启用
        local enabled = _G.LNuiChatDB.whisperStickyEnabled
        
        if enabled then
            ChatTypeInfo["WHISPER"].sticky = 1
            ChatTypeInfo["BN_WHISPER"].sticky = 1
        else
            -- 默认取消粘性
            ChatTypeInfo["WHISPER"].sticky = 0
            ChatTypeInfo["BN_WHISPER"].sticky = 0
        end
    end)
end

-- ========================================================================================================================
-- 第七部分：统一初始化
-- ========================================================================================================================
local addonName = "LNuiChat"

local function InitializeAllFeatures()
    -- 12.0 安全检查：如果在限制环境中，延迟某些功能的初始化
    local inInstance = IsInInstance()
    
    ChatCopy:Init()
    AdjustChatInputPosition()
    InitializeTabSwitch()
    InitializeChatLinkTooltip()
    
    -- 安全地设置 Alt 箭头键模式
    if _G.ChatFrame1EditBox then
        _G.ChatFrame1EditBox:SetAltArrowKeyMode(false)
    end
    
    _G.LNuiChatEmote.Init()
    
    -- 初始化密语粘性设置
    InitializeWhisperSticky()
end

local mainFrame = CreateFrame("Frame")
mainFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
mainFrame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_ENTERING_WORLD" then
        C_Timer.After(2, InitializeAllFeatures)
    end
end)

-- 确保ADDON_LOADED也能触发（备用）
local loadFrame = CreateFrame("Frame")
loadFrame:RegisterEvent("ADDON_LOADED")
loadFrame:SetScript("OnEvent", function(self, event, addonNameLoaded)
    if addonNameLoaded == addonName then
        C_Timer.After(1, InitializeAllFeatures)
    end
end)

-- 保持原有功能挂钩
local chatFrameHook = CreateFrame("Frame")
chatFrameHook:RegisterEvent("CHAT_MSG_CHANNEL")
chatFrameHook:RegisterEvent("CHAT_MSG_SAY")
chatFrameHook:RegisterEvent("CHAT_MSG_YELL")
chatFrameHook:RegisterEvent("CHAT_MSG_GUILD")
chatFrameHook:RegisterEvent("CHAT_MSG_PARTY")
chatFrameHook:RegisterEvent("CHAT_MSG_RAID")
chatFrameHook:SetScript("OnEvent", function()
    if not tabSwitchHooked then 
        pcall(InitializeTabSwitch) 
    end
    if not chatLinkTooltipHooked then 
        pcall(InitializeChatLinkTooltip) 
    end
end)