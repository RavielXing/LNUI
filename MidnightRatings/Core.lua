-- =========================================================================
-- 1. SLASH COMMAND SETUP
-- =========================================================================
local ADDON_NAME = "MidnightRatings"
local CATEGORY_ID = nil 

SLASH_MIDNIGHTRATINGS1 = "/mr"
SLASH_MIDNIGHTRATINGS2 = "/midnightratings"
SLASH_MIDNIGHTRATINGS3 = "/pr"
SLASH_MIDNIGHTRATINGS4 = "/percentageratings"

SlashCmdList["MIDNIGHTRATINGS"] = function()
    if CATEGORY_ID then
        Settings.OpenToCategory(CATEGORY_ID)
    else
        print("|cffFF0000[Percentage Ratings] Error:|r The Menu failed to register.")
        print("Try: /console reloadui")
    end
end

-- =========================================================================
-- 2. CONSTANTS & DEFAULTS
-- =========================================================================
local STAT_CONFIG = {
    { ID = CR_CRIT_MELEE,              Name = ITEM_MOD_CRIT_RATING_SHORT, Type="CRIT",     Rel = 1.0 },
    { ID = CR_HASTE_MELEE,             Name = ITEM_MOD_HASTE_RATING_SHORT, Type="HASTE",    Rel = 1.0 },
    { ID = CR_MASTERY,                 Name = ITEM_MOD_MASTERY_RATING_SHORT, Type="MASTERY",  Rel = 1.0 },
    { ID = CR_VERSATILITY_DAMAGE_DONE, Name = ITEM_MOD_VERSATILITY,       Type="VERS",     Rel = 1.2058 },
    { ID = CR_LIFESTEAL,               Name = STAT_LIFESTEAL,             Type="TERTIARY", Rel = 1.5000 }, 
    { ID = CR_AVOIDANCE,               Name = STAT_AVOIDANCE,             Type="TERTIARY", Rel = 0.8000 }, 
    { ID = CR_SPEED,                   Name = STAT_SPEED,                 Type="TERTIARY", Rel = 0.2500 }, 
    
    { ID = "FINESSE",                  Name = ITEM_MOD_FINESSE_SHORT,      Type="TERTIARY", StaticRate = 10 },
    { ID = "PERCEPTION",               Name = ITEM_MOD_PERCEPTION_SHORT,   Type="TERTIARY", StaticRate = 10 },
    { ID = "DEFTNESS",                 Name = ITEM_MOD_DEFTNESS_SHORT,     Type="TERTIARY", StaticRate = 3 },
    { ID = "RESOURCEFULNESS",          Name = ITEM_MOD_RESOURCEFULNESS_SHORT, Type="TERTIARY", StaticRate = 10 },
    { ID = "MULTICRAFT",               Name = ITEM_MOD_MULTICRAFT_SHORT,      Type="TERTIARY", StaticRate = 10 },
    { ID = "INGENUITY",                Name = ITEM_MOD_INGENUITY_SHORT,       Type="TERTIARY", StaticRate = 10 },
    { ID = "CRAFTING_SPEED",           Name = ITEM_MOD_CRAFTING_SPEED_SHORT,  Type="TERTIARY", StaticRate = 10 },
}

local DEFAULTS = {
    displayMode = "APPEND", 
    showRating  = false, 
    splitVersatility = false,
    enableEnchants = true,
    enableGems = true,
    enableComparison = true, 
    enableProfessions = true, 
    enableAuras = false, 
    colorMode   = "MAINTAIN", 
    customColor = {r=1, g=0.99, b=0.01, hex="fffc03"},
    statColors  = {
        CRIT    = {r=1, g=0.99, b=0.01, hex="fffc03"},
        HASTE   = {r=0.18, g=0.76, b=0.49, hex="2ec27e"},
        MASTERY = {r=0.76, g=0.18, b=0.18, hex="c22e2e"},
        VERS    = {r=0.18, g=0.55, b=0.76, hex="2e8cc2"},
        TERTIARY= {r=1, g=1, b=1, hex="ffffff"},
    },
    savedRates  = {}
}

local ACTIVE_RATES = {}
local STAT_PATTERNS = {}

-- =========================================================================
-- 3. HELPER FUNCTIONS
-- =========================================================================
local function InitializeDB()
    if not MidnightRatingsDB then MidnightRatingsDB = CopyTable(DEFAULTS) end
    if not MidnightRatingsDB.statColors then MidnightRatingsDB.statColors = CopyTable(DEFAULTS.statColors) end
    if not MidnightRatingsDB.customColor then MidnightRatingsDB.customColor = CopyTable(DEFAULTS.customColor) end
    if not MidnightRatingsDB.savedRates then MidnightRatingsDB.savedRates = {} end
    
    for k, v in pairs(DEFAULTS) do
        if MidnightRatingsDB[k] == nil then
            MidnightRatingsDB[k] = v
        end
    end
end

local function UpdateActiveRates()
    local baseRate = nil
    local masteryCoefficient = 1
    
    pcall(function()
        local _, coef = GetMasteryEffect()
        if coef and coef > 0 then masteryCoefficient = coef end
    end)
    
    local hasteMultiplier = 1
    pcall(function()
        local hasteBonus = GetCombatRatingBonus(CR_HASTE_MELEE)
        if hasteBonus and hasteBonus > 0 then
            local sheetHaste = nil
            if GetHaste then sheetHaste = GetHaste()
            elseif GetMeleeHaste then sheetHaste = GetMeleeHaste()
            elseif UnitSpellHaste then sheetHaste = UnitSpellHaste("player") end
            
            if sheetHaste then
                hasteMultiplier = (100 + sheetHaste) / (100 + hasteBonus)
            end
        end
    end)
    
    for _, config in ipairs(STAT_CONFIG) do
        if config.StaticRate then
            ACTIVE_RATES[config.ID] = config.StaticRate
        else
            local rating, bonus = 0, 0
            pcall(function()
                rating = GetCombatRating(config.ID)
                bonus = GetCombatRatingBonus(config.ID)
            end)
            
            if config.ID == CR_MASTERY and bonus then
                bonus = bonus * masteryCoefficient
            end
            
            if rating and bonus and rating > 0 and bonus > 0 then
                local rawRate = rating / bonus
                local effectiveRate = rawRate
                
                if config.ID == CR_MASTERY then effectiveRate = rawRate / masteryCoefficient
                elseif config.ID == CR_HASTE_MELEE then effectiveRate = rawRate / hasteMultiplier end
                
                ACTIVE_RATES[config.ID] = effectiveRate
                MidnightRatingsDB.savedRates[config.ID] = effectiveRate 
                
                if not baseRate and config.Rel == 1.0 and config.ID == CR_CRIT_MELEE then
                    baseRate = rawRate
                end
            elseif MidnightRatingsDB.savedRates[config.ID] then
                ACTIVE_RATES[config.ID] = MidnightRatingsDB.savedRates[config.ID]
            end
        end
    end
    
    if not baseRate then 
        if ACTIVE_RATES[CR_HASTE_MELEE] then baseRate = ACTIVE_RATES[CR_HASTE_MELEE] * hasteMultiplier
        elseif ACTIVE_RATES[CR_MASTERY] then baseRate = ACTIVE_RATES[CR_MASTERY] * masteryCoefficient
        elseif ACTIVE_RATES[CR_VERSATILITY_DAMAGE_DONE] then baseRate = ACTIVE_RATES[CR_VERSATILITY_DAMAGE_DONE] / 1.2058
        else baseRate = 350 end 
    end 
    
    for _, config in ipairs(STAT_CONFIG) do
        if not config.StaticRate and not ACTIVE_RATES[config.ID] and config.Rel then
            local calcRate = baseRate * config.Rel
            if config.ID == CR_MASTERY then calcRate = calcRate / masteryCoefficient
            elseif config.ID == CR_HASTE_MELEE then calcRate = calcRate / hasteMultiplier end
            ACTIVE_RATES[config.ID] = calcRate
        end
    end
end

local function GetColorHex(statType, db, inComparisonBlock)
    if inComparisonBlock then return nil end 
    if db.colorMode == "MAINTAIN" then return nil
    elseif db.colorMode == "STAT" and db.statColors and db.statColors[statType] then return db.statColors[statType].hex
    elseif db.colorMode == "CUSTOM" and db.customColor then return db.customColor.hex
    elseif db.statColors and db.statColors.CRIT then return db.statColors.CRIT.hex
    else return "fffc03" end
end

local function RGBToHex(r, g, b)
    return string.format("%02x%02x%02x", r*255, g*255, b*255)
end

-- =========================================================================
-- 4. TEXT INTERCEPTION LOGIC
-- =========================================================================
local function ProcessMatch(valStr, rate, configType, db, inComparison, sign, prefix, suffix, space, statName)
    local cleanValue = string.gsub(valStr, "[,%.]", "")
    local value = tonumber(cleanValue)
    if not value then return nil end

    local percent = value / rate
    local colorHex = GetColorHex(configType, db, inComparison)
    local valueContent = (configType == "VERS" and db.splitVersatility) and string.format("%.2f%%/%.2f%%", percent, percent / 2) or string.format("%.2f%%", percent)
    
    local replacePercent, appendPercent = "", ""

    if colorHex then
        replacePercent = string.format("|cff%s%s%s|r", colorHex, sign or "", valueContent)
        appendPercent = string.format("|cff%s%s%s|r", colorHex, sign == "-" and "-" or "", valueContent)
        prefix, suffix = "", ""
    else
        replacePercent = (sign or "") .. valueContent
        appendPercent = (sign == "-" and "-" or "") .. valueContent
    end

    if db.displayMode == "REPLACE" then
        local ratingSuffix = db.showRating and string.format(" (%s)", valStr) or ""
        return string.format("%s%s%s%s%s%s", prefix or "", replacePercent, suffix or "", space or " ", statName, ratingSuffix)
    else
        return string.format("%s%s%s%s%s%s (%s)", prefix or "", sign or "", valStr, suffix or "", space or " ", statName, appendPercent)
    end
end

local function ProcessMatchReverse(valStr, rate, configType, db, inComparison, sign, cStart, cEnd, statMatched, bySpace, afterChar, space)
    if afterChar == "%" or afterChar == "(" then return statMatched .. bySpace .. (cStart or "") .. (sign or "") .. valStr .. (cEnd or "") .. (space or "") .. afterChar end
    local cleanValue = string.gsub(valStr, "[,%.]", "")
    local value = tonumber(cleanValue)
    if not value then return statMatched .. bySpace .. (cStart or "") .. (sign or "") .. valStr .. (cEnd or "") .. (space or "") .. afterChar end

    local percent = value / rate
    local colorHex = GetColorHex(configType, db, inComparison)
    local valueContent = (configType == "VERS" and db.splitVersatility) and string.format("%.2f%%/%.2f%%", percent, percent / 2) or string.format("%.2f%%", percent)
    
    local replacePercent, appendPercent = "", ""

    if colorHex then
        replacePercent = string.format("|cff%s%s%s|r", colorHex, sign or "", valueContent)
        appendPercent = string.format("|cff%s%s%s|r", colorHex, sign == "-" and "-" or "", valueContent)
        cStart, cEnd = "", ""
    else
        replacePercent = (sign or "") .. valueContent
        appendPercent = (sign == "-" and "-" or "") .. valueContent
    end

    if db.displayMode == "REPLACE" then
        local ratingSuffix = db.showRating and string.format(" (%s)", valStr) or ""
        return string.format("%s%s%s%s%s%s%s%s", statMatched, bySpace, cStart or "", replacePercent, cEnd or "", ratingSuffix, space or "", afterChar or "")
    else
        return string.format("%s%s%s%s%s%s (%s)%s%s", statMatched, bySpace, cStart or "", sign or "", valStr, cEnd or "", appendPercent, space or "", afterChar or "")
    end
end

local function ProcessText(text, fs, rates, db, tooltip)
    local inComparisonBlock = fs.MR_LineNum and tooltip.MR_CompLine and (fs.MR_LineNum > tooltip.MR_CompLine)
    
    local r, g, b = fs:GetTextColor()
    local isEnchant = (string.find(text, ENCHANTS) or string.find(text, ENCHANTS))  --修改
    local isGreen = (r and g and b) and ((g > r + 0.2) and (g > b + 0.2)) or false
    local isDualStat = string.find(text, " 和 ") and string.find(text, "%+")
    local isGemLine = ((not isGreen and string.find(text, "%+")) or isDualStat) and (not isEnchant)
    local isProfession = string.find(text, ITEM_MOD_FINESSE_SHORT) or string.find(text, ITEM_MOD_PERCEPTION_SHORT) or string.find(text, ITEM_MOD_DEFTNESS_SHORT) or string.find(text, ITEM_MOD_RESOURCEFULNESS_SHORT) or string.find(text, ITEM_MOD_MULTICRAFT_SHORT) or string.find(text, ITEM_MOD_INGENUITY_SHORT) or string.find(text, ITEM_MOD_CRAFTING_SPEED_SHORT)
    
    if isEnchant and not db.enableEnchants then return text, false end
    if isGemLine and not db.enableGems then return text, false end
    if inComparisonBlock and not db.enableComparison then return text, false end
    if isProfession and not db.enableProfessions then return text, false end
    if tooltip.MR_IsAura and not db.enableAuras then return text, false end

    local newText = text
    local changed = false

    for _, config in ipairs(STAT_CONFIG) do
        local statName = config.Name
        local rate = rates[config.ID]
        local pats = STAT_PATTERNS[config.ID]

        if rate and statName and pats and config.LowerName and string.find(string.lower(newText), config.LowerName) then
            local lText = string.lower(newText)
            local lStat = config.LowerName
            
            local alreadyDone = string.find(lText, lStat .. " %(") or string.find(lText, "%%|r " .. lStat) or string.find(lText, "%% " .. lStat)
            
            if not alreadyDone then
                newText = string.gsub(newText, pats.pat1, function(leadSpace, cStart, sign, valStr, cEnd, space)
                    changed = true; return leadSpace .. ProcessMatch(valStr, rate, config.Type, db, inComparisonBlock, sign, cStart, cEnd, space, statName)
                end)
                newText = string.gsub(newText, pats.pat2, function(leadSpace, sign, cStart, valStr, cEnd, space)
                    changed = true; return leadSpace .. ProcessMatch(valStr, rate, config.Type, db, inComparisonBlock, sign, cStart, cEnd, space, statName)
                end)
                newText = string.gsub(newText, pats.pat3, function(leadSpace, sign, valStr, space)
                    changed = true; return leadSpace .. ProcessMatch(valStr, rate, config.Type, db, inComparisonBlock, sign, "", "", space, statName)
                end)
                newText = string.gsub(newText, pats.pat4, function(statMatched, bySpace, sign, valStr, space, afterChar)
                    changed = true; return ProcessMatchReverse(valStr, rate, config.Type, db, inComparisonBlock, sign, "", "", statMatched, bySpace, afterChar, space)
                end)
                newText = string.gsub(newText, pats.pat5, function(statMatched, bySpace, cStart, sign, valStr, cEnd, space, afterChar)
                    changed = true; return ProcessMatchReverse(valStr, rate, config.Type, db, inComparisonBlock, sign, cStart, cEnd, statMatched, bySpace, afterChar, space)
                end)
                newText = string.gsub(newText, pats.pat6, function(statMatched, bySpace, sign, cStart, valStr, cEnd, space, afterChar)
                    changed = true; return ProcessMatchReverse(valStr, rate, config.Type, db, inComparisonBlock, sign, cStart, cEnd, statMatched, bySpace, afterChar, space)
                end)
                newText = string.gsub(newText, pats.pat7, function(leadSpace, cStart, sign, valStr, space1, space2, cEnd)
                    changed = true
                    local cleanValue = string.gsub(valStr, "[,%.]", "")
                    local value = tonumber(cleanValue)
                    if not value then return nil end
                    local percent = value / rate
                    local colorHex = GetColorHex(config.Type, db, inComparisonBlock)
                    local valContent = (config.Type == "VERS" and db.splitVersatility) and string.format("%.2f%%/%.2f%%", percent, percent / 2) or string.format("%.2f%%", percent)
                    
                    if db.displayMode == "REPLACE" then
                        local rSuf = db.showRating and string.format(" (%s)", valStr) or ""
                        if colorHex then return string.format("%s|cff%s%s%s%s%s%s|r%s", leadSpace, colorHex, sign or "", valContent, space1, statName, rSuf, space2)
                        else return string.format("%s%s%s%s%s%s%s%s%s", leadSpace, cStart, sign or "", valContent, space1, statName, rSuf, space2, cEnd) end
                    else
                        local aPer = colorHex and string.format("|cff%s%s%s|r", colorHex, sign == "-" and "-" or "", valContent) or ((sign == "-" and "-" or "") .. valContent)
                        return string.format("%s%s%s%s%s%s%s (%s)%s", leadSpace, cStart, sign or "", valStr, space1, statName, space2, aPer, cEnd)
                    end
                end)
            end
        end
    end
    
    return newText, changed
end

-- =========================================================================
-- 5. ENGINE HOOKS (ZERO-ALLOCATION INTERCEPTION)
-- =========================================================================
local function CheckAndReplace(fs, tooltip)
    local text
    local readSuccess, readResult = pcall(function() return fs:GetText() end)
    if not readSuccess or type(readResult) ~= "string" then return end
    text = readResult

    local valid, proceed = pcall(function() return text ~= "" and string.find(text, "%d") ~= nil end)
    if not valid or not proceed then return end

    if not tooltip.MR_CompLine and fs.MR_LineNum then
        local lText = string.lower(text)
        if string.find(lText, "改变") or string.find(lText, "替换此物品") or string.find(lText, "当前已装备") then
            tooltip.MR_CompLine = fs.MR_LineNum
        end
    end

    local db = MidnightRatingsDB or DEFAULTS
    local newText, changed = ProcessText(text, fs, ACTIVE_RATES, db, tooltip)
    
    if changed and text ~= newText then
        pcall(function() fs:SetText(newText) end) 
    end
end

local function HookAllLines(tooltip)
    if not tooltip then return end
    local tooltipName = tooltip:GetName() 

    local numLines = 0
    pcall(function() numLines = tooltip:NumLines() end)
    
    for i = 1, numLines do
        local fsL = tooltipName and _G[tooltipName .. "TextLeft" .. i] or tooltip["TextLeft" .. i]
        if fsL then
            if not fsL.MR_SetTextHooked then
                fsL.MR_SetTextHooked = true
                fsL.MR_LineNum = i
                hooksecurefunc(fsL, "SetText", function(self) CheckAndReplace(self, tooltip) end)
                if fsL.SetFormattedText then
                    hooksecurefunc(fsL, "SetFormattedText", function(self) CheckAndReplace(self, tooltip) end)
                end
            end
            -- Force a manual scan so rapid UI injections never get missed
            CheckAndReplace(fsL, tooltip)
        end
        
        local fsR = tooltipName and _G[tooltipName .. "TextRight" .. i] or tooltip["TextRight" .. i]
        if fsR then
            if not fsR.MR_SetTextHooked then
                fsR.MR_SetTextHooked = true
                fsR.MR_LineNum = i
                hooksecurefunc(fsR, "SetText", function(self) CheckAndReplace(self, tooltip) end)
                if fsR.SetFormattedText then
                    hooksecurefunc(fsR, "SetFormattedText", function(self) CheckAndReplace(self, tooltip) end)
                end
            end
            CheckAndReplace(fsR, tooltip)
        end
    end
end

local function InitTooltipHook(tooltip)
    if not tooltip then return end

    if not tooltip.MR_Hooked then
        tooltip.MR_Hooked = true       
        hooksecurefunc(tooltip, "AddLine", function() HookAllLines(tooltip) end)
        hooksecurefunc(tooltip, "AddDoubleLine", function() HookAllLines(tooltip) end)
        
        if tooltip.ClearLines then
            hooksecurefunc(tooltip, "ClearLines", function(self)
                self.MR_CompLine = nil
            end)
        end
        
        if tooltip.HookScript then
            pcall(function()
                tooltip:HookScript("OnHide", function(self)
                    self.MR_CompLine = nil
                end)
            end)
        end
    end

    HookAllLines(tooltip)
end

-- =========================================================================
-- 6. OPTIONS PANEL
-- =========================================================================
local function CreateOptionsPanel()
    local panel = CreateFrame("Frame", nil, InterfaceOptionsFramePanelContainer)
    
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("Percentage Ratings 设置")

    local function SafeSetText(cb, text)
        if not cb.Text then
            cb.Text = cb:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            cb.Text:SetPoint("LEFT", cb, "RIGHT", 5, 0)
        end
        cb.Text:SetText(text)
    end

    local function MakeCheckbox(label, key, parent, anchor, xOffset, yOffset)
        local cb = CreateFrame("CheckButton", nil, parent, "InterfaceOptionsCheckButtonTemplate")
        cb:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", xOffset or 0, yOffset or -5)
        SafeSetText(cb, label)
        cb:SetChecked(MidnightRatingsDB[key])
        cb:SetScript("OnClick", function(self) 
            MidnightRatingsDB[key] = self:GetChecked() 
        end)
        return cb
    end

    local function MakeColorSwatch(parent, dbKey, subKey, defR, defG, defB)
        local frame = CreateFrame("Button", nil, parent)
        frame:SetSize(20, 20)
        frame:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        
        local tex = frame:CreateTexture(nil, "OVERLAY")
        tex:SetAllPoints()
        local cData = subKey and MidnightRatingsDB[dbKey][subKey] or MidnightRatingsDB[dbKey]
        tex:SetColorTexture(cData.r, cData.g, cData.b)
        frame:SetNormalTexture(tex)

        local text = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        text:SetPoint("LEFT", frame, "RIGHT", 5, 0)

        frame:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText("颜色设置")
            GameTooltip:AddLine("左键点击选择新颜色。", 1, 1, 1)
            GameTooltip:AddLine("右键点击恢复默认设置。", 1, 0.82, 0)
            GameTooltip:Show()
        end)
        
        frame:SetScript("OnLeave", function() GameTooltip:Hide() end)

        frame:SetScript("OnClick", function(self, button)
            local targetData = subKey and MidnightRatingsDB[dbKey][subKey] or MidnightRatingsDB[dbKey]
            
            if button == "RightButton" then
                targetData.r, targetData.g, targetData.b = defR, defG, defB
                targetData.hex = RGBToHex(defR, defG, defB)
                tex:SetColorTexture(defR, defG, defB)
            else
                local info = {}
                info.r, info.g, info.b = targetData.r, targetData.g, targetData.b
                info.swatchFunc = function()
                    local r, g, b = ColorPickerFrame:GetColorRGB()
                    targetData.r, targetData.g, targetData.b = r, g, b
                    targetData.hex = RGBToHex(r, g, b)
                    tex:SetColorTexture(r, g, b)
                end
                info.cancelFunc = function(prev)
                    targetData.r, targetData.g, targetData.b = prev.r, prev.g, prev.b
                    targetData.hex = RGBToHex(prev.r, prev.g, prev.b)
                    tex:SetColorTexture(prev.r, prev.g, prev.b)
                end
                ColorPickerFrame:SetupColorPickerAndShow(info)
            end
        end)

        return frame, text
    end

    local lblDisplay = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    lblDisplay:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -20)
    lblDisplay:SetText("1. 显示选项")

    local cbAppend = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
    cbAppend:SetPoint("TOPLEFT", lblDisplay, "BOTTOMLEFT", 10, -10)
    SafeSetText(cbAppend, "+100急速（3.00%）")
    
    local cbReplace = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
    cbReplace:SetPoint("TOPLEFT", cbAppend, "BOTTOMLEFT", 0, -5)
    SafeSetText(cbReplace, "+3.00% 急速")

    local function RefreshRadios()
        cbAppend:SetChecked(MidnightRatingsDB.displayMode == "APPEND")
        cbReplace:SetChecked(MidnightRatingsDB.displayMode == "REPLACE")
    end

    cbAppend:SetScript("OnClick", function() MidnightRatingsDB.displayMode = "APPEND"; RefreshRadios() end)
    cbReplace:SetScript("OnClick", function() MidnightRatingsDB.displayMode = "REPLACE"; RefreshRadios() end)
    RefreshRadios()

    local cbShowRating = MakeCheckbox("替换模式下显示数值", "showRating", panel, cbReplace, 0, -5)
    local cbVers = MakeCheckbox("全能显示：伤害/减伤", "splitVersatility", panel, cbShowRating, 0, -5)

    local lblConv = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    lblConv:SetPoint("TOPLEFT", cbVers, "BOTTOMLEFT", -10, -20)
    lblConv:SetText("2. 转换选项")

    local cbEnchants = MakeCheckbox("转换附魔数值", "enableEnchants", panel, lblConv, 10, -10)
    local cbGems = MakeCheckbox("转换宝石数值", "enableGems", panel, cbEnchants, 0, -5)
    local cbCompare = MakeCheckbox("转换对比属性（按住Shift悬停查看）", "enableComparison", panel, cbGems, 0, -5)
    local cbProfs = MakeCheckbox("转换专业属性（采集与制造）", "enableProfessions", panel, cbCompare, 0, -5)
    local cbAuras = MakeCheckbox("转换增益/减益效果和法术属性（仅限在非战斗状态）", "enableAuras", panel, cbProfs, 0, -5)

    local lblColor = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    lblColor:SetPoint("TOPLEFT", cbAuras, "BOTTOMLEFT", -10, -20)
    lblColor:SetText("3. 颜色设置")

    local cbColorMaintain = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
    cbColorMaintain:SetPoint("TOPLEFT", lblColor, "BOTTOMLEFT", 10, -10)
    SafeSetText(cbColorMaintain, "文字颜色（匹配装备/宝石颜色）")

    local cbColorUnified = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
    cbColorUnified:SetPoint("TOPLEFT", cbColorMaintain, "BOTTOMLEFT", 0, -5)
    SafeSetText(cbColorUnified, "|cffFFFC03统一黄色|r")

    local cbColorCustom = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
    cbColorCustom:SetPoint("TOPLEFT", cbColorUnified, "BOTTOMLEFT", 0, -5)
    SafeSetText(cbColorCustom, "自定义颜色")

    local sCustom, tCustom = MakeColorSwatch(panel, "customColor", nil, DEFAULTS.customColor.r, DEFAULTS.customColor.g, DEFAULTS.customColor.b)
    tCustom:SetText("")
    sCustom:SetPoint("LEFT", cbColorCustom, "RIGHT", 100, 0)

    local cbColorStat = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
    cbColorStat:SetPoint("TOPLEFT", cbColorCustom, "BOTTOMLEFT", 0, -5)
    SafeSetText(cbColorStat, "属性颜色（自定义）")

    local sCrit, tCrit = MakeColorSwatch(panel, "statColors", "CRIT", DEFAULTS.statColors.CRIT.r, DEFAULTS.statColors.CRIT.g, DEFAULTS.statColors.CRIT.b)
    tCrit:SetText(STAT_CRITICAL_STRIKE)
    sCrit:SetPoint("TOPLEFT", cbColorStat, "BOTTOMLEFT", 20, -5)

    local sHaste, tHaste = MakeColorSwatch(panel, "statColors", "HASTE", DEFAULTS.statColors.HASTE.r, DEFAULTS.statColors.HASTE.g, DEFAULTS.statColors.HASTE.b)
    tHaste:SetText(STAT_HASTE)
    sHaste:SetPoint("LEFT", tCrit, "RIGHT", 15, 0)

    local sMastery, tMastery = MakeColorSwatch(panel, "statColors", "MASTERY", DEFAULTS.statColors.MASTERY.r, DEFAULTS.statColors.MASTERY.g, DEFAULTS.statColors.MASTERY.b)
    tMastery:SetText(STAT_MASTERY)
    sMastery:SetPoint("LEFT", tHaste, "RIGHT", 15, 0)

    local sVers, tVers = MakeColorSwatch(panel, "statColors", "VERS", DEFAULTS.statColors.VERS.r, DEFAULTS.statColors.VERS.g, DEFAULTS.statColors.VERS.b)
    tVers:SetText(STAT_VERSATILITY)
    sVers:SetPoint("TOPLEFT", sCrit, "BOTTOMLEFT", 0, -10)

    local sTert, tTert = MakeColorSwatch(panel, "statColors", "TERTIARY", DEFAULTS.statColors.TERTIARY.r, DEFAULTS.statColors.TERTIARY.g, DEFAULTS.statColors.TERTIARY.b)
    tTert:SetText("次属性")
    sTert:SetPoint("LEFT", tVers, "RIGHT", 15, 0)

    local function RefreshColorRadios()
        local mode = MidnightRatingsDB.colorMode
        cbColorMaintain:SetChecked(mode == "MAINTAIN")
        cbColorStat:SetChecked(mode == "STAT")
        cbColorUnified:SetChecked(mode == "UNIFIED")
        cbColorCustom:SetChecked(mode == "CUSTOM")
        
        if mode == "STAT" then
            sCrit:Show(); sHaste:Show(); sMastery:Show(); sVers:Show(); sTert:Show()
        else
            sCrit:Hide(); sHaste:Hide(); sMastery:Hide(); sVers:Hide(); sTert:Hide()
        end
        if mode == "CUSTOM" then sCustom:Show() else sCustom:Hide() end
    end

    cbColorMaintain:SetScript("OnClick", function() MidnightRatingsDB.colorMode = "MAINTAIN"; RefreshColorRadios() end)
    cbColorStat:SetScript("OnClick", function() MidnightRatingsDB.colorMode = "STAT"; RefreshColorRadios() end)
    cbColorUnified:SetScript("OnClick", function() MidnightRatingsDB.colorMode = "UNIFIED"; RefreshColorRadios() end)
    cbColorCustom:SetScript("OnClick", function() MidnightRatingsDB.colorMode = "CUSTOM"; RefreshColorRadios() end)
    RefreshColorRadios()

    return panel
end

-- =========================================================================
-- 7. LOADER & TOOLTIP WHITELIST
-- =========================================================================
local ALLOWED_TOOLTIPS = {
    ["GameTooltip"] = true,
    ["ItemRefTooltip"] = true,
    ["ShoppingTooltip1"] = true,
    ["ShoppingTooltip2"] = true,
    ["ItemRefShoppingTooltip1"] = true,
    ["ItemRefShoppingTooltip2"] = true,
    ["WorldMapTooltip"] = true,
    ["WorldMapCompareTooltip1"] = true,
    ["WorldMapCompareTooltip2"] = true,
    ["ItemSocketingDescription"] = true,
    ["ProfessionsRecipeTooltip"] = true, 
    ["EmbeddedItemTooltip"] = true,       
    ["RecipeTooltip"] = true,             
}

local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:RegisterEvent("PLAYER_LOGIN")

loader:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then InitializeDB() end
    if event == "PLAYER_LOGIN" then
        InitializeDB()
        for _, config in ipairs(STAT_CONFIG) do
            local statName = config.Name
            if statName then
                local safe = statName:gsub("-", "%%-")
                local ciSafe = safe:gsub("%a", function(c) return string.format("[%s%s]", string.upper(c), string.lower(c)) end)
                config.LowerName = string.lower(statName)
                
                STAT_PATTERNS[config.ID] = {
                    pat1 = "([%s\194\160]*)(|c%x%x%x%x%x%x%x%x)[%s\194\160]*([%+%-]?)[%s\194\160]*(%d[%d,%.]*)[%s\194\160]*(|r)([%s\194\160]*)" .. safe,
                    pat2 = "([%s\194\160]*)([%+%-]?)[%s\194\160]*(|c%x%x%x%x%x%x%x%x)[%s\194\160]*(%d[%d,%.]*)[%s\194\160]*(|r)([%s\194\160]*)" .. safe,
                    pat3 = "([%s\194\160]*)([%+%-]?)[%s\194\160]*(%d[%d,%.]*)([%s\194\160]*)" .. safe,
                    pat4 = "(" .. ciSafe .. ")([^%d%.%,]*by[%s\194\160]+[^%d|%+%-]*)([%+%-]?)(%d[%d,%.]*)([%s\194\160]*)(.?)",
                    pat5 = "(" .. ciSafe .. ")([^%d%.%,]*by[%s\194\160]+[^%d|%+%-]*)(|c%x%x%x%x%x%x%x%x)[%s\194\160]*([%+%-]?)[%s\194\160]*(%d[%d,%.]*)[%s\194\160]*(|r)([%s\194\160]*)(.?)",
                    pat6 = "(" .. ciSafe .. ")([^%d%.%,]*by[%s\194\160]+[^%d|%+%-]*)([%+%-]?)[%s\194\160]*(|c%x%x%x%x%x%x%x%x)[%s\194\160]*(%d[%d,%.]*)[%s\194\160]*(|r)([%s\194\160]*)(.?)",
                    pat7 = "([%s\194\160]*)(|c%x%x%x%x%x%x%x%x)[%s\194\160]*([%+%-]?)[%s\194\160]*(%d[%d,%.]*)([%s\194\160]*)" .. safe .. "([%s\194\160]*)(|r)",
                }
            end
        end

        pcall(function()
            local panel = CreateOptionsPanel()
            local category = Settings.RegisterCanvasLayoutCategory(panel, "Percentage Ratings")
            Settings.RegisterAddOnCategory(category)
            CATEGORY_ID = category.ID
        end)

        for name, _ in pairs(ALLOWED_TOOLTIPS) do
            local tt = _G[name]
            if tt then InitTooltipHook(tt) end
        end
    end
end)

local function ProcessTooltip(tooltip)
    if not tooltip then return end
    local isAllowed = false
    local current = tooltip
    for _ = 1, 4 do
        if not current then break end
        if current:GetName() and ALLOWED_TOOLTIPS[current:GetName()] then isAllowed = true; break end
        current = current:GetParent()
    end
    if not isAllowed then return end

    pcall(UpdateActiveRates) 
    tooltip.MR_CompLine = nil
    InitTooltipHook(tooltip)
end

if TooltipDataProcessor then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip) tooltip.MR_IsAura = false; ProcessTooltip(tooltip) end)
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Recipe, function(tooltip) tooltip.MR_IsAura = false; ProcessTooltip(tooltip) end)
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.UnitAura, function(tooltip) tooltip.MR_IsAura = true; ProcessTooltip(tooltip) end)
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Spell, function(tooltip) tooltip.MR_IsAura = true; ProcessTooltip(tooltip) end)
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Macro, function(tooltip) tooltip.MR_IsAura = true; ProcessTooltip(tooltip) end)
else
    GameTooltip:HookScript("OnTooltipSetItem", function(self) self.MR_IsAura = false; ProcessTooltip(self) end)
    GameTooltip:HookScript("OnTooltipSetUnitAura", function(self) self.MR_IsAura = true; ProcessTooltip(self) end)
    GameTooltip:HookScript("OnTooltipSetSpell", function(self) self.MR_IsAura = true; ProcessTooltip(self) end)
end