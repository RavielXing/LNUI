-- 血 DK 决策 HUD（2026-10-10，方案稿 https://claude.ai/artifact/SFoVgtmLX5oxMETMh91fnG ，用户定：A 分轨面板 = 训练模式，B 时间轴 = 实战模式）。
-- 用户原话：当前要做的技能决策 + 做决策所依据的东西（触发的 buff 高亮、资源条、技能层数、buff / debuff、血量与减伤、
--   ≥ 60 秒大招与 < 60 秒短冷却分轨、减伤单独一轨），「只要分支里有判断且战斗中拿得到，就显示出来并用文字告诉用户」；
--   「字会错位，非常难看……要设计得非常高端」。
-- 做法：
--   · 固定栅格：每条轨道左侧固定标签列 + 右侧内容；所有元素 TOPLEFT 锚定、宽高写死；数字用等宽字体右对齐；图标不嵌进文字（|T|t 会把基线顶歪）。
--   · 字体：media 下自带思源黑体（Noto Sans SC，OFL）子集 + JetBrains Mono 数字；读不到就退回游戏字体。
--   · 数据：全部来自 BloodRot.lua（E.Recommend / E.Tracks / E.Cd / E.Feedback），这里不做任何推算。
--   · 血量：12.x 自身血量战斗中是保密值，只能交给血条控件「显示」，不能拿来判断 → 血条 + 40% 红线 + 减伤就绪并排，由玩家判断。
-- 挂法：LayoutPage 钉板在鲜血专精、没有固定起手序列时，把整块区域交给 H.Render(f, br)；切走时 H.Detach(f) 再由钉板自己 Redraw。
-- ⛔ 在 HOLD 里（和 BloodRot 一起），不进发行包；文字暂时写死中文，解除 HOLD 前要进 locale。
local E = GearInsight_BloodRot
if not E then return end
local H = {}
GearInsight_BloodHud = H

-- 多语言（10-10 英文 / 台服客户端也能用）：文字控件的 SetText、悬停提示、聊天提示统一在显示时过 Tr（core/BloodLocale.lua）
local Tr = (GearInsight_BloodL and GearInsight_BloodL.Tr) or function(s) return s end
local Short = (GearInsight_BloodL and GearInsight_BloodL.Short) or function(s) return s end   -- 地方小的标签：英文用缩写（DRW / D&D / Bone…）
local GameTooltip = setmetatable({}, { __index = function(_, k)
    local g = _G.GameTooltip
    local f = g and g[k]
    if type(f) ~= "function" then return f end
    -- 悬停提示用游戏字体：→ / — 在游戏字体里可能是方框，一律换成 ASCII（各语言都换）
    if k == "SetText" or k == "AddLine" then return function(_, t, ...)
        t = Tr(t); if type(t) == "string" then t = t:gsub("→", "->"):gsub("—", "-") end
        return f(g, t, ...)
    end end
    return function(_, ...) return f(g, ...) end
end })
local MEDIA = "Interface\\AddOns\\GearInsight_Layout\\media\\"
-- ⛔ 字体文件名带版本号（10-10 截图：重开游戏后新加的字仍是方框 —— 游戏一直在用第一版字体文件）。
--   换字体就改版本号：游戏重启前找不到新文件 → SetFont 失败 → 自动退回游戏字体（字全）；重启后读新文件。
--   版本号和 scripts/gi_blood_hud_fonts.py 的 FONT_VER、gi_pack_release.py 的 HOLD 一起改
local FONT_VER = "v2"
local SANS, SANS_B, MONO = MEDIA .. "GISans-Medium-" .. FONT_VER .. ".ttf", MEDIA .. "GISans-Bold-" .. FONT_VER .. ".ttf", MEDIA .. "GIMono-Bold.ttf"
local WHITE = "Interface\\Buttons\\WHITE8x8"

-- 配色（和方案稿一致）：金 = 依据 / 主推；蓝 = 符能；红 = 符文；黄 = 触发；浅蓝 = 短冷却；紫 = 大招；青 = 减伤
local C = {
    panel = { 0.055, 0.063, 0.086, 0.94 }, line = { 0.149, 0.165, 0.204, 1 }, line2 = { 0.204, 0.224, 0.278, 1 },
    ink = { 0.914, 0.902, 0.875 }, ink2 = { 0.663, 0.647, 0.608 }, ink3 = { 0.424, 0.416, 0.392 },
    gold = { 0.886, 0.722, 0.361 }, rp = { 0.247, 0.714, 0.902 }, rune = { 0.784, 0.196, 0.235 },
    proc = { 0.949, 0.757, 0.306 }, short = { 0.541, 0.706, 1 }, major = { 0.835, 0.549, 1 }, def = { 0.247, 0.780, 0.627 },
    hp = { 0.824, 0.227, 0.227 }, ok = { 0.294, 0.827, 0.482 }, bad = { 1, 0.541, 0.298 }, debuff = { 0.85, 0.25, 0.25 },
}
local function hex(c) return string.format("%02x%02x%02x", math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5)) end

local NAME = { [49998] = "灵打", [206930] = "心打", [433895] = "吸血鬼打击", [50842] = "血沸", [43265] = "凋零", [152280] = "凋零",
               [195182] = "骨髓分裂", [195292] = "抚摩", [49028] = "符文刃舞", [55233] = "吸血鬼之血", [48792] = "冰封之韧",
               [48707] = "反魔法护罩", [194679] = "符文分流",
               [47528] = "心灵冰冻", [221562] = "窒息", [49576] = "死亡之握", [108199] = "血魔之握", [56222] = "黑暗命令" }
-- 触发：名字 / 图标下短名 / 效果 / 该怎么按 / 对应规则表里的技能标签
local PROC = {
    boil = { name = "沸点", short = "沸点", eff = "血沸伤害 +50%", act = "血沸", lab = "血沸", actId = 50842, eff2 = "血沸伤害 +50%" },
    scourge = { name = "赤色天灾", short = "天灾", eff = "下一个死神凋零免费、不等冷却", act = "死神凋零", lab = "凋零", actId = 43265, eff2 = "凋零免费、不等冷却" },
    vs = { name = "吸血鬼打击", short = "吸血打击", eff = "心打键变成吸血鬼打击：回血 + 叠鲜血女王精华", act = "心打键（吸血鬼打击）", lab = "心打", actId = 433895, keyId = 206930, eff2 = "回血 + 叠精华", act2 = "吸血鬼打击" },
    debt = { name = "血债满层", short = "血债", eff = "骨髓分裂吃满套装加成", act = "骨髓分裂", lab = "骨髓", actId = 195182, eff2 = "骨髓分裂吃满加成" },
}
local BUFF_INFO = {
    [195181] = { src = "骨髓分裂（+3 层）、抚摩（+2 层）", eff = "每层减伤，持续 30 秒", aff = "影响你的承伤；层数太低时规则表会先推骨髓分裂 / 抚摩",
                 how = "平时保持 8～12 层，快到 30 秒或掉到 5 层以下就补；补太勤是浪费符文",
                 l1 = "每层减伤；低了补（骨髓分裂 +3 / 抚摩 +2）", l2 = "保持 8～12 层，30 秒内或 5 层以下就补" },
    [433925] = { src = "吸血鬼打击（每次 +1 层，最多 7 层，萨莱因英雄天赋）", eff = "加急：层数越高越快",
                 aff = "加急让符文回得更快、公共冷却更短 → 心打 / 骨髓分裂 / 灵打每分钟能多按几下",
                 how = "心打键亮成吸血鬼打击就按，开符文刃舞前最好叠满 7 层",
                 l1 = "吸血鬼打击叠层 → 加急，多按几下", l2 = "心打键亮成吸血鬼打击就按，刃舞前叠满 7 层" },
    [43265] = { src = "死神凋零（赤色天灾触发时免费）", eff = "脚下一片区域", aff = "心打站在凋零里会多打目标",
                how = "大米两只以上怪就保持常驻；高手一场 115 次凋零里 45 次是自己补的",
                l1 = "站在凋零里，心打会多打几个目标", l2 = "两只以上怪就保持常驻，没了自己补" },
    [49028] = { src = "符文刃舞（90 秒大招）", eff = "持续 12 秒，召唤符文武器一起打", aff = "刃舞期间只打吸血鬼打击和灵打（高手刃舞里心打 0 次）",
                how = "先铺凋零 → 饰品 → 刃舞",
                l1 = "12 秒爆发：只打吸血鬼打击和灵打", l2 = "先铺凋零 → 饰品 → 刃舞" },
}
local BUFF_TIP = {}
for id, b in pairs(BUFF_INFO) do BUFF_TIP[id] = b.eff end
local function buffTipLines(id)
    local b = BUFF_INFO[id]
    if not b then return {} end
    return { "来源：" .. b.src, "效果：" .. b.eff, "影响：" .. b.aff, "怎么用：" .. b.how }
end
local CTRL_TIP = {   -- 控制轨悬停：用途
    [47528] = "打断：目标读条时按，能打断就会亮成「打断！」",
    [221562] = "单体昏迷：打断冷却中时补控，或控危险小怪",
    [49576] = "死亡之握：把一只拉到身边（远程怪 / 跑掉的怪）",
    [108199] = "血魔之握：把周围的怪拉到一起，方便凋零 / 血沸 AOE",
    [56222] = "黑暗命令：嘲讽，怪跑去打队友时用",
}
local SHORT_NAME_CTRL = { [47528] = "打断", [221562] = "窒息", [49576] = "死握", [108199] = "血魔握", [56222] = "嘲讽" }
local SHORT_NAME = { [50842] = "血沸", [43265] = "凋零", [55233] = "吸血", [49028] = "刃舞", [194679] = "分流", [48792] = "冰韧", [48707] = "反魔" }

-- ── 基础件 ──────────────────────────────────────────────────────────────
local function fs(parent, size, kind, layer)
    local s = parent:CreateFontString(nil, layer or "OVERLAY")
    local path = (kind == "mono") and MONO or ((kind == "bold") and SANS_B or SANS)
    -- 繁中客户端：自带字体只收了简体字 → 正文改用游戏字体（繁体字全）；数字 / 键帽仍用等宽字体
    if kind ~= "mono" and GearInsight_BloodL and GearInsight_BloodL.LOC == "zhTW" then path = STANDARD_TEXT_FONT end
    if not s:SetFont(path, size, "") then s:SetFont(STANDARD_TEXT_FONT, size, "") end
    s:SetShadowColor(0, 0, 0, 0.9); s:SetShadowOffset(1, -1)
    s:SetJustifyH("LEFT"); s:SetJustifyV("MIDDLE"); s:SetWordWrap(false)
    local st, sft = s.SetText, s.SetFormattedText
    s.SetText = function(self, t, ...) return st(self, Tr(t), ...) end
    s.SetFormattedText = function(self, f, ...) return sft(self, Tr(f), ...) end
    return s
end
local function tex(parent, layer, c, a)
    local t = parent:CreateTexture(nil, layer or "ARTWORK"); t:SetTexture(WHITE)
    if c then t:SetVertexColor(c[1], c[2], c[3], a or c[4] or 1) end
    return t
end
local function hline(parent, y, w)
    local t = tex(parent, "BORDER", C.line); t:SetPoint("TOPLEFT", 0, y); t:SetSize(w, 1); return t
end
local function setColor(s, c, a) s:SetTextColor(c[1], c[2], c[3], a or 1) end

-- 图标件：图标 + 1 像素描边 + 冷却扇形 + 中间倒计时 + 右下键帽 + 左上层数 / 充能 + 外发光
local function icon(parent, size)
    local b = CreateFrame("Frame", nil, parent); b:SetSize(size, size)
    b.bg = tex(b, "BACKGROUND", { 0, 0, 0, 0.6 }); b.bg:SetAllPoints()
    b.ic = b:CreateTexture(nil, "ARTWORK"); b.ic:SetPoint("TOPLEFT", 1, -1); b.ic:SetPoint("BOTTOMRIGHT", -1, 1); b.ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    b.edge = {}
    for i, p in ipairs({ { "TOPLEFT", "TOPRIGHT", 0, 1 }, { "BOTTOMLEFT", "BOTTOMRIGHT", 0, 1 }, { "TOPLEFT", "BOTTOMLEFT", 1, 0 }, { "TOPRIGHT", "BOTTOMRIGHT", 1, 0 } }) do
        local e = tex(b, "OVERLAY", C.line2); e:SetPoint(p[1]); e:SetPoint(p[2])
        if p[3] == 0 then e:SetHeight(1) else e:SetWidth(1) end
        b.edge[i] = e
    end
    b.glow = b:CreateTexture(nil, "BACKGROUND", nil, -1); b.glow:SetTexture("Interface\\SpellActivationOverlay\\IconAlert")
    b.glow:SetTexCoord(0.00781250, 0.50781250, 0.27734375, 0.52734375); b.glow:SetPoint("TOPLEFT", -size * 0.28, size * 0.28); b.glow:SetPoint("BOTTOMRIGHT", size * 0.28, -size * 0.28)
    b.glow:SetBlendMode("ADD"); b.glow:Hide()
    b.cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate"); b.cd:SetAllPoints(b.ic)
    if b.cd.SetHideCountdownNumbers then b.cd:SetHideCountdownNumbers(true) end
    if b.cd.SetDrawEdge then b.cd:SetDrawEdge(false) end
    local top = CreateFrame("Frame", nil, b); top:SetAllPoints(); top:SetFrameLevel(b.cd:GetFrameLevel() + 2)
    b.timer = fs(top, math.max(9, math.floor(size * 0.36)), "mono"); b.timer:SetPoint("TOP", 0, -2); b.timer:SetJustifyH("CENTER")
    -- 键帽（10-10 截图「键帽太不明显了」）：做成一颗实体按键 —— 深色底板 + 金边 + 大号等宽字，压出图标右下角 3 像素；
    --   b.key 仍是「有 SetText 的东西」，调用方不用改
    local capH = math.max(13, math.floor(size * 0.42))
    local cap = CreateFrame("Frame", nil, top); cap:SetHeight(capH); cap:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 3, -3)
    cap:SetFrameLevel(top:GetFrameLevel() + 1)
    cap.plate = tex(cap, "BACKGROUND", { 0.03, 0.03, 0.045, 0.96 }); cap.plate:SetAllPoints()
    cap.shine = tex(cap, "BORDER", { 1, 1, 1, 0.07 }); cap.shine:SetPoint("TOPLEFT", 1, -1); cap.shine:SetPoint("TOPRIGHT", -1, -1); cap.shine:SetHeight(math.floor(capH / 2))
    for _, pt in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
        local e = tex(cap, "ARTWORK", C.gold); e:SetPoint(pt[1]); e:SetPoint(pt[2]); if pt[3] then e:SetHeight(1) else e:SetWidth(1) end
    end
    cap.t = fs(cap, math.max(9, math.floor(size * 0.34)), "mono"); cap.t:SetPoint("CENTER", 0, 0); cap.t:SetJustifyH("CENTER"); cap.t:SetTextColor(1, 0.86, 0.42)
    cap:Hide()
    -- 图标下方的名字（10-10 截图「这里触发了啥，啥效果」：图标不认识 → 一律在下面写名字 / 层数）
    b.nm = fs(b, 9); b.nm:SetPoint("TOP", b, "BOTTOM", 0, -2); b.nm:SetWidth(size + 10); b.nm:SetJustifyH("CENTER"); setColor(b.nm, C.ink3); b.nm:Hide()
    do local base = b.nm.SetText; b.nm.SetText = function(self, t, ...) return base(self, Short(t), ...) end end   -- 图标下名字走缩写
    -- 悬停说明：b._tipT 标题，b._tipL 若干行
    b:SetScript("OnEnter", function(x)
        if not x._tipT then return end
        GameTooltip:SetOwner(x, "ANCHOR_TOP"); GameTooltip:SetText(x._tipT, 1, 0.82, 0)
        for _, l in ipairs(x._tipL or {}) do if l ~= "" then GameTooltip:AddLine(l, 1, 1, 1, true) end end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b.capFrame = cap
    b.key = { SetText = function(_, txt)
        if not txt or txt == "" then cap:Hide(); return end
        if txt == "—" then cap.t:SetTextColor(0.55, 0.55, 0.55) else cap.t:SetTextColor(1, 0.86, 0.42) end
        cap.t:SetText(txt)
        cap:SetWidth(math.max(capH, math.ceil(cap.t:GetStringWidth() or 8) + 8)); cap:Show()
    end }
    b.count = fs(top, math.max(8, math.floor(size * 0.3)), "mono"); b.count:SetPoint("BOTTOMLEFT", 2, 1); setColor(b.count, C.ink)
    return b
end
local function iconEdge(b, c, a) for _, e in ipairs(b.edge) do e:SetVertexColor(c[1], c[2], c[3], a or 1) end end
-- 状态：on（亮 + 色边 + 外发光）/ ready（亮 + 绿边）/ cd（暗 + 扇形）/ off（暗）
local function iconState(b, state, c)
    if state == "on" then b.ic:SetDesaturated(false); b:SetAlpha(1); iconEdge(b, c or C.proc); b.glow:SetVertexColor((c or C.proc)[1], (c or C.proc)[2], (c or C.proc)[3], 0.85); b.glow:Show()
    elseif state == "ready" then b.ic:SetDesaturated(false); b:SetAlpha(1); iconEdge(b, C.ok); b.glow:Hide()
    elseif state == "cd" then b.ic:SetDesaturated(true); b:SetAlpha(0.9); iconEdge(b, C.line2); b.glow:Hide()
    else b.ic:SetDesaturated(true); b:SetAlpha(0.38); iconEdge(b, C.line2); b.glow:Hide() end
end
local function fmtLeft(s)
    if not s or s <= 0 then return "" end
    if s >= 60 then return string.format("%d:%02d", math.floor(s / 60), math.floor(s % 60)) end
    if s >= 10 then return tostring(math.floor(s + 0.5)) end
    return string.format("%.1f", s)
end
local function swipe(b, left, dur)
    if left and left > 0 and dur and dur > 0 then b.cd:SetCooldown(GetTime() - (dur - left), dur) else b.cd:Clear() end
end

-- 键帽缩写（10-10 截图：中文客户端 GetBindingText 给「上档键-4」，数字字体里是方框）：用原始键名自己缩写，只出 ASCII
--   SHIFT-4 → S4，CTRL-SHIFT-F → CSF，ALT-BUTTON4 → AM4，MOUSEWHEELUP → WU，NUMPAD5 → N5
local function shortKey(k)
    if type(k) ~= "string" or k == "" then return "" end
    local mods, key = "", k
    for _ = 1, 4 do
        local m, rest = key:match("^(%u+)%-(.+)$")
        if not m then break end
        if m == "SHIFT" then mods = mods .. "S" elseif m == "CTRL" then mods = mods .. "C" elseif m == "ALT" then mods = mods .. "A" elseif m == "META" then mods = mods .. "M" else break end
        key = rest
    end
    key = key:gsub("^BUTTON(%d+)$", "M%1"):gsub("^MOUSEWHEELUP$", "WU"):gsub("^MOUSEWHEELDOWN$", "WD"):gsub("^NUMPAD", "N")
        :gsub("^SPACE$", "SP"):gsub("^BACKSPACE$", "BS"):gsub("^ESCAPE$", "ESC"):gsub("^PAGEUP$", "PU"):gsub("^PAGEDOWN$", "PD")
    key = key:gsub("[^%w%p]", "")
    return mods .. key
end
-- 键帽：BloodRot 的 keyOf 会扫宏，按 2 秒缓存
local keyCache, keyAt = {}, 0
local function keyOf(id)
    local t = GetTime()
    if t - keyAt > 2 then keyCache, keyAt = {}, t end
    if keyCache[id] == nil then keyCache[id] = shortKey(E.KeyOf and E.KeyOf(id, true)) end
    local k = keyCache[id]
    return k
end
-- 主推是饰品时按物品 / /use 宏找键（10-10 截图「这里饰品没打键帽」）
local function mainKey(br)
    if br.trinketItem then
        local k = shortKey(E.ItemKeyOf and E.ItemKeyOf(br.trinketItem, br.trinketSlot))
        if k ~= "" then return k end
    end
    return keyOf(br.a)
end

-- 血条：保密值只能「交给控件显示」。依次试几种写法，哪种能用就用哪种（只试一次，结果记在 H.hpMode，悬停能看）
local hpCurve
local function setupHp(bar)
    bar.mode = nil
    local okMax = pcall(bar.SetMinMaxValues, bar, 0, UnitHealthMax("player"))
    local okVal = okMax and pcall(bar.SetValue, bar, UnitHealth("player"))
    if okVal then bar.mode = "raw" end
    if C_CurveUtil and C_CurveUtil.CreateColorCurve and CreateColor and UnitHealthPercent then
        local ok = pcall(function()
            hpCurve = C_CurveUtil.CreateColorCurve()
            if hpCurve.SetType and Enum and Enum.LuaCurveType then hpCurve:SetType(Enum.LuaCurveType.Step) end
            hpCurve:AddPoint(0, CreateColor(1, 0.16, 0.16, 1))
            hpCurve:AddPoint(0.4, CreateColor(0.82, 0.23, 0.23, 1))
            hpCurve:AddPoint(0.401, CreateColor(0.55, 0.13, 0.13, 1))
        end)
        if not ok then hpCurve = nil end
    end
    H.hpMode = bar.mode or "none"
end
local function updateHp(bar, pct)
    if bar.mode ~= "raw" then return end
    pcall(bar.SetMinMaxValues, bar, 0, UnitHealthMax("player"))
    pcall(bar.SetValue, bar, UnitHealth("player"))
    if hpCurve then
        local ok, col = pcall(UnitHealthPercent, "player", true, hpCurve)
        if ok and col and col.GetRGBA then pcall(function() bar:GetStatusBarTexture():SetVertexColor(col:GetRGBA()) end) end
    end
    if pct and CurveConstants and CurveConstants.ScaleTo100 then
        local ok, v = pcall(UnitHealthPercent, "player", true, CurveConstants.ScaleTo100)
        if ok then pcall(pct.SetFormattedText, pct, "%d%%", v) else pct:SetText("") end
    end
end

-- ── 共用小件 ──────────────────────────────────────────────────────────
-- 依据小标签（最多 3 个）：on = 金点 + 亮字 + 浅金底；off = 灰点暗字（「没有 X」也是依据）
local function basisChips(parent, n)
    local chips = {}
    for i = 1, n do
        local c = CreateFrame("Frame", nil, parent); c:SetHeight(18)
        c.bg = tex(c, "BACKGROUND", C.gold, 0.1); c.bg:SetAllPoints()
        c.edge = tex(c, "BORDER", C.line2); c.edge:SetPoint("TOPLEFT"); c.edge:SetPoint("BOTTOMLEFT"); c.edge:SetWidth(2)
        c.dot = tex(c, "ARTWORK", C.gold); c.dot:SetSize(5, 5); c.dot:SetPoint("LEFT", 7, 0)
        c.t = fs(c, 11); c.t:SetPoint("LEFT", 16, 0)
        chips[i] = c
    end
    return chips
end
local function drawChips(chips, basis, x0, y, maxW)
    local x = x0
    for i, c in ipairs(chips) do
        local b = basis and basis[i]
        if b then
            c.t:SetText(b.text)
            local w = math.ceil((c.t:GetStringWidth() or 60)) + 24
            if x + w > x0 + maxW then c:Hide() else
                c:ClearAllPoints(); c:SetPoint("TOPLEFT", c:GetParent(), "TOPLEFT", x, y); c:SetWidth(w)
                if b.on then c.bg:SetAlpha(0.1); c.edge:SetVertexColor(C.gold[1], C.gold[2], C.gold[3], 1); c.dot:SetVertexColor(C.gold[1], C.gold[2], C.gold[3], 1); setColor(c.t, C.ink)
                else c.bg:SetAlpha(0.03); c.edge:SetVertexColor(C.line2[1], C.line2[2], C.line2[3], 1); c.dot:SetVertexColor(C.ink3[1], C.ink3[2], C.ink3[3], 1); setColor(c.t, C.ink2) end
                c:Show(); x = x + w + 6
            end
        else c:Hide() end
    end
end
local function litTracks(basis, keyA)
    local lit = {}
    for _, b in ipairs(basis or {}) do lit[b.track] = true end
    if keyA == "rp" or keyA == "rp_hi" then lit["资源"] = true end
    if keyA == "proc" or keyA == "bone" or keyA == "dnd" then lit["触发"] = true end
    if keyA == "burst" then lit["大招"] = true end
    return lit
end
-- 符能条：45（够灵打）/ 93（快溢出）两根判断线；理由指向哪根点亮哪根
local function rpBar(parent, w)
    local r = CreateFrame("Frame", nil, parent); r:SetSize(w, 10)
    r.bg = tex(r, "BACKGROUND", { 0.106, 0.118, 0.149, 1 }); r.bg:SetAllPoints()
    r.fill = tex(r, "ARTWORK", C.rp); r.fill:SetPoint("TOPLEFT"); r.fill:SetPoint("BOTTOMLEFT"); r.fill:SetWidth(1)
    -- 真实符能（10-10 截图：推算 ~44、实际 31）：和血条一样，保密值只交给 StatusBar 显示；能显示就用它，推算的那根藏起来
    r.sb = CreateFrame("StatusBar", nil, r); r.sb:SetAllPoints(); r.sb:SetStatusBarTexture(WHITE); r.sb:SetStatusBarColor(C.rp[1], C.rp[2], C.rp[3], 1)
    r.real = pcall(r.sb.SetMinMaxValues, r.sb, 0, UnitPowerMax("player", 6)) and pcall(r.sb.SetValue, r.sb, UnitPower("player", 6))
    r.sb:SetShown(r.real and true or false)
    -- 消耗 / 产出可视化（10-10 用户「当前技能消耗和目前有的能量之间的潜在表现」）：
    --   贴着真实填充的右沿画一段：产出 = 往右的半透明段（+17），消耗 = 往左的红段（-45）；裁在条里面，超出的看得出溢出 / 不够
    r.clip = CreateFrame("Frame", nil, r); r.clip:SetAllPoints(); r.clip:SetClipsChildren(true); r.clip:SetFrameLevel(r.sb:GetFrameLevel() + 1)
    r.ghost = tex(r.clip, "OVERLAY", { 1, 1, 1, 0.35 }); r.ghost:SetHeight(10); r.ghost:Hide()
    r.dl = fs(r, 10, "mono"); r.dl:SetPoint("BOTTOMRIGHT", r, "TOPRIGHT", 0, 2); r.dl:SetJustifyH("RIGHT")
    r.tk = {}
    for i, v in ipairs({ 45, 93 }) do
        local k = tex(r, "OVERLAY", { 1, 1, 1, 0.35 }); k:SetSize(1, 16); k:SetPoint("TOPLEFT", math.floor(w * v / 125), 3)
        local l = fs(r, 9, "mono"); l:SetPoint("BOTTOM", k, "TOP", 0, 1); l:SetText(tostring(v)); setColor(l, C.ink3)
        r.tk[i] = { k = k, l = l }
    end
    return r
end
local function drawRp(r, w, rp, mx, keyA, cost, valueFs)
    rp = math.max(0, math.min(mx, rp or 0))
    r.fill:SetWidth(math.max(1, w * rp / mx))
    if r.real then
        r.real = pcall(r.sb.SetMinMaxValues, r.sb, 0, UnitPowerMax("player", 6)) and pcall(r.sb.SetValue, r.sb, UnitPower("player", 6))
        r.sb:SetShown(r.real and true or false)
    end
    r.fill:SetShown(not r.real)
    -- 数值：能显示真实值就写真实值（不带 ~），否则写推算值
    if valueFs then
        local okv = r.real and pcall(valueFs.SetFormattedText, valueFs, "%d", UnitPower("player", 6))
        if not okv then valueFs:SetText("~" .. math.floor(rp + 0.5)) end
    end
    -- 幽灵段：锚在当前填充（真实条的填充贴图 / 推算条）的右沿
    local edge = r.real and r.sb:GetStatusBarTexture() or r.fill
    local d = cost and cost.rp
    if d and d ~= 0 then
        r.ghost:ClearAllPoints()
        -- 涨 = 绿、花 = 红（10-10 用户「涨和用能量的趋势是不是颜色区分下」；原来涨是白色，看不出是「往上」）
        if d > 0 then r.ghost:SetPoint("LEFT", edge, "RIGHT", 0, 0); r.ghost:SetVertexColor(0.3, 0.9, 0.45, 0.6)
        else r.ghost:SetPoint("RIGHT", edge, "RIGHT", 0, 0); r.ghost:SetVertexColor(1, 0.25, 0.2, 0.55) end
        r.ghost:SetWidth(math.max(1, w * math.abs(d) / mx)); r.ghost:Show()
        r.dl:SetText(d > 0 and ("|cff4ddb7a+" .. d .. "|r") or ("|cffff6a5a" .. d .. "|r"))
    else r.ghost:Hide(); r.dl:SetText("") end
    local c = (rp >= 93) and { 1, 0.35, 0.29 } or ((rp >= 45) and C.gold or C.rp)
    r.fill:SetVertexColor(c[1], c[2], c[3], 1)
    local dsNo = E.Usable and not E.Usable("灵打")
    for i, key in ipairs({ "rp", "rp_hi" }) do
        local on = keyA == key or (key == "rp" and keyA == "rhythm") or (i == 1 and dsNo)
        local c = (i == 1 and dsNo) and { 1, 0.35, 0.3 } or C.gold
        r.tk[i].k:SetVertexColor(on and c[1] or 1, on and c[2] or 1, on and c[3] or 1, on and 1 or 0.35); r.tk[i].k:SetWidth(on and 2 or 1)
        setColor(r.tk[i].l, on and c or C.ink3)
    end
end
local function rpTip(r)
    r:EnableMouse(true)
    r:SetScript("OnEnter", function(x) GameTooltip:SetOwner(x, "ANCHOR_TOP"); GameTooltip:SetText("符能（插件推算）", 1, 0.82, 0)
        GameTooltip:AddLine("45 线：够放一次灵打。93 线：再攒就溢出浪费，顶尖玩家这时会灵打。", 1, 1, 1, true)
        GameTooltip:AddLine("条尾巴上那一段 = 主推这一下的变化：绿色往右 = 会攒多少（碰到右头就溢出），红色往左 = 会花掉多少（红段比蓝条长 = 不够）。", 1, 1, 1, true)
        GameTooltip:AddLine("条本身是游戏给的真实符能（只能显示）；插件的判断用按施法推算的值，并且会先问游戏「这个技能能不能按」。", 0.7, 0.7, 0.7, true); GameTooltip:Show() end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
end
local function runePips(parent)
    local p = {}
    for i = 1, 6 do
        local f = CreateFrame("Frame", nil, parent); f:SetSize(14, 10)
        f.bg = tex(f, "BACKGROUND", { 0.165, 0.173, 0.2, 1 }); f.bg:SetAllPoints()
        f.fill = tex(f, "ARTWORK", C.rune, 0.45); f.fill:SetPoint("BOTTOMLEFT"); f.fill:SetPoint("BOTTOMRIGHT"); f.fill:SetHeight(1)
        p[i] = f
    end
    return p
end
local function runeEdge(f, c)
    if not f.edge then
        f.edge = {}
        for i, pt in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
            -- 10-10 截图「这是啥意思」：边框改 1 像素、整圈画在格子外面 2 像素处，格子本身不被压住
            local e = f:CreateTexture(nil, "OVERLAY"); e:SetTexture(WHITE)
            local ox = (pt[1]:find("LEFT") and -2 or 2); local oy = (pt[1]:find("TOP") and 2 or -2)
            local ox2 = (pt[2]:find("LEFT") and -2 or 2); local oy2 = (pt[2]:find("TOP") and 2 or -2)
            e:SetPoint(pt[1], ox, oy); e:SetPoint(pt[2], ox2, oy2)
            if pt[3] then e:SetHeight(1) else e:SetWidth(1) end
            f.edge[i] = e
        end
    end
    for _, e in ipairs(f.edge) do if c then e:SetVertexColor(c[1], c[2], c[3], 1); e:Show() else e:Hide() end end
end
local function runeTip(p)
    for _, f in ipairs(p) do
        f:EnableMouse(true)
        f:SetScript("OnEnter", function(x) GameTooltip:SetOwner(x, "ANCHOR_TOP"); GameTooltip:SetText("符文（游戏直接给，准确）", 1, 0.82, 0)
            GameTooltip:AddLine("亮红 = 能用；暗格里的红色往上涨 = 正在回复。", 1, 1, 1, true)
            GameTooltip:AddLine("金框 + 变暗 = 主推这一下要花掉的符文（心打 / 凋零 1 个，骨髓分裂 2 个）；红框 = 还差的。", 1, 1, 1, true)
            GameTooltip:Show() end)
        f:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
end
local function drawRunes(p, runes, need)
    local n = 0
    for _, r in ipairs(runes) do if r.ready then n = n + 1 end end
    -- 主推要吃几个符文：就绪的前 need 格描金；不够的那几格（未就绪）描红（10-10「消耗和现有的潜在表现」）
    for i, f in ipairs(p) do
        if need and need > 0 and i <= need then runeEdge(f, (i <= n) and C.gold or { 1, 0.3, 0.25 }) else runeEdge(f, nil) end
        f._spend = need and need > 0 and i <= need and i <= n
    end
    n = 0
    for i, f in ipairs(p) do
        local r = runes[i] or {}
        if r.ready then n = n + 1; f.bg:SetVertexColor(C.rune[1], C.rune[2], C.rune[3], f._spend and 0.45 or 1); f.fill:Hide()   -- 要花掉的那格变暗
        else f.bg:SetVertexColor(0.165, 0.173, 0.2, 1); f.fill:Show(); f.fill:SetHeight(math.max(1, 10 * (r.frac or 0))) end
    end
    return n
end
-- 反馈行：对 / 错（2.5 秒）→ 上一波复盘（脱战 8 秒）→ 提示
local function feedbackText()
    local fb, streak, rc = E.Feedback()
    if fb and fb.ok then
        return "|cff" .. hex(C.ok) .. "对了|r" .. (fb.alt and "|cff" .. hex(C.ink3) .. "（备选也算）|r" or "") .. (streak >= 3 and ("   |cff" .. hex(C.gold) .. "连对 " .. streak .. "|r") or ""), "ok"
    elseif fb then
        return "|cff" .. hex(C.bad) .. "你按了" .. Short(fb.got or "?") .. "|r  高手这里按 |cff" .. hex(C.gold) .. Short(fb.want or "?") .. "|r" .. (fb.why and ("|cff" .. hex(C.ink2) .. "：" .. fb.why .. "|r") or ""), "no"
    elseif rc then
        local pct = math.floor(100 * rc.hits / rc.casts + 0.5)
        return "|cff" .. hex(C.ink2) .. "上一波 跟高手一致|r |cff" .. hex(C.gold) .. pct .. "%|r"
            .. ((rc.want and rc.n >= 2) and ("|cff" .. hex(C.ink2) .. "   最常差：该" .. Short(rc.want) .. "时按了" .. Short(rc.got) .. " ×" .. rc.n .. "|r") or ""), "recap"
    end
    return "|cff" .. hex(C.ink3) .. (InCombatLockdown() and "按下技能后，这里告诉你和高手一不一样" or "进战斗后，每按一下这里都会给反馈") .. "|r", nil
end
local function accText()
    local hits, casts = E.Accuracy()
    if (casts or 0) == 0 then return "" end
    local acc = math.floor(100 * hits / casts + 0.5)
    local c = acc >= 70 and C.ok or (acc >= 50 and C.gold or C.ink2)
    return "|cff" .. hex(C.ink3) .. "跟高手一致 |r|cff" .. hex(c) .. acc .. "%|r"
end
local function modeText(br)
    local lock = E.ModeLock and E.ModeLock()
    local m = (lock and br.mode) or ((br.tg or 0) >= 2 and (br.mode .. " · " .. br.tg .. " 只") or br.mode)
    return m .. (lock and "（锁）" or "")
end
-- 10-10 用户「顶部点击最好也能拖动，顶部空白区域」：顶栏几乎被「单体」切换钮（宽 150）和「跟高手一致」提示区盖满，
--   按下被它们接走 → 拖不动。在它们上面按住拖 = 转交给钉板（parent 就是钉板）移动；拖过之后松手不算点击
local function fwdDrag(b, board)
    b:RegisterForDrag("LeftButton")
    b:SetScript("OnDragStart", function() b._drag = true; local h = board:GetScript("OnDragStart"); if h then h(board) end end)
    b:SetScript("OnDragStop", function() local h = board:GetScript("OnDragStop"); if h then h(board) end; C_Timer.After(0, function() b._drag = nil end) end)
end
local function modeButton(parent, fsText)
    local b = CreateFrame("Button", nil, parent); b:SetAllPoints(fsText)
    fwdDrag(b, parent:GetParent() or parent)
    b:SetScript("OnClick", function()
        if b._drag then return end
        local v = E.CycleModeLock()
        GearInsight:Print(Tr(v == "st" and "血 DK 手法：锁定「单体」" or (v == "aoe" and "血 DK 手法：锁定「群体」" or "血 DK 手法：单体 / 群体改回自动判断")))
    end)
    b:SetScript("OnEnter", function(x) GameTooltip:SetOwner(x, "ANCHOR_TOP")
        GameTooltip:SetText("点一下切换：自动 → 锁定单体 → 锁定群体", 1, 1, 1); GameTooltip:AddLine("自动数怪不准时用（比如一排木桩还显示单体）", 0.7, 0.7, 0.7, true); GameTooltip:Show() end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return b
end
local function accTip(parent, fsText)
    local b = CreateFrame("Frame", nil, parent); b:SetAllPoints(fsText); b:EnableMouse(true)
    fwdDrag(b, parent:GetParent() or parent)
    b:SetScript("OnEnter", function(x) GameTooltip:SetOwner(x, "ANCHOR_TOP")
        GameTooltip:SetText("跟高手一致", 1, 0.82, 0)
        GameTooltip:AddLine("这场你按的技能，和主推或「或」后面的备选一样的比例。", 1, 1, 1, true)
        GameTooltip:AddLine("顶尖玩家之间互相对照，主推一致约 64%、算上备选约 83%，70% 以上已经很接近高手习惯。", 0.8, 0.8, 0.8, true)
        GameTooltip:Show() end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
end
local function hudModeBtn(parent)
    local b = CreateFrame("Button", nil, parent); b:SetSize(44, 16)
    b.bg = tex(b, "BACKGROUND", C.line2); b.bg:SetAllPoints()
    b.t = fs(b, 10); b.t:SetPoint("CENTER"); b.t:SetJustifyH("CENTER")
    b:SetScript("OnClick", function()
        GearInsightDB = GearInsightDB or {}
        GearInsightDB.bloodHudMode = (H.Mode() == "live") and "train" or "live"
    end)
    b:SetScript("OnEnter", function(x) b.bg:SetVertexColor(C.gold[1], C.gold[2], C.gold[3], 0.5); GameTooltip:SetOwner(x, "ANCHOR_TOP")
        GameTooltip:SetText("训练 / 实战 切换", 1, 0.82, 0)
        GameTooltip:AddLine("训练：所有轨道 + 依据 + 每按一下的对错，适合木桩和低层。", 1, 1, 1, true)
        GameTooltip:AddLine("实战：时间轴，冷却和 buff 往金线（现在）滑，越靠近越快好，适合高层。", 1, 1, 1, true)
        GameTooltip:Show() end)
    b:SetScript("OnLeave", function() b.bg:SetVertexColor(C.line2[1], C.line2[2], C.line2[3], 1); GameTooltip:Hide() end)
    return b
end
-- 透明度设置（10-10 用户「增加 UI 透明度设置项」）：背景不透明度（只调深色底板）+ 整体透明度（整块 HUD），按角色存；
--   打开方式：顶栏「设置」按钮；快捷：Alt+滚轮调整体透明度、Ctrl+滚轮调大小（每格 5%）、右下角三条线拖动调大小
local function opt(k, d) local v = GearInsightDB and GearInsightDB[k]; return (type(v) == "number") and v or d end
local function setOpt(k, v) GearInsightDB = GearInsightDB or {}; GearInsightDB[k] = v end
H.BgAlpha = function() return opt("bloodHudBgAlpha", 0.94) end
-- 控制轨开关（10-10 用户「控制放在最下面，增加选项，可以关闭这个轨道」）：默认开，关掉后整行收起、HUD 变矮
H.CtrlOn = function() return not (GearInsightDB and GearInsightDB.bloodHudCtrl == false) end
H.Alpha = function() return opt("bloodHudAlpha", 1) end
local function slider(parent, label, lo, hi, get, set)
    local row = CreateFrame("Frame", nil, parent); row:SetSize(196, 30)
    row.l = fs(row, 11); row.l:SetPoint("TOPLEFT", 0, 0); row.l:SetSize(140, 14); setColor(row.l, C.ink2)
    row.v = fs(row, 11, "mono"); row.v:SetPoint("TOPRIGHT", 0, 0); row.v:SetSize(50, 14); row.v:SetJustifyH("RIGHT"); setColor(row.v, C.gold)
    local sl = CreateFrame("Slider", nil, row); sl:SetOrientation("HORIZONTAL"); sl:SetPoint("TOPLEFT", 0, -18); sl:SetSize(196, 10)
    sl.bg = tex(sl, "BACKGROUND", { 0.106, 0.118, 0.149, 1 }); sl.bg:SetPoint("LEFT"); sl.bg:SetPoint("RIGHT"); sl.bg:SetHeight(4)
    local th = sl:CreateTexture(nil, "OVERLAY"); th:SetTexture(WHITE); th:SetVertexColor(C.gold[1], C.gold[2], C.gold[3], 1); th:SetSize(8, 12); sl:SetThumbTexture(th)
    sl:SetMinMaxValues(lo, hi); sl:SetValueStep(0.05); if sl.SetObeyStepOnDrag then sl:SetObeyStepOnDrag(true) end
    sl:SetValue(get())
    local function show(v) row.l:SetText(label); row.v:SetText(math.floor(v * 100 + 0.5) .. "%") end
    show(get())
    sl:SetScript("OnValueChanged", function(_, v) set(v); show(v) end)
    row.sl = sl
    return row
end
local function settingsPopup(anchor)
    if H.pop then H.pop:SetShown(not H.pop:IsShown()); return end
    local p = CreateFrame("Frame", nil, UIParent); p:SetFrameStrata("DIALOG"); p:SetSize(220, 130)
    p.bg = tex(p, "BACKGROUND", { 0.055, 0.063, 0.086, 0.98 }); p.bg:SetAllPoints()
    for _, pt in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
        local e = tex(p, "BORDER", C.gold, 0.6); e:SetPoint(pt[1]); e:SetPoint(pt[2]); if pt[3] then e:SetHeight(1) else e:SetWidth(1) end
    end
    p.t = fs(p, 12, "bold"); p.t:SetPoint("TOPLEFT", 12, -8); p.t:SetText("HUD 外观"); setColor(p.t, C.ink)
    p.x = CreateFrame("Button", nil, p, "UIPanelCloseButton"); p.x:SetPoint("TOPRIGHT", 2, 2); p.x:SetScale(0.7)
    local a = slider(p, "背景不透明度", 0.1, 1, H.BgAlpha, function(v) setOpt("bloodHudBgAlpha", v) end); a:SetPoint("TOPLEFT", 12, -28)
    local b = slider(p, "整体透明度（Alt+滚轮）", 0.3, 1, H.Alpha, function(v) setOpt("bloodHudAlpha", v) end); b:SetPoint("TOPLEFT", 12, -64)
    p.sa, p.sb = a, b
    local cb = CreateFrame("CheckButton", nil, p, "UICheckButtonTemplate"); cb:SetSize(22, 22); cb:SetPoint("TOPLEFT", 8, -98)
    cb.l = fs(p, 11); cb.l:SetPoint("LEFT", cb, "RIGHT", 2, 0); cb.l:SetText("显示控制轨（打断 / 昏迷 / 拉怪 / 嘲讽）"); setColor(cb.l, C.ink2)
    cb:SetChecked(H.CtrlOn())
    cb:SetScript("OnClick", function(x) setOpt("bloodHudCtrl", x:GetChecked() and true or false) end)
    p.cbCtrl = cb
    p:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, -4)
    H.pop = p
end
local function setBtn(parent)
    local b = CreateFrame("Button", nil, parent); b:SetSize(34, 16)
    b.bg = tex(b, "BACKGROUND", C.line2); b.bg:SetAllPoints()
    b.t = fs(b, 10); b.t:SetPoint("CENTER"); b.t:SetJustifyH("CENTER"); b.t:SetText("设置"); setColor(b.t, C.ink2)
    b:SetScript("OnClick", function(x) settingsPopup(x) end)
    b:SetScript("OnEnter", function(x) b.bg:SetVertexColor(C.gold[1], C.gold[2], C.gold[3], 0.5); GameTooltip:SetOwner(x, "ANCHOR_TOP")
        GameTooltip:SetText("HUD 外观", 1, 0.82, 0); GameTooltip:AddLine("背景不透明度、整体透明度（HUD 上 Alt+滚轮）。大小：拖右下角三条线，或 Ctrl+滚轮。", 1, 1, 1, true); GameTooltip:Show() end)
    b:SetScript("OnLeave", function() b.bg:SetVertexColor(C.line2[1], C.line2[2], C.line2[3], 1); GameTooltip:Hide() end)
    return b
end
-- 每次渲染套用：底板 / 光泽按背景不透明度，整块按整体透明度；Ctrl+滚轮调整体
local function applyLook(f)
    local bg = H.BgAlpha()
    if f.bg then f.bg:SetVertexColor(C.panel[1], C.panel[2], C.panel[3], bg) end   -- 直接设底板颜色的不透明度（100% = 完全不透）
    if f.sheen then f.sheen:SetAlpha(bg) end
    f:SetAlpha(H.Alpha())
    if not f._wheel then
        f._wheel = true
        f:EnableMouseWheel(true)
        -- 10-10：Ctrl+滚轮 = 缩放（钉板原来就是这个，HUD 盖住了它）；Alt+滚轮 = 整体透明度
        f:SetScript("OnMouseWheel", function(x, delta)
            local board = x:GetParent()
            if IsControlKeyDown() and board and board.SetBoardScale then board.SetBoardScale(board:GetScale() + delta * 0.05); return end
            if not IsAltKeyDown() then return end
            local v = math.max(0.3, math.min(1, H.Alpha() + delta * 0.05))
            setOpt("bloodHudAlpha", v)
            if H.pop and H.pop.sb then H.pop.sb.sl:SetValue(v) end
        end)
    end
end
H.ApplyLook = applyLook
-- 右下角三条线（10-10 用户「右下角增加三横线可以调整窗口 UI 缩放」）：拖动 = 连续缩放（50%～200%），左上角不动，松手记住大小和位置
local function sizeGrip(f)
    local g = CreateFrame("Button", nil, f); g:SetSize(16, 16); g:SetPoint("BOTTOMRIGHT", -2, 2); g:SetFrameLevel(f:GetFrameLevel() + 20)
    g:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    g:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    g:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    g:SetScript("OnMouseDown", function()
        local board = f:GetParent()
        if not (board and board.SetBoardScaleRaw) then return end
        local s = board:GetEffectiveScale()
        local L, T = board:GetLeft(), board:GetTop()
        if not (L and T) then return end
        local ui = UIParent:GetEffectiveScale()
        g._drag = { x = GetCursorPosition() / ui, scale = board:GetScale(), w = board:GetWidth() * board:GetScale(),
                    left = L * s / ui, top = T * s / ui }   -- 左上角（UIParent 坐标）
        board._moving = true
        g:SetScript("OnUpdate", function()
            local d = g._drag; if not d then return end
            local cx = GetCursorPosition() / ui
            local scale = d.scale * math.max(0.2, (d.w + (cx - d.x)) / d.w)
            board.SetBoardScaleRaw(scale)
            local sc = board:GetScale()
            board:ClearAllPoints(); board:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", d.left / sc, d.top / sc)
        end)
    end)
    g:SetScript("OnMouseUp", function()
        g:SetScript("OnUpdate", nil); g._drag = nil
        local board = f:GetParent()
        if board then
            board._moving = false
            local pt, _, rp, px, py = board:GetPoint()
            GearInsightDB = GearInsightDB or {}; GearInsightDB.tacticPos = { pt, rp, px, py }
        end
    end)
    g:SetScript("OnEnter", function(x) GameTooltip:SetOwner(x, "ANCHOR_TOP")
        GameTooltip:SetText(string.format("大小 %d%%", math.floor((f:GetParent() and f:GetParent():GetScale() or 1) * 100 + 0.5)), 1, 0.82, 0)
        GameTooltip:AddLine("按住拖动调整大小（Ctrl+滚轮也行）", 1, 1, 1, true); GameTooltip:Show() end)
    g:SetScript("OnLeave", function() GameTooltip:Hide() end)
    f.grip = g
    return g
end
H.OpenSettings = settingsPopup   -- 手法页「HUD 外观」按钮也打开这个
local function trackLabel(parent, text, y)
    local l = fs(parent, 10); l:SetPoint("TOPLEFT", 10, y); l:SetText(Short(text)); setColor(l, C.ink3); return l
end
local function panelBg(f, w, h)
    f:SetSize(w, h)
    f.bg = tex(f, "BACKGROUND", C.panel); f.bg:SetAllPoints()
    f.sheen = f:CreateTexture(nil, "BACKGROUND", nil, 1); f.sheen:SetTexture(WHITE); f.sheen:SetPoint("TOPLEFT"); f.sheen:SetPoint("TOPRIGHT"); f.sheen:SetHeight(h * 0.4)
    f.sheen:SetGradient("VERTICAL", CreateColor(C.gold[1], C.gold[2], C.gold[3], 0), CreateColor(C.gold[1], C.gold[2], C.gold[3], 0.06))
    local e = { { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true }, { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }
    for _, p in ipairs(e) do local t = tex(f, "BORDER", { 0.227, 0.204, 0.141, 1 }); t:SetPoint(p[1]); t:SetPoint(p[2]); if p[3] then t:SetHeight(1) else t:SetWidth(1) end end
end

-- ── 方案 A：分轨面板（训练模式）────────────────────────────────────────
local AW = 380
local A_ROWS = { hd = 0, dec = -26, basis = -94, res = -122, trig = -172, cd = -260, surv = -328, ctrl = -384, fb = -440 }   -- 10-10 控制轨挪到最下（可关）
local AH = 478   -- 10-10 英文化：反馈行可两行 +12
local A_CTRL_H = A_ROWS.fb - A_ROWS.ctrl   -- 控制行高（负数）：关掉时反馈行上移、HUD 变矮
local function buildA(parent)
    local f = CreateFrame("Frame", nil, parent); panelBg(f, AW, AH)
    -- 顶栏
    f.mode = fs(f, 11); f.mode:SetPoint("TOPLEFT", 10, -6); f.mode:SetSize(150, 14); setColor(f.mode, C.short)
    f.modeBtn = modeButton(f, f.mode)
    f.acc = fs(f, 11); f.acc:SetPoint("TOPRIGHT", -98, -6); f.acc:SetSize(130, 14); f.acc:SetJustifyH("RIGHT")
    accTip(f, f.acc)
    f.hm = hudModeBtn(f); f.hm:SetPoint("TOPRIGHT", -8, -5)
    f.setB = setBtn(f); f.setB:SetPoint("TOPRIGHT", -58, -5)
    hline(f, A_ROWS.dec + 1, AW)
    -- 决策
    f.main = icon(f, 56); f.main:SetPoint("TOPLEFT", 10, A_ROWS.dec - 6)
    f.name = fs(f, 17, "bold"); f.name:SetPoint("TOPLEFT", 78, A_ROWS.dec - 10); f.name:SetSize(200, 20); setColor(f.name, C.ink)
    f.why = fs(f, 12.5); f.why:SetPoint("TOPLEFT", 78, A_ROWS.dec - 34); f.why:SetSize(210, 16); setColor(f.why, C.gold)
    f.altL = fs(f, 10); f.altL:SetPoint("TOP", f, "TOPRIGHT", -32, A_ROWS.dec - 6); f.altL:SetText("或"); setColor(f.altL, C.ink3); f.altL:SetJustifyH("CENTER")
    f.alt = icon(f, 34); f.alt:SetPoint("TOPRIGHT", -15, A_ROWS.dec - 20)
    f.altN = fs(f, 10); f.altN:SetPoint("TOP", f.alt, "BOTTOM", 0, -2); f.altN:SetSize(64, 12); f.altN:SetJustifyH("CENTER"); setColor(f.altN, C.ink2)
    -- 依据
    f.basisL = trackLabel(f, "依据", A_ROWS.basis - 3)
    f.chips = basisChips(f, 3)
    hline(f, A_ROWS.res + 1, AW)
    -- 资源
    f.resL = trackLabel(f, "资源", A_ROWS.res - 6)
    f.rpL = fs(f, 11); f.rpL:SetPoint("TOPLEFT", 54, A_ROWS.res - 14); f.rpL:SetText("符能"); setColor(f.rpL, C.ink2)
    f.rpW = AW - 92 - 46
    f.rp = rpBar(f, f.rpW); f.rp:SetPoint("TOPLEFT", 92, A_ROWS.res - 16); rpTip(f.rp)
    f.rpV = fs(f, 12, "mono"); f.rpV:SetPoint("TOPRIGHT", -10, A_ROWS.res - 13); f.rpV:SetSize(40, 14); f.rpV:SetJustifyH("RIGHT")
    f.runeL = fs(f, 11); f.runeL:SetPoint("TOPLEFT", 54, A_ROWS.res - 32); f.runeL:SetText("符文"); setColor(f.runeL, C.ink2)
    f.pips = runePips(f)
    for i, p in ipairs(f.pips) do p:SetPoint("TOPLEFT", 92 + (i - 1) * 17, A_ROWS.res - 34) end
    runeTip(f.pips)
    f.runeN = fs(f, 11); f.runeN:SetPoint("TOPRIGHT", -10, A_ROWS.res - 31); f.runeN:SetSize(170, 14); f.runeN:SetJustifyH("RIGHT")
    hline(f, A_ROWS.trig + 1, AW)
    -- 触发 / buff / debuff：4 个触发 | 骨盾 精华 凋零 刃舞 | 血之疫病（红边 = debuff）
    f.trigL = trackLabel(f, "触发", A_ROWS.trig - 6)
    f.procs, f.buffs = {}, {}
    for i = 1, 4 do local b = icon(f, 30); b:SetPoint("TOPLEFT", 54 + (i - 1) * 33, A_ROWS.trig - 12); f.procs[i] = b end
    -- 10-10 截图：「骨盾 2精华 1/7」挤在一起 → 自身 buff 间距 37、名字框 46（层数写在名字里比较长）
    for i = 1, 4 do local b = icon(f, 30); b:SetPoint("TOPLEFT", 54 + 4 * 33 + 10 + (i - 1) * 37, A_ROWS.trig - 12); b.nm:SetWidth(46); f.buffs[i] = b end
    f.debuff = icon(f, 30); f.debuff:SetPoint("TOPRIGHT", -10, A_ROWS.trig - 12)
    -- 触发说明（10-10「这里触发了啥，啥效果，啥决策」）：亮着的触发是什么 + 效果 + 现在该怎么按（和主推的关系）
    -- 触发 → 要按的技能（10-10 用户「触发的技能和所要打的技能的关系，以及键位设计下」）：
    --   [触发小图标] ▶ [受影响技能 + 实体键帽]，右边两行字说效果和该怎么按；同一个技能在冷却行也跟着亮
    f.link = CreateFrame("Frame", nil, f); f.link:SetSize(78, 28); f.link:SetPoint("TOPLEFT", 54, A_ROWS.trig - 58)
    f.linkProc = icon(f.link, 20); f.linkProc:SetPoint("LEFT", 0, 0)
    f.linkArrow = f.link:CreateTexture(nil, "ARTWORK"); f.linkArrow:SetTexture("Interface\\ChatFrame\\ChatFrameExpandArrow")
    f.linkArrow:SetSize(14, 14); f.linkArrow:SetPoint("LEFT", f.linkProc, "RIGHT", 4, 0); f.linkArrow:SetVertexColor(C.proc[1], C.proc[2], C.proc[3], 1)
    f.linkAct = icon(f.link, 26); f.linkAct:SetPoint("LEFT", f.linkArrow, "RIGHT", 4, 1)
    f.link:Hide()
    f.trigTip = fs(f, 11); f.trigTip:SetPoint("TOPLEFT", 54, A_ROWS.trig - 58); f.trigTip:SetSize(AW - 64, 28)
    f.trigTip:SetJustifyV("TOP"); f.trigTip:SetWordWrap(true); f.trigTip:SetMaxLines(2); f.trigTip:SetSpacing(2)   -- 10-10 截图：一行放不下被截成「…」
    f.procSep = tex(f, "BORDER", C.line); f.procSep:SetPoint("TOPLEFT", 54 + 4 * 33 + 3, A_ROWS.trig - 10); f.procSep:SetSize(1, 44)
    hline(f, A_ROWS.cd + 1, AW)
    -- 冷却：< 60 秒 | ≥ 60 秒大招
    f.cdL = trackLabel(f, "冷却", A_ROWS.cd - 6)
    f.short, f.major = {}, {}
    -- 分组标题在图标上方、技能名在图标下方（10-10 整体 review：原来标题压在名字的位置）
    f.shortL = fs(f, 9); f.shortL:SetPoint("TOPLEFT", 54, A_ROWS.cd - 5); f.shortL:SetText("60 秒以内"); setColor(f.shortL, C.short)
    f.majorL = fs(f, 9); f.majorL:SetPoint("TOPLEFT", 54 + 3 * 33 + 14, A_ROWS.cd - 5); f.majorL:SetText("60 秒以上 · 大招"); setColor(f.majorL, C.major)
    for i = 1, 3 do local b = icon(f, 30); b:SetPoint("TOPLEFT", 54 + (i - 1) * 33, A_ROWS.cd - 19); f.short[i] = b end
    f.cdSep = tex(f, "BORDER", C.line); f.cdSep:SetPoint("TOPLEFT", 54 + 3 * 33 + 6, A_ROWS.cd - 6); f.cdSep:SetSize(1, 54)
    for i = 1, 3 do local b = icon(f, 30); b:SetPoint("TOPLEFT", 54 + 3 * 33 + 14 + (i - 1) * 33, A_ROWS.cd - 19); f.major[i] = b end
    hline(f, A_ROWS.surv + 1, AW)
    -- 生存：血条 + 40% 红线 + 减伤 4 个
    f.survL = trackLabel(f, "生存", A_ROWS.surv - 6)
    f.hp = CreateFrame("StatusBar", nil, f); f.hp:SetStatusBarTexture(WHITE); f.hp:SetStatusBarColor(C.hp[1], C.hp[2], C.hp[3], 1)
    f.hp:SetPoint("TOPLEFT", 54, A_ROWS.surv - 14); f.hp:SetSize(140, 12)
    f.hpBg = tex(f.hp, "BACKGROUND", { 0.106, 0.118, 0.149, 1 }); f.hpBg:SetAllPoints()
    f.hpLine = tex(f.hp, "OVERLAY", { 1, 1, 1, 0.8 }); f.hpLine:SetSize(2, 18); f.hpLine:SetPoint("TOPLEFT", math.floor(140 * 0.4) - 1, 3)
    f.hpLineL = fs(f.hp, 9, "mono"); f.hpLineL:SetPoint("BOTTOM", f.hpLine, "TOP", 0, 1); f.hpLineL:SetText("40%"); setColor(f.hpLineL, C.ink3)
    f.hpPct = fs(f, 11, "mono"); f.hpPct:SetPoint("TOPLEFT", 198, A_ROWS.surv - 13); f.hpPct:SetSize(36, 14)
    f.hpHint = fs(f, 9); f.hpHint:SetPoint("TOPLEFT", 54, A_ROWS.surv - 32); f.hpHint:SetSize(180, 22); f.hpHint:SetWordWrap(true)
    f.hpHint:SetText("血线压到红线就开减伤\n（战斗中血量只能显示，插件读不到）"); setColor(f.hpHint, C.ink3)
    f.defs = {}
    for i = 1, 4 do local b = icon(f, 30); b:SetPoint("TOPRIGHT", -10 - (4 - i) * 33, A_ROWS.surv - 12); f.defs[i] = b end
    f.ctrlLine = hline(f, A_ROWS.ctrl + 1, AW)
    -- 控制（10-10 用户「控制技能轨道是不是也可以加上」「分别在实战和教学加上」）：打断 / 昏迷 / 拉 / 群拉 / 嘲讽，没学的不显示
    f.ctrlL = trackLabel(f, "控制", A_ROWS.ctrl - 6)
    f.ctrls = {}
    for i = 1, 5 do local b = icon(f, 30); b:SetPoint("TOPLEFT", 54 + (i - 1) * 40, A_ROWS.ctrl - 8); b.nm:SetWidth(38); f.ctrls[i] = b end
    f.ctrlTip = fs(f, 10); f.ctrlTip:SetPoint("TOPLEFT", 54 + 5 * 40 + 6, A_ROWS.ctrl - 16); f.ctrlTip:SetSize(AW - 54 - 5 * 40 - 16, 28); f.ctrlTip:SetWordWrap(true); f.ctrlTip:SetMaxLines(2); f.ctrlTip:SetJustifyV("TOP")
    f.fbLine = hline(f, A_ROWS.fb + 1, AW)
    -- 反馈
    f.fb = fs(f, 12); f.fb:SetPoint("TOPLEFT", 10, A_ROWS.fb - 5); f.fb:SetSize(AW - 40, 30); f.fb:SetJustifyH("CENTER"); f.fb:SetWordWrap(true); f.fb:SetMaxLines(2)   -- 英文长 → 可两行
    sizeGrip(f)
    setupHp(f.hp)
    f.hp:SetScript("OnEnter", function(x) GameTooltip:SetOwner(x, "ANCHOR_TOP"); GameTooltip:SetText("血量", 1, 1, 1)
        GameTooltip:AddLine("12.x 战斗中自身血量是保密值：插件只能把它交给血条显示，不能拿来判断，所以不会自动提示「该开减伤」。", 0.8, 0.8, 0.8, true)
        GameTooltip:AddLine("显示方式：" .. tostring(H.hpMode), 0.5, 0.5, 0.5); GameTooltip:Show() end)
    f.hp:SetScript("OnLeave", function() GameTooltip:Hide() end)
    -- 每条轨道的标签：理由 / 依据指向它时变金色
    f.trackLabels = { ["依据"] = f.basisL, ["资源"] = f.resL, ["触发"] = f.trigL, ["大招"] = f.cdL, ["冷却"] = f.cdL, ["生存"] = f.survL }
    return f
end

-- 控制行开 / 关：反馈行和整体高度跟着动
local function layoutA(f)
    local on = H.CtrlOn()
    if f._ctrlOn == on then return end
    f._ctrlOn = on
    for _, o in ipairs({ f.ctrlLine, f.ctrlL, f.ctrlTip }) do o:SetShown(on) end
    if not on then for _, b in ipairs(f.ctrls) do b:Hide() end end
    local fbY = on and A_ROWS.fb or A_ROWS.ctrl
    f.fbLine:ClearAllPoints(); f.fbLine:SetPoint("TOPLEFT", 0, fbY + 1)
    f.fb:ClearAllPoints(); f.fb:SetPoint("TOPLEFT", 10, fbY - 6)
end
local function cdIcon(b, id, label, extra)
    local cd = E.Cd(id)
    b.ic:SetTexture(C_Spell.GetSpellTexture(id))
    local k = keyOf(id)
    b.key:SetText(k)
    local raw = E.KeyOf and E.KeyOf(id, true)
    local free = extra and extra.free
    local ready = free or cd.charges > 0
    iconState(b, free and "on" or (ready and "ready" or "cd"), free and C.proc or nil)
    b.timer:SetText(ready and "" or fmtLeft(cd.left))
    b.count:SetText(cd.max > 1 and tostring(cd.charges) or "")
    swipe(b, (cd.max > 1 and cd.charges > 0) and 0 or cd.left, cd.dur)
    b.nm:SetText(SHORT_NAME[id] or SHORT_NAME_CTRL[id] or label or ""); b.nm:Show()
    b._tipT = NAME[id] or label
    b._tipL = { cd.max > 1 and string.format("充能 %d / %d，每层约 %.1f 秒", cd.charges, cd.max, cd.dur or 0) or string.format("冷却约 %d 秒", math.floor((cd.dur or 0) + 0.5)),
                free and "赤色天灾触发中：这次凋零免费，不进冷却" or "",
                "按键排查：原始「" .. tostring(raw) .. "」→ 显示「" .. tostring(k) .. "」（" .. #tostring(k) .. " 字节）",
                "战斗中游戏不给读冷却，这里按你的施法计时" }
    b:EnableMouse(true); b:Show()
    return cd
end
local function trinketIcon(b, tr, slot)
    if not tr or not tr.item then b:Hide(); return end
    local t = GetTime()
    local left = math.max(0, (tr.readyAt or 0) - t)
    b.ic:SetTexture(C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(tr.item) or 134400)
    -- 饰品的键（10-10 截图「饰品的快捷键都没有展示」）：物品格 / /use 宏，不是技能
    local ik = shortKey(E.ItemKeyOf and E.ItemKeyOf(tr.item, slot))
    if ik == "" then ik = keyOf(tr.spell) end
    b.key:SetText(ik)
    b.nm:SetText(slot == 13 and "饰品 1" or "饰品 2"); b.nm:Show()
    b._tipT = (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(tr.item)) or "饰品"
    b._tipL = { "有使用效果的饰品，冷却约 " .. math.floor((tr.cd or 120) + 0.5) .. " 秒", "顶尖血 DK 开符文刃舞前后 3 秒内同时用饰品（WCL 大米 96%）" }
    b:EnableMouse(true)
    iconState(b, left <= 0 and "ready" or "cd")
    b.timer:SetText(fmtLeft(left)); b.count:SetText("")
    swipe(b, left, tr.cd or 120); b:Show()
end
-- 冷却分轨（用户 10-10「一分钟以上一个轨道，一分钟以下一个轨道」）：按实际冷却时长分
-- 按当前天赋判断（用户 10-10 拍板：所有轨道没学的技能直接不显示）。结果缓存，天赋 / 专精 / 技能书变化时清空重算，不每帧查。
local knownCache = {}
local function known(id)
    local v = knownCache[id]
    if v == nil then
        v = true
        if IsPlayerSpell then local ok, r = pcall(IsPlayerSpell, id); if ok and r == false then v = false end end
        knownCache[id] = v
    end
    return v
end
local function knownAny(ids) for _, id in ipairs(ids) do if known(id) then return true end end; return false end
H.Known = known
do
    local ev = CreateFrame("Frame")
    for _, e in ipairs({ "PLAYER_TALENT_UPDATE", "TRAIT_CONFIG_UPDATED", "ACTIVE_PLAYER_SPECIALIZATION_CHANGED", "SPELLS_CHANGED", "PLAYER_ENTERING_WORLD" }) do pcall(ev.RegisterEvent, ev, e) end
    ev:SetScript("OnEvent", function() knownCache = {} end)
end
-- 触发 / buff 是不是当前天赋会出现的：
--   吸血鬼打击、鲜血女王精华 = 萨莱因英雄天赋（选死亡使者时不出现）；赤色天灾 = 天赋 81136；
--   沸点 / 血债没有可查的天赋 ID → 这场亮过一次才显示（BloodRot 记 S.seen）
local SANLAYN = { 433901, 433895 }
local function procKnown(key)
    local seen = E.State and E.State.seen and E.State.seen[key]
    if seen then return true end
    if key == "vs" then return knownAny(SANLAYN) end
    if key == "scourge" then return known(81136) end
    return false
end
local function splitCds(tr)
    local short, major = {}, {}
    for _, id in ipairs(tr.cds) do
        -- ⛔ 没学的先跳过再查冷却（10-10 截图：先置 nil 再 E.Cd(nil) → 记账表 nil 下标报错，整块 HUD 画一半）
        if known(id) and id ~= 194679 then   -- 符文分流只放生存轨
            local cd = E.Cd(id)
            if (cd.dur or 0) >= 60 then major[#major + 1] = id else short[#short + 1] = id end
        end
    end
    return short, major
end

-- 主推 / 备选悬停：技能名 + 理由 + 依据（两种模式共用）
local function decisionTips(f, br)
    local basis = {}
    for _, b in ipairs(br.basis or {}) do basis[#basis + 1] = (b.on and "· " or "· ") .. b.text end
    f.main._tipT = "现在按：" .. (NAME[br.a] or br.labA or "")
    f.main._tipL = { br.whyA or "", #basis > 0 and ("依据（高手的判断顺序）：") or "", basis[1] or "", basis[2] or "", basis[3] or "",
                     "键：" .. (keyOf(br.a) ~= "" and keyOf(br.a) or "没放上动作条") }
    f.main:EnableMouse(true)
    if br.b then
        f.alt._tipT = "或：" .. (NAME[br.b] or br.labB or "")
        f.alt._tipL = { string.format("顶尖玩家在这个局面也常这么按（%d%%）", math.floor((br.pb or 0) * 100 + 0.5)), br.whyB or "" }
        f.alt:EnableMouse(true)
    end
end
local function renderA(f, br)
    local tr = E.Tracks()
    local lit = litTracks(br.basis, br.keyA)
    f.mode:SetText(modeText(br)); f.acc:SetText(accText()); f.hm.t:SetText("实战"); setColor(f.hm.t, C.ink2)
    decisionTips(f, br)
    -- 决策
    f.main.ic:SetTexture(C_Spell.GetSpellTexture(br.a)); f.main.key:SetText(mainKey(br)); iconState(f.main, "on", C.gold)
    f.main.timer:SetText(""); f.main.count:SetText(""); f.main.cd:Clear()
    f.name:SetText(NAME[br.a] or ((br.trinketItem and C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(br.trinketItem)) or br.labA) or "")
    f.why:SetText(br.buff and (Short(br.buff.name) .. "：" .. br.buff.text) or (br.whyA or ""))
    if br.b then
        f.alt.ic:SetTexture(C_Spell.GetSpellTexture(br.b)); f.alt.key:SetText(keyOf(br.b)); iconState(f.alt, "ready"); f.alt.timer:SetText(""); f.alt.count:SetText("")
        f.alt:Show(); f.altL:Show(); f.altN:SetText(Short(NAME[br.b] or br.labB or "")); f.altN:Show()
    else f.alt:Hide(); f.altL:Hide(); f.altN:Hide() end
    -- 依据
    drawChips(f.chips, br.basis, 54, A_ROWS.basis - 4, AW - 64)
    for k, l in pairs(f.trackLabels) do setColor(l, lit[k] and C.gold or C.ink3) end
    -- 资源
    drawRp(f.rp, f.rpW, tr.rp, tr.rpMax, br.keyA, br.cost, f.rpV); setColor(f.rpV, (br.keyA == "rp" or br.keyA == "rp_hi" or br.keyA == "rhythm") and C.gold or C.ink2)
    local need = br.cost and br.cost.runes
    local n = drawRunes(f.pips, tr.runes, need)
    local nm = Short(NAME[br.a] or br.labA or "")
    local extra = ""
    if need and need > 0 then
        extra = (n >= need) and ("|cff" .. hex(C.ink3) .. " · " .. nm .. "用 |r|cff" .. hex(C.gold) .. need .. "|r")
            or ("|cffff6a5a · " .. nm .. "要 " .. need .. "，差 " .. (need - n) .. "|r")
    end
    f.runeN:SetText("|cff" .. hex(C.ink3) .. "可用 |r|cff" .. hex(C.ink) .. n .. "|r" .. extra)
    -- 触发（发光就亮）
    local lit
    local vis = {}
    for _, p in ipairs(tr.procs) do if p.on or procKnown(p.key) then vis[#vis + 1] = p end end
    for i = #vis + 1, #f.procs do f.procs[i]:Hide() end
    for i, p in ipairs(vis) do
        local info = PROC[p.key]
        local b = f.procs[i]; b.ic:SetTexture(C_Spell.GetSpellTexture(p.id)); b.key:SetText(""); b.timer:SetText(""); b.count:SetText(""); b.cd:Clear()
        iconState(b, p.on and "on" or "off", C.proc); b:Show()
        b.nm:SetText(info.short); setColor(b.nm, p.on and C.proc or C.ink3); b.nm:Show()
        b._tipT = info.name .. (p.on and "（触发中）" or "（没触发）"); b._tipL = { "效果：" .. info.eff, "该怎么按：" .. info.act }; b:EnableMouse(true)
        if p.on and (not lit or info.lab == br.labA) then lit = info; lit.procId = p.id end
    end
    -- 说明行：亮着的触发 + 效果 + 和主推的关系（主推就是它 → 现在按；不是 → 主推先按什么、它留到下一下）
    if lit then
        local nowIt = (lit.lab == br.labA)
        local k = keyOf(lit.keyId or lit.actId)
        -- 左边连线：触发 ▶ 要按的技能（带你的键帽）；文字往右让出 84 像素
        f.linkProc.ic:SetTexture(C_Spell.GetSpellTexture(lit.procId)); iconState(f.linkProc, "on", C.proc); f.linkProc.key:SetText(""); f.linkProc.timer:SetText(""); f.linkProc.count:SetText(""); f.linkProc.cd:Clear()
        f.linkAct.ic:SetTexture(C_Spell.GetSpellTexture(lit.actId)); iconState(f.linkAct, nowIt and "on" or "ready", nowIt and C.gold or C.proc)
        f.linkAct.key:SetText(k); f.linkAct.timer:SetText(""); f.linkAct.count:SetText(""); f.linkAct.cd:Clear()
        f.link:Show()
        f.trigTip:ClearAllPoints(); f.trigTip:SetPoint("TOPLEFT", 54 + 84, A_ROWS.trig - 58); f.trigTip:SetWidth(AW - 64 - 84)
        -- 版面审计：吸血鬼打击亮时长句要 4 行、只给 2 行 → 说明行用短句（eff2 / act2），长句留给悬停
        local act = lit.act2 or lit.act
        f.trigTip:SetText("|cff" .. hex(C.proc) .. lit.name .. "|r|cff" .. hex(C.ink2) .. "：" .. (lit.eff2 or lit.eff) .. "|r\n"
            .. (nowIt and ("|cff" .. hex(C.gold) .. "现在就按" .. act .. (k ~= "" and ("（" .. k .. "）") or "") .. "|r")
                or ("|cff" .. hex(C.ink2) .. "先" .. (NAME[br.a] or br.labA or "") .. "，下一下按" .. act .. (k ~= "" and ("（" .. k .. "）") or "") .. "|r")))
    else
        f.link:Hide()
        f.trigTip:ClearAllPoints(); f.trigTip:SetPoint("TOPLEFT", 54, A_ROWS.trig - 58); f.trigTip:SetWidth(AW - 64)
        -- 没有触发 → 讲当下最相关的那个 buff：来源 → 影响
        local pick
        local bone, ess, dnd = tr.buffs[1], tr.buffs[2], tr.buffs[3]
        if br.keyA == "bone" then pick = bone
        elseif knownAny(SANLAYN) and (ess.stacks or 0) < (ess.max or 7) then pick = ess
        elseif (br.tg or 0) >= 2 and (dnd.left or 0) <= 0 then pick = dnd end
        local bi = pick and BUFF_INFO[pick.id]
        if bi then
            f.trigTip:SetText("|cff" .. hex(C.ink) .. Short(pick.name) .. ((pick.stacks and pick.stacks > 0) and (" " .. pick.stacks .. (pick.max and ("/" .. pick.max) or "")) or "") .. "|r|cff" .. hex(C.ink2) .. "：" .. (bi.l1 or bi.aff) .. "|r\n"
                .. "|cff" .. hex(C.ink3) .. "怎么用：" .. (bi.l2 or bi.how) .. "|r")   -- 10-10 截图：长句两行放不下被截断 → 说明行用短句，长句留给悬停
        else
            f.trigTip:SetText("|cff" .. hex(C.ink3) .. "没有触发 · 亮了会在这里写它的效果和该按什么|r")
        end
    end
    f._litAct = lit and lit.actId or nil
    -- 自身 buff：骨盾（层数 + 剩余）/ 精华（x/7）/ 凋零（脚下剩余）/ 刃舞（剩余）
    local order = {}
    for i = 1, 4 do
        local bf = tr.buffs[i]
        local ok = (bf.id == 433925 and knownAny(SANLAYN)) or (bf.id == 49028 and known(49028)) or (bf.id ~= 433925 and bf.id ~= 49028)
        if ok then order[#order + 1] = bf end
    end
    for i = #order + 1, #f.buffs do f.buffs[i]:Hide() end
    for i, bf in ipairs(order) do
        local b = f.buffs[i]; b.ic:SetTexture(C_Spell.GetSpellTexture(bf.id)); b.key:SetText("")
        local active = (bf.left or 0) > 0
        local warn = (bf.id == 195181 and (bf.stacks or 0) <= 5) or (bf.id == 43265 and not active and (br.tg or 0) >= 2)
        local keyHit = (br.keyA == "bone" and bf.id == 195181) or (br.keyA == "dnd" and bf.id == 43265) or (br.keyA == "burst" and bf.id == 49028)
        iconState(b, keyHit and "on" or (active and "ready" or "off"), keyHit and C.gold or nil)
        if warn and not keyHit then iconEdge(b, C.bad) end
        -- 层数写到图标下的名字里（原来层数 + 倒计时挤在 30 像素里叠成「4 4」）
        b.count:SetText("")
        b.nm:SetText(bf.name .. ((bf.stacks and bf.stacks > 0) and (" " .. bf.stacks .. (bf.max and ("/" .. bf.max) or "")) or "")); setColor(b.nm, active and C.ink2 or C.ink3); b.nm:Show()
        b._tipT = bf.name .. (bf.est and "（插件推算）" or ""); b._tipL = buffTipLines(bf.id)
        b._tipL[#b._tipL + 1] = active and ("剩余约 " .. fmtLeft(bf.left) .. " 秒" .. ((bf.stacks and bf.stacks > 0) and ("，" .. bf.stacks .. (bf.max and ("/" .. bf.max) or "") .. " 层") or "")) or "现在没有"
        b:EnableMouse(true)
        b.timer:SetText(active and fmtLeft(bf.left) or ""); b.cd:Clear(); b:Show()
    end
    -- debuff：血之疫病（最近一次血沸打到的怪）
    local db = tr.debuffs[1]; local b = f.debuff
    b.ic:SetTexture(C_Spell.GetSpellTexture(db.id)); b.key:SetText(""); b.count:SetText(""); b.cd:Clear()
    iconState(b, db.left > 0 and "ready" or "off"); iconEdge(b, db.left > 0 and C.debuff or C.line2)
    b.timer:SetText(db.left > 0 and fmtLeft(db.left) or ""); b:Show()
    b.nm:SetText("血之疫病"); setColor(b.nm, db.left > 0 and C.debuff or C.ink3); b.nm:Show()
    b._tipT = "血之疫病（目标 debuff，推算）"; b._tipL = { "血沸给周围的怪挂上，持续 24 秒；这里按你最近一次血沸计时。", "多目标时血沸既上疫病又打伤害，顶尖玩家不让它断。" }; b:EnableMouse(true)
    -- 冷却分轨
    local short, major = splitCds(tr)
    for i, ib in ipairs(f.short) do
        local id = short[i]
        if id then
            cdIcon(ib, id, NAME[id], { free = (id == 43265 and tr.dndFree) })
            if f._litAct and (f._litAct == id) then iconState(ib, "on", C.proc) end   -- 触发影响的技能：冷却行里同一个也亮
        else ib:Hide() end
    end
    local mi = 1
    for _, id in ipairs(major) do if f.major[mi] then cdIcon(f.major[mi], id, NAME[id]); mi = mi + 1 end end
    for _, slot in ipairs({ 13, 14 }) do if f.major[mi] and tr.trinkets[slot] then trinketIcon(f.major[mi], tr.trinkets[slot], slot); mi = mi + 1 end end
    for i = mi, #f.major do f.major[i]:Hide() end
    if br.burst then for _, ib in ipairs(f.major) do if ib:IsShown() and not ib.ic:IsDesaturated() then iconState(ib, "on", C.major) end end end
    -- 控制：学了的按顺序排；目标在读条且能打断 → 心灵冰冻亮金框、名字写「打断！」；开关关了整行不画
    layoutA(f)
    local ci = 0
    for _, id in ipairs(H.CtrlOn() and tr.ctrl or {}) do
        if known(id) and f.ctrls[ci + 1] then
            ci = ci + 1
            local b = f.ctrls[ci]
            local cd = cdIcon(b, id, NAME[id])
            b._tipL = { CTRL_TIP[id] or "", b._tipL and b._tipL[1] or "" }
            if id == 47528 and tr.interrupt and cd.charges > 0 then
                iconState(b, "on", C.bad); b.nm:SetText("打断！"); setColor(b.nm, C.bad)
            else setColor(b.nm, C.ink3) end
        end
    end
    for i = ci + 1, #f.ctrls do f.ctrls[i]:Hide() end
    setColor(f.ctrlL, tr.interrupt and C.bad or C.ink3)
    f.ctrlTip:SetText(tr.interrupt and ("|cff" .. hex(C.bad) .. "目标在读条，可以打断|r") or ("|cff" .. hex(C.ink3) .. "目标读条能打断时，打断会亮红框|r"))
    -- 生存
    updateHp(f.hp, f.hpPct)
    local di = 0
    for _, id in ipairs(tr.defs) do
        if known(id) and f.defs[di + 1] then
            di = di + 1; cdIcon(f.defs[di], id, NAME[id])
            if br.def and id == br.def.id then iconState(f.defs[di], "on", C.def) end
        end
    end
    for i = di + 1, #f.defs do f.defs[i]:Hide() end
    -- 反馈
    f.fb:SetText((feedbackText()))
end

-- ── 方案 B：时间轴轨道（实战模式）──────────────────────────────────────
-- 金线 = 现在；冷却图标在「还要几秒」的位置，越靠金线越快好；buff / debuff 画成从金线往右的细时长条。
-- 10-10 截图「UI 需要增强」二改：
--   · 时间轴改成开方刻度（0 / 2 / 5 / 10 / 20 秒）：短冷却全挤在前 5 秒，线性刻度后 3/4 全空着；
--   · 图标不重叠：按时间排序，后一个至少在前一个右边 30 像素（给键帽留位）——位置稍偏，倒计时数字照写；
--   · buff / debuff 时长条变细（4 像素）+ 名字写在条上方，过 20 秒的不画满整条，标签不再伸出框外；触发轨加高放 3 条；
--   · 资源一行：符能值和符文格不再叠；血量改成「生存」标签下的横向小血条 + 40% 红线。
local BW, LANE_L, SPAN = 440, 64, 20
local LANE_HS = { ["触发"] = 46, ["短冷却"] = 34, ["大招"] = 34, ["控制"] = 34, ["生存"] = 34 }
local B_TOP = 78    -- 顶部决策区高度（版面审计：74 时符能刻度数字压到理由行）
local LANES = { "触发", "短冷却", "大招", "生存", "控制" }   -- 10-10 控制挪到最下（可关）
local LANES_H = 0
for _, n in ipairs(LANES) do LANES_H = LANES_H + LANE_HS[n] end
local BH_ = B_TOP + 18 + LANES_H + 36   -- 反馈行可两行
local TICKS = { 0, 2, 5, 10, 20 }
local GAP = 30      -- 同一轨上相邻图标最小间距（24 图标 + 键帽外凸）
local function frac(left) return math.sqrt(math.min(SPAN, math.max(0, left or 0)) / SPAN) end
local function buildB(parent)
    local f = CreateFrame("Frame", nil, parent); panelBg(f, BW, BH_)
    f.main = icon(f, 46); f.main:SetPoint("TOPLEFT", 10, -10)
    f.name = fs(f, 16, "bold"); f.name:SetPoint("TOPLEFT", 66, -10); f.name:SetSize(136, 18); setColor(f.name, C.ink)
    f.why = fs(f, 11); f.why:SetPoint("TOPLEFT", 66, -31); f.why:SetSize(186, 13); setColor(f.why, C.gold)
    f.alt = icon(f, 24); f.alt:SetPoint("TOPLEFT", 222, -6)
    f.altL = fs(f, 10); f.altL:SetPoint("RIGHT", f.alt, "LEFT", -4, 0); f.altL:SetText("或"); setColor(f.altL, C.ink3)
    f.mode = fs(f, 10); f.mode:SetPoint("TOPRIGHT", -60, -8); f.mode:SetSize(120, 12); f.mode:SetJustifyH("RIGHT"); setColor(f.mode, C.short)
    f.modeBtn = modeButton(f, f.mode)
    f.acc = fs(f, 10); f.acc:SetPoint("TOPRIGHT", -60, -22); f.acc:SetSize(110, 12); f.acc:SetJustifyH("RIGHT"); accTip(f, f.acc)
    f.hm = hudModeBtn(f); f.hm:SetPoint("TOPRIGHT", -8, -7)
    f.setB = setBtn(f); f.setB:SetPoint("TOPRIGHT", -8, -26); f.setB:SetWidth(44)
    -- 资源一行：[符能] 条 值 | 符文 6 格（各占一段，不叠）
    f.rpW = 180   -- 10-10 截图：200 时 6 个符文格伸出右边框（94 + 200 + 74 + 6×13 > 440）
    f.rpL = fs(f, 10); f.rpL:SetPoint("TOPLEFT", 66, -57); f.rpL:SetText("符能"); setColor(f.rpL, C.ink2)
    f.rp = rpBar(f, f.rpW); f.rp:SetPoint("TOPLEFT", 94, -60); rpTip(f.rp)
    f.rpV = fs(f, 11, "mono"); f.rpV:SetPoint("TOPLEFT", 94 + f.rpW + 6, -57); f.rpV:SetSize(34, 12)
    f.runeL = fs(f, 10); f.runeL:SetPoint("TOPLEFT", 94 + f.rpW + 46, -57); f.runeL:SetText("符文"); setColor(f.runeL, C.ink2)
    f.pips = runePips(f)
    for i, p in ipairs(f.pips) do p:SetSize(11, 10); p:SetPoint("TOPLEFT", 94 + f.rpW + 74 + (i - 1) * 13, -60) end
    runeTip(f.pips)
    -- 刻度（开方）
    local y0 = -B_TOP
    hline(f, y0, BW)
    f.tlW = BW - LANE_L - 18
    for _, s in ipairs(TICKS) do
        local l = fs(f, 9, "mono"); l:SetPoint("TOP", f, "TOPLEFT", LANE_L + f.tlW * frac(s), y0 - 4); l:SetText(s .. "s"); setColor(l, C.ink3); l:SetJustifyH("CENTER")
    end
    f.lanes = {}
    local y = y0 - 18
    for _, name in ipairs(LANES) do
        local h = LANE_HS[name]
        local L = { y = y, h = h, parts = {} }
        L.parts[#L.parts + 1] = hline(f, y, BW)
        L.label = fs(f, 10); L.label:SetPoint("TOPLEFT", 10, y - math.floor(h / 2) + 6); L.label:SetText(Short(name)); setColor(L.label, C.ink3)
        L.parts[#L.parts + 1] = L.label
        for _, s in ipairs(TICKS) do if s > 0 then local g = tex(f, "BACKGROUND", { 1, 1, 1, 0.04 }); g:SetPoint("TOPLEFT", LANE_L + f.tlW * frac(s), y); g:SetSize(1, h); L.parts[#L.parts + 1] = g end end
        L.icons, L.bars = {}, {}
        f.lanes[name] = L
        y = y - h
    end
    f.now = tex(f, "OVERLAY", C.gold); f.now:SetPoint("TOPLEFT", LANE_L - 1, y0 - 18); f.now:SetSize(2, LANES_H)
    f.nowGlow = tex(f, "ARTWORK", C.gold, 0.12); f.nowGlow:SetPoint("TOPLEFT", LANE_L - 4, y0 - 18); f.nowGlow:SetSize(8, LANES_H)
    -- 触发连线：金线上的触发图标后面接 ▶ [受影响技能 + 键帽]
    f.linkArrow = f:CreateTexture(nil, "OVERLAY"); f.linkArrow:SetTexture("Interface\\ChatFrame\\ChatFrameExpandArrow")
    f.linkArrow:SetSize(12, 12); f.linkArrow:SetVertexColor(C.proc[1], C.proc[2], C.proc[3], 1); f.linkArrow:Hide()
    f.linkAct = icon(f, 24); f.linkAct:Hide()
    -- 触发轨空着时的灰字（10-10 截图：脱战时一整条空轨像坏了）
    f.trigEmpty = fs(f, 10); f.trigEmpty:SetPoint("LEFT", f, "TOPLEFT", LANE_L + 12, f.lanes["触发"].y - math.floor(f.lanes["触发"].h / 2)); setColor(f.trigEmpty, C.ink3)
    f.trigEmpty:SetWidth(BW - LANE_L - 24)   -- 10-10 截图：没给宽度，长句伸出右边框
    f.trigEmpty:SetText("触发亮了站在金线上，后面接要按的技能")
    f.fbLine = hline(f, y, BW); f.yEnd = y
    f.fb = fs(f, 11); f.fb:SetPoint("TOPLEFT", 10, y - 4); f.fb:SetSize(BW - 40, 28); f.fb:SetJustifyH("CENTER"); f.fb:SetWordWrap(true); f.fb:SetMaxLines(2)
    sizeGrip(f)
    -- 血量：「生存」标签下面一根横向小血条 + 40% 红线（保密值只显示，不判断）
    local LS = f.lanes["生存"]
    f.hp = CreateFrame("StatusBar", nil, f); f.hp:SetStatusBarTexture(WHITE); f.hp:SetStatusBarColor(C.hp[1], C.hp[2], C.hp[3], 1)
    f.hp:SetSize(44, 5); f.hp:SetPoint("TOPLEFT", 10, LS.y - math.floor(LS.h / 2) - 7)
    f.hpBg = tex(f.hp, "BACKGROUND", { 0.106, 0.118, 0.149, 1 }); f.hpBg:SetAllPoints()
    f.hpLine = tex(f.hp, "OVERLAY", { 1, 1, 1, 0.9 }); f.hpLine:SetSize(1, 9); f.hpLine:SetPoint("TOPLEFT", math.floor(44 * 0.4), 2)
    setupHp(f.hp)
    return f
end
-- 控制轨开 / 关：收起最下面那条轨，反馈行上移，金线变短
local function layoutB(f)
    local on = H.CtrlOn()
    if f._ctrlOn == on then return end
    f._ctrlOn = on
    local L = f.lanes["控制"]
    for _, o in ipairs(L.parts) do o:SetShown(on) end
    if not on then for _, b in ipairs(L.icons) do b:Hide() end end
    local y = f.yEnd + (on and 0 or L.h)
    f.fbLine:ClearAllPoints(); f.fbLine:SetPoint("TOPLEFT", 0, y)
    f.fb:ClearAllPoints(); f.fb:SetPoint("TOPLEFT", 10, y - 5)
    f.now:SetHeight(LANES_H - (on and 0 or L.h)); f.nowGlow:SetHeight(LANES_H - (on and 0 or L.h))
end
local function laneIcon(f, L, i)
    local b = L.icons[i]
    if not b then b = icon(f, 24); L.icons[i] = b end
    return b
end
-- 时长条：上面一行小字（名字 + 剩余），下面 4 像素细条
local function laneBar(f, L, i)
    local r = L.bars[i]
    if not r then
        r = CreateFrame("Frame", nil, f); r:SetHeight(4)
        r.bg = tex(r, "BACKGROUND", { 1, 1, 1, 0.06 }); r.bg:SetAllPoints()
        r.t = tex(r, "ARTWORK", C.proc); r.t:SetPoint("TOPLEFT"); r.t:SetPoint("BOTTOMLEFT"); r.t:SetWidth(1)
        r.l = fs(r, 9); r.l:SetPoint("BOTTOMLEFT", r, "TOPLEFT", 0, 1); setColor(r.l, C.ink2)
        r.hit = CreateFrame("Frame", nil, r); r.hit:SetPoint("TOPLEFT", r.l, "TOPLEFT", 0, 2); r.hit:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", 0, -2); r.hit:EnableMouse(true)
        r.hit:SetScript("OnEnter", function(x) if not r._tipT then return end
            GameTooltip:SetOwner(x, "ANCHOR_TOP"); GameTooltip:SetText(r._tipT, 1, 0.82, 0)
            for _, l in ipairs(r._tipL or {}) do if l ~= "" then GameTooltip:AddLine(l, 1, 1, 1, true) end end
            GameTooltip:Show() end)
        r.hit:SetScript("OnLeave", function() GameTooltip:Hide() end)
        L.bars[i] = r
    end
    return r
end
local function xOf(f, left) return LANE_L + f.tlW * frac(left) end
-- 一排冷却落位：按「还要几秒」排序；就绪的从金线往右排；没好的落在时间位置，但至少比前一个靠右 GAP（不重叠、给键帽留位）
local function placeCds(f, L, items, startX)
    table.sort(items, function(a, b) if a.left ~= b.left then return a.left < b.left end; return (a.order or 0) < (b.order or 0) end)
    local nextX = startX or (LANE_L + 3)
    local maxX = BW - 8 - 24
    -- 先算每个的 x（按时间、至少隔 GAP），再从右往左压回框内（版面审计：几个 >20 秒的都夹在右头叠成一个）
    local xs = {}
    for i, it in ipairs(items) do
        local x = (it.left <= 0) and nextX or math.max(xOf(f, it.left) - 12, nextX)
        xs[i] = x; nextX = x + GAP
    end
    for i = #items, 1, -1 do xs[i] = math.min(xs[i], maxX - (#items - i) * GAP) end
    for i = 2, #items do xs[i] = math.max(xs[i], xs[i - 1] + GAP) end
    nextX = (#items > 0) and (xs[#items] + GAP) or nextX
    for i, it in ipairs(items) do
        local b = laneIcon(f, L, i)
        b.ic:SetTexture(it.texture); b.key:SetText(it.key or ""); b.count:SetText(it.count or ""); b.cd:Clear()
        local x = xs[i]
        if it.left <= 0 then iconState(b, it.on and "on" or "ready", it.color); b.timer:SetText("")
        else iconState(b, "cd"); b.timer:SetText(fmtLeft(it.left)) end
        b:ClearAllPoints(); b:SetPoint("TOPLEFT", f, "TOPLEFT", x, L.y - math.floor((L.h - 24) / 2)); b:Show()
        -- 10-10 用户「实战鼠标移动上去没信息」：每个图标都给悬停说明
        local tip = {}
        tip[#tip + 1] = (it.left <= 0) and (it.on and "现在就该按" or "就绪") or ("还要约 " .. fmtLeft(it.left) .. " 秒")
        for _, l in ipairs(it.tip or {}) do tip[#tip + 1] = l end
        if it.key and it.key ~= "" then tip[#tip + 1] = "你的按键：" .. it.key end
        b._tipT = it.name or "技能"; b._tipL = tip; b:EnableMouse(true)
    end
    for i = #items + 1, #L.icons do L.icons[i]:Hide() end
    return nextX
end
local function renderB(f, br)
    local tr = E.Tracks()
    local lit = litTracks(br.basis, br.keyA)
    f.mode:SetText(modeText(br)); f.acc:SetText(accText()); f.hm.t:SetText("训练"); setColor(f.hm.t, C.ink2)
    decisionTips(f, br)
    f.main.ic:SetTexture(C_Spell.GetSpellTexture(br.a)); f.main.key:SetText(mainKey(br)); iconState(f.main, "on", C.gold); f.main.timer:SetText(""); f.main.count:SetText(""); f.main.cd:Clear()
    f.name:SetText(NAME[br.a] or ((br.trinketItem and C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(br.trinketItem)) or br.labA) or "")
    if (f.name:GetStringWidth() or 0) > 136 then f.name:SetText(Short(NAME[br.a] or br.labA or "")) end   -- 英文全名放不下 → 缩写
    f.why:SetText(br.buff and (Short(br.buff.name) .. "：" .. br.buff.text) or (br.whyA or ""))
    if br.b then f.alt.ic:SetTexture(C_Spell.GetSpellTexture(br.b)); f.alt.key:SetText(keyOf(br.b)); iconState(f.alt, "ready"); f.alt.timer:SetText(""); f.alt.count:SetText(""); f.alt:Show(); f.altL:Show()
    else f.alt:Hide(); f.altL:Hide() end
    drawRp(f.rp, f.rpW, tr.rp, tr.rpMax, br.keyA, br.cost, f.rpV)
    setColor(f.rpV, (br.keyA == "rp" or br.keyA == "rp_hi" or br.keyA == "rhythm") and C.gold or C.ink2)
    drawRunes(f.pips, tr.runes, br.cost and br.cost.runes)
    for _, name in ipairs(LANES) do setColor(f.lanes[name].label, lit[name] and C.gold or C.ink3) end
    -- 触发轨：亮着的触发站在金线上 → ▶ [受影响技能 + 键帽]；后面是 buff / debuff 细时长条
    local L = f.lanes["触发"]
    local items, plit = {}, nil
    for i, p in ipairs(tr.procs) do
        if p.on then
            local info = PROC[p.key]
            items[#items + 1] = { texture = C_Spell.GetSpellTexture(p.id), left = 0, on = true, color = C.proc, order = i, name = info.name, tip = { "效果：" .. info.eff } }
            if not plit or info.lab == br.labA then plit = info end
        end
    end
    local x = placeCds(f, L, items)
    if plit then
        local nowIt = (plit.lab == br.labA)
        local iy = L.y - math.floor((L.h - 24) / 2)
        f.linkArrow:ClearAllPoints(); f.linkArrow:SetPoint("TOPLEFT", f, "TOPLEFT", x - 4, iy - 6); f.linkArrow:Show()
        f.linkAct:ClearAllPoints(); f.linkAct:SetPoint("TOPLEFT", f, "TOPLEFT", x + 10, iy)
        f.linkAct.ic:SetTexture(C_Spell.GetSpellTexture(plit.actId)); iconState(f.linkAct, nowIt and "on" or "ready", nowIt and C.gold or C.proc)
        f.linkAct.key:SetText(keyOf(plit.keyId or plit.actId)); f.linkAct.timer:SetText(""); f.linkAct.count:SetText(""); f.linkAct.cd:Clear()
        f.linkAct._tipT = plit.name .. " · 影响 " .. plit.act   -- 悬停提示用游戏字体，▶ 会变方框
        f.linkAct._tipL = { "效果：" .. plit.eff, nowIt and "主推就是它，现在按" or ("主推先" .. (NAME[br.a] or br.labA or "") .. "，下一下按" .. plit.act) }
        f.linkAct:EnableMouse(true); f.linkAct:Show()
        x = x + 10 + GAP
    else f.linkArrow:Hide(); f.linkAct:Hide() end
    local bars = {}
    for _, bf in ipairs(tr.buffs) do
        if (bf.left or 0) > 0 then
            bars[#bars + 1] = { left = bf.left, name = bf.name .. ((bf.stacks and bf.stacks > 0) and (" " .. bf.stacks .. (bf.max and ("/" .. bf.max) or "")) or ""),
                                c = (bf.id == 195181) and { 0.81, 0.79, 0.73 } or ((bf.id == 49028) and C.major or C.proc),
                                tipT = bf.name .. (bf.est and "（插件推算）" or ""), tip = buffTipLines(bf.id) }
        end
    end
    for _, d in ipairs(tr.debuffs) do
        if d.left > 0 then bars[#bars + 1] = { left = d.left, name = d.name, c = C.debuff, tipT = "血之疫病（目标 debuff，推算）",
            tip = { "血沸给周围的怪挂上，持续 24 秒；按你最近一次血沸计时。", "多目标时血沸既上疫病又打伤害，顶尖玩家不让它断。" } } end
    end
    table.sort(bars, function(a, b) return a.left < b.left end)
    -- 时长条从金线画起（和冷却同一把尺子）；名字放条上方左端；最多 3 条，排在触发图标右边的空间里
    local x0 = math.max(x, LANE_L + 2)
    local rows = 3
    f.trigEmpty:SetShown(#items == 0 and #bars == 0)
    for i = 1, math.max(#bars, #L.bars) do
        local r = laneBar(f, L, i)
        local bdat = bars[i]
        if bdat and i <= rows then
            local endX = math.min(BW - 10, xOf(f, bdat.left))
            r:ClearAllPoints(); r:SetPoint("TOPLEFT", f, "TOPLEFT", x0, L.y - 12 - (i - 1) * 13)
            r:SetWidth(math.max(24, BW - 10 - x0))
            r.t:SetWidth(math.max(2, endX - x0)); r.t:SetVertexColor(bdat.c[1], bdat.c[2], bdat.c[3], 0.9)
            r.l:SetText(bdat.name .. "  |cff" .. hex(C.ink) .. fmtLeft(bdat.left) .. "|r"); r:Show()
            r._tipT = bdat.tipT; r._tipL = {}
            for _, l in ipairs(bdat.tip or {}) do r._tipL[#r._tipL + 1] = l end
            r._tipL[#r._tipL + 1] = "剩余约 " .. fmtLeft(bdat.left) .. " 秒"
        else r:Hide() end
    end
    -- 短冷却 / 大招 / 生存
    local short, major = splitCds(tr)
    local function cdItems(ids, color)
        local out = {}
        for i, id in ipairs(ids) do
            local cd = E.Cd(id)
            local free = (id == 43265 and tr.dndFree)
            out[#out + 1] = { id = id, texture = C_Spell.GetSpellTexture(id), key = keyOf(id), left = free and 0 or ((cd.charges > 0) and 0 or cd.left), on = free, color = color,
                              count = cd.max > 1 and tostring(cd.charges) or nil, order = i, name = NAME[id],
                              tip = { cd.max > 1 and string.format("充能 %d / %d", cd.charges, cd.max) or string.format("冷却约 %d 秒", math.floor((cd.dur or 0) + 0.5)) } }
        end
        return out
    end
    local sh = cdItems(short, C.proc)
    if plit then for _, it in ipairs(sh) do if it.id == plit.actId then it.on, it.color, it.left = true, C.proc, 0 end end end
    placeCds(f, f.lanes["短冷却"], sh)
    local mj = cdItems(major, C.major)
    for _, slot in ipairs({ 13, 14 }) do
        local t = tr.trinkets[slot]
        if t and t.item then
            local ik = shortKey(E.ItemKeyOf and E.ItemKeyOf(t.item, slot))
            mj[#mj + 1] = { texture = C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(t.item) or 134400, key = (ik ~= "" and ik) or keyOf(t.spell),
                            left = math.max(0, (t.readyAt or 0) - GetTime()), order = 10 + slot, name = slot == 13 and "饰品 1" or "饰品 2" }
        end
    end
    if br.burst then for _, it in ipairs(mj) do if it.left <= 0 then it.on, it.color = true, C.major end end end
    placeCds(f, f.lanes["大招"], mj)
    -- 控制轨：能打断时心灵冰冻亮红站上金线；开关关了整条不画
    layoutB(f)
    local ctrlIds = {}
    for _, id in ipairs(H.CtrlOn() and tr.ctrl or {}) do if known(id) then ctrlIds[#ctrlIds + 1] = id end end
    local cv = cdItems(ctrlIds, C.short)
    for _, it in ipairs(cv) do
        it.tip = { CTRL_TIP[it.id] or "", it.tip and it.tip[1] or "" }
        if it.id == 47528 and tr.interrupt and it.left <= 0 then it.on, it.color, it.name = true, C.bad, "心灵冰冻：目标在读条，可以打断" end
    end
    placeCds(f, f.lanes["控制"], cv)
    setColor(f.lanes["控制"].label, tr.interrupt and C.bad or C.ink3)
    local defIds = {}
    for _, id in ipairs(tr.defs) do if known(id) then defIds[#defIds + 1] = id end end
    local dv = cdItems(defIds, C.def)
    if br.def then for _, it in ipairs(dv) do if it.id == br.def.id and it.left <= 0 then it.on = true end end end
    placeCds(f, f.lanes["生存"], dv)
    updateHp(f.hp)
    f.fb:SetText((feedbackText()))
end

-- ── 对外：挂到钉板 ────────────────────────────────────────────────────
function H.Mode() return (GearInsightDB and GearInsightDB.bloodHudMode == "live") and "live" or "train" end
-- 10-10 截图：资源 / 触发后面压着一块旧钉板的半透明框 → 不再按名单藏，钉板自己的贴图 / 文字和子框体一律藏掉，
--   只留 HUD 两块和悬停才出的 ± / × 按钮；切走时 Detach 后由钉板 Redraw 重新画它要的
local KEEP = { _bhA = true, _bhB = true, btnX = true, btnPlus = true, btnMinus = true }
local function hideLegacy(f)
    local keep = {}
    for k in pairs(KEEP) do local o = rawget(f, k); if o then keep[o] = true end end
    -- 10-10 截图「原有的暴雪的不显示了」：切回暴雪助手时旧钉板的图标 / 底板没回来 → 记下这次藏了哪些，Detach 时原样放回
    f._bhHidden = f._bhHidden or {}
    local function hide(o) if o:IsShown() then o:Hide(); f._bhHidden[#f._bhHidden + 1] = o end end
    if f.GetRegions then for _, r in ipairs({ f:GetRegions() }) do if type(r) == "table" and r.Hide then hide(r) end end end
    if f.GetChildren then for _, c in ipairs({ f:GetChildren() }) do if type(c) == "table" and not keep[c] and c.Hide then hide(c) end end end
    if f.SetBackdropColor then f:SetBackdropColor(0, 0, 0, 0); f:SetBackdropBorderColor(0, 0, 0, 0) end
end
-- 钉板尺寸 / 悬停按钮位置跟着 HUD 走（Redraw 里也调一次，免得被它改回去）
function H.Fit(f)
    local mode = H.Mode()
    local w, h = (mode == "live") and BW or AW, (mode == "live") and BH_ or AH
    if not H.CtrlOn() then h = h - ((mode == "live") and LANE_HS["控制"] or -A_CTRL_H) end   -- 控制轨关掉 → HUD 变矮
    hideLegacy(f)
    if not f._moving and (math.abs((f:GetWidth() or 0) - w) > 0.5 or math.abs((f:GetHeight() or 0) - h) > 0.5) then
        local cx, cy = f:GetCenter()
        f:SetSize(w, h); f._compactW = w
        if cx and cy then f:ClearAllPoints(); f:SetPoint("CENTER", UIParent, "BOTTOMLEFT", cx, cy) end
    end
    if f.btnX then f.btnX:ClearAllPoints(); f.btnX:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", 4, -2) end
    if f.btnPlus then f.btnPlus:ClearAllPoints(); f.btnPlus:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", -20, 0) end
    if f.btnMinus then f.btnMinus:ClearAllPoints(); f.btnMinus:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", -40, 0) end
end
function H.Render(f, br)
    local mode = H.Mode()
    if not f._bhA then f._bhA = buildA(f); f._bhA:SetPoint("TOPLEFT") end
    if not f._bhB then f._bhB = buildB(f); f._bhB:SetPoint("TOPLEFT") end
    H.Fit(f)
    if mode == "live" then f._bhA:Hide(); f._bhB:Show(); renderB(f._bhB, br); applyLook(f._bhB)
    else f._bhB:Hide(); f._bhA:Show(); renderA(f._bhA, br); applyLook(f._bhA) end
end
function H.Detach(f)
    if f._bhA then f._bhA:Hide() end
    if f._bhB then f._bhB:Hide() end
    for _, o in ipairs(f._bhHidden or {}) do o:Show() end   -- 旧钉板原样放回，接着由钉板 Redraw 决定各自显不显示
    f._bhHidden = nil
    if H.pop then H.pop:Hide() end
    -- 旧钉板底板按用户调的背景不透明度放回（GearInsightDB.tacticBgAlpha，默认 0.85）
    if f.SetBackdropColor then
        local a = tonumber(GearInsightDB and GearInsightDB.tacticBgAlpha) or 0.85
        f:SetBackdropColor(0.04, 0.05, 0.08, a); f:SetBackdropBorderColor(1, 0.82, 0, math.min(0.5, a * 0.6))
    end
end
H.SIZE = { train = { AW, AH }, live = { BW, BH_ } }
