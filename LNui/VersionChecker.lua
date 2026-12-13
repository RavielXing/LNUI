U1PLUG["VersionChecker"] = function()
    local addonName = "VersionChecker"
    local VC = CreateFrame("Frame")
    local prefix = "LNui_Version"
    local version = 635
    local minVersion = 1.0

    local function InitDB()

        if not LNuiVersionCheckerDB then
            LNuiVersionCheckerDB = {}
        end

        LNuiVersionCheckerDB.lastNotify = LNuiVersionCheckerDB.lastNotify or 0
        LNuiVersionCheckerDB.lastShownVersion = LNuiVersionCheckerDB.lastShownVersion or 0
        LNuiVersionCheckerDB.firstRun = LNuiVersionCheckerDB.firstRun or true

        if LNuiVersionCheckerDB.enableSound == nil then
            LNuiVersionCheckerDB.enableSound = true
        end

        return LNuiVersionCheckerDB
    end

    local VC_DB = InitDB()
    local isInitialized = false

    local function OnEvent(self, event, ...)

        if event == "ADDON_LOADED" then
            local loadedAddon = ...

            if loadedAddon == addonName then
                VC_DB = InitDB()
            end
        elseif event == "PLAYER_LOGIN" then
            if not isInitialized then
                self:Initialize()
                isInitialized = true
            end
        end
    end

    VC:RegisterEvent("ADDON_LOADED")
    VC:RegisterEvent("PLAYER_LOGIN")
    VC:SetScript("OnEvent", OnEvent)

    function VC:Initialize()

        if not C_ChatInfo then
            return
        end

        local success, err = pcall(function()
            C_ChatInfo.RegisterAddonMessagePrefix(prefix)
        end)

        if not success then
            return
        end

        if version > (VC_DB.lastShownVersion or 0) then
            -- lnui: 登录即弹，不再排队等其他提示框；层级已提到 FULLSCREEN_DIALOG，直接压在最前面
            self:ShowUpdateNotes()
        end

        local delay = 300
        C_Timer.After(delay, function()
            self:BroadcastToGuild()
        end)

        self:RegisterEvent("CHAT_MSG_ADDON")
        self:RegisterEvent("GROUP_ROSTER_UPDATE")
        self:RegisterEvent("PLAYER_ENTERING_WORLD")
        self:SetScript("OnEvent", function(_, event, ...)

            if event == "CHAT_MSG_ADDON" then
                self:OnChatMessage(...)
            elseif event == "GROUP_ROSTER_UPDATE" or event == "PLAYER_ENTERING_WORLD" then
                self:OnGroupUpdate()
            end
        end)
    end

    function VC:ShowUpdateNotes()
        local frame = CreateFrame("Frame", "VersionCheckerUpdateFrame", UIParent, "ButtonFrameTemplate")
        frame:SetSize(520, 420)
        frame:SetPoint("CENTER")
        frame:SetMovable(true)
        frame:SetClampedToScreen(true)
        frame:EnableMouse(true)
        frame:RegisterForDrag("LeftButton")
        frame:SetScript("OnDragStart", frame.StartMoving)
        frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
        -- lnui: 更新说明要跨到 FULLSCREEN_DIALOG 并抬高帧层级。原来只设 DIALOG，和同为 DIALOG、层级默认 1 的提示框（如集合石冲突选择框）同层同序，会互相穿模
        frame:SetFrameStrata("FULLSCREEN_DIALOG")
        frame:SetFrameLevel(10)
        -- lnui: ESC 关闭支持。只有倒计时结束后才把窗口注册进 UISpecialFrames，倒计时期间 ESC 不生效；窗口隐藏时再摘掉，避免残留名字被后续 ESC 误触发
        local frameName = frame:GetName()

        local function SetEscCloseable(enable)
            if not frameName then return end

            for i = #UISpecialFrames, 1, -1 do
                if UISpecialFrames[i] == frameName then
                    table.remove(UISpecialFrames, i)
                end
            end

            if enable then
                table.insert(UISpecialFrames, frameName)
            end
        end

        frame:SetScript("OnHide", function(self)

            if self.timer then
                self.timer:Cancel()
                self.timer = nil
            end

            -- lnui: 关闭后要退出 ESC 关闭列表，否则这个窗口名会一直留在 UISpecialFrames 里
            SetEscCloseable(false)
            -- lnui: 徽标已挂在窗口本体下，随窗口自动隐藏，这里不再手动 Hide
        end)

        if frame.SetTitle then
            frame:SetTitle("老农整合包 - 更新说明")
        elseif frame.TitleText then
            frame.TitleText:SetText("老农整合包 - 更新说明")
        elseif _G[frame:GetName() .. "TitleText"] then
            _G[frame:GetName() .. "TitleText"]:SetText("老农整合包 - 更新说明")
        end

        local function ScrubElement(r)
            if not r then return end
            if r.SetAlpha then r:SetAlpha(0) end
            if r.SetTexture then pcall(r.SetTexture, r, nil) end
            if r.Hide then r:Hide() end
        end

        if ButtonFrameTemplate_HidePortrait then
            ButtonFrameTemplate_HidePortrait(frame)
        end

        if frame.PortraitContainer then
            frame.PortraitContainer:Hide()

            local function ScrubPortraitSubtree(f)
                if not f then return end

                for i = 1, f:GetNumRegions() do
                    ScrubElement(select(i, f:GetRegions()))
                end

                for i = 1, f:GetNumChildren() do
                    ScrubPortraitSubtree(select(i, f:GetChildren()))
                end
            end

            ScrubPortraitSubtree(frame.PortraitContainer)
        end

        for _, name in ipairs({
            "PortraitFrame", "portraitFrame", "PortraitFrameBg", "Portrait", "portrait",
        }) do
            ScrubElement(frame[name])
        end

        for i = 1, frame:GetNumRegions() do
            local region = select(i, frame:GetRegions())
            local rname = region.GetName and region:GetName()

            if rname and rname:lower():find("portrait") then
                ScrubElement(region)
            end
        end

        local titleText = frame.TitleText
            or (frame.TitleContainer and frame.TitleContainer.TitleText)
            or _G[(frame:GetName() or "") .. "TitleText"]

        if titleText then
            titleText:ClearAllPoints()
            titleText:SetPoint("TOP", frame, "TOP", 0, -6)
            local fontFile, size, flags = titleText:GetFont()

            if fontFile and size then
                titleText:SetFont(fontFile, math.max(8, math.floor(size + 0.5) - 1), flags or "")
            end
        end

        local FRAME_INSET_MARGIN = 12
        local CONTENT_MARGIN = 18
        local SCROLLBAR_WIDTH = 28

        if frame.Inset then
            frame.Inset:ClearAllPoints()
            frame.Inset:SetPoint("TOPLEFT", frame, "TOPLEFT", FRAME_INSET_MARGIN, -18)
            frame.Inset:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -FRAME_INSET_MARGIN, FRAME_INSET_MARGIN)

            if not frame.Inset.Bg then
                frame.Inset.Bg = frame.Inset:CreateTexture(nil, "BACKGROUND")
                frame.Inset.Bg:SetAllPoints(frame.Inset)
            end

            frame.Inset.Bg:SetTexture("Interface\\AuctionFrame\\AuctionHouseFrameBg")
            frame.Inset.Bg:SetTexCoord(0, 1, 0, 1)
        end

        local insetParent = frame.Inset or frame
        -- lnui: 徽标改为窗口的子框，随窗口一起显示/隐藏；层级单独算，始终压在本窗口（含其所有内部子框）之上
        local logoFrame = CreateFrame("Frame", nil, frame)
        logoFrame:SetSize(110, 110)
        logoFrame:SetPoint("TOPLEFT", frame, "TOPLEFT", -50, 65)
        logoFrame:EnableMouse(false)
        local logo = logoFrame:CreateTexture(nil, "OVERLAY")
        logo:SetTexture("Interface\\AddOns\\!!!163UI!!!\\Textures\\UI2-logo.blp")
        logo:SetAllPoints(logoFrame)
        logo:SetDrawLayer("OVERLAY", 7)
        -- lnui: 之前只取创建时的 frame level + 1，窗口随后 Raise() 层级升高，徽标就被正文压住了；改为每次显示都重算一次
        local function MaxDescendantLevel(f)
            local maxLevel = f:GetFrameLevel() or 0
            if not f.GetNumChildren then return maxLevel end

            for i = 1, f:GetNumChildren() do
                local child = select(i, f:GetChildren())

                if child and child ~= logoFrame then
                    local childLevel = MaxDescendantLevel(child)
                    if childLevel > maxLevel then maxLevel = childLevel end
                end
            end

            return maxLevel
        end

        local function SyncLogoLayer()
            logoFrame:SetFrameStrata(frame:GetFrameStrata())
            logoFrame:SetFrameLevel(MaxDescendantLevel(frame) + 1)
        end

        SyncLogoLayer()
        frame:HookScript("OnShow", function()
            logoFrame:Show()
            SyncLogoLayer()
        end)

        frame.logoFrame = logoFrame
        local confirmBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
        confirmBtn:SetSize(120, 25)
        confirmBtn:SetPoint("BOTTOM", frame, "BOTTOM", 0, 18)
        confirmBtn:SetText("知道了")
        confirmBtn:SetScript("OnClick", function() frame:Hide() end)
        local scrollFrame = CreateFrame("ScrollFrame", nil, insetParent, "UIPanelScrollFrameTemplate")
        scrollFrame:SetPoint("TOPLEFT", insetParent, "TOPLEFT", CONTENT_MARGIN, -22)
        scrollFrame:SetPoint("BOTTOM", confirmBtn, "TOP", 0, 4)
        scrollFrame:SetPoint("LEFT", insetParent, "LEFT", CONTENT_MARGIN, 0)
        scrollFrame:SetPoint("RIGHT", insetParent, "RIGHT", -SCROLLBAR_WIDTH, 0)

        if scrollFrame.ScrollBar then
            scrollFrame.ScrollBar:ClearAllPoints()
            scrollFrame.ScrollBar:SetPoint("TOPLEFT", scrollFrame, "TOPRIGHT", 0, 0)
            scrollFrame.ScrollBar:SetPoint("BOTTOMLEFT", scrollFrame, "BOTTOMRIGHT", 0, 0)
        end

        local content = CreateFrame("EditBox", nil, scrollFrame)
        content:SetPoint("TOPLEFT", scrollFrame, "TOPLEFT", 0, 0)
        content:SetWidth(1)
        content:SetHeight(1)
        content:SetMultiLine(true)
        content:SetAutoFocus(false)
        content:SetFontObject("GameFontHighlight")
        content:SetTextInsets(10, 10, 10, 10)
        content:SetEnabled(false)
        content:SetMouseClickEnabled(false)
        content:SetMouseMotionEnabled(false)
        content:SetText([[|cff19CCF9[2026年12月13日更新内容][635版]：|r
1.老农工具箱(LNui)升级到20261213
|cff959697  -- 新增大秘境赛季统计面板(复刻 Exwind 大米面板)；点击头像切换查看其他角色|r
2.集合石(MeetingStoneFoehn)升级到2.4.0
3.错误提示增强(!BaudErrorFrame)升级到20261212
4.PVP战场框体(BattleGroundEnemiesFixed)升级到12.1.7.2
5.幻化装备提示(CanIMogIt)升级到12.1.7-3
6.Cell团队框架(Cell)升级到327_MiliUI
7.冷却管理器(Coolinator)升级到196
8.装备装等观察(ItemInfoOverlay)升级到2.5.2
9.坐骑收集增强(MountJournalEnhanced)升级到2.58.0
10.团长工具(MRT)升级到5350
11.全职业天赋汇总(MurlokExport) 升级到20261212.133643
12.姓名板助手(Platynator)升级到556
13.自动交接任务(AutoTurnIn)修复忽略NPC功能
14.CD就绪(CooldownDone)升级到2.1.2
15.传送门通报(TeleportAnnouncer)升级到1.9.2
16.右键菜单增强(EnhancedMenu)升级到20261212
17.鼠标提示增强(TipTac)升级到26.12.12
18.家宅装饰清单(HousingCodex)升级到3.8.2
19.技能冷却计时(MinimalistCooldownEdge)升级到4.7.9
20.背包增强插件(Baganator)升级到874
21.便捷小工具插件(Plumber)升级到1.9.7-h
22.技能超距提示(tullaRange)升级到12.2.2

|cffFF7D00温馨提示：更多历史更新，可通过[|r |cff19CCF9老|cffffb300农|cffD56AFF插|cffFF6BED件|cffFF2AA5中|cff96ff00心|r |CFFFFFFFF-|r |cffFFD100更新记录|r |cffFF7D00]查看。|r]])
        -- lnui: 原来正文高度直接取滚动区高度，滚动条没有余量，第 8 条以后的更新内容滚不出来；这里按真实文字高度重算
        local function SyncContentSize()
            local w = scrollFrame:GetWidth()
            if not w or w <= 1 then return end
            content:SetWidth(w)

            if not frame.measureText then
                frame.measureText = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
                frame.measureText:SetJustifyH("LEFT")
                frame.measureText:SetJustifyV("TOP")
                frame.measureText:Hide()
            end

            local measure = frame.measureText
            measure:SetWidth(math.max(w - 20, 60))
            measure:SetText(content:GetText() or "")
            local textHeight = measure:GetStringHeight() or 0
            measure:SetText("")
            content:SetHeight(math.max(textHeight + 22, (scrollFrame:GetHeight() or 0) + 1))
            scrollFrame:SetVerticalScroll(0)
        end

        scrollFrame:SetScrollChild(content)
        SyncContentSize()
        frame:HookScript("OnShow", SyncContentSize)

        if frame.CloseButton then
            frame.CloseButton:Disable()
            frame.CloseButton:SetAlpha(0.5)
        end

        local countdown = 6
        confirmBtn:SetEnabled(false)
        confirmBtn:SetText("知道了 (" .. countdown .. "秒)")
        frame.timer = C_Timer.NewTicker(1, function()
            countdown = countdown - 1

            if countdown > 0 then
                confirmBtn:SetText("知道了 (" .. countdown .. "秒)")
            else
                confirmBtn:SetText("知道了")
                confirmBtn:SetEnabled(true)

                if frame.CloseButton then
                    frame.CloseButton:Enable()
                    frame.CloseButton:SetAlpha(1)
                end

                -- lnui: 倒计时走完，这时才允许 ESC 关闭本窗口
                SetEscCloseable(true)

                if frame.timer then
                    frame.timer:Cancel()
                    frame.timer = nil
                end
            end
        end)

        frame:Show()
        -- lnui: 布局落定后再校准一次正文尺寸，避免 OnShow 时滚动区宽度还没算出来
        C_Timer.After(0, SyncContentSize)
        -- lnui: 显示后再抬一次，确保排在同时弹出的其它提示框之前；抬完必须重新对齐徽标层级，否则徽标又被压在窗口下面
        if not InCombatLockdown() then
            frame:Raise()
            SyncLogoLayer()
        end

        -- lnui: 等这一帧彻底结束（模板/子框层级都补齐）后再对齐一次，双保险
        C_Timer.After(0, SyncLogoLayer)
        -- lnui: 真正弹出后才记为已看过，避免排队等待期间重载/小退导致更新说明以后都不再弹
        VC_DB.lastShownVersion = version
        VC_DB.firstRun = false
    end

    function VC:BroadcastToGuild()

        if IsInGuild() then
            local success, err = pcall(function()
                C_ChatInfo.SendAddonMessage(prefix, tostring(version), "GUILD")
            end)

            if not success and VC_DB.firstRun then
            end
        end
    end

    function VC:BroadcastToGroup()
        local inGroup = IsInGroup() or IsInRaid()
        if not inGroup then return end
        local _, instanceType = IsInInstance()
        local channel

        if instanceType == "pvp" or instanceType == "arena" then
            channel = "BATTLEGROUND"
        elseif instanceType == "party" or instanceType == "raid" or instanceType == "scenario" then
            channel = "INSTANCE_CHAT"
        else
            channel = IsInRaid() and "RAID" or "PARTY"
        end

        local success, err = pcall(function()
            C_ChatInfo.SendAddonMessage(prefix, tostring(version), channel)
        end)

        if not success and VC_DB.firstRun then
        end
    end

    function VC:OnGroupUpdate()
        local currentlyInGroup = IsInGroup() or IsInRaid()

        if not self.wasInGroup and currentlyInGroup then
            C_Timer.After(1, function()
                self:BroadcastToGroup()
            end)
        end

        self.wasInGroup = currentlyInGroup
    end

    function VC:OnChatMessage(addonPrefix, message, channelType, sender)
        if addonPrefix ~= prefix then return end
        local playerName = UnitName("player")
        local senderName = sender and (sender:match("^([^-]+)") or sender)
        if senderName == playerName then return end
        local remoteVersion = tonumber(message)
        if not remoteVersion then return end
        if remoteVersion < minVersion then return end
        local currentTime = time()
        local lastNotify = VC_DB.lastNotify or 0

        if remoteVersion > version and (currentTime - lastNotify >= 43200) then
            VC_DB.lastNotify = currentTime
            print("|TInterface/AddOns/LNui/Media/laonong:20|t|cff19CCF9[老农整合包]:|r "..format("|cFFFFFF00检测到您使用的老农整合包已过期，请及时更新！|r", remoteVersion))

            if VC_DB.enableSound then
                pcall(function()
                    PlaySound(8959, "Master")
                end)
            end
        end
    end

    function VC:ToggleSound()
        VC_DB.enableSound = not VC_DB.enableSound
    end
end