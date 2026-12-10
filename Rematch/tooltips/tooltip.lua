local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.tooltip = {}
local tooltip
local currentLine = 0
local isAnchored = false
rematch.events:Register(rematch.tooltip,"PLAYER_LOGIN",function(self)
    tooltip = RematchTooltip
    rematch.tooltipManager:AddBehavior(tooltip)
end)

function rematch.tooltip:SetOwner(parent,noTitle)
    tooltip.parent = parent

    for _,line in ipairs(tooltip.Lines) do
        line:Hide()
    end

    if noTitle then
        tooltip.Lines[1]:SetFontObject("GameFontNormal")
        tooltip.Lines[1]:SetTextColor(1,0.82,0)
    else
        tooltip.Lines[1]:SetFontObject("GameTooltipHeaderText")
        tooltip.Lines[1]:SetTextColor(1,1,1)
    end

    currentLine = 0
    isAnchored = false
end

function rematch.tooltip:GetOwner()
    return tooltip.parent
end

function rematch.tooltip:GetNumLines()
    return currentLine
end

function rematch.tooltip:AddLine(text,r,g,b)

    if not text then
        return
    end

    currentLine = currentLine + 1

    if not tooltip.Lines[currentLine] then
        tooltip.Lines[currentLine] = tooltip:CreateFontString(nil,"ARTWORK","GameFontNormal")
        tooltip.Lines[currentLine]:SetPoint("TOPLEFT",tooltip.Lines[currentLine-1],"BOTTOMLEFT",0,-C.TOOLTIP_LINE_SPACING)
        tooltip.Lines[currentLine]:SetJustifyH("LEFT")
    end

    local line = tooltip.Lines[currentLine]

    if r and g and b then
        line:SetTextColor(r,g,b)
    elseif currentLine>1 then
        line:SetTextColor(1,0.82,0)
    end

    line:SetText(text)
    line:Show()
end

function rematch.tooltip:SetPoint(anchorPoint,relativeTo,relativePoint,xoff,yoff)
    tooltip:ClearAllPoints()
    tooltip:SetPoint(anchorPoint,relativeTo,relativePoint,xoff,yoff)
    isAnchored = true
end

function rematch.tooltip:Show()
    local width = 0

    for i=1,currentLine do
        width = min(max(tooltip.Lines[i]:GetUnboundedStringWidth(),width),C.TOOLTIP_MAX_WIDTH)
    end

    for i=1,currentLine do
        tooltip.Lines[i]:SetWidth(width)
    end

    width = 0

    for i=1,currentLine do
        width = max(tooltip.Lines[i]:GetWrappedWidth(),width)
    end

    local height = C.TOOLTIP_PADDING*2-2 + (currentLine-1)*C.TOOLTIP_LINE_SPACING

    for i=1,currentLine do
        tooltip.Lines[i]:SetWidth(width)
        height = height + tooltip.Lines[i]:GetStringHeight()
    end

    tooltip:SetSize(width+C.TOOLTIP_PADDING*2,height)
    tooltip:Show()
end

function rematch.tooltip:Hide()
    tooltip:Hide()
end

function rematch.tooltip:GetSourceTooltip()
    local source = RematchGameTooltip
    source:SetOwner(UIParent,"ANCHOR_NONE")

    return source
end

function rematch.tooltip:SetSpellByID(spellID)
    local source = rematch.tooltip:GetSourceTooltip()
    source:SetSpellByID(spellID)
    rematch.tooltip:CloneGameTooltip()
end

function rematch.tooltip:SetItemByID(itemID)
    local source = rematch.tooltip:GetSourceTooltip()
    itemID = type(itemID)=="string" and itemID:match("item:(%d+)") or itemID
    source:SetItemByID(itemID)
    rematch.tooltip:CloneGameTooltip()
end

function rematch.tooltip:SetUnitBuff(unit,index)
    local source = rematch.tooltip:GetSourceTooltip()
    source:SetUnitBuff(unit,index)
    rematch.tooltip:CloneGameTooltip()
end

function rematch.tooltip:SetToyByItemID(itemID)
    local source = rematch.tooltip:GetSourceTooltip()
    source:SetToyByItemID(itemID)
    rematch.tooltip:CloneGameTooltip()
end

function rematch.tooltip:SetAchievementByID(achievementID)
    local source = rematch.tooltip:GetSourceTooltip()
    source:SetAchievementByID(achievementID)
    rematch.tooltip:CloneGameTooltip()
end

function rematch.tooltip:CloneGameTooltip()
    local source = RematchGameTooltip

    if source:NumLines()>0 then
        for i=1,source:NumLines() do
            local line = _G["RematchGameTooltipTextRight"..i]
            local text = line:GetText()

            if not text then
                line = _G["RematchGameTooltipTextLeft"..i]
                text = line:GetText()
            end

            if text and text:trim()~="" then
                local r,g,b = line:GetTextColor()
                rematch.tooltip:AddLine(text,r,g,b)
            end
        end
    end

    source:Hide()
end

function rematch.tooltip:ShowSimpleTooltip(parent,title,body,anchorPoint,relativeTo,relativePoint,xoff,yoff,force)

    if rematch.utils:GetUIJustChanged() then
        return
    end

    if anchorPoint~="cursor" and ((settings.HideTooltips and not parent.isOption) or (settings.HideOptionTooltips and parent.isOption)) and not force then
        rematch.tooltip:Hide()

        return
    end

    if not title and not body then
        if parent.tooltipAtParent then
            parent = parent:GetParent()
        end

        title = parent.tooltipTitle
        body = parent.tooltipBody
    end

    if not title and not body then
        return
    end

    rematch.tooltip:SetOwner(parent,not title)

    if title then
        rematch.tooltip:AddLine(title)
    end

    if body then
        rematch.tooltip:AddLine(body)
    end

    if anchorPoint=="cursor" then
        tooltip:SetScript("OnUpdate",rematch.tooltip.FollowCursor)
    elseif not anchorPoint then
        local corner,opposite = rematch.utils:GetCorner(rematch.utils:GetFrameForReference(parent),UIParent)
        rematch.tooltip:SetPoint(corner,parent,opposite)
    else
        rematch.tooltip:SetPoint(anchorPoint,relativeTo,relativePoint,xoff,yoff)
    end

    rematch.tooltip:Show()

    if anchorPoint=="cursor" then
        tooltip:Show(true)
    end
end

function rematch.tooltip:FollowCursor(elapsed)
    local x,y = GetCursorPosition()
    local scale = UIParent:GetEffectiveScale()
    tooltip:ClearAllPoints()
    tooltip:SetPoint("BOTTOMLEFT",UIParent,"BOTTOMLEFT",x/scale,y/scale)

    if self.fadeWait > 0 then
        self.fadeWait = self.fadeWait - elapsed
    elseif self.fadeAlpha > 0 then
        self.fadeAlpha = self.fadeAlpha - elapsed/C.TOOLTIP_FADE_ALPHA
        self:SetAlpha(max(self.fadeAlpha,0))
    else
        self:Hide()
    end
end
