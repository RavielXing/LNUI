U1PLUG["touxiang"] = function()

-- 自定义血条材质路径
local CUSTOM_STATUS_BAR_TEXTURE = "Interface\\AddOns\\LNui\\Media\\123.tga"

-- 字体设置配置
local FONT_CONFIG = {
    font = STANDARD_TEXT_FONT,
    size = 13,
    shadow = "OUTLINE"
}

-- 新增：检测是否在PVP实例中

local function IsInPVPInstance()
    local _, instanceType = IsInInstance()
    if instanceType == "pvp" or instanceType == "arena" then
        return true
    end
    if C_PvP and C_PvP.IsArena and C_PvP.IsArena() then
        return true
    end
    if C_PvP and C_PvP.IsBattleground and C_PvP.IsBattleground() then
        return true
    end
    return false
end

-- 辅助函数：获取各种框架引用

local function GetTargetHealthBar()
    if TargetFrameHealthBar then return TargetFrameHealthBar end
    if TargetFrame and TargetFrame.TargetFrameContent then
        local main = TargetFrame.TargetFrameContent.TargetFrameContentMain
        if main and main.HealthBarsContainer then
            return main.HealthBarsContainer.HealthBar
        end
    end
    return nil
end

local function GetTargetManaBar()
    if TargetFrameManaBar then return TargetFrameManaBar end
    if TargetFrame and TargetFrame.TargetFrameContent then
        local main = TargetFrame.TargetFrameContent.TargetFrameContentMain
        if main and main.HealthBarsContainer then
            return main.HealthBarsContainer.ManaBar or main.ManaBar
        end
    end
    return nil
end

local function GetFocusHealthBar()
    if FocusFrameHealthBar then return FocusFrameHealthBar end
    if FocusFrame and FocusFrame.TargetFrameContent then
        local main = FocusFrame.TargetFrameContent.TargetFrameContentMain
        if main and main.HealthBarsContainer then
            return main.HealthBarsContainer.HealthBar
        end
    end
    return nil
end

local function GetFocusManaBar()
    if FocusFrameManaBar then return FocusFrameManaBar end
    if FocusFrame and FocusFrame.TargetFrameContent then
        local main = FocusFrame.TargetFrameContent.TargetFrameContentMain
        if main and main.HealthBarsContainer then
            return main.HealthBarsContainer.ManaBar or main.ManaBar
        end
    end
    return nil
end

local function GetPlayerManaBar()
    if PlayerFrameManaBar then return PlayerFrameManaBar end
    if PlayerFrame and PlayerFrame.PlayerFrameContent then
        local main = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain
        if main then
            if main.ManaBarArea and main.ManaBarArea.ManaBar then
                return main.ManaBarArea.ManaBar
            end
            if main.HealthBarsContainer and main.HealthBarsContainer.ManaBar then
                return main.HealthBarsContainer.ManaBar
            end
            if main.ManaBar then
                return main.ManaBar
            end
        end
    end
    return nil
end

local function GetTargetTargetHealthBar()
    if TargetFrameToTHealthBar then return TargetFrameToTHealthBar end
    if TargetFrame then
        local contextual = TargetFrame.TargetFrameContent and
                          TargetFrame.TargetFrameContent.TargetFrameContentContextual
        if contextual and contextual.TargetTargetFrame then
            return contextual.TargetTargetFrame.HealthBar or
                   contextual.TargetTargetFrame.healthbar
        end
        if TargetFrameToT then
            return TargetFrameToT.HealthBar or TargetFrameToT.healthbar
        end
    end
    return nil
end

local function GetToTFrame(parentFrame, parentName)
    if parentFrame and parentFrame.totFrame then
        return parentFrame.totFrame
    end
    if parentName then
        local named = _G[parentName .. "ToT"]
        if named then return named end
    end
    if parentFrame and parentFrame.TargetFrameContent then
        local contextual = parentFrame.TargetFrameContent.TargetFrameContentContextual
        if contextual and contextual.TargetTargetFrame then
            return contextual.TargetTargetFrame
        end
    end
    if parentFrame == TargetFrame and TargetFrameToT then return TargetFrameToT end
    if parentFrame == FocusFrame and FocusFrameToT then return FocusFrameToT end
    return nil
end

-- 获取小队成员血条
local function GetPartyHealthBar(unit)
    if not unit then return nil end
    if PartyFrame and PartyFrame.PartyMemberFramePool then
        for frame in PartyFrame.PartyMemberFramePool:EnumerateActive() do
            if frame.unit == unit then
                return frame.HealthBar or frame.healthbar
            end
        end
    end
    local index = unit:match("party(%d)")
    if index then
        local partyFrame = _G["PartyMemberFrame"..index]
        if partyFrame then
            return partyFrame.HealthBar or partyFrame.healthbar
        end
    end
    return nil
end

-- 前置声明：小队框架文字显示设置
local SetupPartyFrameText

-- 字体设置函数

local function SetStatusBarTextFont(statusBar)
    if not statusBar then return end
    if statusBar.TextString and statusBar.TextString:IsObjectType("FontString") then
        statusBar.TextString:SetFont(FONT_CONFIG.font, FONT_CONFIG.size, FONT_CONFIG.shadow)
    end
    if statusBar.RightText and statusBar.RightText:IsObjectType("FontString") then
        statusBar.RightText:SetFont(FONT_CONFIG.font, FONT_CONFIG.size, FONT_CONFIG.shadow)
    end
    if statusBar.LeftText and statusBar.LeftText:IsObjectType("FontString") then
        statusBar.LeftText:SetFont(FONT_CONFIG.font, FONT_CONFIG.size, FONT_CONFIG.shadow)
    end
end

-- 应用字体到所有相关框架
local function ApplyFontToAllFrames()
    if PlayerFrameHealthBar then SetStatusBarTextFont(PlayerFrameHealthBar) end
    local playerMana = GetPlayerManaBar()
    if playerMana then SetStatusBarTextFont(playerMana) end

    local targetHealth = GetTargetHealthBar()
    local targetMana = GetTargetManaBar()
    if targetHealth then SetStatusBarTextFont(targetHealth) end
    if targetMana then SetStatusBarTextFont(targetMana) end

    local focusHealth = GetFocusHealthBar()
    local focusMana = GetFocusManaBar()
    if focusHealth then SetStatusBarTextFont(focusHealth) end
    if focusMana then SetStatusBarTextFont(focusMana) end

    local totBar = GetTargetTargetHealthBar()
    if totBar then SetStatusBarTextFont(totBar) end

    -- 小队框架
    if PartyFrame and PartyFrame.PartyMemberFramePool then
        for frame in PartyFrame.PartyMemberFramePool:EnumerateActive() do
            if frame then
                if frame.HealthBar then SetStatusBarTextFont(frame.HealthBar) end
                if frame.ManaBar then SetStatusBarTextFont(frame.ManaBar) end
            end
        end
    else
        for i = 1, 4 do
            local partyFrame = _G["PartyMemberFrame"..i]
            if partyFrame then
                if partyFrame.HealthBar then SetStatusBarTextFont(partyFrame.HealthBar) end
                if partyFrame.ManaBar then SetStatusBarTextFont(partyFrame.ManaBar) end
            end
        end
    end
end

if not AbbreviateNumbers then
    function AbbreviateNumbers(number, options)
        if type(number) ~= "number" then return tostring(number) end
        if number >= 100000000 then
            return string.format("%.2f亿", number / 100000000)
        elseif number >= 10000 then
            return string.format("%.2f万", number / 10000)
        else
            return tostring(number)
        end
    end
end

if not CreateAbbreviateConfig then
    function CreateAbbreviateConfig(config)
        return config
    end
end

local function IsSecretValue(text)
    if issecretvalue then
        return issecretvalue(text)
    end
    return text == "" or text == nil
end

local function GetSafeText(textObject)
    if not textObject then return nil end
    if not textObject.GetText then return nil end
    local success, text = pcall(textObject.GetText, textObject)
    if not success then return nil end
    if IsSecretValue(text) then return nil end
    return text
end

-- === 获取职业颜色 ===
local function GetClassColor(unit)
    if not UnitExists(unit) then return nil end
    if UnitIsPlayer(unit) then
        local _, class = UnitClass(unit)
        if class then
            if C_ClassColor and C_ClassColor.GetClassColor then
                local color = C_ClassColor.GetClassColor(class)
                if color then
                    return color
                end
            elseif RAID_CLASS_COLORS and class and not (issecretvalue and issecretvalue(class)) and RAID_CLASS_COLORS[class] then
                return RAID_CLASS_COLORS[class]
            end
        end
    end
    return nil
end

-- === 获取职业颜色（支持 NPC 队员按职业染色） ===
local function GetPartyClassColor(unit)
    if not UnitExists(unit) then return nil end
    if UnitIsPlayer(unit) then
        return GetClassColor(unit)
    end
    local _, class = UnitClass(unit)
    if class and class ~= "" then
        if C_ClassColor and C_ClassColor.GetClassColor then
            local color = C_ClassColor.GetClassColor(class)
            if color then
                return color
            end
        end
        if RAID_CLASS_COLORS and class and not (issecretvalue and issecretvalue(class)) and RAID_CLASS_COLORS[class] then
            return RAID_CLASS_COLORS[class]
        end
    end
    return nil
end

local classIconCoordsByID = nil
local function GetClassIconCoordsByID()
    if classIconCoordsByID and next(classIconCoordsByID) then return classIconCoordsByID end
    classIconCoordsByID = {}
    if CLASS_ICON_TCOORDS then
        for i = 1, GetNumClasses() do
            local _, classFile, classID = GetClassInfo(i)
            if classFile and classID and CLASS_ICON_TCOORDS[classFile] then
                classIconCoordsByID[classID] = CLASS_ICON_TCOORDS[classFile]
            end
        end
    end
    return classIconCoordsByID
end

-- === 着色血条（并应用自定义材质） ===
local targetBackgroundTexture = nil

local function UpdateTargetFrameSpecialEffects()
    if InCombatLockdown() then return end
    local unit = "target"
    if not TargetFrame then return end
    local healthBar = TargetFrame.TargetFrameContent and
                      TargetFrame.TargetFrameContent.TargetFrameContentMain and
                      TargetFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer and
                      TargetFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBar
    if not healthBar then return end

    if UnitExists(unit) and UnitIsPlayer(unit) and UnitIsConnected(unit) and not UnitIsDeadOrGhost(unit) then
        local classColor = GetClassColor(unit)
        if classColor then
            local r, g, b = classColor.r, classColor.g, classColor.b
            if targetBackgroundTexture then
                targetBackgroundTexture:SetColorTexture(r, g, b, 1)
            end
        end
    end
end

local function ColorUnitHealthBar(unit)
    if unit == "player" then
        local bar = PlayerFrame.healthbar or PlayerFrame.HealthBar
        local color = GetClassColor("player")
        if bar and color then
            bar:SetStatusBarColor(color.r, color.g, color.b)
            bar:SetStatusBarDesaturated(true)
            bar:SetStatusBarTexture(CUSTOM_STATUS_BAR_TEXTURE)
            SetStatusBarTextFont(bar)
        end

    elseif unit == "target" then
        local bar = TargetFrame.healthbar or TargetFrame.HealthBar
        local color = GetClassColor("target")
        if bar and color then
            bar:SetStatusBarColor(color.r, color.g, color.b)
            bar:SetStatusBarDesaturated(true)
            bar:SetStatusBarTexture(CUSTOM_STATUS_BAR_TEXTURE)
            SetStatusBarTextFont(bar)
        elseif bar and not color then
            local reaction = UnitReaction("target", "player")
            if reaction then
                if reaction >= 5 then bar:SetStatusBarColor(0, 1, 0)
                elseif reaction == 4 then bar:SetStatusBarColor(1, 1, 0)
                else bar:SetStatusBarColor(1, 0, 0) end
                bar:SetStatusBarDesaturated(true)
                bar:SetStatusBarTexture(CUSTOM_STATUS_BAR_TEXTURE)
                SetStatusBarTextFont(bar)
            end
        end
        UpdateTargetFrameSpecialEffects()

    elseif unit == "focus" then
        local bar = FocusFrame.healthbar or FocusFrame.HealthBar
        local color = GetClassColor("focus")
        if bar and color then
            bar:SetStatusBarColor(color.r, color.g, color.b)
            bar:SetStatusBarDesaturated(true)
            bar:SetStatusBarTexture(CUSTOM_STATUS_BAR_TEXTURE)
            SetStatusBarTextFont(bar)
        elseif bar and not color then
            local reaction = UnitReaction("focus", "player")
            if reaction then
                if reaction >= 5 then bar:SetStatusBarColor(0, 1, 0)
                elseif reaction == 4 then bar:SetStatusBarColor(1, 1, 0)
                else bar:SetStatusBarColor(1, 0, 0) end
                bar:SetStatusBarDesaturated(true)
                bar:SetStatusBarTexture(CUSTOM_STATUS_BAR_TEXTURE)
                SetStatusBarTextFont(bar)
            end
        end

    elseif unit == "targettarget" then
        local bar = GetTargetTargetHealthBar()
        if not bar then return end
        local color = GetClassColor("targettarget")
        if color then
            bar:SetStatusBarColor(color.r, color.g, color.b)
            bar:SetStatusBarDesaturated(true)
            bar:SetStatusBarTexture(CUSTOM_STATUS_BAR_TEXTURE)
            SetStatusBarTextFont(bar)
        else
            local reaction = UnitReaction("targettarget", "player")
            if reaction then
                if reaction >= 5 then bar:SetStatusBarColor(0, 1, 0)
                elseif reaction == 4 then bar:SetStatusBarColor(1, 1, 0)
                else bar:SetStatusBarColor(1, 0, 0) end
                bar:SetStatusBarDesaturated(true)
                bar:SetStatusBarTexture(CUSTOM_STATUS_BAR_TEXTURE)
            end
        end

    elseif unit and unit:match("^party%d$") then
        local bar = GetPartyHealthBar(unit)
        if not bar then return end
        local color = GetPartyClassColor(unit)
        if color then
            bar:SetStatusBarColor(color.r, color.g, color.b)
            bar:SetStatusBarDesaturated(true)
            bar:SetStatusBarTexture(CUSTOM_STATUS_BAR_TEXTURE)
            SetStatusBarTextFont(bar)
        else
            bar:SetStatusBarColor(0.5, 0.5, 0.5)
            bar:SetStatusBarDesaturated(true)
            bar:SetStatusBarTexture(CUSTOM_STATUS_BAR_TEXTURE)
            SetStatusBarTextFont(bar)
        end
    end

    local bar
    if unit == "player" then
        bar = PlayerFrame.healthbar
    elseif unit == "target" then
        bar = TargetFrame.healthbar
    elseif unit == "focus" then
        bar = FocusFrame.healthbar
    elseif unit == "targettarget" then
        bar = GetTargetTargetHealthBar()
    elseif unit and unit:match("^party%d$") then
        bar = GetPartyHealthBar(unit)
    end

    if bar and bar.TextString and not (unit and unit:match("^party%d$")) then
        local currentText = GetSafeText(bar.TextString)
        if currentText == nil then return end
        if (currentText == "" or currentText == nil) and TextStatusBar_UpdateTextString then
            pcall(TextStatusBar_UpdateTextString, bar)
        end
    end
end

-- === 添加职业图标及点击交易功能 ===
local function AddTradeIconToTargetFrame()
    if not TargetFrame then return end

    local function CreateClassIcon(parent, scale, ap, rp, x, y)
        local icon = CreateFrame("Button", nil, parent)
        icon:Hide()
        icon:SetWidth(33*scale)
        icon:SetHeight(33*scale)
        icon:SetFrameLevel(parent:GetFrameLevel()+3)
        icon:SetPoint(ap, parent, rp, x, y)

        icon.tex = icon:CreateTexture(nil, "BACKGROUND")
        icon.tex:SetWidth(20*scale)
        icon.tex:SetHeight(20*scale)
        icon.tex:SetTexture("Interface\\TargetingFrame\\UI-Classes-Circles")
        icon.tex:SetPoint("CENTER")

        icon.lay = icon:CreateTexture(nil, "OVERLAY")
        icon.lay:SetWidth(54*scale)
        icon.lay:SetHeight(54*scale)
        icon.lay:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
        icon.lay:SetPoint("TOPLEFT")

        return icon
    end

    TargetFrame.icon = CreateClassIcon(TargetFrame, 1, "TOPRIGHT", "TOPRIGHT", -14, -5)

    TargetFrame.icon:SetScript("OnClick", function()
        if InCombatLockdown() then return end
        if IsInPVPInstance() then return end
        if IsAltKeyDown() then
            InitiateTrade("target")
        else
            InspectUnit("target")
        end
    end)

    TargetFrame.icon:EnableMouse(true)

    TargetFrame.icon:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if IsInPVPInstance() then
            GameTooltip:SetText("PVP环境中已禁用")
            GameTooltip:AddLine("随机战场/竞技场中无法使用", 1, 0, 0)
        else
            GameTooltip:SetText("点击观察目标")
            GameTooltip:AddLine("按住 Alt 点击交易", 1, 1, 0)
        end
        GameTooltip:Show()
    end)
    TargetFrame.icon:SetScript("OnLeave", function(self)
        GameTooltip:Hide()
    end)

    hooksecurefunc(TargetFrame, "Update", function(self)
        if InCombatLockdown() then return end
        if not self.icon then return end
        if IsInPVPInstance() then
            self.icon:Hide()
            return
        end

        if UnitExists(self.unit) and UnitIsPlayer(self.unit) then
            local classID = select(3, UnitClass(self.unit))
            local coord = classID and GetClassIconCoordsByID()[classID]
            if coord then
                self.icon.tex:SetTexCoord(unpack(coord))
                self.icon:Show()
            else
                self.icon:Hide()
            end
        else
            self.icon:Hide()
        end
    end)
end

local function HookPartyFrames()
    if PartyFrame and PartyFrame.PartyMemberFramePool then
        for frame in PartyFrame.PartyMemberFramePool:EnumerateActive() do
            if frame and not frame._touxiangPartyHooked then
                frame._touxiangPartyHooked = true
                frame:HookScript("OnShow", function(self)
                    if self.unit then
                        ColorUnitHealthBar(self.unit)
                    end
                end)
            end
        end
    else
        for i = 1, 5 do
            local partyFrame = _G["PartyMemberFrame"..i]
            if partyFrame and not partyFrame._touxiangPartyHooked then
                partyFrame._touxiangPartyHooked = true
                partyFrame:HookScript("OnShow", function()
                    ColorUnitHealthBar("party"..i)
                end)
            end
        end
    end
end

local function HookToTFrame()
    local totBar = GetTargetTargetHealthBar()
    if totBar and totBar:GetParent() then
        local totFrame = totBar:GetParent()
        totFrame:HookScript("OnShow", function()
            ColorUnitHealthBar("targettarget")
        end)
    end
    if TargetFrameToT then
        TargetFrameToT:HookScript("OnShow", function()
            ColorUnitHealthBar("targettarget")
        end)
    end
end

local function HookMouseEvents(frame)
    if not frame then return end
    frame:HookScript("OnEnter", function()
        local bar = frame.healthbar or frame.HealthBar
        if bar and bar.TextString then
            local currentText = GetSafeText(bar.TextString)
            if currentText == nil then return end
            if (currentText == "" or currentText == nil) and TextStatusBar_UpdateTextString then
                pcall(TextStatusBar_UpdateTextString, bar)
            end
        end
    end)
end

-- 3D 头像

local TX3D_SETTLE_SECONDS     = 0.05  -- 模型连续稳定渲染多久才交接
local TX3D_FAST_WAIT_SECONDS  = 3     -- 快轮询窗口（秒）
local TX3D_SLOW_WAIT_SECONDS  = 2     -- 慢等待间隔上限
local TX3D_MAX_LAYOUT_RETRIES = 12    -- 框体布局未就绪时的重试次数
local TX3D_BINDING_RETRIES    = 3     -- 旧版 SetUnit 返回 false 的重试额度（现在只认报错，保留兜底）
local TX3D_PORTRAIT_ZOOM      = 1     -- 1 = 头部特写，0 = 全身
local TX3D_PORTRAIT_HOOKED    = false -- 是否已挂上 SetPortraitTexture 后的补压
local TX3D_TOT_INSET          = 2     -- 目标的目标/焦点的目标 叠加层向内收的像素（别盖住圆框描边）
local TX3D_TOT_NUDGE_X        = 1     -- 叠加层整体位移：正=右（实测此值最居中）
local TX3D_TOT_NUDGE_Y        = -1    -- 叠加层整体位移：正=下
local TX3D_OVERLAY_FRAMES = {
    "CharacterFrame",      -- 角色框（C）
    "WardrobeFrame",       -- 幻化/外观
    "TransmogFrame",       -- 旧版幻化框（不存在则自动跳过）
    "InspectFrame",        -- 观察
    "DressingRoomFrame",   -- 试衣间
    "VoidStorageFrame",    -- 虚空仓库
    "BankFrame",           -- 银行
    "GuildBankFrame",      -- 公会银行
    "MailFrame",           -- 邮箱
    "FriendsFrame",        -- 好友
    "GuildFrame",          -- 公会
    "PetJournalFrame",     -- 宠物手册
    "CollectionsJournal",  -- 收藏册
    "AuctionHouseFrame",   -- 拍卖行
    "SpellbookFrame",      -- 法术书
    "AchievementsFrame",   -- 成就
    "QuestLogFrame",       -- 任务日志
    "CalendarFrame",       -- 日历
    "EncounterJournal",    -- 冒险指南
}

local TX3D_EMPTY_EVENTS = {}

local function txPublic(v)
    if issecretvalue and issecretvalue(v) then return false end
    if issecrettable and issecrettable(v) then return false end
    return true
end

local function txRead(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, value = pcall(fn, ...)
    if ok and txPublic(value) then return value end
    return nil
end

local function txWidget(v)
    if type(v) ~= "table" and type(v) ~= "userdata" then return false end
    if not txPublic(v) then return false end
    local ok, forbidden = pcall(function() return v:IsForbidden() end)
    if ok and forbidden == true then return false end
    return true
end

local function txNumber(v)
    return type(v) == "number" and v == v and v > -math.huge and v < math.huge
end

local function txInCombat()
    return txRead(InCombatLockdown) ~= false
end

local function txIsObject(v, kind)
    if v == nil then return false end
    local ok, matched = pcall(function() return v:IsObjectType(kind) end)
    return ok and matched == true
end

local function Is3DPortraitEnabled()
    if U1GetCfgValue then
        return U1GetCfgValue("LNui", "touxiang/3dportrait", true) == true
    end
    return false
end

local function IsInInstanceContent()
    local inInstance = IsInInstance()
    return inInstance == true
end

local function IsPortraitClassIconEnabled(cvar)
    if C_CVar and C_CVar.GetCVarBool then
        local ok, v = pcall(C_CVar.GetCVarBool, cvar)
        if ok and type(v) == "boolean" then return v end
    end
    local ok2, s = pcall(C_CVar.GetCVar, cvar)
    return ok2 and (s == "1" or s == "true")
end

local function ShouldShowClassIconInsteadOf3D(unit)
    if not unit then return false end
    if unit == "player" then
        return IsPortraitClassIconEnabled("ReplaceMyPlayerPortrait")
    end
    if txRead(UnitIsPlayer, unit) == true then
        return IsPortraitClassIconEnabled("ReplaceOtherPlayerPortraits")
            or IsPortraitClassIconEnabled("ReplaceOtherPlayerPortrait")
    end
    return false
end

-- 判断一个非玩家单位是不是玩家的宠物/召唤物（猎人宠物、术士宠物、死骑食尸鬼、图腾等）
local function IsPlayerPetUnit(unit)
    if type(unit) ~= "string" or unit == "" then return false end
    if txRead(UnitIsUnit, unit, "pet") == true then return true end
    if txRead(UnitIsPlayer, unit) == true then return false end
    -- 宠物/守护/图腾都由玩家控制；副本里的普通 NPC 不是
    if txRead(UnitPlayerControlled, unit) == true then return true end
    return false
end

local function RectNumberProbe(x)
    return x + 0
end
local function IsUsableRectNumber(v)
    if type(v) ~= "number" then return false end
    return pcall(RectNumberProbe, v)
end

local function FindPortraitTexture(frame)
    if not frame then return nil end
    if frame == PlayerFrame and PlayerFrame.PlayerFrameContainer then
        local p = PlayerFrame.PlayerFrameContainer.PlayerPortrait
        if txIsObject(p, "Texture") then return p end
    end
    if frame == TargetFrame and TargetFrame.TargetFrameContainer then
        local p = TargetFrame.TargetFrameContainer.Portrait
        if txIsObject(p, "Texture") then return p end
    end
    local candidates = { frame.Portrait, frame.portrait }
    local name = frame:GetName()
    if name then
        candidates[#candidates + 1] = _G[name .. "Portrait"]
    end
    for _, tex in ipairs(candidates) do
        if txIsObject(tex, "Texture") then
            return tex
        end
    end
    for i = 1, frame:GetNumRegions() do
        local region = select(i, frame:GetRegions())
        if txIsObject(region, "Texture") then
            local rname = region:GetName() or ""
            if rname:find("Portrait") and not rname:find("Background") and not rname:find("Ring") then
                return region
            end
        end
    end

    local found
    local function scan(f, depth)
        if found or not f or depth > 5 then return end
        for i = 1, f:GetNumRegions() do
            local region = select(i, f:GetRegions())
            if txIsObject(region, "Texture") then
                local rname = region:GetName() or ""
                if rname:find("Portrait") and not rname:find("Background")
                   and not rname:find("Ring") and not rname:find("Mask") then
                    found = region
                    return
                end
            end
        end
        for i = 1, f:GetNumChildren() do
            scan(select(i, f:GetChildren()), depth + 1)
            if found then return end
        end
    end
    scan(frame, 0)
    return found
end

local function FindPortraitMaskTexture(frame, portrait, maskAtlas)
    if not frame or not portrait then return nil end
    local ok, n = pcall(portrait.GetNumMaskTextures, portrait)
    if ok and type(n) == "number" and n > 0 then
        for i = 0, n - 1 do
            local okM, mask = pcall(portrait.GetMaskTexture, portrait, i)
            if okM and txIsObject(mask, "MaskTexture") then
                return mask
            end
        end
    end
    local results = {}
    local function scan(f, depth)
        if not f or depth > 6 then return end
        for k = 1, f:GetNumRegions() do
            local region = select(k, f:GetRegions())
            if txIsObject(region, "MaskTexture") then
                local okA, atlas = pcall(region.GetAtlas, region)
                local rname = region:GetName() or ""
                local pcx, pcy = portrait:GetCenter()
                local rcx, rcy = region:GetCenter()
                local dist = math.huge
                if IsUsableRectNumber(pcx) and IsUsableRectNumber(pcy)
                   and IsUsableRectNumber(rcx) and IsUsableRectNumber(rcy) then
                    dist = math.abs(pcx - rcx) + math.abs(pcy - rcy)
                end
                results[#results + 1] = {
                    mask = region, dist = dist,
                    atlasMatch = okA and atlas == maskAtlas,
                    nameMatch = rname:find("Portrait") ~= nil,
                }
            end
        end
        for k = 1, f:GetNumChildren() do
            local child = select(k, f:GetChildren())
            if child then scan(child, depth + 1) end
        end
    end
    scan(frame, 0)
    if #results == 0 then return nil end
    table.sort(results, function(a, b)
        if a.atlasMatch ~= b.atlasMatch then return a.atlasMatch end
        if a.nameMatch ~= b.nameMatch then return a.nameMatch end
        return a.dist < b.dist
    end)
    return results[1].mask
end

local function ResolvePortraitWidgets(spec, frame)
    if not txWidget(frame) then return nil end
    local container
    for _, key in ipairs(spec.containers) do
        local c = frame[key]
        if txWidget(c) then container = c; break end
    end
    local port
    if spec.resolvePortrait then
        port = spec.resolvePortrait(frame, container)
    end
    if not port and container then
        for _, key in ipairs(spec.portraits) do
            local p = container[key]
            if txIsObject(p, "Texture") then port = p; break end
        end
    end
    port = port or FindPortraitTexture(frame)
    if not port then return nil end
    local mask
    if container then
        for _, key in ipairs(spec.masks) do
            local m = container[key]
            if txIsObject(m, "MaskTexture") then mask = m; break end
        end
    end
    if not mask and spec.resolveMask then
        mask = spec.resolveMask(frame, port)
    end
    if not mask then
        mask = FindPortraitMaskTexture(frame, port, spec.maskAtlas)
    end
    return container, port, mask
end

local function GetFrameScreenRect(f)
    if not f or (f.IsShown and not f:IsShown()) then return nil end
    local ok, l, b, w, h = pcall(f.GetRect, f)
    if ok and IsUsableRectNumber(l) and IsUsableRectNumber(b)
       and IsUsableRectNumber(w) and IsUsableRectNumber(h) then
        return l, b, w, h
    end
    local ok2, left = pcall(f.GetLeft, f)
    local ok3, bottom = pcall(f.GetBottom, f)
    local ok4, width = pcall(f.GetWidth, f)
    local ok5, height = pcall(f.GetHeight, f)
    if ok2 and ok3 and ok4 and ok5
       and IsUsableRectNumber(left) and IsUsableRectNumber(bottom)
       and IsUsableRectNumber(width) and IsUsableRectNumber(height) then
        return left, bottom, width, height
    end
    return nil
end

local function RectsOverlapArith(l1, b1, w1, h1, l2, b2, w2, h2)
    return l1 + w1, b1 + h1, l2 + w2, b2 + h2
end

local function RectsOverlap(l1, b1, w1, h1, l2, b2, w2, h2)
    if not (l1 and b1 and w1 and h1 and l2 and b2 and w2 and h2) then return false end
    local ok, r1, t1, r2, t2 = pcall(RectsOverlapArith, l1, b1, w1, h1, l2, b2, w2, h2)
    if not ok then return false end
    return not (r1 <= l2 or r2 <= l1 or t1 <= b2 or t2 <= b1)
end

-- 单位规格表

-- 暴雪的 PetFrame / TargetofTarget 系列框体都把头像和遮罩直接挂在框体上
-- （parentKey = Portrait / PortraitMask），显式取，避免递归扫描挑到同名的装饰贴图
local function ResolveFramePortrait(frame)
    local p = frame.Portrait
    if txIsObject(p, "Texture") then return p end
    return nil
end

local function ResolveFramePortraitMask(frame)
    local m = frame.PortraitMask
    if txIsObject(m, "MaskTexture") then return m end
    return nil
end

local TX3D_SPEC = {
    player = {
        suffix = "Player",
        unit = function() return "player" end,
        frame = function() return PlayerFrame end,
        containers = { "PlayerFrameContainer" },
        portraits = { "PlayerPortrait" },
        masks = { "PlayerPortraitMask" },
        maskAtlas = "UI-HUD-UnitFrame-Player-Portrait-Mask",
        events = { "PLAYER_EQUIPMENT_CHANGED", "UPDATE_SHAPESHIFT_FORM", "BARBER_SHOP_CLOSE" },
    },
    target = {
        suffix = "Target",
        unit = function() return "target" end,
        frame = function() return TargetFrame end,
        containers = { "TargetFrameContainer" },
        portraits = { "Portrait" },
        masks = { "PortraitMask" },
        maskAtlas = "CircleMask",
        events = { "PLAYER_TARGET_CHANGED", "UNIT_CLASSIFICATION_CHANGED" },
    },
    focus = {
        suffix = "Focus",
        unit = function() return "focus" end,
        frame = function() return FocusFrame end,
        containers = { "TargetFrameContainer", "FocusFrameContainer" },
        portraits = { "Portrait" },
        masks = { "PortraitMask" },
        maskAtlas = "CircleMask",
        events = { "PLAYER_FOCUS_CHANGED" },
    },
    targettarget = {
        suffix = "TargetTarget",
        unit = function() return "targettarget" end,
        frame = function() return GetToTFrame(TargetFrame, "TargetFrame") end,
        containers = {},
        portraits = { "Portrait" },
        masks = { "PortraitMask" },
        resolvePortrait = ResolveFramePortrait,
        resolveMask = ResolveFramePortraitMask,
        maskAtlas = "CircleMask",
        onTop = true,
        -- 目标的目标显示的是玩家宠物（猎人/术士/死骑等）时，副本里也照常出 3D
        allowPet = true,
        events = { "PLAYER_TARGET_CHANGED", "UNIT_TARGET", "GROUP_ROSTER_UPDATE" },
    },
    focustarget = {
        suffix = "FocusTarget",
        unit = function() return "focustarget" end,
        frame = function() return GetToTFrame(FocusFrame, "FocusFrame") end,
        containers = {},
        portraits = { "Portrait" },
        masks = { "PortraitMask" },
        resolvePortrait = ResolveFramePortrait,
        resolveMask = ResolveFramePortraitMask,
        maskAtlas = "CircleMask",
        onTop = true,
        -- 焦点的目标显示的是玩家宠物时，同样出 3D
        allowPet = true,
        events = { "PLAYER_FOCUS_CHANGED", "UNIT_TARGET", "GROUP_ROSTER_UPDATE" },
    },
    -- 玩家宠物框（猎人宠物、术士宠物、死亡骑士食尸鬼等）
    -- PetFrame 的控件：PetPortrait（parentKey = Portrait）、PortraitMask（CircleMask）
    -- 头像由 UnitFramePortrait_Update 通过 SetPortraitTexture 写入，现有 alpha guard 可直接接管
    pet = {
        suffix = "Pet",
        -- 载具状态下暴雪的宠物框会临时改为显示玩家单位，这里跟随框体自身的 unit，避免模型和头像对不上
        unit = function()
            local frame = PetFrame
            local u = frame and frame.unit
            if type(u) == "string" and u ~= "" then return u end
            return "pet"
        end,
        frame = function() return PetFrame end,
        -- PetFrame.Portrait（贴图名 PetPortrait）、PetFrame.PortraitMask（CircleMask）
        resolvePortrait = ResolveFramePortrait,
        resolveMask = ResolveFramePortraitMask,
        containers = {},
        portraits = {},
        masks = {},
        maskAtlas = "CircleMask",
        -- 宠物框本身在 LOW 层，3D 层跟随它的层、压在本框贴图下面一层；
        -- 若沿用玩家框的 BACKGROUND，模型会被丢到所有底层窗口后面，宠物框这么小几乎看不见
        hostStrata = "container",
        -- 玩家自己的单位，不属于副本里“非玩家单位不做 3D”的限制范围
        ownUnit = true,
        events = { "UNIT_PET", "PET_UI_UPDATE" },
    },
}

local TX3D_UNITS = {}
local TX3D_PARTY = {}
local TX3D_ALL = {}     -- 全部 controller（含小队），用于统一刷新遮挡状态
local TX3D_PARTY_RETRY = 0   -- 池帧刚分配、unit 还没写入时的重试计数

local previousInstance = _G.LNuiTx3D
if previousInstance and previousInstance.Shutdown then
    pcall(previousInstance.Shutdown)
end

local function CreatePortraitUnit(spec)
    local host, model, controlLayer, control, controlMask, background
    local owner, container, portrait, nativeMask
    local resourceRegions
    local state = { displayed = false }

    local boundGUID, savedAlpha
    local accepted, pending, queued = false, false, false
    local generation, waitRevision, wakeQueued = 0, 0, false
    local layoutRetries, bindingRetries = 0, 0
    local modelRequested, cameraReady, rendererReady, setupFailed = false, false, false, false
    local directRender = false
    local configuring, submitting, suspended = false, false, false
    local combatMode = false
    local hostBaseLevel, hostEscalated = 0, false
    local applyHostLayer
    local anchorRegion
    local events
    local refresh, stage, waitForResources, retryLayout, disable, tryCombatRebind

    local function token()
        local u = spec.unit()
        if type(u) ~= "string" or u == "" then return nil end
        return u
    end

    local function guidOf(unit)
        local guid = txRead(UnitGUID, unit)
        if type(guid) == "string" and guid ~= "" then return guid end
        return nil
    end

    local function sameIdentity()
        local u = token()
        if not u then return false end
        if u == "player" then return true end
        local guid = guidOf(u)
        if guid == nil then return true end
        return boundGUID ~= nil and boundGUID == guid
    end

    local function stopWaiting()
        pending = false
        waitRevision = waitRevision + 1
        wakeQueued = false
        if events then events:SetScript("OnUpdate", nil) end
    end

    local function defer(delay, callback)
        if wakeQueued then return end
        wakeQueued = true
        local revision = waitRevision
        C_Timer.After(delay, function()
            if revision ~= waitRevision then return end
            wakeQueued = false
            if suspended or not Is3DPortraitEnabled() then return end
            callback()
        end)
    end

    local function releaseNative()
        state.displayed = false
        if txWidget(host) then
            pcall(host.SetAlpha, host, 0)
            if applyHostLayer then applyHostLayer() end
        end
        if txWidget(model) then pcall(model.SetAlpha, model, 0) end
        if savedAlpha ~= nil and txWidget(portrait) then
            pcall(portrait.SetAlpha, portrait, savedAlpha)
            if txRead(portrait.IsShown, portrait) == false then pcall(portrait.Show, portrait) end
            savedAlpha = nil
        end
    end

    local function fallback()
        stopWaiting()
        releaseNative()
    end

    local function eligible()
        if suspended then return false end
        if not Is3DPortraitEnabled() then return false end
        local unit = token()
        if not unit then return false, "layout" end
        if not txWidget(owner) or not txWidget(container) or not txWidget(portrait) then
            return false, "layout"
        end
        if txRead(owner.IsVisible, owner) ~= true then return false, "layout" end
        if unit ~= "player" then
            local exists = txRead(UnitExists, unit)
            if exists == false then return false end
            local visible = txRead(UnitIsVisible, unit)
            if visible == false then return false end
            -- 玩家自己的宠物属于自家单位，和小队里的 NPC 不同，副本里也照常显示 3D；
            -- 目标的目标 / 焦点的目标 这类叠加层如果显示的是玩家宠物（猎人/术士/死骑），同样放行
            if txRead(UnitIsPlayer, unit) == false and IsInInstanceContent()
               and not spec.ownUnit
               and not (spec.allowPet and IsPlayerPetUnit(unit)) then
                return false
            end
        end
        if not spec.onTop then
            if ShouldShowClassIconInsteadOf3D(unit) then return false end
            if type(C_Secrets) == "table" and type(C_Secrets.ShouldUnitIdentityBeSecret) == "function" then
                if txRead(C_Secrets.ShouldUnitIdentityBeSecret, unit) == true then
                    return false
                end
            end
        end
        if txRead(UnitHasVehicleUI, unit) == true then return false end
        if savedAlpha == nil then
            if txRead(portrait.IsShown, portrait) ~= true then return false, "layout" end
            if txRead(portrait.GetAlpha, portrait) == 0 then return false, "layout" end
        end
        return true
    end

    local function resourcesReady()
        if not txWidget(model) or not txWidget(host) then return false end
        local loaded = txRead(model.IsObjectLoaded, model)
        if loaded == false then return false, "loading" end
        local fileID = txRead(model.GetModelFileID, model)
        if not txNumber(fileID) then return false end
        if fileID == 0 then return false, "loading" end
        if loaded == true and resourceRegions then
            for _, region in ipairs(resourceRegions) do
                if not txWidget(region) then return false end
                if txRead(region.IsObjectLoaded, region) == false then return false, "loading" end
            end
        end
        if txRead(host.IsFrameBuffer, host) == false and not directRender then return false end
        if txRead(host.GetFlattensRenderLayers, host) == false and not directRender then return false end
        return true
    end

    local function installAlphaGuard()
        if not txWidget(portrait) then return end
        portrait._tx3dState = state
        if not TX3D_PORTRAIT_HOOKED then
            TX3D_PORTRAIT_HOOKED = true
            pcall(hooksecurefunc, "SetPortraitTexture", function(texture)
                local s = texture and texture._tx3dState
                if s and s.displayed then
                    pcall(texture.SetAlpha, texture, 0)
                end
            end)
        end
        if portrait._tx3dGuarded then return end
        portrait._tx3dGuarded = true
        hooksecurefunc(portrait, "SetAlpha", function(self, alpha)
            local s = self._tx3dState
            if s and s.displayed and alpha ~= 0 then
                pcall(self.SetAlpha, self, 0)
            end
        end)
    end

    local function clearModel()
        if not txWidget(model) then return end
        pcall(model.ClearModel, model)
        modelRequested = false
    end

    local function bindModel()
        local unit = token()
        if not unit then return nil end
        clearModel()
        modelRequested = true
        local ok, success = pcall(model.SetUnit, model, unit, false)
        -- 部分生物模型（宠物）在 blend=false 的调用上会直接返回 false，不能就此放弃，换默认参数再绑一次
        if not ok or success == false then
            local okRetry = pcall(model.SetUnit, model, unit)
            if not okRetry and not ok then return nil end
        end
        -- SetUnit 对生物模型（宠物 / NPC / 图腾 / 守护）常常返回 false 甚至 nil，但模型其实已经绑上；
        -- 暴雪自己的框体也只靠 OnModelLoaded 判断，拿返回值一票否决会把宠物整块判死。
        -- 这里只保证“调用没有抛错”，模型是否真就绪交给 resourcesReady / OnModelLoaded 继续等。
        pcall(model.SetPosition, model, 0, 0, 0)
        return true
    end

    local function mutePortrait()
        if not txWidget(portrait) then return false end
        pcall(portrait.SetAlpha, portrait, 0)
        if txRead(portrait.GetAlpha, portrait) == 0 then return true end
        pcall(portrait.Hide, portrait)
        return txRead(portrait.IsShown, portrait) == false
    end

    local function raiseHostAboveFrame()
        if not txWidget(host) or not txWidget(container) then return false end
        local strata = txRead(container.GetFrameStrata, container)
        pcall(host.SetFrameStrata, host, type(strata) == "string" and strata or "MEDIUM")
        local level = txRead(container.GetFrameLevel, container)
        if not txNumber(level) then level = 0 end
        pcall(host.SetFrameLevel, host, level + 6)
        hostEscalated = true
        return true
    end

    applyHostLayer = function()
        if not txWidget(host) or not txWidget(container) then return false end
        local level = txRead(container.GetFrameLevel, container)
        if not txNumber(level) then level = 0 end
        local strata = txRead(container.GetFrameStrata, container)
        if spec.onTop then
            pcall(host.SetFrameStrata, host, type(strata) == "string" and strata or "MEDIUM")
            hostBaseLevel = level + 6
            hostEscalated = true
        else
            -- 个别框体（宠物框）需要跟父框同层，否则模型会被同层的其它窗口压住
            local inherit = spec.hostStrata == "container" and type(strata) == "string"
            pcall(host.SetFrameStrata, host, inherit and strata or "BACKGROUND")
            hostBaseLevel = math.max(level - 1, 0)
            hostEscalated = false
        end
        pcall(host.SetFrameLevel, host, hostBaseLevel)
        local hostLevel = txRead(host.GetFrameLevel, host)
        if txNumber(hostLevel) and txWidget(model) then
            pcall(model.SetFrameLevel, model, hostLevel + 1)
        end
        return true
    end

    local function anchorHost()
        if not txWidget(host) or not txWidget(anchorRegion) then return false end
        host:ClearAllPoints()
        if spec.onTop then
            host:SetPoint("TOPLEFT", anchorRegion, "TOPLEFT",
                TX3D_TOT_INSET + TX3D_TOT_NUDGE_X, -(TX3D_TOT_INSET + TX3D_TOT_NUDGE_Y))
            host:SetPoint("BOTTOMRIGHT", anchorRegion, "BOTTOMRIGHT",
                -(TX3D_TOT_INSET - TX3D_TOT_NUDGE_X), (TX3D_TOT_INSET - TX3D_TOT_NUDGE_Y))
        else
            host:SetAllPoints(anchorRegion)
        end
        return true
    end

    local function showModel(alpha)
        state.displayed = true
        savedAlpha = alpha
        applyHostLayer()
        pcall(model.SetAlpha, model, 1)
        pcall(host.SetAlpha, host, alpha)
        if not mutePortrait() then
            raiseHostAboveFrame()
        end
    end

    local function buildHost()
        host = CreateFrame("Frame", nil, container)
        if not txWidget(host) then return false end
        host:SetAlpha(0)
        host:EnableMouse(false)
        host:Hide()

        background = host:CreateTexture(nil, "BACKGROUND", nil, 0)
        background:SetAllPoints(host)
        background:SetColorTexture(0, 0, 0, 1)

        model = CreateFrame("PlayerModel", nil, host)
        model:SetAllPoints(host)
        model:SetAlpha(0)
        model:EnableMouse(false)

        controlLayer = CreateFrame("Frame", nil, host)
        controlLayer:SetAllPoints(host)
        controlLayer:EnableMouse(false)

        control = controlLayer:CreateTexture(nil, "ARTWORK")
        control:SetAllPoints(controlLayer)
        control:SetColorTexture(1, 1, 1, 1)
        control:SetBlendMode("MOD")

        controlMask = controlLayer:CreateMaskTexture()
        controlMask:SetAllPoints(host)
        control:AddMaskTexture(controlMask)

        resourceRegions = { controlMask, control, background }

        model:SetScript("OnModelLoaded", function()
            if not submitting then
                cameraReady = false
                stage(combatMode)
            end
        end)
        model:SetScript("OnHide", function()
            accepted = false
            fallback()
        end)

        installAlphaGuard()
        return true
    end

    local function teardown()
        stopWaiting()
        releaseNative()
        if txWidget(host) then host:Hide() end
        if txWidget(model) then pcall(model.ClearModel, model) end
        host, model, controlLayer, control, controlMask, background = nil, nil, nil, nil, nil, nil
        resourceRegions = nil
        owner, container, portrait, nativeMask = nil, nil, nil, nil
        rendererReady, cameraReady, modelRequested = false, false, false
        directRender = false
        boundGUID, savedAlpha = nil, nil
    end

    local function configure()
        if txInCombat() then return false end
        if suspended or not Is3DPortraitEnabled() then return false end
        local frame = spec.frame()
        if not txWidget(frame) then return false, "layout" end
        local resolvedContainer, resolvedPortrait, resolvedMask = ResolvePortraitWidgets(spec, frame)
        if not resolvedPortrait then return false, "layout" end
        resolvedContainer = resolvedContainer or frame
        if owner and (owner ~= frame or container ~= resolvedContainer
            or portrait ~= resolvedPortrait) then
            teardown()
            return false, "rebuild"
        end
        owner, container, portrait, nativeMask =
            frame, resolvedContainer, resolvedPortrait, resolvedMask

        local anchor, maskAtlas, texcoord = portrait, spec.maskAtlas, nil
        if txWidget(nativeMask) then
            local atlas = txRead(nativeMask.GetAtlas, nativeMask)
            if type(atlas) == "string" and atlas ~= "" then
                local ok, ulX, ulY, llX, llY, urX, urY, lrX, lrY =
                    pcall(nativeMask.GetTexCoord, nativeMask)
                if ok and txNumber(ulX) and txNumber(lrY) then
                    anchor, maskAtlas = nativeMask, atlas
                    texcoord = { ulX, ulY, llX, llY, urX, urY, lrX, lrY }
                end
            end
        end

        local width = txRead(anchor.GetWidth, anchor)
        local height = txRead(anchor.GetHeight, anchor)
        if not txNumber(width) or not txNumber(height) or width <= 0 or height <= 0 then
            anchor, texcoord = portrait, nil
            width = txRead(portrait.GetWidth, portrait)
            height = txRead(portrait.GetHeight, portrait)
        end
        if not txNumber(width) or not txNumber(height) or width <= 0 or height <= 0 then
            return false, "layout"
        end

        if not host then
            if not buildHost() then setupFailed = true; return false end
        end

        if not rendererReady then
            local okFlatten = pcall(host.SetFlattensRenderLayers, host, true)
            local okBuffer = pcall(host.SetIsFrameBuffer, host, true)
            local check = txRead(host.IsFrameBuffer, host)
            rendererReady = okFlatten and okBuffer and (check == nil or check == true)
            if not rendererReady then
                pcall(host.SetIsFrameBuffer, host, false)
                pcall(host.SetFlattensRenderLayers, host, false)
                directRender = true
                rendererReady = true
            end
        end

        -- 几何量必须提前算好：宠物框 / 目标的目标 / 焦点的目标 常常是战斗中才第一次出现，
        -- 那时不能再 configure，所以这里只校验 3D 开关，不要求单位存在或框体可见
        if suspended or not Is3DPortraitEnabled() then return false end

        host:ClearAllPoints()
        if not applyHostLayer() then return false, "layout" end
        host:SetSize(width, height)
        anchorRegion = anchor
        anchorHost()
        model:ClearAllPoints()
        model:SetAllPoints(host)
        model:SetFrameLevel(host:GetFrameLevel() + 1)
        pcall(model.SetModelDrawLayer, model, "ARTWORK")

        if directRender then
            controlLayer:Hide()
            model:ClearAllPoints()
            model:SetPoint("TOP", host, "TOP", 0, -height * 0.125)
            model:SetSize(width * 0.66, height * 0.825)
            background:SetAtlas(maskAtlas)
            if texcoord then
                pcall(background.SetTexCoord, background,
                    texcoord[1], texcoord[2], texcoord[3], texcoord[4],
                    texcoord[5], texcoord[6], texcoord[7], texcoord[8])
            end
            pcall(background.SetVertexColor, background, 0, 0, 0, 1)
        else
            controlLayer:Show()
            controlLayer:SetAllPoints(host)
            controlLayer:SetFrameLevel(host:GetFrameLevel() + 2)
            controlMask:SetAllPoints(host)
            controlMask:SetAtlas(maskAtlas)
            local applied = txRead(controlMask.GetAtlas, controlMask)
            if applied ~= nil and applied ~= maskAtlas then return false end
            if texcoord then
                pcall(controlMask.SetTexCoord, controlMask,
                    texcoord[1], texcoord[2], texcoord[3], texcoord[4],
                    texcoord[5], texcoord[6], texcoord[7], texcoord[8])
            end
        end
        if spec.onTop then
            background:SetAtlas(maskAtlas)
            if texcoord then
                pcall(background.SetTexCoord, background,
                    texcoord[1], texcoord[2], texcoord[3], texcoord[4],
                    texcoord[5], texcoord[6], texcoord[7], texcoord[8])
            end
            pcall(background.SetVertexColor, background, 0, 0, 0, 1)
        end
        host:Show()
        return true
    end

    retryLayout = function()
        if setupFailed or txInCombat() or layoutRetries >= TX3D_MAX_LAYOUT_RETRIES then return end
        local delay = math.min(0.1 * 2 ^ layoutRetries, 2)
        layoutRetries = layoutRetries + 1
        defer(delay, function() refresh() end)
    end

    local function retainDisplayed()
        if savedAlpha == nil or pending or not accepted or not cameraReady then return false end
        if not txWidget(host) or not txWidget(model) then return false end
        if not eligible() or not sameIdentity() then return false end
        if not resourcesReady() then return false end
        local alpha = txRead(host.GetAlpha, host)
        if not txNumber(alpha) or alpha <= 0 then return false end
        if txRead(model.GetAlpha, model) ~= 1 then return false end
        if spec.onTop then
            mutePortrait()
            return true
        end
        if txRead(portrait.GetAlpha, portrait) == 0 then return true end
        return pcall(portrait.SetAlpha, portrait, 0)
    end

    local function retainOrFallback()
        if not retainDisplayed() then
            accepted = false
            fallback()
        end
    end

    stage = function(combatOK)
        if not events then return end
        combatMode = combatOK and true or false
        if txInCombat() and not combatOK then retainOrFallback(); return end
        if not accepted or not txWidget(model) or not sameIdentity() then
            accepted = false
            fallback()
            return
        end
        local allowed, reason = eligible()
        if not allowed then
            accepted = false
            fallback()
            if reason == "layout" then retryLayout() end
            return
        end
        if pending then return end
        fallback()
        pending = true
        cameraReady = false
        local elapsed, stable, frames = 0, 0, 0
        events:SetScript("OnUpdate", function(_, dt)
            if not txNumber(dt) or dt < 0 or (txInCombat() and not combatOK)
               or not accepted or not sameIdentity() then
                accepted = false
                fallback()
                return
            end
            local ok, reason = eligible()
            if not ok then
                accepted = false
                fallback()
                if reason == "layout" then retryLayout() end
                return
            end
            elapsed = elapsed + dt
            local ready, stateName = resourcesReady()
            if not ready then
                stable, frames, cameraReady = 0, 0, false
                if elapsed >= TX3D_FAST_WAIT_SECONDS then
                    fallback()
                    if stateName == "loading" then
                        waitForResources(0.5)
                    else
                        accepted = false
                    end
                end
                return
            end
            if not cameraReady then
                if not pcall(model.SetPortraitZoom, model, TX3D_PORTRAIT_ZOOM) then
                    -- 生物类模型不一定支持头像特写镜头：退默认镜头继续跑，别因为这一步整块放弃 3D
                    pcall(model.SetPortraitZoom, model, 0)
                end
                if not pcall(model.SetAlpha, model, 1) then
                    accepted = false; fallback(); return
                end
                cameraReady = true
                stable, frames = 0, 0
                return
            end
            stable, frames = stable + dt, frames + 1
            if stable < TX3D_SETTLE_SECONDS or frames < 2 then return end
            local alpha = txRead(portrait.GetAlpha, portrait)
            if not txNumber(alpha) or alpha <= 0 then
                accepted = false; fallback(); return
            end
            local okShow = pcall(showModel, alpha)
            stopWaiting()
            if not okShow then
                accepted = false
                fallback()
            end
        end)
    end

    waitForResources = function(delay)
        defer(delay, function()
            if txInCombat() or not accepted or not txWidget(model) or not sameIdentity() then
                accepted = false; fallback(); return
            end
            local allowed, reason = eligible()
            if not allowed then
                accepted = false
                fallback()
                if reason == "layout" then retryLayout() end
                return
            end
            local ready, stateName = resourcesReady()
            if ready then
                stage()
            elseif stateName == "loading" then
                waitForResources(math.min(delay * 2, TX3D_SLOW_WAIT_SECONDS))
            else
                accepted = false
                fallback()
            end
        end)
    end

    local function queue()
        if queued or configuring or suspended or not Is3DPortraitEnabled() then return end
        queued = true
        local epoch = generation
        C_Timer.After(0, function()
            if epoch ~= generation then return end
            queued = false
            if not suspended and Is3DPortraitEnabled() then refresh() end
        end)
    end

    refresh = function()
        if not events then return end
        -- 宠物框 / 目标的目标 / 焦点的目标 常常是在战斗中才第一次出现，
        -- 而框体布局不能在战斗中改（configure 会直接拒绝执行），
        -- 所以脱战期间只要还没建过渲染层就先把 host 建好，战斗中只走 tryCombatRebind 显示
        if not txInCombat() and not host then
            configuring = true
            pcall(configure)
            configuring = false
        end
        if txInCombat() then
            if savedAlpha ~= nil and sameIdentity() and retainDisplayed() then return end
            accepted = false
            fallback()
            tryCombatRebind()
            return
        end
        if savedAlpha ~= nil and token() and sameIdentity() and not suspended
           and Is3DPortraitEnabled() and retainDisplayed() then
            return
        end
        accepted = false
        fallback()
        if setupFailed or suspended or not Is3DPortraitEnabled() then return end
        local unit = token()
        if not unit then return end
        if unit ~= "player" and txRead(UnitExists, unit) ~= true then
            if modelRequested then
                clearModel()
                boundGUID = nil
            end
            return
        end
        configuring = true
        local ok, ready, reason = pcall(configure)
        configuring = false
        if not ok then
            setupFailed = true
            return
        end
        if not ready then
            if reason == "layout" or reason == "rebuild" then retryLayout() end
            return
        end
        if not txWidget(model) then return end
        if not eligible() then return end
        layoutRetries = 0
        boundGUID = unit ~= "player" and guidOf(unit) or nil
        submitting = true
        local bound = bindModel()
        submitting = false
        if bound == false then
            accepted = false
            fallback()
            if bindingRetries < TX3D_BINDING_RETRIES then
                local delay = 0.5 * 2 ^ bindingRetries
                bindingRetries = bindingRetries + 1
                defer(delay, function() refresh() end)
            end
            return
        end
        if bound == nil then
            accepted = false
            fallback()
            return
        end
        bindingRetries = 0
        accepted = true
        stage()
    end

    tryCombatRebind = function()
        if setupFailed or suspended then return false end
        if not events or not txWidget(host) or not txWidget(model) then return false end
        if not Is3DPortraitEnabled() or not eligible() then return false end
        local unit = token()
        if not unit then return false end
        if unit ~= "player" and txRead(UnitExists, unit) ~= true then return false end
        local guid = unit ~= "player" and guidOf(unit) or nil
        submitting = true
        local bound = bindModel()
        submitting = false
        if bound == nil or bound == false then
            accepted = false
            return false
        end
        boundGUID = guid
        accepted = true
        stage(true)
        return true
    end

    local unitEvents = {
        UNIT_MODEL_CHANGED = true, UNIT_PORTRAIT_UPDATE = true,
        UNIT_ENTERED_VEHICLE = true, UNIT_EXITED_VEHICLE = true,
        UNIT_FLAGS = true,
    }
    local globalEvents = {
        "PLAYER_ENTERING_WORLD", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED",
        "UI_SCALE_CHANGED", "DISPLAY_SIZE_CHANGED", "EDIT_MODE_LAYOUTS_UPDATED",
        "CVAR_UPDATE", "ADDON_LOADED", "ADDON_RESTRICTION_STATE_CHANGED",
        "PLAYER_EQUIPMENT_CHANGED",
    }
    local invalidates = {
        PLAYER_TARGET_CHANGED = true, UNIT_MODEL_CHANGED = true, UNIT_PORTRAIT_UPDATE = true,
        UNIT_ENTERED_VEHICLE = true, UNIT_EXITED_VEHICLE = true,
        PLAYER_EQUIPMENT_CHANGED = true, UPDATE_SHAPESHIFT_FORM = true, BARBER_SHOP_CLOSE = true,
    }

    local function onEvent(_, event, value)
        if not Is3DPortraitEnabled() then disable(); return end
        if suspended then return end
        if event == "PLAYER_REGEN_DISABLED" then
            retainOrFallback()
            return
        end
        if unitEvents[event] then
            if not txPublic(value) then
                accepted = false; fallback(); return
            end
            if value ~= token() then return end
        elseif event == "CVAR_UPDATE" then
            if not txPublic(value) or type(value) ~= "string" then return end
            local key = value:lower()
            if key ~= "replacemyplayerportrait" and key ~= "replaceotherplayerportraits"
               and key ~= "replaceotherplayerportrait" then
                return
            end
            accepted = false
            fallback()
            layoutRetries = 0
            queue()
            return
        elseif event == "ADDON_LOADED" then
            if value ~= "Blizzard_UnitFrame" then return end
        end

        if txInCombat() then
            if invalidates[event] then
                accepted = false
                fallback()
                tryCombatRebind()
            else
                retainOrFallback()
            end
            return
        end
        if invalidates[event] or event == "UNIT_CLASSIFICATION_CHANGED"
           or event == "ADDON_RESTRICTION_STATE_CHANGED" then
            accepted = false
            fallback()
        end
        layoutRetries, bindingRetries = 0, 0
        queue()
    end

    disable = function()
        generation = generation + 1
        queued, accepted = false, false
        layoutRetries, bindingRetries = 0, 0
        fallback()
        if events then events:UnregisterAllEvents() end
        if txWidget(host) then
            host:Hide()
            if txWidget(model) and not txInCombat() then
                model:Hide()
                clearModel()
                boundGUID = nil
            end
        end
        if savedAlpha ~= nil and events then
            events:RegisterEvent("PLAYER_REGEN_ENABLED")
        end
    end

    local function apply()
        if not Is3DPortraitEnabled() then disable(); return end
        if not events then
            events = CreateFrame("Frame")
            events:SetScript("OnEvent", onEvent)
        end
        for e in pairs(unitEvents) do events:RegisterEvent(e) end
        for _, e in ipairs(globalEvents) do events:RegisterEvent(e) end
        for _, e in ipairs(spec.events or TX3D_EMPTY_EVENTS) do events:RegisterEvent(e) end
        queue()
    end

    local controller = {}
    controller.apply = apply
    controller.refresh = function() queue() end

    controller.reset = function()
        setupFailed = false
        rendererReady = false
        directRender = false
        layoutRetries, bindingRetries = 0, 0
    end

    controller.suspend = function(flag)
        if flag == suspended then return end
        suspended = flag
        if flag then
            accepted = false
            fallback()
        elseif Is3DPortraitEnabled() then
            queue()
        end
    end

    controller.isOccluded = function()
        local region = host
        if not region or not region:IsShown() then region = portrait end
        if not region then return false end
        local hl, hb, hw, hh = GetFrameScreenRect(region)
        if not hl then return false end
        for _, name in ipairs(TX3D_OVERLAY_FRAMES) do
            local win = _G[name]
            if win and win:IsShown() then
                local wl, wb, ww, wh = GetFrameScreenRect(win)
                if wl and RectsOverlap(hl, hb, hw, hh, wl, wb, ww, wh) then
                    return true
                end
            end
        end
        return false
    end

    controller.hasDisplay = function()
        return savedAlpha ~= nil
    end

    controller.shutdown = function()
        setupFailed = true
        disable()
        releaseNative()
        if txWidget(host) then
            host:SetAlpha(0)
            host:Hide()
        end
        if txWidget(model) then
            model:SetAlpha(0)
            pcall(model.ClearModel, model)
        end
        if txWidget(portrait) then
            if portrait._tx3dState == state then portrait._tx3dState = nil end
            local alpha = txRead(portrait.GetAlpha, portrait)
            if alpha == 0 then pcall(portrait.SetAlpha, portrait, 1) end
        end
        if events then
            events:UnregisterAllEvents()
            events:SetScript("OnUpdate", nil)
        end
    end

    return controller
end

local function RegisterUnit(key)
    local controller = TX3D_UNITS[key]
    if controller then return controller end
    controller = CreatePortraitUnit(TX3D_SPEC[key])
    TX3D_UNITS[key] = controller
    TX3D_ALL[#TX3D_ALL + 1] = controller
    return controller
end

local function HookToTFrameRefresh(parentFrame, parentName, key)
    local frame = GetToTFrame(parentFrame, parentName)
    if not frame or frame._tx3dTotHooked then return end
    frame._tx3dTotHooked = true
    local function resync()
        local api = _G.LNuiTx3D
        local units = api and api.Units
        local controller = units and units[key]
        if controller then controller.apply() end
    end
    frame:HookScript("OnShow", resync)
    frame:HookScript("OnHide", resync)
end

-- 宠物框：只在 PetFrame 真正存在时才注册，避免框体没加载出来就把控制器判成 layout 失败
-- PetFrame 由 Blizzard_UnitFrame 创建，正常都比本插件早；万一晚到，由 Init3DPortraits 里的补注册兜住
local function EnsurePetPortrait()
    if not txWidget(PetFrame) then return false end
    if TX3D_UNITS.pet then return true end
    local controller = RegisterUnit("pet")
    if not PetFrame._tx3dPetRefreshHooked then
        PetFrame._tx3dPetRefreshHooked = true
        local function resync()
            local c = TX3D_UNITS.pet
            if c then c.apply() end
        end
        PetFrame:HookScript("OnShow", resync)
        PetFrame:HookScript("OnHide", resync)
    end
    if controller and controller.reset then controller.reset() end
    return true
end

local function InitPetPortraitWithRetry(attempt)
    attempt = attempt or 0
    if EnsurePetPortrait() then
        local controller = TX3D_UNITS.pet
        if controller then controller.apply() end
        return
    end
    -- PetFrame 由暴雪 UI 创建，偶发晚于本插件；多补几次，避免只等一次就放弃
    if attempt < 8 then
        C_Timer.After(0.25, function()
            InitPetPortraitWithRetry(attempt + 1)
        end)
    end
end

local function Init3DPortraits()
    RegisterUnit("player")
    RegisterUnit("target")
    RegisterUnit("focus")
    RegisterUnit("targettarget")
    RegisterUnit("focustarget")
    InitPetPortraitWithRetry()
    HookToTFrameRefresh(TargetFrame, "TargetFrame", "targettarget")
    HookToTFrameRefresh(FocusFrame, "FocusFrame", "focustarget")
    for _, controller in ipairs(TX3D_ALL) do
        if controller.reset then controller.reset() end
        controller.apply()
    end
end

local function Refresh3DUnit(key)
    local controller = TX3D_UNITS[key]
    if controller then controller.apply() end
end

local function CollectPartyFrames()
    local frames = {}
    if PartyFrame and PartyFrame.PartyMemberFramePool then
        local ok = pcall(function()
            for frame in PartyFrame.PartyMemberFramePool:EnumerateActive() do
                if frame then frames[#frames + 1] = frame end
            end
        end)
        if ok and #frames > 0 then return frames end
    end
    for i = 1, 5 do
        local f = _G["PartyMemberFrame" .. i]
        if f then frames[#frames + 1] = f end
    end
    return frames
end

local function RefreshParty3DPortraits()
    if not PartyFrame then return end
    local frames = CollectPartyFrames()
    local active, needRetry = {}, false
    for _, frame in ipairs(frames) do
        active[frame] = true
        local unit = frame.unit
        if type(unit) == "string" and unit:match("^party%d$") then
            local controller = TX3D_PARTY[frame]
            if controller then
                controller.apply()
            elseif txRead(frame.IsVisible, frame) == true then
                controller = CreatePortraitUnit({
                    suffix = "Party",
                    unit = function() return frame.unit end,
                    frame = function() return frame end,
                    containers = {},
                    portraits = {},
                    masks = {},
                    maskAtlas = "CircleMask",
                    events = { "GROUP_ROSTER_UPDATE", "PARTY_MEMBER_ENABLE" },
                })
                TX3D_PARTY[frame] = controller
                TX3D_ALL[#TX3D_ALL + 1] = controller
                controller.apply()
            else
                needRetry = true
            end
        else
            needRetry = true
        end
    end

    if #frames > 0 then
        for frame, controller in pairs(TX3D_PARTY) do
            if not active[frame] then
                TX3D_PARTY[frame] = nil
                for i = #TX3D_ALL, 1, -1 do
                    if TX3D_ALL[i] == controller then table.remove(TX3D_ALL, i) end
                end
                if controller.shutdown then pcall(controller.shutdown) end
            end
        end
    end

    if needRetry and TX3D_PARTY_RETRY < 6 then
        TX3D_PARTY_RETRY = TX3D_PARTY_RETRY + 1
        C_Timer.After(0.25, RefreshParty3DPortraits)
    elseif not needRetry then
        TX3D_PARTY_RETRY = 0
    end
end

local function RefreshAll3DPortraits()
    for _, controller in ipairs(TX3D_ALL) do
        controller.apply()
    end
    RefreshParty3DPortraits()
end

local TX3D_OCCLUSION_TICKER

local function AnyOverlayShown()
    for _, name in ipairs(TX3D_OVERLAY_FRAMES) do
        local win = _G[name]
        if win and win:IsShown() then return true end
    end
    return false
end

local function RefreshAll3DOcclusion()
    local overlaysShown = AnyOverlayShown()
    for _, controller in ipairs(TX3D_ALL) do
        if controller.hasDisplay() then
            if overlaysShown and controller.isOccluded() then
                controller.suspend(true)
            end
        elseif not overlaysShown then
            controller.suspend(false)
        end
    end
end

local function HookOverlayWindows()
    for _, name in ipairs(TX3D_OVERLAY_FRAMES) do
        local win = _G[name]
        if win and not win._tx3dOverlayHooked then
            win._tx3dOverlayHooked = true
            win:HookScript("OnShow", RefreshAll3DOcclusion)
            win:HookScript("OnHide", RefreshAll3DOcclusion)
            win:HookScript("OnSizeChanged", RefreshAll3DOcclusion)
        end
    end
end

local function Init3DOcclusion()
    HookOverlayWindows()
    if not TX3D_OCCLUSION_TICKER then
        TX3D_OCCLUSION_TICKER = C_Timer.NewTicker(0.5, function()
            HookOverlayWindows()
            RefreshAll3DOcclusion()
        end)
    end
end

_G.LNuiTx3D = {
    Units = TX3D_UNITS,
    Shutdown = function()
        if TX3D_OCCLUSION_TICKER then
            pcall(TX3D_OCCLUSION_TICKER.Cancel, TX3D_OCCLUSION_TICKER)
            TX3D_OCCLUSION_TICKER = nil
        end
        for _, controller in ipairs(TX3D_ALL) do
            if controller.shutdown then pcall(controller.shutdown) end
        end
        for k in pairs(TX3D_UNITS) do TX3D_UNITS[k] = nil end
        for k in pairs(TX3D_PARTY) do TX3D_PARTY[k] = nil end
        for i = #TX3D_ALL, 1, -1 do TX3D_ALL[i] = nil end
    end,
}

if previousInstance then
    pcall(Init3DPortraits)
    pcall(Init3DOcclusion)
end

-- 主事件处理框架

local mainFrame = CreateFrame("Frame")
mainFrame:RegisterEvent("PLAYER_LOGIN")
mainFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
mainFrame:RegisterEvent("PLAYER_FOCUS_CHANGED")
mainFrame:RegisterEvent("UNIT_HEALTH")
mainFrame:RegisterEvent("UNIT_MAXHEALTH")
mainFrame:RegisterEvent("UNIT_FACTION")
mainFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
mainFrame:RegisterEvent("PARTY_MEMBER_ENABLE")
mainFrame:RegisterEvent("UNIT_NAME_UPDATE")
mainFrame:RegisterEvent("PLAYER_ENTERING_WORLD")

mainFrame:SetScript("OnEvent", function(self, event, ...)
    local unit = ...

    if event == "PLAYER_LOGIN" then
        Init3DPortraits()
        Init3DOcclusion()
        AddTradeIconToTargetFrame()

        if TargetFrame then
            local bgFrame = CreateFrame("Frame", nil, TargetFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBar)
            targetBackgroundTexture = bgFrame:CreateTexture(nil, "BACKGROUND")
            bgFrame:SetAllPoints(TargetFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBar.HealthBarTexture)
            targetBackgroundTexture:SetAllPoints(bgFrame)
            targetBackgroundTexture:SetColorTexture(1, 1, 1, 1)
            bgFrame:SetFrameLevel(TargetFrame:GetFrameLevel()-1)
        end

        C_Timer.After(1, function()
            ColorUnitHealthBar("player")
            if UnitExists("target") then ColorUnitHealthBar("target") end
            if UnitExists("focus") then ColorUnitHealthBar("focus") end
            if UnitExists("targettarget") then ColorUnitHealthBar("targettarget") end
            for i = 1, 5 do
                if UnitExists("party"..i) then
                    ColorUnitHealthBar("party"..i)
                end
            end
            HookPartyFrames()
            SetupPartyFrameText()

            ApplyFontToAllFrames()
            RefreshAll3DPortraits()
        end)

    elseif event == "PLAYER_TARGET_CHANGED" then
        ColorUnitHealthBar("target")
        ColorUnitHealthBar("targettarget")
        Refresh3DUnit("target")
        Refresh3DUnit("targettarget")
        local targetHealth = GetTargetHealthBar()
        local targetMana = GetTargetManaBar()
        if targetHealth then SetStatusBarTextFont(targetHealth) end
        if targetMana then SetStatusBarTextFont(targetMana) end
        local totBar = GetTargetTargetHealthBar()
        if totBar then SetStatusBarTextFont(totBar) end

    elseif event == "PLAYER_FOCUS_CHANGED" then
        ColorUnitHealthBar("focus")
        local focusHealth = GetFocusHealthBar()
        local focusMana = GetFocusManaBar()
        if focusHealth then SetStatusBarTextFont(focusHealth) end
        if focusMana then SetStatusBarTextFont(focusMana) end
        Refresh3DUnit("focus")
        Refresh3DUnit("focustarget")

    elseif event == "GROUP_ROSTER_UPDATE" or event == "PARTY_MEMBER_ENABLE" then
        C_Timer.After(0.3, function()
            for i = 1, 5 do
                local pUnit = "party"..i
                if UnitExists(pUnit) then
                    ColorUnitHealthBar(pUnit)
                end
            end
            HookPartyFrames()
            SetupPartyFrameText()

            RefreshParty3DPortraits()
            Refresh3DUnit("targettarget")
            Refresh3DUnit("focustarget")
        end)

    elseif event == "UNIT_NAME_UPDATE" then
        if unit and unit:match("^party%d$") then
            ColorUnitHealthBar(unit)
        end

    elseif event == "UNIT_FACTION" then
        if unit == "target" or unit == "focus" or unit == "targettarget" or (unit and unit:match("^party%d$")) then
            ColorUnitHealthBar(unit)
        end

    elseif (event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH") then
        if unit == "player" or unit == "target" or unit == "focus" or unit == "targettarget" then
            local bar
            if unit == "player" then
                bar = PlayerFrame.healthbar
            elseif unit == "target" then
                bar = TargetFrame.healthbar
            elseif unit == "focus" then
                bar = FocusFrame.healthbar
            elseif unit == "targettarget" then
                bar = GetTargetTargetHealthBar()
            end

            if bar and bar.TextString then
                local currentText = GetSafeText(bar.TextString)
                if currentText ~= nil then
                    if currentText == "" and TextStatusBar_UpdateTextString then
                        pcall(TextStatusBar_UpdateTextString, bar)
                    end
                end
            end

            ColorUnitHealthBar(unit)
        end

        if unit and unit:match("^party%d$") then
            ColorUnitHealthBar(unit)
        end

    elseif event == "PLAYER_ENTERING_WORLD" then
        C_Timer.After(1.5, function()
            Init3DPortraits()
            RefreshAll3DPortraits()
            Init3DOcclusion()
            RefreshAll3DOcclusion()

            if TargetFrame and TargetFrame.icon then
                if IsInPVPInstance() then
                    TargetFrame.icon:Hide()
                else
                    if UnitExists("target") and UnitIsPlayer("target") then
                        local classID = select(3, UnitClass("target"))
                        local coord = classID and GetClassIconCoordsByID()[classID]
                        if coord then
                            TargetFrame.icon.tex:SetTexCoord(unpack(coord))
                            TargetFrame.icon:Show()
                        end
                    end
                end
            end
        end)
    end
end)

if TargetFrame then
    TargetFrame:HookScript("OnShow", function()
        ColorUnitHealthBar("target")
        Refresh3DUnit("target")
    end)
end

if FocusFrame then
    FocusFrame:HookScript("OnShow", function()
        ColorUnitHealthBar("focus")
    end)
end

C_Timer.After(1.5, HookToTFrame)

HookMouseEvents(PlayerFrame)
HookMouseEvents(TargetFrame)
HookMouseEvents(FocusFrame)

-- 血量/能量文字格式化（万/亿简写）
-- 单位 = significandDivisor × fractionDivisor（万 = 1e4，亿 = 1e8）
-- 小数位 = log10(fractionDivisor)：1 = 0 位，10 = 1 位，100 = 2 位
local numberFormatConfig = CreateAbbreviateConfig({
    {
        breakpoint = 1e10,--123.46亿
        abbreviation = LOCALE_zhCN and "亿" or "億",
        significandDivisor = 1e6,
        fractionDivisor = 100,
        abbreviationIsGlobal = false
    },
    {
        breakpoint = 1e9,--12.35亿
        abbreviation = LOCALE_zhCN and "亿" or "億",
        significandDivisor = 1e6,
        fractionDivisor = 100,
        abbreviationIsGlobal = false
    },
    {
        breakpoint = 1e8,--1.23亿
        abbreviation = LOCALE_zhCN and "亿" or "億",
        significandDivisor = 1e6,
        fractionDivisor = 100,
        abbreviationIsGlobal = false
    },
    {
        breakpoint = 1e7,--1234.57万
        abbreviation = LOCALE_zhCN and "万" or "萬",
        significandDivisor = 1e2,
        fractionDivisor = 100,
        abbreviationIsGlobal = false
    },
    {
        breakpoint = 1e4,--1.23万
        abbreviation = LOCALE_zhCN and "万" or "萬",
        significandDivisor = 1e2,
        fractionDivisor = 100,
        abbreviationIsGlobal = false
    },
    {
        breakpoint = 1,
        abbreviation = "",
        significandDivisor = 1,
        fractionDivisor = 1,
        abbreviationIsGlobal = false
    },
})

local numberAbbrevOptions = {config = numberFormatConfig}

local function FormatHealthValue(current, max)
    if not current or not max then return nil end
    local success1, currentStr = pcall(AbbreviateNumbers, current, numberAbbrevOptions)
    local success2, maxStr = pcall(AbbreviateNumbers, max, numberAbbrevOptions)
    if success1 and success2 then
        return currentStr .. "/" .. maxStr
    end
    return nil
end

local function FormatCurrentValue(current)
    if not current then return nil end
    local success, currentStr = pcall(AbbreviateNumbers, current, numberAbbrevOptions)
    return success and currentStr or tostring(current)
end

local function GetDisplayMode()
    return C_CVar.GetCVar("statusTextDisplay") or "NUMERIC"
end

local function GetHealthValues(unit)
    if not unit then return nil, nil end
    local current = UnitHealth(unit)
    local max = UnitHealthMax(unit)
    if type(current) == "number" and type(max) == "number" then
        return current, max
    end
    return nil, nil
end

local function GetPowerValues(unit)
    if not unit then return nil, nil, nil end
    local powerType = UnitPowerType(unit)
    local current = UnitPower(unit, powerType)
    local max = UnitPowerMax(unit, powerType)
    if type(current) == "number" and type(max) == "number" then
        return current, max, powerType
    end
    return nil, nil, powerType
end

local function GetPartyHealthPercent(statusBar, unit)
    local current, max = GetHealthValues(unit)
    local ok, percent = pcall(function()
        if not current or not max then return nil end
        if max <= 0 then return nil end
        return math.floor(current / max * 100 + 0.5)
    end)
    if ok and percent then return percent end
    if statusBar then
        ok, percent = pcall(function()
            local minV, maxV = statusBar:GetMinMaxValues()
            local value = statusBar:GetValue()
            if not minV or not maxV or not value then return nil end
            if maxV <= minV then return nil end
            return math.floor((value - minV) / (maxV - minV) * 100 + 0.5)
        end)
        if ok and percent then return percent end
    end
    return nil
end

local function UpdateHealthText(statusBar)
    if not statusBar or not statusBar.unit then return end
    local unit = statusBar.unit
    if UnitIsDead(unit) or UnitIsGhost(unit) then
        if statusBar.TextString then statusBar.TextString:SetText("") end
        if statusBar.RightText then statusBar.RightText:SetText("") end
        return
    end
    if statusBar._touxiangIsParty or (unit and unit:match("^party%d$")) then
        local percent = GetPartyHealthPercent(statusBar, unit)
        if percent then
            if statusBar.TextString then statusBar.TextString:SetText(percent .. "%") end
            if statusBar.RightText then statusBar.RightText:SetText("") end
        else
            if statusBar.TextString then statusBar.TextString:SetText("") end
            if statusBar.RightText then statusBar.RightText:SetText("") end
        end
        return
    end
    local mode = GetDisplayMode()
    if mode == "PERCENT" then return end
    local current, max = GetHealthValues(unit)
    if not current or not max then return end
    if mode == "BOTH" then
        local formattedCurrent = FormatCurrentValue(current)
        if statusBar.RightText then
            statusBar.RightText:SetText(formattedCurrent)
        end
    else
        local formattedValue = FormatHealthValue(current, max)
        if formattedValue then
            if statusBar.TextString then
                statusBar.TextString:SetText(formattedValue)
            end
            if statusBar.RightText then
                statusBar.RightText:SetText(formattedValue)
            end
        end
    end
end

local function UpdatePowerText(statusBar)
    if not statusBar or not statusBar.unit then return end
    local unit = statusBar.unit
    if statusBar._touxiangIsParty or (unit and unit:match("^party%d$")) then
        if statusBar.TextString then statusBar.TextString:SetText("") end
        if statusBar.RightText then statusBar.RightText:SetText("") end
        if statusBar.LeftText then statusBar.LeftText:SetText("") end
        return
    end
    local mode = GetDisplayMode()
    if mode == "PERCENT" then return end
    local current, max, powerType = GetPowerValues(unit)
    if not current then return end
    local isMana = (powerType == 0)
    if mode == "BOTH" then
        if statusBar.RightText then
            local formattedCurrent = FormatCurrentValue(current)
            statusBar.RightText:SetText(formattedCurrent)
        end
        if statusBar.TextString then
            local text = GetSafeText(statusBar.TextString)
            if text and not text:find("%%") then
                local formattedCurrent = FormatCurrentValue(current)
                statusBar.TextString:SetText(formattedCurrent)
            end
        end
    else
        if isMana then
            local formattedValue = FormatHealthValue(current, max)
            local displayText = formattedValue or tostring(current)
            if statusBar.TextString then
                statusBar.TextString:SetText(displayText)
            end
            if statusBar.RightText then
                statusBar.RightText:SetText(displayText)
            end
        else
            local formattedCurrent = FormatCurrentValue(current)
            if statusBar.TextString then
                statusBar.TextString:SetText(formattedCurrent)
            end
            if statusBar.RightText then
                statusBar.RightText:SetText("")
            end
        end
    end
end

local function HookHealthBar(statusBar, unit)
    if not statusBar or statusBar._touxiangshuzhi_hooked then return end
    statusBar._touxiangshuzhi_hooked = true
    if not statusBar.unit and unit then
        statusBar.unit = unit
    end
    SetStatusBarTextFont(statusBar)
    statusBar:HookScript("OnUpdate", function(self)
        UpdateHealthText(self)
    end)
end

local function HookPowerBar(statusBar, unit)
    if not statusBar or statusBar._touxiangpower_hooked then return end
    statusBar._touxiangpower_hooked = true
    if not statusBar.unit and unit then
        statusBar.unit = unit
    end
    SetStatusBarTextFont(statusBar)
    statusBar:HookScript("OnUpdate", function(self)
        UpdatePowerText(self)
    end)
end

-- === 小队框架文字显示设置 ===
SetupPartyFrameText = function()
    local frames = {}
    if PartyFrame and PartyFrame.PartyMemberFramePool then
        for frame in PartyFrame.PartyMemberFramePool:EnumerateActive() do
            frames[#frames + 1] = frame
        end
    else
        for i = 1, 5 do
            local frame = _G["PartyMemberFrame"..i]
            if frame then frames[#frames + 1] = frame end
        end
    end
    for _, frame in ipairs(frames) do
        local unit = frame.unit
        if unit and unit:match("^party%d$") then
            local healthBar = frame.HealthBar or frame.healthbar
            local manaBar = frame.ManaBar or frame.manabar
            if healthBar then
                healthBar._touxiangIsParty = true
                HookHealthBar(healthBar, unit)
            end
            if manaBar then
                manaBar._touxiangIsParty = true
                HookPowerBar(manaBar, unit)
            end
        end
    end
end

local function HookStatusBar(statusBar, unit)
    local name = statusBar:GetName() or ""
    if name:find("Mana") or name:find("Power") or statusBar.powerType then
        HookPowerBar(statusBar, unit)
    else
        HookHealthBar(statusBar, unit)
    end
end

local function UpdateTargetFrame()
    local healthBar = GetTargetHealthBar()
    local manaBar = GetTargetManaBar()
    if healthBar then UpdateHealthText(healthBar); SetStatusBarTextFont(healthBar) end
    if manaBar then UpdatePowerText(manaBar); SetStatusBarTextFont(manaBar) end

    local focusHealth = GetFocusHealthBar()
    local focusMana = GetFocusManaBar()
    if focusHealth then UpdateHealthText(focusHealth); SetStatusBarTextFont(focusHealth) end
    if focusMana then UpdatePowerText(focusMana); SetStatusBarTextFont(focusMana) end

    local totBar = GetTargetTargetHealthBar()
    if totBar then UpdateHealthText(totBar); SetStatusBarTextFont(totBar) end
end

if UnitFrameHealthBar_OnUpdate then
    hooksecurefunc("UnitFrameHealthBar_OnUpdate", UpdateHealthText)
end
if UnitFrameManaBar_OnUpdate then
    hooksecurefunc("UnitFrameManaBar_OnUpdate", UpdatePowerText)
end

-- === 血量/能量文字事件处理 ===
local healthTextFrame = CreateFrame("Frame")
healthTextFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
healthTextFrame:RegisterEvent("PLAYER_FOCUS_CHANGED")
healthTextFrame:RegisterEvent("PLAYER_TALENT_UPDATE")
healthTextFrame:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
healthTextFrame:RegisterEvent("UNIT_HEALTH")
healthTextFrame:RegisterEvent("UNIT_MAXHEALTH")
healthTextFrame:RegisterEvent("UNIT_POWER_UPDATE")
healthTextFrame:SetScript("OnEvent", function(self, event, unit)
    if event == "PLAYER_TARGET_CHANGED" then
        UpdateTargetFrame()
        local healthBar = GetTargetHealthBar()
        local manaBar = GetTargetManaBar()
        if healthBar then HookHealthBar(healthBar, "target") end
        if manaBar then HookPowerBar(manaBar, "target") end
        local totBar = GetTargetTargetHealthBar()
        if totBar then HookHealthBar(totBar, "targettarget") end

    elseif event == "PLAYER_FOCUS_CHANGED" then
        local healthBar = GetFocusHealthBar()
        local manaBar = GetFocusManaBar()
        if healthBar then HookHealthBar(healthBar, "focus") end
        if manaBar then HookPowerBar(manaBar, "focus") end

    elseif event == "PLAYER_TALENT_UPDATE" or event == "ACTIVE_TALENT_GROUP_CHANGED" then
        local playerManaBar = GetPlayerManaBar()
        if playerManaBar then
            HookPowerBar(playerManaBar, "player")
            UpdatePowerText(playerManaBar)
        end

    elseif event == "UNIT_HEALTH" or event == "UNIT_MAXHEALTH" or event == "UNIT_POWER_UPDATE" then
        if unit == "target" then
            local healthBar = GetTargetHealthBar()
            local manaBar = GetTargetManaBar()
            if healthBar then UpdateHealthText(healthBar) end
            if manaBar then UpdatePowerText(manaBar) end

        elseif unit == "focus" then
            local healthBar = GetFocusHealthBar()
            local manaBar = GetFocusManaBar()
            if healthBar then UpdateHealthText(healthBar) end
            if manaBar then UpdatePowerText(manaBar) end

        elseif unit == "targettarget" then
            local totBar = GetTargetTargetHealthBar()
            if totBar then UpdateHealthText(totBar) end

        elseif unit == "player" then
            if PlayerFrameHealthBar then
                UpdateHealthText(PlayerFrameHealthBar)
            end
            local playerManaBar = GetPlayerManaBar()
            if playerManaBar then
                UpdatePowerText(playerManaBar)
            end
        end
    end
end)

-- === 初始化时立即应用 ===
local initFrame = CreateFrame("Frame")
initFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
initFrame:SetScript("OnEvent", function(self, event)
    C_Timer.After(2, function()
        if PlayerFrameHealthBar then
            HookHealthBar(PlayerFrameHealthBar, "player")
        end

        local playerManaBar = GetPlayerManaBar()
        if playerManaBar then
            HookPowerBar(playerManaBar, "player")
            UpdatePowerText(playerManaBar)
        end

        UpdateTargetFrame()

        if UnitExists("target") then
            local healthBar = GetTargetHealthBar()
            local manaBar = GetTargetManaBar()
            if healthBar then HookHealthBar(healthBar, "target") end
            if manaBar then HookPowerBar(manaBar, "target") end
            local totBar = GetTargetTargetHealthBar()
            if totBar then HookHealthBar(totBar, "targettarget") end
        end

        if UnitExists("focus") then
            local healthBar = GetFocusHealthBar()
            local manaBar = GetFocusManaBar()
            if healthBar then HookHealthBar(healthBar, "focus") end
            if manaBar then HookPowerBar(manaBar, "focus") end
        end

        ApplyFontToAllFrames()
        SetupPartyFrameText()
    end)

    initFrame:UnregisterEvent("PLAYER_ENTERING_WORLD")
end)

------ 一些小修改 -------
local function IsPlayerHitNumberHidden()
    if U1GetCfgValue then
        return U1GetCfgValue("LNui", "touxiang/hidePlayerHitNumber", true) == true
    end
    return true
end

local function HookHideHitNumber(region)
    if not region or region._txHideHitNumberHooked then return end
    region._txHideHitNumberHooked = true
    hooksecurefunc(region, "Show", function(self)
        if IsPlayerHitNumberHidden() then self:Hide() end
    end)
    hooksecurefunc(region, "SetShown", function(self, shown)
        if shown and IsPlayerHitNumberHidden() then self:Hide() end
    end)
end

local hitIndicator = PlayerFrame
    and PlayerFrame.PlayerFrameContent
    and PlayerFrame.PlayerFrameContent.PlayerFrameContentMain
    and PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HitIndicator
HookHideHitNumber(hitIndicator)
HookHideHitNumber(PetHitIndicator)

if IsPlayerHitNumberHidden() then
    if hitIndicator then hitIndicator:Hide() end
    if PetHitIndicator then PetHitIndicator:Hide() end
end

-- 隐藏目标框体名字下的蓝色背景颜色
if TargetFrame and TargetFrame.TargetFrameContent and TargetFrame.TargetFrameContent.TargetFrameContentMain then
    local repColor = TargetFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor
    if repColor then
        repColor:Hide()
    end
end

-- 隐藏宠物头像血量数字
local petFrame = CreateFrame("Frame")
petFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
petFrame:RegisterEvent("CVAR_UPDATE")
petFrame:SetScript("OnEvent", function()
    C_Timer.After(0.1, function()
        local texts = {PetFrameHealthBarTextRight, PetFrameHealthBarText}
        for _, text in ipairs(texts) do
            if text and text:IsObjectType("FontString") then
                text:Hide()
                hooksecurefunc(text, "Show", function() text:Hide() end)
                hooksecurefunc(text, "SetShown", function(self, shown)
                    if shown then self:Hide() end
                end)
            end
        end
    end)
end)

end