BuildEnv(...)

-- 公共接口层：活动数据缓存、名字和队伍、活动编号判定、玩家数据、备注解析、ColorMixin和分数颜色。
-- 成员列自绘在Widget/MemberRoles.lua，赛季大秘境和好友缓存在Logic/SeasonDungeons.lua、Logic/FriendCache.lua。

local AceSerializer = LibStub('AceSerializer-3.0')

--------------------------------------------------------------------------------
-- 活动数据缓存
--------------------------------------------------------------------------------
-- 带缓存地取C_LFGList.GetActivityInfoTable：活动定义会话内不变，这个接口却每次新建一张表，
-- 列表每行、创建面板每次按键都在调。调用方别改返回表。
-- 只缓存拿到的结果，别存失败占位：活动数据还没就绪时会把整批id永久钉成无效，成员列等调用方从此拿不到定义。
local wipe = wipe
local activityInfoCache = {}
local activityInfoFrame = nil

local function WipeActivityInfoCache()
    wipe(activityInfoCache)
end

local function EnsureActivityInfoInvalidator()
    if not activityInfoFrame then
        activityInfoFrame = CreateFrame('Frame')
        activityInfoFrame:RegisterEvent('LFG_LIST_AVAILABILITY_UPDATE')
        activityInfoFrame:SetScript('OnEvent', WipeActivityInfoCache)
    end
end

function GetActivityInfo(activityId)
    if not activityId then return end
    local info = activityInfoCache[activityId]
    if info then
        return info
    end
    info = C_LFGList.GetActivityInfoTable(activityId)
    if info then
        activityInfoCache[activityId] = info
        EnsureActivityInfoInvalidator()
    end
    return info
end

--------------------------------------------------------------------------------
-- 名字和队伍
--------------------------------------------------------------------------------
function IsGroupLeader()
    return not IsInGroup(LE_PARTY_CATEGORY_HOME) or UnitIsGroupLeader('player', LE_PARTY_CATEGORY_HOME)
end

-- 服务器名统一用GetNormalizedRealmName（去掉空格），跟NormalizePlayerName、Activity:RefreshFriendFlag一致，
-- 不一致的话同一个人的键对不上。拿不到这个接口时退回GetRealmName。
function GetFullName(name, realm)
    -- 受限场景里服务器名可能是secret，拿它比较会报错；拼出来的键也不能用，直接当读不到。
    if issecretvalue(name) or issecretvalue(realm) or not name then
        return
    end
    if not realm or realm == '' then
        name, realm = strsplit('-', name)
        realm = realm or GetNormalizedRealmName() or GetRealmName()
    end
    return format('%s-%s', name, realm)
end

function UnitFullName(unit)
    return GetFullName(UnitName(unit))
end

-- 好友名统一成"名字-服务器"，服务器名去掉空格，不带服务器的按本服补齐。存和查都必须走这里：
-- 跨服好友和公会成员存的时候带服务器，查时截掉就永远查不到；存时截掉又会把别的服同名的人当成好友。
-- 好友缓存、Activity:RefreshFriendFlag、BlockMeta都调它，别另抄一份。
function NormalizePlayerName(name)
    if type(name) ~= 'string' or name == '' then
        return nil
    end
    local base, realm = name:match('^([^-]+)%-(.+)$')
    if not base then
        base = name
        realm = GetNormalizedRealmName()
    end
    if not realm or realm == '' then
        return base
    end
    return base .. '-' .. realm:gsub('%s+', '')
end

function IsActivityManager()
    return UnitIsGroupLeader('player', LE_PARTY_CATEGORY_HOME) or (IsInRaid(LE_PARTY_CATEGORY_HOME) and UnitIsGroupAssistant('player', LE_PARTY_CATEGORY_HOME))   
end

-- 能不能处理申请人（邀请、拒绝、改职责）：单人挂牌的自己、队长、团队助理。管理页解不解锁、行上给不给按钮都按这一个判。
function CanManageApplicants()
    return IsGroupLeader() or IsActivityManager()
end

local RAID_UNITS = {}
do
    for i = 1, 40 do
        tinsert(RAID_UNITS, 'raid' .. i)
    end
end

local PARTY_UNITS = {}
do
    for i = 1, 4 do
        tinsert(PARTY_UNITS, 'party' .. i)
    end
    tinsert(PARTY_UNITS, 'player')
end

function IterateGroupUnits()
    if not IsInGroup(LE_PARTY_CATEGORY_HOME) then
        return nop
    elseif IsInRaid(LE_PARTY_CATEGORY_HOME) then
        return ipairs(RAID_UNITS)
    else
        return ipairs(PARTY_UNITS)
    end
end

--------------------------------------------------------------------------------
-- 活动编号和类型判定
--------------------------------------------------------------------------------
-- 编码是“分类-group-活动-自建号”，存档（最近玩友、最近搜索/创建）拿它当键。自建活动删了以后
-- 调用方都传nil，第四段恒为0；格式别改，改了老存档的键就对不上。
function GetActivityCode(activityId, customId, categoryId, groupId)
    if activityId and (not categoryId or not groupId) then
        local activityInfo = GetActivityInfo(activityId);
        if activityInfo then
            categoryId = activityInfo.categoryID or 0;
            groupId = activityInfo.groupFinderActivityGroupID or 0;
        end
    end
    return format('%d-%d-%d-%d', categoryId or 0, groupId or 0, activityId or 0, customId or 0)
end

function IsUseHonorLevel(activityId)
    if activityId then
        local activityInfo = GetActivityInfo(activityId);
        return activityId and activityInfo and activityInfo.useHonorLevel;
    end
end

function IsMythicPlusActivity(activityId)
    if activityId then
        local activityInfo = GetActivityInfo(activityId);
        return activityId and activityInfo and activityInfo.isMythicPlusActivity;
    end
end

function IsRatedPvpActivity(activityId)
    if activityId then
        local activityInfo = GetActivityInfo(activityId);
        return activityId and activityInfo and activityInfo.isRatedPvpActivity;
    end
end

-- customId只有RecentManager会传（从老存档的活动编码里拆出来的），见Custom.lua的ACTIVITY_CUSTOM_NAMES。
function GetActivityName(activityId, customId)
    return customId and ACTIVITY_CUSTOM_NAMES[customId] or ACTIVITY_NAME_CACHE[activityId]
end

--------------------------------------------------------------------------------
-- 玩家数据：装等、PvP分数、团队进度
--------------------------------------------------------------------------------
-- 平均装等取GetAverageItemLevel的第一个返回值，暴雪LFGList.lua算“我的装等”也是这个（12.1.5里没有C_PlayerInfo.GetAverageItemLevel）。
function GetPlayerItemLevel(isPvP)
    local avg = GetAverageItemLevel()
    return floor(avg or 0)
end

local PVP_INDEXS = {[6] = 1, [7] = 1, [8] = 1, [19] = 2}

-- 自己某一档的个人PvP评分（bracketId：1是2v2，2是3v3，4是评级战场）。GetPersonalRatedInfo只在这里调：
-- 兼容12.0/12.1：GetPersonalRatedInfo没了、某个bracket返回nil或secret，都按0算，别让max、SetMinMaxValues收到nil。
function GetPlayerBracketPvPRating(bracketId)
    if GetPersonalRatedInfo then
        local rating = select(1, GetPersonalRatedInfo(bracketId))
        if type(rating) == 'number' and not issecretvalue(rating) then
            return rating
        end
    end
    return 0
end

function IsUsePvPRating(activityId)
    return PVP_INDEXS[activityId]
end

function GetPlayerPvPRating(activityId)
    local ratingType = PVP_INDEXS[activityId]
    if not ratingType then
        return
    end

    if ratingType == 2 then
        return (GetPlayerBracketPvPRating(4))
    else
        return max(GetPlayerBracketPvPRating(1), GetPlayerBracketPvPRating(2), GetPlayerBracketPvPRating(3))
    end
end

function GetProgressionTex(value, bossIndex)
    local killed = bit.band(value, bit.lshift(1, bossIndex - 1)) > 0

    return killed and [[|TINTERFACE\FriendsFrame\StatusIcon-Online:16|t]] or
        [[|TINTERFACE\FriendsFrame\StatusIcon-Offline:16|t]]
end

--------------------------------------------------------------------------------
-- 备注解析和文本
--------------------------------------------------------------------------------

-- 申请者备注每次刷新列表都要解一遍，同一段文字解一次就够。有上限，见Data.lua的NewBoundedCache。
local descriptionCache = NewBoundedCache(400)

function DecodeDescriptionData(description)
    if issecretvalue(description) or not description or description == '' then
        return
    end

    local cacheable = type(description) == 'string'
    if cacheable then
        local cached = descriptionCache[description]
        if cached then
            return unpack(cached, 1, cached.n)
        end
    end

    local summary, data = description:match('^(.*)%((.+)%)$')
    local result
    if data then
        local decoded = {AceSerializer:Deserialize(data)}
        -- 反序列化真成功了（第一个返回值是true）才当编码过的备注拆，
        -- 不然备注里本来就带英文括号的（"坦克 可指挥(有经验)"、整条"(语音)"）会被吞掉括号那段。
        if decoded[1] == true then
            result = {summary, unpack(decoded, 1, #decoded)}
        else
            result = {description}
        end
    else
        result = {description}
    end
    result.n = #result

    if cacheable then
        descriptionCache[description] = result
    end

    return unpack(result, 1, result.n)
end

function GetClassColoredText(class, text)
    if not class or not text then
        return text
    end
    local color = RAID_CLASS_COLORS[class]
    if color then
        return format('|c%s%s|r', color.colorStr, text)
    end
    return text
end

--------------------------------------------------------------------------------
-- 杂项
--------------------------------------------------------------------------------
function ListToMap(list)
    local map = {}
    do
        for i, v in pairs(list) do
            map[v] = true
        end
    end
    return map
end

GetAutoCompleteItem = setmetatable({}, {
    __index = function(t, activityId)

        local activityInfo = GetActivityInfo(activityId);
        -- 活动被暴雪下架后拿不到定义表，不判空的话下面连读十几个字段会报错。
        if not activityInfo then
            return
        end
        local name = activityInfo.fullName;
        local category = activityInfo.categoryID;
        local group = activityInfo.groupFinderActivityGroupID;

        t[activityId] = {
            name = name,
            order = 0xffff - (ACTIVITY_ORDER.A[activityId] or ACTIVITY_ORDER.G[group] or 0),
            activityId = activityId,
            code = GetActivityCode(activityId, nil, category, group),
        }
        return t[activityId]
    end,
    __call = function(t, activityId)
        return t[activityId]
    end,
})

--------------------------------------------------------------------------------
-- ColorMixin
--------------------------------------------------------------------------------
-- 别删：C_ChallengeMode.GetDungeonScoreRarityColor内部按名字找ColorMixin，插件跑在自己的命名空间里，
-- 没有这个键就报"unable to find mixin or metatable (ColorMixin)"。
-- 暴雪的Color.lua在Blizzard_SharedXMLBase里，比所有插件都先加载，_G.ColorMixin一定在。
ColorMixin = _G.ColorMixin

--------------------------------------------------------------------------------
-- 分数颜色和职责图标坐标
--------------------------------------------------------------------------------
-- 暴雪这几个分数换颜色的接口标了SecretArguments = "AllowedWhenUntainted"：插件（受污染的调用）传secret分数会直接报错。
-- 所以分数是secret或不是数字时不调暴雪，直接用白色；调用方都先洗过分数，这里只是兜底。
local function ScoreColor(getter, score)
    if issecretvalue(score) or type(score) ~= 'number' then
        return HIGHLIGHT_FONT_COLOR
    end
    return getter(score) or HIGHLIGHT_FONT_COLOR
end

function GetDungeonScoreRarityColor(score)
    return ScoreColor(C_ChallengeMode.GetDungeonScoreRarityColor, score)
end

-- 分数换颜色码（"ffRRGGBB"）。只存字符串不存颜色对象：一个会话能见到几百上千个分数，
-- 颜色对象每个约1.8KB，字符串三十来字节。
-- 受限场景里分数可能是secret，不能当表键也不能比较，也不能传给暴雪（见ScoreColor），不缓存、直接白色。
local function MemoScoreHex(cache, getter, score)
    if issecretvalue(score) or type(score) ~= 'number' then
        return ScoreColor(getter, score):GenerateHexColor()
    end
    local hex = cache[score]
    if not hex then
        hex = ScoreColor(getter, score):GenerateHexColor()
        cache[score] = hex
    end
    return hex
end

local dungeonScoreHex, overallScoreHex = {}, {}
function GetDungeonScoreRarityHex(score)
    return MemoScoreHex(dungeonScoreHex, C_ChallengeMode.GetDungeonScoreRarityColor, score)
end

-- 按分数缓存三个颜色分量：分数列每个可见行每轮刷新都要取，暴雪接口每次新建一个约1.8KB的颜色对象。
-- secret分数不能当表键也不能比较，不缓存（GetDungeonScoreRarityColor给白色）。注意：返回的是三个数，不是颜色对象。
local dungeonScoreRGB = {}
function GetDungeonScoreRarityRGB(score)
    if issecretvalue(score) or type(score) ~= 'number' then
        local c = GetDungeonScoreRarityColor(score)
        return c.r, c.g, c.b
    end
    local cached = dungeonScoreRGB[score]
    if cached then
        return cached[1], cached[2], cached[3]
    end
    local c = GetDungeonScoreRarityColor(score)
    local entry = { c.r, c.g, c.b }
    dungeonScoreRGB[score] = entry
    return entry[1], entry[2], entry[3]
end

function GetSpecificDungeonOverallScoreRarityHex(score)
    return MemoScoreHex(overallScoreHex, C_ChallengeMode.GetSpecificDungeonOverallScoreRarityColor, score)
end

-- code from nga
-- originally sourced from Blizzard_Deprecated/Deprecated_10_1_5.lua
function GetTexCoordsForRoleSmallCircle(role)
    if (role == 'TANK') then
        return 0, 19 / 64, 22 / 64, 41 / 64
    elseif (role == 'HEALER') then
        return 20 / 64, 39 / 64, 1 / 64, 20 / 64
    elseif (role == 'DAMAGER') then
        return 20 / 64, 39 / 64, 22 / 64, 41 / 64
    end
end
