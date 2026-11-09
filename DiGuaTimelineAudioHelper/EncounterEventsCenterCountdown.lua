local addonName, addonTable = ...

addonTable.TimelineEventKeys = addonTable.TimelineEventKeys or {}        
addonTable.CenterCountdownEvents = addonTable.CenterCountdownEvents or {}  
addonTable.CenterEventInfoCache = addonTable.CenterEventInfoCache or {}  

local THRESHOLD, INTERVAL, ROW_HEIGHT, ROW_GAP, MAX_ROWS = 5, 0.1, 26, 6, 5 
local BASE_ICON_SIZE = 22                                                    
local BASE_FONT_SIZE = 19                                                    
local MAX_SIZE_STEP = 9                                                      

local ENCOUNTER_SOURCE = Enum.EncounterTimelineEventSource and Enum.EncounterTimelineEventSource.Encounter or 0
local HIDDEN = Enum.EncounterTimelineTrackType and Enum.EncounterTimelineTrackType.Hidden
local INDETERMINATE = Enum.EncounterTimelineTrack and Enum.EncounterTimelineTrack.Indeterminate

local cache = addonTable.CenterEventInfoCache

local function GetSizeStep()
    local db = DiGuaTimelineAudioHelper
    local step = tonumber(db and db.centerCountdownSize)
    if not step or step < 0 then return 0 end
    return math.min(MAX_SIZE_STEP, step)
end

local function CurrentIconSize()
    return BASE_ICON_SIZE + GetSizeStep() * 2
end
local function CurrentFontSize()
    return BASE_FONT_SIZE + GetSizeStep() * 2
end

local function Enabled()
    return DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.centerCountdownEnabled == true
end

local function Safe(fn, ...)
    local ok, result = pcall(fn, ...)
    return ok and result or nil
end

local function Remaining(id)
    local r = Safe(C_EncounterTimeline.GetEventTimeRemaining, id)
    return type(r) == "number" and r or nil
end

local function EventInfo(id)
    return cache[id] or Safe(C_EncounterTimeline.GetEventInfo, id)
end

function addonTable.CustomEncounterBar(iconID, duration, name, unitKey, color)
    if color then name = "|cff" .. color .. (name or "未命名提示") .. "|r" end
    local id = C_EncounterTimeline.AddScriptEvent({
        spellID = 0, 
        iconFileID = iconID or 132117, 
        duration = duration or 10,
        overrideName = name or "未命名提示", 
        icons = 0x1, 
        severity = 2, 
        maxQueueDuration = 0, 
        paused = false,
    })
    if id then
        addonTable.CenterCountdownEvents[id] = true
        if unitKey then
            addonTable.TimelineEventKeys[unitKey] = addonTable.TimelineEventKeys[unitKey] or {}
            table.insert(addonTable.TimelineEventKeys[unitKey], id)
        end
    end
    return id
end

function addonTable.CancelCustomEncounterBar(unitKey)
    local list = addonTable.TimelineEventKeys[unitKey]
    if not list then return end
    for i = #list, 1, -1 do
        local id = list[i]
        C_EncounterTimeline.CancelScriptEvent(id)
        addonTable.CenterCountdownEvents[id] = nil
        cache[id] = nil
    end
    addonTable.TimelineEventKeys[unitKey] = nil
end

local function IsBossEvent(info)
    if not info then return false end
    if issecretvalue and issecretvalue(info.source) then return true end 
    return info.source == ENCOUNTER_SOURCE
end

local function IsHidden(id)
    local track = Safe(C_EncounterTimeline.GetEventTrack, id)
    if not track then return false end
    if issecretvalue and issecretvalue(track) then return false end 
    if INDETERMINATE and track == INDETERMINATE then return true end
    local trackType = Safe(C_EncounterTimeline.GetTrackType, track)
    return HIDDEN and trackType and trackType == HIDDEN
end

local function IsActive(id)
    local state = Safe(C_EncounterTimeline.GetEventState, id)
    if not state or (issecretvalue and issecretvalue(state)) then return true end
    return state ~= Enum.EncounterTimelineEventState.Finished and state ~= Enum.EncounterTimelineEventState.Canceled
end

local Base = CreateFrame("Frame", "DiGuaCenterCountdownBase", UIParent)
Base:SetSize(240, 80)
Base:SetPoint("CENTER", UIParent, "CENTER", 0, 60)
Base:SetFrameStrata("HIGH")
Base:SetClampedToScreen(true)

Base.bg = Base:CreateTexture(nil, "BACKGROUND")
Base.bg:SetPoint("BOTTOM", Base, "CENTER", 0, 0)
Base.bg:SetPoint("TOP",    Base, "CENTER", 0, 58)
Base.bg:SetPoint("LEFT",   Base, "CENTER", -120, 0)
Base.bg:SetPoint("RIGHT",  Base, "CENTER", 120, 0)
Base.bg:SetColorTexture(1, 0.82, 0, 0.25)
Base.bg:Hide()

Base.txt = Base:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
Base.txt:SetPoint("CENTER", Base, "CENTER", 0, 29)
Base.txt:SetText("剩余5秒\n倒计时")
Base.txt:SetTextColor(1, 1, 1, 0.9)
Base.txt:Hide()

Base:SetHitRectInsets(0, 0, -18, 40)

function addonTable.SetCenterCountdownDragEnabled(enabled)
    local show = enabled and Enabled()
    Base.bg:SetShown(show)
    Base.txt:SetShown(show)
    Base:SetMovable(show)
    Base:EnableMouse(show)
end

Base:SetScript("OnMouseDown", function(self, button)
    if button == "LeftButton" and self:IsMovable() then
        self:StartMoving()
        self.moving = true
    end
end)

Base:SetScript("OnMouseUp", function(self)
    if not self.moving then return end
    self:StopMovingOrSizing()
    self.moving = false
    local x, y = addonTable.NormalizeFrameToUIParentCenter(self)
    DiGuaTimelineAudioHelper = DiGuaTimelineAudioHelper or {}
    DiGuaTimelineAudioHelper.centerCountdownX, DiGuaTimelineAudioHelper.centerCountdownY = x, y
    print(string.format("|cff00ff00[DiGua]|r 剩余5秒倒计时新位置已保存 (X: %d, Y: %d)", x, y))
end)

local rows = {} 

local function ApplyRowSize(row)
    local icon = CurrentIconSize()
    row.Icon:SetSize(icon, icon)
    row.Text:SetFont(STANDARD_TEXT_FONT, CurrentFontSize(), "OUTLINE")
    row.Text:ClearAllPoints()
    row.Text:SetPoint("CENTER", row, "CENTER", (icon + 4) / 2, 0)
    row.Icon:ClearAllPoints()
    row.Icon:SetPoint("RIGHT", row.Text, "LEFT", -4, 0)
end

local function CreateRow()
    local row = CreateFrame("Frame", nil, Base)
    row:SetSize(380, ROW_HEIGHT)

    row.Icon = row:CreateTexture(nil, "ARTWORK")
    row.Icon:SetTexCoord(0.08, 0.92, 0.08, 0.92) 

    row.Text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    row.Text:SetWordWrap(false)

    ApplyRowSize(row)
    return row
end

local function HideRows(from)
    for i = from, #rows do rows[i]:Hide() end
end

function addonTable.SetCenterCountdownSize(step)
    DiGuaTimelineAudioHelper = DiGuaTimelineAudioHelper or {}
    step = tonumber(step) or 0
    if step < 0 then step = 0 elseif step > MAX_SIZE_STEP then step = MAX_SIZE_STEP end
    DiGuaTimelineAudioHelper.centerCountdownSize = step
    for i = 1, #rows do
        if rows[i] then ApplyRowSize(rows[i]) end
    end
end

function addonTable.SetCenterCountdownEnabled(enabled)
    DiGuaTimelineAudioHelper = DiGuaTimelineAudioHelper or {}
    DiGuaTimelineAudioHelper.centerCountdownEnabled = (enabled == true)
    if not enabled then
        HideRows(1)
        wipe(addonTable.CenterCountdownEvents)
    end
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ENCOUNTER_TIMELINE_EVENT_ADDED")   
eventFrame:RegisterEvent("ENCOUNTER_TIMELINE_EVENT_REMOVED") 
eventFrame:RegisterEvent("PLAYER_LEAVING_WORLD")              
eventFrame:RegisterEvent("PLAYER_LOGIN")                      

eventFrame:SetScript("OnEvent", function(_, event, arg)
    if event == "ENCOUNTER_TIMELINE_EVENT_ADDED" then
        if arg and arg.id then cache[arg.id] = arg end
    elseif event == "ENCOUNTER_TIMELINE_EVENT_REMOVED" then
        cache[arg] = nil
    elseif event == "PLAYER_LEAVING_WORLD" then
        wipe(cache) 
    elseif event == "PLAYER_LOGIN" then
        local db = DiGuaTimelineAudioHelper
        if db and db.centerCountdownX and db.centerCountdownY then
            Base:ClearAllPoints()
            Base:SetPoint("CENTER", UIParent, "CENTER", db.centerCountdownX, db.centerCountdownY)
        end
        addonTable.SetCenterCountdownDragEnabled(DiGuaTimelineMainFrame and DiGuaTimelineMainFrame:IsShown())
    end
end)

local elapsed, active = 0, {}
local monitor = CreateFrame("Frame")

monitor:SetScript("OnUpdate", function(_, delta)
    elapsed = elapsed + delta
    if elapsed < INTERVAL then return end 
    elapsed = 0

    if not Enabled() then
        HideRows(1)
        return
    end

    wipe(active)
    local custom = addonTable.CenterCountdownEvents

    for id in pairs(custom) do
        local remaining = Remaining(id)
        if remaining and remaining > 0 and remaining <= THRESHOLD then
            local info = EventInfo(id)
            if info then active[#active + 1] = { id = id, time = remaining, info = info } end
        elseif not remaining or remaining <= 0 then
            custom[id] = nil
            cache[id] = nil
        end
    end

    local list = Safe(C_EncounterTimeline.GetSortedEventList, 20)
    if list then
        for _, id in ipairs(list) do
            if not custom[id] then
                local remaining = Remaining(id)
                if remaining and remaining > 0 and remaining <= THRESHOLD then
                    local info = EventInfo(id)
                    if info and IsBossEvent(info) and not IsHidden(id) and IsActive(id) then
                        active[#active + 1] = { id = id, time = remaining, info = info }
                    end
                end
            end
        end
    end

    table.sort(active, function(a, b)
        if a.time == b.time then
            return a.id < b.id
        end
        return a.time < b.time
    end)

    local count = math.min(#active, MAX_ROWS)
    for i = 1, count do
        local item = active[i]
        local row = rows[i] or CreateRow()
        rows[i] = row

        row.eventID, row.eventInfo = item.id, item.info

        local iconTexture = item.info.iconFileID or item.info.icon or 132117
        row.Icon:SetTexture(iconTexture)

        row.Text:SetText(string.format("%s  |cffffcc00%i|r", item.info.spellName or "", math.ceil(item.time)))

        row:ClearAllPoints()
        row:SetPoint("BOTTOM", Base, "CENTER", 0, (i - 1) * (ROW_HEIGHT + ROW_GAP))
        row:Show()
    end

    HideRows(count + 1)
end)