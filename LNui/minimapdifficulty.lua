U1PLUG["minimapdifficulty"] = function()
local G = {}
local _, playerClass = UnitClass("player")
G.Diff = "Interface\\Addons\\LNui\\Media\\difficulty.tga"
G.font = STANDARD_TEXT_FONT
G.fontSize = 10
G.fontFlag = "OUTLINE"
local F = {}
F.CreateFS = function(parent, text, fontsize, justify, anchor, x, y)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(G.font, fontsize, G.fontFlag)
    fs:SetText(text)
    fs:SetTextColor(1, 1, 1)
    fs:SetShadowOffset(0, 0)
    fs:SetWordWrap(false)
    fs:SetJustifyH(justify)

    if anchor and x and y then
        fs:SetPoint(anchor, x, y)
    else
        fs:SetPoint("CENTER", 0, 2)
    end

    return fs
end

local instDifficulty = _G.MinimapCluster.InstanceDifficulty

if instDifficulty then
    instDifficulty:Hide()
    hooksecurefunc(instDifficulty, "Show", function(self)
        self:Hide()
    end)

    hooksecurefunc(instDifficulty, "SetShown", function(self, shown)
        if shown then self:Hide() end
    end)
end

local Diff = CreateFrame("Frame", "EKMinimapDungeonIcon", Minimap)
Diff:SetSize(48, 48)
Diff:SetFrameLevel(Minimap:GetFrameLevel() + 2)
Diff:SetPoint("TOPRIGHT", Minimap, 10, 30)
Diff.Texture = Diff:CreateTexture(nil, "OVERLAY")
Diff.Texture:SetAllPoints(Diff)
Diff.Texture:SetTexture("Interface\\Addons\\LNui\\Media\\difficulty.tga")
Diff.Texture:SetVertexColor(0, 0, 0, 0.4)
local LINE_OFFSET = 8
Diff.Text = F.CreateFS(Diff, "", G.fontSize + 4, "CENTER", "CENTER", 0, 0)
Diff.Text2 = F.CreateFS(Diff, "", G.fontSize + 4, "CENTER", "CENTER", 0, LINE_OFFSET)
local DifficultyTAG = {
    [1] = "5人普通",
    [2] = "5人英雄",
    [3] = "10人普通",
    [4] = "25人普通",
    [5] = "10人英雄",
    [6] = "25人英雄",
    [7] = "随机",
    [9] = "40人团",
    [11] = "英雄场景",
    [12] = "普通场景",
    [14] = "普通",
    [15] = "英雄",
    [16] = "史诗团",
    [17] = "随机",
    [18] = "团队事件",
    [19] = "地城事件",
    [20] = "场景事件",
    [23] = "5人史诗",
    [24] = "漫游地城",
    [25] = "PVP",
    [29] = "PEP",
    [30] = "事件",
    [32] = "PVP",
    [33] = "漫游团队",
    [34] = "PVP",
    [38] = "普通海岛",
    [39] = "英雄海岛",
    [40] = "史诗海岛",
    [45] = "PVP",
    [147] = "普通前线",
    [149] = "英雄前线",
    [151] = "随机团队",
    [152] = "幻象",
    [153] = "海岛",
    [167] = "托加斯特",
    [205] = "追随者",
    [208] = "地下堡",
}
local COLOR_WHITE = {1, 1, 1}
local COLOR_GREEN = {0.25, 1, 0.25}

local function IsGuildParty()
    if not IsInGroup() then return false end
    local total = GetNumGroupMembers() or 0
    if total < 2 then return false end

    if not UnitExists("party1") and not (IsInRaid() and UnitExists("raid1")) then
        return false
    end

    if type(IsInGuildParty) == "function" then
        local ok, res = pcall(IsInGuildParty)

        if ok and res then
            return true
        end
    end

    local myGuild = GetGuildInfo("player")
    if not myGuild then return false end
    local count = 1

    if IsInRaid() then
        for i = 1, total do
            if not UnitIsUnit("raid" .. i, "player") then
                local g = GetGuildInfo("raid" .. i)

                if g and g == myGuild then
                    count = count + 1
                end
            end
        end
    else
        for i = 1, total - 1 do
            local g = GetGuildInfo("party" .. i)

            if g and g == myGuild then
                count = count + 1
            end
        end
    end

    return count * 5 >= total * 4
end

local function styleDifficulty(self)
    local DiffText = self.Text
    local GuildText = self.Text2
    local inInstance, instanceType = IsInInstance()
    local _, _, difficulty, _, _, _, _, _, num = GetInstanceInfo()
    local mplus = ""

    if difficulty == 8 then
        local ok, key = pcall(function() return select(1, C_ChallengeMode.GetActiveKeystoneInfo()) end)
        mplus = ok and key or ""
    end

    local tag = DifficultyTAG[difficulty]

    if not tag then
        local ok, name = pcall(GetDifficultyInfo, difficulty)
        tag = (ok and name) or "挑战"
    end

    if difficulty == 8 then
        tag = "大米" .. mplus
    elseif difficulty == 14 or difficulty == 15 or difficulty == 17 then
        tag = (num and (num .. tag)) or tag
    end

    local isGuildParty = IsGuildParty()

    if instanceType == "party" or instanceType == "raid" or instanceType == "scenario" then
        DiffText:SetText(tag)
    elseif instanceType == "pvp" or instanceType == "arena" then
        DiffText:SetText("PVP")
    else
        DiffText:SetText("场景")
    end

    if isGuildParty then
        GuildText:SetText("公会")
        GuildText:SetTextColor(unpack(COLOR_GREEN))
        GuildText:Show()
        DiffText:ClearAllPoints()
        DiffText:SetPoint("CENTER", 0, -LINE_OFFSET)
        DiffText:SetTextColor(unpack(COLOR_WHITE))
    else
        GuildText:Hide()
        DiffText:ClearAllPoints()
        DiffText:SetPoint("CENTER", 0, 0)
        DiffText:SetTextColor(unpack(COLOR_WHITE))
    end

    Diff:SetAlpha(inInstance and 1 or 0)
end

local L_PLAYERS = PLAYERS_IN_GROUP or "名玩家"
local L_GUILD_PARTY = GUILD_PARTY or "公会队伍"
local L_GUILD_INFO = GUILD_PARTY_INFO or "在你队伍的%d名玩家中有至少%d人是%s公会的成员时，可获得公会成就。"
Diff:EnableMouse(true)
Diff:SetScript("OnEnter", function(self)
    if not IsInInstance() then return end
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT", -8, 8)
    local _, _, difficulty, difficultyName, maxPlayers = GetInstanceInfo()
    local numMembers = GetNumGroupMembers()
    GameTooltip_SetTitle(GameTooltip, difficultyName, NORMAL_FONT_COLOR)
    GameTooltip_AddNormalLine(GameTooltip, format("%d/%d %s", numMembers, maxPlayers, L_PLAYERS))

    if IsGuildParty() then
        local guildName = GetGuildInfo("player")
        local required = math.floor(numMembers * 0.8)
        GameTooltip_AddColoredLine(GameTooltip, L_GUILD_PARTY, GREEN_FONT_COLOR)
        GameTooltip_AddNormalLine(GameTooltip, format(L_GUILD_INFO, numMembers, required, guildName or ""))
    end

    GameTooltip:Show()
end)

Diff:SetScript("OnLeave", function(self)
    GameTooltip:Hide()
end)

Diff:RegisterEvent("PLAYER_ENTERING_WORLD")
Diff:RegisterEvent("PLAYER_DIFFICULTY_CHANGED")
Diff:RegisterEvent("INSTANCE_GROUP_SIZE_CHANGED")
Diff:RegisterEvent("ZONE_CHANGED_NEW_AREA")
Diff:RegisterEvent("CHALLENGE_MODE_START")
Diff:RegisterEvent("CHALLENGE_MODE_COMPLETED")
Diff:RegisterEvent("CHALLENGE_MODE_RESET")

if C_EventUtils and C_EventUtils.IsEventValid("GUILD_PARTY_STATE_UPDATED") then
    Diff:RegisterEvent("GUILD_PARTY_STATE_UPDATED")
end

Diff:RegisterEvent("GROUP_ROSTER_UPDATE")
Diff:SetScript("OnEvent", styleDifficulty)
end
