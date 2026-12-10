--[==[
FoehnModule-1.0：给 AceAddon-3.0 插件对象用的模块工厂和界面模块开关。

用法：把库名写进 NewAddon 的嵌入库列表，插件对象就多出下面四个方法。
模块本身是一个 AceAddon 插件对象，GetModule / EnableModule 等仍由 AceAddon 提供。

API（self 都是嵌入了本库的插件对象）
  self:NewModule([object,] name[, prototype[, lib, ...]]) -> module
      object     可选。给一张现成的表（常见是界面框体），模块就建在它上面；不给就新建空表。
      name       模块名，同一插件内不可重复。模块在 AceAddon 里登记的全名是 "<插件名>_<name>"。
      prototype  string：当作第一个要嵌入的库名；table：模块原型，键值逐个拷到模块上；nil：不用。
      lib, ...   其余要嵌入的库名。
  self:ShowModule(name, ...)    打开界面模块；模块有 SetArguments 方法时先用 ... 调它。
  self:HideModule(name)         关闭界面模块。
  self:ToggleModule(name, ...)  模块正显示就 HideModule，否则 ShowModule(name, ...)（都经 self 调，可被覆盖）。
  lib:Embed(target)             把上面四个方法拷到 target（AceAddon 嵌库时调用）。

NewModule 的步骤（顺序是语义的一部分）
  1. 校验参数（见“错误行为”）。
  2. AceAddon:NewAddon 建模块对象；module.IsModule 设成恒返回 true 的函数（所有模块共用一个）；
     module:SetEnabledState(self.defaultModuleState)；module.moduleName = name。
  3. 嵌库：prototype 是 string 时先嵌它，再嵌 lib...；然后嵌 self.defaultModuleLibraries 里的库。
  4. 原型：prototype 不是 table 时改用 self.defaultModulePrototype；最终是 table 就把它的键值逐个拷到模块上
     （拷贝，不是设元表；之后改原型不影响已建模块）。
  5. self.OnModuleCreated 为真值时以 (self, module) 调用一次；它出错不会中断建模块，错误交给
     geterrorhandler() 当时返回的处理器。为 nil 或 false 则跳过。
  6. 登记：self.modules[name] = module，并追加到 self.orderedModules 末尾；返回 module。

界面模块：module[0] 是 userdata 且 module.GetObjectType 为真值的模块。
  名为 "MainPanel" 的模块不走暴雪面板管理：Show 是先 Hide 再 Show，Hide 就是 Hide。
  其它模块用全局 HideUIPanel / ShowUIPanel（每次调用时才取，别的插件替换了也能跟上）。
  ShowModule 总是先 HideUIPanel 再 ShowUIPanel，让面板按新参数重新打开。

错误行为（报错位置都落在调用这些方法的那一行）
  NewModule：name 不是 string、prototype 不是 string/table/nil、同名模块已存在，各报一条 "Usage: NewModule(...)"。
             嵌库失败、模块全名在 AceAddon 已被占用时，由 AceAddon 自己报错。
  Show/Hide/ToggleModule：模块不存在报 "Cannot <动作> module '<name>' (module not exists)"；
             不是界面对象报 "Cannot <动作> module '<name>' (is not uiobject)"。
  本库加载时取不到 AceAddon-3.0 就直接报错（LibStub 的报错）。

示例
  local Addon = LibStub('AceAddon-3.0'):NewAddon('MyAddon', 'FoehnModule-1.0')
  local Panel = Addon:NewModule(CreateFrame('Frame', nil, UIParent), 'Panel', 'AceEvent-3.0')
  function Panel:SetArguments(tab) self.tab = tab end
  Addon:ShowModule('Panel', 2)
]==]
local MAJOR, MINOR = 'FoehnModule-1.0', 1
-- 对外错误串，调用方和用户看到的就是这些字，必须逐字保持。
local ERR_NAME_TYPE = "Usage: NewModule([object,] name, [prototype, [lib, lib, lib, ...]): 'name' - string expected got '%s'."
local ERR_PROTOTYPE_TYPE = "Usage: NewModule([object,] name, [prototype, [lib, lib, lib, ...]): 'prototype' - table (prototype), string (lib) or nil expected got '%s'."
local ERR_NAME_TAKEN = "Usage: NewModule([object,]name, [prototype, [lib, lib, lib, ...]): 'name' - Module '%s' already exists."
local ERR_SHOW_MISSING = "Cannot show module '%s' (module not exists)"
local ERR_SHOW_NOT_UI = "Cannot show module '%s' (is not uiobject)"
local ERR_HIDE_MISSING = "Cannot hide module '%s' (module not exists)"
local ERR_HIDE_NOT_UI = "Cannot hide module '%s' (is not uiobject)"
local ERR_TOGGLE_MISSING = "Cannot toggle module '%s' (module not exists)"
local ERR_TOGGLE_NOT_UI = "Cannot toggle module '%s' (is not uiobject)"
-- 模块在 AceAddon 登记的全名：<插件名>_<模块名>
local FULL_NAME_FORMAT = '%s_%s'
-- 这个名字的模块自己管显隐，不交给暴雪的面板布局
local SELF_MANAGED_PANEL = 'MainPanel'
-- Embed 拷给插件对象的方法
local EMBED_METHODS = { 'NewModule', 'ShowModule', 'HideModule', 'ToggleModule' }
local lib = LibStub:NewLibrary(MAJOR, MINOR)

if not lib then
    return
end

local type, pairs, select, tostring, error, xpcall = type, pairs, select, tostring, error, xpcall
local format, tinsert = string.format, table.insert
local geterrorhandler = geterrorhandler
local AceAddon = LibStub('AceAddon-3.0')
-- 模块对象上的 IsModule；AceAddon 给普通插件对象的版本返回 false。
local function isModule()
    return true
end

-- OnModuleCreated 出错时用：到出错那一刻才问当前的错误处理器是谁（BugGrabber 之类会中途换掉它）。
local function reportError(err)
    return geterrorhandler()(err)
end

function lib:NewModule(objectOrName, ...)
    -- libsFrom：... 里第几个开始是嵌库名（前面是 name、prototype）
    local object, name, prototype, libsFrom

    if type(objectOrName) == 'table' then
        object, libsFrom = objectOrName, 3
        name, prototype = ...
    else
        name, libsFrom = objectOrName, 2
        prototype = ...
    end

    local nameType, prototypeType = type(name), type(prototype)

    if nameType ~= 'string' then
        error(ERR_NAME_TYPE:format(nameType), 2)
    end

    if prototypeType ~= 'string' and prototypeType ~= 'table' and prototypeType ~= 'nil' then
        error(ERR_PROTOTYPE_TYPE:format(prototypeType), 2)
    end

    if self.modules[name] then
        error(ERR_NAME_TAKEN:format(name), 2)
    end

    local fullName = format(FULL_NAME_FORMAT, self.name or tostring(self), name)
    local module

    if object then
        module = AceAddon:NewAddon(object, fullName)
    else
        module = AceAddon:NewAddon(fullName)
    end

    module.IsModule = isModule
    module:SetEnabledState(self.defaultModuleState)
    module.moduleName = name
    -- EmbedLibraries 找不到库时按“再往上两帧”报错，所以这里必须直接调它（不包函数、不尾调用），
    -- 报错才会落在调用 NewModule 的那一行。
    if prototypeType == 'string' then
        AceAddon:EmbedLibraries(module, prototype, select(libsFrom, ...))
    else
        AceAddon:EmbedLibraries(module, select(libsFrom, ...))
    end

    AceAddon:EmbedLibraries(module, unpack(self.defaultModuleLibraries))

    if prototypeType ~= 'table' then
        prototype = self.defaultModulePrototype
    end

    if type(prototype) == 'table' then
        for key, value in pairs(prototype) do
            module[key] = value
        end
    end

    local onCreated = self.OnModuleCreated

    if onCreated then
        xpcall(onCreated, reportError, self, module)
    end

    self.modules[name] = module
    tinsert(self.orderedModules, module)

    return module
end

-- 取出 name 对应的界面模块；不存在或不是界面对象就报错。
-- level 3：本函数 → Show/Hide/ToggleModule → 调用它们的那一行。不能被尾调用，否则层数会错。
local function findUIModule(addon, name, missingMessage, notUIMessage)
    local module = addon:GetModule(name, true)

    if not module then
        error(missingMessage:format(name), 3)
    end

    if type(module[0]) ~= 'userdata' or not module.GetObjectType then
        error(notUIMessage:format(name), 3)
    end

    return module
end

function lib:ShowModule(name, ...)
    local module = findUIModule(self, name, ERR_SHOW_MISSING, ERR_SHOW_NOT_UI)

    if name == SELF_MANAGED_PANEL then
        module:Hide()
        module:Show()

        return
    end

    HideUIPanel(module)

    if type(module.SetArguments) == 'function' then
        module:SetArguments(...)
    end

    ShowUIPanel(module)
end

function lib:HideModule(name)
    local module = findUIModule(self, name, ERR_HIDE_MISSING, ERR_HIDE_NOT_UI)

    if name == SELF_MANAGED_PANEL then
        module:Hide()

        return
    end

    HideUIPanel(module)
end

function lib:ToggleModule(name, ...)
    local module = findUIModule(self, name, ERR_TOGGLE_MISSING, ERR_TOGGLE_NOT_UI)

    if module:IsShown() then
        self:HideModule(name)
    else
        self:ShowModule(name, ...)
    end
end

function lib:Embed(target)

    for _, method in ipairs(EMBED_METHODS) do
        target[method] = self[method]
    end
end
