local _, TeamStats = ...
TeamStats = LibStub("AceTimer-3.0"):Embed(TeamStats);
local L = TeamStats.L
_G["TeamStats"] = TeamStats
local InspectLess = LibStub("LibInspectLess-1.0")
local RP = RequestProtection
TeamStats.names = {}
TeamStats.temp_data = {}
local TABS = TeamStats.TABS
local VBOSSES = TeamStats.VERSION_BOSSES
local CHECK_DELAY = 3
local CHECK_INTERVAL = 1.5
local MYTHIC_REFRESH = 60
local COMPARE_TIMEOUT = 10
local MAX_KEEP_DAYS = 2
local INSPECT_MAX_AGE = 3600
local DB_MIN_VERSION = 20170301
local PLAYER_REALM = GetRealmName()
local UNKNOWN_TARGET = UNKNOWNOBJECT
local ENABLE_COMPARE = true
local YIELD_PLAYER = {}

local function SafeString(v)

    if issecretvalue and type(issecretvalue) == "function" and issecretvalue(v) then
        return nil
    end

    return v
end

local function IsUnitIdentitySecret(unit)

    if C_Secrets and C_Secrets.ShouldUnitIdentityBeSecret then
        local ok, secret = pcall(C_Secrets.ShouldUnitIdentityBeSecret, unit)

        if ok and secret then
            return true
        end
    end

    local name = UnitName(unit)

    if issecretvalue and type(issecretvalue) == "function" and issecretvalue(name) then
        return true
    end

    if canaccessvalue then
        local ok, can = pcall(canaccessvalue, name)

        if ok and not can then
            return true
        end
    end

    return false
end

local function UnitFullName(unit)
    if not unit then return UNKNOWNOBJECT end
    local name, realm = UnitName(unit)
    name = SafeString(name) or UNKNOWNOBJECT
    realm = SafeString(realm)

    if not realm or realm == "" then
        PLAYER_REALM = SafeString(GetRealmName()) or PLAYER_REALM
        realm = PLAYER_REALM or "?"
    end

    return name.."-"..realm
end

local function GetAchieveOrStatById(id, isStat, isPlayer)
    local func
    if id<0 then isStat = false id = -id end

    if isStat then
        local info = isPlayer and GetStatistic(id) or GetComparisonStatistic(id)

        if not info or info=="--" then
            return 0
        elseif info:find("MoneyFrame") then
            local _, _, gold = info:find("(%d*)/TInterface\\MoneyFrame\\UI%-GoldIcon")

            return gold or 0
        else
            return tonumber(info) or info
        end
    else
        local completed, month, day, year

        if isPlayer then
            _, _, _, completed, month, day, year = GetAchievementInfo(id)
        else
            completed, month, day, year = GetAchievementComparisonInfo(id)
        end

        return completed and floor(time({year=2000+year,month=month,day=day})/86400) or 0
    end
end

local function AchieveValue(id, isPlayer)
    local ok, value = pcall(GetAchieveOrStatById, id, true, isPlayer)
    if not ok then return 0 end

    return value
end

local function EnsurePlayer(name)
    local db = TeamStats.db
    if not db or not db.players then return YIELD_PLAYER end
    local player = db.players[name]

    if not player then
        player = {}
        db.players[name] = player
    end

    return player
end

local function TransformMythicSummary(summary)
    if not summary or not summary.runs then return end
    local tbl = {}

    for _, v in ipairs(summary.runs) do
        local color = C_ChallengeMode.GetSpecificDungeonOverallScoreRarityColor(v.mapScore) or HIGHLIGHT_FONT_COLOR
        local levelText = format(v.finishedSuccess and "|cff00ff00%d|r" or "|cff7f7f7f%d|r", v.bestRunLevel or 0)
        tbl[v.challengeModeID] = format("%s(%s)", color:WrapTextInColorCode(v.mapScore), levelText)
    end

    return tbl
end

local function RefreshMythic(name, unit, force)
    local player = EnsurePlayer(name)
    local data = TeamStats.temp_data[name]

    if not data then
        data = {}
        TeamStats.temp_data[name] = data
    end

    local now = GetTime()

    if force or not data.at or now - data.at >= MYTHIC_REFRESH then
        data.at = now
        local summary = C_PlayerInfo.GetPlayerMythicPlusRatingSummary(unit)

        if summary then
            player.mscore = summary.currentSeasonScore or player.mscore
            data.mythic = TransformMythicSummary(summary)
        end
    end

    return player
end

local function SaveGearScore(name, unit, isPlayer)
    local player = EnsurePlayer(name)
    player.gem_info = U1GetUnitGemInfo(unit)
    if player.gsGot then return end
    local avgLevel, _, pvp, _, count, slotCount = U1GetInventoryLevel(unit, true)

    if avgLevel and avgLevel > 0 then
        player.gs = avgLevel
        player.re = pvp
        player.bad = count ~= slotCount
        player.gsGot = true
        TeamStats:UIUpdate(not isPlayer)
    end
end

local function SaveTalents(name, unit, isPlayer)
    local player = EnsurePlayer(name)
    local talent

    if isPlayer then
        local group = GetActiveSpecGroup()
        local active = group and GetSpecialization(false, false, group)
        talent = active and select(2, GetSpecializationInfo(active))
    else
        local active = GetInspectSpecialization(unit)
        talent = (active and active > 0) and select(2, GetSpecializationInfoByID(active)) or nil
    end

    player.talent1 = talent
    player.inspected = time()
    TeamStats:UIUpdate()
    TeamStats:SetStatusText("已获得["..(player.name or name or UNKNOWNOBJECT).."]的天赋和GS")
end

local function SaveAchievements(name, unit, isPlayer)
    local player = EnsurePlayer(name)
    local map = TeamStats.db and TeamStats.db.map or {}
    local stats = {}

    for i, id in ipairs(map) do
        stats[i] = AchieveValue(id, isPlayer)
    end

    player.stats = stats
    player.compared = time()
    player.comparedAt = nil
    TeamStats:UIUpdate()
    TeamStats:SetStatusText("已获得["..(player.name or name or UNKNOWNOBJECT).."]的成就资料")
end

function TeamStats:OnInitialize()
    local f = CreateFrame("Frame")
    CoreDispatchEvent(f, TeamStats);
    f:RegisterEvent("VARIABLES_LOADED")
    f:RegisterEvent("PLAYER_LOGIN")
    f:RegisterEvent("GROUP_ROSTER_UPDATE")
    f:RegisterEvent("UNIT_NAME_UPDATE")
    f:RegisterEvent("UNIT_PORTRAIT_UPDATE")
    f:RegisterEvent("PLAYER_REGEN_DISABLED")
    f:RegisterEvent("PLAYER_REGEN_ENABLED")
    f:RegisterEvent("UNIT_INVENTORY_CHANGED")
    f:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    f:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
end

function TeamStats:DEFAULT_EVENT(event, ...)
end

function TeamStats:PLAYER_LOGIN()
    self:StartCheckTimer(CHECK_DELAY)
end

function TeamStats:ResetPlayer(name)
    local player = TeamStats.db and TeamStats.db.players[name]

    if player then
        player.inspected = false
        player.gsGot = false

        return true
    end
end

function TeamStats:UNIT_INVENTORY_CHANGED(event, unitId)

    if not self.db or not unitId or IsUnitIdentitySecret(unitId) then
        return
    end

    if self:ResetPlayer(UnitFullName(unitId)) then
        self:StartCheckTimer(1)
    end
end

function TeamStats:PLAYER_EQUIPMENT_CHANGED(event, unitId)
    self:UNIT_INVENTORY_CHANGED(event, "player")
end

function TeamStats:PLAYER_SPECIALIZATION_CHANGED(event, unit)
    return TeamStats:UNIT_INVENTORY_CHANGED(event, unit or "player")
end

function TeamStats:GROUP_ROSTER_UPDATE()

    if not IsInGroup() then
        TeamStats.solo = true
    elseif TeamStats.solo then
        TeamStats.solo = nil

        for name in pairs(TeamStats.names) do
            TeamStats.names[name] = nil
            TeamStats.temp_data[name] = nil
        end
    end

    self:StartUpdateNameTimer(0.2)
end

TeamStats.UNIT_NAME_UPDATE = TeamStats.GROUP_ROSTER_UPDATE
TeamStats.UNIT_PORTRAIT_UPDATE = TeamStats.GROUP_ROSTER_UPDATE

function TeamStats:VARIABLES_LOADED()
    local db = TeamStatsDB

    if not db or not db.VERSION or db.VERSION < DB_MIN_VERSION then
        db = TeamStats:GetDefaultDB()
    end

    db.players = db.players or {}
    db.names = db.names or TeamStats.names
    TeamStats.db = db
    TeamStatsDB = db
    TeamStats.names = db.names
    self:ReMapData()
    self:PurgePlayers()
    self:GROUP_ROSTER_UPDATE()
    if TeamStatsUI_CreateMinimapButton then TeamStatsUI_CreateMinimapButton() end
end

function TeamStats:PurgePlayers()
    local db = TeamStats.db
    local now = time()
    local keep = MAX_KEEP_DAYS * 86400

    for name, player in pairs(db.players) do
        local stamp = player.compared or player.comparedAt

        if player.unknown or not stamp or now - stamp > keep then
            db.players[name] = nil
            db.names[name] = nil
            TeamStats.temp_data[name] = nil
        end
    end
end

function TeamStats:PLAYER_REGEN_DISABLED()
    TeamStats:SetStatusText(L["StatusPaused"]);
    self.comparingName = nil
    self.comparingUnit = nil
    self.comparingDeadline = nil

    if InspectLess and InspectLess.origins and InspectLess.origins["ClearInspectPlayer"] then
        pcall(InspectLess.origins["ClearInspectPlayer"])
    end
end

function TeamStats:PLAYER_REGEN_ENABLED()

    if TeamStats.queueForNameUpdate then
        TeamStats:StartUpdateNameTimer(CHECK_DELAY)
        TeamStats.queueForNameUpdate = nil
    else
        TeamStats:StartCheckTimer(CHECK_DELAY)
    end
end

local party_units, raid_units = {"player"}, {}
for i=1, MAX_PARTY_MEMBERS do table.insert(party_units, "party"..i) end
for i=1, MAX_RAID_MEMBERS do table.insert(raid_units, "raid"..i) end
local current_names = {}

function TeamStats:OnUpdateNameTimer()
    self.updateNameTimer = nil
    table.wipe(current_names)
    local units = IsInRaid() and raid_units or party_units

    for _, unit in ipairs(units) do
        if UnitExists(unit) then
            if IsUnitIdentitySecret(unit) then
                local placeholderKey = UNKNOWN_TARGET.."-"..unit
                local player = EnsurePlayer(placeholderKey)
                player.name = UNKNOWN_TARGET
                player.unknown = true
                current_names[placeholderKey] = true
            else
                if UnitName(unit) == UNKNOWNOBJECT or not UnitClass(unit) then
                    self:StartUpdateNameTimer(0.2)

                    return
                end

                local fullname = UnitFullName(unit)
                local player = EnsurePlayer(fullname)
                player.name = UnitName(unit)
                player.class = select(2, UnitClass(unit))
                player.unknown = nil
                RefreshMythic(fullname, unit)
                current_names[fullname] = true
            end
        end
    end

    for name in pairs(TeamStats.names) do
        if not current_names[name] then
            local player = TeamStats.db.players[name]

            if player and player.unknown then
                TeamStats.db.players[name] = nil
                TeamStats.temp_data[name] = nil
                TeamStats.names[name] = nil
            else
                TeamStats.names[name] = false
            end
        end
    end

    local now = time()

    for name in pairs(current_names) do
        if not TeamStats.names[name] then
            local player = TeamStats.db.players[name]

            if player and player.inspected and now - player.inspected > INSPECT_MAX_AGE then
                player.inspected = false
                player.gsGot = false
            end
        end

        TeamStats.names[name] = true
    end

    table.wipe(current_names)
    self:StartCheckTimer(0.2)
    TeamStats:UIUpdateNames()
end

function TeamStats:GetDefaultDB()
    return {
        VERSION = TeamStats.DATA_VERSION,
        minimapPos = 354,
        players = {},
        names = {},
    }
end

function TeamStats:ReMapData()
    local db = TeamStats.db
    local oldMap = db.map
    local mapping = {}

    for _, tab in ipairs(TABS) do
        for _, id in ipairs(tab.ids or {}) do
            if type(id) == "table" then
                for _, iid in ipairs(id) do
                    if type(iid) == "table" then
                        for _, iiid in ipairs(iid) do
                            mapping[#mapping+1] = iiid
                        end
                    else
                        mapping[#mapping+1] = iid
                    end
                end
            else
                mapping[#mapping+1] = id
            end
        end
    end

    for i=1, #VBOSSES, 2 do
        mapping[#mapping+1] = VBOSSES[i]
    end

    table.sort(mapping)
    local rebuild = true

    if oldMap and #oldMap == #mapping then
        rebuild = false

        for i=1, #mapping do
            if mapping[i] ~= oldMap[i] then
                rebuild = true
                break
            end
        end
    end

    if rebuild then
        db.map = mapping
        local oldStats = {}

        for _, player in pairs(db.players) do
            if player.stats then
                table.wipe(oldStats)

                if oldMap then
                    for i, value in ipairs(player.stats) do
                        if oldMap[i] then oldStats[oldMap[i]] = value end
                    end
                end

                local stats = {}

                for i, id in ipairs(mapping) do
                    local value = oldStats[id]
                    stats[i] = value or 0

                    if value == nil then
                        player.comparedAt = player.comparedAt or player.compared
                        player.compared = nil
                    end
                end

                player.stats = stats
            end
        end

        oldStats = nil
    else
        mapping = nil
    end

    TeamStats.mirror = TeamStats.mirror or {}
    table.wipe(TeamStats.mirror)

    for i=1,#db.map do
        TeamStats.mirror[db.map[i]] = i
    end
end

function TeamStats:StartCheckTimer(delay)
    self.checkTimer = self.checkTimer or self:ScheduleTimer("OnCheck", delay)
end

function TeamStats:StartUpdateNameTimer(delay)

    if InCombatLockdown() then
        self.queueForNameUpdate = true;
    else
        self.updateNameTimer = self.updateNameTimer or self:ScheduleTimer("OnUpdateNameTimer", delay)
    end
end

function TeamStats:OnCheck()
    self.checkTimer = nil

    if InCombatLockdown() then
        self:PLAYER_REGEN_DISABLED()

        return
    end

    if not TeamStats.db then return end
    local now = GetTime()

    if self.comparingName and now > (self.comparingDeadline or 0) then
        self.comparingName = nil
        self.comparingUnit = nil
        self.comparingDeadline = nil
    end

    local units = IsInRaid() and raid_units or party_units
    local allDone = true
    local gotOne = false

    for i=1, #units do
        local unit = units[i]
        if not UnitExists(unit) then break end

        if not IsUnitIdentitySecret(unit) then
            local name = UnitFullName(unit)
            local player = RefreshMythic(name, unit)

            if UnitIsUnit("player", unit) then
                if not player.inspected then
                    gotOne = true
                    SaveTalents(name, unit, true)
                    SaveGearScore(name, unit, true)
                end

                if not player.compared then
                    gotOne = true
                    SaveAchievements(name, unit, true)
                end
            else
                if not player.compared then
                    allDone = false

                    if ENABLE_COMPARE and RP and RP.Call and not self.comparingName and self:CanCompare(unit) then
                        gotOne = true
                        self.comparingName = name
                        self.comparingUnit = unit
                        self.comparingDeadline = now + COMPARE_TIMEOUT
                        RP:Call("SetAchievementComparisonUnit", unit, function(success)
                            TeamStats:OnCompareResult(name, unit, success)
                        end)
                    end
                end

                if not player.inspected then
                    allDone = false

                    if InspectLess:IsNotBlocking() and (InspectLess:IsReady() or not InspectLess:GetGUID()) then
                        if self:CanInspect(unit) then
                            gotOne = true
                            InspectLess:SafeNotifyInspect(unit, false)
                        end
                    end
                end
            end
        end
    end

    if allDone then
        TeamStats:SetStatusText(L["StatusAllDone"]);
    else
        TeamStats:StartCheckTimer(CHECK_INTERVAL)
        TeamStats:SetStatusText(gotOne and L["StatusGetting"] or L["StatusCannotGet"]);
    end
end

function TeamStats:CanCompare(unit)

    if IsUnitIdentitySecret(unit) then
        return false
    end

    if AchievementFrame and AchievementFrameComparison and AchievementFrameComparison:IsVisible() then
        return false
    end

    return UnitIsVisible(unit)
end

function TeamStats:CanInspect(unit)

    if IsUnitIdentitySecret(unit) then
        return false
    end

    return (not InspectFrame or not InspectFrame:IsShown()) and (not Examiner or not Examiner:IsShown()) and UnitIsVisible(unit) and CanInspect(unit)
end

function TeamStats:OnCompareResult(name, unit, success)

    if self.comparingName == name then
        self.comparingName = nil
        self.comparingUnit = nil
        self.comparingDeadline = nil
    end

    if not success or not TeamStats.names[name] or not UnitExists(unit) then
        return
    end

    if IsUnitIdentitySecret(unit) or UnitFullName(unit) ~= name then
        return
    end

    SaveAchievements(name, unit, false)
end

function TeamStats:InspectLess_InspectItemReady(event, unit, guid)

    if IsUnitIdentitySecret(unit) then
        return
    end

    local name = UnitFullName(unit)

    if TeamStats.names[name] ~= nil then
        SaveGearScore(name, unit, false)
    end
end

function TeamStats:InspectLess_InspectReady(event, unit, guid, done)

    if unit and not IsUnitIdentitySecret(unit) then
        local name = UnitFullName(unit)

        if TeamStats.names[name] ~= nil then
            SaveTalents(name, unit, false)
        end
    end
end

TeamStats:OnInitialize()
InspectLess.RegisterCallback(TeamStats, "InspectLess_InspectItemReady")
InspectLess.RegisterCallback(TeamStats, "InspectLess_InspectReady")
