-- 英雄榜、WCL、Raider.IO链接：浏览页队长右键和管理页申请人右键用（BrowseFilter.lua、ApplicantPanel.lua），扩展接口也转给扩展插件用（Extension.lua）。
-- 插件不能直接写剪贴板（CopyToClipboard是受保护的），统一弹UI:CallUrlDialog，文本已选中，玩家自己Ctrl+C。
-- 英雄榜和Raider.IO只支持国服（都要英文slug，表在RealmSlugs.lua）；WCL按当前地区拼域名和路径，不查slug。
BuildEnv(...)

CharacterLink = {}

local ARMORY_URL = 'https://wow.blizzard.cn/character/#/%s/%s'
local RAIDERIO_URL = 'https://raiderio.com/cn/characters/%s/%s/%s'
local WCL_HOST = {
    CN = 'https://cn.warcraftlogs.com',
    US = 'https://www.warcraftlogs.com',
    EU = 'https://www.warcraftlogs.com',
    KR = 'https://www.warcraftlogs.com',
    TW = 'https://www.warcraftlogs.com',
}

-- 下面的字符类都写成明确的ASCII：%w、%s跟着C库的locale走，换个locale会把中文UTF-8里的字节（比如0xA0）也算进去，把字拆坏。

-- 查slug表用的键：去掉空格和间隔号，做表时用的是同一条规则。
-- 游戏里“名字-服务器”的服务器部分是去过空格的，表里的名字是带空格、带“·”的原名，两边都按这条收一下才对得上。
local function RealmKey(realm)
    return (realm:gsub('·', ''))
end

-- 网址里的路径段：字母数字和-._~原样，其余（中文、#、/……）逐字节转成%XX。
local function Encode(text)
    return (text:gsub('[^A-Za-z0-9%-%._~]', function(c)
        return format('%%%02X', c:byte())
    end))
end

-- 拆“名字-服务器”。角色名里不会有“-”，所以第一个“-”后面整段都是服务器，服务器名自己带“-”也不会被截断；
-- 别用strsplit('-')，它只取第二段。不带后缀的是本服的人，按本服补。拿不到（nil、secret、空串）返回nil，调用方别硬拼。
function CharacterLink.Split(fullName)
    if issecretvalue(fullName) or type(fullName) ~= 'string' or fullName == '' then
        return
    end
    local name, realm = fullName:match('^([^-]+)%-(.+)$')
    if not name then
        name = fullName
        realm = GetNormalizedRealmName() or GetRealmName()
    end
    if issecretvalue(realm) or type(realm) ~= 'string' then
        return
    end
    realm = realm:gsub(' ', '')
    if realm == '' then
        return
    end
    return name, realm
end

-- 返回网址；拼不出来时第一个返回nil，第二个是给tooltip的原因。
-- WCL按当前地区拼：国服用cn域名，其他地区用www + 地区路径；拿不到地区也照样拼，默认US，不因为非国服禁用。
function CharacterLink.WclUrl(fullName)
    local region = GetCurrentRegionName()
    if issecretvalue(region) or type(region) ~= 'string' or region == '' then
        region = 'US'
    end
    local name, realm = CharacterLink.Split(fullName)
    if not name then
        return nil, L['拿不到角色名字，无法生成链接']
    end
    local host = WCL_HOST[region] or WCL_HOST.US
    -- 地区段跟WCL站内链接一样用小写；域名映射仍按大写地区查。
    return format('%s/character/%s/%s/%s', host, region:lower(), Encode(realm), Encode(name))
end

function CharacterLink.ArmoryUrl(fullName)
    if GetCurrentRegionName() ~= 'CN' then
        return nil, L['只支持国服角色']
    end
    local name, realm = CharacterLink.Split(fullName)
    if not name then
        return nil, L['拿不到角色名字，无法生成链接']
    end
    local slug = CN_REALM_SLUGS[RealmKey(realm)]
    if not slug then
        return nil, L['未知服务器，无法生成英雄榜链接']
    end
    return format(ARMORY_URL, slug, Encode(name))
end

-- Raider.IO 角色页：站点语言中文，地区段跟客户端地区，服务器用英雄榜那张slug表，只支持国服。
function CharacterLink.RaiderIOUrl(fullName)
    local region = GetCurrentRegionName()
    if region ~= 'CN' then
        return nil, L['只支持国服角色']
    end
    local name, realm = CharacterLink.Split(fullName)
    if not name then
        return nil, L['拿不到角色名字，无法生成链接']
    end
    local slug = CN_REALM_SLUGS[RealmKey(realm)]
    if not slug then
        return nil, L['未知服务器，无法生成Raider.IO链接']
    end
    return format(RAIDERIO_URL, region:lower(), slug, Encode(name))
end

local function LinkItem(text, url, reason)
    return {
        text = text,
        func = function()
            UI:CallUrlDialog(url, L['请按<|cff00ff00Ctrl+C|r>复制网址到浏览器打开'])
        end,
        disabled = not url,
        tooltipTitle = reason and text,
        tooltipText = reason,
        tooltipOnButton = true,
        tooltipWhileDisabled = true,
    }
end

-- 往右键菜单末尾追加：英雄榜（设置里关了就不加）、WCL（始终加）。拼不出网址的项照样列出来，禁用并在tooltip里说原因。
-- 网址在开菜单时就拼好：菜单开着时名字不会变，点的时候不用再判一遍。
function CharacterLink.AppendMenuItems(menu, fullName, armoryText, wclText)
    if Profile:GetGlobalOption('enableArmoryLink') then
        tinsert(menu, LinkItem(armoryText, CharacterLink.ArmoryUrl(fullName)))
    end
    tinsert(menu, LinkItem(wclText, CharacterLink.WclUrl(fullName)))
end
