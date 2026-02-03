local addonName = "ChannelBar"
local ChannelBar = CreateFrame("Frame", addonName, UIParent)

-- 配置模块
local Config = {
    COLOR_SCHEME = "DEFAULT",         -- 颜色方案：彩色"COLORFUL"  或 默认 "DEFAULT"
    BTN_SIZE = 26,                                     -- 按钮大小
    BTN_GAP = -1,                                      -- 按钮间距
	FONT_SIZE_SMALL = 14,                      -- 频道按钮字体大小
	FONT_SIZE_NORMAL = 14,                  -- RL按钮字体大小
    WORLD_CHANNEL = "大脚世界频道", -- 世界频道名称
	autoJoinWorldChannel = true,             -- 登录后是否自动加入大脚世界频道： 是 true 或 否 false
	AUTO_JOIN_DELAY = 5,                        -- 登录后自动加入延迟

    INIT_POSITION = {
        point = "BOTTOMLEFT",
        relativePoint = "BOTTOMLEFT",
        x = 30,
        y = 30
    },
    
    FONT_SMALL = "GameFontNormalSmall",
    FONT_NORMAL = "GameFontNormal",
    DEFAULT_FONT = "GameFontNormal",
    
    FALLBACK_FONTS = {
        "Fonts\\FRIZQT__.TTF",
        "Fonts\\ARIALN.TTF",
        "Fonts\\MORPHEUS.TTF",
        "Fonts\\FRIZQT__CYR.TTF"
    }
}

-- 全局数据库变量
ChannelBarDB = ChannelBarDB or {
    position = {
        point = "BOTTOMLEFT",
        relativePoint = "BOTTOMLEFT",
        x = 30,
        y = 30
    }
}
Config.INIT_POSITION = ChannelBarDB.position or Config.INIT_POSITION

-- 颜色方案模块
local ColorSchemes = {
    COLORFUL = {
        ["说"] = {1.00, 1.00, 1.00},
        ["喊"] = {1.00, 0.25, 0.25},
        ["队"] = {0.67, 0.67, 1.00},
        ["团"] = {1.00, 0.50, 0.00},
        ["副"] = {1.00, 1.00, 0.00},
        ["会"] = {0.25, 1.00, 0.25},
        ["世"] = {1.00, 0.75, 0.75},
        ["交"] = {0.75, 0.75, 0.00},
        ["就"] = {0.15, 0.70, 0.00},
        ["倒"] = {0.80, 0.30, 0.00},
        ["骰"] = {1.00, 1.00, 1.00},
        ["R"] = {0.00, 0.80, 1.00},
    },
    
    DEFAULT = {
        ["说"] = {1.00, 0.82, 0.00},
        ["喊"] = {1.00, 0.82, 0.00},
        ["队"] = {1.00, 0.82, 0.00},
        ["团"] = {1.00, 0.82, 0.00},
        ["副"] = {1.00, 0.82, 0.00},
        ["会"] = {1.00, 0.82, 0.00},
        ["世"] = {1.00, 0.82, 0.00},
        ["交"] = {1.00, 0.82, 0.00},
        ["就"] = {1.00, 0.82, 0.00},
        ["倒"] = {1.00, 0.82, 0.00},
        ["骰"] = {1.00, 0.82, 0.00},
        ["R"] = {1.00, 0.82, 0.00},
    }
}

-- 按钮定义模块
local ButtonDefinitions = {
    {text = "说", cmd = "/s ", type = "basic"},
    {text = "喊", cmd = "/y ", type = "basic"},
    {text = "队", cmd = "/p ", type = "basic"},
    {text = "团", cmd = "/ra ", type = "basic"},
    {text = "副", cmd = "/i ", type = "basic"},
    {text = "会", cmd = "/g ", type = "basic"},
    
    {text = "世", cmd = "/1 ", type = "custom", channelType = "world"},
    {text = "交", cmd = "/2 ", type = "basic", channelType = "trade"},
    
    {text = "就", func = function() 
        if DoReadyCheck then DoReadyCheck() end 
    end, type = "function"},
    
    {text = "倒", func = function() 
        if C_PartyInfo and C_PartyInfo.DoCountdown then 
            C_PartyInfo.DoCountdown(5, nil) 
        end 
    end, type = "function"},
    
    {text = "骰", func = function() 
        if RandomRoll then RandomRoll(1, 100) end 
    end, type = "function"},
    
    {text = "R", func = ReloadUI, type = "function"}
}

local TabOrder = {"说", "喊", "队", "团", "副", "会", "世", "交"}

-- 工具函数模块
local Utils = {}

function Utils.SafeCall(func, ...)
    if type(func) == "function" then
        return xpcall(func, function(err)
            print("|cFFFF0000ChannelBar错误:|r", tostring(err))
            print(debugstack())
        end, ...)
    end
end

function Utils.PrintColored(hexColor, message)
    print(string.format("|cff%s%s|r", hexColor, message))
end

function Utils.GetCurrentColorScheme()
    return Config.COLOR_SCHEME == "COLORFUL" and ColorSchemes.COLORFUL or ColorSchemes.DEFAULT
end

function Utils.GetValidFontPath()
    return Config.DEFAULT_FONT
end

-- 拖拽管理器
local GetCursorPosition = GetCursorPosition
local UIParent = UIParent
local GetScreenWidth, GetScreenHeight = GetScreenWidth, GetScreenHeight
local math_max, math_min = math.max, math.min

local DragManager = {
    dragging = false,
    frame = nil,
    startX = 0,
    startY = 0,
    frameX = 0,
    frameY = 0,
    updateFrame = nil
}

local function CreateUpdateFrame()
    local frame = CreateFrame("Frame")
    frame:Hide()
    
    frame:SetScript("OnUpdate", function(_, elapsed)
        if not DragManager.dragging or not DragManager.frame then
            frame:Hide()
            return
        end
        
        local cursorX, cursorY = GetCursorPosition()
        local uiScale = UIParent:GetEffectiveScale()
        
        local deltaX = (cursorX - DragManager.startX) / uiScale
        local deltaY = (cursorY - DragManager.startY) / uiScale
        
        local frame = DragManager.frame
        frame:ClearAllPoints()
        frame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", 
                      DragManager.frameX + deltaX, 
                      DragManager.frameY + deltaY)
    end)
    
    return frame
end

function DragManager:GetUpdateFrame()
    if not self.updateFrame then
        self.updateFrame = CreateUpdateFrame()
    end
    return self.updateFrame
end

function DragManager:StartDrag(frame)
    if self.dragging or not frame then return false end
    
    self.dragging = true
    self.frame = frame
    self.startX, self.startY = GetCursorPosition()
    
    local _, _, _, x, y = frame:GetPoint(1)
    self.frameX = x or 0
    self.frameY = y or 0
    
    self:GetUpdateFrame():Show()
    
    frame:SetMovable(true)
    frame:SetUserPlaced(false)
    
    return true
end

function DragManager:StopDrag()
    if not self.dragging then return end
    
    if self.updateFrame then
        self.updateFrame:Hide()
    end
    
    C_Timer.After(0, function()
        if PositionManager and PositionManager.SaveCurrentPosition then
            PositionManager:SaveCurrentPosition()
        end
    end)
    
    self.dragging = false
    self.frame = nil
end

_G.ChannelBarDragManager = DragManager

-- 频道管理器模块
local ChannelManager = {
    lookupTables = {},
    currentChannel = nil,
    initialized = false
}

function ChannelManager:Initialize()
    self.lookupTables = {
        channelIndex = {},
        config = {},
        cmdToChannel = {},
        channelName = {
            -- ["交"] = "交易",
            -- ["说"] = "说",
            -- ["喊"] = "喊",
            -- ["队"] = "队伍",
            -- ["团"] = "团队",
            -- ["副"] = "副本",
            -- ["会"] = "公会",
            -- ["世"] = "世界",
        }
    }
    
    for i, channel in ipairs(TabOrder) do
        self.lookupTables.channelIndex[channel] = i
    end
    
    for _, cfg in ipairs(ButtonDefinitions) do
        self.lookupTables.config[cfg.text] = cfg
        if cfg.cmd then
            local cmdPrefix = cfg.cmd:gsub("%s+$", "")
            self.lookupTables.cmdToChannel[cmdPrefix] = cfg.text
        end
    end
    
    self.initialized = true
end

function ChannelManager:IsInChannel(channelType)
    local channelName
    if channelType == "world" then
        channelName = Config.WORLD_CHANNEL
    elseif channelType == "trade" then
        channelName = "交易"
    else
        return false
    end
    
    local num, name = GetChannelName(channelName)
    return num and num > 0 and name ~= nil
end

function ChannelManager:GetChannelNum(channelType)
    local channelName
    if channelType == "world" then
        channelName = Config.WORLD_CHANNEL
    elseif channelType == "trade" then
        channelName = "交易"
    else
        return nil
    end
    
    local channelNum, channelNameResult = GetChannelName(channelName)
    if channelNum and channelNum > 0 and channelNameResult then
        return channelNum
    end
    return nil
end

function ChannelManager:GetCurrentChannel()
    local chatFrame = SELECTED_DOCK_FRAME or DEFAULT_CHAT_FRAME
    if chatFrame and chatFrame.editBox then
        local text = chatFrame.editBox:GetText() or ""
        
        for cmdPrefix, channel in pairs(self.lookupTables.cmdToChannel) do
            if text:sub(1, #cmdPrefix) == cmdPrefix then
                return channel
            end
        end
        
        local channelNum = text:match("^/(%d+)%s*")
        if channelNum then
            if channelNum == "1" then
                return "世"
            elseif channelNum == "2" then
                return "交"
            end
        end
    end
    
    return TabOrder[1]
end

function ChannelManager:SwitchToChannel(channelCmd)
    local chatFrame = SELECTED_DOCK_FRAME or DEFAULT_CHAT_FRAME
    if chatFrame then
        ChatFrame_OpenChat(channelCmd, chatFrame)
        return true
    end
    return false
end

-- 频道处理模块
local ChannelHandler = {}

function ChannelHandler:HandleChannelClick(buttonConfig, mouseButton)
    local channelType = buttonConfig.channelType
    
    if mouseButton == "LeftButton" then
        self:HandleLeftClick(buttonConfig, channelType)
    elseif mouseButton == "RightButton" then
        self:HandleRightClick(buttonConfig, channelType)
    end
end

function ChannelHandler:HandleLeftClick(buttonConfig, channelType)
    if channelType == "world" then
        if ChannelManager:IsInChannel("world") then
            local channelNum = ChannelManager:GetChannelNum("world")
            if channelNum then
                ChannelManager:SwitchToChannel("/" .. channelNum .. " ")
            else
                Utils.PrintColored("ffd700", "无法获取世界频道编号")
            end
        else
            Utils.PrintColored("ffd700", "你不在大脚世界频道，右键点击以加入")
        end
        
    elseif channelType == "trade" then
        ChannelManager:SwitchToChannel("/2 ")
    end
end

function ChannelHandler:HandleRightClick(buttonConfig, channelType)
    if channelType == "world" then
        if ChannelManager:IsInChannel("world") then
            LeaveChannelByName(Config.WORLD_CHANNEL)
            Utils.PrintColored("d20000", "已离开大脚世界频道")
        else
            JoinPermanentChannel(Config.WORLD_CHANNEL, nil, 1, 1)
            Utils.PrintColored("00d200", "已加入大脚世界频道")
        end
    end
end

-- Tab键管理器模块
local TabManager = {
    hookedEditBoxes = {},
    originalTabHandlers = {},
    isHooking = false
}

function TabManager:GetNextValidChannel(startIndex, direction)
    local index = startIndex
    local attempts = 0
    local maxAttempts = #TabOrder * 2
    
    while attempts < maxAttempts do
        attempts = attempts + 1
        
        if direction == "next" then
            index = index + 1
            if index > #TabOrder then
                index = 1
            end
        else
            index = index - 1
            if index < 1 then
                index = #TabOrder
            end
        end
        
        local channel = TabOrder[index]
        
        if channel == "世" and not ChannelManager:IsInChannel("world") then
            Utils.PrintColored("ffd700", "你不在大脚世界频道，右键点击以加入")
        elseif channel == "交" and not ChannelManager:IsInChannel("trade") then
        else
            return channel, index
        end
    end
    
    return TabOrder[1], 1
end

function TabManager:SwitchToNextChannel()
    local currentIndex = ChannelManager.lookupTables.channelIndex[ChannelManager.currentChannel] or 1
    local nextChannel, nextIndex = self:GetNextValidChannel(currentIndex, "next")
    ChannelManager.currentChannel = nextChannel
    
    local cfg = ChannelManager.lookupTables.config[nextChannel]
    if cfg and cfg.cmd then
        self:SwitchToChannelWithType(cfg)
    end
end

function TabManager:SwitchToPrevChannel()
    local currentIndex = ChannelManager.lookupTables.channelIndex[ChannelManager.currentChannel] or 1
    local prevChannel, prevIndex = self:GetNextValidChannel(currentIndex, "prev")
    ChannelManager.currentChannel = prevChannel
    
    local cfg = ChannelManager.lookupTables.config[prevChannel]
    if cfg and cfg.cmd then
        self:SwitchToChannelWithType(cfg)
    end
end

function TabManager:SwitchToChannelWithType(cfg)
    if cfg.channelType == "world" and ChannelManager:IsInChannel("world") then
        local channelNum = ChannelManager:GetChannelNum("world")
        if channelNum then
            ChannelManager:SwitchToChannel("/" .. channelNum .. " ")
        else
            Utils.PrintColored("ff0000", "无法切换到世界频道")
        end
    elseif cfg.channelType == "trade" then
        ChannelManager:SwitchToChannel("/2 ")
    else
        ChannelManager:SwitchToChannel(cfg.cmd)
    end
end

function TabManager:OnTabPressed(editBox)
    if not editBox or editBox:GetObjectType() ~= "EditBox" then
        return false
    end
    
    local isChatEditBox = false
    for i = 1, NUM_CHAT_WINDOWS do
        if editBox:GetName() == ("ChatFrame" .. i .. "EditBox") then
            isChatEditBox = true
            break
        end
    end
    
    if not isChatEditBox and editBox ~= DEFAULT_CHAT_FRAME.editBox then
        return false
    end
    
    if IsShiftKeyDown() then
        self:SwitchToPrevChannel()
    else
        self:SwitchToNextChannel()
    end
    
    return true
end

function TabManager:SafeHookTabKey(editBox)
    if not editBox or self.hookedEditBoxes[editBox] or editBox:GetObjectType() ~= "EditBox" then
        return
    end
    
    self.originalTabHandlers[editBox] = editBox:GetScript("OnTabPressed")
    
    editBox:SetScript("OnTabPressed", function(self, ...)
        local handled = TabManager:OnTabPressed(self)
        if handled then
            return true
        end
        
        local originalHandler = TabManager.originalTabHandlers[editBox]
        if originalHandler then
            return originalHandler(self, ...)
        end
        
        return false
    end)
    
    self.hookedEditBoxes[editBox] = true
end

function TabManager:RestoreOriginalHandlers()
    for editBox, handler in pairs(self.originalTabHandlers) do
        if editBox and editBox:GetObjectType() == "EditBox" then
            editBox:SetScript("OnTabPressed", handler)
        end
    end
    self.originalTabHandlers = {}
end

function TabManager:HookAllChatEditBoxes()
    if self.isHooking then
        return
    end
    
    self.isHooking = true
    
    for i = 1, NUM_CHAT_WINDOWS do
        local editBox = _G["ChatFrame" .. i .. "EditBox"]
        if editBox and not self.hookedEditBoxes[editBox] then
            self:SafeHookTabKey(editBox)
        end
    end
    
    if ChatFrame1EditBox and not self.hookedEditBoxes[ChatFrame1EditBox] then
        self:SafeHookTabKey(ChatFrame1EditBox)
    end
    
    if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.editBox and not self.hookedEditBoxes[DEFAULT_CHAT_FRAME.editBox] then
        self:SafeHookTabKey(DEFAULT_CHAT_FRAME.editBox)
    end
    
    self.isHooking = false
end

function TabManager:HookChatFramesWhenReady(retryCount)
    retryCount = retryCount or 0
    local MAX_RETRIES = 10
    
    if ChatFrame1EditBox then
        self:HookAllChatEditBoxes()
    elseif retryCount < MAX_RETRIES then
        C_Timer.After(0.5, function() 
            self:HookChatFramesWhenReady(retryCount + 1) 
        end)
    else
        print("|cFFFF0000ChannelBar: 无法找到聊天框|r")
    end
end

function TabManager:Cleanup()
    local savedChannel = nil
    if ChannelManager and ChannelManager.currentChannel then
        savedChannel = ChannelManager.currentChannel
    end
    
    self:RestoreOriginalHandlers()
    
    self.hookedEditBoxes = {}
    self.originalTabHandlers = {}
    self.isHooking = false
    
    if savedChannel and ChannelManager then
        ChannelManager.currentChannel = savedChannel
    end
    
    -- print("|cFF00FF00ChannelBar: 已安全清理Tab键钩子|r")
end

function TabManager:RestoreOriginalHandlers()
    for editBox, handler in pairs(self.originalTabHandlers) do
        if editBox and editBox:GetObjectType() == "EditBox" and editBox.SetScript then
            local success = pcall(function()
                editBox:SetScript("OnTabPressed", handler)
            end)
            if not success then
                pcall(function()
                    editBox:SetScript("OnTabPressed", nil)
                end)
            end
        end
    end
    self.originalTabHandlers = {} 
end

function TabManager:RestoreOriginalHandlers()
    for editBox, handler in pairs(self.originalTabHandlers) do
        if editBox and editBox:GetObjectType() == "EditBox" then
            editBox:SetScript("OnTabPressed", handler)
        end
    end
end

-- UI管理器模块
local UIManager = {
    buttons = {}
}

function UIManager:CreateButton(parent, buttonConfig, prevButton)
    local btn = CreateFrame("Button", nil, parent, "UIMenuButtonStretchTemplate")
    btn:SetSize(Config.BTN_SIZE, Config.BTN_SIZE)
    btn:SetText(buttonConfig.text)
    
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    
    self:SetupButtonFont(btn, buttonConfig)
    self:SetupButtonTextures(btn)
    self:SetupButtonEvents(btn, buttonConfig)
    
    if prevButton then
        btn:SetPoint("LEFT", prevButton, "RIGHT", Config.BTN_GAP, 0)
    else
        btn:SetPoint("LEFT")
    end
    
    table.insert(self.buttons, btn)
    return btn
end

function UIManager:SetupButtonFont(button, config)
    local fontObject = (config.text == "R") and Config.FONT_NORMAL or Config.FONT_SMALL
    button:SetNormalFontObject(fontObject)
    button:SetHighlightFontObject(fontObject)
    button:SetDisabledFontObject(fontObject)
    
    local textObj = button:GetFontString()
    if textObj then
        textObj:ClearAllPoints()
        textObj:SetPoint("CENTER")
        
        local fontSize = (config.text == "R") and Config.FONT_SIZE_NORMAL or Config.FONT_SIZE_SMALL
        textObj:SetFont(Utils.GetValidFontPath(), fontSize)
        
        local colorScheme = Utils.GetCurrentColorScheme()
        if colorScheme[config.text] then
            textObj:SetTextColor(unpack(colorScheme[config.text]))
        end
    end
end

function UIManager:SetupButtonTextures(button)
    if button.Left and button.Middle and button.Right then
        button.Left:SetSize(8, Config.BTN_SIZE)
        button.Right:SetSize(8, Config.BTN_SIZE)
    end
end

function UIManager:SetupButtonEvents(button, config)
    button:SetScript("OnClick", function(self, mouseButton)
        if mouseButton == "LeftButton" and IsControlKeyDown() then
            return
        end
        
        if config.type == "custom" then
            ChannelHandler:HandleChannelClick(config, mouseButton)
            ChannelManager.currentChannel = config.text
        elseif mouseButton == "LeftButton" then
            if config.cmd then
                if ChannelManager:SwitchToChannel(config.cmd) then
                    ChannelManager.currentChannel = config.text
                end
            elseif config.func then
                Utils.SafeCall(config.func)
            end
        end
    end)
    
    button:SetScript("OnMouseDown", function(self, mouseButton)
        if mouseButton == "LeftButton" and IsControlKeyDown() then
            DragManager:StartDrag(ChannelBar)
        end
    end)
    
    button:SetScript("OnMouseUp", function(self, mouseButton)
        if mouseButton == "LeftButton" then
            DragManager:StopDrag()
        end
    end)
end

function UIManager:InitializeButtons(parent)
    local prevButton = nil
    for _, buttonConfig in ipairs(ButtonDefinitions) do
        prevButton = self:CreateButton(parent, buttonConfig, prevButton)
    end
end

function UIManager:SetupFrameSize(parent)
    local totalWidth = Config.BTN_SIZE * #ButtonDefinitions + Config.BTN_GAP * (#ButtonDefinitions - 1)
    parent:SetSize(totalWidth, Config.BTN_SIZE)
end

function UIManager:SetupMainFrameDragEvents(frame)
    frame:SetScript("OnMouseDown", function(self, button)
        if button == "LeftButton" and IsControlKeyDown() then
            DragManager:StartDrag(self)
        end
    end)
    
    frame:SetScript("OnMouseUp", function(self, button)
        if button == "LeftButton" then
            DragManager:StopDrag()
        end
    end)
end

-- 位置管理器模块
local PositionManager = {}

function PositionManager:SaveCurrentPosition()
    local point, relativeTo, relativePoint, x, y = ChannelBar:GetPoint()
    
    if relativeTo and relativeTo ~= UIParent then
        local frameScale = ChannelBar:GetEffectiveScale()
        local uiScale = UIParent:GetEffectiveScale()
        
        local relativeScale = 1
        local centerX, centerY = nil, nil
        
        if relativeTo.GetEffectiveScale then
            local success, scale = pcall(function() return relativeTo:GetEffectiveScale() end)
            if success then
                relativeScale = scale
            end
        end
        
        if relativeTo.GetCenter then
            local success, cx, cy = pcall(function() return relativeTo:GetCenter() end)
            if success then
                centerX, centerY = cx, cy
            end
        end
        
        x = x * frameScale / uiScale
        y = y * frameScale / uiScale
        
        if centerX and centerY then
            x = x + centerX * relativeScale / uiScale
            y = y + centerY * relativeScale / uiScale
        end
        
        relativeTo = UIParent
        relativePoint = "BOTTOMLEFT"
    end
    
    ChannelBarDB.position = {
        point = point or "BOTTOMLEFT",
        relativePoint = relativePoint or "BOTTOMLEFT",
        x = tonumber(x) or 30,
        y = tonumber(y) or 30,
        relativeTo = "UIParent"
    }
    
    Config.INIT_POSITION = ChannelBarDB.position
end

function PositionManager:ApplySavedPosition()
    if not ChannelBarDB.position then
        return false
    end
    
    ChannelBar:ClearAllPoints()
    
    local pos = ChannelBarDB.position
    local relativeTo = pos.relativeTo == "UIParent" and UIParent or nil
    
    ChannelBar:SetPoint(
        pos.point, 
        relativeTo or UIParent, 
        pos.relativePoint, 
        pos.x, 
        pos.y
    )
    
    return true
end

-- 自动加入模块
local AutoJoin = {}

function AutoJoin:AutoJoinWorldChannel()
    if not Config.autoJoinWorldChannel then
        return
    end
    
    if not ChannelManager:IsInChannel("world") then
        JoinPermanentChannel(Config.WORLD_CHANNEL, nil, 1, 1)
        -- Utils.PrintColored("00d200", "已自动加入大脚世界频道")
    end
end

function AutoJoin:DelayedAutoJoin()
    C_Timer.After(Config.AUTO_JOIN_DELAY, function()
        self:AutoJoinWorldChannel()
    end)
end

-- 配置验证模块
local ConfigValidator = {}

function ConfigValidator:ValidatePosition(position)
    if not position or type(position) ~= "table" then
        return {
            point = "BOTTOMLEFT",
            relativePoint = "BOTTOMLEFT",
            x = 30,
            y = 30
        }
    end
    
    if not position.point or not position.relativePoint then
        return {
            point = "BOTTOMLEFT",
            relativePoint = "BOTTOMLEFT",
            x = 30,
            y = 30
        }
    end
    
    position.x = position.x or 30
    position.y = position.y or 30
    
    local screenWidth, screenHeight = GetScreenWidth(), GetScreenHeight()
    local totalWidth = Config.BTN_SIZE * #ButtonDefinitions + Config.BTN_GAP * (#ButtonDefinitions - 1)
    
    position.x = math.max(0, math.min(position.x, screenWidth - totalWidth))
    position.y = math.max(0, math.min(position.y, screenHeight - Config.BTN_SIZE))
    
    return position
end

-- 配置管理器
local ConfigManager = {}

function ConfigManager:SaveAllConfig()
    ChannelBarDB.colorScheme = Config.COLOR_SCHEME
    ChannelBarDB.autoJoinWorldChannel = Config.autoJoinWorldChannel
    ChannelBarDB.btnSize = Config.BTN_SIZE
    ChannelBarDB.btnGap = Config.BTN_GAP
end

-- 事件处理器模块
local EventHandler = {
    chatEvents = {
        ["CHAT_MSG_SAY"] = "说",
        ["CHAT_MSG_YELL"] = "喊",
        ["CHAT_MSG_PARTY"] = "队",
        ["CHAT_MSG_RAID"] = "团",
        ["CHAT_MSG_INSTANCE_CHAT"] = "副",
        ["CHAT_MSG_GUILD"] = "会",
        ["CHAT_MSG_CHANNEL"] = function(channelName, channelNumber)
            -- if channelName == Config.WORLD_CHANNEL then
                -- return "世"
            -- elseif channelNumber == 2 then
                -- return "交"
            -- end
            return nil
        end,
    }
}

function EventHandler:UpdateChannelFromChatEvent(event, ...)
    local channel = self.chatEvents[event]
    
    if type(channel) == "function" then
        channel = channel(...)
    end
    
    if channel then
        ChannelManager.currentChannel = channel
    end
end

function EventHandler:OnPlayerEnteringWorld()
    TabManager:Cleanup()
    
    if ChannelManager and not ChannelManager.initialized then
        ChannelManager:Initialize()
    end
    
    if ChannelManager and ChannelManager.GetCurrentChannel then
        local actualChannel = ChannelManager:GetCurrentChannel()
        if actualChannel then
            ChannelManager.currentChannel = actualChannel
        else
            ChannelManager.currentChannel = "说"  -- 默认
        end
    end
    
    AutoJoin:DelayedAutoJoin()
    C_Timer.After(1, function() TabManager:HookChatFramesWhenReady() end)
end

function EventHandler:OnPlayerLeavingWorld()
    TabManager:Cleanup()
    PositionManager:SaveCurrentPosition()
    ConfigManager:SaveAllConfig()
end

-- 主框架初始化
function ChannelBar:Initialize()
    ChannelManager:Initialize()
    ChannelManager.currentChannel = ChannelManager:GetCurrentChannel()
    
    self:SetMovable(true)
    self:EnableMouse(true)
    self:SetClampedToScreen(true)
    self:SetUserPlaced(false)
    
    if not PositionManager:ApplySavedPosition() then
        local position = ConfigValidator:ValidatePosition(Config.INIT_POSITION)
        self:ClearAllPoints()
        self:SetPoint(position.point, UIParent, position.relativePoint, position.x, position.y)
    end
    
    UIManager:InitializeButtons(self)
    UIManager:SetupFrameSize(self)
    UIManager:SetupMainFrameDragEvents(self)
end

function ChannelBar:Reset()
    TabManager:Cleanup()
    
    self:ClearAllPoints()
    local defaultPosition = {
        point = "BOTTOMLEFT",
        relativePoint = "BOTTOMLEFT",
        x = 30,
        y = 30
    }
    local position = ConfigValidator:ValidatePosition(defaultPosition)
    self:SetPoint(position.point, UIParent, position.relativePoint, position.x, position.y)
    
    TabManager:HookChatFramesWhenReady()
end

-- 主事件处理
local function OnEvent(self, event, ...)
    if event == "ADDON_LOADED" and ... == addonName then
        self:UnregisterEvent("ADDON_LOADED")
        Utils.SafeCall(self.Initialize, self)
        
        self:RegisterEvent("PLAYER_ENTERING_WORLD")
        self:RegisterEvent("PLAYER_LEAVING_WORLD")
        
        for eventName in pairs(EventHandler.chatEvents) do
            self:RegisterEvent(eventName)
        end
        
    elseif event == "PLAYER_ENTERING_WORLD" then
        EventHandler:OnPlayerEnteringWorld()
        
    elseif event == "PLAYER_LEAVING_WORLD" then
        EventHandler:OnPlayerLeavingWorld()
        
    elseif EventHandler.chatEvents[event] then
        EventHandler:UpdateChannelFromChatEvent(event, ...)
    end
end

ChannelBar:SetScript("OnEvent", OnEvent)
ChannelBar:RegisterEvent("ADDON_LOADED")