BuildEnv(...)

ApplicantFilter = {}

ApplicantFilter.PASS = 'pass'
ApplicantFilter.HIT = 'hit'
ApplicantFilter.UNKNOWN = 'unknown'

local PASS, HIT, UNKNOWN = ApplicantFilter.PASS, ApplicantFilter.HIT, ApplicantFilter.UNKNOWN

function ApplicantFilter.Changed()
    Addon:SendMessage('MEETINGSTONE_APPLICANT_FILTER_CHANGED')
end

function ApplicantFilter.GetConfig()
    return GetExtraConfig('APPLICANT_FILTER')
end

ApplicantFilter.TIMED_LEVEL_FLOOR = 2
local function TimedLevelMin(config)
    local n = tonumber(config.timedLevelMin)
    return n and n >= ApplicantFilter.TIMED_LEVEL_FLOOR and n or nil
end
ApplicantFilter.TimedLevelMin = TimedLevelMin

function ApplicantFilter.IsActive(config)
    config = config or ApplicantFilter.GetConfig()
    return next(config.specs) ~= nil or config.scoreOn == true or config.itemLevelOn == true
        or TimedLevelMin(config) ~= nil
end

local specTable
local SEXES = { 2, 3 }

function ApplicantFilter.GetSpecTable()
    if specTable then
        return specTable
    end
    local t = {
        classes = {},
        specInfo = {},
        classByFile = {},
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
                    for _, sex in ipairs(SEXES) do
                        local sexSpecID, sexName = GetSpecializationInfoForClassID(classID, i, sex)
                        if sexSpecID == specID and type(sexName) == 'string' and sexName ~= '' then
                            class.specByName[sexName] = specID
                        end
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

local function TimedLevelBelow(minLevel, member)
    if not member:IsDungeonListing() then
        return false
    end
    local info = member:GetBestDungeonScore()
    if type(info) ~= 'table' or issecrettable(info) then
        return false
    end
    local level, timed = info.bestRunLevel, info.finishedSuccess
    if issecretvalue(level) or issecretvalue(timed) or type(level) ~= 'number' then
        return false
    end
    if timed == true then
        return level < minLevel
    end
    return level <= minLevel
end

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
    local minLevel = TimedLevelMin(config)
    if minLevel then
        for _, member in ipairs(members) do
            if TimedLevelBelow(minLevel, member) then
                return HIT
            end
        end
    end
    return specResult
end

function ApplicantFilter.HasRelation(members)
    for _, member in ipairs(members) do
        local relationship = member:GetRelationship()
        if not issecretvalue(relationship) and relationship then
            return true
        end
    end
    return false
end
