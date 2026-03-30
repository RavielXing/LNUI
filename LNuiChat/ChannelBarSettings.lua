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
    
    -- 同步皮肤风格单选按钮
    local skin = db.skinStyle or "BLIZZARD"
    if panel.skinBlizzard then
        panel.skinBlizzard:SetChecked(skin == "BLIZZARD")
    end
    if panel.skinElvui then
        panel.skinElvui:SetChecked(skin == "ELVUI")
    end
    
    -- 同步输入框位置设置
    if panel.inputAttachChatFrame and panel.inputAttachChannelBar then
        local attachTo = db.inputAttachTo or "chatframe"
        panel.inputAttachChatFrame:SetChecked(attachTo == "chatframe")
        panel.inputAttachChannelBar:SetChecked(attachTo == "channelbar")
    end
    
    -- 同步缩放单选按钮（0.7, 1, 1.3, 1.5, 1.7, 2）
    local scale = db.scale or 1
    if panel.scale07 then panel.scale07:SetChecked(scale == 0.7) end
    if panel.scale10 then panel.scale10:SetChecked(scale == 1) end
    if panel.scale13 then panel.scale13:SetChecked(scale == 1.3) end
    if panel.scale15 then panel.scale15:SetChecked(scale == 1.5) end
    if panel.scale17 then panel.scale17:SetChecked(scale == 1.7) end
    if panel.scale20 then panel.scale20:SetChecked(scale == 2) end
end

local function CreatePanel()
    -- 创建主面板框架（带滚动条）
    local f = CreateFrame("Frame")
    f.name = addonName
    _G.LNuiChatSettingsPanel = f
    
    -- 设置可视区域大小
    f:SetSize(600, 480)
    
    -- 创建滚动框架
    local scrollFrame = CreateFrame("ScrollFrame", "LNuiChatSettingsScrollFrame", f, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -5)
    scrollFrame:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -25, 5)
    
    -- 创建内容容器
    local content = CreateFrame("Frame")
    content:SetSize(570, 950)  -- 增加高度以容纳皮肤设置
    content:SetPoint("TOPLEFT", scrollFrame, "TOPLEFT", 0, 0)
    scrollFrame:SetScrollChild(content)
    f.content = content
    f.boxes = {}
    
    -- 标题
    local t = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    t:SetPoint("TOPLEFT", 16, -16)
    t:SetText("|cff19CCF9[老农聊天条]:|r 设置")
    
    local st = content:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    st:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -8)
    st:SetText("勾选要显示的按钮（Ctrl+拖动移动聊天条）")
    
    -- 全选/全不选按钮
    local all = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
    all:SetSize(80, 22)
    all:SetPoint("TOPRIGHT", -20, -20)
    all:SetText("全选")
    
    local none = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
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

        local colWidth = 130  -- 每列宽度
        local rowHeight = 26  -- 每行高度
        
        for _, cfg in ipairs(configs) do
            local x = 20 + col * colWidth
            
            local box = CreateFrame("CheckButton", "LNSet_"..cfg.key, content, "InterfaceOptionsCheckButtonTemplate")
            box:SetPoint("TOPLEFT", x, y)
            box:SetSize(22, 22)
            
            local lbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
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
            if col >= 4 then  -- 4列后换行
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
        
        -- ==================== 皮肤风格设置 ====================
        local skinTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        skinTitle:SetPoint("TOPLEFT", 16, y)
        skinTitle:SetText("|cffffd700皮肤风格|r")
        y = y - 25
        
        -- 获取当前皮肤设置
        local currentSkin = _G.LNuiChatDB.skinStyle or "BLIZZARD"
        
        -- 暴雪默认风格（默认选中）
        local blizzardBtn = CreateFrame("CheckButton", "LNSkinBlizzard", content, "UIRadioButtonTemplate")
        blizzardBtn:SetPoint("TOPLEFT", 20, y)
        blizzardBtn:SetSize(26, 26)
        f.skinBlizzard = blizzardBtn
        
        local blizzardLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        blizzardLbl:SetPoint("LEFT", blizzardBtn, "RIGHT", 5, 0)
        blizzardLbl:SetText("暴雪默认（推荐）")
        
        -- ELVUI扁平风格
        local elvuiBtn = CreateFrame("CheckButton", "LNSkinElvui", content, "UIRadioButtonTemplate")
        elvuiBtn:SetPoint("TOPLEFT", 220, y)
        elvuiBtn:SetSize(26, 26)
        f.skinElvui = elvuiBtn
        
        local elvuiLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        elvuiLbl:SetPoint("LEFT", elvuiBtn, "RIGHT", 5, 0)
        elvuiLbl:SetText("ELVUI扁平风格")
        
        -- 设置初始状态
        blizzardBtn:SetChecked(currentSkin == "BLIZZARD")
        elvuiBtn:SetChecked(currentSkin == "ELVUI")
        
        -- 暴雪风格点击事件
        blizzardBtn:SetScript("OnClick", function(self)
            if self:GetChecked() then
                elvuiBtn:SetChecked(false)
                _G.LNuiChatDB.skinStyle = "BLIZZARD"
                -- 通知ChannelBar更新皮肤
                local bar = _G.ChannelBar or _G.LNuiChat
                if bar and bar.SetSkinStyle then
                    bar:SetSkinStyle("BLIZZARD")
                end
            else
                -- 防止取消选中，必须选一个
                self:SetChecked(true)
            end
        end)
        
        -- ELVUI风格点击事件
        elvuiBtn:SetScript("OnClick", function(self)
            if self:GetChecked() then
                blizzardBtn:SetChecked(false)
                _G.LNuiChatDB.skinStyle = "ELVUI"
                -- 通知ChannelBar更新皮肤
                local bar = _G.ChannelBar or _G.LNuiChat
                if bar and bar.SetSkinStyle then
                    bar:SetSkinStyle("ELVUI")
                end
            else
                -- 防止取消选中，必须选一个
                self:SetChecked(true)
            end
        end)
        
        -- 提示文字
        y = y - 25
        local skinHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        skinHint:SetPoint("TOPLEFT", 20, y)
        skinHint:SetText("提示：ELVUI风格采用扁平化设计，适合搭配ELVUI等现代UI使用；暴雪风格保持经典游戏外观")
        
        -- ==================== 布局方向设置 ====================
        y = y - 30
        
        local layoutTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        layoutTitle:SetPoint("TOPLEFT", 16, y)
        layoutTitle:SetText("|cffffd700排列方向|r")
        y = y - 25
        
        -- 获取当前布局设置
        if not _G.LNuiChatDB then _G.LNuiChatDB = {} end
        local currentLayout = _G.LNuiChatDB.layout or "horizontal"
        
        -- 横向排列（默认）
        local horizontalBtn = CreateFrame("CheckButton", "LNLayoutHorizontal", content, "UIRadioButtonTemplate")
        horizontalBtn:SetPoint("TOPLEFT", 20, y)
        horizontalBtn:SetSize(26, 26)
        f.layoutHorizontal = horizontalBtn
        
        local horizontalLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        horizontalLbl:SetPoint("LEFT", horizontalBtn, "RIGHT", 5, 0)
        horizontalLbl:SetText("横向排列（默认）")
        
        -- 竖向排列
        local verticalBtn = CreateFrame("CheckButton", "LNLayoutVertical", content, "UIRadioButtonTemplate")
        verticalBtn:SetPoint("TOPLEFT", 220, y)
        verticalBtn:SetSize(26, 26)
        f.layoutVertical = verticalBtn
        
        local verticalLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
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
        local layoutHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        layoutHint:SetPoint("TOPLEFT", 20, y)
        layoutHint:SetText("提示：竖向排列时聊天条将垂直显示，适合放在屏幕两侧")
        
        -- ==================== 输入框位置设置 ====================
        y = y - 30
        
        local inputAttachTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        inputAttachTitle:SetPoint("TOPLEFT", 16, y)
        inputAttachTitle:SetText("|cffffd700输入框位置|r")
        y = y - 25
        
        -- 获取当前设置
        if not _G.LNuiChatDB then _G.LNuiChatDB = {} end
        local currentAttach = _G.LNuiChatDB.inputAttachTo or "chatframe"
        
        -- 依附于聊天框（默认）
        local attachChatFrameBtn = CreateFrame("CheckButton", "LNInputAttachChatFrame", content, "UIRadioButtonTemplate")
        attachChatFrameBtn:SetPoint("TOPLEFT", 20, y)
        attachChatFrameBtn:SetSize(26, 26)
        f.inputAttachChatFrame = attachChatFrameBtn
        
        local attachChatFrameLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        attachChatFrameLbl:SetPoint("LEFT", attachChatFrameBtn, "RIGHT", 5, 0)
        attachChatFrameLbl:SetText("依附于聊天框（默认）")
        
        -- 依附于聊天条
        local attachChannelBarBtn = CreateFrame("CheckButton", "LNInputAttachChannelBar", content, "UIRadioButtonTemplate")
        attachChannelBarBtn:SetPoint("TOPLEFT", 220, y)
        attachChannelBarBtn:SetSize(26, 26)
        f.inputAttachChannelBar = attachChannelBarBtn
        
        local attachChannelBarLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        attachChannelBarLbl:SetPoint("LEFT", attachChannelBarBtn, "RIGHT", 5, 0)
        attachChannelBarLbl:SetText("依附于聊天条")
        
        -- 设置初始状态
        attachChatFrameBtn:SetChecked(currentAttach == "chatframe")
        attachChannelBarBtn:SetChecked(currentAttach == "channelbar")
        
        -- 依附聊天框按钮点击事件
        attachChatFrameBtn:SetScript("OnClick", function(self)
            if self:GetChecked() then
                attachChannelBarBtn:SetChecked(false)
                _G.LNuiChatDB.inputAttachTo = "chatframe"
                -- 立即更新位置
                if _G.LNuiChat_UpdateInputPosition then
                    _G.LNuiChat_UpdateInputPosition()
                end
                -- 提示
                print("|TInterface/AddOns/LNuiChat/Media/Emotion/laonong:20|t|cff19CCF9[老农聊天条]:|r 输入框已设置为依附于聊天框！")
            else
                -- 防止取消选中，必须选一个
                self:SetChecked(true)
            end
        end)
        
        -- 依附聊天条按钮点击事件
        attachChannelBarBtn:SetScript("OnClick", function(self)
            if self:GetChecked() then
                attachChatFrameBtn:SetChecked(false)
                _G.LNuiChatDB.inputAttachTo = "channelbar"
                -- 立即更新位置
                if _G.LNuiChat_UpdateInputPosition then
                    _G.LNuiChat_UpdateInputPosition()
                end
                -- 提示
                print("|TInterface/AddOns/LNuiChat/Media/Emotion/laonong:20|t|cff19CCF9[老农聊天条]:|r 输入框已设置为依附于聊天条！")
            else
                -- 防止取消选中，必须选一个
                self:SetChecked(true)
            end
        end)
        
        -- 提示文字
        y = y - 25
        local inputAttachHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        inputAttachHint:SetPoint("TOPLEFT", 20, y)
        inputAttachHint:SetText("提示：选择\"依附于聊天条\"后，输入框将跟随聊天条移动，宽度也会与聊天条保持一致")
        
        -- ==================== 缩放设置 ====================
        y = y - 30
        
        local scaleTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        scaleTitle:SetPoint("TOPLEFT", 16, y)
        scaleTitle:SetText("|cffffd700聊天条缩放|r")
        y = y - 25
        
        -- 获取当前缩放设置
        local currentScale = _G.LNuiChatDB.scale or 1
        
        -- 创建单选按钮组
        local scaleButtons = {}
        local scaleOptions = {
            {key = "scale07", value = 0.7, label = "0.7", x = 20},
            {key = "scale10", value = 1, label = "1.0", x = 95},
            {key = "scale13", value = 1.3, label = "1.3", x = 170},
            {key = "scale15", value = 1.5, label = "1.5", x = 245},
            {key = "scale17", value = 1.7, label = "1.7", x = 320},
            {key = "scale20", value = 2, label = "2.0", x = 395},
        }
        
        -- 在同一行创建所有6个选项
        for _, opt in ipairs(scaleOptions) do
            local btn = CreateFrame("CheckButton", "LN" .. opt.key, content, "UIRadioButtonTemplate")
            btn:SetPoint("TOPLEFT", opt.x, y)
            btn:SetSize(22, 22)
            f[opt.key] = btn
            table.insert(scaleButtons, btn)
            
            local lbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            lbl:SetPoint("LEFT", btn, "RIGHT", 3, 0)
            lbl:SetText(opt.label)
            
            -- 设置初始状态
            btn:SetChecked(currentScale == opt.value)
            
            -- 点击事件
            btn:SetScript("OnClick", function(self)
                if self:GetChecked() then
                    -- 取消其他选项
                    for _, otherBtn in ipairs(scaleButtons) do
                        if otherBtn ~= self then
                            otherBtn:SetChecked(false)
                        end
                    end
                    
                    -- 保存设置
                    _G.LNuiChatDB.scale = opt.value
                    
                    -- 应用到聊天条
                    local bar = _G.ChannelBar or _G.LNuiChat
                    if bar and bar.SetBarScale then
                        bar:SetBarScale(opt.value)
                    end
                else
                    -- 防止取消选中，必须选一个
                    self:SetChecked(true)
                end
            end)
        end
        
        -- 提示文字
        y = y - 25
        local scaleHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        scaleHint:SetPoint("TOPLEFT", 20, y)
        scaleHint:SetText("提示：选择适合缩放比例。（缩放后，输入框位置请选择依附于聊天条）")
        
        -- ==================== 配色方案设置 ====================
        y = y - 30
        local colorTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        colorTitle:SetPoint("TOPLEFT", 16, y)
        colorTitle:SetText("|cffffd700配色方案|r")
        y = y - 25
        
        -- 获取当前配色方案
        local currentScheme = _G.LNuiChatDB.colorScheme or "DEFAULT"
        
        -- 默认金色方案（默认选中）
        local defaultBtn = CreateFrame("CheckButton", "LNColorDefault", content, "UIRadioButtonTemplate")
        defaultBtn:SetPoint("TOPLEFT", 20, y)
        defaultBtn:SetSize(26, 26)
        f.colorDefault = defaultBtn
        
        local defaultLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        defaultLbl:SetPoint("LEFT", defaultBtn, "RIGHT", 5, 0)
        defaultLbl:SetText("默认金色（推荐）")
        
        -- 彩色方案
        local colorfulBtn = CreateFrame("CheckButton", "LNColorColorful", content, "UIRadioButtonTemplate")
        colorfulBtn:SetPoint("TOPLEFT", 220, y)
        colorfulBtn:SetSize(26, 26)
        f.colorColorful = colorfulBtn
        
        local colorfulLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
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
        local hint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        hint:SetPoint("TOPLEFT", 20, y)
        hint:SetText("提示：默认金色方案显示效果最佳，彩色方案各频道按钮显示不同颜色")
        
        -- ==================== 密语设置 ====================
        y = y - 30
        
        local whisperTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        whisperTitle:SetPoint("TOPLEFT", 16, y)
        whisperTitle:SetText("|cffffd700密语设置|r")
        y = y - 25
        
        -- 获取当前密语粘性设置
        if not _G.LNuiChatDB.whisperStickyEnabled then
            _G.LNuiChatDB.whisperStickyEnabled = false  -- 默认关闭（取消粘性）
        end
        local stickyEnabled = _G.LNuiChatDB.whisperStickyEnabled
        
        -- 启用粘性复选框
        local stickyCheck = CreateFrame("CheckButton", "LNWhisperSticky", content, "InterfaceOptionsCheckButtonTemplate")
        stickyCheck:SetPoint("TOPLEFT", 20, y)
        stickyCheck:SetSize(24, 24)
        f.whisperStickyCheck = stickyCheck
        
        local stickyLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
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
        local whisperHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        whisperHint:SetPoint("TOPLEFT", 20, y)
        whisperHint:SetText("提示：取消粘性后，每次发送密语后输入框会自动切换回普通频道")
        
        -- ==================== 图标模式设置 ====================
        y = y - 30
        
        local iconModeTitle = content:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        iconModeTitle:SetPoint("TOPLEFT", 16, y)
        iconModeTitle:SetText("|cffffd700显示模式设置|r")
        y = y - 25
        
        -- 获取当前图标模式设置（默认为true）
        local iconModeEnabled = true
        if _G.LNuiChatDB and _G.LNuiChatDB.iconMode ~= nil then
            iconModeEnabled = _G.LNuiChatDB.iconMode
        end
        
        -- 图标模式复选框
        local iconModeCheck = CreateFrame("CheckButton", "LNIconMode", content, "InterfaceOptionsCheckButtonTemplate")
        iconModeCheck:SetPoint("TOPLEFT", 20, y)
        iconModeCheck:SetSize(24, 24)
        f.iconModeCheck = iconModeCheck
        
        local iconModeLbl = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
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
        local iconModeHint = content:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
        iconModeHint:SetPoint("TOPLEFT", 20, y)
        iconModeHint:SetText("提示：关闭后，聊天条将显示纯文字按钮（骰、世、重等将显示为文字）")
        
        -- 重置位置按钮
        y = y - 25
        local resetBtn = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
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
    
    -- 皮肤风格默认为暴雪
    if _G.LNuiChatDB.skinStyle == nil then
        _G.LNuiChatDB.skinStyle = "BLIZZARD"
    end
    
    -- 输入框位置设置，默认为"chatframe"（依附于聊天框）
    if _G.LNuiChatDB.inputAttachTo == nil then
        _G.LNuiChatDB.inputAttachTo = "chatframe"
    end
    
    -- 聊天条缩放默认为1（100%）
    if _G.LNuiChatDB.scale == nil then
        _G.LNuiChatDB.scale = 1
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