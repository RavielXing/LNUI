BuildEnv(...)

-- 给依赖本插件的扩展插件用的门面：Addon.Extension。扩展插件拿法：
-- 只有这张表是对外契约，扩展插件不碰MainPanel、SettingPanel、Profile这些内部对象。
-- apiVersion是整数。开发期接口未定版，统一保持1；正式发版冻结后，新增方法才加1，已有方法不删、不改语义。
-- 开发期新增的方法和消息也属于1，扩展插件用方法存在性/消息注册结果判断，别拿apiVersion当能力清单。
-- 校验不过的一律返回false和原因（英文短语，给扩展插件打日志用），不error。
-- 例外：角色链接（GetArmoryUrl、GetWclUrl）拼不出来返回nil和给玩家看的原因（已本地化），扩展插件直接拿去显示。
-- 本文件加载时只建表：不建框、不注册事件、不建计时器。没装扩展插件时，本插件的页签、设置、存档都跟没有这个文件一样。
-- 扩展插件可以用的FoehnUI（LibStub('FoehnUI-1.0')）：CheckBox、Dropdown、Tooltip、PressButton（UI:CreatePressButton）、
-- UI:CallMessageDialog、UI:CallInputDialog(文字, 回调, 键, 默认值, 最大长度)、UI:ToggleMenu、UI:IsSizing、UI:DeferUntilSized。用之前先查UI.classes[类名]，没有就退回暴雪模板。
-- 名单外的类本插件改动时不保兼容。

local API_VERSION = 1
-- 页签总数上限（含本插件自己的5个），再多窗口最小宽度放不下。
local MAX_PAGES = 8
-- 外部页签不给留白时用这几个值，不取登记那一刻窗口的值（那是上一个页签的，跟着它走会忽高忽低）。
local PAGE_PADDING, PAGE_TOP, PAGE_BOTTOM = 10, 60, 26
-- 设置项的路径用“.”拼成一个键，键里不能有点和空格。
local KEY_PATTERN = '^[%w_]+$'
-- 设置页渲染器只会画这几种；别的类型画不出来，登记时就挡掉。
-- select（下拉框）是后加的：values给{值=显示的字}，sorting给值的顺序；inline=true时挂在同一组前一个开关那一行的右边。
-- 扩展插件用Extension.SupportsSettingType('select')判断本体画不画得出来，老本体没有这个方法就别往设置里放select。
local LEAF_TYPES = { toggle = true, execute = true, range = true, select = true }
-- 扩展插件能收的本插件消息。回调收到(消息名, ...)，参数跟本插件内部一样。
local MESSAGES = {
    MEETINGSTONE_PARTY_KEYSTONE_UPDATED = true,
    MEETINGSTONE_PARTY_KEYSTONE_ROSTER = true,
    MEETINGSTONE_PARTY_KEYSTONE_OPTION = true,
    MEETINGSTONE_UI_SCALE_CHANGED = true,
    -- 现从客户端认出了新的大秘境传送法术（GetTeleportSpells原来没给的本现在有了）。没有参数。
    MEETINGSTONE_TELEPORTS_UPDATED = true,
    -- 本插件“使用其他字体”换了：参数是 在不在用（布尔）、路径（没在用是nil）。
    MEETINGSTONE_FONT_CHANGED = true,
}

local type, pairs = type, pairs
-- 扩展消息的分发器登记在这个私有对象上（见RegisterMessage）。
local messageHub

local Extension = { apiVersion = API_VERSION }
Addon.Extension = Extension

local pageIds = {}
local settingIds = {}

local function IsFrame(frame)
    return type(frame) == 'table' and type(frame.IsObjectType) == 'function' and frame:IsObjectType('Frame')
end

local function IsKey(value)
    return type(value) == 'string' and value:match(KEY_PATTERN) ~= nil
end

local function IsTitle(value)
    return type(value) == 'string' and value ~= ''
end

-- 存档、页签、设置都要等本插件就绪（OnEnable）后才能动。fn没有参数。
function Extension.OnReady(fn)
    if type(fn) ~= 'function' then
        return false, 'callback is not a function'
    end
    Addon:OnReady(fn)
    return true
end

-- 主窗页签：追加到最后。frame要是普通框（不是受保护框，不含安全子框）：主窗在战斗中也要能关、能切页签，
-- 里面挂了安全按钮的话，战斗中关窗、切页签都会被拦。
-- opts可省：{ padding = 内边距, topHeight = 上留白, bottomHeight = 下留白, footer = 页脚文字 }。
function Extension.RegisterPage(id, title, frame, opts)
    if not IsKey(id) then
        return false, 'bad id'
    end
    if pageIds[id] then
        return false, 'duplicate id'
    end
    if not IsTitle(title) then
        return false, 'bad title'
    end
    if not IsFrame(frame) then
        return false, 'not a frame'
    end
    if frame:IsProtected() then
        return false, 'protected frame'
    end
    if opts ~= nil and type(opts) ~= 'table' then
        return false, 'bad opts'
    end
    local panel = MainPanel
    if not panel or not panel.pages or not panel.RegisterPanel then
        return false, 'not ready'
    end
    local pages = panel.pages
    if #pages >= MAX_PAGES then
        return false, 'too many pages'
    end
    for i = 1, #pages do
        if pages[i].name == title or pages[i].panel == frame then
            return false, 'duplicate page'
        end
    end
    opts = opts or {}
    local padding, top, bottom, footer = opts.padding, opts.topHeight, opts.bottomHeight, opts.footer
    if (padding ~= nil and type(padding) ~= 'number') or (top ~= nil and type(top) ~= 'number')
        or (bottom ~= nil and type(bottom) ~= 'number')
        or (footer ~= nil and type(footer) ~= 'string') then
        return false, 'bad opts'
    end
    panel:RegisterPanel(title, frame, {
        padding = padding or PAGE_PADDING,
        topHeight = top or PAGE_TOP,
        bottomHeight = bottom or PAGE_BOTTOM,
        footer = footer,
    })
    pageIds[id] = true
    return true
end

-- 设置组逐层查：每层的键能拼路径，叶子只能是设置页画得出来的四种（LEAF_TYPES）。
local function CheckArgs(args)
    if type(args) ~= 'table' then
        return false, 'group without args'
    end
    for key, child in pairs(args) do
        if not IsKey(key) then
            return false, 'bad key: ' .. tostring(key)
        end
        if type(child) ~= 'table' then
            return false, 'bad option: ' .. key
        end
        local kind = child.type
        if kind == 'group' then
            local ok, why = CheckArgs(child.args)
            if not ok then
                return false, why
            end
        elseif LEAF_TYPES[kind] then
            if kind == 'execute' and type(child.func) ~= 'function' then
                return false, 'execute without func: ' .. key
            end
            if kind == 'range' and (type(child.min) ~= 'number' or type(child.max) ~= 'number') then
                return false, 'range without min/max: ' .. key
            end
            if kind == 'select' and type(child.values) ~= 'table' and type(child.values) ~= 'function' then
                return false, 'select without values: ' .. key
            end
        else
            return false, 'unsupported type: ' .. tostring(kind)
        end
    end
    return true
end

-- 设置组里能放的叶子类型（toggle、execute、range、select）。
function Extension.SupportsSettingType(kind)
    return LEAF_TYPES[kind] == true
end

-- 设置页左边加一个分类，排在本插件六个分类后面。group是AceConfig式的选项表（只认toggle、execute、range、select和group）。
-- 根上必须自带get、set：设置页的读写沿路径往上找，根上没有就会找到本插件的顶层读写，把值写进本插件的存档。
-- get(path)、set(path, value)收到的path是整条路径数组，path[1]是'ext_'..id，最后一个是叶子自己的键。
function Extension.RegisterSettings(id, title, group)
    if not IsKey(id) then
        return false, 'bad id'
    end
    if settingIds[id] then
        return false, 'duplicate id'
    end
    if not IsTitle(title) then
        return false, 'bad title'
    end
    if type(group) ~= 'table' or group.type ~= 'group' then
        return false, 'not a group'
    end
    if type(group.get) ~= 'function' or type(group.set) ~= 'function' then
        return false, 'group needs get and set'
    end
    local ok, why = CheckArgs(group.args)
    if not ok then
        return false, why
    end
    local settings = SettingPanel
    if not settings or not settings.nativeNav or not settings.AddExternalCategory then
        return false, 'not ready'
    end
    settings:AddExternalCategory(id, title, group)
    settingIds[id] = true
    return true
end

-- 队伍钥石只读：本插件那份缓存的三个读法。用冒号调（keystone:Get(全名)）。
-- Get返回mapID, level, source；level为0是没有钥石，什么都不返回是未知。不把缓存表本身交出去。
local keystone = {}

function keystone:IsFeatureOn()
    return PartyKeystone:IsFeatureOn()
end

-- 每次返回新表：{ { unit=, fullName=, name= }, ... }，自己排第一。
function keystone:GetRoster()
    return PartyKeystone:GetRoster()
end

function keystone:Get(fullName)
    local key = PartyKeystone:Get(fullName)
    if key then
        return key.mapID, key.level, key.source
    end
end

function Extension.GetPartyKeystone()
    return keystone
end

-- 本赛季团本和首领（开发期后加，apiVersion仍是1，扩展插件按方法在不在判断）：{ { name =, mapID = 副本地图编号, bosses = { { id = dungeonEncounterID, name = }... } }... }，
-- 顺序跟浏览页团本面板一样，只有一个首领的团本也在。每次返回新表，改它不影响本插件。
-- 第二个返回值是名单全不全：名单或首领还没读到时返回的表不全（可能是空的），是false，过几秒再要。
function Extension.GetSeasonRaids()
    local source, complete = GetSeasonRaidLockList()
    local list = {}
    for i, raid in ipairs(source) do
        local bosses = {}
        for j, boss in ipairs(raid.bosses) do
            bosses[j] = { id = boss.id, name = boss.name }
        end
        list[i] = { name = raid.name, mapID = raid.mapID, bosses = bosses }
    end
    return list, complete == true
end

-- 大秘境传送法术（开发期后加，按方法在不在判断）：mapID是挑战模式地图ID，返回法术ID数组（同一个本可能有几个，取第一个学会的），
-- 没有返回nil。返回的是本插件自己的表，只读。法术说明还没到时先返回nil，认出来了发MEETINGSTONE_TELEPORTS_UPDATED。
function Extension.GetTeleportSpells(mapID)
    return GetTeleportSpells(mapID)
end

-- 角色链接（开发期后加，按方法在不在判断）：英雄榜、WCL、Raider.IO网址，拼法跟浏览页/管理页右键菜单同一份（Logic/CharacterLink.lua）。
-- fullName是“名字-服务器”，不带服务器按本服算。返回网址；拼不出来时返回nil和给玩家看的原因（已本地化的一句话）。
-- 英雄榜和Raider.IO只支持国服，非国服、查不到服务器都返回nil；WCL按当前地区拼。只读：不弹窗、不写剪贴板。
function Extension.GetArmoryUrl(fullName)
    return CharacterLink.ArmoryUrl(fullName)
end

function Extension.GetWclUrl(fullName)
    return CharacterLink.WclUrl(fullName)
end

function Extension.GetRaiderIOUrl(fullName)
    return CharacterLink.RaiderIOUrl(fullName)
end

-- 本体“右键菜单显示英雄榜链接”开关（开发期后加，按方法在不在判断）：没设置过按开，跟Profile的默认值一致。
function Extension.GetArmoryLinkEnabled()
    return Profile:GetGlobalOption('enableArmoryLink') ~= false
end

-- 本体主窗当前的界面缩放（独立窗口照这个设SetScale）。
function Extension.GetUIScale()
    return MainPanel and MainPanel:GetScale() or 1
end

-- 字体（开发期后加，按方法在不在判断）：扩展插件不另做字体设置，界面跟着本插件“使用其他字体”走。
-- GetFont：现在真在用的字体，返回true和路径；没开、跟随游戏、字体用不了退回时返回false和nil。
-- AddFontRoot：扩展插件自己挂在UIParent下的窗登记进来（主窗页签里的不用登记），以后开关、换字体都跟着变。
--   onShow为true时每次显示再补一遍（窗里的行是显示时才建的）。不是框返回false和原因。
-- ApplyFont：已登记的树里后建的控件（重画时新造的行），建好后调一下；没开字体时什么都不做。
-- 变了发MEETINGSTONE_FONT_CHANGED（RegisterMessage收）。
function Extension.GetFont()
    return Fonts:GetCurrent()
end

function Extension.AddFontRoot(frame, onShow)
    if not IsFrame(frame) then
        return false, 'not a frame'
    end
    Fonts:AddRoot(frame, onShow and true or false)
    return true
end

function Extension.ApplyFont(frame)
    if not IsFrame(frame) then
        return false, 'not a frame'
    end
    Fonts:Apply(frame)
    return true
end

-- 弹本插件的“复制网址”对话框（网址已选中，玩家自己Ctrl+C）。插件写不了剪贴板，链接一律走这里。
-- url要是http(s)开头的字串，不然返回false和原因。
function Extension.ShowUrl(url)
    if issecretvalue(url) or type(url) ~= 'string' or not url:match('^https?://') then
        return false, 'bad url'
    end
    UI:CallUrlDialog(url, L['请按<|cff00ff00Ctrl+C|r>复制网址到浏览器打开'])
    return true
end

-- 收本插件的消息。owner用扩展插件自己的id字符串（同一个owner对同一条消息再登记会顶掉上一次），
-- 不收表：传本插件的对象进来会顶掉本插件自己的登记。
-- AceEvent的RegisterMessage是对象方法，第一个参数必须是Addon自己；这里每个消息挂一个分发器，
-- 再按owner记回调，不能把owner当成Addon传进去。
local messageOwners = {}
local function DispatchMessage(message, ...)
    local owners = messageOwners[message]
    if not owners then
        return
    end
    for _, callback in pairs(owners) do
        callback(message, ...)
    end
end

function Extension.RegisterMessage(owner, message, fn)
    if not IsKey(owner) then
        return false, 'owner must be an id string'
    end
    if not MESSAGES[message] then
        return false, 'message not allowed'
    end
    if type(fn) ~= 'function' then
        return false, 'callback is not a function'
    end
    local owners = messageOwners[message]
    if not owners then
        owners = {}
        messageOwners[message] = owners
        -- 登记在自己的私有对象上：AceEvent同一个对象同一条消息只留一个回调，登记在Addon上会跟本体别处
        -- （说明模板窗的Addon:RegisterMessage('MEETINGSTONE_UI_SCALE_CHANGED')）互相顶掉，后开的窗赢。
        if not messageHub then
            messageHub = {}
            LibStub('AceEvent-3.0'):Embed(messageHub)
        end
        messageHub:RegisterMessage(message, DispatchMessage)
    end
    owners[owner] = fn
    return true
end
