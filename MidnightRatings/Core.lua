-- =========================================================================
-- 1. SLASH COMMAND SETUP
-- =========================================================================
local ADDON_NAME = "MidnightRatings"
local CATEGORY_ID = nil
local L = MidnightRatingsLocale

SLASH_MIDNIGHTRATINGS1 = "/mr"
SLASH_MIDNIGHTRATINGS2 = "/midnightratings"
SLASH_MIDNIGHTRATINGS3 = "/pr"
SLASH_MIDNIGHTRATINGS4 = "/percentageratings"

SlashCmdList["MIDNIGHTRATINGS"] = function(msg)
    msg = msg and string.lower(string.trim(msg)) or ""
    
    if msg == "debug" then
        print("|cffFFFC03[Percentage Ratings]|r Active Conversion Rates:")
        UpdateActiveRates()
        for _, config in ipairs(STAT_CONFIG) do
            local rate = ACTIVE_RATES[config.ID]
            if rate then
                local statName = config.Name or tostring(config.ID)
                print(string.format("  - %s: %.2f rating per 1%%", statName, rate))
            end
        end
        return
    end

    if CATEGORY_ID then
        Settings.OpenToCategory(CATEGORY_ID)
    else
        print(L["ERROR_MENU_FAILED"])
        print(L["ERROR_RELOAD_SUGGEST"])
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
local ENCHANT_TERMS = { "enchant", "verzaubert", "enchanté", "encantamiento", "incantamento", "чары", "마법부여", "附魔" }

-- =========================================================================
-- 3. HELPER FUNCTIONS
-- =========================================================================
local function RGBToHex(r, g, b)
    return string.format("%02x%02x%02x", math.floor(r*255+0.5), math.floor(g*255+0.5), math.floor(b*255+0.5))
end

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

function UpdateActiveRates()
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
            local ok, effRate, rRate = pcall(function()
                local r = GetCombatRating(config.ID)
                local b = GetCombatRatingBonus(config.ID)
                
                if config.ID == CR_MASTERY and b then
                    b = b * masteryCoefficient
                end
                
                if r and b and r > 0 and b > 0 then
                    local rawRate = r / b
                    local effectiveRate = rawRate
                    
                    if config.ID == CR_HASTE_MELEE then 
                        effectiveRate = rawRate / hasteMultiplier 
                    end
                    
                    return effectiveRate, rawRate
                end
            end)
            
            if ok and effRate then
                ACTIVE_RATES[config.ID] = effRate
                MidnightRatingsDB.savedRates[config.ID] = effRate 
                
                if not baseRate and config.Rel == 1.0 and config.ID == CR_CRIT_MELEE then
                    baseRate = rRate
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
    elseif db.colorMode == "UNIFIED" then return "fffc03"
    elseif db.statColors and db.statColors.CRIT then return db.statColors.CRIT.hex
    else return "fffc03" end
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
    if type(afterChar) == "string" and (string.sub(afterChar, 1, 1) == "%" or string.sub(afterChar, 1, 1) == "(") then
        return statMatched .. bySpace .. (cStart or "") .. (sign or "") .. valStr .. (cEnd or "") .. (space or "") .. afterChar
    end

    local lSpace = string.lower(bySpace)
    if string.len(lSpace) > 40 or 
       string.find(lSpace, ",") or 
       string.find(lSpace, "/") or 
       string.find(lSpace, " or ") or 
       string.find(lSpace, " and ") or 
       string.find(lSpace, " oder ") or 
       string.find(lSpace, " und ") or 
       string.find(lSpace, " ou ") or 
       string.find(lSpace, " o ") then
        return statMatched .. bySpace .. (cStart or "") .. (sign or "") .. valStr .. (cEnd or "") .. (space or "") .. afterChar
    end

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

local function ProcessText(text, isGreen, db, inComparisonBlock, isAura)
    local lowerText = text:lower()
    local isEnchant = false
    
    if L["ENCHANT_MATCH"] and string.find(lowerText, string.lower(L["ENCHANT_MATCH"])) then
        isEnchant = true
    else
        for _, term in ipairs(ENCHANT_TERMS) do
            if string.find(lowerText, term) then
                isEnchant = true
                break
            end
        end
    end

    local isDualStat = string.find(text, L["AND"] or " and ") and string.find(text, "%+")
    local isGemLine = ((not isGreen and string.find(text, "%+")) or isDualStat) and (not isEnchant)
    local isProfession = string.find(text, ITEM_MOD_FINESSE_SHORT) or string.find(text, ITEM_MOD_PERCEPTION_SHORT) or string.find(text, ITEM_MOD_DEFTNESS_SHORT) or string.find(text, ITEM_MOD_RESOURCEFULNESS_SHORT) or string.find(text, ITEM_MOD_MULTICRAFT_SHORT) or string.find(text, ITEM_MOD_INGENUITY_SHORT) or string.find(text, ITEM_MOD_CRAFTING_SPEED_SHORT)
    
    if isEnchant and not db.enableEnchants then return text, false end
    if isGemLine and not db.enableGems then return text, false end
    if inComparisonBlock and not db.enableComparison then return text, false end
    if isProfession and not db.enableProfessions then return text, false end

    local newText = text
    local changed = false

    -- 3-TIER COLOR-AWARE MASKING: Prevent UI colors from hiding time values
    local masks = {}
    local maskIdx = 0
    
    local timePatterns = {
        "[Ss][Ee][KkCcGg][A-Za-z]*%.?",
        "[Mm][Ii][Nn][A-Za-z]*%.?",
        "[Hh][Rr][Ss]?[A-Za-z]*%.?",
        "[Hh][Oo][A-Za-z]*%.?",
        "[Ss][Tt][Uu][Nn][A-Za-z]*%.?"
    }

    for _, tWord in ipairs(timePatterns) do
        -- 1. Number is wrapped in color codes (e.g., |cFFFFFFFF10|r sec)
        newText = string.gsub(newText, "(|c%x%x%x%x%x%x%x%x)(%d+)(|r)([%s\194\160]*)(" .. tWord .. ")", function(c1, num, c2, space, word)
            maskIdx = maskIdx + 1
            local token = "{T" .. string.char(64 + maskIdx) .. "}"
            masks[token] = c1 .. num .. c2 .. space .. word
            return token
        end)
        
        -- 2. Whole string is wrapped in color codes (e.g., |cFFFFFFFF10 sec|r)
        newText = string.gsub(newText, "(|c%x%x%x%x%x%x%x%x)(%d+)([%s\194\160]*)(" .. tWord .. ")(|r)", function(c1, num, space, word, c2)
            maskIdx = maskIdx + 1
            local token = "{T" .. string.char(64 + maskIdx) .. "}"
            masks[token] = c1 .. num .. space .. word .. c2
            return token
        end)
        
        -- 3. Standard plain text (e.g., 10 sec)
        newText = string.gsub(newText, "(%d+)([%s\194\160]*)(" .. tWord .. ")", function(num, space, word)
            maskIdx = maskIdx + 1
            local token = "{T" .. string.char(64 + maskIdx) .. "}"
            masks[token] = num .. space .. word
            return token
        end)
    end

    for _, config in ipairs(STAT_CONFIG) do
        local statName = config.Name
        local rate = ACTIVE_RATES[config.ID]
        local pats = STAT_PATTERNS[config.ID]

        if rate and statName and pats and config.ciSafe and string.find(newText, config.ciSafe) then
            
            local alreadyDone = string.find(newText, config.ciSafe .. " %(") or string.find(newText, "%%|r " .. config.ciSafe) or string.find(newText, "%% " .. config.ciSafe)
            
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
    
    if maskIdx > 0 then
        newText = string.gsub(newText, "%{T[A-Z]%}", masks)
    end
    
    return newText, changed
end

-- =========================================================================
-- 5. OPTIONS PANEL
-- =========================================================================
local function CreateOptionsPanel()
    local panel = CreateFrame("Frame", nil, nil)
    
    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText(L["PANEL_TITLE"])

    local function SafeSetText(cb, text)
        if not cb.Text then
            cb.Text = cb:CreateFontString(nil, "OVERLAY", "GameFontNormal")
            cb.Text:SetPoint("LEFT", cb, "RIGHT", 5, 0)
        end
        cb.Text:SetText(text)
    end

    local function MakeCheckbox(label, key, parent, anchor, xOffset, yOffset)
        local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
        cb:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", xOffset or 0, yOffset or -5)
        SafeSetText(cb, label)
        cb:SetChecked(MidnightRatingsDB[key])
        cb:SetScript("OnClick", function(self) MidnightRatingsDB[key] = self:GetChecked() end)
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
            GameTooltip:SetText(L["COLOR_TOOLTIP_TITLE"])
            GameTooltip:AddLine(L["COLOR_TOOLTIP_LEFT"], 1, 1, 1)
            GameTooltip:AddLine(L["COLOR_TOOLTIP_RIGHT"], 1, 0.82, 0)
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
    lblDisplay:SetText(L["DISPLAY_OPTIONS"])

    local cbAppend = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
    cbAppend:SetPoint("TOPLEFT", lblDisplay, "BOTTOMLEFT", 10, -10)
    SafeSetText(cbAppend, L["APPEND_MODE"])
    
    local cbReplace = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
    cbReplace:SetPoint("TOPLEFT", cbAppend, "BOTTOMLEFT", 0, -5)
    SafeSetText(cbReplace, L["REPLACE_MODE"])

    local function RefreshRadios()
        cbAppend:SetChecked(MidnightRatingsDB.displayMode == "APPEND")
        cbReplace:SetChecked(MidnightRatingsDB.displayMode == "REPLACE")
    end

    cbAppend:SetScript("OnClick", function() MidnightRatingsDB.displayMode = "APPEND"; RefreshRadios() end)
    cbReplace:SetScript("OnClick", function() MidnightRatingsDB.displayMode = "REPLACE"; RefreshRadios() end)
    RefreshRadios()

    local cbShowRating = MakeCheckbox(L["SHOW_RATING"], "showRating", panel, cbReplace, 0, -5)
    local cbVers = MakeCheckbox(L["SPLIT_VERS"], "splitVersatility", panel, cbShowRating, 0, -5)

    local lblConv = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    lblConv:SetPoint("TOPLEFT", cbVers, "BOTTOMLEFT", -10, -20)
    lblConv:SetText(L["CONVERSION_FILTERS"])

    local cbEnchants = MakeCheckbox(L["ENABLE_ENCHANTS"], "enableEnchants", panel, lblConv, 10, -10)
    local cbGems = MakeCheckbox(L["ENABLE_GEMS"], "enableGems", panel, cbEnchants, 0, -5)
    local cbCompare = MakeCheckbox(L["ENABLE_COMPARISON"], "enableComparison", panel, cbGems, 0, -5)
    local cbProfs = MakeCheckbox(L["ENABLE_PROFESSIONS"], "enableProfessions", panel, cbCompare, 0, -5)
    local cbAuras = MakeCheckbox(L["ENABLE_AURAS"], "enableAuras", panel, cbProfs, 0, -5)

    local lblColor = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    lblColor:SetPoint("TOPLEFT", cbAuras, "BOTTOMLEFT", -10, -20)
    lblColor:SetText(L["COLOR_SETTINGS"])

    local cbColorMaintain = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
    cbColorMaintain:SetPoint("TOPLEFT", lblColor, "BOTTOMLEFT", 10, -10)
    SafeSetText(cbColorMaintain, L["COLOR_MAINTAIN"])

    local cbColorUnified = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
    cbColorUnified:SetPoint("TOPLEFT", cbColorMaintain, "BOTTOMLEFT", 0, -5)
    SafeSetText(cbColorUnified, L["COLOR_UNIFIED"])

    local cbColorCustom = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
    cbColorCustom:SetPoint("TOPLEFT", cbColorUnified, "BOTTOMLEFT", 0, -5)
    SafeSetText(cbColorCustom, L["COLOR_CUSTOM"])

    local sCustom, tCustom = MakeColorSwatch(panel, "customColor", nil, DEFAULTS.customColor.r, DEFAULTS.customColor.g, DEFAULTS.customColor.b)
    tCustom:SetText("")
    sCustom:SetPoint("LEFT", cbColorCustom, "RIGHT", 100, 0)

    local cbColorStat = CreateFrame("CheckButton", nil, panel, "UIRadioButtonTemplate")
    cbColorStat:SetPoint("TOPLEFT", cbColorCustom, "BOTTOMLEFT", 0, -5)
    SafeSetText(cbColorStat, L["COLOR_STAT"])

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
    tTert:SetText(L["STAT_TERTIARY"])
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
-- 6. LOADER & NATIVE PROCESSOR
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
                
                ciSafe = ciSafe:gsub("%[Ee%]%[Rr%]([%s\194\160]+)", "[Ee][NnRrSsMm]*%1")
                ciSafe = ciSafe:gsub("%[Ee%]%[Rr%]$", "[Ee][NnRrSsMm]*")
                ciSafe = ciSafe:gsub("%[Ee%]%[Ss%]([%s\194\160]+)", "[Ee][NnRrSsMm]*%1")
                ciSafe = ciSafe:gsub("%[Ee%]%[Ss%]$", "[Ee][NnRrSsMm]*")

                config.ciSafe = ciSafe
                
                STAT_PATTERNS[config.ID] = {
                    pat1 = "([%s\194\160]*)(|c%x%x%x%x%x%x%x%x)[%s\194\160]*([%+%-]?)[%s\194\160]*(%d[%d,%.]*)[%s\194\160]*(|r)([%s\194\160]*)" .. ciSafe,
                    pat2 = "([%s\194\160]*)([%+%-]?)[%s\194\160]*(|c%x%x%x%x%x%x%x%x)[%s\194\160]*(%d[%d,%.]*)[%s\194\160]*(|r)([%s\194\160]*)" .. ciSafe,
                    pat3 = "([%s\194\160]*)([%+%-]?)[%s\194\160]*(%d[%d,%.]*)([%s\194\160]*)" .. ciSafe,
                    pat4 = "(" .. ciSafe .. ")([^%d%.%,|%+%-]+)([%+%-]?)(%d[%d,%.]*)([%s\194\160]*)(%S*)",
                    pat5 = "(" .. ciSafe .. ")([^%d%.%,|%+%-]+)(|c%x%x%x%x%x%x%x%x)[%s\194\160]*([%+%-]?)[%s\194\160]*(%d[%d,%.]*)[%s\194\160]*(|r)([%s\194\160]*)(%S*)",
                    pat6 = "(" .. ciSafe .. ")([^%d%.%,|%+%-]+)([%+%-]?)[%s\194\160]*(|c%x%x%x%x%x%x%x%x)[%s\194\160]*(%d[%d,%.]*)[%s\194\160]*(|r)([%s\194\160]*)(%S*)",
                    pat7 = "([%s\194\160]*)(|c%x%x%x%x%x%x%x%x)[%s\194\160]*([%+%-]?)[%s\194\160]*(%d[%d,%.]*)([%s\194\160]*)" .. ciSafe .. "([%s\194\160]*)(|r)",
                }
            end
        end

        pcall(function()
            local panel = CreateOptionsPanel()
            local category = Settings.RegisterCanvasLayoutCategory(panel, "Percentage Ratings")
            Settings.RegisterAddOnCategory(category)
            CATEGORY_ID = category.ID
        end)
    end
end)

-- Execute only ONCE per tooltip build. No hooks!
local function ProcessTooltip(tooltip, tooltipDataType)
    if not tooltip or type(tooltip) ~= "table" then return end
    
    local tooltipName = tooltip:GetName()
    if not tooltipName or not ALLOWED_TOOLTIPS[tooltipName] then return end

    local db = MidnightRatingsDB or DEFAULTS
    
    local isAura = (tooltipDataType == Enum.TooltipDataType.UnitAura or tooltipDataType == Enum.TooltipDataType.Spell or tooltipDataType == Enum.TooltipDataType.Macro)
    if isAura and not db.enableAuras then return end

    UpdateActiveRates()

    local numLines = tooltip:NumLines()
    if not numLines or numLines == 0 then return end
    
    local tooltipData = tooltip.GetTooltipData and tooltip:GetTooltipData() or tooltip.tooltipData
    
    local function SafeGetText(fs, lineIndex, isRight)
        local text = nil
        local ok, res = pcall(function()
            if tooltipData and tooltipData.lines and tooltipData.lines[lineIndex] then
                local lineData = tooltipData.lines[lineIndex]
                return isRight and lineData.rightText or lineData.leftText
            end
        end)
        if ok and res then text = res end
        
        if not text and fs then
            local ok2, fsText = pcall(function() return fs:GetText() end)
            if ok2 then text = fsText end
        end
        return text
    end

    local function SafeStringCheck(text, pattern)
        if not text then return false end
        local ok, result = pcall(function() 
            if type(text) ~= "string" then return false end
            return string.find(string.lower(text), pattern) ~= nil
        end)
        return ok and result
    end
    
    local function IsValidStatText(text)
        if not text then return false end
        local ok, result = pcall(function() 
            return type(text) == "string" and text ~= "" and string.find(text, "%d") ~= nil
        end)
        return ok and result
    end

    local function SafeIsGreen(fs)
        if not fs then return false end
        local ok, isGreen = pcall(function()
            local r, g, b = fs:GetTextColor()
            return (r and g and b) and ((g > r + 0.2) and (g > b + 0.2)) or false
        end)
        return ok and isGreen
    end

    local compLine = nil
    
    for i = 1, numLines do
        local fsL = _G[tooltipName .. "TextLeft" .. i]
        local text = SafeGetText(fsL, i, false)
        
        if SafeStringCheck(text, L["COMPARISON_CHANGES"]) or 
           SafeStringCheck(text, L["COMPARISON_REPLACE"]) or 
           SafeStringCheck(text, L["COMPARISON_EQUIPPED"]) then
            compLine = i
            break
        end
    end

    for i = 1, numLines do
        local inComparisonBlock = compLine and (i > compLine)
        
        local fsL = _G[tooltipName .. "TextLeft" .. i]
        if fsL then
            local text = SafeGetText(fsL, i, false)
            if IsValidStatText(text) then
                local isGreen = SafeIsGreen(fsL)
                
                local success, newText, changed = pcall(ProcessText, text, isGreen, db, inComparisonBlock, isAura)
                if success and changed and newText then
                    pcall(function() fsL:SetText(newText) end)
                end
            end
        end
        
        local fsR = _G[tooltipName .. "TextRight" .. i]
        if fsR then
            local text = SafeGetText(fsR, i, true)
            if IsValidStatText(text) then
                local isGreen = SafeIsGreen(fsR)
                
                local success, newText, changed = pcall(ProcessText, text, isGreen, db, inComparisonBlock, isAura)
                if success and changed and newText then
                    pcall(function() fsR:SetText(newText) end)
                end
            end
        end
    end
end

if TooltipDataProcessor then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tt) ProcessTooltip(tt, Enum.TooltipDataType.Item) end)
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Recipe, function(tt) ProcessTooltip(tt, Enum.TooltipDataType.Recipe) end)
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.UnitAura, function(tt) ProcessTooltip(tt, Enum.TooltipDataType.UnitAura) end)
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Spell, function(tt) ProcessTooltip(tt, Enum.TooltipDataType.Spell) end)
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Macro, function(tt) ProcessTooltip(tt, Enum.TooltipDataType.Macro) end)
else
    GameTooltip:HookScript("OnTooltipSetItem", function(self) ProcessTooltip(self, Enum.TooltipDataType.Item) end)
    GameTooltip:HookScript("OnTooltipSetUnitAura", function(self) ProcessTooltip(self, Enum.TooltipDataType.UnitAura) end)
    GameTooltip:HookScript("OnTooltipSetSpell", function(self) ProcessTooltip(self, Enum.TooltipDataType.Spell) end)
end