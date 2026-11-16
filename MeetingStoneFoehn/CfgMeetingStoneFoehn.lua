_G.MEETINGSTONE_CFG_CONFLICT = true

U1RegisterAddon("MeetingStoneFoehn", {
    title = "集合石 - Foehn",
    desc = LOCALE_zhCN and "集合石 - Foehn：起源于集合石开源项目的长期维护版本，已内置原扩展插件的全部功能。" or "集合石 - Foehn：起源於集合石開源專案的長期維護版本，已內建原擴充插件的全部功能。",
    tags = { TAG_RAID },
    author = "heilongv",
    weakConflicts = { "GroupFinder", "LycheeGroup", "MeetingStone", "MeetingStoneEX" },
    icon = [[Interface\AddOns\MeetingStoneFoehn\Media\Logo.tga]],
    minimap = "LibDBIcon10_MeetingStone",
    nopic = 1,
    defaultEnable = 1,
    load = "NORMAL",
});

do
    local RECOMMEND = LOCALE_zhCN and "（推荐使用）" or "（推薦使用）"
    local CONFLICTS = {
        { names = { "MeetingStoneFoehn" }, label = "MeetingStoneFoehn（集合石 - Foehn）", recommended = true },
        { names = { "MeetingStone", "MeetingStoneEX" }, label = "MeetingStone（集合石 - 网易或开心版）" },
        { names = { "GroupFinder" }, label = LOCALE_zhCN and "GroupFinder（魔兽集合石）" or "GroupFinder（魔獸集合石）" },
        { names = { "LycheeGroup" }, label = LOCALE_zhCN and "LycheeGroup（荔枝组队）" or "LycheeGroup（荔枝組隊）" },
    }

    local warned = false
    local function isActive(name)
        if C_AddOns.IsAddOnLoaded(name) then return true end
        return U1IsAddonEnabled(name) and true or false
    end

    local dlg = CreateFrame("Frame", "MeetingStoneConflictChooser", UIParent, "BackdropTemplate")
    dlg:Hide()
    dlg:SetSize(420, 240)
    dlg:SetPoint("CENTER", UIParent, "CENTER", 0, 220)
    dlg:SetFrameStrata("DIALOG")
    dlg:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 16, edgeSize = 32,
        insets = { left = 11, right = 12, top = 12, bottom = 11 },
    })
    dlg:SetBackdropColor(0.08, 0.08, 0.08, 0.95)
    dlg:SetBackdropBorderColor(1, 1, 1, 1)

    local logo = dlg:CreateTexture(nil, "ARTWORK")
    logo:SetTexture("Interface/AddOns/!!!163UI!!!/Textures/UI2-logo.blp")
    logo:SetSize(96, 96)
    logo:SetPoint("TOPLEFT", dlg, "TOPLEFT", -40, 45)

    dlg:EnableMouse(true)
    dlg:SetMovable(true)
    dlg:RegisterForDrag("LeftButton")
    dlg:SetScript("OnDragStart", dlg.StartMoving)
    dlg:SetScript("OnDragStop", dlg.StopMovingOrSizing)
    tinsert(UISpecialFrames, "MeetingStoneConflictChooser")

    local title = dlg:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", dlg, "TOP", 0, -18)
    title:SetText(LOCALE_zhCN and "检测到以下集合石插件同时启用" or "檢測到以下集合石插件同時啟用")

    local body = dlg:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    body:SetPoint("TOP", title, "BOTTOM", 0, -8)
    body:SetWidth(390)
    body:SetJustifyH("CENTER")

    local GAP_TEXT_BUTTON, GAP_BUTTON = 12, 8
    local BTN_PAD_X, BTN_PAD_Y = 40, 12     -- 按钮文字左右、上下的额外留白
    local BTN_MIN_W, BTN_MAX_W = 410, 560   -- 按钮宽度下限、单行宽度上限
    local BTN_MIN_H = 26                    -- 按钮高度下限
    local buttons = {}
    local function rebuild(activeList)
        for _, b in ipairs(buttons) do b:Hide(); b:SetParent(nil) end
        wipe(buttons)
        local names = {}
        for _, e in ipairs(activeList) do
            local label = e.label .. (e.recommended and RECOMMEND or "")
            tinsert(names, "  " .. (e.recommended and "|cff00ff00" or "|cffff0000") .. label .. "|r")
        end

        -- 先按文字量量出每个按钮的宽高，再统一决定对话框宽度
        local widest, buttonsH = 0, 0
        for _, entry in ipairs(activeList) do
            local btn = CreateFrame("Button", nil, dlg, "UIPanelButtonTemplate")
            local label = entry.label .. (entry.recommended and RECOMMEND or "")
            if entry.recommended then label = "|cff00ff00" .. label .. "|r" end
            btn:SetText((LOCALE_zhCN and "只开启 " or "只開啟 ") .. label)
            local text = btn:GetFontString()
            local textW, textH = text:GetStringWidth(), text:GetStringHeight()
            local btnW = math.min(math.max(textW + BTN_PAD_X, BTN_MIN_W), BTN_MAX_W)
            if textW + BTN_PAD_X > BTN_MAX_W then
                text:SetWidth(BTN_MAX_W - BTN_PAD_X)
                text:SetJustifyH("CENTER")
                textH = text:GetStringHeight()
            end
            local btnH = math.max(textH + BTN_PAD_Y, BTN_MIN_H)
            btn:SetSize(btnW, btnH)
            widest = math.max(widest, btnW)
            buttonsH = buttonsH + btnH
            tinsert(buttons, btn)
        end

        local nextW = math.max(420, widest + 40)
        dlg:SetWidth(nextW)
        body:SetWidth(nextW - 30)
        body:SetText(LOCALE_zhCN and
            table.concat(names, "\n") ..
            "\n\n同时开启可能出现重复弹窗、组队申请与邀请错乱。\n点下面按钮只保留对应插件，其余将被关闭并自动重载："
            or table.concat(names, "\n") ..
            "\n\n同時開啟可能出現重複彈窗、組隊申請與邀請錯亂。\n點下面按鈕只保留對應插件，其餘將被關閉並自動重載：")
        local anchor = body
        for i, btn in ipairs(buttons) do
            local entry = activeList[i]
            btn:SetPoint("TOP", anchor, "BOTTOM", 0, -(anchor == body and GAP_TEXT_BUTTON or GAP_BUTTON))
            anchor = btn
            btn:SetScript("OnClick", function()
                if InCombatLockdown() then
                    U1Message(LOCALE_zhCN and "战斗中无法自动关闭插件，请离开战斗后到插件中心手动调整。" or "戰鬥中無法自動關閉插件，請離開戰鬥後到插件中心手動調整。")
                    return
                end
                for _, other in ipairs(activeList) do
                    if other ~= entry then
                        for _, name in ipairs(other.names) do
                            U1ToggleAddon(name:lower(), false)
                        end
                    end
                end
                dlg:Hide()
                ReloadUI()
            end)
        end
        dlg:SetHeight(46 + body:GetStringHeight() + GAP_TEXT_BUTTON + buttonsH + (#activeList - 1) * GAP_BUTTON + 14)
    end

    local function checkConflict()
        if warned then return end
        local active = {}
        for _, entry in ipairs(CONFLICTS) do
            for _, name in ipairs(entry.names) do
                if isActive(name) then
                    tinsert(active, entry)
                    break
                end
            end
        end
        if #active < 2 then return end
        warned = true
        rebuild(active)
        dlg:Show()
    end

    local f = CreateFrame("Frame", "MeetingStoneConflictWatcher", UIParent)
    local loggedIn = false
    f:RegisterEvent("PLAYER_LOGIN")
    f:RegisterEvent("ADDON_LOADED")
    f:SetScript("OnEvent", function(self, event, arg1)
        if event == "PLAYER_LOGIN" then
            loggedIn = true
            C_Timer.After(3, checkConflict)
        elseif loggedIn and type(arg1) == "string" then
            local n = arg1:lower()
            if n == "meetingstonefoehn" or n == "meetingstone" or n == "meetingstoneex" or n == "groupfinder" or n == "lycheegroup" then
                checkConflict()
            end
        end
    end)
end
