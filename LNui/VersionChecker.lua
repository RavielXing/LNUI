U1PLUG["VersionChecker"] = function()
    local addonName = "VersionChecker"
    local VC = CreateFrame("Frame")
    local prefix = "LNui_Version"
    local version = 397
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
        title:SetText("|cff19CCF9老农整合包|r|cffFFFFFF-更新说明|r")
        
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
        
        content:SetText([[|cff19CCF9[2025年12月5日更新内容][397版]：|r
|cffFF80001.修复已知Bug(发自内心感谢 KeiraMetz @ NGA)|r
2.老农小功能集(LNui)升级到20251203
3.拍卖小助手(Auctionator)升级到305
4.背包增强插件(Baganator)升级到771
5.任务指南(BtWQuests)升级到2.58.0
军团再临（30.18），地心之战（10.2），巨龙时代（12.10）
6.幻化装备提示(CaerdonWardrobe)升级到4.6.0
7.团队报警(DBM-Core)升级到12.0.8
8.DBM五人副本模块(DBM-Dungeons)升级到221
9.大米战利品查询(KeystoneLoot)升级到1.10.10
10.按钮美化(Masque)升级到11.2.7
11.全职业天赋汇总(MurlokExport)升级到20251204.012144
12.便捷小工具插件(Plumber)升级到1.8.1
13.稀有精英探测(RareScanner)升级到11.2.7
14.SUF头像增强(ShadowedUnitFrames)升级到4.4.14
15.背包物品同步(Syndicator)升级到251
16.任务指示线(WaypointUI)升级到1.1.2
17.游戏界面移动(BlizzMove)升级到3.7.16
18.地图全笔记(HandyNotes_MapNotes)升级到3.1.9
19.头像血条颜色(HealthBarColor)升级到3.6.0
20.商人界面扩展(Krowi_ExtendedVendorUI)升级到15.0
21.坐骑收集增强(MountsJournal)升级到11.2.22
22.大米路线规划(MythicDungeonTools)升级到5.8.0
23.传送菜单(TeleportMenu)升级到11.4
24.聊天过滤器(WindChatFilter)升级到1.7.5
25.团队框架(Cell)升级到270
26.坐骑能量条美化(DragonSpeed)下架
|cffFF1A1A（Interface\AddOns文件夹下，请删除DragonSpeed文件夹）|r
27.库文件(!!!Libs)升级到20251204
28.AFK屏保(AFKS)升级到1.10.4
29.家宅伴侣(HomeBound)新增，v1.11 电视卫士汉化版
30.多米诺动作条(Dominos)升级到11.2.10

|cffFFD100温馨提示：
更多历史更新，可通过[ |cff19CCF9老农插件中心|r-|cff19CCF9更|r|cffffb300新|r|cffD56AFF记|r|cffFF2AA5录|r ]查看。|r]])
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
            print("|cff19CCF9[{老农}老农整合包]|r: "..format("发现新版本 |cFFFFFF00(%s版)|r 可用！请及时更新。", remoteVersion))
            self:PlayUpdateAlert()  -- 语音提醒
        end
    end

    -- 播放更新提示音效
    function VC:PlayUpdateAlert()
        PlaySound(962, "Master")  -- 使用系统提示音效ID
    end

    -- 手动触发版本检查（已注释）
    -- SLASH_VERSIONCHECK1 = "/vc"
    -- SlashCmdList["VERSIONCHECK"] = function()
    --     VC:BroadcastToGuild()
    --     VC:BroadcastToGroup()
    --     print("|cff19CCF9老农整合包:|r 已广播版本信息。")
    -- end
end