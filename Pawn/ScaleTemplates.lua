









function PawnFindScaleTemplate(ClassID, SpecID)
	local _, Template

	if PawnCore.IsClassic or PawnCore.IsForever or PawnCore.IsBurningCrusade or PawnCore.IsWrath or PawnCore.IsCataclysm or PawnCore.IsMists then
		for _, Template in pairs(PawnScaleTemplatesClassic) do
			if Template.ClassID == ClassID then return Template end
		end
	else
		for _, Template in pairs(PawnScaleTemplates) do
			if Template.ClassID == ClassID and Template.SpecID == SpecID then return Template end
		end
	end

	PawnCore.Fail("Failed to find a scale template for class " .. tostring(ClassID) .. " and spec " .. tostring(SpecID))
end


function PawnGetStatValuesForTemplate(Template, NoStats)
	local ScaleValues, StatName

	if NoStats then
		ScaleValues = {}
	else
		if PawnCore.IsClassic or PawnCore.IsForever or PawnCore.IsBurningCrusade or PawnCore.IsWrath or PawnCore.IsCataclysm or PawnCore.IsMists then
			ScaleValues =
			{
				["Stamina"] = 0.01,
				["Armor"] = 0.1,

				
				["HitRating"] = 1,
				["SpellHitRating"] = 1,
				["CritRating"] = 1,
				["SpellCritRating"] = 1,
				["HasteRating"] = 1,
				["SpellHasteRating"] = 1,
				["MasteryRating"] = 1,
				["ExpertiseRating"] = 1,
				["SpellPenetration"] = 1,
				
				
				
				
				
				
				
				
				
				
				
				["Ap"] = 0.5,
				["Rap"] = 0.4,
				["FeralAp"] = 0.5,

				["SpellDamage"] = 0.855,
				["Healing"] = 0.455,

				["DefenseRating"] = 1,
				["DodgeRating"] = 1,
				["ParryRating"] = 1,
				["BlockRating"] = 1,
				["BlockValue"] = 0.65,
				["ResilienceRating"] = 1,

				["MetaSocketEffect"] = 36,

				["Mp5"] = 2.5,
				["Hp5"] = 2.5,
				["FireResist"] = 1,
				["ShadowResist"] = 1,
				["NatureResist"] = 1,
				["ArcaneResist"] = 1,
				["FrostResist"] = 1,
				["FireSpellDamage"] = 0.7,
				["ShadowSpellDamage"] = 0.7,
				["NatureSpellDamage"] = 0.7,
				["ArcaneSpellDamage"] = 0.7,
				["FrostSpellDamage"] = 0.7,
				["HolySpellDamage"] = 0.7,

				["Dps"] = 3.4,
			}

			local UsesPhysicalAttacks, UsesSpells
			for _, StatName in pairs(Template.PrimaryStats) do
				ScaleValues[StatName] = 1

				if StatName == "Strength" or StatName == "Agility" then UsesPhysicalAttacks = true end
				if StatName == "Intellect" then UsesSpells = true end
			end

			
			if not UsesPhysicalAttacks then
				ScaleValues.Ap = nil
				ScaleValues.Rap = nil
				ScaleValues.FeralAp = nil
				ScaleValues.DefenseRating = nil
				ScaleValues.DodgeRating = nil
				ScaleValues.ParryRating = nil
				ScaleValues.Dps = nil
				ScaleValues.AxeRating = nil
				ScaleValues["2HAxeRating"] = nil
				ScaleValues.DaggerRating = nil
				ScaleValues.SwordRating = nil
				ScaleValues["2HSwordRating"] = nil
				ScaleValues.MaceRating = nil
				ScaleValues["2HMaceRating"] = nil
				ScaleValues.UnarmedRating = nil
				ScaleValues.GunRating = nil
				ScaleValues.BowRating = nil
				ScaleValues.CrossbowRating = nil
			end

			
			if not UsesSpells then
				ScaleValues.SpellCritRating = nil
				ScaleValues.SpellHitRating = nil
				ScaleValues.SpellHasteRating = nil
				ScaleValues.SpellDamage = nil
				ScaleValues.Healing = nil
				ScaleValues.Mp5 = nil
				ScaleValues.FireSpellDamage = nil
				ScaleValues.ShadowSpellDamage = nil
				ScaleValues.NatureSpellDamage = nil
				ScaleValues.ArcaneSpellDamage = nil
				ScaleValues.FrostSpellDamage = nil
				ScaleValues.HolySpellDamage = nil
			end

			
			if Template.ClassID ~= 11 then
				ScaleValues.FeralAp = nil
			end

			
			if PawnCore.IsWrath or PawnCore.IsCataclysm or PawnCore.IsMists then
				ScaleValues.SpellCritRating = nil
				ScaleValues.SpellHitRating = nil
				ScaleValues.SpellHasteRating = nil
				ScaleValues.SpellPower = ScaleValues.SpellDamage
				ScaleValues.SpellDamage = nil
				ScaleValues.Healing = nil
			end

			
			if PawnCore.IsCataclysm or PawnCore.IsMists then
				ScaleValues.DefenseRating = nil
				ScaleValues.BlockValue = nil
				ScaleValues.HolySpellDamage = nil
				ScaleValues.Rap = nil
			end
		else
			ScaleValues =
			{
				["Stamina"] = 0.01,

				["CritRating"] = 0.5,
				["HasteRating"] = 0.5,
				["MasteryRating"] = 0.5,
				["Versatility"] = 0.5,

				["MovementSpeed"] = 0.01,
				["Avoidance"] = 0.01,
				["Leech"] = 0.01,
				["Indestructible"] = 0.01,
			}

			ScaleValues[Template.PrimaryStat] = 1

			if Template.Role == "TANK" then
				ScaleValues.Stamina = 1
				ScaleValues.Armor = 1
			end	
		end
	end

	for _, StatName in pairs(PawnNeverUsableStats[Template.ClassID]) do
		ScaleValues[StatName] = PawnIgnoreStatValue
	end
	if Template.UnusableStats then
		for _, StatName in pairs(Template.UnusableStats) do
			ScaleValues[StatName] = PawnIgnoreStatValue

			if (PawnCore.IsClassic or PawnCore.IsForever or PawnCore.IsBurningCrusade or PawnCore.IsWrath or PawnCore.IsCataclysm or PawnCore.IsMists) and StatName == "IsShield" then
				ScaleValues.BlockRating = nil
				ScaleValues.BlockValue = nil
			end
		end
	end

	return ScaleValues
end



PawnScaleTemplates =
{

{
	["ClassID"] = 6, 
	["SpecID"] = 1, 
	["Role"] = "TANK",
	["PrimaryStat"] = "Strength",
	["HideUpgrades"] = 1, 
	["UnusableStats"] = { "IsFrill" }
},

{
	["ClassID"] = 6, 
	["SpecID"] = 2, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Strength",
	["UnusableStats"] = { "IsFrill" }
},

{
	["ClassID"] = 6, 
	["SpecID"] = 3, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Strength",
	["HideUpgrades"] = 1, 
	["UnusableStats"] = { "IsFrill" }
},

{
	["ClassID"] = 12, 
	["SpecID"] = 1, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Agility",
	["HideUpgrades"] = 2, 
	["UnusableStats"] = { "IsFrill" }
},

{
	["ClassID"] = 12, 
	["SpecID"] = 2, 
	["Role"] = "TANK",
	["PrimaryStat"] = "Agility",
	["HideUpgrades"] = 2, 
	["UnusableStats"] = { "IsFrill" }
},

{
	["ClassID"] = 12, 
	["SpecID"] = 3, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Intellect",
	["HideUpgrades"] = 2, 
	["UnusableStats"] = { "IsFrill" }
},

{
	["ClassID"] = 11, 
	["SpecID"] = 1, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Intellect",
	["UnusableStats"] = {}
},

{
	["ClassID"] = 11, 
	["SpecID"] = 2, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Agility",
	["HideUpgrades"] = 1, 
	["UnusableStats"] = { "IsFrill" }
},

{
	["ClassID"] = 11, 
	["SpecID"] = 3, 
	["Role"] = "TANK",
	["PrimaryStat"] = "Agility",
	["HideUpgrades"] = 1, 
	["UnusableStats"] = { "IsFrill" }
},

{
	["ClassID"] = 11, 
	["SpecID"] = 4, 
	["Role"] = "HEALER",
	["PrimaryStat"] = "Intellect",
	["UnusableStats"] = {}
},

{
	["ClassID"] = 13, 
	["SpecID"] = 3, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Intellect",
	["UnusableStats"] = {}
},

{
	["ClassID"] = 13, 
	["SpecID"] = 1, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Intellect",
	["UnusableStats"] = {}
},

{
	["ClassID"] = 13, 
	["SpecID"] = 2, 
	["Role"] = "HEALER",
	["PrimaryStat"] = "Intellect",
	["UnusableStats"] = {}
},

{
	["ClassID"] = 3, 
	["SpecID"] = 1, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Agility",
	["HideUpgrades"] = 1, 
	["UnusableStats"] = { "IsDagger", "IsPolearm", "IsStaff", "IsFist", "IsSword", "Is2HSword", "IsAxe", "Is2HAxe", "IsOffHand", "IsFrill" }
},

{
	["ClassID"] = 3, 
	["SpecID"] = 2, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Agility",
	["HideUpgrades"] = 1, 
	["UnusableStats"] = { "IsDagger", "IsPolearm", "IsStaff", "IsFist", "IsSword", "Is2HSword", "IsAxe", "Is2HAxe", "IsOffHand", "IsFrill" }
},

{
	["ClassID"] = 3, 
	["SpecID"] = 3, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Agility",
	["UnusableStats"] = { "IsFrill" }
},

{
	["ClassID"] = 8, 
	["SpecID"] = 1, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Intellect",
	["UnusableStats"] = {}
},

{
	["ClassID"] = 8, 
	["SpecID"] = 2, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Intellect",
	["UnusableStats"] = {}
},

{
	["ClassID"] = 8, 
	["SpecID"] = 3, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Intellect",
	["UnusableStats"] = {}
},

{
	["ClassID"] = 10, 
	["SpecID"] = 1, 
	["Role"] = "TANK",
	["PrimaryStat"] = "Agility",
	["UnusableStats"] = { "IsFrill" }
},

{
	["ClassID"] = 10, 
	["SpecID"] = 2, 
	["Role"] = "HEALER",
	["PrimaryStat"] = "Intellect",
	["UnusableStats"] = { "IsOffHand" }
},

{
	["ClassID"] = 10, 
	["SpecID"] = 3, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Agility",
	["HideUpgrades"] = 2, 
	["UnusableStats"] = { "IsFrill" }
},

{
	["ClassID"] = 2, 
	["SpecID"] = 1, 
	["Role"] = "HEALER",
	["PrimaryStat"] = "Intellect",
	["HideUpgrades"] = 2, 
	["UnusableStats"] = {}
},

{
	["ClassID"] = 2, 
	["SpecID"] = 2, 
	["Role"] = "TANK",
	["PrimaryStat"] = "Strength",
	["HideUpgrades"] = 2, 
	["UnusableStats"] = {}
},

{
	["ClassID"] = 2, 
	["SpecID"] = 3, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Strength",
	["HideUpgrades"] = 1, 
	["UnusableStats"] = {}
},

{
	["ClassID"] = 5, 
	["SpecID"] = 1, 
	["Role"] = "HEALER",
	["PrimaryStat"] = "Intellect",
	["UnusableStats"] = {}
},

{
	["ClassID"] = 5, 
	["SpecID"] = 2, 
	["Role"] = "HEALER",
	["PrimaryStat"] = "Intellect",
	["UnusableStats"] = {}
},

{
	["ClassID"] = 5, 
	["SpecID"] = 3, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Intellect",
	["UnusableStats"] = {}
},

{
	["ClassID"] = 4, 
	["SpecID"] = 1, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Agility",
	["HideUpgrades"] = 2, 
	["UnusableStats"] = { "IsFist", "IsAxe", "IsMace", "IsSword", "IsBow", "IsCrossbow", "IsGun", "IsFrill" }
},

{
	["ClassID"] = 4, 
	["SpecID"] = 2, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Agility",
	["HideUpgrades"] = 2, 
	["UnusableStats"] = { "IsBow", "IsCrossbow", "IsGun", "IsFrill" }
},

{
	["ClassID"] = 4, 
	["SpecID"] = 3, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Agility",
	["HideUpgrades"] = 2, 
	["UnusableStats"] = { "IsFist", "IsAxe", "IsMace", "IsSword", "IsBow", "IsCrossbow", "IsGun", "IsFrill" }
},

{
	["ClassID"] = 7, 
	["SpecID"] = 1, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Intellect",
	["UnusableStats"] = { "IsOffHand" }
},

{
	["ClassID"] = 7, 
	["SpecID"] = 2, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Agility",
	["HideUpgrades"] = 2, 
	["UnusableStats"] = { "IsDagger", "IsShield", "IsFrill" }
},

{
	["ClassID"] = 7, 
	["SpecID"] = 3, 
	["Role"] = "HEALER",
	["PrimaryStat"] = "Intellect",
	["UnusableStats"] = { "IsOffHand" }
},

{
	["ClassID"] = 9, 
	["SpecID"] = 1, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Intellect",
	["UnusableStats"] = {}
},

{
	["ClassID"] = 9, 
	["SpecID"] = 2, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Intellect",
	["UnusableStats"] = {}
},

{
	["ClassID"] = 9, 
	["SpecID"] = 3, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Intellect",
	["UnusableStats"] = {}
},

{
	["ClassID"] = 1, 
	["SpecID"] = 1, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Strength",
	["HideUpgrades"] = 1, 
	["UnusableStats"] = { "IsFrill", "IsBow", "IsCrossbow", "IsGun", "IsOffHand" }
},

{
	["ClassID"] = 1, 
	["SpecID"] = 2, 
	["Role"] = "DAMAGER",
	["PrimaryStat"] = "Strength",
	["UnusableStats"] = { "IsFrill", "IsBow", "IsCrossbow", "IsGun" }
},

{
	["ClassID"] = 1, 
	["SpecID"] = 3, 
	["Role"] = "TANK",
	["PrimaryStat"] = "Strength",
	["HideUpgrades"] = 2, 
	["UnusableStats"] = { "IsFrill", "IsBow", "IsCrossbow", "IsGun", "IsOffHand" }
},

}

PawnScaleTemplatesClassic =
{

{
	["ClassID"] = 6, 
	["PrimaryStats"] = { "Strength", "Agility", "Stamina" }
},

{
	["ClassID"] = 11, 
	["PrimaryStats"] = { "Strength", "Agility", "Stamina", "Intellect", "Spirit" }
},

{
	["ClassID"] = 3, 
	["PrimaryStats"] = { "Strength", "Agility", "Intellect" }
},

{
	["ClassID"] = 8, 
	["PrimaryStats"] = { "Strength", "Agility", "Intellect", "Spirit" }
},

{
	["ClassID"] = 10, 
	["PrimaryStats"] = { "Agility", "Intellect", "Spirit" }
},

{
	["ClassID"] = 2, 
	["PrimaryStats"] = { "Strength", "Agility", "Stamina", "Intellect" }
},

{
	["ClassID"] = 5, 
	["PrimaryStats"] = { "Intellect", "Spirit" }
},

{
	["ClassID"] = 4, 
	["PrimaryStats"] = { "Strength", "Agility" }
},

{
	["ClassID"] = 7, 
	["PrimaryStats"] = { "Strength", "Agility", "Intellect" }
},

{
	["ClassID"] = 9, 
	["PrimaryStats"] = { "Stamina", "Intellect", "Spirit" }
},

{
	["ClassID"] = 1, 
	["PrimaryStats"] = { "Strength", "Agility", "Stamina" }
},

}


PawnNewbieSpec =
{
	[1] = 
	1, 

	[2] = 
	3, 

	[3] = 
	2, 

	[4] = 
	1, 

	[5] = 
	3, 

	[6] = 
	2, 

	[7] = 
	1, 

	[8] = 
	1, 

	[9] = 
	2, 

	[10] = 
	3, 

	[11] = 
	1, 

	[12] = 
	2, 

	[13] = 
	1, 
}


PawnNeverUsableStats =
{
	[1] = 
	{ "IsWand", "IsWarglaive", "IsRelic" },

	[2] = 
	{ "IsDagger", "IsFist", "IsStaff", "IsWand", "IsBow", "IsCrossbow", "IsGun", "IsWarglaive", "IsOffHand", "IsThrown" },

	[3] = 
	{ "IsWand", "IsMace", "Is2HMace", "IsWarglaive", "IsPlate", "IsShield", "IsRelic" },

	[4] = 
	{ "IsPolearm", "IsStaff", "Is2HAxe", "Is2HMace", "Is2HSword", "IsWand", "IsWarglaive", "IsMail", "IsPlate", "IsShield", "IsRelic" },

	[5] = 
	{ "IsAxe", "Is2HAxe", "IsFist", "IsPolearm", "IsSword", "Is2HSword", "Is2HMace", "IsWarglaive", "IsBow", "IsCrossbow", "IsGun", "IsOffHand", "IsLeather", "IsMail", "IsPlate", "IsShield", "IsThrown", "IsRelic" },

	[6] = 
	{ "IsDagger", "IsFist", "IsWand", "IsBow", "IsCrossbow", "IsGun", "IsStaff", "IsWarglaive", "IsShield", "IsThrown", "IsRelic" },

	[7] = 
	{ "IsPolearm", "IsSword", "Is2HSword", "IsWand", "IsBow", "IsCrossbow", "IsGun", "IsWarglaive", "IsPlate", "IsThrown" },

	[8] = 
	{ "IsAxe", "Is2HAxe", "IsFist", "IsPolearm", "Is2HSword", "IsMace", "Is2HMace", "IsWarglaive", "IsBow", "IsCrossbow", "IsGun", "IsOffHand", "IsLeather", "IsMail", "IsPlate", "IsShield", "IsThrown", "IsRelic" },

	[9] = 
	{ "IsAxe", "Is2HAxe", "IsFist", "IsPolearm", "Is2HSword", "IsMace", "Is2HMace", "IsWarglaive", "IsBow", "IsCrossbow", "IsGun", "IsOffHand", "IsLeather", "IsMail", "IsPlate", "IsShield", "IsThrown", "IsRelic" },

	[10] = 
	{ "IsDagger", "Is2HAxe", "Is2HMace", "Is2HSword", "IsWand", "IsBow", "IsCrossbow", "IsGun", "IsWarglaive", "IsMail", "IsPlate", "IsShield", "IsOffHand", "IsThrown", "IsRelic" },

	[11] = 
	{ "IsWand", "IsBow", "IsCrossbow", "IsGun", "IsAxe", "Is2HAxe", "IsSword", "Is2HSword", "IsWarglaive", "IsOffHand", "IsMail", "IsPlate", "IsShield", "IsThrown" },
	

	[12] = 
	{ "IsMace", "IsWand", "IsBow", "IsCrossbow", "IsGun", "Is2HAxe", "Is2HMace", "Is2HSword", "IsPolearm", "IsStaff", "IsMail", "IsPlate", "IsShield", "IsThrown", "IsRelic" },

	[13] = 
	{  "IsWand", "IsBow", "IsCrossbow", "IsGun", "IsPolearm", "IsWarglaive", "IsOffHand", "IsPlate", "IsShield", "IsThrown", "IsRelic" },
}

if PawnCore.IsClassic or PawnCore.IsForever then
	
	tinsert(PawnNeverUsableStats[7], "IsOffHand")
end

if PawnCore.IsClassic or PawnCore.IsBurningCrusade then
	
	tinsert(PawnNeverUsableStats[4], "IsAxe")
end

if PawnCore.IsShadowlands or PawnCore.IsDragonflight or PawnCore.IsWarWithin then
	
	tinsert(PawnNeverUsableStats[12], "IsDagger")
end
