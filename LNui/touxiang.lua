U1PLUG["touxiang"] = function()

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

-- === 3. 着色血条 ===
local function ColorUnitHealthBar(unit)
    if unit == "player" then
        local bar = PlayerFrame.healthbar or PlayerFrame.HealthBar
        local color = GetClassColor("player")
        if bar and color then
            bar:SetStatusBarColor(color.r, color.g, color.b)
            bar:SetStatusBarDesaturated(true)
        end
        
    elseif unit == "target" then
        local bar = TargetFrame.healthbar or TargetFrame.HealthBar
        local color = GetClassColor("target")
        if bar and color then
            bar:SetStatusBarColor(color.r, color.g, color.b)
            bar:SetStatusBarDesaturated(true)
        elseif bar and not color then
            -- 非玩家目标：按关系着色
            local reaction = UnitReaction("target", "player")
            if reaction then
                if reaction >= 5 then bar:SetStatusBarColor(0, 1, 0)     -- 友好
                elseif reaction == 4 then bar:SetStatusBarColor(1, 1, 0) -- 中立
                else bar:SetStatusBarColor(1, 0, 0) end                 -- 敌对
                bar:SetStatusBarDesaturated(true)
            end
        end
        
    elseif unit == "focus" then
        local bar = FocusFrame.healthbar or FocusFrame.HealthBar
        local color = GetClassColor("focus")
        if bar and color then
            bar:SetStatusBarColor(color.r, color.g, color.b)
            bar:SetStatusBarDesaturated(true)
        elseif bar and not color then
            -- 非玩家焦点：按关系着色
            local reaction = UnitReaction("focus", "player")
            if reaction then
                if reaction >= 5 then bar:SetStatusBarColor(0, 1, 0)
                elseif reaction == 4 then bar:SetStatusBarColor(1, 1, 0)
                else bar:SetStatusBarColor(1, 0, 0) end
                bar:SetStatusBarDesaturated(true)
            end
        end
    end
    
    -- 检查并恢复文字显示
    C_Timer.After(0.05, function()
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
    end)
end

-- === 4. 添加点击交易功能 ===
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
    
    -- 设置点击交易功能
    TargetFrame.icon:SetScript("OnClick", function()
        if InCombatLockdown() then return end
        InitiateTrade("target")
    end)
    
    -- 添加鼠标提示：点击交易
    TargetFrame.icon:EnableMouse(true)
    TargetFrame.icon:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("点击交易")
        GameTooltip:Show()
    end)
    TargetFrame.icon:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
    end)
    
    -- Hook TargetFrame更新函数来显示/隐藏职业图标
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

frame:SetScript("OnEvent", function(self, event, ...)
    local unit = ...
    
    if event == "PLAYER_LOGIN" then
        -- 改进的暴雪文字系统处理
        HandleBlizzardHealthText()
        
        -- 添加点击交易图标
        AddTradeIconToTargetFrame()
        
        -- 延迟设置颜色
        C_Timer.After(1, function()
            ColorUnitHealthBar("player")
            
            if UnitExists("target") then
                C_Timer.After(0.2, function()
                    ColorUnitHealthBar("target")
                end)
            end
            if UnitExists("focus") then
                C_Timer.After(0.3, function()
                    ColorUnitHealthBar("focus")
                end)
            end
            
            -- print("|cff00ff00职业颜色已启用|r")
        end)
        
    elseif event == "PLAYER_TARGET_CHANGED" then
        C_Timer.After(0.1, function()
            ColorUnitHealthBar("target")
        end)
        
    elseif event == "PLAYER_FOCUS_CHANGED" then
        C_Timer.After(0.1, function()
            ColorUnitHealthBar("focus")
        end)
        
    elseif (event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH") then
        -- 血量变化时检查是否是我们的单位
        if unit == "player" or unit == "target" or unit == "focus" then
            C_Timer.After(0.05, function()
                -- 检查并确保文字显示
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
            end)
        end
    end
end)

-- === 6. Hook框架显示事件 ===
if TargetFrame then
    TargetFrame:HookScript("OnShow", function()
        C_Timer.After(0.05, function()
            ColorUnitHealthBar("target")
        end)
    end)
end

if FocusFrame then
    FocusFrame:HookScript("OnShow", function()
        C_Timer.After(0.05, function()
            ColorUnitHealthBar("focus")
        end)
    end)
end

-- Hook鼠标悬浮事件（可以帮助解冻文字）
local function HookMouseEvents(frame)
    if not frame then return end
    
    frame:HookScript("OnEnter", function()
        C_Timer.After(0.01, function()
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
    end)
end

C_Timer.After(2, function()
    HookMouseEvents(PlayerFrame)
    HookMouseEvents(TargetFrame)
    HookMouseEvents(FocusFrame)
end)



---------------------
------ 一些小修改 -------
---------------------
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

end