local _, ns = ...

local MM = {}
ns.MiliMedia = MM

local PREFIX = {
    zhTW = "米利UI: ",
    zhCN = "米利UI: ",
}

local TEXTURES = {
    { name = "MiliUI Satin",        zhTW = "緞面",         zhCN = "缎面" },
    { name = "MiliUI Rainbow",      zhTW = "彩虹",         zhCN = "彩虹" },
    { name = "MiliUI Rainbow Soft", zhTW = "彩虹（柔和）", zhCN = "彩虹（柔和）" },
    { name = "MiliUI Cosmos",       zhTW = "宇宙星辰",     zhCN = "宇宙星辰" },
    { name = "MiliUI Lightning",    zhTW = "閃電",         zhCN = "闪电" },
    { name = "MiliUI Lava",         zhTW = "熔岩",         zhCN = "熔岩" },
    { name = "MiliUI Flame",        zhTW = "火焰",         zhCN = "火焰" },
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
