local L = _G.LNuiL or function(key) return key end
local string_gsub, table_insert, table_concat, type, tostring, pcall, ipairs, select, math, strsub =
      string.gsub, table.insert, table.concat, type, tostring, pcall, ipairs, select, math, string.sub
local GetChannelName = GetChannelName
local IsInInstance = IsInInstance
local IsInGroup = IsInGroup
local IsInRaid = IsInRaid
local IsInGuild = IsInGuild
local GetCVar = GetCVar
local ChatFrame_AddMessageEventFilter = ChatFrame_AddMessageEventFilter
local ChatFrame_OpenChat = ChatFrame_OpenChat
local DEFAULT_CHAT_FRAME = DEFAULT_CHAT_FRAME
local SELECTED_CHAT_FRAME = SELECTED_CHAT_FRAME
local C_Timer = C_Timer
local NUM_CHAT_WINDOWS = NUM_CHAT_WINDOWS or 10
local string_lower = string.lower
local string_find = string.find
local string_len = string.len
local string_match = string.match
local string_gmatch = string.gmatch
local wipe = table.wipe
local CreateFrame = CreateFrame
local strupper = string.upper
local LNRT = _G.LNuiChatRT or {}
_G.LNuiChatRT = LNRT

local function SafeChatEditUpdateHeader(editBox)
    if not editBox then return end
    local updateHeader = _G.ChatEdit_UpdateHeader

    if updateHeader then
        securecall(updateHeader, editBox)
    end

    pcall(function()
        local chatType = editBox:GetAttribute("chatType")
        local info = chatType and ChatTypeInfo and ChatTypeInfo[chatType]

        if info and editBox.header then
            editBox.header:SetTextColor(info.r, info.g, info.b)
        end
    end)
end

local function SafeChatFrameOpenChat(text)

    if ChatFrame_OpenChat then
        C_Timer.After(0, function()
            ChatFrame_OpenChat(text)
        end)
    end
end

local function SafeChatEditActivateChat(editBox)

    if ChatEdit_ActivateChat then
        securecall(ChatEdit_ActivateChat, editBox)
    end
end

local function SafeDoEmote(token)

    if DoEmote then
        securecall(DoEmote, token)
    end
end

local function SafeRunMacroText(text)

    if RunMacroText then
        securecall(RunMacroText, text)
    end
end

local function SafeCopy(str)
    if type(str) ~= "string" then return str end
    local ok = pcall(function() str:gsub("", "") end)
    if ok then return str end

    return "[Protected]"
end

function _G.LNuiChat_UpdateInputPosition(chatInput)
    -- Chattynator 等插件接管输入框定位时不再改写锚点，避免两边抢锚点导致输入框偏移（--lnui）
    local compat = _G.LNuiChatCompat
    if compat and compat:IsChatFrameOwnedExternally() then return end

    if not chatInput then
        if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.editBox and DEFAULT_CHAT_FRAME.editBox:IsVisible() then
            chatInput = DEFAULT_CHAT_FRAME.editBox
        else
            for i = 1, NUM_CHAT_WINDOWS do
                local eb = _G["ChatFrame"..i.."EditBox"]
                if eb and eb:IsVisible() then chatInput = eb break end
            end

            if not chatInput then
                chatInput = DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.editBox
            end
        end
    end

    if not chatInput then return end
    local db = _G.LNuiChatDB or {}
    local globalDB = db.global or {}
    local attachTo = globalDB.inputAttachTo or db.inputAttachTo or "chatframe"
    local hasMoved = db.hasMoved or false

    if attachTo ~= "channelbar" then
        if chatInput ~= (DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.editBox) then return end
    end

    chatInput:ClearAllPoints()

    if attachTo == "channelbar" then
        local channelBar = _G.LNuiChat or _G.ChannelBar

        if channelBar and channelBar:IsShown() then
            local barWidth = channelBar:GetWidth()
            local targetWidth = math.max(barWidth - 10, 100)
            chatInput:SetWidth(targetWidth)
            local offsetY = hasMoved and -2 or -5
            chatInput:SetPoint("TOP", channelBar, "BOTTOM", 0, offsetY)
        else
            local anchorFrame = chatInput.chatFrame or _G.ChatFrame1
            local chatFrameWidth = anchorFrame and anchorFrame:GetWidth() or 0

            if anchorFrame then
                chatInput:SetPoint("BOTTOMLEFT", anchorFrame, "BOTTOMLEFT", 0, -2)
            end

            if chatFrameWidth > 100 then chatInput:SetWidth(chatFrameWidth) end
        end
    else
        local chatFrameWidth = _G.ChatFrame1 and _G.ChatFrame1:GetWidth() or 0
        local offsetY = hasMoved and -35 or -55
        chatInput:SetPoint("BOTTOM", _G.ChatFrame1, "BOTTOM", -5, offsetY)
        if chatFrameWidth > 100 then chatInput:SetWidth(chatFrameWidth) end
    end
end

local function HookEditBoxPositioning()

    for i = 1, NUM_CHAT_WINDOWS do
        local editBox = _G["ChatFrame"..i.."EditBox"]

        if editBox and not editBox.lnuiPosHooked then
            editBox.lnuiPosHooked = true
            editBox:HookScript("OnShow", function(self)
                _G.LNuiChat_UpdateInputPosition(self)
            end)
        end
    end

    pcall(hooksecurefunc, "ChatEdit_UpdateHeader", function(editBox)

        if editBox and editBox:IsVisible() then
            _G.LNuiChat_UpdateInputPosition(editBox)
        end
    end)
end

local function AdjustChatInputPosition()
    _G.LNuiChat_UpdateInputPosition()
end

local chatHistory = {}
local chatHistoryIndex = 0
local MAX_HISTORY = 20

local function IsAltArrowMode(editBox)
    if not editBox then return false end
    local ok, on = pcall(function()
        if editBox:GetAltArrowKeyMode() then return true else return false end
    end)

    return ok and on
end

local function EnableChatHistory()

    for i = 1, NUM_CHAT_WINDOWS do
        local editBox = _G["ChatFrame"..i.."EditBox"]

        if editBox and not editBox.lnuiHistHooked then
            editBox.lnuiHistHooked = true
            hooksecurefunc(editBox, "AddHistoryLine", function(self, msg)
                if IsAltArrowMode(editBox) then return end

                if #chatHistory >= MAX_HISTORY then
                    table.remove(chatHistory, MAX_HISTORY)
                end

                table_insert(chatHistory, 1, msg)
            end)

            editBox:HookScript("OnShow", function()
                if IsAltArrowMode(editBox) then return end
                chatHistoryIndex = 0
            end)

            editBox:HookScript("OnKeyDown", function(self, key)
                if key ~= "UP" and key ~= "DOWN" then return end
                if IsAltArrowMode(self) then return end
                local count = #chatHistory
                if count == 0 then return end

                if key == "UP" then
                    if chatHistoryIndex < count then chatHistoryIndex = chatHistoryIndex + 1
                    else chatHistoryIndex = 1 end
                elseif key == "DOWN" then
                    if chatHistoryIndex > 1 then chatHistoryIndex = chatHistoryIndex - 1
                    else chatHistoryIndex = count end
                end

                self:SetText(chatHistory[chatHistoryIndex])
            end)
        end
    end
end

local function SetAltArrowKeyMode(enabled)
    local mode = not enabled

    for i = 1, NUM_CHAT_WINDOWS do
        local editBox = _G["ChatFrame"..i.."EditBox"]

        if editBox and editBox.SetAltArrowKeyMode then
            editBox:SetAltArrowKeyMode(mode)
        end
    end
end

local function InitializeAltArrowMode()
    local db = _G.LNuiChatDB or {}
    if db.altArrowMode == nil then db.altArrowMode = true end
    EnableChatHistory()
    SetAltArrowKeyMode(db.altArrowMode)
end

function _G.LNuiChat_SetAltArrowMode(enabled)
    local db = _G.LNuiChatDB or {}
    db.altArrowMode = enabled
    SetAltArrowKeyMode(enabled)
end

function _G.LNuiChat_GetAltArrowMode()
    local db = _G.LNuiChatDB or {}

    return db.altArrowMode
end

local function IsInstanceChatUsable()
    local inInstance, instanceType = IsInInstance()

    return inInstance and instanceType == "pvp"
end

local TAB_CHAT_TYPES = {
    say = "SAY",
    yell = "YELL",
    party = "PARTY",
    raid = "RAID",
    instance = "INSTANCE_CHAT",
    guild = "GUILD",
}
-- 频道名随客户端语种不同，Tab 循环用候选名匹配（简体/繁体/英文）
local TAB_CHANNEL_KEYWORDS = {
    general = { "综合", "綜合", "General" },
    trade   = { "交易", "Trade" },
    lfg     = { "寻求组队", "尋求組隊", "Looking For Group" },
    newbie  = { "新手聊天", "新手上路", "新手頻道", "新兵頻道", "Newcomer Chat" },
    world   = { "大脚世界频道" },
}
local FALLBACK_TAB_CYCLE = {
    {chatType = "SAY"},
    {chatType = "YELL"},
    {chatType = "PARTY"},
    {chatType = "RAID"},
    {chatType = "INSTANCE_CHAT"},
    {chatType = "GUILD"},
}

local function IsTabChatTypeUsable(chatType)
    if chatType == "PARTY" then return IsInGroup() end
    if chatType == "RAID" then return IsInRaid() end
    if chatType == "INSTANCE_CHAT" then return IsInstanceChatUsable() end
    if chatType == "GUILD" then return IsInGuild() end

    return true
end

local function CollectChannels()
    local channels = {}
    local scanMax = 20

    if GetNumDisplayChannels then
        local total = GetNumDisplayChannels()
        if total and total > scanMax then scanMax = total end
    end

    for i = 1, scanMax do
        local id, name = GetChannelName(i)

        if id and id > 0 and name then
            channels[#channels + 1] = {id = id, name = name}
        end
    end

    return channels
end

local function FindChannelInList(channels, keyword)
    local cands
    if type(keyword) == "table" then cands = keyword else cands = { keyword } end

    for _, channel in ipairs(channels) do
        local name = channel.name

        if type(name) == "string" then
            local plain = name:gsub("%s+", ""):lower()

            for _, kw in ipairs(cands) do
                local key = kw:gsub("%s+", ""):lower()
                local okFind, found = pcall(function() return plain:find(key, 1, true) end)
                if okFind and found then return channel.id end
            end
        end
    end
end

local function BuildTabCycle()
    local bar = _G.ChannelBar
    local buttons = bar and bar.activeButtons
    if not buttons or #buttons == 0 then return FALLBACK_TAB_CYCLE end
    local cycle = {}
    local channels

    local function ResolveChannel(keyword)
        if not channels then channels = CollectChannels() end

        return FindChannelInList(channels, keyword)
    end

    for _, btn in ipairs(buttons) do
        local key = btn.cfgKey
        local chatType = key and TAB_CHAT_TYPES[key]

        if chatType then
            if IsTabChatTypeUsable(chatType) then
                table_insert(cycle, {chatType = chatType})
            end
        elseif key and strsub(key, 1, 5) == "comm_" then
            local target = btn.cfg and btn.cfg.channelTarget

            if target and target > 0 then
                table_insert(cycle, {chatType = "CHANNEL", channelTarget = target})
            end
        elseif key and TAB_CHANNEL_KEYWORDS[key] then
            local index = ResolveChannel(TAB_CHANNEL_KEYWORDS[key])

            if index then
                table_insert(cycle, {chatType = "CHANNEL", channelTarget = index})
            end
        end
    end

    if #cycle == 0 then return FALLBACK_TAB_CYCLE end

    return cycle
end

local originalCustomTabPressed = ChatEdit_CustomTabPressed
-- 按方向切换聊天类型：step=1 下一个，-1 上一个（Tab 键与快捷键共用）
local function CycleChatTypeOnEditBox(editBox, step)
    if not editBox then return false end
    local cycle = BuildTabCycle()
    local cycleCount = #cycle
    if cycleCount <= 1 then return false end
    local currChatType = editBox:GetAttribute("chatType")
    local currChannelTarget = (currChatType == "CHANNEL") and editBox:GetAttribute("channelTarget") or nil
    local currIndex = nil

    for i = 1, cycleCount do
        local entry = cycle[i]

        if entry.chatType == currChatType then
            if entry.chatType ~= "CHANNEL" or entry.channelTarget == currChannelTarget then
                currIndex = i
                break
            end
        end
    end

    local nextIndex

    if currIndex then
        nextIndex = ((currIndex - 1 + step) % cycleCount) + 1
    else
        nextIndex = 1
    end

    local entry = cycle[nextIndex]
    local ok = pcall(function()
        editBox:SetAttribute("chatType", entry.chatType)

        if entry.chatType == "CHANNEL" then
            editBox:SetAttribute("channelTarget", entry.channelTarget)
        end

        SafeChatEditUpdateHeader(editBox)
    end)

    if ok then
        if _G.LNuiChat_RecordChatType then
            local chatType = editBox:GetAttribute("chatType")
            local channelTarget, tellTarget
            if chatType == "CHANNEL" then channelTarget = editBox:GetAttribute("channelTarget")
            elseif chatType == "WHISPER" or chatType == "BN_WHISPER" then tellTarget = editBox:GetAttribute("tellTarget") end
            _G.LNuiChat_RecordChatType(chatType, channelTarget, tellTarget)
        end

        return true
    end

    return false
end

local function LNuiChat_CustomTabPressed(editBox)
    if not editBox then return end
    local text = tostring(editBox:GetText() or "")

    if strsub(text, 1, 1) == "/" then
        if originalCustomTabPressed then
            securecall(originalCustomTabPressed, editBox)
        end

        return
    end

    if not CycleChatTypeOnEditBox(editBox, IsShiftKeyDown() and -1 or 1) then
        if originalCustomTabPressed then
            securecall(originalCustomTabPressed, editBox)
        end
    end
end

_G.LNuiChat_CustomTabPressed = LNuiChat_CustomTabPressed
_G.BINDING_HEADER_LNUICHAT = L("老农聊天条")
-- 按键设置中生成独立分类「老农聊天条」；条目平铺排列，仅在功能按钮前留一个空白标题用于空行分隔（--lnui）
_G.BINDING_HEADER_LNUICHAT_TOOL = " "
-- 聊天条频道按钮快捷键：按键设置列表中的显示名称（--lnui）
_G.BINDING_NAME_LNUICHAT_BTN_NEWBIE = L("新：新手频道")
_G.BINDING_NAME_LNUICHAT_BTN_SAY = L("说：说话频道")
_G.BINDING_NAME_LNUICHAT_BTN_YELL = L("喊：大喊频道")
_G.BINDING_NAME_LNUICHAT_BTN_PARTY = L("队：小队频道")
_G.BINDING_NAME_LNUICHAT_BTN_RAID = L("团：团队频道")
_G.BINDING_NAME_LNUICHAT_BTN_INSTANCE = L("副：副本频道")
_G.BINDING_NAME_LNUICHAT_BTN_GUILD = L("会：公会频道")
_G.BINDING_NAME_LNUICHAT_BTN_GENERAL = L("综：综合频道")
_G.BINDING_NAME_LNUICHAT_BTN_LFG = L("寻：寻求组队频道")
_G.BINDING_NAME_LNUICHAT_BTN_TRADE = L("交：交易频道")
_G.BINDING_NAME_LNUICHAT_BTN_WORLD = L("世：大脚世界频道")
_G.BINDING_NAME_LNUICHAT_BTN_COMM1 = L("社区频道 1")
_G.BINDING_NAME_LNUICHAT_BTN_COMM2 = L("社区频道 2")
_G.BINDING_NAME_LNUICHAT_BTN_COMM3 = L("社区频道 3")
_G.BINDING_NAME_LNUICHAT_BTN_READY = L("就：就位确认")
_G.BINDING_NAME_LNUICHAT_BTN_COUNTDOWN = L("倒：5秒倒计时")
_G.BINDING_NAME_LNUICHAT_BTN_ROLL = L("骰：掷骰 1-100")
_G.BINDING_NAME_LNUICHAT_BTN_COPY = L("复：历史聊天记录")
_G.BINDING_NAME_LNUICHAT_BTN_EMOTE = L("表：表情图标")
_G.BINDING_NAME_LNUICHAT_BTN_STATS = L("属：属性通报（当前频道）")
_G.BINDING_NAME_LNUICHAT_BTN_RELOAD = L("重：双击重载界面")

local function InitializeTabSwitch()
    if LNRT.tabSwitchHooked then return end
    LNRT.tabSwitchHooked = true

    if ChatEdit_CustomTabPressed ~= LNuiChat_CustomTabPressed then
        originalCustomTabPressed = ChatEdit_CustomTabPressed
        ChatEdit_CustomTabPressed = LNuiChat_CustomTabPressed
    end
end

local function OnHyperlinkEnter(frame, link, button)
    if not link or type(link) ~= "string" then return end
    if string_find(link, "^trade:") then return end
    GameTooltip:SetOwner(frame, "ANCHOR_CURSOR")
    local success = pcall(function()
        if string_find(link, "^item:") or string_find(link, "^spell:") or string_find(link, "^enchant:") or
           string_find(link, "^glyph:") or string_find(link, "^instancelock:") or
           string_find(link, "^unit:") or string_find(link, "^achievement:") then
            GameTooltip:SetHyperlink(link)
        end
    end)

    if success then GameTooltip:Show() else GameTooltip:Hide() end
end

local function OnHyperlinkLeave()
    GameTooltip:Hide()
end

local function InitializeChatLinkTooltip()
    if LNRT.chatLinkTooltipHooked then return end

    for i = 1, NUM_CHAT_WINDOWS do
        local chatFrame = _G["ChatFrame"..i]

        if chatFrame and not chatFrame.lnuiLinkHooked then
            chatFrame.lnuiLinkHooked = true
            pcall(function()
                chatFrame:HookScript("OnHyperlinkEnter", OnHyperlinkEnter)
                chatFrame:HookScript("OnHyperlinkLeave", OnHyperlinkLeave)
            end)
        end
    end

    LNRT.chatLinkTooltipHooked = true
end

_G.LNuiChatEmote = _G.LNuiChatEmote or {}
local emotes = {
    {"{rt1}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_1"},
    {"{rt2}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_2"},
    {"{rt3}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_3"},
    {"{rt4}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_4"},
    {"{rt5}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_5"},
    {"{rt6}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_6"},
    {"{rt7}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_7"},
    {"{rt8}", "Interface\\TargetingFrame\\UI-RaidTargetingIcon_8"},
    {"{天使}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Angel"},
    {"{生气}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Angry"},
    {"{大笑}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Biglaugh"},
    {"{鼓掌}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Clap"},
    {"{酷}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Cool"},
    {"{哭}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Cry"},
    {"{可爱}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Cutie"},
    {"{鄙视}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Despise"},
    {"{美梦}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Dreamsmile"},
    {"{尴尬}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Embarrass"},
    {"{邪恶}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Evil"},
    {"{兴奋}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Excited"},
    {"{晕}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Faint"},
    {"{打架}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Fight"},
    {"{流感}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Flu"},
    {"{呆}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Freeze"},
    {"{皱眉}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Frown"},
    {"{致敬}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Greet"},
    {"{鬼脸}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Grimace"},
    {"{龇牙}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Growl"},
    {"{开心}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Happy"},
    {"{心}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Heart"},
    {"{恐惧}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Horror"},
    {"{生病}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Ill"},
    {"{无辜}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Innocent"},
    {"{功夫}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Kongfu"},
    {"{花痴}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Love"},
    {"{邮件}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Mail"},
    {"{化妆}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Makeup"},
    {"{沉思}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Meditate"},
    {"{可怜}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Miserable"},
    {"{好}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Okay"},
    {"{漂亮}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Pretty"},
    {"{吐}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Puke"},
    {"{握手}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Shake"},
    {"{喊}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Shout"},
    {"{闭嘴}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Shuuuu"},
    {"{害羞}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Shy"},
    {"{睡觉}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Sleep"},
    {"{微笑}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Smile"},
    {"{吃惊}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Suprise"},
    {"{失败}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Surrender"},
    {"{流汗}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Sweat"},
    {"{流泪}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Tear"},
    {"{悲剧}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Tears"},
    {"{想}",   "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Think"},
    {"{偷笑}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Titter"},
    {"{猥琐}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Ugly"},
    {"{胜利}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Victory"},
    {"{雷锋}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Volunteer"},
    {"{委屈}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\Wronged"},
    {"{老农}", "Interface\\Addons\\LNuiChat\\Media\\Emotion\\laonong"},
}
local EmoteTableFrame = nil
local EmoteSearchFrame = nil
local fmtstring = nil
local customEmoteStartIndex = 1
local emotePatterns = {}
local fmtCache = {}

local function BuildEmotePatterns(iconSize)
    local key = tostring(iconSize)
    if fmtCache[key] then return fmtCache[key] end
    local patterns = {}
    local loc = (_G.LNuiL and _G.LNuiL.currentLocale) or "zhCN"

    for i = customEmoteStartIndex, #emotes do
        local tok = emotes[i][1]
        local tex = format("\124T%s:%d\124t", emotes[i][2], iconSize)
        patterns[tok] = tex

        if loc ~= "zhCN" then
            local alt = L(tok)
            if alt ~= tok then patterns[alt] = tex end
        end
    end

    fmtCache[key] = patterns

    return patterns
end

local function ChatEmoteFilter(_, _, msg, ...)
    if not msg or msg == "" then return false, msg, ... end
    if not fmtstring then return false, msg, ... end
    local ok, result, replacements = pcall(string_gsub, msg, "({[^}]+})", function(match)
        return emotePatterns[match] or match
    end)

    if not ok or replacements == 0 then return false, msg, ... end
    local n = select("#", ...)

    if n > 0 then
        local args = {}

        for i = 1, n do
            local arg = select(i, ...)
            args[i] = (type(arg) == "string") and SafeCopy(arg) or arg
        end

        return false, result, unpack(args, 1, n)
    end

    return false, result
end

local function EmoteIconMouseUp(frame, button)

    if button == "LeftButton" then
        local chatStyle = GetCVar("chatStyle")
        local chatFrame = chatStyle == "im" and SELECTED_CHAT_FRAME or DEFAULT_CHAT_FRAME
        local eb = chatFrame and chatFrame.editBox

        if eb then
            eb:Insert(frame.text)
            eb:Show()
            eb:SetFocus()
        end
    end

    _G.LNuiChatEmote.Toggle()
end

local function RegisterEmoteFilter()
    if LNRT.emoteFilterRegistered then return end
    LNRT.emoteFilterRegistered = true
    local filterEvents = {
        "CHAT_MSG_CHANNEL", "CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER",
        "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER", "CHAT_MSG_GUILD", "CHAT_MSG_AFK", "CHAT_MSG_DND",
        "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER", "CHAT_MSG_WHISPER", "CHAT_MSG_WHISPER_INFORM",
        "CHAT_MSG_BN_WHISPER", "CHAT_MSG_BN_WHISPER_INFORM", "CHAT_MSG_COMMUNITIES_CHANNEL",
    }

    for _, event in ipairs(filterEvents) do
        pcall(function() ChatFrame_AddMessageEventFilter(event, ChatEmoteFilter) end)
    end
end

function _G.LNuiChatEmote.Init()
    if LNRT.emoteFilterRegistered then return end
    local chatFrame = DEFAULT_CHAT_FRAME
    local _, fontSize = chatFrame:GetFont()
    local iconSize = math.max(math.floor(fontSize or 14), 20)
    fmtstring = format("\124T%%s:%d\124t", iconSize)
    emotePatterns = BuildEmotePatterns(iconSize)
    RegisterEmoteFilter()
end

local listIconSize = 20

local function EnsureEmoteFrame()
    if EmoteTableFrame then return EmoteTableFrame end
    local existing = _G.LNuiChatEmoteFrame

    if existing then
        EmoteTableFrame = existing

        return EmoteTableFrame
    end

    EmoteTableFrame = CreateFrame("Frame", "LNuiChatEmoteFrame", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    EmoteTableFrame:SetMovable(true)
    EmoteTableFrame:RegisterForDrag("LeftButton")
    EmoteTableFrame:SetScript("OnDragStart", EmoteTableFrame.StartMoving)
    EmoteTableFrame:SetScript("OnDragStop", EmoteTableFrame.StopMovingOrSizing)
    EmoteTableFrame:EnableMouse(true)
    EmoteTableFrame:SetWidth((listIconSize + 6) * 12 + 10)
    EmoteTableFrame:SetHeight((listIconSize + 6) * 5 + 10)
    EmoteTableFrame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 16,
        insets = {left = 3, right = 3, top = 3, bottom = 3}
    })
    EmoteTableFrame:SetBackdropColor(0.05, 0.05, 0.05, 0.8)
    EmoteTableFrame:SetBackdropBorderColor(0.3, 0.3, 0.3)
    EmoteTableFrame:SetFrameStrata("DIALOG")
    EmoteTableFrame:Hide()
    local row, col = 1, 1

    for i = 1, #emotes do
        local text = emotes[i][1]
        local texture = emotes[i][2]
        local icon = CreateFrame("Frame", nil, EmoteTableFrame)
        icon:SetWidth(listIconSize + 6)
        icon:SetHeight(listIconSize + 6)
        icon.text = text
        icon.texture = icon:CreateTexture(nil, "ARTWORK")
        icon.texture:SetTexture(texture)
        icon.texture:SetAllPoints(icon)
        icon:Show()
        icon:SetPoint("TOPLEFT",
            5 + (col - 1) * (listIconSize + 6),
            -5 - (row - 1) * (listIconSize + 6)
        )

        icon:SetScript("OnMouseUp", EmoteIconMouseUp)
        icon:EnableMouse(true)
        col = col + 1
        if col > 12 then row = row + 1; col = 1 end
    end

    return EmoteTableFrame
end

function _G.LNuiChatEmote.Toggle()
    _G.LNuiChatEmote.Init()
    EnsureEmoteFrame()
    EmoteTableFrame:ClearAllPoints()
    local channelBar = _G.LNuiChat or _G.ChannelBar

    if channelBar then
        EmoteTableFrame:SetPoint("BOTTOM", channelBar, "TOP", 250, 5)
    else
        local editBox = _G.ChatFrame1EditBox or (DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.editBox)

        if editBox then
            EmoteTableFrame:SetPoint("BOTTOM", editBox, "BOTTOM", 290, 55)
        else
            EmoteTableFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
        end
    end

    if EmoteTableFrame:IsShown() then EmoteTableFrame:Hide()
    else EmoteTableFrame:Show() end
end

local function InitializeWhisperSticky()
    C_Timer.After(0.1, function()
        if not _G.LNuiChatDB then _G.LNuiChatDB = {} end
        local globalDB = _G.LNuiChatDB.global or {}
        local enabled = globalDB.whisperStickyEnabled
        local sticky = enabled and 1 or 0
        if ChatTypeInfo and ChatTypeInfo["WHISPER"] then ChatTypeInfo["WHISPER"].sticky = sticky end
        if ChatTypeInfo and ChatTypeInfo["BN_WHISPER"] then ChatTypeInfo["BN_WHISPER"].sticky = sticky end
    end)
end

_G.LNuiChatEmoteSearch = _G.LNuiChatEmoteSearch or {}
local EmoteList = {
  {token="wave", zh="挥手", en="wave", py="huishou hs"},
  {token="cheer", zh="欢呼", en="cheer", py="huanhu hh"},
  {token="clap", zh="鼓掌", en="clap", py="guzhang gz"},
  {token="laugh", zh="大笑", en="laugh", py="daxiao dx"},
  {token="smile", zh="微笑", en="smile", py="weixiao wx"},
  {token="hi", zh="打招呼", en="hi", py="dazhaohu dzh"},
  {token="bye", zh="再见", en="bye", py="zaijian zj"},
  {token="thanks", zh="谢谢", en="thanks", py="xiexie xx"},
  {token="thank", zh="感谢", en="thank", py="ganxie gx"},
  {token="hug", zh="拥抱", en="hug", py="yongbao yb"},
  {token="kiss", zh="飞吻", en="kiss", py="feiwen fw"},
  {token="dance", zh="跳舞", en="dance", py="tiaowu tw"},
  {token="salute", zh="敬礼", en="salute", py="jingli jl"},
  {token="flex", zh="秀肌肉", en="flex", py="xiujirou xjr"},
  {token="rofl", zh="笑翻", en="rofl", py="rofl"},
  {token="lol", zh="大笑", en="lol", py="lol"},
  {token="point", zh="指向", en="point", py="zhixiang zx"},
  {token="wait", zh="等一下", en="wait", py="dengyixia dyx"},
  {token="ready", zh="准备", en="ready", py="zhunbei zb"},
  {token="no", zh="摇头", en="no", py="yaotou yt"},
  {token="yes", zh="点头", en="yes", py="diantou dt"},
  {token="yawn", zh="打哈欠", en="yawn", py="dahaqian dhq"},
  {token="sleep", zh="睡觉", en="sleep", py="shuijiao sj"},
  {token="tired", zh="累了", en="tired", py="leilei ll"},
  {token="drink", zh="喝酒", en="drink", py="hejiu hj"},
  {token="eat", zh="吃东西", en="eat", py="chidongxi cdx"},
  {token="burp", zh="打嗝", en="burp", py="dag e dg"},
  {token="agree", zh="同意", en="agree", py="tongyi ty"},
  {token="angry", zh="生气", en="angry", py="shengqi sq"},
  {token="applaud", zh="喝彩", en="applaud", py="hecai hc"},
  {token="beckon", zh="招手过来", en="beckon", py="zhaoshou zs"},
  {token="beg", zh="乞求", en="beg", py="qiuqiu qq"},
  {token="bored", zh="无聊", en="bored", py="wuliao wl"},
  {token="comfort", zh="安慰", en="comfort", py="anwei aw"},
  {token="confused", zh="困惑", en="confused", py="kunhuo kh"},
  {token="congrats", zh="祝贺", en="congrats", py="zhuhe zh"},
  {token="cough", zh="咳嗽", en="cough", py="kesou ks"},
  {token="drool", zh="流口水", en="drool", py="liukoushui lks"},
  {token="facepalm", zh="捂脸", en="facepalm", py="wulian wl2"},
  {token="gasp", zh="倒吸气", en="gasp", py="daoxiqi dxq"},
  {token="giggle", zh="咯咯笑", en="giggle", py="gegexiao ggx"},
  {token="glare", zh="瞪眼", en="glare", py="dengyan dy"},
  {token="growl", zh="低吼", en="growl", py="dihou dh"},
  {token="happy", zh="开心", en="happy", py="kaixin kx"},
  {token="kneel", zh="下跪", en="kneel", py="xiagui xg"},
  {token="lick", zh="舔", en="lick", py="tian t"},
  {token="moan", zh="呻吟", en="moan", py="shenyin sy2"},
  {token="moon", zh="露屁股", en="moon", py="lubigu lb"},
  {token="nod", zh="点头", en="nod", py="diantou dt"},
  {token="purr", zh="呼噜", en="purr", py="hulu hl"},
  {token="rasp", zh="吐舌头", en="rasp", py="tushetou tst"},
  {token="roar", zh="怒吼", en="roar", py="nuhou nh"},
  {token="rude", zh="粗鲁", en="rude", py="culu cl"},
  {token="scratch", zh="抓挠", en="scratch", py="zhuanao zn"},
  {token="shout", zh="大喊", en="shout", py="dahan dh2"},
  {token="sigh", zh="叹气", en="sigh", py="tanqi tq"},
  {token="slap", zh="扇巴掌", en="slap", py="shanbazhang sbz"},
  {token="smirk", zh="坏笑", en="smirk", py="huaixiao hx"},
  {token="snicker", zh="窃笑", en="snicker", py="qiexiao qx"},
  {token="spit", zh="吐口水", en="spit", py="tukoushui tks"},
  {token="stare", zh="盯着看", en="stare", py="dingzeka dzk"},
  {token="taunt", zh="嘲讽", en="taunt", py="chaofeng cf2"},
  {token="tease", zh="取笑", en="tease", py="quxiao qx2"},
  {token="victory", zh="胜利", en="victory", py="shengli sl"},
  {token="violin", zh="拉小提琴", en="violin", py="laxiaotiqin lxtq"},
  {token="whistle", zh="吹口哨", en="whistle", py="chuikoushao cks"},
  {token="work", zh="工作", en="work", py="gongzuo gz3"},
  {token="absent", zh="走神", en="absent", py="zoushen zs"},
  {token="amaze", zh="惊叹", en="amaze", py="jingtan jt"},
  {token="mad", zh="生气", en="mad", py="shengqi sq"},
  {token="apologize", zh="道歉", en="apologize", py="daoqian dq"},
  {token="sorry", zh="抱歉", en="sorry", py="baoqian bq"},
  {token="bravo", zh="喝彩", en="bravo", py="hecai hc"},
  {token="applause", zh="鼓掌喝彩", en="applause", py="guzhanghecai gzhc"},
  {token="arm", zh="搭肩", en="arm", py="dajian dj"},
  {token="attacktarget", zh="攻击目标", en="attacktarget", py="gongjimubiao gjmb"},
  {token="awe", zh="敬畏", en="awe", py="jingwei jw"},
  {token="backpack", zh="翻背包", en="backpack", py="fanbeibao fbb"},
  {token="pack", zh="翻背包", en="pack", py="fanbeibao fbb"},
  {token="badfeeling", zh="不祥预感", en="badfeeling", py="buxiangyugan bxyg"},
  {token="bad", zh="不好感觉", en="bad", py="buhaoganjue bhgj"},
  {token="bark", zh="汪汪叫", en="bark", py="wangwangjiao wwj"},
  {token="bashful", zh="害羞", en="bashful", py="haixiu hx"},
  {token="bite", zh="咬", en="bite", py="yao y"},
  {token="blame", zh="责怪", en="blame", py="zeguai zg"},
  {token="blank", zh="发呆", en="blank", py="fadai fd"},
  {token="bleed", zh="流血", en="bleed", py="liuxue lx"},
  {token="blood", zh="流血", en="blood", py="liuxue lx"},
  {token="blink", zh="眨眼", en="blink", py="zhayan zy"},
  {token="blush", zh="脸红", en="blush", py="lianhong lh"},
  {token="boggle", zh="震惊", en="boggle", py="zhenjing zj"},
  {token="bonk", zh="敲头", en="bonk", py="qiaotou qt"},
  {token="doh", zh="敲头", en="doh", py="qiaotou qt"},
  {token="boop", zh="点鼻子", en="boop", py="dianbizi dbz"},
  {token="bounce", zh="蹦跳", en="bounce", py="bengtiao bt"},
  {token="bow", zh="鞠躬", en="bow", py="jugong jg"},
  {token="brandish", zh="挥舞武器", en="brandish", py="huiwuwuqi hwwq"},
  {token="brb", zh="马上回来", en="brb", py="mashanghuilai mshl"},
  {token="breath", zh="深呼吸", en="breath", py="shenhuxi shx"},
  {token="belch", zh="打嗝", en="belch", py="dage dg"},
  {token="goodbye", zh="再见", en="goodbye", py="zaijian zj"},
  {token="farewell", zh="告别", en="farewell", py="gaobie gb"},
  {token="cackle", zh="狂笑", en="cackle", py="kuangxiao kx"},
  {token="calm", zh="冷静", en="calm", py="lengjing lj"},
  {token="challenge", zh="挑战", en="challenge", py="tiaozhan tz"},
  {token="charge", zh="冲锋", en="charge", py="chongfeng cf"},
  {token="charm", zh="迷人", en="charm", py="miren mr"},
  {token="woot", zh="欢呼", en="woot", py="huanhu hh"},
  {token="chicken", zh="学鸡", en="chicken", py="xueji xj"},
  {token="flap", zh="学鸡", en="flap", py="xueji xj"},
  {token="strut", zh="学鸡", en="strut", py="xueji xj"},
  {token="chuckle", zh="轻笑", en="chuckle", py="qingxiao qx"},
  {token="chug", zh="豪饮", en="chug", py="haoyin hy"},
  {token="cold", zh="寒冷", en="cold", py="hanleng hl"},
  {token="commend", zh="称赞", en="commend", py="chengzan cz"},
  {token="grats", zh="祝贺", en="grats", py="zhuhe zh"},
  {token="cower", zh="畏缩", en="cower", py="weishuo ws"},
  {token="fear", zh="害怕", en="fear", py="haipa hp"},
  {token="cry", zh="哭泣", en="cry", py="kuqi kq"},
  {token="sob", zh="抽泣", en="sob", py="chouqi cq"},
  {token="weep", zh="哭", en="weep", py="ku k"},
  {token="ding", zh="升级", en="ding", py="shengji sj"},
  {token="disagree", zh="不同意", en="disagree", py="butongyi bty"},
  {token="duck", zh="躲避", en="duck", py="duobi db"},
  {token="chew", zh="咀嚼", en="chew", py="jujue jj"},
  {token="feast", zh="大吃", en="feast", py="dachi dc"},
  {token="encourage", zh="鼓励", en="encourage", py="guli gl"},
  {token="eye", zh="打量", en="eye", py="daliang dl"},
  {token="faint", zh="晕倒", en="faint", py="yundao yd"},
  {token="fart", zh="放屁", en="fart", py="fangpi fp"},
  {token="flee", zh="逃跑", en="flee", py="taopao tp"},
  {token="retreat", zh="撤退", en="retreat", py="chetui ct"},
  {token="strong", zh="强壮", en="strong", py="qiangzhuang qz"},
  {token="flirt", zh="调情", en="flirt", py="tiaoqing tq"},
  {token="followme", zh="跟我来", en="followme", py="genwolai gwl"},
  {token="frown", zh="皱眉", en="frown", py="zhoumei zm"},
  {token="gasp", zh="惊讶", en="gasp", py="jingya jy"},
  {token="grin", zh="坏笑", en="grin", py="huaixiao hx"},
  {token="groan", zh="呻吟", en="groan", py="shenyin sy"},
  {token="guffaw", zh="大笑", en="guffaw", py="daxiao dx"},
  {token="hail", zh="致意", en="hail", py="zhiyi zy"},
  {token="hello", zh="你好", en="hello", py="nihao nh"},
  {token="hungry", zh="饥饿", en="hungry", py="jie e je"},
  {token="liedown", zh="躺下", en="liedown", py="tangxia tx"},
  {token="listen", zh="听", en="listen", py="ting t"},
  {token="look", zh="看", en="look", py="kan k"},
  {token="lost", zh="迷路", en="lost", py="milu ml"},
  {token="love", zh="爱", en="love", py="ai a"},
  {token="massage", zh="按摩", en="massage", py="anmo am"},
  {token="meow", zh="喵叫", en="meow", py="miaojiao mj"},
  {token="mock", zh="嘲笑", en="mock", py="chaoxiao cx"},
  {token="moo", zh="学牛叫", en="moo", py="xueniao xn"},
  {token="mourn", zh="哀悼", en="mourn", py="aidao ad"},
  {token="nosepick", zh="挖鼻孔", en="nosepick", py="wabikong wbk"},
  {token="panic", zh="惊慌", en="panic", py="jinghuang jh"},
  {token="pat", zh="拍拍", en="pat", py="paipai pp"},
  {token="pet", zh="抚摸", en="pet", py="fumo fm"},
  {token="pity", zh="怜悯", en="pity", py="lianmin lm"},
  {token="plead", zh="恳求", en="plead", py="kenqiu kq"},
  {token="poke", zh="戳", en="poke", py="chuo c"},
  {token="ponder", zh="沉思", en="ponder", py="chensi cs"},
  {token="praise", zh="赞美", en="praise", py="zanmei zm"},
  {token="pray", zh="祈祷", en="pray", py="qidao qd"},
  {token="punch", zh="打", en="punch", py="da d"},
  {token="puzzled", zh="疑惑", en="puzzled", py="yihuo yh"},
  {token="quack", zh="鸭叫", en="quack", py="yajiao yj"},
  {token="rasp", zh="粗鲁手势", en="rasp", py="culushoushi clss"},
  {token="revenge", zh="复仇", en="revenge", py="fuchou fc"},
  {token="snort", zh="哼", en="snort", py="heng h"},
  {token="surprised", zh="惊讶", en="surprised", py="jingya jy"},
  {token="surrender", zh="投降", en="surrender", py="touxiang tx"},
  {token="think", zh="思考", en="think", py="sikao sk"},
  {token="thirsty", zh="口渴", en="thirsty", py="kouke kk"},
  {token="tickle", zh="挠痒", en="tickle", py="naoyang ny"},
  {token="train", zh="小火车", en="train", py="xiaohuoche xhc"},
  {token="welcome", zh="欢迎", en="welcome", py="huanying hy"},
  {token="whoa", zh="哇哦", en="whoa", py="wao wo"},
  {token="wink", zh="眨眼", en="wink", py="zhayan zy"},
  {token="lean", zh="倚靠", en="lean", py="yikao yk"},
}

for _, e in ipairs(EmoteList) do
    e._tok = string_lower(e.token or "")
    e._en  = string_lower(e.en or "")
    e._zh  = string_lower(e.zh or "")
    e._py  = string_lower(e.py or "")
end

local filteredIndices = {}
local MAX_BUTTONS = 30
local emoteButtons = {}
local EnsureEmoteButtons
local textBuilder = {}

local function EmoteDisplayName(e)
    local loc = (_G.LNuiL and _G.LNuiL.currentLocale) or "zhCN"

    if loc == "enUS" then
        return e.en or e.token or "", nil
    end

    return L(e.zh or e.en or e.token), e.en
end

local function UpdateEmoteList(query)
    wipe(filteredIndices)

    if not query or query == "" then
        for i = 1, #EmoteList do filteredIndices[i] = i end
    else
        query = string_lower(query)
        local asciiQuery = string.match(query, "^[a-z0-9]+$")

        for idx, e in ipairs(EmoteList) do
            local tok = e._tok
            local en = e._en
            local zh = e._zh
            local py = e._py
            local matched = false

            if asciiQuery then
                if py ~= "" and string_find(py, query, 1, true) then matched = true end
                if not matched and string_find(tok, query, 1, true) then matched = true end
                if not matched and string_find(en, query, 1, true) then matched = true end

                if not matched and py ~= "" then
                    for p in string_gmatch(py, "%S+") do
                        if strsub(p, 1, string_len(query)) == query then matched = true; break end
                    end
                end
            else
                if string_find(tok, query, 1, true) then matched = true end
                if not matched and string_find(en, query, 1, true) then matched = true end
                if not matched and zh ~= "" and string_find(zh, query, 1, true) then matched = true end
                if not matched and py ~= "" and string_find(py, query, 1, true) then matched = true end
            end

            if matched then table_insert(filteredIndices, idx) end
        end
    end

    local count = #filteredIndices

    if EmoteSearchFrame and EmoteSearchFrame.content then
        EmoteSearchFrame.content:SetHeight(math.max(1, count * 30))
    end

    EnsureEmoteButtons(count)

    for i = 1, count do
        local b = emoteButtons[i]

        if b then
            local e = EmoteList[filteredIndices[i]]
            b._emote = e
            local tb = textBuilder
            local ti = 1
            tb[ti] = "|cff00ff00"; ti = ti + 1
            tb[ti] = e.token; ti = ti + 1
            tb[ti] = "|r  —  "; ti = ti + 1
            local name, sub = EmoteDisplayName(e)
            tb[ti] = name; ti = ti + 1

            if sub and sub ~= "" and string_lower(sub) ~= string_lower(name) then
                tb[ti] = " ("; ti = ti + 1
                tb[ti] = sub; ti = ti + 1
                tb[ti] = ")"; ti = ti + 1
            end

            b.text:SetText(table_concat(tb, "", 1, ti - 1))
            b:Show()
        end
    end

    for i = count + 1, #emoteButtons do
        local b = emoteButtons[i]
        if b then b:Hide() end
    end
end

local function CreateEmoteButton(i, content)
    local b = CreateFrame("Button", "LNEmoteSearchBtn"..i, content)
    b:SetSize(290, 28)
    b:SetPoint("TOPLEFT", content, "TOPLEFT", 5, -((i-1)*30))
    b.text = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    b.text:SetPoint("LEFT", 6, 0)
    b.text:SetJustifyH("LEFT")
    b:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
    b:EnableMouse(true)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:SetScript("OnClick", function(self, button)
        local e = self._emote
        if not e then return end

        if button == "LeftButton" then
            if type(DoEmote) == "function" then
                local ok = pcall(DoEmote, e.token)
                if not ok then pcall(DoEmote, strupper(e.token)) end
            else
                SafeRunMacroText("/"..e.token)
            end
        elseif button == "RightButton" then
            local edit
            if ChatEdit_GetActiveWindow then edit = ChatEdit_GetActiveWindow()
            elseif DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.editBox then edit = DEFAULT_CHAT_FRAME.editBox end

            if edit and edit:HasFocus() and type(edit.Insert) == "function" then
                edit:Insert("/"..e.token.." ")
            else
                SafeChatFrameOpenChat("/"..e.token.." ")
            end
        end
    end)

    return b
end

EnsureEmoteButtons = function(count)
    local content = EmoteSearchFrame and EmoteSearchFrame.content
    if not content then return end

    for i = #emoteButtons + 1, count do
        local b = CreateEmoteButton(i, content)
        b:Hide()
        emoteButtons[i] = b
    end
end

local function InitEmoteSearchFrame()
    if EmoteSearchFrame then return EmoteSearchFrame end
    local frame = CreateFrame("Frame", "LNuiChatEmoteSearchFrame", UIParent, "BackdropTemplate")
    frame:SetSize(310, 350)
    frame:SetBackdrop({
        bgFile = "Interface/ChatFrame/ChatFrameBackground",
        edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 12,
    })
    frame:SetBackdropColor(0.06,0.06,0.06,0.8)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetClampedToScreen(true)
    frame:SetFrameStrata("DIALOG")
    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 12, -10)
    title:SetText(L("表情动作"))
    local closeBtn = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", -6, -6)
    closeBtn:SetScript("OnClick", function() frame:Hide() end)
    local drag = CreateFrame("Frame", nil, frame)
    drag:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    drag:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, 0)
    drag:SetHeight(28)
    drag:EnableMouse(true)
    drag:SetScript("OnMouseDown", function(self, button)
        if button == "LeftButton" then frame:StartMoving() end
    end)

    drag:SetScript("OnMouseUp", function(self, button) frame:StopMovingOrSizing() end)
    local search = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
    search:SetSize(220, 24)
    search:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -12)
    search:SetAutoFocus(false)
    search:SetScript("OnTextChanged", function(self) UpdateEmoteList(self:GetText()) end)
    search:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    search:SetScript("OnEscapePressed", function(self) self:SetText(""); self:ClearFocus(); UpdateEmoteList("") end)
    search:SetText(L("搜索表情（中/英/拼音）"))
    frame.searchBox = search
    local clearBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    clearBtn:SetSize(60, 24)
    clearBtn:SetPoint("LEFT", search, "RIGHT", 8, 0)
    clearBtn:SetText(L("清空"))
    clearBtn:SetScript("OnClick", function() search:SetText(""); search:ClearFocus(); UpdateEmoteList("") end)
    local help = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    help:SetPoint("TOPLEFT", search, "BOTTOMLEFT", 0, -6)
    help:SetText(L("左键执行 · 右键插入"))
    local scrollFrame = CreateFrame("ScrollFrame", "LNEmoteSearchScroll", frame, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", help, "BOTTOMLEFT", 0, -8)
    scrollFrame:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -28, 12)
    local content = CreateFrame("Frame", nil, scrollFrame)
    content:SetSize(290, 1)
    scrollFrame:SetScrollChild(content)
    frame.content = content

    for i = 1, MAX_BUTTONS do
        local b = CreateEmoteButton(i, content)
        b:Hide()
        emoteButtons[i] = b
    end

    UpdateEmoteList("")
    frame:Hide()
    EmoteSearchFrame = frame

    return frame
end

function _G.LNuiChatEmoteSearch.Toggle()
    local frame = InitEmoteSearchFrame()

    if frame:IsShown() then
        frame:Hide()
    else
        frame:ClearAllPoints()
        local channelBar = _G.LNuiChat or _G.ChannelBar

        if channelBar then
            frame:SetPoint("BOTTOM", channelBar, "TOP", 200, 5)
        else
            local editBox = _G.ChatFrame1EditBox or (DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.editBox)
            if editBox then frame:SetPoint("BOTTOM", editBox, "TOP", 200, 5)
            else frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0) end
        end

        frame:Show()
        frame.searchBox:SetText("")
        UpdateEmoteList("")
    end
end

local UnitName, GetRealmName = UnitName, GetRealmName
local smartDefault = _G.LNuiChat_SmartState or {
    hooked = false,
    skipNextApply = false,
    wasInGroup = false,
    wasInRaid = false,
    lastKey = nil,
}
_G.LNuiChat_SmartState = smartDefault
local SMART_RECORDABLE = {
    SAY = true, YELL = true, PARTY = true, RAID = true, RAID_WARNING = true,
    INSTANCE_CHAT = true, GUILD = true, OFFICER = true,
    CHANNEL = true, WHISPER = true, BN_WHISPER = true,
}

local function GetSmartCharDB()
    local player = UnitName("player")
    if not player or player == "" then return nil end
    local db = _G.LNuiChatDB
    if not db then return nil end
    local charKey = player .. "-" .. GetRealmName()
    if not db[charKey] then db[charKey] = {} end

    return db[charKey]
end

local function GetSavedChatType()
    local cdb = GetSmartCharDB()
    if not cdb then return nil, nil, nil end

    return cdb.lastChatType, cdb.lastChannelTarget, cdb.lastTellTarget
end

local function SaveChatType(chatType, channelTarget, tellTarget)
    local cdb = GetSmartCharDB()
    if not cdb then return end
    cdb.lastChatType = chatType
    cdb.lastChannelTarget = channelTarget
    cdb.lastTellTarget = tellTarget
end

local function IsChatTypeUsable(chatType, channelTarget, tellTarget)
    if chatType == "SAY" or chatType == "YELL" then return true end
    if chatType == "PARTY" then return IsInGroup() end
    if chatType == "RAID" or chatType == "RAID_WARNING" then return IsInRaid() end
    if chatType == "INSTANCE_CHAT" then return IsInstanceChatUsable() end
    if chatType == "GUILD" or chatType == "OFFICER" then return IsInGuild() end

    if chatType == "CHANNEL" then
        if not channelTarget then return false end
        local id = GetChannelName(tonumber(channelTarget) or channelTarget)

        return id and id > 0
    end

    if chatType == "WHISPER" or chatType == "BN_WHISPER" then
        return tellTarget ~= nil and tellTarget ~= ""
    end

    return false
end

local function IsSmartDefaultEnabled()
    local db = _G.LNuiChatDB
    local enabled = db and db.global and db.global.smartDefaultEnabled
    if enabled == nil then return true end

    return enabled
end

_G.LNuiChat_IsSmartDefaultEnabled = IsSmartDefaultEnabled

local function GetDesiredChatType()
    local chatType, channelTarget, tellTarget = GetSavedChatType()

    if chatType and SMART_RECORDABLE[chatType] and IsChatTypeUsable(chatType, channelTarget, tellTarget) then
        return chatType, channelTarget, tellTarget
    end

    if IsSmartDefaultEnabled() then
        if IsInRaid() then return "RAID", nil, nil end
        if IsInGroup() then return "PARTY", nil, nil end
    end

    return "SAY", nil, nil
end

local function ResolveButtonKey(chatType, channelTarget)
    if chatType == "SAY" then return "say" end
    if chatType == "YELL" then return "yell" end
    if chatType == "PARTY" then return "party" end
    if chatType == "RAID" or chatType == "RAID_WARNING" then return "raid" end
    if chatType == "INSTANCE_CHAT" then return "instance" end
    if chatType == "GUILD" or chatType == "OFFICER" then return "guild" end

    if chatType == "CHANNEL" and channelTarget then
        local okCalc, key = pcall(function()
            local num = tonumber(channelTarget) or channelTarget
            local _, name = GetChannelName(num)
            if not name then return nil end
            local plain = name:gsub("%s+", ""):lower()

            local function nameHas(...)
                local list = { ... }

                for _, kw in ipairs(list) do
                    local key = kw:gsub("%s+", ""):lower()
                    local okFind, found = pcall(function() return plain:find(key, 1, true) end)
                    if okFind and found then return true end
                end

                return false
            end

            if nameHas("大脚世界频道", "大腳世界頻道", "BigFoot", "Dajiao") then return "world" end
            if nameHas("新手", "Newcomer") then return "newbie" end
            if nameHas("综合", "綜合", "General") then return "general" end
            if nameHas("交易", "Trade") then return "trade" end
            if nameHas("寻求组队", "尋求組隊", "Looking For Group") then return "lfg" end
            if _G.ChannelBar and _G.ChannelBar.IsCommunityChannelNumber
               and _G.ChannelBar:IsCommunityChannelNumber(num) then
                return "comm_" .. num
            end

            return nil
        end)

        if okCalc and key then return key end
    end

    return nil
end

local function RefreshSmartIndicator()
    local chatType, channelTarget = GetDesiredChatType()
    local key = ResolveButtonKey(chatType, channelTarget)

    if key ~= smartDefault.lastKey then
        smartDefault.lastKey = key

        if _G.ChannelBar and _G.ChannelBar.UpdateDefaultIndicator then
            _G.ChannelBar:UpdateDefaultIndicator()
        end
    end
end

_G.LNuiChat_GetSmartDefault = function()
    local chatType, channelTarget = GetDesiredChatType()

    return ResolveButtonKey(chatType, channelTarget)
end

_G.LNuiChat_OnSmartDefaultToggled = function(enabled)

    if not enabled then
        local savedType = GetSavedChatType()

        if savedType == "PARTY" or savedType == "RAID" or savedType == "RAID_WARNING" then
            SaveChatType("SAY", nil, nil)
        end
    end

    RefreshSmartIndicator()
end

local function ApplySmartDefault(editBox)
    if not editBox then return end
    if not IsSmartDefaultEnabled() then return end
    local curType = editBox:GetAttribute("chatType")

    if curType == "WHISPER" or curType == "BN_WHISPER" then
        local t = editBox:GetAttribute("tellTarget")
        if t and t ~= "" then return end
    elseif curType == "CHANNEL" then
        local ct = editBox:GetAttribute("channelTarget")

        if ct then
            local id = GetChannelName(tonumber(ct) or ct)
            if id and id > 0 then return end
        end
    end

    local chatType, channelTarget, tellTarget = GetDesiredChatType()

    if curType == chatType and chatType ~= "CHANNEL" and chatType ~= "WHISPER" and chatType ~= "BN_WHISPER" then
        return
    end

    pcall(function()
        editBox:SetAttribute("chatType", chatType)

        if chatType == "CHANNEL" then
            editBox:SetAttribute("channelTarget", tostring(channelTarget))
        elseif chatType == "WHISPER" or chatType == "BN_WHISPER" then
            editBox:SetAttribute("tellTarget", tellTarget)
        end
    end)

    SafeChatEditUpdateHeader(editBox)
end

local function RecordChatType(chatType, channelTarget, tellTarget)
    if not chatType or not SMART_RECORDABLE[chatType] then return end
    SaveChatType(chatType, channelTarget, tellTarget)
    RefreshSmartIndicator()
end

_G.LNuiChat_RecordChatType = RecordChatType

local function HookSmartDefault()
    if smartDefault.hooked then return end
    smartDefault.hooked = true
    pcall(hooksecurefunc, "SendChatMessage", function(_, chatType, _, target)
        if not chatType or not SMART_RECORDABLE[chatType] then return end
        local eb = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow()
        if eb and not (eb:IsShown() or eb:HasFocus()) then eb = nil end

        if not eb then
            for i = 1, NUM_CHAT_WINDOWS do
                local b = _G["ChatFrame"..i.."EditBox"]
                if b and (b:IsShown() or b:HasFocus()) then eb = b break end
            end
        end

        if not eb then return end
        local channelTarget, tellTarget

        if chatType == "CHANNEL" then
            if not target then return end
            channelTarget = target
        elseif chatType == "WHISPER" then
            if not target or target == "" then return end
            tellTarget = target
        end

        RecordChatType(chatType, channelTarget, tellTarget)
    end)

    pcall(hooksecurefunc, "ChatEdit_ParseText", function(editBox)
        if not editBox then return end
        local chatType = editBox:GetAttribute("chatType")
        if not chatType or not SMART_RECORDABLE[chatType] then return end
        local channelTarget, tellTarget

        if chatType == "CHANNEL" then
            channelTarget = editBox:GetAttribute("channelTarget")
            if not channelTarget then return end
        elseif chatType == "WHISPER" or chatType == "BN_WHISPER" then
            tellTarget = editBox:GetAttribute("tellTarget")
            if not tellTarget or tellTarget == "" then return end
        end

        RecordChatType(chatType, channelTarget, tellTarget)
    end)

    local function MarkExplicit()
        smartDefault.skipNextApply = true
        C_Timer.After(0, function() smartDefault.skipNextApply = false end)
    end

    if ChatEdit_SetChatTypeFromSlashCommand then
        pcall(hooksecurefunc, "ChatEdit_SetChatTypeFromSlashCommand", MarkExplicit)
    end

    pcall(hooksecurefunc, "ChatFrame_OpenChat", function(text)
        if text and strsub(text, 1, 1) == "/" then MarkExplicit() end
    end)
    do
        local lastTextByBox = setmetatable({}, { __mode = "k" })

        local function RecordEditBoxChannel(editBox)
            local chatType = editBox:GetAttribute("chatType")
            if not chatType or not SMART_RECORDABLE[chatType] then return end
            local channelTarget, tellTarget

            if chatType == "CHANNEL" then
                channelTarget = editBox:GetAttribute("channelTarget")
                if not channelTarget then return end
            elseif chatType == "WHISPER" or chatType == "BN_WHISPER" then
                tellTarget = editBox:GetAttribute("tellTarget")
                if not tellTarget or tellTarget == "" then return end
            end

            RecordChatType(chatType, channelTarget, tellTarget)
        end

        local function OnEditBoxTextChanged(editBox)
            local prev = lastTextByBox[editBox]
            lastTextByBox[editBox] = editBox:GetText() or ""
            if type(prev) ~= "string" or not string_find(prev, "^/%S") then return end
            if strsub(lastTextByBox[editBox], 1, 1) == "/" then return end
            RecordEditBoxChannel(editBox)
        end

        for i = 1, NUM_CHAT_WINDOWS do
            local editBox = _G["ChatFrame"..i.."EditBox"]

            if editBox and not editBox.lnuiTextHooked then
                editBox.lnuiTextHooked = true
                editBox:HookScript("OnTextChanged", OnEditBoxTextChanged)
            end
        end

        if ChatEdit_HandleChatType then
            pcall(hooksecurefunc, "ChatEdit_HandleChatType", function(editBox, msgType)
                if not editBox or not msgType then return end
                if editBox:GetAttribute("chatType") ~= string_lower(tostring(msgType))
                   and string_lower(tostring(msgType)) ~= string_lower(tostring(editBox:GetAttribute("chatType") or "")) then
                    return
                end

                RecordEditBoxChannel(editBox)
            end)
        end

        if ChatEdit_SetChatTypeFromSlashCommand then
            pcall(hooksecurefunc, "ChatEdit_SetChatTypeFromSlashCommand", function(editBox)
                if editBox then RecordEditBoxChannel(editBox) end
            end)
        end
    end

    local function HandleChannelLinkClick(link, button)
        pcall(function()
            if not link or button ~= "LeftButton" then return end
            if strsub(link, 1, 8) ~= "channel:" then return end
            local num = tonumber(string_match(link, "(%d+)$"))
            if not num then return end
            local id = GetChannelName(num)
            if not id or id <= 0 then return end
            RecordChatType("CHANNEL", num, nil)
        end)
    end

    if SetItemRef then
        pcall(hooksecurefunc, "SetItemRef", function(link, _, button)
            HandleChannelLinkClick(link, button)
        end)
    end

    if ChatFrame_OnHyperlinkClick then
        pcall(hooksecurefunc, "ChatFrame_OnHyperlinkClick", function(_, link, _, button)
            HandleChannelLinkClick(link, button)
        end)
    end

    for i = 1, NUM_CHAT_WINDOWS do
        local editBox = _G["ChatFrame"..i.."EditBox"]

        if editBox and not editBox.lnuiShowHooked then
            editBox.lnuiShowHooked = true
            editBox:HookScript("OnShow", function(self)
                if smartDefault.skipNextApply then return end
                ApplySmartDefault(self)
            end)
        end
    end
end

local smartEventFrame = _G.LNuiChat_SmartEventFrame or CreateFrame("Frame")
_G.LNuiChat_SmartEventFrame = smartEventFrame

if not smartEventFrame.lnuiRegistered then
    smartEventFrame.lnuiRegistered = true
    smartEventFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
    smartEventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
    smartEventFrame:SetScript("OnEvent", function(_, event)

        if event == "PLAYER_ENTERING_WORLD" then
            C_Timer.After(1.5, RefreshSmartIndicator)

            return
        end

        local inRaid = IsInRaid()
        local inGroup = IsInGroup()

        if IsSmartDefaultEnabled() then
            if inRaid and not smartDefault.wasInRaid then
                local cur = GetSavedChatType()

                if not cur or cur == "SAY" or cur == "YELL" then
                    SaveChatType("RAID", nil, nil)
                end
            elseif inGroup and not inRaid and not smartDefault.wasInGroup then
                local cur = GetSavedChatType()

                if not cur or cur == "SAY" or cur == "YELL" then
                    SaveChatType("PARTY", nil, nil)
                end
            end
        end

        if inRaid ~= smartDefault.wasInRaid or inGroup ~= smartDefault.wasInGroup then
            smartDefault.wasInGroup = inGroup
            smartDefault.wasInRaid = inRaid
            RefreshSmartIndicator()
        end
    end)
end

local addonName = "LNuiChat"

local function InitializeAllFeatures()
    if LNRT.featuresInitialized then return end
    LNRT.featuresInitialized = true
    AdjustChatInputPosition()
    InitializeTabSwitch()
    InitializeChatLinkTooltip()
    InitializeAltArrowMode()
    _G.LNuiChatEmote.Init()
    InitializeWhisperSticky()
    HookSmartDefault()
    HookEditBoxPositioning()
    RefreshSmartIndicator()
end

local mainFrame = _G.LNuiChat_MainFrame or CreateFrame("Frame")
_G.LNuiChat_MainFrame = mainFrame

if not mainFrame.lnuiRegistered then
    mainFrame.lnuiRegistered = true
    mainFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
    mainFrame:SetScript("OnEvent", function(self, event)

        if event == "PLAYER_ENTERING_WORLD" and not LNRT.featuresInitialized then
            C_Timer.After(2, InitializeAllFeatures)
        end
    end)
end

local loadFrame = _G.LNuiChat_LoadFrame or CreateFrame("Frame")
_G.LNuiChat_LoadFrame = loadFrame

if not loadFrame.lnuiRegistered then
    loadFrame.lnuiRegistered = true
    loadFrame:RegisterEvent("ADDON_LOADED")
    loadFrame:SetScript("OnEvent", function(self, event, addonNameLoaded)

        if addonNameLoaded == addonName then
            C_Timer.After(1, InitializeAllFeatures)
        end
    end)
end

local chatFrameHook = _G.LNuiChat_ChatHookFrame or CreateFrame("Frame")
_G.LNuiChat_ChatHookFrame = chatFrameHook

if not chatFrameHook.lnuiRegistered then
    chatFrameHook.lnuiRegistered = true
    chatFrameHook:RegisterEvent("CHAT_MSG_CHANNEL")
    chatFrameHook:RegisterEvent("CHAT_MSG_SAY")
    chatFrameHook:RegisterEvent("CHAT_MSG_YELL")
    chatFrameHook:RegisterEvent("CHAT_MSG_GUILD")
    chatFrameHook:RegisterEvent("CHAT_MSG_PARTY")
    chatFrameHook:RegisterEvent("CHAT_MSG_RAID")
    chatFrameHook:SetScript("OnEvent", function()
        if not LNRT.tabSwitchHooked then pcall(InitializeTabSwitch) end
        if not LNRT.chatLinkTooltipHooked then pcall(InitializeChatLinkTooltip) end

        if LNRT.tabSwitchHooked and LNRT.chatLinkTooltipHooked then
            chatFrameHook:UnregisterAllEvents()
            chatFrameHook:SetScript("OnEvent", nil)
        end
    end)
end
