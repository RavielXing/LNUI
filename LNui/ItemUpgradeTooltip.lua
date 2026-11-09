-- 装备装等升级范围，作者：KeiraMetz
-- 更新至 12.1 S2 赛季装等（12.1.5 客户端）
U1PLUG["ItemUpgradeTooltip"] = function()
do
    -- 12.1 S2：五条轨道都是 1/6 ~ 6/6，逐级 +3/+3/+4/+3/+3，总跨度 16
    local TRACK_SPAN = 16

    -- 各轨道 1/6 起始装等（12.1 S2）；6/6 上限直接用 API 的 maxItemLevel
    local trackMinItemLevels = {
        -- 简体中文 (国服)
        ["冒险者"] = 266, ["老兵"] = 279, ["勇士"] = 292, ["英雄"] = 305, ["神话"] = 318,

        -- 繁體中文 (台服)
        ["冒險者"] = 266, ["精兵"] = 279, ["冠軍"] = 292, ["英雄"] = 305, ["神話"] = 318,

        -- 英文客户端
        ["Adventurer"] = 266, ["Veteran"] = 279, ["Champion"] = 292, ["Hero"] = 305, ["Myth"] = 318,
    }

    -- 升级行里的进度文字，比如 "3/6"
    local PROGRESS_PATTERN = "%d+/%d+"

    local function StripColors(text)
        if type(text) ~= "string" then
            return nil
        end
        text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
        return text:match("^%s*(.-)%s*$")
    end

    -- 判断这行文字里是否已经带了 " (266 - 282)"
    local function HasRange(text)
        local plain = StripColors(text)
        return plain ~= nil and plain:find("%(%d+ %- %d+%)", 1) ~= nil
    end

    -- 去掉颜色码后是不是 "英雄 3/6" 这类升级进度行
    local function LooksLikeUpgradeLine(text)
        local plain = StripColors(text)
        return plain ~= nil and plain:find(PROGRESS_PATTERN) ~= nil
    end

    -- 文字里出现的轨道名（"英雄"、"神话" 等），没有就返回 nil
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

    -- 返回当前物品所在轨道的 1/6 与 6/6 装等，以及轨道名
    local function GetTrackRange(link)
        local info = C_Item.GetItemUpgradeInfo(link)
        if not info then
            return nil
        end

        -- 轨道名在 trackString；trackStringID 是数字，既不是名字也没法当表键
        local trackName = StripColors(info.trackString)
        if not trackName or trackName == "" then
            return nil
        end

        -- 个别情况下轨道名会带上 "4/6" 之类的进度后缀
        trackName = trackName:gsub("%s*" .. PROGRESS_PATTERN .. "$", "")
        trackName = trackName:match("^%s*(.-)%s*$")

        local minItemLevel = trackMinItemLevels[trackName]

        -- 12.1.5 实测 maxItemLevel 恒为 0，只有偶尔给出真值时才当参考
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

    -- 第一通道：渲染前改行文本，样式、颜色、缩进都还是引擎自己的。
    -- 12.1.5 里升级行不一定挂在 ItemUpgradeLevel(32) 上，所以用 "ALL" 键接所有行，
    -- 只认"轨道名 + 进度"的写法（比如 "英雄 3/6"），别的一概不动
    if TooltipDataProcessor and TooltipDataProcessor.AddLinePreCall then
        TooltipDataProcessor.AddLinePreCall(TooltipDataProcessor.AllTypes or "ALL", function(tooltip, lineData)
            pcall(function()
                local text = lineData.leftText
                if type(text) ~= "string" or HasRange(text) then
                    return
                end

                -- 先做廉价过滤：绝大多数行没有 "/"，直接跳过，不必查 API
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

    -- 做法二：兜底。若行文本和渲染出来的字体串不一致（12.x 里加了颜色码之类），
    -- 就用引擎给出的 lineIndex 直接改那行字体串，不依赖文字完全相等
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

            -- 第一优先：类型是 ItemUpgradeLevel 的那行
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

            -- 第二优先：没有该类型行时，按"轨道名 + x/y"找，比如 "英雄 3/6"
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
