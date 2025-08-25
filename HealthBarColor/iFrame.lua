------ 配置部分 ------
local DEBUFF_SIZE = 28  -- Debuff图标大小

------ Debuff图标大小处理 ------
hooksecurefunc("TargetFrame_UpdateDebuffAnchor", function(_, buff)
    local auraInstanceID = buff.auraInstanceID
    local auraData = C_UnitAuras.GetAuraDataByAuraInstanceID("target", auraInstanceID)
    
    if auraData and auraData.sourceUnit == "player" then
        buff:SetSize(DEBUFF_SIZE, DEBUFF_SIZE)
    end
end)

-- 隐藏玩家和宠物框架的战斗数字
PlayerFrame:UnregisterEvent("UNIT_COMBAT")
PetFrame:UnregisterEvent("UNIT_COMBAT")

-- 屏蔽宠物框架上的伤害数字
PetHitIndicator:SetText(nil)
PetHitIndicator.SetText = function() end

------ 隐藏目标框体名字下的蓝色背景 ------
TargetFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor:Hide()

------ 血量/蓝量文本格式化 ------
local function FormatValue(value)
    if value <= 0 then
        return ""
    elseif value >= 1e8 then
        return (LOCALE_zhCN and "%.2f亿" or "%.2f億"):format(value / 1e8)
    elseif value >= 1e4 then
        return (LOCALE_zhCN and "%.f万" or "%.f萬"):format(value / 1e4)
    else
        return ("%d"):format(value)
    end
end

local function UpdateTextString(bar)
    if not GetCVarBool("statusTextPercentage") then
        if bar.TextString and bar.currValue then
            bar.TextString:SetText(FormatValue(bar:GetValue()))
        end
        if bar.RightText and bar.currValue then
            bar.RightText:SetText(FormatValue(bar:GetValue()))
        end
    end
end

-- 目标框架的血量和蓝量
hooksecurefunc(TargetFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBar, "UpdateTextString", UpdateTextString)
hooksecurefunc(TargetFrame.TargetFrameContent.TargetFrameContentMain.ManaBar, "UpdateTextString", UpdateTextString)

------ 目标头像职业图标功能 ------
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
    
    -- 添加点击事件：左键点击打开交易界面
    icon:RegisterForClicks("LeftButtonUp")
    icon:SetScript("OnClick", function(self)
        if UnitExists("target") and UnitIsPlayer("target") then
            InitiateTrade("target")
        end
    end)
    
    -- 添加鼠标悬停提示
    icon:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("点击交易")
        GameTooltip:Show()
    end)
    
    icon:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
    end)

    return icon
end

-- 创建目标头像的职业图标
TargetFrame.icon = CreateClassIcon(TargetFrame, 1, "TOPRIGHT", "TOPRIGHT", -14, -5)

-- 更新目标头像时显示职业图标
hooksecurefunc(TargetFrame, "Update", function(self)
    if not UnitExists(self.unit) then return end
    
    if UnitIsPlayer(self.unit) then
        if self.icon then
            local coord = CLASS_ICON_TCOORDS[select(2, UnitClass(self.unit))]
            self.icon.tex:SetTexCoord(unpack(coord))
            self.icon:Show()
        end
    else
        if self.icon then 
            self.icon:Hide() 
        end
    end
end)