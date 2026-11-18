
local MAJOR, MINOR = 'FoehnModule-1.0', 1

local ERR_NAME_TYPE = "Usage: NewModule([object,] name, [prototype, [lib, lib, lib, ...]): 'name' - string expected got '%s'."
local ERR_PROTOTYPE_TYPE = "Usage: NewModule([object,] name, [prototype, [lib, lib, lib, ...]): 'prototype' - table (prototype), string (lib) or nil expected got '%s'."
local ERR_NAME_TAKEN = "Usage: NewModule([object,]name, [prototype, [lib, lib, lib, ...]): 'name' - Module '%s' already exists."
local ERR_SHOW_MISSING = "Cannot show module '%s' (module not exists)"
local ERR_SHOW_NOT_UI = "Cannot show module '%s' (is not uiobject)"
local ERR_HIDE_MISSING = "Cannot hide module '%s' (module not exists)"
local ERR_HIDE_NOT_UI = "Cannot hide module '%s' (is not uiobject)"
local ERR_TOGGLE_MISSING = "Cannot toggle module '%s' (module not exists)"
local ERR_TOGGLE_NOT_UI = "Cannot toggle module '%s' (is not uiobject)"

local FULL_NAME_FORMAT = '%s_%s'
local SELF_MANAGED_PANEL = 'MainPanel'
local EMBED_METHODS = { 'NewModule', 'ShowModule', 'HideModule', 'ToggleModule' }

local lib = LibStub:NewLibrary(MAJOR, MINOR)
if not lib then
    return
end

local type, pairs, select, tostring, error, xpcall = type, pairs, select, tostring, error, xpcall
local format, tinsert = string.format, table.insert
local geterrorhandler = geterrorhandler

local AceAddon = LibStub('AceAddon-3.0')

local function isModule()
    return true
end

local function reportError(err)
    return geterrorhandler()(err)
end

function lib:NewModule(objectOrName, ...)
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
