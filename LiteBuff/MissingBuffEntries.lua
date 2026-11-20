
local _, addon = ...
local C_Spell = C_Spell
local C_UnitAuras = C_UnitAuras
local GetTime = GetTime
local UnitClassBase = UnitClassBase
local UnitExists = UnitExists
local UnitIsDead = UnitIsDead
local IsSpellKnown = IsSpellKnown
local GetSpecialization = GetSpecialization
local GetSpecializationInfo = GetSpecializationInfo
local GetWeaponEnchantInfo = GetWeaponEnchantInfo
local format = format
local tinsert = tinsert
local wipe = wipe
local FALLBACK_ICON = "Interface\\Icons\\INV_MISC_QUESTIONMARK"
local shieldSlotSelections = {}

local dataUnknown = false
local function markDataUnknown()
    dataUnknown = true
end

local function AuraIsProtected(id)
    return C_Secrets and C_Secrets.ShouldSpellAuraBeSecret and C_Secrets.ShouldSpellAuraBeSecret(id)
end

local function HasBuff(id)
    if AuraIsProtected(id) then
        markDataUnknown()
        return nil
    end
    local aura = C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID and C_UnitAuras.GetPlayerAuraBySpellID(id)
    if aura and issecretvalue and type(issecretvalue) == "function" and issecretvalue(aura.expirationTime) then
        markDataUnknown()
        return nil
    end
    return not not addon:GetUnitBuffTimer("player", id)
end

local function HasAnyBuff(ids)
    local hasUnknown = false
    for _, id in ipairs(ids) do
        local has = HasBuff(id)
        if has then
            return true
        elseif has == nil then
            hasUnknown = true
        end
    end
    if hasUnknown then
        return nil
    end
    return false
end

local function HasBuffByName(name)
    if not name or name == "" then
        return false
    end
    if C_Secrets and C_Secrets.ShouldAurasBeSecret and C_Secrets.ShouldAurasBeSecret() then
        markDataUnknown()
        return nil
    end
    for i = 1, 40 do
        local aura = C_UnitAuras.GetAuraDataByIndex("player", i, "HELPFUL")
        if not aura then
            break
        end
        if not (issecretvalue and type(issecretvalue) == "function" and issecretvalue(aura.name)) and aura.name == name then
            return true
        end
        local id = aura.spellId
        if issecretvalue and type(issecretvalue) == "function" and issecretvalue(id) then
            id = nil
        end
        if id then
            local info = C_Spell.GetSpellInfo(id)
            if info and info.name == name then
                return true
            end
        end
    end
    return false
end

local function GetEnchants()
    local hasMH, _, _, mhID, hasOH, _, _, ohID = GetWeaponEnchantInfo()
    if issecretvalue and issecretvalue(hasMH) then hasMH = nil end
    if issecretvalue and issecretvalue(mhID) then mhID = nil end
    if issecretvalue and issecretvalue(hasOH) then hasOH = nil end
    if issecretvalue and issecretvalue(ohID) then ohID = nil end
    return (hasMH and mhID) or nil, (hasOH and ohID) or nil
end

local enchantCache = {}
local ENCHANT_CACHE_TTL = 1
local function TooltipHasEnchantBySpellIDs(cacheKey, ids)
    if not ids or #ids == 0 or not LibScanTip then
        return false
    end

    local now = GetTime()
    local cached = enchantCache[cacheKey]
    if cached and now - cached.time < ENCHANT_CACHE_TTL then
        return cached.has
    end

    local names = {}
    for _, spellID in ipairs(ids) do
        local info = C_Spell.GetSpellInfo(spellID)
        local name = info and info.name
        if name then
            tinsert(names, name)
        end
    end

    local has = false
    if #names > 0 then
        for _, slot in ipairs({16, 17}) do
            if not has and GetInventoryItemLink("player", slot) then
                LibScanTip:CallMethod("SetInventoryItem", "player", slot)
                for _, name in ipairs(names) do
                    if LibScanTip:FindText(name) then
                        has = true
                        break
                    end
                end
            end
        end
    end

    enchantCache[cacheKey] = { time = now, has = has }
    return has
end

local ENCHANT_SPELL_IDS = {
    [5400] = {318038, 319778},
    [6498] = {382021, 382022, 382024},
    [7528] = {457481, 457496},
    [7143] = {433568, 433550},
    [7144] = {433583, 433584},
}

local function HasEnchant(id)
    if C_Secrets and C_Secrets.ShouldItemEnchantmentsBeSecret and C_Secrets.ShouldItemEnchantmentsBeSecret() then
        markDataUnknown()
        return nil
    end
    local mh, oh = GetEnchants()
    if id == mh or id == oh then
        return true
    end
    local ids = ENCHANT_SPELL_IDS[id]
    if ids and TooltipHasEnchantBySpellIDs(id, ids) then
        return true
    end
    return false
end

local RUNEFORGE_ENCHANT_IDS = {
    [3368] = true,
    [3370] = true,
    [3847] = true,
    [6241] = true,
    [6242] = true,
    [6244] = true,
    [6245] = true,
}

local function GetWeaponPermanentEnchantID(slot)
    local link = GetInventoryItemLink("player", slot)
    if not link then
        return nil
    end
    if issecretvalue and type(issecretvalue) == "function" and issecretvalue(link) then
        return false
    end
    local enchant = string.match(link, "|Hitem:%d+:(%d+)")
    return tonumber(enchant) or false
end

local function HasRuneforge()
    if C_Secrets and C_Secrets.ShouldItemEnchantmentsBeSecret and C_Secrets.ShouldItemEnchantmentsBeSecret() then
        markDataUnknown()
        return nil
    end
    local enchants = {}
    for _, slot in ipairs({16, 17}) do
        local enchant = GetWeaponPermanentEnchantID(slot)
        if enchant ~= nil then
            tinsert(enchants, enchant)
        end
    end
    if #enchants == 0 then
        return true
    end
    for _, enchant in ipairs(enchants) do
        if enchant == false then
            markDataUnknown()
            return nil
        end
        if not RUNEFORGE_ENCHANT_IDS[enchant] then
            return false
        end
    end
    return true
end

local function GetIcon(id)
    local info = C_Spell.GetSpellInfo(id)
    return info and info.iconID or nil
end

local function FirstKnownIcon(ids)
    for _, id in ipairs(ids) do
        if IsSpellKnown(id) then
            local icon = GetIcon(id)
            if icon then
                return icon
            end
        end
    end
    for _, id in ipairs(ids) do
        local icon = GetIcon(id)
        if icon then
            return icon
        end
    end
    return nil
end

local function KnownIDs(ids)
    local out = {}
    for _, id in ipairs(ids) do
        if IsSpellKnown(id) then
            tinsert(out, id)
        end
    end
    return out
end

local function SortByPriority(ids, priority)
    local order = {}
    for i, id in ipairs(priority) do
        order[id] = i
    end
    table.sort(ids, function(a, b)
        local oa, ob = order[a], order[b]
        if oa == nil then oa = 999 end
        if ob == nil then ob = 999 end
        return oa < ob
    end)
    return ids
end

local function GetCurrentSpecID()
    local index = GetSpecialization()
    if not index then
        return nil
    end
    return GetSpecializationInfo(index)
end

local function SpellName(id)
    local info = C_Spell.GetSpellInfo(id)
    return info and info.name or tostring(id)
end

local function HasForm(id)
    local name = SpellName(id)
    if not name then
        markDataUnknown()
        return nil
    end
    local active = addon:IsFormActive(name)
    if active == nil then
        markDataUnknown()
        return nil
    end
    return not not active
end

local SHADOWFORM_SPELL_ID = 232698
local function HasShadowform()
    local has = HasAnyBuff({SHADOWFORM_SPELL_ID})
    if has then
        return true
    elseif has == nil then
        return nil
    end
    return HasForm(SHADOWFORM_SPELL_ID)
end

local function IsSpellOnCooldown(spellID)
    if not spellID then
        return false
    end
    if C_Secrets and C_Secrets.ShouldSpellCooldownBeSecret and C_Secrets.ShouldSpellCooldownBeSecret(spellID) then
        markDataUnknown()
        return nil
    end
    if C_Spell and C_Spell.GetSpellCooldown then
        local info = C_Spell.GetSpellCooldown(spellID)
        if not info then
            return false
        end
        local startTime = info.startTime
        local duration = info.duration
        if issecretvalue and type(issecretvalue) == "function" and (issecretvalue(startTime) or issecretvalue(duration)) then
            markDataUnknown()
            return nil
        end
        return type(startTime) == "number" and type(duration) == "number" and duration > 0 and GetTime() < startTime + duration
    end
    if GetSpellCooldown then
        local startTime, duration = GetSpellCooldown(spellID)
        if issecretvalue and type(issecretvalue) == "function" and (issecretvalue(startTime) or issecretvalue(duration)) then
            markDataUnknown()
            return nil
        end
        return type(startTime) == "number" and type(duration) == "number" and duration > 0 and GetTime() < startTime + duration
    end
    return false
end

local function GetPetPersistentInfo()
    local class = UnitClassBase("player")
    local key
    local defaultCast
    if class == "HUNTER" then
        key = "HunterPets"
    elseif class == "DEATHKNIGHT" then
        key = "DeathKnightGhoul"
        defaultCast = 46584
    elseif class == "WARLOCK" then
        key = "WarlockPets"
    elseif class == "MAGE" then
        key = "MageWaterElement"
        defaultCast = 31687
    end
    local btn = key and LiteBuff:GetButton(key)
    if not btn then
        return nil, defaultCast, {}
    end

    local icon = btn.icon and btn.icon.icon and btn.icon.icon:GetTexture()
    local cast
    local options = {}
    if btn.spellList then
        for _, data in ipairs(btn.spellList) do
            if data and data.id then
                tinsert(options, data.id)
            end
        end
    end
    if btn.spellList and btn.spellList[btn.index] and btn.spellList[btn.index].id then
        cast = btn.spellList[btn.index].id
    end
    if not cast then
        local attr = btn:GetAttribute("spell1")
        if type(attr) == "number" then
            cast = attr
        end
    end
    if not cast then
        cast = defaultCast
    end
    return icon, cast, options
end

local function MissingEntries()
    local class = UnitClassBase("player")
    if not class then
        return {}
    end

    dataUnknown = false
    local markUnknown = markDataUnknown
    local missing = {}
    local function add(text, icon, cast, options, fixedText)
        if dataUnknown then
            return
        end
        if not options and cast then
            options = { cast }
        end
        tinsert(missing, { text = text, icon = icon or FALLBACK_ICON, cast = cast, options = options, fixedText = fixedText })
    end

    local function PetStateReadable()
        if C_Secrets and C_Secrets.ShouldUnitIdentityBeSecret and C_Secrets.ShouldUnitIdentityBeSecret("pet") then
            markDataUnknown()
            return false
        end
        return true
    end

    if class == "PALADIN" then
        local auras = {32223, 465, 317920}
        local knownAuras = SortByPriority(KnownIDs(auras), {465, 317920, 32223})
        local anyAuraActive = false
        local auraUnknown = false
        for _, id in ipairs(knownAuras) do
            local active = HasForm(id)
            if active == nil then
                auraUnknown = true
            elseif active then
                anyAuraActive = true
                break
            end
        end
        if auraUnknown then
            markUnknown()
        elseif #knownAuras > 0 and not anyAuraActive then
            add("缺少光环(十字军/虔诚/专注)", FirstKnownIcon(knownAuras), knownAuras[1], knownAuras)
        end
        local rites = {
            { skill = 433568, aura = 433550, enchant = 7143 },
            { skill = 433583, aura = 433584, enchant = 7144 },
        }
        local knownRiteSkills = {}
        local anyRiteActive = false
        local riteUnknown = false
        for _, r in ipairs(rites) do
            if IsSpellKnown(r.skill) then
                tinsert(knownRiteSkills, r.skill)
                local a1 = HasAnyBuff({r.aura})
                local a2 = HasAnyBuff({r.skill})
                local e = HasEnchant(r.enchant)
                if a1 == nil or a2 == nil or e == nil then
                    riteUnknown = true
                elseif a1 or a2 or HasBuffByName(SpellName(r.aura)) or HasBuffByName(SpellName(r.skill)) or e then
                    anyRiteActive = true
                end
            end
        end
        if riteUnknown then
            markUnknown()
        elseif #knownRiteSkills > 0 and not anyRiteActive then
            add("缺少铸光者祭礼", GetIcon(knownRiteSkills[1]), knownRiteSkills[1], knownRiteSkills)
        end
    elseif class == "WARRIOR" then
        local has = HasAnyBuff({6673})
        if has == nil then
            markUnknown()
        elseif not has then
            add("缺少" .. SpellName(6673), GetIcon(6673), 6673)
        end
    elseif class == "ROGUE" then
        local lethal = {315584, 8679, 2823, 381664}
        local nonlethal = {3408, 381637, 5761}
        local knownLethal = SortByPriority(KnownIDs(lethal), {381664, 2823, 315584, 8679})
        local knownNonlethal = SortByPriority(KnownIDs(nonlethal), {381637, 5761, 3408})
        local hasLethal = HasAnyBuff(lethal)
        local hasNonlethal = HasAnyBuff(nonlethal)
        if hasLethal == nil or hasNonlethal == nil then
            markUnknown()
        else
            if #knownLethal > 0 and not hasLethal then
                add("缺少伤害性毒药", FirstKnownIcon(knownLethal), knownLethal[1], knownLethal)
            end
            if #knownNonlethal > 0 and not hasNonlethal then
                add("缺少功能毒药", FirstKnownIcon(knownNonlethal), knownNonlethal[1], knownNonlethal)
            end
        end
    elseif class == "DRUID" then
        local has = HasAnyBuff({1126})
        if has == nil then
            markUnknown()
        elseif not has then
            add("缺少" .. SpellName(1126), GetIcon(1126), 1126)
        end
    elseif class == "MAGE" then
        local hasArcane = HasAnyBuff({1459})
        if hasArcane == nil then
            markUnknown()
        elseif not hasArcane then
            add("缺少" .. SpellName(1459), GetIcon(1459), 1459)
        end
        local waterCD = IsSpellOnCooldown(31687)
        if waterCD == nil or not PetStateReadable() then
            markUnknown()
        elseif IsSpellKnown(31687) and not waterCD and (not UnitExists("pet") or UnitIsDead("pet")) then
            local icon, cast, options = GetPetPersistentInfo()
            add("缺失宠物", icon or GetIcon(31687), cast, options, true)
        end
    elseif class == "SHAMAN" then
        local hasSkyfury = HasAnyBuff({462854})
        if hasSkyfury == nil then
            markUnknown()
        elseif not hasSkyfury then
            add("缺少" .. SpellName(462854), GetIcon(462854), 462854)
        end
        local shieldDefs = {
            { cast = 192106, buff = 192106 },
            { cast = 52127, buff = 52127 },
            { cast = 974, buff = 383648 },
        }
        local knownShieldCasts = {}
        for _, def in ipairs(shieldDefs) do
            if IsSpellKnown(def.cast) then
                tinsert(knownShieldCasts, def.cast)
            end
        end
        local need = math.min(2, #knownShieldCasts)
        if need > 0 then
            local presentCount = 0
            local presentBuff = {}
            local shieldUnknown = false
            for _, def in ipairs(shieldDefs) do
                local has = HasAnyBuff({def.buff})
                if has == nil then
                    shieldUnknown = true
                elseif has then
                    presentCount = presentCount + 1
                    presentBuff[def.buff] = true
                end
            end
            if shieldUnknown then
                markUnknown()
            end
            local missingCount = need - presentCount
            if missingCount > 0 then
                local shieldPriority
                if GetCurrentSpecID() == 264 then
                    shieldPriority = {52127, 974, 192106}
                else
                    shieldPriority = {192106, 974, 52127}
                end
                local knownOrdered = SortByPriority(knownShieldCasts, shieldPriority)

                local usedCast = {}
                local function IsCastPresent(cast)
                    for _, def in ipairs(shieldDefs) do
                        if def.cast == cast then
                            return presentBuff[def.buff] or usedCast[cast]
                        end
                    end
                    return false
                end

                for slot = 1, missingCount do
                    local available = {}
                    for _, cast in ipairs(knownOrdered) do
                        if not IsCastPresent(cast) then
                            tinsert(available, cast)
                        end
                    end
                    if #available == 0 then
                        break
                    end

                    local selected = shieldSlotSelections[slot]
                    local selectedStillAvailable = false
                    if selected then
                        for _, cast in ipairs(available) do
                            if cast == selected then
                                selectedStillAvailable = true
                                break
                            end
                        end
                    end
                    if not selectedStillAvailable then
                        selected = available[1]
                    end
                    shieldSlotSelections[slot] = selected
                    usedCast[selected] = true

                    add(format("缺少元素护盾(%d)", slot), GetIcon(selected), selected, available)
                end
            else
                wipe(shieldSlotSelections)
            end
        end
        local eEarth = HasEnchant(6498)
        local eFlame = HasEnchant(5400)
        local eTide = GetCurrentSpecID() == 264 and IsSpellKnown(457481) and HasEnchant(7528) or false
        if eEarth == nil or eFlame == nil or eTide == nil then
            markUnknown()
        else
            if IsSpellKnown(382021) and not eEarth then
                add("缺少大地生命武器", GetIcon(382021), 382021)
            end
            if IsSpellKnown(318038) and not eFlame then
                add("缺少火舌武器", GetIcon(318038), 318038)
            end
            if GetCurrentSpecID() == 264 and IsSpellKnown(457481) and not eTide then
                add("缺少唤潮者的护卫", GetIcon(457481), 457481)
            end
        end
    elseif class == "HUNTER" then
        local specID = GetCurrentSpecID()
        if not PetStateReadable() then
            markUnknown()
        elseif (specID == 253 or specID == 255) and (not UnitExists("pet") or UnitIsDead("pet")) then
            local icon, cast, options = GetPetPersistentInfo()
            add("缺失宠物", icon or 461121, cast, options, true)
        end
    elseif class == "DEATHKNIGHT" then
        local specID = GetCurrentSpecID()
        local ghoulCD = IsSpellOnCooldown(46584)
        if ghoulCD == nil or not PetStateReadable() then
            markUnknown()
        elseif specID == 252 and not ghoulCD and (not UnitExists("pet") or UnitIsDead("pet")) then
            local icon, cast, options = GetPetPersistentInfo()
            add("缺失宠物", icon or 461121, cast, options, true)
        end
        local runeforge = HasRuneforge()
        if runeforge == nil then
            markUnknown()
        elseif not runeforge then
            add("武器缺少符文熔铸", GetIcon(53428), nil, nil, true)
        end
    elseif class == "WARLOCK" then
        if not PetStateReadable() then
            markUnknown()
        elseif not UnitExists("pet") or UnitIsDead("pet") then
            local icon, cast, options = GetPetPersistentInfo()
            add("缺失宠物", icon or 461121, cast, options, true)
        end
    elseif class == "EVOKER" then
        local bronze = {381732, 381741, 381746, 381748, 381749, 381750, 381751, 381752, 381753, 381754, 381756, 381757, 381758}
        local hasBronze = HasAnyBuff(bronze)
        if hasBronze == nil then
            markUnknown()
        elseif not hasBronze then
            add("缺少青铜龙的祝福", FirstKnownIcon(bronze), 364342)
        end
    elseif class == "PRIEST" then
        local hasFortitude = HasAnyBuff({21562})
        if hasFortitude == nil then
            markUnknown()
        elseif not hasFortitude then
            add("缺少" .. SpellName(21562), GetIcon(21562), 21562)
        end
        local knowsShadowform = IsSpellKnown(SHADOWFORM_SPELL_ID)
        local shadow
        if knowsShadowform then
            shadow = HasShadowform()
        end
        if knowsShadowform and shadow == nil then
            markUnknown()
        elseif knowsShadowform and not shadow then
            add("缺少" .. SpellName(SHADOWFORM_SPELL_ID), GetIcon(SHADOWFORM_SPELL_ID), SHADOWFORM_SPELL_ID)
        end
    end

    if dataUnknown then
        return {}
    end
    return missing
end

addon.alertData = {
    GetEntries = MissingEntries,
    SpellName = SpellName,
    GetIcon = GetIcon,
    FallbackIcon = FALLBACK_ICON,
}
