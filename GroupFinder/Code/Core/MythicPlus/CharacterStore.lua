local _, GF = ...

GF.MythicPlusCharacterStore = GF.MythicPlusCharacterStore or {}
local Store = GF.MythicPlusCharacterStore
local Util = GF.MythicPlusServiceUtil

local VOLATILE_CHARACTER_FIELDS = {
	reason = true,
	updatedAt = true,
}
local WEEKLY_FRESHNESS_FIELDS = {
	lastKeyCheckedAt = true,
	lastKeySeenAt = true,
}
local CHARACTER_GROUP_CARPOOL = "carpool"
local CHARACTER_GROUP_OTHER = "other"

local function getDB()
	local db = GF.GetDB()
	db.mythicPlus = type(db.mythicPlus) == "table" and db.mythicPlus or {}
	db.mythicPlus.characters = type(db.mythicPlus.characters) == "table" and db.mythicPlus.characters or {}
	return db.mythicPlus
end

local function currentCharacterKey()
	return Util.GetUnitFullName("player")
end

local function getCharacterOrder()
	local db = getDB()
	db.characterOrder = type(db.characterOrder) == "table"
		and db.characterOrder or {}
	db.characterOrder[CHARACTER_GROUP_CARPOOL] =
		type(db.characterOrder[CHARACTER_GROUP_CARPOOL]) == "table"
			and db.characterOrder[CHARACTER_GROUP_CARPOOL] or {}
	db.characterOrder[CHARACTER_GROUP_OTHER] =
		type(db.characterOrder[CHARACTER_GROUP_OTHER]) == "table"
			and db.characterOrder[CHARACTER_GROUP_OTHER] or {}
	return db.characterOrder
end

local function getManagedGroup(character)
	return character and character.carpoolEnabled == true
		and CHARACTER_GROUP_CARPOOL or CHARACTER_GROUP_OTHER
end

local function characterSortName(character)
	return character and (
		character.name or character.fullName or character.key
	) or ""
end

local function buildOrderIndex(order)
	local index = {}
	for position, characterKey in ipairs(order or {}) do
		if type(characterKey) == "string" and characterKey ~= "" then
			index[characterKey] = position
		end
	end
	return index
end

local function sortManagedCharacters(entries, order)
	local orderIndex = buildOrderIndex(order)
	table.sort(entries, function(left, right)
		local leftOrder = orderIndex[left.key]
		local rightOrder = orderIndex[right.key]
		if leftOrder ~= rightOrder then
			if leftOrder == nil then
				return false
			end
			if rightOrder == nil then
				return true
			end
			return leftOrder < rightOrder
		end
		local leftName = characterSortName(left)
		local rightName = characterSortName(right)
		if leftName ~= rightName then
			return leftName < rightName
		end
		return tostring(left.key or "") < tostring(right.key or "")
	end)
end

local function appendPreservedOrder(target, source, seen, excluded)
	for _, characterKey in ipairs(source or {}) do
		if type(characterKey) == "string"
			and characterKey ~= ""
			and not seen[characterKey]
			and not (excluded and excluded[characterKey])
		then
			seen[characterKey] = true
			target[#target + 1] = characterKey
		end
	end
end

local function ordersEqual(left, right)
	if #left ~= #right then
		return false
	end
	for index = 1, #left do
		if left[index] ~= right[index] then
			return false
		end
	end
	return true
end

local function semanticValuesEqual(left, right, field)
	if VOLATILE_CHARACTER_FIELDS[field] then
		return true
	end
	if WEEKLY_FRESHNESS_FIELDS[field] then
		local resetAt = Util.GetLastWeeklyResetTimestamp
			and tonumber(Util.GetLastWeeklyResetTimestamp()) or 0
		if resetAt <= 0 then
			return true
		end
		return (tonumber(left) or 0) >= resetAt
			and (tonumber(right) or 0) >= resetAt
			or (tonumber(left) or 0) < resetAt
				and (tonumber(right) or 0) < resetAt
	end
	if type(left) ~= type(right) then
		return false
	end
	if type(left) ~= "table" then
		return left == right
	end
	for key, value in pairs(left) do
		if not semanticValuesEqual(value, right[key], key) then
			return false
		end
	end
	for key, value in pairs(right) do
		if left[key] == nil
			and not semanticValuesEqual(nil, value, key)
		then
			return false
		end
	end
	return true
end

local function getMaxCharacterLevel()
	if GetMaxPlayerLevel then
		local ok, maxLevel = pcall(GetMaxPlayerLevel)
		maxLevel = tonumber(maxLevel)
		if ok and maxLevel and maxLevel > 0 then
			return maxLevel
		end
	end
	local maxLevel = tonumber(_G.MAX_PLAYER_LEVEL)
	if maxLevel and maxLevel > 0 then
		return maxLevel
	end
	if type(_G.MAX_PLAYER_LEVEL_TABLE) == "table" then
		maxLevel = 0
		for _, level in pairs(_G.MAX_PLAYER_LEVEL_TABLE) do
			level = tonumber(level)
			if level and level > maxLevel then
				maxLevel = level
			end
		end
		if maxLevel > 0 then
			return maxLevel
		end
	end
	return nil
end

local function hasKeystoneData(character)
	return character and (
		(tonumber(character.keyLevel) or 0) > 0
		or (type(character.keystoneLink) == "string" and character.keystoneLink ~= "")
		or character.hasKeystone == true
	)
end

local function getCurrentSeasonID()
	if not (GF.MythicPlusSeason and GF.MythicPlusSeason.GetSeasonID) then
		return nil
	end
	local ok, seasonID = pcall(
		GF.MythicPlusSeason.GetSeasonID,
		GF.MythicPlusSeason)
	seasonID = ok and tonumber(seasonID) or nil
	return seasonID and seasonID > 0 and seasonID or nil
end

local function hasCurrentSeasonRating(character)
	local currentSeasonID = getCurrentSeasonID()
	return currentSeasonID ~= nil
		and tonumber(character and character.ratingSeasonID) == currentSeasonID
		and tonumber(character and character.rating) ~= nil
end

local function isWarbandCharacterVisible(character)
	if type(character) ~= "table" then
		return false
	end
	local level = tonumber(character.level)
	local maxLevel = getMaxCharacterLevel()
	if level and maxLevel then
		return level >= maxLevel
	end
	return level == nil and (
		hasKeystoneData(character)
			or (
				hasCurrentSeasonRating(character)
					and (tonumber(character.rating) or 0) > 0
			)
	)
end

local function copyForView(character, key)
	Util.NormalizeSpecialization(character)
	local resetAt = Util.GetLastWeeklyResetTimestamp
		and Util.GetLastWeeklyResetTimestamp() or 0
	local hasKey = hasKeystoneData(character)
	local seenAt = tonumber(character.lastKeySeenAt) or 0
	local checkedAt = tonumber(character.lastKeyCheckedAt) or 0
	local explicitEmpty = character.keyState == "empty"
		and character.keystoneKnown == true
	local keyIsCurrent = resetAt <= 0
		or hasKey and seenAt >= resetAt
		or explicitEmpty and checkedAt >= resetAt
		or not hasKey and not explicitEmpty
	local hasStoredRating = character.rating ~= nil
		or type(character.bestRuns) == "table"
	local ratingIsCurrent = not hasStoredRating
		or hasCurrentSeasonRating(character)
	if keyIsCurrent and ratingIsCurrent then
		character.key = key
		return character
	end
	local copy = {}
	for field, value in pairs(character) do
		copy[field] = value
	end
	copy.key = key
	if not keyIsCurrent then
		copy.challengeModeID = nil
		copy.mapID = nil
		copy.keyLevel = nil
		copy.dungeonName = nil
		copy.keystoneLink = nil
		copy.keyUpgradeTrack = nil
		copy.activityID = nil
		copy.groupID = nil
		copy.hasKeystone = false
		copy.keyState = "unknown"
		copy.keystoneKnown = false
	end
	if not ratingIsCurrent then
		copy.rating = nil
		copy.ratingColor = nil
		copy.bestRuns = nil
	end
	return copy
end

local function getSpecInfo()
	local service = GF.SpecializationInfo
	if not (service and type(service.GetCurrentSnapshot) == "function") then
		return nil, nil, nil, nil
	end
	local ok, snapshot = pcall(service.GetCurrentSnapshot)
	if not ok or type(snapshot) ~= "table" then
		return nil, nil, nil, nil
	end
	return snapshot.specID, snapshot.specName,
		snapshot.specIcon, snapshot.specRole
end

local function getCurrentPlayerData()
	local key, name, realm = Util.GetUnitFullName("player")
	if not key then
		return nil, nil
	end
	local _, classFile, classID = UnitClass("player")
	local specID, specName, specIcon, role = getSpecInfo()
	local character = {
		key = key,
		name = name,
		realm = realm,
		fullName = key,
		guid = UnitGUID("player"),
		level = UnitLevel("player"),
		classFile = classFile,
		classID = classID,
		specID = specID,
		specName = specName,
		specIcon = specIcon,
		specRole = role,
	}
	Util.NormalizeSpecialization(character)
	return key, character
end

function Store:AddListener(callback)
	Util.AddListener(self, callback)
end

function Store:GetCurrentKey()
	return currentCharacterKey()
end

function Store:GetCurrent()
	local key = currentCharacterKey()
	local character = key and getDB().characters[key] or nil
	return character and copyForView(character, key) or nil
end

function Store:GetCharacters()
	local entries = {}
	local currentKey = currentCharacterKey()
	for key, character in pairs(getDB().characters) do
		if type(character) == "table" and (key == currentKey or isWarbandCharacterVisible(character)) then
			entries[#entries + 1] = copyForView(character, key)
		end
	end
	for _, character in ipairs(GF.MythicPlusDebugService
		and GF.MythicPlusDebugService.GetLocalCharacters
		and GF.MythicPlusDebugService:GetLocalCharacters() or {})
	do
		Util.NormalizeSpecialization(character)
		entries[#entries + 1] = character
	end
	table.sort(entries, function(a, b)
		return (a.name or a.fullName or a.key or "") < (b.name or b.fullName or b.key or "")
	end)
	return entries
end

function Store:GetCharacterGroups()
	local groups = {
		[CHARACTER_GROUP_CARPOOL] = {},
		[CHARACTER_GROUP_OTHER] = {},
	}
	local currentKey = currentCharacterKey()
	for _, character in ipairs(self:GetCharacters()) do
		if character.key ~= currentKey then
			local groupKey = getManagedGroup(character)
			groups[groupKey][#groups[groupKey] + 1] = character
		end
	end
	local characterOrder = getCharacterOrder()
	sortManagedCharacters(
		groups[CHARACTER_GROUP_CARPOOL],
		characterOrder[CHARACTER_GROUP_CARPOOL])
	sortManagedCharacters(
		groups[CHARACTER_GROUP_OTHER],
		characterOrder[CHARACTER_GROUP_OTHER])
	return groups
end

local function buildManagedCharacterOrder(groups, db, characterOrder)
	local seen = {}
	local visibleCharacterKeys = {}
	local nextOrder = {
		[CHARACTER_GROUP_CARPOOL] = {},
		[CHARACTER_GROUP_OTHER] = {},
	}
	for _, groupKey in ipairs({ CHARACTER_GROUP_CARPOOL, CHARACTER_GROUP_OTHER }) do
		for _, entry in ipairs(groups[groupKey]) do
			if type(entry.key) == "string" and db.characters[entry.key] then
				visibleCharacterKeys[entry.key] = true
			end
		end
	end
	for _, groupKey in ipairs({ CHARACTER_GROUP_CARPOOL, CHARACTER_GROUP_OTHER }) do
		for _, entry in ipairs(groups[groupKey]) do
			local characterKey = entry.key
			if type(characterKey) == "string"
				and db.characters[characterKey]
				and not seen[characterKey]
			then
				seen[characterKey] = true
				nextOrder[groupKey][#nextOrder[groupKey] + 1] = characterKey
			end
		end
		appendPreservedOrder(
			nextOrder[groupKey],
			characterOrder[groupKey],
			seen,
			visibleCharacterKeys)
	end
	return nextOrder
end

function Store:MoveCharacter(key, targetGroup, targetIndex, reason)
	if targetGroup ~= CHARACTER_GROUP_CARPOOL
		and targetGroup ~= CHARACTER_GROUP_OTHER
	then
		return false
	end
	local db = getDB()
	local character = key and db.characters[key]
	if not character or key == currentCharacterKey() then
		return false
	end

	local groups = self:GetCharacterGroups()
	local sourceGroup = getManagedGroup(character)
	local targetEntries = groups[targetGroup]
	local sourceEntries = groups[sourceGroup]
	local movingEntry
	for index = #sourceEntries, 1, -1 do
		if sourceEntries[index].key == key then
			movingEntry = table.remove(sourceEntries, index)
		end
	end
	if not movingEntry then
		return false
	end
	targetIndex = math.floor(tonumber(targetIndex) or (#targetEntries + 1))
	targetIndex = math.max(1, math.min(targetIndex, #targetEntries + 1))
	table.insert(targetEntries, targetIndex, movingEntry)

	local characterOrder = getCharacterOrder()
	local previousCarpool = {}
	local previousOther = {}
	appendPreservedOrder(
		previousCarpool,
		characterOrder[CHARACTER_GROUP_CARPOOL],
		{})
	appendPreservedOrder(
		previousOther,
		characterOrder[CHARACTER_GROUP_OTHER],
		{})
	local seen = {}
	local visibleCharacterKeys = {}
	local nextOrder = {
		[CHARACTER_GROUP_CARPOOL] = {},
		[CHARACTER_GROUP_OTHER] = {},
	}
	for _, groupKey in ipairs({ CHARACTER_GROUP_CARPOOL, CHARACTER_GROUP_OTHER }) do
		for _, entry in ipairs(groups[groupKey]) do
			if type(entry.key) == "string" and db.characters[entry.key] then
				visibleCharacterKeys[entry.key] = true
			end
		end
	end
	for _, groupKey in ipairs({ CHARACTER_GROUP_CARPOOL, CHARACTER_GROUP_OTHER }) do
		for _, entry in ipairs(groups[groupKey]) do
			local characterKey = entry.key
			if type(characterKey) == "string"
				and db.characters[characterKey]
				and not seen[characterKey]
			then
				seen[characterKey] = true
				nextOrder[groupKey][#nextOrder[groupKey] + 1] = characterKey
			end
		end
		appendPreservedOrder(
			nextOrder[groupKey],
			characterOrder[groupKey],
			seen,
			visibleCharacterKeys)
	end

	local newCarpoolEnabled = targetGroup == CHARACTER_GROUP_CARPOOL
	local changed = character.carpoolEnabled ~= newCarpoolEnabled
		or not ordersEqual(
			previousCarpool,
			nextOrder[CHARACTER_GROUP_CARPOOL])
		or not ordersEqual(
			previousOther,
			nextOrder[CHARACTER_GROUP_OTHER])
	if not changed then
		return false, character
	end
	character.carpoolEnabled = newCarpoolEnabled
	character.updatedAt = Util.Now()
	characterOrder[CHARACTER_GROUP_CARPOOL] =
		nextOrder[CHARACTER_GROUP_CARPOOL]
	characterOrder[CHARACTER_GROUP_OTHER] = nextOrder[CHARACTER_GROUP_OTHER]
	Util.Notify(self, reason or "character-order")
	return true, character
end

function Store:SwapCharacters(sourceKey, targetKey, reason)
	if not sourceKey or not targetKey or sourceKey == targetKey then
		return false
	end
	local db = getDB()
	local sourceCharacter = db.characters[sourceKey]
	local targetCharacter = db.characters[targetKey]
	local currentKey = currentCharacterKey()
	if not sourceCharacter or not targetCharacter
		or sourceKey == currentKey or targetKey == currentKey
	then
		return false
	end

	local groups = self:GetCharacterGroups()
	local sourceGroup = getManagedGroup(sourceCharacter)
	local targetGroup = getManagedGroup(targetCharacter)
	local sourceEntries = groups[sourceGroup]
	local targetEntries = groups[targetGroup]
	local sourceIndex
	local targetIndex
	for index, entry in ipairs(sourceEntries) do
		if entry.key == sourceKey then
			sourceIndex = index
			break
		end
	end
	for index, entry in ipairs(targetEntries) do
		if entry.key == targetKey then
			targetIndex = index
			break
		end
	end
	if not sourceIndex or not targetIndex then
		return false
	end

	if sourceEntries == targetEntries then
		sourceEntries[sourceIndex], sourceEntries[targetIndex] =
			sourceEntries[targetIndex], sourceEntries[sourceIndex]
	else
		sourceEntries[sourceIndex], targetEntries[targetIndex] =
			targetEntries[targetIndex], sourceEntries[sourceIndex]
	end

	local characterOrder = getCharacterOrder()
	local nextOrder = buildManagedCharacterOrder(
		groups,
		db,
		characterOrder)
	local updatedAt = Util.Now()
	sourceCharacter.carpoolEnabled = targetGroup == CHARACTER_GROUP_CARPOOL
	targetCharacter.carpoolEnabled = sourceGroup == CHARACTER_GROUP_CARPOOL
	sourceCharacter.updatedAt = updatedAt
	targetCharacter.updatedAt = updatedAt
	characterOrder[CHARACTER_GROUP_CARPOOL] =
		nextOrder[CHARACTER_GROUP_CARPOOL]
	characterOrder[CHARACTER_GROUP_OTHER] = nextOrder[CHARACTER_GROUP_OTHER]
	Util.Notify(self, reason or "character-swap")
	return true, sourceCharacter, targetCharacter
end

function Store:GetCarpoolCharacters()
	local entries = {}
	for _, character in ipairs(self:GetCharacters()) do
		-- This interface is also the source for GFMP2 party snapshots. Keep the
		-- transient debug overlay out of it; CarpoolView merges debug rows only
		-- for local rendering.
		if character.carpoolEnabled == true
			and character.isDebugTest ~= true
			and character.isTest ~= true
			and character.source ~= "test"
		then
			entries[#entries + 1] = character
		end
	end
	table.sort(entries, function(a, b)
		if (a.keyLevel or 0) ~= (b.keyLevel or 0) then
			return (a.keyLevel or 0) > (b.keyLevel or 0)
		end
		return (a.fullName or "") < (b.fullName or "")
	end)
	return entries
end

function Store:SetCarpoolEnabled(key, enabled)
	local character = key and getDB().characters[key]
	if not character then
		return false
	end
	local newValue = enabled == true
	if character.carpoolEnabled == newValue then
		return false, character
	end
	return self:MoveCharacter(
		key,
		newValue and CHARACTER_GROUP_CARPOOL or CHARACTER_GROUP_OTHER,
		nil,
		"carpool")
end

function Store:SetStoredRoles(key, roles, reason)
	local character = key and getDB().characters[key]
	if not character then
		return false
	end
	local normalized = Util.CopyRoles(roles)
	if Util.RolesEqual(character.roles, normalized)
		and character.role == nil
		and character.rolesManuallyConfigured == true
	then
		return false, character.roles
	end
	character.roles = normalized
	character.role = nil
	character.rolesManuallyConfigured = true
	character.updatedAt = Util.Now()
	Util.Notify(self, reason or "roles")
	return true, character.roles
end

function Store:SetStoredRole(key, roleKey, enabled)
	roleKey = Util.NormalizeRole(roleKey)
	local character = key and getDB().characters[key]
	if not (character and roleKey) then
		return false
	end
	local roles = Util.CopyRoles(character.roles, character.role or character.specRole)
	local newValue = enabled == true
	if (roles[roleKey] == true) == newValue then
		return false, roles
	end
	roles[roleKey] = newValue and true or nil
	if not next(roles) then
		roles[roleKey] = true
	end
	return self:SetStoredRoles(key, roles, "roles")
end

local function publicGUID(value)
	if GF.Compat and GF.Compat.IsAccessibleValue then
		if not GF.Compat.IsAccessibleValue(value) then return nil end
	elseif type(issecretvalue) == "function" then
		local ok, secret = pcall(issecretvalue, value)
		if not ok or secret then return nil end
	end
	return type(value) == "string" and value ~= "" and value or nil
end

local function copyStoredValue(value)
	if type(value) ~= "table" then return value end
	local copy = {}
	for key, child in pairs(value) do copy[key] = copyStoredValue(child) end
	return copy
end

function Store:GetDeletionIdentity(key)
	local character = key and getDB().characters[key]
	if type(character) ~= "table" or key == currentCharacterKey()
		or not isWarbandCharacterVisible(character) then return nil end
	return { key = key, guid = publicGUID(character.guid), updatedAt = character.updatedAt }
end

function Store:DeleteCharacter(identity)
	if type(identity) ~= "table" then return false end
	local current = self:GetDeletionIdentity(identity.key)
	if not current or current.guid ~= identity.guid
		or current.updatedAt ~= identity.updatedAt then return false end
	getDB().characters[identity.key] = nil
	for _, order in pairs(getCharacterOrder()) do
		if type(order) == "table" then
			for index = #order, 1, -1 do
				if order[index] == identity.key then table.remove(order, index) end
			end
		end
	end
	Util.Notify(self, "character_deleted")
	return true
end

-- Identity reconciliation runs once per logged-in identity/database, rather
-- than scanning the account on every rating, weekly, or currency refresh.
function Store:MigrateCurrentIdentity(key, guid)
	guid = publicGUID(guid)
	if not guid then return false end
	local characters = getDB().characters
	if self._identityCharacters == characters and self._identityKey == key
		and self._identityGUID == guid then return false end
	self._identityCharacters, self._identityKey, self._identityGUID = characters, key, guid
	local records, aliases = {}, {}
	for storedKey, character in pairs(characters) do
		if type(storedKey) == "string" and type(character) == "table"
			and publicGUID(character.guid) == guid then
			records[#records + 1] = { key = storedKey, data = character }
			if storedKey ~= key then aliases[storedKey] = true end
		end
	end
	if not next(aliases) then return false end
	local target = characters[key]
	if type(target) == "table" and publicGUID(target.guid) == nil then
		records[#records + 1] = { key = key, data = target }
	end
	table.sort(records, function(a, b)
		local left, right = tonumber(a.data.updatedAt) or 0, tonumber(b.data.updatedAt) or 0
		if left ~= right then return left > right end
		if (a.key == key) ~= (b.key == key) then return a.key == key end
		return a.key < b.key
	end)
	local merged = {}
	for _, record in ipairs(records) do
		for field, value in pairs(record.data) do
			if merged[field] == nil then merged[field] = copyStoredValue(value) end
		end
	end
	-- Related fields travel as whole observations: an explicit empty keystone
	-- or a new season must never inherit part of an older snapshot.
	for _, fields in ipairs({
		{ "keyState", "keystoneKnown", "hasKeystone", "challengeModeID", "keyLevel",
			"dungeonName", "keystoneLink", "keyUpgradeTrack", "activityID", "groupID",
			"lastKeyCheckedAt", "lastKeySeenAt" },
		{ "ratingSeasonID", "rating", "ratingColor", "bestRuns" },
	}) do
		for _, record in ipairs(records) do
			local hasObservation = false
			for _, field in ipairs(fields) do
				if record.data[field] ~= nil then hasObservation = true; break end
			end
			if hasObservation then
				for _, field in ipairs(fields) do merged[field] = copyStoredValue(record.data[field]) end
				break
			end
		end
	end
	merged.carpoolEnabled = false
	for _, record in ipairs(records) do
		merged.carpoolEnabled = merged.carpoolEnabled or record.data.carpoolEnabled == true
	end
	for _, record in ipairs(records) do
		if record.data.rolesManuallyConfigured == true then
			merged.roles = copyStoredValue(record.data.roles)
			merged.role = record.data.role
			merged.rolesManuallyConfigured = true
			break
		end
	end
	-- Each vault row has its own observation time. Preserve fresh rows from
	-- either name without combining progress from different reset/season rows.
	local rows = {}
	for _, record in ipairs(records) do
		local vault = record.data.greatVault
		for rowKey, row in pairs(type(vault) == "table" and type(vault.rows) == "table" and vault.rows or {}) do
			if type(row) == "table" and (not rows[rowKey]
				or (tonumber(row.updatedAt) or 0) > (tonumber(rows[rowKey].updatedAt) or 0)) then
				rows[rowKey] = copyStoredValue(row)
			end
		end
	end
	if next(rows) then merged.greatVault = { rows = rows } end
	merged.key, merged.fullName, merged.guid = key, key, guid
	characters[key] = merged
	for oldKey in pairs(aliases) do characters[oldKey] = nil end
	local targetGroup = getManagedGroup(merged)
	local placed = false
	for groupKey, order in pairs(getCharacterOrder()) do
		local nextOrder = {}
		for _, orderedKey in ipairs(order) do
			if aliases[orderedKey] or orderedKey == key then
				if groupKey == targetGroup and not placed then
					nextOrder[#nextOrder + 1], placed = key, true
				end
			else nextOrder[#nextOrder + 1] = orderedKey end
		end
		getCharacterOrder()[groupKey] = nextOrder
	end
	if not placed then table.insert(getCharacterOrder()[targetGroup], key) end
	return true
end

function Store:RefreshCurrent(reason)
	local key, current = getCurrentPlayerData()
	if not key then
		return false
	end
	local characters = getDB().characters
	local migrated = self:MigrateCurrentIdentity(key, current.guid)
	local previous = type(characters[key]) == "table" and characters[key] or nil
	local character = {}
	for field, value in pairs(previous or {}) do
		character[field] = value
	end
	for field, value in pairs(current) do
		character[field] = value
	end
	Util.NormalizeSpecialization(character)
	-- Carpool membership is an explicit account-wide choice. Refreshing or
	-- logging a character must not opt it in; preserve only a stored true value.
	character.carpoolEnabled = previous ~= nil
		and previous.carpoolEnabled == true or false
	if type(character.roles) == "table" then
		character.roles = Util.CopyRoles(character.roles)
		character.role = nil
	elseif character.specRole then
		character.role = character.specRole
	end

	local keystone = GF.MythicPlusKeystoneCache and GF.MythicPlusKeystoneCache:GetSnapshot()
	local resetAt = Util.GetLastWeeklyResetTimestamp
		and Util.GetLastWeeklyResetTimestamp() or 0
	local keystoneUpdatedAt = tonumber(keystone and keystone.updatedAt) or 0
	local keystoneFresh = resetAt <= 0 or keystoneUpdatedAt >= resetAt
	if keystoneFresh and keystone
		and (keystone.state == "ready" or keystone.state == "empty")
	then
		character.challengeModeID = keystone.challengeModeID
		character.keyLevel = keystone.level
		character.dungeonName = keystone.dungeonName
		character.keystoneLink = keystone.keystoneLink
		character.keyUpgradeTrack = keystone.keyUpgradeTrack
		character.activityID = keystone.activityID
		character.groupID = keystone.groupID
		character.keyState = keystone.state == "ready" and "ready" or "empty"
		character.keystoneKnown = true
		character.hasKeystone = keystone.state == "ready"
		character.lastKeyCheckedAt = Util.Now()
		if keystone.state == "ready" then
			character.lastKeySeenAt = Util.Now()
		end
	end
	local rating = GF.MythicPlusRatingCache and GF.MythicPlusRatingCache:GetCurrent()
	local currentSeasonID = getCurrentSeasonID()
	local ratingSeasonID = tonumber(rating and rating.seasonID)
	local ratingIsCurrent = currentSeasonID
		and ratingSeasonID == currentSeasonID
	if rating and rating.score ~= nil and ratingIsCurrent then
		character.rating = rating.score
		character.ratingColor = rating.scoreColor
		character.ratingSeasonID = ratingSeasonID
	end
	if rating and rating.state == "ready" and ratingIsCurrent then
		character.bestRuns = Util.CopyRuns(rating.runs)
	end
	local weekly = GF.MythicPlusWeeklyCache and GF.MythicPlusWeeklyCache:GetSnapshot()
	if weekly then
		character.weekly = weekly
	end
	local weeklyCache = GF.MythicPlusWeeklyCache
	if weeklyCache and weeklyCache.MergeCharacterVault then
		character.greatVault = weeklyCache:MergeCharacterVault(character.greatVault)
	end
	if GF.MythicPlusCharacterCrests then
		character.crests = GF.MythicPlusCharacterCrests:MergeCurrent(character.crests)
	end
	character.updatedAt = Util.Now()
	character.reason = reason
	characters[key] = character
	local changed = migrated or not previous
		or not semanticValuesEqual(previous, character)
		or (GF.MythicPlusCharacterCrests and GF.MythicPlusCharacterCrests.accountChanged == true or false)
		or (GF.MythicPlusCharacterCrests and GF.MythicPlusCharacterCrests.capChanged == true or false)
	if changed then
		Util.Notify(self, reason or "refresh")
	end
	return changed, character
end
