local ADDON_NAME, ns = ...
local L = ns.locale
local Class = ns.Class
local Group = ns.Group
local IsInstance = ns.IsInstance
local Requirement = ns.requirement.Requirement
local Node = Class('Node', nil, {
    label = UNKNOWN,
    minimap = true,
    alpha = 1,
    scale = 1,
    icon = 'default',
    group = ns.groups.MISC
})

function Node:Initialize(attrs)
    if attrs then for k, v in pairs(attrs) do self[k] = v end end
    self.quest = ns.AsTable(self.quest)
    self.questDeps = ns.AsTable(self.questDeps)
    self.parent = ns.AsIDTable(self.parent)
    self.requires = ns.AsTable(self.requires, Requirement)
    self.group = ns.AsTable(self.group, Group)
    self.vignette = ns.AsTable(self.vignette)

    for _, group in pairs(self.group) do
        if not IsInstance(group, Group) then
            error('group attribute must be a Group class instance: ' .. group)
        end
    end

    if self.areaPOI then
        self.interval = ns.Intervals.LiveEvent({areaPoiID = self.areaPOI})
    end
end

function Node:GetDisplayInfo(mapID, minimap)
    local icon = ns.GetIconPath(self.icon)
    local scale = self.scale * self.group[1]:GetScale(mapID)

    if self.interval and ns:GetOpt('interval_enlarged') then
        local isLive = IsInstance(self.interval, ns.Intervals.LiveEvent)
        if (isLive and self.interval:IsSoon()) or
            (not isLive and self.interval:IsGreen()) then
            scale = self.scale * 2.5 * self.group[1]:GetScale(mapID)
        elseif (isLive and self.interval:IsYellow()) or
            (not isLive and self.interval:IsSoon()) then
            scale = self.scale * 1.8 * self.group[1]:GetScale(mapID)
        end
    end

    local alpha = self.alpha * self.group[1]:GetAlpha(mapID)
    if not minimap and WorldMapFrame.isMaximized and
        ns:GetOpt('maximized_enlarged') then
        scale = scale * 1.3
    end

    return icon, scale, alpha
end

function Node:GetGlow(mapID, minimap, focused)

    if self.glow then
        local _, scale, alpha = self:GetDisplayInfo(mapID, minimap)
        self.glow.alpha = alpha
        self.glow.scale = scale

        if focused then
            self.glow.r, self.glow.g, self.glow.b = 0, 1, 0
        elseif self.OnClick then
            self.glow.r, self.glow.g, self.glow.b = 0, 0, 1
        else
            self.glow.r, self.glow.g, self.glow.b = 1, 1, 0
        end

        return self.glow
    end
end

function Node:IsCollected(type)

    for reward in self:IterateRewards() do
        if (not type or ns.IsInstance(reward, type)) and reward:IsEnabled() then
            if reward:IsObtainable() and not reward:IsObtained() then
                return false
            end
        end
    end

    return true
end

function Node:IsCompleted()

    if self.quest and self.questAny then
        for i, quest in ipairs(self.quest) do
            if C_QuestLog.IsQuestFlaggedCompleted(quest) then
                return true
            end
        end
    elseif self.quest then
        for i, quest in ipairs(self.quest) do
            if not C_QuestLog.IsQuestFlaggedCompleted(quest) then
                return false
            end
        end

        return true
    end

    return false
end

function Node:IsEnabled()
    if not self:PrerequisiteCompleted() then return false end

    if self.group == ns.groups.QUEST or not ns:GetOpt('show_completed_nodes') then
        if self:IsCompleted() then return false end
    end

    if self.faction then
        if ns:GetOpt('ignore_faction_restrictions') then return true end
        if self.faction ~= ns.faction then return false end
    end

    if self.class then
        if ns:GetOpt('ignore_class_restrictions') then return true end
        if self.class ~= ns.class then return false end
    end

    return true
end

function Node:IterateRewards()
    local index, reward = 0, nil

    return function()
        if not (self.rewards and #self.rewards) then return end

        repeat
            index = index + 1
            if index > #self.rewards then return end
            reward = self.rewards[index]
        until reward and reward:IsEnabled()

        return reward
    end
end

function Node:PrerequisiteCompleted()
    if not self.questDeps then return true end

    for i, quest in ipairs(self.questDeps) do
        if not C_QuestLog.IsQuestFlaggedCompleted(quest) then
            return false
        end
    end

    return true
end

function Node:Prepare()

    if type(self.icon) == 'string' and ns.icons[self.icon] == nil then
        error('unknown icon: ' .. self.icon)
    end

    if not self.glow then
        local icon = ns.GetGlowPath(self.icon)
        if icon then self.glow = ns.poi.Glow({icon = icon}) end
    end

    ns.PrepareLinks(self.label)
    ns.PrepareLinks(self.sublabel)
    ns.PrepareLinks(self.location)
    ns.PrepareLinks(self.note)
    ns.PrepareLinks(self.rlabel)

    if self.requires then
        for i, req in ipairs(self.requires) do
            if IsInstance(req, Requirement) then
                ns.PrepareLinks(req:GetText())
            else
                ns.PrepareLinks(req)
            end
        end
    end

    if self.rewards then
        for i, reward in ipairs(self.rewards) do reward:Prepare() end
    end
end

function Node:Render(tooltip, focusable)
    tooltip:SetText(ns.RenderLinks(self.label, true))
    local color, text
    local rlabel = self.rlabel or ''

    if self.rlabelSuffix and rawget(self, 'rlabel') ~= nil then
        rlabel = (#rlabel > 0) and (rlabel .. ' ' .. self.rlabelSuffix) or
                     self.rlabelSuffix
    end

    if self.questCount and self.quest and #self.quest then
        local count = 0

        for i, quest in ipairs(self.quest) do
            if C_QuestLog.IsQuestFlaggedCompleted(quest) then
                count = count + 1
            end
        end

        color = (count == #self.quest) and ns.status.Green or ns.status.Gray
        rlabel = rlabel .. ' ' .. color(tostring(count) .. '/' .. #self.quest)
    end

    if self.faction then
        rlabel = rlabel .. ' ' ..
                     ns.GetIconLink(self.faction:lower(), 16, 1, -1)
    end

    if focusable then
        local focus = ns.GetIconLink('left_mouse', 12) ..
                          ns.status.Gray(L['focus'])
        rlabel = (#rlabel > 0) and focus .. ' ' .. rlabel or focus
    end

    if self.OnClick then
        local click = ns.GetIconLink('left_mouse', 12)
        rlabel = click .. ' ' .. ns.status.Gray(self.clabel) or click
    end

    if #rlabel > 0 then
        local rtext = _G[tooltip:GetName() .. 'TextRight1']
        rtext:SetTextColor(1, 1, 1)
        rtext:SetText(ns.RenderLinks(rlabel, true))
        rtext:Show()
    end

    if self.devnote and _G['HandyNotes_ZarPluginsDevelopment'] then
        tooltip:AddLine(ns.RenderLinks(self.devnote), 1, 0, 1)
    end

    if self.areaPOI and _G['HandyNotes_ZarPluginsDevelopment'] then
        local _, scale = self:GetDisplayInfo(0, true)
        tooltip:AddLine(ns.RenderLinks('Poi ID: ' .. self.areaPOI), 0.58, 0.43,
            0.84)
        tooltip:AddLine(ns.RenderLinks('scale: ' .. ('%.2f'):format(scale)),
            0.58, 0.43, 0.84)
    end

    if self.sublabel then
        tooltip:AddLine(ns.RenderLinks(self.sublabel, true), 1, 1, 1)
    end

    if self.requires then
        for i, req in ipairs(self.requires) do
            if IsInstance(req, Requirement) then
                color = req:IsMet() and ns.color.White or ns.color.Red
                text = color(L['requires'] .. ' ' .. req:GetText())
            else
                text = ns.color.Red(L['requires'] .. ' ' .. req)
            end

            tooltip:AddLine(ns.RenderLinks(text, true))
        end
    end

    if self.location and ns:GetOpt('show_notes') then
        if self.requires or self.sublabel then
            GameTooltip_AddBlankLineToTooltip(tooltip)
        end

        tooltip:AddLine(ns.RenderLinks(self.location), 1, 1, 1, true)
    end

    if self.note and ns:GetOpt('show_notes') then
        if self.requires or self.sublabel or self.location then
            GameTooltip_AddBlankLineToTooltip(tooltip)
        end

        tooltip:AddLine(ns.RenderLinks(self.note), 1, 1, 1, true)
    end

    if self.interval then
        local intervalText = self.interval:GetText()

        if intervalText then
            GameTooltip_AddBlankLineToTooltip(tooltip)
            local lines = {}

            for line in (intervalText .. '\n'):gmatch('(.-)\n') do
                lines[#lines + 1] = line
            end

            if #lines > 0 and lines[#lines] == '' then
                lines[#lines] = nil
            end

            for i, line in ipairs(lines) do
                if line == '' then
                    GameTooltip_AddBlankLineToTooltip(tooltip)
                else
                    tooltip:AddLine(ns.RenderLinks(line), 1, 1, 1, true)
                end
            end
        end
    end

    if self.rewards and ns:GetOpt('show_loot') then
        self:RenderRewards(tooltip)
    end

    if self.spellID then
        local spell = Spell:CreateFromSpellID(self.spellID)
        self.cancelSpellDataCallback = spell:ContinueWithCancelOnSpellLoad(
            function()
                GameTooltip_AddBlankLineToTooltip(tooltip)
                EmbeddedItemTooltip_SetSpellWithTextureByID(tooltip.ItemTooltip,
                    self.spellID, spell:GetSpellTexture())
                self.cancelSpellDataCallback = nil
            end);
    end
end

function Node:RenderRewards(tooltip)
    local firstAchieve, firstOther = true, true

    for reward in self:IterateRewards() do
        local isAchieve = ns.IsInstance(reward, ns.reward.Achievement)
        local isSpacer = ns.IsInstance(reward, ns.reward.Spacer)

        if isAchieve and firstAchieve then
            tooltip:AddLine(' ')
            firstAchieve = false
        elseif not (isAchieve or isSpacer) and firstOther then
            tooltip:AddLine(' ')
            firstOther = false
        end

        reward:Render(tooltip)
    end
end

function Node:Unrender(tooltip)

    if self.cancelSpellDataCallback then
        self.cancelSpellDataCallback()
        self.cancelSpellDataCallback = nil
    end
end

local Collectible = Class('Collectible', Node)

function Collectible.getters:label()
    if self.id then return ('{npc:%d}'):format(self.id) end
    if self.item then return ('{item:%d}'):format(self.item) end

    for reward in self:IterateRewards() do
        if IsInstance(reward, ns.reward.Achievement) then
            return GetAchievementCriteriaInfoByID(reward.id,
                reward.criteria[1].id) or UNKNOWN
        end
    end

    return UNKNOWN
end

function Collectible:IsCompleted()
    if self:IsCollected() then return true end

    return Node.IsCompleted(self)
end

local Intro = Class('Intro', Node, {
    icon = 'quest_ay',
    scale = 3,
    group = ns.groups.QUEST,
    minimap = false
})

function Intro:Initialize(attrs)
    Node.Initialize(self, attrs)

    if self.quest then
        C_QuestLog.GetTitleForQuestID(self.quest[1])
    end
end

function Intro.getters:label()

    if self.quest then
        return C_QuestLog.GetTitleForQuestID(self.quest[1]) or UNKNOWN
    end

    return UNKNOWN
end

local Item = Class('Item', Node, {icon = 454046})

function Item:Initialize(attrs)
    Node.Initialize(self, attrs)
    if not self.id then error('id required for Item nodes') end

    if not self.icon then
        self.icon = 454046
        local item = _G.Item:CreateFromItemID(self.id)

        if not item:IsItemEmpty() then
            item:ContinueOnItemLoad(function()
                self.icon = item:GetItemIcon()
            end)
        end
    end
end

function Item:IsCompleted()
    if not self.ignore_bags and ns.PlayerHasItem(self.id) then return true end

    return Node.IsCompleted(self)
end

function Item:Render(tooltip, focusable)
    Node.Render(self, tooltip, focusable)
    GameTooltip_AddBlankLineToTooltip(tooltip)
    tooltip:SetItemByID(self.id)
end

function Item.getters:label() return ('{item:%d}'):format(self.id) end
local NPC = Class('NPC', Node)

function NPC:Initialize(attrs)
    Node.Initialize(self, attrs)
    if not self.id then error('id required for NPC nodes') end
end

function NPC.getters:label() return ('{npc:%d}'):format(self.id) end
local PetBattle = Class('PetBattle', NPC, {
    icon = 'paw_y',
    scale = 1.2,
    group = ns.groups.PETBATTLE
})
local ProfessionMaster = Class('ProfessionMaster', NPC, {
    scale = 0.9,
    group = ns.groups.PROFESSION_TREASURES
})

function ProfessionMaster:IsEnabled()
    if not ns.PlayerHasProfession(self.skillID) then return false end

    return NPC.IsEnabled(self)
end

local ProfessionTreasure = Class('ProfessionTreasure', Item, {
    scale = 0.9,
    group = ns.groups.PROFESSION_TREASURES
})

function ProfessionTreasure:IsEnabled()
    if not ns.PlayerHasProfession(self.skillID) then return false end

    return Item.IsEnabled(self)
end

local PM = {}
local PT = {}

for _, profession in pairs(ns.professions) do
    if profession.variantID ~= nil then
        local name = profession.name
        local icon = profession.icon
        local skillID = profession.skillID
        PM[name] = Class(name .. 'Master', ProfessionMaster, {
            icon = icon,
            skillID = skillID,
            level = 1,
            getters = {
                requires = function(self)
                    local profession = ns.getProfessionBySkillID(self.skillID)
                    local variantID = profession.variantID[ns.expansion]
                    local level = self.level

                    return ns.requirement.Profession(skillID, variantID, level)
                end
            }
        })
        PT[name] = Class(name .. 'Treasure', ProfessionTreasure, {
            icon = icon,
            skillID = skillID,
            level = 1,
            getters = {
                requires = function(self)
                    local profession = ns.getProfessionBySkillID(self.skillID)
                    local variantID = profession.variantID[ns.expansion]
                    local level = self.level

                    return ns.requirement.Profession(skillID, variantID, level)
                end
            }
        })
    end
end

local Quest = Class('Quest', Node,
    {note = AVAILABLE_QUEST, group = ns.groups.QUEST})

function Quest:Initialize(attrs)
    Node.Initialize(self, attrs)
    C_QuestLog.GetTitleForQuestID(self.quest[1])
end

function Quest.getters:icon() return self.daily and 'quest_ab' or 'quest_ay' end

function Quest.getters:label()
    return C_QuestLog.GetTitleForQuestID(self.quest[1]) or UNKNOWN
end

local Rare = Class('Rare', NPC, {scale = 1.2, group = ns.groups.RARE})

function Rare.getters:icon()

    if self:IsCollected() then
        return 'skull_w'
    elseif not self:IsCollected(ns.reward.Reputation) then
        return 'skull_p'
    else
        return 'skull_b'
    end
end

function Rare.getters:label()
    local label = NPC.getters.label(self)

    if ns:GetOpt('show_npc_id') then
        label = label .. ' (' .. ns.color.White(self.id) .. ')'
    end

    return label
end

function Rare:IsEnabled()
    if ns:GetOpt('hide_done_rares') and self:IsCollected() then return false end

    return NPC.IsEnabled(self)
end

local RareElite = Class('RareElite', Rare, {
    rlabel = '(' .. ns.color.Gray(L['elite']) .. ')',
    rlabelSuffix = '(' .. ns.color.Gray(L['elite']) .. ')',
    scale = 1.8
})

function RareElite.getters:icon()

    if self:IsCollected() then
        return 'star_skull_w'
    elseif not self:IsCollected(ns.reward.Reputation) then
        return 'star_skull_p'
    else
        return 'star_skull_b'
    end
end

local Boss = Class('Boss', Rare, {
    rlabel = '(' .. ns.color.Gray(L['boss']) .. ')',
    rlabelSuffix = '(' .. ns.color.Gray(L['boss']) .. ')',
    scale = 2.5
})

function Boss.getters:icon()

    if self:IsCollected() then
        return 'star_skull_w'
    elseif not self:IsCollected(ns.reward.Reputation) then
        return 'star_skull_p'
    else
        return 'star_skull_g'
    end
end

local SkyridingRace = Class('SkyridingRace', Collectible,
    {icon = 1100022, group = ns.groups.SKYRIDING_RACE})
local SKYRIDING_RACE_TYPES = {
    [1] = {type = 'normal', label = L['sr_normal']},
    [2] = {type = 'advanced', label = L['sr_advanced']},
    [3] = {type = 'reverse', label = L['sr_reverse']},
    [4] = {type = 'challenge', label = L['sr_challenge']},
    [5] = {type = 'reverseChallenge', label = L['sr_reverse_challenge']},
    [6] = {type = 'stormRace', label = L['sr_storm_race']}
}

function SkyridingRace.CanAddRace(raceType)

    if raceType == 'stormRace' then
        local unlocked = select(4, GetAchievementInfo(19027))

        return unlocked and true or false
    end

    return true
end

function SkyridingRace.getters:sublabel()
    local hasRaceType = false
    local note = L['sr_best_time']
    local txt = L['sr_your_best_time']

    for _, race in ipairs(SKYRIDING_RACE_TYPES) do
        if self[race.type] then
            local currencyID = self[race.type][1]
            local label = race.label
            local time = currencyID and
                             C_CurrencyInfo.GetCurrencyInfo(currencyID).quantity or
                             0
            txt = txt .. '\n' .. format(note, label, time / 1000)
            hasRaceType = true
        end
    end

    return hasRaceType and txt or nil
end

function SkyridingRace.getters:note()
    local hasRaceType = false
    local Silver = ns.color.Silver
    local Gold = ns.color.Gold
    local note = L['sr_target_time']
    local txt = L['sr_your_target_time']

    for _, race in ipairs(SKYRIDING_RACE_TYPES) do
        if self[race.type] then
            local label = race.label
            local hasSilverTime = false
            local sTime = self[race.type][2]

            if sTime ~= nil and sTime ~= 0 then
                sTime = Silver(sTime)
                hasSilverTime = true
            end

            local hasGoldTime = false
            local gTime = self[race.type][3]

            if gTime ~= nil and gTime ~= 0 then
                gTime = Gold(gTime)
                hasGoldTime = true
            end

            if hasSilverTime and hasGoldTime then
                if self.CanAddRace(race.type) then
                    txt = txt .. '\n' .. format(note, label, sTime, gTime)
                    hasRaceType = true
                end
            end
        end
    end

    txt = txt .. '\n\n' .. L['sr_bronze']

    return hasRaceType and txt or nil
end

local Treasure = Class('Treasure', Node, {
    icon = 'chest_gy',
    scale = 1.3,
    group = ns.groups.TREASURE
})

function Treasure.getters:label()

    for reward in self:IterateRewards() do
        if IsInstance(reward, ns.reward.Achievement) then
            return GetAchievementCriteriaInfoByID(reward.id,
                reward.criteria[1].id) or UNKNOWN
        end
    end

    return UNKNOWN
end

function Treasure:IsEnabled()

    if ns:GetOpt('hide_done_treasures') and self:IsCollected() then
        return false
    end

    return Node.IsEnabled(self)
end

local Vendor = Class('Vendor', Collectible,
    {icon = 'bag', scale = 1.35, group = ns.groups.VENDOR})
local EVENT_TIME_LEFT = L['time_remaining'] or 'Time Remaining:'
local EVENT_STARTS_IN = L['starts_in'] or 'Starts In:'
local EVENT_NEXT = L['next_time'] or 'Next:'
local Interval = Class('Interval', nil, {
    format_12hrs = L['time_format_12hrs'],
    format_24hrs = L['time_format_24hrs']
})

local function TimezoneSuffix()
    if GetCVarBool('timeMgrUseLocalTime') then return L['local_time'] end

    return L['server_time']
end

local function AbbrForms(globalName, fallback)
    local abbr = _G[globalName]
    if type(abbr) ~= 'string' or abbr == '' then return {fallback} end
    local singular, plural = abbr:match('|4([^:]+):([^;]*);')

    if singular then
        local forms = {singular}
        if plural ~= '' and plural ~= singular then forms[2] = plural end

        return forms
    end

    local cleaned = abbr:gsub('%%.', ''):gsub('^%s+', ''):gsub('%s+$', '')

    return {cleaned}
end

local DAY_FORMS = AbbrForms('DAYS_ABBR', 'Day')
local HOUR_FORMS = AbbrForms('HOURS_ABBR', 'Hr')
local MIN_FORMS = AbbrForms('MINUTES_ABBR', 'Min')
local SEC_FORMS = AbbrForms('SECONDS_ABBR', 'Sec')

local function FormatCountdown(secs)

    if secs < 60 then
        if secs <= 0 then return '0' .. SEC_FORMS[1] end

        return SecondsToTime(secs, false, true)
    end

    return SecondsToTime(secs, true, true)
end

ns.FormatCountdown = FormatCountdown

local function MachineTimezoneOffset()
    local localDate = date('*t')
    local offset = localDate.hour * 3600 + localDate.min * 60 + localDate.sec -
                       (time() % 86400)
    if offset > 43200 then offset = offset - 86400 end
    if offset < -43200 then offset = offset + 86400 end

    return offset
end

local function ServerClockEpoch(serverEpoch)
    return serverEpoch + C_DateAndTime.GetServerTimeLocal() - GetServerTime() -
               MachineTimezoneOffset()
end

ns.ServerClockEpoch = ServerClockEpoch

local function DisplayEpoch(serverEpoch)
    if GetCVarBool('timeMgrUseLocalTime') then return serverEpoch end

    return ServerClockEpoch(serverEpoch)
end

ns.addon:RegisterEvent('CVAR_UPDATE', function(_, varname)

    if varname == 'TIMEMGRUSELOCALTIME' or varname == 'TIMEMGRUSEMILITARYTIME' then
        ns.addon:Refresh()
    end
end)

function Interval:Initialize(attrs)
    if attrs then for k, v in pairs(attrs) do self[k] = v end end
    local region_initial = {
        [1] = self.initial.us,
        [2] = self.initial.kr,
        [3] = self.initial.eu,
        [4] = self.initial.tw,
        [5] = self.initial.cn
    }

    if self.id then
        self.SpawnTime = self.id * self.offset +
                             (region_initial[GetCurrentRegion()] or
                                 self.initial.us)
    end
end

function Interval:Next()
    if not (self.id and self.initial and self.interval) then return false end
    local CurrentTime = GetServerTime()
    local SpawnTime = self.SpawnTime
    local NextSpawn = SpawnTime +
                          math.ceil((CurrentTime - SpawnTime) / self.interval) *
                          self.interval
    local TimeLeft = NextSpawn - CurrentTime

    return NextSpawn, TimeLeft
end

function Interval:Threshold(field, cycle)

    if field == 'yellow' then
        return math.min(1800, (cycle or self.interval) * 0.3)
    end

    return math.min(600, (cycle or self.interval) * 0.1)
end

function Interval:IsSoon()
    local _, TimeLeft = self:Next()
    local threshold = self:Threshold('yellow', self.interval)

    return TimeLeft and threshold and TimeLeft < threshold
end

function Interval:IsYellow() return false end

function Interval:IsGreen()
    local _, TimeLeft = self:Next()
    local threshold = self:Threshold('green', self.interval)
    if TimeLeft and threshold and TimeLeft < threshold then return true end

    return TimeLeft and self.interval and TimeLeft > self.interval - 180 and
               TimeLeft <= self.interval
end

function Interval:NextBoundaryChange()
    local NextSpawn = self:Next()
    if not NextSpawn then return nil end
    local now = GetServerTime()
    local threshold = self:Threshold('yellow', self.interval)
    local enterYellow = NextSpawn - threshold
    if enterYellow > now then return enterYellow end
    local enterGreen = NextSpawn - self:Threshold('green', self.interval)
    if enterGreen > now then return enterGreen end
    local holdEnd = NextSpawn - self.interval + 180
    if holdEnd > now then return holdEnd end

    return NextSpawn
end

function Interval:GetText()
    local TimeFormat = GetCVarBool('timeMgrUseMilitaryTime') and
                           self.format_24hrs or self.format_12hrs
    local NextSpawn, TimeLeft = self:Next()
    local SpawnsIn = FormatCountdown(TimeLeft)
    local color = ns.color.Orange

    if TimeLeft < self:Threshold('yellow', self.interval) then
        color = ns.color.Yellow
    end

    if TimeLeft < self:Threshold('green', self.interval) then
        color = ns.color.Green
    end

    SpawnsIn = color(SpawnsIn)
    local clockText = date(TimeFormat, DisplayEpoch(NextSpawn)) .. ' ' ..
                          TimezoneSuffix()
    local timeLine = EVENT_NEXT .. ' ' .. ns.color.Orange(clockText)
    local text

    if self.text then
        local _, placeholders = self.text:gsub('%%s', '')

        if placeholders > 1 then
            text = format(self.text, EVENT_NEXT .. ' ' .. SpawnsIn, timeLine)
        else
            text = format(self.text, EVENT_NEXT .. ' ' .. SpawnsIn) .. '\n' ..
                       timeLine
        end
    else
        text = format('%s %s\n%s', EVENT_NEXT, SpawnsIn, timeLine)
    end

    ns.PrepareLinks(text)

    return text
end

ns.Intervals = ns.Intervals or {}
local scheduled = {}
local hasScheduler = C_EventScheduler ~= nil
local hasAreaPOI = C_AreaPoiInfo ~= nil

local function RefreshEvents()
    wipe(scheduled)
    if not (hasScheduler and C_EventScheduler.HasData and
        C_EventScheduler.HasData() and C_EventScheduler.GetScheduledEvents) then
        return
    end

    local now = GetServerTime()

    for _, ev in ipairs(C_EventScheduler.GetScheduledEvents() or {}) do
        if ev.areaPoiID and ev.endTime and ev.endTime > now then
            local cur = scheduled[ev.areaPoiID]

            if not cur or ev.endTime < cur.endTime then
                scheduled[ev.areaPoiID] = {
                    startTime = ev.startTime,
                    endTime = ev.endTime,
                    duration = ev.duration or
                        (ev.startTime and ev.endTime - ev.startTime)
                }
            end

            if ev.startTime and ev.startTime > now then
                local s = scheduled[ev.areaPoiID]
                local windowStart = s.startTime or ev.startTime

                if ev.startTime > windowStart then
                    if not s.nextStart or ev.startTime < s.nextStart then
                        s.nextStart = ev.startTime
                    end
                end
            end
        end
    end
end

if hasScheduler then
    local frame = CreateFrame('Frame')
    frame:RegisterEvent('PLAYER_ENTERING_WORLD')
    frame:RegisterEvent('EVENT_SCHEDULER_UPDATE')
    frame:RegisterEvent('AREA_POIS_UPDATED')
    frame:SetScript('OnEvent', function(_, event)

        if event == 'PLAYER_ENTERING_WORLD' and C_EventScheduler.RequestEvents then
            C_EventScheduler.RequestEvents()
        end

        RefreshEvents()
    end)
end

local function StripEscapes(text)
    text = text:gsub('|c%x%x%x%x%x%x%x%x', '')
    text = text:gsub('|cn[%w_]+:', '')
    text = text:gsub('|r', '')
    text = text:gsub('|n', ' ')
    text = text:gsub('|4([^:]+):[^;]*;', '%1')

    return text
end

local function EscapePattern(s)
    return s:gsub('[%^%$%(%)%%%.%[%]%*%+%-%?]', '%%%0')
end

local function NumBeforeUnit(text, forms)

    for _, form in ipairs(forms) do
        local num = text:match('(%d+)%s*' .. EscapePattern(form))
        if num then return tonumber(num) end
    end

    return nil
end

local function ParseTimeLeft(text)
    if type(text) ~= 'string' then return nil end
    text = StripEscapes(text)
    local d = NumBeforeUnit(text, DAY_FORMS)
    local h = NumBeforeUnit(text, HOUR_FORMS)
    local m = NumBeforeUnit(text, MIN_FORMS)
    local s = NumBeforeUnit(text, SEC_FORMS)
    if not (d or h or m or s) then return nil end

    return (d or 0) * 86400 + (h or 0) * 3600 + (m or 0) * 60 + (s or 0)
end

local function WidgetSecondsLeft(areaPoiID)
    if not (hasScheduler and C_EventScheduler.GetEventUiMapID and hasAreaPOI and
        C_AreaPoiInfo.GetAreaPOIInfo and C_UIWidgetManager and
        C_UIWidgetManager.GetAllWidgetsBySetID and
        C_UIWidgetManager.GetTextWithStateWidgetVisualizationInfo) then
        return nil
    end

    local mapID = C_EventScheduler.GetEventUiMapID(areaPoiID)
    if not mapID then return nil end
    local info = C_AreaPoiInfo.GetAreaPOIInfo(mapID, areaPoiID)
    if not (info and info.tooltipWidgetSet) then return nil end
    local widgets =
        C_UIWidgetManager.GetAllWidgetsBySetID(info.tooltipWidgetSet) or {}

    for _, w in ipairs(widgets) do
        local vis = C_UIWidgetManager.GetTextWithStateWidgetVisualizationInfo(
            w.widgetID)
        local secs = vis and vis.text and ParseTimeLeft(vis.text)
        if secs then return secs end
    end

    return nil
end

local function EventSecondsLeft(areaPoiID)
    if hasAreaPOI and C_AreaPoiInfo.IsAreaPOITimed and
        C_AreaPoiInfo.IsAreaPOITimed(areaPoiID) and
        C_AreaPoiInfo.GetAreaPOISecondsLeft then
        local left = C_AreaPoiInfo.GetAreaPOISecondsLeft(areaPoiID)
        if left then return left end
    end

    local left = WidgetSecondsLeft(areaPoiID)
    if left then return left end
    local sched = scheduled[areaPoiID]

    if sched and sched.endTime then
        local left = sched.endTime - GetServerTime()
        if left > 0 then return left end
    end

    return nil
end

local function LiveEvent_GetDuration(areaPoiID)
    local sched = scheduled[areaPoiID]

    return sched and sched.duration
end

local LiveEvent = Class('LiveEvent', Interval, {})

function LiveEvent:Initialize(attrs)
    if attrs then for k, v in pairs(attrs) do self[k] = v end end
end

function LiveEvent:GetCycle()
    local sched = scheduled[self.areaPoiID]
    if not (sched and sched.startTime) then return nil end
    local period = ((sched.nextStart or sched.endTime) or 0) - sched.startTime

    return period > 0 and period or nil
end

function LiveEvent:GetDuration() return LiveEvent_GetDuration(self.areaPoiID) end

function LiveEvent:Next()
    if not self.areaPoiID then return false end
    local now = GetServerTime()
    local sched = scheduled[self.areaPoiID]

    if sched and sched.startTime and sched.startTime > now then
        return sched.startTime, sched.startTime - now
    end

    local left = EventSecondsLeft(self.areaPoiID)
    if not left then return false end

    return now + left, left
end

function LiveEvent:IsSoon()
    local now = GetServerTime()
    local sched = scheduled[self.areaPoiID]

    if sched and sched.startTime and sched.startTime > now then
        local period = self:GetCycle() or sched.duration or 0

        return period > 0 and sched.startTime - now <
                   self:Threshold('green', period)
    end

    local left = EventSecondsLeft(self.areaPoiID)
    local duration = LiveEvent_GetDuration(self.areaPoiID) or 0
    if not left or duration <= 0 then return false end
    if left < self:Threshold('green', duration) then return true end
    local windowDur = sched and sched.startTime and sched.endTime and
                          (sched.endTime - sched.startTime) or 0

    return windowDur > 0 and left > windowDur - 300 and left <= windowDur
end

function LiveEvent:IsYellow()
    local now = GetServerTime()
    local sched = scheduled[self.areaPoiID]

    if sched and sched.startTime and sched.startTime > now then
        local period = self:GetCycle() or sched.duration or 0
        local nextIn = sched.startTime - now

        return period > 0 and nextIn < self:Threshold('yellow', period) and
                   nextIn >= self:Threshold('green', period)
    end

    local left = EventSecondsLeft(self.areaPoiID)
    local duration = LiveEvent_GetDuration(self.areaPoiID) or 0

    return
        left and duration > 0 and left < self:Threshold('yellow', duration) and
            left >= self:Threshold('green', duration)
end

function LiveEvent:NextBoundaryChange()
    local now = GetServerTime()
    local sched = scheduled[self.areaPoiID]

    if sched and sched.startTime and sched.startTime > now then
        local period = self:GetCycle() or sched.duration or 0

        if period > 0 then
            local nextIn = sched.startTime - now
            local yellow = self:Threshold('yellow', period)
            if nextIn > yellow then return sched.startTime - yellow end
            local green = self:Threshold('green', period)
            if nextIn > green then return sched.startTime - green end

            return sched.startTime
        end
    end

    local left = EventSecondsLeft(self.areaPoiID)
    local duration = LiveEvent_GetDuration(self.areaPoiID) or 0

    if left and duration > 0 then
        local endTime = now + left
        local windowDur = sched and sched.startTime and sched.endTime and
                              (sched.endTime - sched.startTime) or 0

        if windowDur > 0 and left > windowDur - 300 and left <= windowDur then
            return endTime - (windowDur - 300)
        end

        local yellow = self:Threshold('yellow', duration)
        if left > yellow then return endTime - yellow end
        local green = self:Threshold('green', duration)
        if left > green then return endTime - green end

        return endTime
    end

    return nil
end

function LiveEvent:GetText()
    local TimeFormat = GetCVarBool('timeMgrUseMilitaryTime') and
                           self.format_24hrs or self.format_12hrs
    local NextSpawn, TimeLeft = self:Next()
    local text

    if NextSpawn then
        local sched = scheduled[self.areaPoiID]
        local notStarted = sched and sched.startTime and sched.startTime >
                               GetServerTime()
        local duration = LiveEvent_GetDuration(self.areaPoiID) or 0
        local yellow = self:Threshold('yellow', duration)
        local red = self:Threshold('green', duration)
        local period = self:GetCycle() or duration
        local nextTime

        if notStarted then
            nextTime = NextSpawn
        else
            nextTime = sched and sched.nextStart
        end

        local nextIn = nextTime and (nextTime - GetServerTime()) or 0
        local nextClock = nextTime and DisplayEpoch(nextTime)
        local nextColor = ns.color.Orange

        if period > 0 then
            if nextIn < self:Threshold('yellow', period) then
                nextColor = ns.color.Yellow
            end

            if nextIn < self:Threshold('green', period) then
                nextColor = ns.color.Green
            end
        end

        if notStarted then
            local clockText = date(TimeFormat, nextClock) .. ' ' ..
                                  TimezoneSuffix()
            text = format('%s %s\n%s %s', EVENT_STARTS_IN,
                nextColor(FormatCountdown(nextIn)), EVENT_NEXT,
                ns.color.Orange(clockText))
        else
            local SpawnsIn = FormatCountdown(TimeLeft)
            local color = ns.color.Orange
            if TimeLeft < yellow then color = ns.color.Yellow end
            if TimeLeft < red then color = ns.color.Red end
            SpawnsIn = color(SpawnsIn)

            if nextTime then
                local clockText = date(TimeFormat, nextClock) .. ' ' ..
                                      TimezoneSuffix()
                text = format('%s %s\n%s %s', EVENT_TIME_LEFT, SpawnsIn,
                    EVENT_NEXT, ns.color.Orange(clockText))
            else
                text = format('%s %s', EVENT_TIME_LEFT, SpawnsIn)
            end
        end
    else
        return nil
    end

    if self.text then text = format(self.text, text) end
    ns.PrepareLinks(text)

    return text
end

ns.Intervals.LiveEvent = LiveEvent
ns.node = {
    Collectible = Collectible,
    SkyridingRace = SkyridingRace,
    Intro = Intro,
    Item = Item,
    Node = Node,
    NPC = NPC,
    PetBattle = PetBattle,
    ProfessionMasters = PM,
    ProfessionTreasures = PT,
    Quest = Quest,
    Rare = Rare,
    RareElite = RareElite,
    Boss = Boss,
    Treasure = Treasure,
    Vendor = Vendor
}
ns.Interval = Interval
