U1PLUG["VersionChecker"] = function()
    local addonName = "VersionChecker"
    local VC = CreateFrame("Frame")
    local prefix = "LNui_Version"
    local version = 642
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

        -- 左上角 logo 悬停闪电：复用“活动”按钮同款 3D 闪电（场景 1695 / 模型 166337），移入显示、移开隐藏
        do
            local VC_LIGHTNING_SCENE_ID = 1695
            local VC_LIGHTNING_MODEL_ID = 166337
            local VC_LIGHTNING_CANVAS = 320
            local VC_LIGHTNING_SCALE = 2.0
            local VC_ALPHA_MIN, VC_ALPHA_MAX = 0.3, 0.85
            local VC_BREATH_PERIOD = 3.6

            local scene, actor
            local modelBroken = false
            local fallbackTex, fallbackDriver

            -- 单独透明悬停层：logoFrame 原本不接鼠标，且超出窗口左上角的部分也能稳定收到 OnEnter/OnLeave
            local hoverLayer = CreateFrame("Frame", nil, logoFrame)
            hoverLayer:SetAllPoints(logoFrame)
            hoverLayer:EnableMouse(true)
            hoverLayer:RegisterForDrag("LeftButton")
            hoverLayer:SetScript("OnDragStart", function() frame:StartMoving() end)
            hoverLayer:SetScript("OnDragStop", function() frame:StopMovingOrSizing() end)

            -- logo 贴图保持 OVERLAY 7，闪电放同 logoFrame 内的 ARTWORK 层（垫在 logo 下、不遮 logo）
            local function SyncOverlayLevels()
                local lvl = MaxDescendantLevel(frame) + 1
                logoFrame:SetFrameStrata(frame:GetFrameStrata())
                logoFrame:SetFrameLevel(lvl)
                hoverLayer:SetFrameStrata(logoFrame:GetFrameStrata())
                hoverLayer:SetFrameLevel(lvl + 1)
                if scene then
                    scene:SetFrameStrata(logoFrame:GetFrameStrata())
                    scene:SetFrameLevel(lvl)
                end
            end

            local elapsed = 0
            local function EnsureLightning()
                if modelBroken or (scene and actor) or fallbackTex then return end

                local ok = pcall(function()
                    scene = CreateFrame("ModelScene", nil, logoFrame, "NonInteractableModelSceneMixinTemplate")
                    scene:Hide()
                    scene:EnableMouse(false)
                    scene:SetDrawLayer("ARTWORK", 0)
                    scene:SetFrameStrata(logoFrame:GetFrameStrata())
                    scene:SetFrameLevel(logoFrame:GetFrameLevel())
                    scene:SetSize(VC_LIGHTNING_CANVAS, VC_LIGHTNING_CANVAS)
                    scene:SetPoint("CENTER", logo, "CENTER")
                    scene:TransitionToModelSceneID(VC_LIGHTNING_SCENE_ID, CAMERA_TRANSITION_TYPE_IMMEDIATE, CAMERA_MODIFICATION_TYPE_MAINTAIN)
                    actor = scene:GetActorByTag("target")
                end)

                if ok and actor then
                    local okModel = pcall(function()
                        actor:SetModelByFileID(VC_LIGHTNING_MODEL_ID)
                        local scaleBefore = (actor.GetScale and actor:GetScale()) or 1
                        local reqBefore = actor.GetRequestedScale and actor:GetRequestedScale() or scaleBefore
                        local px, py, pz = actor:GetPosition()
                        if actor.SetRequestedScale then actor:SetRequestedScale(reqBefore * VC_LIGHTNING_SCALE) end
                        if actor.SetScale then actor:SetScale(scaleBefore * VC_LIGHTNING_SCALE) end
                        if px and py and pz and actor.SetPosition then
                            actor:SetPosition(px / VC_LIGHTNING_SCALE, py / VC_LIGHTNING_SCALE, pz / VC_LIGHTNING_SCALE)
                        end
                        actor:SetAlpha(VC_ALPHA_MIN)
                    end)
                    if okModel then return end
                end

                if scene then scene:Hide() end
                scene, actor = nil, nil
                modelBroken = true

                -- 3D 不可用时的轻量兜底：外圈呼吸光晕
                local okTex, tex = pcall(function()
                    local t = logoFrame:CreateTexture(nil, "ARTWORK", nil, 0)
                    t:SetTexture("Interface\\UnitPowerBarAlt\\Atramedes_Circular_Flash")
                    t:SetBlendMode("ADD")
                    t:SetSize(VC_LIGHTNING_CANVAS * 0.62, VC_LIGHTNING_CANVAS * 0.62)
                    t:SetPoint("CENTER", logo, "CENTER")
                    t:Hide()
                    return t
                end)
                if okTex then
                    fallbackTex = tex
                    fallbackDriver = CreateFrame("Frame", nil, logoFrame)
                    fallbackDriver:Hide()
                    fallbackDriver:SetScript("OnUpdate", function(_, dt)
                        elapsed = elapsed + dt
                        local phase = (elapsed % VC_BREATH_PERIOD) / VC_BREATH_PERIOD
                        local wave = (0.5 + 0.5 * math.cos(phase * 2 * math.pi)) ^ 0.7
                        fallbackTex:SetAlpha(0.2 + 0.45 * wave)
                    end)
                end
            end

            local function setLightningShown(shown)
                if shown then
                    SyncOverlayLevels()
                    EnsureLightning()
                    elapsed = 0
                    if scene and actor then
                        scene:SetScript("OnUpdate", function(self, dt)
                            elapsed = elapsed + dt
                            local phase = (elapsed % VC_BREATH_PERIOD) / VC_BREATH_PERIOD
                            local wave = (0.5 + 0.5 * math.cos(phase * 2 * math.pi)) ^ 0.7
                            actor:SetAlpha(VC_ALPHA_MIN + (VC_ALPHA_MAX - VC_ALPHA_MIN) * wave)
                        end)
                        scene:Show()
                    elseif fallbackTex and fallbackDriver then
                        fallbackTex:Show()
                        fallbackDriver:Show()
                    end
                else
                    if scene then
                        scene:SetScript("OnUpdate", nil)
                        scene:Hide()
                    end
                    if fallbackTex then fallbackTex:Hide() end
                    if fallbackDriver then
                        fallbackDriver:Hide()
                    end
                end
            end

            hoverLayer:SetScript("OnEnter", function() setLightningShown(true) end)
            hoverLayer:SetScript("OnLeave", function() setLightningShown(false) end)
            logoFrame:HookScript("OnShow", SyncOverlayLevels)
            frame:HookScript("OnHide", function() setLightningShown(false) end)
        end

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
        content:SetText([[|cff19CCF9[2026年12月27日更新内容][642版]：|r
1.新年彩蛋
2.家宅装饰清单(HousingCodex)升级到4.1.1
3.装备装等观察(ItemInfoOverlay)升级到3.0.1-2
4.大米战利品查询(KeystoneLoot)升级到2.19.4
5.技能冷却计时(MinimalistCooldownEdge)升级到4.8.0
6.全职业天赋汇总(MurlokExport) 升级到20261225.043349
7.稀有精英探测(RareScanner)升级到12.1.7.5
8.传送菜单(TeleportMenu)升级到13.1-7
9.老农插件中心(!!!163UI!!!)升级到20261224
10.拍卖小助手(Auctionator)升级到361
11.Cell团队框架(Cell)升级到341_MiliUI
12.客人订单助手(DFCN_PatronOffers)升级到2.02
13.集合石(MeetingStoneFoehn)升级到2.5.0
14.姓名板助手(Platynator)升级到558
15.冷却管理器(Coolinator)升级到202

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