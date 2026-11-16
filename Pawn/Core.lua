
PawnQuestionTexture = "|TInterface\\AddOns\\Pawn\\Textures\\Question:0|t"
PawnDiamondTexture = "|TInterface\\AddOns\\Pawn\\Textures\\Diamond:0|t"
PawnUpgradeTexture = "|TInterface\\AddOns\\Pawn\\Textures\\UpgradeArrow:0|t"
PawnNewFeatureTexture = "|TInterface\\OptionsFrame\\UI-OptionsFrame-NewFeatureIcon:0:0:0:-1|t"
PawnSingleStatMultiplier = "_SingleMultiplier"
PawnMultipleStatsFixed = "_MultipleFixed"
PawnMultipleStatsExtract = "_MultipleExtract"

local IsMainline = VgerCore.IsMidnightOrLater

if VgerCore.IsLegionOrLater then

	PawnBestArmorMinimumLevel = 0
else

	PawnBestArmorMinimumLevel = 40
end

if VgerCore.IsShadowlandsOrLater then

	PawnArmorSpecializationLevel = 27
elseif VgerCore.IsCataclysm or VgerCore.IsMists or VgerCore.IsDraenorOrLater then
	PawnArmorSpecializationLevel = 50
else
	PawnArmorSpecializationLevel = nil
end

PawnLocalizedLanguages = { "deDE", "enUS", "enGB", "esES", "esMX", "frFR", "itIT", "koKR", "ptBR", "ruRU", "zhCN", "zhTW" }

function PawnGameConstant(Text)
	return "^" .. PawnGameConstantUnwrapped(Text) .. "$"
end

function PawnGameConstantUnwrapped(Text)

	if Text == nil and not IsMainline then return "^UNUSED$" end
	return (gsub((gsub((gsub(Text, "%%", "%%%%")), "%-", "%%-")), "\194\160", " "))
end

function PawnGameConstantIgnoredPlaceholder(Text)

	if strsub(Text, strlen(Text) - 1) == "%s" then
		return "^" .. PawnGameConstantUnwrapped(strsub(Text, 1, strlen(Text) - 2))
	end

	return PawnGameConstant(gsub(Text, "%%s", ".+", 1))
end

function PawnGameConstantIgnoredNumberPlaceholder(Text)
	return (gsub(PawnGameConstant(Text), "%%%%d", "%%d+"))
end

function PawnEscapeString(String)
	return (gsub((gsub((gsub(String, "\r", "\\r")), "\n", "\\n")), "|", "||"))
end
