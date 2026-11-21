-- 带转圈图标的刷新按钮，列表和面板顶上都在用。
BuildEnv(...)

-- 提示玩家“该点一下了”的那圈金边（SetFlashing）：贴着按钮边缘的2px实线金边+薄外光，只做透明度呼吸，不铺内部。
-- 金边那个框比按钮四边各大出FLASH_OUTSET。
local GLOW_TEXTURE = [[Interface\AddOns\MeetingStoneFoehn\Media\RefreshGlow.tga]]
local FLASH_OUTSET = 2
local FLASH_COLOR = { 1, 0.82, 0 }
-- 一次从暗到亮的秒数，和两头的透明度。
local FLASH_DURATION = 1.2
local FLASH_ALPHA_FROM, FLASH_ALPHA_TO = 0.55, 1

-- 银框和按压效果走FoehnUI的PressButton（按下外框不动，字和转圈图标跟着脸一起缩）。
local RefreshButton = Addon:NewClass('RefreshButton', UI:GetClass('PressButton')) do
    UI:Embed(RefreshButton, 'Tooltip')
    RefreshButton:SetTooltipAnchor('ANCHOR_RIGHT')
end

function RefreshButton:Constructor()
    -- 图标直接建在内容框里：留在按钮上的话要等第一次按下才挂进去，按之前压在悬停高亮下面、按过以后在上面，前后亮度不一样。
    local Icon = UI:GetPressContent(self):CreateTexture(nil, 'ARTWORK') do
        Icon:SetSize(16, 16)
        Icon:SetTexture([[Interface\BUTTONS\UI-RefreshButton]])
        Icon:SetPoint('LEFT', 10, 0)
    end

    local Label = self:GetFontString() do
        Label:ClearAllPoints()
        Label:SetPoint('CENTER', 8, 0)

        self:SetNormalFontObject('GameFontNormal')
        self:SetHighlightFontObject('GameFontHighlight')
        self:SetDisabledFontObject('GameFontDisable')
    end

    self:SetSize(83, 31)
    self:SetText(REFRESH)
    self.Icon = Icon

    self:HookScript('OnEnable', self.OnEnable)
    self:HookScript('OnDisable', self.OnDisable)
end

function RefreshButton:OnEnable()
    self.Icon:SetDesaturated(false)
    self.Icon:SetAlpha(1)
end

function RefreshButton:OnDisable()
    self.Icon:SetDesaturated(true)
    self.Icon:SetAlpha(0.5)
end

-- 闪一圈，像技能触发。头一次要闪时才建。
function RefreshButton:SetFlashing(flashing)
    local flash = self.Flash
    if not flash then
        if not flashing then
            return
        end
        flash = UI:GetClass('AlphaFlash'):New(self)
        flash:EnableMouse(false)
        flash:SetFrameLevel(self:GetFrameLevel() + 1)
        flash:SetPoint('TOPLEFT', self, 'TOPLEFT', -FLASH_OUTSET, FLASH_OUTSET)
        flash:SetPoint('BOTTOMRIGHT', self, 'BOTTOMRIGHT', FLASH_OUTSET, -FLASH_OUTSET)
        flash:SetTexture(GLOW_TEXTURE)
        flash:SetBlendMode('ADD')
        flash:SetVertexColor(FLASH_COLOR[1], FLASH_COLOR[2], FLASH_COLOR[3])
        flash:SetDuration(FLASH_DURATION)
        flash:SetFromAlpha(FLASH_ALPHA_FROM)
        flash:SetToAlpha(FLASH_ALPHA_TO)
        flash:Hide()
        self.Flash = flash
    end
    flash:SetShown(flashing)
end
