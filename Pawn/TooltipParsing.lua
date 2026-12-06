








local L = PawnLocal.TooltipParsing

if PawnLocal.ThousandsSeparator == "NBSP" then PawnLocal.ThousandsSeparator = "\194\160" end
local Key, Value
local NumberExpandedPattern = "(-?[%%d%%., ]+)"
if LARGE_NUMBER_SEPERATOR == "-" then
	
	
	NumberExpandedPattern = "(-?[%%d%%., %-]+)"
end
for Key, Value in pairs(L) do
	L[Key] = gsub(Value, "#", NumberExpandedPattern)
end








PawnSeparators =
{
	", ",
	"/",
	" & ",
	" " .. L.MultiStatSeparator1 .. " ", 
}


PawnKillLines =
{
	"^ \n$", 
	" %(%d+/%d+%)$", 
	"（%d+/%d+）$", 
	"^|cffffd100If equipped:", 
}

if MI_LightBlue and MI_TXT_DROPPED_BY then
	tinsert(PawnKillLines, "^" .. MI_LightBlue .. MI_TXT_DROPPED_BY)
end


PawnSeparatorIgnorePrefixes =
{
	'"', 
	L.Equip,
	L.Use,
	L.ChanceOnHit,
}



PawnNormalizationRegexes =
{
	{"^|c........(.+)$", "%1"}, 
	{L.NormalizationEnchant, "%1"}, 
	{"^([%w%s%.]+) %+(%d+)%%?$", "+%2 %1"}, 
}












PawnRegexes =
{
	
	
	
	{L.HaventCollectedAppearance}, 
	{"^" .. PawnGameConstantUnwrapped(SELL_PRICE) .. ":"}, 
	{PawnGameConstant(ITEM_QUALITY0_DESC)}, 
	{PawnGameConstant(ITEM_QUALITY1_DESC)}, 
	{PawnGameConstant(ITEM_QUALITY2_DESC)}, 
	{PawnGameConstant(ITEM_QUALITY3_DESC)}, 
	{PawnGameConstant(ITEM_QUALITY4_DESC)}, 
	{PawnGameConstant(ITEM_QUALITY5_DESC)}, 
	{PawnGameConstant(ITEM_QUALITY7_DESC)}, 
	{L.RaidFinder}, 
	{L.Flexible}, 
	{L.Heroic}, 
	{L.Elite}, 
	{L.HeroicElite}, 
	{L.Thunderforged}, 
	{L.HeroicThunderforged}, 
	{L.Timeless}, 
	{L.Titanforged}, 
	{L.Warforged}, 
	{L.HeroicWarforged}, 
	{L.UpgradeLevel}, 
	{PawnGameConstantIgnoredPlaceholder(EQUIPMENT_SETS)}, 
	{PawnGameConstant(ITEM_UNSELLABLE)}, 
	{PawnGameConstant(ITEM_SOULBOUND)}, 
	{PawnGameConstant(ITEM_BIND_ON_EQUIP)}, 
	{PawnGameConstant(ITEM_BIND_ON_PICKUP)}, 
	{PawnGameConstant(ITEM_BIND_ON_USE)}, 
	{PawnGameConstant(ITEM_BIND_TO_ACCOUNT)}, 
	{PawnGameConstant(ITEM_ACCOUNTBOUND)}, 
	{PawnGameConstant(ITEM_BIND_TO_BNETACCOUNT)}, 
	{PawnGameConstant(ITEM_BNETACCOUNTBOUND)}, 
	{PawnGameConstant(ITEM_BIND_TO_ACCOUNT_UNTIL_EQUIP)}, 
	{"^" .. PawnGameConstantUnwrapped(ITEM_UNIQUE)}, 
	{"^" .. PawnGameConstantUnwrapped(ITEM_UNIQUE_EQUIPPABLE)}, 
	{"^" .. PawnGameConstantUnwrapped(ITEM_BIND_QUEST)}, 
	{PawnGameConstant(ITEM_STARTS_QUEST)}, 
	{L.MultiStatHeading}, 
	{PawnGameConstant(PROFESSIONS_USED_IN_COOKING)}, 
	{PawnGameConstant(ITEM_CONJURED)}, 
	{PawnGameConstant(ITEM_PROSPECTABLE)}, 
	{PawnGameConstant(ITEM_MILLABLE)}, 
	{PawnGameConstant(ITEM_DISENCHANT_ANY_SKILL)}, 
	{PawnGameConstant(ITEM_DISENCHANT_NOT_DISENCHANTABLE)}, 
	{PawnGameConstantIgnoredPlaceholder(ITEM_PROPOSED_ENCHANT)}, 
	{L.DisenchantingRequires}, 
	{PawnGameConstant(ITEM_ENCHANT_DISCLAIMER)}, 
	{L.Charges}, 
	{PawnGameConstant(LOCKED)}, 
	{PawnGameConstant(ENCRYPTED)}, 
	{PawnGameConstant(ITEM_SPELL_KNOWN)}, 
	{PawnGameConstant(INVTYPE_HEAD)}, 
	{PawnGameConstant(INVTYPE_NECK)}, 
	{PawnGameConstant(INVTYPE_SHOULDER)}, 
	{PawnGameConstant(INVTYPE_CLOAK)}, 
	{PawnGameConstant(INVTYPE_ROBE)}, 
	{PawnGameConstant(INVTYPE_BODY)}, 
	{PawnGameConstant(INVTYPE_TABARD)}, 
	{PawnGameConstant(INVTYPE_WRIST)}, 
	{PawnGameConstant(INVTYPE_HAND)}, 
	{PawnGameConstant(INVTYPE_WAIST)}, 
	{PawnGameConstant(INVTYPE_FEET)}, 
	{PawnGameConstant(INVTYPE_LEGS)}, 
	{PawnGameConstant(INVTYPE_FINGER)}, 
	{PawnGameConstant(INVTYPE_TRINKET)}, 
	{PawnGameConstant(INVTYPE_RELIC or "UNUSED")}, 
	{PawnGameConstant(MAJOR_GLYPH)}, 
	{PawnGameConstant(MINOR_GLYPH)}, 
	{PawnGameConstant(PRIME_GLYPH)}, 
	{PawnGameConstant(REFORGED or "UNUSED")}, 
	{PawnGameConstant(MOUNT)}, 
	{PawnGameConstantIgnoredPlaceholder(ITEM_CLASSES_ALLOWED)}, 
	{PawnGameConstantIgnoredPlaceholder(ITEM_RACES_ALLOWED)}, 
	{PawnGameConstantIgnoredNumberPlaceholder(DURABILITY_TEMPLATE)}, 
	{L.Duration},
	{L.CooldownRemaining},
	{"<.+>"}, 
	{PawnGameConstantIgnoredPlaceholder(ITEM_WRITTEN_BY)}, 
	{L.BagSlots}, 
	{L.TemporaryBuffSeconds}, 
	{L.TemporaryBuffMinutes}, 
	{PawnGameConstantIgnoredPlaceholder(ENCHANT_ITEM_REQ_SKILL)}, 
	{L.Corruption}, 

	
	
	
	{"^" .. (gsub(ITEM_LEVEL, "%%d", "(%%d+)")), "ItemLevel"},
	{L.HeirloomLevelRange, "MaxScalingLevel"}, 
	{L.HeirloomXpBoost, "XpBoost", 1, PawnMultipleStatsFixed}, 
	{L.HeirloomXpBoost2, "XpBoost", 1, PawnMultipleStatsFixed}, 
	{PawnGameConstant(INVTYPE_RANGED), "IsRanged", 1, PawnMultipleStatsFixed}, 
	{PawnGameConstant(INVTYPE_RANGEDRIGHT), "IsRanged", 1, PawnMultipleStatsFixed}, 
	{PawnGameConstant(INVTYPE_WEAPON), "IsOneHand", 1, PawnMultipleStatsFixed}, 
	{PawnGameConstant(INVTYPE_2HWEAPON), "IsTwoHand", 1, PawnMultipleStatsFixed}, 
	{PawnGameConstant(INVTYPE_WEAPONMAINHAND), "IsMainHand", 1, PawnMultipleStatsFixed}, 
	{PawnGameConstant(INVTYPE_WEAPONOFFHAND), "IsOffHand", 1, PawnMultipleStatsFixed}, 
	{PawnGameConstant(INVTYPE_HOLDABLE), "IsFrill", 1, PawnMultipleStatsFixed}, 
	{L.WeaponDamage, "MinDamage", 1, PawnMultipleStatsExtract, "MaxDamage", 2, PawnMultipleStatsExtract}, 
	{L.WeaponDamageExact, "MinDamage", 1, PawnMultipleStatsExtract, "MaxDamage", 1, PawnMultipleStatsExtract}, 
	{L.WeaponDamageFire, "MinDamage", 1, PawnMultipleStatsExtract, "MaxDamage", 2, PawnMultipleStatsExtract}, 
	{L.WeaponDamageFireExact, "MinDamage", 1, PawnMultipleStatsExtract, "MaxDamage", 1, PawnMultipleStatsExtract}, 
	{L.WeaponDamageShadow, "MinDamage", 1, PawnMultipleStatsExtract, "MaxDamage", 2, PawnMultipleStatsExtract}, 
	{L.WeaponDamageShadowExact, "MinDamage", 1, PawnMultipleStatsExtract, "MaxDamage", 1, PawnMultipleStatsExtract}, 
	{L.WeaponDamageNature, "MinDamage", 1, PawnMultipleStatsExtract, "MaxDamage", 2, PawnMultipleStatsExtract}, 
	{L.WeaponDamageNatureExact, "MinDamage", 1, PawnMultipleStatsExtract, "MaxDamage", 1, PawnMultipleStatsExtract}, 
	{L.WeaponDamageArcane, "MinDamage", 1, PawnMultipleStatsExtract, "MaxDamage", 2, PawnMultipleStatsExtract}, 
	{L.WeaponDamageArcaneExact, "MinDamage", 1, PawnMultipleStatsExtract, "MaxDamage", 1, PawnMultipleStatsExtract}, 
	{L.WeaponDamageFrost, "MinDamage", 1, PawnMultipleStatsExtract, "MaxDamage", 2, PawnMultipleStatsExtract}, 
	{L.WeaponDamageFrostExact, "MinDamage", 1, PawnMultipleStatsExtract, "MaxDamage", 1, PawnMultipleStatsExtract}, 
	{L.WeaponDamageHoly, "MinDamage", 1, PawnMultipleStatsExtract, "MaxDamage", 2, PawnMultipleStatsExtract}, 
	{L.WeaponDamageHolyExact, "MinDamage", 1, PawnMultipleStatsExtract, "MaxDamage", 1, PawnMultipleStatsExtract}, 
	{L.WeaponDamageEnchantment, "MinDamage", 1, PawnMultipleStatsExtract, "MaxDamage", 1, PawnMultipleStatsExtract}, 
	{L.WeaponDamageEquip, "MinDamage", 1, PawnMultipleStatsExtract, "MaxDamage", 1, PawnMultipleStatsExtract}, 
	{L.Scope, "MinDamage", 1, PawnMultipleStatsExtract, "MaxDamage", 1, PawnMultipleStatsExtract}, 
	{L.AllStats, "Strength", 1, PawnMultipleStatsExtract, "Agility", 1, PawnMultipleStatsExtract, "Stamina", 1, PawnMultipleStatsExtract, "Intellect", 1, PawnMultipleStatsExtract, "Spirit", 1, PawnMultipleStatsExtract}, 
	{L.Strength, "Strength"},
	{L.Agility, "Agility"},
	{L.Stamina, "Stamina"},
	{L.Intellect, "Intellect"}, 
	{L.Spirit, "Spirit"},
	{L.EnchantmentTitaniumWeaponChain, "HasteRating", 28, PawnMultipleStatsFixed}, 
	{L.EnchantmentPyriumWeaponChain, "HasteRating", 8, PawnMultipleStatsFixed}, 
	{L.EnchantmentLivingSteelWeaponChain, "CritRating", 13, PawnMultipleStatsFixed}, 
	{L.Dodge, "DodgeRating"}, 
	{L.Dodge2, "DodgeRating"}, 
	{L.Dodge3, "DodgeRating"}, 
	{L.DodgePercent, "DodgeRating"}, 
	{L.DodgeRating, "DodgeRating"}, 
	{L.DodgeRating2, "DodgeRating"}, 
	{L.DodgeRatingShort, "DodgeRating"}, 
	{L.Parry, "ParryRating"},
	{L.Parry2, "ParryRating"}, 
	{L.ParryPercent, "ParryRating"}, 
	{L.ParryRating, "ParryRating"}, 
	{L.ParryRatingShort, "ParryRating"}, 
	{L.DefenseRating, "DefenseRating"}, 
	{L.DefenseRating2, "DefenseRating"}, 
	{L.DefenseRatingSimple, "DefenseRating"}, 
	{L.DefenseSkill, "DefenseRating"}, 
	{L.DefenseSkillSimple, "DefenseRating"}, 
	{L.BlockPercent, "BlockRating"}, 
	{L.BlockRating, "BlockRating"}, 
	{L.BlockRating2, "BlockRating"}, 
	{L.Block, "BlockValue"}, 
	{L.BlockValue, "BlockValue"}, 
	{L.BlockValueForever, "BlockValue"}, 
	{L.Dps}, 
	{L.DpsAdd, "Dps"},
	{L.EnchantmentFieryWeapon, "Dps", 4, PawnMultipleStatsFixed}, 
	{L.Crit, "CritRating"},
	{L.Crit2, "CritRating"},
	{L.CritPercent, "CritRating"}, 
	{L.CritPercentCombined, "CritRating", 1, PawnMultipleStatsExtract, "SpellCritRating", 1, PawnMultipleStatsExtract}, 
	{L.CritRating, "CritRating"}, 
	{L.CritRating2, "CritRating"}, 
	{L.CritRating3, "CritRating"}, 
	{L.CritRatingShort, "CritRating"}, 
	{L.ScopeCrit, "CritRating"},
	{L.ScopeRangedCrit, "CritRating"}, 
	{L.SpellCrit, "SpellCritRating"}, 
	{L.SpellCritRating, "SpellCritRating"}, 
	{L.SpellCritRating2, "SpellCritRating"}, 
	{L.SpellCritRatingShort, "SpellCritRating"}, 
	{L.SpellCritRatingShort2, "SpellCritRating"}, 
	{L.SpellCritRatingShort3, "SpellCritRating"}, 
	{L.Hit, "HitRating"}, 
	{L.Hit2, "HitRating"}, 
	{L.HitPercentCombined, "HitRating", 1, PawnMultipleStatsExtract, "SpellHitRating", 1, PawnMultipleStatsExtract}, 
	{L.HitRating, "HitRating"}, 
	{L.HitRating2, "HitRating"}, 
	{L.HitRating3, "HitRating"}, 
	{L.HitRatingShort, "HitRating"}, 
	{L.HitRatingShorter, "HitRating"}, 
	{L.SpellHit, "SpellHitRating"}, 
	{L.SpellHitRating, "SpellHitRating"}, 
	{L.SpellHitRating2, "SpellHitRating"}, 
	{L.SpellHitRatingShort, "SpellHitRating"}, 
	{L.Expertise, "ExpertiseRating"}, 
	{L.ExpertiseRating, "ExpertiseRating"}, 
	{L.ExpertiseRatingShort, "ExpertiseRating"}, 
	{L.ExpertiseClassic, "ExpertiseRating"}, 
	{L.ExpertiseForever, "ExpertiseRating"}, 
	{L.ArmorPenetration, "ArmorPenetration"},
	{L.ArmorPenetrationRating, "ArmorPenetration"}, 
	{L.ArmorPenetrationRating2, "ArmorPenetration"}, 
	{L.ArmorPenetrationShort, "ArmorPenetration"}, 
	{L.Resilience, "ResilienceRating"}, 
	{L.Resilience2, "ResilienceRating"}, 
	{L.ResilienceRating, "ResilienceRating"}, 
	{L.ResilienceRatingShort, "ResilienceRating"}, 
	{L.PvPPower, "SpellPenetration"}, 
	{L.EnchantmentCounterweight, "HasteRating"}, 
	{L.Haste, "HasteRating"}, 
	{L.Haste2, "HasteRating"}, 
	{L.HasteRating, "HasteRating"}, 
	{L.HasteRating2, "HasteRating"}, 
	{L.HasteRatingShort, "HasteRating"}, 
	{L.HasteClassic, "HasteRating"}, 
	{L.HasteCombined, "HasteRating"}, 
	{L.SpellHasteRating, "SpellHasteRating"}, 
	{L.SpellHasteRatingShort, "SpellHasteRating"}, 
	{L.SpellHasteClassic, "SpellHasteRating"}, 
	{L.SpellPenetration, "SpellPenetration"}, 
	{L.SpellPenetrationClassic, "SpellPenetration"}, 
	{L.SpellPenetrationForever, "SpellPenetration"}, 
	{L.SpellPenetrationShort, "SpellPenetration"}, 
	{L.Mastery, "MasteryRating"}, 
	{L.Mastery2, "MasteryRating"}, 
	{L.Multistrike, "Multistrike"},
	{L.Versatility, "Versatility"}, 
	{L.Leech, "Leech"}, 
	{L.Avoidance, "Avoidance"}, 
	{PawnGameConstant(STAT_STURDINESS), "Indestructible", 1, PawnMultipleStatsFixed}, 
	{L.MovementSpeed, "MovementSpeed"}, 
	{L.Ap, "Ap"}, 
	{L.Ap2, "Ap"}, 
	{L.Ap3, "Ap"}, 
	{L.Rap, "Rap"}, 
	{L.Rap2, "Rap"}, 
	{L.FeralAp, "FeralAp"}, 
	{L.FeralApMoonkin, "FeralAp"}, 
	{L.FeralApWrath}, 
	{L.Mp5, "Mp5"}, 
	{L.Mp52, "Mp5"}, 
	{L.Mp53, "Mp5"}, 
	{L.Mp54, "Mp5"}, 
	{L.Mp55, "Mp5"}, 
	{L.Hp5, "Hp5"}, 
	{L.Hp52, "Hp5"}, 
	{L.Hp53, "Hp5"}, 
	{L.Hp54, "Hp5"}, 
	{L.Hp55, "Hp5"}, 
	{L.EnchantmentHealth, "Stamina", 1/12.5, PawnSingleStatMultiplier}, 
	{L.EnchantmentHealth2, "Stamina", 1/12.5, PawnSingleStatMultiplier}, 
	{L.Armor, "Armor"}, 
	{L.Armor2, "Armor"}, 
	{L.Armor3, "Armor"}, 
	{L.EnchantmentArmorKit, "Armor"}, 
	{L.FireResist, "FireResist"}, 
	{L.NatureResist, "NatureResist"}, 
	{L.FrostResist, "FrostResist"}, 
	{L.ShadowResist, "ShadowResist"}, 
	{L.ArcaneResist, "ArcaneResist"}, 
	{L.AllResist, "ArcaneResist", 1, PawnMultipleStatsExtract, "FireResist", 1, PawnMultipleStatsExtract, "FrostResist", 1, PawnMultipleStatsExtract, "NatureResist", 1, PawnMultipleStatsExtract, "ShadowResist", 1, PawnMultipleStatsExtract }, 
	{L.SpellDamage, "SpellDamage", 1, PawnMultipleStatsExtract, "Healing", 1, PawnMultipleStatsExtract}, 
	{L.SpellDamage2, "SpellDamage", 1, PawnMultipleStatsExtract, "Healing", 1, PawnMultipleStatsExtract}, 
	{L.SpellDamage3, "SpellDamage", 1, PawnMultipleStatsExtract, "Healing", 1, PawnMultipleStatsExtract}, 
	{L.SpellDamage4, "SpellDamage", 1, PawnMultipleStatsExtract, "Healing", 1, PawnMultipleStatsExtract}, 
	{L.SpellDamage5, "SpellDamage", 1, PawnMultipleStatsExtract, "Healing", 1, PawnMultipleStatsExtract}, 
	{L.SpellDamage6, "SpellDamage", 1, PawnMultipleStatsExtract, "Healing", 1, PawnMultipleStatsExtract}, 
	{L.SpellDamageNoHealing, "SpellDamage"}, 
	{L.SpellDamageAndHealing, "Healing", 1, PawnMultipleStatsExtract, "SpellDamage", 2, PawnMultipleStatsExtract}, 
	{L.SpellDamageAndHealing2, "Healing", 1, PawnMultipleStatsExtract, "SpellDamage", 2, PawnMultipleStatsExtract}, 
	{L.SpellDamageAndHealingEnchant, "Healing", 1, PawnMultipleStatsExtract, "SpellDamage", 2, PawnMultipleStatsExtract}, 
	{L.SpellDamageAndHealingShort, "Healing", 1, PawnMultipleStatsExtract, "SpellDamage", 2, PawnMultipleStatsExtract}, 
	{L.SpellDamageAndHealingShort2, "Healing", 1, PawnMultipleStatsExtract, "SpellDamage", 2, PawnMultipleStatsExtract}, 
	{L.FireSpellDamage, "FireSpellDamage"}, 
	{L.FireSpellDamage2, "FireSpellDamage"}, 
	{L.FireSpellDamage3, "FireSpellDamage"}, 
	{L.ShadowSpellDamage, "ShadowSpellDamage"}, 
	{L.ShadowSpellDamage2, "ShadowSpellDamage"}, 
	{L.ShadowSpellDamage3, "ShadowSpellDamage"}, 
	{L.ShadowSpellDamage4, "ShadowSpellDamage"}, 
	{L.NatureSpellDamage, "NatureSpellDamage"}, 
	{L.NatureSpellDamage2, "NatureSpellDamage"}, 
	{L.NatureSpellDamage3, "NatureSpellDamage"}, 
	{L.ArcaneSpellDamage, "ArcaneSpellDamage"}, 
	{L.ArcaneSpellDamage2, "ArcaneSpellDamage"}, 
	{L.ArcaneSpellDamage3, "ArcaneSpellDamage"}, 
	{L.FrostSpellDamage, "FrostSpellDamage"}, 
	{L.FrostSpellDamage2, "FrostSpellDamage"}, 
	{L.FrostSpellDamage3, "FrostSpellDamage"}, 
	{L.HolySpellDamage, "HolySpellDamage"},
	{L.HolySpellDamage2, "HolySpellDamage"}, 
	{L.HolySpellDamage3, "HolySpellDamage"}, 
	{L.Healing, "Healing"}, 
	{L.Healing2, "Healing"}, 
	{L.Healing3, "Healing"}, 
	{L.Healing4, "Healing"}, 
	{L.SpellPower, "SpellPower"}, 
	{L.SpellPower2, "SpellPower"}, 
	{L.SpellPower3, "SpellPower"}, 
	{PawnGameConstant(EMPTY_SOCKET_RED), "RedSocket", 1, PawnMultipleStatsFixed},
	{PawnGameConstant(EMPTY_SOCKET_YELLOW), "YellowSocket", 1, PawnMultipleStatsFixed},
	{PawnGameConstant(EMPTY_SOCKET_BLUE), "BlueSocket", 1, PawnMultipleStatsFixed},
	{PawnGameConstant(EMPTY_SOCKET_META), "MetaSocket", 1, PawnMultipleStatsFixed},
	{PawnGameConstant(EMPTY_SOCKET_COGWHEEL), "CogwheelSocket", 1, PawnMultipleStatsFixed},
	{PawnGameConstant(EMPTY_SOCKET_HYDRAULIC), "ShaTouchedSocket", 1, PawnMultipleStatsFixed}, 
	{PawnGameConstant(EMPTY_SOCKET_PRISMATIC), "PrismaticSocket", 1, PawnMultipleStatsFixed},
	{PawnGameConstant(EMPTY_SOCKET_DOMINATION)}, 

	
	{L.Bow, "IsBow", 1, PawnMultipleStatsFixed, "IsRanged", 1, PawnMultipleStatsFixed},
	{L.Crossbow, "IsCrossbow", 1, PawnMultipleStatsFixed, "IsRanged", 1, PawnMultipleStatsFixed},
	{L.Gun, "IsGun", 1, PawnMultipleStatsFixed, "IsRanged", 1, PawnMultipleStatsFixed},
	{L.Wand, "IsWand", 1, PawnMultipleStatsFixed, "IsRanged", 1, PawnMultipleStatsFixed},
	{L.Thrown, "IsThrown", 1, PawnMultipleStatsFixed, "IsRanged", 1, PawnMultipleStatsFixed},

	
	
	
	{'^"'}, 
	{PawnGameConstantIgnoredPlaceholder(ITEM_MIN_LEVEL)}, 
	{PawnGameConstantIgnoredPlaceholder(ITEM_REQ_SKILL)}, 
	{PROFESSIONS_CRAFTING_QUALITY and PawnGameConstantIgnoredPlaceholder(PROFESSIONS_CRAFTING_QUALITY) or "^UNUSED$"}, 
	{L.Requires2}, 
}




PawnRightHandRegexes =
{
	{L.Speed, "Speed"},
	{L.Speed2, "Speed"}, 
	{L.Axe, "IsAxe", 1, PawnMultipleStatsFixed},
	{L.Bow, "IsBow", 1, PawnMultipleStatsFixed},
	{L.Crossbow, "IsCrossbow", 1, PawnMultipleStatsFixed},
	{L.Dagger, "IsDagger", 1, PawnMultipleStatsFixed},
	{L.FistWeapon, "IsFist", 1, PawnMultipleStatsFixed},
	{L.Gun, "IsGun", 1, PawnMultipleStatsFixed},
	{L.Mace, "IsMace", 1, PawnMultipleStatsFixed},
	{L.Polearm, "IsPolearm", 1, PawnMultipleStatsFixed},
	{PawnGameConstant(INVTYPE_RELIC), "IsRelic", 1, PawnMultipleStatsFixed},
	{L.Staff, "IsStaff", 1, PawnMultipleStatsFixed},
	{L.Sword, "IsSword", 1, PawnMultipleStatsFixed},
	{L.Warglaives, "IsWarglaive", 1, PawnMultipleStatsFixed},
	{L.Wand, "IsWand", 1, PawnMultipleStatsFixed},
	{L.Cloth, "IsCloth", 1, PawnMultipleStatsFixed},
	{L.Leather, "IsLeather", 1, PawnMultipleStatsFixed},
	{L.Mail, "IsMail", 1, PawnMultipleStatsFixed},
	{L.Plate, "IsPlate", 1, PawnMultipleStatsFixed},
	{L.Shield, "IsShield", 1, PawnMultipleStatsFixed},
}



local FilteredRegexes = {}
local _, Regex, LastRegex
local KeptCount, RemovedCount = 0, 0
for _, Regex in pairs(PawnRegexes) do
	if Regex[1] == "" or Regex[1] == "^UNUSED$" then
		RemovedCount = RemovedCount + 1
	elseif Regex[1] == nil then
		PawnCore.Fail("Localization error in regex table for " .. tostring(Regex[2]) .. " AFTER \"" .. PawnCore.Color.Blue .. PawnEscapeString(tostring(LastRegex)) .. "|r\".")
	else
		tinsert(FilteredRegexes, Regex)
		KeptCount = KeptCount + 1
		LastRegex = Regex[1]
	end
end
PawnRegexes = FilteredRegexes

