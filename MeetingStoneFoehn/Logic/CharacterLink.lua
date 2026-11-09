BuildEnv(...)

CharacterLink = {}

local ARMORY_URL = 'https://wow.blizzard.cn/character/#/%s/%s'
local WCL_HOST = {
    CN = 'https://cn.warcraftlogs.com',
    US = 'https://www.warcraftlogs.com',
    EU = 'https://www.warcraftlogs.com',
    KR = 'https://www.warcraftlogs.com',
    TW = 'https://www.warcraftlogs.com',
}


local function RealmKey(realm)
    return (realm:gsub('·', ''))
end

local function Encode(text)
    return (text:gsub('[^A-Za-z0-9%-%._~]', function(c)
        return format('%%%02X', c:byte())
    end))
end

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

local function LinkItem(text, url, reason)
    return {
        text = text,
        func = function()
            UI:CallUrlDialog(url, UI.COPY_URL_TEXT)
        end,
        disabled = not url,
        tooltipTitle = reason and text,
        tooltipText = reason,
        tooltipOnButton = true,
        tooltipWhileDisabled = true,
    }
end

function CharacterLink.AppendMenuItems(menu, fullName, armoryText, wclText)
    if Profile:GetGlobalOption('enableArmoryLink') then
        tinsert(menu, LinkItem(armoryText, CharacterLink.ArmoryUrl(fullName)))
    end
    tinsert(menu, LinkItem(wclText, CharacterLink.WclUrl(fullName)))
end
