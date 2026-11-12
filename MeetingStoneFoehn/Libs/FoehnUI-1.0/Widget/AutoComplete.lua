-- 搜索候选框：挂在搜索框下面的一列候选，样子照暴雪预创建队伍页的候选框（大理石底、下半圈金边、选中条）。
-- 只管显示和点选；键盘上下、回车由业务接在搜索框上（BrowseSearchBox.lua），它通过GetSelected/SetOffset这些接口来动。
local UI = LibStub('FoehnUI-1.0')

local ROW_HEIGHT = 22
local TEXT_INSET = 5
-- 暴雪的图缺了时（Art.lua里兜底为box、select的那些）换的纯色：框的底色、选中条（淡金）。
local SOLID_BOX = { 0.02, 0.02, 0.025, 0.95 }
local SOLID_SELECT = { 1, 0.82, 0, 0.25 }
-- 框的几块（AutoComplete.xml里的子键），缺件时全藏，不留半截金边
local BOX_PIECES = { 'Marble', 'CornerLeft', 'CornerRight', 'BottomEdge', 'LeftEdge', 'RightEdge' }

local AutoCompleteItem = UI:NewClass('AutoCompleteItem', UI:GetClass('ListRow'))

function AutoCompleteItem:Constructor()
    -- 选中条用图集；SetCheckedTexture要先给个贴图才建得出纹理对象。
    self:SetCheckedTexture([[Interface\Common\Search]])
    local checked = self:GetCheckedTexture()
    if UI:IsArtMissing('select') then
        checked:SetColorTexture(SOLID_SELECT[1], SOLID_SELECT[2], SOLID_SELECT[3], SOLID_SELECT[4])
    else
        checked:SetAtlas('search-select')
    end
    self:SetHighlightAtlas('search-highlight')
    -- 按下时底色不变。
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

-- 收起来就清掉选中：下次弹出时不该带着上回高亮的那条。
local function OnHide(self)
    self:SetSelected(nil)
end

function AutoCompleteFrame:Constructor()
    self:SetItemClass(AutoCompleteItem)
    self:SetItemHeight(ROW_HEIGHT)
    self:SetAutoSize(true)
    self:SetSelectMode('RADIO')

    local art
    if UI.native then
        -- 新版UI：跟下拉菜单同一套深色九宫格；缺件就铺纯色。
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
    else
        -- 老UI：大理石底、下半圈金边，跟暴雪预创建队伍页的候选框是同一套图。
        art = CreateFrame('Frame', nil, self, 'FoehnUIAutoCompleteArtTemplate')
        if UI:IsArtMissing('box') then
            for i = 1, #BOX_PIECES do
                art[BOX_PIECES[i]]:Hide()
            end
            local fill = art:CreateTexture(nil, 'BACKGROUND')
            fill:SetAllPoints(art)
            fill:SetColorTexture(SOLID_BOX[1], SOLID_BOX[2], SOLID_BOX[3], SOLID_BOX[4])
        end
    end
    self.art = art

    self:SetScript('OnHide', OnHide)
end
