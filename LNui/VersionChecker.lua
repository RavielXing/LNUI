U1PLUG["VersionChecker"] = function()
    local addonName = "VersionChecker"
    local VC = CreateFrame("Frame")
    local prefix = "LNui_Version"
    local version = 450
    local minVersion = 1.0

    -- 修复点：确保数据库字段总是存在
    VC_DB = VC_DB or {}
    VC_DB.lastNotify = VC_DB.lastNotify or 0
    VC_DB.lastShownVersion = VC_DB.lastShownVersion or 0  -- 确保这个字段存在

    -- 初始化
    VC:RegisterEvent("PLAYER_LOGIN")
    VC:SetScript("OnEvent", function(self, event, ...)
        if event == "PLAYER_LOGIN" then
            self:Initialize()
        end
    end)

    function VC:Initialize()
        -- 注册版本检测通信
        C_ChatInfo.RegisterAddonMessagePrefix(prefix)
        
        -- 修复点：安全比较版本号
        if version > (VC_DB.lastShownVersion or 0) then
            self:ShowUpdateNotes()
            VC_DB.lastShownVersion = version
        end
        
        -- 上线后5分钟向公会广播
        C_Timer.After(300, function()
            self:BroadcastToGuild()
        end)
        
        -- 注册接收处理和队伍变化事件
        self:RegisterEvent("CHAT_MSG_ADDON")
        self:RegisterEvent("GROUP_ROSTER_UPDATE")
        self:SetScript("OnEvent", function(_, event, ...)
            if event == "CHAT_MSG_ADDON" then
                self:OnChatMessage(...)
            elseif event == "GROUP_ROSTER_UPDATE" then
                self:OnGroupUpdate()
            end
        end)
    end

    -- 显示更新说明
    function VC:ShowUpdateNotes()
        -- 创建主窗口
        local frame = CreateFrame("Frame", nil, UIParent, "BasicFrameTemplateWithInset")
        frame:SetSize(500, 400)
        frame:SetPoint("CENTER")
        frame:SetMovable(true)
        frame:SetClampedToScreen(true)
        frame:EnableMouse(true)
        frame:RegisterForDrag("LeftButton")
        frame:SetScript("OnDragStart", frame.StartMoving)
        frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
        frame:SetFrameStrata("DIALOG")
        
        -- ==== 添加LOGO ====
        local logo = frame:CreateTexture(nil, "OVERLAY")
        logo:SetTexture("Interface\\AddOns\\!!!163UI!!!\\Textures\\UI2-logo.blp")
        logo:SetSize(110, 110)
        logo:SetPoint("TOPLEFT", -50, 65)
        logo:SetDrawLayer("OVERLAY", 7)
        
        -- 设置标题
        local title = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        title:SetPoint("TOP", 0, -5)
        title:SetText("|cff19CCF9老|cffffb300农|cffD56AFF整|cffFF2AA5合|cff3cff00包|r |CFFFFFFFF-|r |cffFFD100更新说明|r")
        
        -- 创建滚动框
        local scrollFrame = CreateFrame("ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
        scrollFrame:SetPoint("TOPLEFT", 10, -40)
        scrollFrame:SetPoint("BOTTOMRIGHT", -30, 50)
        
        -- 创建内容区域
        local content = CreateFrame("EditBox", nil, scrollFrame)
        content:SetSize(scrollFrame:GetWidth(), scrollFrame:GetHeight())
        content:SetMultiLine(true)
        content:SetAutoFocus(false)
        content:SetFontObject("GameFontHighlight")
        content:SetTextInsets(10, 10, 10, 10)
        
        -- 设置为只读，无法编辑
        content:SetEnabled(false)
        content:SetMouseClickEnabled(false)
        content:SetMouseMotionEnabled(false)
        
        content:SetText([[|cff19CCF9[2026年3月3日更新内容][450版]：|r
1.集合石(MeetingStone)新增12.01数据（感谢 电视卫士 @ NGA）
2.地图增强(Mapster)新增12.01数据
3.PVP战场框体(BattleGroundEnemiesFixed)升级到12.0.1.15
4.全职业天赋汇总(MurlokExport)升级到20260303.015706
5.姓名板助手(Platynator)升级到334
6.稀有精英探测(RareScanner)升级到12.0.1.
7.世界任务增强(WorldQuestTracker)升级到12.0.0.550
8.拍卖小助手(Auctionator)升级到317
9.SUF头像增强(ShadowedUnitFrames)升级到4.4.28
10.游戏界面移动(BlizzMove)升级到3.7.29
11.地图标记(HandyNotes)各模块升级到134
12.技能冷却计时(MinimalistCooldownEdge)升级到3.0.7
13.便捷小工具插件(Plumber)升级到1.8.8-c
14.传送菜单(TeleportMenu)升级到12.1
15.团员信息统计(AbyTeamStats)新增12.01数据（感谢 电视卫士 @ NGA）
16.老农聊天条(LNuiChat)升级到20260303
|cFFFFFF0017.打断提醒通报(SimpleInterruptAnnounce)下架，12版不起作用了
(Interface\AddOns下，请删除SimpleInterruptAnnounce、SimpleInterruptAnnounce_Config文件夹)|r

|cffFF7D00温馨提示：
更多历史更新，可通过[|r |cff19CCF9老|cffffb300农|cffD56AFF插|cffFF6BED件|cffFF2AA5中|cff96ff00心|r |CFFFFFFFF-|r |cffFFD100更新记录|r |cffFF7D00]查看。|r]])
        scrollFrame:SetScrollChild(content)
        
        -- 创建确认按钮
        local confirmBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
        confirmBtn:SetSize(120, 25)
        confirmBtn:SetPoint("BOTTOM", 0, 15)
        confirmBtn:SetText("知道了")
        confirmBtn:SetScript("OnClick", function() frame:Hide() end)
        
        -- 禁用右上角的关闭按钮
        frame.CloseButton:Disable()
        frame.CloseButton:SetAlpha(0.5) -- 半透明显示禁用状态
        
        -- 添加6秒倒计时功能
        local countdown = 6
        confirmBtn:SetEnabled(false)
        confirmBtn:SetText("知道了 ("..countdown.."秒)")
        
        -- 创建倒计时定时器
        local timer = C_Timer.NewTicker(1, function()
            countdown = countdown - 1
            if countdown > 0 then
                confirmBtn:SetText("知道了 ("..countdown.."秒)")
            else
                confirmBtn:SetText("知道了")
                confirmBtn:SetEnabled(true)
                frame.CloseButton:Enable() -- 启用关闭按钮
                frame.CloseButton:SetAlpha(1) -- 恢复不透明度
                if timer then
                    timer:Cancel()
                end
            end
        end)
        
        -- 窗口关闭时停止定时器
        frame:SetScript("OnHide", function()
            if timer then
                timer:Cancel()
            end
        end)
        
        -- 显示窗口
        frame:Show()
    end

    -- 向公会广播
    function VC:BroadcastToGuild()
        if IsInGuild() then
            C_ChatInfo.SendAddonMessage(prefix, tostring(version), "GUILD")
        end
    end

    -- 向队伍广播（支持副本频道）
    function VC:BroadcastToGroup()
        local inGroup = IsInGroup() or IsInRaid()
        if not inGroup then return end

        local _, instanceType = IsInInstance()
        local channel
        
        if instanceType == "pvp" or instanceType == "arena" then
            channel = "BATTLEGROUND"       -- 战场/竞技场
        elseif instanceType == "party" or instanceType == "raid" then
            channel = "INSTANCE_CHAT"       -- 5人本/团队本
        else
            channel = IsInRaid() and "RAID" or "PARTY"  -- 野外队伍
        end
        
        C_ChatInfo.SendAddonMessage(prefix, tostring(version), channel)
    end

    -- 队伍更新处理
    function VC:OnGroupUpdate()
        -- 检查是否新加入队伍
        if not self.wasInGroup and (IsInGroup() or IsInRaid()) then
            self:BroadcastToGroup()
        end
        -- 更新队伍状态
        self.wasInGroup = IsInGroup() or IsInRaid()
    end

    -- 消息接收处理
    function VC:OnChatMessage(addonPrefix, message, channelType, sender)
        if addonPrefix ~= prefix then return end
        if sender == UnitName("player") then return end  -- 忽略自己
        
        local remoteVersion = tonumber(message)
        if not remoteVersion then return end
        if remoteVersion < minVersion then return end    -- 版本兼容性检查
        
        -- 新版本检测（12小时内只提醒一次）
        if remoteVersion > version and (time() - (VC_DB.lastNotify or 0) >= 43200) then
            VC_DB.lastNotify = time()
            print("|cff19CCF9[老农整合包]:|r "..format("发现新版本 |cFFFFFF00(%s版)|r 可用！请及时更新。", remoteVersion))
            -- self:PlayUpdateAlert()  -- 语音提醒
        end
    end

    -- 播放更新提示音效
    -- function VC:PlayUpdateAlert()
        -- PlaySound(962, "Master")  -- 使用系统提示音效ID
    -- end

    -- 手动触发版本检查（已注释）
    -- SLASH_VERSIONCHECK1 = "/vc"
    -- SlashCmdList["VERSIONCHECK"] = function()
    --     VC:BroadcastToGuild()
    --     VC:BroadcastToGroup()
    --     print("|cff19CCF9老农整合包:|r 已广播版本信息。")
    -- end
end