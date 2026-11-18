local UI = LibStub('FoehnUI-1.0')

local ROW_HEIGHT = 22
local TEXT_INSET = 5
local SOLID_BOX = { 0.02, 0.02, 0.025, 0.95 }
local SOLID_SELECT = { 1, 0.82, 0, 0.25 }

local AutoCompleteItem = UI:NewClass('AutoCompleteItem', UI:GetClass('ListRow'))

function AutoCompleteItem:Constructor()
    self:SetCheckedTexture([[Interface\Common\Search]])
    local checked = self:GetCheckedTexture()
    if UI:IsArtMissing('select') then
        checked:SetColorTexture(SOLID_SELECT[1], SOLID_SELECT[2], SOLID_SELECT[3], SOLID_SELECT[4])
    else
        checked:SetAtlas('search-select')
    end
    self:SetHighlightAtlas('search-highlight')
    for _, setAtlas in ipairs({ self.SetNormalAtlas, self.SetPushedAtlas }) do
        setAtlas(self, '_search-rowbg')
    end

    local label = self:CreateFontString(nil, 'OVERLAY', 'GameFontHighlight')
    label:SetJustifyH('LEFT')
    label:SetPoint('TOPLEFT', TEXT_INSET, 0)
    label:SetPoint('BOTTOMRIGHT')
    self:SetFontString(label)
    UI:SetButtonFonts(self, GameFontHighlightSmall, GameFontHighlightSmall, GameFontDisableSmall)
end

local AutoCompleteFrame = UI:NewClass('AutoCompleteFrame', UI:GetClass('MenuList'))

local function OnHide(self)
    self:SetSelected(nil)
end

function AutoCompleteFrame:Constructor()
    self:SetItemClass(AutoCompleteItem)
    self:SetItemHeight(ROW_HEIGHT)
    self:SetAutoSize(true)
    self:SetSelectMode('RADIO')

    local art
    if UI:IsArtMissing('boxNative') then
        art = CreateFrame('Frame', nil, self)
        art:SetAllPoints(self)
        local fill = art:CreateTexture(nil, 'BACKGROUND')
        fill:SetAllPoints(art)
        fill:SetColorTexture(SOLID_BOX[1], SOLID_BOX[2], SOLID_BOX[3], SOLID_BOX[4])
    else
        art = CreateFrame('Frame', nil, self, 'TooltipBackdropTemplate')
        art:SetAllPoints(self)
        UI:ApplyDarkTooltipStyle(art)
    end
    self.art = art

    self:SetScript('OnHide', OnHide)
end
