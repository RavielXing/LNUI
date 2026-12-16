local SI, L = unpack((select(2, ...)))
local Module = SI:NewModule("Progress", "AceEvent-3.0")
local Tooltip = SI:GetModule("Tooltip")
local presets = {
  ["great-vault-raid"] = {
    type = "custom",
    index = 1,
    name = RAIDS,
    reset = "weekly",
    func = function(store, entry)
      wipe(store)

      if SI.playerLevel < SI.maxLevel then
        store.unlocked = false
      else
        store.unlocked = true
        local activities = C_WeeklyRewards.GetActivities(Enum.WeeklyRewardChestThresholdType.Raid)
        sort(activities, entry.activityCompare)

        for i, activityInfo in ipairs(activities) do
          if activityInfo.progress >= activityInfo.threshold then
            store[i] = activityInfo.level
          end
        end

        local rewardWaiting = C_WeeklyRewards.HasAvailableRewards() and C_WeeklyRewards.CanClaimRewards()
        store.rewardWaiting = rewardWaiting
      end
    end,

    showFunc = function(store, entry)

      if not store.unlocked then
        return
      end

      local text

      for index = 1, #store do
        if store[index] then
          text = (index > 1 and (text .. "||") or "") .. (entry.difficultyNames[store[index]] or GetDifficultyInfo(store[index]))
        end
      end

      if store.rewardWaiting then
        if not text then
          text = SI.questTurnin
        else
          text = text .. "(" .. SI.questTurnin .. ")"
        end
      end

      return text
    end,

    resetFunc = function(store)
      local unlocked = store.unlocked
      local rewardWaiting = not not store[1]
      wipe(store)
      store.unlocked = unlocked
      store.rewardWaiting = rewardWaiting
    end,

    activityCompare = function(left, right)
      return left.index < right.index
    end,

    difficultyNames = {
      [17] = "L",
      [14] = "N",
      [15] = "H",
      [16] = "M",
    },
  },
  ["great-vault-world"] = {
    type = "custom",
    index = 2,
    name = WORLD,
    reset = "weekly",
    func = function(store, entry)
      wipe(store)

      if SI.playerLevel < SI.maxLevel then
        store.unlocked = false
      else
        store.unlocked = true
        local activities = C_WeeklyRewards.GetActivities(Enum.WeeklyRewardChestThresholdType.World)
        sort(activities, entry.activityCompare)

        for i, activityInfo in ipairs(activities) do
          if activityInfo.progress >= activityInfo.threshold then
            store[i] = activityInfo.level
          end
        end

        local rewardWaiting = C_WeeklyRewards.HasAvailableRewards() and C_WeeklyRewards.CanClaimRewards()
        store.rewardWaiting = rewardWaiting
      end
    end,

    showFunc = function(store)

      if not store.unlocked then
        return
      end

      local text

      for index = 1, #store do
        if store[index] then
          text = (index > 1 and (text .. "||") or "") .. store[index]
        end
      end

      if store.rewardWaiting then
        if not text then
          text = SI.questTurnin
        else
          text = text .. "(" .. SI.questTurnin .. ")"
        end
      end

      return text
    end,

    resetFunc = function(store)
      local unlocked = store.unlocked
      local rewardWaiting = not not store[1]
      wipe(store)
      store.unlocked = unlocked
      store.rewardWaiting = rewardWaiting
    end,

    activityCompare = function(left, right)
      return left.index < right.index
    end,
  },
  ["call-to-delves"] = {
    type = "single",
    index = 3,
    name = L["A Call to Delves"],
    questID = 93595,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["delvers-bounty"] = {
    type = "single",
    index = 3.1,
    name = L["Delver's Bounty"],
    questID = 86371,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["the-world-awaits"] = {
    type = "single",
    index = 4,
    name = L["The World Awaits"],
    questID = 93605,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["emissary-of-war"] = {
    type = "single",
    index = 5,
    name = L["Emissary of War"],
    questID = 93598,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["call-to-battle"] = {
    type = "single",
    index = 6,
    name = L["A Call to Battle"],
    questID = 93593,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["brawl-weekly"] = {
    type = "single",
    index = 7,
    name = L["Brawl Weekly"],
    questID = 47148,
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["timewalking"] = {
    type = "any",
    index = 8,
    name = L["Timewalking Weekend Event"],
    questID = {
      93607,
      93608,
      93610,
      93611,
      93612,
      93613,
      93614,
      93627,
      93628,
      93497,
    },
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["bfa-island"] = {
    type = "any",
    expansion = 7,
    index = 1,
    name = ISLANDS_HEADER,
    questID = {
      53436,
      53435,
    },
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["bfa-horrific-vision"] = {
    type = "list",
    expansion = 7,
    index = 2,
    name = SPLASH_BATTLEFORAZEROTH_8_3_0_FEATURE1_TITLE,
    questID = {
      57848,
      57844,
      57847,
      57843,
      57846,
      57842,
      57845,
      57841,
    },
    unlockQuest = 58634,
    reset = "weekly",
    persists = false,
    questAbbr = {
      [57848] = "5 + 5",
      [57844] = "5 + 4",
      [57847] = "5 + 3",
      [57843] = "5 + 2",
      [57846] = "5 + 1",
      [57842] = "5 + 0",
      [57845] = "3 + 0",
      [57841] = "1 + 0",
    },
    progress = false,
    onlyOnOrCompleted = false,
    questName = {
      [57848] = L["Full Clear + 5 Masks"],
      [57844] = L["Full Clear + 4 Masks"],
      [57847] = L["Full Clear + 3 Masks"],
      [57843] = L["Full Clear + 2 Masks"],
      [57846] = L["Full Clear + 1 Mask"],
      [57842] = L["Full Clear No Masks"],
      [57845] = L["Vision Boss + 2 Bonus Objectives"],
      [57841] = L["Vision Boss Only"],
    },
  },
  ["bfa-nzoth-assault"] = {
    type = "list",
    expansion = 7,
    index = 3,
    name = WORLD_MAP_THREATS,
    questID = {
      57157,
      55350,
      56308,
      56064,
      57008,
      57728,
    },
    unlockQuest = 57362,
    reset = "weekly",
    persists = false,
    threshold = 3,
    progress = true,
    onlyOnOrCompleted = true,
  },
  ["bfa-lesser-vision"] = {
    type = "any",
    expansion = 7,
    index = 4,
    name = L["Lesser Visions of N'Zoth"],
    questID = {
      58151,
      58155,
      58156,
      58167,
      58168,
    },
    reset = "daily",
    persists = false,
    fullObjective = false,
  },
  ["sl-replenish-the-reservoir"] = {
    type = "any",
    expansion = 8,
    name = L["Replenish the Reservoir"],
    persists = true,
    index = 1,
    questID = {
      61981,
      61982,
      61983,
      61984,
    },
    fullObjective = true,
    reset = "weekly",
  },
  ["sl-return-lost-souls"] = {
    type = "any",
    expansion = 8,
    name = L["Return Lost Souls"],
    persists = true,
    index = 2,
    questID = {
      61331,
      61332,
      61333,
      61334,
      62858,
      62859,
      62860,
      62861,
      62862,
      62863,
      62864,
      62865,
      62866,
      62867,
      62868,
      62869,
    },
    fullObjective = true,
    reset = "weekly",
  },
  ["sl-shaping-fate"] = {
    type = "single",
    expansion = 8,
    name = L["Shaping Fate"],
    persists = true,
    index = 3,
    questID = 63949,
    fullObjective = true,
    reset = "weekly",
  },
  ["sl-covenant-assault"] = {
    type = "any",
    expansion = 8,
    index = 4,
    name = L["Covenant Assaults"],
    questID = {
      63823,
      63822,
      63824,
      63543,
    },
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["sl-patterns-within-patterns"] = {
    type = "single",
    expansion = 8,
    index = 5,
    name = L["Patterns Within Patterns"],
    questID = 66042,
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["df-aiding-the-accord"] = {
    type = "any",
    expansion = 9,
    index = 2,
    name = L["Aiding the Accord"],
    questID = {
      70750,
      72068,
      72373,
      72374,
      72375,
      75259,
      75859,
      75860,
      75861,
      77254,
      77976,
      78446,
      78447,
      78861,
      80385,
      80386,
      80388,
      80389,
    },
    reset = "weekly",
    persists = true,
    fullObjective = true,
  },
  ["df-community-feast"] = {
    type = "single",
    expansion = 9,
    index = 3,
    name = L["Community Feast"],
    questID = 70893,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["df-siege-on-dragonbane-keep"] = {
    type = "single",
    expansion = 9,
    index = 4,
    name = L["Siege on Dragonbane Keep"],
    questID = 70866,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["df-grand-hunt"] = {
    type = "list",
    expansion = 9,
    index = 5,
    name = L["Grand Hunt"],
    questID = {
      70906,
      71136,
      71137,
    },
    reset = "weekly",
    persists = false,
    progress = false,
    onlyOnOrCompleted = false,
    questName = {
      [70906] = MAW_BUFF_QUALITY_STRING_EPIC,
      [71136] = MAW_BUFF_QUALITY_STRING_RARE,
      [71137] = MAW_BUFF_QUALITY_STRING_UNCOMMON,
    },
  },
  ["df-trial-of-elements"] = {
    type = "single",
    expansion = 9,
    index = 6,
    name = L["Trial of Elements"],
    questID = 71995,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["df-trial-of-flood"] = {
    type = "single",
    expansion = 9,
    index = 7,
    name = L["Trial of Flood"],
    questID = 71033,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["df-primal-storms-core"] = {
    type = "list",
    expansion = 9,
    index = 8,
    name = L["Primal Storms Core"],
    questID = {
      73162,
      72686,
      70723,
      70752,
      70753,
      70754,
    },
    reset = "weekly",
    persists = false,
    progress = false,
    onlyOnOrCompleted = false,
    questName = {
      [73162] = L["Storm's Fury"],
      [72686] = L["Storm Surge"],
      [70723] = YELLOW_FONT_COLOR_CODE .. L["Earth Core"] .. FONT_COLOR_CODE_CLOSE,
      [70752] = "|cff42a4f5" .. L["Water Core"] .. FONT_COLOR_CODE_CLOSE,
      [70753] = "|cffe4f2f5" .. L["Air Core"] .. FONT_COLOR_CODE_CLOSE,
      [70754] = ORANGE_FONT_COLOR_CODE .. L["Fire Core"] .. FONT_COLOR_CODE_CLOSE,
    },
  },
  ["df-primal-storms-elementals"] = {
    type = "list",
    expansion = 9,
    index = 9,
    name = L["Primal Storms Elementals"],
    questID = {
      73991,
      74005,
      74006,
      74016,
      73989,
      73993,
      74027,
      74009,
      73986,
      73998,
      73999,
      74039,
      73995,
      74007,
      74022,
      74038,
    },
    reset = "daily",
    persists = false,
    progress = false,
    onlyOnOrCompleted = false,
    questName = {
      [73991] = ORANGE_FONT_COLOR_CODE .. L["Emblazion"] .. FONT_COLOR_CODE_CLOSE,
      [74005] = ORANGE_FONT_COLOR_CODE .. L["Infernum"] .. FONT_COLOR_CODE_CLOSE,
      [74006] = ORANGE_FONT_COLOR_CODE .. L["Kain Firebrand"] .. FONT_COLOR_CODE_CLOSE,
      [74016] = ORANGE_FONT_COLOR_CODE .. L["Neela Firebane"] .. FONT_COLOR_CODE_CLOSE,
      [73989] = "|cff42a4f5" .. L["Crystalus"] .. FONT_COLOR_CODE_CLOSE,
      [73993] = "|cff42a4f5" .. L["Frozion"] .. FONT_COLOR_CODE_CLOSE,
      [74027] = "|cff42a4f5" .. L["Rouen Icewind"] .. FONT_COLOR_CODE_CLOSE,
      [74009] = "|cff42a4f5" .. L["Iceblade Trio"] .. FONT_COLOR_CODE_CLOSE,
      [73986] = YELLOW_FONT_COLOR_CODE .. L["Bouldron"] .. FONT_COLOR_CODE_CLOSE,
      [73998] = YELLOW_FONT_COLOR_CODE .. L["Gravlion"] .. FONT_COLOR_CODE_CLOSE,
      [73999] = YELLOW_FONT_COLOR_CODE .. L["Grizzlerock"] .. FONT_COLOR_CODE_CLOSE,
      [74039] = YELLOW_FONT_COLOR_CODE .. L["Zurgaz Corebreaker"] .. FONT_COLOR_CODE_CLOSE,
      [73995] = "|cffe4f2f5" .. L["Gaelzion"] .. FONT_COLOR_CODE_CLOSE,
      [74007] = "|cffe4f2f5" .. L["Karantun"] .. FONT_COLOR_CODE_CLOSE,
      [74022] = "|cffe4f2f5" .. L["Pipspark Thundersnap"] .. FONT_COLOR_CODE_CLOSE,
      [74038] = "|cffe4f2f5" .. L["Voraazka"] .. FONT_COLOR_CODE_CLOSE,
    },
    separateLines = {
      [1] = ORANGE_FONT_COLOR_CODE .. L["Fire"] .. FONT_COLOR_CODE_CLOSE,
      [5] = "|cff42a4f5" .. L["Water"] .. FONT_COLOR_CODE_CLOSE,
      [9] = YELLOW_FONT_COLOR_CODE .. L["Earth"] .. FONT_COLOR_CODE_CLOSE,
      [13] = "|cffe4f2f5" .. L["Air"] .. FONT_COLOR_CODE_CLOSE,
    },
  },
  ["df-sparks-of-life"] = {
    type = "any",
    expansion = 9,
    index = 10,
    name = L["Sparks of Life"],
    questID = {
      72646,
      72647,
      72648,
      72649,
      74871,
      75305,
      78097,
    },
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["df-a-worthy-ally-loamm-niffen"] = {
    type = "single",
    expansion = 9,
    index = 11,
    name = L["A Worthy Ally: Loamm Niffen"],
    questID = 75665,
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["df-fighting-is-its-own-reward"] = {
    type = "single",
    expansion = 9,
    index = 12,
    name = L["Fighting is Its Own Reward"],
    questID = 76122,
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["df-researchers-under-fire"] = {
    type = "list",
    expansion = 9,
    index = 13,
    name = L["Researchers Under Fire"],
    questID = {
      75630,
      75629,
      75628,
      75627,
    },
    reset = "weekly",
    persists = false,
    progress = false,
    onlyOnOrCompleted = false,
    questName = {
      [75630] = MAW_BUFF_QUALITY_STRING_EPIC,
      [75629] = MAW_BUFF_QUALITY_STRING_RARE,
      [75628] = MAW_BUFF_QUALITY_STRING_UNCOMMON,
      [75627] = MAW_BUFF_QUALITY_STRING_COMMON,
    },
  },
  ["df-disciple-of-fyrakk"] = {
    type = "single",
    expansion = 9,
    index = 14,
    name = L["Disciple of Fyrakk"],
    questID = 75467,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["df-secured-shipment"] = {
    type = "any",
    expansion = 9,
    index = 15,
    name = L["Secured Shipment"],
    questID = {
      75525,
      74526,
    },
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["df-time-rift"] = {
    type = "single",
    expansion = 9,
    index = 16,
    name = L["Time Rift"],
    questID = 77836,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["df-dreamsurge"] = {
    type = "single",
    expansion = 9,
    index = 17,
    name = L["Shaping the Dreamsurge"],
    questID = 77251,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["df-a-worthy-ally-dream-wardens"] = {
    type = "single",
    expansion = 9,
    index = 18,
    name = L["A Worthy Ally: Dream Wardens"],
    questID = 78444,
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["df-the-superbloom"] = {
    type = "single",
    expansion = 9,
    index = 19,
    name = L["The Superbloom"],
    questID = 78319,
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["df-blooming-dreamseeds"] = {
    type = "single",
    expansion = 9,
    index = 20,
    name = L["Blooming Dreamseeds"],
    questID = 78821,
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["df-shipment-of-goods"] = {
    type = "list",
    expansion = 9,
    index = 21,
    name = L["Shipment of Goods"],
    questID = {
      78427,
      78428,
    },
    reset = "weekly",
    persists = false,
    progress = true,
    onlyOnOrCompleted = false,
  },
  ["df-the-big-dig-traitors-rest"] = {
    type = "single",
    expansion = 9,
    index = 22,
    name = L["The Big Dig: Traitor's Rest"],
    questID = 79226,
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["df-services-requested"] = {
    type = "any",
    expansion = 9,
    index = 23,
    name = L["Services Requested"],
    questID = {
      70589,
      70591,
      70592,
      70593,
      70594,
      70595,
    },
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["tww-weekly-cache"] = {
    type = "list",
    expansion = 10,
    index = 1,
    name = L["TWW Weekly Cache"],
    questID = {
      84736,
      84737,
      84738,
      84739,
    },
    reset = "weekly",
    persists = false,
    progress = false,
    onlyOnOrCompleted = false,
    questName = {
      [84736] = L["First Cache"],
      [84737] = L["Second Cache"],
      [84738] = L["Third Cache"],
      [84739] = L["Fourth Cache"],
    },
  },
  ["tww-s3-weekly-cache"] = {
    type = "list",
    expansion = 10,
    index = 1.1,
    name = L["TWW Season 3 Weekly Cache"],
    questID = {
      91175,
      91176,
      91177,
      91178,
    },
    reset = "weekly",
    persists = false,
    progress = false,
    onlyOnOrCompleted = false,
    questName = {
      [91175] = L["First Cache"],
      [91176] = L["Second Cache"],
      [91177] = L["Third Cache"],
      [91178] = L["Fourth Cache"],
    },
  },
  ["tww-lesser-keyflame"] = {
    type = "list",
    expansion = 10,
    index = 2,
    name = L["Lesser Keyflame"],
    questID = {
      76169,
      76394,
      76600,
      76733,
      76997,
      78656,
      78915,
      78933,
      78972,
      79158,
      79173,
      79216,
      79346,
      80004,
      80562,
      81574,
      81632,
    },
    reset = "weekly",
    persists = true,
    threshold = 8,
    progress = true,
    onlyOnOrCompleted = true,
  },
  ["tww-pvp-weekly"] = {
    type = "any",
    expansion = 10,
    index = 4,
    name = L["PvP Weekly"],
    questID = {
      80184,
      80185,
      80186,
      80187,
      80188,
      80189,
    },
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["The Severed Threads"] = {
    type = "any",
    expansion = 10,
    index = 6,
    name = L["The Severed Threads"],
    questID = {
      80670,
      80671,
      80672,
    },
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["tww-the-call-of-the-worldsoul"] = {
    type = "any",
    expansion = 10,
    index = 7,
    name = L["The Call of the Worldsoul"],
    questID = {
      82482,
      82516,
      82483,
      82453,
      82489,
      82659,
      87417,
      91052,
      87419,
      82490,
      82491,
      82492,
      82493,
      82494,
      82496,
      82497,
      82498,
      82499,
      82500,
      82501,
      82502,
      82503,
      82504,
      82505,
      82506,
      82507,
      82508,
      82509,
      82510,
      89514,
      87424,
      82511,
      82512,
      89492,
      87423,
      82488,
      91855,
      82487,
      82486,
      82485,
      82452,
      87422,
      82495,
      89502,
    },
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["tww-archives"] = {
    type = "any",
    expansion = 10,
    index = 7.1,
    name = L["Archives"],
    questID = {
      82679,
      82678,
    },
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["tww-delves"] = {
    type = "any",
    expansion = 10,
    index = 7.2,
    name = L["Delves"],
    questID = {
      82706,
    },
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["tww-the-theater-trope"] = {
    type = "single",
    expansion = 10,
    index = 8,
    name = L["The Theater Troupe"],
    questID = 83240,
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["tww-spreading-the-light"] = {
    type = "single",
    expansion = 10,
    index = 9,
    name = L["Spreading the Light"],
    questID = 76586,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["tww-gearing-up-for-trouble"] = {
    type = "single",
    expansion = 10,
    index = 10,
    name = L["Gearing Up for Trouble"],
    questID = 83333,
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["tww-special-assignments"] = {
    type = "list",
    expansion = 10,
    index = 11,
    name = L["TWW Special Assignments"],
    questID = {
      82355,
      81647,
      81649,
      81650,
      81691,
      83229,
      82852,
      82787,
      82414,
      82531,
      85487,
      85488,
      89294,
      89293,
    },
    reset = "weekly",
    persists = false,
    threshold = 4,
    progress = true,
    onlyOnOrCompleted = true,
  },
  ["tww-rollin-down-in-the-deeps"] = {
    type = "single",
    expansion = 10,
    index = 12,
    name = L["Rollin' Down in the Deeps"],
    questID = 82946,
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["tww-biergoth-dungeon-quest"] = {
    type = "any",
    expansion = 10,
    index = 13,
    name = L["Biergoth Dungeon Quest"],
    questID = {
      83432,
      83436,
      83443,
      83457,
      83458,
      83459,
      83465,
      83469,
      86203,
    },
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["tww-the-key-to-success"] = {
    type = "single",
    expansion = 10,
    index = 14,
    name = L["The Key to Success"],
    questID = 84370,
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["tww-services-requested"] = {
    type = "list",
    expansion = 10,
    index = 15,
    name = L["TWW Profession Weeklies"],
    questID = {
      84127,
      84128,
      84129,
      84130,
      84131,
      84132,
      84133,
      83103,
      83102,
      83104,
      83106,
      83105,
      83097,
      83100,
      82993,
      83098,
      82992,
      84086,
      84084,
      84085,
      82970,
      82962,
      82965,
      82958,
      82916,
    },
    reset = "weekly",
    persists = true,
    threshold = 2,
    progress = true,
    onlyOnOrCompleted = true,
  },
  ["tww-algari-treatise"] = {
    type = "list",
    expansion = 10,
    index = 16,
    name = L["TWW Algari Treatise"],
    questID = {
      83725,
      83726,
      83727,
      83728,
      83729,
      83730,
      83731,
      83732,
      83733,
      83734,
      83735,
    },
    reset = "weekly",
    persists = false,
    threshold = 2,
    progress = false,
    onlyOnOrCompleted = true,
    questName = {
      [83725] = L["Algari Treatise on Alchemy"],
      [83726] = L["Algari Treatise on Blacksmithing"],
      [83727] = L["Algari Treatise on Enchanting"],
      [83728] = L["Algari Treatise on Engineering"],
      [83729] = L["Algari Treatise on Herbalism"],
      [83730] = L["Algari Treatise on Inscription"],
      [83731] = L["Algari Treatise on Jewelcrafting"],
      [83732] = L["Algari Treatise on Leatherworking"],
      [83733] = L["Algari Treatise on Mining"],
      [83734] = L["Algari Treatise on Skinning"],
      [83735] = L["Algari Treatise on Tailoring"],
    },
  },
  ["tww-anniversary-restored-coffer-key"] = {
    type = "single",
    expansion = 10,
    index = 17,
    name = L["Anniversary Restored Coffer Key"],
    questID = 86202,
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["tww-siren-isle-weekly"] = {
    type = "list",
    expansion = 10,
    index = 18,
    name = L["Siren Isle Weekly"],
    questID = {
      84852,
      84680,
      83932,
      84432,
      84248,
      84222,
      84851,
      83753,
      84299,
      84619,
      83827,
      84001,
      84850,
      85589,
      84430,
      85051,
      84627,
    },
    unlockQuest = 84725,
    reset = "weekly",
    persists = false,
    threshold = 6,
    progress = true,
    onlyOnOrCompleted = true,
  },
  ["tww-free-chett-list"] = {
    type = "single",
    expansion = 10,
    index = 19,
    name = L["Free C.H.E.T.T. List"],
    questID = 87296,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["tww-chett-list"] = {
    type = "list",
    expansion = 10,
    index = 20,
    name = L["C.H.E.T.T. List"],
    questID = {
      86915,
      86917,
      86918,
      86919,
      86920,
      86923,
      86924,
      87302,
      87303,
      87304,
      87305,
      87306,
      87307,
    },
    reset = "weekly",
    persists = true,
    threshold = 4,
    progress = true,
    onlyOnOrCompleted = true,
    questName = {
      [86915] = L["Side with a Cartel"],
      [86917] = L["Ship Right"],
      [86918] = L["Reclaimed Scrap"],
      [86919] = L["Side Gig"],
      [86920] = L["War Mode Violence"],
      [86923] = L["Go Fish"],
      [86924] = L["Gotta Catch at Least a Few"],
      [87302] = L["Rare Rivals"],
      [87303] = L["Clean the Sidestreets"],
      [87304] = L["Time to Vacate"],
      [87305] = L["Desire to D.R.I.V.E."],
      [87306] = L["Kaja Cruising"],
      [87307] = L["Garbage Day"],
    },
  },
  ["tww-urge-to-surge"] = {
    type = "single",
    expansion = 10,
    index = 21,
    name = L["Urge to Surge"],
    questID = 86775,
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["tww-many-jobs-handle-it"] = {
    type = "single",
    expansion = 10,
    index = 22,
    name = L["Many Jobs, Handle It!"],
    questID = 85869,
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["tww-reduce-reuse-resell"] = {
    type = "single",
    expansion = 10,
    index = 23,
    name = L["Reduce, Reuse, Resell"],
    questID = 85879,
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["tww-nightfall-scenario"] = {
    type = "single",
    expansion = 10,
    index = 24,
    name = L["The Flame Burns Eternal"],
    questID = 91173,
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["tww-nightfall-daily"] = {
    type = "list",
    expansion = 10,
    index = 25,
    name = L["Nightfall Daily"],
    questID = {
      87475,
      87477,
      87480,
      88711,
      88916,
      88945,
    },
    reset = "daily",
    persists = false,
    threshold = 3,
    progress = true,
    onlyOnOrCompleted = true,
  },
  ["tww-more-than-just-a-phase"] = {
    type = "single",
    expansion = 10,
    index = 26,
    name = L["More Than Just a Phase"],
    questID = 91093,
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["tww-ecological-succession"] = {
    type = "single",
    expansion = 10,
    index = 27,
    name = L["Ecological Succession"],
    questID = 85460,
    reset = "weekly",
    persists = true,
    fullObjective = false,
  },
  ["tww-karesh-warrants"] = {
    type = "any",
    expansion = 10,
    index = 28,
    name = L["K'aresh Warrants"],
    questID = {
      90122,
      90123,
      90124,
      90125,
      90126,
      90127,
    },
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["mn-meta-quest"] = {
    type = "any",
    expansion = 11,
    index = 2,
    name = L["Midnight Meta Quest"],
    questID = {
      93766,
      93767,
      93769,
      93889,
      93890,
      93891,
      93892,
      93909,
      93910,
      93911,
      93912,
      93913,
      94457,
      95842,
      95843,
    },
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["mn-special-assignments"] = {
    type = "list",
    expansion = 11,
    index = 3,
    name = L["Midnight Special Assignments"],
    questID = {
      91390,
      91796,
      92063,
      92139,
      92145,
      93013,
      93244,
      93438,
    },
    reset = "weekly",
    persists = false,
    threshold = 2,
    progress = true,
    onlyOnOrCompleted = true,
  },
  ["mn-dungeon-quest"] = {
    type = "any",
    expansion = 11,
    index = 4,
    name = L["Midnight Dungeon Quest"],
    questID = {
      93751,
      93752,
      93753,
      93754,
      93755,
      93756,
      93757,
      93758,
    },
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["mn-prey-normal"] = {
    type = "list",
    expansion = 11,
    index = 5,
    name = L["Midnight Prey Normal"],
    questID = {
      91124,
      91123,
      91122,
      91121,
      91120,
      91119,
      91118,
      91117,
      91116,
      91115,
      91114,
      91113,
      91112,
      91111,
      91110,
      91109,
      91108,
      91107,
      91106,
      91105,
      91104,
      91103,
      91102,
      91101,
      91100,
      91099,
      91098,
      91097,
      91096,
      91095,
    },
    reset = "weekly",
    persists = false,
    threshold = 4,
    progress = true,
    onlyOnOrCompleted = true,
  },
  ["mn-prey-hard"] = {
    type = "list",
    expansion = 11,
    index = 6,
    name = L["Midnight Prey Hard"],
    questID = {
      91255,
      91254,
      91253,
      91252,
      91251,
      91250,
      91249,
      91248,
      91247,
      91246,
      91245,
      91244,
      91243,
      91242,
      91240,
      91238,
      91236,
      91234,
      91232,
      91230,
      91228,
      91226,
      91224,
      91222,
      91220,
      91218,
      91216,
      91214,
      91212,
      91210,
    },
    reset = "weekly",
    persists = false,
    threshold = 4,
    progress = true,
    onlyOnOrCompleted = true,
  },
  ["mn-prey-nightmare"] = {
    type = "list",
    expansion = 11,
    index = 7,
    name = L["Midnight Prey Nightmare"],
    questID = {
      91269,
      91268,
      91267,
      91266,
      91265,
      91264,
      91263,
      91262,
      91261,
      91260,
      91259,
      91258,
      91257,
      91256,
      91241,
      91239,
      91237,
      91235,
      91233,
      91231,
      91229,
      91227,
      91225,
      91223,
      91221,
      91219,
      91217,
      91215,
      91213,
      91211,
    },
    reset = "weekly",
    persists = false,
    threshold = 4,
    progress = true,
    onlyOnOrCompleted = true,
  },
  ["mn-a-nightmarish-task"] = {
    type = "single",
    expansion = 11,
    index = 7.1,
    name = L["A Nightmarish Task"],
    questID = 94446,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["mn-abundant-offerings"] = {
    type = "single",
    expansion = 11,
    index = 8,
    name = L["Abundant Offerings"],
    questID = 89507,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["mn-legends-of-the-haranir"] = {
    type = "any",
    expansion = 11,
    index = 9,
    name = L["Legends of the Haranir"],
    questID = {
      92716,
      92719,
      92720,
      92721,
      92722,
      92724,
      92725,
    },
    unlockQuest = 89268,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["mn-harandar-daily-wanted"] = {
    type = "any",
    expansion = 11,
    index = 10,
    name = L["Harandar Daily Wanted"],
    questID = {
      91970,
      91980,
      91982,
      91998,
      92010,
      92012,
      92013,
    },
    reset = "daily",
    persists = false,
    fullObjective = false,
  },
  ["mn-fortify-the-runestones"] = {
    type = "any",
    expansion = 11,
    index = 11,
    name = L["Fortify the Runestones"],
    questID = {
      90573,
      90574,
      90575,
      90576,
    },
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["mn-saltherils-haven"] = {
    type = "list",
    expansion = 11,
    index = 12,
    name = L["Midnight Saltheril's Haven"],
    questID = {
      89276,
      89277,
      89278,
      91971,
      91972,
      91973,
      91974,
      91975,
      91976,
      91977,
      91978,
      91979,
      91983,
      91984,
      91985,
      91986,
      91987,
      91988,
      91989,
      91990,
      91991,
      91992,
      91993,
      91994,
      91995,
      91996,
      91997,
      91999,
      92000,
      92001,
      92002,
      92003,
      92004,
      92005,
      92006,
      92007,
    },
    reset = "weekly",
    persists = false,
    threshold = 3,
    progress = true,
    onlyOnOrCompleted = true,
  },
  ["mn-saltherils-soiree"] = {
    type = "single",
    expansion = 11,
    index = 13,
    name = L["Saltheril's Soiree"],
    questID = 91966,
    reset = "daily",
    persists = true,
    fullObjective = false,
  },
  ["mn-stormarion-assault"] = {
    type = "single",
    expansion = 11,
    index = 14,
    name = L["Stormarion Assault"],
    questID = 90962,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["mn-research-console-exploring-the-void"] = {
    type = "single",
    expansion = 11,
    index = 15,
    name = L["Research Console: Exploring the Void"],
    questID = 94790,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["mn-sparks-of-war"] = {
    type = "any",
    expansion = 11,
    index = 16,
    name = L["Midnight Sparks of War"],
    questID = {
      93423,
      93424,
      93425,
      93426,
    },
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["mn-preparing-for-battle"] = {
    type = "single",
    expansion = 11,
    index = 17,
    name = L["Preparing for Battle"],
    questID = 89354,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["mn-carve-your-way"] = {
    type = "single",
    expansion = 11,
    index = 18,
    name = L["Carve Your Way"],
    questID = 93865,
    reset = "daily",
    persists = false,
    fullObjective = false,
  },
  ["mn-profession-weeklies"] = {
    type = "list",
    expansion = 11,
    index = 19,
    name = L["Midnight Profession Weeklies"],
    questID = {
      93690,
      93691,
      93692,
      93693,
      93694,
      93695,
      93696,
      93697,
      93698,
      93699,
      93700,
      93701,
      93702,
      93703,
      93704,
      93705,
      93706,
      93707,
      93708,
      93709,
      93710,
      93711,
      93712,
      93713,
      93714,
    },
    reset = "weekly",
    persists = true,
    threshold = 2,
    progress = true,
    onlyOnOrCompleted = true,
  },
  ["mn-thalassian-treatise"] = {
    type = "list",
    expansion = 11,
    index = 20,
    name = L["Midnight Thalassian Treatise"],
    questID = {
      95127,
      95128,
      95129,
      95138,
      95130,
      95131,
      95133,
      95134,
      95135,
      95136,
      95137,
    },
    reset = "weekly",
    persists = false,
    threshold = 2,
    progress = false,
    onlyOnOrCompleted = true,
    questName = {
      [95127] = L["Thalassian Treatise on Alchemy"],
      [95128] = L["Thalassian Treatise on Blacksmithing"],
      [95129] = L["Thalassian Treatise on Enchanting"],
      [95138] = L["Thalassian Treatise on Engineering"],
      [95130] = L["Thalassian Treatise on Herbalism"],
      [95131] = L["Thalassian Treatise on Inscription"],
      [95133] = L["Thalassian Treatise on Jewelcrafting"],
      [95134] = L["Thalassian Treatise on Leatherworking"],
      [95135] = L["Thalassian Treatise on Mining"],
      [95136] = L["Thalassian Treatise on Skinning"],
      [95137] = L["Thalassian Treatise on Tailoring"],
    },
  },
  ["mn-void-assaults"] = {
    type = "any",
    expansion = 11,
    index = 21,
    name = L["Midnight Void Assaults"],
    questID = {
      94385,
      94386,
    },
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["mn-purging-the-vaults"] = {
    type = "single",
    expansion = 11,
    index = 22,
    name = L["Purging the Vaults"],
    questID = 95520,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
  ["mn-turn-back-the-surge"] = {
    type = "single",
    expansion = 11,
    index = 23,
    name = L["Turn Back the Surge"],
    questID = 96995,
    reset = "weekly",
    persists = false,
    fullObjective = false,
  },
}
local legacyPresets = {
  ["delvers-bounty"] = true,
  ["brawl-weekly"] = true,
}

local function DefaultPresetEnable(key, entry)

  if entry.expansion then
    return entry.expansion >= SI.DefaultShowExpansion
  end

  return not legacyPresets[key]
end

local function UpdateQuestStore(store, questID)
  wipe(store)

  if C_QuestLog.IsQuestFlaggedCompleted(questID) then
    store.show = true
    store.isComplete = true

    return true
  elseif not C_QuestLog.IsOnQuest(questID) and not C_TaskQuest.IsActive(questID) then
    store.show = false

    return false
  else
    local findingPendingObjective = true
    local showText
    local leaderboardCount = C_QuestLog.GetNumQuestObjectives(questID)

    for i = 1, leaderboardCount do
      local text, objectiveType, _, numFulfilled, numRequired = GetQuestObjectiveInfo(questID, i, false)

      if not text and not C_QuestLog.IsOnQuest(questID) then
        store.show = false

        return false
      end

      local objectiveText

      if objectiveType == "progressbar" then
        numFulfilled = GetQuestProgressBarPercent(questID)
        numRequired = 100
        objectiveText = floor(numFulfilled or 0) .. "%"
      else
        objectiveText = numFulfilled .. "/" .. numRequired
      end

      local isObjectiveCompleted = numFulfilled >= numRequired
      store[i] = text

      if not isObjectiveCompleted then
        if findingPendingObjective then
          store.objectiveType = objectiveType
          store.numFulfilled = numFulfilled
          store.numRequired = numRequired
          showText = objectiveText
          findingPendingObjective = false
        else
          showText = showText .. " " .. objectiveText
        end
      end
    end

    store.show = true
    store.isComplete = false
    store.isFinish = C_QuestLog.IsComplete(questID)
    store.leaderboardCount = leaderboardCount
    store.text = showText

    return true
  end
end

local function ResetQuestStore(store, persists)

  if not store.show or store.isComplete or not persists then
    wipe(store)
    store.show = false
  end
end

local function ShowQuestStore(store, entry)

  if not store.show then
    return
  elseif store.isComplete then
    return SI.questCheckMark
  elseif store.isFinish then
    return SI.questTurnin
  elseif entry.fullObjective then
    return store.text
  elseif store.objectiveType == "progressbar" and store.numFulfilled then
    return store.numFulfilled .. "%"
  elseif store.numFulfilled and store.numRequired then
    return store.numFulfilled .. "/" .. store.numRequired
  end
end

local function ShowQuestListStore(store, entry)

  if not store.show then
    return
  end

  if entry.questAbbr then
    for _, questID in ipairs(entry.questID) do
      if store[questID] and store[questID].isComplete and entry.questAbbr[questID] then
        return entry.questAbbr[questID]
      end
    end
  end

  local completed = 0
  local total = entry.threshold or #entry.questID

  for _, questID in ipairs(entry.questID) do
    if store[questID] and store[questID].isComplete then
      completed = completed + 1
    end
  end

  return completed .. "/" .. total
end

local function TooltipQuestStore(_, arg)
  local store, entry, toon = unpack(arg)
  local tip = Tooltip:AcquireIndicatorTip(2, "LEFT", "RIGHT")
  tip:AddHeader(SI:ClassColorToon(toon), entry.name)

  if store.isComplete then
    tip:AddLine(SI.questCheckMark)
  elseif store.isFinish then
    tip:AddLine(SI.questTurnin)
  elseif store.leaderboardCount and store.leaderboardCount > 0 then
    for i = 1, store.leaderboardCount do
      tip:AddLine("")
      tip:SetCell(i + 1, 1, store[i], nil, "LEFT", 2)
    end
  end

  tip:Show()
end

local function TooltipQuestListStore(_, arg)
  local store, entry, toon = unpack(arg)
  local tip = Tooltip:AcquireIndicatorTip(2, "LEFT", "RIGHT")
  tip:AddHeader(SI:ClassColorToon(toon), entry.name)
  local completed = 0
  local total = entry.threshold or #entry.questID

  for _, questID in ipairs(entry.questID) do
    if store[questID] and store[questID].isComplete then
      completed = completed + 1
    end
  end

  tip:AddLine("", completed .. "/" .. total)

  for i, questID in ipairs(entry.questID) do
    if entry.separateLines and entry.separateLines[i] then
      tip:AddLine(entry.separateLines[i])
    end

    if not entry.onlyOnOrCompleted or (store[questID] and store[questID].show) then
      local questName = entry.questName and entry.questName[questID] or SI:QuestInfo(questID)
      local questText

      if entry.progress then
        if not store.show or not store[questID] then
        elseif store[questID].isComplete then
          questText = SI.questCheckMark
        elseif store[questID].isFinish then
          questText = SI.questTurnin
        elseif store[questID].objectiveType == "progressbar" and store[questID].numFulfilled then
          questText = store[questID].numFulfilled .. "%"
        elseif store[questID].numFulfilled and store[questID].numRequired then
          questText = store[questID].numFulfilled .. "/" .. store[questID].numRequired
        end
      else
        questText = (
          (store[questID] and store[questID].isComplete)
          and (RED_FONT_COLOR_CODE .. CRITERIA_COMPLETED .. FONT_COLOR_CODE_CLOSE)
          or (GREEN_FONT_COLOR_CODE .. AVAILABLE .. FONT_COLOR_CODE_CLOSE)
        )
      end

      tip:AddLine(questName or questID, questText or "")
    end
  end

  tip:Show()
end

local function TooltipCustomEntry(_, arg)
  local store, entry, toon = unpack(arg)

  if entry.tooltipFunc then
    entry.tooltipFunc(store, entry, toon)
  end
end

function Module:OnInitialize()

  if not SI.db.Progress then
    SI.db.Progress = {
      Enable = {},
      Order = {},
      User = {},
    }
  end

  for key, entry in pairs(presets) do
    if type(SI.db.Progress.Enable[key]) ~= "boolean" then
      SI.db.Progress.Enable[key] = DefaultPresetEnable(key, entry)
    end

    if type(SI.db.Progress.Order[key]) ~= "number" then
      SI.db.Progress.Order[key] = 50
    end
  end

  for key in pairs(SI.db.Progress.User) do
    if type(SI.db.Progress.Enable[key]) ~= "boolean" then
      SI.db.Progress.Enable[key] = true
    end

    if type(SI.db.Progress.Order[key]) ~= "number" then
      SI.db.Progress.Order[key] = 50
    end
  end

  local map = {
    [1] = "great-vault-pvp",
    [2] = "bfa-island",
    [3] = "bfa-horrific-vision",
    [4] = "bfa-nzoth-assault",
    [5] = "bfa-lesser-vision",
    [7] = "sl-covenant-assault",
    [8] = "the-world-awaits",
    [9] = "emissary-of-war",
    [10] = "sl-patterns-within-patterns",
    [11] = "df-renown",
    [12] = "df-aiding-the-accord",
    [13] = "df-community-feast",
    [14] = "df-siege-on-dragonbane-keep",
    [15] = "df-grand-hunt",
    [16] = "df-trial-of-elements",
    [17] = "df-trial-of-flood",
    [18] = "df-primal-storms-core",
    [19] = "df-primal-storms-elementals",
    [20] = "df-sparks-of-life",
    [21] = "df-a-worthy-ally-loamm-niffen",
    [22] = "df-fighting-is-its-own-reward",
  }

  for i = 1, 22 do
    if SI.db.Tooltip["Progress" .. i] ~= nil and map[i] then
      SI.db.Progress.Enable[map[i]] = SI.db.Tooltip["Progress" .. i]
    end

    SI.db.Tooltip["Progress" .. i] = nil
  end

  if not SI.db.ProgressExpansionApplied then
    for key, entry in pairs(presets) do
      SI.db.Progress.Enable[key] = DefaultPresetEnable(key, entry)
    end

    SI.db.ProgressExpansionApplied = true
  end

  for _, db in pairs(SI.db.Toons) do
    if db.Progress then
      for oldKey, newKey in pairs(map) do
        if db.Progress[oldKey] then
          db.Progress[newKey] = db.Progress[oldKey]
          db.Progress[oldKey] = nil
        end
      end

      for key in pairs(db.Progress) do
        if not presets[key] and not SI.db.Progress.User[key] then
          db.Progress[key] = nil
        else
          local entry = presets[key] or SI.db.Progress.User[key]
          local store = db.Progress[key]

          if type(store) ~= "nil" then
            if entry.type == "list" then
              if type(store) ~= "table" then
                db.Progress[key] = {}
              end

              for _, questID in ipairs(entry.questID) do
                if store[questID] == true then
                  store[questID] = {
                    show = true,
                  }
                elseif type(store[questID]) ~= "table" then
                  store[questID] = nil
                end
              end
            elseif entry.type ~= "custom" then
              if type(store) ~= "table" then
                db.Progress[key] = {}
              end
            end
          end
        end
      end
    end
  end

  self.display = {}
  self.displayAll = {}
  self:BuildDisplayOrder()
end

function Module:OnEnable()
  self:RegisterEvent("PLAYER_ENTERING_WORLD", "UpdateAll")
  self:RegisterEvent("QUEST_LOG_UPDATE", "UpdateAll")
  self:UpdateAll()
end

local function sortDisplay(left, right)
  local leftOrder = SI.db.Progress.Order[left] or 50
  local rightOrder = SI.db.Progress.Order[right] or 50

  if leftOrder ~= rightOrder then
    return leftOrder < rightOrder
  end

  local leftPreset = not not presets[left]
  local rightPreset = not not presets[right]

  if leftPreset ~= rightPreset then
    return leftPreset
  end

  local leftEntry = presets[left] or SI.db.Progress.User[left]
  local rightEntry = presets[right] or SI.db.Progress.User[right]

  if (leftEntry.expansion or -1) ~= (rightEntry.expansion or -1) then
    return (leftEntry.expansion or -1) < (rightEntry.expansion or -1)
  end

  if (leftEntry.index or 0) ~= (rightEntry.index or 0) then
    return (leftEntry.index or 0) < (rightEntry.index or 0)
  end

  return left < right
end

function Module:BuildDisplayOrder()
  wipe(self.display)
  wipe(self.displayAll)

  for key in pairs(presets) do
    if SI.db.Progress.Enable[key] then
      tinsert(self.display, key)
    end

    tinsert(self.displayAll, key)
  end

  for key in pairs(SI.db.Progress.User) do
    if SI.db.Progress.Enable[key] then
      tinsert(self.display, key)
    end

    tinsert(self.displayAll, key)
  end

  sort(self.display, sortDisplay)
  sort(self.displayAll, sortDisplay)
end

function Module:UpdateEntry(key, entry)
  local db = SI.db.Toons[SI.thisToon].Progress

  if not db[key] then
    db[key] = {}
  end

  local store = db[key]

  if entry.type == "single" then
    UpdateQuestStore(store, entry.questID)
  elseif entry.type == "any" then
    for _, questID in ipairs(entry.questID) do
      local show = UpdateQuestStore(store, questID)

      if show then
        break
      end
    end
  elseif entry.type == "list" then
    wipe(store)

    if entry.unlockQuest then
      store.show = C_QuestLog.IsQuestFlaggedCompleted(entry.unlockQuest)
    else
      store.show = true
    end

    for _, questID in ipairs(entry.questID) do
      store[questID] = {}
      UpdateQuestStore(store[questID], questID)
    end
  elseif entry.type == "custom" then
    entry.func(store, entry)
  end
end

function Module:UpdateAll()

  for key, entry in pairs(presets) do
    self:UpdateEntry(key, entry)
  end

  for key, entry in pairs(SI.db.Progress.User) do
    self:UpdateEntry(key, entry)
  end
end

function Module:ResetEntry(key, entry, toon)
  local store = SI.db.Toons[toon].Progress and SI.db.Toons[toon].Progress[key]

  if not store then
    return
  end

  if entry.type == "single" then
    ResetQuestStore(store, entry.persists)
  elseif entry.type == "any" then
    ResetQuestStore(store, entry.persists)
  elseif entry.type == "list" then
    for _, questID in ipairs(entry.questID) do
      if store[questID] then
        ResetQuestStore(store[questID], entry.persists)
      end
    end
  elseif entry.type == "custom" then
    if entry.resetFunc then
      entry.resetFunc(store, entry)
    end
  end
end

function Module:OnDailyReset(toon)

  for key, entry in pairs(presets) do
    if entry.reset == "daily" then
      self:ResetEntry(key, entry, toon)
    end
  end

  for key, entry in pairs(SI.db.Progress.User) do
    if entry.reset == "daily" then
      self:ResetEntry(key, entry, toon)
    end
  end
end

function Module:OnWeeklyReset(toon)

  for key, entry in pairs(presets) do
    if entry.reset == "weekly" then
      self:ResetEntry(key, entry, toon)
    end
  end

  for key, entry in pairs(SI.db.Progress.User) do
    if entry.reset == "weekly" then
      self:ResetEntry(key, entry, toon)
    end
  end
end
do
  local randomSource = {
    "A",
    "B",
    "C",
    "D",
    "E",
    "F",
    "G",
    "H",
    "I",
    "J",
    "K",
    "L",
    "M",
    "N",
    "O",
    "P",
    "Q",
    "R",
    "S",
    "T",
    "U",
    "V",
    "W",
    "X",
    "Y",
    "Z",
    "a",
    "b",
    "c",
    "d",
    "e",
    "f",
    "g",
    "h",
    "i",
    "j",
    "k",
    "l",
    "m",
    "n",
    "o",
    "p",
    "q",
    "r",
    "s",
    "t",
    "u",
    "v",
    "w",
    "x",
    "y",
    "z",
    "0",
    "1",
    "2",
    "3",
    "4",
    "5",
    "6",
    "7",
    "8",
    "9",
  }
  local randomUID = function()
    local result = ""

    for _ = 1, 11 do
      result = result .. randomSource[random(1, #randomSource)]
    end

    return result
  end

  local orderValidate = function(_, value)

    if strfind(value, "^%s*[0-9]?[0-9]?[0-9]%s*$") then
      return true
    else
      local err = L["Order must be a number in [0 - 999]"]
      SI:ChatMsg(err)

      return err
    end
  end

  local options

  local function AddUserEntryToOption(key, entry)
    options.args.Enable.args.User.args[key] = {
      order = entry.index,
      type = "toggle",
      name = entry.name,
    }
    options.args.Sorting.args[key] = {
      order = function()
        return tIndexOf(Module.displayAll, key)
      end,

      type = "input",
      name = entry.name,
      desc = L["Sort Order"],
      validate = orderValidate,
    }
    options.args.User.args[key] = {
      order = entry.index,
      type = "group",
      name = entry.name,
      get = function(info)
        return SI.db.Progress.User[key][info[#info]]
      end,

      set = function(info, value)
        SI.db.Progress.User[key][info[#info]] = value
      end,

      args = {
        name = {
          order = 1,
          type = "input",
          name = L["Quest Name"],
        },
        questID = {
          order = 2,
          type = "input",
          name = L["Quest ID"],
          validate = function(info, value)
            local number = tonumber(value)

            return number and number == floor(number)
          end,

          get = function(info)
            return tostring(SI.db.Progress.User[key][info[#info]])
          end,

          set = function(info, value)
            SI.db.Progress.User[key][info[#info]] = tonumber(value) or 0
            Module:CleanUserEntryStore(key)
            Module:UpdateEntry(key, SI.db.Progress.User[key])
          end,
        },
        reset = {
          order = 3,
          type = "select",
          name = L["Quest Reset Type"],
          values = {
            ["none"] = NONE,
            ["daily"] = DAILY,
            ["weekly"] = WEEKLY,
          },
        },
        persists = {
          order = 4,
          type = "toggle",
          name = L["Progress Persists"],
        },
        fullObjective = {
          order = 5,
          type = "toggle",
          name = L["Full Objective"],
        },
        space = {
          order = 6,
          type = "description",
          name = "",
        },
        DeleteEntry = {
          order = 7,
          type = "execute",
          name = L["Delete Entry"],
          func = function()
            Module:DeleteUserEntry(key)
          end,
        },
      },
    }
  end

  function Module:CleanUserEntryStore(key)

    for _, db in pairs(SI.db.Toons) do
      if db.Progress and db.Progress[key] then
        db.Progress[key] = nil
      end
    end
  end

  function Module:AddUserEntry(entry)
    local maxIndex = 0

    for _, oldEntry in pairs(SI.db.Progress.User) do
      if oldEntry.index > maxIndex then
        maxIndex = oldEntry.index
      end
    end

    local data = CopyTable(entry)
    data.index = maxIndex + 1
    local key = "user-" .. randomUID()

    while SI.db.Progress.User[key] do
      key = "user-" .. randomUID()
    end

    SI.db.Progress.User[key] = data
    SI.db.Progress.Order[key] = 50
    SI.db.Progress.Enable[key] = true
    AddUserEntryToOption(key, data)
    Module:BuildDisplayOrder()
    Module:UpdateEntry(key, data)

    return key
  end

  function Module:DeleteUserEntry(key)
    SI.db.Progress.User[key] = nil
    SI.db.Progress.Order[key] = nil
    SI.db.Progress.Enable[key] = nil
    Module:CleanUserEntryStore(key)
    options.args.Enable.args.User.args[key] = nil
    options.args.Sorting.args[key] = nil
    options.args.User.args[key] = nil
    Module:BuildDisplayOrder()
  end

  function Module:BuildOptions(order)
    local userSingleEntry = {
      type = "single",
      name = "",
      questID = 0,
      reset = "none",
      persists = false,
      fullObjective = false,
    }
    local userSingleEntryValidate = function()

      if #userSingleEntry.name > 0 and userSingleEntry.questID and userSingleEntry.questID > 0 then
        return true
      end
    end

    options = {
      order = order,
      type = "group",
      childGroups = "tab",
      name = L["Quest progresses"],
      args = {
        Enable = {
          order = 1,
          type = "group",
          name = ENABLE,
          get = function(info)
            return SI.db.Progress.Enable[info[#info]]
          end,

          set = function(info, value)
            SI.db.Progress.Enable[info[#info]] = value
            Module:BuildDisplayOrder()
          end,

          args = {
            Presets = {
              order = 1,
              type = "group",
              name = L["Presets"],
              guiInline = true,
              args = {
                General = {
                  order = 0,
                  type = "header",
                  name = GENERAL,
                },
              },
            },
            User = {
              order = 2,
              type = "group",
              name = L["User"],
              hidden = function()
                return not next(SI.db.Progress.User)
              end,

              guiInline = true,
              args = {},
            },
          },
        },
        Sorting = {
          order = 2,
          type = "group",
          name = L["Sorting"],
          get = function(info)
            return tostring(SI.db.Progress.Order[info[#info]])
          end,

          set = function(info, value)
            SI.db.Progress.Order[info[#info]] = tonumber(value) or 50
            Module:BuildDisplayOrder()
          end,

          args = {},
        },
        User = {
          order = 3,
          type = "group",
          name = L["User"],
          args = {
            New = {
              order = -1,
              type = "group",
              name = L["New Single Quest"],
              get = function(info)
                return userSingleEntry[info[#info]]
              end,

              set = function(info, value)
                userSingleEntry[info[#info]] = value
              end,

              args = {
                name = {
                  order = 1,
                  type = "input",
                  name = L["Quest Name"],
                },
                questID = {
                  order = 2,
                  type = "input",
                  name = L["Quest ID"],
                  validate = function(info, value)
                    local number = tonumber(value)

                    return number and number == floor(number)
                  end,

                  get = function(info)
                    return tostring(userSingleEntry[info[#info]])
                  end,

                  set = function(info, value)
                    userSingleEntry[info[#info]] = tonumber(value) or 0
                  end,
                },
                reset = {
                  order = 3,
                  type = "select",
                  name = L["Quest Reset Type"],
                  values = {
                    ["none"] = NONE,
                    ["daily"] = DAILY,
                    ["weekly"] = WEEKLY,
                  },
                },
                persists = {
                  order = 4,
                  type = "toggle",
                  name = L["Progress Persists"],
                },
                fullObjective = {
                  order = 5,
                  type = "toggle",
                  name = L["Full Objective"],
                },
                space = {
                  order = 6,
                  type = "description",
                  name = "",
                },
                AddEntry = {
                  order = 7,
                  type = "execute",
                  name = L["Add Entry"],
                  disabled = function()
                    return not userSingleEntryValidate()
                  end,

                  func = function()
                    Module:AddUserEntry(userSingleEntry)
                  end,
                },
                CleanEntry = {
                  order = 8,
                  type = "execute",
                  name = L["Clean Entry"],
                  func = function()
                    userSingleEntry.name = ""
                    userSingleEntry.questID = 0
                    userSingleEntry.reset = "none"
                    userSingleEntry.persists = false
                    userSingleEntry.fullObjective = false
                  end,
                },
              },
            },
          },
        },
      },
    }

    for key, entry in pairs(presets) do
      if entry.expansion then
        if not options.args.Enable.args.Presets.args["Expansion" .. entry.expansion .. "Header"] then
          options.args.Enable.args.Presets.args["Expansion" .. entry.expansion .. "Header"] = {
            order = (entry.expansion + 1) * 100,
            type = "header",
            name = _G["EXPANSION_NAME" .. entry.expansion],
          }
        end
      end

      options.args.Enable.args.Presets.args[key] = {
        order = ((entry.expansion or -1) + 1) * 100 + entry.index,
        type = "toggle",
        name = entry.name,
      }
      options.args.Sorting.args[key] = {
        order = function()
          return tIndexOf(Module.displayAll, key)
        end,

        type = "input",
        name = entry.name,
        desc = L["Sort Order"],
        validate = orderValidate,
      }
    end

    for key, entry in pairs(SI.db.Progress.User) do
      AddUserEntryToOption(key, entry)
    end

    return options
  end
end

function Module:IsEntryContainsQuest(entry, questID)

  if entry.type == "single" then
    return entry.questID == questID
  elseif entry.type == "any" or entry.type == "list" then
    return tContains(entry.questID, questID)
  elseif entry.type == "custom" and entry.relatedQuest then
    return tContains(entry.relatedQuest, questID)
  end
end

function Module:QuestEnabled(questID)

  for key, entry in pairs(presets) do
    if SI.db.Progress.Enable[key] and self:IsEntryContainsQuest(entry, questID) then
      return true
    end
  end

  for key, entry in pairs(SI.db.Progress.User) do
    if SI.db.Progress.Enable[key] and self:IsEntryContainsQuest(entry, questID) then
      return true
    end
  end
end

function Module:ShowTooltip(tooltip, columns, showall, preshow)
  local cpairs = SI.cpairs
  local first = true

  for _, key in ipairs(showall and self.displayAll or self.display) do
    local entry = presets[key] or SI.db.Progress.User[key]
    local show = false

    for _, t in cpairs(SI.db.Toons, true) do
      local store = t.Progress and t.Progress[key]

      if showall or (entry.type ~= "custom" and store and store.show) or (entry.type == "custom" and store and entry.showFunc(store, entry)) then
        show = true
        break
      end
    end

    if show then
      if first then
        preshow()
        first = false
      end

      local line = tooltip:AddLine(NORMAL_FONT_COLOR_CODE .. entry.name .. FONT_COLOR_CODE_CLOSE)

      for toon, t in cpairs(SI.db.Toons, true) do
        local store = t.Progress and t.Progress[key]

        if store and columns[toon .. 1] then
          local text, hoverFunc, hoverArg

          if entry.type == "custom" then
            text = entry.showFunc(store, entry)

            if entry.tooltipFunc then
              hoverFunc = TooltipCustomEntry
              hoverArg = { store, entry, toon }
            end
          elseif entry.type == "single" or entry.type == "any" then
            text = ShowQuestStore(store, entry)

            if entry.fullObjective then
              hoverFunc = TooltipQuestStore
              hoverArg = { store, entry, toon }
            end
          elseif entry.type == "list" then
            text = ShowQuestListStore(store, entry)
            hoverFunc = TooltipQuestListStore
            hoverArg = { store, entry, toon }
          end

          if text then
            local col = columns[toon .. 1]
            tooltip:SetCell(line, col, text, "CENTER", 4)

            if hoverFunc then
              tooltip:SetCellScript(line, col, "OnEnter", hoverFunc, hoverArg)
              tooltip:SetCellScript(line, col, "OnLeave", Tooltip.CloseIndicatorTip)
            end
          end
        end
      end
    end
  end
end
