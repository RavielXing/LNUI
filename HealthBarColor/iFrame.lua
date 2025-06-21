-- 系统头像增强iTiny，https://nga.178.com/read.php?tid=4445779&fav=:F531F5C92，作者：nj55top @ NGA

-- ============= 配置区域 =============
local COLOR_BY_CLASS = false      -- 血条按职业着色
local IURC_ENABLE = false         -- 治疗范围检测（仅治疗职业生效）
local SHOW_PLAYER_SPEED = false   -- 显示玩家移动速度
local SHOW_TARGET_SPEED = false   -- 显示目标移动速度
-- ===================================

-- 常量定义
local TOOLTIP_UPDATE_TIME = 0.2
local CLASS_ICON_SCALE = 1
local HEALTH_TEXT_HEIGHT = 14

-- 职业治疗法术映射表
local HEALING_SPELLS = {
    ["德鲁伊"]   = "回春术",
    ["牧师"]     = "快速治疗",
    ["圣骑士"]   = "圣光闪现",
    ["萨满祭司"] = "治疗之涌",
    ["武僧"]     = "活血术",
    ["唤魔师"]   = "活化烈焰"
}

-- 获取当前玩家的治疗法术
local playerClass = select(2, UnitClass("player"))
local iURCSpell = HEALING_SPELLS[playerClass]

-- 设置名字颜色
local function SetNameColor(frame)
    if frame.name and frame.unit and UnitExists(frame.unit) then
        local color
        if UnitIsPlayer(frame.unit) then
            local _, class = UnitClass(frame.unit)
            color = RAID_CLASS_COLORS[class] or NORMAL_FONT_COLOR
        else
            color = NORMAL_FONT_COLOR
        end
        frame.name:SetTextColor(color.r, color.g, color.b)
    end
end

-- 创建血条百分比文本（小队框体不创建）
local function CreateBarPctText(frame, anchorPoint, relativePoint, xOffset, yOffset, height)
    -- 跳过小队框体
    if frame:GetName() and frame:GetName():match("^PartyMemberFrame") then
        return
    end
    
    local bar = frame.healthbar
    if not bar or bar.pctText then return end
    
    bar.pctText = frame:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    bar.pctText:SetPoint(anchorPoint, bar, relativePoint, xOffset, yOffset)
    bar.pctText:SetTextHeight(height or 12)
end

-- 创建职业图标
local function CreateClassIcon(parent, scale, anchorPoint, relativePoint, xOffset, yOffset)
    local icon = CreateFrame("Button", nil, parent)
    icon:Hide()
    icon:SetSize(33 * scale, 33 * scale)
    icon:SetFrameLevel(parent:GetFrameLevel() + 3)
    icon:SetPoint(anchorPoint, parent, relativePoint, xOffset, yOffset)
    
    local tex = icon:CreateTexture(nil, "BACKGROUND")
    tex:SetSize(20 * scale, 20 * scale)
    tex:SetTexture("Interface\\TargetingFrame\\UI-Classes-Circles")
    tex:SetPoint("CENTER")
    icon.tex = tex
    
    local border = icon:CreateTexture(nil, "OVERLAY")
    border:SetSize(54 * scale, 54 * scale)
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetPoint("TOPLEFT")
    icon.border = border
    
    return icon
end

-- 初始化所有框体
local function InitializeFrames()
    -- 玩家框体
    CreateBarPctText(PlayerFrame, "LEFT", "RIGHT", 4, 0, HEALTH_TEXT_HEIGHT)
    
    -- 宠物框体
    CreateBarPctText(PetFrame, "LEFT", "RIGHT", 4, 0)
    PetFrameHealthBarText:SetTextHeight(9)
    PetFrameManaBarText:SetTextHeight(9)
    
    -- 目标框体
    CreateBarPctText(TargetFrame, "RIGHT", "LEFT", -4, 0, HEALTH_TEXT_HEIGHT)
    CreateBarPctText(TargetFrameToT, "BOTTOMRIGHT", "TOPRIGHT", 0, 16)
    
    -- 焦点框体
    CreateBarPctText(FocusFrame, "RIGHT", "LEFT", 0, 0, 13)
    CreateBarPctText(FocusFrameToT, "BOTTOMRIGHT", "TOPRIGHT", 0, 15)
    
    -- BOSS框体
    for i = 1, MAX_BOSS_FRAMES do
        local bossFrame = _G["Boss"..i.."TargetFrame"]
        if bossFrame then
            CreateBarPctText(bossFrame, "BOTTOMLEFT", "TOPRIGHT", 17, 17, HEALTH_TEXT_HEIGHT)
            local threatText = bossFrame.TargetFrameContent.TargetFrameContentContextual.NumericalThreat.text
            if threatText then threatText:SetTextHeight(10) end
        end
    end
    
    -- 目标职业图标
    TargetFrame.classIcon = CreateClassIcon(TargetFrame, CLASS_ICON_SCALE, "TOPRIGHT", "TOPRIGHT", -14, -5)
    TargetFrame.classIcon:SetScript("OnClick", function()
        if not InCombatLockdown() then
            if IsAltKeyDown() then 
                InitiateTrade("target") 
            else 
                InspectUnit("target") 
            end
        end
    end)
    
    -- 玩家速度显示
    PlayerFrame.speed = PlayerFrame:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    PlayerFrame.speed:SetPoint("LEFT", PlayerFrame.manabar, "RIGHT", 5, 0)
    
    -- 目标速度显示
    TargetFrame.speed = TargetFrame:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    TargetFrame.speed:SetPoint("RIGHT", TargetFrame.manabar, "LEFT", -5, 0)
end

-- 更新目标框体信息
local function UpdateTargetFrame(self)
    if not self.unit or not UnitExists(self.unit) then return end
    
    local unitType, color
    local classIcon = self.classIcon
    
    if classIcon then
        if UnitIsPlayer(self.unit) then
            local _, class = UnitClass(self.unit)
            local coord = CLASS_ICON_TCOORDS[class]
            if coord then
                classIcon.tex:SetTexCoord(unpack(coord))
                classIcon:Show()
            else
                classIcon:Hide()
            end
        else
            classIcon:Hide()
        end
    end
    
    if self.type then
        if UnitIsPlayer(self.unit) then
            unitType = UnitRace(self.unit)
            if UnitFactionGroup(self.unit) == UnitFactionGroup("player") then
                color = GREEN_FONT_COLOR
            else
                color = RED_FONT_COLOR
            end
        else
            unitType = UnitCreatureType(self.unit) or ""
            if UnitCanAttack(self.unit, "player") then
                color = UnitPlayerControlled(self.unit) and ORANGE_FONT_COLOR or YELLOW_FONT_COLOR
            else
                color = HIGHLIGHT_FONT_COLOR
            end
        end
        
        self.type:SetText(unitType)
        self.type:SetTextColor(color.r, color.g, color.b)
    end
end

-- 范围检测
local function RangeCheck(frame, isParty)
    if not frame:IsShown() or not frame.unit then return end
    local outRange = false
    
    if isParty then
        if not UnitIsUnit(frame.unit, "player") then
            outRange = not UnitInRange(frame.unit)
        end
    elseif iURCSpell then
        outRange = C_Spell.IsSpellInRange(iURCSpell, frame.unit) == false
    end
    
    frame:SetAlpha(outRange and 0.5 or 1)
end

-- 获取速度文本
local function GetSpeedText(speed)
    return speed and speed > 0 and format("|cffffff00%d%%|r", speed * 100 / 7 + 0.5) or ""
end

-- 数值格式化
local function FormatValue(value)
    if value <= 0 then
        return ""
    elseif value >= 1e8 then
        return format("%.2f亿", value / 1e8)
    elseif value >= 1e4 then
        return format("%.f万", value / 1e4)
    else
        return format("%d", value)
    end
end

-- 更新数值文本（小队框体特殊处理）
local function UpdateTextString(bar)
    if GetCVarBool("statusTextPercentage") then return end
    
    local frame = bar:GetParent()
    if not frame then return end
    
    local value = bar:GetValue()
    local formattedValue = FormatValue(value)
    
    -- 检查是否是小队框体
    local isPartyFrame = frame:GetName() and frame:GetName():match("^PartyMemberFrame")
    
    if isPartyFrame then
        -- 小队框体特殊处理
        if bar:GetObjectType() == "StatusBar" and bar:GetName():match("HealthBar$") then
            -- 血条：只显示右侧数值
            if bar.RightText then
                bar.RightText:SetText(formattedValue)
            end
            -- 隐藏血条左侧文本和百分比
            if bar.LeftText then
                bar.LeftText:SetText("")
            end
            if bar.TextString then
                bar.TextString:SetText("")
            end
        elseif bar:GetObjectType() == "StatusBar" and bar:GetName():match("ManaBar$") then
            -- 蓝条：隐藏所有文本
            if bar.LeftText then
                bar.LeftText:SetText("")
            end
            if bar.TextString then
                bar.TextString:SetText("")
            end
            if bar.RightText then
                bar.RightText:SetText("")
            end
        end
    else
        -- 非小队框体正常显示
        if bar.TextString then
            bar.TextString:SetText(formattedValue)
        end
        if bar.RightText then
            bar.RightText:SetText(formattedValue)
        end
    end
end

-- ====== 主逻辑 ======
InitializeFrames()

-- 名字颜色钩子
hooksecurefunc("UnitFrame_Update", SetNameColor)

-- 目标框体更新钩子
hooksecurefunc(TargetFrame, "Update", UpdateTargetFrame)

-- 创建主更新帧
local updateFrame = CreateFrame("Frame")
updateFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
updateFrame:SetScript("OnEvent", function() end) -- 占位，需要时可扩展

-- 主更新循环
local elapsedTime = 0
updateFrame:SetScript("OnUpdate", function(_, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime < TOOLTIP_UPDATE_TIME then return end
    elapsedTime = 0
    
    -- 范围检测
    if IURC_ENABLE then
        RangeCheck(TargetFrame)
        RangeCheck(FocusFrame)
        for frame in PartyFrame.PartyMemberFramePool:EnumerateActive() do
            RangeCheck(frame, true)
        end
    end
    
    -- 速度显示
    if SHOW_PLAYER_SPEED then
        local isGliding, _, forwardSpeed = C_PlayerInfo.GetGlidingInfo()
        local playerSpeed = isGliding and forwardSpeed or GetUnitSpeed("player")
        PlayerFrame.speed:SetText(GetSpeedText(playerSpeed))
    end
    
    if SHOW_TARGET_SPEED and UnitExists("target") and not UnitIsUnit("vehicle", "target") then
        local targetSpeed = GetUnitSpeed("target")
        TargetFrame.speed:SetText(GetSpeedText(targetSpeed))
    end
end)

-- Debuff图标调整
hooksecurefunc("TargetFrame_UpdateDebuffAnchor", function(_, buff)
    local auraInstanceID = buff.auraInstanceID
    if not auraInstanceID then return end
    
    local auraData = C_UnitAuras.GetAuraDataByAuraInstanceID("target", auraInstanceID)
    if auraData and auraData.sourceUnit == "player" then
        buff:SetSize(28, 28)
    end
end)

-- 隐藏伤害数字
PlayerFrame:UnregisterEvent("UNIT_COMBAT")
PetFrame:UnregisterEvent("UNIT_COMBAT")
PetHitIndicator:SetText(nil)
PetHitIndicator.SetText = function() end

-- 隐藏目标声望背景
TargetFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor:Hide()

-- 数值文本格式化钩子
hooksecurefunc("UnitFrameHealthBar_OnUpdate", UpdateTextString)
hooksecurefunc("UnitFrameManaBar_OnUpdate", UpdateTextString)

-- ===========================================================
-- 新增：直接修改小队框体的文本显示设置
-- ===========================================================

-- 覆盖小队框体的文本显示函数
local function OverridePartyFrameText()
    for frame in PartyFrame.PartyMemberFramePool:EnumerateActive() do
        -- 血条设置
        if frame.healthbar then
            local healthBar = frame.healthbar
            
            -- 移除默认的文本显示
            healthBar.TextString.Show = function() end
            healthBar.TextString:Hide()
            healthBar.LeftText.Show = function() end
            healthBar.LeftText:Hide()
            
            -- 确保只显示右侧数值
            if healthBar.RightText then
                -- 移动文本到血条右侧
                healthBar.RightText:SetPoint("RIGHT", healthBar, "RIGHT", -3, 0)
                healthBar.RightText:SetFontObject(SystemFont_Outline_Small)
                healthBar.RightText:SetJustifyH("RIGHT")
            end
        end
        
        -- 蓝条设置
        if frame.manabar then
            local manaBar = frame.manabar
            
            -- 完全隐藏所有蓝量文本
            if manaBar.LeftText then
                manaBar.LeftText.Show = function() end
                manaBar.LeftText:Hide()
            end
            if manaBar.TextString then
                manaBar.TextString.Show = function() end
                manaBar.TextString:Hide()
            end
            if manaBar.RightText then
                manaBar.RightText.Show = function() end
                manaBar.RightText:Hide()
            end
        end
    end
end

-- 当小队成员变化时更新文本设置
local function OnGroupRosterUpdate()
    C_Timer.After(0.5, OverridePartyFrameText)
end

-- 注册小队变化事件
local partyFrameUpdater = CreateFrame("Frame")
partyFrameUpdater:RegisterEvent("GROUP_ROSTER_UPDATE")
partyFrameUpdater:SetScript("OnEvent", OnGroupRosterUpdate)

-- 初始设置
OverridePartyFrameText()