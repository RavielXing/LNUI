--[[
FoehnClass-1.0：给插件用的单继承类库。普通 Lua 表和暴雪控件（框体）都能当类。

库对象 Class 的方法
  Class:New([super])            建一个类。super 可以是：
                                  * 控件类型串 'Frame'、'Button'，可带模板 'Button.UIPanelButtonTemplate'
                                  * 另一个类
                                  * 省略（无父类，实例是普通表）
  Class:SuperHelper(super)      把上面的 super 解析成 (父类, 模板名)，New 内部用的就是它
  Class:IsClass(v)              v 是不是类
  Class:IsObject(v)             v 是不是某个类的实例
  Class:IsWidget(v)             v 是不是暴雪控件（有 GetObjectType 且 [0] 是 userdata）
  Class:IsUIClass(v)            v 是类且以控件为底时返回控件类型串（小写，如 'button'），否则 false/nil
  target:NewClass(name, ...)    建类并按 target 登记在 name 下；... 原样交给 Class:New
  target:GetClass(name)         取 target 登记过的类，没有返回 nil
  Class:Embed(target)           只把 NewClass、GetClass 两个方法装到 target 上（AceAddon 嵌库走这里）
  Class.Object                  每个类都会拷一份的方法表（下面这些）

每个类（及其实例）上的方法
  cls:New(...)                  造实例，并从最顶层祖先往下依次调各类自己定义的 Constructor(obj, ...)
  cls:Bind(obj, ...)            把现成的表/控件改造成本类实例，构造同上；控件的构造参数前面多一个它的父框
  :GetSuper() / :GetType() / :GetInherit()   父类 / 所属类 / 控件模板名
  :IsType(cls)                  自己（或所属类）是不是 cls 或 cls 的子孙
  cls:IsInstance(obj)           obj 是不是本类（或子类）的实例
  :SetCallback(name, fn)        登记一个回调，每个名字只存一个；fn 不是函数就什么都不做
  :Fire(name, ...)              调 name 的回调 fn(self, ...)：成功返回它的全部返回值；
                                出错时交给 geterrorhandler() 处理，自己什么都不返回
  :SuperCall(method, ...)       沿父类链往上，调第一个跟自己的 method 不是同一个函数的版本

对外约定的字段（别处会直接读写，名字不能改）
  类表上的 _Meta，就是实例的元表，里面：
    __index   = 类自己          __type    = 类自己         __super = 父类
    __inherit = 控件模板名      __ui      = 控件类型串（小写）
    __uiname  = 给实例起全局名用的前缀（外部可以直接写）；设了之后第 n 个实例叫 前缀..n
    __uiindex = 上面那个 n 的计数
  类表上的两个钩子（各类自己定义，只认类表上的原始字段，不顺着父类找）：
    Constructor(obj, ...)       造实例时调
    Inherit(subclass)           有类继承自己（含间接继承）时调
  对象上的 events               SetCallback 存回调的表

语义要点
  * 子类的 _Meta 是父类 _Meta 的浅拷贝：__uiname、__uiindex 当时的值也会被子类继承过去。
  * 建子类时先从最顶层祖先往下调各自的 Inherit(子类)，再把 Class.Object 的方法拷到子类上，
    所以 Inherit 里写进子类的同名方法会被盖掉。
  * 以控件为底的类，其最底层父类是一个真实创建出来又藏起来的框体；它的 Constructor 负责把实例挂到
    构造参数里的第一个控件下面（参数不是控件就不动）。
  * SuperCall('SetText') 不带参数（或首个参数为 nil）时，传给父类的是空串 ''。
  * NewClass 遇到同一个 target 下已有的名字，什么都不做，返回 nil（不报错）。
  * OnClassCreated：target 上有这个函数时，NewClass 建好后调 target:OnClassCreated(class, name)，
    出错交给 geterrorhandler()，不影响返回值。

报错（文字是对外约定，逐字固定）
  Class:New 的 self 不是 Class         'Usage: Class:New(name[, super])'                  （报在调用处）
  IsClass/IsObject/IsWidget 的 self 不对 'Usage: Class:IsClass/IsObject/IsWidget(value)'   （调用处）
  IsUIClass 的 self 不对               'Usage: Class:IsClass(value)'                       （调用处）
  super 串不是已知控件类型             "'<串>' isnot blizzard widget object."             （New 调用者的调用者）
  super 是别的东西                     "bad argument #1 to 'New' (string/class/widget expected)"  （同上）
  New/Bind 的 self 不是类              "bad argument #self to 'New'/'Bind' (class expected)"     （调用处）
  SuperCall 没有父类                   'this class not have a super class'                 （调用处）
  SuperCall 的 method 不是串           "bad argument #1 to 'SuperCall' (string expected, got <类型>)"
  父类上 method 不是函数               "attempt to call global '<method>' (a nil value)"
  super 串不符合 '类型[.模板]' 格式时，直接抛 Lua 的“对 nil 取下标”错误（报在本文件里）。

示例
  local Class = LibStub('FoehnClass-1.0')
  local Base = Class:New()
  function Base:Constructor(name) self.name = name end
  local Row = Class:New('Button.SomeTemplate')
  Row._Meta.__uiname = 'MyAddonRow'          -- 实例叫 MyAddonRow1、MyAddonRow2 ...
  function Row:SetText(text) return self:SuperCall('SetText', text) end
  local row = Row:New(parentFrame)           -- 挂到 parentFrame 下
  row:SetCallback('OnPick', function(self, i) print(i) end)
  row:Fire('OnPick', 3)
--]]

local MAJOR, MINOR = 'FoehnClass-1.0', 1

-- 报错文字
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

-- error() 的层数：报到调用这个库函数的那一行
local LEVEL_CALLER = 2
-- super 解析出错：解析函数(1) <- Class:New(2) <- 建类的人(3) <- 再往上一层(4)。
-- 业务都是经 NewClass / UI:NewClass 再转一手调到 New 的，报到第 4 层才落在业务文件里
local LEVEL_SUPER_RESOLVE = 4

-- '类型' 或 '类型.模板'
local SUPER_STRING_PATTERN = '^(%a+)%.?([%w_]*)$'
-- SuperCall 调这个方法而第一个参数是 nil 时，改传空串：让 SuperCall('SetText') 等于清空文字
local SETTEXT_METHOD = 'SetText'

local Class = LibStub:NewLibrary(MAJOR, MINOR)
if not Class then
    return
end

local error, pcall, type, pairs, rawget, setmetatable, xpcall = error, pcall, type, pairs, rawget, setmetatable, xpcall
local format = string.format
local geterrorhandler = geterrorhandler
local CreateFrame = CreateFrame

-- 这几张表挂在库对象上：以后同名库升版本时接着用，已登记的类和已建的控件基类都不丢
Class.Object = Class.Object or {}
Class._uiBases = Class._uiBases or {}
Class._registries = Class._registries or {}

local Object = Class.Object
-- 升版本重跑本文件时先清空，下面重新填，免得留着上个版本才有的方法
for key in pairs(Object) do
    Object[key] = nil
end

-- 回调出错时才去取当前的错误处理器（别的插件可能中途换掉它）
local function reportError(err)
    return geterrorhandler()(err)
end

-- xpcall 成功就原样返回回调的返回值，失败什么都不返回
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

-----------------------------------------------------------------------
-- 判定
-----------------------------------------------------------------------

-- 局部变量名 _Meta 会出现在“对 nil/数字取下标”之类的 Lua 报错文字里，跟字段名保持一致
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
    -- 类表自己身上有 _Meta，实例只能经元表读到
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

-- 报错文字故意跟 IsClass 一样，是对外约定的一部分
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

-----------------------------------------------------------------------
-- 实例
-----------------------------------------------------------------------

-- 先递归到最顶层祖先，回来的路上依次调各类自己的 Constructor，所以父类先于子类构造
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
            -- 直接拼字段：__uiname 被写成表之类时，Lua 报错文字里是 field '__uiname'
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
    -- 控件的构造参数要跟 New 出来的一样，第一个是父框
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
    -- 绝大多数对象从没登记过回调，这条路要最短。
    -- 写成字段访问而不是先存局部变量：events 被写坏（如数字）时，Lua 报错文字里是 field 'events'
    if not self.events then
        return
    end
    local handler = self.events[name]
    -- events 表别人也能直接写，存进去的不是函数就当没有
    if handler and type(handler) == 'function' then
        return passResults(xpcall(handler, reportError, self, ...))
    end
end

-- 子类没覆盖的方法，经元表读到的就是父类那个函数；要跳过这些“同一个函数”，
-- 找到链上第一个真正不同的版本再调，不然会自己调自己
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

-----------------------------------------------------------------------
-- 类
-----------------------------------------------------------------------

-- 控件基类的构造：第一个构造参数是控件且不是当前父框，就把实例挂过去
local function attachToParent(object, parent)
    if isWidget(parent) and object:GetParent() ~= parent then
        object:SetParent(parent)
    end
end

-- 按小写控件类型懒建基类：真建一个框体藏起来当类用，建不出来记 false，下次不再试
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

-- 局部变量名 objType 会出现在串格式不符时的 Lua 报错文字里，保持这个名字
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

-- 从最顶层祖先往下，依次调各祖先自己定义的 Inherit(新类)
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

-- 必须由 NewClass 等调用方直接（非尾调用）调进来，super 解析出错的报错层数才对得上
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

-----------------------------------------------------------------------
-- 按调用者分开的类登记
-----------------------------------------------------------------------

-- 每个调用者（如插件对象）一张登记表，第一次用到时建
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
