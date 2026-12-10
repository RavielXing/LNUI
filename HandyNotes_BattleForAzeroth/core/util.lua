local ADDON_NAME, ns = ...
local NameResolver = {cache = {}, persisted = {}, prepared = {}}

function NameResolver:Load(db)
    if not (db and db.global) then return end
    db.global.npcNames = db.global.npcNames or {}

    if db.global.npcNameLocale ~= GetLocale() then
        wipe(db.global.npcNames)
        db.global.npcNameLocale = GetLocale()
    end

    self.persisted = db.global.npcNames
end

function NameResolver:ResetPrepared() wipe(self.prepared) end

function NameResolver:IsLink(link)
    if link == nil then return link end

    return strsub(link, 1, 5) == 'unit:'
end

function NameResolver:Prepare(link, refresh)

    if self:IsLink(link) and not self.prepared[link] then
        self.prepared[link] = true

        if refresh or not (self.cache[link] or self.persisted[link]) then
            self:Resolve(link, refresh, true)
        end
    end
end

function NameResolver:Resolve(link, refresh, quiet)
    if not self:IsLink(link) then return link or UNKNOWN end

    if not self.prepared[link] then
        ns.Debug('ERROR: npc link not prepared:', link)
    end

    local name
    if not refresh then name = self.cache[link] or self.persisted[link] end

    if name == nil then
        name = UNKNOWN
        local secret = false
        local tooltipData = C_TooltipInfo.GetHyperlink(link)

        if tooltipData then
            local line = tooltipData.lines and tooltipData.lines[1]

            if line then
                name = line.leftText or UNKNOWN

                if issecretvalue and issecretvalue(name) then
                    secret = true
                    name = UNKNOWN
                end
            end
        end

        if name == UNKNOWN then
            if not secret and not quiet then
                ns.Debug('NameResolver returned UNKNOWN:', link)
            end
        else
            self.cache[link] = name
        end
    end

    return name
end

local activeCalenderEvents = {}

local function UpdateActiveCalendarEvents()
    local current = C_DateAndTime.GetCurrentCalendarTime()
    C_Calendar.SetAbsMonth(current.month, current.year)
    wipe(activeCalenderEvents)
    local day = current.monthDay

    for i = 1, C_Calendar.GetNumDayEvents(0, day) do
        local event = C_Calendar.GetDayEvent(0, day, i)
        local eventID = event and event.eventID

        if eventID and not (issecretvalue and issecretvalue(eventID)) then
            activeCalenderEvents[eventID] = true
        end
    end

    local nextDay = (((23 - current.hour) * 60) + (60 - current.minute)) * 60 +
                        5
    C_Timer.After(nextDay, UpdateActiveCalendarEvents)
end

local function IsCalendarEventActive(eventID)
    return activeCalenderEvents[eventID] and true or false
end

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

            if not name and C_MajorFactions then
                local data = C_MajorFactions.GetMajorFactionData(id)
                name = data and data.name
            end

            if not name then return type .. '+' .. id end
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

local nodeTextKeys = {'label', 'sublabel', 'note', 'rlabel', 'location'}

local function PreloadSecretNPCs(refresh)
    if not ns.maps then return end
    local inInstance = IsInInstance()
    local keep = {}

    local function preload(text)
        if type(text) ~= 'string' then return end

        for id in text:gmatch('{npc:(%d+)}') do
            local link = ('unit:Creature-0-0-0-0-%s'):format(id)
            keep[link] = true

            if not inInstance then
                NameResolver:Prepare(link, refresh)
                local name = NameResolver.cache[link]
                name = name or NameResolver.persisted[link]
                if name then NameResolver.persisted[link] = name end
            end
        end
    end

    for _, map in pairs(ns.maps) do
        if map.secret then
            for _, node in pairs(map.nodes or {}) do
                for _, key in ipairs(nodeTextKeys) do
                    preload(node[key])
                end

                for _, poi in ipairs(node.pois or {}) do
                    preload(poi.label)
                    preload(poi.sublabel)
                    preload(poi.note)
                end
            end
        end
    end

    if not inInstance then
        for link in pairs(NameResolver.persisted) do
            if not keep[link] then NameResolver.persisted[link] = nil end
        end
    end
end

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

local function GetDatabaseTable(...)
    local db = _G[ADDON_NAME .. 'DB']

    for _, key in ipairs({...}) do
        if db[key] == nil then db[key] = {} end
        db = db[key]
    end

    return db
end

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

local REP_LEVELS = {3000, 6000, 12000, 21000}

local function FormatReputation(amount)

    for i, v in ipairs(REP_LEVELS) do
        if amount < v then return amount .. '/' .. v end
        amount = amount - v
    end

    return tostring(amount)
end

ns.AsIDTable = AsIDTable
ns.AsTable = AsTable
ns.GetDatabaseTable = GetDatabaseTable
ns.IsCalendarEventActive = IsCalendarEventActive
ns.NameResolver = NameResolver
ns.NewLocale = NewLocale
ns.PlayerHasItem = PlayerHasItem
ns.PlayerHasProfession = PlayerHasProfession
ns.PrepareLinks = PrepareLinks
ns.PreloadSecretNPCs = PreloadSecretNPCs
ns.RenderLinks = RenderLinks
ns.UpdateActiveCalendarEvents = UpdateActiveCalendarEvents
ns.FormatReputation = FormatReputation
