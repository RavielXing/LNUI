-- 鼠标提示信息，https://nga.178.com/read.php?tid=46044279
U1PLUG["Mytip"] = function()
local Tool = {}
Tip = {
    Config = {
        OffsetX = 15, OffsetY = 15, InCombatType = -1,
        BorderColor = { r = 1, g = 1, b = 1 }, 
        BgColor = { r = 0.1, g = 0.1, b = 0.1, a = 1.0 } 
    }
}

local COLOR_LEVEL = "ff0055ff"
local COLOR_RACE = "ffffffff"
local COLOR_HORDE = "ffbc1717"
local COLOR_ALLIANCE = "ff0070dd"
local COLOR_KEYSTONE = "ff00ffff"


hooksecurefunc("GameTooltip_SetDefaultAnchor", function(tooltip, parent)
    if tooltip.NineSlice then
        tooltip.NineSlice:SetBorderColor(Tip.Config.BorderColor.r, Tip.Config.BorderColor.g, Tip.Config.BorderColor.b, 1)
        if tooltip.NineSlice.Center then
            tooltip.NineSlice.Center:SetVertexColor(Tip.Config.BgColor.r, Tip.Config.BgColor.g, Tip.Config.BgColor.b, Tip.Config.BgColor.a)
        end
    end

    if InCombatLockdown() and Tip.Config.InCombatType == -1 then
        tooltip:SetOwner(parent, "ANCHOR_NONE")
        tooltip:ClearAllPoints()
        tooltip:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -20, 100)
    else
        tooltip:SetOwner(parent, "ANCHOR_CURSOR_RIGHT", Tip.Config.OffsetX, Tip.Config.OffsetY)
    end
end)


local ScanHelper = { Cache = {} }
local frame = CreateFrame("Frame")
frame:RegisterEvent("INSPECT_READY")
frame:SetScript("OnEvent", function(_, _, guid)
    local unit = nil
    for _, u in pairs({"mouseover", "target", "focus"}) do
        if UnitGUID(u) == guid then unit = u break end
    end
    if not unit then return end

    local totalLvl, count = 0, 0
    for i = 1, 17 do
        if i ~= 4 then 
            local link = GetInventoryItemLink(unit, i)
            if link then
                local ilvl = GetDetailedItemLevelInfo(link)
                if ilvl then totalLvl = totalLvl + ilvl; count = count + 1 end
            end
        end
    end

    local avgLvl = count > 0 and (totalLvl / count) or 0
    local specID = GetInspectSpecialization(unit)
    local specName, specIcon = "未知", ""
    if specID and specID > 0 then
        _, specName, _, specIcon = GetSpecializationInfoByID(specID)
    end

    ScanHelper.Cache[guid] = {
        level = format("%.1f", avgLvl),
        spec = specName,
        icon = specIcon and "|T"..specIcon..":12:12:0:2:64:64:4:60:4:60|t" or ""
    }
end)


local function ProcessTooltip(tooltip)

    local data = tooltip:GetPrimaryTooltipData()
    if not data or not data.guid then return end

    local success, _, unit = pcall(tooltip.GetUnit, tooltip)
    if not success or not unit then return end
    
    local isPlayer = false
    pcall(function() isPlayer = UnitIsPlayer(unit) end)
    if not isPlayer then return end

    local guid = UnitGUID(unit)
    local level = UnitLevel(unit)
    local race = UnitRace(unit) or ""
    local className, classFile = UnitClass(unit) 
    local classColor = RAID_CLASS_COLORS[classFile] or WHITE_FONT_COLOR
    local classColorStr = classColor.colorStr or "ffffffff"

    local specName, specIcon = "", ""
    if guid == UnitGUID("player") then
        local specIndex = GetSpecialization()
        if specIndex then _, specName, _, specIcon = GetSpecializationInfo(specIndex) end
        specIcon = specIcon and "|T"..specIcon..":11:11:0:0:64:64:4:60:4:60|t" or ""
    elseif ScanHelper.Cache[guid] then
        specName = ScanHelper.Cache[guid].spec
        specIcon = ScanHelper.Cache[guid].icon
    end

    local infoModified = false 
    local guildName, guildRankName, guildRankIndex, guildRealm = GetGuildInfo(unit)

    for i = 1, tooltip:NumLines() do
        local line = _G[tooltip:GetName().."TextLeft"..i]
        if line then
            local textSuccess, text = pcall(line.GetText, line)
            if textSuccess and text then
                if i == 1 then
                    line:SetTextColor(classColor.r, classColor.g, classColor.b)
                end
                if guildName and text:find(guildName) then
                    local realm = (guildRealm and guildRealm ~= "") and guildRealm or GetRealmName()
                    line:SetText(format("|cff00ff00<%s-%s>|r %s(%d)", guildName, realm, guildRankName, guildRankIndex))
                end
                if text:find(tostring(level)) or text:find(className) then
                    if not infoModified then
                        local infoLine = format("|c%s%s|r |c%s%s|r |c%s%s %s|r %s", 
                            COLOR_LEVEL, level, COLOR_RACE, race, 
                            classColorStr, specName, className, specIcon)
                        line:SetText(infoLine)
                        infoModified = true
                    else
                        line:SetText("") 
                    end
                end
                if text == "部落" or text == "联盟" or text == FACTION_HORDE or text == FACTION_ALLIANCE then
                    local color = (text:find("部落") or text == FACTION_HORDE) and COLOR_HORDE or COLOR_ALLIANCE
                    line:SetText("|c"..color..text.."|r")
                end
            end
        end
    end

    local iLvl = ""
    if guid == UnitGUID("player") then
        local _, avgEquipped = GetAverageItemLevel()
        iLvl = format("%.1f", avgEquipped)
    elseif ScanHelper.Cache[guid] then
        iLvl = ScanHelper.Cache[guid].level
    else
        if not InCombatLockdown() then NotifyInspect(unit) end
    end
    
    if iLvl ~= "" then
        tooltip:AddLine(format("|cffffcc00装等:|r |cffffcc00%s|r", iLvl))
    end

    local summary = C_PlayerInfo.GetPlayerMythicPlusRatingSummary(unit)
    if summary and summary.currentSeasonScore and summary.currentSeasonScore > 0 then
        local scoreColor = C_ChallengeMode.GetDungeonScoreRarityColor(summary.currentSeasonScore) or HIGHLIGHT_FONT_COLOR
        local maxLevel = 0
        
        if summary.runs then
            for _, run in ipairs(summary.runs) do
                if run.finishedSuccess and run.bestRunLevel > maxLevel then
                    maxLevel = run.bestRunLevel
                end
            end
        end

        local scoreLine = format("|cffffcc00分数:|r |c%s%d|r", scoreColor:GenerateHexColor(), summary.currentSeasonScore)
        if maxLevel > 0 then
            scoreLine = scoreLine .. format(" |c%s(%d)|r", COLOR_KEYSTONE, maxLevel)
        end
        tooltip:AddLine(scoreLine)
    end
end

if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(tooltip)
        pcall(ProcessTooltip, tooltip)
    end)
end

end