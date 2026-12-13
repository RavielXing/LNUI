-- FoehnFont-1.0：自己几个插件共用的字体库。
-- 外部字体只能经Font对象加载：FontString:SetFont换外部路径会静默失败（返回true、字体不变），CreateFont建的Font对象能换。
-- 所以这里的“换字体”一律是：给控件原来用的Font对象配一个副本，副本跟原对象同字号、同描边、同颜色，只换字体文件，
-- 控件SetFontObject到副本上。之后换字体只改副本，不再碰控件；关掉时按记下的原对象还回去。
--
-- 不依赖LibStub、Ace、插件的命名空间和存档；入口是全局FoehnFont（有LibStub时也登记成'FoehnFont-1.0'）。
-- 两个插件都带这份库：先加载的建实例，后加载的版本不比它新就直接用它（注册表、缓存、各插件的owner共用一份），
-- 版本更新的只换函数，数据表照旧。
--
-- 分四层，加一种字体来源只动“来源”那一节（lib:AddSource），注册表、Font对象、应用都不用改：
--   路径：规范化、显示名
--   校验和Font对象：Validate、GetFontObject、快照
--   来源和注册表：AddSource、RegisterFont、AddCustom、List、Find、Refresh
--   owner和应用：NewOwner、owner:Update/AddRoot/Apply/Restore/GetFont
local MAJOR, MINOR = 'FoehnFont-1.0', 2

local _G = _G
local stub = _G.LibStub
local lib = _G.FoehnFont
if not lib and type(stub) == 'table' and stub.GetLibrary then
    lib = stub:GetLibrary(MAJOR, true)
end
if lib and (lib.minor or 0) >= MINOR then
    _G.FoehnFont = lib
    if type(stub) == 'table' and stub.libs and not stub.libs[MAJOR] then
        stub.libs[MAJOR], stub.minors[MAJOR] = lib, lib.minor
    end
    return
end
lib = lib or {}
lib.minor = MINOR
_G.FoehnFont = lib
if type(stub) == 'table' and stub.libs then
    stub.libs[MAJOR], stub.minors[MAJOR] = lib, MINOR
end

local type, pairs, ipairs, select, pcall = type, pairs, ipairs, select, pcall
local sort, abs, floor = table.sort, math.abs, math.floor

---------------------------------------------------------------------------
-- 默认值
---------------------------------------------------------------------------

-- 校验用的字号：随便一个，只看字体文件认不认。
local PROBE_SIZE = 12
-- 校验前先把试读对象落到一个肯定不同的内置字体，免得上一次的结果冒充这一次。
local RESET_A, RESET_B = 'Fonts\\FRIZQT__.TTF', 'Fonts\\ARIALN.TTF'
-- 每个owner最多建这么多副本。正常一个插件用到的原Font对象几十个，到顶说明有人每次传进来的都是新对象，停手别越建越多。
local MAX_PROXIES = 200
-- 客户端认的字体文件。
local EXTENSIONS = { ttf = true, otf = true }
-- 同一路径有几个来源时，显示名按这个顺序取（小的优先）；GetFonts只给路径，不给名字。
local PRIORITY = { registered = 1, lsm = 2, static = 3, custom = 4, getfonts = 5 }
-- 副本、快照、试读对象的全局名前缀。自己建的命名Font对象不当成发现来源（GetFonts会列出它们）。
local NAME_PREFIX = 'FoehnFont'

-- 客户端自带的字体。没在GetFonts里出现的，列表建的时候用Font对象校验一次，不认的不列。
-- 名字：字符串是各语言都一样；表按GetLocale()取，缺的用default。
local STATIC_FONTS = {
    { 'Fonts\\FRIZQT__.TTF', 'Friz Quadrata' },
    { 'Fonts\\FRIZQT___CYR.TTF', 'Friz Quadrata (Cyrillic)' },
    { 'Fonts\\ARIALN.TTF', 'Arial Narrow' },
    { 'Fonts\\MORPHEUS.TTF', 'Morpheus' },
    { 'Fonts\\MORPHEUS_CYR.TTF', 'Morpheus (Cyrillic)' },
    { 'Fonts\\SKURRI.TTF', 'Skurri' },
    { 'Fonts\\SKURRI_CYR.TTF', 'Skurri (Cyrillic)' },
    { 'Fonts\\2002.TTF', '2002' },
    { 'Fonts\\2002B.TTF', '2002 Bold' },
    { 'Fonts\\ARHei.ttf', { zhCN = '黑体', zhTW = '黑體', default = 'AR Hei' } },
    { 'Fonts\\ARKai_T.ttf', { zhCN = '楷体', zhTW = '楷體', default = 'AR Kai' } },
    { 'Fonts\\ARKai_C.ttf', { zhCN = '楷体（伤害数字）', zhTW = '楷體（傷害數字）', default = 'AR Kai (Damage)' } },
    { 'Fonts\\bHEI00M.ttf', { zhCN = '繁体黑体', zhTW = '黑體（繁）', default = 'Hei (TW)' } },
    { 'Fonts\\bHEI01B.ttf', { zhCN = '繁体粗黑', zhTW = '粗黑體（繁）', default = 'Hei Bold (TW)' } },
    { 'Fonts\\bKAI00M.ttf', { zhCN = '繁体楷体', zhTW = '楷體（繁）', default = 'Kai (TW)' } },
    { 'Fonts\\bLEI00D.ttf', { zhCN = '繁体隶书', zhTW = '隸書', default = 'Li (TW)' } },
    { 'Fonts\\K_Pagetext.TTF', { default = 'Korean Page' } },
    { 'Fonts\\K_Damage.TTF', { default = 'Korean Damage' } },
}

-- 统计用：建了几次列表、校验了几次、遍历了几个框、建了几个Font对象。
lib.stats = lib.stats or { builds = 0, validations = 0, visited = 0, bound = 0, fonts = 0, switches = 0 }
local stats = lib.stats

---------------------------------------------------------------------------
-- 路径和显示名
---------------------------------------------------------------------------

-- 返回（写给客户端用的路径，比较用的键）。斜杠统一成反斜杠、连着的合成一个、去两头空白；键再转小写。
-- 不是字符串或者是空的返回nil。
local function Normalize(path)
    if type(path) ~= 'string' then
        return nil
    end
    path = path:gsub('^%s+', ''):gsub('%s+$', ''):gsub('/', '\\'):gsub('\\\\+', '\\')
    if path == '' then
        return nil
    end
    return path, path:lower()
end
lib.Normalize = Normalize

local function Extension(key)
    return key:match('%.(%w+)$')
end

-- 文件名当显示名：去目录、去扩展名，下划线/横线换空格，驼峰拆开（FiraSansMedium → Fira Sans Medium）。
local function FileLabel(path)
    local name = path:match('([^\\]+)$') or path
    name = name:gsub('%.%w+$', ''):gsub('[_%-]+', ' '):gsub('(%l)(%u)', '%1 %2')
    name = name:gsub('%s+', ' '):gsub('^ ', ''):gsub(' $', '')
    if name == '' then
        return path
    end
    return name
end
lib.FileLabel = FileLabel

local function StaticName(name)
    if type(name) ~= 'table' then
        return name
    end
    local locale = _G.GetLocale and _G.GetLocale()
    return name[locale] or name.default
end

---------------------------------------------------------------------------
-- 校验和Font对象
---------------------------------------------------------------------------

lib.checked = lib.checked or {}
lib.fontCache = lib.fontCache or {}
lib.snapshots = lib.snapshots or {}
lib.serial = lib.serial or 0

-- 起一个没人用过的全局名建Font对象。升级时老实例的对象还在全局里，名字往后挪就行。
local function NewFont(kind)
    local name
    repeat
        lib.serial = lib.serial + 1
        name = NAME_PREFIX .. kind .. lib.serial
    until _G[name] == nil
    stats.fonts = stats.fonts + 1
    return _G.CreateFont(name)
end

local function ProbeFont()
    local probe = lib.probe
    if not probe then
        probe = NewFont('Probe')
        lib.probe = probe
    end
    return probe
end

-- 字体文件认不认：试读对象先落到另一个内置字体，再SetFont，再GetFont比路径。
-- SetFont返回true不算数（客户端不认也返回true）；报错、读回nil、读回别的路径都算不认。
local function Probe(raw, key)
    stats.validations = stats.validations + 1
    local probe = ProbeFont()
    probe:SetFont(key == RESET_A:lower() and RESET_B or RESET_A, PROBE_SIZE, '')
    if not pcall(probe.SetFont, probe, raw, PROBE_SIZE, '') then
        return false
    end
    local _, got = Normalize((probe:GetFont()))
    return got == key
end

-- 返回 能不能用, 规范化后的路径, 不能用的原因。原因是给插件翻译用的代码：
-- 'empty' 空的、'extension' 不是ttf/otf、'unreadable' 客户端不认（文件不在、路径写错、不是字体）。
-- 结果按路径记下来，Refresh才清；同一路径不重复校验。
function lib:Validate(path)
    local raw, key = Normalize(path)
    if not raw then
        return false, nil, 'empty'
    end
    if not EXTENSIONS[Extension(key) or ''] then
        return false, raw, 'extension'
    end
    local ok = self.checked[key]
    if ok == nil then
        ok = Probe(raw, key)
        self.checked[key] = ok
    end
    if ok then
        return true, raw
    end
    return false, raw, 'unreadable'
end

-- 字号、描边比较的键。字号保留两位小数，免得浮点尾巴把同一个字号算成两个。
local function SizeKey(size)
    return floor((size or 0) * 100 + 0.5)
end

-- 给不走owner的用法：按路径+字号+描边要一个Font对象，同样的参数拿到同一个对象。不认的路径返回nil和原因。
function lib:GetFontObject(path, size, flags)
    local ok, raw, why = self:Validate(path)
    if not ok then
        return nil, why
    end
    flags = flags or ''
    local _, key = Normalize(raw)
    local cacheKey = key .. '|' .. SizeKey(size) .. '|' .. flags
    local font = self.fontCache[cacheKey]
    if not font then
        font = NewFont('Font')
        font:SetFont(raw, size or PROBE_SIZE, flags)
        self.fontCache[cacheKey] = font
    end
    return font
end

-- 控件没有Font对象（字体是直接SetFont设的）：按它现在的路径/字号/描边建一个快照对象当原对象，同样的参数共用一个。
local function Snapshot(region)
    local path, size, flags = region:GetFont()
    if type(path) ~= 'string' or not size then
        return nil
    end
    flags = flags or ''
    local _, key = Normalize(path)
    local cacheKey = key .. '|' .. SizeKey(size) .. '|' .. flags
    local font = lib.snapshots[cacheKey]
    if not font then
        font = NewFont('Snap')
        font:SetFont(path, size, flags)
        lib.snapshots[cacheKey] = font
    end
    return font
end

---------------------------------------------------------------------------
-- 来源和注册表
---------------------------------------------------------------------------

lib.sources = lib.sources or {}
lib.registered = lib.registered or {}
lib.customs = lib.customs or {}
lib.owners = lib.owners or {}

-- 来源：fn(add, has)。add(路径, 显示名或nil, 来源名)，has(路径)查这一轮前面的来源加没加过。
-- 同名再登记就换掉（升级时新版的来源覆盖老的）。按登记顺序跑，GetFonts放最前，后面的来源能用has跳过已加载的字体。
function lib:AddSource(key, fn)
    local list = self.sources
    for i = 1, #list do
        if list[i].key == key then
            list[i].fn = fn
            self:Refresh()
            return
        end
    end
    list[#list + 1] = { key = key, fn = fn }
    self:Refresh()
end

-- 插件、字体包自带的字体：加载时登记，名字给玩家看。这里不校验（不碰文件），选中时才校验。
function lib:RegisterFont(name, path, source)
    local raw, key = Normalize(path)
    if not raw or type(name) ~= 'string' or name == '' then
        return false
    end
    local list = self.registered
    for i = 1, #list do
        if list[i].key == key then
            list[i].name, list[i].path = name, raw
            self:Refresh()
            return true
        end
    end
    list[#list + 1] = { key = key, path = raw, name = name, source = source }
    self:Refresh()
    return true
end

-- 玩家手填的路径：校验过了才加，加了列表里就有，名字是文件名。返回同Validate。
function lib:AddCustom(path)
    local ok, raw, why = self:Validate(path)
    if not ok then
        return false, raw, why
    end
    local _, key = Normalize(raw)
    local list = self.customs
    for i = 1, #list do
        if list[i].key == key then
            return true, list[i].path
        end
    end
    list[#list + 1] = { key = key, path = raw }
    self:Refresh()
    return true, raw
end

local function SortEntries(a, b)
    if a.sortKey ~= b.sortKey then
        return a.sortKey < b.sortKey
    end
    return a.id < b.id
end

-- 建一次注册表：每个来源跑一遍，按路径键去重，同一路径留优先级高的名字；按显示名排，同名按路径。
local function Build(self)
    stats.builds = stats.builds + 1
    local entries, byKey = {}, {}
    local function has(path)
        local _, key = Normalize(path)
        return key ~= nil and byKey[key] ~= nil
    end
    local function add(path, name, source)
        local raw, key = Normalize(path)
        if not raw or not EXTENSIONS[Extension(key) or ''] then
            return
        end
        local rank = PRIORITY[source] or 9
        local entry = byKey[key]
        if not entry then
            entry = { id = key, path = raw, source = source, rank = rank }
            if type(name) == 'string' and name ~= '' then
                entry.name = name
            else
                entry.name = FileLabel(raw)
                entry.rank = 9
            end
            byKey[key] = entry
            entries[#entries + 1] = entry
        elseif rank < entry.rank and type(name) == 'string' and name ~= '' then
            entry.name, entry.source, entry.rank = name, source, rank
        end
    end
    for i = 1, #self.sources do
        self.sources[i].fn(add, has)
    end
    for i = 1, #entries do
        entries[i].sortKey = entries[i].name:lower()
    end
    sort(entries, SortEntries)
    self.list, self.byKey = entries, byKey
end

-- 列表在这几种情况下失效：Refresh（登记字体、手填路径、LSM有新字体）、上次建的时候还没有LSM这次有了。
local function LsmNow()
    local s = _G.LibStub
    return type(s) == 'table' and s.libs and s.libs['LibSharedMedia-3.0'] or nil
end

-- 可选的字体：{ id = 路径键, name = 显示名, path = 路径, source = 来源 }，按显示名排好。返回的表是缓存，别改。
function lib:List()
    if self.list and self.lsmAtBuild ~= LsmNow() then
        self.list = nil
    end
    if not self.list then
        self.lsmAtBuild = LsmNow()
        Build(self)
    end
    return self.list
end

-- 建过的列表，没建过（或失效了）返回nil。给“没人点开下拉就不扫”的用法：先拿这个，真要列表再List。
function lib:CachedList()
    return self.list
end

-- 这个路径校验过没有：true能用、false不能用、nil还没校验过。不触发校验。
function lib:Checked(path)
    local _, key = Normalize(path)
    if key then
        return self.checked[key]
    end
end

-- 路径在不在列表里（按规范化的键比）。不建列表：列表没建过返回nil。
function lib:Find(path)
    local _, key = Normalize(path)
    return key and self.byKey and self.byKey[key] or nil
end

-- 列表失效，下次List重建；告诉每个owner（onChanged），owner不用轮询。
-- 校验结果不清：文件在不在一次登录里不会变，手填一个新路径也只校验那一个。要连校验一起清传true。
function lib:Refresh(clearChecks)
    self.list, self.byKey = nil, nil
    if clearChecks then
        self.checked = {}
    end
    for _, owner in pairs(self.owners) do
        local cb = owner.opts and owner.opts.onChanged
        if cb then
            cb(owner)
        end
    end
end

-- 内置来源。顺序就是跑的顺序。

-- 客户端里已经建过的命名Font对象：路径一定能用，不用再校验；名字只当线索，显示名用文件名或别的来源给的。
lib:AddSource('getfonts', function(add)
    local GetFonts = _G.GetFonts
    if type(GetFonts) ~= 'function' then
        return
    end
    local names = GetFonts()
    if type(names) ~= 'table' then
        return
    end
    local prefixLen = #NAME_PREFIX
    for i = 1, #names do
        local name = names[i]
        if type(name) == 'string' and name:sub(1, prefixLen) ~= NAME_PREFIX then
            local font = _G[name]
            if type(font) == 'table' and type(font.GetFont) == 'function' then
                local path = font:GetFont()
                if type(path) == 'string' then
                    add(path, nil, 'getfonts')
                end
            end
        end
    end
end)

lib:AddSource('static', function(add, has)
    for _, item in ipairs(STATIC_FONTS) do
        local path = item[1]
        if has(path) or lib:Validate(path) then
            add(path, StaticName(item[2]), 'static')
        end
    end
end)

-- LibSharedMedia：有就读，没有跳过。后来才注册的字体靠它的回调让列表失效。
local function OnLsmRegistered(_, mediaType)
    if mediaType == 'font' then
        lib:Refresh()
    end
end

lib:AddSource('lsm', function(add)
    local lsm = LsmNow()
    if not lsm or type(lsm.List) ~= 'function' or type(lsm.Fetch) ~= 'function' then
        return
    end
    if lib.lsmHooked ~= lsm and type(lsm.RegisterCallback) == 'function' then
        lib.lsmListener = lib.lsmListener or {}
        if pcall(lsm.RegisterCallback, lib.lsmListener, 'LibSharedMedia_Registered', OnLsmRegistered) then
            lib.lsmHooked = lsm
        end
    end
    local ok, names = pcall(lsm.List, lsm, 'font')
    if not ok or type(names) ~= 'table' then
        return
    end
    for i = 1, #names do
        local fetched, path = pcall(lsm.Fetch, lsm, 'font', names[i], true)
        if fetched and type(path) == 'string' then
            add(path, names[i], 'lsm')
        end
    end
end)

lib:AddSource('registered', function(add)
    for _, item in ipairs(lib.registered) do
        add(item.path, item.name, 'registered')
    end
end)

lib:AddSource('custom', function(add)
    for _, item in ipairs(lib.customs) do
        add(item.path, nil, 'custom')
    end
end)

---------------------------------------------------------------------------
-- owner和应用
---------------------------------------------------------------------------

-- 每个副本属于哪个owner；控件归哪个owner管（一棵树只归一个owner）；哪些对象挂过钩子。
lib.proxyOwner = lib.proxyOwner or {}
lib.objOwner = lib.objOwner or setmetatable({}, { __mode = 'k' })
-- 挂过钩子的对象按方法名各记一张弱表（不给每个对象建表）。
lib.hooked = lib.hooked or {}
lib.rootOwner = lib.rootOwner or setmetatable({}, { __mode = 'k' })
-- 排除的子树在rootOwner里记成这张表：不等于任何owner，走树时整棵跳过。
lib.excluded = lib.excluded or {}

lib.Owner = lib.Owner or {}
local Owner = lib.Owner
lib.ownerMeta = lib.ownerMeta or { __index = Owner }

-- 自己在钩子里再调SetFontObject时，钩子又会进来；这时直接放过。
local busy = false

local function Near(a, b)
    if a == b then
        return true
    end
    if type(a) ~= 'number' or type(b) ~= 'number' then
        return false
    end
    return abs(a - b) < 0.002
end

local function Near4(a1, a2, a3, a4, b1, b2, b3, b4)
    return Near(a1, b1) and Near(a2, b2) and Near(a3, b3) and Near(a4, b4)
end

-- 控件从from换到to，控件自己单独设过的（跟from不一样的）颜色、阴影、对齐、行距换完补回去；
-- 跟from一样的不补，那些是从Font对象来的，补了就成了控件自己的值，按钮换状态时不再跟着Font对象变。
local function Swap(region, from, to)
    local r, g, b, a = region:GetTextColor()
    local fr, fg, fb, fa = from:GetTextColor()
    local sr, sg, sb, sa = region:GetShadowColor()
    local fsr, fsg, fsb, fsa = from:GetShadowColor()
    local sx, sy = region:GetShadowOffset()
    local fsx, fsy = from:GetShadowOffset()
    local jh, fjh = region:GetJustifyH(), from:GetJustifyH()
    local jv, fjv = region:GetJustifyV(), from:GetJustifyV()
    local sp, fsp = region:GetSpacing(), from:GetSpacing()
    busy = true
    region:SetFontObject(to)
    busy = false
    if not Near4(r, g, b, a, fr, fg, fb, fa) then
        region:SetTextColor(r, g, b, a)
    end
    if not Near4(sr, sg, sb, sa, fsr, fsg, fsb, fsa) then
        region:SetShadowColor(sr, sg, sb, sa)
    end
    if not (Near(sx, fsx) and Near(sy, fsy)) then
        region:SetShadowOffset(sx, sy)
    end
    if jh ~= fjh then
        region:SetJustifyH(jh)
    end
    if jv ~= fjv then
        region:SetJustifyV(jv)
    end
    if not Near(sp, fsp) then
        region:SetSpacing(sp)
    end
end

-- 副本的字体文件：owner开着用选中的字体，关着跟原对象一样（给GetFont直接拿副本的用法）。字号、描边永远照原对象。
local function PaintProxy(owner, proxy, base)
    local path, size, flags = base:GetFont()
    if not size then
        return
    end
    if owner.active then
        path = owner.path
    end
    proxy:SetFont(path, size, flags or '')
end

-- 原对象base的副本。名字参数（'GameFontNormal'）按全局名找。到了上限返回nil，调用方原样不动。
function Owner:Proxy(base)
    if type(base) == 'string' then
        base = _G[base]
    end
    if type(base) ~= 'table' or type(base.GetFont) ~= 'function' then
        return nil
    end
    if lib.proxyOwner[base] == self then
        return base
    end
    local proxy = self.proxies[base]
    if proxy then
        return proxy
    end
    if self.proxyCount >= MAX_PROXIES then
        return nil
    end
    proxy = NewFont(self.prefix)
    proxy:SetFontObject(base)
    self.proxyCount = self.proxyCount + 1
    self.proxies[base] = proxy
    self.bases[proxy] = base
    lib.proxyOwner[proxy] = self
    PaintProxy(self, proxy, base)
    return proxy
end

-- 直接拿副本自己SetFontObject的用法（单文件插件那种用法）：开着是选中的字体，关着跟原对象一样，切换时自动跟着变。
function Owner:GetFont(base)
    return self:Proxy(base) or (type(base) == 'string' and _G[base]) or base
end

-- 钩子：代码运行中又给控件设了Font对象（提示框加行、菜单项换字体），owner开着就接回副本。
local function OnSetFontObject(region, font)
    if busy then
        return
    end
    local owner = lib.objOwner[region]
    if not owner or not owner.active then
        return
    end
    if type(font) == 'string' then
        font = _G[font]
    end
    if type(font) ~= 'table' or lib.proxyOwner[font] then
        return
    end
    local proxy = owner:Proxy(font)
    if proxy then
        busy = true
        region:SetFontObject(proxy)
        busy = false
    end
end

-- 按钮三种状态的字体：Get、Set方法名成对。
local BUTTON_STATES = {
    { 'GetNormalFontObject', 'SetNormalFontObject' },
    { 'GetHighlightFontObject', 'SetHighlightFontObject' },
    { 'GetDisabledFontObject', 'SetDisabledFontObject' },
}

local function MakeButtonHook(setter)
    return function(button, font)
        if busy then
            return
        end
        local owner = lib.objOwner[button]
        if not owner or not owner.active then
            return
        end
        if type(font) == 'string' then
            font = _G[font]
        end
        if type(font) ~= 'table' or lib.proxyOwner[font] then
            return
        end
        local proxy = owner:Proxy(font)
        if proxy then
            busy = true
            button[setter](button, proxy)
            busy = false
        end
    end
end

local BUTTON_HOOKS = {}
for i, pair in ipairs(BUTTON_STATES) do
    BUTTON_HOOKS[i] = MakeButtonHook(pair[2])
end

local hooksecurefunc = _G.hooksecurefunc

local function Hook(obj, method, fn)
    local hooked = lib.hooked[method]
    if not hooked then
        hooked = setmetatable({}, { __mode = 'k' })
        lib.hooked[method] = hooked
    end
    if not hooked[obj] then
        hooked[obj] = true
        hooksecurefunc(obj, method, fn)
    end
end

-- 一个FontString：现在的Font对象（没有就拍快照）换成副本。已经是自己的副本就只确认登记过。
local function BindText(owner, region)
    local current = region:GetFontObject()
    if current and lib.proxyOwner[current] then
        return
    end
    local base = current or Snapshot(region)
    if not base then
        return
    end
    local proxy = owner:Proxy(base)
    if not proxy then
        return
    end
    lib.objOwner[region] = owner
    owner.bound[region] = true
    Hook(region, 'SetFontObject', OnSetFontObject)
    Swap(region, base, proxy)
    stats.bound = stats.bound + 1
end

local function BindButton(owner, button)
    local any = false
    for i, pair in ipairs(BUTTON_STATES) do
        local current = button[pair[1]](button)
        if current and not lib.proxyOwner[current] then
            local proxy = owner:Proxy(current)
            if proxy then
                busy = true
                button[pair[2]](button, proxy)
                busy = false
                any = true
            end
        end
        Hook(button, pair[2], BUTTON_HOOKS[i])
    end
    lib.objOwner[button] = owner
    owner.bound[button] = true
    if any then
        stats.bound = stats.bound + 1
    end
end

local Walk

local function WalkRegions(owner, ...)
    for i = 1, select('#', ...) do
        local region = select(i, ...)
        if region:GetObjectType() == 'FontString' then
            BindText(owner, region)
        end
    end
end

local function WalkChildren(owner, ...)
    for i = 1, select('#', ...) do
        Walk(owner, (select(i, ...)))
    end
end

-- 走一棵树：框自己（按钮）、它的字串、子框。按钮先换三种状态的对象，它的字串跟着就是副本，走到字串时直接跳过。别的owner的根不进去；战斗中受保护的框不碰，脱战再补。
-- 不建表：区域和子框都走变长参数。
Walk = function(owner, frame)
    local rootOwner = lib.rootOwner[frame]
    if rootOwner and rootOwner ~= owner then
        return
    end
    if frame.IsForbidden and frame:IsForbidden() then
        return
    end
    if frame:IsProtected() and _G.InCombatLockdown() then
        owner:WaitCombat()
        return
    end
    stats.visited = stats.visited + 1
    local kind = frame:GetObjectType()
    if kind == 'Button' or kind == 'CheckButton' then
        BindButton(owner, frame)
    elseif kind == 'EditBox' then
        -- 12.1.7给EditBox换FontObject会栈溢出（SetFontObject里面自己递归），输入框保持游戏字体。
        -- 连它里面的字串（提示字、清除按钮）也不进：不绑定、不挂钩子；别再加回来，加了输入框会崩。
        return
    elseif kind == 'SimpleHTML' then
        -- SimpleHTML:SetFontObject会报“Can't create a font object loop”，富文本整棵保持游戏字体。
        -- 它排版出来的行会不会出现在GetRegions里说不准，一并不进；别再加回来。
        return
    end
    WalkRegions(owner, frame:GetRegions())
    WalkChildren(owner, frame:GetChildren())
end

-- 只在战斗里碰到受保护的框时才建这个事件框，脱战把所有根再走一遍。
function Owner:WaitCombat()
    if self.combatFrame then
        self.combatFrame:RegisterEvent('PLAYER_REGEN_ENABLED')
        return
    end
    local f = _G.CreateFrame('Frame')
    f:RegisterEvent('PLAYER_REGEN_ENABLED')
    f:SetScript('OnEvent', function(frame)
        frame:UnregisterEvent('PLAYER_REGEN_ENABLED')
        if self.active then
            self:ApplyRoots()
        end
    end)
    self.combatFrame = f
end

-- owner：每个插件一个，配置、根、副本各管各的。
-- opts.getConfig() 返回 开没开, 路径；opts.onChanged(owner) 列表失效时调；opts.onFailed(owner, 路径, 原因) 选中的字体用不了时调。
-- 同名再建拿到原来那个（opts换成新的）。
function lib:NewOwner(name, opts)
    if type(name) ~= 'string' or name == '' then
        return nil
    end
    local owner = self.owners[name]
    if owner then
        owner.opts = opts or owner.opts
        return owner
    end
    owner = setmetatable({
        name = name,
        prefix = name:gsub('[^%w]', ''),
        opts = opts or {},
        roots = {},
        rootSet = {},
        onShowRoots = {},
        proxies = {},
        bases = {},
        proxyCount = 0,
        bound = setmetatable({}, { __mode = 'k' }),
        active = false,
    }, self.ownerMeta)
    self.owners[name] = owner
    return owner
end

function lib:GetOwner(name)
    return self.owners[name]
end

function Owner:IsActive()
    return self.active
end

-- 现在用的字体路径；没开或者回退了返回nil。
function Owner:GetPath()
    return self.active and self.path or nil
end

-- onShow的根每次显示都补一遍（内容是显示时才建的那种）；别的根只在开字体时走一遍。
local function RootOnShow(frame)
    local owner = lib.rootOwner[frame]
    if owner and owner.active and owner.onShowRoots[frame] then
        owner:Apply(frame)
    end
end

-- 登记一棵树。开着就马上换；以后每次开字体都会把所有根走一遍。onShow=true时每次显示再补一遍。
function Owner:AddRoot(frame, onShow)
    if type(frame) ~= 'table' or type(frame.GetObjectType) ~= 'function' then
        return false
    end
    if not self.rootSet[frame] then
        self.rootSet[frame] = true
        self.roots[#self.roots + 1] = frame
        lib.rootOwner[frame] = self
    end
    if onShow and not self.onShowRoots[frame] then
        self.onShowRoots[frame] = true
        frame:HookScript('OnShow', RootOnShow)
    end
    if self.active then
        Walk(self, frame)
    end
    return true
end

-- 借来摆在自己框里的别家控件（比如暴雪的输入框、勾选行）：整棵不换字体，还回去时还是原样。
-- 要在开字体之前登记；登记前已经换过的不会自己还原。
function Owner:Exclude(frame)
    if type(frame) == 'table' and type(frame.GetObjectType) == 'function' and not lib.rootOwner[frame] then
        lib.rootOwner[frame] = lib.excluded
    end
end

-- 新建出来的控件（列表新造的行、刚建好的页面）：开着就换，没开什么都不做。
function Owner:Apply(frame)
    if self.active and frame then
        Walk(self, frame)
    end
end

function Owner:ApplyRoots()
    for i = 1, #self.roots do
        Walk(self, self.roots[i])
    end
end

-- 换回原字体：登记过的控件逐个还回去（不走树），副本回到原对象的字体。
function Owner:Restore()
    for obj in pairs(self.bound) do
        local kind = obj:GetObjectType()
        if kind == 'Button' or kind == 'CheckButton' then
            for _, pair in ipairs(BUTTON_STATES) do
                local current = obj[pair[1]](obj)
                local base = current and lib.proxyOwner[current] == self and self.bases[current]
                if base then
                    busy = true
                    obj[pair[2]](obj, base)
                    busy = false
                end
            end
        else
            local current = obj:GetFontObject()
            local base = current and lib.proxyOwner[current] == self and self.bases[current]
            if base then
                Swap(obj, current, base)
            end
        end
        self.bound[obj] = nil
    end
end

local function PaintAll(owner)
    for proxy, base in pairs(owner.bases) do
        PaintProxy(owner, proxy, base)
    end
end

-- 开着时每个副本读回的都得是选中的路径（原对象没字号的副本不算，它没换）。
local function Verify(owner)
    for proxy, base in pairs(owner.bases) do
        if select(2, base:GetFont()) then
            local _, got = Normalize((proxy:GetFont()))
            if got ~= owner.key then
                return false
            end
        end
    end
    return true
end

local function Fail(owner, path, why)
    local cb = owner.opts.onFailed
    if cb then
        cb(owner, path, why)
    end
end

-- 按配置重新算：开没开、用哪个字体。跟现在一样什么都不做；换字体只改副本；开、关才走树/还原。
-- 选中的字体用不了：退回游戏字体，配置不动（玩家的选择留着），调onFailed（要不要提示、提示几次由插件定）。
-- 返回现在开没开、用的路径。
function Owner:Update()
    local getConfig = self.opts.getConfig
    local enabled, path
    if getConfig then
        enabled, path = getConfig()
    end
    local want, wantKey
    if enabled and type(path) == 'string' and path ~= '' then
        local ok, raw, why = lib:Validate(path)
        if ok then
            want = raw
            wantKey = select(2, Normalize(raw))
        else
            Fail(self, path, why)
        end
    end
    if want == nil then
        if self.active then
            self.active, self.path, self.key = false, nil, nil
            stats.switches = stats.switches + 1
            self:Restore()
            PaintAll(self)
        end
        return false, nil
    end
    if self.active and self.key == wantKey then
        return true, self.path
    end
    local wasActive = self.active
    self.active, self.path, self.key = true, want, wantKey
    stats.switches = stats.switches + 1
    PaintAll(self)
    if not wasActive then
        self:ApplyRoots()
    end
    if not Verify(self) then
        -- 校验过了、副本却读不回这个路径：当用不了处理，整套退回。
        self.active, self.path, self.key = false, nil, nil
        self:Restore()
        PaintAll(self)
        lib.checked[wantKey] = false
        Fail(self, path, 'unreadable')
        return false, nil
    end
    return true, self.path
end
