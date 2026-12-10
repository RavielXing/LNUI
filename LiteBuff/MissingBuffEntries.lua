-- 缺失状态提示的检测与数据层: 按职业列出「该缺什么」、判定缺不缺。
local _, addon = ...
local C_Spell = C_Spell
local C_UnitAuras = C_UnitAuras
local C_PaperDollInfo = C_PaperDollInfo
-- 临时附魔接口(12.1.0起): 文档没有secret标记, 暴雪自己(SecureAuraHeader/BuffFrame)也拿"返回nil"当没有临时附魔
local hasTemporaryEnchantAPI = C_PaperDollInfo and C_PaperDollInfo.GetTemporaryEnchantmentInfo
local GetTime = GetTime
local UnitClassBase = UnitClassBase
local UnitExists = UnitExists
local UnitIsDead = UnitIsDead
local IsSpellKnown = addon.IsSpellKnown
local GetSpecialization = addon.GetSpecialization
local GetSpecializationInfo = addon.GetSpecializationInfo
local format = format
local tinsert = tinsert
local wipe = wipe
local FALLBACK_ICON = "Interface\\Icons\\INV_MISC_QUESTIONMARK"
local GRIMOIRE_OF_SACRIFICE, GRIMOIRE_OF_SACRIFICE_BUFF = 108503, 196099 -- 术士牺牲魔典: 天赋 / 献祭后自身buff
local GCD_MAX = 1.5 -- 公共冷却上限(秒): 基础1.5, 急速只会更短
local shieldSlotSelections = {}
-- 数据读不到(受secret保护)时统一标记: 标记后, 同一段检测里的提示都不显示(分段见MissingEntries里的Section)。
-- 由各检测函数在自己返回"未知"时调用, 调用点就不必逐个处理三态
local dataUnknown = false

local function markDataUnknown()
    dataUnknown = true
end

-- 某技能的光环数据是否受secret保护(读不到); 读不到就不能拿它判"缺少"
local function AuraIsProtected(id)
    return C_Secrets and C_Secrets.ShouldSpellAuraBeSecret and C_Secrets.ShouldSpellAuraBeSecret(id)
end

-- 三态: true=有, false=没有, nil=读不到(受保护)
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

-- 有任一id命中就是true; 都没有但存在读不到的返回nil(未知)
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

    -- secret环境下GetAuraDataByIndex会直接报错，名字扫描只在不secret时用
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

-- 一个槽的临时附魔ID: 没有=nil; 读不到时第二个返回值是true
local function SlotTempEnchant(slot)
    local info = C_PaperDollInfo.GetTemporaryEnchantmentInfo(slot)

    if issecretvalue and issecretvalue(info) then
        return nil, true
    end

    if not info then
        return nil
    end

    local id = info.enchantID

    if issecretvalue and issecretvalue(id) then
        return nil, true
    end

    return id
end

-- 主手/副手临时附魔ID; 第三个返回值true=有槽读不到
-- 接口12.1.0起就有(toc只认120105/120107); 万一没有按读不到处理, 不提示
local function GetEnchants()

    if not hasTemporaryEnchantAPI then
        return nil, nil, true
    end

    local mh, mhUnknown = SlotTempEnchant(16)
    local oh, ohUnknown = SlotTempEnchant(17)

    return mh, oh, (mhUnknown or ohUnknown) and true or false
end

-- 三态: true=有该附魔, false=没有, nil=读不到(附魔数据受保护)
local function HasEnchant(id)
    local mh, oh, unknown = GetEnchants()

    if id == mh or id == oh then
        return true
    end

    if unknown then
        markDataUnknown()

        return nil
    end

    return false
end

-- 符文熔铸附魔ID; 临时附魔接口不管它, 符文熔铸在itemString第3段
local RUNEFORGE_ENCHANT_IDS = {
    [3368] = true, -- 堕落十字军符文
    [3370] = true, -- 锋锐之霜符文
    [3847] = true, -- 岩肤石像鬼符文
    [6241] = true, -- 鲜红符文
    [6242] = true, -- 法术防护符文
    [6244] = true, -- 无尽饥渴符文
    [6245] = true, -- 天启符文
}
-- 取武器永久附魔ID(itemString的|Hitem:物品ID:附魔ID:段)
-- 三态: 数字=附魔ID, nil=该槽无武器, false=有武器但附魔段读不到
local function GetWeaponPermanentEnchantID(slot)
    local link = GetInventoryItemLink("player", slot)
    -- 先判secret再判真假: secret值不能拿来做真假判断
    if issecretvalue and type(issecretvalue) == "function" and issecretvalue(link) then
        return false
    end

    if not link then
        return nil
    end

    -- 链接可能带|cnIQn品质前缀, 不能按冒号位置取, 按结构匹配
    -- 没有附魔时这一段是空的(|Hitem:物品ID::...), 按0算; 整段都匹配不上才算读不到
    local enchant = string.match(link, "|Hitem:%d+:(%d*)")

    if not enchant then
        return false
    end

    return tonumber(enchant) or 0
end

-- 三态: true=所有武器都已符文熔铸(或没武器), false=确知缺失, nil=读不到(受保护)
local function HasRuneforge()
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

-- 三态: true=该形态激活, false=未激活, nil=读不到(数据受保护或查不到该形态)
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

-- 暗影形态技能ID与光环ID同为232698; 形态类光环用IsFormActive兜底
-- 三态: true=在形态中, false=不在, nil=读不到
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

-- 三态: true=在CD, false=不在CD, nil=读不到(受保护)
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

        -- 只是公共冷却不算在CD(暴雪冷却管理器同样用not isOnGCD判"真冷却"); 再限1.5秒以内,
        -- isOnGCD要是滞后成true, 真冷却(几十秒)也不会被当成没CD
        if info.isOnGCD and type(duration) == "number" and duration <= GCD_MAX then
            return false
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

    -- 检测函数发现"读不到"时会自己置位(markDataUnknown)。同一职业有几段互不相干的检测时, 段与段之间
    -- 调Section()清一次标记, 只作废读不到的那一段: 比如水元素冷却读不到, 不连累奥术智慧的提示
    dataUnknown = false

    local function Section()
        dataUnknown = false
    end

    local markUnknown = markDataUnknown   -- 分支内主动标记用(可选, 检测函数已自动标记)
    local missing = {}

    local function add(text, icon, cast, options, fixedText, selectionSlot)

        if dataUnknown then
            return
        end

        if not options and cast then
            options = { cast }
        end

        tinsert(missing, { text = text, icon = icon or FALLBACK_ICON, cast = cast, options = options, fixedText = fixedText, selectionSlot = selectionSlot })
    end

    -- 宠物状态能否可靠判定: 受secret保护时读不到,
    -- 此时不提示, 避免拿读不到的数据当"没有宠物"
    local function PetStateReadable()

        if C_Secrets and C_Secrets.ShouldUnitIdentityBeSecret and C_Secrets.ShouldUnitIdentityBeSecret("pet") then
            markDataUnknown()

            return false
        end

        return true
    end

    if class == "PALADIN" then
        local auras = {32223, 465, 317920}
        -- 默认优先虔诚光环，其次专注，最后十字军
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

        Section()
        -- 铸光者祭礼：圣言祭礼/恳求祭礼二选一，只检查已学会的那个
        -- 圣言祭礼附魔7143，恳求祭礼附魔7144；祭礼也可能是技能本身的光环，所以多重检测
        local rites = {
            { skill = 433568, aura = 433550, enchant = 7143 }, -- 圣言祭礼
            { skill = 433583, aura = 433584, enchant = 7144 }, -- 恳求祭礼
        }
        local knownRiteSkills = {}
        local anyRiteActive = false
        local riteUnknown = false

        for _, r in ipairs(rites) do
            if IsSpellKnown(r.skill) then
                tinsert(knownRiteSkills, r.skill)
                local e = HasEnchant(r.enchant)

                if e == true then
                    anyRiteActive = true
                elseif e == false then
                    -- 武器链接可读且没有祭礼附魔: 以它为准, 但光环要是能读就再看一眼
                    -- 光环读不到会置dataUnknown, 这里临时存一下, 别把这条缺失也吞掉
                    local savedUnknown = dataUnknown
                    local a1 = HasAnyBuff({r.aura})
                    local a2 = HasAnyBuff({r.skill})
                    local named = HasBuffByName(SpellName(r.aura)) or HasBuffByName(SpellName(r.skill))
                    dataUnknown = savedUnknown

                    if a1 == true or a2 == true or named then
                        anyRiteActive = true
                    end
                else
                    local a1 = HasAnyBuff({r.aura})
                    local a2 = HasAnyBuff({r.skill})

                    if a1 == true or a2 == true or HasBuffByName(SpellName(r.aura)) or HasBuffByName(SpellName(r.skill)) then
                        anyRiteActive = true
                    else
                        riteUnknown = true
                    end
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
        -- 优先级参考当前版本常见选择：增效/夺命/速效/致伤，萎缩/麻痹/减速
        local knownLethal = SortByPriority(KnownIDs(lethal), {381664, 2823, 315584, 8679})
        local knownNonlethal = SortByPriority(KnownIDs(nonlethal), {381637, 5761, 3408})
        -- 两种毒药是独立的两段: 一种读不到不影响另一种
        local hasLethal = HasAnyBuff(lethal)

        if hasLethal == nil then
            markUnknown()
        elseif #knownLethal > 0 and not hasLethal then
            add("缺少伤害性毒药", FirstKnownIcon(knownLethal), knownLethal[1], knownLethal)
        end

        Section()
        local hasNonlethal = HasAnyBuff(nonlethal)

        if hasNonlethal == nil then
            markUnknown()
        elseif #knownNonlethal > 0 and not hasNonlethal then
            add("缺少功能毒药", FirstKnownIcon(knownNonlethal), knownNonlethal[1], knownNonlethal)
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

        Section()
        -- 水元素: 学会召唤水元素才提示; 召唤有CD, CD中不提示免得点了没反应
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

        Section()
        -- 大地之盾施法用974，检测用被动光环383648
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
                -- 为每个缺失的护盾槽生成一个图标，槽位之间互斥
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
                    add(format("缺少元素护盾(%d)", slot), GetIcon(selected), selected, available, nil, slot)
                end
            else
                wipe(shieldSlotSelections)
            end
        end

        Section()
        local eEarth = HasEnchant(6498)
        local eFlame = HasEnchant(5400)
        local eTide

        if GetCurrentSpecID() == 264 and IsSpellKnown(457481) then
            eTide = HasEnchant(7528)
        else
            eTide = false
        end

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
        -- 亡者复生在CD时不提示缺宠物，免得明知道召不了还一直闪
        local ghoulCD = IsSpellOnCooldown(46584)

        if ghoulCD == nil or not PetStateReadable() then
            markUnknown()
        elseif specID == 252 and not ghoulCD and (not UnitExists("pet") or UnitIsDead("pet")) then
            local icon, cast, options = GetPetPersistentInfo()
            add("缺失宠物", icon or 461121, cast, options, true)
        end

        Section()
        -- 符文熔铸只能在特定区域使用, 所以只提示不给按钮
        local runeforge = HasRuneforge()

        if runeforge == nil then
            markUnknown()
        elseif not runeforge then
            add("武器缺少符文熔铸", GetIcon(53428), nil, nil, true)
        end
    elseif class == "WARLOCK" then
        -- 牺牲魔典(天赋108503)把恶魔献祭成自身buff(196099), 这时没宠物是故意的; 没学这个天赋就不查buff
        local sacrificed = false

        if IsSpellKnown(GRIMOIRE_OF_SACRIFICE) then
            sacrificed = HasBuff(GRIMOIRE_OF_SACRIFICE_BUFF)
        end

        if sacrificed == nil or not PetStateReadable() then
            markUnknown()
        elseif not sacrificed and (not UnitExists("pet") or UnitIsDead("pet")) then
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

        Section()
        -- 暗影形态, 学会才提示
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

    -- 读不到的段在add里已经跳过
    return missing
end

-- 渲染层(MissingBuffAlert.lua)要用的就这几个
addon.alertData = {
    GetEntries = MissingEntries,
    SpellName = SpellName,
    GetIcon = GetIcon,
    FallbackIcon = FALLBACK_ICON,
    -- 提示上滚轮改盾位时写回数据层, 下一个槽的available会重新排重
    SetSelection = function(slot, cast)

        if slot then
            shieldSlotSelections[slot] = cast
        end
    end,
}
