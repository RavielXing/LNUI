local L = _G.LNuiL or function(key) return key end
local addonName = ...
local ChannelBar = _G.ChannelBar

if not ChannelBar then
    ChannelBar = CreateFrame("Frame", addonName, UIParent)
    _G.ChannelBar = ChannelBar
end

local CreateFrame, tinsert, wipe, ipairs, print, pcall, type, unpack, math =
      CreateFrame, table.insert, table.wipe, ipairs, print, pcall, type, unpack, math
local GetChannelName, JoinPermanentChannel, LeaveChannelByName = GetChannelName, JoinPermanentChannel, LeaveChannelByName
local UnitAffectingCombat, IsInGroup = UnitAffectingCombat, IsInGroup
local C_PartyInfo, C_Timer = C_PartyInfo, C_Timer
local IsControlKeyDown, ReloadUI, ResetInstances = IsControlKeyDown, ReloadUI, ResetInstances
local RandomRoll, ChatFrame_OpenChat = RandomRoll, ChatFrame_OpenChat
local ChatEdit_ChooseBoxForSend, ChatEdit_SendText = ChatEdit_ChooseBoxForSend, ChatEdit_SendText
local DEFAULT_CHAT_FRAME = DEFAULT_CHAT_FRAME
local GetTime, IsInInstance = GetTime, IsInInstance
local C_ChallengeMode = C_ChallengeMode
local GameTooltip = GameTooltip
local str_find, str_upper, str_len = string.find, string.upper, string.len
local ChatFrame_AddMessageEventFilter = ChatFrame_AddMessageEventFilter
local LNicon = "|TInterface/AddOns/LNuiChat/Media/Emotion/laonong:20|t"
local CreateColor, C_ColorUtil_WrapTextInColor = CreateColor, C_ColorUtil and C_ColorUtil.WrapTextInColor
-- 功能门控：客户端检测与开关集中由 LNuiChatCompat 管理（详见 LNuiCompat.lua），
local Compat = _G.LNuiChatCompat

local function FeatureAvailable(featureId)
    return not Compat or Compat:IsFeatureAvailable(featureId)
end

local function SafeChatFrameOpenChat(text)

    if ChatFrame_OpenChat then
        C_Timer.After(0, function()
            ChatFrame_OpenChat(text)
        end)
    end
end

local function SafeChatEditSendText(editBox, chatType)

    if ChatEdit_SendText then
        securecall(ChatEdit_SendText, editBox, chatType)
    end
end

local function SafeChatEditActivateChat(editBox)
    local activate = _G.ChatEdit_ActivateChat

    if activate then
        securecall(activate, editBox)
    end
end

local function SafeChatEditUpdateHeader(editBox)
    if not editBox then return end

    if ChatEdit_UpdateHeader then
        securecall(ChatEdit_UpdateHeader, editBox)
    end

    pcall(function()
        local chatType = editBox:GetAttribute("chatType")
        local info = chatType and ChatTypeInfo and ChatTypeInfo[chatType]

        if info and editBox.header then
            editBox.header:SetTextColor(info.r, info.g, info.b)
        end
    end)
end

local function SafeCopy(str)
    if type(str) ~= "string" then return str end
    if str_len(str) > 2000 then return str end
    local ok = pcall(function() str:gsub("", "") end)
    if ok then return str end

    return "[Protected]"
end

-- 快捷键触发时屏蔽 Shift/Alt 判定：绑定了带 Shift/Alt 的组合键时，不应误走“屏蔽世界频道/通报团队”等分支（--lnui）
local suppressClickModifiers = false

local function IsClickModifierDown(isDown)
    if suppressClickModifiers then return false end

    return isDown()
end

local BUTTON_SIZE = 24
local BUTTON_GAP = 1
local SKIN_STYLES = {
    BLIZZARD = {
        template = "UIMenuButtonStretchTemplate",
        backdrop = nil,
        borderColor = {0.5, 0.5, 0.5, 1},
        bgColor = {0, 0, 0, 0.8},
        hoverColor = {1, 1, 1, 0.3},
        font = "GameFontNormalSmall",
        useHighlightTexture = true,
        flat = false,
    },
    ELVUI = {
        template = nil,
        backdrop = {
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            tile = false, tileSize = 0, edgeSize = 1,
            insets = {left = 0, right = 0, top = 0, bottom = 0}
        },
        borderColor = {0.2, 0.2, 0.2, 1},
        bgColor = {0.1, 0.1, 0.1, 0.8},
        hoverColor = {0.25, 0.25, 0.25, 0.9},
        font = "GameFontNormalSmall",
        useHighlightTexture = false,
        flat = true,
    },
    TRANSPARENT = {
        template = nil,
        backdrop = {
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            tile = false, tileSize = 0, edgeSize = 1,
            insets = {left = 0, right = 0, top = 0, bottom = 0}
        },
        borderColor = {1, 1, 1, 0},
        bgColor = {0, 0, 0, 0},
        hoverColor = {1, 1, 1, 0.15},
        font = "GameFontNormalSmall",
        useHighlightTexture = false,
        flat = true,
        transparent = true,
    },
    DROPDOWN = {
        template = nil,
        backdrop = nil,
        borderColor = {0.5, 0.5, 0.5, 1},
        bgColor = {0, 0, 0, 0},
        hoverColor = {1, 1, 1, 0.3},
        font = "GameFontNormalSmall",
        useHighlightTexture = false,
        flat = false,
        dropdown = true,
    }
}
local DEFAULT_SKIN = "BLIZZARD"
local DB = nil
local activeButtons = ChannelBar.activeButtons or {}
ChannelBar.activeButtons = activeButtons
local buttonRegistry = {}
local communityKeys = {}
local countdownState = {isCounting = false, timerHandle = nil, trigger = nil}
local rebuildDebounce = nil
local ICONS = {
    ["骰"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\roll", offset = 8},
    ["世"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\shijie", offset = 8},
    ["重"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\chongzhi", offset = 4},
    ["倒"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\daojishi", offset = 6},
    ["就"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\jiuwei", offset = 8},
    ["复"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\fuzhi", offset = 6},
    ["表"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\biaoqing", offset = -1},
    ["属"] = {path = "Interface\\AddOns\\LNuiChat\\Media\\shuxing", offset = 0},
}
local COLORFUL_COLORS = {
    ["新"]={0.4,0.8,1}, ["说"]={1,1,1}, ["喊"]={1,0.25,0.25}, ["队"]={0.67,0.67,1},
    ["团"]={1,0.5,0}, ["副"]={1,1,0}, ["会"]={0.25,1,0.25},
    ["世"]={1,0.75,0.75}, ["交"]={0.15,0.7,0}, ["就"]={0.75,0.75,0},
    ["倒"]={0.8,0.3,0}, ["骰"]={1,1,1}, ["重"]={0,0.8,1},
    ["综"]={0.5,0.5,1}, ["寻"]={1,0.3,0.75}, ["复"]={1,0.82,0}, ["表"]={1,0.82,0},
    ["属"]={0.5,0.8,1},
}
local DEFAULT_COLOR = {1, 0.82, 0}

local function Print(msg, color)
    color = color or "19CCF9"
    print(LNicon .. "|cff" .. color .. "[老农聊天条]:|r " .. msg)
end

-- 大脚世界频道：简体客户端原生可用；繁体客户端由用户在设置中显式开启后可用；英文客户端不提供
-- 频道名固定使用简体“大脚世界频道”，不随客户端语系改动，否则会加入另一个繁体频道
local DAJIAO_WORLD_CHANNEL_NAME = "大脚世界频道"

local function GetClientLocale()
    local ok, loc = pcall(function() return GetLocale() end)
    if ok and type(loc) == "string" and loc ~= "" then return loc end

    return "zhCN"
end

local function IsTraditionalClient()
    return GetClientLocale() == "zhTW"
end

local function IsDajiaoWorldEnabled()
    local db = _G.LNuiChatDB

    return (db and db.global and db.global.dajiaoWorldEnabled) == true
end

local function IsWorldChannelSupported()
    local loc = GetClientLocale()
    if loc == "zhCN" then return true end
    if loc == "zhTW" then return IsDajiaoWorldEnabled() end

    return false
end

-- 客户端是否具备大脚世界频道能力（繁体还需用户开启），用于设置面板决定是否显示相关选项
local function IsWorldChannelCapable()
    local loc = GetClientLocale()

    return loc == "zhCN" or loc == "zhTW"
end

_G.LNuiChat_IsWorldChannelSupported = IsWorldChannelSupported
_G.LNuiChat_IsWorldChannelCapable = IsWorldChannelCapable
_G.LNuiChat_IsTraditionalClient = IsTraditionalClient
_G.LNuiChat_IsDajiaoWorldEnabled = IsDajiaoWorldEnabled
_G.LNuiChat_DajiaoWorldChannelName = DAJIAO_WORLD_CHANNEL_NAME

local function GetDB()
    if DB then return DB end

    if not _G.LNuiChatDB then
        _G.LNuiChatDB = {visible = {}, pos = nil, colorScheme = "DEFAULT", hasMoved = false, iconMode = true, layout = "horizontal"}
    end

    local db = _G.LNuiChatDB
    if not db.visible then db.visible = {} end
    if not db.colorScheme then db.colorScheme = "DEFAULT" end
    if db.hasMoved == nil then db.hasMoved = false end
    if db.iconMode == nil then db.iconMode = true end
    if db.layout == nil then db.layout = "horizontal" end
    if not db.global then db.global = {} end
    if db.global.dajiaoWorldEnabled == nil then db.global.dajiaoWorldEnabled = false end

    if db.worldBlockEnabled ~= nil then
        ChannelBar.worldBlockEnabled = (db.worldBlockEnabled == true) and IsWorldChannelSupported() or false
    end

    if db.scale == nil then db.scale = 1 end
    if db.skinStyle == nil then db.skinStyle = DEFAULT_SKIN end
    DB = db

    return db
end

-- 频道名随客户端语种不同（简体/繁体/英文），用候选名匹配，避免写死简体名在繁体客户端失效
-- 大脚世界频道例外：任何客户端都固定使用简体频道名
local CHANNEL_NAMES = {
    newbie  = { zhCN = "新手聊天", zhTW = "新手上路", enUS = "Newcomer Chat" },
    general = { zhCN = "综合",     zhTW = "綜合",     enUS = "General" },
    trade   = { zhCN = "交易",     zhTW = "交易",     enUS = "Trade" },
    lfg     = { zhCN = "寻求组队", zhTW = "尋求組隊", enUS = "Looking For Group" },
    world   = { zhCN = DAJIAO_WORLD_CHANNEL_NAME, zhTW = DAJIAO_WORLD_CHANNEL_NAME, enUS = DAJIAO_WORLD_CHANNEL_NAME },
}
local CHANNEL_EXTRA = {
    newbie  = { "新手聊天", "新手上路", "新手頻道", "新兵頻道", "新人頻道", "Newcomer Chat" },
    general = { "综合", "綜合", "General" },
    trade   = { "交易", "Trade" },
    lfg     = { "寻求组队", "尋求組隊", "Looking For Group" },
    world   = { DAJIAO_WORLD_CHANNEL_NAME },
}

local function GetChannelCandidates(key)
    local set = CHANNEL_NAMES[key]
    if not set then return nil end
    local loc = GetClientLocale()
    local out, seen = {}, {}

    local function add(n)

        if type(n) == "string" and n ~= "" and not seen[n] then
            seen[n] = true
            out[#out + 1] = n
        end
    end

    add(set[loc])
    add(set.zhCN)
    add(set.zhTW)
    add(set.enUS)
    for _, n in ipairs(CHANNEL_EXTRA[key] or {}) do add(n) end

    return out
end

local function GetJoinChannelName(key)
    if key == "world" then return DAJIAO_WORLD_CHANNEL_NAME end
    local set = CHANNEL_NAMES[key]
    if not set then return nil end

    return set[GetClientLocale()] or set.zhCN
end

local function FindChannelByKeyword(keyword)
    local cands
    if type(keyword) == "table" then cands = keyword else cands = { keyword } end
    if #cands == 0 then return nil, nil end
    local scanMax = 20

    if GetNumDisplayChannels then
        local n = GetNumDisplayChannels()
        if n and n > scanMax then scanMax = n end
    end

    for i = 1, scanMax do
        local id, name = GetChannelName(i)

        if id and id > 0 and name and type(name) == "string" then
            local readable = true

            if Compat then
                readable = Compat:CanReadValue(name)
            elseif type(issecretvalue) == "function" then
                local ok, secret = pcall(issecretvalue, name)
                readable = ok and not secret
            end

            if readable then
                local plain = name:gsub("%s+", ""):lower()

                for _, kw in ipairs(cands) do
                    local key = kw:gsub("%s+", ""):lower()
                    local okMatch, found = pcall(function() return plain:find(key, 1, true) end)
                    if okMatch and found then return id, name end
                end
            end
        end
    end

    for _, kw in ipairs(cands) do
        local id = GetChannelName(kw)
        if type(id) == "number" and id > 0 then return id, kw end
    end

    return nil, nil
end

-- 繁体客户端的大脚世界频道：加入/离开与总开关（仅在用户开启后生效）
local dajiaoJoinTicker = nil

local function FindDajiaoWorldChannel()
    return FindChannelByKeyword({ DAJIAO_WORLD_CHANNEL_NAME })
end

local function GetDajiaoJoinAPI()
    if type(_G.JoinPermanentChannel) == "function" then return _G.JoinPermanentChannel end
    if type(JoinPermanentChannel) == "function" then return JoinPermanentChannel end

    if type(_G.C_ChatInfo) == "table" and type(_G.C_ChatInfo.JoinPermanentChannel) == "function" then
        return _G.C_ChatInfo.JoinPermanentChannel
    end

    return nil
end

local function GetDajiaoLeaveAPI()
    if type(_G.LeaveChannelByName) == "function" then return _G.LeaveChannelByName end
    if type(LeaveChannelByName) == "function" then return LeaveChannelByName end

    return nil
end

-- 与暴雪 /join 的处理保持一致：补登记默认聊天框的频道列表，保证消息着色与频道下拉正常
local function SyncDajiaoChannelMirror(zoneChannel)
    local frame = DEFAULT_CHAT_FRAME
    if not frame or type(frame.channelList) ~= "table" then return end
    local list = frame.channelList
    local name = DAJIAO_WORLD_CHANNEL_NAME

    for _, value in ipairs(list) do
        if type(value) == "string" and value:lower() == name:lower() then return end
    end

    local i = 1
    while list[i] do i = i + 1 end
    list[i] = name

    if type(frame.zoneChannelList) == "table" then
        frame.zoneChannelList[i] = zoneChannel or 0
    end
end

local function JoinDajiaoWorldChannel()
    if FindDajiaoWorldChannel() then return true end
    local api = GetDajiaoJoinAPI()

    if api then
        local frameID = DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME:GetID() or 1
        local ok, zoneChannel = pcall(api, DAJIAO_WORLD_CHANNEL_NAME, nil, frameID, 1)

        if ok then
            pcall(SyncDajiaoChannelMirror, zoneChannel)

            return true
        end
    end

    -- 兜底：通过聊天输入框执行 /join（频道名同样是简体，不受客户端语系影响）
    local editBox = ChatEdit_ChooseBoxForSend and ChatEdit_ChooseBoxForSend()
    if not editBox then return false end
    pcall(function()
        editBox:SetText("/join " .. DAJIAO_WORLD_CHANNEL_NAME)
        securecall(ChatEdit_SendText, editBox, 1)
    end)

    return true
end

local function LeaveDajiaoWorldChannel()
    local id = FindDajiaoWorldChannel()
    if not id then return false end
    local api = GetDajiaoLeaveAPI()

    if api then
        local ok = pcall(api, DAJIAO_WORLD_CHANNEL_NAME)
        if ok then return true end
    end

    local editBox = ChatEdit_ChooseBoxForSend and ChatEdit_ChooseBoxForSend()
    if not editBox then return false end
    pcall(function()
        editBox:SetText("/leave " .. tostring(id))
        securecall(ChatEdit_SendText, editBox, 1)
    end)

    return true
end

-- 登录/切换地区后确保频道存在：加入需要一点时间，短时轮询几次即可
local function ScheduleDajiaoWorldJoin(verbose)
    if not IsTraditionalClient() or not IsDajiaoWorldEnabled() then return end
    if FindDajiaoWorldChannel() then return end
    if dajiaoJoinTicker then return end
    local attempts = 0

    local function Stop()
        if dajiaoJoinTicker then dajiaoJoinTicker:Cancel() end
        dajiaoJoinTicker = nil
    end

    dajiaoJoinTicker = C_Timer.NewTicker(2.5, function()

        if FindDajiaoWorldChannel() then
            Stop()
            if verbose then Print(L("大脚世界频道已加入！")) end

            return
        end

        if not IsTraditionalClient() or not IsDajiaoWorldEnabled() then
            Stop()

            return
        end

        attempts = attempts + 1

        if attempts > 3 then
            Stop()

            if verbose then
                Print(L("大脚世界频道自动加入失败，请右键点击聊天条上的“世”按钮手动加入"))
            end

            return
        end

        JoinDajiaoWorldChannel()
    end)
end

function ChannelBar:SetDajiaoWorldEnabled(enabled)
    local db = GetDB()
    enabled = enabled and true or false
    db.global.dajiaoWorldEnabled = enabled
    if dajiaoJoinTicker then dajiaoJoinTicker:Cancel() end
    dajiaoJoinTicker = nil

    if not enabled then
        local left = LeaveDajiaoWorldChannel()
        ChannelBar.worldBlockEnabled = false
        self:Rebuild()
        Print(left and L("大脚世界频道已关闭，已离开频道！") or L("大脚世界频道已关闭！"))

        return
    end

    -- 开启后强制显示“世”按钮，并恢复之前的屏蔽状态
    db.visible.world = true
    ChannelBar.worldBlockEnabled = db.worldBlockEnabled == true
    self:Rebuild()
    if not IsTraditionalClient() then return end

    if FindDajiaoWorldChannel() then
        Print(L("大脚世界频道已开启！"))
    else
        Print(L("大脚世界频道已开启，正在加入频道…"))
        ScheduleDajiaoWorldJoin(true)
    end
end

_G.LNuiChat_SetDajiaoWorldEnabled = function(enabled)

    if ChannelBar and ChannelBar.SetDajiaoWorldEnabled then
        ChannelBar:SetDajiaoWorldEnabled(enabled)
    end
end

local function RefreshColorScheme()
    local db = GetDB()
    ChannelBar.colorScheme = db.global and db.global.colorScheme or db.colorScheme or "DEFAULT"
end

local function GetColorForText(text)
    if not ChannelBar.colorScheme then RefreshColorScheme() end

    if ChannelBar.colorScheme == "COLORFUL" then
        return COLORFUL_COLORS[text] or DEFAULT_COLOR
    end

    return DEFAULT_COLOR
end

local function GetLayout()
    local db = GetDB()

    return db.global and db.global.layout or db.layout or "horizontal"
end

local function GetSkinStyle()
    local db = GetDB()

    return db.global and db.global.skinStyle or db.skinStyle or DEFAULT_SKIN
end

local function IsVisible(key)
    if key == "world" and not IsWorldChannelSupported() then return false end
    local db = GetDB()

    if db.visible[key] == nil then
        if key == "newbie" or key == "trade" or key == "lfg" then return false end

        return true
    end

    return db.visible[key]
end

local function wowStyle2PickAtlas(btn)
    if btn._wow2Muted then return "common-dropdown-c-button-disabled" end
    if btn._wow2Default then return "common-dropdown-c-button-hover-1" end
    local over = btn:IsMouseOver()
    local down = btn._wow2Down
    if down and over then return "common-dropdown-c-button-pressedhover-1"
    elseif over then return "common-dropdown-c-button-hover-1"
    elseif down then return "common-dropdown-c-button-pressed-1" end

    return "common-dropdown-c-button"
end

local function wowStyle2Refresh(btn)
    if not btn.wow2bg then return end
    btn.wow2bg:SetAtlas(wowStyle2PickAtlas(btn), false)

    if btn.wow2arrow then
        local show = not btn._wow2Muted and btn:IsMouseOver()
        btn.wow2arrow:SetShown(show)
        btn.wow2arrow:SetDesaturated(btn._wow2Muted)
    end
end

function ChannelBar:UpdateWorldButtonVisual(btn)
    if not btn or btn.cfgKey ~= "world" then return end
    local skinKey = GetSkinStyle()
    local skin = SKIN_STYLES[skinKey] or SKIN_STYLES[DEFAULT_SKIN]
    local isElvUI = skinKey == "ELVUI"
    local isTransparent = skinKey == "TRANSPARENT"
    local isDropdown = skinKey == "DROPDOWN"
    local fs = btn:GetFontString()

    if fs then
        if ChannelBar.worldBlockEnabled then
            fs:SetTextColor(1, 0.2, 0.2)
        else
            local color = GetColorForText(btn.cfgText)
            fs:SetTextColor(unpack(color))
        end
    end

    if btn.iconTexture then btn.iconTexture:SetDesaturated(ChannelBar.worldBlockEnabled) end

    if (isElvUI or isTransparent) and btn.SetBackdropColor then
        if ChannelBar.worldBlockEnabled then
            if isTransparent then btn:SetBackdropColor(0.3, 0.05, 0.05, 0.4)
            else btn:SetBackdropColor(0.2, 0.05, 0.05, 0.9) end
        else
            btn:SetBackdropColor(unpack(skin.bgColor))
        end
    end

    if isDropdown then
        btn._wow2Muted = ChannelBar.worldBlockEnabled
        wowStyle2Refresh(btn)
        if btn.fs then btn.fs:SetAlpha(ChannelBar.worldBlockEnabled and 0.45 or 1) end
    end
end

local function ToggleWorldBlock(btn)
    ChannelBar.worldBlockEnabled = not ChannelBar.worldBlockEnabled
    local db = GetDB()
    db.worldBlockEnabled = ChannelBar.worldBlockEnabled

    if btn then
        ChannelBar:UpdateWorldButtonVisual(btn)
    else
        for _, button in ipairs(activeButtons) do
            if button and button.cfgKey == "world" then
                ChannelBar:UpdateWorldButtonVisual(button)
                break
            end
        end
    end

    local statusText = ChannelBar.worldBlockEnabled and ("|cffff0000" .. L("【已屏蔽】") .. "|r")
        or ("|cff00ff00" .. L("【未屏蔽】") .. "|r")
    local actionText = ChannelBar.worldBlockEnabled and L("不再接收大脚世界频道消息！") or L("恢复接收大脚世界频道消息！")
    print(LNicon .. "|cff19CCF9[老农聊天条]:|r " .. string.format(L("%s %s - %s"), L("大脚世界频道"), statusText, actionText))
end

local ALL_BUTTONS = {
    {key="newbie", text="新", isNewbie=true, tooltip="左键：新手频道发言\n右键：加入/离开新手频道"},
    {key="say", text="说", cmd="/s ", chatType="SAY"},
    {key="yell", text="喊", cmd="/y ", chatType="YELL"},
    {key="party", text="队", cmd="/p ", chatType="PARTY"},
    {key="raid", text="团", cmd="/ra ", chatType="RAID"},
    {key="instance", text="副", cmd="/i ", chatType="INSTANCE_CHAT"},
    {key="guild", text="会", cmd="/g ", chatType="GUILD"},
    {key="general", text="综", isGeneral=true, tooltip="左键：综合频道发言"},
    {key="lfg", text="寻", isLFG=true, tooltip="左键：寻求组队发言\n右键：加入/离开频道"},
    {key="trade", text="交", isTrade=true, tooltip="左键：交易频道发言\n右键：加入/离开频道"},
    {key="world", text="世", isWorld=true, tooltip="左键单击：频道发言\nShift+左键：屏蔽/恢复\n右键：加入/离开"},
    {key="ready", text="就", func=function()
        local ok = pcall(function()
            if C_PartyInfo and C_PartyInfo.DoReadyCheck then C_PartyInfo.DoReadyCheck()
            elseif DoReadyCheck then DoReadyCheck() end
        end)

        if not ok then print(LNicon .. "|cff19CCF9[老农聊天条]:|r " .. L("就位确认失败")) end
    end, tooltip="左键：就位确认\n右键双击：离开队伍"},
    {key="countdown", text="倒", func=function()
        local ok = pcall(function()
            if C_PartyInfo and C_PartyInfo.DoCountdown then HandleCountdown(5, "Left") end
        end)

        if not ok then print(LNicon .. "|cff19CCF9[老农聊天条]:|r " .. L("倒计时失败")) end
    end, rightFunc=function()
        local ok = pcall(function()
            if C_PartyInfo and C_PartyInfo.DoCountdown then HandleCountdown(10, "Right") end
        end)

        if not ok then print(LNicon .. "|cff19CCF9[老农聊天条]:|r " .. L("倒计时失败")) end
    end, tooltip="左键：5秒倒计时\n右键：10秒倒计时"},
    {key="roll", text="骰", func=function() RandomRoll(1,100) end, rightFunc=function() if GroupLootHistoryFrame then GroupLootHistoryFrame:Show() end end, tooltip="左键：Roll点\n右键：掷骰记录"},
    {key="copy", text="复", func=function()
        if BDCL_MainFrame and BDCL_MainFrame:IsShown() then BDCL_MainFrame:Hide()
        else if ChatCopy then ChatCopy:CopyFromFrame() end end
    end, rightFunc=function()
        if _G.LNuiChat_ToggleMemo then _G.LNuiChat_ToggleMemo()
        else print(LNicon .. "|cff19CCF9[老农聊天条]:|r " .. L("备忘笔记模块未加载！")) end
    end, tooltip="左键：历史聊天\n右键：备忘笔记"},
    {key="emote", text="表", func=function() if LNuiChatEmote then LNuiChatEmote.Toggle() end end, rightFunc=function() if _G.LNuiChatEmoteSearch then _G.LNuiChatEmoteSearch.Toggle() end end, tooltip="左键：表情图标\n右键：表情动作"},
    {key="stats", text="属", isStats=true, feature="StatsReport", func=function()
        if _G.LNuiChat_StatsReport then _G.LNuiChat_StatsReport.InsertToCurrentChat() end
    end, rightFunc=function()
        if _G.LNuiChat_StatsReport then _G.LNuiChat_StatsReport.Report("PARTY") end
    end, tooltip="左键：属性通报到当前频道\n右键：属性通报到小队\nShift+左键：通报到团队\nShift+右键：通报到公会\nAlt+左键：密语当前目标\n中键：通报到大脚世界频道"},
    {key="reload", text="重", func=function() ReloadUI() end, rightFunc=function()
        if not IsInInstance() then ResetInstances()
        else print(LNicon .. "|cff19CCF9[老农聊天条]:|r " .. L("副本中无法重置副本！")) end
    end, tooltip="左键双击：重载\n右键：重置副本"},
}

local function GetCfgByKey(key)

    for _, cfg in ipairs(ALL_BUTTONS) do
        if cfg.key == key then return cfg end
    end
end

local function GetButtonOrder()
    local db = GetDB()

    if not db.buttonOrder then
        db.buttonOrder = {}

        for i, cfg in ipairs(ALL_BUTTONS) do
            db.buttonOrder[i] = cfg.key
        end

        return db.buttonOrder
    end

    local known = {}
    for _, k in ipairs(db.buttonOrder) do known[k] = true end

    for _, cfg in ipairs(ALL_BUTTONS) do
        if not known[cfg.key] then
            db.buttonOrder[#db.buttonOrder + 1] = cfg.key
        end
    end

    for i = #db.buttonOrder, 1, -1 do
        if not GetCfgByKey(db.buttonOrder[i]) then
            table.remove(db.buttonOrder, i)
        end
    end

    return db.buttonOrder
end

local function SaveButtonOrder()
    local db = GetDB()
    local visibleOrder = {}

    for _, btn in ipairs(activeButtons) do
        if not btn.cfgKey or string.sub(btn.cfgKey, 1, 5) ~= "comm_" then
            visibleOrder[#visibleOrder + 1] = btn.cfgKey
        end
    end

    local newOrder = {}
    local vi = 1
    local oldOrder = db.buttonOrder or {}

    for _, key in ipairs(oldOrder) do
        if IsVisible(key) then
            if vi <= #visibleOrder then
                newOrder[#newOrder + 1] = visibleOrder[vi]
                vi = vi + 1
            end
        else
            newOrder[#newOrder + 1] = key
        end
    end

    for i = vi, #visibleOrder do
        newOrder[#newOrder + 1] = visibleOrder[i]
    end

    db.buttonOrder = newOrder
end

local function RelayoutButtons()
    local layout = GetLayout()

    for i, btn in ipairs(activeButtons) do
        btn:ClearAllPoints()

        if i == 1 then
            if layout == "vertical" then
                btn:SetPoint("TOP", ChannelBar, "TOP", 0, 0)
            else
                btn:SetPoint("LEFT", ChannelBar, "LEFT", 0, 0)
            end
        else
            local prev = activeButtons[i - 1]

            if layout == "vertical" then
                btn:SetPoint("TOP", prev, "BOTTOM", 0, -BUTTON_GAP)
            else
                btn:SetPoint("LEFT", prev, "RIGHT", BUTTON_GAP, 0)
            end
        end
    end
end

local buttonDragState = ChannelBar.buttonDragState or {
    active = false,
    dragging = false,
    btn = nil,
    startX = 0,
    startY = 0,
}
ChannelBar.buttonDragState = buttonDragState
local buttonDragFrame

local function StopButtonDrag(finish)
    local st = buttonDragState
    if not st.active then return end
    local wasDragging = st.dragging
    local btn = st.btn
    st.active = false
    st.dragging = false
    st.btn = nil
    if buttonDragFrame then buttonDragFrame:Hide() end

    if btn then
        btn._isDragging = false
        btn:SetAlpha(1)
        local skinKey = GetSkinStyle()
        local skin = SKIN_STYLES[skinKey] or SKIN_STYLES[DEFAULT_SKIN]

        if btn.SetBackdropBorderColor and skin.borderColor then
            btn:SetBackdropBorderColor(unpack(skin.borderColor))
        end

        if wasDragging then
            if finish then SaveButtonOrder() end
            btn._justDragged = true
            C_Timer.After(0, function() btn._justDragged = false end)
        end
    end
end

buttonDragFrame = ChannelBar.lnuiDragFrame

if not buttonDragFrame then
    buttonDragFrame = CreateFrame("Frame", nil, ChannelBar)
    ChannelBar.lnuiDragFrame = buttonDragFrame
    buttonDragFrame:SetSize(1, 1)
    buttonDragFrame:SetPoint("TOPLEFT", ChannelBar, "TOPLEFT", 0, 0)
    buttonDragFrame:Hide()
    buttonDragFrame:SetScript("OnUpdate", function()
    local st = buttonDragState
    if not st.active or not st.btn then return end

    if not IsMouseButtonDown("RightButton") then
        StopButtonDrag(true)

        return
    end

    if not IsControlKeyDown() then
        StopButtonDrag(false)

        return
    end

    local scale = UIParent:GetEffectiveScale()
    local x, y = GetCursorPosition()
    x, y = x / scale, y / scale

    if not st.dragging then
        local dx = (x - st.startX) * scale
        local dy = (y - st.startY) * scale

        if dx * dx + dy * dy > 64 then
            st.dragging = true
            st.btn._isDragging = true
            st.btn:SetAlpha(0.4)

            if st.btn.SetBackdropBorderColor then
                st.btn:SetBackdropBorderColor(1, 0.82, 0, 1)
            end
        end
    end

    if st.dragging then
        local target

        for _, b in ipairs(activeButtons) do
            if b ~= st.btn and b:IsShown() then
                local l, bo = b:GetLeft(), b:GetBottom()

                if l and bo then
                    local r = l + b:GetWidth()
                    local t = bo + b:GetHeight()

                    if x >= l and x <= r and y >= bo and y <= t then
                        target = b
                        break
                    end
                end
            end
        end

        if target then
            local ia, ib

            for i, b in ipairs(activeButtons) do
                if b == st.btn then ia = i end
                if b == target then ib = i end
            end

            if ia and ib and ia ~= ib then
                activeButtons[ia], activeButtons[ib] = activeButtons[ib], activeButtons[ia]
                RelayoutButtons()
            end
        end
    end
    end)
end

function ChannelBar:SetButtonVisible(key, show)
    local db = GetDB()
    db.visible[key] = show
    self:BuildActive()
end

function ChannelBar:GetAllButtonConfigs()
    local list = {}

    for _, cfg in ipairs(ALL_BUTTONS) do
        if FeatureAvailable(cfg.feature) then list[#list + 1] = cfg end
    end

    return list
end

function ChannelBar:GetButtonVisibility() return GetDB().visible end

function ChannelBar:ApplyColors()
    RefreshColorScheme()

    for _, btn in ipairs(activeButtons) do
        if btn and btn.cfgText then
            if btn.cfgKey == "world" then
                self:UpdateWorldButtonVisual(btn)
            else
                local color = GetColorForText(btn.cfgText)
                local fs = btn:GetFontString()
                if fs then fs:SetTextColor(unpack(color)) end
            end
        end
    end
end

function ChannelBar:UpdateColors()
    self:ApplyColors()
    local schemeName = L(ChannelBar.colorScheme == "COLORFUL" and "彩色" or "默认金色")
    Print(string.format(L("已切换到%s方案！"), tostring(schemeName)))
end

function ChannelBar:SetIconMode(enabled)
    local db = GetDB()
    db.iconMode = enabled
    self:ScheduleRebuild()
end

function ChannelBar:GetIconMode()
    local db = GetDB()

    return db.iconMode ~= false
end

function ChannelBar:Relayout()
    local layout = GetLayout()
    local count = #activeButtons
    RelayoutButtons()

    if layout == "vertical" then
        self:SetSize(BUTTON_SIZE, math.max(10, count * BUTTON_SIZE + (count - 1) * BUTTON_GAP))
    else
        self:SetSize(math.max(10, count * BUTTON_SIZE + (count - 1) * BUTTON_GAP), BUTTON_SIZE)
    end

    if _G.LNuiChat_UpdateInputPosition then _G.LNuiChat_UpdateInputPosition() end
end

function ChannelBar:SetLayout(layout)
    local db = GetDB()
    db.layout = layout
    self:Relayout()
    Print(string.format(L("已切换到%s排列！"), L(layout == "vertical" and "竖向" or "横向")))
end

function ChannelBar:GetLayout() return GetLayout() end

function ChannelBar:SetBarScale(scale)
    local db = GetDB()
    db.scale = scale
    self:SetScale(scale)
end

function ChannelBar:GetBarScale()
    local db = GetDB()

    return db.scale or 1
end

function ChannelBar:SetSkinStyle(style)
    local db = GetDB()
    db.skinStyle = style or DEFAULT_SKIN
    self:ScheduleRebuild()
    local styleName = L(style == "ELVUI" and "ELVUI扁平" or (style == "TRANSPARENT" and "透明风格" or (style == "DROPDOWN" and "现代亮黑" or "暴雪经典")))
    Print(string.format(L("已切换到%s皮肤风格！"), tostring(styleName)))
end

function ChannelBar:GetSkinStyle() return GetSkinStyle() end

function ChannelBar:ScheduleRebuild()
    if ChannelBar.rebuildDebounce then ChannelBar.rebuildDebounce:Cancel() end
    ChannelBar.rebuildDebounce = C_Timer.NewTimer(0.1, function()
        ChannelBar.rebuildDebounce = nil
        self:Rebuild()
    end)
end

function HandleCountdown(seconds, trigger)
    if not C_PartyInfo or not C_PartyInfo.DoCountdown then return end
    local cd = countdownState

    if cd.isCounting and cd.trigger == trigger then
        if cd.timerHandle then cd.timerHandle:Cancel() end
        C_PartyInfo.DoCountdown(0)
        cd.isCounting = false; cd.timerHandle = nil; cd.trigger = nil
        Print(L("倒计时已取消！"))
    else
        if cd.isCounting then
            if cd.timerHandle then cd.timerHandle:Cancel() end
            C_PartyInfo.DoCountdown(0)
        end

        cd.isCounting = true; cd.trigger = trigger
        C_PartyInfo.DoCountdown(seconds)
        cd.timerHandle = C_Timer.NewTimer(seconds, function()
            cd.isCounting = false; cd.timerHandle = nil; cd.trigger = nil
        end)
    end
end

local function SafeSetChatType(editBox, chatType, channelTarget)
    local success = pcall(function()

        if chatType == "CHANNEL" and channelTarget then
            editBox:SetAttribute("chatType", "CHANNEL")
            editBox:SetAttribute("channelTarget", channelTarget)
        else
            editBox:SetAttribute("chatType", chatType)
        end

        SafeChatEditUpdateHeader(editBox)
    end)

    return success
end

local function EnsureEditBoxFocus(editBox)
    if not editBox then return end
    pcall(function()
        if not editBox:IsVisible() then editBox:Show() end
        editBox:SetFocus()
        SafeChatEditActivateChat(editBox)
    end)
end

local function StripCmdPrefix(text)

    if text:sub(1, 1) == "/" then
        local firstSpace = text:find(" ", 1)
        if firstSpace then return text:sub(firstSpace + 1) end

        return ""
    end

    return text
end

local cachedEditBox = nil

local function GetCachedEditBox()
    local eb = ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow()
    if not eb and DEFAULT_CHAT_FRAME then eb = DEFAULT_CHAT_FRAME.editBox end
    cachedEditBox = eb

    return eb
end

local function OpenChatPreserveText(cmd, chatType, channelTarget, isCommunity, headerName)
    local inCombat = UnitAffectingCombat("player")
    local editBox = GetCachedEditBox()
    local savedText = ""
    if editBox and editBox:IsVisible() then savedText = editBox:GetText() or "" end

    if isCommunity and editBox then
        local messageBody = StripCmdPrefix(savedText)
        local okAttr = pcall(function()
            editBox:SetAttribute("chatType", "CHANNEL")
            editBox:SetAttribute("channelTarget", channelTarget)

            if editBox.header then
                if headerName and headerName ~= "" then
                    editBox.header:SetText("[" .. tostring(channelTarget) .. ". " .. headerName .. "] ")
                else
                    editBox.header:SetText("")
                end

                local info = ChatTypeInfo and ChatTypeInfo["CHANNEL"]
                if info then editBox.header:SetTextColor(info.r, info.g, info.b) end
            end
        end)

        if okAttr then
            if messageBody ~= "" then
                pcall(function()
                    editBox:SetText(messageBody)
                    editBox:SetCursorPosition(#messageBody)
                end)
            else
                pcall(function() editBox:SetText("") end)
            end

            EnsureEditBoxFocus(editBox)

            return
        end
    end

    if inCombat and editBox and editBox:IsVisible() then
        local messageBody = StripCmdPrefix(savedText)
        local success = SafeSetChatType(editBox, chatType or "SAY", channelTarget)

        if success then
            if messageBody ~= "" then
                pcall(function()
                    editBox:SetText(messageBody)
                    editBox:SetCursorPosition(#messageBody)
                end)
            else
                pcall(function() editBox:SetText("") end)
            end

            EnsureEditBoxFocus(editBox)

            return
        end
    end

    C_Timer.After(0, function()
        ChatFrame_OpenChat(cmd)

        if savedText ~= "" then
            C_Timer.After(0, function()
                local newEditBox = GetCachedEditBox()

                if newEditBox then
                    local newPrefix = newEditBox:GetText() or ""
                    local messageBody = StripCmdPrefix(savedText)

                    if messageBody ~= "" then
                        newEditBox:SetText(newPrefix .. messageBody)
                        newEditBox:SetCursorPosition(#(newPrefix .. messageBody))
                    end

                    EnsureEditBoxFocus(newEditBox)
                end
            end)
        else
            C_Timer.After(0, function()
                local newEditBox = GetCachedEditBox()
                if newEditBox then EnsureEditBoxFocus(newEditBox) end
            end)
        end
    end)
end

local function BtnOnEnter_Dropdown(self)
    local cfg = self.cfg

    if cfg and cfg.tooltip then
        GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT", 0, 5)
        GameTooltip:SetText(L(cfg.tooltip), 1,1,1,1,true)
        GameTooltip:Show()
    end

    wowStyle2Refresh(self)
end

local function BtnOnLeave_Dropdown(self)
    GameTooltip:Hide()
    self._wow2Down = false
    wowStyle2Refresh(self)
end

local function BtnOnEnter_Flat(self, cfg, skin, isTransparent)

    if self.SetBackdropBorderColor then
        if isTransparent then self:SetBackdropBorderColor(1, 1, 1, 0.5)
        else self:SetBackdropBorderColor(0.8, 0.6, 0.1, 1) end
    end

    if cfg.tooltip then
        GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT", 0, 5)
        GameTooltip:SetText(L(cfg.tooltip), 1,1,1,1,true)
        GameTooltip:Show()
    end
end

local function BtnOnLeave_Flat(self, skin, isTransparent)

    if self.SetBackdropBorderColor then
        self:SetBackdropBorderColor(unpack(skin.borderColor))

        if ChannelBar.worldBlockEnabled and self.cfgKey == "world" then
            if isTransparent then self:SetBackdropColor(0.3, 0.05, 0.05, 0.4)
            else self:SetBackdropColor(0.2, 0.05, 0.05, 0.9) end
        end
    end

    GameTooltip:Hide()
end

local function BtnOnEnter_Blizzard(self, cfg)

    if cfg.tooltip then
        GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT", 0, 5)
        GameTooltip:SetText(L(cfg.tooltip), 1,1,1,1,true)
        GameTooltip:Show()
    end
end

local function BtnOnLeave_Blizzard() GameTooltip:Hide() end

local function WorldBtnOnEnter(self, skin, isElvUI, isTransparent, isDropdown)
    GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT", 0, 5)
    local status = ChannelBar.worldBlockEnabled and ("|cffff0000" .. L("【已屏蔽】") .. "|r") or ("|cff00ff00" .. L("【未屏蔽】") .. "|r")
    GameTooltip:SetText(L("左键单击：世界频道发言\nShift+左键：切换屏蔽/接收\n右键单击：加入/离开频道"), 1,1,1,1,true)
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L("当前状态：") .. status)
    GameTooltip:AddLine(L("注意：屏蔽时消息不会保留"))

    if isElvUI or isTransparent then
        if self.SetBackdropBorderColor then self:SetBackdropBorderColor(0.8, 0.6, 0.1, 1) end
    end

    if isDropdown then wowStyle2Refresh(self) end
    GameTooltip:Show()
end

local function WorldBtnOnLeave(self, skin, isElvUI, isTransparent, isDropdown)
    GameTooltip:Hide()

    if self.SetBackdropBorderColor then
        self:SetBackdropBorderColor(unpack(skin.borderColor))

        if ChannelBar.worldBlockEnabled then
            if isTransparent then self:SetBackdropColor(0.3, 0.05, 0.05, 0.4)
            elseif isElvUI then self:SetBackdropColor(0.2, 0.05, 0.05, 0.9) end
        end
    end

    if isDropdown then
        self._wow2Down = false
        wowStyle2Refresh(self)
    end
end

local function IsInMythicPlus()

    if C_ChallengeMode and C_ChallengeMode.IsChallengeModeActive and C_ChallengeMode.IsChallengeModeActive() then
        return true
    end

    return false
end

local function HandleWorldButtonClick(btn, button, cfg)

    if button == "LeftButton" then
        if IsClickModifierDown(IsShiftKeyDown) then
            ToggleWorldBlock(btn)
        else
            local id = FindChannelByKeyword(GetChannelCandidates("world"))

            if id and id > 0 then
                if _G.LNuiChat_RecordChatType then _G.LNuiChat_RecordChatType("CHANNEL", id, nil) end
                OpenChatPreserveText("/"..id.." ", "CHANNEL", id)
            else Print(L("未加入大脚世界频道，右键点击加入！")) end
        end
    elseif button == "RightButton" then
        if IsInMythicPlus() then
            Print(L("史诗钥匙地下城中无法加入/离开频道！"))

            return
        end

        local id, name = FindChannelByKeyword(GetChannelCandidates("world"))
        local editBox = ChatEdit_ChooseBoxForSend()

        if not editBox then
            Print(L("无法获取聊天输入框！"))

            return
        end

        if not name then
            editBox:SetText("/join " .. tostring(GetJoinChannelName("world")))
            securecall(ChatEdit_SendText, editBox, 1)
            Print(L("已加入大脚世界频道！"))
        else
            if id and id > 0 then
                editBox:SetText("/leave " .. id)
            else
                editBox:SetText("/leave " .. tostring(GetJoinChannelName("world")))
            end

            securecall(ChatEdit_SendText, editBox, 1)
            Print(L("已离开大脚世界频道！"))
        end
    end
end

local function HandleNewbieButtonClick(button, cfg)

    if button == "RightButton" and IsInMythicPlus() then
        Print(L("史诗钥匙地下城中无法加入/离开频道！"))

        return
    end

    local id, name = FindChannelByKeyword(GetChannelCandidates("newbie"))

    if button == "RightButton" then
        local editBox = ChatEdit_ChooseBoxForSend()

        if not editBox then
            Print(L("无法获取聊天输入框！"))

            return
        end

        if not id then
            editBox:SetText("/join " .. tostring(GetJoinChannelName("newbie")))
            securecall(ChatEdit_SendText, editBox, 1)
            Print(L("已加入新手聊天频道！"))
        else
            if id and id > 0 then
                editBox:SetText("/leave " .. id)
            else
                editBox:SetText("/leave " .. tostring(GetJoinChannelName("newbie")))
            end

            securecall(ChatEdit_SendText, editBox, 1)
            Print(L("已离开新手聊天频道！"))
        end
    else
        if id and id > 0 then
            if _G.LNuiChat_RecordChatType then _G.LNuiChat_RecordChatType("CHANNEL", id, nil) end
            OpenChatPreserveText("/"..id.." ", "CHANNEL", id)
        else Print(L("未加入新手聊天频道，右键点击加入！")) end
    end
end

local function HandleTradeButtonClick(button)

    if button == "RightButton" and IsInMythicPlus() then
        Print(L("史诗钥匙地下城中无法加入/离开频道！"))

        return
    end

    local id, name = FindChannelByKeyword(GetChannelCandidates("trade"))

    if button == "RightButton" then
        local editBox = ChatEdit_ChooseBoxForSend()

        if not editBox then
            Print(L("无法获取聊天输入框！"))

            return
        end

        if not id then
            editBox:SetText("/join " .. tostring(GetJoinChannelName("trade")))
            securecall(ChatEdit_SendText, editBox, 1)
            Print(L("已加入交易频道！"))
        else
            if id and id > 0 then
                editBox:SetText("/leave " .. id)
            else
                editBox:SetText("/leave " .. tostring(GetJoinChannelName("trade")))
            end

            securecall(ChatEdit_SendText, editBox, 1)
            Print(L("已离开交易频道！"))
        end
    else
        if id and id > 0 then
            if _G.LNuiChat_RecordChatType then _G.LNuiChat_RecordChatType("CHANNEL", id, nil) end
            OpenChatPreserveText("/"..id.." ", "CHANNEL", id)
        else Print(L("未加入交易频道，右键点击加入！")) end
    end
end

local function HandleLFGButtonClick(button)

    if button == "RightButton" and IsInMythicPlus() then
        Print(L("史诗钥匙地下城中无法加入/离开频道！"))

        return
    end

    local id, name = FindChannelByKeyword(GetChannelCandidates("lfg"))

    if button == "RightButton" then
        local editBox = ChatEdit_ChooseBoxForSend()

        if not editBox then
            Print(L("无法获取聊天输入框！"))

            return
        end

        if not id then
            editBox:SetText("/join " .. tostring(GetJoinChannelName("lfg")))
            securecall(ChatEdit_SendText, editBox, 1)
            Print(L("已加入寻求组队频道！"))
        else
            if id and id > 0 then
                editBox:SetText("/leave " .. id)
            else
                editBox:SetText("/leave " .. tostring(GetJoinChannelName("lfg")))
            end

            securecall(ChatEdit_SendText, editBox, 1)
            Print(L("已离开寻求组队频道！"))
        end
    else
        if id and id > 0 then
            if _G.LNuiChat_RecordChatType then _G.LNuiChat_RecordChatType("CHANNEL", id, nil) end
            OpenChatPreserveText("/"..id.." ", "CHANNEL", id)
        else Print(L("未加入寻求组队频道，右键点击加入！")) end
    end
end

local function HandleGeneralButtonClick(button)
    local id, name = FindChannelByKeyword(GetChannelCandidates("general"))

    if id and id > 0 then
        if _G.LNuiChat_RecordChatType then _G.LNuiChat_RecordChatType("CHANNEL", id, nil) end
        OpenChatPreserveText("/"..id.." ", "CHANNEL", id)
    else
        Print(L("未加入综合频道！"))
    end
end

local function HandleCountdownButtonClick(button)
    local seconds = button == "RightButton" and 10 or 5
    local trigger = button == "RightButton" and "Right" or "Left"
    local ok = pcall(function()
        if C_PartyInfo and C_PartyInfo.DoCountdown then HandleCountdown(seconds, trigger) end
    end)

    if not ok then print(LNicon .. "|cff19CCF9[老农聊天条]:|r " .. L("倒计时失败")) end
end

local function HandleReadyButtonClick(btn, button)

    if button == "RightButton" then
        local now = GetTime()

        if now - btn.lastRightClickTime <= 0.3 then
            btn.lastRightClickTime = 0
            if btn.rightClickTimer then btn.rightClickTimer:Cancel(); btn.rightClickTimer = nil end
            local ok = pcall(function()

                if IsInGroup() then
                    if C_PartyInfo and C_PartyInfo.LeaveParty then C_PartyInfo.LeaveParty()
                    elseif LeaveParty then LeaveParty() end
                else print(LNicon .. "|cff19CCF9[老农聊天条]:|r " .. L("不在队伍中！")) end
            end)

            if not ok then print(LNicon .. "|cff19CCF9[老农聊天条]:|r " .. L("离开队伍失败")) end
        else
            btn.lastRightClickTime = now
            if btn.rightClickTimer then btn.rightClickTimer:Cancel() end
            btn.rightClickTimer = C_Timer.NewTimer(0.3, function()
                btn.lastRightClickTime = 0; btn.rightClickTimer = nil
            end)
        end
    elseif button == "LeftButton" then
        local ok = pcall(function()
            if C_PartyInfo and C_PartyInfo.DoReadyCheck then C_PartyInfo.DoReadyCheck()
            elseif DoReadyCheck then DoReadyCheck() end
        end)

        if not ok then print(LNicon .. "|cff19CCF9[老农聊天条]:|r " .. L("就位确认失败")) end
    end
end

local function HandleStatsButtonClick(button)
    local report = _G.LNuiChat_StatsReport
    if not report then return end

    if button == "RightButton" then
        if IsClickModifierDown(IsShiftKeyDown) then report.Report("GUILD")
        else report.Report("PARTY") end
    elseif button == "MiddleButton" then
        report.Report("CHANNEL")
    elseif button == "LeftButton" then
        if IsClickModifierDown(IsShiftKeyDown) then report.Report("RAID")
        elseif IsClickModifierDown(IsAltKeyDown) then report.Report("WHISPER")
        else report.InsertToCurrentChat() end
    end
end

local communityInfoList = {}
local communityNameById = {}

local function IsReadableString(v)
    if type(v) ~= "string" then return false end

    return (pcall(string.sub, v, 1, 1))
end

local function ReadableString(v)
    if IsReadableString(v) then return v end

    return nil
end

local function SafeStringFind(haystack, needle)
    if not IsReadableString(haystack) or type(needle) ~= "string" then return nil end
    local ok, found = pcall(string.find, haystack, needle, 1, true)
    if not ok then return nil end

    return found
end

local function GetFirstChar(text)
    local ok, ch = pcall(function()
        if type(text) ~= "string" or text == "" then return nil end
        local byte1 = string.byte(text, 1)
        if not byte1 then return nil end
        local n = 1
        if byte1 >= 0xF0 then n = 4
        elseif byte1 >= 0xE0 then n = 3
        elseif byte1 >= 0xC0 then n = 2 end
        n = math.min(n, string.len(text))

        return string.sub(text, 1, n)
    end)

    if ok and ch and ch ~= "" then return ch end

    return "社"
end

function ChannelBar:IsCommunityChannelNumber(num)
    local okNum, n = pcall(tonumber, num)
    if not okNum or not n then return false end
    num = n
    local okGet, _, name, _, isCommunities = pcall(GetChannelName, num)
    if not okGet then return false end
    local okFlag, isComm = pcall(function() return isCommunities or false end)
    if okFlag and isComm then return true end
    local okPrefix, hasPrefix = pcall(function()
        return type(name) == "string" and string.sub(name, 1, 10) == "Community:"
    end)

    return okPrefix and hasPrefix == true
end

local function ParseCommunityChannelName(name)
    local ok, clubId, streamId = pcall(function()
        if type(name) ~= "string" or string.sub(name, 1, 10) ~= "Community:" then return nil, nil end
        local rest = string.sub(name, 11)
        local sep = string.find(rest, ":", 1, true)
        if not sep then return nil, nil end

        return tonumber(string.sub(rest, 1, sep - 1)), tonumber(string.sub(rest, sep + 1))
    end)

    if not ok then return nil, nil end

    return clubId, streamId
end

local function IsCommunityStreamAttached(clubId, streamId)
    if clubId == nil or streamId == nil then return false end
    local okPattern, pattern = pcall(function()
        return "Community:" .. tostring(clubId) .. ":" .. tostring(streamId)
    end)

    if not okPattern or type(pattern) ~= "string" then return false end
    local okId, id = pcall(GetChannelName, pattern)

    if okId and id ~= nil then
        local okJoined, joined = pcall(function() return id > 0 end)
        if okJoined and joined then return true end
    end

    local function nameMatches(name)
        return SafeStringFind(name, pattern) ~= nil
    end

    for i = 1, 50 do
        local okGet, _, name = pcall(GetChannelName, i)
        if okGet and name and nameMatches(name) then return true end
    end

    if ChatFrame1 and ChatFrame1.channelList then
        for _, v in ipairs(ChatFrame1.channelList) do
            local ok, found = pcall(function()
                return type(v) == "string" and string.find(tostring(v), pattern, 1, true) ~= nil
            end)

            if ok and found then return true end
        end
    end

    return false
end

local MAX_JOINED_CHANNELS = 20

local function GetJoinedChannelCount()
    local count = 0
    local scanMax = 50

    if GetNumDisplayChannels then
        local n = GetNumDisplayChannels()
        if n and n > scanMax then scanMax = n end
    end

    for i = 1, scanMax do
        local _, name = GetChannelName(i)

        if name and type(name) == "string" then
            local okCmp, isEmpty = pcall(function() return name == "" end)

            if not okCmp or not isEmpty then
                count = count + 1
            end
        end
    end

    return count
end

local function GetPrimaryStream(streams)
    if type(streams) ~= "table" or #streams == 0 then return nil end

    for _, s in ipairs(streams) do
        if type(s) == "table" and (s.isMainStream == true or s.isMain == true) then
            return s
        end
    end

    return streams[1]
end

local function GetStreamId(s)
    if type(s) == "number" then return s end
    if type(s) == "table" then return s.streamID or s.id or s.streamId end

    return nil
end

local function AttachJoinedCommunityStreams()
    if not C_Club or type(C_Club.GetSubscribedClubs) ~= "function" then return end
    local ok, clubs = pcall(C_Club.GetSubscribedClubs)
    if not ok or type(clubs) ~= "table" then return end
    local guildClubId = nil

    if type(C_Club.GetGuildClubId) == "function" then
        local okG, gid = pcall(C_Club.GetGuildClubId)
        if okG then guildClubId = gid end
    end

    wipe(communityNameById)
    local stopAttach = false

    for _, g in ipairs(clubs) do
        if stopAttach then break end
        pcall(function()
            local clubId = g and (g.clubId or g.id)
            if not clubId then return end
            local sameAsGuild = false

            if guildClubId ~= nil then
                local okCmp, isSame = pcall(function() return clubId == guildClubId end)
                sameAsGuild = okCmp and isSame
            end

            if sameAsGuild then return end
            local clubName = ReadableString(g.name) or ReadableString(g.shortName) or ""
            communityNameById[clubId] = clubName
            local okS, streams = pcall(C_Club.GetStreams, clubId)
            if not okS or type(streams) ~= "table" then return end
            local mainStream = GetPrimaryStream(streams)
            local mainStreamId = GetStreamId(mainStream)

            if mainStreamId and type(C_Club.LeaveClubStreamChatChannel) == "function" then
                for _, s in ipairs(streams) do
                    local streamId = GetStreamId(s)
                    local okCmp, isNotMain = pcall(function() return streamId ~= mainStreamId end)
                    if streamId and okCmp and isNotMain
                       and IsCommunityStreamAttached(clubId, streamId) then
                        pcall(C_Club.LeaveClubStreamChatChannel, clubId, streamId)
                    end
                end
            end

            if mainStreamId and not IsCommunityStreamAttached(clubId, mainStreamId) then
                local joinedCount = GetJoinedChannelCount()

                if joinedCount >= MAX_JOINED_CHANNELS then
                    stopAttach = true

                    return
                end

                pcall(C_Club.AddClubStreamChatChannel, clubId, mainStreamId)
            end
        end)
    end
end

local function RefreshCommunityInfoList()
    -- 无限服上社区（C_Club）体系不存在：整体降级为无社区按钮（集中门控见 LNuiCompat.lua）
    if not FeatureAvailable("CommunityButtons") then
        if #communityInfoList > 0 then
            wipe(communityInfoList)

            return true
        end

        return false
    end

    local newList = {}
    local globalDB = _G.LNuiChatDB and _G.LNuiChatDB.global or {}
    local communityEnabled = globalDB.communityButtonsEnabled
    if communityEnabled == nil then communityEnabled = false end

    if not communityEnabled then
        if #communityInfoList > 0 then
            wipe(communityInfoList)

            return true
        end

        return false
    end

    AttachJoinedCommunityStreams()
    local scanMax = 50

    if GetNumDisplayChannels then
        local n = GetNumDisplayChannels()
        if n and n > scanMax then scanMax = n end
    end

    for i = 1, scanMax do
        local okChannel, info = pcall(function()
            local okGet, id, name, _, isCommunities = pcall(GetChannelName, i)
            if not okGet or not id or id <= 0 then return nil end
            local readableName = ReadableString(name)
            local isComm = false
            local okFlag = pcall(function() isComm = isCommunities or false end)
            if not okFlag then isComm = false end

            if not isComm and readableName then
                isComm = string.sub(readableName, 1, 10) == "Community:"
            end

            if not isComm then return nil end
            local clubId = readableName and ParseCommunityChannelName(readableName) or nil
            local clubName = clubId and communityNameById[clubId] or nil
            if clubName == "" then clubName = nil end
            local label = GetFirstChar(clubName or readableName)
            local tooltip
            local okTip, tip = pcall(function()
                return "社区频道：" .. (clubName or readableName) .. "\n左键：社区频道发言"
            end)

            if okTip and type(tip) == "string" then tooltip = tip end

            return {
                key = "comm_" .. id,
                text = label,
                isCommunity = true,
                channelTarget = id,
                clubName = clubName,
                tooltip = tooltip or "社区频道\n左键：社区频道发言",
            }
        end)

        if okChannel and info then
            tinsert(newList, info)
        end
    end

    local changed = #newList ~= #communityInfoList

    if not changed then
        for k, info in ipairs(newList) do
            local old = communityInfoList[k]

            if not old or old.key ~= info.key or old.text ~= info.text or old.channelTarget ~= info.channelTarget then
                changed = true
                break
            end
        end
    end

    if changed then
        wipe(communityInfoList)

        for _, info in ipairs(newList) do
            tinsert(communityInfoList, info)
        end

        return true
    end

    return false
end

local function HandleCommunityButtonClick(btn, button, cfg)
    if button ~= "LeftButton" then return end
    local num = cfg.channelTarget
    if not num or num <= 0 then return end
    if _G.LNuiChat_RecordChatType then _G.LNuiChat_RecordChatType("CHANNEL", num, nil) end
    OpenChatPreserveText("/" .. num .. " ", "CHANNEL", num, true, cfg.clubName)
end

function ChannelBar:RefreshCommunityButtons()

    if RefreshCommunityInfoList() then
        self:ScheduleRebuild()
    end
end

-- 按钮动作统一分发：鼠标点击与快捷键绑定共用同一套逻辑（--lnui）
local function DispatchButtonClick(btn, cfg, button)
    if not cfg then return end

    if cfg.key == "reload" and button == "LeftButton" then
        local now = GetTime()

        if now - (btn.lastClickTime or 0) <= 0.3 then
            btn.lastClickTime = 0
            ReloadUI()
        else
            btn.lastClickTime = now
        end

        return
    end

    if cfg.isWorld then HandleWorldButtonClick(btn, button, cfg); return end
    if cfg.isNewbie then HandleNewbieButtonClick(button, cfg); return end
    if cfg.isGeneral then HandleGeneralButtonClick(button); return end
    if cfg.isTrade then HandleTradeButtonClick(button); return end
    if cfg.isLFG then HandleLFGButtonClick(button); return end
    if cfg.key == "countdown" then HandleCountdownButtonClick(button); return end
    if cfg.key == "ready" then HandleReadyButtonClick(btn, button); return end
    if cfg.key == "stats" then HandleStatsButtonClick(button); return end
    if cfg.isCommunity then HandleCommunityButtonClick(btn, button, cfg); return end
    if button == "RightButton" and cfg.rightFunc then cfg.rightFunc()
    elseif cfg.func then cfg.func()
    elseif cfg.cmd and cfg.chatType then
        if _G.LNuiChat_RecordChatType then _G.LNuiChat_RecordChatType(cfg.chatType, nil, nil) end
        OpenChatPreserveText(cfg.cmd, cfg.chatType)
    elseif cfg.cmd then OpenChatPreserveText(cfg.cmd, "SAY") end
end

-- 快捷键没有对应按钮时（按钮尚未创建）用这个占位表承接双击计时等状态（--lnui）
local hotkeyBindState = {lastClickTime = 0, lastRightClickTime = 0, rightClickTimer = nil}
-- 社区频道按钮按当前聊天条顺序取第 N 个（--lnui）
local function GetCommunityButtonBySlot(slot)
    local index = 0

    for _, btn in ipairs(activeButtons) do
        if btn and btn.cfgKey and string.sub(btn.cfgKey, 1, 5) == "comm_" then
            index = index + 1
            if index == slot then return btn end
        end
    end

    return nil
end

-- 频道按钮快捷键入口：ESC -> 选项 -> 按键设置 -> 老农聊天条 分类下绑定（--lnui）
_G.LNuiChat_Binding_PressButton = function(key, button)
    if type(key) ~= "string" or key == "" then return end
    button = button or "LeftButton"
    local cfg, btn
    local slot = tonumber(key:match("^comm(%d+)$"))

    if slot then
        btn = GetCommunityButtonBySlot(slot)
        cfg = btn and btn.cfg

        if not cfg then
            Print(string.format(L("未找到第 %d 个社区频道按钮！"), slot))

            return
        end
    else
        cfg = GetCfgByKey(key)
        if not cfg or not FeatureAvailable(cfg.feature) then return end
        btn = buttonRegistry[key] or hotkeyBindState
    end

    suppressClickModifiers = true
    pcall(DispatchButtonClick, btn, cfg, button)
    suppressClickModifiers = false
end

local function GetRenderIconMode(cfg)
    if cfg.isCommunity then return false end
    if GetDB().iconMode == false then return false end

    return ICONS[cfg.text] ~= nil
end

local function CreateButton(cfg, prevBtn)
    local skinKey = GetSkinStyle()
    local skin = SKIN_STYLES[skinKey] or SKIN_STYLES[DEFAULT_SKIN]
    local isTransparent = skin.transparent or false
    local isDropdown = skin.dropdown or false
    local isElvUI = skinKey == "ELVUI"
    local btn

    if skin.template then
        btn = CreateFrame("Button", "LNBtn_"..cfg.key, ChannelBar, skin.template)
    else
        btn = CreateFrame("Button", "LNBtn_"..cfg.key, ChannelBar, "BackdropTemplate")

        if btn.SetBackdrop and skin.backdrop then
            btn:SetBackdrop(skin.backdrop)
            btn:SetBackdropColor(unpack(skin.bgColor))
            btn:SetBackdropBorderColor(unpack(skin.borderColor))
        end
    end

    btn:SetSize(BUTTON_SIZE, BUTTON_SIZE)
    btn.cfgKey = cfg.key
    btn.cfgText = cfg.text
    btn.cfg = cfg
    local iconData = (not cfg.isCommunity) and ICONS[cfg.text] or nil
    local db = GetDB()
    local useIconMode = db.iconMode ~= false

    if iconData and useIconMode then
        btn:SetText("")
        local icon = btn:CreateTexture(nil, "OVERLAY")
        icon:SetTexture(iconData.path)
        local size = BUTTON_SIZE - iconData.offset
        icon:SetSize(size, size)
        icon:SetPoint("CENTER", btn, "CENTER", 0, 0)
        btn.iconTexture = icon
        btn.isIconMode = true
    else
        btn:SetText(L(cfg.text))
        btn:SetNormalFontObject(skin.font)
        btn:SetHighlightFontObject(skin.font)
        local color = GetColorForText(cfg.text)
        local fs = btn:GetFontString()
        if fs then fs:SetTextColor(unpack(color)) end
        btn.isIconMode = false
    end

    local layout = GetLayout()

    if prevBtn then
        if layout == "vertical" then btn:SetPoint("TOP", prevBtn, "BOTTOM", 0, -BUTTON_GAP)
        else btn:SetPoint("LEFT", prevBtn, "RIGHT", BUTTON_GAP, 0) end
    else
        if layout == "vertical" then btn:SetPoint("TOP", ChannelBar, "TOP", 0, 0)
        else btn:SetPoint("LEFT", ChannelBar, "LEFT", 0, 0) end
    end

    if isDropdown then
        if not btn.wow2bg then
            btn.wow2bg = btn:CreateTexture(nil, "BACKGROUND")
            btn.wow2bg:SetPoint("TOPLEFT", btn, "TOPLEFT", -6, 6)
            btn.wow2bg:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 6, -6)
            btn.wow2arrow = btn:CreateTexture(nil, "OVERLAY")
            btn.wow2arrow:SetAtlas("common-dropdown-c-button-hover-arrow", true)
            btn.wow2arrow:SetPoint("BOTTOM", btn, "BOTTOM", 0, -8)
            btn.wow2arrow:SetSize(12, 8)
            btn.wow2arrow:SetTexCoord(1, 0, 1, 0)
            btn.wow2arrow:Hide()
        end

        btn._wow2Muted = false
        btn._wow2Down = false
        local fs2 = btn:GetFontString()
        if fs2 then fs2:ClearAllPoints(); fs2:SetPoint("CENTER", btn, "CENTER", 0, 0) end
        wowStyle2Refresh(btn)
        btn:SetScript("OnHide", function(self)
            self._wow2Down = false
            if self.wow2arrow then self.wow2arrow:Hide() end
            wowStyle2Refresh(self)
        end)
    end

    if isDropdown then
        if not cfg.isWorld then
            btn:SetScript("OnEnter", BtnOnEnter_Dropdown)
            btn:SetScript("OnLeave", BtnOnLeave_Dropdown)
            btn:HookScript("OnMouseDown", function(self, button)
                if button == "LeftButton" then self._wow2Down = true; wowStyle2Refresh(self) end
            end)

            btn:HookScript("OnMouseUp", function(self, button)
                if button == "LeftButton" then self._wow2Down = false; wowStyle2Refresh(self) end
            end)
        end
    elseif skin.flat and not skin.useHighlightTexture then
        btn:SetHighlightTexture("Interface\\Buttons\\WHITE8x8")
        local hl = btn:GetHighlightTexture()
        if hl then hl:SetVertexColor(unpack(skin.hoverColor)) end

        if not cfg.isWorld then
            btn:SetScript("OnEnter", function(self) BtnOnEnter_Flat(self, cfg, skin, isTransparent) end)
            btn:SetScript("OnLeave", function(self) BtnOnLeave_Flat(self, skin, isTransparent) end)
        end
    else
        if skin.useHighlightTexture then
            btn:SetHighlightTexture("Interface\\Buttons\\WHITE8x8", "ADD")
            local hl = btn:GetHighlightTexture()

            if hl then
                hl:ClearAllPoints()
                hl:SetSize(BUTTON_SIZE - 6, BUTTON_SIZE - 6)
                hl:SetPoint("CENTER", btn, "CENTER", 0, 0)
                hl:SetBlendMode("ADD")
                hl:SetVertexColor(0.2, 0.5, 1, 0.7)
            end
        end

        if cfg.tooltip then
            btn:SetScript("OnEnter", function(self) BtnOnEnter_Blizzard(self, cfg) end)
            btn:SetScript("OnLeave", BtnOnLeave_Blizzard)
        end
    end

    if cfg.isWorld then
        btn:SetScript("OnEnter", function(self) WorldBtnOnEnter(self, skin, isElvUI, isTransparent, isDropdown) end)
        btn:SetScript("OnLeave", function(self) WorldBtnOnLeave(self, skin, isElvUI, isTransparent, isDropdown) end)
    end

    if cfg.key == "stats" then btn:RegisterForClicks("LeftButtonUp", "RightButtonUp", "MiddleButtonUp")
    else btn:RegisterForClicks("LeftButtonUp", "RightButtonUp") end
    if cfg.key == "reload" then btn.lastClickTime = 0 end
    if cfg.key == "ready" then btn.lastRightClickTime = 0; btn.rightClickTimer = nil end
    btn:SetScript("OnClick", function(self, button)
        if self._justDragged then return end
        if IsControlKeyDown() then return end
        DispatchButtonClick(self, cfg, button)
    end)

    btn:SetScript("OnMouseDown", function(self, btn2)

        if btn2 == "LeftButton" and IsControlKeyDown() then
            ChannelBar:StartMoving()
            ChannelBar.isDrag = true

            return
        end

        if btn2 == "RightButton" and IsControlKeyDown() then
            local scale = UIParent:GetEffectiveScale()
            local cx, cy = GetCursorPosition()
            buttonDragState.active   = true
            buttonDragState.dragging = false
            buttonDragState.btn      = self
            buttonDragState.startX   = cx / scale
            buttonDragState.startY   = cy / scale
            self._isDragging = false
            buttonDragFrame:Show()
        end
    end)

    btn:SetScript("OnMouseUp", function(self, btn2)

        if btn2 == "LeftButton" and ChannelBar.isDrag then
            ChannelBar:StopMovingOrSizing()
            ChannelBar.isDrag = false
            local db = GetDB()
            db.pos = {x=ChannelBar:GetLeft(), y=ChannelBar:GetBottom()}
            db.hasMoved = true
            Print(L("位置已保存！"))
            if _G.LNuiChat_UpdateInputPosition then _G.LNuiChat_UpdateInputPosition() end

            return
        end

        if btn2 == "RightButton" then
            StopButtonDrag(true)
        end
    end)

    btn._skinStyle = GetSkinStyle()
    btn._renderIcon = iconData and useIconMode and true or false
    buttonRegistry[cfg.key] = btn

    return btn
end

local DROPDOWN_HOVER_EDGE = {
    size = 78,
    top = 15.5,
    bottom = 62.5,
    topWidth = 40,
    bottomWidth = 38,
    left = 14.5,
    right = 63.5,
    leftCenterY = 39,
    rightCenterY = 38.5,
    leftHeight = 36,
    rightHeight = 37,
}
local PENDING_FX_GLOW_SCALE = 1.8

local function AttachTransmogPendingFX(button)

    if button.TransmogPendingFX then
        return button.TransmogPendingFX
    end

    local fx = CreateFrame("Frame", nil, button)
    fx:SetAllPoints(button)
    fx:SetFrameLevel(button:GetFrameLevel() + 1)
    fx:EnableMouse(false)
    fx:Hide()
    local parts = {}

    local function AddPart(key, atlas, rows, columns)
        local texture = fx:CreateTexture(nil, "OVERLAY", nil, 1)
        texture:SetAtlas(atlas, false)
        texture:SetDesaturated(true)
        texture:SetVertexColor(1, 0.82, 0.18, 1)
        texture:SetBlendMode("ADD")
        fx[key] = texture
        parts[#parts + 1] = {texture = texture, rows = rows, columns = columns}
    end

    AddPart("Top", "transmog-itemSlot-flipbook-loop-Top", 7, 10)
    AddPart("Bottom", "transmog-itemSlot-flipbook-loop-Bottom", 7, 10)
    AddPart("Left", "transmog-itemSlot-flipbook-loop-Left", 3, 30)
    AddPart("Right", "transmog-itemSlot-flipbook-loop-Right", 3, 30)

    local function Layout()
        local reference = button.wow2bg or button
        local width, height = reference:GetWidth(), reference:GetHeight()
        if width <= 0 or height <= 0 then return end
        local topWidth, bottomWidth, topY, bottomY
        local leftHeight, rightHeight, leftX, rightX, leftY, rightY

        if button.wow2bg then
            local edge = DROPDOWN_HOVER_EDGE
            topWidth = width * edge.topWidth / edge.size
            bottomWidth = width * edge.bottomWidth / edge.size
            topY = -height * edge.top / edge.size
            bottomY = -height * edge.bottom / edge.size
            leftHeight = height * edge.leftHeight / edge.size
            rightHeight = height * edge.rightHeight / edge.size
            leftX = width * edge.left / edge.size
            rightX = width * edge.right / edge.size
            leftY = -height * edge.leftCenterY / edge.size
            rightY = -height * edge.rightCenterY / edge.size
        else
            topWidth, bottomWidth = width - 1, width - 1
            topY, bottomY = -0.5, -height + 0.5
            leftHeight, rightHeight = height - 1, height - 1
            leftX, rightX = 0.5, width - 0.5
            leftY, rightY = -height / 2, -height / 2
        end

        local thickness = topWidth * 14 / 160 * PENDING_FX_GLOW_SCALE
        local ridgeOffset = thickness * (0.5 - 16 / 34)
        fx.Top:ClearAllPoints()
        fx.Top:SetSize(topWidth, thickness)
        fx.Top:SetPoint("CENTER", reference, "TOPLEFT", width / 2, topY - ridgeOffset)
        fx.Bottom:ClearAllPoints()
        fx.Bottom:SetSize(bottomWidth, thickness)
        fx.Bottom:SetPoint("CENTER", reference, "TOPLEFT", width / 2, bottomY - ridgeOffset)
        fx.Left:ClearAllPoints()
        fx.Left:SetSize(thickness, leftHeight)
        fx.Left:SetPoint("CENTER", reference, "TOPLEFT", leftX - thickness * (17.5 / 34 - 0.5), leftY)
        fx.Right:ClearAllPoints()
        fx.Right:SetSize(thickness, rightHeight)
        fx.Right:SetPoint("CENTER", reference, "TOPLEFT", rightX - thickness * (16.5 / 34 - 0.5), rightY)
    end

    fx:SetScript("OnSizeChanged", Layout)
    Layout()
    local anim = fx:CreateAnimationGroup()
    anim:SetLooping("REPEAT")
    anim:SetToFinalAlpha(true)
    fx.Anim = anim

    local function AddFlipBook(part)
        local animation = anim:CreateAnimation("FlipBook")
        animation:SetTarget(part.texture)
        animation:SetOrder(1)
        animation:SetDuration(2.33)
        animation:SetFlipBookRows(part.rows)
        animation:SetFlipBookColumns(part.columns)
        animation:SetFlipBookFrames(70)
        animation:SetFlipBookFrameWidth(0)
        animation:SetFlipBookFrameHeight(0)
    end

    for _, part in ipairs(parts) do AddFlipBook(part) end
    fx:SetScript("OnShow", function(self)
        Layout()
        self.Anim:Restart()
    end)

    fx:SetScript("OnHide", function(self)
        self.Anim:Stop()
    end)

    button.TransmogPendingFX = fx

    return fx
end

function ChannelBar:UpdateDefaultIndicator()
    local key = _G.LNuiChat_GetSmartDefault and _G.LNuiChat_GetSmartDefault() or nil
    local isDropdown = GetSkinStyle() == "DROPDOWN"

    for _, btn in ipairs(activeButtons) do
        if btn.TransmogPendingFX then
            btn.TransmogPendingFX:Hide()
        end

        if btn._wow2Default then
            btn._wow2Default = false
            if isDropdown then wowStyle2Refresh(btn) end
        end
    end
    do
        local db = _G.LNuiChatDB
        local globalDB = db and db.global or {}
        local glowEnabled = globalDB.glowIndicatorEnabled
        if glowEnabled == nil then glowEnabled = true end
        if not glowEnabled then return end
    end

    if not key then return end

    for _, btn in ipairs(activeButtons) do
        if btn.cfgKey == key then
            local selectedFX = AttachTransmogPendingFX(btn)
            selectedFX:Show()

            if isDropdown then
                btn._wow2Default = true
                wowStyle2Refresh(btn)
            end

            break
        end
    end
end

function ChannelBar:EnsureButton(cfg)
    local btn = buttonRegistry[cfg.key]

    if btn then
        local sameCfg = (btn.cfg == cfg)

        if not sameCfg and btn.cfg then
            sameCfg = btn.cfg.text == cfg.text and btn.cfg.channelTarget == cfg.channelTarget
        end

        if sameCfg and btn._skinStyle == GetSkinStyle() and btn._renderIcon == GetRenderIconMode(cfg) then
            btn.cfg = cfg
            btn.cfgText = cfg.text

            return btn
        end

        btn:Hide()
        btn:SetParent(nil)
        buttonRegistry[cfg.key] = nil
    end

    btn = CreateButton(cfg, nil)
    btn:Hide()
    buttonRegistry[cfg.key] = btn

    return btn
end

function ChannelBar:CleanupButtons()
    local valid = {}
    for _, key in ipairs(communityKeys) do valid[key] = true end
    local staleKeys

    for key in pairs(buttonRegistry) do
        if string.sub(key, 1, 5) == "comm_" and not valid[key] then
            staleKeys = staleKeys or {}
            staleKeys[#staleKeys + 1] = key
        end
    end

    if not staleKeys then return end

    for _, key in ipairs(staleKeys) do
        local btn = buttonRegistry[key]
        buttonRegistry[key] = nil

        if btn then
            btn:Hide()
            btn:SetParent(nil)
        end
    end
end

function ChannelBar:BuildActive()
    local order = GetButtonOrder()
    local list = {}
    local worldVisible = false

    for _, key in ipairs(order) do
        local cfg = GetCfgByKey(key)

        if cfg and key == "world" and IsVisible(key) and FeatureAvailable(cfg.feature) then
            worldVisible = true
            break
        end
    end

    local function Add(key)
        local btn = buttonRegistry[key]
        if btn then list[#list + 1] = btn end
    end

    local communityInserted = false

    for _, key in ipairs(order) do
        local cfg = GetCfgByKey(key)

        if cfg and IsVisible(key) and FeatureAvailable(cfg.feature) then
            if key == "world" and not communityInserted then
                for _, communityKey in ipairs(communityKeys) do Add(communityKey) end
                communityInserted = true
            end

            Add(key)

            if key == "guild" and not worldVisible and not communityInserted then
                for _, communityKey in ipairs(communityKeys) do Add(communityKey) end
                communityInserted = true
            end
        end
    end

    if not communityInserted then
        for _, communityKey in ipairs(communityKeys) do Add(communityKey) end
    end

    wipe(activeButtons)
    for i = 1, #list do activeButtons[i] = list[i] end
    local keep = {}
    for _, btn in ipairs(activeButtons) do keep[btn] = true end

    for _, btn in pairs(buttonRegistry) do
        if not keep[btn] then btn:Hide() end
    end

    for _, btn in ipairs(activeButtons) do btn:Show() end

    if #activeButtons == 0 then
        self:Hide()
        Print(L("所有按钮已隐藏！"))
    else
        self:Show()
    end

    self:Relayout()

    for _, btn in ipairs(activeButtons) do
        if btn.cfgKey == "world" then
            self:UpdateWorldButtonVisual(btn)
            break
        end
    end

    self:ApplyColors()
    self:UpdateDefaultIndicator()
end

function ChannelBar:Rebuild()

    for _, btn in ipairs(activeButtons) do
        if btn then btn:Hide() end
    end

    wipe(activeButtons)
    RefreshCommunityInfoList()
    wipe(communityKeys)

    for _, info in ipairs(communityInfoList) do
        communityKeys[#communityKeys + 1] = info.key
        self:EnsureButton(info)
    end

    for _, key in ipairs(GetButtonOrder()) do
        local cfg = GetCfgByKey(key)

        if cfg and FeatureAvailable(cfg.feature) then
            self:EnsureButton(cfg)
        end
    end

    self:CleanupButtons()
    self:BuildActive()
end

local channelAbbreviations = {
    {"大脚世界频道", "世界"},
    {"综合", "综合"},
    {"交易", "交易"},
    {"本地防务", "防务"},
    {"寻求组队", "组队"},
    {"新手聊天", "新手"},
    {"预创建队伍", "预建"},
}
local channelColorCache = {}

local function shortenChannelName(chatFrame, event, msg, playerName, languageName, channelName, playerName2, specialFlags, zoneChannelID, channelIndex, channelBaseName, unused1, unused2, lineID, senderGUID, ...)

    if type(channelName) == "string" and not IsReadableString(channelName) then
        channelName = nil
    end

    if type(channelBaseName) == "string" and not IsReadableString(channelBaseName) then
        channelBaseName = nil
    end

    if ChannelBar.worldBlockEnabled then
        if channelName then
            if SafeStringFind(channelName, "大脚世界频道") or SafeStringFind(channelName, "BigFootWorldChannel") or SafeStringFind(channelName, "BigFoot") then
                return true
            end
        end

        if channelBaseName then
            if SafeStringFind(channelBaseName, "大脚世界频道") or SafeStringFind(channelBaseName, "BigFootWorldChannel") or SafeStringFind(channelBaseName, "BigFoot") then
                return true
            end
        end
    end

    if not channelName or type(channelName) ~= "string" then return false end
    local baseUpper = channelBaseName and type(channelBaseName) == "string" and str_upper(channelBaseName)
    local modified = false
    local channelList = chatFrame and chatFrame.channelList
    local zoneChannelList = chatFrame and chatFrame.zoneChannelList

    for i = 1, #channelAbbreviations do
        local full, short = channelAbbreviations[i][1], channelAbbreviations[i][2]

        if channelName and str_find(channelName, full) then
            if channelList then
                local channelLength = str_len(channelName)
                local prefix = channelName:match("^(%d+%. )") or ""

                for index, value in ipairs(channelList) do
                    if type(value) == "string" and channelLength > str_len(value) then
                        local matchesZone = zoneChannelID and zoneChannelID > 0 and zoneChannelList and zoneChannelList[index] == zoneChannelID
                        local matchesBase = baseUpper and str_upper(value) == baseUpper

                        if matchesZone or matchesBase then
                            local infoType = "CHANNEL"..channelIndex
                            local info = ChatTypeInfo[infoType]

                            if info and C_ColorUtil_WrapTextInColor then
                                local color = channelColorCache[infoType]

                                if not color then
                                    color = CreateColor(info.r, info.g, info.b)
                                    channelColorCache[infoType] = color
                                end

                                channelName = prefix..C_ColorUtil_WrapTextInColor(short, color)
                            else
                                channelName = prefix..short
                            end

                            modified = true
                            break
                        end
                    end
                end
            end

            break
        end
    end

    if modified then
        return false, msg, playerName, languageName, channelName, playerName2, specialFlags, zoneChannelID, channelIndex, channelBaseName, unused1, unused2, lineID, senderGUID, ...
    end

    return false
end

if not ChannelBar.lnuiEventsSet then
    ChannelBar.lnuiEventsSet = true
    ChannelBar:RegisterEvent("ADDON_LOADED")
    ChannelBar:RegisterEvent("PLAYER_LOGIN")
    local communityRefreshEvents = {
        "CHANNEL_LEFT",
        "PLAYER_ENTERING_WORLD",
    }

    for _, e in ipairs(communityRefreshEvents) do
        pcall(function() ChannelBar:RegisterEvent(e) end)
    end

    ChannelBar:SetScript("OnEvent", function(self, event, name)

    if event == "ADDON_LOADED" and name == addonName then
        self:UnregisterEvent("ADDON_LOADED")
        GetDB()
        -- 繁体/英文客户端没有大脚世界频道，屏蔽状态一并失效，避免"屏蔽开着却找不到按钮"
        ChannelBar.worldBlockEnabled = DB.worldBlockEnabled == true and IsWorldChannelSupported()
        local db = GetDB()
        self:ClearAllPoints()

        if db.pos then
            self:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", db.pos.x, db.pos.y)
        else
            self:SetPoint("TOPLEFT", _G.ChatFrame1, "BOTTOMLEFT", 0, -5)
        end

        self:SetMovable(true)
        self:EnableMouse(true)
        self:SetClampedToScreen(true)
        self:Rebuild()
        local scale = db.scale or 1
        self:SetScale(scale)
    elseif event == "PLAYER_LOGIN" then
        local events = {"CHAT_MSG_CHANNEL", "CHAT_MSG_COMMUNITIES_CHANNEL"}

        for _, e in ipairs(events) do
            ChatFrame_AddMessageEventFilter(e, shortenChannelName)
        end

        C_Timer.After(2, function() self:RefreshCommunityButtons() end)
        do
            local pollCount = 0
            local pollTicker = C_Timer.NewTicker(2, function()
                pollCount = pollCount + 1
                self:RefreshCommunityButtons()

                if pollCount >= 10 then
                    if pollTicker then pollTicker:Cancel() end
                end
            end)
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        C_Timer.After(1.5, function() self:RefreshCommunityButtons() end)
        C_Timer.After(2, function() ScheduleDajiaoWorldJoin() end)
    elseif event == "CHANNEL_LEFT" then
        self:RefreshCommunityButtons()
    end
    end)
end

_G.LNuiChat = ChannelBar
