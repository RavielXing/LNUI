-- 一段可以带标题的富文本（列表刷新遮罩上的说明文字用它）。
local UI = LibStub('FoehnUI-1.0')

local SummaryHtml = UI:NewClass('SummaryHtml', 'SimpleHTML')

local FONTS = {
    p = 'GameFontHighlightLeft',
    h1 = 'GameFontNormalLeft',
    h2 = 'GameFontNormalLargeLeft',
    h3 = 'QuestFont_Super_Huge',
}

-- 宽度变了SimpleHTML不会自己重排，按新宽度再设一遍字。
local function OnSizeChanged(self)
    self:SetText(self.text)
end

function SummaryHtml:Constructor()
    for tag, font in pairs(FONTS) do
        self:SetFontObject(tag, font)
    end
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
