-- 血量简写以万为单位 - 遵循暴雪原版显示逻辑
local addonName, addonTable = ...

-- === 创建数字格式化配置 ===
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
        abbreviation = LOCALE_zhCN and "亿" or "億",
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

-- === 核心函数：格式化"当前值/最大值" ===
local function FormatHealthValue(current, max)
    if not current or not max then return nil end
    
    -- 使用pcall安全调用AbbreviateNumbers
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
    local unit = statusBar.unit
    if not unit then return end
    
    -- 处理死亡和鬼魂状态
    if UnitIsDead(unit) or UnitIsGhost(unit) then
        if statusBar.TextString then statusBar.TextString:SetText("") end
        if statusBar.RightText then statusBar.RightText:SetText("") end
        return
    end
    
    local mode = GetDisplayMode()
    
    -- 百分比模式：不处理
    if mode == "PERCENT" then return end
    
    local current, max = GetHealthValues(unit)
    if not current or not max then return end
    
    if mode == "BOTH" then
        -- BOTH模式：只改RightText，只显示当前值（遵循暴雪原版）
        local formattedCurrent = FormatCurrentValue(current)
        if statusBar.RightText then
            statusBar.RightText:SetText(formattedCurrent)
        end
    else -- NUMERIC模式
        -- NUMERIC模式：显示"当前值/最大值"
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
    local unit = statusBar.unit
    if not unit then return end
    
    local mode = GetDisplayMode()
    
    -- 百分比模式：不处理
    if mode == "PERCENT" then return end
    
    local current, max, powerType = GetPowerValues(unit)
    if not current then return end
    
    -- 检查是否是法力值
    local isMana = (powerType == 0)
    
    if mode == "BOTH" then
        -- BOTH模式：只改RightText
        if statusBar.RightText then
            if isMana then
                -- 法力值：只显示当前值（遵循暴雪原版）
                statusBar.RightText:SetText(FormatCurrentValue(current))
            else
                -- 非法力值：直接显示数值
                statusBar.RightText:SetText(current)
            end
        end
    else -- NUMERIC模式
        if isMana then
            -- 法力值：显示"当前值/最大值"
            local formattedValue = FormatHealthValue(current, max)
            local displayText = formattedValue or tostring(current)
            
            if statusBar.TextString then
                statusBar.TextString:SetText(displayText)
            end
            if statusBar.RightText then
                statusBar.RightText:SetText(displayText)
            end
        else
            -- 非法力值：只显示当前值
            if statusBar.TextString then
                statusBar.TextString:SetText(current)
            end
            if statusBar.RightText then
                statusBar.RightText:SetText("")
            end
        end
    end
end

-- === 注册Hook ===
hooksecurefunc("UnitFrameHealthBar_OnUpdate", UpdateHealthText)
hooksecurefunc("UnitFrameManaBar_OnUpdate", UpdatePowerText)
