BuildEnv(...)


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

function IsGroupLeader()
    return not IsInGroup(LE_PARTY_CATEGORY_HOME) or UnitIsGroupLeader('player', LE_PARTY_CATEGORY_HOME)
end

function GetFullName(name, realm)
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

function GetActivityName(activityId, customId)
    return customId and ACTIVITY_CUSTOM_NAMES[customId] or ACTIVITY_NAME_CACHE[activityId]
end

function GetPlayerItemLevel(isPvP)
    local avg = GetAverageItemLevel()
    return floor(avg or 0)
end

local PVP_INDEXS = {[6] = 1, [7] = 1, [8] = 1, [19] = 2}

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


local descriptionCache = NewBoundedCache(400)

function DecodeDescriptionData(description)
    if issecretvalue(description) then
        return
    end
    if not description or description == '' then
        return
    end
    local cached = descriptionCache[description]
    if cached then
        return cached
    end
    local summary, data = description:match('^(.*)%((.+)%)$')
    local result = data and data:sub(1, 3) == '^1^' and summary or description
    descriptionCache[description] = result
    return result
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

ColorMixin = _G.ColorMixin

local function ScoreColor(getter, score)
    if issecretvalue(score) or type(score) ~= 'number' then
        return HIGHLIGHT_FONT_COLOR
    end
    return getter(score) or HIGHLIGHT_FONT_COLOR
end

function GetDungeonScoreRarityColor(score)
    return ScoreColor(C_ChallengeMode.GetDungeonScoreRarityColor, score)
end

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

function GetTexCoordsForRoleSmallCircle(role)
    if (role == 'TANK') then
        return 0, 19 / 64, 22 / 64, 41 / 64
    elseif (role == 'HEALER') then
        return 20 / 64, 39 / 64, 1 / 64, 20 / 64
    elseif (role == 'DAMAGER') then
        return 20 / 64, 39 / 64, 22 / 64, 41 / 64
    end
end
