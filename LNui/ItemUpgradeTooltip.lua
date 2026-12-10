U1PLUG["ItemUpgradeTooltip"] = function()
do
    local TRACK_SPAN = 16
    local trackMinItemLevels = {
        -- 简体中文 (国服)
        ["冒险者"] = 266, ["老兵"] = 279, ["勇士"] = 292, ["英雄"] = 305, ["神话"] = 318,
        ["冒險者"] = 266, ["精兵"] = 279, ["冠軍"] = 292, ["英雄"] = 305, ["神話"] = 318,
        ["Adventurer"] = 266, ["Veteran"] = 279, ["Champion"] = 292, ["Hero"] = 305, ["Myth"] = 318,
    }
    local PROGRESS_PATTERN = "%d+/%d+"

    local function StripColors(text)

        if type(text) ~= "string" then
            return nil
        end

        text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")

        return text:match("^%s*(.-)%s*$")
    end

    local function HasRange(text)
        local plain = StripColors(text)

        return plain ~= nil and plain:find("%(%d+ %- %d+%)", 1) ~= nil
    end

    local function LooksLikeUpgradeLine(text)
        local plain = StripColors(text)

        return plain ~= nil and plain:find(PROGRESS_PATTERN) ~= nil
    end

    local function MatchTrackName(text)

        for trackName in pairs(trackMinItemLevels) do
            if text:find(trackName, 1, true) then
                return trackName
            end
        end

        return nil
    end

    local function GetItemLink(tooltip)

        if TooltipUtil and TooltipUtil.GetDisplayedItem then
            local _, link = TooltipUtil.GetDisplayedItem(tooltip)

            if link then
                return link
            end
        end

        if tooltip.GetItem then
            local _, link = tooltip:GetItem()

            if link then
                return link
            end
        end
    end

    local function GetTrackRange(link)
        local info = C_Item.GetItemUpgradeInfo(link)

        if not info then
            return nil
        end

        local trackName = StripColors(info.trackString)

        if not trackName or trackName == "" then
            return nil
        end

        trackName = trackName:gsub("%s*" .. PROGRESS_PATTERN .. "$", "")
        trackName = trackName:match("^%s*(.-)%s*$")
        local minItemLevel = trackMinItemLevels[trackName]
        local maxItemLevel = info.maxItemLevel

        if not maxItemLevel or maxItemLevel <= 0 then
            maxItemLevel = nil
        end

        if not minItemLevel and maxItemLevel then
            minItemLevel = maxItemLevel - TRACK_SPAN
        end

        if not minItemLevel then
            return nil
        end

        if not maxItemLevel then
            maxItemLevel = minItemLevel + TRACK_SPAN
        end

        if minItemLevel <= 0 or maxItemLevel <= minItemLevel then
            return nil
        end

        return minItemLevel, maxItemLevel, trackName
    end

    local function GetRangeForTooltip(tooltip)
        local link = GetItemLink(tooltip)

        if not link then
            return nil
        end

        return GetTrackRange(link)
    end

    local function RangeSuffix(minItemLevel, maxItemLevel)
        return string.format(" (%d - %d)", minItemLevel, maxItemLevel)
    end

    if TooltipDataProcessor and TooltipDataProcessor.AddLinePreCall then
        TooltipDataProcessor.AddLinePreCall(TooltipDataProcessor.AllTypes or "ALL", function(tooltip, lineData)
            pcall(function()
                local text = lineData.leftText

                if type(text) ~= "string" or HasRange(text) then
                    return
                end

                local plain = StripColors(text)

                if not plain or not plain:find("/", 1, true) or not plain:find(PROGRESS_PATTERN) then
                    return
                end

                local trackInLine = MatchTrackName(plain)

                if not trackInLine then
                    return
                end

                local minItemLevel, maxItemLevel, trackName = GetRangeForTooltip(tooltip)

                if not minItemLevel or trackName ~= trackInLine then
                    return
                end

                lineData.leftText = text .. RangeSuffix(minItemLevel, maxItemLevel)
                tooltip.__lnuiUpgradeRangeDone = true
            end)
        end)
    end

    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, tooltipData)

        if tooltip.__lnuiUpgradeRangeDone then
            tooltip.__lnuiUpgradeRangeDone = nil

            return
        end

        if not tooltipData or not tooltipData.lines then
            return
        end

        pcall(function()
            local minItemLevel, maxItemLevel, trackName = GetRangeForTooltip(tooltip)

            if not minItemLevel then
                return
            end

            local name = tooltip:GetName()

            if not name then
                return
            end

            local suffix = RangeSuffix(minItemLevel, maxItemLevel)
            local numLines = tooltip:NumLines()

            local function GetLineText(index)
                local fontString = _G[name .. "TextLeft" .. index]

                if not fontString then
                    return nil, nil
                end

                return fontString, fontString:GetText()
            end

            local function AppendTo(fontString, current)

                if not current or HasRange(current) then
                    return false
                end

                fontString:SetText(current .. suffix)

                return true
            end

            for _, lineData in ipairs(tooltipData.lines) do
                if lineData.type == Enum.TooltipDataLineType.ItemUpgradeLevel then
                    local target = StripColors(lineData.leftText)

                    for i = 1, numLines do
                        local fontString, current = GetLineText(i)
                        local matched = current and target and StripColors(current) == target

                        if not matched and current and trackName and LooksLikeUpgradeLine(current) then
                            matched = StripColors(current):find(trackName, 1, true) ~= nil
                        end

                        if matched and AppendTo(fontString, current) then
                            return
                        end
                    end
                end
            end

            if trackName then
                for i = 1, numLines do
                    local fontString, current = GetLineText(i)
                    local plain = StripColors(current)

                    if plain and plain:find(trackName, 1, true) and plain:find(PROGRESS_PATTERN) then
                        if AppendTo(fontString, current) then
                            return
                        end
                    end
                end
            end
        end)
    end)
end
end
