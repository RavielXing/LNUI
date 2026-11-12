-- FoehnUI-1.0：集合石焚风版自己的界面库。
-- 类机制用LibClass-2.0（业务的Addon:NewClass也在用它）。本库不进插件命名空间、不读插件的全局变量，
-- 要用插件的东西（缩放、文本、开关）一律由调用方传进来。
local UI = LibStub:NewLibrary('FoehnUI-1.0', 1)
if not UI then
    return
end

local Class = LibStub('LibClass-2.0')

local type, pairs, select, error, tostring = type, pairs, select, error, tostring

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

-- super跟LibClass一样：暴雪控件类型串（'Frame'、'Slider.某模板'）或者另一个类。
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

-- 找不到就报错，不返回nil：调用方拿nil去New只会在更远的地方报一句看不懂的错。
function UI:GetClass(name)
    local class = self.classes[name]
    if not class then
        error(('FoehnUI: no class named "%s"'):format(tostring(name)), 2)
    end
    return class
end
