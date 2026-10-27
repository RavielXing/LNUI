
local WIDGET, VERSION = 'SummaryHtml', 4

local GUI = LibStub('NetEaseGUI-2.0')
local SummaryHtml = GUI:NewClass(WIDGET, 'SimpleHTML', VERSION)
if not SummaryHtml then
    return
end

function SummaryHtml:Constructor()
    self:SetFontObject('p', 'GameFontHighlightLeft')
    self:SetFontObject('h1', 'GameFontNormalLeft')
    self:SetFontObject('h2', 'GameFontNormalLargeLeft')
    self:SetFontObject('h3', 'QuestFont_Super_Huge')

    self:SetHyperlinksEnabled(true)
    self:SetScript('OnHyperlinkClick', self.OnHyperlinkClick)
    self:SetScript('OnHyperlinkEnter', self.OnHyperlinkEnter)
    self:SetScript('OnHyperlinkLeave', GameTooltip_Hide)
    self:SetScript('OnSizeChanged', self.OnSizeChanged)
end

function SummaryHtml:SetText(text)
    self.text = text
    return self:SuperCall('SetText', text)
end

function SummaryHtml:GetText()
    return self.text
end

function SummaryHtml:OnHyperlinkClick(link, ...)
    local linkType, data = link:match('^([^:]+):(.+)$')
    linkType = linkType:lower()
    if linkType == 'url' then
        GUI:CallUrlDialog(data)
    elseif linkType == 'urlindex' then
        StaticPopup_Show('CONFIRM_LAUNCH_URL', nil, nil, {index = data})
    else
        self:Fire('OnHyperlinkClick', linkType, data, link)
    end
end

function SummaryHtml:OnHyperlinkEnter(link)
    local linkType, data = link:match('^([^:]+):(.+)$')
    if linkType == 'url' then
        GameTooltip:SetOwner(self, 'ANCHOR_CURSOR')
        GameTooltip:SetText('点击复制')
        GameTooltip:AddLine(data, 1, 1, 1, true)
        GameTooltip:Show()
    else
        self:Fire('OnHyperlinkEnter', linkType, data, link)
    end
end

function SummaryHtml:OnSizeChanged()
    self:SetText(self:GetText())
end
