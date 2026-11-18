
local ADDON, ns = ...

local MM = {}
ns.MiliMedia = MM

local PREFIX = {
    zhTW = "米利UI: ",
    zhCN = "米利UI: ",
}

local TEXTURES = {
    { name = "MiliUI Satin",        zhTW = "緞面",         zhCN = "缎面" },
    { name = "MiliUI Ombre",        zhTW = "漸染",         zhCN = "渐染" },
    { name = "MiliUI Rainbow",      zhTW = "彩虹",         zhCN = "彩虹" },
    { name = "MiliUI Rainbow Soft", zhTW = "彩虹（柔和）", zhCN = "彩虹（柔和）" },
    { name = "MiliUI Cosmos",       zhTW = "宇宙星辰",     zhCN = "宇宙星辰" },
    { name = "MiliUI Lightning",    zhTW = "閃電",         zhCN = "闪电" },
    { name = "MiliUI Lava",         zhTW = "熔岩",         zhCN = "熔岩" },
    { name = "MiliUI Flame",        zhTW = "火焰",         zhCN = "火焰" },
    { name = "MiliUI Sakura",       zhTW = "櫻花",         zhCN = "樱花" },
    { name = "MiliUI Seigaiha",     zhTW = "青海波",       zhCN = "青海波" },
    { name = "MiliUI Sky Lantern",  zhTW = "天燈",         zhCN = "天灯" },
    { name = "MiliUI Hakka Floral", zhTW = "客家花布",     zhCN = "客家花布" },
    { name = "MiliUI Majolica Tile", zhTW = "老花磚",      zhCN = "老花砖" },
    { name = "MiliUI Bubble Tea",   zhTW = "珍珠奶茶",     zhCN = "珍珠奶茶" },
    { name = "MiliUI Aurora",       zhTW = "極光",         zhCN = "极光" },
    { name = "MiliUI Momiji",       zhTW = "紅葉",         zhCN = "红叶" },
    { name = "MiliUI Fireflies",    zhTW = "螢火蟲",       zhCN = "萤火虫" },
    { name = "MiliUI Koi Pond",     zhTW = "錦鯉水波",     zhCN = "锦鲤水波" },
    { name = "MiliUI Night Market", zhTW = "夜市霓虹",     zhCN = "夜市霓虹" },
    { name = "MiliUI Flip Flops",   zhTW = "藍白拖",       zhCN = "蓝白拖" },
    { name = "MiliUI Blue Magpie",  zhTW = "台灣藍鵲",     zhCN = "台湾蓝鹊" },
}
MM.TEXTURES = TEXTURES

local BY_NAME = {}
for i, def in ipairs(TEXTURES) do BY_NAME[def.name] = i end

local function ClientLocale()
    return type(GetLocale) == "function" and GetLocale() or "enUS"
end

function MM.IsOwnTexture(name)
    return type(name) == "string" and BY_NAME[name] ~= nil
end

function MM.TextureLabel(name, locale)
    local i = type(name) == "string" and BY_NAME[name]
    if not i then return name end
    locale = locale or ClientLocale()
    local prefix, text = PREFIX[locale], TEXTURES[i][locale]
    if prefix and text then return prefix .. text end
    return name
end

function MM.TextureItems(list, always, locale, resolve)
    local function Preview(value)
        if type(resolve) ~= "function" then return nil end
        local ok, path = pcall(resolve, value)
        if ok and (type(path) == "string" or type(path) == "number") then return path end
        return nil
    end
    local present = {}
    if type(list) == "table" then
        for _, name in ipairs(list) do
            if type(name) == "string" then present[name] = true end
        end
    end
    local own, rest = {}, {}
    for _, def in ipairs(TEXTURES) do
        local value = type(always) == "table" and always[def.name] or nil
        if value == nil and present[def.name] then value = def.name end
        if value ~= nil then
            own[#own + 1] = { text = MM.TextureLabel(def.name, locale), value = value, texture = Preview(value) }
        end
    end
    if type(list) == "table" then
        for _, name in ipairs(list) do
            if type(name) == "string" and not BY_NAME[name] then
                rest[#rest + 1] = { text = name, value = name, texture = Preview(name) }
            end
        end
    end
    return own, rest
end

MM.OMBRE_NAME = "MiliUI Ombre"

local OMBRE_BASE = "Interface\\AddOns\\" .. tostring(ADDON) .. "\\Media\\miliui_ombre.png"
local OMBRE_RAMP = "Interface\\AddOns\\" .. tostring(ADDON) .. "\\Media\\miliui_ombre_ramp.png"
local WHITE8X8 = "Interface\\BUTTONS\\WHITE8X8"

function MM.IsOmbre(name)
    return name == MM.OMBRE_NAME
end

local ombreStacks = setmetatable({}, { __mode = "k" })

local function OmbreBuild(bar, fill)
    local mask = bar:CreateMaskTexture()
    mask:SetTexture(WHITE8X8, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    local layer, sub = fill:GetDrawLayer()
    layer, sub = layer or "ARTWORK", sub or 0
    local st = { mask = mask }
    for i = 1, 4 do
        local n = sub + i
        if n > 7 then n = 7 end
        local t = bar:CreateTexture(nil, layer, nil, n)
        t:SetAllPoints(bar)
        if i == 1 then
            t:SetTexture(OMBRE_BASE)
            t:SetTexCoord(0.98, 1, 0, 1)
        elseif i == 4 then
            t:SetTexture(OMBRE_RAMP)
        else
            t:SetTexture(WHITE8X8)
            t:SetBlendMode("MOD")
        end
        t:AddMaskTexture(mask)
        st[i] = t
    end
    ombreStacks[bar] = st
    return st
end

function MM.OmbrePaint(bar, r, g, b, a)
    local fill = bar and bar.GetStatusBarTexture and bar:GetStatusBarTexture()
    if not fill then return false end
    if bar.GetOrientation and bar:GetOrientation() == "VERTICAL" then
        MM.OmbreClear(bar)
        return false
    end
    local st = ombreStacks[bar]
    if not st then st = OmbreBuild(bar, fill) end
    if st.fill ~= fill then
        st.fill = fill
        st.mask:ClearAllPoints()
        st.mask:SetAllPoints(fill)
    end
    fill:SetVertexColor(r, g, b, a)
    for i = 1, 4 do st[i]:SetVertexColor(r, g, b, a) end
    if not st.on then
        st.on = true
        for i = 1, 4 do st[i]:Show() end
    end
    return true
end

function MM.OmbreClear(bar)
    local st = bar and ombreStacks[bar]
    if st and st.on then
        st.on = false
        for i = 1, 4 do st[i]:Hide() end
    end
end
