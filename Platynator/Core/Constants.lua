local addonTable = select(2, ...)

local build = select(4, GetBuildInfo())

addonTable.Constants = {
  IsRetail = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE and build >= 120000,
  IsForever = build >= 16000 and build < 20000,
  IsMists = WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC,

  IsWrath = WOW_PROJECT_ID == WOW_PROJECT_WRATH_CLASSIC,
  IsBC = WOW_PROJECT_ID == WOW_PROJECT_BURNING_CRUSADE_CLASSIC,
  IsEra = WOW_PROJECT_ID == WOW_PROJECT_CLASSIC,
  IsClassic = WOW_PROJECT_ID ~= WOW_PROJECT_MAINLINE,

  IsMidnightNext = build >= 120200 or build < 20000 and build >= 16002,
  IsCVarsBack = C_CVar.GetCVarInfo("nameplateMotionSpeed") ~= nil,
  IsSecretsActive = C_Secrets and C_Secrets.HasSecretRestrictions() or false,
  IsPixelPerfectPlus = PixelUtil.SetRoundLayoutToNearestPixelRecursively,
  IsPrivateSVs = build >= 120200,

  DeathKnightMaxRunes = 6,

  ButtonFrameOffset = 5,

  CustomName = "_custom",

  DefaultFont = "Roboto Condensed Bold",
  FontFamilies = {"roman", "korean", "simplifiedchinese", "traditionalchinese", "russian"},

  LayerFrameLevelStep = 500,

  CastInterruptedDelay = 0.3,

  ClickRegionColor = CreateColor(5/255, 38/255, 223/255, 0.3),
  ClickRegionBorderColor = CreateColor(3/255, 21/255, 124/255),
  StackRegionColor = CreateColor(198/255, 0/255, 0/255, 0.3),
  StackRegionBorderColor = CreateColor(104/255, 0/255, 0/255),

  WidgetsInitializationOrder = {
    {"bars", "Bars"},
    {"texts", "Texts"},
    {"highlights", "Highlights"},
    {"specialBars", "SpecialBars"},
    {"markers", "Markers"},
  },
}

addonTable.Constants.IsClassic = addonTable.Constants.IsClassic and not addonTable.Constants.IsForever

addonTable.Constants.Events = {
  "SettingChanged",
  "RefreshStateChange",

  "SkinLoaded",

  "TextOverrideUpdated",

  "LegacyInterrupter",
  "QuestInfoUpdate",
  "MouseoverUpdate",

  "RoleChange",
  "SpecializationChanged",
  "EncounterUpdate",
  "PowerChange",
  "DungeonLevelUpdate",
  "TargetChanged",

  "CustomiseDesignsAssigned",
  "UnitDesignChange",
  "ShowRegion",
}

addonTable.Constants.RefreshReason = {
  Design = 1,
  Scale = 2,
  TargetBehaviour = 3,
  StackingBehaviour = 4,
  ShowBehaviour = 5,
  Simplified = 6,
  SimplifiedScale = 7,
  Clickable = 8,
  BlizzardWidgetScale = 9,
  DesignSelection = 10,
  Movement = 11,
}

addonTable.Constants.OldFontMapping = {
  ["ArialNarrow"] = "Arial Narrow",
  ["FritzQuadrata"] = "Friz Quadrata TT",
  ["2002"] = "2002",
  ["RobotoCondensed-Bold"] = addonTable.Constants.DefaultFont,
  ["Lato-Regular"] = "Lato",
  ["Poppins-SemiBold"] = "Poppins SemiBold",
  ["DiabloHeavy"] = "Diablo Heavy",
  ["AtkinsonHyperlegible-Regular"] = "Atkinson Hyperlegible Next",
}

addonTable.Constants.PowerMap = {
  [Enum.PowerType.Mana] = "mana",
  [Enum.PowerType.Rage] = "rage",
  [Enum.PowerType.Energy] = "energy",
  [Enum.PowerType.Focus] = "focus",
}

addonTable.Constants.DefaultRange = {

  ["DEATHKNIGHT"] = 30, 
  [250] = 30,
  [251] = 30,
  [252] = 30,
  [1455] = 30,

  ["DEMONHUNTER"] = 30, 
  [577] = 30,
  [581] = 30,
  [1480] = 30,
  [1456] = 30,

  ["DRUID"] = 30, 
  [102] = 40,
  [103] = 40,
  [104] = 40,
  [105] = 40,
  [1447] = 40,

  ["EVOKER"] = 25,
  [1467] = 25,
  [1468] = 25,
  [1473] = 25,
  [1465] = 25,

  ["HUNTER"] = addonTable.Constants.IsForever and 35 or 40,
  [253] = 40,
  [254] = 40,
  [255] = 40,
  [1448] = 40,

  ["MAGE"] = 30,
  [62] = 40,
  [63] = 40,
  [64] = 40,
  [1449] = 40,

  ["MONK"] = 30,
  [268] = 40,
  [270] = 40,
  [269] = 40,
  [1450] = 30,

  ["PALADIN"] = 30,
  [65] = 40,
  [66] = 30,
  [70] = 30,
  [1451] = 30,

  ["PRIEST"] = 30, 
  [256] = 40,
  [257] = 40,
  [258] = 40,
  [1452] = 40,

  ["ROGUE"] = 30,
  [259] = 30,
  [260] = 20,
  [261] = 30,
  [1453] = 30,

  ["SHAMAN"] = 30,
  [262] = 40,
  [263] = 40,
  [264] = 40,
  [1444] = 40,

  ["WARLOCK"] = 30,
  [265] = 40,
  [266] = 40,
  [267] = 40,
  [1454] = 40,
  ["WARRIOR"] = 20, 
  [71] = 30,
  [72] = 30,
  [73] = 30,
  [1446] = 30,
}
addonTable.Constants.RangeModifier = {
  [276079] = 40,
  [429211] = 40,
  [197524] = 45,
  [459559] = 46,
  [428377] = 46,
  [1271948] = 35,
}
