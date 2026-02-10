local addonName = "ChannelBar"
local ChannelBar = CreateFrame("Frame", addonName, UIParent)

-- 配置区域
local config = {
    colorScheme = "DEFAULT",  -- 颜色方案："COLORFUL"（彩色）或"DEFAULT"（默认）
    btnSize = 26,  -- 按钮大小
    btnGap = -1,  -- 按钮间距
	fontSize = 14,  -- 字体大小
    worldChannel = "大脚世界频道",  -- 世界频道名称
    tradeChannel = "交易",  -- 交易频道名称
    autoJoinWorldChannel = true,  -- 登录后是否自动加入大脚世界频道：true（是）或false（否）
    autoJoinDelay = 5,  -- 登录后自动加入延迟
	-- 位置可选：QuickJoinToastButton（社交按钮即聊天窗户上方）, ChatFrame1（聊天框即聊天窗口下方）, nil（不吸附）
    attachTarget = ChatFrame1,
    
    -- 更改吸附框体在此项微调位置
    attachPosition = {
        point = "TOPLEFT",  -- ChannelBar的锚点
        relativePoint = "BOTTOMLEFT",  -- 目标框体的锚点
        x = 0,  -- 水平偏移
        y = -5  -- 垂直偏移
    },
    
    -- 备用位置（如果吸附目标不存在或为nil）
    -- 如果有其他插件修改过界面可能导致吸附不成功，可通过此项微调位置）
    defaultPosition = {
        point = "BOTTOMLEFT", -- ChannelBar的锚点
        relativePoint = "BOTTOMLEFT",  -- 目标框体的锚点
        x = 30,  -- 水平偏移
        y = 300  -- 垂直偏移
    }
}

-- 颜色方案模块
local colorSchemes = {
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
        ["重"] = {0.00, 0.80, 1.00},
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
        ["重"] = {1.00, 0.82, 0.00},
    }
}

-- 按钮定义模块
local buttonDefinitions = {
    {text = "说", cmd = "/s ", type = "basic"},
    {text = "喊", cmd = "/y ", type = "basic"},
    {text = "队", cmd = "/p ", type = "basic"},
    {text = "团", cmd = "/ra ", type = "basic"},
    {text = "副", cmd = "/i ", type = "basic"},
    {text = "会", cmd = "/g ", type = "basic"}, 
    {text = "世", cmd = "/1 ", type = "custom", channelType = "world"},
    {text = "交", cmd = "/2 ", type = "custom", channelType = "trade"},
    {text = "就", func = function() 
        if DoReadyCheck then DoReadyCheck() end 
    end, type = "function"},
    {text = "倒", func = function(countdownTime)
        if C_PartyInfo and C_PartyInfo.DoCountdown then 
            C_PartyInfo.DoCountdown(countdownTime or 5, nil) 
        end 
    end, type = "function", countdownTime = 5},
    {text = "骰", func = function() 
        if RandomRoll then RandomRoll(1, 100) end 
    end, type = "function"},
    {text = "重", func = ReloadUI, type = "function"}
}

-- 工具函数模块
local utils = {}

-- 打印彩色文本
function utils.printColored(hexColor, message)
    print(string.format("|cff%s%s|r", hexColor, message))
end

-- 获取当前颜色方案
function utils.getCurrentColorScheme()
    return config.colorScheme == "COLORFUL" and colorSchemes.COLORFUL or colorSchemes.DEFAULT
end

-- 获取调整大小后的默认字体
function utils.getScaledFont()
    local fontName, fontSize, fontFlags = GameFontNormal:GetFont()
    return fontName, config.fontSize, fontFlags
end

-- 频道管理器模块
local channelManager = {
    lookupTables = {},
    initialized = false
}

-- 初始化频道管理器
function channelManager:initialize()
    self.lookupTables = {
        config = {}
    }
    for _, cfg in ipairs(buttonDefinitions) do
        self.lookupTables.config[cfg.text] = cfg
    end
    self.initialized = true
end

-- 检查是否在指定类型的频道中
function channelManager:isInChannel(channelType)
    local channelName
    if channelType == "world" then
        channelName = config.worldChannel
    elseif channelType == "trade" then
        channelName = config.tradeChannel
    else
        return false
    end
	
    local num, name = GetChannelName(channelName)
    return num and num > 0 and name ~= nil
end

-- 获取频道编号
function channelManager:getChannelNum(channelType)
    local channelName
    if channelType == "world" then
        channelName = config.worldChannel
    elseif channelType == "trade" then
        channelName = config.tradeChannel
    else
        return nil
    end
    
    local channelNum, channelNameResult = GetChannelName(channelName)
    if channelNum and channelNum > 0 and channelNameResult then
        return channelNum
    end
    return nil
end

-- 切换到指定频道命令
function channelManager:switchToChannel(channelCmd)
    local chatFrame = SELECTED_DOCK_FRAME or DEFAULT_CHAT_FRAME
    if chatFrame then
        ChatFrame_OpenChat(channelCmd, chatFrame)
        return true
    end
    return false
end

-- UI管理器模块
local uiManager = {
    buttons = {}
}

-- 创建按钮
function uiManager:createButton(parent, buttonConfig, prevButton)
    local btn = CreateFrame("Button", nil, parent, "UIMenuButtonStretchTemplate")
    btn:SetSize(config.btnSize, config.btnSize)
    btn:SetText(buttonConfig.text)
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    self:setupButtonFont(btn, buttonConfig)
    self:setupButtonEvents(btn, buttonConfig)
    
    if prevButton then
        btn:SetPoint("LEFT", prevButton, "RIGHT", config.btnGap, 0)
    else
        btn:SetPoint("LEFT")
    end
    
    table.insert(self.buttons, btn)
    return btn
end

-- 设置按钮字体
function uiManager:setupButtonFont(button, config)
    local textObj = button:GetFontString()
    if textObj then
        textObj:ClearAllPoints()
        textObj:SetPoint("CENTER")
		
        local fontName, fontSize, fontFlags = utils.getScaledFont()
        textObj:SetFont(fontName, fontSize, fontFlags)
        
        local colorScheme = utils.getCurrentColorScheme()
        if colorScheme[config.text] then
            textObj:SetTextColor(unpack(colorScheme[config.text]))
        end
    end
end

-- 设置按钮事件
function uiManager:setupButtonEvents(button, btnConfig)
    button:SetScript("OnClick", function(self, mouseButton)
        if btnConfig.type == "basic" then
            if mouseButton == "LeftButton" then
                channelManager:switchToChannel(btnConfig.cmd)
            end
            
        elseif btnConfig.type == "custom" then
            if mouseButton == "LeftButton" then
                if btnConfig.channelType == "world" then
                    if channelManager:isInChannel("world") then
                        local channelNum = channelManager:getChannelNum("world")
                        if channelNum then
                            channelManager:switchToChannel("/" .. channelNum .. " ")
                        else
                            utils.printColored("ffd700", "无法获取世界频道编号")
                        end
                    else
                        utils.printColored("ffd700", "你不在大脚世界频道，右键点击以加入")
                    end
                    
                elseif btnConfig.channelType == "trade" then
                    local channelNum = channelManager:getChannelNum("trade")
                    if channelNum then
                        channelManager:switchToChannel("/" .. channelNum .. " ")
                    else
                        channelManager:switchToChannel("/2 ")
                    end
                end
                
            elseif mouseButton == "RightButton" then
                if btnConfig.channelType == "world" then
                    if channelManager:isInChannel("world") then
                        LeaveChannelByName(config.worldChannel)
                        utils.printColored("d20000", "已离开大脚世界频道")
                    else
                        JoinPermanentChannel(config.worldChannel, nil, 1, 1)
                        utils.printColored("00d200", "已加入大脚世界频道")
                    end
                end
            end
            
        elseif btnConfig.type == "function" then
            if mouseButton == "LeftButton" then
                if btnConfig.text == "倒" then
                    local countdownTime = btnConfig.countdownTime or 5
                    btnConfig.func(countdownTime)
                else
                    btnConfig.func()
                end
                
            elseif mouseButton == "RightButton" then
                if btnConfig.text == "倒" then
                    btnConfig.func(10)
                end
            end
        end
    end)
end

-- 初始化所有按钮
function uiManager:initializeButtons(parent)
    local prevButton = nil
    for _, buttonConfig in ipairs(buttonDefinitions) do
        prevButton = self:createButton(parent, buttonConfig, prevButton)
    end
end

-- 设置框架大小
function uiManager:setupFrameSize(parent)
    local totalWidth = config.btnSize * #buttonDefinitions + config.btnGap * (#buttonDefinitions - 1)
    parent:SetSize(totalWidth, config.btnSize)
end

-- 自动加入模块
local autoJoin = {}

-- 自动加入世界频道
function autoJoin:autoJoinWorldChannel()
    if not config.autoJoinWorldChannel then
        return
    end
    
    if not channelManager:isInChannel("world") then
        JoinPermanentChannel(config.worldChannel, nil, 1, 1)
        -- utils.printColored("00d200", "已自动加入大脚世界频道")
    end
end

-- 延迟自动加入
function autoJoin:delayedAutoJoin()
    C_Timer.After(config.autoJoinDelay, function()
        self:autoJoinWorldChannel()
    end)
end

-- 主框架初始化
function ChannelBar:initialize()
    channelManager:initialize()
    self:SetClampedToScreen(true)
    self:EnableMouse(true)
    self:SetSize(100, config.btnSize)
    uiManager:initializeButtons(self)
    uiManager:setupFrameSize(self)
    self:ClearAllPoints()
    
    local targetFrame = config.attachTarget
    
    if targetFrame and targetFrame:IsVisible() then
        local pos = config.attachPosition
        self:SetPoint(pos.point, targetFrame, pos.relativePoint, pos.x, pos.y)
        local parent = targetFrame:GetParent() or targetFrame
        self:SetParent(parent)
    else
        local pos = config.defaultPosition
        self:SetPoint(pos.point, UIParent, pos.relativePoint, pos.x, pos.y)
    end
end

-- 主事件处理
local function onEvent(self, event, ...)
    if event == "ADDON_LOADED" and ... == addonName then
        self:UnregisterEvent("ADDON_LOADED")
        self:initialize()
        self:RegisterEvent("PLAYER_ENTERING_WORLD")
    elseif event == "PLAYER_ENTERING_WORLD" then
        local isLogin, isReload = ...
        if isLogin then
            autoJoin:delayedAutoJoin()
        end
    end
end

ChannelBar:SetScript("OnEvent", onEvent)
ChannelBar:RegisterEvent("ADDON_LOADED")