-- 决策 HUD · 各专精开发进度（2026-10-10，更新器会话对接规格；设计稿 https://claude.ai/artifact/NAMd2CySBpJX6RpimxniX4）
-- 用户原话：「插件里就是当前专精有个进度条（没解锁的话），然后有个带当前用户信息的跳转 url 按钮可以打开，然后直接引导到网站的 HUD 专精页面，
--   然后展示打赏进度」「如果满了，就预告解锁时间，弄个倒计时模块」「全过程各端，小字解释资金用途」「1000，不要展示前端」「注意措辞」。
-- 做法：手法页（键位手法 → 手法）里，当前专精还没有决策 HUD 时，在「循环来源」上面画一块：
--   大米 / 团本两条进度（百分比 + 参与人数 + 状态）；目标达成且有开放时间 → 倒计时；已开放 → 提示更新插件；
--   「查看进度 / 支持」→ 弹窗里一条可复制的网址（带角色 / 服务器 / 区服），引导到网站专精页；每个状态都带资金用途小字。
-- ⛔ 不显示任何金额（只有 pct / n / state / launch）；措辞用「开发进度 / 支持 / 开放」，不用「解锁 / 购买 / 打赏解锁」。
-- 数据：GI_HUD_GOALS（HudGoals.lua，打包时 scripts/gi_hud_goals_lua.py 生成快照，更新器同格式覆盖）；网站链接用 GI_HUD_SLUGS（ui/HudGoalsSlugs.lua）。
-- ⛔ 新模块：在 HOLD 里，不进发行包；用户真机测完点头再解除。
GearInsight = GearInsight or {}
local P = {}
GearInsight_HudGoalsPanel = P

local _LOCALE = GearInsight.LOCALE or (GetLocale and GetLocale()) or "enUS"
local function T(key, zh)
    if _LOCALE == "zhCN" then return zh end
    local L = GearInsight.LOC or {}
    local cur = L[_LOCALE]
    if cur and cur[key] then return cur[key] end
    if _LOCALE ~= "zhTW" then local en = L["enUS"]; if en and en[key] then return en[key] end end
    return zh
end

local GOLD = { 1, 0.82, 0 }
local STATE_C = { open = { 0.54, 0.71, 1 }, scheduled = { 1, 0.82, 0.2 }, live = { 0.3, 0.86, 0.48 }, testing = { 0.84, 0.55, 1 } }
local function stateText(st)
    if st == "scheduled" then return T("HG_ST_SCHEDULED", "目标已达成") end
    if st == "live" then return T("HG_ST_LIVE", "已开放") end
    if st == "testing" then return T("HG_ST_TESTING", "测试中") end
    return T("HG_ST_OPEN", "共建中")
end

-- "2026-10-31T00:00:00+08:00" → 时间戳（UTC 秒）；解析不了返回 nil
local function isoTs(s)
    if type(s) ~= "string" then return nil end
    local Y, M, D, h, m, sec, sign, oh, om = s:match("^(%d+)-(%d+)-(%d+)T(%d+):(%d+):(%d+)([%+%-])(%d+):(%d+)$")
    if not Y then Y, M, D, h, m, sec = s:match("^(%d+)-(%d+)-(%d+)T(%d+):(%d+):(%d+)Z?$"); sign, oh, om = "+", "0", "0" end
    if not Y then return nil end
    Y, M, D = tonumber(Y), tonumber(M), tonumber(D)
    -- days from civil（公历日期 → 1970-01-01 起的天数）
    local y = (M <= 2) and (Y - 1) or Y
    local era = math.floor(y / 400)
    local yoe = y - era * 400
    local mp = (M + 9) % 12
    local doy = math.floor((153 * mp + 2) / 5) + D - 1
    local doe = yoe * 365 + math.floor(yoe / 4) - math.floor(yoe / 100) + doy
    local days = era * 146097 + doe - 719468
    local off = (tonumber(oh) * 3600 + tonumber(om) * 60) * ((sign == "-") and -1 or 1)
    return days * 86400 + tonumber(h) * 3600 + tonumber(m) * 60 + tonumber(sec) - off
end
P.IsoTs = isoTs

-- ⛔ 用显式 ASCII 字符集：%w 在某些 locale 下会把中文字节当字母，导致没编码
local function urlenc(s) return (tostring(s or ""):gsub("([^A-Za-z0-9%-%._~])", function(c) return string.format("%%%02X", c:byte()) end)) end
local REGION = { [1] = "US", [2] = "KR", [3] = "EU", [4] = "TW", [5] = "CN" }
-- 网站专精页网址：带角色名 / 服务器 / 区服 / 大米或团本 / 来源=插件，网站据此预填支持名字
function P.Url(specID, mode)
    local sl = GI_HUD_SLUGS and GI_HUD_SLUGS[specID]
    if not sl then return nil end
    local host = (_LOCALE == "zhCN") and "https://gearinsight.cn" or "https://gearinsight.app"
    local name = UnitName and UnitName("player") or ""
    local realm = (GetNormalizedRealmName and GetNormalizedRealmName()) or (GetRealmName and GetRealmName()) or ""
    local g = REGION[GetCurrentRegion and GetCurrentRegion() or 0] or "CN"
    return string.format("%s/wow/en/hud/%s/%s?c=%s&r=%s&g=%s&m=%s&s=addon", host, sl[1], sl[2], urlenc(name), urlenc(realm), g, mode or "mplus")
end

-- 复制网址弹窗（插件不能直接开浏览器）
local pop
local function showUrl(url)
    if not pop then
        pop = CreateFrame("Frame", "GearInsightHudGoalsUrl", UIParent, "BackdropTemplate"); pop:SetFrameStrata("DIALOG"); pop:SetSize(560, 120)
        pop:SetPoint("CENTER"); pop:EnableMouse(true); pop:SetMovable(true); pop:RegisterForDrag("LeftButton")
        pop:SetScript("OnDragStart", pop.StartMoving); pop:SetScript("OnDragStop", pop.StopMovingOrSizing)
        pop:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
        pop:SetBackdropColor(0.05, 0.05, 0.08, 0.97); pop:SetBackdropBorderColor(GOLD[1], GOLD[2], GOLD[3], 0.8)
        pop.t = pop:CreateFontString(nil, "OVERLAY", "GameFontNormal"); pop.t:SetPoint("TOPLEFT", 14, -12)
        pop.t:SetText(T("HG_URL_TITLE", "在浏览器打开这个网址，查看进度和支持方式"))
        pop.eb = CreateFrame("EditBox", nil, pop, "InputBoxTemplate"); pop.eb:SetSize(520, 24); pop.eb:SetPoint("TOPLEFT", 20, -40); pop.eb:SetAutoFocus(true)
        pop.eb:SetScript("OnEscapePressed", function() pop:Hide() end)
        pop.eb:SetScript("OnTextChanged", function(eb, user) if user and pop._url then eb:SetText(pop._url); eb:HighlightText() end end)   -- 只读：改了就还原
        pop.h = pop:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); pop.h:SetPoint("TOPLEFT", 16, -74)
        pop.h:SetText(T("HG_URL_HINT", "已全选：按 Ctrl+C 复制，粘贴到浏览器打开。网址里带了你的角色名和服务器，用于网站预填支持名字。"))
        pop.x = CreateFrame("Button", nil, pop, "UIPanelCloseButton"); pop.x:SetPoint("TOPRIGHT", 2, 2)
    end
    pop._url = url
    pop.eb:SetText(url); pop:Show(); pop.eb:SetFocus(); pop.eb:HighlightText()
end
P.ShowUrl = showUrl

-- ── 进度卡 ──────────────────────────────────────────────────────────────
local card
local function lane(parent, y)
    local L = {}
    L.k = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight"); L.k:SetPoint("TOPLEFT", 14, y); L.k:SetWidth(64); L.k:SetJustifyH("LEFT")
    L.bar = CreateFrame("StatusBar", nil, parent); L.bar:SetPoint("TOPLEFT", 82, y - 2); L.bar:SetSize(300, 10)
    L.bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8x8"); L.bar:SetMinMaxValues(0, 100); L.bar:SetValue(0)
    L.bg = L.bar:CreateTexture(nil, "BACKGROUND"); L.bg:SetAllPoints(); L.bg:SetColorTexture(0.12, 0.13, 0.17, 1)
    L.p = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal"); L.p:SetPoint("LEFT", L.bar, "RIGHT", 8, 0); L.p:SetWidth(44); L.p:SetJustifyH("RIGHT")
    L.st = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall"); L.st:SetPoint("LEFT", L.p, "RIGHT", 8, 0); L.st:SetWidth(90); L.st:SetJustifyH("LEFT")
    L.sub = parent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); L.sub:SetPoint("TOPLEFT", L.bar, "BOTTOMLEFT", 0, -3); L.sub:SetWidth(420); L.sub:SetJustifyH("LEFT")
    return L
end
local function build(parent)
    card = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    card:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 1 })
    card:SetBackdropColor(0.05, 0.05, 0.08, 0.7); card:SetBackdropBorderColor(GOLD[1], GOLD[2], GOLD[3], 0.35)
    card:SetHeight(184)
    P._card = card   -- 测试用
    card.title = card:CreateFontString(nil, "OVERLAY", "GameFontNormal"); card.title:SetPoint("TOPLEFT", 12, -8)
    card.upd = card:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); card.upd:SetPoint("TOPRIGHT", -12, -10); card.upd:SetJustifyH("RIGHT")
    -- 为什么要支持（10-10 用户「引导去支持的，写清楚原因」）：每个专精要单独做 + 数据接口 / 服务器 / 开发都有成本 + 达标后对所有人免费开放
    card.lede = card:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); card.lede:SetPoint("TOPLEFT", 12, -28); card.lede:SetPoint("RIGHT", card, "RIGHT", -12, 0)
    -- 10-10 截图：原因只显示一行就「…」—— 中文没有空格，要开 NonSpaceWrap 才会在字中间换行；给两行高度
    card.lede:SetJustifyH("LEFT"); card.lede:SetJustifyV("TOP"); card.lede:SetWordWrap(true); card.lede:SetHeight(32)
    if card.lede.SetNonSpaceWrap then card.lede:SetNonSpaceWrap(true) end
    if card.lede.SetMaxLines then card.lede:SetMaxLines(2) end
    card.lede:SetText(T("HG_WHY2", "每个专精的决策 HUD 都要单独做：用 AI 分析几十场 WarcraftLogs 顶尖玩家日志、学出这个专精的规则，再做成 HUD 实测。你的支持用来覆盖 AI 和计算成本，支持到目标，这个专精就对所有玩家免费开放。"))
    card.lanes = { mplus = lane(card, -64), raid = lane(card, -98) }
    card.btn = CreateFrame("Button", nil, card, "UIPanelButtonTemplate"); card.btn:SetSize(150, 24); card.btn:SetPoint("TOPRIGHT", -12, -62)
    card.btn:SetText(T("HG_BTN2", "支持这个专精 / 看进度"))
    card.btn:SetScript("OnClick", function() local u = card._specID and P.Url(card._specID, card._mode); if u then showUrl(u) end end)
    card.btn:SetScript("OnEnter", function(b) GameTooltip:SetOwner(b, "ANCHOR_TOP"); GameTooltip:SetText(T("HG_BTN2", "支持这个专精 / 看进度"), 1, 0.82, 0)
        GameTooltip:AddLine(T("HG_BTN_TIP2", "打开网站上这个专精的页面：进度、开放时间和支持方式。网址里带了你的角色名，支持榜上会写你的名字。"), 1, 1, 1, true); GameTooltip:Show() end)
    card.btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    card.fine = card:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall"); card.fine:SetPoint("BOTTOMLEFT", 12, 8); card.fine:SetPoint("RIGHT", card, "RIGHT", -12, 0)
    card.fine:SetJustifyH("LEFT"); card.fine:SetJustifyV("BOTTOM"); card.fine:SetWordWrap(true)
    if card.fine.SetNonSpaceWrap then card.fine:SetNonSpaceWrap(true) end
    -- 10-10 用户「不要说款」「就说支持 AI 和计算成本」：不用「支持款 / 到账」，原因写 AI 和计算成本
    card.fine:SetText(T("HG_FINE3", "你的支持用于 AI 和计算成本（含 WarcraftLogs 数据接口、服务器）。目标达成后，这个专精的决策 HUD 对所有玩家免费开放；支持不是购买，不附带专属权益。只统计已确认的支持。"))
    -- 动效：打开时进度条从 0 滑到目标值（0.6 秒缓出）；倒计时每秒走
    card:SetScript("OnUpdate", function(self, dt)
        self._t = (self._t or 0) + dt
        local k = math.min(1, self._t / 0.6); local e = 1 - (1 - k) ^ 3
        for _, mode in ipairs({ "mplus", "raid" }) do
            local L, g = self.lanes[mode], self._goals and self._goals[mode]
            if g then L.bar:SetValue((g.pct or 0) * e) end
        end
        self._tick = (self._tick or 0) + dt
        if self._tick >= 1 or k < 1 then self._tick = 0; P.Countdown() end
    end)
end

local function fmtCountdown(sec)
    local d = math.floor(sec / 86400); sec = sec - d * 86400
    local h = math.floor(sec / 3600); sec = sec - h * 3600
    local m = math.floor(sec / 60); local s = math.floor(sec - m * 60)
    return string.format("%s %d %s %02d:%02d:%02d", T("HG_CD", "预计开放还有"), d, T("HG_DAY", "天"), h, m, s)
end
function P.Countdown()
    if not (card and card._goals) then return end
    for _, mode in ipairs({ "mplus", "raid" }) do
        local L, g = card.lanes[mode], card._goals[mode]
        if g then
            local n = g.n or 0
            local people = (n > 0) and (T("HG_PEOPLE", "{n} 位玩家参与"):gsub("{n}", tostring(n))) or T("HG_PEOPLE0", "还没有人参与，来做第一个")
            if g.state == "scheduled" then
                local ts = tonumber(g.launchTs) or isoTs(g.launch)   -- 更新器 0.2.33 起多给 launchTs（unix 秒），没有就自己解析 ISO
                local left = ts and (ts - (time and time() or 0))
                L.sub:SetText(left and left > 0 and ("|cffffd100" .. fmtCountdown(left) .. "|r  |cff888888" .. people .. "|r") or ("|cffffd100" .. T("HG_SOON", "即将开放") .. "|r"))
            elseif g.state == "live" then L.sub:SetText("|cff4ddb7a" .. T("HG_LIVE_NOTE", "已开放，更新插件即可使用。") .. "|r")
            elseif g.state == "testing" then L.sub:SetText("|cffd58cff" .. T("HG_TESTING_NOTE", "测试中，很快开放。") .. "|r")
            else L.sub:SetText(people) end
        end
    end
end

-- 当前专精
local function curSpec()
    local i = GetSpecialization and GetSpecialization()
    if not i then return nil end
    local id, name = GetSpecializationInfo(i)
    return id, name
end
-- 当前专精要不要显示：有数据、有网站链接、不是已经能用 GI 决策 HUD 的专精
function P.ShouldShow()
    if GearInsightDB and GearInsightDB.hudGoalsOff then return false end
    local id = curSpec()
    if not (id and GI_HUD_GOALS and GI_HUD_GOALS.specs and GI_HUD_GOALS.specs[id] and GI_HUD_SLUGS and GI_HUD_SLUGS[id]) then return false end
    -- 10-10 用户「血DK大米的进度条呢」：已经有决策 HUD 的专精（血 DK 大米），只要还有没开放的项（团本版）也显示 ——
    --   已开放的那一行写「已开放」，没开放的照常显示进度和支持
    local g = GI_HUD_GOALS.specs[id]
    for _, mode in ipairs({ "mplus", "raid" }) do
        if g[mode] and g[mode].state ~= "live" then return true end
    end
    local BR = GearInsight_BloodRot
    if BR and BR.Available and BR.Available() then return false end
    return true
end

-- 手法页调用：在 y 处画卡片，返回下一段的 y；不显示时原样返回 y
function P.Draw(parent, y)
    if not P.ShouldShow() then if card then card:Hide() end; return y end
    if not card or card:GetParent() ~= parent then build(parent) end
    local id, specName = curSpec()
    local goals = GI_HUD_GOALS.specs[id]
    card._specID, card._goals = id, goals
    -- 「查看进度 / 支持」带离目标更近的那一项
    card._mode = ((goals.raid and goals.raid.state == "open" and (goals.raid.pct or 0) > ((goals.mplus and goals.mplus.pct) or 0)) and "raid") or "mplus"
    card:ClearAllPoints(); card:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, y); card:SetPoint("RIGHT", parent, "RIGHT", -12, 0)
    card.title:SetText(T("HG_TITLE_PRE", "决策 HUD ·") .. " " .. (specName or "") .. " " .. T("HG_TITLE_POST", "开发进度"))
    local upd = GI_HUD_GOALS.updated or ""
    card.upd:SetText(upd ~= "" and (T("HG_UPDATED", "数据更新于") .. " " .. upd:sub(6, 10) .. " " .. upd:sub(12, 16)) or "")
    for mode, L in pairs(card.lanes) do
        local g = goals[mode] or {}
        L.k:SetText(mode == "mplus" and T("HG_MPLUS", "大米") or T("HG_RAID", "团本"))
        local c = STATE_C[g.state or "open"] or STATE_C.open
        L.bar:SetStatusBarColor(c[1], c[2], c[3], 1)
        L.p:SetText(string.format("%d%%", g.pct or 0))
        L.st:SetText(stateText(g.state)); L.st:SetTextColor(c[1], c[2], c[3])
    end
    if not card:IsShown() or card._shownFor ~= id then card._t = 0 end   -- 换专精 / 重新打开时进度条重新滑一次
    card._shownFor = id
    card:Show()
    P.Countdown()
    return y - 184 - 10
end
