local ADDON_NAME, ns = ...

-------------------------------------------------------------------------------
------------------------------ DATAMINE TOOLTIP -------------------------------
-------------------------------------------------------------------------------

local NameResolver = {cache = {}, prepared = {}}

function NameResolver:IsLink(link)
    if link == nil then return link end
    return strsub(link, 1, 5) == 'unit:'
end

function NameResolver:Prepare(link)
    if self:IsLink(link) and not (self.cache[link] or self.prepared[link]) then
        C_TooltipInfo.GetHyperlink(link)
        self.prepared[link] = true
    end
end

function NameResolver:Resolve(link)
    if not self:IsLink(link) then return link or UNKNOWN end
    if not self.prepared[link] then
        ns.Debug('ERROR: npc link not prepared:', link)
    end

    local name = self.cache[link]
    if name == nil then
        name = UNKNOWN
        local tooltipData = C_TooltipInfo.GetHyperlink(link)
        if tooltipData then
            local line = tooltipData.lines and tooltipData.lines[1]
            if line then name = line.leftText or UNKNOWN end
        end
        if name == UNKNOWN then
            ns.Debug('NameResolver returned UNKNOWN')
        else
            self.cache[link] = name
        end
    end
    return name
end

-------------------------------------------------------------------------------
------------------------------- CALENDAR EVENTS -------------------------------
-------------------------------------------------------------------------------

-- 修复：12.0战斗中日历事件字段可能为secret，不能作为表键
-- 改用纯本地字符串+索引作为键，所有event字段访问加pcall
local activeCalenderEvents = {}
local activeCalenderEventSet = {}

local function UpdateActiveCalendarEvents()
    -- 关键修复1：如果在战斗中，延迟到脱战后执行，避免API返回secret值
    if InCombatLockdown() then
        C_Timer.After(2, UpdateActiveCalendarEvents)
        return
    end

    local current = C_DateAndTime.GetCurrentCalendarTime()
    
    -- 安全设置月份
    local ok = pcall(function()
        C_Calendar.SetAbsMonth(current.month, current.year)
    end)
    if not ok then
        -- API不可用，5分钟后重试
        C_Timer.After(300, UpdateActiveCalendarEvents)
        return
    end

    wipe(activeCalenderEvents)
    wipe(activeCalenderEventSet)

    local day = current.monthDay
    local numEvents = C_Calendar.GetNumDayEvents(0, day)

    for i = 1, numEvents do
        -- 关键修复2：安全获取事件对象
        local success, event = pcall(C_Calendar.GetDayEvent, 0, day, i)
        
        if success and event then
            -- 关键修复3：表键使用纯字符串+索引，绝不使用event中的任何字段
            -- 避免 "table index is secret" 错误
            local safeKey = "cal_evt_" .. day .. "_" .. i
            
            -- 尝试获取事件信息用于显示，但失败不影响核心功能
            local title, calendarType, eventType, hour, minute
            
            success, title = pcall(function() return event.title end)
            if not success then title = nil end
            
            success, calendarType = pcall(function() return event.calendarType end)
            if not success then calendarType = nil end
            
            success, eventType = pcall(function() return event.eventType end)
            if not success then eventType = nil end
            
            success, hour = pcall(function() return event.hour end)
            if not success then hour = nil end
            
            success, minute = pcall(function() return event.minute end)
            if not success then minute = nil end
            
            -- 安全地存储数据
            local entry = {
                key = safeKey,
                title = title,
                calendarType = calendarType,
                eventType = eventType,
                hour = hour,
                minute = minute,
                index = i
            }
            
            table.insert(activeCalenderEvents, entry)
            activeCalenderEventSet[safeKey] = true
        end
    end

    local nextDay = (((23 - current.hour) * 60) + (60 - current.minute)) * 60 + 5
    C_Timer.After(nextDay, UpdateActiveCalendarEvents)
end

local function IsCalendarEventActive(eventID)
    if not eventID then return false end
    
    -- 关键修复4：安全转换eventID，防止传入的ID本身也是secret
    local success, idString = pcall(tostring, eventID)
    if success and idString then
        -- 先尝试直接匹配（兼容旧版传入字符串的情况）
        if activeCalenderEventSet[idString] then return true end
        
        -- 尝试匹配存储的key
        for _, event in ipairs(activeCalenderEvents) do
            if event.key == idString then
                return true
            end
        end
    end
    
    return false
end

-------------------------------------------------------------------------------
-------------------------------- LINK RENDERER --------------------------------
-------------------------------------------------------------------------------

local function PrepareLinks(str)
    if not str then return end
    for type, id in str:gmatch('{(%l+):(%d+)(%l*)}') do
        id = tonumber(id)
        if type == 'npc' then
            NameResolver:Prepare(('unit:Creature-0-0-0-0-%d'):format(id))
        elseif type == 'item' then
            C_Item.RequestLoadItemDataByID(id)
        elseif type == 'daily' or type == 'quest' then
            C_QuestLog.RequestLoadQuestByID(id)
        elseif type == 'spell' then
            C_Spell.RequestLoadSpellData(id)
        end
    end
end

local function RenderLinks(str, nameOnly)
    local links, _ = str:gsub('{(%l+):(%d+)(%l*)}', function(type, id, suffix)
        id = tonumber(id)
        if type == 'npc' then
            local name = NameResolver:Resolve('unit:Creature-0-0-0-0-' .. id)
            name = name .. (suffix or '')
            if nameOnly then return name end
            return ns.color.NPC(name)
        elseif type == 'achievement' then
            if nameOnly then
                local _, name = GetAchievementInfo(id)
                if name then return name end
            else
                local link = GetAchievementLink(id)
                if link then
                    return ns.GetIconLink('achievement', 15) .. link
                end
            end
        elseif type == 'currency' then
            local info = C_CurrencyInfo.GetCurrencyInfo(id)
            if info then
                if nameOnly then return info.name end
                local link = C_CurrencyInfo.GetCurrencyLink(id, 0)
                if link then
                    return '|T' .. info.iconFileID .. ':0|t ' .. link
                end
            end
        elseif type == 'faction' then
            local name = ns.api.GetFactionInfoByID(id)
            if nameOnly then return name end
            return ns.color.NPC(name)
        elseif type == 'item' then
            local name, link, _, _, _, _, _, _, _, icon = C_Item.GetItemInfo(id)
            if link and icon then
                return nameOnly and (name .. (suffix or '')) or
                           ('|T' .. icon .. ':0|t ' .. link)
            end
        elseif type == 'daily' or type == 'quest' then
            local name = C_QuestLog.GetTitleForQuestID(id)
            if name then
                if nameOnly then return name end
                local icon = type == 'daily' and 'quest_ab' or 'quest_ay'
                return ns.GetIconLink(icon, 12) ..
                           ns.color.Yellow('[' .. name .. ']')
            end
        elseif type == 'spell' then
            local name, _, icon = ns.api.GetSpellInfo(id)
            if name and icon then
                if nameOnly then return name end
                return ns.color.Spell('|T' .. icon .. ':0|t [' .. name .. ']')
            end
        elseif type == 'map' then
            local name = C_Map.GetMapInfo(id).name
            if nameOnly then return name end
            return ns.color.Yellow(name)
        elseif type == 'area' then
            local name = C_Map.GetAreaInfo(id)
            if nameOnly then return name end
            return ns.color.Yellow(name)
        elseif type == 'pet' then
            local name, icon = C_PetJournal.GetPetInfoBySpeciesID(id)
            return ns.GetIconLink(icon, 12) ..
                       ns.color.Green(' [' .. name .. ']')
        end
        return type .. '+' .. id
    end)
    
    local function renderNonNumeric(str, nameOnly)
        local result = str:gsub('{(%l+):([^{}]+)}', function(type, text)
            if nameOnly then return text end
            if type == 'bug' then return ns.color.Red(text) end
            if type == 'emote' then return ns.color.Orange(text) end
            if type == 'location' or type == 'map' or type == 'area' then
                return ns.color.Yellow(text)
            end
            if type == 'note' then return ns.color.Orange(text) end
            if type == 'object' then return ns.color.Yellow(text) end
            if type == 'title' then return ns.color.Yellow(text) end
            if type == 'npc' then return ns.color.NPC(text) end
            if type == 'yell' then return ns.color.Red(text) end
            if type == 'faction' then return ns.color.NPC(text) end
            if type == 'wq' then
                local icon = ns.GetIconLink('world_quest', 16, 0, -1)
                return icon .. ns.color.Yellow('[' .. text .. ']')
            end
            if type == 'quest' then
                local icon = ns.GetIconLink('quest_ay', 16, 0, -1)
                return icon .. ns.color.Yellow('[' .. text .. ']')
            end
            if type == 'dot' then
                local r, g, b = ns.getARGB(text, 255)
                local texStr = '|T%s:0::::16:16::16::16:%d:%d:%d|t'
                return texStr:format(ns.GetGlowPath('peg_bl'), r, g, b)
            end
            return type .. '+' .. text
        end)
        if result == str then
            return result
        else
            return renderNonNumeric(result, nameOnly)
        end
    end
    links = renderNonNumeric(links, nameOnly)
    return links
end

-------------------------------------------------------------------------------
-------------------------------- PLAYER FUNCTIONS -----------------------------
-------------------------------------------------------------------------------

local function PlayerHasItem(item, count)
    return C_Item.GetItemCount(item, true) >=
               (count and count > 1 and count or 1)
end

local function PlayerHasProfession(skillID)
    for _, prof in pairs({GetProfessions()}) do
        local id = select(7, GetProfessionInfo(prof))
        if skillID == id then return true end
    end
    return false
end

-------------------------------------------------------------------------------
------------------------------ DATABASE FUNCTIONS -----------------------------
-------------------------------------------------------------------------------

local function GetDatabaseTable(...)
    local db = _G[ADDON_NAME .. 'DB']
    for _, key in ipairs({...}) do
        if db[key] == nil then db[key] = {} end
        db = db[key]
    end
    return db
end

-------------------------------------------------------------------------------
------------------------------ LOCALE FUNCTIONS -------------------------------
-------------------------------------------------------------------------------

local AceLocale = LibStub('AceLocale-3.0')
local LOCALES = {}

local function NewLocale(locale)
    if LOCALES[locale] then return LOCALES[locale] end
    local L = AceLocale:NewLocale(ADDON_NAME, locale, (locale == 'enUS'), true)
    if not L then return end
    local wrapper = {}
    setmetatable(wrapper, {
        __index = function(self, key) return L[key] end,
        __newindex = function(self, key, value)
            if value == nil then return end
            L[key] = value
        end
    })
    return wrapper
end

-------------------------------------------------------------------------------
------------------------------ TABLE CONVERTERS -------------------------------
-------------------------------------------------------------------------------

local function AsTable(value, class)
    if type(value) == 'nil' then return end
    if type(value) ~= 'table' then return {value} end
    if class and ns.IsInstance(value, class) then return {value} end
    return value
end

local function AsIDTable(value)
    if type(value) == 'nil' then return end
    if type(value) ~= 'table' then return {{id = value}} end
    if value.id then return {value} end
    for i, v in ipairs(value) do
        if type(v) == 'number' then value[i] = {id = v} end
    end
    return value
end

-------------------------------------------------------------------------------
---------------------------- REPUTATION FORMATTER -----------------------------
-------------------------------------------------------------------------------

local REP_LEVELS = {3000, 6000, 12000, 21000}

local function FormatReputation(amount)
    for i, v in ipairs(REP_LEVELS) do
        if amount < v then return amount .. '/' .. v end
        amount = amount - v
    end
    return tostring(amount)
end

-------------------------------------------------------------------------------

ns.AsIDTable = AsIDTable
ns.AsTable = AsTable
ns.GetDatabaseTable = GetDatabaseTable
ns.IsCalendarEventActive = IsCalendarEventActive
ns.NameResolver = NameResolver
ns.NewLocale = NewLocale
ns.PlayerHasItem = PlayerHasItem
ns.PlayerHasProfession = PlayerHasProfession
ns.PrepareLinks = PrepareLinks
ns.RenderLinks = RenderLinks
ns.UpdateActiveCalendarEvents = UpdateActiveCalendarEvents
ns.FormatReputation = FormatReputation