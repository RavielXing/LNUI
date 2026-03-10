U1PLUG["touxiang"] = function()

-- 自定义血条材质路径
local CUSTOM_STATUS_BAR_TEXTURE = "Interface\\AddOns\\LNui\\123.tga"

-- 检查是否为秘密值的函数
local function IsSecretValue(text)
    -- 如果存在issecretvalue函数，使用它来判断
    if issecretvalue then
        return issecretvalue(text)
    end
    -- 备用检测方法：如果文字是空字符串或nil，可能是秘密值
    return text == "" or text == nil
end

-- 安全地获取文本
local function GetSafeText(textObject)
    if not textObject then return nil end
    
    -- 先检查文本对象是否存在
    if not textObject.GetText then return nil end
    
    -- 尝试获取文本，使用pcall防止错误
    local success, text = pcall(textObject.GetText, textObject)
    if not success then
        return nil
    end
    
    -- 检查是否是秘密值
    if IsSecretValue(text) then
        return nil
    end
    
    return text
end

-- === 1. 改进的暴雪文字系统处理 ===
local function HandleBlizzardHealthText()
    if not TextStatusBar_Update then return end
    
    local origUpdate = TextStatusBar_Update
    TextStatusBar_Update = function(statusFrame, ...)
        local unit = statusFrame.unit or statusFrame:GetParent().unit
        
        -- 只处理我们关心的三个框体
        if statusFrame == PlayerFrame.healthbar or 
           statusFrame == TargetFrame.healthbar or 
           statusFrame == FocusFrame.healthbar then
            
            local text = statusFrame.TextString
            if text then
                local currentText = GetSafeText(text)
                
                -- 检查是否是秘密值
                if currentText == nil then
                    -- 如果是秘密值，暂时不显示，但不永久清空
                    return
                end
                
                -- 不是秘密值，调用原始函数显示
                return origUpdate(statusFrame, ...)
            end
        end
        
        -- 其他框体正常处理
        return origUpdate(statusFrame, ...)
    end
    
    -- 初始化时处理现有文字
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
-- 目标框体特效背景纹理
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
    end
    
    -- 立即检查并恢复文字显示
    local bar
    if unit == "player" then
        bar = PlayerFrame.healthbar
    elseif unit == "target" then
        bar = TargetFrame.healthbar
    elseif unit == "focus" then
        bar = FocusFrame.healthbar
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
            -- 如果文字被清空但不是秘密值，尝试触发更新
            -- 使用pcall防止错误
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
    
    -- Hook TargetFrame更新函数，仅更新图标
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
local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_TARGET_CHANGED")
frame:RegisterEvent("PLAYER_FOCUS_CHANGED")
frame:RegisterEvent("UNIT_HEALTH")
frame:RegisterEvent("UNIT_MAXHEALTH")
frame:RegisterEvent("UNIT_FACTION") -- 添加阵营变化事件

frame:SetScript("OnEvent", function(self, event, ...)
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
            
            -- print("|cff00ff00职业颜色已启用|r")
        end)
        
    elseif event == "PLAYER_TARGET_CHANGED" then
        -- 立即更新颜色（材质会自动应用）
        ColorUnitHealthBar("target")
        
    elseif event == "PLAYER_FOCUS_CHANGED" then
        -- 立即更新颜色（材质会自动应用）
        ColorUnitHealthBar("focus")
        
    elseif event == "UNIT_FACTION" then
        -- 单位阵营变化时也更新颜色
        unit = ...
        if unit == "target" or unit == "focus" then
            ColorUnitHealthBar(unit)
        end
        
    elseif (event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH") then
        -- 血量变化时检查是否是我们的单位
        if unit == "player" or unit == "target" or unit == "focus" then
            -- 立即检查并确保文字显示
            local bar
            if unit == "player" then
                bar = PlayerFrame.healthbar
            elseif unit == "target" then
                bar = TargetFrame.healthbar
            elseif unit == "focus" then
                bar = FocusFrame.healthbar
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

-- Hook鼠标悬浮事件（可以帮助解冻文字）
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

----------------------
------ 一些小修改 -------
----------------------
-- 隐藏玩家头像伤害治疗数字
PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HitIndicator:Hide()
PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HitIndicator.Show = function() end
PetHitIndicator:Hide()
PetHitIndicator.Show = function() end


-- 隐藏休息区动画（框体边缘闪光和Z字形动画效果）
hooksecurefunc("PlayerFrame_UpdateStatus", function()
	PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.StatusTexture:Hide()
	--PlayerFrame.PlayerFrameContent.PlayerFrameContentContextual.PlayerRestLoop.PlayerRestLoopAnim:Stop()  --这段只是停止Z字形的动画效果，依然保留一个Z字形 
end)

-- 隐藏目标框体名字下的蓝色背景颜色
TargetFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor:Hide();

-- 隐藏宠物头像血量数字
local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("CVAR_UPDATE")
frame:SetScript("OnEvent", function()
    C_Timer.After(0.1, function()
        -- 处理两个可能的文字框架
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