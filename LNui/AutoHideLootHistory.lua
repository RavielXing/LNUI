-- 自动关闭战利品投掷窗口，作者：听到风潮 @ NGA,https://nga.178.com/read.php?tid=46549484

U1PLUG["AutoHideLootHistory"] = function()

local frame = CreateFrame("Frame")
local delay = 20
local timer = 0
local running = false
local paused = false


local function OnEnter()
    paused = true
end

local function OnLeave()
    paused = false
end

local function HookMouse()
    if GroupLootHistoryFrame and not GroupLootHistoryFrame._autoHideHooked then
        GroupLootHistoryFrame:HookScript("OnEnter", OnEnter)
        GroupLootHistoryFrame:HookScript("OnLeave", OnLeave)
        GroupLootHistoryFrame._autoHideHooked = true
    end
end

local function OnUpdate(self, elapsed)
    if not paused then
        timer = timer + elapsed
        if timer >= delay then
            if GroupLootHistoryFrame and GroupLootHistoryFrame:IsShown() then
                GroupLootHistoryFrame:Hide()
            end
            running = false
            timer = 0
            frame:SetScript("OnUpdate", nil)
        end
    end
end

local function StartTimer()
    timer = 0
    running = true
    paused = false
    frame:SetScript("OnUpdate", OnUpdate)
end

local function HookShow()
    if GroupLootHistoryFrame and not GroupLootHistoryFrame._autoHideShowHooked then
        GroupLootHistoryFrame:HookScript("OnShow", function()
            HookMouse()
            StartTimer()
        end)
        GroupLootHistoryFrame._autoHideShowHooked = true
    end
end

local function HookFix()
    if GroupLootHistoryFrame and not GroupLootHistoryFrame._lootHistoryFixHooked then
        GroupLootHistoryFrame._lootHistoryFixHooked = true

        GroupLootHistoryFrame:HookScript("OnHide", function(self)
            if self:GetScript("OnUpdate") then
                self:SetScript("OnUpdate", nil)
            end
        end)

        GroupLootHistoryFrame:HookScript("OnShow", function(self)
            if not self:GetSelectedEncounterID() then
                self:SetScript("OnUpdate", nil)
            end
        end)
    end
end

frame:RegisterEvent("PLAYER_ENTERING_WORLD")
local initScheduled = false
frame:SetScript("OnEvent", function()
    if initScheduled then return end
    initScheduled = true
    C_Timer.After(1, function()
        HookShow()
        HookFix()
    end)
end)

end
