
local MAJOR, MINOR = 'FoehnEnv-1.0', 2

local FIELD_REQUIRE = 'require'
local FIELD_SELF = '_ENV'
local FIELD_MODULE_SELF = '_M'

local ERR_NO_NAMESPACE = "Cannot find namespace '%s'"

local lib = LibStub:NewLibrary(MAJOR, MINOR)
if not lib then
    return
end

local ownerBuildEnv, ownerBuildModule = _G.BuildEnv, _G.BuildModule

local namespaces = {}
local modules = {}
local includesOf = {}

lib._NSList = namespaces
lib._NSModules = modules

local function lookup(ns, key)
    local includes = includesOf[ns]
    if includes then
        for _, other in pairs(includes) do
            if other[key] then
                local value = other[key]
                ns[key] = value
                return value
            end
        end
    end
    local value = _G[key]
    if value ~= nil or key == nil or key ~= key then
        ns[key] = value
    end
    return value
end

local namespaceMeta = { __index = lookup }

local function require(name)
    return modules[name]
end

function lib:ReleaseGlobals()
    _G.BuildEnv = ownerBuildEnv
    _G.BuildModule = ownerBuildModule
end

function BuildEnv(name, ...)
    local ns = namespaces[name]
    if not ns then
        ns = setmetatable({ [FIELD_REQUIRE] = require }, namespaceMeta)
        ns[FIELD_SELF] = ns
        namespaces[name] = ns
    end

    for i = 1, select('#', ...) do
        local includeName = select(i, ...)
        if type(includeName) == 'string' then
            local included = namespaces[includeName]
            if not included then
                error(ERR_NO_NAMESPACE:format(includeName), 1)
            end
            local includes = includesOf[ns]
            if not includes then
                includes = {}
                includesOf[ns] = includes
            end
            includes[includeName] = included
        end
    end

    setfenv(2, ns)
end

function BuildModule(name)
    local module = modules[name]
    if not module then
        module = {}
        module[FIELD_MODULE_SELF] = module
        modules[name] = module
    end
    setfenv(2, module)
end
