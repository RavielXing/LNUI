BuildEnv(...)
-- 本地化表L（2.0起自写，替代AceLocale-3.0，用法和结果跟原来一样）：
-- - 键是简中原文（或zhCN.lua里的命名键，如L.FoundRaidBuilder）；缺键返回键本身、不报错（原来注册时开了silent）。
-- - 加载顺序见Localization.xml：本文件 → zhCN（默认，先写全）→ zhTW → enUS；本客户端语言的文件后写，盖掉默认。
--   别的语言的文件拿到nil直接return，那份翻译不进内存。
-- - 客户端语言：GAME_LOCALE（可手动覆盖）优先；enGB按enUS算。跟AceLocale一样。
-- - 不再在AceLocale里登记'MeetingStone'：旧版集合石也用这个名字，两个同时装会共用一张表。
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
-- 语言文件开头调：默认语言（简中）和本客户端语言返回L给它写，别的返回nil。
-- 写true等于写键本身（AceLocale的约定，现在没有文件这样写，留着兼容）。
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
