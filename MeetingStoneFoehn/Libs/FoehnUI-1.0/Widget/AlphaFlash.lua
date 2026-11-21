-- 一张会呼吸的贴图：显示时透明度来回渐变，藏起来就停。小地图信息条上有新申请时那道光用它。
-- 贴图和动画的几个设置方法直接转给里面的贴图、透明度动画，调用方按普通贴图的用法设。
local UI = LibStub('FoehnUI-1.0')

local AlphaFlash = UI:NewClass('AlphaFlash', 'Frame')

local DURATION = 1
local FROM_ALPHA, TO_ALPHA = 1, 0

local TEXTURE_METHODS = { 'SetTexture', 'SetAtlas', 'SetColorTexture', 'SetVertexColor', 'SetTexCoord', 'SetBlendMode', 'SetDrawLayer' }
local ANIMATION_METHODS = { 'SetFromAlpha', 'SetToAlpha', 'SetDuration' }

local function Play(self)
    self.Anim:Play()
end

local function Stop(self)
    self.Anim:Stop()
end

function AlphaFlash:Constructor()
    local texture = self:CreateTexture(nil, 'BACKGROUND')
    texture:SetAllPoints(true)

    local group = self:CreateAnimationGroup()
    group:SetLooping('BOUNCE')
    local fade = group:CreateAnimation('Alpha')
    fade:SetDuration(DURATION)
    fade:SetFromAlpha(FROM_ALPHA)
    fade:SetToAlpha(TO_ALPHA)

    self.Texture = texture
    self.Anim = group
    self.Alpha = fade

    self:SetScript('OnShow', Play)
    self:SetScript('OnHide', Stop)
end

local function Forward(field, method)
    return function(self, ...)
        local target = self[field]
        return target[method](target, ...)
    end
end

for _, method in ipairs(TEXTURE_METHODS) do
    AlphaFlash[method] = Forward('Texture', method)
end

for _, method in ipairs(ANIMATION_METHODS) do
    AlphaFlash[method] = Forward('Alpha', method)
end
