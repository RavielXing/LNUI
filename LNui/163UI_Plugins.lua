local GetNumAddOns = GetNumAddOns or C_AddOns.GetNumAddOns
local GetAddOnMemoryUsage = GetAddOnMemoryUsage or C_AddOns.GetAddOnMemoryUsage
local UpdateAddOnMemoryUsage = UpdateAddOnMemoryUsage or C_AddOns.UpdateAddOnMemoryUsage
local addonName = ...
local skipTalkingHead
local talkingHeadHooked
local doubleClickSpace

_G["U1Toggle_ShuangJiKongGe"] = function(enable)
    doubleClickSpace = enable
end

local function CloseTalkingHead()
    if not TalkingHeadFrame then return end

    if TalkingHeadFrame.CloseImmediately then
        TalkingHeadFrame:CloseImmediately()
    else
        TalkingHeadFrame:Hide()
    end

    TalkingHeadFrame:Hide()

    if C_TalkingHead and C_TalkingHead.IgnoreCurrentTalkingHead then
        pcall(C_TalkingHead.IgnoreCurrentTalkingHead)
    end
end

U1PLUG["OpenBags"] = function()

    local function openBankBags()

        if BankFrame:IsVisible() then
            for i = NUM_TOTAL_EQUIPPED_BAG_SLOTS+1, (NUM_TOTAL_EQUIPPED_BAG_SLOTS + NUM_BANKBAGSLOTS) do
                OpenBag(i)
            end
        end
    end

    local function openPlayerBags()
        if InCombatLockdown() then return end

        if Baganator and Baganator.CallbackRegistry then
            Baganator.CallbackRegistry:TriggerEvent("BagShow")

            return
        end

        for i = 0, NUM_TOTAL_EQUIPPED_BAG_SLOTS do
            if not (IsBagOpen and IsBagOpen(i)) then
                if i == 0 and OpenBackpack then
                    OpenBackpack()
                else
                    OpenBag(i)
                end
            end
        end
    end

    CoreOnEvent("BANKFRAME_OPENED", openBankBags)
    CoreOnEvent("MAIL_SHOW", function()
        C_Timer.After(0, openPlayerBags)
    end)
end

U1PLUG["shuangjikongge"] = function()
    doubleClickSpace = true
    local _f = CreateFrame("Frame")
    _f:SetFrameStrata("LOW")
    _f:Show()
    _f:EnableKeyboard(true)
    _f:SetPropagateKeyboardInput(true);
    _f:SetScript("OnKeyDown", function(self, event, ...)

        if event == "SPACE" then
            if not doubleClickSpace then return end

            if self._lastSpace and GetTime() - self._lastSpace < 0.25 then
                self._lastSpace = nil
            else
                self._lastSpace = GetTime()

                return
            end

            if TalkingHeadFrame and TalkingHeadFrame:IsShown() then
                CloseTalkingHead()
            end

            if GossipFrame:IsShown() then
                if C_GossipInfo.GetNumAvailableQuests() > 0 or C_GossipInfo.GetNumActiveQuests() > 0 then return end
                local options = C_GossipInfo.GetOptions()

                if #options == 1 then
                    self._count = (self._count or 0) + 1
                    if self._count <= 2 then U1Message(LOCALE_zhCN and "你通过双击空格选择了唯一对话选项。" or "你通過雙擊空格選擇了唯一對話選項。") end
                    securecall(C_GossipInfo.SelectOption, options[1].gossipOptionID)
                end
            end

            if scanner_button and scanner_button:IsShown() and not InCombatLockdown() then
                scanner_button:Hide()
            end
        end
    end)
end

local function HookTalkingHead()
    if talkingHeadHooked or not TalkingHeadFrame then return end
    talkingHeadHooked = true
    TalkingHeadFrame:HookScript("OnShow", function()
        if skipTalkingHead then CloseTalkingHead() end
    end)

    if TalkingHeadFrame.PlayCurrent then
        hooksecurefunc(TalkingHeadFrame, "PlayCurrent", function()
            if skipTalkingHead then CloseTalkingHead() end
        end)
    end
end

local function ApplySkipTalkingHead()
    HookTalkingHead()
    if not TalkingHeadFrame then return end

    if skipTalkingHead then
        TalkingHeadFrame:UnregisterEvent("TALKINGHEAD_REQUESTED")
        CloseTalkingHead()
    else
        TalkingHeadFrame:RegisterEvent("TALKINGHEAD_REQUESTED")
    end
end

local talkingHeadWatcher = CreateFrame("Frame")
talkingHeadWatcher:RegisterEvent("ADDON_LOADED")
talkingHeadWatcher:RegisterEvent("PLAYER_LOGIN")
talkingHeadWatcher:RegisterEvent("TALKINGHEAD_REQUESTED")
talkingHeadWatcher:SetScript("OnEvent", function(_, event, arg)

    if event == "TALKINGHEAD_REQUESTED" then
        HookTalkingHead()

        if skipTalkingHead then
            CloseTalkingHead()
            C_Timer.After(0, CloseTalkingHead)
        end
    elseif event == "ADDON_LOADED" then
        if arg == "Blizzard_TalkingHeadUI" then
            ApplySkipTalkingHead()
        end
    elseif event == "PLAYER_LOGIN" then
        ApplySkipTalkingHead()
    end
end)

_G["U1Toggle_SkipTalkingHead"] = function(enable, loading)
    skipTalkingHead = enable

    if enable and not loading then
        local value, cfg = U1GetCfgValue("LNui", "shuangjikongge", true)

        if cfg and value then
            U1SaveDBValue(cfg, false)
            U1CfgCallBack(cfg, false, false)
            U1Message(LOCALE_zhCN and "已同时关闭“双击空格关闭台词窗口”功能。" or "已同時關閉「雙擊空格關閉臺詞窗口」功能。", 0.2, 1.0, 0.2)
            C_Timer.After(0, function()
                local u = UUI and UUI()

                if u and u.right and u.right.addonName and UUI.Right and UUI.Right.ShowPageBucket then
                    UUI.Right.ShowPageBucket(u.right.addonName)
                end
            end)
        end
    end

    ApplySkipTalkingHead()
end

U1PLUG["GameMenuGC"] = function()
    local gc = function()
        UpdateAddOnMemoryUsage();
        local beforeMem = 0;

        for i = 1, GetNumAddOns(), 1 do
            local mem = GetAddOnMemoryUsage(i);
            beforeMem = beforeMem + mem;
        end

        local beforeLua = collectgarbage("count")
        collectgarbage("collect")
        UpdateAddOnMemoryUsage();
        local afterMem = 0;

        for i = 1, GetNumAddOns(), 1 do
            local mem = GetAddOnMemoryUsage(i);
            afterMem = afterMem + mem;
        end

        local afterLua = collectgarbage("count")
        U1Message(format(LOCALE_zhCN and "内存已回收，插件占用：%.1fM -> %.1fM, LUA占用：%.1fM -> %.1fM" or "內存已回收，插件占用：%.1fM -> %.1fM, LUA占用：%.1fM -> %.1fM", beforeMem / 1024, afterMem / 1024, beforeLua / 1024, afterLua / 1024))
    end

    MainMenuMicroButton:HookScript("OnClick", function()

        if IsControlKeyDown() then
            if GameMenuFrame:IsVisible() then HideUIPanel(GameMenuFrame) end
            CoreScheduleBucket("gc", 0.2, gc)
        end
    end)
end

U1PLUG["GameMenuGC"]() U1PLUG["GameMenuGC"] = nil
do
    SLASH_EALIGN_UPDATED1 = "/align"
    SLASH_EALIGN_UPDATED2 = "/wangge"
    local DEFAULT_SQUARE = 30
    local f, square

    local function UpdateGrid()

        if not f then
            f = CreateFrame('Frame', "ALIGN163FRAME", UIParent)
            f.verticals = {}
            f.horizons = {}
        end

        f:SetAllPoints(UIParent)
        local screenW = GetScreenWidth()
        local screenH = GetScreenHeight()
        local numVertical = math.floor(screenW / square)
        local numHorizontal = math.floor(screenH / square)

        for i = 0, numVertical do
            local t = f.verticals[i + 1]

            if not t then
                t = f:CreateTexture(nil, 'BACKGROUND', nil, -8)
                f.verticals[i + 1] = t
            end

            t:SetColorTexture(i == numVertical/2 and 1 or 0, 0, 0, 0.5)
            t:ClearAllPoints()
            local x = i * square
            t:SetPoint('TOPLEFT', f, 'TOPLEFT', x - 1, 0)
            t:SetPoint('BOTTOMRIGHT', f, 'BOTTOMLEFT', x + 1, 0)
            t:Show()
        end

        for i = numVertical + 2, #f.verticals do
            f.verticals[i]:Hide()
        end

        for i = 0, numHorizontal do
            local t = f.horizons[i + 1]

            if not t then
                t = f:CreateTexture(nil, 'BACKGROUND', nil, -8)
                f.horizons[i + 1] = t
            end

            t:SetColorTexture(i == numHorizontal/2 and 1 or 0, 0, 0, 0.5)
            t:ClearAllPoints()
            local y = -i * square
            t:SetPoint('TOPLEFT', f, 'TOPLEFT', 0, y + 1)
            t:SetPoint('BOTTOMRIGHT', f, 'TOPRIGHT', 0, y - 1)
            t:Show()
        end

        for i = numHorizontal + 2, #f.horizons do
            f.horizons[i]:Hide()
        end
    end

    SlashCmdList["EALIGN_UPDATED"] = function(msg)
        square = tonumber(msg) or DEFAULT_SQUARE
        if square <= 0 then square = DEFAULT_SQUARE end
        square = math.max(2, math.floor(square + 0.5))

        if f and f:IsVisible() then
            f:Hide()

            return
        end

        UpdateGrid()
        f:Show()
    end
end

U1PLUG["FixBlizGuild"] = function()
    U1QueryGuildNews = QueryGuildNews
    QueryGuildNews = function() end
    local createLoadButton = function(parent)
        local btn = WW:Button("$parentGetNewsButton", parent, "UIMenuButtonStretchTemplate"):SetTextFont(ChatFontNormal, 13, ""):SetAlpha(0.8):SetText(LOCALE_zhCN and "加载新闻" or "加載新聞"):Size(100, 30):CENTER(0, 0):AddFrameLevel(3, parent):SetScript("OnClick", function(self)
            U1QueryGuildNews()
            QueryGuildNews = U1QueryGuildNews
            self:ClearAllPoints() self:SetPoint("TOPRIGHT", -1, 33) self:SetSize(80, 30) self:SetText(LOCALE_zhCN and "加载新闻" or "加載新聞")
        end):un()

        CoreUIEnableTooltip(btn, LOCALE_zhCN and "老农整合包" or "老農整合包", LOCALE_zhCN and "手工加载公会新闻，减少卡顿，可以在'设置-小功能集合'里关闭此功能" or "手工加載公會新聞，減少卡頓，可以在'設置-小功能集合'裏關閉此功能")
    end

    CoreDependCall("Blizzard_GuildUI", function() createLoadButton(GuildNewsFrame) end)
    CoreDependCall("Blizzard_Communities", function() createLoadButton(CommunitiesFrameGuildDetailsFrameNews) end)
end

local newSetItemRef = function(link, text, button, ...)
    local _, _, id = link:find("achievement:([0-9]+):")

    if id and button == "RightButton" then
        if ( not AchievementFrame ) then
            AchievementFrame_LoadUI();
        end

        if ( not AchievementFrame:IsShown() ) then
            AchievementFrame_ToggleAchievementFrame();
        end

        AchievementFrame_SelectAchievement(tonumber(id));
    end
end

hooksecurefunc("SetItemRef", newSetItemRef);
