-- 一段可以带标题、链接的富文本（列表刷新遮罩上的说明文字用它）。
-- 链接写成|Hurl:网址|h…|h：指上去提示“点击复制”，点了弹复制网址框；别的类型原样发给业务（OnHyperlinkClick/OnHyperlinkEnter）。
local UI = LibStub('FoehnUI-1.0')
local SummaryHtml = UI:NewClass('SummaryHtml', 'SimpleHTML')
local FONTS = {
    p = 'GameFontHighlightLeft',
    h1 = 'GameFontNormalLeft',
    h2 = 'GameFontNormalLargeLeft',
    h3 = 'QuestFont_Super_Huge',
}
local URL_HINT = '点击复制'
-- 'url:https://…' → 'url', 'https://…'。类型统一小写，冒号后面整段都是数据（网址里自己也带冒号）。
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

-- 宽度变了SimpleHTML不会自己重排，按新宽度再设一遍字。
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

-- SimpleHTML没有GetText，设的时候自己记一份。
function SummaryHtml:GetText()
    return self.text
end

function SummaryHtml:SetText(text)
    self.text = text
    self:SuperCall('SetText', text)
end
