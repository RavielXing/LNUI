-- 血 DK 手法引擎 P3（2026-10-09，docs/blood-dk-rotation-engine-design.md）：事件驱动 + 自己记账 → 规则树 → 提示条。
-- 12.x 战斗中符能 / 冷却 / buff / 血量都是保密值（P0 探针实测），所以：
--   符文 = 直接读；沸点 / 赤色天灾 / 吸血鬼打击可用 / 骨髓发光 = 技能发光事件；
--   符能 = 按施法记账（WCL 回归系数，误差中位 1.6）+ 灵打能不能按（IsSpellUsable）校正；
--   白骨之盾 / 精华 = 脱战时读初值 + 施法记账 + WCL 学的损耗速度；刃舞 / 萨莱因之赐 / 凋零 = 自己计时；
--   单体 / 群体 = 近战范围内进战的敌方姓名板数；首领 = IsEncounterInProgress。
-- 提示条：主推（大图标）+ 备选（概率 ≥ 主推一半才显示）+ 你自己的键帽 + 档位 + 按对率（按的在主推或备选里就算对）。
-- 用法：/girot hud 开 / 关。⛔ 只读、只提示，不代按；⛔ 在 HOLD 里，不进发行包。
local D, TR = GearInsight_BloodRotData, GearInsight_BloodRotTree
if not (D and TR) then return end
local E = {}
GearInsight_BloodRot = E

local SPEC_BLOOD = 250
local ID = { VB = 55233, DS = 49998, HS = 206930, VS = 433895, BB = 50842, DND = 43265, DND2 = 152280, MR = 195182, DC = 195292, DRW = 49028,
             BONE = 195181, ESS = 433925 }
local LABEL_OF = { [ID.DS] = "灵打", [ID.HS] = "心打", [ID.VS] = "心打", [ID.BB] = "血沸", [ID.DND] = "凋零", [ID.DND2] = "凋零",
                   [ID.MR] = "骨髓", [ID.DC] = "抚摩" }
local DS_COST = 45            -- WCL classResources cost 450（十分之一单位）
local DRW_DUR, DND_DUR, ESS_MAX = 12, 10, 7

local S = {}
local function now() return GetTime() end
local function secret(v) return issecretvalue and issecretvalue(v) end

local function reset()
    S.rp, S.bone, S.boneT, S.ess, S.essT = 0, S.bone or 0, now(), S.ess or 0, now()
    S.boil, S.scourge, S.vs, S.debt = 0, 0, 0, 0
    S.drwUntil, S.dndUntil, S.lastDS, S.prev1, S.prev2, S.prevT = 0, 0, -999, "", "", -999
    S.lastTick = now()
    S.shownA, S.shownB, S.hits, S.casts = nil, nil, 0, 0
    -- 教学反馈（10-10 用户「非常粗糙，没有起到很好的教学提示效果」）：每按一下给 ✓ / ✗ + 该按什么；连对数；这一波最常差在哪
    S.shownWhy, S.fb, S.streak, S.miss = nil, nil, 0, {}
end
reset()

-- ── 爆发层（10-09 用户「没有考虑开大招，饰品等情况」）──
--   WCL 40 场大米：符文刃舞每 90 秒（最短 90、中位 93）；刃舞前后 3 秒内 96% 同时用饰品；20 次里 19 次脚下有凋零。
--   战斗中冷却是保密值 → 脱战时读剩余时间，战斗中按自己的施法计时。饰品只认有「使用」效果的。
local DRW_CD = 90
local VB_CD = 25        -- WCL 大米吸血鬼之血间隔：最短 17、中位 28 秒 → 按 25 秒算「又好了」
S.drwReadyAt, S.vbReadyAt = 0, 0
S.trink = {}   -- [13/14] = { spell = 使用效果技能 ID, item = 物品 ID, readyAt = 时刻, cd = 冷却秒数 }
local function cdReadyAt(start, dur)
    if secret(start) or secret(dur) then return nil end
    if start and dur and start > 0 and dur > 1.6 then return start + dur end
    return 0
end
local function readCooldownsOutOfCombat()
    if InCombatLockdown() then return end
    local ok, c = pcall(C_Spell.GetSpellCooldown, ID.DRW)
    if ok and c then local r = cdReadyAt(c.startTime, c.duration); if r then S.drwReadyAt = r end end
    local okv, cv = pcall(C_Spell.GetSpellCooldown, ID.VB)
    if okv and cv then local r = cdReadyAt(cv.startTime, cv.duration); if r then S.vbReadyAt = r end end
    for _, slot in ipairs({ 13, 14 }) do
        local item = GetInventoryItemID("player", slot)
        local _, sp = nil, nil
        if item and C_Item and C_Item.GetItemSpell then _, sp = C_Item.GetItemSpell(item) end
        if item and sp then
            local t = S.trink[slot] or {}
            t.item, t.spell = item, sp
            local okc, st, du = pcall(GetInventoryItemCooldown, "player", slot)
            if okc then
                local r = cdReadyAt(st, du); if r then t.readyAt = r end
                if du and not secret(du) and du > 1.6 then t.cd = du end
            end
            t.readyAt = t.readyAt or 0
            S.trink[slot] = t
        else S.trink[slot] = nil end
    end
end

-- 脱战时 buff 能读：记住骨盾 / 精华层数，进战斗当初值
local function readAurasOutOfCombat()
    if InCombatLockdown() then return end
    for _, k in ipairs({ "BONE", "ESS" }) do
        local ok, a = pcall(C_UnitAuras.GetPlayerAuraBySpellID, ID[k])
        local n, refreshedAt = 0, now()
        if ok and a and not secret(a.applications) then
            n = a.applications or 1
            -- 真实的上次刷新时刻 = 到期时间 − 持续时间（进战斗时「骨盾已过几秒」才准）
            if a.expirationTime and a.duration and not secret(a.expirationTime) and not secret(a.duration) and a.duration > 0 then
                refreshedAt = a.expirationTime - a.duration
            end
        end
        if k == "BONE" then S.bone, S.boneT = n, refreshedAt else S.ess, S.essT = n, refreshedAt end
        if ok and a and a.duration and not secret(a.duration) and a.duration > 0 then
            if k == "BONE" then S.boneDur = a.duration else S.essDur = a.duration end
        end
    end
    readCooldownsOutOfCombat()
    E.ReadCds()
end

-- ── 冷却 / 充能 / 自身 buff / 目标 debuff 记账（10-10 用户「技能层数也要考虑，buff debuff」）──
--   战斗中冷却、充能、buff 全是保密值：脱战时读真实的「最大充能 / 单次冷却时长 / 当前充能」，战斗中按施法扣、按时长回。
--   赤色天灾触发时的凋零是免费的，不扣冷却。冷却 ≥ 60 秒归「大招」轨，< 60 秒归「短冷却」轨（用户 10-10 定）。
ID.IBF, ID.AMS, ID.RT, ID.PLAGUE = 48792, 48707, 194679, 55078
-- 控制轨（10-10 用户「控制技能轨道是不是也可以加上」）：打断 / 昏迷 / 拉 / 群拉 / 嘲讽
ID.MF, ID.ASPHYX, ID.GRIP, ID.GOREF, ID.TAUNT = 47528, 221562, 49576, 108199, 56222
local CD_SPELLS = { ID.BB, ID.DND, ID.VB, ID.RT, ID.IBF, ID.AMS, ID.DRW, ID.MF, ID.ASPHYX, ID.GRIP, ID.GOREF, ID.TAUNT }
local CD_DEFAULT = { [ID.BB] = { 2, 7.5 }, [ID.DND] = { 1, 15 }, [ID.VB] = { 1, VB_CD }, [ID.RT] = { 2, 25 },
                     [ID.IBF] = { 1, 120 }, [ID.AMS] = { 1, 60 }, [ID.DRW] = { 1, DRW_CD },
                     [ID.MF] = { 1, 15 }, [ID.ASPHYX] = { 1, 45 }, [ID.GRIP] = { 1, 25 }, [ID.GOREF] = { 1, 120 }, [ID.TAUNT] = { 1, 8 } }   -- 脱战没读到时的兜底
local BUFF_DUR = { [ID.VB] = 10, [ID.IBF] = 8, [ID.AMS] = 5, [ID.RT] = 4 }                  -- 施法后自身 buff 持续（秒，约）
local CD = {}
S.cd, S.buffUntil = CD, {}
local function cdOf(id)
    local c = CD[id]
    if not c then local d = CD_DEFAULT[id] or { 1, 0 }; c = { max = d[1], dur = d[2], charges = d[1] }; CD[id] = c end
    return c
end
function E.ReadCds()
    if InCombatLockdown() then return end
    for _, id in ipairs(CD_SPELLS) do
        local c = cdOf(id)
        local okc, ch = pcall(C_Spell.GetSpellCharges, id)
        if okc and ch and ch.maxCharges and not secret(ch.maxCharges) and ch.maxCharges > 1 then
            c.max = ch.maxCharges
            if not secret(ch.currentCharges) then c.charges = ch.currentCharges end
            if not secret(ch.cooldownDuration) and (ch.cooldownDuration or 0) > 0 then c.dur = ch.cooldownDuration end
            if not secret(ch.cooldownStartTime) and c.charges < c.max and (ch.cooldownStartTime or 0) > 0 then c.nextAt = ch.cooldownStartTime + c.dur else c.nextAt = nil end
        else
            c.max, c.charges = 1, 1
            local ok, cd = pcall(C_Spell.GetSpellCooldown, id)
            if ok and cd then local r = cdReadyAt(cd.startTime, cd.duration); if r then c.readyAt = r end end
            local okb, base = pcall(GetSpellBaseCooldown, id)
            if okb and base and not secret(base) and base > 1600 and id ~= ID.VB then c.dur = base / 1000 end   -- 吸血鬼之血按 WCL 实际轮转（天赋减 CD）
        end
    end
end
local function cdTick(t)
    for _, c in pairs(CD) do
        if c.max > 1 and c.charges < c.max and c.nextAt and t >= c.nextAt then
            c.charges = c.charges + 1
            c.nextAt = (c.charges < c.max) and (c.nextAt + c.dur) or nil
        end
    end
end
local function cdCast(id, t)
    local c = CD[id] or (CD_DEFAULT[id] and cdOf(id))
    if not c then return end
    if c.max > 1 then
        c.charges = math.max(0, c.charges - 1)
        if not c.nextAt then c.nextAt = t + c.dur end
    else c.readyAt = t + c.dur end
    if BUFF_DUR[id] then S.buffUntil[id] = t + BUFF_DUR[id] end
end
-- 给 HUD：{ left = 冷却剩余秒（有充能时 = 下一层还要几秒）, charges, max, dur }
function E.Cd(id)
    local c = cdOf(id)
    local t = now()
    if c.max > 1 then return { left = (c.charges < c.max and c.nextAt) and math.max(0, c.nextAt - t) or 0, charges = c.charges, max = c.max, dur = c.dur } end
    return { left = math.max(0, (c.readyAt or 0) - t), charges = ((c.readyAt or 0) <= t) and 1 or 0, max = 1, dur = c.dur }
end

local function runesReady()
    local n = 0
    for i = 1, 6 do
        local ok, _, _, ready = pcall(GetRuneCooldown, i)
        if ok and ready == true then n = n + 1 end
    end
    return n
end

-- 周围在打的敌人数（10-09 用户截图：5 个顺劈假人还显示「单体」）：
--   原来只看「心脏打击够不够得着」，但心打键会被吸血鬼打击替换，范围检查拿心打 ID 返回空 → 一只都没数上。
--   血 DK 是坦克：对你有仇恨的敌人 = 这一波拉到的怪；再加「灵魂打击够得着」（灵打不会被替换）兜底。
-- 10-09 第二次截图（一堆木桩前仍是「单体」）：仇恨 / 范围在战斗中很可能是保密值，原来「读不到 = 不算」→ 一只都没数上。
--   现在：已进战的可攻击敌人都算；只有范围检查**明确**说够不着（false / 0）才排除，读不到不排除。
local function plateInfo(u)
    local ok0, cbt = pcall(UnitAffectingCombat, u)
    local ok1, th = pcall(UnitThreatSituation, "player", u)
    local ok2, r = pcall(C_Spell.IsSpellInRange, ID.DS, u)
    -- ⛔ 别写 `ok and r or "err"`：r == false（明确够不着）会被吃成 "err"（Lua and/or 老坑，测试抓到的）
    local function val(ok, v)
        if not ok then return "err" end
        if secret(v) then return "secret" end
        return v
    end
    return { combat = val(ok0, cbt), threat = val(ok1, th), range = val(ok2, r) }
end
-- 手动锁档（10-09 用户「前面四五个木桩为啥还是单体」：自动数怪在战斗中被挡，原因待 /girot tg 查清）：
--   GearInsightDB.bloodModeLock = nil 自动 / "st" 锁单体 / "aoe" 锁群体（按 5 只算）；钉板点档位那行切换
function E.ModeLock() return GearInsightDB and GearInsightDB.bloodModeLock end
function E.CycleModeLock()
    GearInsightDB = GearInsightDB or {}
    local cur = GearInsightDB.bloodModeLock
    GearInsightDB.bloodModeLock = (cur == nil and "st") or (cur == "st" and "aoe") or nil
    S.dirty = true
    return GearInsightDB.bloodModeLock
end
local function targetsNear()
    local lock = E.ModeLock()
    if lock == "st" then return 1 elseif lock == "aoe" then return 5 end
    local n = 0
    -- 10-09 录像：3 个假人仍「单体」—— 12.x 战斗中敌方姓名板框体受保护，GetNamePlates() 拿不到；单位编号 nameplateN 还能查
    for i = 1, 40 do
        local u = "nameplate" .. i
        if UnitExists(u) and UnitCanAttack("player", u) and not UnitIsDead(u) then
            local p = plateInfo(u)
            local engaged = p.combat == true or (p.threat ~= nil and p.threat ~= "err")
            local farAway = p.range == false or p.range == 0
            if engaged and not farAway then n = n + 1 end
        end
    end
    if n == 0 and UnitExists("target") and UnitCanAttack("player", "target") then n = 1 end
    return n
end
-- /girot tg：列出每个姓名板读到的进战 / 仇恨 / 范围，排查「几只怪」数不对
function E.DebugTargets()
    local lines = {}
    -- 10-09 第二段录像：按 nameplateN 单位编号也数不到 → 把每一步都打出来：GetNamePlates 个数、每个编号存不存在、可攻击是不是保密值
    local okN, plates = pcall(C_NamePlate.GetNamePlates)
    local exist = 0
    for i = 1, 40 do local ok, e = pcall(UnitExists, "nameplate" .. i); if ok and e and not secret(e) then exist = exist + 1 end end
    print(string.format("|cffffd200[血 DK 手法]|r 战斗中=%s GetNamePlates=%s 个 · nameplate1~40 存在 %d 个 · 目标可攻击=%s",
        tostring(InCombatLockdown()), okN and plates and tostring(#plates) or "报错", exist, tostring(UnitCanAttack("player", "target"))))
    for i = 1, 40 do
        local u = "nameplate" .. i
        local ok, e = pcall(UnitExists, u)
        if ok and e then
            local okA, att = pcall(UnitCanAttack, "player", u)
            local p = plateInfo(u)
            lines[#lines + 1] = string.format("%s 可攻击=%s 进战=%s 仇恨=%s 范围=%s", u, okA and (secret(att) and "保密" or tostring(att)) or "报错",
                tostring(p.combat), tostring(p.threat), tostring(p.range))
        end
    end
    for _, l in ipairs(lines) do print("  " .. l) end
    local okT, n = pcall(targetsNear)
    print("|cffffd200[血 DK 手法]|r 引擎算出的周围几只 = " .. (okT and tostring(n) or ("报错：" .. tostring(n))))
end

-- 每 0.1 秒：符能自然回复、骨盾损耗；灵打能不能按校正符能
local function tick()
    local t = now()
    local dt = t - (S.lastTick or t)
    S.lastTick = t
    cdTick(t)
    S.rp = math.min(D.RP.max, S.rp + D.RP.regen * dt)
    -- 10-09 录像：打木桩时骨盾不掉，按大米平均每秒掉 0.2 层估算会一路掉到 0 → 一直推「抚摩 · 骨盾快没了」。
    --   改按白骨之盾 30 秒持续时间：30 秒内刷新过就当还在（层数不再按时间扣），超过 30 秒没刷新才当没了
    if S.bone > 0 and (t - (S.boneT or t)) > 30 then S.bone = 0 end
    local ok, usable = pcall(C_Spell.IsSpellUsable, ID.DS)
    if ok and not secret(usable) then
        if usable and S.rp < DS_COST then S.rp = DS_COST
        elseif not usable and S.rp >= DS_COST then S.rp = DS_COST - 1 end
    end
end

local function features()
    local t = now()
    local drw = (t < S.drwUntil) and 1 or 0
    return {
        rp = S.rp, runes = runesReady(), bone = math.floor(S.bone + 0.5), bone_age = S.bone > 0 and (t - S.boneT) or 99,
        ess = S.ess, ess_age = S.ess > 0 and (t - S.essT) or 99,
        boil = S.boil, scourge = S.scourge, vs = S.vs, debt = S.debt, drw = drw, gift = drw, dnd = (t < S.dndUntil) and 1 or 0,
        tg = targetsNear(), boss = (IsEncounterInProgress and IsEncounterInProgress()) and 1 or 0,
        since_ds = math.min(60, t - S.lastDS),
        p1_ds = S.prev1 == "灵打" and 1 or 0, p1_hs = S.prev1 == "心打" and 1 or 0, p1_bb = S.prev1 == "血沸" and 1 or 0,
        p1_dnd = S.prev1 == "凋零" and 1 or 0, p1_mr = (S.prev1 == "骨髓" or S.prev1 == "抚摩") and 1 or 0,
        p2_ds = S.prev2 == "灵打" and 1 or 0, p2_hs = S.prev2 == "心打" and 1 or 0, gcd_since = math.min(10, t - S.prevT),
    }
end
E.Features = features
E.State = S

local function onCast(spellID)
    if secret(spellID) then return end
    S.dirty = true
    local base = (FindBaseSpellByID and FindBaseSpellByID(spellID)) or spellID
    local lab = LABEL_OF[spellID] or LABEL_OF[base]
    local t = now()
    if spellID == ID.DRW or base == ID.DRW then S.drwUntil = t + DRW_DUR; S.drwReadyAt = t + DRW_CD end
    if spellID == ID.VB or base == ID.VB then S.vbReadyAt = t + VB_CD end
    for _, tr in pairs(S.trink) do
        if tr.spell == spellID then tr.readyAt = t + (tr.cd or 120) end
    end
    -- 冷却 / 充能 / 自身 buff 记账；赤色天灾触发的凋零免费（不扣冷却）；血沸给周围上血之疫病（24 秒）
    local cid = (base == ID.DND2) and ID.DND or ((spellID == ID.DND2) and ID.DND or base)
    if not (cid == ID.DND and S.scourge == 1) then cdCast(cid, t) end
    if cid == ID.BB then S.plagueUntil = t + 24 end
    if not lab then return end
    -- 按对率：这一手在刚才显示的主推 / 备选里就算对
    if S.shownA then
        S.casts = S.casts + 1
        if lab == S.shownA or lab == S.shownB then
            S.hits = S.hits + 1; S.streak = S.streak + 1
            S.fb = { t = t, ok = true, lab = lab, alt = (lab ~= S.shownA) }
        else
            S.streak = 0
            S.fb = { t = t, ok = false, got = lab, want = S.shownA, why = S.shownWhy }
            local k = S.shownA .. ">" .. lab
            S.miss[k] = (S.miss[k] or 0) + 1
        end
    end
    if lab == "灵打" then S.rp = math.max(0, S.rp + D.RP.ds); S.lastDS = t
    elseif lab == "心打" then
        S.rp = math.min(D.RP.max, S.rp + ((spellID == ID.VS) and D.RP.vs or D.RP.hs))
        if spellID == ID.VS then S.ess = math.min(ESS_MAX, S.ess + 1); S.essT = t end
    elseif lab == "血沸" then S.rp = math.min(D.RP.max, S.rp + D.RP.bb)
    elseif lab == "凋零" then S.rp = math.min(D.RP.max, S.rp + D.RP.dnd); S.dndUntil = t + DND_DUR
    elseif lab == "骨髓" then S.rp = math.min(D.RP.max, S.rp + D.RP.mr); S.bone = math.min(12, S.bone + 3); S.boneT = t
    elseif lab == "抚摩" then S.rp = math.min(D.RP.max, S.rp + D.RP.dc); S.bone = math.min(12, S.bone + 2); S.boneT = t end
    S.prev2, S.prev1, S.prevT = S.prev1, lab, t
end

local GLOW = { [ID.BB] = "boil", [ID.DND] = "scourge", [ID.DND2] = "scourge", [ID.VS] = "vs", [ID.MR] = "debt" }
local function onGlow(id, on)
    if secret(id) then return end
    S.dirty = true
    local k = GLOW[id]
    if not k then return end
    if k == "debt" then S.debt = on and 10 or 0 else S[k] = on and 1 or 0 end
    if on then S.seen = S.seen or {}; S.seen[k] = true end   -- 10-10 决策 HUD：没有天赋 ID 可查的触发，亮过一次才显示
end

-- ── 提示条 ──────────────────────────────────────────────────────────────
local hud
-- 技能 → 键帽：动作条上直接放的技能，以及宏（10-09 用户「宏没认出来」）：绑了键的宏问游戏它会放哪个技能
local function keyOf(spellID, raw)
    local m = GearInsight.LiveKeyMap and GearInsight.LiveKeyMap()
    if not m then return "" end
    local want = { [spellID] = true }
    if spellID == ID.HS then want[ID.VS] = true end
    if spellID == ID.DND then want[ID.DND2] = true end
    local k
    for id in pairs(want) do k = k or m.spell[id] end
    if not k and GetMacroIndexByName and GetMacroSpell then
        for name, mk in pairs(m.macro or {}) do
            local idx = GetMacroIndexByName(name)
            local ok, sid = pcall(GetMacroSpell, idx)
            if ok and sid and not secret(sid) then
                local base = (FindBaseSpellByID and FindBaseSpellByID(sid)) or sid
                if want[sid] or want[base] then k = mk; break end
            end
        end
    end
    if raw then return k end   -- 10-10 决策 HUD 要原始键名（SHIFT-4），自己缩写成 S4；本地化名「上档键」在数字字体里是方框
    return k and (GetBindingText and GetBindingText(k, "KEY_", true) or k) or "—"
end
E.KeyOf = keyOf
-- 饰品键帽（10-10 截图「饰品的快捷键都没有展示」）：条上直接放的物品 → 那格的键；没有就找正文里 /use 13|14 或物品名的宏
function E.ItemKeyOf(itemID, slot)
    local m = GearInsight.LiveKeyMap and GearInsight.LiveKeyMap()
    if not (m and itemID) then return nil end
    if m.item and m.item[itemID] then return m.item[itemID] end
    local name = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(itemID)
    for mname, k in pairs(m.macro or {}) do
        local idx = GetMacroIndexByName and GetMacroIndexByName(mname)
        local body = idx and idx > 0 and GetMacroInfo and select(3, GetMacroInfo(idx)) or ""
        if body ~= "" and ((slot and body:find("/[^%s]+%s+[^\n]-%f[%d]" .. slot .. "%f[%D]")) or (name and body:find(name, 1, true))) then return k end
    end
    return nil
end   -- 10-10 决策 HUD（BloodHud.lua）用
local keyCache, keyAt = {}, 0

-- 10-09 用户截图「UI优化」：档位文字和主推的百分比叠在一起、键帽太小、没有底板 → 顶栏 / 图标 / 技能名 / 键帽 四层分开
local FONT = STANDARD_TEXT_FONT or "Fonts\\ARKai_T.ttf"
local function text(parent, size, flags)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(FONT, size, flags or "OUTLINE")
    return fs
end

local function icon(parent, size, main)
    local b = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    b:SetSize(size, size)
    b:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = main and 2 or 1 })
    if main then b:SetBackdropBorderColor(0.3, 0.9, 0.45, 1) else b:SetBackdropBorderColor(0.6, 0.6, 0.6, 0.9) end
    b.tex = b:CreateTexture(nil, "ARTWORK")
    b.tex:SetPoint("TOPLEFT", 2, -2); b.tex:SetPoint("BOTTOMRIGHT", -2, 2); b.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    -- 把握度：图标右下角，不再压到上面的档位文字
    b.pct = text(b, main and 12 or 10); b.pct:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -3, 3); b.pct:SetTextColor(0.9, 0.9, 0.9)
    b.name = text(parent, main and 13 or 11, ""); b.name:SetPoint("TOP", b, "BOTTOM", 0, -4); b.name:SetTextColor(0.85, 0.85, 0.85)
    -- 键帽：按键样式的小方块
    b.cap = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    b.cap:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    b.cap:SetBackdropColor(0.12, 0.11, 0.12, 0.95); b.cap:SetBackdropBorderColor(0.55, 0.55, 0.55, 1)
    b.cap:SetPoint("TOP", b.name, "BOTTOM", 0, -3)
    b.key = text(b.cap, main and 20 or 15); b.key:SetPoint("CENTER", b.cap, "CENTER", 0, 0); b.key:SetTextColor(1, 0.82, 0.2)
    -- 触发高亮（10-09 用户「该高亮是不是也得高亮」）：推荐的正好是发光中的技能 → 外圈金光呼吸，和游戏里的技能高亮同一个意思
    b.glow = CreateFrame("Frame", nil, b, "BackdropTemplate")
    b.glow:SetPoint("TOPLEFT", -4, 4); b.glow:SetPoint("BOTTOMRIGHT", 4, -4)
    b.glow:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 3 })
    b.glow:SetBackdropBorderColor(1, 0.82, 0.15, 1)
    local ag = b.glow:CreateAnimationGroup(); ag:SetLooping("BOUNCE")
    local al = ag:CreateAnimation("Alpha"); al:SetFromAlpha(1); al:SetToAlpha(0.25); al:SetDuration(0.45)
    b.glow.ag = ag
    b.glow:Hide()
    return b
end

-- 这个标签现在是不是「触发出来的」（沸点血沸 / 免费凋零 / 吸血鬼打击 / 血债骨髓）
local function procOf(lab)
    return (lab == "血沸" and S.boil == 1) or (lab == "凋零" and S.scourge == 1) or (lab == "心打" and S.vs == 1) or (lab == "骨髓" and S.debt >= 10)
end
local function setGlow(btn, on)
    if on and not btn.glow:IsShown() then btn.glow:Show(); btn.glow.ag:Play()
    elseif not on and btn.glow:IsShown() then btn.glow.ag:Stop(); btn.glow:Hide() end
end

-- 动作条高亮：主推技能所在的按钮外面套一圈绿框（另建一层透明框叠上去，⛔ 不改暴雪按钮本身，战斗中也安全）
local BAR_BUTTONS = {
    { 1, 12, "ActionButton" }, { 61, 72, "MultiBarBottomLeftButton" }, { 49, 60, "MultiBarBottomRightButton" },
    { 25, 36, "MultiBarRightButton" }, { 37, 48, "MultiBarLeftButton" }, { 145, 156, "MultiBar5Button" },
    { 157, 168, "MultiBar6Button" }, { 169, 180, "MultiBar7Button" },
}
local function buttonOfSlot(slot)
    for _, r in ipairs(BAR_BUTTONS) do
        if slot >= r[1] and slot <= r[2] then
            local btn = _G[r[3] .. (slot - r[1] + 1)]
            if btn and btn:IsVisible() then return btn end
        end
    end
end
local barRing
local function markBar(spellID, proc)
    if not barRing then
        barRing = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
        barRing:SetFrameStrata("HIGH")
        barRing:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 3 })
        barRing:Hide()
    end
    local btn
    if spellID and C_ActionBar and C_ActionBar.FindSpellActionButtons then
        local ok, slots = pcall(C_ActionBar.FindSpellActionButtons, spellID)
        for _, sl in ipairs((ok and slots) or {}) do btn = buttonOfSlot(sl); if btn then break end end
    end
    if not btn then barRing:Hide(); return end
    barRing:ClearAllPoints(); barRing:SetPoint("TOPLEFT", btn, "TOPLEFT", -3, 3); barRing:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 3, -3)
    if proc then barRing:SetBackdropBorderColor(1, 0.82, 0.15, 1) else barRing:SetBackdropBorderColor(0.3, 0.95, 0.45, 1) end
    barRing:Show()
end
E.HideBarRing = function() if barRing then barRing:Hide() end end

local function buildHud()
    hud = CreateFrame("Frame", "GearInsightBloodRotHud", UIParent, "BackdropTemplate")
    hud:SetSize(210, 150)
    hud:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
    hud:SetBackdropColor(0.05, 0.04, 0.05, 0.72); hud:SetBackdropBorderColor(0.35, 0.12, 0.15, 0.9)
    local pos = GearInsightDB and GearInsightDB.bloodRotPos
    if pos then hud:SetPoint(pos[1], UIParent, pos[1], pos[2], pos[3]) else hud:SetPoint("CENTER", UIParent, "CENTER", 0, -180) end
    hud:SetMovable(true); hud:EnableMouse(true); hud:RegisterForDrag("LeftButton"); hud:SetClampedToScreen(true)
    hud:SetScript("OnDragStart", hud.StartMoving)
    hud:SetScript("OnDragStop", function(f)
        f:StopMovingOrSizing()
        local p, _, _, x, y = f:GetPoint()
        GearInsightDB = GearInsightDB or {}; GearInsightDB.bloodRotPos = { p, x, y }
    end)
    -- 顶栏：档位（左）+ 按对率（右），和图标之间留空
    hud.mode = text(hud, 13); hud.mode:SetPoint("TOPLEFT", hud, "TOPLEFT", 8, -6); hud.mode:SetTextColor(0.5, 0.78, 1)
    hud.acc = text(hud, 12); hud.acc:SetPoint("TOPRIGHT", hud, "TOPRIGHT", -8, -6); hud.acc:SetTextColor(0.8, 0.8, 0.8)
    hud.a = icon(hud, 56, true); hud.a:SetPoint("TOPLEFT", hud, "TOPLEFT", 22, -26)
    hud.or_ = text(hud, 12, ""); hud.or_:SetPoint("LEFT", hud.a, "RIGHT", 16, 0); hud.or_:SetTextColor(0.6, 0.6, 0.6); hud.or_:SetText("或")
    hud.b = icon(hud, 40, false); hud.b:SetPoint("LEFT", hud.or_, "RIGHT", 14, 0)
    hud:Hide()
end

local SPELL_CN = { ["灵打"] = "灵魂打击", ["心打"] = "心脏打击", ["血沸"] = "血液沸腾", ["凋零"] = "枯萎凋零", ["骨髓"] = "骨髓分裂", ["抚摩"] = "死神的抚摩" }

local function render()
    if not hud then return end
    local x = features()
    local a, pa, b, pb = TR.Predict(D, x)
    S.shownA, S.shownB = a, b
    if now() - keyAt > 2 then keyCache = {}; keyAt = now() end
    local function fill(btn, lab, p)
        local show = lab ~= nil
        btn:SetShown(show); btn.name:SetShown(show); btn.cap:SetShown(show)
        if not show then return end
        local id = D.SPELL[lab]
        if lab == "心打" and S.vs == 1 then id = ID.VS end
        btn.tex:SetTexture(C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(id))
        keyCache[id] = keyCache[id] or keyOf(D.SPELL[lab])
        btn.key:SetText(keyCache[id])
        btn.cap:SetSize(math.max(28, (btn.key:GetStringWidth() or 10) + 14), btn == hud.a and 26 or 21)
        btn.name:SetText((lab == "心打" and S.vs == 1) and "吸血鬼打击" or (SPELL_CN[lab] or lab))
        btn.pct:SetText(string.format("%d%%", math.floor((p or 0) * 100 + 0.5)))
        setGlow(btn, procOf(lab))
    end
    fill(hud.a, a, pa)
    fill(hud.b, b, pb)
    if not a then setGlow(hud.a, false) end
    if not b then setGlow(hud.b, false) end
    -- 动作条上框出主推：触发出来的金框，普通的绿框
    local mainID = a and D.SPELL[a]
    if a == "心打" and S.vs == 1 then mainID = ID.VS end
    markBar(mainID, a and procOf(a))
    hud.or_:SetShown(b ~= nil)
    local tg = x.tg
    local mode = x.boss == 1 and "首领" or (tg <= 1 and "单体" or (tg <= 3 and "顺劈" or "群体"))
    hud.mode:SetText(tg >= 2 and (mode .. " · " .. tg .. " 只") or mode)
    hud.acc:SetText(S.casts > 0 and string.format("按对 %d%%", math.floor(100 * S.hits / S.casts + 0.5)) or "")
end

-- ── 事件 ────────────────────────────────────────────────────────────────
local enabled = false
local f = CreateFrame("Frame")
local function isBlood()
    local i = GetSpecialization and GetSpecialization()
    return i and GetSpecializationInfo(i) == SPEC_BLOOD
end
f:SetScript("OnEvent", function(_, ev, a1, _, a3)
    if ev == "PLAYER_REGEN_DISABLED" then
        local bone, ess, boneT, essT = S.bone, S.ess, S.boneT, S.essT
        reset(); S.bone, S.ess, S.boneT, S.essT = bone, ess, boneT, essT
        if enabled and isBlood() and hud then hud:Show() end
    elseif ev == "PLAYER_REGEN_ENABLED" then
        -- 这一波复盘（钉板上挂 8 秒）：一致率 + 最常差的那一对「该按 X 时按了 Y」
        if S.casts >= 5 then
            local worstK, worstN = nil, 0
            for k, n in pairs(S.miss) do if n > worstN then worstK, worstN = k, n end end
            local want, got   -- ⛔ 别写 `worstK and worstK:match(...)`：and 只留第一个返回值，got 会是 nil
            if worstK then want, got = worstK:match("^(.-)>(.*)$") end
            S.recap = { t = now(), hits = S.hits, casts = S.casts, want = want, got = got, n = worstN }
        end
        if hud and S.casts > 0 then
            print(string.format("|cffffd200[血 DK 手法]|r 这场按对 %d / %d（%d%%）", S.hits, S.casts, math.floor(100 * S.hits / S.casts + 0.5)))
        end
        if hud and not enabled then hud:Hide() end
        E.HideBarRing()
        C_Timer.After(1, readAurasOutOfCombat)
    elseif ev == "UNIT_SPELLCAST_SUCCEEDED" then
        onCast(a3)
        if enabled and hud and hud:IsShown() then render() end
    elseif ev == "PLAYER_ENTERING_WORLD" then C_Timer.After(3, readAurasOutOfCombat)
    elseif ev == "SPELL_ACTIVATION_OVERLAY_GLOW_SHOW" then onGlow(a1, true)
    elseif ev == "SPELL_ACTIVATION_OVERLAY_GLOW_HIDE" then onGlow(a1, false)
    end
end)
f:RegisterEvent("PLAYER_REGEN_DISABLED"); f:RegisterEvent("PLAYER_REGEN_ENABLED"); f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
f:RegisterEvent("SPELL_ACTIVATION_OVERLAY_GLOW_SHOW"); f:RegisterEvent("SPELL_ACTIVATION_OVERLAY_GLOW_HIDE")

-- 引擎常驻（10-09 用户「要能替换或者整合进 键位手法功能里面的框」）：鲜血专精战斗中每 0.1 秒记账，
--   键位手法的钉板（LayoutPage 战术板）通过 E.Recommend() 取「现在该按」+ 备选；独立提示条 /girot hud 只作调试。
C_Timer.NewTicker(0.1, function()
    if not InCombatLockdown() or not isBlood() then return end
    tick()
    if enabled and hud and hud:IsShown() then render() end
end)
-- 脱战时每 2 秒读一次刃舞 / 饰品冷却和骨盾 / 精华（战斗中读不到，进战斗用这份当初值）
C_Timer.NewTicker(2, function()
    if InCombatLockdown() or not isBlood() then return end
    readAurasOutOfCombat()
end)

local function modeOf(x)
    local tg = x.tg
    return x.boss == 1 and "首领" or (tg <= 1 and "单体" or (tg <= 3 and "顺劈" or "群体"))
end

-- 给钉板用：{ a = 主推技能 ID, b = 备选 ID 或 nil, pa, pb, procA, procB, mode = 档位, tg = 周围几只 }；不是鲜血专精返回 nil
-- 10-09 用户截图 50「这个框体会闪动」「不稳定」：钉板每 0.2 秒来要一次，规则里有「距上一手几秒」这种随时间变的量，
--   过阈值主推就来回跳。现在只在有事发生（按了技能 / 发光变了 / 周围几只变了）或距上次 ≥0.5 秒才重算，其余时间给上一次的结果
local recCache, recAt, recTg = nil, 0, -1
function E.Recommend()
    if not E.Enabled() then return nil end
    local tnow0 = now()
    if recCache and not S.dirty and tnow0 - recAt < 0.5 then
        local tg = targetsNear()
        if tg == recTg then return recCache end
    end
    S.dirty = false
    local r0 = E._Recommend()
    recCache, recAt, recTg = r0, tnow0, r0 and r0.tg or -1
    return r0
end
-- 每个技能的资源变化（钉板「消耗 vs 现有」可视化用）：符能 = 门槛 / 产出（WCL 回归取整），符文 = 消耗个数
E.COST = { ["灵打"] = { rp = -45, need = 45 }, ["心打"] = { rp = 17, runes = 1 }, ["骨髓"] = { rp = 19, runes = 2 },
           ["凋零"] = { rp = 4, runes = 1 }, ["血沸"] = { rp = 1 }, ["抚摩"] = { rp = 7 } }
-- 能不能按（10-10 截图：真实符能 31、推算卡在 44 → 推了按不出来的灵打）：
--   灵打 / 心打 / 骨髓 / 凋零 问 IsSpellUsable（战斗中不保密）；血沸 / 凋零再看自己记的充能 / 冷却；赤色天灾时凋零免费
local function usable(lab)
    if lab == "凋零" and S.scourge == 1 then return true end
    local id = (lab == "心打" and S.vs == 1) and ID.VS or D.SPELL[lab]
    if not id then return true end
    local ok, u = pcall(C_Spell.IsSpellUsable, id)
    if ok and u == false and not secret(u) then return false end
    if lab == "血沸" or lab == "凋零" then
        local cd = E.Cd and E.Cd(lab == "血沸" and ID.BB or ID.DND)
        if cd and cd.charges <= 0 and cd.left > 0.3 then return false end
    end
    return true
end
E.Usable = usable
function E._Recommend()
    local x = features()
    local a, pa, b, pb = TR.Predict(D, x)
    if not a then return nil end
    -- 规则表的首选按不出来 → 按叶子概率往下找第一个能按的（理由前面写清楚「X 按不了」）
    local blocked
    if not usable(a) or (b and not usable(b)) then
        local leaf = TR.Leaf(D, x)
        local order = {}
        for i, p in ipairs(leaf and leaf.p or {}) do order[#order + 1] = { lab = D.LABELS[i], p = p } end
        table.sort(order, function(u, v) return u.p > v.p end)
        local na, npa, nb, npb
        for _, o in ipairs(order) do
            if usable(o.lab) then
                if not na then na, npa = o.lab, o.p elseif not nb then nb, npb = o.lab, o.p; break end
            end
        end
        if na and na ~= a then blocked = a end
        if na then
            a, pa = na, npa
            if nb and npb >= npa * 0.5 then b, pb = nb, npb else b, pb = nil, 0 end
        end
    end
    if not (enabled and hud and hud:IsShown()) then S.shownA, S.shownB, S.shownWhy = a, b, E.Why(a, x) end   -- 按对率按钉板显示的算
    local function idOf(lab)
        if not lab then return nil end
        if lab == "心打" and S.vs == 1 then return ID.VS end
        return D.SPELL[lab]
    end
    local r = { a = idOf(a), b = idOf(b), pa = pa, pb = pb, procA = procOf(a), procB = b and procOf(b) or false,
                mode = modeOf(x), tg = x.tg, labA = a, labB = b, whyA = E.Why(a, x), whyB = b and E.Why(b, x) or nil,
                keyA = E.WhyKey(a, x),
                cost = E.COST[a], blocked = blocked,
                basis = E.Basis(x, 3),          -- 依据：这次走过的规则分支里最靠根的 3 条
                -- 钉板「为什么」可视化用的记账值（符能是推算值，误差中位 1.6；骨盾按 30 秒持续时间估）
                st = { rp = x.rp, rpMax = D.RP.max, runes = x.runes, bone = x.bone, boneAge = x.bone_age, dnd = x.dnd, ess = x.ess, prev = S.prev1 } }
    if blocked then r.whyA = blocked .. (blocked == "灵打" and "符能不够" or "现在按不了") .. " · " .. (r.whyA or "") end
    if r.cost and a == "凋零" and S.scourge == 1 then r.cost = { rp = 4 } end   -- 赤色天灾：免费，不吃符文
    -- 触发的 buff + 一句话（10-09 用户「如果提示到了的话，就展示触发的 BUFF 以及 BUFF 的概括文字」）
    if r.procA and E.PROC_BUFF[a] then r.buff = E.PROC_BUFF[a] end
    -- 减伤（10-09 用户「减伤提示也加上」）：WCL 大米顶尖血 DK 吸血鬼之血每分钟 1.8 次、中位间隔 28 秒、拉怪瞬间开的只占 6%
    --   → 不是「拉怪开」，是「一好就开、保持覆盖」；在打（首领或 ≥2 只）且我们计时好了就亮
    local tnow = now()
    if InCombatLockdown() and tnow >= (S.vbReadyAt or 0) and (x.boss == 1 or x.tg >= 2) then
        r.def = { id = ID.VB, why = "吸血鬼之血好了：顶尖玩家一好就开，保持覆盖（约每 28 秒）" }
    end
    -- 爆发：刃舞好了 + （首领战 或 周围 ≥3 只）→ 没凋零先铺凋零；有凋零先饰品、再刃舞。原来的推荐挪到备选
    local t = now()
    if InCombatLockdown() and t >= (S.drwReadyAt or 0) and (x.boss == 1 or x.tg >= 3) then
        local rot = r.a
        if x.dnd == 0 then
            r.a, r.labA, r.note = D.SPELL["凋零"], "凋零", "先铺凋零再开刃舞"
        else
            local trinket
            local tslot
            for sl, tr in pairs(S.trink) do if t >= (tr.readyAt or 0) then trinket, tslot = tr, sl; break end end
            if trinket then r.a, r.labA, r.note = trinket.spell, "饰品", "爆发：饰品后开刃舞"; r.trinketItem, r.trinketSlot = trinket.item, tslot   -- 10-10 截图：主推饰品没键帽 → HUD 按物品 / 宏找键
            else r.a, r.labA, r.note = ID.DRW, "刃舞", "爆发：开刃舞" end
        end
        r.b, r.labB, r.pb = (rot ~= r.a) and rot or nil, (rot ~= r.a) and a or nil, pa
        r.whyB, r.whyA = r.labB and E.Why(a, x) or nil, r.note
        r.procA, r.burst = true, true
        r.keyA = (r.labA == "凋零") and "dnd" or "burst"
    end
    return r
end
-- 钉板反馈：最近一次出手的对错（2.5 秒内有效）、连对数、上一波复盘（8 秒内有效）
function E.Feedback()
    local t = now()
    local fb = S.fb and (t - S.fb.t) < 2.5 and S.fb or nil
    local rc = S.recap and (t - S.recap.t) < 8 and not InCombatLockdown() and S.recap or nil
    return fb, S.streak or 0, rc
end
function E.Accuracy() return S.hits, S.casts end
-- 输出理念（10-09 用户「把输出的理念教学给用户」）：手法页「教练解读」在选 GI 顶尖手法时换成这 8 条，数字都来自 WCL 大米 40 场
E.TEACH_TITLE = "输出理念 · 血 DK 大米（GI 顶尖手法）"
E.TEACH_SRC = "依据：WCL 大米 +22/+23 排名最前的 40 场血 DK + SimC 官方优先级 + Icy Veins / Method + B站 / 抖音教程"
E.TEACH = {
    { "节奏是核心", "灵打之后接一两下心打，再灵打。高手每分钟约 18 次灵打——它主要是倾泻符能打伤害，不是等掉血才按。" },
    { "符能别溢出", "符能快满（95 以上）就灵打；心打、骨髓分裂都会攒符能，满了再攒就是浪费。" },
    { "发光就按", "凋零发光（赤色天灾）→ 铺免费凋零；血沸发光（沸点）→ 血沸；心打键变吸血鬼打击 → 按它。" },
    { "凋零在大米里常驻", "两只以上怪、脚下没凋零就铺。高手一场 115 次凋零里有 45 次是自己补的，不全靠触发。" },
    { "白骨之盾别断", "它持续 30 秒，快到时间用骨髓分裂补；平时 8～12 层就够，补得太勤是浪费符文。" },
    { "每 90 秒爆发一次", "先铺凋零 → 饰品 → 符文刃舞。刃舞期间只打吸血鬼打击和灵打（高手刃舞里心打 0 次）。" },
    { "吸血鬼之血一好就开", "高手大约每 28 秒开一次，保持覆盖，不是留到残血才开。" },
    { "鲜血女王精华叠满", "吸血鬼打击会叠精华，保持 7 层；开刃舞前最好已经是 7 层。" },
}

-- 推荐的正好是触发出来的技能时，钉板理由下面多一行：buff 图标 + 名字 + 一句话（数字出自 B 站 / 抖音血 DK 教程，见 docs/blood-dk-rotation-engine-design.md）
E.PROC_BUFF = {   -- 10-09 截图 52：原来一行写不下伸出框外 → 压到十个字左右，名字只写 buff 名
    ["血沸"] = { id = 1265968, name = "沸点", text = "伤害 +50%，3 秒后再放一次" },
    ["凋零"] = { id = 81141, name = "赤色天灾", text = "免费凋零，不等冷却" },
    ["心打"] = { id = 433899, name = "吸血鬼打击", text = "回血，叠鲜血女王精华" },
    ["骨髓"] = { id = 1310372, name = "血债满层", text = "吃满套装加成" },
}
-- 手法页「用到的技能」那一排：选了 GI 顶尖手法时列这些（循环 + 爆发 + 减伤 + 有使用效果的饰品），不列暴雪官方循环表
function E.SpellList()
    local out = { ID.DS, ID.HS, ID.BB, ID.DND, ID.MR, ID.DC, ID.DRW, ID.VB }
    for _, slot in ipairs({ 13, 14 }) do local tr = S.trink[slot]; if tr and tr.spell then out[#out + 1] = tr.spell end end
    return out
end

-- 推荐理由（10-09 用户「这些规则如何能够给用户可视化感知到选择？而不是就或」）：
--   用规则表里最关键的特征（WCL 决策树重要度：上一手灵打 > 上上手 > 符能 > 赤色天灾 > 上一手心打 > 沸点 > 血债 > 周围怪数）
--   说一句人话，和流程图的说法一致
-- 理由对应钉板上哪一块状态（钉板把它点亮）：rp_hi 符能溢出线 / rp 符能 45 线 / rhythm 节奏 / proc 技能发光 / dnd 脚下凋零 / bone 骨盾 / tg 怪数
--   ⛔ 分支必须和 E.Why 一一对应，改一个就改另一个
function E.WhyKey(lab, x)
    if not lab or not x then return nil end
    if lab == "灵打" then
        if x.rp >= 95 then return "rp_hi" end
        if x.p1_ds == 0 and x.since_ds > 2 then return "rhythm" end
        return "rp"
    elseif lab == "心打" then
        if x.vs == 1 then return "proc" end
        if x.p1_ds == 1 then return "rhythm" end
        return "rp"
    elseif lab == "血沸" then
        if x.boil == 1 then return "proc" end
        if x.tg >= 2 then return "tg" end
        return nil
    elseif lab == "凋零" then
        if x.scourge == 1 then return "proc" end
        return "dnd"
    elseif lab == "骨髓" then
        if x.debt >= 10 then return "proc" end
        return "bone"
    elseif lab == "抚摩" then
        return "bone"
    end
    return nil
end
-- 依据（10-10 用户「分支当中有判断且战斗中拿得到的，都要显示出来，以相当的文字告诉用户」）：
--   规则树这次走过的分支 → 人话。on = 「有 / 够 / 是」那一边（HUD 点亮），off = 「没有 / 不够 / 不是」（HUD 暗显，也是依据）。
--   track = 对应 HUD 哪条轨道（决策 / 资源 / 触发 / 首领与怪数），HUD 同时点亮那条轨道的标题。
-- 10-10 直播用户反馈「上一下 / 上上下」读着像方向键 → p1 = 刚才那一下，p2 = 再往前一下；两条同一技能同向时 E.Basis 合并成「连着两下」
local PREV_NAME = { p1_ds = { 1, "灵打" }, p1_hs = { 1, "心打" }, p1_bb = { 1, "血沸" }, p1_dnd = { 1, "凋零" },
                    p1_mr = { 1, "骨髓 / 抚摩" }, p2_ds = { 2, "灵打" }, p2_hs = { 2, "心打" } }
local FLAG = { boil = { "沸点触发", "沸点没触发", "触发" }, scourge = { "赤色天灾触发", "赤色天灾没触发", "触发" },
               vs = { "吸血鬼打击亮了", "吸血鬼打击没亮", "触发" }, drw = { "刃舞中", "不在刃舞", "大招" },
               gift = { "刃舞中", "不在刃舞", "大招" }, dnd = { "脚下有凋零", "脚下没凋零", "触发" }, boss = { "首领战", "不是首领战", "怪数" } }
local function ceil(v) return math.floor(v) + 1 end
local function stepText(s)
    local f, th, le = s.feat, s.th, s.le
    if PREV_NAME[f] then
        local p = PREV_NAME[f]
        if p[1] == 1 then return le and ("刚才没按" .. p[2]) or ("刚按过" .. p[2]), not le, "决策" end
        return le and ("再往前一下没按" .. p[2]) or ("再往前一下按了" .. p[2]), not le, "决策"
    end
    if FLAG[f] then local p = FLAG[f]; return le and p[2] or p[1], not le, p[3] end
    if f == "rp" then return le and ("符能不到 " .. ceil(th)) or ("符能 " .. ceil(th) .. " 以上"), not le, "资源" end
    if f == "runes" then return le and ("符文不超过 " .. math.floor(th) .. " 个") or ("符文 " .. ceil(th) .. " 个以上"), not le, "资源" end
    if f == "bone" then return le and ("骨盾不超过 " .. math.floor(th) .. " 层") or ("骨盾 " .. ceil(th) .. " 层以上"), not le, "触发" end
    if f == "bone_age" then return le and ("骨盾刷新不到 " .. ceil(th) .. " 秒") or ("骨盾 " .. math.floor(th) .. " 秒没刷新"), not le, "触发" end
    if f == "ess" then return le and ("精华不超过 " .. math.floor(th) .. " 层") or ("精华 " .. ceil(th) .. " 层以上"), not le, "触发" end
    if f == "ess_age" then return le and ("精华刷新不到 " .. ceil(th) .. " 秒") or ("精华 " .. math.floor(th) .. " 秒没刷新"), not le, "触发" end
    if f == "debt" then return (th >= 5) and (le and "血债没满" or "血债满层") or (le and "没有血债" or "有血债"), not le, "触发" end
    if f == "tg" then return le and ("周围不超过 " .. math.floor(th) .. " 只") or ("周围 " .. ceil(th) .. " 只以上"), not le, "怪数" end
    if f == "since_ds" then return le and ("距上次灵打不到 " .. string.format("%.1f", th) .. " 秒") or ("距上次灵打超过 " .. string.format("%.1f", th) .. " 秒"), not le, "决策" end
    if f == "gcd_since" then return le and ("上一下刚按完") or ("上一下已过 " .. string.format("%.1f", th) .. " 秒"), not le, "决策" end
    return f, not le, "决策"
end
-- 返回最多 n 条（默认 3，用户 10-10 定）：靠根的分支最关键
function E.Basis(x, n)
    local path = TR.Path and TR.Path(D, x) or {}
    table.sort(path, function(a, b) return a.depth < b.depth end)
    -- 「刚才」和「再往前一下」说的是同一个技能、同一个方向 → 合并成一条「连着两下…」
    local byFeat = {}
    for _, s in ipairs(path) do byFeat[s.feat] = s end
    local merged = {}
    for _, pair in ipairs({ { "p1_ds", "p2_ds", "灵打" }, { "p1_hs", "p2_hs", "心打" } }) do
        local a, b = byFeat[pair[1]], byFeat[pair[2]]
        if a and b and a.le == b.le then merged[pair[1]] = a.le and ("连着两下没按" .. pair[3]) or ("连着两下都按了" .. pair[3]); merged[pair[2]] = false end
    end
    local out = {}
    for _, s in ipairs(path) do
        if #out >= (n or 3) then break end
        if merged[s.feat] ~= false then
            local text, on, track = stepText(s)
            if merged[s.feat] then text = merged[s.feat] end
            out[#out + 1] = { text = text, on = on, track = track, feat = s.feat }
        end
    end
    return out
end

-- 给 HUD 的全部轨道数据（一次取齐，HUD 不碰游戏接口之外的记账）
function E.Tracks()
    local t = now()
    local runes = {}
    for i = 1, 6 do
        local ok, st, du, ready = pcall(GetRuneCooldown, i)
        local r = { ready = (ok and ready == true) or false, frac = 0 }
        if ok and not r.ready and st and du and not secret(st) and not secret(du) and du > 0 then r.frac = math.max(0, math.min(1, (t - st) / du)) end
        runes[i] = r
    end
    table.sort(runes, function(a, b) if a.ready ~= b.ready then return a.ready end; return a.frac > b.frac end)
    local function left(untilT) return math.max(0, (untilT or 0) - t) end
    local boneDur = S.boneDur or 30
    return {
        rp = S.rp, rpMax = D.RP.max, runes = runes,
        procs = { { id = 1265968, key = "boil", name = "沸点", on = S.boil == 1 }, { id = 81141, key = "scourge", name = "赤色天灾", on = S.scourge == 1 },
                  { id = 433899, key = "vs", name = "吸血鬼打击", on = S.vs == 1 }, { id = 1310372, key = "debt", name = "血债", on = S.debt >= 10 } },
        buffs = { { id = ID.BONE, name = "骨盾", stacks = math.floor(S.bone + 0.5), left = S.bone > 0 and left(S.boneT + boneDur) or 0, est = true },
                  { id = ID.ESS, name = "精华", stacks = S.ess, max = ESS_MAX, left = S.ess > 0 and left(S.essT + (S.essDur or 20)) or 0, est = true },
                  { id = ID.DND, name = "凋零", left = left(S.dndUntil) },
                  { id = ID.DRW, name = "刃舞", left = left(S.drwUntil) },
                  { id = ID.VB, name = "吸血鬼之血", left = left(S.buffUntil[ID.VB]) },
                  { id = ID.IBF, name = "冰封之韧", left = left(S.buffUntil[ID.IBF]) },
                  { id = ID.AMS, name = "反魔法护罩", left = left(S.buffUntil[ID.AMS]) } },
        debuffs = { { id = ID.PLAGUE, name = "血之疫病", left = left(S.plagueUntil), note = "最近一次血沸打到的怪" } },
        cds = { ID.BB, ID.DND, ID.VB, ID.RT, ID.DRW },        -- HUD 按冷却时长分「短冷却 / 大招」两轨
        defs = { ID.VB, ID.RT, ID.IBF, ID.AMS },
        ctrl = { ID.MF, ID.ASPHYX, ID.GRIP, ID.GOREF, ID.TAUNT },
        interrupt = E.TargetInterruptible and E.TargetInterruptible() or false,
        trinkets = S.trink,
        dndFree = S.scourge == 1,
    }
end
-- 目标在读条且能打断吗：12.x 战斗中敌方施法信息可能是保密值 → 读不到就当「不知道」（false），不乱提示
function E.TargetInterruptible()
    if not UnitCastingInfo then return false end
    local function chk(fn)
        local ok, name, _, _, _, _, _, _, notInt = pcall(fn, "target")
        if not ok or not name or secret(name) or secret(notInt) then return false end
        return notInt == false
    end
    return chk(UnitCastingInfo) or (UnitChannelInfo and (function()
        local ok, name, _, _, _, _, _, notInt = pcall(UnitChannelInfo, "target")
        if not ok or not name or secret(name) or secret(notInt) then return false end
        return notInt == false
    end)()) or false
end
function E.Why(lab, x)
    -- 10-09 截图 50：理由太长把钉板撑宽，且技能名上面已经写了 → 只说「为什么」，几个字
    if not lab or not x then return nil end
    if lab == "灵打" then
        if x.rp >= 95 then return "符能快满，防溢出" end
        if x.p1_ds == 0 and x.since_ds > 2 then return "该泄符能了" end
        return "符能够了"
    elseif lab == "心打" then
        if x.vs == 1 then return "吸血鬼打击亮了" end
        if x.p1_ds == 1 then return "刚灵打过，攒符能" end
        if x.rp < 45 then return "符能不够，先攒" end
        return "攒符能"
    elseif lab == "血沸" then
        if x.boil == 1 then return "沸点触发" end
        if x.tg >= 2 then return "多目标上疫病" end
        return "别攒满充能"
    elseif lab == "凋零" then
        if x.scourge == 1 then return "赤色天灾：免费" end
        if x.dnd == 0 then return "脚下没凋零" end
        return "铺凋零"
    elseif lab == "骨髓" then
        if x.debt >= 10 then return "血债满层" end
        return "骨盾少了"
    elseif lab == "抚摩" then
        return "骨盾快没了"
    end
    return nil
end
-- 当前专精有没有 GI 顶尖手法规则（目前只有鲜血大米）；玩家在手法页选了「暴雪官方助手」时钉板 / 手法页都不用它
-- 0.96.0 首发只对简体中文客户端开放；10-10 晚 core/BloodLocale.lua 做完英文 / 繁体翻译 → 所有客户端都开放
function E.Available() return isBlood() end
-- 循环来源（10-09 用户「下面列出来相关的算法和信息，然后可以选择…并且可以记忆」）：按专精记在 GearInsightDB.rotEngineBySpec[specID]，
--   "gi_mplus" = GI 顶尖手法 · 大米（默认）/ "blizzard" = 暴雪官方助手；团本版制作中
function E.Choice(specID)
    local t = GearInsightDB and GearInsightDB.rotEngineBySpec
    local v = t and specID and t[specID]
    if v then return v end
    if GearInsightDB and GearInsightDB.rotEngine == "blizzard" then return "blizzard" end   -- 兼容前一版的总开关
    return E.Available() and "gi_mplus" or "blizzard"
end
function E.SetChoice(specID, v)
    GearInsightDB = GearInsightDB or {}
    GearInsightDB.rotEngineBySpec = GearInsightDB.rotEngineBySpec or {}
    if specID then GearInsightDB.rotEngineBySpec[specID] = v end
end
function E.Enabled() return isBlood() and E.Choice(SPEC_BLOOD) == "gi_mplus" end
E.SOURCES = {
    -- 10-09 用户截图「蓝色字体看不懂」：原来写「第一格一致 64%，前两格 83%（留出 8 场考试）」全是建模术语 → 改成玩家读得懂的话
    { key = "gi_mplus", title = "GI 顶尖手法 · 大米",
      desc = "照着 40 场 +22/+23 大米里排名最前的血 DK 学的。判断依据：你上一下按了什么、符能多少、技能有没有发光、身边几只怪；大招和饰品一起开，吸血鬼之血一好就提醒",
      stat = "有多准：拿另外 8 场没学过的大米来对，主推和高手当时按的一样的有 64%；加上「或」后面那个备选，有 83% 能对上（高手之间本来就不完全一样）" },
    { key = "gi_raid", title = "GI 顶尖手法 · 团本", soon = true,
      desc = "学自 WCL 陵寝哨兵史诗第一（不屈之傲）· 制作中，还没上线" },
}
E.TITLE = "GI 顶尖手法"
E.SOURCE = "学自 WCL 顶尖血 DK · 大米"

function E.Toggle()
    enabled = not enabled
    if enabled and not hud then buildHud() end
    if enabled then
        readAurasOutOfCombat()
        if hud then hud:SetShown(isBlood()); render() end
        print("|cffffd200[血 DK 手法]|r 调试提示条已开（平时看键位手法的钉板就行）：拖动可移位，/girot hud 关闭。" .. (isBlood() and "" or " 当前不是鲜血专精，切到鲜血后生效。"))
    else
        if hud then hud:Hide() end
        E.HideBarRing()
        print("|cffffd200[血 DK 手法]|r 调试提示条已关。")
    end
end
