local _, GF = ...

local Migration = {}
GF.LegacySettingsMigration = Migration

local RENAMED_ROOT_KEYS = {
	inviteCapEnabled = "autoInviteMemberLimitEnabled",
	inviteCap = "autoInviteMemberLimit",
	persistApplyNote = "rememberApplicationNote",
	cancelOldestApply = "replaceOldestApplication",
	moduleBlocklist = "blacklistEnabled",
	blockTipsEnabled = "showBlacklistChatNotice",
}

local REMOVED_ROOT_KEYS = {
	"listMemberStyle",
	"showSpecIcons",
	"showClassColorBar",
	"showRoleBadge",
	"showLeaderCrown",
	"bodyBgStyle",
	"bodyBgTexAlpha",
	"bodyBgCustomEnabled",
	"bodyBgR",
	"bodyBgG",
	"bodyBgB",
	"bodyBgA",
	"bodyBgHex",
	"fontSize",
	"delistedAction",
	"defaultRequiredItemLevelOffset",
	"moduleListFilter",
	"titleContagionEnabled",
	"debugModeEnabled",
	"debugForceLocale",
}

function Migration:UpgradeRootKeys(database)
	if type(database) ~= "table" then
		return false
	end

	local changed = false
	for legacyKey, currentKey in pairs(RENAMED_ROOT_KEYS) do
		local legacyValue = database[legacyKey]
		if legacyValue ~= nil and database[currentKey] == nil then
			database[currentKey] = legacyValue
			changed = true
		end
		if legacyValue ~= nil then
			database[legacyKey] = nil
			changed = true
		end
	end

	for index = 1, #REMOVED_ROOT_KEYS do
		local key = REMOVED_ROOT_KEYS[index]
		if database[key] ~= nil then
			database[key] = nil
			changed = true
		end
	end
	return changed
end

function Migration:UpgradeCharacterItemLevel(database, resolveSettings, normalizeValue)
	if type(database) ~= "table"
		or database.defaultRequiredItemLevel == nil
		or type(resolveSettings) ~= "function"
	then
		return false
	end

	local settings = resolveSettings(database, true)
	if type(settings) ~= "table" then
		-- Character identity can be unavailable during early login. Keep the
		-- legacy value until the first getter or setter can resolve an owner.
		return false
	end

	if settings.defaultRequiredItemLevel == nil then
		local value = database.defaultRequiredItemLevel
		if type(normalizeValue) == "function" then
			value = normalizeValue(value)
		end
		settings.defaultRequiredItemLevel = value
	end
	database.defaultRequiredItemLevel = nil
	return true
end

local ACTIVITY_FIELDS = {
	dungeon = { "filterDungeonNone", "filterDungeonActivityKeys", "filterDungeonActivities" },
	raid = { "filterRaidNone", "filterRaidActivityKeys", "filterRaidActivities" },
	mythic_plus = { "selectedDungeonKeys", "selectedDungeonSeasonID" },
}

function Migration:UpgradeCharacterActivityFilters(database, characterKey)
	if type(database) ~= "table" or type(characterKey) ~= "string"
		or (type(issecretvalue) == "function" and issecretvalue(characterKey))
		or characterKey == ""
	then
		-- Do not consume the account selection until a stable owner is known.
		return false
	end
	local changed = false
	for kind, fields in pairs(ACTIVITY_FIELDS) do
		local source = kind == "mythic_plus"
			and type(database.filterClientByCategory) == "table"
			and database.filterClientByCategory.mythic_plus or nil
		if kind ~= "mythic_plus" then source = database end
		if type(source) == "table" then
			local hasLegacy = false
			for _, field in ipairs(fields) do
				if source[field] ~= nil then hasLegacy = true end
			end
			if hasLegacy then
				if type(database.filterActivitiesByCharacter) ~= "table" then
					database.filterActivitiesByCharacter = {}
				end
				local root = database.filterActivitiesByCharacter
				if type(root[characterKey]) ~= "table" then root[characterKey] = {} end
				local character = root[characterKey]
				-- An existing empty bucket is an explicit all-selection too.
				local migrate = type(character[kind]) ~= "table"
				if migrate then character[kind] = {} end
				for _, field in ipairs(fields) do
					if migrate then character[kind][field] = source[field] end
					source[field] = nil
				end
				changed = true
			end
		end
	end
	return changed
end
