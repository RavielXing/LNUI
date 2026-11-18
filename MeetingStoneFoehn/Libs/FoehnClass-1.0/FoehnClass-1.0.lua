
local MAJOR, MINOR = 'FoehnClass-1.0', 1

local ERR_USAGE_NEW = 'Usage: Class:New(name[, super])'
local ERR_USAGE_ISCLASS = 'Usage: Class:IsClass(value)'
local ERR_USAGE_ISOBJECT = 'Usage: Class:IsObject(value)'
local ERR_USAGE_ISWIDGET = 'Usage: Class:IsWidget(value)'
local ERR_NOT_WIDGET_TYPE = "'%s' isnot blizzard widget object."
local ERR_BAD_SUPER = "bad argument #1 to 'New' (string/class/widget expected)"
local ERR_NEW_SELF = "bad argument #self to 'New' (class expected)"
local ERR_BIND_SELF = "bad argument #self to 'Bind' (class expected)"
local ERR_NO_SUPER = 'this class not have a super class'
local ERR_SUPERCALL_METHOD = "bad argument #1 to 'SuperCall' (string expected, got %s)"
local ERR_SUPERCALL_MISSING = "attempt to call global '%s' (a nil value)"

local LEVEL_CALLER = 2
local LEVEL_SUPER_RESOLVE = 4

local SUPER_STRING_PATTERN = '^(%a+)%.?([%w_]*)$'
local SETTEXT_METHOD = 'SetText'

local Class = LibStub:NewLibrary(MAJOR, MINOR)
if not Class then
    return
end

local error, pcall, type, pairs, rawget, setmetatable, xpcall = error, pcall, type, pairs, rawget, setmetatable, xpcall
local format = string.format
local geterrorhandler = geterrorhandler
local CreateFrame = CreateFrame

Class.Object = Class.Object or {}
Class._uiBases = Class._uiBases or {}
Class._registries = Class._registries or {}

local Object = Class.Object
for key in pairs(Object) do
    Object[key] = nil
end

local function reportError(err)
    return geterrorhandler()(err)
end

local function passResults(ok, ...)
    if ok then
        return ...
    end
end

local function copyObjectMethods(class)
    for key, method in pairs(Object) do
        class[key] = method
    end
end

local function isClass(value)
    if type(value) ~= 'table' then
        return false
    end
    local _Meta = rawget(value, '_Meta')
    if not _Meta then
        return false
    end
    return _Meta.__type == value
end

local function isObject(value)
    if type(value) ~= 'table' then
        return false
    end
    if rawget(value, '_Meta') then
        return false
    end
    local _Meta = value._Meta
    if not _Meta then
        return false
    end
    return isClass(_Meta.__type)
end

local function isWidget(value)
    if type(value) ~= 'table' then
        return false
    end
    return value.GetObjectType and type(rawget(value, 0)) == 'userdata' or false
end

function Class:IsClass(value)
    if self ~= Class then
        error(ERR_USAGE_ISCLASS, LEVEL_CALLER)
    end
    return isClass(value)
end

function Class:IsObject(value)
    if self ~= Class then
        error(ERR_USAGE_ISOBJECT, LEVEL_CALLER)
    end
    return isObject(value)
end

function Class:IsWidget(value)
    if self ~= Class then
        error(ERR_USAGE_ISWIDGET, LEVEL_CALLER)
    end
    return isWidget(value)
end

function Class:IsUIClass(value)
    if self ~= Class then
        error(ERR_USAGE_ISCLASS, LEVEL_CALLER)
    end
    if type(value) ~= 'table' then
        return false
    end
    local _Meta = rawget(value, '_Meta')
    if not _Meta then
        return false
    end
    return _Meta.__ui
end

local function construct(class, object, ...)
    if not class then
        return
    end
    construct(class:GetSuper(), object, ...)
    local ctor = rawget(class, 'Constructor')
    if type(ctor) == 'function' then
        ctor(object, ...)
    end
    return object
end

local function instantiate(meta)
    local widgetType = meta.__ui
    local object
    if not widgetType then
        object = {}
    else
        if meta.__uiname then
            local index = (meta.__uiindex or 0) + 1
            meta.__uiindex = index
            object = CreateFrame(widgetType, meta.__uiname .. index, nil, meta.__inherit)
        else
            object = CreateFrame(widgetType, nil, nil, meta.__inherit)
        end
    end
    return setmetatable(object, meta)
end

function Object:New(...)
    if not isClass(self) then
        error(ERR_NEW_SELF, LEVEL_CALLER)
    end
    return construct(self, instantiate(self._Meta), ...)
end

function Object:Bind(object, ...)
    if not isClass(self) then
        error(ERR_BIND_SELF, LEVEL_CALLER)
    end
    if isWidget(object) then
        return construct(self, setmetatable(object, self._Meta), object:GetParent(), ...)
    end
    return construct(self, setmetatable(object, self._Meta), ...)
end

function Object:GetSuper()
    return self._Meta.__super
end

function Object:GetType()
    return self._Meta.__type
end

function Object:GetInherit()
    return self._Meta.__inherit
end

function Object:IsType(class)
    if not self.GetType then
        return false
    end
    if not isClass(class) then
        return false
    end
    if self:GetType() == class then
        return true
    end
    local super = self:GetSuper()
    return super and super:IsType(class) or false
end

function Object:IsInstance(object)
    return isObject(object) and object:IsType(self._Meta.__type)
end

function Object:SetCallback(name, func)
    if type(func) == 'function' then
        self.events = self.events or {}
        self.events[name] = func
    end
end

function Object:Fire(name, ...)
    if not self.events then
        return
    end
    local handler = self.events[name]
    if handler and type(handler) == 'function' then
        return passResults(xpcall(handler, reportError, self, ...))
    end
end

function Object:SuperCall(method, ...)
    local super = self:GetSuper()
    if not super then
        error(ERR_NO_SUPER, LEVEL_CALLER)
    end
    if type(method) ~= 'string' then
        error(format(ERR_SUPERCALL_METHOD, type(method)), LEVEL_CALLER)
    end
    if type(super[method]) ~= 'function' then
        error(format(ERR_SUPERCALL_MISSING, method), LEVEL_CALLER)
    end

    local own = self[method]
    repeat
        local candidate = super[method]
        if candidate ~= own then
            if method == SETTEXT_METHOD and (...) == nil then
                return candidate(self, '')
            end
            return candidate(self, ...)
        end
        super = super:GetSuper()
    until not super
end

local function attachToParent(object, parent)
    if isWidget(parent) and object:GetParent() ~= parent then
        object:SetParent(parent)
    end
end

local uiBases = setmetatable(Class._uiBases, {
    __index = function(cache, widgetType)
        local ok, base = pcall(CreateFrame, widgetType)
        if not ok then
            cache[widgetType] = false
            return false
        end
        base._Meta = {__index = base, __type = base, __ui = widgetType}
        base:Hide()
        base.Constructor = attachToParent
        copyObjectMethods(base)
        cache[widgetType] = base
        return base
    end,
})

local function resolveSuper(_, super)
    if type(super) == 'string' then
        local objType, template = super:match(SUPER_STRING_PATTERN)
        local base = uiBases[objType:lower()]
        if not base then
            error(format(ERR_NOT_WIDGET_TYPE, super), LEVEL_SUPER_RESOLVE)
        end
        return base, template ~= '' and template or nil
    elseif isClass(super) then
        return super, super._Meta.__inherit
    elseif not super then
        return
    end
    error(ERR_BAD_SUPER, LEVEL_SUPER_RESOLVE)
end

Class.SuperHelper = resolveSuper

local function runInheritHooks(class, ancestor)
    if not ancestor then
        return
    end
    runInheritHooks(class, ancestor:GetSuper())
    local hook = rawget(ancestor, 'Inherit')
    if type(hook) == 'function' then
        hook(class)
    end
end

function Class:New(super)
    if self ~= Class then
        error(ERR_USAGE_NEW, LEVEL_CALLER)
    end

    local parent, template = resolveSuper(self, super)
    local class = {}
    local meta = {}
    if parent then
        for key, value in pairs(parent._Meta) do
            meta[key] = value
        end
    end
    class._Meta = meta
    meta.__index = class
    meta.__super = parent
    meta.__type = class

    if parent then
        meta.__inherit = template
        setmetatable(class, parent._Meta)
        runInheritHooks(class, parent)
    end

    copyObjectMethods(class)
    return class
end

local registries = setmetatable(Class._registries, {
    __index = function(all, owner)
        local registry = {}
        all[owner] = registry
        return registry
    end,
})

function Class:NewClass(name, ...)
    local registry = registries[self]
    if registry[name] then
        return
    end
    local class = Class:New(...)
    registry[name] = class

    local onCreated = self.OnClassCreated
    if type(onCreated) == 'function' then
        xpcall(onCreated, reportError, self, class, name)
    end
    return class
end

function Class:GetClass(name)
    return registries[self][name]
end

function Class:Embed(target)
    target.NewClass = Class.NewClass
    target.GetClass = Class.GetClass
end
