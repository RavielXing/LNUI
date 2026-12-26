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

-- 方形刷新按钮（浏览页搜索框右边那颗）用暴雪动作条技能触发那圈流光：同一张图集，6行5列30格，一秒一圈（Blizzard_ActionBar的ActionButtonSpellAlertTemplate）。
-- 只借图，不挂暴雪的模板和管理表。按钮图四周留白，看得见的只有25宽，流光框取按钮的1.2倍正好贴着边、里面的图标和秒数露着。
local PROC_ATLAS = 'UI-HUD-ActionBar-Proc-Loop-Flipbook'
local PROC_ROWS, PROC_COLUMNS, PROC_FRAMES = 6, 5, 30
local PROC_DURATION = 1
local PROC_SCALE = 1.2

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

local function PlayProc(proc)
    proc.Anim:Play()
end

local function StopProc(proc)
    proc.Anim:Stop()
end

local function NewProc(button)
    local proc = CreateFrame('Frame', nil, button)
    proc:Hide()
    proc:EnableMouse(false)
    proc:SetFrameLevel(button:GetFrameLevel() + 1)
    proc:SetPoint('CENTER')
    proc:SetSize(button:GetWidth() * PROC_SCALE, button:GetHeight() * PROC_SCALE)

    -- 整张图集是30格拼在一起的，没在播的时候不能露出来：图本身全透明，播起来第一步才变成不透明。
    local texture = proc:CreateTexture(nil, 'ARTWORK')
    texture:SetAllPoints()
    texture:SetAtlas(PROC_ATLAS)
    texture:SetAlpha(0)
    local group = texture:CreateAnimationGroup()
    group:SetLooping('REPEAT')
    local show = group:CreateAnimation('Alpha')
    show:SetOrder(1)
    show:SetDuration(0.001)
    show:SetFromAlpha(1)
    show:SetToAlpha(1)
    local flip = group:CreateAnimation('FlipBook')
    flip:SetOrder(2)
    flip:SetDuration(PROC_DURATION)
    flip:SetFlipBookRows(PROC_ROWS)
    flip:SetFlipBookColumns(PROC_COLUMNS)
    flip:SetFlipBookFrames(PROC_FRAMES)
    flip:SetFlipBookFrameWidth(0)
    flip:SetFlipBookFrameHeight(0)

    proc.Texture, proc.Anim = texture, group
    proc:SetScript('OnShow', PlayProc)
    proc:SetScript('OnHide', StopProc)
    return proc
end

-- 12.1.7的AtlasInfo带Vector2DMixin；这文件的BuildEnv环境里直接查会报“unable to find mixin or metatable (Vector2DMixin)”。
-- 查询抛错不代表图集不在，后面SetAtlas不经过这个返回值；查得出来时仍按原来的nil判断退回金边。
local function HasProcAtlas()
    if not (C_Texture and C_Texture.GetAtlasInfo) then
        return false
    end
    local ok, info = pcall(C_Texture.GetAtlasInfo, PROC_ATLAS)
    if ok then
        return info ~= nil
    end
    return true
end

-- 方形按钮的闪法，用法跟SetFlashing一样。客户端没有这张图集时退回金边。
function RefreshButton:SetProcFlashing(flashing)
    local proc = self.Proc
    if not proc and flashing and HasProcAtlas() then
        proc = NewProc(self)
        self.Proc = proc
    end
    if proc then
        proc:SetShown(flashing)
    else
        RefreshButton.SetFlashing(self, flashing)
    end
end

-- 现在是不是在闪，两种闪法都认。
function RefreshButton:IsFlashing()
    local glow = self.Proc or self.Flash
    return glow ~= nil and glow:IsShown()
end
