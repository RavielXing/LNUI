-- Shared, release-bound character access policy. No SavedVariables or network traffic.
local MAJOR, MINOR = "LibGaicasAccessPolicy-1.0", 2
if not LibStub or type(LibStub.NewLibrary) ~= "function" then return end
local Lib = LibStub:NewLibrary(MAJOR, MINOR)
if not Lib then return end
Lib.CODE_VERSION = MINOR
local S = Lib.state or { candidates = {}, clients = {}, order = {}, status = "pending" }
Lib.state = S
local SHA256_CONSTANTS = {
	0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5,
	0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
	0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3,
	0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
	0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc,
	0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
	0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7,
	0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
	0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13,
	0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
	0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3,
	0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
	0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5,
	0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
	0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208,
	0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
}

local SHA256_INITIAL = {
	0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
	0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19,
}

local UINT32 = 4294967296

local function readableString(value)
	if type(issecretvalue) == "function" then
		local ok, secret = pcall(issecretvalue, value)
		if not ok or secret == true then
			return nil
		end
	end
	if type(canaccessvalue) == "function" then
		local ok, accessible = pcall(canaccessvalue, value)
		if not ok or accessible == false then
			return nil
		end
	end
	if type(value) ~= "string" then
		return nil
	end
	local ok, trimmed = pcall(string.match, value, "^%s*(.-)%s*$")
	return ok and trimmed ~= "" and trimmed or nil
end

local function normalizeRealm(realm)
	realm = readableString(realm)
	if not realm then
		return nil
	end
	local ok, normalized = pcall(function()
		return realm:gsub("%s+", "")
			:gsub("（", "(")
			:gsub("）", ")")
	end)
	return ok and normalized ~= "" and normalized or nil
end

function Lib:NormalizeIdentity(character, realm)
	character = readableString(character)
	realm = normalizeRealm(realm)
	if not character or not realm or character:find("-", 1, true) then
		return nil
	end
	local ok, identity = pcall(string.lower, character .. "-" .. realm)
	return ok and identity or nil
end

function Lib:GetCurrentIdentity()
	if type(UnitName) ~= "function" then
		return nil, "missing-unit-name-api"
	end
	local ok, character, realm = pcall(UnitName, "player")
	if not ok then
		return nil, "player-name-unavailable"
	end
	character = readableString(character)
	realm = normalizeRealm(realm)
	if not realm and type(GetNormalizedRealmName) == "function" then
		local realmOK, value = pcall(GetNormalizedRealmName)
		realm = realmOK and normalizeRealm(value) or nil
	end
	if not realm and type(GetRealmName) == "function" then
		local realmOK, value = pcall(GetRealmName)
		realm = realmOK and normalizeRealm(value) or nil
	end
	local identity = self:NormalizeIdentity(character, realm)
	return identity, identity and nil or "player-identity-unavailable"
end

local function unsigned(value)
	return value % UINT32
end

local function resolveBitLibrary()
	local library = _G.bit or _G.bit32
	if type(library) ~= "table"
		or type(library.band) ~= "function"
		or type(library.bor) ~= "function"
		or type(library.bxor) ~= "function"
		or type(library.bnot) ~= "function"
		or type(library.lshift) ~= "function"
		or type(library.rshift) ~= "function"
	then
		return nil
	end
	return library
end

local function packWord(value)
	value = unsigned(value)
	local b1 = math.floor(value / 0x1000000) % 0x100
	local b2 = math.floor(value / 0x10000) % 0x100
	local b3 = math.floor(value / 0x100) % 0x100
	local b4 = value % 0x100
	return string.char(b1, b2, b3, b4)
end

local function wordFromBytes(message, offset)
	local b1, b2, b3, b4 = message:byte(offset, offset + 3)
	return ((b1 * 0x100 + b2) * 0x100 + b3) * 0x100 + b4
end

function Lib:SHA256(message)
	if type(message) ~= "string" then
		return nil, "invalid-hash-input"
	end
	local bits = resolveBitLibrary()
	if not bits then
		return nil, "bit-library-unavailable"
	end
	local band, bor, bxor, bnot =
		bits.band, bits.bor, bits.bxor, bits.bnot
	local lshift, rshift = bits.lshift, bits.rshift
	local function rotateRight(value, amount)
		return bor(rshift(value, amount), lshift(value, 32 - amount))
	end
	local function xor3(a, b, c)
		return bxor(bxor(a, b), c)
	end

	local byteLength = #message
	local bitLength = byteLength * 8
	local zeroPadding = (56 - (byteLength + 1) % 64) % 64
	local highLength = math.floor(bitLength / UINT32)
	local lowLength = bitLength % UINT32
	message = message .. string.char(0x80)
		.. string.rep(string.char(0), zeroPadding)
		.. packWord(highLength) .. packWord(lowLength)

	local hash = {}
	for index = 1, #SHA256_INITIAL do
		hash[index] = SHA256_INITIAL[index]
	end
	local words = {}
	for blockStart = 1, #message, 64 do
		for index = 1, 16 do
			words[index] = wordFromBytes(
				message, blockStart + (index - 1) * 4)
		end
		for index = 17, 64 do
			local previous15 = words[index - 15]
			local previous2 = words[index - 2]
			local sigma0 = xor3(
				rotateRight(previous15, 7),
				rotateRight(previous15, 18),
				rshift(previous15, 3))
			local sigma1 = xor3(
				rotateRight(previous2, 17),
				rotateRight(previous2, 19),
				rshift(previous2, 10))
			words[index] = unsigned(words[index - 16] + sigma0
				+ words[index - 7] + sigma1)
		end

		local a, b, c, d = hash[1], hash[2], hash[3], hash[4]
		local e, f, g, h = hash[5], hash[6], hash[7], hash[8]
		for index = 1, 64 do
			local sum1 = xor3(
				rotateRight(e, 6), rotateRight(e, 11), rotateRight(e, 25))
			local choose = bxor(band(e, f), band(bnot(e), g))
			local temp1 = unsigned(h + sum1 + choose
				+ SHA256_CONSTANTS[index] + words[index])
			local sum0 = xor3(
				rotateRight(a, 2), rotateRight(a, 13), rotateRight(a, 22))
			local majority = xor3(band(a, b), band(a, c), band(b, c))
			local temp2 = unsigned(sum0 + majority)
			h, g, f, e, d, c, b, a =
				g, f, e, unsigned(d + temp1), c, b, a,
				unsigned(temp1 + temp2)
		end

		hash[1] = unsigned(hash[1] + a)
		hash[2] = unsigned(hash[2] + b)
		hash[3] = unsigned(hash[3] + c)
		hash[4] = unsigned(hash[4] + d)
		hash[5] = unsigned(hash[5] + e)
		hash[6] = unsigned(hash[6] + f)
		hash[7] = unsigned(hash[7] + g)
		hash[8] = unsigned(hash[8] + h)
	end

	local digest = {}
	for index = 1, #hash do
		digest[index] = string.format("%08x", unsigned(hash[index]))
	end
	return table.concat(digest)
end

function Lib:HashIdentity(identity)
	return self:SHA256(identity)
end

local DATASET = "gaicas-character-realm-v1"
local CONTEXT = "gaicas.com/addon-access-policy"
local MINIMUM_REVISION = 2026102102
local signatureCache = {}
local function integer(value)
    return type(value) == "number" and value >= 0 and value < 9007199254740992
        and value == math.floor(value)
end

local function digestString(value, length)
    return type(value) == "string" and #value == length and not value:find("[^0-9a-f]")
end
local function decimal(value) return string.format("%.0f", value) end
function Lib:ValidateSnapshot(data)
    if type(data) ~= "table" or data.dataset ~= DATASET or data.schema ~= 2
        or data.context ~= CONTEXT or data.algorithm ~= "RSA-PSS-SHA256-2048"
        or not integer(data.revision) or data.revision < MINIMUM_REVISION
        or not integer(data.minimumCode) or data.minimumCode < 2
        or data.minimumCode > self.CODE_VERSION or type(data.label) ~= "string"
        or #data.label < 1 or #data.label > 40 or data.label:find("[^0-9A-Za-z._-]")
        or not integer(data.count) or data.count > 2048 or type(data.entries) ~= "table"
        or not digestString(data.setDigest, 64) or not digestString(data.manifestDigest, 64)
        or not digestString(data.signature, 512) or type(data.keyId) ~= "string" then
        return false, "unsupported-policy-format"
    end
    if type(self.GetTrustedKey) ~= "function" or type(self.VerifyRSAPSS) ~= "function"
        or self.signatureVerifierVersion ~= 2 then return false, "signature-verifier-missing" end
    local key = self:GetTrustedKey(data.keyId)
    if not key then return false, "untrusted-signing-key" end
    local entries = {}
    for digest, enabled in pairs(data.entries) do
        if not digestString(digest, 64) or enabled ~= true then return false, "invalid-entry" end
        entries[#entries + 1] = digest
        if #entries > 2048 then return false, "too-many-entries" end
    end
    if #entries ~= data.count then return false, "entry-count-mismatch" end
    table.sort(entries)
    local digest, reason = self:SHA256(table.concat(entries))
    if not digest then return false, reason end
    if digest ~= data.setDigest then return false, "entry-set-mismatch" end
    local manifest = table.concat({data.context, decimal(data.schema), data.dataset,
        decimal(data.revision), data.label, decimal(data.minimumCode), decimal(data.count),
        data.setDigest, data.keyId, data.algorithm}, "\n")
    if self:SHA256(manifest) ~= data.manifestDigest then return false, "manifest-mismatch" end
    local proof = manifest .. data.signature .. key
    if not signatureCache[proof] then
        if not self:VerifyRSAPSS(key, data.signature, manifest) then return false, "invalid-policy-signature" end
        -- Verification is once per distinct authenticated payload, not per addon.
        if not signatureCache.full then signatureCache[proof] = true; signatureCache.full = true end
    end
    return true
end

-- Each embedded Data.lua must register even when NewLibrary skipped older code.
-- Copy its values: consumers never retain a mutable reference to our decision.
function Lib:RegisterSnapshot(provider, data)
    if type(provider) ~= "string" or type(data) ~= "table" then
        S.registrationError = "missing-policy-data"
        return false
    end
    local copy = {}
    for _, key in ipairs({"dataset", "schema", "revision", "label", "minimumCode",
        "count", "setDigest", "manifestDigest", "context", "algorithm", "keyId", "signature"}) do copy[key] = data[key] end
    if type(data.entries) == "table" then
        copy.entries = {}
        for key, value in pairs(data.entries) do copy.entries[key] = value end
    end
    if S.frozen then
        local valid = self:ValidateSnapshot(copy)
        local chosen = S.snapshot
        if not valid or not chosen or copy.revision > chosen.revision
            or (copy.revision == chosen.revision and copy.manifestDigest ~= chosen.manifestDigest) then
            S.lateProviders = S.lateProviders or {}
            S.lateProviders[provider] = true
            return false
        end
        return true
    end
    S.candidates[#S.candidates + 1] = {provider = provider, data = copy}
    return true
end

local function selectSnapshot()
    if S.registrationError then return nil, S.registrationError end
    local selected
    for _, candidate in ipairs(S.candidates) do
        local data = candidate.data
        -- Legacy unsigned copies cannot authorize, outrank, or poison a signed set.
        if data.schema ~= 1 then
            local valid, reason = Lib:ValidateSnapshot(data)
            if not valid then return nil, reason end
            if not selected or data.revision > selected.revision then selected = data
            elseif data.revision == selected.revision and data.manifestDigest ~= selected.manifestDigest then
                return nil, "policy-version-conflict"
            end
        end
    end
    if not selected then return nil, "missing-signed-policy" end
    return selected
end

local function inCombat()
    if type(InCombatLockdown) ~= "function" then return true end
    local ok, value = pcall(InCombatLockdown)
    if not ok then return true end
    if type(issecretvalue) == "function" then
        local readable, secret = pcall(issecretvalue, value)
        if not readable or secret == true then return true end
    end
    if type(canaccessvalue) == "function" then
        local readable, accessible = pcall(canaccessvalue, value)
        if not readable or accessible == false then return true end
    end
    return value ~= false and value ~= nil
end

function Lib:GetStatus(addon)
    local client = addon and S.clients[addon]
    if S.frozen and S.snapshot and S.snapshot.schema ~= 2 then return "invalid", "reload-required" end
    if client and client.failure then return "invalid", client.failure end
    if addon and S.lateProviders and S.lateProviders[addon] then return "invalid", "reload-required" end
    if client and ((S.status == "allowed" and client.outOfCombat) or (S.status == "denied" and client.deferDenied))
        and not client.delivered and inCombat() then
        return "pending", "combat-initialization-deferred"
    end
    return S.status, S.reason
end

function Lib:IsAllowed(addon)
    return self:GetStatus(addon) == "allowed"
end

function Lib:GetSummary(addon)
    local status, reason = self:GetStatus(addon)
    local data = S.snapshot
    return {status = status, reason = reason, codeVersion = self.CODE_VERSION,
        revision = data and data.revision, label = data and data.label,
        entryCount = data and data.count, setDigest = data and data.setDigest}
end

local function deliver()
    local waitCombat = false
    for _, addon in ipairs(S.order) do
        local client = S.clients[addon]
        local status, reason = Lib:GetStatus(addon)
        if not client.delivered and status ~= "pending" then
            -- Mark before invoking user code to prevent reentrant initialization.
            client.delivered = true
            local ok, err = pcall(client.callback, status, reason)
            if not ok then
                client.failure = "addon-initialization-error"
                if geterrorhandler then pcall(geterrorhandler(), err) end
                if Lib.ShowNotice then Lib:ShowNotice(addon, true) end
            end
        elseif not client.delivered and reason == "combat-initialization-deferred" then
            waitCombat = true
        end
    end
    if S.frame then
        if waitCombat then S.frame:RegisterEvent("PLAYER_REGEN_ENABLED")
        else S.frame:UnregisterEvent("PLAYER_REGEN_ENABLED") end
    end
end

function Lib:RegisterAddon(addon, options)
    assert(type(addon) == "string" and type(options) == "table" and type(options.onReady) == "function",
        "Access policy requires an addon ID and an onReady callback")
    if S.clients[addon] then return false end
    S.clients[addon] = {callback = options.onReady, outOfCombat = options.outOfCombat == true,
        title = options.title or addon, icon = options.icon, deferDenied = options.deferDenied == true, collectionOnly = options.collectionOnly == true}
    S.order[#S.order + 1] = addon
    if S.status ~= "pending" then deliver() end
    return true
end

local retryDelays = {0, 0.25, 1, 3}
local function evaluateIdentity(attempt)
    if S.status ~= "pending" then return end
    local identity, reason = Lib:GetCurrentIdentity()
    if not identity then
        local delay = retryDelays[attempt + 1]
        if delay and C_Timer and type(C_Timer.After) == "function" then
            C_Timer.After(delay, function() evaluateIdentity(attempt + 1) end)
            return
        end
        S.status, S.reason = "invalid", "player-identity-unavailable"
    else
        local digest, hashReason = Lib:HashIdentity(identity)
        if not digest then S.status, S.reason = "invalid", hashReason
        elseif S.snapshot.entries[digest] then S.status, S.reason = "denied", "character-restricted"
        else S.status, S.reason = "allowed", nil end
    end
    -- Never store or log the readable identity.
    deliver()
end

function Lib:FinalizeLogin()
    if S.frozen then return end
    S.frozen = true
    local snapshot, reason = selectSnapshot()
    S.snapshot = snapshot
    S.candidates = nil
    if not snapshot then
        S.status, S.reason = "invalid", reason
        deliver()
        return
    end
    evaluateIdentity(0)
end

-- Exactly one startup dispatcher for all embedded copies. The root packages
-- register their snapshots during normal TOC loading, before PLAYER_LOGIN.
if not S.frame and type(CreateFrame) == "function" then
    S.frame = CreateFrame("Frame")
    S.frame:RegisterEvent("PLAYER_LOGIN")
    S.frame:SetScript("OnEvent", function(_, event)
        if event == "PLAYER_LOGIN" then
            S.frame:UnregisterEvent("PLAYER_LOGIN")
            Lib:FinalizeLogin()
        elseif event == "PLAYER_REGEN_ENABLED" then deliver() end
    end)
    if type(IsLoggedIn) == "function" and IsLoggedIn() and C_Timer and C_Timer.After then
        C_Timer.After(0, function() Lib:FinalizeLogin() end)
    end
end
