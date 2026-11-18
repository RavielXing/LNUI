local UI = LibStub:NewLibrary('FoehnUI-1.0', 1)
if not UI then
    return
end

local Class = LibStub('FoehnClass-1.0')

local type, pairs, select, error, tostring = type, pairs, select, error, tostring

UI.classes = UI.classes or {}
UI.mixins = UI.mixins or {}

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

function UI:SetButtonFonts(button, normal, highlight, disabled)
    button:SetNormalFontObject(normal)
    if highlight then
        button:SetHighlightFontObject(highlight)
    end
    button:SetDisabledFontObject(disabled)
end

function UI:GetClass(name)
    local class = self.classes[name]
    if not class then
        error(('FoehnUI: no class named "%s"'):format(tostring(name)), 2)
    end
    return class
end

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
end

function UI:EndSizing()
    self.sizing = false
    for frame, func in pairs(sizingDeferred) do
        sizingDeferred[frame] = nil
        if frame:IsVisible() then
            func(frame)
        end
    end
end
