U1PLUG["touxiang"] = function()

-- 自定义血条材质路径
local CUSTOM_STATUS_BAR_TEXTURE = "Interface\\AddOns\\LNui\\123.tga"

if not AbbreviateNumbers then
    function AbbreviateNumbers(number, options)
        if type(number) ~= "number" then return tostring(number) end
        if number >= 100000000 then
            return string.format("%.2f亿", number / 100000000)
        elseif number >= 10000 then
            return string.format("%.1f万", number / 10000)
        else
            return tostring(number)
        end
    end
end

if not CreateAbbreviateConfig then
    function CreateAbbreviateConfig(config)
        return config
    end
end

-- 检查是否为秘密值的函数
local function IsSecretValue(text)
    if issecretvalue then
        return issecretvalue(text)
    end
    return text == "" or text == nil
end

-- 安全地获取文本
local function GetSafeText(textObject)
    if not textObject then return nil end

    if not textObject.GetText then return nil end

    local success, text = pcall(textObject.GetText, textObject)
    if not success then
        return nil
    end

    if IsSecretValue(text) then
        return nil
    end
    
    return text
end

local function HandleBlizzardHealthText()
    if not TextStatusBar_Update then return end
    
    local origUpdate = TextStatusBar_Update
    TextStatusBar_Update = function(statusFrame, ...)
        local unit = statusFrame.unit or statusFrame:GetParent().unit

        if statusFrame == PlayerFrame.healthbar or 
           statusFrame == TargetFrame.healthbar or 
           statusFrame == FocusFrame.healthbar or
           statusFrame == TargetFrameToTHealthBar then
            
            local text = statusFrame.TextString
            if text then
                local currentText = GetSafeText(text)

                if currentText == nil then
                    return
                end

                return origUpdate(statusFrame, ...)
            end
        end

        return origUpdate(statusFrame, ...)
    end
    
    -- 初始化时处理现有文字
    C_Timer.After(0.5, function()
        local frames = {
            {frame = PlayerFrame.healthbar, unit = "player"},
            {frame = TargetFrame.healthbar, unit = "target"},
            {frame = FocusFrame.healthbar, unit = "focus"},
            {frame = TargetFrameToTHealthBar, unit = "targettarget"}
        }
        
        for _, data in ipairs(frames) do
            if data.frame and data.frame.TextString then
                local currentText = GetSafeText(data.frame.TextString)
                if currentText == nil then
                    data.frame.TextString:SetText("")
                end
            end
        end
    end)
end

-- === 2. 获取职业颜色 ===
local function GetClassColor(unit)
    if not UnitExists(unit) then return nil end
    
    if UnitIsPlayer(unit) then
        local _, class = UnitClass(unit)
        if class and RAID_CLASS_COLORS[class] then
            return RAID_CLASS_COLORS[class]
        end
    end
    return nil
end

-- === 3. 着色血条（并应用自定义材质） ===
local targetBackgroundTexture = nil

-- 更新目标框体特殊效果（纹理脱色、混合模式、背景、Boss头像）
local function UpdateTargetFrameSpecialEffects()
    local unit = "target"
    if not TargetFrame then return end

    -- 安全获取目标血条及纹理
    local healthBar = TargetFrame.TargetFrameContent and 
                      TargetFrame.TargetFrameContent.TargetFrameContentMain and 
                      TargetFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer and 
                      TargetFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBar
    if not healthBar then return end
    local healthBarTexture = healthBar.HealthBarTexture
    local bossPortrait = TargetFrame.TargetFrameContainer and 
                         TargetFrame.TargetFrameContainer.BossPortraitFrameTexture

    if UnitExists(unit) and UnitIsPlayer(unit) and UnitIsConnected(unit) and not UnitIsDeadOrGhost(unit) then
        local classColor = GetClassColor(unit)
        if classColor then
            local r, g, b = classColor.r, classColor.g, classColor.b

            -- 背景框颜色
            if targetBackgroundTexture then
                targetBackgroundTexture:SetColorTexture(r, g, b, 1)
            end

            -- Boss头像效果
            if bossPortrait then
                bossPortrait:SetAtlas("UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold", 
                                       TextureKitConstants and TextureKitConstants.UseAtlasSize)
                bossPortrait:SetPoint("TOPRIGHT", -11, -8)
                bossPortrait:Show()
                bossPortrait:SetDesaturated(true)
                bossPortrait:SetVertexColor(r, g, b, 1)
            end
        end
    else
        -- Boss头像仅重置颜色和脱色，不还原图集和位置
        if bossPortrait then
            bossPortrait:SetDesaturated(false)
            bossPortrait:SetVertexColor(1, 1, 1, 1)
        end
    end
end

-- === 辅助函数：获取目标的目标血条 ===
local function GetTargetTargetHealthBar()
    -- 优先尝试全局变量（旧版兼容）
    if TargetFrameToTHealthBar then return TargetFrameToTHealthBar end
    
    -- 12.0 新UI路径查找
    if TargetFrame then
        local contextual = TargetFrame.TargetFrameContent and 
                          TargetFrame.TargetFrameContent.TargetFrameContentContextual
        if contextual and contextual.TargetTargetFrame then
            return contextual.TargetTargetFrame.HealthBar or 
                   contextual.TargetTargetFrame.healthbar
        end

        if TargetFrameToT then
            return TargetFrameToT.HealthBar or TargetFrameToT.healthbar
        end
    end
    return nil
end

local function ColorUnitHealthBar(unit)
    if unit == "player" then
        local bar = PlayerFrame.healthbar or PlayerFrame.HealthBar
        local color = GetClassColor("player")
        if bar and color then
            bar:SetStatusBarColor(color.r, color.g, color.b)
            bar:SetStatusBarDesaturated(true)
            -- 应用自定义材质
            bar:SetStatusBarTexture(CUSTOM_STATUS_BAR_TEXTURE)
        end
        
    elseif unit == "target" then
        local bar = TargetFrame.healthbar or TargetFrame.HealthBar
        local color = GetClassColor("target")
        if bar and color then
            bar:SetStatusBarColor(color.r, color.g, color.b)
            bar:SetStatusBarDesaturated(true)
            -- 应用自定义材质
            bar:SetStatusBarTexture(CUSTOM_STATUS_BAR_TEXTURE)
        elseif bar and not color then
            -- 非玩家目标：按关系着色
            local reaction = UnitReaction("target", "player")
            if reaction then
                if reaction >= 5 then bar:SetStatusBarColor(0, 1, 0)     -- 友好
                elseif reaction == 4 then bar:SetStatusBarColor(1, 1, 0) -- 中立
                else bar:SetStatusBarColor(1, 0, 0) end                 -- 敌对
                bar:SetStatusBarDesaturated(true)
                -- 应用自定义材质
                bar:SetStatusBarTexture(CUSTOM_STATUS_BAR_TEXTURE)
            end
        end
        -- 调用目标框体特殊效果
        UpdateTargetFrameSpecialEffects()
        
    elseif unit == "focus" then
        local bar = FocusFrame.healthbar or FocusFrame.HealthBar
        local color = GetClassColor("focus")
        if bar and color then
            bar:SetStatusBarColor(color.r, color.g, color.b)
            bar:SetStatusBarDesaturated(true)
            -- 应用自定义材质
            bar:SetStatusBarTexture(CUSTOM_STATUS_BAR_TEXTURE)
        elseif bar and not color then
            -- 非玩家焦点：按关系着色
            local reaction = UnitReaction("focus", "player")
            if reaction then
                if reaction >= 5 then bar:SetStatusBarColor(0, 1, 0)
                elseif reaction == 4 then bar:SetStatusBarColor(1, 1, 0)
                else bar:SetStatusBarColor(1, 0, 0) end
                bar:SetStatusBarDesaturated(true)
                -- 应用自定义材质
                bar:SetStatusBarTexture(CUSTOM_STATUS_BAR_TEXTURE)
            end
        end
        
    elseif unit == "targettarget" then
        -- 目标的目标处理
        local bar = GetTargetTargetHealthBar()
        if not bar then return end
        
        local color = GetClassColor("targettarget")
        if color then
            -- 是玩家，使用职业颜色
            bar:SetStatusBarColor(color.r, color.g, color.b)
            bar:SetStatusBarDesaturated(true)
            -- 应用自定义材质
            bar:SetStatusBarTexture(CUSTOM_STATUS_BAR_TEXTURE)
        else
            -- 非玩家：按关系着色
            local reaction = UnitReaction("targettarget", "player")
            if reaction then
                if reaction >= 5 then bar:SetStatusBarColor(0, 1, 0)     -- 友好
                elseif reaction == 4 then bar:SetStatusBarColor(1, 1, 0) -- 中立
                else bar:SetStatusBarColor(1, 0, 0) end                 -- 敌对
                bar:SetStatusBarDesaturated(true)
                -- 应用自定义材质
                bar:SetStatusBarTexture(CUSTOM_STATUS_BAR_TEXTURE)
            end
        end
    end
    
    -- 最后再处理文字显示检查（可选，不影响主要功能）
    local bar
    if unit == "player" then
        bar = PlayerFrame.healthbar
    elseif unit == "target" then
        bar = TargetFrame.healthbar
    elseif unit == "focus" then
        bar = FocusFrame.healthbar
    elseif unit == "targettarget" then
        bar = GetTargetTargetHealthBar()
    end
    
    if bar and bar.TextString then
        local currentText = GetSafeText(bar.TextString)

        if currentText == nil then
            return
        end

        if (currentText == "" or currentText == nil) and TextStatusBar_UpdateTextString then
            pcall(TextStatusBar_UpdateTextString, bar)
        end
    end
end

-- === 4. 添加职业图标及点击交易功能 ===
local function AddTradeIconToTargetFrame()
    if not TargetFrame then return end
    
    -- 创建职业图标
    local function CreateClassIcon(parent, scale, ap, rp, x, y)
        local icon = CreateFrame("Button", nil, parent)
        icon:Hide()
        icon:SetWidth(33*scale)
        icon:SetHeight(33*scale)
        icon:SetFrameLevel(parent:GetFrameLevel()+3)
        icon:SetPoint(ap, parent, rp, x, y)

        icon.tex = icon:CreateTexture(nil, "BACKGROUND")
        icon.tex:SetWidth(20*scale)
        icon.tex:SetHeight(20*scale)
        icon.tex:SetTexture("Interface\\TargetingFrame\\UI-Classes-Circles")
        icon.tex:SetPoint("CENTER")

        icon.lay = icon:CreateTexture(nil, "OVERLAY")
        icon.lay:SetWidth(54*scale)
        icon.lay:SetHeight(54*scale)
        icon.lay:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
        icon.lay:SetPoint("TOPLEFT")

        return icon
    end
    
    -- 创建图标
    TargetFrame.icon = CreateClassIcon(TargetFrame, 1, "TOPRIGHT", "TOPRIGHT", -14, -5)
    
    -- 设置点击功能：默认观察，Alt点击交易
    TargetFrame.icon:SetScript("OnClick", function()
        if InCombatLockdown() then return end
        if IsAltKeyDown() then
            InitiateTrade("target")
        else
            InspectUnit("target")
        end
    end)
    
    -- 鼠标提示
    TargetFrame.icon:EnableMouse(true)
    TargetFrame.icon:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("点击观察目标")
        GameTooltip:AddLine("按住 Alt 点击交易", 1, 1, 0)
        GameTooltip:Show()
    end)
    TargetFrame.icon:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
    end)

    hooksecurefunc(TargetFrame, "Update", function(self)
        if not self.icon then return end
        
        if UnitExists(self.unit) and UnitIsPlayer(self.unit) then
            local coord = CLASS_ICON_TCOORDS[select(2, UnitClass(self.unit))]
            if coord then
                self.icon.tex:SetTexCoord(unpack(coord))
                self.icon:Show()
            else
                self.icon:Hide()
            end
        else
            self.icon:Hide()
        end
    end)
end

-- === 5. 主事件处理 ===
local mainFrame = CreateFrame("Frame")
mainFrame:RegisterEvent("PLAYER_LOGIN")
mainFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
mainFrame:RegisterEvent("PLAYER_FOCUS_CHANGED")
mainFrame:RegisterEvent("UNIT_HEALTH")
mainFrame:RegisterEvent("UNIT_MAXHEALTH")
mainFrame:RegisterEvent("UNIT_FACTION")

mainFrame:SetScript("OnEvent", function(self, event, ...)
    local unit = ...
    
    if event == "PLAYER_LOGIN" then
        -- 改进的暴雪文字系统处理
        HandleBlizzardHealthText()
        
        -- 添加点击交易图标
        AddTradeIconToTargetFrame()
        
        -- 创建目标框体背景特效
        if TargetFrame then
            local bgFrame = CreateFrame("Frame", nil, TargetFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBar)
            targetBackgroundTexture = bgFrame:CreateTexture(nil, "BACKGROUND")
            bgFrame:SetAllPoints(TargetFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBar.HealthBarTexture)
            targetBackgroundTexture:SetAllPoints(bgFrame)
            targetBackgroundTexture:SetColorTexture(1, 1, 1, 1)
            bgFrame:SetFrameLevel(TargetFrame:GetFrameLevel()-1)
        end
        
        -- 延迟设置颜色（并自动应用材质）
        C_Timer.After(1, function()
            ColorUnitHealthBar("player")
            
            if UnitExists("target") then
                ColorUnitHealthBar("target")
            end
            
            if UnitExists("focus") then
                ColorUnitHealthBar("focus")
            end
            
            if UnitExists("targettarget") then
                ColorUnitHealthBar("targettarget")
            end

        end)
        
    elseif event == "PLAYER_TARGET_CHANGED" then
        -- 立即更新颜色（材质会自动应用）
        ColorUnitHealthBar("target")
        -- 目标改变时，目标的目标也会改变，立即更新
        ColorUnitHealthBar("targettarget")
        
    elseif event == "PLAYER_FOCUS_CHANGED" then
        -- 立即更新颜色（材质会自动应用）
        ColorUnitHealthBar("focus")
        
    elseif event == "UNIT_FACTION" then
        -- 单位阵营变化时也更新颜色
        unit = ...
        if unit == "target" or unit == "focus" or unit == "targettarget" then
            ColorUnitHealthBar(unit)
        end
        
    elseif (event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH") then
        -- 血量变化时检查是否是我们的单位
        if unit == "player" or unit == "target" or unit == "focus" or unit == "targettarget" then
            -- 立即检查并确保文字显示
            local bar
            if unit == "player" then
                bar = PlayerFrame.healthbar
            elseif unit == "target" then
                bar = TargetFrame.healthbar
            elseif unit == "focus" then
                bar = FocusFrame.healthbar
            elseif unit == "targettarget" then
                bar = GetTargetTargetHealthBar()
            end
            
            if bar and bar.TextString then
                local currentText = GetSafeText(bar.TextString)
                
                -- 安全的检查方式：先判断是否是秘密值
                if currentText == nil then
                    -- 是秘密值，不做任何处理
                    return
                end
                
                -- 不是秘密值，再检查是否为空
                if (currentText == "" or currentText == nil) and TextStatusBar_UpdateTextString then
                    -- 使用pcall防止错误
                    pcall(TextStatusBar_UpdateTextString, bar)
                end
            end
            
            -- 同时更新颜色（材质也会自动应用）
            ColorUnitHealthBar(unit)
        end
    end
end)

-- === 6. Hook框架显示事件 ===
if TargetFrame then
    TargetFrame:HookScript("OnShow", function()
        -- 立即更新颜色（材质会自动应用）
        ColorUnitHealthBar("target")
    end)
end

if FocusFrame then
    FocusFrame:HookScript("OnShow", function()
        -- 立即更新颜色（材质会自动应用）
        ColorUnitHealthBar("focus")
    end)
end

-- Hook目标的目标框架显示事件
local function HookToTFrame()
    local totBar = GetTargetTargetHealthBar()
    if totBar and totBar:GetParent() then
        local totFrame = totBar:GetParent()
        totFrame:HookScript("OnShow", function()
            ColorUnitHealthBar("targettarget")
        end)
    end
    
    -- 同时尝试Hook TargetFrameToT（如果存在）
    if TargetFrameToT then
        TargetFrameToT:HookScript("OnShow", function()
            ColorUnitHealthBar("targettarget")
        end)
    end
end

-- 延迟Hook ToT框架
C_Timer.After(1.5, HookToTFrame)

-- Hook鼠标悬浮事件
local function HookMouseEvents(frame)
    if not frame then return end
    
    frame:HookScript("OnEnter", function()
        -- 立即检查文字
        local bar = frame.healthbar or frame.HealthBar
        if bar and bar.TextString then
            local currentText = GetSafeText(bar.TextString)
            
            -- 安全的检查方式：先判断是否是秘密值
            if currentText == nil then
                return
            end
            
            if (currentText == "" or currentText == nil) and TextStatusBar_UpdateTextString then
                -- 使用pcall防止错误
                pcall(TextStatusBar_UpdateTextString, bar)
            end
        end
    end)
end

-- 立即挂钩鼠标事件
HookMouseEvents(PlayerFrame)
HookMouseEvents(TargetFrame)
HookMouseEvents(FocusFrame)

-- ========== 血量简写以万为单位 ==========
local numberFormatConfig = CreateAbbreviateConfig({
    {
        breakpoint = 1e10,      -- 123亿 1234亿
        abbreviation = LOCALE_zhCN and "亿" or "億",
        significandDivisor = 1e8,
        fractionDivisor = 1,
        abbreviationIsGlobal = false
    },
    {
        breakpoint = 1e9,       -- 12.3亿
        abbreviation = LOCALE_zhCN and "億" or "億",
        significandDivisor = 1e7,
        fractionDivisor = 10,
        abbreviationIsGlobal = false
    },
    {
        breakpoint = 1e8,       -- 1.23亿
        abbreviation = LOCALE_zhCN and "亿" or "億",
        significandDivisor = 1e6,
        fractionDivisor = 100,
        abbreviationIsGlobal = false
    },
    {
        breakpoint = 1e7,       -- 1234万
        abbreviation = LOCALE_zhCN and "万" or "萬",
        significandDivisor = 1e4,
        fractionDivisor = 1,
        abbreviationIsGlobal = false
    },
    {
        breakpoint = 1e4,       -- 1.2万 12.3万 123.4万
        abbreviation = LOCALE_zhCN and "万" or "萬",
        significandDivisor = 1e3,
        fractionDivisor = 10,
        abbreviationIsGlobal = false
    },
    {
        breakpoint = 1,
        abbreviation = "",
        significandDivisor = 1,
        fractionDivisor = 1,
        abbreviationIsGlobal = false
    },
})

local numberAbbrevOptions = {config = numberFormatConfig}

-- === 辅助函数：获取正确的框架引用 ===
local function GetTargetHealthBar()
    -- 优先尝试全局变量（旧版兼容）
    if TargetFrameHealthBar then return TargetFrameHealthBar end
    
    -- 12.0 新UI路径查找
    if TargetFrame and TargetFrame.TargetFrameContent then
        local main = TargetFrame.TargetFrameContent.TargetFrameContentMain
        if main and main.HealthBarsContainer then
            return main.HealthBarsContainer.HealthBar
        end
    end
    return nil
end

local function GetTargetManaBar()
    if TargetFrameManaBar then return TargetFrameManaBar end
    
    if TargetFrame and TargetFrame.TargetFrameContent then
        local main = TargetFrame.TargetFrameContent.TargetFrameContentMain
        if main and main.HealthBarsContainer then
            return main.HealthBarsContainer.ManaBar or main.ManaBar
        end
    end
    return nil
end

local function GetFocusHealthBar()
    if FocusFrameHealthBar then return FocusFrameHealthBar end
    
    if FocusFrame and FocusFrame.TargetFrameContent then
        local main = FocusFrame.TargetFrameContent.TargetFrameContentMain
        if main and main.HealthBarsContainer then
            return main.HealthBarsContainer.HealthBar
        end
    end
    return nil
end

local function GetFocusManaBar()
    if FocusFrameManaBar then return FocusFrameManaBar end
    
    if FocusFrame and FocusFrame.TargetFrameContent then
        local main = FocusFrame.TargetFrameContent.TargetFrameContentMain
        if main and main.HealthBarsContainer then
            return main.HealthBarsContainer.ManaBar or main.ManaBar
        end
    end
    return nil
end

-- === 新增：获取玩家法力条 ===
local function GetPlayerManaBar()
    if PlayerFrameManaBar then return PlayerFrameManaBar end
    
    -- 新版 UI 路径查找
    if PlayerFrame and PlayerFrame.PlayerFrameContent then
        local main = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain
        if main then
            -- 尝试多种可能的路径
            if main.ManaBarArea and main.ManaBarArea.ManaBar then
                return main.ManaBarArea.ManaBar
            end
            if main.HealthBarsContainer and main.HealthBarsContainer.ManaBar then
                return main.HealthBarsContainer.ManaBar
            end
            if main.ManaBar then
                return main.ManaBar
            end
        end
    end
    return nil
end

-- === 核心函数：格式化"当前值/最大值" ===
local function FormatHealthValue(current, max)
    if not current or not max then return nil end
    
    local success1, currentStr = pcall(AbbreviateNumbers, current, numberAbbrevOptions)
    local success2, maxStr = pcall(AbbreviateNumbers, max, numberAbbrevOptions)
    
    if success1 and success2 then
        return currentStr .. "/" .. maxStr
    end
    return nil
end

-- === 核心函数：只格式化当前值 ===
local function FormatCurrentValue(current)
    if not current then return nil end
    local success, currentStr = pcall(AbbreviateNumbers, current, numberAbbrevOptions)
    return success and currentStr or tostring(current)
end

-- === 获取显示模式 ===
local function GetDisplayMode()
    return GetCVar("statusTextDisplay") or "NUMERIC"
end

-- === 安全获取血量值 ===
local function GetHealthValues(unit)
    if not unit then return nil, nil end
    local current = UnitHealth(unit)
    local max = UnitHealthMax(unit)
    if type(current) == "number" and type(max) == "number" then
        return current, max
    end
    return nil, nil
end

-- === 安全获取能量值 ===
local function GetPowerValues(unit)
    if not unit then return nil, nil, nil end
    local powerType = UnitPowerType(unit)
    local current = UnitPower(unit, powerType)
    local max = UnitPowerMax(unit, powerType)
    if type(current) == "number" and type(max) == "number" then
        return current, max, powerType
    end
    return nil, nil, powerType
end

-- === 更新血量文字 ===
local function UpdateHealthText(statusBar)
    if not statusBar or not statusBar.unit then return end
    
    local unit = statusBar.unit
    
    -- 处理死亡和鬼魂状态
    if UnitIsDead(unit) or UnitIsGhost(unit) then
        if statusBar.TextString then statusBar.TextString:SetText("") end
        if statusBar.RightText then statusBar.RightText:SetText("") end
        return
    end
    
    local mode = GetDisplayMode()
    if mode == "PERCENT" then return end
    
    local current, max = GetHealthValues(unit)
    if not current or not max then return end
    
    if mode == "BOTH" then
        local formattedCurrent = FormatCurrentValue(current)
        if statusBar.RightText then
            statusBar.RightText:SetText(formattedCurrent)
        end
    else
        local formattedValue = FormatHealthValue(current, max)
        if formattedValue then
            if statusBar.TextString then
                statusBar.TextString:SetText(formattedValue)
            end
            if statusBar.RightText then
                statusBar.RightText:SetText(formattedValue)
            end
        end
    end
end

-- === 更新能量文字 ===
local function UpdatePowerText(statusBar)
    if not statusBar or not statusBar.unit then return end
    
    local unit = statusBar.unit
    local mode = GetDisplayMode()
    if mode == "PERCENT" then return end
    
    local current, max, powerType = GetPowerValues(unit)
    if not current then return end
    
    local isMana = (powerType == 0)
    
    if mode == "BOTH" then
        -- BOTH 模式：TextString 通常是百分比，RightText 是数值
        -- 所有资源类型（法力/怒气/能量等）都进行简化
        if statusBar.RightText then
            local formattedCurrent = FormatCurrentValue(current)
            statusBar.RightText:SetText(formattedCurrent)
        end
        -- 使用 GetSafeText 安全获取文本，避免 secret value 错误
        if statusBar.TextString then
            local text = GetSafeText(statusBar.TextString)
            if text and not text:find("%%") then
                -- 不是百分比，说明是数值，也要简化
                local formattedCurrent = FormatCurrentValue(current)
                statusBar.TextString:SetText(formattedCurrent)
            end
        end
    else
        -- NUMERIC 模式
        if isMana then
            -- 法力值：显示 当前/最大
            local formattedValue = FormatHealthValue(current, max)
            local displayText = formattedValue or tostring(current)
            
            if statusBar.TextString then
                statusBar.TextString:SetText(displayText)
            end
            if statusBar.RightText then
                statusBar.RightText:SetText(displayText)
            end
        else
            -- 怒气/能量/符文等非法力资源：只简化当前值
            local formattedCurrent = FormatCurrentValue(current)
            if statusBar.TextString then
                statusBar.TextString:SetText(formattedCurrent)
            end
            if statusBar.RightText then
                statusBar.RightText:SetText("")
            end
        end
    end
end

-- === 血条 Hook 函数 ===
local function HookHealthBar(statusBar, unit)
    if not statusBar or statusBar._touxiangshuzhi_hooked then return end
    statusBar._touxiangshuzhi_hooked = true

    if not statusBar.unit and unit then
        statusBar.unit = unit
    end
    
    statusBar:HookScript("OnUpdate", function(self)
        UpdateHealthText(self)
    end)
end

-- === 能量条 Hook 函数 ===
local function HookPowerBar(statusBar, unit)
    if not statusBar or statusBar._touxiangpower_hooked then return end
    statusBar._touxiangpower_hooked = true

    if not statusBar.unit and unit then
        statusBar.unit = unit
    end
    
    statusBar:HookScript("OnUpdate", function(self)
        UpdatePowerText(self)
    end)
end

-- === 兼容旧调用：Hook状态条（自动识别类型）===
local function HookStatusBar(statusBar, unit)
    -- 通过名称或属性判断是血条还是能量条
    local name = statusBar:GetName() or ""
    if name:find("Mana") or name:find("Power") or statusBar.powerType then
        HookPowerBar(statusBar, unit)
    else
        HookHealthBar(statusBar, unit)
    end
end

-- === 手动更新目标框架（使用动态查找）===
local function UpdateTargetFrame()
    local healthBar = GetTargetHealthBar()
    local manaBar = GetTargetManaBar()
    
    if healthBar then UpdateHealthText(healthBar) end
    if manaBar then UpdatePowerText(manaBar) end
    
    -- 焦点框架
    local focusHealth = GetFocusHealthBar()
    local focusMana = GetFocusManaBar()
    
    if focusHealth then UpdateHealthText(focusHealth) end
    if focusMana then UpdatePowerText(focusMana) end
    
    -- 目标的目标框架（通常没有法力条，只更新血条）
    local totBar = GetTargetTargetHealthBar()
    if totBar then UpdateHealthText(totBar) end
end

-- === 注册Hook（保留原有全局Hook作为后备）===
if UnitFrameHealthBar_OnUpdate then
    hooksecurefunc("UnitFrameHealthBar_OnUpdate", UpdateHealthText)
end
if UnitFrameManaBar_OnUpdate then
    hooksecurefunc("UnitFrameManaBar_OnUpdate", UpdatePowerText)
end

-- === 事件处理框架 ===
local healthTextFrame = CreateFrame("Frame")
healthTextFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
healthTextFrame:RegisterEvent("PLAYER_FOCUS_CHANGED")
healthTextFrame:RegisterEvent("PLAYER_TALENT_UPDATE")           -- 新增：天赋切换
healthTextFrame:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")   -- 新增：天赋切换
healthTextFrame:RegisterEvent("UNIT_HEALTH")
healthTextFrame:RegisterEvent("UNIT_MAXHEALTH")
healthTextFrame:RegisterEvent("UNIT_POWER_UPDATE")
healthTextFrame:SetScript("OnEvent", function(self, event, unit)
    if event == "PLAYER_TARGET_CHANGED" then
        -- 目标切换时立即更新
        UpdateTargetFrame()
        
        -- 确保Hook目标框架（使用动态查找）
        local healthBar = GetTargetHealthBar()
        local manaBar = GetTargetManaBar()
        
        -- 血条和能量条分别使用对应的Hook函数
        if healthBar then HookHealthBar(healthBar, "target") end
        if manaBar then HookPowerBar(manaBar, "target") end
        
        -- 同时Hook目标的目标血条
        local totBar = GetTargetTargetHealthBar()
        if totBar then HookHealthBar(totBar, "targettarget") end
        
    elseif event == "PLAYER_FOCUS_CHANGED" then
        local healthBar = GetFocusHealthBar()
        local manaBar = GetFocusManaBar()
        
        -- 血条和能量条分别使用对应的Hook函数
        if healthBar then HookHealthBar(healthBar, "focus") end
        if manaBar then HookPowerBar(manaBar, "focus") end
        
    elseif event == "PLAYER_TALENT_UPDATE" or event == "ACTIVE_TALENT_GROUP_CHANGED" then
        -- 天赋切换时重新Hook玩家法力条（资源类型可能改变）
        local playerManaBar = GetPlayerManaBar()
        if playerManaBar then 
            HookPowerBar(playerManaBar, "player")
            UpdatePowerText(playerManaBar)
        end
        
    elseif event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" or event == "UNIT_POWER_UPDATE" then
        -- 血量或能量变化时更新对应框架
        if unit == "target" then
            local healthBar = GetTargetHealthBar()
            local manaBar = GetTargetManaBar()
            if healthBar then UpdateHealthText(healthBar) end
            if manaBar then UpdatePowerText(manaBar) end
            
        elseif unit == "focus" then
            local healthBar = GetFocusHealthBar()
            local manaBar = GetFocusManaBar()
            if healthBar then UpdateHealthText(healthBar) end
            if manaBar then UpdatePowerText(manaBar) end
            
        elseif unit == "targettarget" then
            -- 目标的目标血量更新
            local totBar = GetTargetTargetHealthBar()
            if totBar then UpdateHealthText(totBar) end
            
        elseif unit == "player" then
            -- 玩家血量更新
            if PlayerFrameHealthBar then 
                UpdateHealthText(PlayerFrameHealthBar) 
            end
            -- 玩家法力更新
            local playerManaBar = GetPlayerManaBar()
            if playerManaBar then 
                UpdatePowerText(playerManaBar) 
            end
        end
    end
end)

-- === 初始化时立即应用 ===
local initFrame = CreateFrame("Frame")
initFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
initFrame:SetScript("OnEvent", function(self, event)
    -- 使用延迟确保所有框架已完全初始化
    C_Timer.After(2, function()
        -- Hook玩家血量条
        if PlayerFrameHealthBar then 
            HookHealthBar(PlayerFrameHealthBar, "player") 
        end
        
        -- Hook玩家法力条 - 使用动态查找
        local playerManaBar = GetPlayerManaBar()
        if playerManaBar then 
            HookPowerBar(playerManaBar, "player") 
            -- 立即更新一次
            UpdatePowerText(playerManaBar)
        end
        
        -- 立即更新目标（如果已有目标）
        UpdateTargetFrame()
        
        -- 如果已有目标，确保Hook
        if UnitExists("target") then
            local healthBar = GetTargetHealthBar()
            local manaBar = GetTargetManaBar()
            if healthBar then HookHealthBar(healthBar, "target") end
            if manaBar then HookPowerBar(manaBar, "target") end
            
            -- Hook目标的目标
            local totBar = GetTargetTargetHealthBar()
            if totBar then HookHealthBar(totBar, "targettarget") end
        end
        
        -- 如果已有焦点，确保Hook
        if UnitExists("focus") then
            local healthBar = GetFocusHealthBar()
            local manaBar = GetFocusManaBar()
            if healthBar then HookHealthBar(healthBar, "focus") end
            if manaBar then HookPowerBar(manaBar, "focus") end
        end
    end)
    
    -- 只需要执行一次
    initFrame:UnregisterEvent("PLAYER_ENTERING_WORLD")
end)

----------------------
------ 一些小修改 -------
----------------------
-- 隐藏玩家头像伤害治疗数字
if PlayerFrame and PlayerFrame.PlayerFrameContent and PlayerFrame.PlayerFrameContent.PlayerFrameContentMain then
    local hitIndicator = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HitIndicator
    if hitIndicator then
        hitIndicator:Hide()
        hitIndicator.Show = function() end
    end
end

if PetHitIndicator then
    PetHitIndicator:Hide()
    PetHitIndicator.Show = function() end
end

-- 隐藏休息区动画（框体边缘闪光和Z字形动画效果）
if PlayerFrame_UpdateStatus then
    hooksecurefunc("PlayerFrame_UpdateStatus", function()
        if PlayerFrame and PlayerFrame.PlayerFrameContent and PlayerFrame.PlayerFrameContent.PlayerFrameContentMain then
            local statusTexture = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.StatusTexture
            if statusTexture then
                statusTexture:Hide()
            end
        end
    end)
end

-- 隐藏目标框体名字下的蓝色背景颜色
if TargetFrame and TargetFrame.TargetFrameContent and TargetFrame.TargetFrameContent.TargetFrameContentMain then
    local repColor = TargetFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor
    if repColor then
        repColor:Hide()
    end
end

-- 隐藏宠物头像血量数字
local petFrame = CreateFrame("Frame")
petFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
petFrame:RegisterEvent("CVAR_UPDATE")
petFrame:SetScript("OnEvent", function()
    C_Timer.After(0.1, function()
        local texts = {PetFrameHealthBarTextRight, PetFrameHealthBarText}
        
        for _, text in ipairs(texts) do
            if text and text:IsObjectType("FontString") then
                text:Hide()
                hooksecurefunc(text, "Show", function() text:Hide() end)
                hooksecurefunc(text, "SetShown", function(self, shown)
                    if shown then self:Hide() end
                end)
            end
        end
    end)
end)

end