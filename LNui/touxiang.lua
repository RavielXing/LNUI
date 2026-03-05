U1PLUG["touxiang"] = function()

-- ==========================================
-- 配置区域
-- ==========================================
local CUSTOM_STATUS_BAR_TEXTURE = "Interface\\AddOns\\LNui\\123.tga"

-- ==========================================
-- 工具函数：安全文本获取（适配12.0秘密值机制）
-- ==========================================
local function IsSecretValue(text)
    if issecretvalue then
        return issecretvalue(text)
    end
    -- 12.0 备用检测：空字符串、nil、或特定加密标记
    return text == "" or text == nil or text == "??" or text == "??? "
end

local function GetSafeText(textObject)
    if not textObject or not textObject.GetText then return nil end
    
    local success, text = pcall(textObject.GetText, textObject)
    if not success then return nil end
    
    -- 12.0 增强检测：处理可能的表类型返回值
    if type(text) == "table" then return nil end
    if IsSecretValue(text) then return nil end
    
    return text
end

-- ==========================================
-- 工具函数：获取职业颜色（12.0兼容）
-- ==========================================
local function GetClassColor(unit)
    if not UnitExists(unit) then return nil end
    
    if UnitIsPlayer(unit) then
        local _, class = UnitClass(unit)
        -- 12.0 使用新的颜色获取方式
        if class then
            local color = C_ClassColor.GetClassColor(class)
            if color then return color end
            -- 备用方案
            if RAID_CLASS_COLORS and RAID_CLASS_COLORS[class] then
                return RAID_CLASS_COLORS[class]
            end
        end
    end
    return nil
end

-- ==========================================
-- 工具函数：安全设置血条颜色和材质
-- ==========================================
local function SafeSetStatusBarColor(bar, r, g, b, a)
    if not bar or not bar.SetStatusBarColor then return end
    if InCombatLockdown() then return end -- 12.0 战斗保护增强
    
    local success = pcall(function()
        bar:SetStatusBarColor(r, g, b, a or 1)
    end)
    return success
end

local function SafeSetStatusBarTexture(bar, texture)
    if not bar or not bar.SetStatusBarTexture then return end
    if InCombatLockdown() then return end
    
    local success = pcall(function()
        bar:SetStatusBarTexture(texture)
    end)
    return success
end

-- ==========================================
-- 1. 暴雪文字系统处理（12.0 优化版）
-- ==========================================
local function HandleBlizzardHealthText()
    if not TextStatusBar_Update then return end
    
    local origUpdate = TextStatusBar_Update
    TextStatusBar_Update = function(statusFrame, ...)
        -- 12.0 安全检查：确保 statusFrame 有效
        if not statusFrame or statusFrame:IsForbidden() then 
            return origUpdate(statusFrame, ...) 
        end
        
        local unit = statusFrame.unit
        if not unit and statusFrame.GetParent then
            local parent = statusFrame:GetParent()
            if parent then
                unit = parent.unit
            end
        end
        
        -- 只处理特定框体
        local isOurFrame = statusFrame == PlayerFrame.healthbar or 
                          statusFrame == TargetFrame.healthbar or 
                          statusFrame == FocusFrame.healthbar
        
        if isOurFrame then
            local text = statusFrame.TextString
            if text then
                local currentText = GetSafeText(text)
                
                -- 如果是秘密值，跳过更新但不清空
                if currentText == nil then
                    return
                end
            end
        end
        
        return origUpdate(statusFrame, ...)
    end
    
    -- 延迟初始化
    C_Timer.After(0.5, function()
        local frames = {
            {frame = PlayerFrame.healthbar, unit = "player"},
            {frame = TargetFrame.healthbar, unit = "target"},
            {frame = FocusFrame.healthbar, unit = "focus"}
        }
        
        for _, data in ipairs(frames) do
            if data.frame and data.frame.TextString then
                local currentText = GetSafeText(data.frame.TextString)
                if currentText == nil then
                    -- 12.0 安全清空
                    pcall(function() data.frame.TextString:SetText("") end)
                end
            end
        end
    end)
end

-- ==========================================
-- 2. 目标框体特效（12.0 结构适配）
-- ==========================================
local targetBackgroundTexture = nil

-- 12.0 新的框体路径获取
local function GetTargetHealthBar()
    -- 尝试 12.0 新路径
    if TargetFrame and TargetFrame.TargetFrameContent then
        local content = TargetFrame.TargetFrameContent.TargetFrameContentMain
        if content and content.HealthBarsContainer then
            return content.HealthBarsContainer.HealthBar
        end
    end
    -- 备用路径
    return TargetFrame and (TargetFrame.healthbar or TargetFrame.HealthBar)
end

local function GetTargetBossPortrait()
    if TargetFrame and TargetFrame.TargetFrameContainer then
        return TargetFrame.TargetFrameContainer.BossPortraitFrameTexture
    end
    return nil
end

local function UpdateTargetFrameSpecialEffects()
    local unit = "target"
    local healthBar = GetTargetHealthBar()
    if not healthBar then return end
    
    local healthBarTexture = healthBar.HealthBarTexture or healthBar:GetStatusBarTexture()
    local bossPortrait = GetTargetBossPortrait()

    if UnitExists(unit) and UnitIsPlayer(unit) and UnitIsConnected(unit) and not UnitIsDeadOrGhost(unit) then
        local classColor = GetClassColor(unit)
        if classColor then
            local r, g, b = classColor.r, classColor.g, classColor.b

            -- 背景颜色
            if targetBackgroundTexture then
                pcall(function()
                    targetBackgroundTexture:SetColorTexture(r, g, b, 1)
                end)
            end

            -- Boss头像效果
            if bossPortrait then
                pcall(function()
                    -- 12.0 使用 TextureKitConstants 或备用方案
                    local useAtlasSize = TextureKitConstants and TextureKitConstants.UseAtlasSize or true
                    bossPortrait:SetAtlas("UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold", useAtlasSize)
                    bossPortrait:SetPoint("TOPRIGHT", -11, -8)
                    bossPortrait:Show()
                    bossPortrait:SetDesaturated(true)
                    bossPortrait:SetVertexColor(r, g, b, 1)
                end)
            end
        end
    else
        -- 重置Boss头像
        if bossPortrait then
            pcall(function()
                bossPortrait:SetDesaturated(false)
                bossPortrait:SetVertexColor(1, 1, 1, 1)
            end)
        end
    end
end

-- ==========================================
-- 3. 着色血条（12.0 安全版）
-- ==========================================
local function ColorUnitHealthBar(unit)
    if not unit then return end
    
    local bar
    if unit == "player" then
        bar = PlayerFrame.healthbar or PlayerFrame.HealthBar
    elseif unit == "target" then
        bar = GetTargetHealthBar()
    elseif unit == "focus" then
        bar = FocusFrame.healthbar or FocusFrame.HealthBar
    end
    
    if not bar then return end
    
    local color = GetClassColor(unit)
    
    if color then
        SafeSetStatusBarColor(bar, color.r, color.g, color.b)
        -- 12.0 使用安全调用设置去饱和
        pcall(function() bar:SetStatusBarDesaturated(true) end)
        SafeSetStatusBarTexture(bar, CUSTOM_STATUS_BAR_TEXTURE)
    else
        -- 非玩家：按关系着色
        local reaction = UnitReaction(unit, "player")
        if reaction then
            local r, g, b
            if reaction >= 5 then 
                r, g, b = 0, 1, 0      -- 友好
            elseif reaction == 4 then 
                r, g, b = 1, 1, 0      -- 中立
            else 
                r, g, b = 1, 0, 0      -- 敌对
            end
            
            SafeSetStatusBarColor(bar, r, g, b)
            pcall(function() bar:SetStatusBarDesaturated(true) end)
            SafeSetStatusBarTexture(bar, CUSTOM_STATUS_BAR_TEXTURE)
        end
    end
    
    -- 目标特殊效果
    if unit == "target" then
        UpdateTargetFrameSpecialEffects()
    end
    
    -- 文字显示检查
    local textBar = (unit == "player" and PlayerFrame.healthbar) or
                    (unit == "target" and TargetFrame.healthbar) or
                    (unit == "focus" and FocusFrame.healthbar)
    
    if textBar and textBar.TextString then
        local currentText = GetSafeText(textBar.TextString)
        
        if currentText == nil then
            return -- 秘密值，不处理
        end
        
        if (currentText == "" or currentText == nil) and TextStatusBar_UpdateTextString then
            pcall(TextStatusBar_UpdateTextString, textBar)
        end
    end
end

-- ==========================================
-- 4. 职业图标及点击交易（12.0 安全版）
-- ==========================================
local function AddTradeIconToTargetFrame()
    if not TargetFrame then return end
    
    -- 避免重复创建
    if TargetFrame.touxiangClassIcon then return end
    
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
    local icon = CreateClassIcon(TargetFrame, 1, "TOPRIGHT", "TOPRIGHT", -14, -5)
    TargetFrame.touxiangClassIcon = icon  -- 使用唯一命名避免冲突
    
    -- 12.0 增强战斗保护
    icon:SetScript("OnClick", function()
        if InCombatLockdown() then 
            UIErrorsFrame:AddMessage("战斗中无法执行此操作", 1.0, 0.1, 0.1, 1.0)
            return 
        end
        
        if IsAltKeyDown() then
            -- 12.0 安全检查
            if UnitExists("target") and UnitIsPlayer("target") then
                InitiateTrade("target")
            end
        else
            InspectUnit("target")
        end
    end)
    
    -- 鼠标提示
    icon:EnableMouse(true)
    icon:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("点击观察目标")
        GameTooltip:AddLine("按住 Alt 点击交易", 1, 1, 0)
        GameTooltip:Show()
    end)
    icon:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
    end)
    
    -- Hook 更新函数
    hooksecurefunc(TargetFrame, "Update", function(self)
        if not self.touxiangClassIcon then return end
        
        if UnitExists(self.unit) and UnitIsPlayer(self.unit) then
            local _, class = UnitClass(self.unit)
            local coord = CLASS_ICON_TCOORDS[class]
            if coord then
                self.touxiangClassIcon.tex:SetTexCoord(unpack(coord))
                self.touxiangClassIcon:Show()
            else
                self.touxiangClassIcon:Hide()
            end
        else
            self.touxiangClassIcon:Hide()
        end
    end)
end

-- ==========================================
-- 5. 主事件处理（12.0 优化）
-- ==========================================
local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
eventFrame:RegisterEvent("PLAYER_FOCUS_CHANGED")
eventFrame:RegisterEvent("UNIT_HEALTH")
eventFrame:RegisterEvent("UNIT_MAXHEALTH")
eventFrame:RegisterEvent("UNIT_FACTION")

-- 12.0 新增：单位显示更新事件
if C_EventUtils and C_EventUtils.IsEventValid("UNIT_AURA") then
    eventFrame:RegisterEvent("UNIT_AURA")
end

eventFrame:SetScript("OnEvent", function(self, event, ...)
    local unit = ...
    
    if event == "PLAYER_LOGIN" then
        HandleBlizzardHealthText()
        AddTradeIconToTargetFrame()
        
        -- 创建目标框体背景特效（12.0 安全路径）
        if TargetFrame then
            local targetHealthBar = GetTargetHealthBar()
            if targetHealthBar then
                local bgFrame = CreateFrame("Frame", nil, targetHealthBar)
                targetBackgroundTexture = bgFrame:CreateTexture(nil, "BACKGROUND")
                
                local texture = targetHealthBar.HealthBarTexture or targetHealthBar:GetStatusBarTexture()
                if texture then
                    bgFrame:SetAllPoints(texture)
                    targetBackgroundTexture:SetAllPoints(bgFrame)
                    targetBackgroundTexture:SetColorTexture(1, 1, 1, 1)
                    bgFrame:SetFrameLevel(TargetFrame:GetFrameLevel()-1)
                end
            end
        end
        
        -- 延迟初始化
        C_Timer.After(1, function()
            ColorUnitHealthBar("player")
            if UnitExists("target") then ColorUnitHealthBar("target") end
            if UnitExists("focus") then ColorUnitHealthBar("focus") end
        end)
        
    elseif event == "PLAYER_TARGET_CHANGED" then
        ColorUnitHealthBar("target")
        
    elseif event == "PLAYER_FOCUS_CHANGED" then
        ColorUnitHealthBar("focus")
        
    elseif event == "UNIT_FACTION" then
        if unit == "target" or unit == "focus" then
            ColorUnitHealthBar(unit)
        end
        
    elseif event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" then
        if unit == "player" or unit == "target" or unit == "focus" then
            local bar = (unit == "player" and PlayerFrame.healthbar) or
                       (unit == "target" and TargetFrame.healthbar) or
                       (unit == "focus" and FocusFrame.healthbar)
            
            if bar and bar.TextString then
                local currentText = GetSafeText(bar.TextString)
                if currentText == nil then return end
                
                if (currentText == "" or currentText == nil) and TextStatusBar_UpdateTextString then
                    pcall(TextStatusBar_UpdateTextString, bar)
                end
            end
        end
    end
end)

-- ==========================================
-- 6. 框架显示事件（12.0 安全版）
-- ==========================================
local function SafeHookScript(frame, scriptType, handler)
    if not frame or not frame.HookScript then return end
    if frame:IsForbidden() then return end
    
    pcall(function()
        frame:HookScript(scriptType, handler)
    end)
end

if TargetFrame then
    SafeHookScript(TargetFrame, "OnShow", function()
        ColorUnitHealthBar("target")
    end)
end

if FocusFrame then
    SafeHookScript(FocusFrame, "OnShow", function()
        ColorUnitHealthBar("focus")
    end)
end

-- 鼠标悬浮事件
local function HookMouseEvents(frame)
    if not frame then return end
    
    SafeHookScript(frame, "OnEnter", function()
        local bar = frame.healthbar or frame.HealthBar
        if bar and bar.TextString then
            local currentText = GetSafeText(bar.TextString)
            if currentText == nil then return end
            
            if (currentText == "" or currentText == nil) and TextStatusBar_UpdateTextString then
                pcall(TextStatusBar_UpdateTextString, bar)
            end
        end
    end)
end

HookMouseEvents(PlayerFrame)
HookMouseEvents(TargetFrame)
HookMouseEvents(FocusFrame)

-- ==========================================
-- 7. 小修改（12.0 安全版）
-- ==========================================

-- 隐藏玩家头像伤害治疗数字
local function HideHitIndicator()
    -- 12.0 多重路径检查
    local indicators = {
        PlayerFrame and PlayerFrame.PlayerFrameContent and PlayerFrame.PlayerFrameContent.PlayerFrameContentMain and 
            PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HitIndicator,
        PlayerFrame and PlayerFrame.HitIndicator
    }
    
    for _, indicator in ipairs(indicators) do
        if indicator then
            pcall(function()
                indicator:Hide()
                indicator.Show = function() end
            end)
        end
    end
    
    -- 宠物
    if PetHitIndicator then
        pcall(function()
            PetHitIndicator:Hide()
            PetHitIndicator.Show = function() end
        end)
    end
end

-- 隐藏休息区动画
local function HideRestingAnimation()
    hooksecurefunc("PlayerFrame_UpdateStatus", function()
        -- 12.0 安全路径
        if PlayerFrame and PlayerFrame.PlayerFrameContent and 
           PlayerFrame.PlayerFrameContent.PlayerFrameContentMain and 
           PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.StatusTexture then
            PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.StatusTexture:Hide()
        end
    end)
end

-- 隐藏目标框体名字下的蓝色背景
local function HideReputationColor()
    if TargetFrame and TargetFrame.TargetFrameContent and 
       TargetFrame.TargetFrameContent.TargetFrameContentMain and 
       TargetFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor then
        TargetFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor:Hide()
    end
end

-- 隐藏宠物头像血量数字
local function HidePetHealthText()
    local petFrame = CreateFrame("Frame")
    petFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
    petFrame:RegisterEvent("CVAR_UPDATE")
    petFrame:SetScript("OnEvent", function()
        C_Timer.After(0.1, function()
            local texts = {PetFrameHealthBarTextRight, PetFrameHealthBarText}
            
            for _, text in ipairs(texts) do
                if text and text:IsObjectType("FontString") then
                    pcall(function()
                        text:Hide()
                        hooksecurefunc(text, "Show", function() text:Hide() end)
                        hooksecurefunc(text, "SetShown", function(self, shown)
                            if shown then self:Hide() end
                        end)
                    end)
                end
            end
        end)
    end)
end

-- 执行小修改
HideHitIndicator()
HideRestingAnimation()
HideReputationColor()
HidePetHealthText()

end