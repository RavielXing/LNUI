--[[
FoehnEnv-1.0：插件文件共用的命名空间

是什么
  插件每个文件开头写一行 BuildEnv(...)，这个文件之后读写的“全局名”就都落在插件自己的
  一张表（命名空间）里：写只进这张表，读先看这张表，没有再去 _G 拿并记在表里。
  这样插件的几十个文件能互相看到彼此定义的名字，又不往真正的 _G 里塞东西。

API
  BuildEnv(name, ...)          全局函数。取或建名为 name 的命名空间，把调用它的函数（通常是
                               文件主块）的环境换成这张表。... 里的字符串是要“引入”的其它
                               命名空间名，其它类型的值一律跳过。不返回值。
  BuildModule(name)            全局函数。取或建名为 name 的模块表，把调用它的函数的环境换成
                               模块表。不返回值。
  require(name)                每个命名空间里自带的字段：返回 BuildModule 建过的模块表，没有就 nil。
  lib:ReleaseGlobals()         把 BuildEnv、BuildModule 两个全局还原成本文件加载前的值
                               （当时是 nil 就清掉）。可以重复调用；不读 self。由 Release.lua
                               在插件最后一个文件里调用。

语义要点
  1. 本文件加载时先记下当时的 _G.BuildEnv、_G.BuildModule（可能属于别的插件），再定义自己的。
     LibStub 认为已有同版本或更高版本时，整个文件什么都不做。
  2. 同名命名空间是同一张表。新表一建好就有两个字段：require（见上）和 _ENV（指向表自己）。
  3. 所有命名空间共用一个元表，只有 __index，没有 __newindex：文件里给全局名赋值就是直接写进
     命名空间表。
  4. 读命名空间里没有的名字时（__index）：
       a. 先按 pairs 的顺序看引入的命名空间，取第一个值为真的（读它时也可能触发它自己的查找
          并缓存进它那张表）；
       b. 都没有就读 _G[名字]（普通索引，会走 _G 自己的元表）；
       c. 结果写回命名空间表当缓存，之后 _G 再变也看不到；false 也缓存；
          nil 不写，下次读同一个名字还会再查一次。
     没引入过任何命名空间时（插件实际就是这样）a 整步跳过，不调用 pairs。
  5. 引入按名字去重；同一个命名空间被引入几次都只算一次。
  6. BuildModule 建的模块表只有 _M 一个字段（指向自己），没有元表，在模块环境里读不到 _G。

错误行为
  BuildEnv 引入一个不存在的命名空间时：error("Cannot find namespace '<名字>'")，报错位置在
  BuildEnv 里（不是调用方那一行）。出错前已经引入的保留，调用方的环境不会被替换。
  name 为 nil / NaN 时由 Lua 自己报 "table index is nil/NaN"。

示例
  -- 插件里任一文件
  BuildEnv(...)                    -- ... = (插件名, 插件私有表)，私有表不是字符串，跳过
  Settings = {}                    -- 写进插件命名空间，_G.Settings 仍是 nil
  local frame = CreateFrame(...)   -- 命名空间里没有 CreateFrame，取 _G 的并缓存
]]

local MAJOR, MINOR = 'FoehnEnv-1.0', 2

-- 新命名空间自带的两个字段名、模块表自带的字段名
local FIELD_REQUIRE = 'require'
local FIELD_SELF = '_ENV'
local FIELD_MODULE_SELF = '_M'

local ERR_NO_NAMESPACE = "Cannot find namespace '%s'"

local lib = LibStub:NewLibrary(MAJOR, MINOR)
if not lib then
    return
end

-- 必须在下面定义两个全局之前取：这是加载前它们的主人
local ownerBuildEnv, ownerBuildModule = _G.BuildEnv, _G.BuildModule

local namespaces = {} -- 名字 -> 命名空间表
local modules = {}    -- 名字 -> 模块表
-- 命名空间表 -> { 被引入的名字 -> 被引入的命名空间表 }。
-- 只有真的引入过别的命名空间的才有条目；没有条目就跳过 pairs 直接去 _G，
-- 插件实际不引入任何命名空间，这是最常走的路。
local includesOf = {}

-- 测试和探针按旧库的字段名取命名空间表（dev\harness、dev\PerfProbe 都读 _NSList），
-- 字段名沿用旧库，别改。
lib._NSList = namespaces
lib._NSModules = modules

-- 命名空间里读不到的名字从这里查。插件里每个没缓存到的全局读取都会进来，
-- 尤其是值为 nil 的名字（如 if SomeOptionalGlobal then），每次都会进来，所以这里不建表、不拼串。
local function lookup(ns, key)
    local includes = includesOf[ns]
    if includes then
        for _, other in pairs(includes) do
            -- 先判断再取值，共读两次，返回第二次读到的值
            if other[key] then
                local value = other[key]
                ns[key] = value
                return value
            end
        end
    end
    local value = _G[key]
    -- 值为 nil 时不写：往表里写 nil 会占一个空键位，GC 回收后再写又要找新位置，
    -- 位置用完就得重排整张表（会分配内存）。不写跟写 nil 在表里看不出区别。
    -- 键本身是 nil / NaN 时照写，让 Lua 照常报 "table index is nil/NaN"。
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

    -- 2 = 调用 BuildEnv 的那个函数。这里不能写成 return setfenv(...)：
    -- 尾调用会先把 BuildEnv 这一帧弹掉，2 就变成再往上一层了。
    setfenv(2, ns)
end

function BuildModule(name)
    local module = modules[name]
    if not module then
        module = {}
        module[FIELD_MODULE_SELF] = module
        modules[name] = module
    end
    -- 同上，不能尾调用
    setfenv(2, module)
end
