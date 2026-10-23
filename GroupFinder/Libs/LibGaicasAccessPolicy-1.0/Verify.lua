-- RSA-PSS verification only. RFC 8017 sections 5.2.2, 8.1.2 and 9.1.2.
-- Fixed profile: RSA-2048, e=65537, SHA-256, MGF1-SHA256, 32-byte salt.
-- No private-key operations, dynamic code, native modules, or network access.
local Lib = LibStub and LibStub:GetLibrary("LibGaicasAccessPolicy-1.0", true)
if not Lib or Lib.CODE_VERSION ~= 2 or Lib.signatureVerifierVersion == 2 then return end
Lib.signatureVerifierVersion = 2
local floor, BASE, SIZE = math.floor, 65536, 128
local contexts = {}
local function hex(value, length)
    return type(value) == "string" and #value == length and not value:find("[^0-9a-f]")
end
local function limbs(value)
    local out = {}
    for i = #value, 1, -4 do out[#out+1] = tonumber(value:sub(i-3, i), 16) end
    return out
end
local function greaterEqual(a, b)
    if (a[SIZE+1] or 0) ~= 0 then return true end
    for i = SIZE, 1, -1 do if a[i] ~= b[i] then return a[i] > b[i] end end
    return true
end
local function subtract(a, b)
    local borrow = 0
    for i = 1, SIZE do
        local value = a[i] - b[i] - borrow
        borrow = value < 0 and 1 or 0
        a[i] = value % BASE
    end
    a[SIZE+1] = (a[SIZE+1] or 0) - borrow
end
local function context(modulus)
    if contexts[modulus] then return contexts[modulus] end
    if not hex(modulus, 512) or tonumber(modulus:sub(1, 1), 16) < 8 then return end
    local n = limbs(modulus)
    if n[1] % 2 ~= 1 then return end
    local inverse = 1
    -- Newton inversion modulo 2^16, all intermediates exactly representable.
    for _ = 1, 4 do inverse = (inverse * (2 - (n[1] * inverse) % BASE)) % BASE end
    local r2, one = {}, {}
    for i = 1, SIZE do r2[i], one[i] = 0, 0 end
    r2[1], one[1] = 1, 1
    for _ = 1, 4096 do
        local carry = 0
        for i = 1, SIZE do
            local value = r2[i] * 2 + carry
            r2[i], carry = value % BASE, floor(value / BASE)
        end
        r2[SIZE+1] = carry
        if greaterEqual(r2, n) then subtract(r2, n) end
    end
    local ctx = {n = n, inverse = (-inverse) % BASE, r2 = r2, one = one}
    -- Only pinned keys reach this path in production; bound the cache anyway.
    if not contexts.first then contexts.first = modulus; contexts[modulus] = ctx end
    return ctx
end
local function multiply(a, b, ctx)
    local t = {}
    for i = 1, SIZE * 2 + 2 do t[i] = 0 end
    for i = 1, SIZE do
        local carry = 0
        for j = 1, SIZE do
            local k = i + j - 1
            local value = t[k] + a[i] * b[j] + carry
            t[k], carry = value % BASE, floor(value / BASE)
        end
        t[i+SIZE] = carry
    end
    for i = 1, SIZE do
        local m, carry = (t[i] * ctx.inverse) % BASE, 0
        for j = 1, SIZE do
            local k = i + j - 1
            local value = t[k] + m * ctx.n[j] + carry
            t[k], carry = value % BASE, floor(value / BASE)
        end
        local k = i + SIZE
        while carry > 0 do
            local value = t[k] + carry
            t[k], carry = value % BASE, floor(value / BASE)
            k = k + 1
        end
    end
    local out = {}
    for i = 1, SIZE + 1 do out[i] = t[i+SIZE] end
    if greaterEqual(out, ctx.n) then subtract(out, ctx.n) end
    return out
end
local function bytes(value)
    return (value:gsub("..", function(pair) return string.char(tonumber(pair, 16)) end))
end
local function xorByte(a, b)
    local out, power = 0, 1
    for _ = 1, 8 do
        if a % 2 ~= b % 2 then out = out + power end
        a, b, power = floor(a / 2), floor(b / 2), power * 2
    end
    return out
end
function Lib:VerifyRSAPSS(modulus, signature, message)
    if not hex(signature, 512) or type(message) ~= "string" or #message > 1024 then return false end
    local ctx = context(modulus)
    if not ctx then return false end
    local s = limbs(signature)
    if greaterEqual(s, ctx.n) then return false end
    local base = multiply(s, ctx.r2, ctx)
    local result = base
    for _ = 1, 16 do result = multiply(result, result, ctx) end
    result = multiply(multiply(result, base, ctx), ctx.one, ctx)
    local encoded = {}
    for i = SIZE, 1, -1 do encoded[#encoded+1] = string.char(floor(result[i] / 256), result[i] % 256) end
    local em = table.concat(encoded)
    if em:byte(1) >= 128 or em:byte(256) ~= 188 then return false end
    local h, mask = em:sub(224, 255), {}
    for counter = 0, 6 do
        local digest = self:SHA256(h .. string.char(0, 0, 0, counter))
        if not digest then return false end
        mask[#mask+1] = bytes(digest)
    end
    mask = table.concat(mask)
    local db = {}
    for i = 1, 223 do
        local value = xorByte(em:byte(i), mask:byte(i))
        db[i] = string.char(i == 1 and value % 128 or value)
    end
    db = table.concat(db)
    if db:sub(1, 190) ~= string.rep("\0", 190) or db:byte(191) ~= 1 then return false end
    local digest = self:SHA256(message)
    if not digest then return false end
    local expected = self:SHA256(string.rep("\0", 8) .. bytes(digest) .. db:sub(192))
    return expected ~= nil and bytes(expected) == h
end
