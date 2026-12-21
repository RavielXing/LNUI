local IsAddOnLoaded = IsAddOnLoaded or C_AddOns.IsAddOnLoaded
local LoadAddOn = LoadAddOn or C_AddOns.LoadAddOn
local addonName = ...
ChallengesGuildBestMixin = {};

function ChallengesGuildBestMixin:SetUp(leaderInfo)
    self.leaderInfo = leaderInfo;
    local str = CHALLENGE_MODE_GUILD_BEST_LINE;

    if (leaderInfo.isYou) then
    end

    local classColorStr = RAID_CLASS_COLORS[leaderInfo.classFileName].colorStr;
    self.CharacterName:SetText(str:format(classColorStr, leaderInfo.name));
    self.Level:SetText(leaderInfo.keystoneLevel);
end

function ChallengesGuildBestMixin:OnEnter()
    local leaderInfo = self.leaderInfo;
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT");
    local name = C_ChallengeMode.GetMapUIInfo(leaderInfo.mapChallengeModeID);
    GameTooltip:SetText(name, 1, 1, 1);
    GameTooltip:AddLine(CHALLENGE_MODE_POWER_LEVEL:format(leaderInfo.keystoneLevel));

    for i = 1, #leaderInfo.members do
        local classColorStr = RAID_CLASS_COLORS[leaderInfo.members[i].classFileName].colorStr;
        GameTooltip:AddLine(CHALLENGE_MODE_GUILD_BEST_LINE:format(classColorStr,leaderInfo.members[i].name));
    end

    GameTooltip:Show();
end

ChallengesFrameGuildBestMixin = {};

function ChallengesFrameGuildBestMixin:SetUp(leaders)

    for i = 1, #leaders do
        local frame = self.GuildBests[i];

        if (not frame) then
            frame = CreateFrame("Frame", nil, self, "ChallengesGuildBestTemplate");
            frame:SetPoint("TOP", self.GuildBests[i-1], "BOTTOM");
        end

        frame:SetUp(leaders[i]);
        frame:Show();
    end

    for i = #leaders + 1, #self.GuildBests do
        self.GuildBests[i]:Hide();
    end
end

CoreDependCall("Blizzard_ChallengesUI", function()
    if U1DBG and U1DBG.hideAbyGuildBest then return end
    if U1GetCfgValue and not U1GetCfgValue(addonName, 'MythicScore') then return end
    local MPDisplay = _G["MyMythicPlusDisplay"]

    if not MPDisplay then
        MPDisplay = CreateFrame("Frame", "MyMythicPlusDisplay", UIParent, "BackdropTemplate")
        MPDisplay:SetSize(270, 300)
        MPDisplay:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true, tileSize = 16, edgeSize = 8,
            insets = { left = 2, right = 2, top = 2, bottom = 2 }
        })
        MPDisplay:SetBackdropColor(0, 0, 0, 0.55)
        MPDisplay:SetBackdropBorderColor(0.35, 0.35, 0.35, 0.5)
        MPDisplay:Hide()
        MPDisplay:SetMovable(true)
        MPDisplay:EnableMouse(true)
        MPDisplay:RegisterForDrag("LeftButton")
        MPDisplay:SetScript("OnDragStart", MPDisplay.StartMoving)
        MPDisplay:SetScript("OnDragStop", MPDisplay.StopMovingOrSizing)

        local function CreateSectionTitle(parent, text)
            local container = CreateFrame("Frame", nil, parent)
            container:SetSize(246, 16)
            local label = container:CreateFontString(nil, "OVERLAY")
            label:SetFont(GameFontNormal:GetFont(), 14, "OUTLINE")
            label:SetText(text)
            label:SetTextColor(1, 0.82, 0, 0.95)
            label:SetPoint("CENTER", 0, 0)
            local leftLine = container:CreateTexture(nil, "ARTWORK")
            leftLine:SetHeight(1)
            leftLine:SetPoint("LEFT", 0, 0)
            leftLine:SetPoint("RIGHT", label, "LEFT", -8, 0)
            leftLine:SetColorTexture(1, 0.82, 0, 0.22)
            local rightLine = container:CreateTexture(nil, "ARTWORK")
            rightLine:SetHeight(1)
            rightLine:SetPoint("RIGHT", 0, 0)
            rightLine:SetPoint("LEFT", label, "RIGHT", 8, 0)
            rightLine:SetColorTexture(1, 0.82, 0, 0.22)

            return container
        end

        local title1 = CreateSectionTitle(MPDisplay, "本周低保记录")
        title1:SetPoint("TOP", MPDisplay, "TOP", 0, -72)
        MPDisplay.upperDisplay = MPDisplay:CreateFontString(nil, "OVERLAY")
        MPDisplay.upperDisplay:SetFont(GameFontNormal:GetFont(), 15, "OUTLINE")
        MPDisplay.upperDisplay:SetWidth(246)
        MPDisplay.upperDisplay:SetPoint("TOPLEFT", MPDisplay, "TOPLEFT", 12, -98)
        MPDisplay.upperDisplay:SetJustifyH("LEFT")
        MPDisplay.upperDisplay:SetSpacing(2)
        local title2 = CreateSectionTitle(MPDisplay, "本周大秘境详情")
        title2:SetPoint("TOP", MPDisplay.upperDisplay, "BOTTOM", 0, -14)
        MPDisplay.lowerDisplay = MPDisplay:CreateFontString(nil, "OVERLAY")
        MPDisplay.lowerDisplay:SetFont(GameFontNormal:GetFont(), 15, "OUTLINE")
        MPDisplay.lowerDisplay:SetWidth(246)
        MPDisplay.lowerDisplay:SetPoint("TOPLEFT", title2, "BOTTOMLEFT", 0, -10)
        MPDisplay.lowerDisplay:SetJustifyH("LEFT")
        MPDisplay.lowerDisplay:SetSpacing(2)
    end

    --lnui 集合石与史诗钥石地下城按最近操作的窗口切换层级，低保侧栏始终跟随钥石窗口
    local STRATA_RANK = {
        BACKGROUND = 0, LOW = 1, MEDIUM = 2, HIGH = 3, DIALOG = 4,
        FULLSCREEN = 5, FULLSCREEN_DIALOG = 6, TOOLTIP = 7,
    }
    local PANEL_MIN_LEVEL = 20
    local activeWindow
    local meetingStonePanel
    local hookedMeetingStonePanel
    local originalStrata = {}

    local function SetWindowStrata(frame, strata)
        if not frame then return end
        if not originalStrata[frame] then
            originalStrata[frame] = frame:GetFrameStrata()
        end
        if frame:GetFrameStrata() ~= strata then
            frame:SetFrameStrata(strata)
        end
    end

    local function RestoreWindowStrata(frame)
        if frame and originalStrata[frame] and frame:GetFrameStrata() ~= originalStrata[frame] then
            frame:SetFrameStrata(originalStrata[frame])
        end
    end

    local function GetMeetingStonePanel()
        if meetingStonePanel then return meetingStonePanel end
        if not LibStub then return end

        local AceAddon = LibStub("AceAddon-3.0", true)
        local addon = AceAddon and AceAddon:GetAddon("MeetingStone", true)
        meetingStonePanel = addon and addon.MainPanel or nil

        return meetingStonePanel
    end

    local function SyncPanelStrata()
        local host = _G.PVEFrame or ChallengesFrame
        if not host or not MPDisplay then return end

        local strata = host:GetFrameStrata()
        local level = host:GetFrameLevel()

        if ChallengesFrame and ChallengesFrame ~= host and ChallengesFrame.GetFrameStrata then
            local cStrata, cLevel = ChallengesFrame:GetFrameStrata(), ChallengesFrame:GetFrameLevel()

            if (STRATA_RANK[cStrata] or 0) > (STRATA_RANK[strata] or 0) then
                strata, level = cStrata, cLevel
            elseif cStrata == strata then
                level = math.max(level, cLevel)
            end
        end

        local meetingStone = GetMeetingStonePanel()
        local bothShown = meetingStone and meetingStone:IsShown() and ChallengesFrame:IsShown()
        if bothShown then
            if activeWindow ~= "challenges" then
                activeWindow = "meetingstone"
            end

            if activeWindow == "challenges" then
                strata = "HIGH"
                SetWindowStrata(meetingStone, "MEDIUM")
            else
                strata = "MEDIUM"
                SetWindowStrata(meetingStone, "HIGH")
            end

            SetWindowStrata(_G.PVEFrame, strata)
            SetWindowStrata(ChallengesFrame, strata)
            SetWindowStrata(_G.LNuiMPFoldButton, strata)
            SetWindowStrata(_G.LNuiMPStatsButton, strata)

            level = math.max(_G.PVEFrame and _G.PVEFrame:GetFrameLevel() or 0,
                ChallengesFrame:GetFrameLevel())
        else
            RestoreWindowStrata(meetingStone)
            RestoreWindowStrata(_G.PVEFrame)
            RestoreWindowStrata(ChallengesFrame)
            RestoreWindowStrata(_G.LNuiMPFoldButton)
            RestoreWindowStrata(_G.LNuiMPStatsButton)

            if (STRATA_RANK[strata] or 0) < STRATA_RANK.HIGH then
                strata = "HIGH"
                level = math.max(level, PANEL_MIN_LEVEL)
            end
        end

        if MPDisplay:GetFrameStrata() ~= strata then
            MPDisplay:SetFrameStrata(strata)
        end

        if MPDisplay:GetFrameLevel() ~= level then
            MPDisplay:SetFrameLevel(level)
        end

        local button = _G.LNuiMPStatsButton
        if button and button:GetParent() == MPDisplay and button:GetFrameLevel() ~= level + 5 then
            button:SetFrameLevel(level + 5)
        end
    end

    local function ActivateWindow(window)
        activeWindow = window
        SyncPanelStrata()
    end

    local function HookMeetingStonePanel()
        local panel = GetMeetingStonePanel()
        if not panel or hookedMeetingStonePanel == panel then return end

        hookedMeetingStonePanel = panel
        panel:HookScript("OnShow", function()
            ActivateWindow("meetingstone")
        end)
        panel:HookScript("OnHide", function()
            if activeWindow == "meetingstone" then
                activeWindow = nil
            end
            SyncPanelStrata()
        end)

        if panel:IsShown() then
            activeWindow = "meetingstone"
        end
        SyncPanelStrata()
    end

    local function IsWithinWindow(frame, window)
        while frame do
            if frame == window then return true end
            if not frame.GetParent then break end
            frame = frame:GetParent()
        end

        return false
    end

    local function OnGlobalMouseDown()
        local meetingStone = GetMeetingStonePanel()
        if not meetingStone or not meetingStone:IsShown() then return end

        local focus
        if GetMouseFoci then
            local foci = GetMouseFoci()
            focus = foci and foci[1]
        elseif GetMouseFocus then
            focus = GetMouseFocus()
        end
        if not focus then return end

        if IsWithinWindow(focus, meetingStone) then
            ActivateWindow("meetingstone")
        elseif ChallengesFrame:IsShown() and (IsWithinWindow(focus, _G.PVEFrame)
            or IsWithinWindow(focus, ChallengesFrame) or IsWithinWindow(focus, MPDisplay)
            or IsWithinWindow(focus, _G.LNuiMPFoldButton)
            or IsWithinWindow(focus, _G.LNuiMPStatsButton)) then
            ActivateWindow("challenges")
        end
    end

    HookMeetingStonePanel()
    C_Timer.After(0, HookMeetingStonePanel)

    local SHORT_NAMES = {
        [588] = "毒牙", [399] = "红玉", [250] = "神庙", [249] = "诸王",
        [584] = "夺目", [585] = "虚空", [586] = "洞穴", [587] = "密谋",
    }

    local function GetMapIcon(mapID)
        local _, _, icon3, icon4 = C_ChallengeMode.GetMapUIInfo(mapID)

        return icon4 or icon3 or 136116
    end

    local function GetPanelContent()
        local wRuns = C_MythicPlus.GetRunHistory(false, true) or {}
        table.sort(wRuns, function(a, b) return a.level > b.level end)
        local upper = {}

        if #wRuns == 0 then
            table.insert(upper, "|cffff0000本周暂无记录|r")
        else
            for i = 1, 8 do
                local run = wRuns[i]

                if run then
                    local name = C_ChallengeMode.GetMapUIInfo(run.mapChallengeModeID)
                    local hex = "ffffffff"
                    local mix = C_ChallengeMode.GetKeystoneLevelRarityColor(run.level)

                    if mix and mix.GenerateHexColor then
                        hex = mix:GenerateHexColor() or "ffffffff"
                        if #hex == 6 then hex = "ff" .. hex end
                    end

                    table.insert(upper, string.format("%s |cffffffff+%d|r |c%s%s|r",
                        CreateSimpleTextureMarkup(GetMapIcon(run.mapChallengeModeID), 14, 14),
                        run.level, hex, name or ("地图"..run.mapChallengeModeID)))
                end
            end
        end

        local mapTable = C_ChallengeMode.GetMapTable() or {}
        local aggregated = {}
        for _, id in ipairs(mapTable) do aggregated[id] = { runs = {} } end

        for _, run in ipairs(wRuns) do
            local agg = aggregated[run.mapChallengeModeID]

            if agg then
                table.insert(agg.runs, { level = run.level, timed = run.completed })
            end
        end

        local lower = {}

        for _, id in ipairs(mapTable) do
            local name = C_ChallengeMode.GetMapUIInfo(id)
            local data = aggregated[id]
            local runsStr

            if data and #data.runs > 0 then
                table.sort(data.runs, function(a, b) return a.level > b.level end)
                local parts = {}

                for _, r in ipairs(data.runs) do
                    table.insert(parts, (r.timed and "|cff00ff00" or "|cffff0000") .. r.level .. "|r")
                end

                runsStr = table.concat(parts, " ")
            else
                runsStr = "|cff888888-|r"
            end

            table.insert(lower, string.format("%s |cffffd100%s|r (%s)",
                CreateSimpleTextureMarkup(GetMapIcon(id), 14, 14), SHORT_NAMES[id] or name or ("#"..id), runsStr))
        end

        return table.concat(upper, "\n"), table.concat(lower, "\n")
    end

    local function UpdatePanelDisplay()
        local upperText, lowerText = GetPanelContent()
        MPDisplay.upperDisplay:SetText(upperText)
        MPDisplay.lowerDisplay:SetText(lowerText)

        local function TextHeight(fs, text)
            local h = fs:GetStringHeight()
            if h and h > 1 then return h end
            local n = 1
            for _ in text:gmatch("\n") do n = n + 1 end

            return n * 22
        end

        local h1 = TextHeight(MPDisplay.upperDisplay, upperText)
        local h2 = TextHeight(MPDisplay.lowerDisplay, lowerText)
        MPDisplay:SetHeight(math.max(150 + h1 + h2, 60))
    end

    local function updateGuildBest()
        local best = AbyChallengesFrameGuildBest
        if not best then return end

        if best:GetParent() ~= ChallengesFrame then
            best:SetParent(ChallengesFrame)
            best:SetPoint("TOPRIGHT", -5, -20)
        end

        local leaders = C_ChallengeMode.GetGuildLeaders()

        if leaders and #leaders > 0 then
            best:SetUp(leaders)
            best:Show()
        else
            best:Hide()
        end

        if not ChallengesFrame._abyPointSet then
            ChallengesFrame.WeeklyInfo.Child:SetPoint("TOPLEFT", -25, 0)
            ChallengesFrame._abyPointSet = true
        end
    end

    local foldBtn
    local IsPanelCollapsed
    local SetPanelCollapsed
    local UpdateFoldButton
    local updateTimer = nil

    local function ShowAndUpdatePanel()

        if U1GetCfgValue and not U1GetCfgValue("LNui", "MythicScore/MythicWeekPanel", true) then
            return
        end

        if IsPanelCollapsed() then
            MPDisplay:Hide()

            return
        end

        if not MPDisplay:IsShown() then
            MPDisplay:Show()
        end

        SyncPanelStrata()
        MPDisplay:ClearAllPoints()
        MPDisplay:SetPoint("TOPLEFT", ChallengesFrame, "TOPRIGHT", 3, 0)
        UpdatePanelDisplay()

        if updateTimer then
            updateTimer:Cancel()
            updateTimer = nil
        end

        updateTimer = C_Timer.NewTimer(0.5, function()
            updateTimer = nil

            if MPDisplay:IsShown() then
                SyncPanelStrata()
                UpdatePanelDisplay()
            end
        end)
    end

    if not ChallengesFrame._abyHooked then
        ChallengesFrame._abyHooked = true
        ChallengesFrame:HookScript("OnShow", function()
            activeWindow = "challenges"
            updateGuildBest()
            ShowAndUpdatePanel()
            UpdateFoldButton()
        end)

        ChallengesFrame:HookScript("OnHide", function()
            local best = AbyChallengesFrameGuildBest
            if best then best:Hide() end
            MPDisplay:Hide()
            UpdateFoldButton()

            local meetingStone = GetMeetingStonePanel()
            if meetingStone and meetingStone:IsShown() then
                ActivateWindow("meetingstone")
            end
        end)
    end

    CoreOnEvent("CHALLENGE_MODE_LEADERS_UPDATE", updateGuildBest)
    MPDisplay:RegisterEvent("CHALLENGE_MODE_COMPLETED")
    MPDisplay:RegisterEvent("GLOBAL_MOUSE_DOWN")
    MPDisplay:RegisterEvent("ADDON_LOADED")
    MPDisplay:SetScript("OnEvent", function(self, event, ...)

        if event == "CHALLENGE_MODE_COMPLETED" then
            C_Timer.After(1, function()

                if MPDisplay:IsShown() then
                    UpdatePanelDisplay()
                end
            end)
        elseif event == "GLOBAL_MOUSE_DOWN" then
            OnGlobalMouseDown()
        elseif event == "ADDON_LOADED" and ... == "MeetingStoneFoehn" then
            C_Timer.After(0, HookMeetingStonePanel)
        end
    end)

    if ChallengesFrame:IsVisible() then
        activeWindow = "challenges"
        updateGuildBest()
        ShowAndUpdatePanel()
    end

    IsPanelCollapsed = function()
        U1DB = U1DB or {}

        return U1DB.abyMPCollapsed == true
    end

    SetPanelCollapsed = function(collapsed)
        U1DB = U1DB or {}
        U1DB.abyMPCollapsed = collapsed or nil

        if collapsed then
            MPDisplay:Hide()
        elseif ChallengesFrame and ChallengesFrame:IsShown() then
            ShowAndUpdatePanel()
        end
    end

    local function FoldGlyph()
        return IsPanelCollapsed() and "+" or "="
    end

    UpdateFoldButton = function()
        if not foldBtn then return end
        foldBtn.icon:SetText(FoldGlyph())

        if ChallengesFrame and ChallengesFrame:IsShown() then
            foldBtn:Show()
        else
            foldBtn:Hide()
        end
    end

    local FOLD_BTN_OFFSET_X = -6
    local FOLD_BTN_OFFSET_Y = 2.5
    local FOLD_BTN_FALLBACK_X = -44
    local FOLD_BTN_FALLBACK_Y = -2.5

    local function CreateFoldButton()
        if foldBtn then return end
        if not _G.PVEFrame then return end
        local closeBtn = _G.PVEFrame.CloseButton or _G["PVEFrameCloseButton"]

        if not closeBtn and _G.PVEFrame.GetCloseButton then
            closeBtn = _G.PVEFrame:GetCloseButton()
        end

        foldBtn = CreateFrame("Button", "LNuiMPFoldButton", _G.PVEFrame)
        foldBtn:SetSize(28, 28)
        foldBtn:SetFrameStrata("FULLSCREEN_DIALOG")
        foldBtn:SetFrameLevel(100)
        local hl = foldBtn:CreateTexture(nil, "HIGHLIGHT")
        hl:SetColorTexture(1, 1, 1, 0.3)
        local icon = foldBtn:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        icon:SetPoint("CENTER")
        local fontFile, _, fontFlags = icon:GetFont()
        icon:SetFont(fontFile, 22, "OUTLINE")
        foldBtn.icon = icon

        if closeBtn then
            foldBtn:SetPoint("TOPRIGHT", closeBtn, "TOPLEFT", FOLD_BTN_OFFSET_X, FOLD_BTN_OFFSET_Y)
        else
            foldBtn:SetPoint("TOPRIGHT", _G.PVEFrame, "TOPRIGHT", FOLD_BTN_FALLBACK_X, FOLD_BTN_FALLBACK_Y)
        end

        foldBtn:SetScript("OnClick", function()
            SetPanelCollapsed(not IsPanelCollapsed())
            UpdateFoldButton()
        end)

        foldBtn:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(IsPanelCollapsed() and "展开本周大秘境面板" or "折叠本周大秘境面板")
            GameTooltip:Show()
        end)

        foldBtn:SetScript("OnLeave", function()
            GameTooltip_Hide()
        end)

        foldBtn:Hide()
    end

    CreateFoldButton()
    SyncPanelStrata()
    UpdateFoldButton()
    local scoreInfo = ChallengesFrame.WeeklyInfo.Child.DungeonScoreInfo

    if scoreInfo then
        SetOrHookScript(scoreInfo, "OnEnter", function()

            if GameTooltip:IsVisible() then
                local best = C_MythicPlus.GetSeasonBestMythicRatingFromThisExpansion()
                local curr = C_ChallengeMode.GetOverallDungeonScore()

                if best and curr and best > curr then
                    local color = C_ChallengeMode.GetDungeonScoreRarityColor(best)

                    if color then
                        best = color:WrapTextInColorCode(best)
                    end

                    GameTooltip_AddNormalLine(GameTooltip, "版本最高评分：" .. best)
                    GameTooltip:Show()
                end
            end
        end)
    end

    local drops  = { nil,  292, 295, 298, 302, 305, 305, 308, 308, 311, 311,}
    local levels = { nil,  305, 305, 308, 308, 311, 315, 315, 315, 318, 318,}

    local function getline(i, curr)
        if not levels[i] then return "" end
        local line = "% 2d层 |T130758:10:10:0:0:32:32:10:22:10:22|t %s |T130758:10:10:0:0:32:32:10:22:10:22|t %s"
        local drop = drops[i] and format("%d", drops[i]) or " ? "
        local level = levels[i] and format("%d", levels[i]) or " ? "
        if i == curr then line = "|cff00ff00"..line.."|r" end

        return format(line, i, drop, level)
    end

    local chest = ChallengesFrame.WeeklyInfo.Child.WeeklyChest

    if chest then
        chest:HookScript("OnEnter", function(self)

            if GameTooltip:IsVisible() then
                GameTooltip:AddLine(" ")
                local header = "|CFFFFD100层数     掉落    低保|r"
                GameTooltip:AddDoubleLine(header, header, 1, 1, 1, 1, 1, 1)
                local start = 2

                for i = start, start + 4 do
                    if levels[i] then
                        GameTooltip:AddDoubleLine(getline(i, self.level), getline(i+5, self.level), 1, 1, 1, 1, 1, 1)
                    else
                        break
                    end
                end

                GameTooltip:Show()
            end
        end)
    end
end)

local ShowWeeklyRewards = function()

    if not IsAddOnLoaded("Blizzard_WeeklyRewards") then
        LoadAddOn("Blizzard_WeeklyRewards");
    end

    CoreUIToggleFrame(WeeklyRewardsFrame)
end

CoreDependCall("Blizzard_WeeklyRewards", function()
    if U1GetCfgValue and not U1GetCfgValue(addonName, 'MythicScore') then return end

    local function showAllMythicHistory()
        local runHistory = C_MythicPlus.GetRunHistory(false, true);

        if #runHistory > 0 then
            local ccount = 0

            for _, v in ipairs(runHistory) do
                ccount = ccount + (v.completed and 1 or 0)
            end

            GameTooltip_AddHighlightLine(GameTooltip, string.format("本周共完成|CFFFFD100%d|r次, 其中限时|cff00ff00%d|r次", #runHistory, ccount), true);
            local half = #runHistory > 16 and math.ceil(#runHistory / 2) or #runHistory

            for i = 1, half do
                local runInfo = runHistory[i];
                local name = C_ChallengeMode.GetMapUIInfo(runInfo.mapChallengeModeID);

                if name then
                    name = name:gsub("^.-：", "")
                else
                    name = "未知"
                end

                local runInfo2 = runHistory[i + half];
                local name2, text2, color2

                if runInfo2 then
                    name2 = C_ChallengeMode.GetMapUIInfo(runInfo2.mapChallengeModeID)

                    if name2 then
                        name2 = name2:gsub("^.-：", "")
                    else
                        name2 = "未知"
                    end

                    text2 = name2 .. " - " .. runInfo2.level
                    color2 = runInfo2.completed and GREEN_FONT_COLOR or RED_FONT_COLOR
                else
                    text2 = ""
                    color2 = GREEN_FONT_COLOR
                end

                GameTooltip_AddColoredDoubleLine(GameTooltip,
                    runInfo.level .. " - " .. name,
                    text2,
                    runInfo.completed and GREEN_FONT_COLOR or RED_FONT_COLOR,
                    color2,
                    false)
            end

            GameTooltip_AddBlankLineToTooltip(GameTooltip);
        end
    end

    SetOrHookScript(WeeklyRewardsFrame, "OnShow", function()
        C_Timer.After(1, function()
            if WeeklyRewardsFrame.Overlay then WeeklyRewardsFrame.Overlay:Hide() end
            if WeeklyRewardsFrame.Blackout then WeeklyRewardsFrame.Blackout:Hide() end
        end)
    end)

    for i=1, 1 do
        local act = WeeklyRewardsFrame:GetActivityFrame(Enum.WeeklyRewardChestThresholdType.Activities, i)

        if act then
            act.OriginHandlePreviewMythicRewardTooltip = act.HandlePreviewMythicRewardTooltip
            act.HandlePreviewMythicRewardTooltip = function(self, itemLevel, upgradeItemLevel, nextLevel)
                self:OriginHandlePreviewMythicRewardTooltip(itemLevel, upgradeItemLevel, nextLevel)
                showAllMythicHistory()
            end

            act:HookScript("OnEnter", function(self)

                if not self.unlocked and not C_WeeklyRewards.CanClaimRewards() then
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT", -7, -11);
                    GameTooltip_SetTitle(GameTooltip, "尚未解锁");
                    self.UpdateTooltip = nil;
                    GameTooltip_AddBlankLineToTooltip(GameTooltip);
                    showAllMythicHistory()
                    GameTooltip_AddNormalLine(GameTooltip, "请继续努力，祝你开心")
                    GameTooltip:Show();
                end
            end)
        end
    end
end)

CoreDependCall("Blizzard_ChallengesUI", function()
    if U1GetCfgValue and not U1GetCfgValue(addonName, 'MythicScore') then return end
    local SHORT_NAMES = {
        [588] = "|CFFFFD100毒牙|r",
        [586] = "|CFFFFD100纳洛|r",
        [249] = "|CFFFFD100诸王|r",
        [587] = "|CFFFFD100密谋|r",
        [399] = "|CFFFFD100红玉|r",
        [250] = "|CFFFFD100神庙|r",
        [584] = "|CFFFFD100夺目|r",
        [585] = "|CFFFFD100虚痕|r",
    }
    local PORTAL_SPELLS = {
        [588] = 1286812,
        [586] = 1286807,
        [249] = 1286831,
        [587] = 1286809,
        [399] = 393256,
        [250] = 1286828,
        [584] = 1286801,
        [585] = 1286804,
    }
    local LEVEL_COLORS = {
        [0] = "ffffff",
        [1] = "1eff00",
        [2] = "0070dd",
        [3] = "a335ee",
        [4] = "00ccff",
        [5] = "fffc01",
        [6] = "e6cc80",
        [7] = "ff8000",
    }

    local function updateIconLevelText(self)

        if not U1GetCfgValue or not U1GetCfgValue(addonName, 'MythicScore') then
            if self._abyName then self._abyName:SetText("") end
            if self._abyAffix then self._abyAffix:SetText("") end

            return
        end

        local mapName = C_ChallengeMode.GetMapUIInfo(self.mapID)
        mapName = SHORT_NAMES[self.mapID] or (mapName and string.sub(mapName, 1, 6) or "")

        if self._abyName then
            self._abyName:SetText(mapName)
        end

        local inTimeInfo, overtimeInfo = C_MythicPlus.GetSeasonBestForMap(self.mapID);
	    local _, overallScore = C_MythicPlus.GetSeasonBestAffixScoreInfoForMap(self.mapID);

        if self.HighestLevel then
            self.HighestLevel:SetText("")
        end

        if self._abyAffix then
            self._abyAffix:SetText("")
        end

	    if overallScore and (inTimeInfo or overtimeInfo) then
		    local color = C_ChallengeMode.GetSpecificDungeonOverallScoreRarityColor(overallScore) or HIGHLIGHT_FONT_COLOR;
		    local overallText = color:WrapTextInColorCode(overallScore);

            if self.HighestLevel then
                self.HighestLevel:SetText(overallText);
            end

            local level = nil;
            local overTime = false;

            if (inTimeInfo and overtimeInfo) then
                local inTimeScoreIsBetter = inTimeInfo.dungeonScore > overtimeInfo.dungeonScore;
                level = inTimeScoreIsBetter and inTimeInfo.level or overtimeInfo.level;
                overTime = not inTimeScoreIsBetter;
            elseif (inTimeInfo or overtimeInfo) then
                level = inTimeInfo and inTimeInfo.level or overtimeInfo.level;
                overTime = inTimeInfo == nil;
		    end

            if level ~= nil and self._abyAffix then
                local color = overTime and "F00000" or LEVEL_COLORS[min(floor(level/1),7)]
                self._abyAffix:SetText(format("|cff%s%s|r", color, level))
            end
	    end
    end

    local function showPortalSecureButton()
        if not ChallengesFrame:IsVisible() then return end

        for i, icon in pairs(ChallengesFrame.DungeonIcons) do
            local btn = _G["AbyDungeonPortal"..i]

            if not btn then
                btn = WW:Button("AbyDungeonPortal"..i, nil, "SecureActionButtonTemplate")
                :SetAttribute("type1", "macro")
                :SetScript("PreClick", function(self, button)

                    if button == "RightButton" then
                        if ELP_CHALLENGE_MAPID_FILTER_INDEX and ELP_CHALLENGE_MAPID_FILTER_INDEX[icon.mapID] then
                            if not EncounterJournal or not EncounterJournal:IsShown() then
                                if not InCombatLockdown() then
                                    ToggleEncounterJournal();
                                else
                                    CoreUIToggleFrame(EncounterJournal)
                                end
                            end

                            ELP_MenuOnClick(self, "range", ELP_CHALLENGE_MAPID_FILTER_INDEX[icon.mapID])
                        end
                    end
                end)
                :SetScript("OnEnter", function(self)
                    local s = self.hook:GetScript("OnEnter")

                    if s then
                        s(icon)
                        local spell = icon.mapID and PORTAL_SPELLS[icon.mapID]

                        if spell then
                            GameTooltip:AddLine(" ")

                            if ELP_CHALLENGE_MAPID_FILTER_INDEX and ELP_CHALLENGE_MAPID_FILTER_INDEX[icon.mapID] then
                                GameTooltip:AddLine("右键点击查询掉落")
                                GameTooltip:Show()
                            end

                            local spellInfo = C_Spell.GetSpellInfo(spell)

                            if spellInfo then
                                local cooldown = C_Spell.GetSpellCooldown(spell)

                                if cooldown and cooldown.startTime and cooldown.duration and cooldown.duration > 1.5 then
                                    GameTooltip:AddLine("传送冷却：" .. MinutesToTime((cooldown.startTime+cooldown.duration-GetTime())/60))
                                else
                                    GameTooltip:AddLine("左键点击施法：" .. (spellInfo.name or spell))
                                end

                                GameTooltip:Show()
                            end
                        end
                    end
                end)
                :SetScript("OnLeave", function(self) local s = self.hook:GetScript("OnLeave") if s then s(icon) end end)
                :un()
                btn.hook = icon
            end

            if btn:GetParent() ~= icon then
                WW(btn):SetParent(icon):ClearAllPoints():SetAllPoints(icon):Show()
                :RegisterForClicks("AnyUp", "AnyDown")
                :SetFrameStrata(icon:GetFrameStrata()):AddFrameLevel(1, icon)
                :un()
            else
                btn:Show()
            end

            local spellID = icon.mapID and PORTAL_SPELLS[icon.mapID]
            local spellInfo = spellID and C_Spell.GetSpellInfo(spellID)

            if spellInfo and spellInfo.name then
                btn:SetAttribute("macrotext1", format("/stopcasting\n/cast %s", spellInfo.name))
            else
                btn:SetAttribute("macrotext1", nil)
            end
        end
    end

    CoreOnEvent("PLAYER_REGEN_DISABLED", function()

        for i=1, 20 do
            local btn = _G["AbyDungeonPortal"..i]
            if not btn then break end
            btn:SetParent(nil)
            btn:ClearAllPoints()
            btn:Hide()
        end

        C_Timer.After(0.1, function()
            CoreLeaveCombatCall("ChallengesGuildBest", nil, showPortalSecureButton)
        end)
    end)

    hooksecurefunc(ChallengesFrame, "Update", function(self)

        if ChallengesFrame.WeeklyInfo and ChallengesFrame.WeeklyInfo.Child and ChallengesFrame.WeeklyInfo.Child.SeasonBest then
            ChallengesFrame.WeeklyInfo.Child.SeasonBest:SetText("")
        end

        CoreLeaveCombatCall("ChallengesGuildBest", nil, showPortalSecureButton)

        for i, icon in pairs(ChallengesFrame.DungeonIcons) do
            if not icon._abyName then
                WW(icon):CreateFontString():Key("_abyName")
                :SetFont(GameFontNormal:GetFont(), 16, "OUTLINE"):TOP(0, 14)
                :SetText(""):up():un()
                WW(icon):CreateFontString():Key("_abyAffix")
                :SetFont(GameFontNormal:GetFont(), 20, "OUTLINE"):BOTTOM(1, 5)
                :SetShadowColor(0,0,0):SetShadowOffset(1,-1)
                :SetText(""):up():un()
                hooksecurefunc(icon, "SetUp", updateIconLevelText)
                updateIconLevelText(icon)
            end
        end
    end)
end)

local first = true
hooksecurefunc("PVEFrame_ToggleFrame", function()
    if U1GetCfgValue and not U1GetCfgValue(addonName, 'MythicScore') then return end

    if first and not InCombatLockdown() and PVEFrameTab3 and PVEFrameTab3:IsEnabled() then
        local info = C_PlayerInfo.GetPlayerMythicPlusRatingSummary("player")

        if info and (info.currentSeasonScore or 0) >= 1500 then
            PVEFrameTab3:Click()
        end
    end

    first = false
end)

-- LNui 大秘境赛季统计面板（复刻 ExwindCore 大秘境面板）
do
	local MAIN_FONT = GameFontNormal:GetFont()
	local TOTAL_POP = 1398581

	-- Raider.io 国服评分分布快照
	local RANK_TABLE = {
        { label = "0.1%", score = 4250.26, count = 1399 },
        { label = "1%", score = 4013.90, count = 13986 },
        { label = "10%", score = 3609.24, count = 139860 },
        { label = "25%", score = 3193.50, count = 349647 },
        { label = "40%", score = 3002.89, count = 559441 },
        { label = "44.50%", score = 2918.49, count = 622374 },
        { label = "50%", score = 2788.60, count = 699290 },
        { label = "54.60%", score = 2679.96, count = 763626 },
        { label = "58.70%", score = 2556.49, count = 820968 },
        { label = "60%", score = 2480.53, count = 839148 },
        { label = "62.80%", score = 2316.92, count = 878310 },
        { label = "64.70%", score = 2194.29, count = 904884 },
        { label = "66.20%", score = 2079.41, count = 925861 },
        { label = "69.20%", score = 1832.78, count = 967819 },
        { label = "70%", score = 1757.51, count = 979006 },
        { label = "70.40%", score = 1719.86, count = 984602 },
        { label = "73.20%", score = 1479.18, count = 1023764 },
        { label = "74.70%", score = 1354.26, count = 1044743 },
        { label = "76.50%", score = 1234.98, count = 1069916 },
	}

	-- 坚韧钥石成就 -> 层数
	local KEYSTONE_ACHIEVEMENTS = {
		{ 61253, 30 }, { 61252, 29 }, { 61251, 28 }, { 61250, 27 }, { 61249, 26 },
		{ 61248, 25 }, { 61247, 24 }, { 61246, 23 }, { 61245, 22 }, { 61244, 21 },
		{ 61243, 20 }, { 61242, 19 }, { 61241, 18 }, { 61240, 17 }, { 61239, 16 },
		{ 61237, 15 }, { 61236, 14 }, { 61233, 12 },
	}

	-- 低保装等 -> 阶位（12.1.7 / 大秘境第 2 赛季宝库梯度）
	local LOOT_MAP = {
		[292] = "勇士 1/6", [295] = "勇士 2/6", [298] = "勇士 3/6", [302] = "勇士 4/6",
		[305] = "英雄 1/6", [308] = "英雄 2/6", [311] = "英雄 3/6", [315] = "英雄 4/6",
		[318] = "神话 1/6",
	}

	local function GetTrackText(ilvl)
		local text = LOOT_MAP[ilvl]
		if text then return text end
		-- 高于当前宝库上限的按神话轨道每 3 装等递推
		if ilvl > 318 then
			local step = math.floor((ilvl - 318) / 3) + 1
			if step > 6 then step = 6 end
			return format("神话 %d/6", step)
		end
		return format("装等 %d", ilvl)
	end

	-- 字号
	local FS_CAPTION, FS_SMALL, FS_LABEL, FS_COLUMN = 12, 14, 15, 16
	local FS_HEADING, FS_ROW, FS_STAT, FS_SUMMARY = 18, 20, 24, 32
	local FS_PLAYERNAME, FS_SCORE = 44, 72

	local MILESTONES = { "50%", "25%", "10%", "1%", "0.1%" }
	local EMPTY_STAT = { s_tot = 0, s_tim = 0, s_ovr = 0, w_tot = 0, w_tim = 0, w_ovr = 0 }

	-- 底部纹章栏：五档迷雾纹章（神话 / 英雄 / 勇士 / 老兵 / 冒险者）+ 毒疫法力涌流
	local CREST_TIERS = {
		{ label = "神话",   ids = { 3446 }, kind = "纹章" },
		{ label = "英雄",   ids = { 3445 }, kind = "纹章" },
		{ label = "勇士",   ids = { 3444 }, kind = "纹章" },
		{ label = "老兵",   ids = { 3443 }, kind = "纹章" },
		{ label = "冒险者", ids = { 3442 }, kind = "纹章" },
		{ label = "毒疫法力涌流", ids = { 3465 }, iconID = 4622293 },
	}

	-- 纹章货币 ID：先验证预置 ID 的名字，失败再按名字搜货币列表
	local function ResolveCrestID(tier)
		if tier.id and tier.id > 0 then return tier.id end
		if not (C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo) then return 0 end
		local function Matches(name)
			if not name or not name:find(tier.label, 1, true) then return false end
			return (tier.kind == nil) or name:find(tier.kind, 1, true)
		end
		for _, id in ipairs(tier.ids or {}) do
			local ok, info = pcall(C_CurrencyInfo.GetCurrencyInfo, id)
			if ok and info and (tonumber(info.iconFileID) or 0) > 0 and Matches(info.name) then
				tier.id = id
				return id
			end
		end
		if C_CurrencyInfo.GetCurrencyListSize and C_CurrencyInfo.GetCurrencyListInfo then
			local ok, size = pcall(C_CurrencyInfo.GetCurrencyListSize)
			if ok and size then
				for i = 1, size do
					local ok2, info = pcall(C_CurrencyInfo.GetCurrencyListInfo, i)
					if ok2 and info and not info.isHeader and Matches(info.name) then
						tier.id = info.currencyID
						return tier.id
					end
				end
			end
		end
		return 0
	end

	-- 不是货币的话，按名字到背包里找物品（返回 图标, 数量, itemID）
	local function FindBagItemByName(namePattern)
		local icon, count, itemID
		pcall(function()
			if not (C_Container and C_Container.GetContainerNumSlots and C_Item and C_Item.GetItemNameByID) then return end
			local total = 0
			for bag = 0, (NUM_BAG_SLOTS or 4) do
				for slot = 1, (C_Container.GetContainerNumSlots(bag) or 0) do
					local info = C_Container.GetContainerItemInfo(bag, slot)
					if info and info.itemID then
						local name = C_Item.GetItemNameByID(info.itemID)
						if name and name:find(namePattern, 1, true) then
							itemID = info.itemID
							icon = C_Item.GetItemIconByID and C_Item.GetItemIconByID(info.itemID) or info.iconFileID
							total = total + (info.stackSize or 1)
						end
					end
				end
			end
			if itemID then count = total end
		end)
		return icon, count, itemID
	end

	-- 钥石图标（优先取背包里的钥石物品图标）
	local KEYSTONE_ICON = "Interface\\Icons\\INV_Misc_Key_15"
	local keystoneIconCache
	local function GetKeystoneIcon()
		if keystoneIconCache then return keystoneIconCache end
		local found
		pcall(function()
			if not (C_Container and C_Container.GetContainerNumSlots and C_Item and C_Item.GetItemIconByID) then return end
			-- 优先「史诗钥石」，其次其它钥石（排除任务用的开裂钥石）
			for _, want in ipairs({ "史诗钥石", "钥石" }) do
				for bag = 0, (NUM_BAG_SLOTS or 4) do
					for slot = 1, (C_Container.GetContainerNumSlots(bag) or 0) do
						local info = C_Container.GetContainerItemInfo(bag, slot)
						if info and info.itemID then
							local name = C_Item.GetItemNameByID(info.itemID)
							if name and name:find(want, 1, true) and not name:find("开裂", 1, true) then
								local icon = C_Item.GetItemIconByID(info.itemID)
								if icon then
									found = icon
									return
								end
							end
						end
					end
				end
			end
		end)
		-- 找不到时不缓存兜底图标，下次进包了还能读对
		if found then keystoneIconCache = found end
		return found or KEYSTONE_ICON
	end

	-- 钥石层数颜色（兼容返回 r,g,b 或 color 表两种形式）
	local function KeystoneColor(level)
		local a, b, c = C_ChallengeMode.GetKeystoneLevelRarityColor(level or 0)
		if type(a) == "table" then return a.r, a.g, a.b end
		if type(a) == "number" then return a, b, c end
		return 1, 1, 1
	end

	-- 圆角底框（Exwind 同款）
	local BACKDROP_ROUNDED = {
		bgFile = "Interface\\Buttons\\WHITE8X8",
		edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
		tile = true, tileSize = 16, edgeSize = 14,
		insets = { left = 4, right = 4, top = 4, bottom = 4 },
	}
	-- 细边框（卡片/记录行）
	local BACKDROP_THIN = {
		bgFile = "Interface\\Buttons\\WHITE8X8",
		edgeFile = "Interface\\Buttons\\WHITE8X8",
		edgeSize = 1,
		insets = { left = 1, right = 1, top = 1, bottom = 1 },
	}

	local C_BG      = { 0.08, 0.08, 0.10, 0.98 }
	local C_SURFACE = { 1, 1, 1, 0.08 }
	local C_BORDER  = { 1, 1, 1, 0.25 }
	local C_NAME    = { 0.78, 0.78, 0.78 }
	local C_SUB     = { 0.70, 0.70, 0.75 }
	local C_SUCCESS = { 0.13, 0.77, 0.37 }
	local C_DANGER  = { 0.94, 0.27, 0.27 }
	local C_GOLD    = { 1, 0.82, 0 }
	local C_ILVL    = { 0.64, 0.21, 0.93 }

	local panel
	local W = {}
	local UpdatePanel
	local RefreshCrestBar
	local ToggleDetail
	local ToggleCharMenu
	local viewingKey
	local CurrentCharKey
	local CollectCharacterData
	local SaveSnapshot

	local function Font(fs, size, flags)
		-- 面板内所有文字统一加细轮廓
		fs:SetFont(MAIN_FONT, size, "OUTLINE")
	end

	local function MakeFS(parent, size, flags)
		local fs = parent:CreateFontString(nil, "OVERLAY")
		Font(fs, size, flags)
		return fs
	end

	local function SetColor(fs, color)
		if color then fs:SetTextColor(color[1], color[2], color[3], color[4] or 1) end
	end

	local function GetClassColor()
		local _, classFile = UnitClass("player")
		local color = C_ClassColor and C_ClassColor.GetClassColor(classFile)
		return color or (RAID_CLASS_COLORS and RAID_CLASS_COLORS[classFile]) or { r = 1, g = 1, b = 1 }
	end

	--=================== 战网角色记录 ===================
	-- 注意：SavedVariables 在文件加载之后才注入，不能在文件作用域直接取 LNuiCharListDB
	local charDB = {}
	local function BindCharDB()
		if type(_G.LNuiCharListDB) ~= "table" then
			_G.LNuiCharListDB = charDB
		end
		charDB = _G.LNuiCharListDB
	end

	local function CharKey(name, realm)
		return tostring(name or "") .. "-" .. tostring(realm or "")
	end

	local function RecordCharacter()
		BindCharDB()
		local name = UnitName("player")
		if not name then return end
		local realm = GetRealmName() or ""
		local _, classFile = UnitClass("player")
		local key = CharKey(name, realm)
		local rec = charDB[key]
		if not rec then
			rec = {}
			charDB[key] = rec
		end
		rec.name = name
		rec.realm = realm
		rec.class = classFile
		rec.level = UnitLevel("player") or 0
		rec.lastSeen = time()
	end

	local function ClassHex(classFile)
		local c = RAID_CLASS_COLORS and RAID_CLASS_COLORS[classFile]
		if not c then return "ffffff" end
		return format("%02x%02x%02x", math.floor(c.r * 255 + 0.5), math.floor(c.g * 255 + 0.5), math.floor(c.b * 255 + 0.5))
	end

	local function GetSortedChars()
		local list = {}

		-- 只显示真正登录过、并被插件记录过的角色
		for _, rec in pairs(charDB) do
			if rec.name and rec.realm then
				list[#list + 1] = {
					name = rec.name,
					realm = rec.realm,
					class = rec.class,
					level = rec.level or 0,
					lastSeen = rec.lastSeen or 0,
				}
			end
		end
		table.sort(list, function(a, b)
			if tostring(a.realm or "") ~= tostring(b.realm or "") then
				return tostring(a.realm or "") < tostring(b.realm or "")
			end
			return tostring(a.name or "") < tostring(b.name or "")
		end)
		return list
	end

	local switchFrame = CreateFrame("Frame")
	switchFrame:RegisterEvent("PLAYER_LOGIN")
	switchFrame:SetScript("OnEvent", function()
		BindCharDB()
	end)

	ToggleCharMenu = function(owner)
		BindCharDB()

		local list = GetSortedChars()
		local curName, curRealm = UnitName("player"), GetRealmName() or ""

		if not MenuUtil then
			print("|cffffd100LNui|r 当前客户端不支持角色菜单")
			return
		end

		MenuUtil.CreateContextMenu(owner, function(_, root)
			root:CreateTitle("切换查看角色")
			root:CreateTitle("|cff808080列表只显示打开过此面板的角色|r")

			local lastRealm
			for _, rec in ipairs(list) do
				if rec.realm ~= lastRealm then
					lastRealm = rec.realm
					root:CreateTitle("|cffaaaaaa" .. tostring(rec.realm or "") .. "|r")
				end

				local isCurrent = (rec.name == curName and rec.realm == curRealm)
				local key = CharKey(rec.name, rec.realm)
				local recData = charDB[key] and charDB[key].data
				local saved = recData ~= nil or isCurrent
				local suffix
				if isCurrent then
					suffix = "  |cff00ff00(当前)|r"
				elseif recData then
					local when = recData.savedAt and date("%m-%d %H:%M", recData.savedAt) or ""
					local stale = (recData.schema or 1) < 2
					suffix = "  |cff808080有存档 " .. when .. (stale and " 待刷新" or "") .. "|r"
				else
					suffix = "  |cff606060无存档|r"
				end

				local text = format("|cff%s%s|r%s", ClassHex(rec.class), rec.name or "?", suffix)

				root:CreateButton(text, function()
					if isCurrent then
						viewingKey = nil
						UpdatePanel()
					elseif saved then
						viewingKey = key
						UpdatePanel()
					else
						print(format("|cffffd100LNui|r %s 暂时没有存档，请用该角色登录并打开一次大米面板", tostring(rec.name)))
					end
				end)
			end
		end)
	end

	local function GetTalentData()
		local data = { specIcon = nil, specName = " ", heroName = " " }
		local specIndex = GetSpecialization and GetSpecialization()
		if specIndex then
			local specID, name = GetSpecializationInfo(specIndex)
			if specID then
				local _, _, _, specIcon = GetSpecializationInfoForSpecID(specID)
				data.specIcon = specIcon
				data.specName = name
			end
		end
		if C_ClassTalents and C_ClassTalents.GetActiveHeroTalentSpec and C_ClassTalents.GetActiveConfigID then
			local heroSubTreeID = C_ClassTalents.GetActiveHeroTalentSpec()
			local configID = C_ClassTalents.GetActiveConfigID()
			if heroSubTreeID and configID then
				local heroInfo = C_Traits and C_Traits.GetSubTreeInfo and C_Traits.GetSubTreeInfo(configID, heroSubTreeID)
				if heroInfo then data.heroName = heroInfo.name end
			end
		end
		return data
	end

	local function GetLootInfo(level)
		local ilvl = C_MythicPlus.GetRewardLevelFromKeystoneLevel(level)
		if not ilvl or ilvl == 0 then return "-", "无奖励" end
		return ilvl, GetTrackText(ilvl)
	end

	local function CalculateRank(score)
		if score >= RANK_TABLE[1].score then
			return tonumber((RANK_TABLE[1].label:gsub("%%", ""))), RANK_TABLE[1].count
		end
		for i = 1, #RANK_TABLE - 1 do
			local high, low = RANK_TABLE[i], RANK_TABLE[i + 1]
			if score <= high.score and score >= low.score then
				local ratio = (score - low.score) / (high.score - low.score)
				local highPct = tonumber((high.label:gsub("%%", "")))
				local lowPct = tonumber((low.label:gsub("%%", "")))
				local pct = lowPct - (lowPct - highPct) * ratio
				local rank = math.floor(low.count - (low.count - high.count) * ratio)
				return pct, rank
			end
		end
		return 100, TOTAL_POP
	end

	local function FormatRank(n)
		if not n or n == 0 then return "-" end
		if n >= 10000 then return format("%.1f万", n / 10000) end
		return tostring(n)
	end

	--=================== 上方名片区 ===================
	local function BuildHeader(head)
		local classColor = GetClassColor()

		-- 头像框
		local portraitFrame = CreateFrame("Frame", nil, head, "BackdropTemplate")
		portraitFrame:SetSize(120, 120)
		portraitFrame:SetPoint("LEFT", 17, 0)
		portraitFrame:SetBackdrop({ edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 14, tile = true })
		W.avatar = portraitFrame

		local model = CreateFrame("PlayerModel", nil, portraitFrame)
		model:SetPoint("TOPLEFT", 4, -4)
		model:SetPoint("BOTTOMRIGHT", -4, 4)
		model:SetUnit("player")
		model:SetPortraitZoom(0.9)
		model:SetAlpha(0.95)
		W.model = model

		-- 头像点击：切换战网角色
		local portraitBtn = CreateFrame("Button", nil, portraitFrame)
		portraitBtn:SetAllPoints()
		portraitBtn:SetFrameLevel(portraitFrame:GetFrameLevel() + 30)
		portraitBtn:RegisterForClicks("LeftButtonUp")
		portraitBtn:SetScript("OnClick", function(self)
			if ToggleCharMenu then ToggleCharMenu(self) end
		end)
		portraitBtn:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText("点击切换查看其他角色", 1, 0.82, 0, 1, true)
			GameTooltip:AddLine("在本战网登录过的角色之间切换面板数据", 0.8, 0.8, 0.8)
			GameTooltip:Show()
		end)
		portraitBtn:SetScript("OnLeave", function() GameTooltip_Hide() end)
		W.avatarBtn = portraitBtn

		-- 装等徽章
		local ilvlFrame = CreateFrame("Frame", nil, portraitFrame, "BackdropTemplate")
		ilvlFrame:SetSize(58, 26)
		ilvlFrame:SetPoint("BOTTOMRIGHT", portraitFrame, "BOTTOMRIGHT", 6, -6)
		ilvlFrame:SetBackdrop(BACKDROP_ROUNDED)
		ilvlFrame:SetBackdropColor(0, 0, 0, 0.95)
		ilvlFrame:SetFrameLevel(portraitFrame:GetFrameLevel() + 25)
		W.ilvlFrame = ilvlFrame

		W.ilvl = MakeFS(ilvlFrame, FS_COLUMN, "THINOUTLINE")
		W.ilvl:SetPoint("CENTER")
		W.ilvl:SetTextColor(1, 1, 1)

		-- 专精图标
		local specIcon = head:CreateTexture(nil, "OVERLAY")
		specIcon:SetSize(50, 50)
		specIcon:SetPoint("LEFT", portraitFrame, "RIGHT", 20, 26)
		specIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
		W.specIcon = specIcon

		-- 角色名
		W.name = MakeFS(head, FS_PLAYERNAME, "THINOUTLINE")
		W.name:SetPoint("LEFT", specIcon, "RIGHT", 5, -8)

		-- 种族 · 专精 · 英雄天赋
		local infoStr = MakeFS(head, FS_HEADING, "THINOUTLINE")
		infoStr:SetPoint("TOPLEFT", specIcon, "BOTTOMLEFT", 0, -8)
		infoStr:SetTextColor(1, 1, 1)
		W.info = infoStr

		-- 双货币（晦暗虚空核心 / 潮汐火花），样式同纹章
		local function CreateCurrencyFrame(xOfs)
			local cF = CreateFrame("Frame", nil, head, "BackdropTemplate")
			cF:SetSize(142, 30)
			cF:SetPoint("TOPLEFT", infoStr, "BOTTOMLEFT", xOfs, -5)
			cF:SetBackdrop(BACKDROP_ROUNDED)
			cF:SetBackdropColor(0, 0, 0, 0.5)
			cF:SetBackdropBorderColor(C_BORDER[1], C_BORDER[2], C_BORDER[3], C_BORDER[4])
			cF:EnableMouse(true)

			local ic = cF:CreateTexture(nil, "OVERLAY")
			ic:SetSize(25, 25)
			ic:SetPoint("LEFT", 5, 0)
			ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)

			local tx = MakeFS(cF, FS_LABEL, "THINOUTLINE")
			tx:SetPoint("CENTER", cF, "CENTER", 5, 0)

			cF:SetScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				if self.itemID then
					GameTooltip:SetItemByID(self.itemID)
				elseif self.currencyID then
					GameTooltip:SetCurrencyByID(self.currencyID)
				else
					GameTooltip:SetText(self.currencyName or "未知货币")
				end
				GameTooltip:Show()
			end)
			cF:SetScript("OnLeave", function() GameTooltip_Hide() end)

			return cF, ic, tx
		end

		W.K1, W.K1I, W.K1T = CreateCurrencyFrame(-2)
		W.K2, W.K2I, W.K2T = CreateCurrencyFrame(138)

		-- 赛季评分
		local scoreGroup = CreateFrame("Frame", nil, head)
		scoreGroup:SetSize(300, 100)
		scoreGroup:SetPoint("CENTER", 40, -18)

		local sLabel = MakeFS(scoreGroup, FS_HEADING, "THINOUTLINE")
		sLabel:SetPoint("TOPLEFT", 0, 23)
		SetColor(sLabel, C_SUB)
		sLabel:SetText("赛 季 评 分")

		W.score = MakeFS(scoreGroup, FS_SCORE, "THICKOUTLINE")
		W.score:SetPoint("TOPLEFT", sLabel, "BOTTOMLEFT", 18, -6)

		W.pct = MakeFS(scoreGroup, FS_HEADING, "OUTLINE")
		W.pct:SetPoint("TOPLEFT", W.score, "BOTTOMLEFT", -18, -2)
		SetColor(W.pct, C_SUCCESS)

		W.rankText = MakeFS(scoreGroup, FS_COLUMN, "OUTLINE")
		W.rankText:SetPoint("LEFT", W.pct, "RIGHT", 10, 0)
		SetColor(W.rankText, C_SUB)

		-- 称号进度
		local barGroup = CreateFrame("Frame", nil, head)
		barGroup:SetSize(260, 110)
		barGroup:SetPoint("CENTER", 275, -2)

		W.next = MakeFS(barGroup, FS_HEADING, "OUTLINE")
		W.next:SetPoint("TOPLEFT", 0, -2)
		SetColor(W.next, C_GOLD)

		local barBG = CreateFrame("Frame", nil, barGroup, "BackdropTemplate")
		barBG:SetSize(270, 30)
		barBG:SetPoint("TOPLEFT", 0, -28)
		barBG:SetBackdrop(BACKDROP_ROUNDED)
		barBG:SetBackdropColor(0, 0, 0, 0.6)
		barBG:SetBackdropBorderColor(C_BORDER[1], C_BORDER[2], C_BORDER[3], C_BORDER[4])

		local bar = CreateFrame("StatusBar", nil, barBG)
		bar:SetPoint("TOPLEFT", barBG, "TOPLEFT", 5, -5)
		bar:SetPoint("BOTTOMRIGHT", barBG, "BOTTOMRIGHT", -2, 5)
		bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
		bar:SetMinMaxValues(0, 100)
		bar:SetValue(0)
		bar:SetStatusBarColor(classColor.r, classColor.g, classColor.b)
		local barTex = bar:GetStatusBarTexture()
		if barTex then
			barTex:SetHorizTile(false)
			barTex:SetVertTile(false)
		end
		W.bar = bar

		W.barText = MakeFS(bar, FS_SMALL, "OUTLINE")
		W.barText:SetPoint("CENTER")

		W.titleLine = MakeFS(barGroup, FS_SMALL, "OUTLINE")
		W.titleLine:SetPoint("TOPLEFT", barBG, "BOTTOMLEFT", 0, -6)
		W.titleLine:SetTextColor(1, 0.92, 0.22)
		W.titleLine:SetText("当前称号线 (0.1%): " .. RANK_TABLE[1].score)

		-- 当前角色钥石（原纹章位置，同纹章样式的黑底框）
		local ksGroup = CreateFrame("Frame", nil, barGroup, "BackdropTemplate")
		ksGroup:SetSize(240, 38)
		ksGroup:SetPoint("TOPLEFT", W.titleLine, "BOTTOMLEFT", 0, -4)
		ksGroup:SetBackdrop(BACKDROP_ROUNDED)
		ksGroup:SetBackdropColor(0, 0, 0, 0.5)
		ksGroup:SetBackdropBorderColor(C_BORDER[1], C_BORDER[2], C_BORDER[3], C_BORDER[4])
		ksGroup:EnableMouse(true)
		W.keystoneGroup = ksGroup

		local ksIcon = ksGroup:CreateTexture(nil, "OVERLAY")
		ksIcon:SetSize(28, 28)
		ksIcon:SetPoint("LEFT", 4, 0)
		ksIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
		ksIcon:SetTexture(KEYSTONE_ICON)
		W.keystoneIcon = ksIcon

		local ksText = MakeFS(ksGroup, FS_COLUMN, "OUTLINE")
		ksText:SetPoint("LEFT", ksIcon, "RIGHT", 8, 0)
		W.keystoneText = ksText

		ksGroup:SetScript("OnEnter", function(self)
			if not self.ksName then return end
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(format("史诗钥石：%s（+%d）", self.ksName, self.ksLevel or 0), 1, 1, 1)
			GameTooltip:AddLine("插入对应地下城的能量之泉后可开启大秘境", 0.8, 0.8, 0.8)
			GameTooltip:Show()
		end)
		ksGroup:SetScript("OnLeave", function() GameTooltip_Hide() end)

		-- 最右侧图标卡
		local function CreateIconCard(iconPath, titleText)
			local card = CreateFrame("Frame", nil, head, "BackdropTemplate")
			card:SetSize(130, 65)
			card:SetBackdrop(BACKDROP_THIN)
			card:SetBackdropColor(1, 1, 1, 0.05)
			card:SetBackdropBorderColor(C_BORDER[1], C_BORDER[2], C_BORDER[3], C_BORDER[4])

			card.icon = card:CreateTexture(nil, "ARTWORK")
			card.icon:SetSize(45, 45)
			card.icon:SetPoint("LEFT", 8, -5)
			card.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
			card.icon:SetTexture(iconPath)

			card.title = MakeFS(card, FS_LABEL, "OUTLINE")
			card.title:SetPoint("TOP", 26, -6)
			card.title:SetTextColor(0.76, 0.76, 0.76)
			card.title:SetText(titleText)

			card.value = MakeFS(card, FS_SUMMARY, "THINOUTLINE")
			card.value:SetPoint("TOP", 26, -27)
			card.value:SetTextColor(1, 1, 1)

			return card
		end

		local maxKeyCard = CreateIconCard("Interface\\AddOns\\LNui\\Media\\M1.png", "坚韧等级")
		maxKeyCard:SetPoint("TOPRIGHT", -18, -5)
		W.maxKey = maxKeyCard.value

		local totalCard = CreateIconCard("Interface\\AddOns\\LNui\\Media\\M2.png", "赛季总计")
		totalCard:SetPoint("TOPRIGHT", -18, -75)
		W.seasonRuns = totalCard.value
	end

	--=================== 左下统计表 ===================
	local function BuildTable(tableFrame)
		local header = CreateFrame("Frame", nil, tableFrame, "BackdropTemplate")
		header:SetPoint("TOPLEFT", 1, -1)
		header:SetPoint("TOPRIGHT", -1, -1)
		header:SetHeight(48)
		header:SetBackdrop(BACKDROP_ROUNDED)
		header:SetBackdropColor(1, 1, 1, 0.05)
		header:SetBackdropBorderColor(0, 0, 0, 0)
		header:SetFrameLevel(tableFrame:GetFrameLevel() - 1)

		local function ColLabel(text, x, width, justify, y)
			local fs = MakeFS(header, FS_COLUMN, "OUTLINE")
			-- +4 与数据行的左边界对齐（行是 TOPLEFT 4，表头背景是 TOPLEFT 1）
			fs:SetPoint("LEFT", header, "LEFT", x + 3, y or 0)
			if width then fs:SetWidth(width) end
			fs:SetJustifyH(justify or "LEFT")
			SetColor(fs, C_SUB)
			fs:SetText(text)
		end

		-- 分组标题（对准各自三列的中心）
		ColLabel("赛季统计", 400, 150, "CENTER", 8)
		ColLabel("本周统计", 600, 150, "CENTER", 8)

		-- 列标题（与行内单元格同一 X、同一对齐方式）
		ColLabel("副本名称", 57, 150, "LEFT", -11)
		ColLabel("最高层", 200, 60, "CENTER", -11)
		ColLabel("评分", 275, 60, "CENTER", -11)
		ColLabel("总计", 400, 50, "CENTER", -11)
		ColLabel("限时", 450, 50, "CENTER", -11)
		ColLabel("超时", 500, 50, "CENTER", -11)
		ColLabel("总计", 600, 50, "CENTER", -11)
		ColLabel("限时", 650, 50, "CENTER", -11)
		ColLabel("超时", 700, 50, "CENTER", -11)

		W.rows = {}
		for i = 1, 9 do
			local r = CreateFrame("Frame", nil, tableFrame, "BackdropTemplate")
			r:SetSize(807.5, 46)

			r.bg = r:CreateTexture(nil, "BACKGROUND")

			r.icon = r:CreateTexture(nil, "ARTWORK")
			r.icon:SetSize(40, 40)
			r.icon:SetPoint("LEFT", 10, 0)
			r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

			r.name = MakeFS(r, FS_ROW, "THICKOUTLINE")
			r.name:SetPoint("LEFT", 57, 0)
			SetColor(r.name, C_NAME)

			local function Cell(x, width, size, color, justify)
				local fs = MakeFS(r, size, "THINOUTLINE")
				fs:SetPoint("LEFT", r, "LEFT", x, 0)
				if width then fs:SetWidth(width) end
				fs:SetJustifyH(justify or "LEFT")
				if color then SetColor(fs, color) end
				return fs
			end

			r.max = Cell(200, 60, FS_HEADING, nil, "CENTER")
			r.pts = Cell(275, 60, FS_HEADING, nil, "CENTER")
			r.s_total = Cell(400, 50, FS_ROW, nil, "CENTER")
			r.s_timed = Cell(450, 50, FS_ROW, C_SUCCESS, "CENTER")
			r.s_over  = Cell(500, 50, FS_ROW, C_DANGER, "CENTER")
			r.w_total = Cell(600, 50, FS_ROW, nil, "CENTER")
			r.w_timed = Cell(650, 50, FS_ROW, C_SUCCESS, "CENTER")
			r.w_over  = Cell(700, 50, FS_ROW, C_DANGER, "CENTER")

			if i == 9 then
				r:SetPoint("TOPLEFT", 4, -41.3 - 8 * 46)
				r.summaryBG = CreateFrame("Frame", nil, r, "BackdropTemplate")
				r.summaryBG:SetPoint("TOPLEFT", r, "TOPLEFT", -3, 5)
				r.summaryBG:SetPoint("BOTTOMRIGHT", tableFrame, "BOTTOMRIGHT", -1, 1)
				r.summaryBG:SetBackdrop(BACKDROP_ROUNDED)
				r.summaryBG:SetBackdropColor(0.05, 0.15, 0.3, 0.6)
				r.summaryBG:SetBackdropBorderColor(0, 0, 0, 0)
				r.summaryBG:SetFrameLevel(tableFrame:GetFrameLevel() - 2)

				r.topLine = r.summaryBG:CreateTexture(nil, "OVERLAY")
				r.topLine:SetHeight(1)
				r.topLine:SetPoint("TOPLEFT", 10, -5)
				r.topLine:SetPoint("TOPRIGHT", -10, -5)
				r.topLine:SetColorTexture(1, 1, 1, 0.2)

				r.bg:Hide()
			else
				r:SetPoint("TOPLEFT", 4, -41.3 - (i - 1) * 46)
				r.bg:SetColorTexture(1, 1, 1, (i % 2 == 0) and 0.025 or 0)
				r.bg:ClearAllPoints()
				r.bg:SetPoint("TOPLEFT", r, "TOPLEFT", 4, 0)
				r.bg:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", -4, 0)
			end

			r:Hide()
			W.rows[i] = r
		end
	end

	--=================== 右侧记录面板 ===================
	local function BuildRight(rf)
		local sw = (330 - 40) / 3

		W.slots = {}
		for i = 1, 3 do
			local s = CreateFrame("Frame", nil, rf, "BackdropTemplate")
			s:SetSize(sw, 70)
			s:SetPoint("TOPLEFT", 15 + (i - 1) * (sw + 5), -15)
			s:SetBackdrop(BACKDROP_ROUNDED)
			s:SetBackdropColor(1, 1, 1, 0.06)
			s:SetBackdropBorderColor(C_BORDER[1], C_BORDER[2], C_BORDER[3], C_BORDER[4])

			s.ilvl = MakeFS(s, FS_STAT, "OUTLINE")
			s.ilvl:SetPoint("CENTER", 0, 6)
			SetColor(s.ilvl, C_ILVL)

			s.rank = MakeFS(s, FS_SMALL, "THINOUTLINE")
			s.rank:SetPoint("BOTTOM", 0, 10)
			s.rank:SetTextColor(1, 0.5, 0)

			W.slots[i] = s
		end

		local hLabel = MakeFS(rf, FS_CAPTION, "THINOUTLINE")
		hLabel:SetPoint("TOPLEFT", 15, -100)
		SetColor(hLabel, C_SUB)
		hLabel:SetText("本周大秘境记录(前8)")

		W.runRows = {}
		for i = 1, 8 do
			local r = CreateFrame("Frame", nil, rf, "BackdropTemplate")
			r:SetSize(299, 40)
			r:SetPoint("TOPLEFT", 17, -120 - (i - 1) * 42)
			r:SetBackdrop(BACKDROP_THIN)
			r:SetBackdropColor(1, 1, 1, 0.03)
			r:SetBackdropBorderColor(C_BORDER[1], C_BORDER[2], C_BORDER[3], C_BORDER[4])

			r.icon = r:CreateTexture(nil, "ARTWORK")
			r.icon:SetSize(30, 30)
			r.icon:SetPoint("LEFT", 6, 0)
			r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

			r.text = MakeFS(r, FS_COLUMN, "OUTLINE")
			r.text:SetPoint("LEFT", 40, 0)
			r.text:SetWidth(155)
			r.text:SetJustifyH("LEFT")

			r.ilvl = MakeFS(r, FS_SMALL, "THINOUTLINE")
			r.ilvl:SetPoint("RIGHT", -8, 0)
			SetColor(r.ilvl, C_ILVL)

			if i == 1 or i == 4 or i == 8 then
				r.highlight = r:CreateTexture(nil, "BACKGROUND")
				r.highlight:SetPoint("TOPLEFT", 3, -3)
				r.highlight:SetPoint("BOTTOMRIGHT", -3, 3)
				r.highlight:Hide()
			end

			r:Hide()
			W.runRows[i] = r
		end
	end

	--=================== 主框架 ===================
	local function BuildPanel()
		if panel then return panel end

		panel = CreateFrame("Frame", "LNuiMythicStatsFrame", UIParent, "BackdropTemplate")
		panel:SetSize(1200, 720)
		panel:SetPoint("CENTER")
		panel:SetFrameStrata("DIALOG")
		panel:SetFrameLevel(50)
		panel:SetToplevel(true)
		panel:SetClampedToScreen(true)
		panel:SetMovable(true)
		panel:EnableMouse(true)
		panel:RegisterForDrag("LeftButton")
		panel:SetScript("OnDragStart", panel.StartMoving)
		panel:SetScript("OnDragStop", function(self)
			self:StopMovingOrSizing()
			local point, _, relPoint, x, y = self:GetPoint()
			U1DB = U1DB or {}
			U1DB.abyMPStatsPos = { point = point, relPoint = relPoint, x = x, y = y }
		end)

		panel:SetBackdrop(BACKDROP_ROUNDED)
		panel:SetBackdropColor(C_BG[1], C_BG[2], C_BG[3], C_BG[4])
		panel:SetBackdropBorderColor(0, 0, 0, 0.8)

		if UIParent:GetHeight() < 780 then
			panel:SetScale(math.max(0.6, (UIParent:GetHeight() - 40) / 720))
		end

		local pos = U1DB and U1DB.abyMPStatsPos
		if pos and pos.point then
			panel:ClearAllPoints()
			panel:SetPoint(pos.point, UIParent, pos.relPoint or pos.point, pos.x or 0, pos.y or 0)
		end

		tinsert(UISpecialFrames, "LNuiMythicStatsFrame")

		-- 关闭按钮（游戏原生样式）
		local close = CreateFrame("Button", "LNuiMythicStatsCloseBtn", panel, "UIPanelCloseButton")
		close:SetPoint("TOPRIGHT", -2, -2)
		close:SetFrameLevel(panel:GetFrameLevel() + 20)
		close:SetScript("OnClick", function() panel:Hide() end)

		local head = CreateFrame("Frame", nil, panel, "BackdropTemplate")
		head:SetPoint("TOPLEFT", 20, -20)
		head:SetPoint("TOPRIGHT", -20, -20)
		head:SetHeight(150)
		head:SetBackdrop(BACKDROP_ROUNDED)
		head:SetBackdropColor(1, 1, 1, 0.06)
		head:SetBackdropBorderColor(C_BORDER[1], C_BORDER[2], C_BORDER[3], C_BORDER[4])
		BuildHeader(head)

		local tableFrame = CreateFrame("Frame", nil, panel, "BackdropTemplate")
		tableFrame:SetPoint("TOPLEFT", 20, -185)
		tableFrame:SetPoint("BOTTOMLEFT", 20, 70)
		tableFrame:SetWidth(816)
		tableFrame:SetBackdrop(BACKDROP_ROUNDED)
		tableFrame:SetBackdropColor(0, 0, 0, 0)
		tableFrame:SetBackdropBorderColor(C_BORDER[1], C_BORDER[2], C_BORDER[3], C_BORDER[4])
		tableFrame:SetFrameLevel(panel:GetFrameLevel() + 10)
		BuildTable(tableFrame)

		local right = CreateFrame("Frame", nil, panel, "BackdropTemplate")
		right:SetPoint("TOPRIGHT", -20, -185)
		right:SetPoint("BOTTOMRIGHT", -20, 70)
		right:SetWidth(330)
		right:SetBackdrop(BACKDROP_ROUNDED)
		right:SetBackdropColor(C_SURFACE[1], C_SURFACE[2], C_SURFACE[3], C_SURFACE[4])
		right:SetBackdropBorderColor(C_BORDER[1], C_BORDER[2], C_BORDER[3], C_BORDER[4])
		BuildRight(right)

		-- 底部工具条
		local footer = CreateFrame("Frame", nil, panel, "BackdropTemplate")
		footer:SetPoint("BOTTOMLEFT", 20, 20)
		footer:SetPoint("BOTTOMRIGHT", -20, 20)
		footer:SetHeight(38)
		footer:SetBackdrop(BACKDROP_ROUNDED)
		footer:SetBackdropColor(1, 1, 1, 0.04)
		footer:SetBackdropBorderColor(C_BORDER[1], C_BORDER[2], C_BORDER[3], C_BORDER[4])

		local detailBtn = CreateFrame("Button", nil, footer, "UIPanelButtonTemplate")
		detailBtn:SetSize(170, 26)
		detailBtn:SetPoint("RIGHT", -6, 0)
		detailBtn:SetText("本赛季 详细记录")
		detailBtn:SetScript("OnClick", function() ToggleDetail() end)

		-- 底栏纹章 / 货币格（数量随 CREST_TIERS 变化）
		local SLOT_W, SLOT_GAP = 140, 10
		local barW = #CREST_TIERS * SLOT_W + (#CREST_TIERS - 1) * SLOT_GAP
		local crestBar = CreateFrame("Frame", nil, footer)
		crestBar:SetSize(barW, 30)
		crestBar:SetPoint("LEFT", 8, 0)

		W.crestFrames, W.crestIcons, W.crestTexts = {}, {}, {}
		for i, tier in ipairs(CREST_TIERS) do
			local cF = CreateFrame("Frame", nil, crestBar, "BackdropTemplate")
			cF:SetSize(SLOT_W, 30)
			if i == 1 then
				cF:SetPoint("LEFT", 0, 0)
			else
				cF:SetPoint("LEFT", W.crestFrames[i - 1], "RIGHT", SLOT_GAP, 0)
			end
			cF:SetBackdrop(BACKDROP_ROUNDED)
			cF:SetBackdropColor(0, 0, 0, 0.5)
			cF:SetBackdropBorderColor(C_BORDER[1], C_BORDER[2], C_BORDER[3], C_BORDER[4])
			cF:EnableMouse(true)

			local ic = cF:CreateTexture(nil, "OVERLAY")
			ic:SetSize(25, 25)
			ic:SetPoint("LEFT", 5, 0)
			ic:SetTexCoord(0.08, 0.92, 0.08, 0.92)
			ic:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")

			local tx = MakeFS(cF, FS_LABEL, "THINOUTLINE")
			tx:SetPoint("CENTER", cF, "CENTER", 5, 0)
			tx:SetText("0")

			cF.tierLabel = (tier.kind == "纹章") and (tier.label .. "迷雾纹章") or tier.label
			cF:SetScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				local id = self.currencyID or 0
				if id > 0 then
					GameTooltip:SetCurrencyByID(id)
				elseif (self.itemID or 0) > 0 then
					GameTooltip:SetItemByID(self.itemID)
				else
					GameTooltip:SetText(self.tierLabel, 1, 1, 1)
					GameTooltip:AddLine("尚未获取到该货币", 0.8, 0.8, 0.8)
				end
				GameTooltip:Show()
			end)
			cF:SetScript("OnLeave", function() GameTooltip_Hide() end)

			W.crestFrames[i], W.crestIcons[i], W.crestTexts[i] = cF, ic, tx
		end

		panel:RegisterEvent("CHALLENGE_MODE_COMPLETED")
		panel:RegisterEvent("CHALLENGE_MODE_MAPS_UPDATE")
		panel:RegisterEvent("PLAYER_ENTERING_WORLD")
		-- 底栏物品类格子：背包/物品信息/货币变化时刷新，避免要重开面板才显示
		panel:RegisterEvent("BAG_UPDATE_DELAYED")
		panel:RegisterEvent("GET_ITEM_INFO_RECEIVED")
		panel:RegisterEvent("CURRENCY_DISPLAY_UPDATE")
		panel:SetScript("OnEvent", function(self, event)
			if event == "BAG_UPDATE_DELAYED" or event == "GET_ITEM_INFO_RECEIVED" or event == "CURRENCY_DISPLAY_UPDATE" then
				if panel:IsShown() and RefreshCrestBar then RefreshCrestBar() end
				return
			end
			local delay = (event == "CHALLENGE_MODE_COMPLETED") and 1 or 0.2
			C_Timer.After(delay, function()
				UpdatePanel()
			end)
		end)

		panel:Hide()

		return panel
	end

	--=================== 角色数据采集 / 渲染 ===================
	function CurrentCharKey()
		return CharKey(UnitName("player"), GetRealmName() or "")
	end

	-- 晦暗虚空核心（货币）/ 潮汐火花（物品 274476）
		local TIDAL_SPARK_ID = 274476
		local CORE_CURRENCY_ID = 3418

		local function FindCurrencyByName(wantName)
			if not (C_CurrencyInfo and C_CurrencyInfo.GetCurrencyListSize) then return nil end
			local size = C_CurrencyInfo.GetCurrencyListSize() or 0
			for i = 1, size do
				local info = C_CurrencyInfo.GetCurrencyListInfo(i)
				if info and not info.isHeader and info.name == wantName then
					return info.currencyID, info.iconFileID, info.quantity
				end
			end
			return nil
		end

		local function GetItemIconByID(itemID)
			if C_Item and C_Item.GetItemIconByID then
				local icon = C_Item.GetItemIconByID(itemID)
				if icon then return icon end
			end
			if GetItemIcon then
				local icon = GetItemIcon(itemID)
				if icon then return icon end
			end
			return "Interface\\Icons\\INV_Misc_QuestionMark"
		end

		-- 实时读取两格货币/物品（当前角色用，存档角色读存档值）
		local function BuildCurrencySlots()
			local slots = {}

			-- 晦暗虚空核心：优先按货币 ID，取不到再按名字
			local coreID, coreIcon, coreQty
			pcall(function()
				local info = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo and C_CurrencyInfo.GetCurrencyInfo(CORE_CURRENCY_ID)
				-- 用名字再校验一次，防止 ID 对不上时显示成别的货币
				if info and info.iconFileID and info.iconFileID > 0 and info.name
					and (info.name:find("虚空") or info.name:find("核心")) then
					coreID, coreIcon, coreQty = CORE_CURRENCY_ID, info.iconFileID, info.quantity
				end
			end)
			if not coreID then
				pcall(function() coreID, coreIcon, coreQty = FindCurrencyByName("晦暗虚空核心") end)
			end
			slots[1] = {
				name = "晦暗虚空核心",
				id = coreID,
				icon = coreIcon or "Interface\\Icons\\INV_Misc_QuestionMark",
				text = tostring(coreQty or 0),
			}

			local qty, icon = 0, nil
			pcall(function() qty = GetItemCount(TIDAL_SPARK_ID) or 0 end)
			if qty == 0 and C_Item and C_Item.GetItemCount then
				pcall(function() qty = C_Item.GetItemCount(TIDAL_SPARK_ID) or 0 end)
			end
			pcall(function() icon = GetItemIconByID(TIDAL_SPARK_ID) end)
			slots[2] = {
				name = "潮汐火花",
				itemID = TIDAL_SPARK_ID,
				icon = icon or "Interface\\Icons\\INV_Misc_QuestionMark",
				text = tostring(qty or 0),
			}

			return slots
		end

		-- 实时读取底栏各格（货币优先，取不到按名字找背包物品）
		local function BuildCrestSlots()
			local list = {}
			for i, tier in ipairs(CREST_TIERS) do
				local id = ResolveCrestID(tier)
				local icon, qty, itemID
				if id and id > 0 then
					pcall(function()
						local info = C_CurrencyInfo.GetCurrencyInfo(id)
						if info then
							icon = info.iconFileID
							qty = info.quantity or 0
						end
					end)
				elseif tier.item then
					-- 已知物品 ID（如毒疫法力涌流）
					itemID = tier.item
					pcall(function() qty = GetItemCount(itemID) or 0 end)
					if (qty or 0) == 0 and C_Item and C_Item.GetItemCount then
						pcall(function() qty = C_Item.GetItemCount(itemID) or 0 end)
					end
					pcall(function() icon = GetItemIconByID(itemID) end)
					-- 物品信息还没缓存时先触发加载，等 GET_ITEM_INFO_RECEIVED 再刷新
					if not icon and C_Item and C_Item.RequestLoadItemDataByID then
						pcall(C_Item.RequestLoadItemDataByID, itemID)
					end
				else
					icon, qty, itemID = FindBagItemByName(tier.label)
				end
				-- 兜底图标（直接用文件 ID，不走物品缓存，避免显示问号）
				if not icon and tier.iconID then icon = tier.iconID end
				list[i] = {
					label = tier.label,
					id = id,
					itemID = itemID,
					icon = icon,
					text = tostring(qty or 0),
				}
			end
			return list
		end

		-- 实时读取当前角色钥石
		local function BuildKeystoneInfo()
			local mapID, level = 0, 0
			pcall(function()
				if C_MythicPlus.GetOwnedKeystoneLevel then level = C_MythicPlus.GetOwnedKeystoneLevel() or 0 end
				if C_MythicPlus.GetOwnedKeystoneChallengeMapID then mapID = C_MythicPlus.GetOwnedKeystoneChallengeMapID() or 0 end
			end)
			-- 图标一并存快照，换号查看时才能和本角色看到的一样
			if level > 0 and mapID > 0 then
				return { mapID = mapID, level = level, icon = GetKeystoneIcon() }
			end
			return { mapID = mapID, level = level }
		end

		-- 只重画底栏那 6 格，给背包/物品信息变化时用
		RefreshCrestBar = function()
			if not (W.crestFrames and W.crestFrames[1]) then return end
			local crests = W.viewIsLive and BuildCrestSlots() or ((W.viewData and W.viewData.crests) or {})
			for i = 1, #CREST_TIERS do
				local c = crests[i]
				local frame, icon, text = W.crestFrames[i], W.crestIcons[i], W.crestTexts[i]
				if c then
					frame.currencyID = (c.id and c.id > 0) and c.id or nil
					frame.itemID = (c.itemID and c.itemID > 0) and c.itemID or nil
					icon:SetTexture(c.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
					text:SetText(c.text or "0")
				else
					icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
					text:SetText("-")
				end
			end
		end

	function CollectCharacterData()
		local data = {}
		local name, realm = UnitName("player"), GetRealmName() or ""
		local _, classFile = UnitClass("player")

		data.key = CharKey(name, realm)
		data.name = name
		data.realm = realm
		data.class = classFile
		data.savedAt = time()
		data.schema = 2

		local tal = GetTalentData()
		data.specName = tal.specName
		data.specIcon = tal.specIcon
		data.heroName = tal.heroName
		data.race = UnitRace("player") or "未知种族"

		local ilvl = 0
		if C_PaperDollInfo and C_PaperDollInfo.GetInspectItemLevel then
			local ok, lv = pcall(C_PaperDollInfo.GetInspectItemLevel, "player")
			if ok and lv and lv > 0 then ilvl = lv end
		end
		if ilvl <= 0 and GetAverageItemLevel then
			local ok, _, avg = pcall(GetAverageItemLevel)
			if ok and avg and avg > 0 then ilvl = avg end
		end
		data.ilvl = ilvl
		data.level = UnitLevel("player") or 0
		data.guild = GetGuildInfo("player")

		data.currencies = BuildCurrencySlots()

		data.score = C_ChallengeMode.GetOverallDungeonScore() or 0

		local summary = { s_tot = 0, s_tim = 0, s_ovr = 0, w_tot = 0, w_tim = 0, w_ovr = 0, minMax = 99 }
		local dData = {}
		local sRuns = C_MythicPlus.GetRunHistory(true, true, true) or {}
		local wRuns = C_MythicPlus.GetRunHistory(false, true, true) or {}

		local function Process(runs, prefix)
			for _, run in ipairs(runs) do
				local _, _, tl = C_ChallengeMode.GetMapUIInfo(run.mapChallengeModeID)
				local isTimed = (run.durationSec or 0) > 0 and tl and tl > 0 and run.durationSec <= tl
				if not dData[run.mapChallengeModeID] then
					dData[run.mapChallengeModeID] = { s_tot = 0, s_tim = 0, s_ovr = 0, w_tot = 0, w_tim = 0, w_ovr = 0 }
				end
				local d = dData[run.mapChallengeModeID]
				d[prefix .. "_tot"] = d[prefix .. "_tot"] + 1
				summary[prefix .. "_tot"] = summary[prefix .. "_tot"] + 1
				if isTimed then
					d[prefix .. "_tim"] = d[prefix .. "_tim"] + 1
					summary[prefix .. "_tim"] = summary[prefix .. "_tim"] + 1
				else
					d[prefix .. "_ovr"] = d[prefix .. "_ovr"] + 1
					summary[prefix .. "_ovr"] = summary[prefix .. "_ovr"] + 1
				end
			end
		end

		Process(sRuns, "s")
		Process(wRuns, "w")

		data.dungeons = {}
		for i, mapID in ipairs(C_ChallengeMode.GetMapTable() or {}) do
			local d = dData[mapID] or EMPTY_STAT
			local inTime, overTime
			if C_MythicPlus.GetSeasonBestForMap then
				inTime, overTime = C_MythicPlus.GetSeasonBestForMap(mapID)
			end
			local best = inTime or overTime
			local bestLevel = (best and (best.level or 0)) or 0
			if bestLevel < summary.minMax then summary.minMax = bestLevel end
			data.dungeons[i] = {
				mapID = mapID,
				bestLevel = bestLevel,
				bestScore = (best and (best.dungeonScore or best.mapScore or 0)) or 0,
				s_tot = d.s_tot or 0, s_tim = d.s_tim or 0, s_ovr = d.s_ovr or 0,
				w_tot = d.w_tot or 0, w_tim = d.w_tim or 0, w_ovr = d.w_ovr or 0,
			}
		end
		data.summary = summary

		local maxKey = 0
		for _, pair in ipairs(KEYSTONE_ACHIEVEMENTS) do
			if select(13, GetAchievementInfo(pair[1])) then
				maxKey = pair[2]
				break
			end
		end
		data.maxKey = maxKey

		data.crests = BuildCrestSlots()
		data.keystone = BuildKeystoneInfo()

		table.sort(wRuns, function(a, b) return (a.level or 0) > (b.level or 0) end)

		data.slots = {}
		for i, index in ipairs({ 1, 4, 8 }) do
			local run = wRuns[index]
			if run then
				local ilvl, info = GetLootInfo(run.level)
				data.slots[i] = { ilvl = ilvl, rank = info }
			else
				data.slots[i] = { ilvl = "-", rank = "未达成" }
			end
		end

		data.weekRuns = {}
		for i = 1, 8 do
			local run = wRuns[i]
			if run then
				data.weekRuns[i] = {
					mapID = run.mapChallengeModeID,
					level = run.level or 0,
					reward = C_MythicPlus.GetRewardLevelFromKeystoneLevel(run.level or 0) or 0,
				}
			end
		end

		data.seasonRuns = {}
		for i, run in ipairs(sRuns) do
			local _, _, tl = C_ChallengeMode.GetMapUIInfo(run.mapChallengeModeID)
			local dur = run.durationSec or 0
			local ct = run.completionTime or run.completionDate
			data.seasonRuns[i] = {
				mapID = run.mapChallengeModeID,
				level = run.level or 0,
				durationSec = dur,
				timeLimit = tl or 0,
				t = (type(ct) == "number") and ct or 0,
				tt = (type(ct) == "table") and ct or nil,
			}
		end

		return data
	end

	-- 把当前角色数据写入存档（供其他角色查看）
	-- 数据是否采集完整（专精/装等/饰品都要有）
	local function IsDataComplete(d)
		return d ~= nil
			and (d.ilvl or 0) > 0
			and d.specName ~= nil and d.specName ~= " " and d.specName ~= ""
	end

	SaveSnapshot = function(attempt)
		attempt = attempt or 1
		local key = CurrentCharKey()
		RecordCharacter()
		local rec = charDB[key]
		if not rec then return end
		local ok, data = pcall(CollectCharacterData)
		if not ok or not data then
			return
		end
		data.isLive = nil
		local complete = IsDataComplete(data)
		-- 数据不全时不覆盖已有的完整存档；首次存档则先存着
		if complete or not rec.data then
			rec.data = data
		end
		-- 刚登录/刚进战斗时角色信息还没就绪，延迟重试
		if not complete and attempt < 5 then
			C_Timer.After(5, function() SaveSnapshot(attempt + 1) end)
		end
	end

	local function RenderPanel(data, isLive)
		if not (W.score and data) then return end

		local cc = (RAID_CLASS_COLORS and RAID_CLASS_COLORS[data.class]) or { r = 1, g = 1, b = 1 }
		local score = data.score or 0

		W.score:SetText(score)
		local scoreColor = C_ChallengeMode.GetDungeonScoreRarityColor(score)
		if scoreColor then W.score:SetTextColor(scoreColor.r, scoreColor.g, scoreColor.b) end

		W.name:SetText((data.name or "") .. (isLive and "" or "  |cff808080(存档)|r"))
		W.name:SetTextColor(cc.r, cc.g, cc.b)
		W.avatar:SetBackdropBorderColor(cc.r, cc.g, cc.b, 1)
		W.ilvlFrame:SetBackdropBorderColor(cc.r, cc.g, cc.b, 1)

		if isLive then
			W.model:Show()
			W.model:SetUnit("player")
			if W.avatarIcon then W.avatarIcon:Hide() end
		else
			W.model:Hide()
			if not W.avatarIcon then
				W.avatarIcon = W.avatar:CreateTexture(nil, "ARTWORK")
				W.avatarIcon:SetPoint("TOPLEFT", 4, -4)
				W.avatarIcon:SetPoint("BOTTOMRIGHT", -4, 4)
				W.avatarIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
			end
			W.avatarIcon:Show()
			W.avatarIcon:SetTexture("Interface\\Icons\\ClassIcon_" .. tostring(data.class or "WARRIOR"))
		end

		W.specIcon:SetTexture(data.specIcon or "Interface\\Icons\\INV_Misc_QuestionMark")
		local heroPart = (data.heroName and data.heroName ~= " ") and format(" · |cFFFFD100%s|r", data.heroName) or ""
		W.info:SetText(format("%s · %s%s", data.race or "", data.specName or "", heroPart))
		W.ilvl:SetText((data.ilvl or 0) > 0 and format("%.1f", data.ilvl) or "-")

		local function ShowCurrency(c, frame, ic, tx)
			if c then
				ic:SetTexture(c.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
				tx:SetText(c.text or "0")
				tx:SetTextColor(1, 1, 1)
				frame.currencyID = c.id
				frame.itemID = c.itemID
				frame.currencyName = c.name
			else
				ic:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
				tx:SetText("0")
				tx:SetTextColor(0.5, 0.5, 0.5)
				frame.currencyID = nil
				frame.itemID = nil
			end
		end

		-- 当前角色始终读实时数量，存档角色读快照
		local curs = isLive and BuildCurrencySlots() or (data.currencies or {})
		ShowCurrency(curs[1] or { name = "晦暗虚空核心" }, W.K1, W.K1I, W.K1T)
		ShowCurrency(curs[2] or { name = "潮汐火花", itemID = TIDAL_SPARK_ID, text = "0" }, W.K2, W.K2I, W.K2T)

		for i = 1, 8 do
			local row = W.rows[i]
			local d = data.dungeons and data.dungeons[i]
			if row then
				if d then
					row:Show()
					local name, _, _, tex = C_ChallengeMode.GetMapUIInfo(d.mapID)
					row.icon:SetTexture(tex)
					row.name:SetText(name or "??")
					row.max:SetText("+" .. (d.bestLevel or 0))
					row.pts:SetText(format("%.0f", d.bestScore or 0))
					local lCol = C_ChallengeMode.GetKeystoneLevelRarityColor(d.bestLevel or 0)
					local sCol = C_ChallengeMode.GetSpecificDungeonScoreRarityColor(d.bestScore or 0)
					if lCol then row.max:SetTextColor(lCol.r, lCol.g, lCol.b) end
					if sCol then row.pts:SetTextColor(sCol.r, sCol.g, sCol.b) end
					row.s_total:SetText(d.s_tot or 0)
					row.s_timed:SetText(d.s_tim or 0)
					row.s_over:SetText(d.s_ovr or 0)
					row.w_total:SetText(d.w_tot or 0)
					row.w_timed:SetText(d.w_tim or 0)
					row.w_over:SetText(d.w_ovr or 0)
				else
					row:Hide()
				end
			end
		end

		local sum = data.summary or EMPTY_STAT
		local rowSum = W.rows[9]
		if rowSum then
			-- 统计汇总的「最高层」= 本赛季限时完成的最高层数
			local bestTimedLv = 0
			for _, run in ipairs(data.seasonRuns or {}) do
				local dur = run.durationSec or 0
				local tl = run.timeLimit or 0
				if dur > 0 and tl > 0 and dur <= tl and (run.level or 0) > bestTimedLv then
					bestTimedLv = run.level
				end
			end
			if bestTimedLv == 0 then
				-- 兜底：没有逐条记录时取八本里的最高层
				for _, d in ipairs(data.dungeons or {}) do
					if (d.bestLevel or 0) > bestTimedLv then bestTimedLv = d.bestLevel end
				end
			end
			rowSum:Show()
			rowSum.icon:SetTexture("Interface\\Icons\\INV_Misc_Book_09")
			rowSum.name:SetText("|cff00d9ff统计汇总|r")
			rowSum.max:SetText(bestTimedLv)
			local lvCol = C_ChallengeMode.GetKeystoneLevelRarityColor(bestTimedLv)
			if lvCol then
				rowSum.max:SetTextColor(lvCol.r, lvCol.g, lvCol.b)
			else
				rowSum.max:SetTextColor(1, 1, 1)
			end
			-- 评分汇总 = 赛季总评分（与游戏内「史诗钥石评分」一致）
			local sumScore = score
			if not sumScore or sumScore <= 0 then
				sumScore = 0
				for _, d in ipairs(data.dungeons or {}) do
					sumScore = sumScore + (d.bestScore or 0)
				end
			end
			rowSum.pts:SetText(format("%.0f", sumScore))
			local scoreCol = C_ChallengeMode.GetDungeonScoreRarityColor(sumScore)
			if scoreCol then rowSum.pts:SetTextColor(scoreCol.r, scoreCol.g, scoreCol.b) end
			rowSum.s_total:SetText(sum.s_tot or 0)
			rowSum.s_timed:SetText(sum.s_tim or 0)
			rowSum.s_over:SetText(sum.s_ovr or 0)
			rowSum.w_total:SetText(sum.w_tot or 0)
			rowSum.w_timed:SetText(sum.w_tim or 0)
			rowSum.w_over:SetText(sum.w_ovr or 0)
		end

		local pct, rankNum = CalculateRank(score)
		if score > 0 then
			W.pct:SetText(format("前 %.2f%%", pct))
			W.rankText:SetText(format("第 %s 名", FormatRank(rankNum)))
		else
			W.pct:SetText("|cff9d9d9d本赛季未上榜|r")
			W.rankText:SetText("")
		end

		local target
		for _, label in ipairs(MILESTONES) do
			local milestonePct = tonumber((label:gsub("%%", "")))
			if pct > milestonePct then
				for _, entry in ipairs(RANK_TABLE) do
					if entry.label == label then
						target = entry
						break
					end
				end
				if target then break end
			end
		end

		if target then
			W.next:SetText(format("距离前 |cFFFFFFFF%s|r 还差 |cFF00FF00%.1f|r 分", target.label, target.score - score))
		else
			W.next:SetText("|cFFFFD100恭喜你 已经是称号玩家!|r")
		end

		local realVal = math.max(0, math.min(100, 100 - pct))
		W.bar:SetMinMaxValues(0, 100)
		W.bar:SetValue(realVal)
		W.bar:SetStatusBarColor(cc.r, cc.g, cc.b)
		W.barText:SetText(format("%.2f%%", realVal))

		-- 坚韧等级 = 八本全部限时达到的最低层数；最高层 = 八本里最高的限时层数
		local resilientLv, highestLv, allDone = 99, 0, true
		for _, d in ipairs(data.dungeons or {}) do
			local lv = d.bestLevel or 0
			if lv <= 0 then
				allDone = false
			else
				if lv < resilientLv then resilientLv = lv end
				if lv > highestLv then highestLv = lv end
			end
		end
		if not allDone or resilientLv == 99 then resilientLv = 0 end

		-- 坚韧等级最低从 12 层起，11 层及以下不算坚韧
		if resilientLv >= 12 then
			W.maxKey:SetText(resilientLv)
			local keyColor = C_ChallengeMode.GetKeystoneLevelRarityColor(resilientLv)
			if keyColor then W.maxKey:SetTextColor(keyColor.r, keyColor.g, keyColor.b) end
		else
			W.maxKey:SetText("无")
			W.maxKey:SetTextColor(0.55, 0.55, 0.55)
		end

		W.seasonRuns:SetText(sum.s_tot or 0)

		-- 钥石：当前角色实时读，存档角色读快照
		local ks = isLive and BuildKeystoneInfo() or (data.keystone or {})
		W.keystoneIcon:Show()
		W.keystoneText:ClearAllPoints()
		W.keystoneText:SetPoint("LEFT", W.keystoneIcon, "RIGHT", 8, 0)
		if ks and (ks.level or 0) > 0 and (ks.mapID or 0) > 0 then
			local mapName = select(1, C_ChallengeMode.GetMapUIInfo(ks.mapID))
			local r, g, b = KeystoneColor(ks.level)
			W.keystoneIcon:SetTexture(ks.icon or GetKeystoneIcon())
			W.keystoneText:SetText(format("[钥石：%s（%d）]", mapName or "未知副本", ks.level))
			W.keystoneText:SetTextColor(r, g, b)
			W.keystoneGroup.ksName, W.keystoneGroup.ksLevel = mapName, ks.level
		else
			W.keystoneIcon:SetTexture(KEYSTONE_ICON)
			W.keystoneText:SetText(isLive and "[钥石：本周暂无]" or "[钥石：无记录]")
			W.keystoneText:SetTextColor(0.62, 0.62, 0.62)
			W.keystoneGroup.ksName, W.keystoneGroup.ksLevel = nil, nil
		end
		-- 底框宽度跟着文字走，避免框比内容长
		local ksW = (W.keystoneText:GetStringWidth() or 200) + 28 + 4 + 8 + 12
		W.keystoneGroup:SetWidth(math.max(180, math.min(340, ksW)))

		-- 底栏纹章 / 货币：当前角色实时读，存档角色读快照
		W.viewIsLive, W.viewData = isLive, data
		RefreshCrestBar()

		for i = 1, 3 do
			local slot = data.slots and data.slots[i]
			if slot then
				W.slots[i].ilvl:SetText(slot.ilvl or "-")
				W.slots[i].rank:SetText(slot.rank or "未达成")
			else
				W.slots[i].ilvl:SetText("-")
				W.slots[i].rank:SetText("未达成")
			end
		end

		for i = 1, 8 do
			local run = data.weekRuns and data.weekRuns[i]
			local row = W.runRows[i]
			if row.highlight then
				if run then
					row.highlight:Show()
					row.highlight:SetColorTexture(cc.r, cc.g, cc.b, 0.12)
				else
					row.highlight:Hide()
				end
			end
			if run then
				row:Show()
				local name, _, _, tex = C_ChallengeMode.GetMapUIInfo(run.mapID)
				local lCol = C_ChallengeMode.GetKeystoneLevelRarityColor(run.level or 0)
				row.icon:SetTexture(tex)
				row.text:SetText(format("%s (%d)", name or "??", run.level or 0))
				if lCol then row.text:SetTextColor(lCol.r, lCol.g, lCol.b) else row.text:SetTextColor(1, 1, 1) end
				row.ilvl:SetText((run.reward or 0) > 0 and run.reward or "")
			else
				row.icon:SetTexture(nil)
				row.text:SetText("-")
				row.ilvl:SetText("")
			end
		end
	end

	UpdatePanel = function()
		if not panel or not panel:IsShown() then return end

		local curKey = CurrentCharKey()
		local data, isLive = nil, false

		if viewingKey and viewingKey ~= curKey then
			local rec = charDB[viewingKey]
			data = rec and rec.data
			if not data then
				viewingKey = nil
			end
		end

		if not data then
			local ok, d = pcall(CollectCharacterData)
			if ok and d then
				data = d
				data.isLive = true
				isLive = true
				viewingKey = nil
				local rec = charDB[curKey]
				if rec and (IsDataComplete(d) or not rec.data) then
					rec.data = d
				end
			else
				-- 采集失败：先用已有存档兜底，并把错误打印一次便于排查
				local rec = charDB[curKey]
				if rec and rec.data then
					data = rec.data
					isLive = false
				end
				if not LNuiMythicErrorShown then
					LNuiMythicErrorShown = true
					print("|cffffd100LNui|r 大米面板采集出错：" .. tostring(d))
				end
				if not data then return end
			end
		end

		RenderPanel(data, isLive)
	end

	--=================== 本赛季详细记录窗口 ===================
	local detail, D = nil, {}

	local function BuildDetail()
		if detail then return detail end

		detail = CreateFrame("Frame", "LNuiMythicRecordsFrame", UIParent, "BackdropTemplate")
		detail:SetSize(720, 560)
		detail:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
		detail:SetFrameStrata("DIALOG")
		detail:SetFrameLevel(60)
		detail:SetToplevel(true)
		detail:SetClampedToScreen(true)
		detail:SetMovable(true)
		detail:EnableMouse(true)
		detail:RegisterForDrag("LeftButton")
		detail:SetScript("OnDragStart", detail.StartMoving)
		detail:SetScript("OnDragStop", detail.StopMovingOrSizing)
		detail:SetBackdrop(BACKDROP_ROUNDED)
		detail:SetBackdropColor(C_BG[1], C_BG[2], C_BG[3], C_BG[4])
		detail:SetBackdropBorderColor(0, 0, 0, 0.8)

		tinsert(UISpecialFrames, "LNuiMythicRecordsFrame")

		local close = CreateFrame("Button", "LNuiMythicRecordsCloseBtn", detail, "UIPanelCloseButton")
		close:SetPoint("TOPRIGHT", -2, -2)
		close:SetScript("OnClick", function() detail:Hide() end)

		local title = MakeFS(detail, FS_ROW, "THINOUTLINE")
		title:SetPoint("TOPLEFT", 20, -16)
		title:SetTextColor(1, 0.82, 0)
		title:SetText("本赛季 详细记录")

		local summary = MakeFS(detail, FS_CAPTION, "THINOUTLINE")
		summary:SetPoint("TOPRIGHT", -40, -20)
		SetColor(summary, C_SUB)
		detail.summary = summary

		-- 表头
		local headBar = CreateFrame("Frame", nil, detail, "BackdropTemplate")
		headBar:SetPoint("TOPLEFT", 16, -46)
		headBar:SetPoint("TOPRIGHT", -34, -46)
		headBar:SetHeight(30)
		headBar:SetBackdrop(BACKDROP_ROUNDED)
		headBar:SetBackdropColor(1, 1, 1, 0.05)
		headBar:SetBackdropBorderColor(0, 0, 0, 0)

		local COLS = {
			{ text = "副本", x = 6, width = 200, justify = "LEFT" },
			{ text = "层数", x = 226, width = 60, justify = "CENTER" },
			{ text = "用时", x = 298, width = 80, justify = "CENTER" },
			{ text = "限时", x = 386, width = 80, justify = "CENTER" },
			{ text = "结果", x = 474, width = 60, justify = "CENTER" },
			{ text = "完成时间", x = 548, width = 110, justify = "RIGHT" },
		}

		for _, col in ipairs(COLS) do
			local fs = MakeFS(headBar, FS_SMALL, "OUTLINE")
			fs:SetPoint("LEFT", col.x, 0)
			fs:SetWidth(col.width)
			fs:SetJustifyH(col.justify)
			SetColor(fs, C_SUB)
			fs:SetText(col.text)
		end

		local scroll = CreateFrame("ScrollFrame", nil, detail, "UIPanelScrollFrameTemplate")
		scroll:SetPoint("TOPLEFT", 16, -76)
		scroll:SetPoint("BOTTOMRIGHT", -34, 44)

		local child = CreateFrame("Frame", nil, scroll)
		child:SetSize(660, 1)
		scroll:SetScrollChild(child)
		detail.scroll = scroll
		detail.child = child

		local barBG = scroll.ScrollBar
		if barBG then
			barBG:ClearAllPoints()
			barBG:SetPoint("TOPLEFT", scroll, "TOPRIGHT", 2, -16)
			barBG:SetPoint("BOTTOMLEFT", scroll, "BOTTOMRIGHT", 2, 16)
		end

		-- 行池
		detail.rows = {}
		local function EnsureRow(index)
			local row = detail.rows[index]
			if row then return row end

			row = CreateFrame("Frame", nil, child)
			row:SetSize(660, 30)
			row:SetPoint("TOPLEFT", 0, -(index - 1) * 30)

			row.bg = row:CreateTexture(nil, "BACKGROUND")
			row.bg:SetAllPoints()
			row.bg:SetColorTexture(1, 1, 1, (index % 2 == 0) and 0.03 or 0)

			row.icon = row:CreateTexture(nil, "ARTWORK")
			row.icon:SetSize(24, 24)
			row.icon:SetPoint("LEFT", 4, 0)
			row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

			local function Cell(col, size, color)
				local fs = MakeFS(row, size or FS_CAPTION, "OUTLINE")
				fs:SetPoint("LEFT", col.x + ((col.x == 6) and 32 or 0), 0)
				fs:SetWidth(col.width - ((col.x == 6) and 32 or 0))
				fs:SetJustifyH(col.justify)
				if color then SetColor(fs, color) end
				return fs
			end

			row.name = Cell(COLS[1], FS_COLUMN)
			row.level = Cell(COLS[2], FS_COLUMN)
			row.time = Cell(COLS[3], FS_SMALL)
			row.limit = Cell(COLS[4], FS_SMALL, C_SUB)
			row.result = Cell(COLS[5], FS_SMALL)
			row.date = Cell(COLS[6], FS_SMALL, C_SUB)

			detail.rows[index] = row
			return row
		end
		detail.EnsureRow = EnsureRow

		detail:Hide()
		return detail
	end

	local function FormatDuration(sec)
		sec = math.floor(sec or 0)
		return format("%d:%02d", math.floor(sec / 60), sec % 60)
	end

	-- 完成时间兼容：可能是时间戳，也可能是拆解后的时间表
	local function RunTimeValue(run)
		local ct = run and (run.completionTime or run.completionDate)
		if type(ct) == "number" then return ct end
		if type(ct) == "table" and ct.year then
			return ct.year * 100000000 + (ct.month or 0) * 1000000 + (ct.monthDay or 0) * 10000
				+ (ct.hour or 0) * 100 + (ct.minute or 0)
		end
		return 0
	end

	local function UpdateDetail()
		if not detail or not detail:IsShown() then return end

		local runs
		if viewingKey and viewingKey ~= CurrentCharKey() then
			-- 查看存档角色：用快照里的赛季记录
			local rec = charDB[viewingKey]
			local snap = rec and rec.data
			runs = {}
			if snap and snap.seasonRuns then
				for _, r in ipairs(snap.seasonRuns) do
					runs[#runs + 1] = {
						mapChallengeModeID = r.mapID,
						level = r.level,
						durationSec = r.durationSec,
						completionTime = (r.t and r.t > 0) and r.t or r.tt,
					}
				end
			end
		else
			runs = C_MythicPlus.GetRunHistory(true, true, true) or {}
		end

		table.sort(runs, function(a, b)
			local ta, tb = RunTimeValue(a), RunTimeValue(b)
			if ta == tb then
				return (a.level or 0) > (b.level or 0)
			end
			return ta > tb
		end)

		local timed, overtime = 0, 0
		local limit = 300

		for i = 1, math.min(#runs, limit) do
			local run = runs[i]
			local row = detail.EnsureRow(i)
			row:Show()

			local name, _, timeLimit, tex = C_ChallengeMode.GetMapUIInfo(run.mapChallengeModeID)
			local isTimed = (run.durationSec or 0) > 0 and timeLimit and timeLimit > 0 and run.durationSec <= timeLimit
			if isTimed then timed = timed + 1 else overtime = overtime + 1 end

			row.icon:SetTexture(tex)
			row.name:SetText(name or "??")
			row.level:SetText("+" .. (run.level or 0))
			local lCol = C_ChallengeMode.GetKeystoneLevelRarityColor(run.level or 0)
			if lCol then
				row.level:SetTextColor(lCol.r, lCol.g, lCol.b)
				row.name:SetTextColor(lCol.r, lCol.g, lCol.b)
			end

			row.time:SetText(FormatDuration(run.durationSec))
			row.limit:SetText(timeLimit and FormatDuration(timeLimit) or "-")
			row.result:SetText(isTimed and "限时" or "超时")
			SetColor(row.result, isTimed and C_SUCCESS or C_DANGER)
			local ct = run.completionTime or run.completionDate
			if type(ct) == "number" then
				row.date:SetText(date("%m-%d %H:%M", ct))
			elseif type(ct) == "table" and ct.year then
				row.date:SetText(format("%02d-%02d %02d:%02d", ct.month or 0, ct.monthDay or 0, ct.hour or 0, ct.minute or 0))
			else
				row.date:SetText("-")
			end
		end

		for i = math.min(#runs, limit) + 1, #detail.rows do
			detail.rows[i]:Hide()
		end

		detail.child:SetHeight(math.max(1, math.min(#runs, limit) * 30))
		detail.summary:SetText(format("共 %d 次 · 限时 %d · 超时 %d", #runs, timed, overtime))

		if #runs == 0 then
			if not detail.empty then
				detail.empty = MakeFS(detail, FS_LABEL, "OUTLINE")
				detail.empty:SetPoint("CENTER", detail.scroll, "CENTER", 0, 0)
				detail.empty:SetWidth(400)
				detail.empty:SetJustifyH("CENTER")
				SetColor(detail.empty, C_SUB)
			end
			detail.empty:SetText("本赛季暂无大秘境记录")
			detail.empty:Show()
		elseif detail.empty then
			detail.empty:Hide()
		end
	end

	function ToggleDetail()
		BuildDetail()
		if detail:IsShown() then
			detail:Hide()
		else
			detail:Show()
			UpdateDetail()
		end
	end

	--=================== 开关 ===================
	local function TogglePanel()
		if U1GetCfgValue and not U1GetCfgValue(addonName, "MythicScore") then
			print("|cffffd100LNui|r 史诗钥石界面增强已在设置中关闭")
			return
		end
		BuildPanel()
		if panel:IsShown() then
			panel:Hide()
		else
			panel:Show()
			-- 只在打开面板时保存/刷新当前角色数据
			BindCharDB()
			SaveSnapshot()
			UpdatePanel()
		end
	end

	-- LOGO 黄色光晕（呼吸式闪烁，参考 !!!163UI!!! 的 Atramedes 光圈）
	local function AddLogoGlow(btn)
		if btn.glow then return end

		-- 外层扩散晕（更大更淡）
		local halo = btn:CreateTexture(nil, "BACKGROUND")
		halo:SetTexture("Interface\\UnitPowerBarAlt\\Atramedes_Circular_Flash")
		halo:SetBlendMode("ADD")
		halo:SetVertexColor(1, 0.8, 0.1)
		halo:SetPoint("TOPLEFT", -22, 22)
		halo:SetPoint("BOTTOMRIGHT", 22, -22)
		halo:SetAlpha(0.2)
		btn.halo = halo

		-- 内层亮圈
		local glow = btn:CreateTexture(nil, "BACKGROUND")
		glow:SetTexture("Interface\\UnitPowerBarAlt\\Atramedes_Circular_Flash")
		glow:SetBlendMode("ADD")
		glow:SetVertexColor(1, 0.85, 0.2)
		glow:SetPoint("TOPLEFT", -10, 10)
		glow:SetPoint("BOTTOMRIGHT", 10, -10)
		glow:SetAlpha(0.35)
		btn.glow = glow

		local function Pulse(tex, from, to)
			local ag = tex:CreateAnimationGroup()
			ag:SetLooping("BOUNCE")
			local a = ag:CreateAnimation("Alpha")
			a:SetFromAlpha(from)
			a:SetToAlpha(to)
			a:SetDuration(1.3)
			a:SetSmoothing("IN_OUT")
			ag:Play()
		end

		Pulse(glow, 0.35, 1)
		Pulse(halo, 0.12, 0.55)
	end

	-- 「大秘境」按钮：摆在侧栏「本周低保记录」上方
	CoreDependCall("Blizzard_ChallengesUI", function()
		if U1GetCfgValue and not U1GetCfgValue(addonName, "MythicScore") then return end
		if not ChallengesFrame then return end

		local btn = _G.LNuiMPStatsButton
		if btn then return end

		local side = _G.MyMythicPlusDisplay
		if side then
			btn = CreateFrame("Button", "LNuiMPStatsButton", side)
			btn:SetSize(46, 46)
			btn:SetPoint("TOP", side, "TOP", 0, -6)
			btn:SetFrameLevel(side:GetFrameLevel() + 5)
			btn:SetNormalTexture("Interface\\AddOns\\LNui\\Media\\ExVault.png")
			local tex = btn:GetNormalTexture()
			tex:SetTexCoord(0.04, 0.96, 0.04, 0.96)
			tex:SetVertexColor(0.9, 0.9, 0.9)
			btn.icon = tex

			local label = btn:CreateFontString(nil, "OVERLAY")
			Font(label, 13, "OUTLINE")
			label:SetPoint("TOP", btn, "BOTTOM", 0, -1)
			label:SetText("大秘境")
			label:SetTextColor(1, 0.82, 0)

			AddLogoGlow(btn)

			btn:SetScript("OnClick", TogglePanel)
			btn:SetScript("OnEnter", function(self)
				self.icon:SetVertexColor(1, 1, 1)
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				GameTooltip:SetText("大秘境赛季统计")
				GameTooltip:AddLine("赛季评分、称号线进度、副本战绩与本周记录", 1, 1, 1, true)
				GameTooltip:Show()
			end)
			btn:SetScript("OnLeave", function(self)
				self.icon:SetVertexColor(0.9, 0.9, 0.9)
				GameTooltip_Hide()
			end)
		else
			btn = CreateFrame("Button", "LNuiMPStatsButton", _G.PVEFrame or UIParent)
			btn:SetSize(28, 28)
			btn:SetFrameStrata("FULLSCREEN_DIALOG")
			btn:SetFrameLevel(100)
			btn:SetNormalTexture("Interface\\AddOns\\LNui\\Media\\ExVault.png")
			local tex = btn:GetNormalTexture()
			tex:SetTexCoord(0.04, 0.96, 0.04, 0.96)
			btn.icon = tex

			AddLogoGlow(btn)

			btn:SetScript("OnClick", TogglePanel)
			btn:SetScript("OnEnter", function(self)
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				GameTooltip:SetText("大秘境赛季统计")
				GameTooltip:AddLine("赛季评分、称号线进度、副本战绩与本周记录", 1, 1, 1, true)
				GameTooltip:Show()
			end)
			btn:SetScript("OnLeave", GameTooltip_Hide)

			local function AnchorButton()
				local fold = _G.LNuiMPFoldButton
				local host = _G.PVEFrame or ChallengesFrame
				if btn:GetParent() ~= host then btn:SetParent(host) end
				btn:ClearAllPoints()
				if fold then
					btn:SetPoint("TOPRIGHT", fold, "TOPLEFT", -2, 0)
				elseif _G.PVEFrame then
					btn:SetPoint("TOPRIGHT", _G.PVEFrame, "TOPRIGHT", -78, -2.5)
				else
					btn:SetPoint("TOPRIGHT", ChallengesFrame, "TOPRIGHT", -32, -6)
				end
			end

			AnchorButton()

			ChallengesFrame:HookScript("OnShow", function()
				AnchorButton()
				btn:Show()
			end)
			ChallengesFrame:HookScript("OnHide", function()
				btn:Hide()
			end)

			if ChallengesFrame:IsShown() then btn:Show() else btn:Hide() end
		end

		_G.LNuiMPStatsButton = btn
	end)
end
