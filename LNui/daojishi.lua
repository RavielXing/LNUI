U1PLUG["daojishi"] = function()
local PVE_DURATION = 40
local WARN_SECONDS = 5
local WARN_SOUND = 567458
local POLL_INTERVAL = 0.15

if type(LNuiDaojishiDB) ~= "table" then
    LNuiDaojishiDB = {}
end

local db = LNuiDaojishiDB

if db.sound == nil then
    db.sound = true
end

local function IsSecret(v)
    return issecretvalue and issecretvalue(v)
end

local function RGBToHex(r, g, b)
    r = math.max(0, math.min(1, r))
    g = math.max(0, math.min(1, g))
    b = math.max(0, math.min(1, b))

    return string.format("%02x%02x%02x",
        math.floor(r * 255 + 0.5),
        math.floor(g * 255 + 0.5),
        math.floor(b * 255 + 0.5))
end

local function GetColor(fraction)

    if fraction > 0.5 then
        local t = (1 - fraction) * 2

        return 1 - t, 1, 0.1
    elseif fraction > 0.2 then
        local t = (0.5 - fraction) / 0.3

        return 1, 1 - t * 0.75, 0.1
    end

    local t = fraction / 0.2

    return 1, 0.25 * t, 0.1
end

local function FormatTime(secs)

    if secs < 0 then
        secs = 0
    end

    if secs < 9.95 then
        return string.format("00:%04.1f", secs)
    end

    local total = math.floor(secs)

    return string.format("%02d:%02d", math.floor(total / 60), total % 60)
end

local function BuildBar(dialog)

    if dialog.lnTimerHolder then
        local holder = dialog.lnTimerHolder
        holder:ClearAllPoints()
        holder:SetWidth(math.max(dialog:GetWidth() - 16, 160))
        holder:SetPoint("TOP", dialog, "BOTTOM", 0, 5)

        return
    end

    local holder = CreateFrame("Frame", nil, dialog, "BackdropTemplate")
    holder:SetSize(math.max(dialog:GetWidth() - 16, 160), 22)
    holder:SetFrameLevel(dialog:GetFrameLevel() + 20)
    holder:SetBackdrop({
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 },
    })
    holder:SetBackdropColor(0, 0, 0, 0)
    holder:SetBackdropBorderColor(1, 1, 1, 1)
    holder:EnableMouse(false)
    local bar = CreateFrame("StatusBar", nil, holder)
    bar:SetPoint("TOPLEFT", holder, "TOPLEFT", 6, -6)
    bar:SetPoint("BOTTOMRIGHT", holder, "BOTTOMRIGHT", -6, 6)
    bar:SetStatusBarTexture("Interface\\AddOns\\LNui\\Media\\123.tga")
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(1)
    bar:SetFrameLevel(holder:GetFrameLevel() + 1)
    local text = bar:CreateFontString(nil, "OVERLAY")
    local font = GameFontNormalSmall:GetFont()
    text:SetFont(font, 13, "OUTLINE")
    text:SetPoint("CENTER", bar, "CENTER", 0, 0)
    text:SetJustifyH("CENTER")
    text:SetText("")
    dialog.lnTimerHolder = holder
    dialog.lnTimerBar = bar
    dialog.lnTimerText = text
    holder:ClearAllPoints()
    holder:SetWidth(math.max(dialog:GetWidth() - 16, 160))
    holder:SetPoint("TOP", dialog, "BOTTOM", 0, 5)
end

local Timers = {
    pve = { kind = "pve" },
    pvp = { kind = "pvp" },
}
local updateFrame = CreateFrame("Frame")

local function StopTimer(t)

    if not t.active then
        return
    end

    t.active = false
    t.lastKey = nil
    t.lastExpiration = nil
    t.poll = 0

    if t.dialog and t.dialog.lnTimerHolder then
        t.dialog.lnTimerHolder:Hide()
    end

    t.dialog = nil

    if t.kind == "pve" then
        db.pvePop = nil
    end
end

local function DrawTimer(t, left)
    local dialog = t.dialog

    if not dialog or not dialog.lnTimerBar then
        return
    end

    if left < 0 then
        left = 0
    end

    local maxv = t.max

    if not maxv or maxv <= 0 then
        maxv = PVE_DURATION
    end

    local bar = dialog.lnTimerBar
    bar:SetMinMaxValues(0, maxv)
    bar:SetValue(math.min(left, maxv))
    local fraction = left / maxv

    if fraction > 1 then
        fraction = 1
    end

    local r, g, b = GetColor(fraction)
    bar:SetStatusBarColor(r, g, b, 1)

    if db.sound and not t.warned and left <= WARN_SECONDS then
        t.warned = true
        PlaySoundFile(WARN_SOUND, "Master")
    end

    local hex = RGBToHex(r, g, b)
    local text = FormatTime(left)
    local key = hex .. text

    if key ~= t.lastKey then
        t.lastKey = key
        dialog.lnTimerText:SetText("剩余 |cff" .. hex .. text .. "|r")
    end
end

local function StartTimer(t, dialog, maxSeconds, remaining)

    if not dialog or remaining <= 0 then
        return
    end

    BuildBar(dialog)
    t.active = true
    t.dialog = dialog
    t.max = maxSeconds
    t.deadline = GetTime() + remaining
    t.warned = remaining <= WARN_SECONDS
    t.lastKey = nil
    t.lastExpiration = nil
    t.poll = 0
    dialog.lnTimerHolder:Show()
    DrawTimer(t, remaining)

    if not updateFrame:GetScript("OnUpdate") then
        updateFrame:SetScript("OnUpdate", updateFrame.onUpdate)
    end
end

local function GetPortStatus(index)
    local ok, status = pcall(GetBattlefieldStatus, index)

    if not ok or IsSecret(status) then
        return nil
    end

    return status
end

local function GetPortExpiration(index)
    local ok, value = pcall(GetBattlefieldPortExpiration, index)

    if not ok or IsSecret(value) or type(value) ~= "number" then
        return nil
    end

    if value <= 0 then
        return nil
    end

    return value
end

local function SyncPVP(t)
    local index = t.index

    if not index then
        return false
    end

    if GetPortStatus(index) ~= "confirm" then
        return false
    end

    local expiration = GetPortExpiration(index)

    if expiration and expiration ~= t.lastExpiration then
        t.lastExpiration = expiration
        t.deadline = GetTime() + expiration + 0.5
    end

    return true
end

local function OnUpdate(_, elapsed)
    local alive = false

    for _, t in pairs(Timers) do
        if t.active then
            if t.kind == "pvp" then
                t.poll = (t.poll or 0) + elapsed

                if t.poll >= POLL_INTERVAL then
                    t.poll = 0

                    if not SyncPVP(t) then
                        StopTimer(t)
                    end
                end
            end

            if t.active then
                local left = t.deadline - GetTime()

                if left <= 0 then
                    DrawTimer(t, 0)
                    StopTimer(t)
                else
                    alive = true
                    DrawTimer(t, left)
                end
            end
        end
    end

    if not alive then
        updateFrame:SetScript("OnUpdate", nil)
    end
end

updateFrame.onUpdate = OnUpdate

local function GetMaxBattlefieldSlots()
    local ok, value = pcall(GetMaxBattlefieldID)

    if ok and type(value) == "number" and value > 0 then
        return value
    end

    return 6
end

local function FindConfirmIndex()

    for i = 1, GetMaxBattlefieldSlots() do
        if GetPortStatus(i) == "confirm" then
            return i
        end
    end

    return nil
end

local function StartPVP(index)

    if not PVPReadyDialog then
        return
    end

    local t = Timers.pvp

    if t.active and t.index == index and t.dialog == PVPReadyDialog then
        return
    end

    local expiration = GetPortExpiration(index) or PVE_DURATION
    t.index = index
    t.lastExpiration = nil
    StartTimer(t, PVPReadyDialog, expiration, expiration + 0.5)
end

local function StartPVE()

    if not LFGDungeonReadyDialog then
        return
    end

    local now = time()
    local elapsed = 0

    if db.pvePop and db.pvePop <= now then
        elapsed = now - db.pvePop

        if elapsed >= PVE_DURATION then
            elapsed = 0
        end
    end

    db.pvePop = now - elapsed
    StartTimer(Timers.pve, LFGDungeonReadyDialog, PVE_DURATION, PVE_DURATION - elapsed)
end

local function HasPVEProposal()

    if not GetLFGProposal then
        return false
    end

    local ok, exists, _, _, _, _, _, hasResponded = pcall(GetLFGProposal)

    if not ok or IsSecret(exists) or IsSecret(hasResponded) then
        return false
    end

    return exists and not hasResponded
end

local function Reconcile()

    if not HasPVEProposal() then
        if Timers.pve.active then
            StopTimer(Timers.pve)
        end

        db.pvePop = nil
    elseif not Timers.pve.active and db.pvePop then
        local passed = time() - db.pvePop

        if passed >= 0 and passed < PVE_DURATION then
            StartTimer(Timers.pve, LFGDungeonReadyDialog, PVE_DURATION, PVE_DURATION - passed)
        end
    end

    local index = FindConfirmIndex()

    if index then
        StartPVP(index)
    elseif Timers.pvp.active then
        StopTimer(Timers.pvp)
    end
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("LFG_PROPOSAL_SHOW")
eventFrame:RegisterEvent("LFG_PROPOSAL_SUCCEEDED")
eventFrame:RegisterEvent("LFG_PROPOSAL_FAILED")
eventFrame:RegisterEvent("LFG_PROPOSAL_DONE")
eventFrame:RegisterEvent("UPDATE_BATTLEFIELD_STATUS")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:SetScript("OnEvent", function(_, event)

    if event == "LFG_PROPOSAL_SHOW" then
        if not HasPVEProposal() then
            db.pvePop = nil
        end

        StartPVE()
    elseif event == "LFG_PROPOSAL_SUCCEEDED"
        or event == "LFG_PROPOSAL_FAILED"
        or event == "LFG_PROPOSAL_DONE" then
        StopTimer(Timers.pve)
    elseif event == "UPDATE_BATTLEFIELD_STATUS" then
        local index = FindConfirmIndex()

        if index then
            StartPVP(index)
        else
            StopTimer(Timers.pvp)
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        Reconcile()
    end
end)

if LFGDungeonReadyDialog then
    LFGDungeonReadyDialog:HookScript("OnHide", function()

        if Timers.pve.dialog == LFGDungeonReadyDialog then
            StopTimer(Timers.pve)
        end
    end)
end

if PVPReadyDialog then
    PVPReadyDialog:HookScript("OnHide", function()

        if Timers.pvp.dialog == PVPReadyDialog then
            StopTimer(Timers.pvp)
        end
    end)
end

if PVPReadyDialog_Display then
    hooksecurefunc("PVPReadyDialog_Display", function()
        local index = FindConfirmIndex()

        if index then
            StartPVP(index)
        end
    end)
end

C_Timer.After(1, Reconcile)
SLASH_LNQD1 = "/lnqd"

SlashCmdList["LNQD"] = function(msg)
    msg = (msg or ""):lower():gsub("%s", "")

    if msg == "sound" then
        db.sound = not db.sound
        print("|cff19CCF9[老农整合包]|r 排队到期提示音：" .. (db.sound and "开启" or "关闭"))
    else
        print("|cff19CCF9[老农整合包]|r 排队到期计时：" .. (db.sound and "提示音开启" or "提示音关闭") .. "，命令 /lnqd sound 切换提示音。")
    end
end
end