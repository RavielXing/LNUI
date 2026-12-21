local MAJOR, MINOR = "LibGroupInfo", 7
local lib = LibStub:NewLibrary(MAJOR, MINOR)
if not lib then return end

lib.callbacks = LibStub("CallbackHandler-1.0"):New(lib)
if not lib.callbacks then error(MAJOR.." requires CallbackHandler") end

local UPDATE_EVENT = "GroupInfo_Update" 
local UPDATE_BASE_EVENT = "GroupInfo_UpdateBase" 
local QUEUE_EVENT = "GroupInfo_QueueStatus"

local PLAYER_GUID
local RETRY_INTERVAL = 1.5
local MAX_ATTEMPTS = 3
-- fix from MiliUI: 《魔獸世界：永恆》（camelot，WOW_PROJECT_ID 18）是 Mainline 家族的另一個遊戲型別，
-- 不是 WOW_PROJECT_MAINLINE。只比 MAINLINE 的話永恆會掉進下面的「Wrath」分支，去叫正式服客戶端
-- 根本沒有的 GetNumTalentTabs（2026-11-05 永恆實機：「attempt to call a nil value」）。
-- 永恆一律走 retail 分支；專精的部分由 IS_FOREVER 另外擋（見 BuildAndNotify／AddToQueue）。
local IS_FOREVER = WOW_PROJECT_CAMELOT ~= nil and WOW_PROJECT_ID == WOW_PROJECT_CAMELOT
local IS_RETAIL = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE or IS_FOREVER
local IS_WRATH = WOW_PROJECT_ID == WOW_PROJECT_WRATH_CLASSIC
local IS_MISTS = WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC

local _issecretvalue = rawget(_G, "issecretvalue")
local function IsValueSecret(val)
    if _issecretvalue and _issecretvalue(val) then return true end
    return false
end

local debugMode = false
local function Print(...)
    if debugMode then
        print(...)
    end
end

local cache = {

}
lib.cache = cache

function lib:GetCachedInfo(guid)
    if not guid or IsValueSecret(guid) then return end
    return cache[guid]
end

function lib:GuidToUnit(guid)
    if not guid or IsValueSecret(guid) then return end
    if cache[guid] then
        return cache[guid].unit
    end
end

local genders = {"unknown", "male", "female"}
local specData = {}
local specRoles = {

    [250] = "TANK", 
    [251] = "MELEE", 
    [252] = "MELEE", 
    [1455] = "DAMAGER",

    [577] = "MELEE", 
    [581] = "TANK", 
    [1456] = "DAMAGER",

    [102] = "RANGED", 
    [103] = "MELEE", 
    [104] = "TANK", 
    [105] = "HEALER", 
    [1447] = "DAMAGER",

    [1467] = "RANGED", 
    [1468] = "HEALER", 
    [1473] = "RANGED", 
    [1465] = "DAMAGER",

    [253] = "RANGED", 
    [254] = "RANGED", 
    [255] = "MELEE", 
    [1448] = "DAMAGER",

    [62] = "RANGED", 
    [63] = "RANGED", 
    [64] = "RANGED", 
    [1449] = "DAMAGER",

    [268] = "TANK", 
    [269] = "MELEE", 
    [270] = "HEALER", 
    [1450] = "DAMAGER",

    [65] = "HEALER", 
    [66] = "TANK", 
    [70] = "MELEE", 
    [1451] = "DAMAGER",

    [256] = "HEALER", 
    [257] = "HEALER", 
    [258] = "RANGED", 
    [1452] = "DAMAGER",

    [259] = "MELEE", 
    [260] = "MELEE", 
    [261] = "MELEE", 
    [1453] = "DAMAGER",

    [262] = "RANGED", 
    [263] = "MELEE", 
    [264] = "HEALER", 
    [1444] = "DAMAGER",

    [265] = "RANGED", 
    [266] = "RANGED", 
    [267] = "RANGED", 
    [1454] = "DAMAGER",

    [71] = "MELEE", 
    [72] = "MELEE", 
    [73] = "TANK", 
    [1446] = "DAMAGER",
}

lib.specData = specData
lib.specRoles = specRoles

local NotifyInspect = NotifyInspect
local UnitGUID = UnitGUID
local UnitClassBase = UnitClassBase
local UnitIsUnit = UnitIsUnit
local UnitIsDead = UnitIsDead
local UnitIsConnected = UnitIsConnected
local UnitIsVisible = UnitIsVisible
local CanInspect = CanInspect
local GetSpecialization = GetSpecialization or (C_SpecializationInfo and C_SpecializationInfo.GetSpecialization)
local GetSpecializationInfo = GetSpecializationInfo or (C_SpecializationInfo and C_SpecializationInfo.GetSpecializationInfo)
local GetInspectSpecialization = GetInspectSpecialization or (C_SpecializationInfo and C_SpecializationInfo.GetInspectSpecialization)
-- fix from MiliUI: 《魔獸世界：永恆》（camelot）沒有專精系統。C_SpecializationInfo.GetSpecialization()
-- 在那裡回的是主天賦樹索引、沒點天賦時是 nil，餵給 GetSpecializationInfo 會報 Usage 錯；而且
-- 就算有索引，查回來的也是正式服的專精資料，對 1.x 的天賦樹是錯的（德魯伊第三棵在 1.x 是
-- 恢復、正式服是守護者）。永恆一律當「沒有專精」，角色留給 assignedRole。正式服不受影響：
-- GetSpecialization 在正式服永遠有值（1～9 級是 initial 專精 5）。（IS_FOREVER 定義在檔案開頭）
local UnitNameUnmodified = UnitNameUnmodified
local GetNormalizedRealmName = GetNormalizedRealmName
local UnitLevel = UnitLevel
local UnitRace = UnitRace
local UnitSex = UnitSex
local UnitFactionGroup = UnitFactionGroup
local IsInInstance = IsInInstance
local IsInRaid = IsInRaid
local IsInGroup = IsInGroup
local GetNumGroupMembers = GetNumGroupMembers
local UnitInParty = UnitInParty
local UnitInRaid = UnitInRaid
local UnitGroupRolesAssigned = UnitGroupRolesAssigned

local locale = GetLocale()
local GetSpecName = GetSpecName
local GetSpecIcon = GetSpecIcon
local GetSpecRole = GetSpecRole

local GetNumTalentTabs = GetNumTalentTabs
local GetTalentTabInfo = GetTalentTabInfo

local frame = CreateFrame("Frame", MAJOR.."Frame")
frame:Hide()
frame:RegisterEvent("PLAYER_LOGIN")

frame:SetScript("OnEvent", function(self, event, ...)
    self[event](self, ...)
end)

local function UpdateBaseInfo(unit, guid)
    if not guid then return end

    if not cache[guid] then cache[guid] = {} end
    if IS_WRATH then
        if not cache[guid]["talents"] then
            cache[guid]["talents"] = {}
        end
    end

    cache[guid].unit = unit
    cache[guid].name, cache[guid].realm = UnitNameUnmodified(unit)
    if not cache[guid].realm then
        cache[guid].realm = GetNormalizedRealmName()
    end
    cache[guid].class = UnitClassBase(unit)
    cache[guid].level = UnitLevel(unit)
    cache[guid].race = select(2, UnitRace(unit))
    cache[guid].gender = genders[UnitSex(unit)]
    cache[guid].faction = UnitFactionGroup(unit)
    cache[guid].assignedRole = UnitGroupRolesAssigned(unit)

    lib.callbacks:Fire(UPDATE_BASE_EVENT, guid, unit, cache[guid])

    return guid
end

local function BuildAndNotify(unit)
    Print("|cffff7777LGI:BuildAndNotify|r", unit)

    local guid = UnitGUID(unit)
    if not guid then return end

    UpdateBaseInfo(unit, guid)

    local specId, role

    if IS_FOREVER then
        -- fix from MiliUI: 永恆沒有專精，自己與隊友都不查（specId 留 nil → 下面寫成 0／沒有專精）
    elseif UnitIsUnit(unit, "player") then
        local specIndex = GetSpecialization()
        if specIndex then
            specId, _, _, _, role = GetSpecializationInfo(specIndex)
        end
    else
        specId = GetInspectSpecialization(unit)
        role = select(5, GetSpecializationInfoByID(specId))

    end

    cache[guid].role = role

    if specId then
        cache[guid].specId = specId
        cache[guid].specName = GetSpecName(specId, locale)
        cache[guid].specRole = GetSpecRole(specId, locale)
        cache[guid].specIcon = GetSpecIcon(specId, locale)
        cache[guid].inspected = true
    else
        cache[guid].specId = 0
        cache[guid].specName = nil
        cache[guid].specRole = nil
        cache[guid].specIcon = nil
        cache[guid].inspected = nil
    end

    lib.callbacks:Fire(UPDATE_EVENT, guid, unit, cache[guid])
end

local function BuildAndNotify_Wrath(unit)
    Print("|cffff7777LGI:BuildAndNotify_Wrath|r", unit)

    local guid = UnitGUID(unit)
    UpdateBaseInfo(unit, guid)

    local isInspect = not UnitIsUnit(unit, "player")
    local maxPoints = 0

    if isInspect then
        for i = 1, GetNumTalentTabs(true) do
            local name, texture, pointsSpent, fileName = GetTalentTabInfo(i, true, false)
            cache[guid]["talents"][fileName] = {
                ["points"] = pointsSpent,
                ["name"] = name,
                ["icon"] = texture,
            }

            if pointsSpent > maxPoints then
                maxPoints = pointsSpent
                cache[guid].specName = name
                cache[guid].specIcon = texture
            end
        end
    else
        for i = 1, GetNumTalentTabs() do
            local name, texture, pointsSpent, fileName = GetTalentTabInfo(i)
            cache[guid]["talents"][fileName] = {
                ["points"] = pointsSpent,
                ["name"] = name,
                ["icon"] = texture,
            }

            if pointsSpent > maxPoints then
                maxPoints = pointsSpent
                cache[guid].specName = name
                cache[guid].specIcon = texture
            end
        end
    end

    lib.callbacks:Fire(UPDATE_EVENT, guid, unit, cache[guid])
end

local function Query(unit)

    if UnitIsDead("player") then return end

    if IsInGroup() and not (UnitInParty(unit) or UnitInRaid(unit)) then return end

    if IS_RETAIL or IS_MISTS then
        BuildAndNotify(unit)
    else
        BuildAndNotify_Wrath(unit)
    end
end

function frame:PLAYER_LOGIN()
    PLAYER_GUID = UnitGUID("player")

    if IS_RETAIL or IS_MISTS then
        cache[PLAYER_GUID] = {}

        frame:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
    else
        cache[PLAYER_GUID] = {["talents"]={}}

    end

    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    frame:RegisterEvent("PLAYER_REGEN_ENABLED")
    frame:RegisterEvent("PLAYER_REGEN_DISABLED")
    frame:RegisterEvent("INSPECT_READY")
    frame:RegisterEvent("GROUP_ROSTER_UPDATE")
    frame:RegisterEvent("UNIT_LEVEL")
    frame:RegisterEvent("UNIT_NAME_UPDATE")

end

local inInstance
function frame:PLAYER_ENTERING_WORLD(isLogin, isReload)
    local isIn, iType = IsInInstance()

    local shouldUpdate

    if isIn then
        inInstance = true
        shouldUpdate = true
    elseif inInstance then
        inInstance = nil
        shouldUpdate = true
    elseif isLogin or isReload then
        shouldUpdate = true
    end

    if shouldUpdate then
        frame:Hide()
        wipe(lib.queue)
        wipe(lib.queueGUIDs)

        for _, t in pairs(cache) do
            t.inspected = nil
        end

        Query("player")

        frame:GROUP_ROSTER_UPDATE(true)
    end
end

local queue = {}
lib.queue = queue
local queueGUIDs = {}
lib.queueGUIDs = queueGUIDs

local elapsedTime = 0
frame:SetScript("OnUpdate", function(self, elapsed)
    elapsedTime = elapsedTime + elapsed
    if elapsedTime >= 0.25 then
        elapsedTime = 0
        local guid = queue[1]
        if guid then
            if queueGUIDs[guid] then
                if queueGUIDs[guid].status == "waiting" then
                    queueGUIDs[guid].status = "requesting"
                    queueGUIDs[guid].attempts = queueGUIDs[guid].attempts + 1
                    queueGUIDs[guid].lastRequest = GetTime()
                    Print("|cffffff33LGI:INSPECT_REQUESTING|r", guid, queueGUIDs[guid].unit)
                    lib.callbacks:Fire(QUEUE_EVENT, guid, queueGUIDs[guid].unit, "INSPECT_REQUESTING")
                    NotifyInspect(queueGUIDs[guid].unit)
                elseif queueGUIDs[guid].status == "requesting" then 
                    if queueGUIDs[guid].attempts < MAX_ATTEMPTS then
                        if GetTime() - queueGUIDs[guid].lastRequest >= RETRY_INTERVAL then
                            queueGUIDs[guid].attempts = queueGUIDs[guid].attempts + 1
                            queueGUIDs[guid].lastRequest = GetTime()
                            Print("|cffffff33LGI:INSPECT_RETRYING|r", guid, queueGUIDs[guid].unit)
                            lib.callbacks:Fire(QUEUE_EVENT, guid, queueGUIDs[guid].unit, "INSPECT_RETRYING")
                            NotifyInspect(queueGUIDs[guid].unit)
                        end
                    else
                        Print("|cffffff33LGI:INSPECT_FAILED|r", guid, queueGUIDs[guid].unit)
                        lib.callbacks:Fire(QUEUE_EVENT, guid, queueGUIDs[guid].unit, "INSPECT_FAILED")
                        tremove(queue, 1)
                        queueGUIDs[guid] = nil
                    end
                end
            else
                tremove(queue, 1)
            end
        else
            frame:Hide()
            wipe(queue)
            wipe(queueGUIDs)
        end
    end
end)

local function AddToQueue(unit, guid)
    -- fix from MiliUI: 永恆沒有專精可查，不排觀察佇列 —— 不然每次隊伍異動都對全隊 NotifyInspect，
    -- 白白佔掉觀察（會跟玩家自己開的觀察視窗、Tooltip 的裝等觀察搶），查回來也永遠是「沒有專精」
    if IS_FOREVER then
        UpdateBaseInfo(unit, guid)
        return
    end

    if IS_WRATH or IS_MISTS then
        if not UnitIsConnected(unit) or not CheckInteractDistance(unit, 1) or not CanInspect(unit) then
            UpdateBaseInfo(unit, guid)
            return
        end
    else
        if not UnitIsConnected(unit) or not CanInspect(unit) then
            UpdateBaseInfo(unit, guid)
            return
        end
    end

    Print("|cffffff33LGI:AddToQueue|r", guid, unit)
    lib.callbacks:Fire(QUEUE_EVENT, guid, unit, "INSPECT_WAITING")

    queueGUIDs[guid] = {
        ["unit"] = unit,
        ["attempts"] = 0,
        ["status"] = "waiting",
    }
    tinsert(queue, guid)

    if not InCombatLockdown() then
        frame:Show()
    end
end

function frame:INSPECT_READY(guid)
    if queueGUIDs[guid] then
        Print("|cffffff33LGI:INSPECT_READY|r", guid, queueGUIDs[guid].unit)
        lib.callbacks:Fire(QUEUE_EVENT, guid, queueGUIDs[guid].unit, "INSPECT_READY")
        Query(queueGUIDs[guid].unit)
        queueGUIDs[guid] = nil
    end
end

local wasInGroup
local function IterateAllUnits()
    cache[PLAYER_GUID].unit = "player"

    local currentMembers = {[PLAYER_GUID] = true}

    if IsInRaid() then
        wasInGroup = true
        for i = 1, GetNumGroupMembers() do
            local unit = "raid"..i
            local guid = UnitGUID(unit)
            currentMembers[guid] = true
            if not (UnitIsUnit(unit, "player") or (cache[guid] and cache[guid].inspected) or queueGUIDs[guid]) then
                AddToQueue(unit, guid)
            end
        end
        cache[PLAYER_GUID].unit = "raid"..UnitInRaid("player")

    elseif IsInGroup() then
        wasInGroup = true
        for i = 1, GetNumGroupMembers()-1 do
            local unit = "party"..i
            local guid = UnitGUID(unit)
            currentMembers[guid] = true
            if not ((cache[guid] and cache[guid].inspected) or queueGUIDs[guid]) then
                AddToQueue(unit, guid)
            end
        end

    elseif wasInGroup then
        wasInGroup = nil
        for guid in pairs(cache) do
            if guid ~= PLAYER_GUID then
                cache[guid] = nil
            end
        end
        frame:Hide()
        wipe(queueGUIDs)
        wipe(queue)
    end

    if wasInGroup then
        for guid in pairs(cache) do
            if not currentMembers[guid] then
                cache[guid] = nil
                queueGUIDs[guid] = nil
            end
        end
    end
end

local timer
function frame:GROUP_ROSTER_UPDATE(immediate)
    if timer then timer:Cancel() end

    if immediate then
        IterateAllUnits()
    else
        timer = C_Timer.NewTimer(1, IterateAllUnits)
    end
end

local forceUpdateAvailable = true
function lib:ForceUpdate()
    if not forceUpdateAvailable then return end

    forceUpdateAvailable = false
    C_Timer.After(10, function()
        forceUpdateAvailable = true
    end)

    frame:PLAYER_ENTERING_WORLD(true)
end

function frame:PLAYER_SPECIALIZATION_CHANGED(unit)
    if not UnitIsPlayer(unit) then return end
    if strfind(unit, "target") or strfind(unit, "nameplate") then return end

    if UnitIsUnit(unit, "player") then
        Query(unit)
    else
        local guid = UnitGUID(unit)

        if not guid or IsValueSecret(guid) then return end
        if cache[guid] then
            cache[guid].inspected = nil
        end
        if queueGUIDs[guid] then
            queueGUIDs[guid].attempts = 0
        else
            AddToQueue(unit, guid)
        end
    end
end

function frame:UNIT_NAME_UPDATE(unit)
    frame:PLAYER_SPECIALIZATION_CHANGED(unit)
end

function frame:UNIT_LEVEL(unit)
    local guid = UnitGUID(unit)

    if not guid or IsValueSecret(guid) then return end
    if cache[guid] then
        cache[guid].level = UnitLevel(unit)
    end
end

function frame:PLAYER_REGEN_ENABLED()
    if #queue ~= 0 then
        frame:Show()
    end
end

function frame:PLAYER_REGEN_DISABLED()
    frame:Hide()
end