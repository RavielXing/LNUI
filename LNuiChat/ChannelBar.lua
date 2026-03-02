local addonName = ...
local ChannelBar = CreateFrame("Frame", addonName, UIParent)

-- ========================== 核心配置 ==========================
-- 局部化全局函数以提高性能
local str_gsub, t_insert, print, pcall, type, tostring, ipairs, pairs, select, unpack, math = 
      string.gsub, table.insert, print, pcall, type, tostring, ipairs, pairs, select, unpack, math
local GetChannelName, JoinPermanentChannel, LeaveChannelByName, UnitAffectingCombat, UnitInParty =
      GetChannelName, JoinPermanentChannel, LeaveChannelByName, UnitAffectingCombat, UnitInParty
local C_PartyInfo, C_Timer, ChatFrame_AddChannel, C_ChatInfo, IsControlKeyDown, ReloadUI, ResetInstances, RandomRoll =
      C_PartyInfo, C_Timer, ChatFrame_AddChannel, C_ChatInfo, IsControlKeyDown, ReloadUI, ResetInstances, RandomRoll
local ChatEdit_ChooseBoxForSend, ChatEdit_SendText, ChatFrame_OpenChat, SELECTED_DOCK_FRAME, DEFAULT_CHAT_FRAME =
      ChatEdit_ChooseBoxForSend, ChatEdit_SendText, ChatFrame_OpenChat, SELECTED_DOCK_FRAME, DEFAULT_CHAT_FRAME

local CONFIG = {
    BUTTON = {
        SIZE = 24,
        GAP = 1,
        FONT = {
            SMALL_SIZE = 14,
            NORMAL_SIZE = 16,
            DEFAULT_PATH = "Fonts\\FRIZQT__.TTF",
            NORMAL_FONT_OBJECT = "GameFontNormal",
            SMALL_FONT_OBJECT = "GameFontNormalSmall"
        }
    },
    CHANNEL = {
        WORLD_NAME = "大脚世界频道",
        TRADE_NAME = "交易",
        LFG_NAME = "寻求组队",
        AUTO_JOIN_DELAY = 5,
        REPLACE_PATTERNS = {
            {pattern = '|h%[(%d+)%. 大脚世界频道%]|h', replace = '|h%[世界]|h'},
            {pattern = '|h%[(%d+)%. 综合.-%]|h', replace = '|h%[综合]|h'},
            {pattern = '|h%[(%d+)%. 交易.-%]|h', replace = '|h%[交易]|h'},
            {pattern = '|h%[(%d+)%. 寻求组队.-%]|h', replace = '|h%[组队]|h'},
            {pattern = '|h%[(%d+)%. 本地防务.-%]|h', replace = '|h%[防务]|h'},
            {pattern = '|h%[(%d+)%. 预创建队伍%]|h', replace = '|h%[预建]|h'},
            {pattern = '|h%[(%d+)%. 公会招募%]|h', replace = '|h%[招募]|h'},
        }
    },
    FRAME = {
        ATTACH_OFFSET_Y = -5,
        CLAMP_TO_SCREEN = true,
        MOVABLE = true,
        ENABLE_MOUSE = true,
        NUM_CHAT_WINDOWS = 10
    },
    FEATURE = {
        COUNTDOWN_SECONDS = 10,
        COLOR_SCHEMES = {
            COLORFUL = {
                ["说"] = {1.00, 1.00, 1.00}, ["喊"] = {1.00, 0.25, 0.25},
                ["队"] = {0.67, 0.67, 1.00}, ["团"] = {1.00, 0.50, 0.00},
                ["副"] = {1.00, 1.00, 0.00}, ["会"] = {0.25, 1.00, 0.25},
                ["世"] = {1.00, 0.75, 0.75}, ["交"] = {0.15, 0.70, 0.00},
                ["就"] = {0.75, 0.75, 0.00}, ["倒"] = {0.80, 0.30, 0.00},
                ["骰"] = {1.00, 1.00, 1.00}, ["重"] = {0.00, 0.80, 1.00},
                ["综"] = {0.50, 0.50, 1.00}, ["寻"] = {0.50, 0.50, 1.00},
            },
            DEFAULT = setmetatable({}, {
                __index = function(_, _) return {1.00, 0.82, 0.00} end
            })
        },
        DEFAULT_COLOR_SCHEME = "DEFAULT",
        DRAG_CTRL_KEY = true,
        PRINT_COLORS = {
            SUCCESS = "00ff00",
            WARNING = "ffd700",
            ERROR = "ff0000"
        }
    }
}
-- 保护配置不被意外修改
setmetatable(CONFIG, {__index = function() error("Attempt to modify read-only CONFIG") end})

-- ========================== 状态管理 ==========================
local State = {
    countdown = {
        isCounting = false,
        timerHandle = nil,
        trigger = nil,
    },
    config = nil,
    buttons = {}          -- 存储创建的按钮，便于快速遍历
}

-- ========================== 工具函数模块 ==========================
local Utils = {}

function Utils:GetConfig()
    if not State.config then
        if not LNuiChatDB then
            LNuiChatDB = { colorScheme = CONFIG.FEATURE.DEFAULT_COLOR_SCHEME }
        end
        State.config = LNuiChatDB
    end
    return State.config
end

function Utils:PrintColored(type, message)
    local color = CONFIG.FEATURE.PRINT_COLORS[type] or "ffffff"
    print(string.format("|cff%s%s|r", color, message))
end

-- 颜色缓存，避免重复查表
local colorCache = setmetatable({}, {__mode = "v"})
function Utils:GetButtonTextColor(btnText)
    local config = self:GetConfig()
    local scheme = CONFIG.FEATURE.COLOR_SCHEMES[config.colorScheme] or CONFIG.FEATURE.COLOR_SCHEMES.COLORFUL
    local cacheKey = config.colorScheme .. "_" .. btnText
    if colorCache[cacheKey] then
        return unpack(colorCache[cacheKey])
    end
    local color = scheme[btnText] or CONFIG.FEATURE.COLOR_SCHEMES.DEFAULT[btnText]
    color = color or {1.0, 1.0, 1.0}
    colorCache[cacheKey] = color
    return unpack(color)
end

function Utils:ValidatePosition(pos)
    return pos or {}
end

function Utils:SwitchToChannel(channelCmd)
    local chatFrame = SELECTED_DOCK_FRAME or DEFAULT_CHAT_FRAME
    ChatFrame_OpenChat(channelCmd, chatFrame)
end

function Utils:ExecuteChatCommand(cmd)
    local editBox = ChatEdit_ChooseBoxForSend()
    editBox:SetText(cmd)
    ChatEdit_SendText(editBox, 1)
end

-- ========================== 提前声明核心模块 ==========================
local Core = {}

-- ========================== 按钮配置 ==========================
local ButtonConfigs = {
    {text = "说", cmd = "/s ", tooltip = nil},
    {text = "喊", cmd = "/y ", tooltip = nil},
    {text = "队", cmd = "/p ", tooltip = nil},
    {text = "团", cmd = "/ra ", tooltip = nil},
    {text = "副", cmd = "/i ", tooltip = nil},
    {text = "会", cmd = "/g ", tooltip = nil},
    {text = "综", cmd = "/1 ", tooltip = nil},
    {
        text = "寻",
        isLFGChannel = true,
        tooltip = "左键：寻求组队频道发言\n右键：加入或离开寻求组队频道"
    },
    {
        text = "交",
        isTradeChannel = true,
        tooltip = "左键：交易频道发言\n右键：加入或离开交易频道"
    },
    {
        text = "世",
        cmd = "/1 ",
        isWorldChannel = true,
        tooltip = "左键：世界频道交流\n右键：加入或离开大脚世界频道"
    },
    {
        text = "就",
        func = DoReadyCheck,
        rightFunc = function()
            if UnitInParty("player") then
                C_PartyInfo.LeaveParty()
            else
                Utils:PrintColored("WARNING", "你当前不在队伍中！")
            end
        end,
        tooltip = "左键：就位确认\n右键：离开队伍"
    },
    {
        text = "倒",
        tooltip = "左键：5秒倒计时\n右键：10秒倒计时",
        func = function() Core:HandleCountdown(5, "Left") end,
        rightFunc = function() Core:HandleCountdown(10, "Right") end,
    },
    {
        text = "骰",
        func = function() RandomRoll(1, 100) end,
        rightFunc = function()
            if GroupLootHistoryFrame then
                GroupLootHistoryFrame:Show()
            else
                Utils:PrintColored("ERROR", "无法打开掷骰记录界面！")
            end
        end,
        tooltip = "左键：Roll点\n右键：打开掷骰记录"
    },
    {
        text = "复",
        func = function() 
            if UnitAffectingCombat("player") then
                Utils:PrintColored("WARNING", "请在战斗结束后使用！")
                return
            end
            ChatCopy:CopyFromFrame(nil, false) 
        end,
        rightFunc = function() 
            if UnitAffectingCombat("player") then
                Utils:PrintColored("WARNING", "请在战斗结束后使用！")
                return
            end
            ChatCopy:CopyFromFrame(nil, true) 
        end,
        tooltip = "左键：复制聊天内容\n注意：大秘境等特殊场景无法使用",
    },
    {
        text = "表",
        func = function() if LNuiChatEmote and LNuiChatEmote.Toggle then LNuiChatEmote.Toggle() end end,
        tooltip = "打开/关闭表情选择面板\n注意：大秘境等特殊场景无法使用",
    },
    {
        text = "重",
        func = ReloadUI,
        rightFunc = function() ResetInstances() end,
        tooltip = "左键双击：重载界面\n右键：重置副本",
    },
}

-- ========================== 核心业务模块 ==========================
function Core:HandleWorldChannel(button)
    local chatFrame = SELECTED_DOCK_FRAME

    if button == "RightButton" then
        local channelID, channelName = GetChannelName(CONFIG.CHANNEL.WORLD_NAME)
        if not channelName or channelName == "" then
            Utils:ExecuteChatCommand("/join " .. CONFIG.CHANNEL.WORLD_NAME)
            C_Timer.After(2, function()
                local newID, newName = GetChannelName(CONFIG.CHANNEL.WORLD_NAME)
                if newName and newName ~= "" then
                    JoinPermanentChannel(CONFIG.CHANNEL.WORLD_NAME, nil, 1, 1)
                else
                    Utils:PrintColored("ERROR", "加入大脚世界频道失败，请手动输入 /join 大脚世界频道！")
                end
            end)
        else
            LeaveChannelByName(CONFIG.CHANNEL.WORLD_NAME)
            Utils:ExecuteChatCommand("/leave " .. channelID)
        end
    else
        local channelID, channelName = GetChannelName(CONFIG.CHANNEL.WORLD_NAME)
        if not channelName or channelName == "" then
            Utils:PrintColored("WARNING", "你不在大脚世界频道，右键点击按钮以加入！")
        else
            Utils:SwitchToChannel("/" .. channelID .. " ")
        end
    end
end

function Core:HandleTradeChannel(button)
    local tradeName = CONFIG.CHANNEL.TRADE_NAME
    local chatFrame = SELECTED_DOCK_FRAME or DEFAULT_CHAT_FRAME

    if button == "RightButton" then
        local channelID, channelName = GetChannelName(tradeName)
        if not channelName then
            JoinPermanentChannel(tradeName, nil, 1, 1)
            C_Timer.After(0.1, function()
                -- 优先使用新API
                if C_ChatInfo and C_ChatInfo.AddChannelToChatWindow then
                    local chatFrameID = chatFrame:GetID() or 1
                    C_ChatInfo.AddChannelToChatWindow(chatFrameID, tradeName)
                elseif ChatFrame_AddChannel then
                    ChatFrame_AddChannel(chatFrame, tradeName)
                end
            end)
            Utils:PrintColored("SUCCESS", "已加入交易频道！")
        else
            LeaveChannelByName(tradeName)
            Utils:PrintColored("WARNING", "已离开交易频道！")
        end
    else
        local channelID, channelName = GetChannelName(tradeName)
        if not channelName then
            Utils:PrintColored("WARNING", "你不在交易频道，右键点击按钮以加入！")
        else
            Utils:SwitchToChannel("/" .. channelID .. " ")
        end
    end
end

function Core:HandleLFGChannel(button)
    local lfgName = CONFIG.CHANNEL.LFG_NAME
    local chatFrame = SELECTED_DOCK_FRAME or DEFAULT_CHAT_FRAME

    if button == "RightButton" then
        local channelID, channelName = GetChannelName(lfgName)
        if not channelName then
            JoinPermanentChannel(lfgName, nil, 1, 1)
            C_Timer.After(0.1, function()
                if C_ChatInfo and C_ChatInfo.AddChannelToChatWindow then
                    local chatFrameID = chatFrame:GetID() or 1
                    C_ChatInfo.AddChannelToChatWindow(chatFrameID, lfgName)
                elseif ChatFrame_AddChannel then
                    ChatFrame_AddChannel(chatFrame, lfgName)
                end
            end)
            Utils:PrintColored("SUCCESS", "已加入寻求组队频道！")
        else
            LeaveChannelByName(lfgName)
            Utils:PrintColored("WARNING", "已离开寻求组队频道！")
        end
    else
        local channelID, channelName = GetChannelName(lfgName)
        if not channelName then
            Utils:PrintColored("WARNING", "你不在寻求组队频道，右键点击按钮以加入！")
        else
            Utils:SwitchToChannel("/" .. channelID .. " ")
        end
    end
end

function Core:HandleNormalButton(cfg, button)
    if button == "LeftButton" or button == "LeftButtonDoubleClick" then
        if cfg.cmd then
            Utils:SwitchToChannel(cfg.cmd)
        elseif cfg.func then
            cfg.func()
        end
    elseif button == "RightButton" and cfg.rightFunc then
        cfg.rightFunc()
    end
end

function Core:HandleCountdown(seconds, trigger)
    local cd = State.countdown

    if cd.isCounting and cd.trigger == trigger then
        if cd.timerHandle then
            cd.timerHandle:Cancel()
        end
        C_PartyInfo.DoCountdown(0)
        cd.isCounting = false
        cd.timerHandle = nil
        cd.trigger = nil
        Utils:PrintColored("WARNING", "倒计时已取消！")
    else
        if cd.isCounting then
            if cd.timerHandle then
                cd.timerHandle:Cancel()
            end
            C_PartyInfo.DoCountdown(0)
            cd.isCounting = false
            cd.timerHandle = nil
            cd.trigger = nil
        end

        cd.isCounting = true
        cd.trigger = trigger
        C_PartyInfo.DoCountdown(seconds)
        cd.timerHandle = C_Timer.NewTimer(seconds, function()
            cd.isCounting = false
            cd.timerHandle = nil
            cd.trigger = nil
        end)
    end
end

-- 统一图标创建辅助函数
local function SetIconButton(btn, iconFile, sizeOffset)
    btn:SetText("")
    local icon = btn:CreateTexture(nil, "OVERLAY")
    icon:SetTexture(iconFile)
    local iconSize = CONFIG.BUTTON.SIZE - (sizeOffset or 0)
    icon:SetSize(iconSize, iconSize)
    icon:SetPoint("CENTER")
end

function Core:CreateButton(parent, cfg, prevBtn)
    local btn = CreateFrame("Button", nil, parent, "UIMenuButtonStretchTemplate")
    btn:SetSize(CONFIG.BUTTON.SIZE, CONFIG.BUTTON.SIZE)
    btn:SetText(cfg.text)

    -- 统一注册左键单击和右键单击（所有按钮均如此，重载按钮的双击通过模拟实现）
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")  -- 如果依然报错，可尝试 "LeftButton RightButton"

    -- 为“重”按钮添加双击检测变量
    if cfg.text == "重" then
        btn.lastClickTime = 0
    end

    local isRBtn = (cfg.text == "R")
    local fontSize = isRBtn and CONFIG.BUTTON.FONT.NORMAL_SIZE or CONFIG.BUTTON.FONT.SMALL_SIZE
    local fontObject = isRBtn and CONFIG.BUTTON.FONT.NORMAL_FONT_OBJECT or CONFIG.BUTTON.FONT.SMALL_FONT_OBJECT

    btn:SetNormalFontObject(fontObject)
    btn:SetHighlightFontObject(fontObject)
    btn:SetDisabledFontObject(fontObject)

    local textObj = btn:GetFontString()
    if textObj then
        textObj:SetPoint("CENTER")
        local fontPath, _, flags = textObj:GetFont()
        textObj:SetFont(fontPath or CONFIG.BUTTON.FONT.DEFAULT_PATH, fontSize, flags or "")
        textObj:SetTextColor(Utils:GetButtonTextColor(cfg.text))
    end

    -- 设置图标（按文本匹配）
    local iconMap = {
        ["骰"] = {file = "Interface\\AddOns\\LNuiChat\\Media\\roll", offset = 3},
        ["世"] = {file = "Interface\\AddOns\\LNuiChat\\Media\\shijie", offset = 8},
        ["重"] = {file = "Interface\\AddOns\\LNuiChat\\Media\\chongzhi", offset = 4},
        ["倒"] = {file = "Interface\\AddOns\\LNuiChat\\Media\\daojishi", offset = 6},
        ["就"] = {file = "Interface\\AddOns\\LNuiChat\\Media\\jiuwei", offset = 6},
        ["复"] = {file = "Interface\\AddOns\\LNuiChat\\Media\\fuzhi", offset = 12},
        ["表"] = {file = "Interface\\AddOns\\LNuiChat\\Media\\biaoqing", offset = 4},
    }
    local iconInfo = iconMap[cfg.text]
    if iconInfo then
        SetIconButton(btn, iconInfo.file, iconInfo.offset)
    end

    if btn.Left and btn.Middle and btn.Right then
        btn.Left:SetSize(8, CONFIG.BUTTON.SIZE)
        btn.Right:SetSize(8, CONFIG.BUTTON.SIZE)
    end

    if cfg.tooltip then
        btn:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT", 0, 5)
            GameTooltip:ClearLines()
            GameTooltip:AddLine(cfg.tooltip, 1, 1, 1)
            GameTooltip:Show()
        end)
        btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end

    btn:SetScript("OnClick", function(self, button)
        -- 拖拽保护：左键单击或双击时若按住 Ctrl 则跳过功能执行
        if (button == "LeftButton" or button == "LeftButtonDoubleClick") and IsControlKeyDown() then
            return
        end

        -- 模拟双击：只有“重”按钮且为左键单击时进行判断
        if cfg.text == "重" and button == "LeftButton" then
            local now = GetTime()
            if now - self.lastClickTime <= 0.3 then  -- 0.3秒内两次点击视为双击
                self.lastClickTime = 0  -- 重置，防止连续触发
                -- 执行左键双击功能（重载界面）
                if cfg.func then
                    cfg.func()
                end
            else
                self.lastClickTime = now  -- 记录第一次点击时间
            end
            return  -- 左键处理完毕，不再执行后续通用逻辑
        end

        -- 其他按钮的正常处理
        if cfg.isWorldChannel then
            Core:HandleWorldChannel(button)
        elseif cfg.isTradeChannel then
            Core:HandleTradeChannel(button)
        elseif cfg.isLFGChannel then
            Core:HandleLFGChannel(button)
        else
            Core:HandleNormalButton(cfg, button)
        end
    end)

    -- 拖动处理（复用函数减少闭包）
    local function ToggleDrag(self, button, isStart)
        if button == "LeftButton" and IsControlKeyDown() == CONFIG.FEATURE.DRAG_CTRL_KEY then
            if isStart then
                parent:StartMoving()
                parent.isDragging = true
            else
                if parent.isDragging then
                    parent:StopMovingOrSizing()
                    parent.isDragging = false
                    local config = Utils:GetConfig()
                    config.position = {
                        point = "BOTTOMLEFT",
                        relativePoint = "BOTTOMLEFT",
                        x = parent:GetLeft(),
                        y = parent:GetBottom()
                    }
                    Utils:PrintColored("SUCCESS", "位置已保存（战网角色通用）！")
                end
            end
        end
    end
    btn:SetScript("OnMouseDown", function(self, button) ToggleDrag(self, button, true) end)
    btn:SetScript("OnMouseUp", function(self, button) ToggleDrag(self, button, false) end)

    if prevBtn then
        btn:SetPoint("LEFT", prevBtn, "RIGHT", CONFIG.BUTTON.GAP, 0)
    else
        btn:SetPoint("LEFT")
    end

    t_insert(State.buttons, btn)  -- 保存按钮引用
    return btn
end

function Core:InitializeButtons(parent)
    local prevBtn = nil
    State.buttons = {}
    for _, cfg in ipairs(ButtonConfigs) do
        prevBtn = self:CreateButton(parent, cfg, prevBtn)
    end
end

function Core:AutoJoinWorldChannel()
    local channelID, channelName = GetChannelName(CONFIG.CHANNEL.WORLD_NAME)
    if not channelName or channelName == "" then
        Utils:ExecuteChatCommand("/join " .. CONFIG.CHANNEL.WORLD_NAME)
        C_Timer.After(2, function()
            local newID, newName = GetChannelName(CONFIG.CHANNEL.WORLD_NAME)
            if newName and newName ~= "" then
                JoinPermanentChannel(CONFIG.CHANNEL.WORLD_NAME, nil, 1, 1)
            else
                Utils:PrintColored("ERROR", "自动加入失败，请手动右键点击「大脚」图标按钮加入！")
            end
        end)
    end
end

function Core:OptimizeChatFrameMessages()
    local patterns = CONFIG.CHANNEL.REPLACE_PATTERNS
    for i = 1, CONFIG.FRAME.NUM_CHAT_WINDOWS do
        local f = _G["ChatFrame"..i]
        if f and f.AddMessage and not f.AddMessage_Original then
            local orig_AddMessage = f.AddMessage
            f.AddMessage_Original = orig_AddMessage
            f.AddMessage = function(frame, text, ...)
                -- 快速判断是否为特殊值（如taint）
                local isSecretValue = false
                local secretCheck = pcall(function()
                    local test = text .. ""
                    if test == "" then isSecretValue = true end
                end)
                if not secretCheck then
                    isSecretValue = true
                end
                if isSecretValue then
                    return orig_AddMessage(frame, text, ...)
                end

                local processedText = text
                local success, result = pcall(function()
                    local temp = text
                    for _, p in ipairs(patterns) do
                        temp = str_gsub(temp, p.pattern, p.replace)
                    end
                    return temp
                end)
                if success then
                    processedText = result
                end
                return orig_AddMessage(frame, processedText, ...)
            end
        end
    end
end

function Core:SwitchColorScheme(schemeName)
    if not CONFIG.FEATURE.COLOR_SCHEMES[schemeName] then
        Utils:PrintColored("ERROR", "无效的配色方案：" .. tostring(schemeName))
        return
    end

    local config = Utils:GetConfig()
    config.colorScheme = schemeName

    -- 使用保存的按钮列表遍历，更高效
    for idx, btn in ipairs(State.buttons) do
        local btnCfg = ButtonConfigs[idx]
        if btnCfg then
            local textObj = btn:GetFontString()
            if textObj then
                textObj:SetTextColor(Utils:GetButtonTextColor(btnCfg.text))
            end
        end
    end

    local schemeText = schemeName == "COLORFUL" and "彩色" or "默认"
    Utils:PrintColored("SUCCESS", "已切换至" .. schemeText .. "配色方案")
end

-- ========================== 框架初始化 ==========================
local function SetupFrame()
    local config = Utils:GetConfig()
    ChannelBar:ClearAllPoints()

    if config.position and type(config.position) == "table" then
        ChannelBar:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", config.position.x or 0, config.position.y or 0)
    else
        ChannelBar:SetPoint("TOPLEFT", ChatFrame1, "BOTTOMLEFT", 0, CONFIG.FRAME.ATTACH_OFFSET_Y)
    end

    ChannelBar:SetMovable(CONFIG.FRAME.MOVABLE)
    ChannelBar:EnableMouse(CONFIG.FRAME.ENABLE_MOUSE)
    ChannelBar:SetClampedToScreen(CONFIG.FRAME.CLAMP_TO_SCREEN)

    local btnCount = #ButtonConfigs
    local totalWidth = CONFIG.BUTTON.SIZE * btnCount + CONFIG.BUTTON.GAP * (btnCount - 1)
    ChannelBar:SetSize(totalWidth, CONFIG.BUTTON.SIZE)

    ChannelBar:SetScript("OnMouseDown", function(self, button)
        if button == "LeftButton" and IsControlKeyDown() == CONFIG.FEATURE.DRAG_CTRL_KEY then
            self:StartMoving()
            self.isDragging = true
        end
    end)
    ChannelBar:SetScript("OnMouseUp", function(self, button)
        if button == "LeftButton" and IsControlKeyDown() == CONFIG.FEATURE.DRAG_CTRL_KEY and self.isDragging then
            self:StopMovingOrSizing()
            self.isDragging = false
            local config = Utils:GetConfig()
            config.position = {
                point = "BOTTOMLEFT",
                relativePoint = "BOTTOMLEFT",
                x = self:GetLeft(),
                y = self:GetBottom()
            }
            Utils:PrintColored("SUCCESS", "位置已保存（战网角色通用）！")
        end
    end)
    ChannelBar:SetScript("OnHide", function(self)
        if self.isDragging then
            self:StopMovingOrSizing()
            self.isDragging = false
        end
    end)
end

-- ========================== 事件处理 ==========================
local function OnEvent(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == addonName then
        self:UnregisterEvent("ADDON_LOADED")
        if not Core or not Utils then
            print("|cffff0000初始化失败：核心模块未加载！|r")
            return
        end
        SetupFrame()
        Core:InitializeButtons(ChannelBar)
        Core:OptimizeChatFrameMessages()
    end
end

-- ========================== 暴露接口 ==========================
ChannelBar.SwitchColorScheme = function(...)
    Core:SwitchColorScheme(...)
end

ChannelBar:SetScript("OnEvent", OnEvent)
ChannelBar:RegisterEvent("ADDON_LOADED")