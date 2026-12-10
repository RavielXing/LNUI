local JOBS = {
    [3101] = { unit = "boss2", min = 20, max = 29 },
    [2609] = { units = {
        { unit = "boss1", min = 66, phaseCount = true, count = 5 },
        { unit = "boss1", min = 33, phaseCount = true, count = 5 },
    } },
    [2623] = { units = {
        { unit = "boss1", min = 40, max = 46 },
    } },
    [2124] = { units = {
        { unit = "boss1", min = 40, max = 46 },
        { unit = "boss2", min = 40, max = 46 },
    } },
    [3201] = { units = {
        { unit = "boss1", min = 70, max = 76 },
    } },
}
local addonName, addonTable = ...

local function Safe(fn, ...)
    local ok, r = pcall(fn, ...)

    return ok and r or nil
end

local function Enabled()
    return DiGuaTimelineAudioHelper and DiGuaTimelineAudioHelper.bossHealthCenterEnabled == true
end

local function EncounterID()
    local id = addonTable.GetEncounterID and Safe(addonTable.GetEncounterID)

    return type(id) == "number" and id or 0
end

local function WatchersOf(job)
    if job.units then return job.units end
    if job[1] then return job end

    return { job }
end

local onesCurve

local function OnesDigitCurve()
    if onesCurve then return onesCurve end
    local c = Safe(C_CurveUtil and C_CurveUtil.CreateCurve)

    if c and c.AddPoint then
        c:AddPoint(0.0, 0)

        for k = 1, 99 do
            c:AddPoint(k / 100 - 0.000001, k % 10)
        end

        c:AddPoint(1.0, 0)

        if Enum and Enum.LuaCurveType and c.SetType then
            c:SetType(Enum.LuaCurveType.Step)
        end

        onesCurve = c
    end

    return onesCurve
end

local phaseCurves = {}

local function PhaseCountdownCurve(base, count)
    base = tonumber(base)
    if not base then return nil end
    count = tonumber(count)
    if not count or count < 2 then count = 10 end
    count = math.min(count, 10)
    local key = "base" .. base .. "_n" .. count
    if phaseCurves[key] then return phaseCurves[key] end
    local c = Safe(C_CurveUtil and C_CurveUtil.CreateCurve)

    if c and c.AddPoint then
        c:AddPoint(0.0, 0)

        for v = 1, count - 1 do
            c:AddPoint((base + v) / 100 - 0.000001, v)
        end

        c:AddPoint(1.0, 0)

        if Enum and Enum.LuaCurveType and c.SetType then
            c:SetType(Enum.LuaCurveType.Step)
        end

        phaseCurves[key] = c
    end

    return phaseCurves[key]
end

local visCurves = {}

local function VisibilityCurve(job)
    local list = {}

    if job.phaseCount and job.min then
        list[#list + 1] = { lo = job.min, hi = job.min + (tonumber(job.count) or 10) }
    elseif job.ranges then
        for _, r in ipairs(job.ranges) do
            local lo, hi = r[1], r[2]
            if lo and hi and lo < hi then list[#list + 1] = { lo = lo, hi = hi } end
        end
    else
        local lo = job.min or 0
        local hi = job.max or job.below
        if lo and hi and lo < hi then list[#list + 1] = { lo = lo, hi = hi } end
    end

    if #list == 0 then return nil end
    table.sort(list, function(a, b) return a.lo < b.lo end)
    local merged = {}

    for _, r in ipairs(list) do
        local last = merged[#merged]

        if last and r.lo <= last.hi then
            if r.hi > last.hi then last.hi = r.hi end
        else
            merged[#merged + 1] = { lo = r.lo, hi = r.hi }
        end
    end

    local parts = {}
    for _, r in ipairs(merged) do parts[#parts + 1] = r.lo .. "_" .. r.hi end
    local key = table.concat(parts, ";")

    if not visCurves[key] and C_CurveUtil and C_CurveUtil.CreateCurve then
        local c = C_CurveUtil.CreateCurve()

        if merged[1].lo == 0 then
            c:AddPoint(0.0, 1)
        else
            c:AddPoint(0.0, 0)
            c:AddPoint(merged[1].lo / 100, 1)
        end

        for i, r in ipairs(merged) do
            c:AddPoint(r.hi / 100, 0)
            local next = merged[i + 1]
            if next then c:AddPoint(next.lo / 100, 1) end
        end

        if Enum and Enum.LuaCurveType and c.SetType then c:SetType(Enum.LuaCurveType.Step) end
        visCurves[key] = c
    end

    return visCurves[key]
end

local HostFrame = CreateFrame("Frame", nil, UIParent)
HostFrame:SetSize(105, 65)
HostFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 160)
HostFrame:SetClampedToScreen(true)
HostFrame:EnableMouse(false)
HostFrame:SetMovable(false)
HostFrame.bg = HostFrame:CreateTexture(nil, "BACKGROUND")
HostFrame.bg:SetAllPoints()
HostFrame.bg:SetColorTexture(0.95, 0.45, 0.45, 0.25)
HostFrame.bg:Hide()
HostFrame.text = HostFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
HostFrame.text:SetPoint("CENTER")
HostFrame.text:SetText("首领\n转阶段\n血量%")
HostFrame.text:SetTextColor(1, 1, 1, 0.95)
HostFrame.text:SetJustifyH("CENTER")
HostFrame.text:SetSpacing(2)
HostFrame.text:Hide()
local Labels = {}

for _ = 1, 4 do
    local l = HostFrame:CreateFontString(nil, "OVERLAY")
    l:SetPoint("CENTER")
    l:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 40, "OUTLINE")
    l:SetTextColor(1, 1, 1, 1)
    l:SetShadowOffset(2, -2)
    l:SetShadowColor(0, 0, 0, 0.85)
    l:SetJustifyH("CENTER")
    l:Hide()
    Labels[#Labels + 1] = l
end

local Captions = {}

for i = 1, #Labels do
    local c = HostFrame:CreateFontString(nil, "OVERLAY")
    c:SetPoint("BOTTOM", Labels[i], "TOP", 0, 3)
    c:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 40, "OUTLINE")
    c:SetText("转阶段")
    c:SetTextColor(1, 0.82, 0, 1)
    c:SetShadowOffset(1, -1)
    c:SetShadowColor(0, 0, 0, 0.85)
    c:SetJustifyH("CENTER")
    c:Hide()
    Captions[i] = c
end

local function HideLabels()

    for i = 1, #Labels do
        Labels[i]:Hide()
        if Captions[i] then Captions[i]:Hide() end
    end
end

HostFrame:SetScript("OnMouseDown", function(self, button)

    if button == "LeftButton" and self:IsMovable() then
        self:StartMoving()
        self.moving = true
    end
end)

HostFrame:SetScript("OnMouseUp", function(self)
    if not self.moving then return end
    self:StopMovingOrSizing()
    self.moving = false
    local x, y = addonTable.NormalizeFrameToUIParentCenter(self)
    DiGuaTimelineAudioHelper = DiGuaTimelineAudioHelper or {}
    DiGuaTimelineAudioHelper.bossHealthPctX, DiGuaTimelineAudioHelper.bossHealthPctY = x, y
    print(string.format("|cff00ff00[DiGua]|r 首领转阶段血量百分比新位置已保存 (X: %d, Y: %d)", x, y))
end)

function addonTable.RefreshBossHealthPctAnchor(isConsoleShown)
    if not DiGuaTimelineAudioHelper then return end
    local edit = isConsoleShown and DiGuaTimelineAudioHelper.bossHealthCenterEnabled == true
    HostFrame.bg:SetShown(edit)
    HostFrame.text:SetShown(edit)
    HostFrame:EnableMouse(edit)
    HostFrame:SetMovable(edit)
    if edit then HideLabels() end
end

local active = false
local curJobId = nil
local curWatchers = {}
local suppressUntil = 0
local elapsed = 0
local PollTick

local function DetachPolling()
    HostFrame:SetScript("OnUpdate", nil)
    HideLabels()
end

local function AttachPolling()
    if not active or not Enabled() then return end
    HostFrame:SetScript("OnUpdate", PollTick)
end

local function StartJob(encounterID)
    local job = JOBS[encounterID]
    curJobId = job and encounterID or nil
    curWatchers = job and WatchersOf(job) or {}
    active = curJobId ~= nil and #curWatchers > 0
    suppressUntil = 0
    AttachPolling()
end

local mon = CreateFrame("Frame")
mon:RegisterEvent("ENCOUNTER_START")
mon:RegisterEvent("ENCOUNTER_END")
mon:SetScript("OnEvent", function(_, event, encounterID)

    if event == "ENCOUNTER_START" then
        StartJob(encounterID)
    else
        active = false
        curJobId = nil
        curWatchers = {}
        suppressUntil = 0
        DetachPolling()
    end
end)

PollTick = function(_, d)
    elapsed = elapsed + d
    if elapsed < 0.1 then return end
    elapsed = 0

    if not active or not Enabled() then
        HideLabels()

        return
    end

    if HostFrame:IsMovable() then
        HideLabels()

        return
    end

    if GetTime() < suppressUntil then
        HideLabels()

        return
    end

    if curJobId == 2623 and (addonTable.Boss2623EngageCount or 0) >= 3 then
        HideLabels()

        return
    end

    local watchers = curWatchers

    for i, w in ipairs(watchers) do
        local l = Labels[i]
        local cap = Captions[i]
        if not l then break end

        if not UnitExists(w.unit) then
            l:Hide()
            if cap then cap:Hide() end
        else
            local vc = VisibilityCurve(w)
            local a = vc and Safe(UnitHealthPercent, w.unit, true, vc)
            local digitCurve = (w.phaseCount and w.min and PhaseCountdownCurve(w.min, w.count)) or OnesDigitCurve()
            local d = digitCurve and Safe(UnitHealthPercent, w.unit, true, digitCurve)

            if not vc or a == nil or not digitCurve or d == nil then
                l:Hide()
                if cap then cap:Hide() end
            else
                l:SetFormattedText("%d%%", d)
                l:SetAlpha(a)
                l:Show()

                if cap then
                    cap:SetAlpha(a)
                    cap:Show()
                end
            end
        end
    end

    for i = #watchers + 1, #Labels do
        Labels[i]:Hide()
        if Captions[i] then Captions[i]:Hide() end
    end
end

function addonTable.SuppressBossHealthDisplay(seconds)
    suppressUntil = GetTime() + (seconds or 5)
    HideLabels()
end

function addonTable.SetBossHealthEnabled(enabled)
    DiGuaTimelineAudioHelper = DiGuaTimelineAudioHelper or {}
    DiGuaTimelineAudioHelper.bossHealthCenterEnabled = (enabled == true)

    if enabled then
        AttachPolling()
    else
        DetachPolling()
    end

    local shown = DiGuaTimelineMainFrame and DiGuaTimelineMainFrame:IsShown() or false
    addonTable.RefreshBossHealthPctAnchor(shown)
end

local evt = CreateFrame("Frame")
evt:RegisterEvent("PLAYER_LOGIN")
evt:SetScript("OnEvent", function()
    local db = DiGuaTimelineAudioHelper

    if db and type(db.bossHealthPctX) == "number" and type(db.bossHealthPctY) == "number" then
        HostFrame:ClearAllPoints()
        HostFrame:SetPoint("CENTER", UIParent, "CENTER", db.bossHealthPctX, db.bossHealthPctY)
    end

    addonTable.RefreshBossHealthPctAnchor(DiGuaTimelineMainFrame and DiGuaTimelineMainFrame:IsShown() or false)

    if not active and Enabled() then
        local id = addonTable.GetEncounterID and Safe(addonTable.GetEncounterID) or 0
        if JOBS[id] then StartJob(id) end
    end
end)