U1PLUG["GuildRosterButtons"] = function()
    --[[------------------------------------------------------------
    把工会玩家状态的下拉列表变成按钮，方便选择
    GuildRosterViewDropdown_Initialize()
    ---------------------------------------------------------------]]

    local VIEWS = {
        "playerStatus",
        "guildStatus",
        "achievement",
        "tradeskill",
        "reputation",
        "roles",
    }

    CoreDependCall("Blizzard_GuildUI", function()
        -- 隐藏原始下拉菜单
        GuildRosterViewDropdown:Hide()

        -- 确保CVar值有效
        if not tContains(VIEWS, GetCVar("guildRosterView")) then
            SetCVar("guildRosterView", "playerStatus")
        end

        local recentButton -- 当前选中的按钮

        -- 按钮配置表
        local buttonConfigs = {
            {
                name = "GRB_tradeskill",
                value = "tradeskill",
                text = TRADE_SKILLS,
                point = {"TOPRIGHT", -25, -26},
                size = {80, 18}
            },
            {
                name = "GRB_guildStatus",
                value = "guildStatus",
                text = GUILD_STATUS,
                point = {"TOPRIGHT", "$parent", "TOPLEFT", -2, 0},
                size = {80, 18}
            },
            {
                name = "GDB_playerStatus",
                value = "playerStatus",
                text = PLAYER_STATUS,
                point = {"TOPRIGHT", "$parent", "TOPLEFT", -2, 0},
                size = {80, 18}
            },
            {
                name = "GRB_reputation",
                value = "reputation",
                text = GUILD_REPUTATION,
                point = {"TOPRIGHT", "GDB_playerStatus", "BOTTOMRIGHT", 0, -2},
                size = {80, 20}
            },
            {
                name = "GRB_achievement",
                value = "achievement",
                text = ACHIEVEMENTS,
                point = {"TOPRIGHT", "GRB_guildStatus", "BOTTOMRIGHT", 0, -2},
                size = {80, 20}
            }
        }

        -- 如果GuildRoles插件已加载，添加职责按钮
        if IsAddOnLoaded("GuildRoles") then
            table.insert(buttonConfigs, {
                name = "GRB_roles",
                value = "roles",
                text = "职责",
                point = {"TOPRIGHT", "GRB_tradeskill", "BOTTOMRIGHT", 0, -2},
                size = {80, 20}
            })
        end

        -- 创建所有按钮
        local buttons = {}
        for i, config in ipairs(buttonConfigs) do
            local button = CreateFrame("Button", config.name, GuildRosterFrame, "UIMenuButtonStretchTemplate")
            button:SetSize(unpack(config.size))
            button.value = config.value
            button:SetText(config.text)
            
            -- 处理锚点引用
            local point, relativeTo, relativePoint, x, y = unpack(config.point)
            if relativeTo == "$parent" then
                relativeTo = buttons[i-1] -- 引用前一个按钮
            end
            button:SetPoint(point, relativeTo, relativePoint, x, y)
            
            buttons[i] = button
        end

        -- 初始化函数
        local function OnLoad()
            if not tContains(VIEWS, GetCVar("guildRosterView")) then
                SetCVar("guildRosterView", "playerStatus")
            end
            
            local currentView = GetCVar("guildRosterView")
            for _, button in pairs(buttons) do
                if button.value == currentView then
                    button:LockHighlight()
                    recentButton = button
                    break
                end
            end
        end

        -- 更新视图函数
        local function UpdateView(self)
            if not recentButton then
                OnLoad()
            end

            -- 调用原始下拉菜单的处理函数
            GuildRosterViewDropdown_OnClick(self)

            -- 更新按钮高亮状态
            if recentButton then
                recentButton:UnlockHighlight()
            end
            self:LockHighlight()
            recentButton = self
        end

        -- 为所有按钮设置点击事件
        for _, button in pairs(buttons) do
            button:SetScript("OnClick", UpdateView)
        end

        -- 初始化
        OnLoad()
    end)
end