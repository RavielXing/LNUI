local ADDON_NAME, ns = ...
local DB_NAME = "DragonSpeedDB"

-- 默认配置
local defaults = {
    showSpeed = true,
    enableMountAnimation = true,  -- 新增：是否启用坐骑动画美化
    frameTheme = "gold",
    position = { point = "BOTTOM", relativeTo = "EncounterBar", relativePoint = "BOTTOM", x = 0, y = -18 }
}

-- 初始化数据库
ns.db = setmetatable(_G[DB_NAME] or {}, { __index = defaults })

-- 常量定义
local UPDATE_INTERVAL = 1.0
local LAG_UPDATE_INTERVAL = 10
local WIDTH, HEIGHT = 100, 20
local COLOR = {
    FAST = {0, 0.9, 1},    -- 蓝色
    MEDIUM = {1, 1, 0},    -- 黄色
    SLOW = {1, 0.3, 0.3},  -- 红色
    DEFAULT = {1, 1, 1}     -- 白色
}
local FACTOR = 1  -- 8.1版本系数

-- 初始化变量
local lastUpdate = 0
local lastLagUpdate = 0
local homeLatency, worldLatency
local speedFrame

-- 创建速度显示框架
local function CreateSpeedFrame()
    local vigorFrame = _G.EncounterBar
    
    speedFrame = CreateFrame("Frame", "SpeedFrame", vigorFrame)
    speedFrame:SetSize(WIDTH, HEIGHT)
    speedFrame:SetPoint(ns.db.position.point, vigorFrame, ns.db.position.relativePoint, ns.db.position.x, ns.db.position.y)
    speedFrame:SetFrameStrata("HIGH")
    speedFrame:SetFrameLevel(10)
    
    -- 创建背景纹理
    speedFrame.background = speedFrame:CreateTexture(nil, "BACKGROUND")
    speedFrame.background:SetSize(WIDTH, HEIGHT)
    speedFrame.background:SetPoint("CENTER")
    speedFrame.background:SetTexture("Interface\\AddOns\\DragonSpeed\\bg.tga")
    speedFrame.background:SetTexCoord(0, 0.703125, 0, 0.90625)
    speedFrame.background:Hide()
    
    -- 创建文本显示
    speedFrame.text = speedFrame:CreateFontString(nil, "OVERLAY")
    speedFrame.text:SetFont(STANDARD_TEXT_FONT, 14, "OUTLINE")
    speedFrame.text:SetPoint("CENTER")
    speedFrame.text:SetTextColor(COLOR.FAST[1], COLOR.FAST[2], COLOR.FAST[3])
    speedFrame.text:SetText("")
    
    -- 启用拖拽
    speedFrame:SetMovable(true)
    speedFrame:RegisterForDrag("LeftButton")
    speedFrame:SetScript("OnDragStart", speedFrame.StartMoving)
    speedFrame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relativePoint, x, y = self:GetPoint(1)
        ns.db.position = { 
            point = point, 
            relativeTo = "EncounterBar",
            relativePoint = relativePoint, 
            x = x, 
            y = y 
        }
    end)
end

-- 核心更新函数
local function UpdateSpeed(self, elapsed)
    if not ns.db.showSpeed then
        if speedFrame then speedFrame:Hide() end
        return
    end
    
    if speedFrame then speedFrame:Show() end
    
    lastUpdate = lastUpdate + elapsed
    lastLagUpdate = lastLagUpdate + elapsed

    -- 每10秒更新网络延迟
    if lastLagUpdate >= LAG_UPDATE_INTERVAL then
        _, _, homeLatency, worldLatency = GetNetStats()
        lastLagUpdate = 0
    end

    -- 每秒更新速度显示
    if lastUpdate >= UPDATE_INTERVAL then
        local isGliding, canGlide, forwardSpeed = C_PlayerInfo.GetGlidingInfo()
        
        if isGliding and canGlide and forwardSpeed and forwardSpeed > 1 then
            local speedValue = forwardSpeed * FACTOR
            local displaySpeed = speedValue > 100 and ("> "..100) or math.floor(speedValue)
            
            -- 设置颜色
            if speedValue > 60 then
                speedFrame.text:SetTextColor(unpack(COLOR.FAST))
            elseif speedValue > 45 then
                speedFrame.text:SetTextColor(unpack(COLOR.MEDIUM))
            else
                speedFrame.text:SetTextColor(unpack(COLOR.SLOW))
            end
            
            speedFrame.text:SetText(("%s%%"):format(displaySpeed))
            speedFrame.background:Show()
        else
            speedFrame.text:SetText("")
            speedFrame.background:Hide()
        end
        
        lastUpdate = 0
    end
end

-- 坐骑动画特效模块
local function SetupMountAnimation()
    -- 如果不启用坐骑动画美化，则不执行任何操作
    if not ns.db.enableMountAnimation then
        return
    end
    
    local function CustomWidgetVisualization(widgetID)
        local widgetInfo = C_UIWidgetManager.GetFillUpFramesWidgetVisualizationInfo(widgetID)
        if widgetInfo and widgetInfo.shownState ~= Enum.WidgetShownState.Hidden then
            if widgetID == 4460 then
                widgetInfo.textureKit = "dragonriding_sgvigor"
                widgetInfo.frameTextureKit = ns.db.frameTheme
            end
            return widgetInfo
        end
    end

    local widgetTypeInfo = UIWidgetManager:GetWidgetTypeInfo(Enum.UIWidgetVisualizationType.FillUpFrames)
    if widgetTypeInfo then
        widgetTypeInfo.visInfoDataFunction = CustomWidgetVisualization
    end
end

-- 设置面板
local function CreateOptionsPanel()
    local panel = CreateFrame("Frame")
    panel.name = ADDON_NAME
    
    -- 标题
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText(LOCALE_zhCN and "|cff19CCF9坐骑能量条美化|r" or "|cff19CCF9坐騎能量條美化|r")
    
    -- 启用速度显示
    local enableCheckbox = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    enableCheckbox:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -20)
    enableCheckbox.Text:SetText(LOCALE_zhCN and "显示滑翔速度" or "顯示滑翔速度")
    enableCheckbox:SetChecked(ns.db.showSpeed)
    enableCheckbox:SetScript("OnClick", function(self)
        ns.db.showSpeed = self:GetChecked()
    end)
    
    -- 启用坐骑动画美化
    local mountAnimCheckbox = CreateFrame("CheckButton", nil, panel, "UICheckButtonTemplate")
    mountAnimCheckbox:SetPoint("TOPLEFT", enableCheckbox, "BOTTOMLEFT", 0, -30)
    mountAnimCheckbox.Text:SetText(LOCALE_zhCN and "启用坐骑能量条美化" or "啟用坐騎能量條美化")
    mountAnimCheckbox:SetChecked(ns.db.enableMountAnimation)
    mountAnimCheckbox:SetScript("OnClick", function(self)
        ns.db.enableMountAnimation = self:GetChecked()
        -- 立即应用设置
        SetupMountAnimation()
    end)
    
    -- 添加红色重载提示
    local reloadWarning = panel:CreateFontString(nil, "ARTWORK", "GameFontRedSmall")
    reloadWarning:SetPoint("TOPLEFT", mountAnimCheckbox, "BOTTOMLEFT", 0, -5)
    reloadWarning:SetText(LOCALE_zhCN and "|cffff0000（关闭后，请/RL重载插件）|r" or "|cffff0000（關閉後，請/RL重載插件）|r")
    
    -- 主题选择
    local themeLabel = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    themeLabel:SetPoint("TOPLEFT", reloadWarning, "BOTTOMLEFT", 0, -15)
    themeLabel:SetText(LOCALE_zhCN and "坐骑能量条主题:" or "坐騎能量條主題:")
    
    local themes = {
        {value = "dark", text = LOCALE_zhCN and "暗黑" or "暗黑"},
        {value = "gold", text = LOCALE_zhCN and "黄金" or "黃金"},
        {value = "silver", text = LOCALE_zhCN and "白银" or "白銀"},
        {value = "bronze", text = LOCALE_zhCN and "青铜" or "青銅"},
    }
    
    local themeDropdown = CreateFrame("Frame", ADDON_NAME.."ThemeDropdown", panel, "UIDropDownMenuTemplate")
    themeDropdown:SetPoint("TOPLEFT", themeLabel, "BOTTOMLEFT", -16, -8)
    UIDropDownMenu_SetWidth(themeDropdown, 120)
    
    local function ThemeDropdown_OnClick(self)
        UIDropDownMenu_SetSelectedValue(themeDropdown, self.value)
        ns.db.frameTheme = self.value
        SetupMountAnimation()
    end
    
    local function ThemeDropdown_Initialize()
        for _, theme in ipairs(themes) do
            local info = UIDropDownMenu_CreateInfo()
            info.text = theme.text
            info.value = theme.value
            info.func = ThemeDropdown_OnClick
            info.checked = (ns.db.frameTheme == theme.value)
            UIDropDownMenu_AddButton(info)
        end
    end
    
    UIDropDownMenu_Initialize(themeDropdown, ThemeDropdown_Initialize)
    UIDropDownMenu_SetSelectedValue(themeDropdown, ns.db.frameTheme)
    
    InterfaceOptions_AddCategory(panel)
end

-- 初始化
local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        -- 初始化设置
        if not _G[DB_NAME] then
            _G[DB_NAME] = CopyTable(defaults)
        end
        ns.db = _G[DB_NAME]
        
        -- 创建速度框架
        CreateSpeedFrame()
        
        -- 创建设置面板
        CreateOptionsPanel()
        
        -- 设置初始状态
        if not ns.db.showSpeed then
            speedFrame:Hide()
        end
        
        self:UnregisterEvent("ADDON_LOADED")
    elseif event == "PLAYER_ENTERING_WORLD" then
        -- 初始化坐骑动画模块
        SetupMountAnimation()
        
        -- 设置更新脚本
        speedFrame:SetScript("OnUpdate", UpdateSpeed)
        
        self:UnregisterEvent("PLAYER_ENTERING_WORLD")
    end
end)

-- 斜杠命令
SLASH_DRAGONSPEED1 = "/dragonspeed"
SlashCmdList["DRAGONSPEED"] = function()
    InterfaceOptionsFrame_OpenToCategory(ADDON_NAME)
    InterfaceOptionsFrame_OpenToCategory(ADDON_NAME)
end
