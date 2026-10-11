-- PaperDollBis.lua
-- 角色面板(C键) BiS 侧栏：每个装备槽旁边贴一个该部位 BiS #1 的小图标，
-- 鼠标悬停显示装备 tooltip + 刷取来源(哪个副本/哪个boss/制造/套装转换)，
-- 套装部位点击打开坯子排名；其他部位打开使用率排名。
-- 已收集(身上穿的就是BiS)的部位在图标角上打绿勾。
--
-- 数据复用主面板同一来源：live Companion recs 优先，回退 BisData.bisBySlot。
-- 戒指/饰品双槽合并池(#1/#2 分给两个槽)、武器按该专精 meta 主流形态过滤，
-- 与 TooltipHook.lua 一样镜像 GearInsight.lua 的局部逻辑(那边是 local 拿不到)。
--
-- 挂载：CharacterFrame:HookScript("OnShow") — 不开角色面板零开销。
-- 槽按钮优先按全局名(CharacterHeadSlot 等)取，取不到回退遍历
-- PaperDollItemsFrame 子按钮按 GetID() 匹配(防 12.x 改版改名)。

GearInsight = GearInsight or {}

-- ── i18n (additive, zhCN-safe; mirrors TooltipHook.lua) ──────────────────
-- ⭐ 语言只能从 GearInsight.LOCALE 取（locales/zhCN.lua 里定的唯一真相源）。
-- ⛔别再写 GetLocale()：每个文件各抄一份就会出现“面板英文、大米攻略中文”这种分裂。
local _LOCALE = GearInsight and GearInsight.LOCALE or (GetLocale and GetLocale()) or "enUS"
local function T(key, zh)
    if _LOCALE == "zhCN" then return zh end
    -- 逐级回退：当前语言 -> enUS -> 内联中文。与 GearInsight.lua 里的实现保持一致。
    -- ⛔别写回 `LOC[_LOCALE] or LOC["enUS"]` —— 那是**选表不选值**：
    --   只要 deDE 表存在但缺某个 key，就直接掉回简体中文，而不会先试英文，
    --   德/法/韩客户端会看到「大部分本地语言 + 零星简体中文」。
    -- ⚠繁中例外：缺 key 时回退到**简体**而不是英文（繁简互通，比英文可用）。
    local L = GearInsight.LOC or {}
    local cur = L[_LOCALE]
    if cur and cur[key] then return cur[key] end
    if _LOCALE ~= "zhTW" then
        local en = L["enUS"]
        if en and en[key] then return en[key] end
    end
    return zh
end

-- ── Config ───────────────────────────────────────────────────────────────
-- 可选锚点：槽位按钮四角(内缩1px)，value = { point, ofsX, ofsY }
local ICON_POINTS = {
    TOPRIGHT    = { "TOPRIGHT",    -1, -1 },
    TOPLEFT     = { "TOPLEFT",      1, -1 },
    BOTTOMRIGHT = { "BOTTOMRIGHT", -1,  1 },
    BOTTOMLEFT  = { "BOTTOMLEFT",   1,  1 },
}
GearInsight._paperDollBisPoints = ICON_POINTS   -- expose for settings menu

local function cfg()
    GearInsightDB = GearInsightDB or {}
    local c = GearInsightDB.paperDollBis
    if not c then c = {}; GearInsightDB.paperDollBis = c end
    if c.enabled == nil then c.enabled = true end
    -- 大小/位置可配置(玩家反馈：右上角会挡住其它插件的装等数字)
    if not c.iconSize or c.iconSize < 10 or c.iconSize > 30 then c.iconSize = 16 end
    if not ICON_POINTS[c.iconPos or ""] then c.iconPos = "TOPRIGHT" end
    return c
end
GearInsight._paperDollBisCfg = cfg   -- expose for slash handler

-- ── Slot button resolution ───────────────────────────────────────────────
local SLOT_BUTTON_NAMES = {
    [1]  = "CharacterHeadSlot",   [2]  = "CharacterNeckSlot",
    [3]  = "CharacterShoulderSlot", [15] = "CharacterBackSlot",
    [5]  = "CharacterChestSlot",  [9]  = "CharacterWristSlot",
    [10] = "CharacterHandsSlot",  [6]  = "CharacterWaistSlot",
    [7]  = "CharacterLegsSlot",   [8]  = "CharacterFeetSlot",
    [11] = "CharacterFinger0Slot", [12] = "CharacterFinger1Slot",
    [13] = "CharacterTrinket0Slot", [14] = "CharacterTrinket1Slot",
    [16] = "CharacterMainHandSlot", [17] = "CharacterSecondaryHandSlot",
}
local _btnCache = {}
local function slotButton(slotId)
    local b = _btnCache[slotId]
    if b then return b end
    b = _G[SLOT_BUTTON_NAMES[slotId]]
    if not b then
        -- 12.x 改版兜底：遍历 PaperDollItemsFrame(或 CharacterFrame)子按钮按 GetID 匹配
        local parent = _G["PaperDollItemsFrame"] or _G["PaperDollFrame"] or _G["CharacterFrame"]
        if parent then
            local kids = { parent:GetChildren() }
            for _, k in ipairs(kids) do
                if k.GetID and k:GetID() == slotId and k.GetObjectType
                    and k:GetObjectType() == "Button" then
                    b = k; break
                end
            end
        end
    end
    _btnCache[slotId] = b
    return b
end

-- 图标叠在槽位按钮角落(玩家反馈：放格子旁边会挡住其它信息)。
-- 大小/角落从配置读，每次 refresh 重应用，菜单改完即时生效。
local function applyLayout(ic, btn)
    local c = cfg()
    local p = ICON_POINTS[c.iconPos] or ICON_POINTS.TOPRIGHT
    ic:ClearAllPoints()
    ic:SetPoint(p[1], btn, p[1], p[2], p[3])
    ic:SetSize(c.iconSize, c.iconSize)
    ic._check:SetSize(c.iconSize * 0.75, c.iconSize * 0.75)
end

-- ── BiS pool helpers (mirror GearInsight.lua locals / TooltipHook.mergePool) ──
local PAIR_SLOT = { [11] = 12, [12] = 11, [13] = 14, [14] = 13 }
local WCONF_HASOFF = { ["2h"] = false, ranged = false, titansGrip = true,
    dualWield = true, ["1hShield"] = true, ["1hOff"] = true }
local WCONF_MAINHAND = { ["2h"] = "2h", titansGrip = "2h", ranged = "ranged",
    dualWield = "1h", ["1hShield"] = "1h", ["1hOff"] = "1h" }
local WCONF_OFFHAND = { titansGrip = "2h", dualWield = "offWeapon",
    ["1hShield"] = "shield", ["1hOff"] = "frill" }

-- ⛔ 这里原来有一份 mergePool 抄本，已删：合池请用 GearInsight.MergePairPool。
--   同一份数据各建各的列表正是 2026-09-07「属性页和主面板推荐不同件」的根因。

local function filterByHand(cand, wantHand, altHand)
    if not cand or not wantHand then return cand end
    local out = {}
    for _, e in ipairs(cand) do
        local h = e.handedness
        if (not h) or h == wantHand or (altHand and h == altHand) then out[#out + 1] = e end
    end
    return out
end

-- ── Enchant / gem display helpers (per-slot tooltip extras) ────────────────
local function itemIconTex(id, px)
    if not id then return "" end
    local t = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(id)
    if t and t ~= 0 then px = px or 14; return "|T" .. t .. ":" .. px .. ":" .. px .. "|t " end
    return ""
end

-- 附魔图标：优先配方物品图标，回退烤制的图标名
local function enchIconTex(e)
    if not e then return "" end
    if e.item then local t = itemIconTex(e.item); if t ~= "" then return t end end
    if e.icon and e.icon ~= "" then return "|TInterface\\Icons\\" .. e.icon .. ":14:14|t " end
    return ""
end

-- 附魔名：zhCN 用烤制中文名；其它语言用配方物品的本地化名(真实附魔名)，回退中文名/占位
local function enchName(e)
    if not e then return "" end
    if _LOCALE == "zhCN" and e.nameCn and e.nameCn ~= "" then return e.nameCn end
    if GearInsight.EnchName then
        local n = GearInsight.EnchName(e, "")
        if n ~= "" then return n end
    end
    if e.item then
        local n = (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(e.item))
            or (GetItemInfo and GetItemInfo(e.item))
        if n and n ~= "" then return n end
    end
    if e.nameCn and e.nameCn ~= "" then return e.nameCn end
    return T("PDB_ENCH_SEE_GUIDE", "(见攻略)")
end

local function gemName(g)
    if not g then return "" end
    if _LOCALE == "zhCN" and g.nameCn and g.nameCn ~= "" then return g.nameCn end
    if g.id then
        local n = (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(g.id))
            or (GetItemInfo and GetItemInfo(g.id))
        if n and n ~= "" then return n end
    end
    return g.nameCn or "?"
end

-- 身上该槽位是否有插槽：空槽看 GetItemStats 的 EMPTY_SOCKET_*，已镶嵌看物品链接的宝石位。
-- 只有真有插槽才在该槽提示宝石，避免每个槽位重复刷屏。
local function equippedHasSocket(slotId)
    local link = GetInventoryItemLink and GetInventoryItemLink("player", slotId)
    if not link then return false end
    if C_Item and C_Item.GetItemStats then
        local st = C_Item.GetItemStats(link)
        if st then
            for k, v in pairs(st) do
                if type(k) == "string" and k:find("EMPTY_SOCKET") and (v or 0) > 0 then return true end
            end
        end
    end
    local itemStr = link:match("|Hitem:([%-%d:]+)|h")
    if itemStr then
        -- item:id:enchant:gem1:gem2:gem3:gem4:...  → 跳过 id，看 gem1..gem4
        local _ench, g1, g2, g3, g4 = select(2, strsplit(":", itemStr))
        local function nz(x) local n = tonumber(x); return n and n ~= 0 end
        if nz(g1) or nz(g2) or nz(g3) or nz(g4) then return true end
    end
    return false
end

-- ── Spec data ────────────────────────────────────────────────────────────
local function getSpecBisBySlot()
    local gi = GearInsight
    -- 角色面板每次打开都现读一次。旧快照 / 旧 _slotPlan 会让刚换上或刚升级的同款
    -- 神话套装仍显示推荐图标而不是毕业勾（#164）；Save 同时会做催化物品 ID 归一。
    local snap = gi.SavedVars and gi.SavedVars.Save and gi.SavedVars:Save()
        or (gi.SavedVars and gi.SavedVars.GetLastSnapshot and gi.SavedVars:GetLastSnapshot())
    local class, spec, htal
    if snap then class, spec, htal = snap.class, snap.spec, snap.heroTalent end
    if (not class or not spec) and gi.StatReader then
        local s = gi.StatReader:ReadAll()
        class, spec, htal = s.class, s.spec, s.heroTalent
    end
    local bd = gi.BisData
    local data = bd and bd.GetSpecData and bd:GetSpecData(class, spec, htal)
    -- live Companion recs 优先(和主面板一致)
    local bySlot
    local planOn = gi.BisPlan and data and gi.BisPlan.ActiveFor(data)   -- 「我的方案」优先于实时推荐
    if not planOn and gi.RecsReader and gi.RecsReader.HasFreshRecs and gi.RecsReader:HasFreshRecs() then
        bySlot = gi.RecsReader:GetBisBySlot()
    end
    if not bySlot then bySlot = data and data.bisBySlot end
    return bySlot, data, snap
end

-- 该专精当前场景的 meta 主流武器形态(主面板同款回退：实戴形态读不到就取 meta 最高占比)
local function metaWeaponConfig(data)
    local bd = GearInsight.BisData
    local wTbl = bd and bd.weaponConfig
    local wKey = data and data.className and data.specName
        and (data.className .. "/" .. data.specName)
    local scen = (GearInsightDB and GearInsightDB.usageMode == "mplus") and "mplusHigh" or "raid"
    local wMeta = wTbl and wKey and wTbl[wKey] and (wTbl[wKey][scen] or wTbl[wKey].raid)
    if not wMeta then return nil end
    local best, bestP = nil, -1
    for c, p in pairs(wMeta) do if p > bestP then best, bestP = c, p end end
    return best
end

-- 身上这件的**真实装等**（要读链接，物品 id 读不出升级轨道进度）。
-- 共享的成对槽位决策要用它判「已穿的这件够不够毕业装等」。
local function equippedIlvl(slotId)
    local link = GetInventoryItemLink and GetInventoryItemLink("player", slotId)
    if not link then return 0 end
    if C_Item and C_Item.GetDetailedItemLevelInfo then
        return (C_Item.GetDetailedItemLevelInfo(link)) or 0
    end
    return 0
end

-- 每槽推荐：返回 entry(展示哪件), cands(点击弹前5用), collected(已穿BiS)
local function pickForSlot(slotId, bySlot, wConf, recBySlot, data, snapshot)
    local pairOther = PAIR_SLOT[slotId]
    local eq = snapshot and snapshot.equipped and snapshot.equipped[slotId]
    local eqId = (eq and not eq.empty and eq.itemId) or GetInventoryItemID("player", slotId)
    local eqIlvl = (eq and not eq.empty and eq.ilvl) or equippedIlvl(slotId)

    if pairOther then
        -- ⭐ 挑件决策走主面板**同一个函数** GearInsight.PickPairedSlot。
        -- ⛔⛔ 这里原来抄了一份：合池和「副槽取 #2」都抄到了，但主面板后来按玩家反馈
        --   陆续加的三条规则一条都没跟上 —— 戒指禁止降级推荐、饰品尽量凑一主动一被动、
        --   已穿要达到该件装等才算毕业。结果属性页给的是池子原始 #1/#2（跟 Top5 天然
        --   一致），主面板给的是另一件，玩家看到两处打架（2026-09-07 QQ 群术士报）。
        -- ⛔ 别再把逻辑抄回来，要改规则只改 GearInsight.lua 里那一份。
        local pool = GearInsight.MergePairPool(bySlot[slotId], bySlot[pairOther])
        if not pool or #pool == 0 then return nil end
        local other = snapshot and snapshot.equipped and snapshot.equipped[pairOther]
        local eqOther = (other and not other.empty and other.itemId) or GetInventoryItemID("player", pairOther)
        local recOther = recBySlot and recBySlot[pairOther]   -- 兄弟槽这次已选的件(先处理的槽先记)
        -- 该槽毕业装等：专精底线(护甲 289)与本槽候选里的最高装等取大，与主面板同口径
        local slotGrad = (data and data.graduationItemLevel) or 0
        for _, e in ipairs(pool) do
            if (e.ilvl or 0) > slotGrad then slotGrad = e.ilvl end
        end
        -- 10-08：身上这件被「排除团本」滤掉时的未过滤条目（与主面板同一个函数取）
        local ownRaw = GearInsight.PairedOwnRaw and GearInsight.PairedOwnRaw(pool, eqId,
            snapshot and snapshot.class, snapshot and snapshot.spec, snapshot and snapshot.heroTalent, slotId, pairOther)
        local top, done = GearInsight.PickPairedSlot(
            slotId, pool, eqId, eqIlvl, slotGrad, eqOther, recOther, ownRaw)
        if not top then return nil end
        return top, pool, done and true or false
    end

    if slotId == 16 or slotId == 17 then
        local cand = bySlot[slotId]
        if wConf then
            if slotId == 17 and not WCONF_HASOFF[wConf] then return nil end
            if slotId == 16 then
                cand = filterByHand(cand, WCONF_MAINHAND[wConf])
            else
                local want = WCONF_OFFHAND[wConf]
                cand = filterByHand(cand, want, want == "offWeapon" and "1h" or nil)
            end
        end
        if not cand or #cand == 0 then return nil end
        return cand[1], cand, (eqId ~= nil and eqId == cand[1].itemId)
    end

    local cand = bySlot[slotId]
    if not cand or #cand == 0 then return nil end
    -- ⛔ 「已收集」不能只比 itemId：同款 308 勇士封顶的套装头，主面板判「待提升」，这里却打绿勾说「已收集」
    --    （虔诚 2026-09-14 截图）。主面板算过这一格就以它的结论为准（含装等/轨道封顶/错属性坯子三条规则）。
    local plan = GearInsight._slotPlan and GearInsight._slotPlan[slotId]
    -- 只信与当前装备一致的计划。装备变化后，面板缓存可能仍是上一件的 false 结论。
    local planFresh = plan and plan.eqId == eqId
        and ((plan.eqIlvl or 0) == 0 or eqIlvl == 0 or plan.eqIlvl == eqIlvl)
    if planFresh and plan.topId == cand[1].itemId then
        return cand[1], cand, plan.isComplete and true or false
    end
    return cand[1], cand, (eqId ~= nil and eqId == cand[1].itemId)
end

-- ── Icon widgets ─────────────────────────────────────────────────────────
local icons = {}     -- slotId -> Button

local function ensureIcon(slotId)
    local ic = icons[slotId]
    if ic then return ic end
    local btn = slotButton(slotId)
    if not btn then return nil end
    ic = CreateFrame("Button", nil, btn)
    ic._btn = btn   -- refresh 重应用布局用
    ic:SetFrameLevel(btn:GetFrameLevel() + 5)   -- 压在槽位图标之上
    ic._tex = ic:CreateTexture(nil, "ARTWORK")
    ic._tex:SetAllPoints()
    ic._tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)   -- 裁掉默认图标黑边
    ic._border = ic:CreateTexture(nil, "OVERLAY")
    ic._border:SetPoint("TOPLEFT", -1, 1); ic._border:SetPoint("BOTTOMRIGHT", 1, -1)
    ic._border:SetColorTexture(0, 0, 0, 0.9)
    ic._border:SetDrawLayer("BACKGROUND", -1)
    ic._check = ic:CreateTexture(nil, "OVERLAY")
    ic._check:SetPoint("CENTER")   -- 已收集时图标隐藏只剩绿勾，居中显示
    ic._check:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
    ic._check:Hide()
    -- 「同一件、装等没到」：不是缺件也不是毕业，单独一种态 —— 向上箭头（用户 2026-09-16：
    --   英雄 5/6 的祖尔金处斩技法 vs 神话版，「理论上不能算 BiS，但又不同于没有」）。
    --   绿勾 = 收齐；箭头 = 件对了去升装等/换更高轨道；图标 = 还没这件。
    ic._up = ic:CreateTexture(nil, "OVERLAY")
    ic._up:SetPoint("CENTER")
    if not pcall(ic._up.SetAtlas, ic._up, "bags-greenarrow") then
        ic._up:SetTexture("Interface\\BUTTONS\\UI-MicroStream-Green")
    end
    ic._up:SetVertexColor(1, 0.75, 0.2)   -- 橙色，跟绿勾一眼分开
    ic._up:Hide()
    applyLayout(ic, btn)
    ic:SetScript("OnEnter", function(s)
        local e = s._entry
        if not e then return end
        GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
        -- 角色栏小图标就是“推荐目标”，直接复用主面板的规范目标链接。
        -- 身上实物由原装备槽自己展示，不能在推荐图标里偷换成当前 334 实例。
        if s._previewLink then
            GameTooltip:SetHyperlink(s._previewLink)
        else
            GameTooltip:SetItemByID(e.itemId)
        end
        local firstExtra = GameTooltip:NumLines() + 1
        GameTooltip:AddLine(" ")
        local up = s._upgrade
        if up then
            if up.trackMaxed then
                GameTooltip:AddLine("|A:bags-greenarrow:12:12|a "
                    .. string.format(T("PDB_UP_TRACKMAX", "件对了，但这条轨道 %s 已封顶（%d）—— 要换更高轨道的同款，目标装等 %d"),
                        up.trackMaxed.name or "", up.eqIlvl or 0, up.toIlvl or 0), 1, 0.75, 0.2, true)
            else
                GameTooltip:AddLine("|A:bags-greenarrow:12:12|a "
                    .. string.format(T("PDB_UP_ILVL", "件对了，装等还差：%d → %d，升级或拿更高难度版本"), up.eqIlvl or 0, up.toIlvl or 0), 1, 0.75, 0.2, true)
            end
        elseif s._collected then
            -- ✓ 字符在 zhCN 字体无字形显示为方块，用材质转义(0.34 同款修法)
            GameTooltip:AddLine("|TInterface\\RaidFrame\\ReadyCheck-Ready:12|t "
                .. T("PDB_COLLECTED", "已收集 — 这就是该部位 BiS"), 0.2, 0.9, 0.2)
        end
        -- 套装来源与首选坯子由全局提示展示，不在这里重复两遍。
        if not (e.isTier or e.source == "套装转换" or e.sourceCategory == "tier")
            and not (GearInsight.TooltipHookActive and GearInsight.TooltipHookActive(e.itemId)) then
            if GearInsight.TooltipHook then GearInsight.TooltipHook:InjectSource(GameTooltip, e.itemId, true) end
        end
        -- 本部位最火附魔(逐槽精确：数据按 slotId 区分)
        local ench = s._slotEnch
        if ench and ench[1] then
            local top = ench[1]
            GameTooltip:AddLine("|cFF9299A8" .. T("PDB_BEST_ENCH", "附魔：") .. "|r"
                .. enchIconTex(top) .. "|cFFF2F2F2" .. enchName(top) .. "|r"
                .. string.format("  |cFF8CD98C%.0f%%|r", top.usagePct or 0), 1, 1, 1, true)
            local alt = ench[2]
            if alt and (alt.usagePct or 0) >= 15 then
                GameTooltip:AddLine("|cFF9299A8" .. T("PDB_ALT_ENCH", "备选：") .. "|r" .. enchIconTex(alt)
                    .. "|cFFF2F2F2" .. enchName(alt) .. "|r"
                    .. string.format("  |cFF8CD98C%.0f%%|r", alt.usagePct or 0), 1, 1, 1, true)
            end
        end
        -- 最火宝石(专精级；仅在该槽位确实有插槽时提示)
        local gems = s._gems
        if gems and gems[1] and equippedHasSocket(slotId) then
            local segs = {}
            for i = 1, math.min(#gems, 3) do
                local g = gems[i]
                segs[#segs + 1] = itemIconTex(g.id) .. gemName(g)
                    .. string.format(" |cFF8CD98C%.0f%%|r", g.usagePct or 0)
            end
            GameTooltip:AddLine("|cFF9299A8" .. T("PDB_BEST_GEM", "宝石：") .. "|r"
                .. table.concat(segs, "   "), 1, 1, 1, true)
        end
        if GearInsight.TooltipHook then GearInsight.TooltipHook:StyleLines(GameTooltip, firstExtra) end
        GameTooltip:Show()
    end)
    ic:SetScript("OnLeave", function() GameTooltip:Hide() end)
    ic:SetScript("OnClick", function(s)
        local tierSlot = slotId == 1 or slotId == 3 or slotId == 5 or slotId == 7 or slotId == 10
        if tierSlot and s._tierArmor and GearInsight.ShowTierFiller then
            local e = s._entry or {}
            local isTier = e.isTier or e.sourceCategory == "tier" or e.source == "套装转换"
            local preview = isTier and GearInsight.BisTargetPreview and GearInsight.BisTargetPreview(e, s._specData, slotId)
            local tierItem = isTier and { itemId = e.itemId, ilvl = e.ilvl, name = e.itemName,
                instanceId = e.instanceId, encounterId = e.encounterId, bossName = e.bossName } or nil
            GearInsight:ShowTierFiller(s._tierArmor, slotId, s._slotLabel, nil,
                isTier and ((preview and preview.itemId == e.itemId and preview.bonusIDs) or e.bonusIDs) or nil, isTier and e.stats or nil,
                GearInsight.FillerStatPct and GearInsight.FillerStatPct(s._specData), tierItem, true)
            return
        end
        if s._cands and #s._cands > 0 and GearInsight.ShowSlotTop5 then
            GearInsight:ShowSlotTop5(s._slotLabel, slotId, s._cands)
        end
    end)
    icons[slotId] = ic
    return ic
end

local function hideAll()
    for _, ic in pairs(icons) do ic:Hide() end
end

-- ── Refresh ──────────────────────────────────────────────────────────────
local function refresh()
    if not cfg().enabled then hideAll(); return end
    if not (CharacterFrame and CharacterFrame:IsShown()) then return end
    local bySlot, data, snapshot = getSpecBisBySlot()
    if not bySlot then hideAll(); return end
    local wConf = metaWeaponConfig(data)
    local L = GearInsight.L or {}
    local gr = GearInsight.GearReader

    local recBySlot = {}   -- 本次刷新各槽已选 itemId(配对槽去重用，11/13 先于 12/14 处理)
    for slotId = 1, 17 do
        if slotId ~= 4 then
            local entry, cands, collected = pickForSlot(slotId, bySlot, wConf, recBySlot, data, snapshot)
            if entry then recBySlot[slotId] = entry.itemId end
            local ic = entry and ensureIcon(slotId)
            if ic and entry then
                applyLayout(ic, ic._btn)   -- 大小/位置配置可能刚改过
                local tex = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(entry.itemId)
                    or (GetItemIcon and GetItemIcon(entry.itemId))
                ic._tex:SetTexture(tex or "Interface\\Icons\\INV_Misc_QuestionMark")
                -- 图标可能未缓存：请求加载后由 OnShow 周期下一次 refresh 补上
                if not tex and C_Item and C_Item.RequestLoadItemDataByID then
                    C_Item.RequestLoadItemDataByID(entry.itemId)
                end
                -- 「同一件、装等没到」→ 向上箭头（主面板 _slotPlan 的 upgradeTo / trackMaxed 同口径，⛔别在这另算）
                local plan = GearInsight._slotPlan and GearInsight._slotPlan[slotId]
                local upgrade = nil
                local curEq = snapshot and snapshot.equipped and snapshot.equipped[slotId]
                local curId = (curEq and not curEq.empty and curEq.itemId) or GetInventoryItemID("player", slotId)
                local curIlvl = (curEq and not curEq.empty and curEq.ilvl) or equippedIlvl(slotId)
                local planFresh = plan and plan.eqId == curId
                    and ((plan.eqIlvl or 0) == 0 or curIlvl == 0 or plan.eqIlvl == curIlvl)
                if planFresh and plan.eqId and plan.eqId == entry.itemId and (plan.topIlvl or 0) > 0
                    and (plan.eqIlvl or 0) > 0 and plan.eqIlvl < plan.topIlvl then
                    upgrade = { eqIlvl = plan.eqIlvl, toIlvl = plan.topIlvl, trackMaxed = plan.trackMaxed }
                elseif not planFresh or plan.topId ~= entry.itemId then
                    -- ⛔ _slotPlan 只在主面板渲染时才有：/reload 后没开过主面板它是空的 → 箭头整页消失
                    --    （用户 2026-09-17「向上箭头怎么没了」）。兜底按主面板同一口径就地算：
                    --    目标装等 = 链接带候选 bonusID 的装等（读不到退回数据 ilvl），身上 = 真实链接装等。
                    local eqId = curId
                    if eqId and eqId == entry.itemId then
                        local eqIl = curIlvl
                        local toIl
                        if entry.bonusIDs and #entry.bonusIDs > 0 and C_Item and C_Item.GetDetailedItemLevelInfo and GearInsight.LinkMid then
                            local okI, v = pcall(C_Item.GetDetailedItemLevelInfo, "item:" .. entry.itemId .. GearInsight.LinkMid()
                                .. #entry.bonusIDs .. ":" .. table.concat(entry.bonusIDs, ":"))
                            if okI and v and v > 0 then toIl = v end
                        end
                        toIl = toIl or entry.ilvl or 0
                        if eqIl > 0 and toIl > 0 and eqIl < toIl then
                            upgrade = { eqIlvl = eqIl, toIlvl = toIl }
                        end
                    end
                end
                if upgrade then collected = false end
                -- 已收集：16px 下褪色图标看不清，直接只留绿勾(悬停/点击仍可用)
                local bare = collected or (upgrade ~= nil)
                ic._tex:SetShown(not bare)
                ic._border:SetShown(not bare)
                ic._check:SetShown(collected and true or false)
                ic._up:SetShown(upgrade ~= nil)
                if upgrade then ic._up:SetSize(ic:GetWidth() + 2, ic:GetHeight() + 2) end
                ic._upgrade = upgrade
                ic._entry = entry
                -- 角色栏可在主面板尚未打开时独立刷新；显式传当前专精池，避免
                -- 统一预览器退回实时推荐携带的英雄 6/6（321）原始链接。
                local preview = GearInsight.BisTargetPreview and GearInsight.BisTargetPreview(entry, data, slotId)
                if preview and preview.isFillerPreview and C_Item and C_Item.GetItemIconByID then
                    ic._tex:SetTexture(C_Item.GetItemIconByID(preview.itemId))
                end
                local planLink = planFresh and plan and plan.topId == entry.itemId and plan.topLink
                ic._previewLink = planLink or (preview and preview.link)
                ic._previewIlvl = (planFresh and plan and plan.topId == entry.itemId and plan.topIlvl)
                    or (preview and preview.ilvl) or entry.ilvl
                ic._specData = data
                local class = snapshot and snapshot.class
                if not class and UnitClass then class = select(2, UnitClass("player")) end
                ic._tierArmor = GearInsight.BisData and GearInsight.BisData.classArmor
                    and GearInsight.BisData.classArmor[class]
                ic._cands = cands
                ic._collected = collected
                local slotKey = gr and gr.GetSlotKey and gr:GetSlotKey(slotId)
                ic._slotLabel = (slotKey and L[slotKey]) or ("SLOT" .. slotId)
                -- 最火附魔/宝石数据：附魔逐槽(enchants[slotId])，宝石专精级(全槽共用)
                ic._slotEnch = data and data.enchants and data.enchants[slotId]
                ic._gems = data and data.gems
                ic:Show()
            elseif icons[slotId] then
                icons[slotId]:Hide()
            end
        end
    end
end
GearInsight.RefreshPaperDollBis = refresh   -- expose for slash toggle

-- ── Wiring ───────────────────────────────────────────────────────────────
local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        if CharacterFrame then
            CharacterFrame:HookScript("OnShow", function()
                -- 等一帧：OnShow 时槽按钮布局/装备信息可能还没就绪
                C_Timer.After(0, refresh)
            end)
            ev:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
            ev:RegisterUnitEvent("PLAYER_SPECIALIZATION_CHANGED", "player")
        end
    else
        -- 装备/专精变化：面板开着才刷
        if CharacterFrame and CharacterFrame:IsShown() then refresh() end
    end
end)
