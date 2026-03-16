-- ==========================================
-- 血条数值简化显示(万/亿单位)
-- ==========================================
local function GetStatusTextDisplayMode()
    return GetCVar("statusTextDisplay") or "NUMERIC"
end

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
-- 核心函数：格式化数字为中文简写
function FormatHPNumber(number)
    if not number then return "" end
    return AbbreviateNumbers(number, numberAbbrevOptions)
end

local function UpdateHealthText(statusBar)
    local unit = statusBar.unit
    
    -- 检测单位是否死亡或处于鬼魂状态
    if unit and (UnitIsDead(unit) or UnitIsGhost(unit)) then
        if statusBar.TextString then
            statusBar.TextString:SetText("")
        end
        if statusBar.RightText then
            statusBar.RightText:SetText("")
        end
        return
    end
    
    local displayMode = GetStatusTextDisplayMode()
    
    -- 纯百分比模式：不做任何处理，保持原生百分比显示
    if displayMode == "PERCENT" then
        return
    end
    
    -- BOTH模式：LeftText是百分比(不处理)，RightText是数值(简化)
    if displayMode == "BOTH" then
        -- LeftText (TextString) 是百分比，保持原样不处理
        -- RightText 是实际数值，进行万/亿简化
        if statusBar.RightText and statusBar.currValue then
            statusBar.RightText:SetText(FormatHPNumber(statusBar:GetValue()))
        end
        return
    end
    
    -- NUMERIC模式(纯数值)：左右都进行简化
    if statusBar.TextString and statusBar.currValue then
        statusBar.TextString:SetText(FormatHPNumber(statusBar:GetValue()))
    end
    if statusBar.RightText and statusBar.currValue then
        statusBar.RightText:SetText(FormatHPNumber(statusBar:GetValue()))
    end
end

local function UpdateManaText(statusBar)
    local displayMode = GetStatusTextDisplayMode()
    
    -- 纯百分比模式：不做处理
    if displayMode == "PERCENT" then
        return
    end
    
    -- BOTH模式：LeftText百分比不处理，RightText数值简化
    if displayMode == "BOTH" then
        if statusBar.RightText and statusBar.currValue then
            statusBar.RightText:SetText(FormatHPNumber(statusBar:GetValue()))
        end
        return
    end
    
    -- NUMERIC模式：左右都简化
    if statusBar.TextString and statusBar.currValue then
        statusBar.TextString:SetText(FormatHPNumber(statusBar:GetValue()))
    end
    if statusBar.RightText and statusBar.currValue then
        statusBar.RightText:SetText(FormatHPNumber(statusBar:GetValue()))
    end
end

-- 注册Hook
hooksecurefunc("UnitFrameHealthBar_OnUpdate", UpdateHealthText)
hooksecurefunc("UnitFrameManaBar_OnUpdate", UpdateManaText)