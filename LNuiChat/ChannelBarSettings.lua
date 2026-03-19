local addonName = "LNuiChat"

local NAMES = {
    newbie="新", say="说", yell="喊", party="队", raid="团", instance="副", guild="会",
    general="综", lfg="寻", trade="交", world="世", ready="就", countdown="倒",
    roll="骰", copy="复", emote="表", reload="重"
}

-- 密语粘性配置键名
local WHISPER_STICKY_KEY = "whisperSticky"

function _G.LNuiChatSettings_Update()
    local panel = _G.LNuiChatSettingsPanel
    if not panel or not panel.boxes then return end
    
    local cb = _G.ChannelBar or _G.LNuiChat
    if not cb then return end
    
    -- 按钮可见性复选框
    local vis = cb.GetButtonVisibility and cb:GetButtonVisibility() or {}
    for key, box in pairs(panel.boxes) do
        if box and box.SetChecked then
            local v = vis[key]
            if v == nil then
                -- 默认隐藏"新"(新手聊天)、"交"(交易)和"寻"(寻求组队)按钮
                if key == "newbie" or key == "trade" or key == "lfg" then
                    v = false
                else
                    v = true
                end
            end
            box:SetChecked(v)
        end
    end
    
    -- 配色方案单选按钮
    local db = _G.LNuiChatDB or {}
    local scheme = db.colorScheme or "DEFAULT"
    if panel.colorDefault then
        panel.colorDefault:SetChecked(scheme == "DEFAULT")
    end
    if panel.colorColorful then
        panel.colorColorful:SetChecked(scheme == "COLORFUL")
    end
    
    -- 同步密语粘性复选框状态
    if panel.whisperStickyCheck then
        local stickyEnabled = db.whisperStickyEnabled or false
        panel.whisperStickyCheck:SetChecked(stickyEnabled)
    end
    
    -- 同步图标模式复选框状态
    if panel.iconModeCheck then
        local iconMode = db.iconMode
        -- 默认为true（图标版）
        panel.iconModeCheck:SetChecked(iconMode ~= false)
    end
    
    -- 同步布局方向单选按钮
    local layout = db.layout or "horizontal"
    if panel.layoutHorizontal then
        panel.layoutHorizontal:SetChecked(layout == "horizontal")
    end
    if panel.layoutVertical then
        panel.layoutVertical:SetChecked(layout == "vertical")
    end
end

local function CreatePanel()
    -- 创建普通面板框架
    local f = CreateFrame("Frame")
    f.name = addonName
    _G.LNuiChatSettingsPanel = f
    f.boxes = {}
    
    -- 设置面板大小
    f:SetSize(600, 460)
    
    local t = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    t:SetPoint("TOPLEFT", 16, -16)
    t:SetText("|cff19CCF9[老农聊天条]:|r 设置")
    
    local st = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    st:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -8)
    st:SetText("勾选要显示的按钮（Ctrl+拖动移动聊天条）")
    
    -- 全选/全不选按钮
    local all = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    all:SetSize(80, 22)
    all:SetPoint("TOPRIGHT", -20, -20)
    all:SetText("全选")
    
    local none = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    none:SetSize(80, 22)
    none:SetPoint("RIGHT", all, "LEFT", -5, 0)
    none:SetText("全不选")
    
    f:SetScript("OnShow", function()
        if f.created then 
            _G.LNuiChatSettings_Update()
            return 
        end
        f.created = true
        
        local cb = _G.ChannelBar or _G.LNuiChat
        if not cb then return end
        
        local configs = cb.GetAllButtonConfigs and cb:GetAllButtonConfigs() or {}
        local y, col = -70, 0
        
        -- 全选功能
        all:SetScript("OnClick", function()
            for _, cfg in ipairs(configs) do
                if cb.SetButtonVisible then
                    cb:SetButtonVisible(cfg.key, true)
                end
            end
            for _, box in pairs(f.boxes) do 
                if box and box.SetChecked then
                    box:SetChecked(true) 
                end
            end
        end)
        
        -- 全不选功能
        none:SetScript("OnClick", function()
            for _, cfg in ipairs(configs) do
                if cb.SetButtonVisible then
                    cb:SetButtonVisible(cfg.key, false)
                end
            end
            for _, box in pairs(f.boxes) do 
                if box and box.SetChecked then
                    box:SetChecked(false) 
                end
            end
        end)
        
        -- 创建按钮可见性复选框（3列布局，更紧凑）
        local colWidth = 130  -- 每列宽度
        local rowHeight = 26  -- 每行高度
        
        for _, cfg in ipairs(configs) do
            local x = 20 + col * colWidth
            
            local box = CreateFrame("CheckButton", "LNSet_"..cfg.key, f, "InterfaceOptionsCheckButtonTemplate")
            box:SetPoint("TOPLEFT", x, y)
            box:SetSize(22, 22)
            
            local lbl = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            lbl:SetPoint("LEFT", box, "RIGHT", 3, 0)
            lbl:SetText((NAMES[cfg.key] or cfg.text) .. " (" .. cfg.key .. ")")
            lbl:SetFontObject("GameFontHighlightSmall")  -- 使用小字体
            
            box.key = cfg.key
            box:SetScript("OnClick", function(self)
                local checked = self:GetChecked()
                local key = self.key
                local bar = _G.ChannelBar or _G.LNuiChat
                if bar and bar.SetButtonVisible then
                    bar:SetButtonVisible(key, checked)
                end
            end)
            
            f.boxes[cfg.key] = box
            
            col = col + 1
            if col >= 3 then  -- 3列后换行
                col = 0 
                y = y - rowHeight 
            end
        end
        
        -- 如果最后一行未满，也要换行到下一区域
        if col > 0 then
            y = y - rowHeight
        end
        
        -- 分组间距（减小）
        y = y - 15
        
        -- ==================== 布局方向设置 ====================
        local layoutTitle = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        layoutTitle:SetPoint("TOPLEFT", 16, y)
        layoutTitle:SetText("|cffffd700排列方向|r")
        y = y - 25
        
        -- 获取当前布局设置
        if not _G.LNuiChatDB then _G.LNuiChatDB = {} end
        local currentLayout = _G.LNuiChatDB.layout or "horizontal"
        
        -- 横向排列（默认）
        local horizontalBtn = CreateFrame("CheckButton", "LNLayoutHorizontal", f, "UIRadioButtonTemplate")
        horizontalBtn:SetPoint("TOPLEFT", 20, y)
        horizontalBtn:SetSize(26, 26)
        f.layoutHorizontal = horizontalBtn
        
        local horizontalLbl = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        horizontalLbl:SetPoint("LEFT", horizontalBtn, "RIGHT", 5, 0)
        horizontalLbl:SetText("横向排列（默认）")
        
        -- 竖向排列
        local verticalBtn = CreateFrame("CheckButton", "LNLayoutVertical", f, "UIRadioButtonTemplate")
        verticalBtn:SetPoint("TOPLEFT", 220, y)
        verticalBtn:SetSize(26, 26)
        f.layoutVertical = verticalBtn
        
        local verticalLbl = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        verticalLbl:SetPoint("LEFT", verticalBtn, "RIGHT", 5, 0)
        verticalLbl:SetText("竖向排列")
        
        -- 设置初始状态
        horizontalBtn:SetChecked(currentLayout == "horizontal")
        verticalBtn:SetChecked(currentLayout == "vertical")
        
        -- 横向按钮点击事件
        horizontalBtn:SetScript("OnClick", function(self)
            if self:GetChecked() then
                verticalBtn:SetChecked(false)
                _G.LNuiChatDB.layout = "horizontal"
                -- 通知ChannelBar重建
                local bar = _G.ChannelBar or _G.LNuiChat
                if bar and bar.SetLayout then
                    bar:SetLayout("horizontal")
                end
            else
                -- 防止取消选中，必须选一个
                self:SetChecked(true)
            end
        end)
        
        -- 竖向按钮点击事件
        verticalBtn:SetScript("OnClick", function(self)
            if self:GetChecked() then
                horizontalBtn:SetChecked(false)
                _G.LNuiChatDB.layout = "vertical"
                -- 通知ChannelBar重建
                local bar = _G.ChannelBar or _G.LNuiChat
                if bar and bar.SetLayout then
                    bar:SetLayout("vertical")
                end
            else
                -- 防止取消选中，必须选一个
                self:SetChecked(true)
            end
        end)
        
        -- 提示文字
        y = y - 25
        local layoutHint = f:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        layoutHint:SetPoint("TOPLEFT", 20, y)
        layoutHint:SetText("提示：竖向排列时聊天条将垂直显示，适合放在屏幕两侧")
        
        -- ==================== 配色方案设置 ====================
        y = y - 30
        local colorTitle = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        colorTitle:SetPoint("TOPLEFT", 16, y)
        colorTitle:SetText("|cffffd700配色方案|r")
        y = y - 25
        
        -- 获取当前配色方案
        local currentScheme = _G.LNuiChatDB.colorScheme or "DEFAULT"
        
        -- 默认金色方案（默认选中）
        local defaultBtn = CreateFrame("CheckButton", "LNColorDefault", f, "UIRadioButtonTemplate")
        defaultBtn:SetPoint("TOPLEFT", 20, y)
        defaultBtn:SetSize(26, 26)
        f.colorDefault = defaultBtn
        
        local defaultLbl = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        defaultLbl:SetPoint("LEFT", defaultBtn, "RIGHT", 5, 0)
        defaultLbl:SetText("默认金色（推荐）")
        
        -- 彩色方案
        local colorfulBtn = CreateFrame("CheckButton", "LNColorColorful", f, "UIRadioButtonTemplate")
        colorfulBtn:SetPoint("TOPLEFT", 220, y)
        colorfulBtn:SetSize(26, 26)
        f.colorColorful = colorfulBtn
        
        local colorfulLbl = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        colorfulLbl:SetPoint("LEFT", colorfulBtn, "RIGHT", 5, 0)
        colorfulLbl:SetText("彩色方案（各频道不同色）")
        
        -- 设置初始状态
        defaultBtn:SetChecked(currentScheme == "DEFAULT")
        colorfulBtn:SetChecked(currentScheme == "COLORFUL")
        
        -- 默认方案点击事件
        defaultBtn:SetScript("OnClick", function(self)
            if self:GetChecked() then
                colorfulBtn:SetChecked(false)
                _G.LNuiChatDB.colorScheme = "DEFAULT"
                -- 通知ChannelBar更新颜色
                local bar = _G.ChannelBar or _G.LNuiChat
                if bar and bar.UpdateColors then
                    bar:UpdateColors()
                end
            else
                -- 防止取消选中，必须选一个
                self:SetChecked(true)
            end
        end)
        
        -- 彩色方案点击事件
        colorfulBtn:SetScript("OnClick", function(self)
            if self:GetChecked() then
                defaultBtn:SetChecked(false)
                _G.LNuiChatDB.colorScheme = "COLORFUL"
                -- 通知ChannelBar更新颜色
                local bar = _G.ChannelBar or _G.LNuiChat
                if bar and bar.UpdateColors then
                    bar:UpdateColors()
                end
            else
                -- 防止取消选中，必须选一个
                self:SetChecked(true)
            end
        end)
        
        -- 提示文字
        y = y - 25
        local hint = f:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        hint:SetPoint("TOPLEFT", 20, y)
        hint:SetText("提示：默认金色方案显示效果最佳，彩色方案各频道按钮显示不同颜色")
        
        -- ==================== 密语设置 ====================
        y = y - 30
        
        local whisperTitle = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        whisperTitle:SetPoint("TOPLEFT", 16, y)
        whisperTitle:SetText("|cffffd700密语设置|r")
        y = y - 25
        
        -- 获取当前密语粘性设置
        if not _G.LNuiChatDB.whisperStickyEnabled then
            _G.LNuiChatDB.whisperStickyEnabled = false  -- 默认关闭（取消粘性）
        end
        local stickyEnabled = _G.LNuiChatDB.whisperStickyEnabled
        
        -- 启用粘性复选框
        local stickyCheck = CreateFrame("CheckButton", "LNWhisperSticky", f, "InterfaceOptionsCheckButtonTemplate")
        stickyCheck:SetPoint("TOPLEFT", 20, y)
        stickyCheck:SetSize(24, 24)
        f.whisperStickyCheck = stickyCheck
        
        local stickyLbl = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        stickyLbl:SetPoint("LEFT", stickyCheck, "RIGHT", 5, 0)
        stickyLbl:SetText("启用密语粘性（保持上次密语目标）")
        
        -- 设置初始状态（复选框选中 = 启用粘性）
        stickyCheck:SetChecked(stickyEnabled)
        
        -- 立即应用当前设置
        local function ApplyWhisperSticky(enabled)
            if enabled then
                -- 启用粘性（恢复默认）
                ChatTypeInfo["WHISPER"].sticky = 1
                ChatTypeInfo["BN_WHISPER"].sticky = 1
            else
                -- 取消粘性
                ChatTypeInfo["WHISPER"].sticky = 0
                ChatTypeInfo["BN_WHISPER"].sticky = 0
            end
        end
        
        -- 初始应用
        ApplyWhisperSticky(stickyEnabled)
        
        -- 点击事件
        stickyCheck:SetScript("OnClick", function(self)
            local enabled = self:GetChecked()
            _G.LNuiChatDB.whisperStickyEnabled = enabled
            ApplyWhisperSticky(enabled)
            
            local status = enabled and "已启用!" or "已取消!"
            print("|TInterface/AddOns/LNuiChat/Media/Emotion/laonong:20|t|cff19CCF9[老农聊天条]:|r 密语粘性" .. status)
        end)
        
        -- 提示文字
        y = y - 20
        local whisperHint = f:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        whisperHint:SetPoint("TOPLEFT", 20, y)
        whisperHint:SetText("提示：取消粘性后，每次发送密语后输入框会自动切换回普通频道")
        
        -- ==================== 图标模式设置 ====================
        y = y - 30
        
        local iconModeTitle = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        iconModeTitle:SetPoint("TOPLEFT", 16, y)
        iconModeTitle:SetText("|cffffd700显示模式设置|r")
        y = y - 25
        
        -- 获取当前图标模式设置（默认为true）
        local iconModeEnabled = true
        if _G.LNuiChatDB and _G.LNuiChatDB.iconMode ~= nil then
            iconModeEnabled = _G.LNuiChatDB.iconMode
        end
        
        -- 图标模式复选框
        local iconModeCheck = CreateFrame("CheckButton", "LNIconMode", f, "InterfaceOptionsCheckButtonTemplate")
        iconModeCheck:SetPoint("TOPLEFT", 20, y)
        iconModeCheck:SetSize(24, 24)
        f.iconModeCheck = iconModeCheck
        
        local iconModeLbl = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        iconModeLbl:SetPoint("LEFT", iconModeCheck, "RIGHT", 5, 0)
        iconModeLbl:SetText("使用图标模式（推荐）")
        
        -- 设置初始状态（默认为true）
        iconModeCheck:SetChecked(iconModeEnabled)
        
        -- 点击事件
        iconModeCheck:SetScript("OnClick", function(self)
            local enabled = self:GetChecked()
            _G.LNuiChatDB.iconMode = enabled
            
            -- 通知ChannelBar重建按钮
            local bar = _G.ChannelBar or _G.LNuiChat
            if bar and bar.SetIconMode then
                bar:SetIconMode(enabled)
            end
            
            local status = enabled and "图标版!" or "纯文字版!"
            print("|TInterface/AddOns/LNuiChat/Media/Emotion/laonong:20|t|cff19CCF9[老农聊天条]:|r 已切换为" .. status)
        end)
        
        -- 提示文字
        y = y - 20
        local iconModeHint = f:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        iconModeHint:SetPoint("TOPLEFT", 20, y)
        iconModeHint:SetText("提示：关闭后，聊天条将显示纯文字按钮（骰、世、重等将显示为文字）")
        
        -- 重置位置按钮
        y = y - 25
        local resetBtn = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
        resetBtn:SetSize(120, 22)
        resetBtn:SetPoint("TOPLEFT", 20, y)
        resetBtn:SetText("重置聊天条位置")
        resetBtn:SetScript("OnClick", function()
            if _G.LNuiChatDB then
                _G.LNuiChatDB.pos = nil
                _G.LNuiChatDB.hasMoved = false  -- 清除移动标志
            end
            ReloadUI()
        end)
        
        -- 初始状态同步
        _G.LNuiChatSettings_Update()
    end)
    
    return f
end

local function Init()
    -- 确保数据库存在并设置默认值
    if not _G.LNuiChatDB then
        _G.LNuiChatDB = {}
    end
    -- 默认使用DEFAULT（金色），不是COLORFUL
    if not _G.LNuiChatDB.colorScheme then
        _G.LNuiChatDB.colorScheme = "DEFAULT"
    end
    if _G.LNuiChatDB.hasMoved == nil then
        _G.LNuiChatDB.hasMoved = false
    end
    
    -- 密语粘性默认关闭（取消粘性）
    if _G.LNuiChatDB.whisperStickyEnabled == nil then
        _G.LNuiChatDB.whisperStickyEnabled = false
    end
    
    -- 图标模式默认为true（图标版）
    if _G.LNuiChatDB.iconMode == nil then
        _G.LNuiChatDB.iconMode = true
    end
    
    -- 布局默认为横向
    if _G.LNuiChatDB.layout == nil then
        _G.LNuiChatDB.layout = "horizontal"
    end
    
    -- 创建设置面板
    local panel = CreatePanel()
    local categoryID = addonName  -- 使用 "LNuiChat" 作为ID
    
    -- 注册到暴雪原生设置系统
    if Settings and Settings.RegisterCanvasLayoutCategory then
        -- 直接使用面板（无滚动框架）
        local cat = Settings.RegisterCanvasLayoutCategory(panel, addonName)
        Settings.RegisterAddOnCategory(cat)
        
        -- 保存到全局变量，供U1查询
        _G.LNuiChatSettingsCategory = cat
        
        -- 注册到U1兼容表（如果U1存在）
        if _G.U1CfgFrames then
            _G.U1CfgFrames[addonName] = cat
        end
    else
        -- 旧版兼容
        InterfaceOptions_AddCategory(panel)
        _G.LNuiChatSettingsPanel = panel
    end
    
    -- 提供U1查询函数，供CfgLNuiChat.lua使用
    -- 这是关键：让 U1GetSettingCategoryIDByName("LNuiChat") 能返回正确的值
    _G.U1GetSettingCategoryIDByName = _G.U1GetSettingCategoryIDByName or function(name)
        if name == addonName then
            -- 返回设置类别对象，Settings.OpenToCategory 可以接受对象或ID
            return _G.LNuiChatSettingsCategory or categoryID
        end
        return nil
    end
end

C_Timer.After(2, Init)