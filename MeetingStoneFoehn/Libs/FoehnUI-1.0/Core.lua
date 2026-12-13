-- FoehnUI-1.0：集合石焚风版自己的界面库。
-- 类机制用FoehnClass-1.0（业务的Addon:NewClass也在用它）。本库不进插件命名空间、不读插件的全局变量，
-- 要用插件的东西（缩放、文本、开关）一律由调用方传进来。
local UI = LibStub:NewLibrary('FoehnUI-1.0', 1)
if not UI then
    return
end

local Class = LibStub('FoehnClass-1.0')

local type, pairs, select, error, tostring = type, pairs, select, error, tostring
local exp = math.exp

-- 滚轮平滑：剩下的距离每秒按e^(-GLIDE_RATE*t)缩，18是0.1秒走完83%、0.2秒走完97%；差半像素以内直接到位。
local GLIDE_RATE = 18
local GLIDE_SNAP = 0.5

UI.classes = UI.classes or {}
UI.mixins = UI.mixins or {}

-- 混入就是一张只放函数的表。拼类时按名字把函数逐个拷到类上，后拷的同名函数覆盖先拷的。
function UI:NewMixin(name)
    if self.mixins[name] then
        error(('FoehnUI: mixin "%s" is already defined'):format(tostring(name)), 2)
    end
    local mixin = {}
    self.mixins[name] = mixin
    return mixin
end

function UI:GetMixin(name)
    local mixin = self.mixins[name]
    if not mixin then
        error(('FoehnUI: no mixin named "%s"'):format(tostring(name)), 2)
    end
    return mixin
end

function UI:Embed(target, ...)
    if type(target) ~= 'table' then
        error('FoehnUI: Embed needs a table', 2)
    end
    for i = 1, select('#', ...) do
        local mixin = self:GetMixin((select(i, ...)))
        for key, fn in pairs(mixin) do
            if type(fn) == 'function' then
                target[key] = fn
            end
        end
    end
    return target
end

-- super跟FoehnClass一样：暴雪控件类型串（'Frame'、'Slider.某模板'）或者另一个类。
function UI:NewClass(name, super, ...)
    if self.classes[name] then
        error(('FoehnUI: class "%s" is already defined'):format(tostring(name)), 2)
    end
    local class = Class:New(super)
    self.classes[name] = class
    if select('#', ...) > 0 then
        self:Embed(class, ...)
    end
    return class
end

-- 按钮的常态、指着、灰掉三种字体一次设好，控件里到处要这三句。指着不变色的传nil。
function UI:SetButtonFonts(button, normal, highlight, disabled)
    button:SetNormalFontObject(normal)
    if highlight then
        button:SetHighlightFontObject(highlight)
    end
    button:SetDisabledFontObject(disabled)
end

-- 换字体：库不管用什么字体，插件登记一个函数，库把自己新建的东西交给它——
-- 列表新造的行、菜单的行（standalone为假：在插件已登记的树里，换一下就行），
-- 菜单、提示框、弹窗这些挂在UIParent下的独立框（standalone为真：插件要把它当成一棵树记下来）。
-- 插件登记之前建的独立框先记着，登记时一次补上。没登记就什么都不做。
UI.fontRoots = UI.fontRoots or {}

function UI:SetFontApplier(fn)
    self.fontApplier = fn
    if fn then
        for i = 1, #self.fontRoots do
            fn(self.fontRoots[i], true)
        end
    end
end

function UI:ApplyFont(frame, standalone)
    if standalone then
        local roots = self.fontRoots
        roots[#roots + 1] = frame
    end
    local fn = self.fontApplier
    if fn then
        fn(frame, standalone)
    end
end

-- 找不到就报错，不返回nil：调用方拿nil去New只会在更远的地方报一句看不懂的错。
function UI:GetClass(name)
    local class = self.classes[name]
    if not class then
        error(('FoehnUI: no class named "%s"'):format(tostring(name)), 2)
    end
    return class
end

-- 平滑滚动的一帧：从from往to挪一截，挪多少只看这帧过了多久，帧率高低手感一样。到位时第二个返回值是true。
function UI:Glide(from, to, elapsed)
    local left = to - from
    if left < GLIDE_SNAP and left > -GLIDE_SNAP then
        return to, true
    end
    return from + left * (1 - exp(-GLIDE_RATE * elapsed)), false
end

-- 拖尺寸：玩家按住主窗右下角拖的那段时间里，窗口每帧都在变尺寸。这期间各控件只挪几何（框的大小、列宽），
-- 要整轮重排的（量可见行数、重建设置项）先登记在这里，松手时统一跑一次。登记按框去重，后登记的覆盖先登记的。
local sizingDeferred = {}
UI.sizing = false

function UI:IsSizing()
    return self.sizing
end

function UI:DeferUntilSized(frame, func)
    sizingDeferred[frame] = func
end

function UI:BeginSizing()
    self.sizing = true
    -- 拉尺寸时不跑展开收起的过渡，正在跑的直接落到终点（Tween.lua）。
    self:FinishTweens()
end

-- 松手：先清标记，再跑登记的重排（重排里再改尺寸就按平时的路走）。藏着的框不跑，等它显示时自己会重排。
function UI:EndSizing()
    self.sizing = false
    for frame, func in pairs(sizingDeferred) do
        sizingDeferred[frame] = nil
        if frame:IsVisible() then
            func(frame)
        end
    end
end
