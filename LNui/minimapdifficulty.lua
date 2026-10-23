U1PLUG["minimapdifficulty"] = function()

------小地图显示副本难度-代码来自：EKE------
------12.1.5 修复版：①未收录难度ID兜底显示官方名 ②公会队伍判定加固------

local G = {}
local _, playerClass = UnitClass("player")
G.Diff = "Interface\\Addons\\LNui\\Media\\difficulty.tga"
G.font = STANDARD_TEXT_FONT
G.fontSize = 10  -- 字体大小
G.fontFlag = "OUTLINE"

local F = {}
F.CreateFS = function(parent, text, fontsize, justify, anchor, x, y)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(G.font, fontsize, G.fontFlag)
    fs:SetText(text)
    fs:SetTextColor(1, 1, 1)  -- 固定为白色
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
instDifficulty:UnregisterAllEvents()
instDifficulty:Hide()
instDifficulty.Show = function() end

local Diff = CreateFrame("Frame", "EKMinimapDungeonIcon", Minimap)
Diff:SetSize(48, 48)
Diff:SetFrameLevel(Minimap:GetFrameLevel() + 2)
Diff:SetPoint("TOPRIGHT", Minimap, 10, 30)  -- 图标位置
Diff.Texture = Diff:CreateTexture(nil, "OVERLAY")
Diff.Texture:SetAllPoints(Diff)
Diff.Texture:SetTexture("Interface\\Addons\\LNui\\Media\\difficulty.tga")
Diff.Texture:SetVertexColor(0, 0, 0, 0.4)  -- 图标透明度（黑色）

-- 两行字体串：上行公会标签，下行难度标签
-- 非公会队伍时难度标签居中；公会队伍时两行上下展开
local LINE_OFFSET = 8  -- 两行之间的垂直偏移（字高约14，上下各让8像素）
Diff.Text = F.CreateFS(Diff, "", G.fontSize + 4, "CENTER", "CENTER", 0, 0)
Diff.Text2 = F.CreateFS(Diff, "", G.fontSize + 4, "CENTER", "CENTER", 0, LINE_OFFSET)

-- 副本难度中文标签（模块级常量，避免每次事件重复创建表）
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
    -- [12.1.5新增内容] Kith'ix 团本"故事模式"、Kindo'jan 迷宫、兽穴(World/普通/英雄/史诗)
    -- 均使用了本表未收录的新难度ID（数值在 25 之上），未收录前会自动走下方
    -- GetDifficultyInfo 官方本地化名称兜底，不再固定显示"挑战"。
    -- 若想给它们补中文短标签：进对应副本后执行
    --   /run print(select(3, GetInstanceInfo()))
    -- 把打印出的难度ID按上面格式补进本表即可，例如 [xxx] = "迷宫",
}

-- 文本颜色常量
local COLOR_WHITE = {1, 1, 1}
local COLOR_GREEN = {0.25, 1, 0.25}

-- 判定是否为公会队伍。
-- [修复点2] 手动统计为主：12.x 暴雪收紧公会API后 IsInGuildParty 不可靠
-- （缺失/报错/对超过25人的公会团队返回false 均有反馈），因此改为：
--   IsInGuildParty 仅在返回 true 时直接采信（加速）；返回 false/nil/报错
--   一律继续走下方手动统计（与暴雪公会成就口径一致：同公会 >= 队伍80%），
--   且对任意人数团队（含 26 人以上的弹性团）都成立。
local function IsGuildParty()
    if type(IsInGuildParty) == "function" then
        local ok, res = pcall(IsInGuildParty)
        if ok and res then
            return true
        end
    end

    if not IsInGroup() then return false end
    local myGuild = GetGuildInfo("player")
    if not myGuild then return false end

    local count, total = 1, GetNumGroupMembers()  -- 玩家自己必为同公会
    if IsInRaid() then
        for i = 1, total do
            if not UnitIsUnit("raid" .. i, "player") then  -- 排除玩家自己，避免重复计数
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
    -- 80% 判定：count / total >= 4 / 5
    return count * 5 >= total * 4
end

local function styleDifficulty(self)
    local DiffText = self.Text
    local GuildText = self.Text2
    local inInstance, instanceType = IsInInstance()
    -- 一次调用获取全部实例信息（原代码对 GetInstanceInfo 调用了两次）
    local _, _, difficulty, _, _, _, _, _, num = GetInstanceInfo()

    -- 仅大秘境（难度8）需要钥匙等级；其余场景跳过 C_ChallengeMode 查询，
    -- 避免进出副本事件风暴时每次都调用该 C API
    local mplus = ""
    if difficulty == 8 then
        -- pcall 兜底：防止暴雪后续改名/移除该 C API 时，本函数中途报错导致整帧标签空白
        local ok, key = pcall(function() return select(1, C_ChallengeMode.GetActiveKeystoneInfo()) end)
        mplus = ok and key or ""
    end

    -- [修复点1] 中文短标签优先；未收录的新难度ID（12.1.5 的迷宫/兽穴/故事模式等，
    -- 数值在 25 之上）取官方本地化名称兜底，不再统一显示成"挑战"。
    -- GetDifficultyInfo(id) 的第1个返回值即本地化难度名（如 zhCN 的"史诗"/"故事模式"）。
    local tag = DifficultyTAG[difficulty]
    if not tag then
        local ok, name = pcall(GetDifficultyInfo, difficulty)
        tag = (ok and name) or "挑战"
    end
    if difficulty == 8 then
        tag = "大米" .. mplus
    elseif difficulty == 14 or difficulty == 15 or difficulty == 17 then
        -- num = GetInstanceInfo 第9个返回值 instanceGroupSize（弹性团实际人数，
        -- 12.1.5 Kith'ix 史诗为 15~25 人弹性，老内容可到 26~30 人）。
        -- 加 nil 防护：万一该返回值在某个版本为空，避免 "attempt to concatenate nil"
        -- 报错导致整帧标签不刷新（表现为"不显示"）。
        tag = (num and (num .. tag)) or tag
    end

    -- 每次刷新都实时查询公会队伍状态
    local isGuildParty = IsGuildParty()

    if instanceType == "party" or instanceType == "raid" or instanceType == "scenario" then
        DiffText:SetText(tag)
    elseif instanceType == "pvp" or instanceType == "arena" then
        DiffText:SetText("PVP")
    else
        DiffText:SetText("场景")
    end

    -- 公会队伍：两行显示（上：公会，下：难度），颜色区分
    if isGuildParty then
        GuildText:SetText("公会")
        GuildText:SetTextColor(unpack(COLOR_GREEN))
        GuildText:Show()
        -- 难度标签下移，让出上行空间
        DiffText:ClearAllPoints()
        DiffText:SetPoint("CENTER", 0, -LINE_OFFSET)
        DiffText:SetTextColor(unpack(COLOR_WHITE))
    else
        GuildText:Hide()
        -- 难度标签恢复居中
        DiffText:ClearAllPoints()
        DiffText:SetPoint("CENTER", 0, 0)
        DiffText:SetTextColor(unpack(COLOR_WHITE))
    end

    Diff:SetAlpha(inInstance and 1 or 0)  -- 仅在副本内显示
end

-- 鼠标悬停提示：复刻暴雪原生小地图难度图标提示
-- 全局字符串（当前客户端语言）作为后备，防止个别版本缺失
local L_PLAYERS = PLAYERS_IN_GROUP or "名玩家"
local L_GUILD_PARTY = GUILD_PARTY or "公会队伍"
local L_GUILD_INFO = GUILD_PARTY_INFO or "在你队伍的%d名玩家中有至少%d人是%s公会的成员时，可获得公会成就。"

Diff:EnableMouse(true)
Diff:SetScript("OnEnter", function(self)
    if not IsInInstance() then return end
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT", -8, 8)

    local _, _, difficulty, difficultyName, maxPlayers = GetInstanceInfo()
    local numMembers = GetNumGroupMembers()

    -- 第一行：难度名称
    GameTooltip_SetTitle(GameTooltip, difficultyName, NORMAL_FONT_COLOR)
    -- 第二行：当前人数/最大人数
    GameTooltip_AddNormalLine(GameTooltip, format("%d/%d %s", numMembers, maxPlayers, L_PLAYERS))

    -- 公会队伍：绿色标题 + 公会成就说明（与暴雪原生一致）
    if IsGuildParty() then
        local guildName = GetGuildInfo("player")
        -- 需要同公会人数 = floor(总人数 * 80%)，与暴雪判定一致（21人需16人）
        local required = math.floor(numMembers * 0.8)
        GameTooltip_AddColoredLine(GameTooltip, L_GUILD_PARTY, GREEN_FONT_COLOR)
        GameTooltip_AddNormalLine(GameTooltip, format(L_GUILD_INFO, numMembers, required, guildName or ""))
    end

    GameTooltip:Show()
end)
Diff:SetScript("OnLeave", function(self)
    GameTooltip:Hide()
end)

-- 注册事件
-- [加固] GUILD_PARTY_STATE_UPDATED 若在 12.x 被移除，注册无效事件可能引发告警/报错，
-- 用 C_EventUtils.IsEventValid 先校验；其余核心事件不变
Diff:RegisterEvent("PLAYER_ENTERING_WORLD")
Diff:RegisterEvent("PLAYER_DIFFICULTY_CHANGED")
Diff:RegisterEvent("INSTANCE_GROUP_SIZE_CHANGED")
Diff:RegisterEvent("ZONE_CHANGED_NEW_AREA")
Diff:RegisterEvent("CHALLENGE_MODE_START")
Diff:RegisterEvent("CHALLENGE_MODE_COMPLETED")
Diff:RegisterEvent("CHALLENGE_MODE_RESET")
if C_EventUtils and C_EventUtils.IsEventValid("GUILD_PARTY_STATE_UPDATED") then
    Diff:RegisterEvent("GUILD_PARTY_STATE_UPDATED")  -- 公会队伍状态变化（队员进出时及时刷新）
end
Diff:RegisterEvent("GROUP_ROSTER_UPDATE")         -- 队伍成员变化时也刷新一次
Diff:SetScript("OnEvent", styleDifficulty)

end
