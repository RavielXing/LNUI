BuildEnv(...)

-- 申请人过滤的判定：配置加一条申请的成员，判成放行、命中或判不了。不碰界面，
-- 列表刷新、自动拒绝、自动邀请都调这里，面板只负责改配置。
-- 配置里只存一份选中的专精集合，职责圈和职业圈都是按它推出来的，所以永远对得上。
ApplicantFilter = {}

ApplicantFilter.PASS = 'pass'
ApplicantFilter.HIT = 'hit'
ApplicantFilter.UNKNOWN = 'unknown'

local PASS, HIT, UNKNOWN = ApplicantFilter.PASS, ApplicantFilter.HIT, ApplicantFilter.UNKNOWN

-- 面板改完配置调它：列表重画、按钮变色、自动拒绝排队都挂在这条消息上。
function ApplicantFilter.Changed()
    Addon:SendMessage('MEETINGSTONE_APPLICANT_FILTER_CHANGED')
end

-- 存在MEETINGSTONE_UI_DB根上，全账号共用。建表、补默认、复制子表、mode纠错在Main.lua的GetExtraConfig。
-- 每次都补一遍（不像GroupFilter那样记“补过了”）：调得不勤，面板上清掉的键下次取就补回来。
function ApplicantFilter.GetConfig()
    return GetExtraConfig('APPLICANT_FILTER')
end

-- 专精勾了至少一个，或者分数过滤、装等过滤开着，才算过滤开着。全空时一律放行：不藏人、不计数、不拒人。
function ApplicantFilter.IsActive(config)
    config = config or ApplicantFilter.GetConfig()
    return next(config.specs) ~= nil or config.scoreOn == true or config.itemLevelOn == true
end

-- 职业和专精表，按接口现取，不写死13个职业。会话内不变，建一次一直用。
-- 专精数是0的职业跳过。接口还没准备好（一个专精都没取到）时不缓存，下次再试。
local specTable

function ApplicantFilter.GetSpecTable()
    if specTable then
        return specTable
    end
    local t = {
        classes = {},       -- 按GetClassInfo顺序：{ classID, classFile, name, specs = { specID... }, specByName = { 专精名 → specID } }
        specInfo = {},      -- specID → { classID, classFile, role, name }
        classByFile = {},   -- classFile → 上面classes里那一项
        roleSpecs = { TANK = {}, HEALER = {}, DAMAGER = {} },
    }
    local total = 0
    for classIndex = 1, GetNumClasses() do
        local className, classFile, classID = GetClassInfo(classIndex)
        local numSpecs = classID and C_SpecializationInfo.GetNumSpecializationsForClassID(classID) or 0
        if classFile and numSpecs > 0 then
            local class = { classID = classID, classFile = classFile, name = className, specs = {}, specByName = {} }
            for i = 1, numSpecs do
                local specID, specName, _, _, role = GetSpecializationInfoForClassID(classID, i)
                if specID then
                    class.specs[#class.specs + 1] = specID
                    if specName then
                        class.specByName[specName] = specID
                    end
                    t.specInfo[specID] = { classID = classID, classFile = classFile, role = role, name = specName }
                    if t.roleSpecs[role] then
                        table.insert(t.roleSpecs[role], specID)
                    end
                    total = total + 1
                end
            end
            if #class.specs > 0 then
                t.classes[#t.classes + 1] = class
                t.classByFile[classFile] = class
            end
        end
    end
    if total > 0 then
        specTable = t
    end
    return t
end

-- 一组专精是不是全选了。空组算没选（不会出现，防一手）。
function ApplicantFilter.AllSelected(specs, list)
    if #list == 0 then
        return false
    end
    for _, specID in ipairs(list) do
        if not specs[specID] then
            return false
        end
    end
    return true
end

-- 一组专精：全选了就全去掉，否则全加上。职责圈、职业圈点下去都走这里（亮着的圈点了就清掉它下面的专精）。
function ApplicantFilter.ToggleSpecs(specs, list)
    if ApplicantFilter.AllSelected(specs, list) then
        for _, specID in ipairs(list) do
            specs[specID] = nil
        end
    else
        for _, specID in ipairs(list) do
            specs[specID] = true
        end
    end
end

-- 专精读不到（或对不上）时退到职业：这个职业的专精全选了算命中，一个都没选算不命中，选了一部分就判不了（nil）。
-- 申请人过滤和浏览页专精过滤（GroupFilter.SpecPasses）共用这一条。
local function MatchClass(specs, class)
    local selected = 0
    for _, id in ipairs(class.specs) do
        if specs[id] then
            selected = selected + 1
        end
    end
    if selected == #class.specs then
        return true
    elseif selected == 0 then
        return false
    end
    return nil
end
ApplicantFilter.MatchClass = MatchClass

-- secret值不能比较、不能判真假，所以每处都先问issecretvalue再用。
-- 一个成员对专精集合：true命中，false不命中，nil判不了。
-- 读到专精就按专精判；“初始”专精、表里没有的专精是确定的不命中，不算判不了。
-- 专精读不到时退到职业（MatchClass）。
local function MatchMember(specs, member, t)
    local specID = member:GetSpecID()
    if not issecretvalue(specID) and specID ~= nil and specID ~= 0 then
        return specs[specID] == true
    end
    local classFile = member:GetClass()
    if issecretvalue(classFile) or classFile == nil then
        return nil
    end
    local class = t.classByFile[classFile]
    if not class then
        return nil
    end
    return MatchClass(specs, class)
end

-- 判定分成两段，“需要、不要”只管专精那段：职责、职业、专精三层最后都折成专精集合来判（JudgeSpecs）。
-- 分数段，以及以后再加的筛选，一律不读config.mode。

-- 专精段：需要模式有一个人命中就放行，不要模式有一个人命中就过滤；没人命中但有人判不了，就判不了。
-- 判定里只有这里读config.mode（面板读它只是为了画圈）。
local function JudgeSpecs(members, config)
    if next(config.specs) == nil then
        return PASS
    end
    local t = ApplicantFilter.GetSpecTable()
    local anyHit, anyUnknown = false, false
    for _, member in ipairs(members) do
        local matched = MatchMember(config.specs, member, t)
        if matched == true then
            anyHit = true
        elseif matched == nil then
            anyUnknown = true
        end
    end
    if config.mode == 'avoid' then
        return anyHit and HIT or anyUnknown and UNKNOWN or PASS
    end
    return anyHit and PASS or anyUnknown and UNKNOWN or HIT
end

-- 分数用GetDungeonScore，跟申请人列表的分数列是同一个数。读不到的成员跳过，不参与。
-- 不读mode，意思永远是“只要区间内的人”。
local function ScoreOutOfRange(config, member)
    if not member.dungeonScoreKnown then
        return false
    end
    local score = member:GetDungeonScore()
    if issecretvalue(score) or type(score) ~= 'number' then
        return false
    end
    return score < config.scoreMin or score > config.scoreMax
end

-- 装等用GetItemLevel（申请人列表装等列那个数，已取整）。读不到的成员（itemLevelKnown为假：secret、0）跳过，不参与；
-- 区间两端都含，不读mode，跟分数一样。
local function ItemLevelOutOfRange(config, member)
    if not member.itemLevelKnown then
        return false
    end
    local itemLevel = member:GetItemLevel()
    if issecretvalue(itemLevel) or type(itemLevel) ~= 'number' then
        return false
    end
    return itemLevel < config.itemLevelMin or itemLevel > config.itemLevelMax
end

-- 判一条申请（多人申请传全部成员）。
-- 分数、装等：有一个读得到的人不在区间就过滤。
-- 合起来：哪边命中就命中；都没命中但专精判不了，就判不了；否则放行。
function ApplicantFilter.Judge(members, config)
    config = config or ApplicantFilter.GetConfig()
    if not ApplicantFilter.IsActive(config) then
        return PASS
    end

    local specResult = JudgeSpecs(members, config)
    if specResult == HIT then
        return HIT
    end
    if config.scoreOn then
        for _, member in ipairs(members) do
            if ScoreOutOfRange(config, member) then
                return HIT
            end
        end
    end
    if config.itemLevelOn then
        for _, member in ipairs(members) do
            if ItemLevelOutOfRange(config, member) then
                return HIT
            end
        end
    end
    return specResult
end

-- 成员里有好友或公会成员（暴雪给的relationship）就不自动拒，列表里照样藏。
function ApplicantFilter.HasRelation(members)
    for _, member in ipairs(members) do
        local relationship = member:GetRelationship()
        if not issecretvalue(relationship) and relationship then
            return true
        end
    end
    return false
end
