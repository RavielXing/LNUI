local _, Cell = ...
local L = Cell.L
local I = Cell.iFuncs
local F = Cell.funcs

local dispelBlacklist = {}

function I.GetDefaultDispelBlacklist()
    return dispelBlacklist
end

local debuffBlacklist = {
    8326, 
    160029, 
    255234, 
    225080, 
    57723, 
    57724, 
    80354, 
    264689, 
    390435, 
    206151, 
    195776, 
    352562, 
    356419, 
    387847, 
    213213, 
}

if Cell.isForever then
    for i = #debuffBlacklist, 1, -1 do
        if not F.GetSpellInfo(debuffBlacklist[i]) then
            tremove(debuffBlacklist, i)
        end
    end
end

function I.GetDefaultDebuffBlacklist()
    return debuffBlacklist
end

local bigDebuffs = {
    46392, 
    240443, 
    209858, 
    240559, 
}

if Cell.isForever then
    for i = #bigDebuffs, 1, -1 do
        if not F.GetSpellInfo(bigDebuffs[i]) then
            tremove(bigDebuffs, i)
        end
    end
end

function I.GetDefaultBigDebuffs()
    return bigDebuffs
end

local summonDuration = {
    [377509] = 6, 

    [322118] = 25, 

    [108280] = 12, 
    [52042] = 15, 
}

do
    local temp = {}
    for id, duration in pairs(summonDuration) do
        local name = F.GetSpellInfo(id)
        if name then
            temp[name] = duration
        end
    end
    summonDuration = temp
end

function I.GetSummonDuration(spellName)
    return summonDuration[spellName]
end

local MergeForeverSpells, PruneUnknownSpells
local FOREVER_EXTERNALS, FOREVER_DEFENSIVES
if Cell.isForever then
    MergeForeverSpells = function(base, extra)
        for class, spells in pairs(extra) do
            base[class] = base[class] or {}
            local target = base[class]
            for id, v in pairs(spells) do
                if type(v) == "table" then
                    local cur = target[id]
                    if type(cur) ~= "table" then
                        cur = {}
                        target[id] = cur
                    end
                    for subId, trackByName in pairs(v) do
                        if cur[subId] == nil then cur[subId] = trackByName end
                    end
                elseif target[id] == nil then
                    target[id] = v
                end
            end
        end
    end

    PruneUnknownSpells = function(byClass)
        for class, spells in pairs(byClass) do
            for id, v in pairs(spells) do
                local keep = F.GetSpellInfo(id) and true or false
                if type(v) == "table" then
                    for subId in pairs(v) do
                        if F.GetSpellInfo(subId) then
                            keep = true
                        else
                            v[subId] = nil
                        end
                    end
                end
                if not keep then
                    spells[id] = nil
                end
            end
            if next(spells) == nil then
                byClass[class] = nil
            end
        end
    end

    FOREVER_EXTERNALS = {
        ["DRUID"] = {
            [29166] = true, 
        },
        ["PALADIN"] = {
            [1022] = { 
                [5599] = true, 
                [10278] = true, 
            },
            [6940] = { 
                [20729] = true, 
            },
        },
        ["PRIEST"] = {
            [6346] = true, 
        },
    }

    FOREVER_DEFENSIVES = {
        ["DRUID"] = {
            [22842] = { 
                [22895] = true, 
                [22896] = true, 
            },
        },
        ["HUNTER"] = {
            [19263] = true, 
        },
        ["MAGE"] = {
            [11958] = true, 
            [11426] = { 
                [13031] = true, 
                [13032] = true, 
                [13033] = true, 
            },
            [1463] = { 
                [8494] = true,
                [8495] = true,
                [10191] = true,
                [10192] = true,
                [10193] = true,
            },
        },
        ["PALADIN"] = {
            [498] = { 
                [5573] = true, 
            },
            [642] = { 
                [1020] = true, 
            },
        },
        ["PRIEST"] = {
            [586] = { 
                [9578] = true,
                [9579] = true,
                [9592] = true,
                [10941] = true,
                [10942] = true,
            },
            [27827] = true, 
        },
        ["ROGUE"] = {
            [1856] = { 
                [1857] = true, 
                [11327] = true, 
                [11329] = true, 
            },
        },
        ["WARLOCK"] = {
            [6229] = { 
                [11739] = true,
                [11740] = true,
                [28610] = true,
            },
        },
        ["WARRIOR"] = {
            [12975] = { 
                [12976] = true, 
            },
            [20230] = true, 
        },
    }
end

local externals = { 
    ["DEATHKNIGHT"] = {
        [51052] = true, 
    },

    ["DEMONHUNTER"] = {
        [196718] = true, 
    },

    ["DRUID"] = {
        [102342] = true, 
    },

    ["EVOKER"] = {
        [374227] = true, 
        [357170] = true, 
        [363534] = true, 
        [360995] = true, 
        [378441] = true, 
        [374348] = true, 
    },

    ["MAGE"] = {
        [198158] = true, 
        [414660] = { 
            [414661] = false, 
            [414662] = false, 
            [414663] = false, 
        },
    },

    ["MONK"] = {
        [116849] = true, 
        [202248] = false, 
    },

    ["PALADIN"] = {
        [1022] = true, 
        [6940] = true, 
        [204018] = true, 
        [1044] = true, 
        [31821] = true, 
        [210256] = true, 
        [228050] = false, 
    },

    ["PRIEST"] = {
        [33206] = true, 
        [47788] = true, 
        [10060] = true, 
        [62618] = true, 
        [213610] = true, 
        [197268] = true, 
    },

    ["ROGUE"] = {
        [114018] = true, 
    },

    ["SHAMAN"] = {
        [98008] = true, 
        [201633] = true, 
        [8178] = true, 
        [383018] = true, 
    },

    ["WARRIOR"] = {
        [97462] = true, 
        [3411] = true, 
        [213871] = true, 
    },
}

if Cell.isForever then
    MergeForeverSpells(externals, FOREVER_EXTERNALS)
    PruneUnknownSpells(externals)
end

function I.GetExternals()
    return externals
end

local builtInExternals = {}
local customExternals = {}

local function UpdateExternals(id, trackByName)
    if trackByName then
        local name = F.GetSpellInfo(id)
        if name then
            builtInExternals[name] = true
        end
    end
    builtInExternals[id] = true
end

function I.UpdateExternals(t)
    wipe(builtInExternals)
    for class, spells in pairs(externals) do
        for id, v in pairs(spells) do
            if not t["disabled"][id] then 
                if type(v) == "table" then
                    builtInExternals[id] = true 
                    for subId, subTrackByName in pairs(v) do
                        UpdateExternals(subId, subTrackByName)
                    end
                else
                    UpdateExternals(id, v)
                end
            end
        end
    end

    wipe(customExternals)
    for _, id in pairs(t["custom"]) do
        customExternals[id] = true
    end
end

local UnitIsUnit = UnitIsUnit
local bos = F.GetSpellInfo(6940) 
function I.IsExternalCooldown(name, id, source, target)
    if not F.IsValueNonSecret(name) or not F.IsValueNonSecret(id) then return end
    if name == bos then
        if source and target then
            return not UnitIsUnit(source, target)
        else
            return true
        end
    else
        return builtInExternals[name] or builtInExternals[id] or customExternals[id]
    end
end

local defensives = { 
    ["DEATHKNIGHT"] = {
        [48707] = true, 
        [48792] = true, 
        [49028] = { 
            [49028] = false, 
            [81256] = false, 
        },
        [55233] = true, 
        [49039] = false, 
        [194679] = true, 
    },

    ["DEMONHUNTER"] = {
        [196555] = true, 
        [198589] = true, 
        [187827] = false, 
    },

    ["DRUID"] = {
        [22812] = true, 
        [61336] = true, 
        [200851] = true, 
        [102558] = true, 
        [22842] = true, 
    },

    ["EVOKER"] = {
        [363916] = true, 
        [374348] = true, 
        [370960] = true, 
        [431872] = false, 
        [377088] = false, 
    },

    ["HUNTER"] = {
        [186265] = true, 
        [264735] = true, 
    },

    ["MAGE"] = {
        [45438] = true, 
        [414658] = true, 
        [113862] = false, 
        [55342] = false, 
        [342246] = true, 
    },

    ["MONK"] = {
        [115176] = false, 
        [115203] = true, 
        [120954] = false, 
        [122278] = true, 
        [122783] = true, 
        [125174] = true, 
        [443113] = true, 
    },

    ["PALADIN"] = {
        [498] = true, 
        [642] = true, 
        [31850] = true, 
        [86659] = { 
            [86659] = false, 
            [212641] = false, 
        },
        [205191] = true, 
        [389539] = true, 
        [184662] = true, 
    },

    ["PRIEST"] = {
        [47585] = true, 
        [19236] = true, 
        [586] = true, 
        [193065] = true, 
        [27827] = true, 
    },

    ["ROGUE"] = {
        [1966] = true, 
        [5277] = true, 
        [31224] = false, 
    },

    ["SHAMAN"] = {
        [108271] = true, 
        [409293] = true, 
        [114893] = true, 
        [381755] = true, 
    },

    ["WARLOCK"] = {
        [104773] = true, 
        [212295] = true, 
        [108416] = true, 
    },

    ["WARRIOR"] = {
        [871] = true, 
        [12975] = true, 
        [23920] = true, 
        [118038] = true, 
        [184364] = true, 
    },
}

if Cell.isForever then
    MergeForeverSpells(defensives, FOREVER_DEFENSIVES)
    PruneUnknownSpells(defensives)
end

function I.GetDefensives()
    return defensives
end

local builtInDefensives = {}
local customDefensives = {}

local function UpdateDefensives(id, trackByName)
    if trackByName then
        local name = F.GetSpellInfo(id)
        if name then
            builtInDefensives[name] = true
        end
    end
    builtInDefensives[id] = true
end

function I.UpdateDefensives(t)
    wipe(builtInDefensives)
    for class, spells in pairs(defensives) do
        for id, v in pairs(spells) do
            if not t["disabled"][id] then 
                if type(v) == "table" then
                    builtInDefensives[id] = true 
                    for subId, subTrackByName in pairs(v) do
                        UpdateDefensives(subId, subTrackByName)
                    end
                else
                    UpdateDefensives(id, v)
                end
            end
        end
    end

    wipe(customDefensives)
    for _, id in pairs(t["custom"]) do
        customDefensives[id] = true
    end
end

function I.IsDefensiveCooldown(name, id)
    if not F.IsValueNonSecret(name) or not F.IsValueNonSecret(id) then return end
    return builtInDefensives[name] or builtInDefensives[id] or customDefensives[id]
end

local offensives = { 
    ["DEATHKNIGHT"] = {
        [42650] = true, 
        [51271] = true, 
        [1249658] = { 
            [152279] = true,
        },
    },

    ["DEMONHUNTER"] = {
        [1241937] = true, 
        [191427] = { 
            [162264] = true,
        },
        [1225789] = { 
            [1217607] = true,
        },
        [370965] = { 
            [1246167] = true,
            [1259431] = true,
        },
    },

    ["DRUID"] = {
        [194223] = true, 
        [106951] = true, 
        [102560] = true, 
        [391528] = true, 
        [202770] = true, 
        [204066] = true, 
    },

    ["EVOKER"] = {
        [375087] = true, 
        [442204] = { 
            [403631] = true,
        },
        [357210] = { 
            [433874] = true,
        },
    },

    ["HUNTER"] = {
        [288613] = true, 
        [1250646] = true, 
        [1265063] = true, 
        [459808] = true, 
        [1261193] = true, 
        [1258344] = { 
            [1258345] = true,
        },
    },

    ["MAGE"] = {
        [190319] = true, 
        [365350] = { 
            [365362] = true,
        },
    },

    ["MONK"] = {
        [1249625] = true, 
        [325153] = true, 
    },

    ["PALADIN"] = {
        [1234189] = true, 
    },

    ["PRIEST"] = {
        [194249] = true, 
    },

    ["ROGUE"] = {
        [13750] = true, 
        [121471] = true, 
        [185422] = true, 
        [51690] = true, 
        [13877] = true, 
        [394095] = { 
            [385627] = true,
        },
    },

    ["SHAMAN"] = {
        [466772] = true, 
        [191634] = true, 
        [114050] = { 
            [114051] = true,
            [1219480] = true,
        },
    },

    ["WARLOCK"] = {
        [265187] = true, 
        [205180] = true, 
        [111685] = true, 
        [442726] = true, 
        [1257052] = true, 
    },

    ["WARRIOR"] = {
        [107574] = true, 
        [1719] = true, 
        [446035] = { 
            [227847] = true,
        },
    },
}

if Cell.isForever then
    PruneUnknownSpells(offensives)
end

function I.GetOffensives()
    return offensives
end

local builtInOffensives = {}
local customOffensives = {}

local function UpdateOffensives(id, trackByName)
    if trackByName then
        local name = F.GetSpellInfo(id)
        if name then
            builtInOffensives[name] = true
        end
    end
    builtInOffensives[id] = true
end

function I.UpdateOffensives(t)
    if type(t) ~= "table" then t = {["disabled"] = {}, ["custom"] = {}} end
    t["disabled"] = t["disabled"] or {}
    t["custom"] = t["custom"] or {}

    wipe(builtInOffensives)
    for class, spells in pairs(offensives) do
        for id, v in pairs(spells) do
            if not t["disabled"][id] then 
                if type(v) == "table" then
                    builtInOffensives[id] = true 
                    for subId, subTrackByName in pairs(v) do
                        UpdateOffensives(subId, subTrackByName)
                    end
                else
                    UpdateOffensives(id, v)
                end
            end
        end
    end

    wipe(customOffensives)
    for _, id in pairs(t["custom"]) do
        customOffensives[id] = true
    end
end

function I.IsOffensiveCooldown(name, id)
    if not F.IsValueNonSecret(name) or not F.IsValueNonSecret(id) then return end
    return builtInOffensives[name] or builtInOffensives[id] or customOffensives[id]
end

local function NumericKeysOf(...)
    local out = {}
    for i = 1, select("#", ...) do
        local src = select(i, ...)
        if type(src) == "table" then
            for k in pairs(src) do
                if type(k) == "number" then out[k] = true end
            end
        end
    end
    return out
end

function I.GetExternalSpellIDs()
    return NumericKeysOf(builtInExternals, customExternals)
end

function I.GetDefensiveSpellIDs()
    return NumericKeysOf(builtInDefensives, customDefensives)
end

function I.GetOffensiveSpellIDs()
    return NumericKeysOf(builtInOffensives, customOffensives)
end

function I.GetAllCooldownSpellIDs()
    return NumericKeysOf(builtInExternals, customExternals, builtInDefensives, customDefensives)
end

local tankActiveMitigations = {
    195181, 

    203819, 

    192081, 

    215479, 

    132403, 

    132404, 
}

local tankActiveMitigationNames = {}
for _, t in ipairs({
    {"DEATHKNIGHT", 195181}, 
    {"DEMONHUNTER", 203819}, 
    {"DRUID", 192081}, 
    {"MONK", 215479}, 
    {"PALADIN", 132403}, 
    {"WARRIOR", 132404}, 
}) do
    local name = F.GetSpellInfo(t[2])
    if name then
        tinsert(tankActiveMitigationNames, F.GetClassColorStr(t[1])..name.."|r")
    end
end

do
    local temp = {}
    for _, id in pairs(tankActiveMitigations) do
        temp[id] = true
    end
    tankActiveMitigations = temp
end

function I.IsTankActiveMitigation(spellId)
    if not F.IsValueNonSecret(spellId) then return end
    return tankActiveMitigations[spellId]
end

function I.GetTankActiveMitigationString()
    return table.concat(tankActiveMitigationNames, ", ").."."
end

local dispellable = {}

function I.CanDispel(dispelType)
    if not dispelType then return end
    return dispellable[dispelType]
end

local lastDispellable = ""
local function NotifyDispellable()
    local keys = {}
    for k, v in pairs(dispellable) do
        if v then keys[#keys + 1] = k end
    end
    table.sort(keys)
    local sig = table.concat(keys, ",")
    if sig ~= lastDispellable then
        lastDispellable = sig
        Cell.Fire("DispellableChanged")
    end
end

local dispelNodeIDs = {
        [102] = {["Curse"] = 82241, ["Poison"] = 82241},
        [103] = {["Curse"] = 82241, ["Poison"] = 82241},
        [104] = {["Curse"] = 82241, ["Poison"] = 82241},
        [105] = {["Curse"] = true, ["Magic"] = true, ["Poison"] = true},

        [1467] = {["Curse"] = 93294, ["Disease"] = 93294, ["Poison"] = {93306, 93294}, ["Bleed"] = 93294},
        [1468] = {["Curse"] = 93294, ["Disease"] = 93294, ["Magic"] = true, ["Poison"] = true, ["Bleed"] = 93294},
        [1473] = {["Curse"] = 93294, ["Disease"] = 93294, ["Poison"] = {93306, 93294}, ["Bleed"] = 93294},

        [62] = {["Curse"] = 62116},
        [63] = {["Curse"] = 62116},
        [64] = {["Curse"] = 62116},

        [268] = {["Disease"] = 101090, ["Poison"] = 101090},
        [269] = {["Disease"] = 101150, ["Poison"] = 101150},
        [270] = {["Disease"] = 101089, ["Magic"] = true, ["Poison"] = 101089},

        [65] = {["Disease"] = 81508, ["Magic"] = true, ["Poison"] = 81508, ["Bleed"] = 81616},
        [66] = {["Disease"] = 81507, ["Poison"] = 81507, ["Bleed"] = 81616},
        [70] = {["Disease"] = 81507, ["Poison"] = 81507, ["Bleed"] = 81616},

        [256] = {["Disease"] = 82705, ["Magic"] = true},
        [257] = {["Disease"] = 82705, ["Magic"] = true},
        [258] = {["Disease"] = 82704, ["Magic"] = 82699},

        [262] = {["Curse"] = 103608, ["Poison"] = 103599},
        [263] = {["Curse"] = 103608, ["Poison"] = 103599},
        [264] = {["Curse"] = 81073, ["Magic"] = true, ["Poison"] = 103599},

}

local eventFrame = CreateFrame("Frame")

if Cell.isForever then
    local FOREVER_DISPELS = {
        ["PRIEST"]  = { ["Magic"] = {527, 988}, ["Disease"] = {528, 552} },
        ["PALADIN"] = { ["Magic"] = {4987}, ["Poison"] = {1152, 4987}, ["Disease"] = {1152, 4987} },
        ["DRUID"]   = { ["Curse"] = {2782}, ["Poison"] = {8946, 2893} },
        ["SHAMAN"]  = { ["Poison"] = {526}, ["Disease"] = {2870} },
        ["MAGE"]    = { ["Curse"] = {475} },
    }
    local DEVOUR_MAGIC = {19505, 19731, 19734, 19736, 27276, 27277}
    local playerClass = UnitClassBase("player")

    local function Known(spellId, isPet)
        if isPet then return IsSpellKnown(spellId, true) end
        if IsPlayerSpell and IsPlayerSpell(spellId) then return true end
        return IsSpellKnown(spellId)
    end

    local function UpdateDispellable()
        wipe(dispellable)
        local t = FOREVER_DISPELS[playerClass]
        if t then
            for dispelType, ids in pairs(t) do
                for _, id in ipairs(ids) do
                    if Known(id) then
                        dispellable[dispelType] = true
                        break
                    end
                end
            end
        elseif playerClass == "WARLOCK" then
            for _, id in ipairs(DEVOUR_MAGIC) do
                if Known(id, true) then
                    dispellable["Magic"] = true
                    break
                end
            end
        end
        NotifyDispellable()
    end

    local timer
    eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
    eventFrame:RegisterEvent("SPELLS_CHANGED")
    if playerClass == "WARLOCK" then
        eventFrame:RegisterEvent("UNIT_PET")
    end
    eventFrame:SetScript("OnEvent", function(self, event, unit)
        if event == "UNIT_PET" and unit ~= "player" then return end
        if timer then timer:Cancel() end
        timer = C_Timer.NewTimer(1, UpdateDispellable)
    end)

elseif UnitClassBase("player") == "WARLOCK" then
    eventFrame:RegisterEvent("UNIT_PET")

    local timer
    eventFrame:SetScript("OnEvent", function(self, event, unit)
        if unit ~= "player" then return end

        if timer then
            timer:Cancel()
        end
        timer = C_Timer.NewTimer(1, function()
            dispellable["Magic"] = IsSpellKnown(89808, true)
            NotifyDispellable()
        end)

    end)
else
    eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
    eventFrame:RegisterEvent("TRAIT_CONFIG_UPDATED")

    local function UpdateDispellable()
        wipe(dispellable)
        local activeConfigID = C_ClassTalents.GetActiveConfigID()
        if activeConfigID and dispelNodeIDs[Cell.vars.playerSpecID] then
            for dispelType, value in pairs(dispelNodeIDs[Cell.vars.playerSpecID]) do
                if type(value) == "boolean" then
                    dispellable[dispelType] = value
                elseif type(value) == "table" then 
                    for _, v in pairs(value) do
                        local nodeInfo = C_Traits.GetNodeInfo(activeConfigID, v)
                        if nodeInfo and nodeInfo.activeRank ~= 0 then
                            dispellable[dispelType] = true
                            break
                        end
                    end
                else 
                    local nodeInfo = C_Traits.GetNodeInfo(activeConfigID, value)
                    if nodeInfo and nodeInfo.activeRank ~= 0 then
                        dispellable[dispelType] = true
                    end
                end
            end
        end

        NotifyDispellable()
    end

    local timer

    eventFrame:SetScript("OnEvent", function(self, event)
        if event == "PLAYER_ENTERING_WORLD" then
            eventFrame:UnregisterEvent("PLAYER_ENTERING_WORLD")
        end

        if timer then timer:Cancel() end
        timer = C_Timer.NewTimer(1, UpdateDispellable)
    end)

    Cell.RegisterCallback("SpecChanged", "Dispellable_SpecChanged", function()
        if timer then timer:Cancel() end
        timer = C_Timer.NewTimer(1, UpdateDispellable)
    end)
end

local drinks = {
    170906, 
    167152, 
    430, 
    43182, 
    172786, 
    308433, 
    369162, 
    456574, 
    461063, 
}

do
    local temp = {}
    for _, id in pairs(drinks) do
        local name = F.GetSpellInfo(id)
        if name then
            temp[name] = true
        end
    end
    drinks = temp
end

function I.IsDrinking(name)
    if not F.IsValueNonSecret(name) then return end
    return drinks[name]
end

function I.HasDrinkAura(unit)
    if not unit then return nil end
    if Cell.isMidnight and F.IsAuraRestricted() then return nil end
    for name in pairs(drinks) do
        if F.FindAuraByName(unit, "BUFF", name) then return true end
    end
    return false
end

local spells =  {
    8936, 
    774, 
    155777, 
    33763, 
    188550, 
    48438, 
    102351, 
    102352, 
    391891, 
    145205, 
    383193, 
    439530, 
    474754, 
    29166, 

    363502, 
    370889, 
    364343, 
    355941, 
    376788, 
    366155, 
    367364, 
    373862, 
    378001, 
    373267, 
    395296, 
    395152, 
    360827, 
    410089, 
    406732, 
    406789, 
    445740, 
    409895, 
    409678, 
    1291636, 
    410263, 
    410686, 
    413984, 

    119611, 
    124682, 
    325209, 
    406139, 
    406220, 
    450769, 
    450805, 
    467281, 
    115175, 
    1292922, 

    53563, 
    223306, 
    148039, 
    156910, 
    200025, 
    287280, 
    156322, 
    431381, 
    388013, 
    388007, 
    388010, 
    388011, 
    200654, 
    1244893, 
    1245369, 
    1241717, 
    432496, 
    432502, 

    139, 
    200829, 
    41635, 
    17, 
    194384, 
    77489, 
    372847, 
    1253593, 
    1300009, 
    453846, 

    974, 
    383648, 
    61295, 
    382024, 
    375986, 
    207400, 
    444490, 
}

if Cell.isForever then
    local temp = {}
    for _, id in ipairs(spells) do
        if F.GetSpellInfo(id) then
            tinsert(temp, id)
        end
    end
    spells = temp
end

function I.GetDefaultHealerSpells()
    return spells
end

function I.NewHealersIndicator(indicatorName)
    return {
        ["name"] = "Healers",
        ["nameKey"] = "Healers",
        ["indicatorName"] = indicatorName,
        ["type"] = "icons",
        ["enabled"] = true,
        ["position"] = {"TOPRIGHT", "button", "TOPRIGHT", 0, 3},
        ["frameLevel"] = 5,
        ["size"] = {17, 17},
        ["num"] = 5,
        ["numPerLine"] = 5,
        ["orientation"] = "right-to-left",
        ["spacing"] = {1, 1}, 
        ["font"] = {
            {"Cell ".._G.DEFAULT, 8, "Outline", false, "TOP", 0, 5, {1, 1, 1}},
            {"Cell ".._G.DEFAULT, 11, "Outline", false, "CENTER", 0, 0, {1, 1, 1}},
        },
        ["showStack"] = true,
        ["showDuration"] = 60, 
        ["showAnimation"] = true,
        ["glowOptions"] = {"Normal", {0.95, 0.95, 0.32, 1}},
        ["glowTiming"] = "none",
        ["auraType"] = "buff",
        ["castBy"] = "me",
        ["auras"] = F.Copy(spells),
    }
end

function F.FirstRun()
    local icons = "\n\n"
    for i, id in pairs(spells) do
        local icon = select(2, F.GetSpellInfo(id))
        if icon then
            icons = icons .. "|T"..icon..":0|t"
            if i % 11 == 0 then
                icons = icons .. "\n"
            end
        end
    end

    local popup = Cell.CreateConfirmPopup(Cell.frames.anchorFrame, 200, L["Would you like Cell to create a \"Healers\" indicator (icons)?"]..icons, function(self)
        local currentLayoutTable = Cell.vars.currentLayoutTable

        local last = #currentLayoutTable["indicators"]
        local indicatorName 
        if currentLayoutTable["indicators"][last]["type"] == "built-in" then
            indicatorName = "indicator1"
        else
            indicatorName = "indicator"..(tonumber(strmatch(currentLayoutTable["indicators"][last]["indicatorName"], "%d+"))+1)
        end

        tinsert(currentLayoutTable["indicators"], I.NewHealersIndicator(indicatorName))
        Cell.Fire("UpdateIndicators", Cell.vars.currentLayout, indicatorName, "create", currentLayoutTable["indicators"][last+1])
        F.ReloadIndicatorList()
    end)
    popup:SetPoint("TOPLEFT")
    popup:Show()
end




local targetedSpells = {
    451971, 
    451224, 
    451364, 
    451261, 
    449444, 
    450100, 

    106823, 
    106841, 

    211473, 
    193092, 
    193659, 
    192018, 
    196838, 

    454438, 
    272571, 
    257063, 
    256709, 
    263628, 
    1215411, 
    291928, 
    292264, 
    285152, 

    320788, 
    320596, 
    338606, 
    343556, 
    333479, 
    344496, 
    319941, 
    325535, 
    326829, 
    338003, 
    1235766, 
    1237071, 
    322936, 
    323057, 
    321828, 
    322614, 
    463248, 
    463217, 
    320132, 
    332234, 
    334053, 
    317963, 
    319713, 
    324079, 
    333861, 
    342675, 
    320644, 
    323515, 
    1217138, 
    356924, 
    356666, 
    352796, 
    357512, 
    347903, 
    354297, 
    353836, 
    1240912, 
    350916, 
    350101, 
    355477, 
    355225, 
    356843, 

    375870, 
    395906, 
    372158, 
    372056, 
    375580, 
    376276, 
    401022, 
    407790, 
    418637, 
    372858, 
    381512, 
    374533, 
    377018, 
    381444, 
    373912, 
    374789, 
    372222, 
    384978, 
    391136, 
    376827, 
    376829, 
    375937, 
    375929, 
    376644, 
    376865, 
    382836, 

    424420, 
    424414, 
    427583, 
    447270, 
    448515, 
    424421, 
    444743, 
    427357, 
    462859, 
    439506, 
    434786, 
    438471, 
    429545, 
    424888, 
    459210, 
    428711, 
    431491, 
    451119, 
    431303, 
    431333, 
    451107, 
    459524, 
    421277, 
    427011, 
    422245, 
    422116, 
    432229, 
    439031, 
    436592, 
    440134, 
    445457, 
    430109, 
    430238, 
    474031, 
    430805, 
    1213805, 
    465595, 
    468631, 
    459779, 
    459799, 
    473690, 
    473351, 
    469478, 
    466190, 
    1214468, 
    1229474, 
    1235368, 
    1229510, 
    1222815, 
    1221483, 
    1219482, 
    1226111, 
}

function I.GetDefaultTargetedSpellsList()
    if Cell.isForever then return {} end
    return targetedSpells
end

function I.GetDefaultTargetedSpellsGlow()
    return {"Pixel", {0.95,0.95,0.32,1}, 9, 0.25, 8, 2}
end

local actions = {
    {
        6262, 
        {"A", {0.4, 1, 0}},
    },
    {
        1234768, 
        {"A", {1, 0.1, 0.1}},
    },
    {
        1236616, 
        {"C3", {1, 1, 0}},
    },
    {
        1295247, 
        {"A", {1, 0.1, 0.1}},
    },
    {
        1236648, 
        {"D", {0.2, 0.55, 1}},
    },
    {
        1263074, 
        {"A", {1, 0.4, 0.4}},
    },
    {
        1239479, 
        {"D", {0.6, 0.3, 1}},
    },
    {
        1236590, 
        {"B", {0.3, 1, 0.75}},
    },
    {
        1295132, 
        {"C3", {0.3, 0.85, 1}},
    },
    {
        1236998, 
        {"C3", {0.6, 0.2667, 1}},
    },
    {
        1262857, 
        {"A", {1, 0.1, 0.1}},
    },
    {
        1236994, 
        {"C3", {0.85, 0.35, 1}},
    },
}


function I.GetDefaultActions()
    if Cell.isForever then return {} end
    return actions
end

function I.ConvertActions(db)
    local temp = {}
    for _, t in pairs(db) do
        temp[t[1]] = t[2]
    end
    return temp
end

local crowdControls = { 
    ["DEATHKNIGHT"] = {
        [47476] = true, 
        [91800] = true, 
        [207167] = true, 
        [210128] = true, 
        [221562] = true, 
        [287254] = false, 
        [377048] = true, 
    },

    ["DEMONHUNTER"] = {
        [179057] = true, 
        [205630] = true, 
        [204490] = true, 
        [207684] = true, 
        [211881] = true, 
        [217832] = true, 
    },

    ["DRUID"] = {
        [99] = true, 
        [2637] = true, 
        [5211] = true, 
        [22570] = true, 
        [33786] = true, 
        [81261] = true, 
        [127797] = true, 
        [163505] = false, 
        [209749] = true, 
        [202244] = true, 
        [410065] = false, 
    },

    ["EVOKER"] = {
        [360806] = true, 
        [372245] = true, 
        [408544] = true, 
    },

    ["HUNTER"] = {
        [1513] = true, 
        [3355] = true, 
        [24394] = true, 
        [117526] = true, 
        [213691] = true, 
        [357021] = false, 
        [407032] = true, 
    },

    ["MAGE"] = {
        [118] = true, 
        [31661] = true, 
        [82691] = true, 
        [383121] = true, 
        [389831] = false, 
    },

    ["MONK"] = {
        [115078] = true, 
        [119381] = true, 
        [198909] = true, 
        [202274] = true, 
        [202346] = true, 
        [233759] = true, 
    },

    ["PALADIN"] = {
        [853] = true, 
        [10326] = true, 
        [20066] = true, 
        [105421] = true, 
        [234299] = true, 
        [255941] = false, 
    },

    ["PRIEST"] = {
        [605] = true, 
        [8122] = true, 
        [9484] = true, 
        [15487] = true, 
        [64044] = true, 
        [88625] = true, 
    },

    ["ROGUE"] = {
        [408] = true, 
        [1776] = true, 
        [1833] = true, 
        [2094] = true, 
        [6770] = true, 
        [207777] = true, 
        [212183] = true, 
    },

    ["SHAMAN"] = {
        [51514] = true, 
        [77505] = true, 
        [118345] = true, 
        [118905] = true, 
        [197214] = true, 
        [305485] = true, 
    },

    ["WARLOCK"] = {
        [710] = true, 
        [5484] = true, 
        [5782] = true, 
        [6358] = true, 
        [6789] = true, 
        [22703] = true, 
        [30283] = true, 
        [89766] = true, 
        [196364] = false, 
        [213688] = true, 
    },

    ["WARRIOR"] = {
        [5246] = true, 
        [132168] = true, 
        [132169] = true, 
        [236077] = true, 
    },

    ["UNCATEGORIZED"] = {
        [20549] = true, 
        [107079] = true, 
        [255723] = true, 
        [287712] = true, 
    }
}

function I.GetCrowdControls()
    return crowdControls
end

local builtInCrowdControls = {}
local customCrowdControls = {}

function I.UpdateCrowdControls(t)
    wipe(builtInCrowdControls)
    for class, spells in pairs(crowdControls) do
        for id, trackByName in pairs(spells) do
            if not t["disabled"][id] then 
                if trackByName then
                    local name = F.GetSpellInfo(id)
                    if name then
                        builtInCrowdControls[name] = true
                    end
                else
                    builtInCrowdControls[id] = true
                end
            end
        end
    end

    wipe(customCrowdControls)
    for _, id in pairs(t["custom"]) do
        local name = F.GetSpellInfo(id)
        if name then
            customCrowdControls[name] = true
        end
    end
end

function I.IsCrowdControls(name, id)
    if not F.IsValueNonSecret(name) or not F.IsValueNonSecret(id) then return end
    return builtInCrowdControls[name] or builtInCrowdControls[id] or customCrowdControls[name]
end
