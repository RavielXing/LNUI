if select(4, GetBuildInfo()) < 110207  then
    return
end

local BtWQuests = BtWQuests
local Database = BtWQuests.Database
local L = BtWQuests.L
local EXPANSION_ID = BtWQuests.Constant.Expansions.TheWarWithin
local Chain = BtWQuests.Constant.Chain.TheWarWithin.TheWarning
local CATEGORY_ID_1 = BtWQuests.Constant.Category.TheWarWithin.VisionsOfAShadowedSun
local ACHIEVEMENT_ID_1 = 42299 
local CATEGORY_ID_2 = BtWQuests.Constant.Category.TheWarWithin.Lorewalking

local LEVEL_RANGE = {80, 80}

Chain.RadiantVisions = 110801
Chain.AMeetingwithMinnda = 110802
Chain.PathsForward = 110803
Chain.LorewalkingBladesBane = 110810
Chain.LorewalkingTheLichKing = 110811
Chain.LorewalkingEtherealWisdom = 110812
Chain.LorewalkingTheElvesOfQuelthalas = 110813
Chain.TheWarWithinRecap = 110820

Database:AddChain(Chain.RadiantVisions, {
    name = BtWQuests_GetAchievementCriteriaNameDelayed(ACHIEVEMENT_ID_1, 1),
    questline = 5707,
    expansion = EXPANSION_ID,
    category = CATEGORY_ID_1,
    range = LEVEL_RANGE,
    prerequisites = {
        {
            type = "level",
            level = 80,
        },
    },
    active = {
        type = "quest",
        id = 92405,
        status = {'active', 'completed'}
    },
    completed = {
        type = "quest",
        id = 85002,
    },
    items = {
        {
            type = "npc",
            id = 250839,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 92405,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 84996,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 84997,
            x = 0,
            connections = {
                1, 2, 
            },
        },
        { 
            type = "quest",
            id = 84998,
            x = -1,
            connections = {
                2, 
            },
        },
        { 
            type = "quest",
            id = 85001,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85002,
            x = 0,
        },
    }
})
Database:AddChain(Chain.AMeetingwithMinnda, {
    name = BtWQuests_GetAchievementCriteriaNameDelayed(ACHIEVEMENT_ID_1, 2),
    questline = 5708,
    expansion = EXPANSION_ID,
    category = CATEGORY_ID_1,
    range = LEVEL_RANGE,
    prerequisites = {
        {
            type = "level",
            level = 80,
        },
        {
            type = "chain",
            id = Chain.RadiantVisions,
        },
    },
    active = {
        type = "quest",
        id = 85011,
        status = {'active', 'completed'}
    },
    completed = {
        type = "quest",
        id = 85214,
    },
    items = {
        {
            type = "npc",
            id = 231266,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85011,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85804,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85151,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85155,
            x = 0,
            connections = {
                1, 2, 
            },
        },
        { 
            type = "quest",
            id = 85184,
            x = -1,
            connections = {
                2, 
            },
        },
        { 
            type = "quest",
            id = 85185,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85186,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85196,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85212,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85213,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85214,
            x = 0,
        },
    }
})
Database:AddChain(Chain.PathsForward, {
    name = BtWQuests_GetAchievementCriteriaNameDelayed(ACHIEVEMENT_ID_1, 3),
    questline = 5706,
    expansion = EXPANSION_ID,
    category = CATEGORY_ID_1,
    range = LEVEL_RANGE,
    prerequisites = {
        {
            type = "level",
            level = 80,
        },
        {
            type = "chain",
            id = Chain.RadiantVisions,
            lowPriority = true,
        },
        {
            type = "chain",
            id = Chain.AMeetingwithMinnda,
        },
    },
    active = {
        type = "quest",
        id = 84935,
        status = {'active', 'completed'}
    },
    completed = {
        type = "quest",
        id = 84949,
    },
    items = {
        {
            type = "npc",
            id = 231030,
            x = 0,
            connections = {
                1, 2, 
            },
        },
        { 
            type = "quest",
            id = 84935,
            x = -1,
            connections = {
                2, 
            },
        },
        { 
            type = "quest",
            id = 84936,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 84937,
            x = 0,
            connections = {
                1, 2, 
            },
        },
        { 
            type = "quest",
            id = 84938,
            x = -1,
            connections = {
                2, 
            },
        },
        { 
            type = "quest",
            id = 84939,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 84942,
            x = 0,
            connections = {
                1, 2, 
            },
        },
        { 
            type = "quest",
            id = 84943,
            x = -1,
            connections = {
                2, 
            },
        },
        { 
            type = "quest",
            id = 84944,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 84945,
            x = 0,
            connections = {
                1, 2, 
            },
        },
        { 
            type = "quest",
            id = 84947,
            x = -1,
            connections = {
                2, 
            },
        },
        { 
            type = "quest",
            id = 84946,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 84949,
            x = 0,
        },
    }
})

Database:AddCategory(CATEGORY_ID_1, {
    name = BtWQuests_GetAchievementName(ACHIEVEMENT_ID_1),
    expansion = EXPANSION_ID,
    items = {
        {
            type = "chain",
            id = Chain.RadiantVisions,
        },
        {
            type = "chain",
            id = Chain.AMeetingwithMinnda,
        },
        {
            type = "chain",
            id = Chain.PathsForward,
        },
    },
})


Database:AddChain(Chain.LorewalkingBladesBane, {
    name = BtWQuests_GetAchievementName(42188), 
    expansion = EXPANSION_ID,
    category = CATEGORY_ID_2,
    range = LEVEL_RANGE,
    prerequisites = {
        {
            type = "level",
            level = 80,
        },
    },
    active = {
        type = "quest",
        id = 84371,
        status = {'active', 'completed'}
    },
    completed = {
        type = "achievement",
        id = 42188,
    },
    items = {
        {
            type = "npc",
            id = 230246,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 84371,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 84779,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 84782,
            x = 0,
            connections = {
                1, 2, 
            },
        },
        { 
            type = "quest",
            id = 85871,
            x = -1,
            connections = {
                2, 
            },
        },
        { 
            type = "quest",
            id = 84784,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 84789,
            x = 0,
        },
    }
})
Database:AddChain(Chain.LorewalkingTheLichKing, {
    name = BtWQuests_GetAchievementName(42189), 
    expansion = EXPANSION_ID,
    category = CATEGORY_ID_2,
    range = LEVEL_RANGE,
    prerequisites = {
        {
            type = "level",
            level = 80,
        },
    },
    active = {
        type = "quest",
        id = 85884,
        status = {'active', 'completed'}
    },
    completed = {
        type = "achievement",
        id = 42189,
    },
    items = {
        {
            type = "npc",
            id = 230246,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85884,
            breadcrumb = true,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85862,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85884,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 85862,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 12291,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 12301,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 12305,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 12478,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85884,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 12478,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85885,
            breadcrumb = true,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85875,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85885,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 85875,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85878,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85885,
            active = { 
                type = "quest",
                id = 85878,
            },
            x = 0,
        },
    }
})
Database:AddChain(Chain.LorewalkingEtherealWisdom, {
    name = BtWQuests_GetAchievementName(42187), 
    expansion = EXPANSION_ID,
    category = CATEGORY_ID_2,
    range = LEVEL_RANGE,
    prerequisites = {
        {
            type = "level",
            level = 80,
        },
    },
    active = {
        type = "quest",
        id = 85027,
        status = {'active', 'completed'}
    },
    completed = {
        type = "achievement",
        id = 42187,
    },
    items = {
        {
            type = "npc",
            id = 230246,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85027,
            breadcrumb = true,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 10339,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 10384,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 10385,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 10406,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 10408,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85027,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 10408,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 10437,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 10439,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85027,
            active = { 
                type = "quest",
                id = 10439,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85029,
            breadcrumb = true,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 47203,
            x = 0,
            connections = {
                1, 2, 
            },
        },
        { 
            type = "quest",
            id = 47217,
            x = -1,
            connections = {
                2, 
            },
        },
        { 
            type = "quest",
            id = 47218,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 47219,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85029,
            active = { 
                type = "quest",
                id = 47219,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85028,
            breadcrumb = true,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 63976,
            x = 0,
            connections = {
                1, 2, 
            },
        },
        { 
            type = "quest",
            id = 63977,
            x = -1,
            connections = {
                2, 
            },
        },
        { 
            type = "quest",
            id = 63979,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 63980,
            breadcrumb = true,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 63982,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 63983,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 63984,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 63985,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85028,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 63985,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 63855,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 63895,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85028,
            active = { 
                type = "quest",
                id = 63895,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85035,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85036,
            x = 0,
        },
    }
})
Database:AddChain(Chain.LorewalkingTheElvesOfQuelthalas, {
    name = BtWQuests_GetAchievementName(61467), 
    expansion = EXPANSION_ID,
    category = CATEGORY_ID_2,
    range = LEVEL_RANGE,
    prerequisites = {
        {
            type = "level",
            level = 80,
        },
    },
    active = {
        type = "quest",
        id = 85252,
        status = {'active', 'completed'}
    },
    completed = {
        type = "achievement",
        id = 61467,
    },
    items = {
        {
            type = "npc",
            id = 230246,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85252,
            breadcrumb = true,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 53882,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 53735,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 53737,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 54096,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85252,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 54096,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85254,
            breadcrumb = true,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 49354,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85254,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 49354,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 49787,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 48962,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85254,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 48962,
            },
            x = 0,
        },
    }
})

Database:AddCategory(CATEGORY_ID_2, {
    name = { 
        type = "quest",
        id = 90705,
    },
    expansion = EXPANSION_ID,
    items = {
        {
            type = "chain",
            id = Chain.LorewalkingBladesBane,
        },
        {
            type = "chain",
            id = Chain.LorewalkingTheLichKing,
        },
        {
            type = "chain",
            id = Chain.LorewalkingEtherealWisdom,
        },
        {
            type = "chain",
            id = Chain.LorewalkingTheElvesOfQuelthalas,
        },
    },
})

Database:AddChain(Chain.TheWarWithinRecap, {
    name = "The War Within Recap",
    expansion = EXPANSION_ID,
    range = LEVEL_RANGE,
    prerequisites = {
        {
            type = "level",
            level = 80,
        },
    },
    active = {
        type = "quest",
        id = 91843,
        status = {'active', 'completed'}
    },
    completed = {
        type = "achievement",
        id = 61467,
    },
    items = {
        {
            type = "npc",
            id = 248948,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91843,
            breadcrumb = true,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91864,
            breadcrumb = true,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 79105,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 79106,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 80321,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78529,
            x = 0,
            connections = {
                1, 2, 3, 
            },
        },
        {
            type = "npc",
            id = 211993,
            x = -2,
            connections = {
                3, 
            },
        },
        {
            variations = {
                { 
                    type = "quest",
                    id = 83548,
                    restrictions = { 
                        type = "quest",
                        id = 83548,
                        status = { "active", "completed", },
                    },
                },
                {
                    type = "npc",
                    id = 211994,
                },
            },
            connections = {
                3, 
            },
        },
        {
            variations = {
                { 
                    type = "quest",
                    id = 80334,
                    restrictions = { 
                        type = "quest",
                        id = 80334,
                        status = { "active", "completed", },
                    },
                },
                {
                    type = "npc",
                    id = 223166,
                },
            },
            connections = {
                3, 
            },
        },
        { 
            type = "quest",
            id = 78531,
            x = -2,
            connections = {
                3, 
            },
        },
        { 
            type = "quest",
            id = 78530,
            connections = {
                2, 
            },
        },
        { 
            type = "quest",
            id = 78532,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78533,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91864,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 78533,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78459,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78461,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78462,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91864,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 78462,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 80022,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91864,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 80022,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78544,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78545,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78546,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 80434,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78837,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91864,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 78837,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78704,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78705,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78706,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91864,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 78706,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78761,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91864,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 78761,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91868,
            breadcrumb = true,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78658,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78659,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91868,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 78659,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78671,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91868,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 78671,
            },
            x = 0,
            connections = {
                1, 2, 
            },
        },
        { 
            type = "quest",
            id = 78620,
            x = -1,
            connections = {
                2, 
            },
        },
        { 
            type = "quest",
            id = 78621,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78624,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91868,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 78624,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78630,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91868,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 78630,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78348,
            x = 0,
            connections = {
                1, 2, 
            },
        },
        { 
            type = "quest",
            id = 78353,
            x = -1,
            connections = {
                2, 
            },
        },
        { 
            type = "quest",
            id = 78352,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91868,
            breadcrumb = true,
            active = {
                type = "quest",
                ids = {
                    78353, 78352, 
                },
                count = 2,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78226,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78228,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91868,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 78228,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78244,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91868,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 78244,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 79156,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91868,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 79156,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 78948,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 83503,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91868,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 83503,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91871,
            breadcrumb = true,
            x = 0,
            connections = {
                1, 2, 
            },
        },
        { 
            type = "quest",
            id = 83126,
            x = -1,
            connections = {
                2, 
            },
        },
        { 
            type = "quest",
            id = 85449,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85450,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 83127,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 83128,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 83129,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91871,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 83129,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 84967,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 93979,
            breadcrumb = true,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91871,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 93979,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 86495,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 84856,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 84857,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91871,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 84857,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 84862,
            x = 0,
            connections = {
                1, 2, 3, 
            },
        },
        { 
            type = "quest",
            id = 84864,
            x = -2,
            connections = {
                3, 
            },
        },
        { 
            type = "quest",
            id = 84865,
            connections = {
                2, 
            },
        },
        { 
            type = "quest",
            id = 84863,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 84866,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 86946,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 90517,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91871,
            breadcrumb = true,
            active = { 
                type = "quest",
                id = 90517,
            },
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 85037,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 86820,
            x = 0,
            connections = {
                1, 
            },
        },
        { 
            type = "quest",
            id = 91871,
            active = { 
                type = "quest",
                id = 86820,
            },
            x = 0,
        },
    }
})

BtWQuestsDatabase:AddExpansionItems(EXPANSION_ID, {
    {
        type = "category",
        id = CATEGORY_ID_1,
    },
    {
        type = "category",
        id = CATEGORY_ID_2,
    }
})

BtWQuestsDatabase:AddQuestItemsForChain(Chain.RadiantVisions)
BtWQuestsDatabase:AddQuestItemsForChain(Chain.AMeetingwithMinnda)
BtWQuestsDatabase:AddQuestItemsForChain(Chain.PathsForward)


