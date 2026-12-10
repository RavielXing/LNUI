local addonName = ...
-- Locale.lua —— 多语言框架（zhCN 原文即 key，缺失翻译回退中文）
local Locale = {}
Locale.fallbackLocale = "zhCN"
Locale.strings = {}

local function GetCurrent()
    local ok, loc = pcall(function() return GetLocale() end)
    if ok and type(loc) == "string" and loc ~= "" then return loc end

    return "zhCN"
end

Locale.currentLocale = GetCurrent()

function Locale:Register(loc, tbl)
    if type(loc) ~= "string" or type(tbl) ~= "table" then return end
    local target = self.strings[loc]

    if not target then
        target = {}
        self.strings[loc] = target
    end

    for key, value in pairs(tbl) do
        if type(key) == "string" and type(value) == "string" then target[key] = value end
    end
end

function Locale:Translate(key)
    if type(key) ~= "string" then return key end
    local loc = self.currentLocale

    if loc ~= self.fallbackLocale then
        local tbl = self.strings[loc]
        local text = tbl and tbl[key]
        if text then return text end
    end

    return key
end

function Locale:SetLocale(loc)
    if type(loc) == "string" and loc ~= "" then self.currentLocale = loc end
end

function Locale:HasLocale(loc)
    return self.strings[loc] ~= nil
end

setmetatable(Locale, { __call = function(self, key) return self:Translate(key) end })
_G.LNuiL = Locale
