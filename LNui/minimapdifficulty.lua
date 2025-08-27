U1PLUG["minimapdifficulty"] = function()
    ------小地图显示副本难度-代码来自：EKE------

    -- 定义局部变量
    local _, playerClass = UnitClass("player")
    local DIFFICULTY_TEXTURE = "Interface\\Addons\\LNui\\difficulty.tga"
    local FONT = STANDARD_TEXT_FONT
    local FONT_SIZE = 10
    local FONT_FLAG = "OUTLINE"

    -- 创建字体字符串的辅助函数
    local function CreateFontString(parent, text, fontsize, justify, anchor, x, y)
        local fs = parent:CreateFontString(nil, "OVERLAY")
        fs:SetFont(FONT, fontsize, FONT_FLAG)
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

    -- 隐藏默认的副本难度指示器
    local instDifficulty = _G.MinimapCluster.InstanceDifficulty
    instDifficulty:UnregisterAllEvents()
    instDifficulty:Hide()
    instDifficulty.Show = function() end

    -- 创建自定义副本难度指示器
    local diffFrame = CreateFrame("Frame", "EKMinimapDungeonIcon", Minimap)
    diffFrame:SetSize(48, 48)
    diffFrame:SetFrameLevel(Minimap:GetFrameLevel() + 2)
    diffFrame:SetPoint("TOPRIGHT", Minimap, 10, 30)  -- 图标位置
    
    -- 创建纹理
    diffFrame.Texture = diffFrame:CreateTexture(nil, "OVERLAY")
    diffFrame.Texture:SetAllPoints(diffFrame)
    diffFrame.Texture:SetTexture(DIFFICULTY_TEXTURE)
    diffFrame.Texture:SetVertexColor(1, 1, 1, 0.6)  -- 图标透明度
    
    -- 创建文本
    diffFrame.Text = CreateFontString(diffFrame, "", FONT_SIZE + 4, "CENTER")

    -- 难度标签映射表
    local DIFFICULTY_TAGS = {
        [1] = "5人普通",
        [2] = "5人英雄",
        [3] = "10人普通",
        [4] = "25人普通",
        [5] = "10人英雄",
        [6] = "25人英雄",
        [7] = "随机",
        [8] = function() return "大米" .. (select(1, C_ChallengeMode.GetActiveKeystoneInfo()) or "") end, -- 大秘境
        [9] = "40人团",
        [11] = "英雄场景",
        [12] = "普通场景",
        [14] = function(num) return num .. "普通" end,
        [15] = function(num) return num .. "英雄" end,
        [16] = "史诗团",
        [17] = function(num) return num .. "随机" end,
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
        [208] = "地下堡"
    }

    -- 更新难度显示的函数
    local function UpdateDifficultyDisplay()
        local inInstance, instanceType = IsInInstance()
        local _, _, difficulty, _, _, _, _, _, numPlayers = GetInstanceInfo()
        local mplus = select(1, C_ChallengeMode.GetActiveKeystoneInfo()) or ""
        
        local difficultyText = "D"  -- 默认文本
        
        if instanceType == "party" or instanceType == "raid" or instanceType == "scenario" then
            local tag = DIFFICULTY_TAGS[difficulty]
            if type(tag) == "function" then
                difficultyText = tag(numPlayers) or "挑战"
            else
                difficultyText = tag or "挑战"
            end
        elseif instanceType == "pvp" or instanceType == "arena" then
            difficultyText = "PVP"
        end
        
        diffFrame.Text:SetText(difficultyText)
        diffFrame:SetAlpha(inInstance and 1 or 0)  -- 仅在副本内显示
    end

    -- 注册事件
    local events = {
        "PLAYER_ENTERING_WORLD",
        "PLAYER_DIFFICULTY_CHANGED",
        "INSTANCE_GROUP_SIZE_CHANGED",
        "ZONE_CHANGED_NEW_AREA",
        "CHALLENGE_MODE_START",
        "CHALLENGE_MODE_COMPLETED",
        "CHALLENGE_MODE_RESET"
    }
    
    for _, event in ipairs(events) do
        diffFrame:RegisterEvent(event)
    end
    
    diffFrame:SetScript("OnEvent", UpdateDifficultyDisplay)
end