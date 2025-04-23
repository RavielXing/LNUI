local addonName, Cell = ...
local L = Cell.L
local F = Cell.funcs
local I = Cell.iFuncs

function F.Revise()
    local dbRevision = CellDB["revise"] and tonumber(string.match(CellDB["revise"], "%d+")) or 0
    F.Debug("DBRevision:", dbRevision)

    local charaDbRevision
    if CellCharacterDB then
        charaDbRevision = CellCharacterDB["revise"] and tonumber(string.match(CellCharacterDB["revise"], "%d+")) or 0
        F.Debug("CharaDBRevision:", charaDbRevision)
    end

    if CellDB["revise"] and dbRevision < Cell.MIN_VERSION then -- update from an unsupported version
        local f = CreateFrame("Frame")
        f:RegisterEvent("PLAYER_ENTERING_WORLD")
        f:SetScript("OnEvent", function()
            f:UnregisterAllEvents()
            local popup = Cell.CreateConfirmPopup(CellAnchorFrame, 260, L["RESET"].."\n"..L["RESET_YES_NO"], function()
                CellDB = nil
                CellCharacterDB = nil
                ReloadUI()
            end)
            popup:SetPoint("TOPLEFT")
        end)
        return
    end

    if CellCharacterDB and CellCharacterDB["revise"] and charaDbRevision < Cell.MIN_VERSION then -- update from an unsupported version
        local f = CreateFrame("Frame")
        f:RegisterEvent("PLAYER_ENTERING_WORLD")
        f:SetScript("OnEvent", function()
            f:UnregisterAllEvents()
            local popup = Cell.CreateConfirmPopup(CellAnchorFrame, 260, L["RESET_CHARACTER"].."\n|cFFB7B7B7"..L["RESET_INCLUDES"].."|r\n"..L["RESET_YES_NO"], function()
                CellCharacterDB = nil
                ReloadUI()
            end)
            popup:SetPoint("TOPLEFT")
        end)
        return
    end

    -- r240-release
    if CellDB["revise"] and dbRevision < 240 then
        CellDB["general"]["alwaysUpdateAuras"] = CellDB["general"]["alwaysUpdateBuffs"] or CellDB["general"]["alwaysUpdateDebuffs"]
    end


    -- r241-release
    if CellDB["revise"] and dbRevision < 241 then
        if type(CellDB["nicknames"]["blacklist"]) ~= "table" then
            CellDB["nicknames"]["blacklist"] = {}
        end

        if type(CellDB["appearance"]["colorThresholds"]) ~= "table" then
            CellDB["appearance"]["colorThresholds"] = CellDB["appearance"]["gradientColors"]
            CellDB["appearance"]["gradientColors"] = nil
            tinsert(CellDB["appearance"]["colorThresholds"], true)
            CellDB["appearance"]["colorThresholdsLoss"] = CellDB["appearance"]["gradientColorsLoss"]
            CellDB["appearance"]["gradientColorsLoss"] = nil
            tinsert(CellDB["appearance"]["colorThresholdsLoss"], true)
        end

        if CellDB["appearance"]["barColor"][1] == "gradient" then
            CellDB["appearance"]["barColor"][1] = "threshold1"
        elseif CellDB["appearance"]["barColor"][1] == "gradient2" then
            CellDB["appearance"]["barColor"][1] = "threshold2"
        elseif CellDB["appearance"]["barColor"][1] == "gradient3" then
            CellDB["appearance"]["barColor"][1] = "threshold3"
        end

        if CellDB["appearance"]["lossColor"][1] == "gradient" then
            CellDB["appearance"]["lossColor"][1] = "threshold1"
        elseif CellDB["appearance"]["lossColor"][1] == "gradient2" then
            CellDB["appearance"]["lossColor"][1] = "threshold2"
        elseif CellDB["appearance"]["lossColor"][1] == "gradient3" then
            CellDB["appearance"]["lossColor"][1] = "threshold3"
        end
    end

    -- r243-release
    if CellDB["revise"] and dbRevision < 243 then
        if Cell.isRetail then
            local spells = {
                439506, -- 钻地冲击
                429545, -- 噤声齿轮
                424888, -- 震地猛击
                463248, -- 排斥
                321828, -- 拍手手
                323057, -- 灵魂之箭
                333479, -- 吐疫
                454438, -- 艾泽里特炸药
                272571, -- 窒息之水
                257063, -- 盐渍飞弹
                431491, -- 污邪斩击
                451119, -- 深渊轰击
                428711, -- 火成岩锤
                459210, -- 暗影爪击
                256709, -- 钢刃之歌
                434786, -- 蛛网箭
                451971, -- 熔岩之拳
                451224, -- 暗影烈焰笼罩
                451364, -- 残忍打击
                451261, -- 大地之箭
                449444, -- 熔火乱舞
                450100, -- 碾碎
                463217, -- 心能挥砍
            }
            for _, spell in pairs(spells) do
                if not F.TContains(CellDB["targetedSpellsList"], spell) then
                    tinsert(CellDB["targetedSpellsList"], spell)
                end
            end
            Cell.vars.targetedSpellsList = F.ConvertTable(CellDB["targetedSpellsList"])
        end

        for _, layout in pairs(CellDB["layouts"]) do
            for _, i in pairs(layout["indicators"]) do
                if i.type == "text" then
                    if not i.stack then
                        i.stack = {
                            true,
                            i.circledStackNums,
                        }
                        i.circledStackNums = nil
                    end
                end
            end
        end
    end

    -- r244-release
    if CellDB["revise"] and dbRevision < 244 then
        for _, layout in pairs(CellDB["layouts"]) do
            for i, t in pairs(layout["indicators"]) do
                if t.indicatorName == "healthText" then
                    layout["indicators"][i] = F.Copy(Cell.defaults.layout.indicators[Cell.defaults.indicatorIndices.healthText])
                elseif t.indicatorName == "powerText" then
                    if not t.filters then
                        t.filters = F.Copy(Cell.defaults.layout.indicators[Cell.defaults.indicatorIndices.powerText].filters)
                    end
                end

                -- position
                if t.position and #t.position == 4 then
                    local relativeTo
                    if t.indicatorName == "nameText" then
                        relativeTo = "healthBar"
                    elseif t.indicatorName == "shieldBar" then
                        relativeTo = nil
                    else
                        relativeTo = "button"
                    end
                    tinsert(t.position, 2, relativeTo)
                end
            end

            if Cell.isVanilla then
                layout["powerFilters"] = F.Copy(Cell.defaults.layout.powerFilters)
            end
        end

        -- disable snippets
        F.DisableSnippets()
    end

    -- r245-release
    if CellDB["revise"] and dbRevision < 245 then
        for _, layout in pairs(CellDB["layouts"]) do
            for _, i in pairs(layout["indicators"]) do
                if i.indicatorName == "healthText" then
                    if not i.format.health2 then
                        i.format.health1 = i.format.health
                        i.format.health2 = {
                            ["format"] = "none",
                            ["color"] = {"custom_color", {1, 1, 1}},
                            ["hideIfEmptyOrFull"] = false,
                            ["delimiter"] = " ",
                        }
                        i.format.health = nil
                    end
                end
            end
        end
    end

    -- r246-release
    if CellDB["revise"] and dbRevision < 246 then
        for _, layout in pairs(CellDB["layouts"]) do
            if type(layout.pet.soloEnabled) ~= "boolean" then
                layout.pet.soloEnabled = true
            end

            for _, i in pairs(layout["indicators"]) do
                if i.indicatorName == "defensiveCooldowns" or i.indicatorName == "externalCooldowns" or i.indicatorName == "allCooldowns"
                or i.type == "icon" or i.type == "icons" or i.type == "bar" or i.type == "bars"
                or i.type == "rect" or i.type == "block" or i.type == "blocks"then
                    if not i.glowOptions then
                        i.glowOptions = {"None", {0.95, 0.95, 0.32, 1}}
                    end
                end

                if i.type == "bar" or i.type == "bars" then
                    if type(i.maxValue) ~= "table" or #i.maxValue ~= 3 then
                        i.maxValue = {false, 10, true}
                    end
                end
            end
        end

        for instanceId, iTable in pairs(CellDB["raidDebuffs"]) do
            for bossId, bTable in pairs(iTable) do
                for spellId, sTable in pairs(bTable) do
                    if not sTable["glowTarget"] then
                        sTable["glowTarget"] = "button"
                    end
                end
            end
        end

        if strfind(CellDB["snippets"][0]["code"], "CELL_SHOW_RAID_PET_OWNER_NAME") then
            CellDB["snippets"][0]["code"] = CellDB["snippets"][0]["code"]:gsub("CELL_SHOW_RAID_PET_OWNER_NAME", "CELL_SHOW_GROUP_PET_OWNER_NAME")
            CellDB["snippets"][0]["code"] = CellDB["snippets"][0]["code"]:gsub("show raid pet owner name", "show group pet owner name")
        elseif not strfind(CellDB["snippets"][0]["code"], "CELL_SHOW_GROUP_PET_OWNER_NAME") then
            CellDB["snippets"][0]["code"] = CellDB["snippets"][0]["code"].."\n\n-- show group pet owner name (\"VEHICLE\", \"NAME\", nil)\nCELL_SHOW_GROUP_PET_OWNER_NAME = nil"
        end

        if not CellDB["tools"]["battleResTimer"] then
            CellDB["tools"]["battleResTimer"] = {CellDB["tools"]["showBattleRes"] and true or false, false, {}}
            CellDB["tools"]["showBattleRes"] = nil
        end
    end

    -- r247-release
    if CellDB["revise"] and dbRevision < 247 then
        CellDB["appearance"]["scale"] = 1
    end

    -- r250-release
    if CellDB["revise"] and dbRevision < 250 then
        for _, layout in pairs(CellDB["layouts"]) do
            for _, i in pairs(layout["indicators"]) do
                if i.type == "icons" then -- fix Healers
                    if not i.glowOptions then
                        i.glowOptions = {"None", {0.95, 0.95, 0.32, 1}}
                    end
                end
            end
        end

        if Cell.isRetail then
            -- 伤逝剧场
            if not F.TContains(CellDB["targetedSpellsList"], 342675) then -- 骨矛
                tinsert(CellDB["targetedSpellsList"], 342675)
            end
            if not F.TContains(CellDB["targetedSpellsList"], 320644) then -- 残酷连击
                tinsert(CellDB["targetedSpellsList"], 320644)
            end
            if not F.TContains(CellDB["targetedSpellsList"], 323515) then -- 仇恨打击
                tinsert(CellDB["targetedSpellsList"], 323515)
            end
            if not F.TContains(CellDB["targetedSpellsList"], 1217138) then -- 通灵箭
                tinsert(CellDB["targetedSpellsList"], 1217138)
            end

            -- 圣焰隐修院
            if not F.TContains(CellDB["targetedSpellsList"], 424414) then -- 贯穿护甲
                tinsert(CellDB["targetedSpellsList"], 424414)
            end
            if not F.TContains(CellDB["targetedSpellsList"], 427583) then -- 忏悔
                tinsert(CellDB["targetedSpellsList"], 427583)
            end
            if not F.TContains(CellDB["targetedSpellsList"], 447270) then -- 掷矛
                tinsert(CellDB["targetedSpellsList"], 447270)
            end
            if not F.TContains(CellDB["targetedSpellsList"], 448515) then -- 神圣审判
                tinsert(CellDB["targetedSpellsList"], 448515)
            end

            -- 暗焰裂口
            if not F.TContains(CellDB["targetedSpellsList"], 421277) then -- 暗焰之锄
                tinsert(CellDB["targetedSpellsList"], 421277)
            end
            if not F.TContains(CellDB["targetedSpellsList"], 427011) then -- 暗影冲击
                tinsert(CellDB["targetedSpellsList"], 427011)
            end
            if not F.TContains(CellDB["targetedSpellsList"], 422245) then -- 穿岩凿
                tinsert(CellDB["targetedSpellsList"], 422245)
            end
            if not F.TContains(CellDB["targetedSpellsList"], 422116) then -- 鲁莽冲锋
                tinsert(CellDB["targetedSpellsList"], 422116)
            end

            -- 燧酿酒庄
            if not F.TContains(CellDB["targetedSpellsList"], 432229) then -- 醉酿投
                tinsert(CellDB["targetedSpellsList"], 432229)
            end
            if not F.TContains(CellDB["targetedSpellsList"], 439031) then -- 干杯勾拳
                tinsert(CellDB["targetedSpellsList"], 439031)
            end
            if not F.TContains(CellDB["targetedSpellsList"], 436592) then -- 点钞大炮
                tinsert(CellDB["targetedSpellsList"], 436592)
            end
            if not F.TContains(CellDB["targetedSpellsList"], 440134) then -- 蜂蜜料汁
                tinsert(CellDB["targetedSpellsList"], 440134)
            end
        end
    end

    -- ----------------------------------------------------------------------- --
    --            update from old versions, validate all indicators            --
    -- ----------------------------------------------------------------------- --
    if CellDB["revise"] and CellDB["revise"] ~=  Cell.version then
        for layoutName, layout in pairs(CellDB["layouts"]) do
            local toValidate = F.Copy(Cell.defaults.indicatorIndices)
            local temp = {}

            -- built-ins
            for i, t in ipairs(layout["indicators"]) do
                local name = t["indicatorName"]
                local correctIndex = toValidate[name]

                if t["type"] == "built-in" and correctIndex then
                    F.Debug(layoutName, "CORRECT_FOUND", correctIndex, name)
                    temp[correctIndex] = t
                    -- remove validated
                    toValidate[name] = nil
                end
            end

            -- fix missing indicators
            for name, index in pairs(toValidate) do
                F.Debug(layoutName, "FIXED_MISSING", index, name)
                temp[index] = F.Copy(Cell.defaults.layout.indicators[index])
            end

            --? check again
            local maxKey = 0
            for i in pairs(temp) do
                maxKey = max(maxKey, i)
            end
            for i = 1, maxKey do
                if i <= Cell.defaults.builtIns then
                    if not temp[i] or i ~= Cell.defaults.indicatorIndices[temp[i]["indicatorName"]] then
                        F.Debug(layoutName, "RESET_WRONG", i, name)
                        temp[i] = F.Copy(Cell.defaults.layout.indicators[i])
                    end
                else
                    temp[i] = nil
                end
            end

            -- customs
            for i, t in pairs(layout["indicators"]) do
                if t["type"] ~= "built-in" then
                    tinsert(temp, t)
                end
            end

            layout["indicators"] = temp
        end
    end

    --! update custom indicator names
    for _, layout in pairs(CellDB["layouts"]) do
        local index = 1
        for i, t in ipairs(layout["indicators"]) do
            if t["type"] ~= "built-in" then
                t["indicatorName"] = "indicator"..index
                index = index + 1
            end
        end
    end

    CellDB["revise"] = Cell.version
    if CellCharacterDB then
        CellCharacterDB["revise"] = Cell.version
    end
end