U1PLUG["VersionChecker"] = function()
    local addonName = "VersionChecker"
    local VC = CreateFrame("Frame")
    local prefix = "LNui_Version"
    local version = 458
    local minVersion = 1.0
    
    -- 12.0优化：使用更规范的SavedVariables命名，避免全局冲突
    -- 建议在实际使用时在.toc文件中定义：## SavedVariables: LNuiVersionCheckerDB
    local function InitDB()
        if not LNuiVersionCheckerDB then
            LNuiVersionCheckerDB = {}
        end
        -- 设置默认值
        LNuiVersionCheckerDB.lastNotify = LNuiVersionCheckerDB.lastNotify or 0
        LNuiVersionCheckerDB.lastShownVersion = LNuiVersionCheckerDB.lastShownVersion or 0
        LNuiVersionCheckerDB.firstRun = LNuiVersionCheckerDB.firstRun or true
        return LNuiVersionCheckerDB
    end
    
    local VC_DB = InitDB()
    
    -- 12.0优化：使用更现代的初始化方式，支持ADDON_LOADED和PLAYER_LOGIN
    local isInitialized = false
    
    local function OnEvent(self, event, ...)
        if event == "ADDON_LOADED" then
            local loadedAddon = ...
            if loadedAddon == addonName then
                -- 插件自身加载完成，此时SavedVariables已可用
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
        -- 12.0优化：检查API可用性，提供优雅降级
        if not C_ChatInfo then
            print("|cff19CCF9[老农整合包]:|r 版本检测功能需要C_ChatInfo API支持")
            return
        end
        
        -- 注册版本检测通信前缀
        local success, err = pcall(function()
            C_ChatInfo.RegisterAddonMessagePrefix(prefix)
        end)
        
        if not success then
            print("|cff19CCF9[老农整合包]:|r 版本检测前缀注册失败: " .. tostring(err))
            return
        end
        
        -- 安全比较版本号，显示更新说明
        if version > (VC_DB.lastShownVersion or 0) then
            self:ShowUpdateNotes()
            VC_DB.lastShownVersion = version
            VC_DB.firstRun = false
        end
        
        -- 上线后5分钟向公会广播
        -- 12.0优化：使用更可靠的延迟机制
        local delay = 300 -- 5分钟
        C_Timer.After(delay, function()
            self:BroadcastToGuild()
        end)
        
        -- 注册接收处理和队伍变化事件
        -- 12.0优化：使用更精确的GROUP_ROSTER_UPDATE处理
        self:RegisterEvent("CHAT_MSG_ADDON")
        self:RegisterEvent("GROUP_ROSTER_UPDATE")
        self:RegisterEvent("PLAYER_ENTERING_WORLD") -- 新增：进入世界时检查队伍状态
        
        self:SetScript("OnEvent", function(_, event, ...)
            if event == "CHAT_MSG_ADDON" then
                self:OnChatMessage(...)
            elseif event == "GROUP_ROSTER_UPDATE" or event == "PLAYER_ENTERING_WORLD" then
                self:OnGroupUpdate()
            end
        end)
    end

    -- 显示更新说明
    function VC:ShowUpdateNotes()
        -- 创建主窗口
        local frame = CreateFrame("Frame", "VersionCheckerUpdateFrame", UIParent, "BasicFrameTemplateWithInset")
        frame:SetSize(500, 400)
        frame:SetPoint("CENTER")
        frame:SetMovable(true)
        frame:SetClampedToScreen(true)
        frame:EnableMouse(true)
        frame:RegisterForDrag("LeftButton")
        frame:SetScript("OnDragStart", frame.StartMoving)
        frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
        frame:SetFrameStrata("DIALOG")
        
        -- 12.0优化：添加窗口关闭时的清理逻辑
        frame:SetScript("OnHide", function(self)
            if self.timer then
                self.timer:Cancel()
                self.timer = nil
            end
        end)
        
        -- 添加LOGO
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
        
        content:SetText([[|cff19CCF9[2026年3月17日更新内容][458版]：|r
1.新增：恶龙咆哮采用双重确认机制，减少误报（感谢 男爵凯恩 @ NGA）
2.新增：拍卖行购物助手（感谢 独处。 @ NGA）
3.新增：头像和目标血条数值简化“万亿”
4.大脚工匠(BFCraftsman)升级到21
5.PVP战场框体(BattleGroundEnemiesFixed)升级到12.0.1.17
6.大米战利品查询(KeystoneLoot)升级到2.1.2
7.技能冷却计时(MinimalistCooldownEdge)升级到3.4.6
8.全职业天赋汇总(MurlokExport)升级到20260315.020730
9.直观客人订单列表(PatronOffers)各模块升级到8.3.2
10.便捷小工具插件(Plumber)升级到1.8.9-d
11.稀有精英探测(RareScanner)升级到12.0.1.15
12.角色进度查询(SavedInstances)升级到12.0.3
13.拍卖小助手(Auctionator)升级到319
14.背包增强插件(Baganator)升级到793
15.地图标记(HandyNotes)各模块升级到142
16.装备比较评分(Pawn)升级到2.13.7
17.姓名板助手(Platynator)升级到347
18.背包物品同步(Syndicator)升级到264
19.世界任务增强(WorldQuestTracker)升级到12.0.1.553
20.CD就緒(CooldownDone)回归（1.6.1）
21.多米诺动作条(Dominos)升级到11.2.19
22.家宅装饰清单(HomeBound)升级到1.35_CN
23.老农聊天条(LNuiChat)升级到20260315
24.饰品管理(GearBar)新增
25.坐骑收藏增强(MountJournalEnhanced)升级到2.53.3
26.大米路线规划(MythicDungeonTools)升级到6.0.7
27.地图NPC标记(RoyMapGuide)升级到1.3
28.SUF头像增强(ShadowedUnitFrames)升级到4.4.29
29.库文件(!!!Libs)升级到20260316
30.鼠标提示增强(TipTac)升级到26.03.15
31.控制技能提示(MiniCC)升级到2.34.0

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
        frame.timer = C_Timer.NewTicker(1, function()
            countdown = countdown - 1
            if countdown > 0 then
                confirmBtn:SetText("知道了 ("..countdown.."秒)")
            else
                confirmBtn:SetText("知道了")
                confirmBtn:SetEnabled(true)
                frame.CloseButton:Enable() -- 启用关闭按钮
                frame.CloseButton:SetAlpha(1) -- 恢复不透明度
                if frame.timer then
                    frame.timer:Cancel()
                    frame.timer = nil
                end
            end
        end)
        
        -- 显示窗口
        frame:Show()
    end

    -- 向公会广播
    function VC:BroadcastToGuild()
        if IsInGuild() then
            -- 12.0优化：添加错误处理，防止通信失败导致脚本错误
            local success, err = pcall(function()
                C_ChatInfo.SendAddonMessage(prefix, tostring(version), "GUILD")
            end)
            if not success and VC_DB.firstRun then
                -- 仅首次运行时输出调试信息，避免刷屏
                -- print("|cff19CCF9[老农整合包]:|r 公会广播失败: " .. tostring(err))
            end
        end
    end

    -- 向队伍广播（支持副本频道）
    function VC:BroadcastToGroup()
        local inGroup = IsInGroup() or IsInRaid()
        if not inGroup then return end

        local _, instanceType = IsInInstance()
        local channel
        
        -- 12.0优化：更精确地判断频道类型
        if instanceType == "pvp" or instanceType == "arena" then
            channel = "BATTLEGROUND"       -- 战场/竞技场
        elseif instanceType == "party" or instanceType == "raid" or instanceType == "scenario" then
            channel = "INSTANCE_CHAT"       -- 5人本/团队本/场景战役
        else
            -- 野外队伍，根据是否在团队选择频道
            channel = IsInRaid() and "RAID" or "PARTY"
        end
        
        -- 12.0优化：添加错误处理
        local success, err = pcall(function()
            C_ChatInfo.SendAddonMessage(prefix, tostring(version), channel)
        end)
        
        if not success and VC_DB.firstRun then
            -- print("|cff19CCF9[老农整合包]:|r 队伍广播失败: " .. tostring(err))
        end
    end

    -- 队伍更新处理
    function VC:OnGroupUpdate()
        -- 12.0优化：更精确地检测队伍状态变化
        local currentlyInGroup = IsInGroup() or IsInRaid()
        
        -- 检查是否新加入队伍（从不在队伍到在队伍）
        if not self.wasInGroup and currentlyInGroup then
            -- 延迟一点发送，确保频道已完全建立
            C_Timer.After(1, function()
                self:BroadcastToGroup()
            end)
        end
        
        -- 更新队伍状态
        self.wasInGroup = currentlyInGroup
    end

    -- 消息接收处理
    function VC:OnChatMessage(addonPrefix, message, channelType, sender)
        if addonPrefix ~= prefix then return end
        
        -- 12.0优化：更严格的自身消息过滤
        local playerName = UnitName("player")
        local senderName = sender and (sender:match("^([^-]+)") or sender) -- 移除服务器后缀
        if senderName == playerName then return end  -- 忽略自己
        
        local remoteVersion = tonumber(message)
        if not remoteVersion then return end
        if remoteVersion < minVersion then return end    -- 版本兼容性检查
        
        -- 新版本检测（12小时内只提醒一次）
        local currentTime = time()
        local lastNotify = VC_DB.lastNotify or 0
        
        if remoteVersion > version and (currentTime - lastNotify >= 43200) then
            VC_DB.lastNotify = currentTime
            print("|cff19CCF9[老农整合包]:|r "..format("发现新版本 |cFFFFFF00(%s版)|r 可用！请及时更新。", remoteVersion))
            
            -- 12.0优化：可选的音效提醒（需要用户确认）
            -- if VC_DB.enableSound then
            --     PlaySound(962, "Master")
            -- end
        end
    end

    -- 12.0新增：手动触发版本检查（可选功能）
    --[[
    function VC:ManualCheck()
        self:BroadcastToGuild()
        self:BroadcastToGroup()
        print("|cff19CCF9老农整合包:|r 已广播版本信息。")
    end
    
    -- 注册斜杠命令
    SLASH_VERSIONCHECK1 = "/vc"
    SLASH_VERSIONCHECK2 = "/versioncheck"
    SlashCmdList["VERSIONCHECK"] = function()
        VC:ManualCheck()
    end
    --]]
end