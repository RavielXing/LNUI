local _, Cell = ...
local L = Cell.L
local F = Cell.funcs

local defaultSpells = {
    ["DEATHKNIGHT"] = {
        ["common"] = {
            61999, 
            47541, 
        },
    },

    ["DEMONHUNTER"] = {
    },

    ["DRUID"] = {
        ["common"] = {
            1126, 
            20484, 
            50769, 
            8936, 
            "774C", 
            "102401C", 
            "29166C", 
            "48438C", 
            "474750C", 
        },
        [102] = {
            "2782C", 
            "305497P", 
        },
        [103] = {
            "2782C", 
            "391888S", 
            "305497P", 
        },
        [104] = {
            "2782C", 
        },
        [105] = {
            212040, 
            88423, 
            "33763S", 
            "102342S", 
            "18562S", 
            "102693H", 
            "305497P", 
            "474149P", 
            "473919P", 
        },
    },

    ["EVOKER"] = {
        ["common"] = {
            364342, 
            361227, 
            361469, 
            355913, 
            "360995C", 
            "374251C", 
            "369459C", 
            "370665C", 
            "406732C", 
            "378441P", 
        },
        [1467] = {
            "365585C", 
        },
        [1468] = {
            361178, 
            360823, 
            "364343S", 
            "366155S", 
            "357170S", 
        },
        [1473] = {
            "365585C", 
            "360827S", 
            "409311S", 
            "408233S", 
            "412710S", 
        }
    },

    ["HUNTER"] = {
        ["common"] = {
            "34477C", 
            53271, 
            "248518P", 
            "53480P", 
        },
        [253] = {
            90361, 
        },
        [255] = {
            "212640P", 
        },
    },

    ["MAGE"] = {
        ["common"] = {
            1459, 
            130, 
            "475C", 
        },
    },

    ["MONK"] = {
        ["common"] = {
            115178, 
            116670, 
            "115175C", 
            "115098C", 
            "116841C", 
        },
        [268] = {
            "218164C", 
        },
        [269] = {
            "218164C", 
        },
        [270] = {
            212051, 
            115450, 
            "124682S", 
            "115151S", 
            "116849S", 
            "124081S", 
            "399491S" 
        },
    },

    ["PALADIN"] = {
        ["common"] = {
            7328, 
            391054, 
            19750, 
            85673, 
            304971, 
            "633C", 
            "1044C", 
            "6940C", 
            "1022C", 
        },
        [65] = {
            212056, 
            4987, 
            53563, 
            "20473S", 
            "82326S", 
            "223306S", 
            "114165S", 
            "183998S", 
            "156910S", 
            "200025S", 
            "432459H", 
            "156322H", 
            "148039P", 
        },
        [66] = {
            "213644C", 
            "204018S", 
            "228049P", 
            "432459H", 
        },
        [70] = {
            "213644C", 
            "210256P", 
            "156322H", 
        },
    },

    ["PRIEST"] = {
        ["common"] = {
            21562, 
            2006, 
            1706, 
            17, 
            2061, 
            2096, 
            "73325C", 
            "10060C", 
        },
        [256] = {
            212036, 
            527, 
            47540, 
            "200829S", 
            "194509S", 
            "33206S", 
            "47536S", 
            "62618S", 
        },
        [257] = {
            212036, 
            527, 
            2060, 
            "33076S", 
            "2050S", 
            "34861S", 
            "596S", 
            "47788S", 
            "204883S", 
            "64843S", 
            "200183S", 
            "289666P", 
            "213610P", 
            "197268P", 
        },
        [258] = {
            "213634C", 
        },
    },

    ["ROGUE"] = {
        ["common"] = {
            "57934C", 
            "36554C", 
        },
    },

    ["SHAMAN"] = {
        ["common"] = {
            462854, 
            2008, 
            546, 
            "1064C", 
            "974C", 
            "51490C", 
        },
        [262] = {
            "51886C", 
        },
        [263] = {
            "51886C", 
        },
        [264] = {
            212048, 
            77130, 
            "61295S", 
            "77472S", 
            "73685S", 
        },
    },

    ["WARLOCK"] = {
        ["common"] = {
            20707, 
            89808, 
            5697, 
        },
    },

    ["WARRIOR"] = {
        ["common"] = {
            "3411C", 
        },
        [73] = {
            "213871P", 
        },
    },
}

local foreverSpells = {
    ["DRUID"] = {
        29166, 
        774, 
        8936, 
        5185, 
        8946, 
        2893, 
        2782, 
        20484, 
        1126, 
        21849, 
    },
    ["MAGE"] = {
        475, 
        130, 
        1008, 
        604, 
        1459, 
        23028, 
    },
    ["PALADIN"] = {
        635, 
        19750, 
        633, 
        "20473T", 
        1044, 
        1038, 
        6940, 
        1022, 
        4987, 
        1152, 
        7328, 
        19752, 
        20217, 
        25898, 
        19740, 
        25782, 
        19742, 
        25894, 
        "20911T", 
        "25899T", 
    },
    ["PRIEST"] = {
        17, 
        2061, 
        2050, 
        2054, 
        2060, 
        139, 
        596, 
        527, 
        552, 
        528, 
        2006, 
        "10060T", 
        1706, 
        6346, 
        1243, 
        21562, 
        14752, 
        27681, 
        976, 
        27683, 
        2096, 
    },
    ["SHAMAN"] = {
        8004, 
        331, 
        1064, 
        526, 
        2870, 
        2008, 
        546, 
        131, 
    },
    ["WARLOCK"] = {
        132, 
        5697, 
    },
}

function F.GetClickCastingSpellList(class, spec)
    local spells = defaultSpells[class]["common"] and F.Copy(defaultSpells[class]["common"]) or {}

    if spec and defaultSpells[class][spec] then
        for _, v in pairs(defaultSpells[class][spec]) do
            tinsert(spells, v)
        end
    end

    local seenNames
    if Cell.isForever then
        seenNames = {}
        if foreverSpells[class] then
            for _, v in ipairs(foreverSpells[class]) do
                tinsert(spells, v)
            end
        end
    end

    local invalid

    for i, v in pairs(spells) do
        local spellId, spellType

        if type(v) == "number" then
            spellId = v
        else 
            spellId, spellType = strmatch(v, "(%d+)(%a)")
            spellId = tonumber(spellId)
            spellType = L[spellType]
        end

        local name, icon = F.GetSpellInfo(spellId)
        local maxRank
        if name and seenNames then
            maxRank = F.GetMaxSpellRank(spellId)
            if seenNames[name] or maxRank == nil then
                name = nil
            else
                seenNames[name] = true
                if maxRank < 2 then maxRank = nil end
            end
        end
        if name then
            spells[i] = {icon, name, spellType, spellId, maxRank}
        else
            F.Debug("|cffff0000[INVALID]|r click-casting spell:", spellId)
            if not invalid then invalid = {} end
            tinsert(invalid, i)
        end
    end

    if invalid then
        for i = #invalid, 1, -1 do
            tremove(spells, invalid[i])
        end
    end

    return spells
end

local resurrections_for_dead = {
    61999, 

    20484, 
    50769, 
    212040, 

    361227, 
    361178, 

    115178, 
    212051, 

    391054, 
    7328, 
    212056, 

    2006, 
    212036, 

    2008, 
    212048, 

    20707, 
}

do
    local temp = {}
    for _, id in pairs(resurrections_for_dead) do
        local name = F.GetSpellInfo(id)
        if name then
            temp[name] = true
        end
    end
    resurrections_for_dead = temp
end

local spell_soulstone = F.GetSpellInfo(20707)
function F.IsSoulstone(spell)
    return spell == spell_soulstone
end

function F.IsResurrectionForDead(spell)
    return resurrections_for_dead[spell]
end

local resurrection_click_castings = {
    ["DEATHKNIGHT"] = {
        {"type-altR", "spell", 61999},
    },
    ["DRUID"] = {
        {"type-altR", "spell", 20484},
        {"type-shiftR", "spell", 50769},
    },
    ["EVOKER"] = {
        {"type-shiftR", "spell", 361227},
    },
    ["MONK"] = {
        {"type-shiftR", "spell", 115178},
    },
    ["PALADIN"] = {
        {"type-altR", "spell", 391054},
        {"type-shiftR", "spell", 7328},
    },
    ["PRIEST"] = {
        {"type-shiftR", "spell", 2006},
    },
    ["SHAMAN"] = {
        {"type-shiftR", "spell", 2008},
    },
    ["WARLOCK"] = {
        {"type-altR", "spell", 20707},
    },
}


if Cell.isForever then
    for _, t in pairs(resurrection_click_castings) do
        for i = #t, 1, -1 do
            if not F.GetSpellInfo(t[i][3]) then
                tremove(t, i)
            end
        end
    end
end

function F.GetResurrectionClickCastings(class)
    return resurrection_click_castings[class] or {}
end

local normalResurrection = {
    ["DRUID"] = {
        ["nospec:4"] = 50769, 
        ["spec:4"] = 212040, 
    },
    ["EVOKER"] = {
        ["nospec:2"] = 361227, 
        ["spec:2"] = 361178, 
    },
    ["MONK"] = {
        ["nospec:2"] = 115178, 
        ["spec:2"] = 212051, 
    },
    ["PALADIN"] = {
        ["nospec:1"] = 7328, 
        ["spec:1"] = 212056, 
    },
    ["PRIEST"] = {
        ["spec:3"] = 2006, 
        ["nospec:3"] = 212036, 
    },
    ["SHAMAN"] = {
        ["nospec:3"] = 2008, 
        ["spec:3"] = 212048, 
    },
}

do
    for class, t in pairs(normalResurrection) do
        for condition, spell in pairs(t) do
            t[condition] = F.GetSpellInfo(spell)
        end
    end
end

function F.GetNormalResurrection(class)
    return normalResurrection[class]
end

local combatResurrection = {
    ["DEATHKNIGHT"] = 61999,
    ["DRUID"] = 20484,
    ["PALADIN"] = 391054,
    ["WARLOCK"] = 20707,
}

do
    for class, spell in pairs(combatResurrection) do
        combatResurrection[class] = F.GetSpellInfo(spell)
    end
end

function F.GetCombatResurrection(class)
    return combatResurrection[class]
end
