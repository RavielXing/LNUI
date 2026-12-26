-- 大秘境副本的传送法术。先查Data.lua的KEYSTONE_TELEPORTS；换赛季后插件还没更新、表里没有的本，现从客户端认：
--   传送法术都收在法术书的弹出菜单里（“英雄之路”那几组，没学会的也在菜单里），法术说明写着“传送到某某的入口”。
--   说明里有这个本的名字（C_ChallengeMode.GetMapUIInfo给的，跟说明是同一种语言），就是它的传送法术。
--   认不出来当没有数据，界面照“没有传送数据”显示，不猜。
-- 只有表里没有的本才扫，菜单里的法术一共几百个，认出来就记住；法术说明没到时向客户端要，过几秒再扫；
-- 连扫SCAN_LIMIT遍还没到齐就先停，过RETRY秒界面再问时接着扫。
BuildEnv(...)

local SCAN_DELAY = 2
local SCAN_LIMIT = 4
local RETRY = 60

-- found[挑战模式地图ID] = 法术ID数组
local found = {}
-- 表里没有的本：waiting[挑战模式地图ID] = true还要扫，false是说明都到了也没认出来（不再扫）。给不出名字跟说明没到一样，再扫。
local waiting = {}
local flyoutSpells
local scans, scheduled, lastScan = 0, false, 0

local function Text(value)
    if issecretvalue(value) or type(value) ~= 'string' or value == '' then
        return nil
    end
    return value
end

-- 所有弹出菜单里的法术，只列一次；一个都没有（接口还没就绪）不记，下次再列。
local function FlyoutSpells()
    if flyoutSpells then
        return flyoutSpells
    end
    local list, seen = {}, {}
    for index = 1, C_Flyout.GetNumFlyouts() do
        local flyout = C_Flyout.GetFlyoutID(index)
        local info = flyout and C_Flyout.GetFlyoutInfo(flyout)
        for slot = 1, info and info.numSlots or 0 do
            local entry = C_Flyout.GetFlyoutSlotInfo(flyout, slot)
            local spell = entry and entry.spellID
            if spell and not seen[spell] then
                seen[spell] = true
                list[#list + 1] = spell
            end
        end
    end
    if #list > 0 then
        flyoutSpells = list
    end
    return list
end

-- 认一遍等着的本。返回有没有新认出来的、还有没有说明没到的。
local function Scan()
    local spells = FlyoutSpells()
    local names, matched, missing = {}, false, #spells == 0
    for mapID, wait in pairs(waiting) do
        if wait then
            names[mapID] = Text((C_ChallengeMode.GetMapUIInfo(mapID)))
            missing = missing or not names[mapID]
        end
    end
    local hits = {}
    for _, spell in ipairs(spells) do
        local raw = C_Spell.GetSpellDescription(spell)
        local desc = Text(raw)
        if desc then
            for mapID, name in pairs(names) do
                if desc:find(name, 1, true) then
                    hits[mapID] = hits[mapID] or {}
                    table.insert(hits[mapID], spell)
                end
            end
        elseif issecretvalue(raw) then
            missing = true
        elseif raw == '' and not C_Spell.IsSpellDataCached(spell) then
            -- 空的可能是数据没到，也有的法术本来就没有说明（数据到了还是空的）；nil是没有这个法术
            missing = true
            C_Spell.RequestLoadSpellData(spell)
        end
    end
    for mapID, list in pairs(hits) do
        -- 说明没到齐时一个本可能还有别的法术（两个阵营各一个），先用着，到齐了再定
        local old = found[mapID]
        if not old or #old ~= #list then
            found[mapID], matched = list, true
        end
    end
    if not missing then
        for mapID in pairs(waiting) do
            waiting[mapID] = false
        end
    end
    return matched, missing
end

local function Schedule()
    if scheduled or scans >= SCAN_LIMIT then
        return
    end
    scheduled = true
    C_Timer.After(scans == 0 and 0 or SCAN_DELAY, function()
        scheduled = false
        scans, lastScan = scans + 1, GetTime()
        local matched, missing = Scan()
        if missing then
            Schedule()
        end
        if matched then
            Addon:SendMessage('MEETINGSTONE_TELEPORTS_UPDATED')
        end
    end)
end

-- 挑战模式地图ID对应的传送法术（数组），没有返回nil。界面每次重画都会调：只查表，不分配。
function GetTeleportSpells(mapID)
    if not mapID then
        return nil
    end
    local spells = KEYSTONE_TELEPORTS[mapID] or found[mapID]
    local retry = waiting[mapID] and not scheduled and GetTime() - lastScan > RETRY
    if not spells and waiting[mapID] == nil then
        waiting[mapID] = true
        scans = 0
        Schedule()
    elseif retry then
        scans = 0
        Schedule()
    end
    return spells
end
