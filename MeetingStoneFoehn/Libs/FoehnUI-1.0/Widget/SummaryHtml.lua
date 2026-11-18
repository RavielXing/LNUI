local UI = LibStub('FoehnUI-1.0')

local SummaryHtml = UI:NewClass('SummaryHtml', 'SimpleHTML')

local FONTS = {
    p = 'GameFontHighlightLeft',
    h1 = 'GameFontNormalLeft',
    h2 = 'GameFontNormalLargeLeft',
    h3 = 'QuestFont_Super_Huge',
}
local URL_HINT = '点击复制'

local function SplitLink(link)
    local linkType, data = link:match('^([^:]+):(.+)$')
    if linkType then
        return linkType:lower(), data
    end
end

local function OnHyperlinkClick(self, link)
    local linkType, data = SplitLink(link)
    if not linkType then
        return
    end
    if linkType == 'url' then
        UI:CallUrlDialog(data, UI.COPY_URL_TEXT)
    else
        self:Fire('OnHyperlinkClick', linkType, data, link)
    end
end

local function OnHyperlinkEnter(self, link)
    local linkType, data = SplitLink(link)
    if not linkType then
        return
    end
    if linkType == 'url' then
        GameTooltip:SetOwner(self, 'ANCHOR_CURSOR')
        GameTooltip:SetText(URL_HINT)
        GameTooltip:AddLine(data, 1, 1, 1, true)
        GameTooltip:Show()
    else
        self:Fire('OnHyperlinkEnter', linkType, data, link)
    end
end

local function OnSizeChanged(self)
    self:SetText(self.text)
end

function SummaryHtml:Constructor()
    for tag, font in pairs(FONTS) do
        self:SetFontObject(tag, font)
    end
    self:SetHyperlinksEnabled(true)
    self:SetScript('OnHyperlinkClick', OnHyperlinkClick)
    self:SetScript('OnHyperlinkEnter', OnHyperlinkEnter)
    self:SetScript('OnHyperlinkLeave', GameTooltip_Hide)
    self:SetScript('OnSizeChanged', OnSizeChanged)
end

function SummaryHtml:GetText()
    return self.text
end

function SummaryHtml:SetText(text)
    self.text = text
    self:SuperCall('SetText', text)
end
