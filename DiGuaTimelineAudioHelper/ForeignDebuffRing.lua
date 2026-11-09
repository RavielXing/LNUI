
local addonName, addonTable = ...

local RING_PATH = "Interface\\AddOns\\DiGuaTimelineAudioHelper\\Ring_20px.tga" 
local RING_SIZE = 120   
local RING_OFFSET_X = 0 
local RING_OFFSET_Y = 0
local RING_COLOR = { 0.4, 1, 0.8, 0.85 }    
local RING_TRACK_COLOR = { 0, 0, 0, 0.3 }   

local SHOW_RULES = {


    {
        name = "M9",
        encounterIDs = { [3379] = true }, 
        difficultyIDs = { [16] = true, [17] = true },
        roles = { HEALER = true, DAMAGER = true },  
        maxDuration = 6,                
    },


    {
        name = "M2",
        encounterIDs = { [3445] = true }, 
        roles = { HEALER = true, DAMAGER = true },  
        maxDuration = 9,                
    },


    {
        name = "洞穴",
        instanceIDs = { [2825] = true },
        encounterIDs = { [3209] = true }, 
        roles = { HEALER = true, DAMAGER = true },  
        maxDuration = 7,                
    },

    {
        name = "红玉老3前小怪",
        instanceIDs = { [2521] = true },
        encounterIDs = { [0] = true },   
        bossProgress = { [2] = true },   
        roles = { HEALER = true, DAMAGER = true },  
        maxDuration = 7,                
    },


    {
        name = "红玉老2",
        instanceIDs = { [2521] = true },
        encounterIDs = { [2606] = true }, 
        roles = { HEALER = true, DAMAGER = true },  
        maxDuration = 7,                
    },



    {
        name = "神庙",
        instanceIDs = { [1877] = true },
        roles = { HEALER = true, DAMAGER = true },  
        bossProgress = { [1] = true },   
        maxDuration = 7,                
    },


    {
        name = "切骨者",
        encounterIDs = { [3458] = true }, 
        maxDuration = 7.5,                
    },


    {
        name = "虚无喷发",
        instanceIDs = { [2923] = true },  
        bossProgress = { [1] = false },   
        maxDuration = 4.5,                
    },

    {
        name = "钉锤风暴 虚空光束 疯狂尖啸",
        instanceIDs = { [2923] = true },  
        bossProgress = { [1] = true },   
        maxDuration = 7,                
    },

    {
        name = "虚无喷发 钉锤风暴 虚空光束 疯狂尖啸",
        instanceIDs = { [2923] = true },  
        bossProgress = { [2] = true },   
        maxDuration = 7,                
    },

}
local HIDE_RULES = {}

local BASE_FILTER = "HARMFUL"
local DEFAULT_EXTRA_FILTER = ""

local DEFAULT_EXCLUDE_DISPEL_TYPES = {
    Magic = true,
    Curse = true,
    Disease = true,
    Poison = true,
    Bleed = true,
    Enrage = true,
}

local DEFAULT_MAX_DURATION = 4.5

local function Warn(msg)
    print("|cffff4444[DiGua/圆环]|r " .. tostring(msg))
end
local function Try(what, fn, ...)
    local ok, res = pcall(fn, ...)
    if not ok then
        Warn("✘ " .. what .. " → " .. tostring(res))
    end
    return ok, res
end

local HostFrame = CreateFrame("Frame", nil, UIParent)
HostFrame:SetSize(RING_SIZE, RING_SIZE)
HostFrame:SetPoint("CENTER", UIParent, "CENTER", RING_OFFSET_X, RING_OFFSET_Y)
HostFrame:EnableMouse(false)

local container

local function IsAuraContainerAvailable()
    return type(AuraContainerSortMethod) == "table"
        and type(AuraContainerSortDirection) == "table"
        and type(AnchorUtil) == "table"
        and type(AnchorUtil.FlowDirection) == "table"
end

local function SafeFilter(base, extra)
    if not extra or extra == "" then return base end
    local combined = base .. "|" .. extra
    if AuraUtil and AuraUtil.IsValidFilterString and AuraUtil.IsValidFilterString(combined) then
        return combined
    end
    Warn("过滤器字符串非法，已退回 \"" .. base .. "\"：" .. combined)
    return base
end

local function ResolveFilters(rule)
    rule = (type(rule) == "table") and rule or {}

    local filterString = SafeFilter(BASE_FILTER, rule.extraFilter or DEFAULT_EXTRA_FILTER)

    local maxDuration = rule.maxDuration
    if maxDuration == nil then maxDuration = DEFAULT_MAX_DURATION end

    local excludeTypes = rule.excludeDispelTypes or DEFAULT_EXCLUDE_DISPEL_TYPES
    local names = {}
    for name, on in pairs(excludeTypes) do
        if on then names[#names + 1] = name end
    end
    table.sort(names)

    local onlySelf = rule.fromPlayerOrPlayerPet
    if onlySelf == nil then onlySelf = false end

    local priorityOnly = rule.priorityOnly and true or false

    return filterString, maxDuration, onlySelf, names, priorityOnly
end

local lastFilterSignature
local function ApplyAuraFilters(rule)
    local c = container
    if not c then return end

    local filterString, maxDuration, onlySelf, names, priorityOnly = ResolveFilters(rule)
    local signature = filterString .. "|" .. tostring(maxDuration) .. "|"
        .. tostring(onlySelf) .. "|" .. tostring(priorityOnly) .. "|" .. table.concat(names, ",")
    if signature == lastFilterSignature then return end
    lastFilterSignature = signature

    Try("SetAuraGroupFilterString(" .. filterString .. ")", function()
        c:SetAuraGroupFilterString("debuffs", filterString)
    end)

    local cf = { isFromPlayerOrPlayerPet = onlySelf and true or false }
    if #names > 0 then
        local map = {}
        for i = 1, #names do map[names[i]] = true end
        cf.excludeDispelTypes = map
    end
    local hasMaxDuration = (maxDuration ~= nil) and (maxDuration > 0)
    if hasMaxDuration then cf.maxDuration = maxDuration end
    if priorityOnly then cf.isPriorityAura = true end

    Try("SetAuraGroupCandidateFilters(isFromPlayerOrPlayerPet=" .. tostring(cf.isFromPlayerOrPlayerPet)
        .. (hasMaxDuration and (", maxDuration≤" .. maxDuration .. "s") or "")
        .. (priorityOnly and ", isPriorityAura=true" or "")
        .. (#names > 0 and (", excludeDispelTypes×" .. #names) or "") .. ")",
        function() c:SetAuraGroupCandidateFilters("debuffs", cf) end)
end

local function BuildContainer()
    if container then return container end
    if not IsAuraContainerAvailable() then
        Warn("客户端不支持 AuraContainer（12.1 才有）→ 功能跳过")
        return nil
    end

    local ok, c = pcall(CreateFrame, "AuraContainer", nil, HostFrame, "CustomAuraContainerTemplate")
    if not ok or not c then
        Warn("CreateFrame(AuraContainer) 失败 → " .. tostring(c))
        return nil
    end
    c:Hide()

    local opts = {
        initializeFrame = function(button)
            local okInit, errInit = pcall(function()
                button:EnableMouse(false)
                button:SetSize(RING_SIZE, RING_SIZE)
                local track = button:CreateTexture(nil, "BACKGROUND")
                track:SetAllPoints(button)
                track:SetTexture(RING_PATH)
                track:SetVertexColor(unpack(RING_TRACK_COLOR))

                local cd = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
                cd:SetAllPoints(button)
                cd:SetDrawEdge(false)
                cd:SetDrawSwipe(true)
                cd:SetSwipeTexture(RING_PATH)
                cd:SetSwipeColor(unpack(RING_COLOR))
                cd:SetHideCountdownNumbers(true)
                pcall(cd.SetDrawBling, cd, false)

                button:SetDurationCooldown(cd)
            end)
            if not okInit then Warn("initializeFrame 内部出错 → " .. tostring(errInit)) end
        end,
        maxFrameCount = math.huge, 
        sortMethod = AuraContainerSortMethod.Expiration,
        sortDirection = AuraContainerSortDirection.Normal,
    }

    local filterString = SafeFilter(BASE_FILTER, DEFAULT_EXTRA_FILTER)
    Try("AddAuraGroup(debuffs, " .. filterString .. ")",
        function() c:AddAuraGroup("debuffs", filterString, opts) end)
    Try("SetUnit(player)", function() c:SetUnit("player") end)

    Try("SetAuraGroupMaxFrameCount(debuffs,1)",
        function() c:SetAuraGroupMaxFrameCount("debuffs", 1) end)
    Try("SetAuraGroupSortMethod(debuffs)", function()
        c:SetAuraGroupSortMethod("debuffs",
            AuraContainerSortMethod.Expiration, AuraContainerSortDirection.Normal)
    end)
    Try("SetFlowLayoutGrowthDirection(Right,Down)", function()
        c:SetFlowLayoutGrowthDirection(AnchorUtil.FlowDirection.Right, AnchorUtil.FlowDirection.Down)
    end)
    Try("SetFlowLayoutAnchorPoint(TOPLEFT)", function() c:SetFlowLayoutAnchorPoint("TOPLEFT") end)
    Try("SetFlowLayoutPadding(0,0,0,0)", function() c:SetFlowLayoutPadding(0, 0, 0, 0) end)
    Try("SetFlowLayoutMaximumLineSize", function() c:SetFlowLayoutMaximumLineSize(RING_SIZE) end)
    Try("SetAuraGroupLayout(debuffs)", function()
        c:SetAuraGroupLayout("debuffs", { elementSpacing = 0, lineSpacing = 0 })
    end)
    Try("SetPoint(TOPLEFT ← 宿主框 TOPLEFT)",
        function() c:SetPoint("TOPLEFT", HostFrame, "TOPLEFT", 0, 0) end)

    container = c
    return c
end

local function SafeText(v)
    if v == nil then return "" end
    if issecretvalue and issecretvalue(v) then return "" end
    return tostring(v)
end

local function SafeNumber(v)
    if type(v) ~= "number" then return 0 end
    if issecretvalue and issecretvalue(v) then return 0 end
    return v
end

local function CallValue(fnName, ...)
    local fn = _G[fnName]
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    if not ok or v == nil then return nil end
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end

local function CallText(fnName)
    return SafeText(CallValue(fnName))
end

local function CurrentMapID()
    local api = C_Map and C_Map.GetBestMapForUnit
    if type(api) ~= "function" then return 0 end
    local ok, id = pcall(api, "player")
    if not ok or type(id) ~= "number" then return 0 end
    return id
end

local function CurrentKeystone()
    local api = C_ChallengeMode and C_ChallengeMode.GetActiveKeystoneInfo
    if type(api) ~= "function" then return 0 end
    local ok, level = pcall(api)
    if not ok or type(level) ~= "number" then return 0 end
    return level
end

local function CurrentPlayerRole()
    local fn = addonTable and addonTable.GetPlayerRole
    if type(fn) == "function" then
        local ok, role = pcall(fn)
        if ok and type(role) == "string" and role ~= "" then return role:upper() end
    end
    local ok2, role2 = pcall(UnitGroupRolesAssigned, "player")
    if ok2 and type(role2) == "string" and role2 ~= "" then return role2:upper() end
    return "NONE"
end

local MAX_BOSS_INDEX = 6
local function BossCompleted(index)
    local api = C_ScenarioInfo and C_ScenarioInfo.GetCriteriaInfo
    if type(api) ~= "function" then return nil end
    local ok, criteria = pcall(api, index)
    if not ok or type(criteria) ~= "table" then return nil end
    local ok2, completed = pcall(function() return criteria.completed end)
    if not ok2 or completed == nil then return nil end
    if issecretvalue and issecretvalue(completed) then return nil end
    return completed and true or false
end

local CurrentEncounterID = 0

local function GetHereInfo()
    local instanceName, instanceType, difficultyID, _, _, _, _, instanceID = GetInstanceInfo()
    local bossCompleted = {}
    for i = 1, MAX_BOSS_INDEX do bossCompleted[i] = BossCompleted(i) end
    return {
        subZone = CallText("GetSubZoneText"),      
        miniZone = CallText("GetMinimapZoneText"), 
        zone = CallText("GetZoneText"),            
        realZone = CallText("GetRealZoneText"),    
        mapID = CurrentMapID(),
        role = CurrentPlayerRole(),                 
        instanceID = SafeNumber(instanceID),
        encounterID = CurrentEncounterID,          
        instanceName = SafeText(instanceName),
        instanceType = SafeText(instanceType),
        difficultyID = SafeNumber(difficultyID),
        keystone = CurrentKeystone(),
        indoor = CallValue("IsIndoors"),
        bossCompleted = bossCompleted,
    }
end

local function RuleLabel(rule)
    local name = type(rule) == "table" and rule.name
    return name and ("（" .. tostring(name) .. "）") or ""
end

local function NormalizeRoleSet(v)
    local set = {}
    if type(v) == "string" then
        set[v:upper()] = true
    elseif type(v) == "table" then
        for k, val in pairs(v) do
            if type(k) == "number" then
                if type(val) == "string" then set[val:upper()] = true end
            elseif val then
                set[tostring(k):upper()] = true
            end
        end
    else
        return nil
    end
    return set
end

local function MatchRule(rule, info)
    if type(rule) ~= "table" then return false end

    if rule.instanceIDs and not rule.instanceIDs[info.instanceID] then return false end
    if rule.encounterIDs and not rule.encounterIDs[info.encounterID] then return false end
    local roleCfg = rule.roles or rule.role     
    if roleCfg then
        local set = NormalizeRoleSet(roleCfg)
        if set and not set[info.role] then return false end
    end
    if rule.mapIDs and not rule.mapIDs[info.mapID] then return false end
    if rule.difficultyIDs and not rule.difficultyIDs[info.difficultyID] then return false end
    if rule.subZones then
        local hit = (info.subZone ~= "" and rule.subZones[info.subZone])
            or (info.miniZone ~= "" and rule.subZones[info.miniZone])
        if not hit then return false end
    end
    if rule.keystoneMin and not (info.keystone >= rule.keystoneMin) then return false end
    if rule.indoor ~= nil and info.indoor ~= rule.indoor then return false end
    if rule.bossProgress then
        for index, want in pairs(rule.bossProgress) do
            if info.bossCompleted[index] ~= want then return false end 
        end
    end
    return true
end

local function ShouldShowHere()
    local info = GetHereInfo()

    for index, rule in ipairs(HIDE_RULES) do
        if MatchRule(rule, info) then
            return false, "命中排除规则 #" .. index .. RuleLabel(rule), nil
        end
    end

    if #SHOW_RULES == 0 then return true, "未设显示规则，各地都显示", nil end

    for index, rule in ipairs(SHOW_RULES) do
        if MatchRule(rule, info) then
            return true, "命中显示规则 #" .. index .. RuleLabel(rule), rule 
        end
    end
    return false, "没有任何显示规则命中", nil
end

local function IsRingEnabled()
    local db = DiGuaTimelineAudioHelper
    if type(db) ~= "table" then return true end 
    return db.ringEnabled ~= false
end

local function ApplyShowGate()
    local c = container
    if not c then return end

    if not IsRingEnabled() then
        pcall(c.SetEnabled, c, false)
        c:Hide()
        return
    end

    local show, _, rule = ShouldShowHere()
    if show then
        ApplyAuraFilters(rule) 
        pcall(c.SetEnabled, c, true)
        pcall(c.UpdateAllAuras, c)
        c:Show()
    else
        pcall(c.SetEnabled, c, false)
        c:Hide()
    end
end

local function Enable()
    if not BuildContainer() then return end
    ApplyShowGate()
end

addonTable.RefreshForeignDebuffRing = function()
    if not IsRingEnabled() then
        if container then pcall(container.SetEnabled, container, false) ; container:Hide() end
        return
    end
    Enable() 
end
addonTable.IsForeignDebuffRingEnabled = IsRingEnabled

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("ZONE_CHANGED")          
f:RegisterEvent("ZONE_CHANGED_INDOORS")
f:RegisterEvent("ZONE_CHANGED_NEW_AREA") 
f:RegisterEvent("SCENARIO_CRITERIA_UPDATE") 
f:RegisterEvent("CRITERIA_UPDATE")          
f:RegisterEvent("BOSS_KILL")                
f:RegisterEvent("ENCOUNTER_START")
f:RegisterEvent("ENCOUNTER_END")
f:RegisterUnitEvent("UNIT_AURA", "player")
f:SetScript("OnEvent", function(_, event, arg1)
    if event == "PLAYER_LOGIN" or event == "PLAYER_ENTERING_WORLD" then
        Enable() 
    elseif event == "ENCOUNTER_START" then
        CurrentEncounterID = tonumber(arg1) or 0
        ApplyShowGate()
    elseif event == "ENCOUNTER_END" then
        CurrentEncounterID = 0
        ApplyShowGate()
    elseif event == "UNIT_AURA" then
        if container and IsRingEnabled() then pcall(container.UpdateAllAuras, container) end
    else
        ApplyShowGate() 
    end
end)
