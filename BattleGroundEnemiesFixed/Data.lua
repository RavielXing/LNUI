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

Data.BattlegroundspezificBuffs[2524] = Data.IsForever and { [0] = 1284560, [1] = 1284560 }
  or Data.BattlegroundspezificBuffs[112]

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

do
  local _, class = UnitClass("player")
  local interface = select(4, GetBuildInfo())
  local forever = interface >= 16000 and interface < 20000
  local function itemsForeverBeta()
    return {
      [5] = { 8149, 15826, 16308, 17117, 22259, 22432, 206466, 208760, 208855, 209027, 209057, 213036, 221199, 225943 },
      [10] = { 9606, 9618, 9619, 9620, 9621, 10699, 17626, 17689, 226472 },
      [15] = { 4559 },
      [20] = { 1191, 2012, 4388, 10645, 13892, 17757, 18209, 22048, 202251, 227936, 232344 },
      [25] = { 13289 },
      [30] = { 835, 1404, 1434, 1444, 1472, 1704, 1854, 1914, 1995, 2091, 3434, 3441, 4479, 4480, 4481, 4941, 5079, 5457, 6436, 7344, 7734, 9328, 9394, 10588, 10716, 10720, 11170, 11522, 11565, 12288, 12646, 12647, 13213, 13509, 13514, 17202, 17310, 20084, 20908, 21038, 21713, 22200, 22206, 22218, 220649, 228576, 233226 },
      [35] = { 1258, 1399, 1402, 8688, 18904, 220568, 233216 },
      [40] = { 4945, 8348, 191414, 208773, 208843, 209047 },
      [45] = { 221316 },
      [100] = { 5418, 17162, 23715, 23718, 23719, 23721, 23722, 227685 },
    }
  end
  local function spellsForeverBeta()
    return {
      DEATHKNIGHT = { 49576, 47541 },
      DEMONHUNTER = { 185123, 183752, 204021 },
      DRUID = { 5176, 339, 6795, 33786, 22568, 8921 },
      EVOKER = { 362969 },
      HUNTER = { 466930, 75 },
      MAGE = { 44614, 11366, 5019, 118, 116, 133, 44425 },
      MONK = { 115546, 115078, 100780, 117952 },
      PALADIN = { 853, 35395, 62124, 183218, 20271, 20473 },
      PRIEST = { 589, 18807, 8092, 585, 5019 },
      ROGUE = { 185565, 36554, 185763, 2094, 921 },
      SHAMAN = { 370, 8042, 117014, 188196, 73899 },
      WARLOCK = { 234153, 198590, 232670, 403677, 426320, 5019, 686, 5782 },
      WARRIOR = { 355, 5246, 100 },
    }
  end
  local function spellsForever()
    return {
      DEATHKNIGHT = { 49576, 47541 },
      DEMONHUNTER = { 185123, 183752, 204021 },
      DRUID = { 5176, 339, 6795, 33786, 22568, 8921 },
      EVOKER = { 362969 },
      HUNTER = { 466930, 75, 2764 },
      MAGE = { 44614, 11366, 5019, 118, 116, 133, 44425 },
      MONK = { 115546, 115078, 100780, 117952 },
      PALADIN = { 853, 35395, 62124, 183218, 20271, 20473 },
      PRIEST = { 589, 18807, 8092, 585, 5019, 8092 },
      ROGUE = { 2764, 185565, 36554, 185763, 2094, 921 },
      SHAMAN = { 370, 8042, 117014, 188196, 73899, 403, 8042 },
      WARLOCK = { 172, 348, 17877, 18223, 689, 403677, 426320, 5019, 686, 5782 },
      WARRIOR = { 355, 5246, 100, 2764 },
    }
  end
  local function itemsTBC()
    return {
      [2] = { 168948, 194718 },
      [3] = { 42732, 200469 },
      [4] = { 129055 },
      [5] = { 8149, 15826, 17117, 22259, 22432, 23485, 23659, 33310, 33342, 33554, 33563, 33806, 34954, 34973, 35116, 35401, 35736, 36771, 36786, 36956, 37045, 37125, 37187, 37202, 37568, 37576, 38330, 38467, 38627, 38676, 38731, 40587, 45001, 45080, 49948, 50742, 50746, 52014, 52271, 52712, 53120, 56837, 58502, 58885, 58955, 58965, 61302, 63150, 63427, 65667, 67232, 71978, 72110, 79021, 79057, 79102, 79819, 79932, 80302, 80590, 80591, 80592, 80593, 80594, 80595, 85215, 85216, 85217, 85219, 85267, 85268, 85269, 89197, 89202, 89233, 89326, 89328, 89329, 89880, 91806, 114835, 133065, 136605, 137299, 139463, 142065, 142262, 143597, 143773, 150759, 151563, 151570, 151624, 152472, 152630, 152971, 152995, 153049, 153112, 153496, 153513, 156518, 156532, 157771, 158678, 159470, 159782, 160045, 160429, 160433, 160559, 160561, 160571, 160585, 161247, 162450, 162589, 163607, 163720, 163740, 166972, 166973, 167041, 168410, 169653, 172020, 173013, 173148, 174197, 174326, 177817, 180613, 181364, 183689, 183698, 183797, 184622, 186445, 186448, 186695, 187504, 192467, 192795, 194052, 194434, 197805, 202874, 208124, 208738, 208985, 213539, 215145, 216687, 217159, 219385, 224799 },
      [6] = { 164766, 219525 },
      [7] = { 61323, 62899, 63350, 153249 },
      [8] = { 33278, 34368, 35943, 37932, 56821, 82311, 128776, 152730, 178751, 178901 },
      [9] = { 212453 },
      [10] = { 9606, 9618, 9619, 9620, 9621, 10699, 17626, 17689, 22962, 28547, 30656, 32321, 33418, 34083, 35293, 36859, 37307, 38697, 40551, 41988, 42164, 43059, 44576, 47033, 50131, 52709, 52819, 53009, 54215, 54462, 54463, 56012, 56222, 56794, 58167, 58200, 58203, 60382, 60870, 62057, 62326, 62541, 64312, 67249, 68679, 69240, 78947, 79884, 80220, 81177, 82381, 86536, 90067, 106958, 106987, 107656, 112321, 118418, 119440, 124100, 129190, 132877, 136386, 139584, 152278, 153537, 153565, 156549, 158190, 158907, 158908, 166784, 166785, 168053, 168811, 169860, 169943, 169944, 170161, 172955, 173870, 174040, 174323, 175063, 184292, 184314, 187943, 193917, 202096, 202112, 202271, 202714, 205045, 205276, 207632, 219469, 223322 },
      [12] = { 208068 },
      [15] = { 30651, 30652, 30653, 30654, 31129, 32907, 33069, 33621, 36764, 38573, 39268, 42480, 44959, 46722, 50741, 52481, 53101, 53104, 53105, 54455, 56184, 58169, 58966, 58967, 79027, 115475, 115533, 152395, 152613, 153024, 158935, 161333, 165723, 165762, 165815, 170557, 173691, 178051, 179359, 179921, 179978, 179983, 186089, 186102, 186199, 186569, 188252, 189384, 193064, 197928, 219322, 219323, 219324, 224194 },
      [20] = { 1191, 4388, 10645, 13892, 17757, 22048, 22473, 22783, 22784, 23394, 23693, 29513, 29817, 29818, 30175, 30259, 31518, 31678, 33088, 33796, 34127, 34257, 34711, 34869, 36796, 36827, 36835, 36847, 37708, 39157, 39206, 39238, 39577, 39651, 39664, 40397, 42624, 42894, 43206, 43315, 44889, 44975, 46363, 48104, 49202, 52044, 52073, 52484, 52566, 53107, 55141, 55158, 55230, 56798, 57920, 58177, 63079, 63426, 67241, 68606, 71085, 77475, 80074, 85884, 87558, 87763, 91902, 93180, 93751, 93806, 94123, 102464, 103786, 103789, 103795, 103797, 114967, 116172, 116810, 116811, 116812, 118414, 118415, 118511, 118905, 124506, 127707, 128634, 128650, 130260, 131760, 133647, 134119, 134824, 134860, 137538, 142260, 142494, 142495, 142496, 142497, 151135, 151763, 152590, 153350, 162631, 166230, 167071, 167091, 168122, 168525, 169069, 173534, 174749, 178940, 183105, 184505, 184506, 186094, 187708, 187816, 187839, 188002, 188697, 189449, 189479, 189561, 189572, 189573, 191408, 191682, 191854, 191865, 192477, 192743, 194447, 198355, 202613, 202875, 203383, 203390, 203706, 205980, 208884, 211535, 229413 },
      [25] = { 13289, 24268, 31463, 32408, 34979, 46885, 49649, 50307, 55049, 55050, 74771, 86567, 104298, 117013, 117015, 153012, 170540, 195519, 198088, 198478, 202855, 204274, 204808, 206448, 208846, 209349, 210010, 210011, 210199, 210881, 228996 },
      [30] = { 835, 1399, 1434, 4479, 4480, 4481, 4941, 5079, 5457, 6436, 7734, 9328, 10716, 10720, 11522, 11565, 12288, 12646, 12647, 13213, 13514, 17202, 17310, 21038, 21713, 22200, 22218, 23337, 23417, 23835, 23995, 30811, 30854, 31403, 31809, 31828, 32680, 32960, 33108, 33606, 33607, 33865, 34068, 34191, 34598, 34684, 35557, 36732, 38515, 40354, 40686, 40917, 41121, 42774, 43166, 43663, 44246, 44653, 44915, 45073, 49138, 49199, 49882, 50163, 52710, 52715, 56069, 56227, 57172, 58935, 60861, 64637, 69825, 80337, 85231, 86589, 92019, 93159, 101677, 110490, 110492, 114983, 116119, 116648, 116651, 117438, 118179, 118181, 118182, 118183, 118184, 118185, 118283, 118284, 118285, 118286, 118287, 118288, 118643, 119083, 122120, 128632, 128648, 130233, 133580, 133585, 136339, 138026, 138733, 139427, 143863, 147023, 147420, 153219, 155823, 156665, 156831, 156868, 158332, 160307, 160525, 168407, 168947, 169209, 169446, 169673, 169674, 169675, 173157, 173358, 173693, 177839, 178873, 180446, 180661, 180678, 180688, 180689, 180874, 183602, 183944, 185946, 186431, 186679, 187186, 188261, 188268, 188692, 188693, 189454, 189862, 192471, 193757, 193892, 194122, 194712, 194731, 194733, 194734, 194735, 194736, 194738, 194818, 198087, 198477, 200120, 202270, 204473, 206160, 209996, 210755, 210764, 210766, 210767, 211302, 212602, 215142, 215158, 218124, 223220, 224026, 225200, 225887 },
      [35] = { 18904, 24269, 24501, 35121, 39158, 41505, 41509, 44890, 49028, 54442, 56576, 88378, 119216, 151363, 180899, 193212 },
      [38] = { 140786 },
      [40] = { 4945, 28767, 33581, 34255, 37438, 38332, 38380, 39615, 44114, 44222, 44228, 44812, 50430, 52490, 53794, 55165, 56169, 56847, 60490, 60808, 65162, 69832, 74612, 82468, 88577, 88590, 93668, 108903, 114125, 114926, 116400, 116759, 118007, 118190, 118199, 118616, 124224, 128505, 128506, 128772, 132500, 132501, 132502, 132503, 132504, 132505, 132506, 132507, 132510, 133706, 133761, 133775, 133928, 133998, 133999, 137329, 138116, 139589, 139882, 141005, 141306, 141411, 142173, 144331, 144332, 144333, 144334, 147882, 147883, 151368, 151369, 151370, 152574, 153483, 153571, 153675, 156528, 156649, 159796, 159882, 160052, 160659, 160753, 160833, 165702, 165806, 167013, 167018, 167019, 167383, 168012, 168271, 169305, 169307, 169311, 169490, 169769, 169816, 169858, 170252, 171373, 172672, 173069, 173087, 174927, 175732, 175733, 177836, 178495, 178496, 178567, 178809, 178810, 178826, 179535, 179613, 179938, 179939, 180117, 180708, 181357, 181360, 182653, 184313, 185720, 186421, 186474, 188254, 188265, 191044, 191372, 191373, 191374, 193826, 193856, 194308, 194872, 198047, 198086, 201815, 204343, 205224, 208321, 211000, 212257, 212258, 212259, 212325, 212450, 212963, 212964, 212965, 213629, 224047, 225651 },
      [45] = { 23836, 28369, 32698, 34691, 34812, 35352, 49647, 52059, 52833, 62794, 64445, 167870, 179719, 194304, 194310, 203963, 207057, 207083, 208615, 208616 },
      [46] = { 202610 },
      [50] = { 116139, 129372, 134836, 147017, 147019, 151960, 151970, 155565, 158216, 159624, 160443, 160557, 161452, 165576, 168905, 173944, 184021, 184030, 186422, 186437, 207084, 208389, 211344, 212454, 219313 },
      [55] = { 74637 },
      [60] = { 32825, 34111, 34121, 37877, 37887, 49700, 50851, 52043, 127030, 153679, 155822, 156516, 156928, 169279, 183165, 192436, 209999 },
      [70] = { 41265, 202642 },
      [75] = { 185949 },
      [80] = { 35278, 35506, 42769, 49596, 50031, 62775, 63092, 63104, 63393, 152572, 152610, 159761, 168253, 185742, 185829, 194891 },
      [90] = { 133925 },
      [100] = { 33119, 41058, 44212, 83134, 109082, 144227, 151307, 160739, 161422, 163604, 222976 },
      [120] = { 160988, 168430, 169681, 211963 },
      [150] = { 42986, 46954, 153204, 154893, 192750 },
      [200] = { 75208, 86546, 89163, 152657 },
      [300] = { 201414 },
    }
  end
  local function spellsTBC()
    return {
      DEATHKNIGHT = { 49576, 47541 },
      DEMONHUNTER = { 185123, 183752, 204021 },
      DRUID = { 5176, 339, 6795, 33786, 22568, 8921 },
      EVOKER = { 362969 },
      HUNTER = { 466930, 75, 2764 },
      MAGE = { 44614, 11366, 5019, 118, 116, 133, 44425 },
      MONK = { 115546, 115078, 100780, 117952 },
      PALADIN = { 853, 35395, 62124, 183218, 20271, 20473 },
      PRIEST = { 589, 8092, 585, 5019, 8092 },
      ROGUE = { 2764, 185565, 36554, 185763, 2094, 921 },
      SHAMAN = { 370, 8042, 117014, 188196, 73899, 403, 8042 },
      WARLOCK = { 172, 348, 17877, 18223, 689, 5019, 686, 5782 },
      WARRIOR = { 355, 5246, 100, 2764 },
    }
  end
  local function spellsRetail()
    return {
      DEATHKNIGHT = { 49576, 47541 },
      DEMONHUNTER = { 185123, 183752, 204021 },
      DRUID = { 5176, 339, 6795, 33786, 22568, 8921 },
      EVOKER = { 362969 },
      HUNTER = { 466930, 75 },
      MAGE = { 44614, 11366, 5019, 118, 116, 133, 44425 },
      MONK = { 115546, 115078, 100780, 117952 },
      PALADIN = { 853, 35395, 62124, 183218, 20271, 20473 },
      PRIEST = { 589, 8092, 585, 5019 },
      ROGUE = { 185565, 36554, 185763, 2094, 921 },
      SHAMAN = { 370, 8042, 117014, 188196, 73899 },
      WARLOCK = { 234153, 198590, 232670, 5019, 686, 5782 },
      WARRIOR = { 355, 5246, 100 },
    }
  end
  if forever and WOW_PROJECT_ID == WOW_PROJECT_MAINLINE then
    Data.RangeItems = itemsForeverBeta()
    Data.RangeSpells = spellsForeverBeta()[class] or {}
  elseif forever then
    Data.RangeItems = itemsForeverBeta()
    Data.RangeSpells = spellsForever()[class] or {}
  elseif WOW_PROJECT_ID == WOW_PROJECT_CLASSIC then
    Data.RangeItems = itemsForeverBeta()
    Data.RangeSpells = spellsForever()[class] or {}
  elseif WOW_PROJECT_ID == WOW_PROJECT_BURNING_CRUSADE_CLASSIC then
    Data.RangeItems = itemsTBC()
    Data.RangeSpells = spellsTBC()[class] or {}
  elseif WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC then
    Data.RangeItems = itemsTBC()
    Data.RangeSpells = spellsTBC()[class] or {}
  else
    Data.RangeItems = itemsTBC()
    Data.RangeSpells = spellsRetail()[class] or {}
  end
end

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
