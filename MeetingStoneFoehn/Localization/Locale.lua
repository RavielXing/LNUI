BuildEnv(...)

local gameLocale = GAME_LOCALE or GetLocale()
if gameLocale == 'enGB' then
    gameLocale = 'enUS'
end

L = setmetatable({}, {
    __index = function(t, key)
        rawset(t, key, key)
        return key
    end,
})

local writer = setmetatable({}, {
    __newindex = function(_, key, value)
        rawset(L, key, value == true and key or value)
    end,
    __index = function(_, key)
        error('本地化文件里只写不读：' .. tostring(key), 2)
    end,
})

function NewLocaleTable(locale, isDefault)
    if isDefault or locale == gameLocale then
        return writer
    end
end
