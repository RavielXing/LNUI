U1PLUG["zZ_Bufftimes"] = function()
    -- 高频变压器 @ NGA
    -- 2023.7.22_v2.0
    -- https://nga.178.com/read.php?tid=32246801
    -- 优化版本 @ 2024

    -- 配置选项
    local USE_CHINESE_CHARACTER = 2    -- 1: 字母显示(d/h/m/s), 2: 汉字显示(天/时/分/秒)
    local SHOW_NA = 1                  -- 1: 显示N/A, 2: 不显示N/A

    -- 本地化函数引用
    local floor = math.floor
    local format = string.format

    -- 时间格式化函数
    local function FormatBuffTime(seconds)
        if seconds > 86400 then
            local days = floor(seconds / 86400)
            return format("|cff00ff00%.0f%s|r", days, (USE_CHINESE_CHARACTER == 2) and "天" or "d")
        elseif seconds > 3600 then
            local hours = floor((seconds % 86400) / 3600 * 10 + 0.5) / 10
            if USE_CHINESE_CHARACTER == 2 then
                return format(LOCALE_zhCN and "|cff00ff00%.1f时|r" or "|cff00ff00%.1f時|r", hours)
            else
                return format("|cff00ff00%.1fh|r", hours)
            end
        elseif seconds > 60 then
            local minutes = floor(seconds / 60)
            return format("|cFFFFFF00%d%s|r", minutes, (USE_CHINESE_CHARACTER == 2) and "分" or "m")
        elseif seconds > 0 then
            local secs = seconds % 60
            return format("|cffFF1A1A%02d%s|r", secs, (USE_CHINESE_CHARACTER == 2) and "秒" or "s")
        end
        return ""
    end

    -- 重写全局函数
    SecondsToTimeAbbrev = FormatBuffTime

    -- Buff/Debuff 更新函数
    local function UpdateAuraDuration(auraFrame)
        auraFrame.Duration:SetFont(STANDARD_TEXT_FONT, 14, "OUTLINE") -- 时间文字大小
        
        -- 繁体中文客户端特殊位置调整
        if GetLocale() == "zhTW" then
            local yOffset = (auraFrame.buttonInfo.expirationTime == 0) and -4 or 6
            auraFrame.Duration:SetPoint("BOTTOM", 0, yOffset)
        end
        
        -- N/A 显示处理
        if SHOW_NA == 1 and auraFrame.buttonInfo.expirationTime == 0 then
            auraFrame.Duration:SetText("|cff00ff00N/A|r")
            auraFrame.Duration:Show()
        end
    end

    -- 初始化函数
    local function InitializeBuffFrames()
        for _, auraFrame in ipairs(BuffFrame.auraFrames) do
            hooksecurefunc(auraFrame, "Update", UpdateAuraDuration)
        end
        
        for _, auraFrame in ipairs(DebuffFrame.auraFrames) do
            if auraFrame.OnUpdate then
                hooksecurefunc(auraFrame, "Update", UpdateAuraDuration)
            end
        end
    end

    -- 执行初始化
    InitializeBuffFrames()
end