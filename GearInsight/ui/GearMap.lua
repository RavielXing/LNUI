-- ui/GearMap.lua —— 「装备图」：把「下一步建议」从一维列表改成暴雪角色面板那样的两列格子（2026-09-05）
--
-- 用户拍板：以暴雪原生角色栏位的排布为中心，每个格子外侧一个箭头指向它该换的 BiS 件，
-- BiS 件旁边再挂两个小方格：推荐宝石 / 推荐附魔（用颜色标你身上到没到位）。
-- 两列中间放属性达成度条（原来在面板顶部的那四条，整块挪进来）。
-- 起因：需求台账 #2（那年八月：「密密麻麻挤在一块比较难看」）。
--
-- ⛔ 这里**不做任何决策**。每个槽「该换什么 / 是否毕业 / 套装坯子是谁」全部来自
--    GearInsight.lua RefreshPanel 里那 500 行既有逻辑算完后存进 self._slotPlan 的结论
--    —— 本文件只负责把结论画成格子。⛔ 别在这里重新判断毕业或重新挑候选，
--    那样面板和悬浮/弹窗会出现第三种答案（dev-notes/same-data-three-renderers-diverge）。
--
-- 切换：GearInsightDB.gearView = "map"（默认）| "list"（旧列表，过渡一两个版本后删）。

GearInsight = GearInsight or {}
local _LOCALE = GearInsight and GearInsight.LOCALE or (GetLocale and GetLocale()) or "enUS"
local function T(key, zh)
    if _LOCALE == "zhCN" then return zh end
    local L = GearInsight.LOC or {}
    local cur = L[_LOCALE]
    if cur and cur[key] then return cur[key] end
    if _LOCALE ~= "zhTW" then
        local en = L["enUS"]
        if en and en[key] then return en[key] end
    end
    return zh
end

-- ── 布局常量 ───────────────────────────────────────────────────────────
-- 2026-09-05 用户：「窗口是不是还可以宽一点，图片能放大，间距能有一些，现在太挤」
-- → 装备图模式把主面板从 520 加宽到 MAP_PANEL_W，格子 32→40、小格 12→16、行距 44→54。
-- ⛔ 加宽只在 map 模式生效，切回「列表」必须还原 520：旧列表的行是按 456 宽画死的。
local MAP_PANEL_W = 760          -- 两侧要放宝石/附魔名字（用户 2026-09-05）
local LIST_PANEL_W = 520
local GRID_W = MAP_PANEL_W - 50          -- 滚动区可用宽（面板 - 左右边距 - 滚动条）
-- 2026-10-08 用户截图「改造成无限服的这个版式，信息不变，文字像英雄榜以及小程序」：
--   照无限服纸娃娃（addon-forever PagePlan.lua refreshGear）——图标贴两边、字朝中间写、模型夹在中间。
--   每格：[身上] ▸ [推荐] 两个图标贴外侧，旁边三行字：装备名（品质色）/ 装等 身上 → 推荐 / 宝石 附魔 小格 + 前5 · 套装坯子。
local ICON   = 34          -- 装备格
local MINI   = 14          -- 宝石/附魔小格
local ROW_H  = 50          -- 三行字的高度
local ARROW  = 12
local ICONS_W = ICON + 2 + ARROW + 2 + ICON          -- 两个图标 + 箭头 = 84
local TXT_GAP = 6
local PAD    = 8
local CENTER_W = 170             -- 中间：角色模型
local GAP = 6
local CELL_W = math.floor((GRID_W - CENTER_W) / 2) - GAP   -- 264
local TXT_W = CELL_W - ICONS_W - TXT_GAP                   -- 字区宽（约 10 个汉字，超出悬停看全文）
local SUB_FONT = STANDARD_TEXT_FONT or "Fonts\\ARKai_T.ttf"

-- 暴雪角色面板的两列顺序（去掉衬衣/战袍）
-- false = 衬衣/战袍的位置，留空不画，让护腕落在第 8 行与右列对齐（暴雪面板同款）
local LEFT_SLOTS  = { 1, 2, 3, 15, 5, false, false, 9 }
local RIGHT_SLOTS = { 10, 6, 7, 8, 11, 12, 13, 14 }
local BOTTOM_SLOTS = { 16, 17 }
local TIER_SLOT = { [1] = true, [3] = true, [5] = true, [7] = true, [10] = true }

-- 常规能打孔的部位（用户 2026-09-05：披风/手套这类常规无孔的不展示宝石推荐）。
-- 本赛季可镶孔：头 / 颈 / 护腕 / 戒指×2（腰带没有默认插槽，用户 2026-09-05 纠正）。
-- ⛔ 其余部位就算扫到"插槽"也不画（多半是误判）。
local SOCKETABLE = { [1] = true, [2] = true, [11] = true, [12] = true }   -- 护腕也没有默认插槽（用户 2026-09-05）

-- 多彩宝石（萨拉斯钻石一族，名字带「钻石」）是**装备唯一**：全身只能镶一颗。
-- 用户 2026-09-05：「多彩宝石只能有一个，所以按 1 个来推荐，其他换上第二名的」。
-- 分配规则：身上已经镶了钻石的那个槽保留它；否则给第一个可镶孔的槽；其余槽推荐使用率最高的**非钻石**宝石。
local SOCKET_ORDER = { 1, 2, 11, 12 }
local function isUniqueGem(g) return g and g.nameCn and g.nameCn:find("钻石", 1, true) ~= nil end
local function planGems(gems, readMine)
    local plan = {}
    if not gems or #gems == 0 then return plan end
    local uniq, second = nil, nil
    for _, g in ipairs(gems) do
        if isUniqueGem(g) then uniq = uniq or g else second = second or g end
    end
    if not uniq then
        for _, sid in ipairs(SOCKET_ORDER) do plan[sid] = gems[1] end
        return plan
    end
    -- 钻石已经在身上哪个槽？
    local uniqSlot
    for _, sid in ipairs(SOCKET_ORDER) do
        local mine = readMine(sid)
        if mine then
            for _, gid in ipairs(mine.gems) do
                if gid == uniq.id then uniqSlot = sid break end
            end
        end
        if uniqSlot then break end
    end
    if not uniqSlot then
        -- 没镶：给第一个真有插槽的槽；一个都没孔就给第一个可镶孔的槽
        for _, sid in ipairs(SOCKET_ORDER) do
            local mine = readMine(sid)
            if mine and (mine.sockets or 0) > 0 then uniqSlot = sid break end
        end
        uniqSlot = uniqSlot or SOCKET_ORDER[1]
    end
    for _, sid in ipairs(SOCKET_ORDER) do
        plan[sid] = (sid == uniqSlot) and uniq or (second or uniq)
    end
    return plan
end

-- 腿部"附魔"其实是护甲片 / 魔线（物品贴上去的），数据里只有一句通用描述（「敏捷/力量 + 耐力」）。
-- 这里对到**拍卖行里真实的物品**（用户 2026-09-05：「你这个不是拍卖行的护甲片名字」）。
-- 附魔 ID → 物品：2026-09-05 从 Wowhead 逐件核对效果文字（290 档；278 档 ID 见注释）。
-- ⛔ 换赛季这张表要重核：附魔 ID 不变但物品会换代。
local LEG_KIT = {
    [8159] = { item = 244641, name = "森林猎手的护甲片" },   -- 敏捷/力量 +41，耐力 +115  （278 档 244640）
    [8163] = { item = 244643, name = "血骑士的护甲片" },     -- 敏捷/力量 +41，护甲 +27    （278 档 244642）
    [7935] = { item = 240133, name = "阳炎丝绸魔线" },       -- 智力 +41，耐力 +115         （278 档 240094）
    [7937] = { item = 240155, name = "奥纹魔线" },           -- 智力 +41，最大法力 +4%      （278 档 240154）
}


-- 附魔/护甲片显示名：⛔别直接印 e.nameCn / LEG_KIT.name（那是烤制的简中，土耳其玩家 2026-09-06 截图
-- 装备图里六个中文名全是这条路来的）。护甲片走客户端物品名，其它走 GearInsight.EnchName（多语言表）。
local function _kitName(kit)
    if not kit then return "" end
    local n = C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(kit.item)
    if n and n ~= "" then return n end
    if C_Item and C_Item.RequestLoadItemDataByID then pcall(C_Item.RequestLoadItemDataByID, kit.item) end
    return kit.name or ""
end
local function _enchNm(e, slotId)
    if not e then return "" end
    local kit = (slotId == 7) and LEG_KIT[e.id] or nil
    if kit then return _kitName(kit) end
    if GearInsight.EnchName then
        local n = GearInsight.EnchName(e, e.nameCn or "")
        if n and n ~= "" then return n end
    end
    return e.nameCn or ""
end

-- 哪些槽本来就能附魔（数据里没有推荐时，缺附魔仍要报）
local ENCHANTABLE = { [5] = true, [9] = true, [7] = true, [8] = true,
    [11] = true, [12] = true, [15] = true, [16] = true, [17] = true, [1] = true, [3] = true }

-- 状态色
local C_OK, C_BAD, C_OTHER, C_NONE = { 0.25, 0.95, 0.35 }, { 0.95, 0.25, 0.25 }, { 0.95, 0.75, 0.2 }, { 0.35, 0.35, 0.35 }

local function H() return GearInsight._h or {} end

-- ── 身上的宝石 / 附魔 ────────────────────────────────────────────────────
-- 只读物品链接 + 隐藏 tooltip 扫空孔，与 GroupBisPanel.readEquipped 同源写法。
local _scanTT, _emptyPatterns
local function emptySocketPatterns()
    if _emptyPatterns then return _emptyPatterns end
    _emptyPatterns = {}
    for name, val in pairs(_G) do
        if type(name) == "string" and name:find("^EMPTY_SOCKET") and type(val) == "string" then
            _emptyPatterns[#_emptyPatterns + 1] = val
        end
    end
    return _emptyPatterns
end

local function readSlotGemEnch(slotId)
    local link = GetInventoryItemLink and GetInventoryItemLink("player", slotId)
    if not link then return nil end
    local enchant = tonumber(link:match("item:%d+:(%d+)")) or 0
    local gems = {}
    -- item:id:ench:gem1:gem2:gem3:gem4
    local g1, g2, g3, g4 = link:match("item:%d+:%d*:(%d*):(%d*):(%d*):(%d*)")
    for _, g in ipairs({ g1, g2, g3, g4 }) do
        local n = tonumber(g)
        if n and n > 0 then gems[#gems + 1] = n end
    end
    local empty = 0
    if not _scanTT then
        _scanTT = CreateFrame("GameTooltip", "GearInsightGMScanTT", nil, "GameTooltipTemplate")
        _scanTT:SetOwner(UIParent, "ANCHOR_NONE")
    end
    _scanTT:ClearLines()
    local ok = pcall(_scanTT.SetInventoryItem, _scanTT, "player", slotId)
    if ok then
        local patt = emptySocketPatterns()
        for i = 1, _scanTT:NumLines() do
            local fs = _G["GearInsightGMScanTTTextLeft" .. i]
            local txt = fs and fs:GetText()
            if txt then
                for _, p in ipairs(patt) do
                    if txt == p then empty = empty + 1; break end
                end
            end
        end
    end
    return { enchant = enchant, gems = gems, emptySockets = empty, sockets = #gems + empty }
end

-- ── 小部件工厂 ───────────────────────────────────────────────────────────
local function iconButton(parent, size)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(size, size)
    b.texture = b:CreateTexture(nil, "ARTWORK")
    b.texture:SetAllPoints()
    b.border = b:CreateTexture(nil, "OVERLAY")
    b.border:SetPoint("TOPLEFT", -2, 2); b.border:SetPoint("BOTTOMRIGHT", 2, -2)
    b.border:SetColorTexture(0, 0, 0, 0)
    -- 描边：四条 1px 线（不用 Backdrop，省得 ElvUI 换肤时被扫掉）
    b.edges = {}
    for i = 1, 4 do
        local t = b:CreateTexture(nil, "OVERLAY")
        t:SetColorTexture(0, 0, 0, 0)
        b.edges[i] = t
    end
    b.edges[1]:SetPoint("TOPLEFT", -1, 1); b.edges[1]:SetPoint("TOPRIGHT", 1, 1); b.edges[1]:SetHeight(1)
    b.edges[2]:SetPoint("BOTTOMLEFT", -1, -1); b.edges[2]:SetPoint("BOTTOMRIGHT", 1, -1); b.edges[2]:SetHeight(1)
    b.edges[3]:SetPoint("TOPLEFT", -1, 1); b.edges[3]:SetPoint("BOTTOMLEFT", -1, -1); b.edges[3]:SetWidth(1)
    b.edges[4]:SetPoint("TOPRIGHT", 1, 1); b.edges[4]:SetPoint("BOTTOMRIGHT", 1, -1); b.edges[4]:SetWidth(1)
    b.itemID = nil; b.itemLink = nil; b.currentItemID = nil
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return b
end
local function setEdge(b, rgb, a)
    for _, t in ipairs(b.edges) do t:SetColorTexture(rgb[1], rgb[2], rgb[3], a or 1) end
end

local function smallText(parent, template)
    local fs = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlight")
    fs:SetJustifyH("CENTER"); fs:SetWordWrap(false)
    return fs
end

-- 物品名 + 品质色（客户端没缓存就用计划里的名字，品质未知按紫色）
local function qHex(q)
    local c = q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q]
    if c and c.hex then return c.hex end
    return "|cFFA335EE"
end
-- 物品还没缓存时名字会是空 / 链接里的占位「item」（10-08 截图一列「item」）：发起加载，到了再整面板重刷一次
local _nameRetry
local function retryLater()
    if _nameRetry or not (C_Timer and C_Timer.After) then return end
    _nameRetry = true
    C_Timer.After(0.6, function() _nameRetry = nil; if GearInsight.RefreshPanel then GearInsight:RefreshPanel() end end)
end
local function goodName(n) return n and n ~= "" and n ~= "item" and n ~= "Item" and not n:find("^Item#") end
local function itemNameQ(id, link, fallback)
    local nm, q
    if id and C_Item and C_Item.GetItemQualityByID then q = C_Item.GetItemQualityByID(id) end
    if id and GearInsight.ItemName then nm = GearInsight.ItemName(id, retryLater) end
    if not goodName(nm) and link then nm = link:match("%[(.-)%]") end
    if not goodName(nm) then nm = goodName(fallback) and fallback or nil end
    if not nm then retryLater(); nm = "…" end
    return qHex(q) .. nm .. "|r"
end

-- 一格的排布：side = "L" 图标在左、字在右（左列 / 副手）；"R" 图标在右、字在左（右列 / 主手）。
-- done = 已毕业（推荐图标和箭头藏起来，字贴到身上那件旁边）。
-- 第三行：[宝石][附魔] 小格 + 前5 / 套装坯子（左列从左往右排，右列从右往左排）。
local function layoutCell(c, done)
    -- 10-08 二版（用户截图「优化UI」）：字列固定在两个图标外侧（已毕业也不往外挪，整列对齐）；
    --   第三行 [宝石][附魔][前5 / 套装坯子] 从行首依次排，⛔ 别再锚到第二行的同一高度（上一版叠在装等字上）
    local s = c.side
    local L = (s == "L")
    for _, o in ipairs({ c.eq, c.arrow, c.bis, c.name, c.sub, c.gem, c.ench, c.actTop5, c.actSrc, c.txtHit }) do o:ClearAllPoints() end
    local X = ICONS_W + TXT_GAP
    if L then
        c.eq:SetPoint("TOPLEFT", c, "TOPLEFT", 0, -2)
        c.arrow:SetPoint("LEFT", c.eq, "RIGHT", 2, 0)
        c.bis:SetPoint("LEFT", c.arrow, "RIGHT", 2, 0)
        c.name:SetPoint("TOPLEFT", c, "TOPLEFT", X, 0)
        c.sub:SetPoint("TOPLEFT", c.name, "BOTTOMLEFT", 0, -2)
    else
        c.eq:SetPoint("TOPRIGHT", c, "TOPRIGHT", 0, -2)
        c.arrow:SetPoint("RIGHT", c.eq, "LEFT", -2, 0)
        c.bis:SetPoint("RIGHT", c.arrow, "LEFT", -2, 0)
        c.name:SetPoint("TOPRIGHT", c, "TOPRIGHT", -X, 0)
        c.sub:SetPoint("TOPRIGHT", c.name, "BOTTOMRIGHT", 0, -2)
    end
    -- 第三行：按显示顺序串起来；第一个锚在第二行正下方
    local chain = {}
    for _, o in ipairs({ c.gem, c.ench, c.actTop5, c.actSrc }) do if o:IsShown() then chain[#chain + 1] = o end end
    local prev
    for _, o in ipairs(chain) do
        if not prev then
            if L then o:SetPoint("TOPLEFT", c.sub, "BOTTOMLEFT", 0, -3) else o:SetPoint("TOPRIGHT", c.sub, "BOTTOMRIGHT", 0, -3) end
        else
            if L then o:SetPoint("LEFT", prev, "RIGHT", 4, 0) else o:SetPoint("RIGHT", prev, "LEFT", -4, 0) end
        end
        prev = o
    end
    for _, o in ipairs({ c.gem, c.ench, c.actTop5, c.actSrc }) do      -- 没显示的也给个锚，免得别处 SetShown 后跑到 (0,0)
        if not o:IsShown() then o:SetPoint(L and "TOPLEFT" or "TOPRIGHT", c.sub, L and "BOTTOMLEFT" or "BOTTOMRIGHT", 0, -3) end
    end
    c.name:SetJustifyH(L and "LEFT" or "RIGHT"); c.sub:SetJustifyH(L and "LEFT" or "RIGHT")
    if L then
        c.txtHit:SetPoint("TOPLEFT", c.name, "TOPLEFT", 0, 0); c.txtHit:SetPoint("BOTTOMLEFT", c.sub, "BOTTOMLEFT", 0, 0)
    else
        c.txtHit:SetPoint("TOPRIGHT", c.name, "TOPRIGHT", 0, 0); c.txtHit:SetPoint("BOTTOMRIGHT", c.sub, "BOTTOMRIGHT", 0, 0)
    end
    c.name:SetWidth(TXT_W); c.sub:SetWidth(TXT_W); c.txtHit:SetWidth(TXT_W)
    c.arrow:SetTexture(L and "Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up" or "Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up")
end

-- ── 一个槽的单元格 ─────────────────────────────────────────────────────
-- side = "L"：装备在左、箭头向右、BiS 在右；"R" 镜像；"B" 同 L（武器行）。
local function ensureCell(self, slotId, side)
    self._gmCells = self._gmCells or {}
    local c = self._gmCells[slotId]
    if c then return c end
    -- ⛔ 必须挂在 _gmFrame 下（不是滚动区）：切回「列表」时 _gmFrame:Hide() 才能把格子一起藏掉。
    --    2026-09-05 截图：格子挂在滚动区上，切列表后整片格子压在列表上面。
    c = CreateFrame("Frame", nil, self._gmFrame or self._scrollChild)
    c:SetSize(CELL_W, ROW_H)
    c.slotId = slotId
    c.side = side

    c.eq  = iconButton(c, ICON)
    c.bis = iconButton(c, ICON)
    c.gem = iconButton(c, MINI)
    c.ench = iconButton(c, MINI)
    -- ⛔ 箭头别用 "→" 字符：zhCN 客户端字体里没有这个字形，渲染成 "…"（2026-09-05 截图实证）。
    c.arrow = c:CreateTexture(nil, "OVERLAY")
    c.arrow:SetSize(ARROW, ARROW)
    c.eqIlvl = smallText(c); c.bisIlvl = smallText(c)
    c.eqIlvl:Hide(); c.bisIlvl:Hide()          -- 10-08 装等写进第二行字里，图标下不再挂数字
    -- 10-08 纸娃娃版式：格子旁两行字（照英雄榜 / 小程序：名字品质色 + 一行小字）
    c.name = c:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    c.sub = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    for _, fs in ipairs({ c.name, c.sub }) do
        fs:SetWordWrap(false); fs:SetMaxLines(1)
        if fs.SetShadowOffset then fs:SetShadowOffset(1, -1); fs:SetShadowColor(0, 0, 0, 1) end
    end
    if c.sub.SetFont then pcall(c.sub.SetFont, c.sub, SUB_FONT, 11, "") end
    -- 字可能被截断 → 字区也能悬停看全文 / 点击（同推荐图标；已毕业时同身上那件）
    c.txtHit = CreateFrame("Button", nil, c)
    c.txtHit:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    c.txtHit:SetScript("OnLeave", function() GameTooltip:Hide() end)
    -- 小格外侧的名字（用户 2026-09-05：「宝石的名字和附魔的名字放在两边」）
    c.gemName = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    c.enchName = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    for _, fs in ipairs({ c.gemName, c.enchName }) do
        fs:SetWidth(118); fs:SetWordWrap(false); fs:SetMaxLines(1)
    end
    -- 第三行：动作链接（用户 2026-09-05「套装坯子和 TOP5 怎么点？得设计下」）
    local function linkBtn(text)
        local b = CreateFrame("Button", nil, c)
        b:SetHeight(14)
        b.fs = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        b.fs:SetAllPoints(); b.fs:SetText("|cFF66CCFF" .. text .. "|r")
        b:SetWidth(math.max(28, (b.fs:GetStringWidth() or 24) + 4))
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        return b
    end
    c.actTop5 = linkBtn(T("GM_ACT_TOP5", "前5"))
    c.actSrc  = linkBtn(T("GM_ACT_FILLER", "套装坯子"))
    c.actTop5:SetScript("OnClick", function()
        local p = c.bis._plan
        if p and p.cand and #p.cand > 0 then GearInsight:ShowSlotTop5(p.popupLabel, slotId, p.cand) end
    end)
    c.actTop5:SetScript("OnEnter", function(s2)
        GameTooltip:SetOwner(s2, "ANCHOR_TOP"); GameTooltip:SetText(T("TOPN_BTN_TT", "查看该部位使用率前9"), 1, 0.82, 0); GameTooltip:Show()
    end)
    c.actSrc:SetScript("OnClick", function()
        local p = c.bis._plan
        if p and p.onRightClick then p.onRightClick() end
    end)
    c.actSrc:SetScript("OnEnter", function(s2)
        local p = c.bis._plan
        GameTooltip:SetOwner(s2, "ANCHOR_TOP")
        GameTooltip:ClearLines(); GameTooltip:AddLine(p and p.fillerText or "", 1, 0.82, 0, true)  -- 12.x SetText 只收 4 参，wrap 走 AddLine
        GameTooltip:Show()
    end)
    c.check = c:CreateTexture(nil, "OVERLAY")
    c.check:SetSize(14, 14)
    c.check:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")

    -- 排布（10-08 纸娃娃版式）：左列 [身上] ▸ [推荐] 字… │模型│ …字 [推荐] ◂ [身上] 右列；
    -- 武器在模型下方：主手按右列排（字朝左），副手按左列排（字朝右）。宝石 / 附魔名字只进悬停提示。
    c.gemName:Hide(); c.enchName:Hide()
    c.check:SetPoint("TOPRIGHT", c.eq, "TOPRIGHT", 3, 3)
    layoutCell(c, false)

    -- 悬停 / 点击
    c.eq:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
        if s.itemLink then GameTooltip:SetHyperlink(s.itemLink)
        elseif s.itemID then GameTooltip:SetItemByID(s.itemID)
        else GameTooltip:SetText(s._label or "", 1, 1, 1) end
        if s._status then GameTooltip:AddLine(s._status, 0.9, 0.9, 0.9, true) end
        GameTooltip:Show()
    end)
    c.bis:SetScript("OnEnter", function(s)
        if not s.itemID then return end
        GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        if s.itemLink then GameTooltip:SetHyperlink(s.itemLink) else GameTooltip:SetItemByID(s.itemID) end
        local firstExtra = GameTooltip:NumLines() + 1
        local p = s._plan
        if p and p.convertToName and not GameTooltip._giTierCompact then GameTooltip:AddLine(T("TIER_CONVERT_TO", "化生为：") .. p.convertToName, 0.7, 0.4, 1, true) end
        if p and not GameTooltip._giTierCompact then
            if (p.topIlvl or 0) > 0 then
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine("|cFFFFFF00" .. T("TT_BIS_ILVL", "BiS 装等: ") .. p.topIlvl .. "|r", 1, 1, 1)
            end
            if p.improvementPct and p.improvementPct > 0 then
                GameTooltip:AddLine(string.format(T("TT_IMPROVE", "提升幅度: +%.1f%%"), p.improvementPct), 0.2, 1, 0.2)
            end
            -- 来源已经在上方 BiS 区域显示；未命中时仅保留一条回退来源。
            if not GameTooltip._giHasBisSource
                and not (GearInsight.TooltipHookActive and GearInsight.TooltipHookActive(s.itemID)) then
                if p.isTierFiller and p.fillerText and p.fillerText ~= "" then
                    GameTooltip:AddLine(p.fillerText, 0.7, 0.4, 1, true)
                elseif p.srcText and p.srcText ~= "" then
                    GameTooltip:AddLine(T("SOURCE_PREFIX", "来源: ") .. p.srcText, 0.8, 0.8, 0.8, true)
                end
            end
        end
        if GearInsight.TooltipHook then GearInsight.TooltipHook:StyleLines(GameTooltip, firstExtra) end
        GameTooltip:Show()
    end)
    c.bis:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    c.bis:SetScript("OnClick", function(s, btn)
        local p = s._plan
        if not p then return end
        if btn == "RightButton" then
            if p.onRightClick then p.onRightClick() end
            return
        end
        if GearInsight._tryChatLink and GearInsight._tryChatLink(s) then return end
        if TIER_SLOT[slotId] and p.isTierFiller and p.onRightClick then
            p.onRightClick()
            return
        end
        if p.cand and #p.cand > 0 then GearInsight:ShowSlotTop5(p.popupLabel, slotId, p.cand) end
    end)
    local function miniEnter(s)
        GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        local shown = false
        if s._spell and GameTooltip.SetSpellByID then GameTooltip:SetSpellByID(s._spell); shown = true
        elseif s.itemID then GameTooltip:SetItemByID(s.itemID); shown = true end
        if not shown then GameTooltip:SetText(s._title or "", 1, 0.82, 0) end
        if s._status then GameTooltip:AddLine(s._status, 0.9, 0.9, 0.9, true) end
        GameTooltip:AddLine("|cFF66CCFF" .. T("GM_MINI_CLICK", "左键：拍卖行开着就直接搜，否则发到聊天 · 右键：复制名字") .. "|r", 0.4, 0.8, 1, true)
        GameTooltip:Show()
    end
    c.gem:SetScript("OnEnter", miniEnter)
    c.ench:SetScript("OnEnter", miniEnter)
    -- 左键：拍卖行开着 → 直接填搜索框并搜；没开 → 把链接/名字发到聊天框（用户 2026-09-05「方便发送或者搜拍卖行」）
    -- 右键：复制名字弹窗（老功能）
    local function miniClick(s2, btn)
        local name, link = s2._name, s2._link
        if not name or name == "" then return end
        if btn == "RightButton" then
            GearInsight:ShowCopyText(name, string.format(T("CONS_COPY_HINT", "Ctrl+C 复制「%s」，到拍卖行搜索框粘贴购买"), name))
            return
        end
        local ah = AuctionHouseFrame
        if ah and ah:IsShown() and ah.SearchBar and ah.SearchBar.SearchBox then
            ah.SearchBar.SearchBox:SetText(name)
            if ah.SearchBar.StartSearch then ah.SearchBar:StartSearch() end
            return
        end
        if link and ChatEdit_InsertLink and ChatEdit_InsertLink(link) then return end
        if ChatFrame_OpenChat then ChatFrame_OpenChat(link or name) end
    end
    for _, b in ipairs({ c.gem, c.ench }) do
        b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        b:SetScript("OnClick", miniClick)
    end
    -- 名字也能点（用透明按钮托着 FontString）
    for _, pair in ipairs({ { c.gemName, c.gem }, { c.enchName, c.ench } }) do
        local fs, src = pair[1], pair[2]
        local nb = CreateFrame("Button", nil, c)
        nb:SetAllPoints(fs)
        nb:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        nb:SetScript("OnClick", function(_, btn) miniClick(src, btn) end)
        nb:SetScript("OnEnter", function() miniEnter(src) end)
        nb:SetScript("OnLeave", function() GameTooltip:Hide() end)
        fs._btn = nb
    end

    c.txtHit:SetScript("OnEnter", function()
        local b = (c.bis:IsShown() and c.bis.itemID) and c.bis or c.eq
        local f = b:GetScript("OnEnter"); if f then f(b) end
    end)
    c.txtHit:SetScript("OnClick", function(_, btn)
        local f = c.bis:GetScript("OnClick"); if f and c.bis._plan then f(c.bis, btn) end
    end)

    self._gmCells[slotId] = c
    return c
end

-- ── 填一个单元格 ─────────────────────────────────────────────────────────
local function fillCell(self, c, p, data)
    local h = H()
    local setItem = h.setItemForIcon
    c:Show()

    -- 身上这件必须独立于推荐计划读取。“排除团本”等过滤可能让某槽暂时没有
    -- 推荐，但不能因此把玩家当前穿着的装备也画成空槽。
    local eqId = (p and p.eqId) or (GetInventoryItemID and GetInventoryItemID("player", c.slotId))
    local eqLink = (p and p.eqLink) or (GetInventoryItemLink and GetInventoryItemLink("player", c.slotId))
    local eqIlvl = p and p.eqIlvl
    if not eqIlvl and eqLink then
        local getLevel = (C_Item and C_Item.GetDetailedItemLevelInfo) or GetDetailedItemLevelInfo
        if getLevel then
            local ok, level = pcall(getLevel, eqLink)
            if ok and type(level) == "number" then eqIlvl = level end
        end
    end
    if eqId then
        if setItem then setItem(c.eq, eqId, nil, eqLink) end
        if eqLink then c.eq.itemLink = eqLink end
        c.eqIlvl:SetText(tostring(eqIlvl or ""))
    else
        c.eq.itemID = nil; c.eq.itemLink = nil; c.eq.currentItemID = nil
        c.eq.texture:SetTexture("Interface\\PaperDoll\\UI-Backpack-EmptySlot")
        c.eqIlvl:SetText("")
    end
    c.eq._label = p and p.slotLabel or ""

    if not p then
        -- 这个槽没有候选：几乎只有一种情况 —— 你双持着、但顶尖玩家主流形态是双手（或反过来）。
        -- 别让它长得像"坏了"：灰边 + 悬停说清楚原因。
        c.arrow:Hide(); c.bis:Hide(); c.bisIlvl:SetText(""); c.gem:Hide(); c.ench:Hide(); c.check:Hide()
        c.gemName:Hide(); c.enchName:Hide(); c.actTop5:Hide(); c.actSrc:Hide()
        c.bis._plan = nil
        setEdge(c.eq, C_NONE, 0.6)
        c.eq._status = (c.slotId == 17)
            and ("|cFFAAAAAA" .. T("GM_OH_NO_PLAN", "顶尖玩家主流形态不用副手（双手武器），这一格没有推荐") .. "|r")
            or ("|cFFAAAAAA" .. T("GM_NO_FILTER_PLAN", "当前装备保留；这一格暂无符合筛选条件的推荐") .. "|r")
        c.name:SetText(eqId and itemNameQ(eqId, eqLink, "") or ("|cFF777777" .. (c.eq._label or "") .. "|r"))
        c.sub:SetText((eqIlvl and ("|cFFD8C79A" .. T("RV_ILVL", "装等") .. " " .. eqIlvl .. "|r  ") or "") .. c.eq._status)
        layoutCell(c, true)
        return
    end

    -- ⭐ 副属性契合度（12.1 催化剂保留原件副属性 → 同一个 itemId 可以属性天差地别，
    --   见 core/StatFit.lua 与 bug #128）。⛔只在**身上真有这件**且读得到属性时显示，
    --   读不到就整行不出现 —— 别把「还没缓存」画成「属性很差」。
    local fitLine = ""
    if p and p.eqLink and GearInsight.StatFit then
        local w = GearInsight.SpecStatWeights and GearInsight.SpecStatWeights(data) or (data and data.statWeights)
        local fit, have = GearInsight.StatFit(p.eqLink, w)
        if fit and have and have[1] then
            local L2 = GearInsight.L or {}
            local names = {}
            for i = 1, math.min(2, #have) do
                local k = have[i].key
                names[#names + 1] = L2["STAT_" .. k:upper()] or k
            end
            local pct = math.floor(fit * 100 + 0.5)
            local col = (pct >= 85 and "|cFF55E055") or (pct >= 65 and "|cFFFFCC33") or "|cFFFF8800"
            fitLine = "\n" .. col .. T("GM_STATFIT", "副属性契合") .. " " .. pct .. "%|r |cFF999999("
                .. table.concat(names, " / ") .. ")|r"
        end
    end

    if p.isComplete then
        -- 已毕业：不画箭头与目标，描绿边 + 对勾；前5 仍可点（看该部位参照）
        c.arrow:Hide(); c.bis:Hide(); c.bisIlvl:SetText(""); c.check:Show()
        c.bis._plan = p
        local tierAction = TIER_SLOT[c.slotId] and p.isTierFiller and p.onRightClick
        c.actTop5:SetShown(p.cand and #p.cand > 0 and not tierAction)   -- 套装部位只留「套装坯子」，不放前5
        -- 毕业的套装部位也要能点「套装坯子」（09-20 用户「毕业也要能看套装坯子表」）：坯子表是「再刷一件 / 换轨道」的参照，不因为毕业就藏
        if tierAction then c.actSrc.fs:SetText("|cFFB060FF" .. T("GM_ACT_FILLER", "套装坯子") .. "|r"); c.actSrc:Show() else c.actSrc:Hide() end
        setEdge(c.eq, C_OK, 1)
        c.eq._status = "|cFF55E055" .. T("GM_DONE", "已毕业") .. "|r"
            .. (p.rank and ("  |cFFFFFF00#" .. p.rank .. "|r") or "")
            .. (p.upgradeTo and ("  |cFF66CCFF" .. T("GRAD_UPGRADABLE", "可升级") .. " " .. (p.eqIlvl or 0) .. " → " .. p.upgradeTo .. "|r") or "") .. fitLine
    else
        c.check:Hide(); c.arrow:Show(); c.bis:Show()
        setEdge(c.eq, p.eqId and C_OTHER or C_BAD, 0.9)
        c.eq._status = (p.eqId and (T("GM_UPGRADE", "待提升 → ") .. (p.topName or "")) or ("|cFFFF0000" .. T("SLOT_EMPTY", "(空槽)") .. "|r")) .. fitLine
        if p.trackMaxed then
            local tm = p.trackMaxed
            local txt
            if tm.cur >= tm.max then
                txt = string.format(T("GM_TRACK_MAXED", "%s %d/%d 已封顶，这条轨道到不了 %d → 换更高轨道的同款 / 坯子"),
                    tm.name, tm.cur, tm.max, p.topIlvl or 0)
            else
                txt = string.format(T("GM_TRACK_TOO_LOW", "%s %d/%d 升满约 %d，到不了 %d → 不算 BiS，去刷更高难度的同款 / 坯子"),
                    tm.name, tm.cur, tm.max, tm.ceil or 0, p.topIlvl or 0)
            end
            c.eq._status = c.eq._status .. "\n|cFFFFCC33" .. txt .. "|r"
        end
        if setItem then setItem(c.bis, p.previewId or p.topId, p.topBonus, p.topLink) end
        c.bis._plan = p
        c.bisIlvl:SetText("|cFF55E055" .. tostring(p.topIlvl or "") .. "|r")
        setEdge(c.bis, C_OK, 0.7)
        local tierAction = TIER_SLOT[c.slotId] and p.isTierFiller and p.onRightClick
        c.actTop5:SetShown(p.cand and #p.cand > 0 and not tierAction)   -- 套装部位只留「套装坯子」，不放前5
        if tierAction then
            c.actSrc.fs:SetText("|cFFB060FF" .. T("GM_ACT_FILLER", "套装坯子") .. "|r"); c.actSrc:Show()
        -- 「来源」链接已撤（用户 2026-09-17「这个面板的来源都给删了吧，点了前五或者点装备都能看到」）；
        --   右键 BiS 图标仍可看来源/坯子，悬浮也有来源行。
        else
            c.actSrc:Hide()
        end
    end

    -- 宝石 / 附魔小格：目标是否毕业无关，身上这件到没到位
    local mine = p.eqId and readSlotGemEnch(c.slotId) or nil
    local gems = data and data.gems
    local enchs = data and data.enchants and data.enchants[c.slotId]

    -- 宝石（按 self._gmGemPlan 分配：钻石只推荐一个槽）
    do
        local g = (self._gmGemPlan and self._gmGemPlan[c.slotId]) or (gems and gems[1])
        local status, color, show = nil, C_NONE, false
        -- ⛔ 只在「常规可镶孔」的部位画宝石格（SOCKETABLE），披风/手套等不画（用户 2026-09-05）
        if g and mine and SOCKETABLE[c.slotId] then
            if setItem then setItem(c.gem, g.id, nil) end
            c.gem._title = nil
            show = true
            if not mine or mine.sockets == 0 then
                color = C_NONE
                status = T("GM_GEM_NOSOCKET2", "这件还没打孔（本赛季该部位可镶孔）")
            elseif mine.emptySockets > 0 then
                color = C_BAD
                status = "|cFFFF5555" .. T("GM_GEM_EMPTY", "有空插槽！推荐镶：") .. "|r " .. ((g.id and GearInsight.ItemName and GearInsight.ItemName(g.id)) or g.nameCn or "")
            else
                local okAny = false
                for _, gid in ipairs(mine.gems) do
                    for _, rg in ipairs(gems) do if rg.id == gid then okAny = true break end end
                    if okAny then break end
                end
                -- 钻石装备唯一：这个槽不该再镶钻石（钻石已分配给别的槽）→ 视为"非推荐"，提示换成第二名
                if okAny and g and not isUniqueGem(g) then
                    for _, gid in ipairs(mine.gems) do
                        for _, rg in ipairs(gems) do
                            if rg.id == gid and isUniqueGem(rg) then okAny = false end
                        end
                    end
                end
                color = okAny and C_OK or C_OTHER
                status = okAny and ("|cFF55E055" .. T("GM_GEM_OK", "已镶推荐宝石") .. "|r")
                    or ("|cFFFFCC33" .. T("GM_GEM_OTHER", "镶了非推荐宝石，推荐：") .. "|r " .. ((g.id and GearInsight.ItemName and GearInsight.ItemName(g.id)) or g.nameCn or ""))
            end
        end
        c.gem:SetShown(show)
        setEdge(c.gem, color, 1)
        c.gem._status = status
        c.gem.texture:SetDesaturated(color == C_NONE)
        -- 完整宝石名由图标 tooltip 展示；地图上不再横向铺文字，避免侵入相邻格。
        c.gemName:Hide(); if c.gemName._btn then c.gemName._btn:Hide() end
        if show then
            local h2 = H()
            local nm = (g and ((h2.getCN and h2.getCN(g.id)) or (GearInsight.ItemName and GearInsight.ItemName(g.id)) or g.nameCn)) or ""
            c.gemName:SetText(nm); c.gemName:SetTextColor(color[1], color[2], color[3])
            c.gem._name = nm
            c.gem._link = g and select(2, GetItemInfo(g.id)) or nil
        end
    end

    -- 附魔
    do
        local e = enchs and enchs[1]
        local show, color, status = false, C_NONE, nil
        -- ⛔ 只在数据里有该槽的附魔推荐时才画（顶尖玩家真的在附魔的槽）；
        --    ENCHANTABLE 那张静态表会把护腕/披风这类本赛季没人附魔的槽标成红色"没有附魔"（2026-09-05 截图）。
        if e then
            show = true
            if e then
                local kit = (c.slotId == 7) and LEG_KIT[e.id] or nil
                c.ench.itemID = kit and kit.item or e.item or nil
                c.ench._spell = (not kit) and e.spell or nil
                local tex
                if kit and C_Item and C_Item.GetItemIconByID then tex = C_Item.GetItemIconByID(kit.item) end
                if not tex and e.spell and C_Spell and C_Spell.GetSpellTexture then tex = C_Spell.GetSpellTexture(e.spell) end
                if not tex and e.item and C_Item and C_Item.GetItemIconByID then tex = C_Item.GetItemIconByID(e.item) end
                if not tex and e.icon and e.icon ~= "" then tex = "Interface\\Icons\\" .. e.icon end
                c.ench.texture:SetTexture(tex or "Interface\\Icons\\INV_Misc_Note_01")
                c.ench._title = _enchNm(e, c.slotId)
            else
                c.ench.itemID = nil; c.ench._spell = nil
                c.ench.texture:SetTexture("Interface\\Icons\\INV_Misc_Note_01")
                c.ench._title = T("GM_ENCH_TITLE", "附魔")
            end
            if not mine then
                color = C_NONE; status = nil
            elseif (mine.enchant or 0) == 0 then
                color = C_BAD
                status = "|cFFFF5555" .. T("GM_ENCH_MISSING", "没有附魔！") .. "|r" .. (e and (" " .. T("GM_RECOMMEND", "推荐：") .. _enchNm(e, c.slotId)) or "")
            else
                local okAny = false
                if enchs then
                    for _, re in ipairs(enchs) do if re.id == mine.enchant then okAny = true break end end
                else
                    okAny = true      -- 数据里没推荐的槽，有附魔就算到位
                end
                color = okAny and C_OK or C_OTHER
                status = okAny and ("|cFF55E055" .. T("GM_ENCH_OK", "已附推荐附魔") .. "|r")
                    or ("|cFFFFCC33" .. T("GM_ENCH_OTHER", "附了非推荐附魔，推荐：") .. "|r " .. _enchNm(e, c.slotId))
            end
        end
        c.ench:SetShown(show)
        setEdge(c.ench, color, 1)
        c.ench._status = status
        c.ench.texture:SetDesaturated(color == C_NONE)
        -- 完整附魔名由图标 tooltip 展示；地图只保留紧凑图标。
        c.enchName:Hide(); if c.enchName._btn then c.enchName._btn:Hide() end
        if show then
            local kit = (c.slotId == 7 and e) and LEG_KIT[e.id] or nil
            local nm = _enchNm(e, c.slotId); if nm == "" then nm = T("GM_ENCH_TITLE", "附魔") end
            c.enchName:SetText(nm); c.enchName:SetTextColor(color[1], color[2], color[3])
            c.ench._name = nm; c.ench._link = nil
            if kit then c.ench._link = select(2, GetItemInfo(kit.item))      -- 真物品链接：发聊天 / 拍卖行都能直接用
            elseif e and e.spell and C_Spell and C_Spell.GetSpellLink then c.ench._link = C_Spell.GetSpellLink(e.spell) end
        end
    end

    -- 两行字（10-08 纸娃娃版式）：信息和原来图标下 / 悬停里的一样，只是写出来
    local ILV = T("RV_ILVL", "装等")
    if p.isComplete then
        c.name:SetText(itemNameQ(eqId, eqLink, p.topName))
        local sub = "|cFF55E055" .. T("GM_DONE", "已毕业") .. "|r"
            .. (p.rank and ("  |cFFFFFF00#" .. p.rank .. "|r") or "")
            .. "  |cFFD8C79A" .. ILV .. " " .. tostring(eqIlvl or p.eqIlvl or "?") .. "|r"
        if p.upgradeTo then sub = sub .. "  |cFF66CCFF" .. T("GRAD_UPGRADABLE", "可升级") .. " → " .. p.upgradeTo .. "|r" end
        c.sub:SetText(sub)
    else
        c.name:SetText(itemNameQ(p.previewId or p.topId, p.topLink, p.topName))
        local from = eqId and ("|cFFD8C79A" .. ILV .. " " .. tostring(eqIlvl or "?") .. "|r") or ("|cFFFF5555" .. T("SLOT_EMPTY", "(空槽)") .. "|r")
        c.sub:SetText(from .. " |cFF999999→|r |cFF55E055" .. tostring(p.topIlvl or "?") .. "|r")
    end
    layoutCell(c, p.isComplete)
end

-- 条宽可变：目标刻度线是按 sbW*(1/1.25) 的绝对偏移锚的，改宽度必须一起挪它
local function setBarWidth(bar, w)
    bar:SetWidth(w)
    for _, r in ipairs({ bar:GetRegions() }) do
        if r.GetWidth and r:GetWidth() == 2 and r.GetDrawLayer and r:GetDrawLayer() == "OVERLAY" then
            r:ClearAllPoints()
            r:SetPoint("TOP", bar, "TOPLEFT", w / 1.25, 0)
            r:SetPoint("BOTTOM", bar, "BOTTOMLEFT", w / 1.25, 0)
        end
    end
end

-- ── 属性条整块搬进中间 ─────────────────────────────────────────────────
local function moveStatsIntoCenter(self, center, on)
    if not self._statRows then return end
    local keys = { "crit", "haste", "mastery", "versatility" }
    for i, sk in ipairs(keys) do
        local sr = self._statRows[sk]
        if sr and sr.bar then
            local rowFrame = sr.bar:GetParent()
            if on then
                if not sr._orig then
                    sr._orig = { parent = rowFrame:GetParent() }
                end
                rowFrame:SetParent(center)
                rowFrame:ClearAllPoints()
                rowFrame:SetPoint("TOPLEFT", center, "TOPLEFT", 0, -28 - (i - 1) * 36)
                rowFrame:SetWidth(CENTER_W); rowFrame:SetHeight(30)
                setBarWidth(sr.bar, 150)
                -- 数值小字挪到条下面，不然横向放不下
                sr.val:ClearAllPoints()
                sr.val:SetPoint("TOPLEFT", sr.bar, "BOTTOMLEFT", 0, -1)
                sr.val:SetPoint("RIGHT", rowFrame, "RIGHT", 0, 0)
            elseif sr._orig then
                rowFrame:SetParent(sr._orig.parent)
                rowFrame:ClearAllPoints()
                local ry = -160 - (i - 1) * 26
                rowFrame:SetPoint("TOPLEFT", 20, ry); rowFrame:SetPoint("TOPRIGHT", -20, ry)
                rowFrame:SetHeight(13)
                setBarWidth(sr.bar, 150)
                sr.val:ClearAllPoints()
                sr.val:SetPoint("LEFT", sr.bar, "RIGHT", 8, 0)
                sr.val:SetPoint("RIGHT", rowFrame, "RIGHT", 0, 0)
            end
        end
    end
    -- 参照系三个按钮跟着走
    if self._statModeBtns and self._statModeBtns[1] then
        local b1 = self._statModeBtns[1]
        b1:ClearAllPoints()
        if on then
            b1:SetParent(center)
            b1:SetPoint("TOPLEFT", center, "TOPLEFT", 0, 0)
        elseif self._stHdr then
            b1:SetParent(self._panelFrame)
            b1:SetPoint("LEFT", self._stHdr, "LEFT", 108, 1)
        end
        for i = 2, #self._statModeBtns do
            local b = self._statModeBtns[i]
            b:SetParent(b1:GetParent())
            b:ClearAllPoints(); b:SetPoint("LEFT", self._statModeBtns[i - 1], "RIGHT", 2, 0)
        end
    end
end

-- ── 顶部切换按钮 ───────────────────────────────────────────────────────
local function ensureToggle(self)
    if self._gmToggle then return self._gmToggle end
    local b = CreateFrame("Button", nil, self._panelFrame, "UIPanelButtonTemplate")
    b:SetSize(72, 20)
    b:SetPoint("TOPRIGHT", self._panelFrame, "TOPRIGHT", -30, -284)
    b:SetFrameLevel(60)
    b:SetScript("OnClick", function()
        GearInsightDB = GearInsightDB or {}
        GearInsightDB.gearView = (GearInsightDB.gearView == "list") and "map" or "list"
        GearInsight:RefreshPanel()
    end)
    b:SetScript("OnEnter", function(s)
        GameTooltip:SetOwner(s, "ANCHOR_TOP")
        GameTooltip:SetText(T("GM_TOGGLE_TIP", "装备图 = 按角色面板栏位排布，箭头指向该换的 BiS 件，小格是宝石/附魔到位情况。\n列表 = 旧版逐条列出（过渡保留）。"), 1, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    self._gmToggle = b
    -- 刷新面板时若当前不在总览页（比如在心愿单页触发了 RefreshPanel），也不能把它露出来（bug #121）
    if self._mainTabKey and self._mainTabKey ~= "overview" then b:Hide() end
    return b
end

function GearInsight:GearMapActive()
    return not (GearInsightDB and GearInsightDB.gearView == "list")
end

-- ── 主入口：RefreshPanel 在列表画完、制造推荐之前调它 ─────────────────────
-- 返回新的 yOff。map 模式：把列表全部藏掉，从 0 开始画格子；list 模式：把格子藏掉，原样返回。
function GearInsight:_renderGearMap(yOff, data)
    local sc = self._scrollChild
    if not sc or not self._panelFrame then return yOff end
    -- BP.Save / BP.Autofill 会刷新总览数据；但玩家仍停在「我的 BiS」页时，
    -- 不能让总览的列表模式把为双列配装页撑开的 760 宽又缩成 520。
    -- 宽度和滚动区只属于总览，别在其它分页的重绘里接管它们。
    if self._mainTabKey and self._mainTabKey ~= "overview" then return yOff end
    local tg = ensureToggle(self)
    local active = self:GearMapActive()
    tg:SetText(active and T("GM_TOGGLE_LIST", "列表") or T("GM_TOGGLE_MAP", "装备图"))

    -- 顶部区域：属性达成度留在原位不动（用户 2026-09-05：「中间空出来」——两列中间像暴雪一样留白）。
    -- 把属性条搬进中间那套逻辑保留但不再启用（moveStatsIntoCenter(false) 只做还原）。
    if self._upHdr then self._upHdr:SetText(active and T("GM_TITLE", "装备图") or T("SECTION_NEXT", "下一步建议")) end
    if self._stHdr then self._stHdr:Show() end
    if self._stInfo then self._stInfo:Show() end
    if self._sep2 then self._sep2:Show() end
    -- 面板加宽 / 还原（只改宽度，位置与其它锚点不动）
    if self._panelFrame and self._panelFrame.SetWidth then
        self._panelFrame:SetWidth(active and MAP_PANEL_W or LIST_PANEL_W)
    end
    -- 列表面板只有 520 宽，原来的右上固定位置（-160）正好和第一条属性
    -- 的目标/缺口文字重叠。放到「列表」切换钮左边，保留完整的属性读数。
    if self._rollVaultBtn then
        self._rollVaultBtn:ClearAllPoints()
        if active then
            self._rollVaultBtn:SetPoint("TOPRIGHT", self._panelFrame, "TOPRIGHT", -16, -160)
        else
            self._rollVaultBtn:SetPoint("TOPRIGHT", self._panelFrame, "TOPRIGHT", -114, -284)
        end
    end
    -- PvP 装备按钮跟着 Roll 币：装备图模式在它下面，列表模式（520 宽、下面就是升级列表）放在它左边
    if self._pvpGearBtn and self._rollVaultBtn then
        self._pvpGearBtn:ClearAllPoints()
        if active then
            self._pvpGearBtn:SetPoint("TOPRIGHT", self._rollVaultBtn, "BOTTOMRIGHT", 0, -6)
        else
            self._pvpGearBtn:SetPoint("RIGHT", self._rollVaultBtn, "LEFT", -6, 0)
        end
    end
    if sc then sc:SetWidth(active and GRID_W or 470) end
    if self._scroll then
        self._scroll:ClearAllPoints()
        if self._upHdr then self._upHdr:ClearAllPoints(); self._upHdr:SetPoint("TOPLEFT", 20, -286) end
        tg:ClearAllPoints(); tg:SetPoint("TOPRIGHT", self._panelFrame, "TOPRIGHT", -30, -284)
        self._scroll:SetPoint("TOPLEFT", 16, -308)
        -- 10-08 用户「跟下面的信息栏区隔一下」：滚动区底边上提，和底部信息栏（QQ群 / 版本 / 作者）之间画一条分隔线
        self._scroll:SetPoint("BOTTOMRIGHT", -28, 78)
        if not self._gmFootSep then
            local t = self._panelFrame:CreateTexture(nil, "ARTWORK")
            t:SetHeight(1)
            t:SetColorTexture(1, 0.82, 0, 0.35)
            self._gmFootSep = t
        end
        self._gmFootSep:ClearAllPoints()
        self._gmFootSep:SetPoint("BOTTOMLEFT", self._panelFrame, "BOTTOMLEFT", 16, 72)
        self._gmFootSep:SetPoint("BOTTOMRIGHT", self._panelFrame, "BOTTOMRIGHT", -16, 72)
        self._gmFootSep:Show()
    end

    if not active then
        if self._gmFrame then self._gmFrame:Hide() end
        if self._gmCenter then moveStatsIntoCenter(self, self._gmCenter, false) end
        return yOff
    end

    -- 藏掉旧列表的所有部件
    if self._upgradeRows then for _, r in ipairs(self._upgradeRows) do r:Hide() end end
    if self._slotHeaders then for _, h in pairs(self._slotHeaders) do h:Hide() end end
    if self._emptyUpgradeLabel then self._emptyUpgradeLabel:Hide() end
    if self._gradHeader then self._gradHeader:Hide() end
    if self._gradRows then for _, r in ipairs(self._gradRows) do r:Hide() end end

    -- 容器
    if not self._gmFrame then
        local f = CreateFrame("Frame", nil, sc)
        f:SetPoint("TOPLEFT", 0, 0)
        f:SetWidth(GRID_W)
        self._gmFrame = f
        local center = CreateFrame("Frame", nil, f)
        center:SetSize(CENTER_W, ROW_H * 8)
        center:SetPoint("TOP", f, "TOP", 0, 0)
        self._gmCenter = center
        -- 中间：毕业进度一行
        center.summary = center:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        center.summary:SetPoint("TOPLEFT", center, "TOPLEFT", 0, -190)
        center.summary:SetWidth(CENTER_W); center.summary:SetJustifyH("LEFT"); center.summary:SetWordWrap(true)
        center.legend = center:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        center.legend:SetPoint("TOPLEFT", center, "TOPLEFT", 0, -196)
        center.legend:SetWidth(CENTER_W); center.legend:SetJustifyH("LEFT"); center.legend:SetWordWrap(true)
        -- 10-08 纸娃娃版式：中间放自己的角色模型（照无限服装备页）；按住拖动转身。建不出来就留空
        local ok, m = pcall(CreateFrame, "PlayerModel", nil, center)
        if ok and m then
            m:SetAllPoints(center)
            m.facing = 0
            m:EnableMouse(true)
            m:SetScript("OnMouseDown", function(s2) s2.dragX = GetCursorPosition() end)
            m:SetScript("OnMouseUp", function(s2) s2.dragX = nil end)
            m:SetScript("OnUpdate", function(s2)
                if not s2.dragX then return end
                local x = GetCursorPosition()
                s2.facing = s2.facing + (x - s2.dragX) * 0.02; s2.dragX = x
                pcall(s2.SetFacing, s2, s2.facing)
            end)
            center.model = m
        end
    end
    local f, center = self._gmFrame, self._gmCenter
    if center.model then pcall(center.model.SetUnit, center.model, "player") end
    f:Show()
    moveStatsIntoCenter(self, center, false)     -- 中间留空，属性条待在顶部

    local plan = self._slotPlan or {}
    self._gmGemPlan = planGems(data and data.gems, function(sid)
        local eqId = GetInventoryItemID and GetInventoryItemID("player", sid)
        return eqId and readSlotGemEnch(sid) or nil
    end)
    local rows = math.max(#LEFT_SLOTS, #RIGHT_SLOTS)
    -- 左列
    for i, slotId in ipairs(LEFT_SLOTS) do
        if slotId then
            local c = ensureCell(self, slotId, "L")
            c:ClearAllPoints(); c:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -(i - 1) * ROW_H)
            fillCell(self, c, plan[slotId], data)
        end
    end
    -- 右列（镜像）
    for i, slotId in ipairs(RIGHT_SLOTS) do
        local c = ensureCell(self, slotId, "R")
        c:ClearAllPoints(); c:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -(i - 1) * ROW_H)
        fillCell(self, c, plan[slotId], data)
    end
    -- 底部武器行
    local wy = -(rows * ROW_H) - 6
    do
        -- 武器在模型下方（10-08 纸娃娃版式）：主手图标贴中线左边、字朝左；副手图标贴中线右边、字朝右
        local mh = ensureCell(self, 16, "R")
        local oh = ensureCell(self, 17, "L")
        local ohEq = GetInventoryItemID and GetInventoryItemID("player", 17)
        local showOH = plan[17] or ohEq
        mh:ClearAllPoints(); oh:ClearAllPoints()
        if showOH then
            mh:SetPoint("TOPRIGHT", f, "TOP", -4, wy)
            oh:SetPoint("TOPLEFT", f, "TOP", 4, wy)
            fillCell(self, mh, plan[16], data)
            fillCell(self, oh, plan[17], data)
        else
            mh:SetPoint("TOPRIGHT", f, "TOP", ICON / 2, wy)     -- 只有主手：身上那件图标居中，字朝左
            fillCell(self, mh, plan[16], data)
            oh:Hide()
        end
    end
    -- 中间摘要
    local done, total = 0, 0
    for _, p in pairs(plan) do total = total + 1; if p.isComplete then done = done + 1 end end
    center.summary:Hide()      -- 用户 2026-09-05：绿字不放中间，放到上面标题行
    if self._upHdr then
        local hdr = T("GM_TITLE", "装备图") .. "   |cFF55E055" .. done .. "|r|cFFAAAAAA / " .. total .. " "
            .. T("GM_SUMMARY", "个部位已毕业") .. "|r"
        -- 美化超上限提示（台账 #142，玩家「灰色头像不会再跳动」报「这都三件美化了」）。
        -- ⭐ 网站那边认不出哪件带美化（打造时加的，物品模板上没有），
        --    但插件能**直接读你身上的物品提示**数出来 —— 是事实不是推测。
        -- ⛔ 只在真的超了（>2）时才加这一行，⛔别没事也占一行。
        if GearInsight.EmbellishNote then
            local ok, note = pcall(GearInsight.EmbellishNote, GearInsight)
            if ok and note then
                hdr = hdr .. "   |cFFFF9926" .. note .. "|r"
            end
        end
        self._upHdr:SetText(hdr)
    end
    center.legend:ClearAllPoints()
    center.legend:SetPoint("TOPLEFT", f, "TOPLEFT", PAD + 8, wy - ROW_H - 4)
    center.legend:SetWidth(GRID_W - PAD * 2 - 16)
    center.legend:SetText(T("GM_LEGEND", "小格 = 宝石 / 附魔：绿 已到位 · 黄 非推荐 · 红 缺 · 灰 无\n点 BiS 件看前5，右键看来源/坯子"))

    local WEAPON_H = ROW_H
    local h = rows * ROW_H + 6 + WEAPON_H + 6 + 30 + 8
    f:SetHeight(h)
    return -h
end
