local Data = select(2, ...)
local print = Data.print

if not Data.L then
  Data.L = setmetatable({}, {
    __index = function(_, k)
      return k
    end,
  })
  print("|cffff0000BattleGroundEnemiesFixed|r: Locales.lua failed to load. Reinstall the addon.")
end

local L = Data.L
local GetClassInfo = GetClassInfo
local GetSpecialization = C_SpecializationInfo and C_SpecializationInfo.GetSpecialization or GetSpecialization
local GetNumSpecializationsForClassID = C_SpecializationInfo and C_SpecializationInfo.GetNumSpecializationsForClassID
  or GetNumSpecializationsForClassID
local GetSpecializationInfoForClassID = GetSpecializationInfoForClassID
Data.IsForever = WOW_PROJECT_ID == WOW_PROJECT_CAMELOT
Data.IsClassicEra = WOW_PROJECT_ID == WOW_PROJECT_CLASSIC
Data.IsBurningCrusade = WOW_PROJECT_ID == WOW_PROJECT_BURNING_CRUSADE_CLASSIC
Data.SupportsArena = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE
  or WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC
  or Data.IsBurningCrusade
local IsRetail = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE
local isMopClassic = WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC
Data.PlayerRoles = { "TANK", "HEALER", "DAMAGER" }
Data.RaceNameToToken = {}
do
  local playableRaces = {
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
    10,
    11,
    22,
    24,
    25,
    26,
    27,
    28,
    29,
    30,
    31,
    32,
    34,
    35,
    36,
    37,
    52,
    70,
    84,
    85,
    86,
    91,
  }

  for i = 1, #playableRaces do
    local info = C_CreatureInfo.GetRaceInfo(playableRaces[i])

    if info and info.raceName and info.clientFileString then
      Data.RaceNameToToken[info.raceName] = info.clientFileString
    end
  end
end

Data.CyrillicToRomanian = {
  ["А"] = "a",
  ["а"] = "a",
  ["Б"] = "b",
  ["б"] = "b",
  ["В"] = "v",
  ["в"] = "v",
  ["Г"] = "g",
  ["г"] = "g",
  ["Д"] = "d",
  ["д"] = "d",
  ["Е"] = "e",
  ["е"] = "e",
  ["Ё"] = "e",
  ["ё"] = "e",
  ["Ж"] = "zh",
  ["ж"] = "zh",
  ["З"] = "z",
  ["з"] = "z",
  ["И"] = "i",
  ["и"] = "i",
  ["Й"] = "i",
  ["й"] = "i",
  ["К"] = "k",
  ["к"] = "k",
  ["Л"] = "l",
  ["л"] = "l",
  ["М"] = "m",
  ["м"] = "m",
  ["Н"] = "n",
  ["н"] = "n",
  ["О"] = "o",
  ["о"] = "o",
  ["П"] = "p",
  ["п"] = "p",
  ["Р"] = "r",
  ["р"] = "r",
  ["С"] = "s",
  ["с"] = "s",
  ["Т"] = "t",
  ["т"] = "t",
  ["У"] = "u",
  ["у"] = "u",
  ["Ф"] = "f",
  ["ф"] = "f",
  ["Х"] = "kh",
  ["х"] = "kh",
  ["Ц"] = "ts",
  ["ц"] = "ts",
  ["Ч"] = "ch",
  ["ч"] = "ch",
  ["Ш"] = "sh",
  ["ш"] = "sh",
  ["Щ"] = "shch",
  ["щ"] = "shch",
  ["Ъ"] = "ie",
  ["ъ"] = "ie",
  ["Ы"] = "y",
  ["ы"] = "y",
  ["Ь"] = "",
  ["ь"] = "",
  ["Э"] = "e",
  ["э"] = "e",
  ["Ю"] = "iu",
  ["ю"] = "iu",
  ["Я"] = "ia",
  ["я"] = "ia",
}
Data.Buttons = {
  Target = TARGET,
  Focus = SET_FOCUS,
  Custom = L.UserDefined,
}
Data.ObjectiveAndRespawnPosition = {
  Left = L.LEFT,
  Right = L.RIGHT,
  LeftToTargetCounter = L.LeftToTargetCounter,
}
Data.DisplayType = {
  Frame = L.Frame,
  Countdowntext = L.Countdowntext,
}
Data.DebuffTypes = {
  HELPFUL = {
    Magic = L.Magic,
  },
  HARMFUL = {
    Magic = L.Magic,
    Disease = L.Disease,
    Poison = L.Poison,
    Curse = L.Curse,
  },
}
Data.RandomDebuffType = {}
do
  local i = 1
  local DebuffTypeColor = DebuffTypeColor
    or {
      ["Magic"] = { r = 0.20, g = 0.60, b = 1.00 },
      ["Curse"] = { r = 0.60, g = 0.00, b = 1.00 },
      ["Disease"] = { r = 0.60, g = 0.40, b = 0 },
      ["Poison"] = { r = 0.00, g = 0.60, b = 0 },
      ["none"] = { r = 0.80, g = 0, b = 0 },
    }

  for engName, color in pairs(DebuffTypeColor) do
    Data.RandomDebuffType[i] = engName
    i = i + 1
  end
end

Data.AllPositions = {
  TOPLEFT = L.TOPLEFT,
  TOP = L.TOP,
  TOPRIGHT = L.TOPRIGHT,
  LEFT = L.LEFT,
  CENTER = L.CENTER,
  RIGHT = L.RIGHT,
  BOTTOMLEFT = L.BOTTOMLEFT,
  BOTTOM = L.BOTTOM,
  BOTTOMRIGHT = L.BOTTOMRIGHT,
}
Data.BasicPositions = {
  LEFT = L.LEFT,
  RIGHT = L.RIGHT,
}
Data.HorizontalDirections = {
  leftwards = L.Leftwards,
  rightwards = L.Rightwards,
}
Data.VerticalDirections = {
  upwards = L.Upwards,
  downwards = L.Downwards,
}
Data.SpellPriorities = {}
Data.BattlegroundspezificBuffs =
  {
    [1339] = {
      [0] = 156621,
      [1] = 156618,
    },
    [1460] = {
      [0] = 301091,
      [1] = 301089,
    },
    [112] = {
      [0] = 34976,
      [1] = 34976,
    },
    [1956] = {
      [0] = 34976,
      [1] = 34976,
    },
    [397] = {
      [0] = 34976,
      [1] = 34976,
    },
    [206] = {
      [0] = 156621,
      [1] = 156618,
    },
    [2345] = {
      [0] = 434339,
      [1] = 434339,
    },
    [417] = {
      [0] = 121164,
      [1] = 121175,
      [2] = 121176,
      [3] = 121177,
    },
  }

if isMopClassic then
  Data.BattlegroundspezificBuffs[92] = Data.BattlegroundspezificBuffs[1460]
  Data.BattlegroundspezificBuffs[206] = Data.BattlegroundspezificBuffs[1460]
end

local trinketCD

if IsRetail or UnitLevel("player") >= 70 then
  trinketCD = 120
else
  trinketCD = 300
end

Data.TrinketData = {
  [195710] = { cd = 180 },
  [42292] = { cd = trinketCD, itemID = 37865 },
  [208683] = { cd = 120 },
  [336126] = { cd = 120 },
  [196029] = { cd = false },
  [336128] = { cd = false },
  [363117] = { cd = false },
}
Data.Classes = {}
Data.RolesToSpec = { HEALER = {}, TANK = {}, DAMAGER = {} }
Data.ClassList = {}
do
  local specIdToRessource = {
    [250] = "RUNIC_POWER", 
    [251] = "RUNIC_POWER", 
    [252] = "RUNIC_POWER", 
    [577] = "FURY", 
    [581] = "FURY", 
    [102] = isMopClassic and "MANA" or "LUNAR_POWER", 
    [103] = "ENERGY", 
    [104] = "RAGE", 
    [105] = "MANA", 
    [1467] = "MANA", 
    [1468] = "MANA", 
    [1473] = "MANA", 
    [253] = "FOCUS", 
    [254] = "FOCUS", 
    [255] = "FOCUS", 
    [62] = "MANA", 
    [63] = "MANA", 
    [64] = "MANA", 
    [268] = "ENERGY", 
    [269] = "ENERGY", 
    [270] = "MANA", 
    [65] = "MANA", 
    [66] = "MANA", 
    [70] = "MANA", 
    [256] = "MANA", 
    [257] = "MANA", 
    [258] = isMopClassic and "MANA" or "INSANITY", 
    [259] = "ENERGY", 
    [260] = "ENERGY", 
    [261] = "ENERGY", 
    [262] = isMopClassic and "MANA" or "MAELSTROM", 
    [263] = "MANA", 
    [264] = "MANA", 
    [265] = "MANA", 
    [266] = "MANA", 
    [267] = "MANA", 
    [71] = "RAGE", 
    [72] = "RAGE", 
    [73] = "RAGE", 
  }
  local ClassRessources = {
    WARRIOR = "RAGE",
    PALADIN = "MANA",
    HUNTER = (IsRetail or isMopClassic) and "FOCUS" or "MANA",
    ROGUE = "ENERGY",
    PRIEST = "MANA",
    SHAMAN = "MANA",
    MAGE = "MANA",
    WARLOCK = "MANA",
    DRUID = "MANA",
    MONK = "ENERGY",
    DEATHKNIGHT = "RUNIC_POWER",
    DEMONHUNTER = "FURY",
    EVOKER = "MANA",
  }
  local hasSpecializations = not (Data.IsClassicEra or Data.IsBurningCrusade)
    and GetNumSpecializationsForClassID
    and GetSpecializationInfoByID
    and GetSpecialization

  for classID = 1, GetNumClasses() do
    local _, classToken = GetClassInfo(classID)

    if classToken then
      Data.Classes[classToken] = { Ressource = ClassRessources[classToken] }

      if hasSpecializations then
        for i = 1, GetNumSpecializationsForClassID(classID) do
          local specID, maleSpecName, _, icon, role = GetSpecializationInfoForClassID(classID, i, 2)
          Data.Classes[classToken][maleSpecName] =
            { roleID = role, specID = specID, specIcon = icon, Ressource = specIdToRessource[specID] }
          table.insert(Data.RolesToSpec[role], { classToken = classToken, specName = maleSpecName })
          local _, specName = GetSpecializationInfoForClassID(classID, i, 3)

          if not Data.Classes[classToken][specName] then
            Data.Classes[classToken][specName] = Data.Classes[classToken][maleSpecName]
          end
        end
      else
        table.insert(Data.ClassList, classToken)
      end
    end
  end
end
