U1PLUG["touxiang"] = function()

-- 自定义血条材质路径
local CUSTOM_STATUS_BAR_TEXTURE = "Interface\\AddOns\\LNui\\Media\\123.tga"

-- 字体设置配置
local FONT_CONFIG = {
    font = STANDARD_TEXT_FONT,
    size = 13,
    shadow = "OUTLINE"
}

-- ==========================================
-- 新增：检测是否在PVP实例中（随机战场、竞技场等）
-- ==========================================
local function IsInPVPInstance()
    local _, instanceType = IsInInstance()
    -- "pvp" = 战场（含随机战场），"arena" = 竞技场
    if instanceType == "pvp" or instanceType == "arena" then
        return true
    end
    -- 额外兼容检查（针对某些特殊PVP场景）
    if C_PvP and C_PvP.IsArena and C_PvP.IsArena() then
        return true
    end
    if C_PvP and C_PvP.IsBattleground and C_PvP.IsBattleground() then
        return true
    end
    return false
end

-- ==========================================
-- 辅助函数：获取各种框架引用
-- ==========================================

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

-- 获取"目标的目标"框架本身（用于 3D 头像宿主挂载）
-- 优先取新版结构 TargetTargetFrame，其次老版全局 TargetFrameToT，
-- 最后从血条反推其父框架
local function GetTargetTargetFrame()
    if TargetFrame then
        local contextual = TargetFrame.TargetFrameContent and
                          TargetFrame.TargetFrameContent.TargetFrameContentContextual
        if contextual and contextual.TargetTargetFrame then
            return contextual.TargetTargetFrame
        end
    end
    if TargetFrameToT then return TargetFrameToT end
    local totBar = GetTargetTargetHealthBar()
    if totBar then return totBar:GetParent() end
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

-- 前置声明：小队框架文字显示设置（定义见下方，供事件回调引用）
local SetupPartyFrameText

-- ==========================================
-- 字体设置函数
-- ==========================================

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
            return string.format("%.1f万", number / 10000)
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
            -- 12.1 新 API，避免 RAID_CLASS_COLORS 被保护导致报错
            if C_ClassColor and C_ClassColor.GetClassColor then
                local color = C_ClassColor.GetClassColor(class)
                if color then
                    return color
                end
            -- 旧版本兼容
            elseif RAID_CLASS_COLORS and class and not (issecretvalue and issecretvalue(class)) and RAID_CLASS_COLORS[class] then
                return RAID_CLASS_COLORS[class]
            end
        end
    end
    return nil
end

-- === 获取职业颜色（支持 NPC 队员按职业染色） ===
-- 普通 GetClassColor 只对玩家返回职业色；小队框架中的 NPC 队员
-- （如任务助战 NPC、追随者等）同样有职业定义，这里额外尝试读取职业。
-- 无职业或职业被 secret value 保护时返回 nil，由调用方决定回退颜色。
local function GetPartyClassColor(unit)
    if not UnitExists(unit) then return nil end
    -- 玩家直接走标准职业色逻辑
    if UnitIsPlayer(unit) then
        return GetClassColor(unit)
    end
    -- NPC：尝试读取职业（部分 NPC 有职业定义，如战士/法师等）
    local _, class = UnitClass(unit)
    if class and class ~= "" then
        -- 12.1 新 API
        if C_ClassColor and C_ClassColor.GetClassColor then
            local color = C_ClassColor.GetClassColor(class)
            if color then
                return color
            end
        end
        -- 旧版本兼容（需防 secret value）
        if RAID_CLASS_COLORS and class and not (issecretvalue and issecretvalue(class)) and RAID_CLASS_COLORS[class] then
            return RAID_CLASS_COLORS[class]
        end
    end
    return nil
end

-- 职业图标坐标缓存（classID -> texcoord，避免 secret classFile 当 key）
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
        -- 玩家与 NPC 队员均按职业染色（NPC 无职业时保持中性灰色）
        local color = GetPartyClassColor(unit)
        if color then
            bar:SetStatusBarColor(color.r, color.g, color.b)
            bar:SetStatusBarDesaturated(true)
            bar:SetStatusBarTexture(CUSTOM_STATUS_BAR_TEXTURE)
            SetStatusBarTextFont(bar)
        else
            -- 职业数据未就绪时设为中性灰色，避免长期显示错误颜色
            -- 等待 UNIT_NAME_UPDATE 后再修正为真实职业颜色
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
    
    -- 小队血条由 SetupPartyFrameText 统一接管文字（只显示百分比），这里跳过默认刷新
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
    
    -- 修改：点击脚本中加入PVP环境拦截
    TargetFrame.icon:SetScript("OnClick", function()
        if InCombatLockdown() then return end
        -- 新增：PVP环境下禁用点击功能（避免报错）
        if IsInPVPInstance() then return end
        if IsAltKeyDown() then
            InitiateTrade("target")
        else
            InspectUnit("target")
        end
    end)
    
    TargetFrame.icon:EnableMouse(true)
    
    -- 修改：鼠标提示也加入PVP状态提示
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

    -- 修改：Update Hook中加入PVP强制隐藏
    hooksecurefunc(TargetFrame, "Update", function(self)
        if InCombatLockdown() then return end
        if not self.icon then return end
        
        -- 新增：PVP环境下强制隐藏图标（避免报错）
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

-- ==========================================
-- Hook 函数（必须放在 mainFrame 之前定义）
-- ==========================================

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

-- ==========================================
-- 3D 头像模式（FrameBuffer 合成方案）
--
-- 原理：每个头像创建独立 FrameBuffer host，内部层级（自下而上）：
--   黑色底色 < PlayerModel(ARTWORK) < 白色 MOD 控制纹理(带原生遮罩)
-- 白色控制纹理通过 AddMaskTexture 套用暴雪原生头像遮罩，
-- 在 FrameBuffer 内以 MOD 混合控制合成结果的透明区域，
-- 裁剪轮廓与原生 2D 头像完全一致，原生边框保持显示在上层。
--
-- 稳定性：模型与遮罩资源就绪并跨帧稳定后，才隐藏原生 2D 头像，
-- 避免加载期间露出未裁剪的模型；加载失败自动回退 2D 并有限重试。
-- ==========================================

local tx3dPlayerModel   -- 玩家头像 info（host/model/portrait/...）
local tx3dTargetModel   -- 目标头像 info
local tx3dToTModel      -- 目标的目标（targettarget）头像 info
local tx3dPartyModels = {}  -- [partyFrame] = info

-- 各单位类型使用的原生遮罩（找不到原生遮罩时兜底使用）
local TX3D_MASK_ATLAS = {
    player = "UI-HUD-UnitFrame-Player-Portrait-Mask",
    target = "CircleMask",
    targettarget = "CircleMask",
    party  = "CircleMask",
}

local TX3D_RETRY_LIMIT = 5
local TX3D_RETRY_INTERVAL = 1.5
-- 模型需连续稳定渲染超过该时长（秒）后才替换 2D 头像，保证资源就绪
local TX3D_STABLE_TIME = 0.25
local TX3D_CHECK_INTERVAL = 0.05
-- 单次 SetUnit 后超过该时长仍未加载则触发重试
local TX3D_LOAD_TIMEOUT = 2

-- 读取 LNui 设置：子选项 "touxiang/3dportrait"（3D头像显示），默认关闭
local function Is3DPortraitEnabled()
    if U1GetCfgValue then
        return U1GetCfgValue("LNui", "touxiang/3dportrait", true) == true
    end
    return false
end

-- 查找框架上的 2D 头像贴图（兼容多种框架结构）
local function FindPortraitTexture(frame)
    if not frame then return nil end
    -- 玩家/目标框架的新版结构
    if frame == PlayerFrame and PlayerFrame.PlayerFrameContainer then
        local p = PlayerFrame.PlayerFrameContainer.PlayerPortrait
        if p and p:IsObjectType("Texture") then return p end
    end
    if frame == TargetFrame and TargetFrame.TargetFrameContainer then
        local p = TargetFrame.TargetFrameContainer.Portrait
        if p and p:IsObjectType("Texture") then return p end
    end
    -- 常规命名查找
    local candidates = { frame.Portrait, frame.portrait }
    local name = frame:GetName()
    if name then
        candidates[#candidates + 1] = _G[name .. "Portrait"]
    end
    for _, tex in ipairs(candidates) do
        if tex and tex:IsObjectType("Texture") then
            return tex
        end
    end
    -- 兜底：扫描直接子贴图里名字含 Portrait 的贴图（排除背景/圆环）
    for i = 1, frame:GetNumRegions() do
        local region = select(i, frame:GetRegions())
        if region and region:IsObjectType("Texture") then
            local rname = region:GetName() or ""
            if rname:find("Portrait") and not rname:find("Background") and not rname:find("Ring") then
                return region
            end
        end
    end
    -- 二次兜底：递归扫描子框架（ToT 等小型框体的 Portrait 可能嵌在子 Frame 内）
    local found
    local function scan(f, depth)
        if found or not f or depth > 5 then return end
        for i = 1, f:GetNumRegions() do
            local region = select(i, f:GetRegions())
            if region and region:IsObjectType("Texture") then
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

-- 12.1.5 起，部分框架（角色框、幻化框等）的 GetRect/GetLeft/GetBottom/
-- GetWidth/GetHeight/GetCenter 在特定状态下会返回 "secret" 数值：type()
-- 仍为 "number"，但对其做任何算术运算都会报 "attempt to perform
-- arithmetic on ... (a secret number value)"。此处通过算术探测识别并
-- 剔除这类值，避免下游做矩形/距离运算时抛错。
local function RectNumberProbe(x)
    return x + 0
end
local function IsUsableRectNumber(v)
    if type(v) ~= "number" then return false end
    return pcall(RectNumberProbe, v)
end

-- 判断 3D 模型是否真正加载出画面（GetModelFileID 返回 0/nil 表示模型数据尚未就绪）
local function IsModelReady(model)
    local ok, fileID = pcall(function() return model:GetModelFileID() end)
    return ok and type(fileID) == "number" and fileID ~= 0
end

-- 查找原生头像遮罩：优先读取 2D 头像贴图自身的 mask 列表，其次递归扫描框架
local function FindPortraitMaskTexture(frame, portrait, maskAtlas)
    if not frame or not portrait then return nil end
    -- 1) 贴图自身通过 AddMaskTexture 挂上的遮罩（最精确，轮廓必然一致）
    local ok, n = pcall(portrait.GetNumMaskTextures, portrait)
    if ok and type(n) == "number" and n > 0 then
        for i = 0, n do
            local mask = portrait:GetMaskTexture(i)
            if mask and mask:IsObjectType("MaskTexture") then
                return mask
            end
        end
    end
    -- 2) 递归扫描所有区域，优先 atlas 匹配，其次名字含 Portrait，最后取离头像最近的
    local results = {}
    local function scan(f, depth)
        if not f or depth > 6 then return end
        for k = 1, f:GetNumRegions() do
            local region = select(k, f:GetRegions())
            if region and region:IsObjectType("MaskTexture") then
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

-- 前置声明（Create3DHost 内部闭包引用，运行时才调用）
local Update3DPortrait, Deactivate3D, Schedule3DRetry

-- 创建 3D 头像宿主：FrameBuffer + 白色 MOD 控制纹理 + 原生遮罩
local function Create3DHost(frame, unit)
    local portrait = FindPortraitTexture(frame)
    if not portrait then return nil end
    local maskAtlas = TX3D_MASK_ATLAS[unit] or "CircleMask"
    local nativeMask = FindPortraitMaskTexture(frame, portrait, maskAtlas)

    local host = CreateFrame("Frame", nil, frame)
    host:SetFrameStrata("BACKGROUND")
    host:SetFrameLevel(math.max(frame:GetFrameLevel() - 1, 0))
    host:SetFlattensRenderLayers(true)
    pcall(host.SetIsFrameBuffer, host, true)

    -- 头像内部黑色底色（裁剪后露出的边缘底色，与边框协调）
    local background = host:CreateTexture(nil, "BACKGROUND", nil, 0)
    background:SetAllPoints(host)
    background:SetColorTexture(0, 0, 0, 1)

    -- 3D 模型层（模型在下）
    local model = CreateFrame("PlayerModel", nil, host)
    model:SetAllPoints(host)
    model:SetFrameLevel(host:GetFrameLevel() + 1)
    pcall(model.SetModelDrawLayer, model, "ARTWORK")
    model:SetPortraitZoom(1)
    model:EnableMouse(false)

    -- MOD 控制层（控制在上）：白色 RGB 保留模型颜色，遮罩提供透明轮廓
    local maskLayer = CreateFrame("Frame", nil, host)
    maskLayer:SetAllPoints(host)
    maskLayer:SetFrameLevel(host:GetFrameLevel() + 2)

    local control = maskLayer:CreateTexture(nil, "ARTWORK")
    control:SetAllPoints(maskLayer)
    control:SetColorTexture(1, 1, 1, 1)
    control:SetBlendMode("MOD")

    local controlMask = maskLayer:CreateMaskTexture()
    controlMask:SetAllPoints(host)
    controlMask:SetAtlas(maskAtlas)
    control:AddMaskTexture(controlMask)

    -- 与原生遮罩完全重合：同步其位置、尺寸与全部 4 顶点纹理坐标
    host:ClearAllPoints()
    if nativeMask then
        -- 原生遮罩存在时直接复用其 atlas + texcoord，保证轮廓 100% 一致
        local okA, nativeAtlas = pcall(nativeMask.GetAtlas, nativeMask)
        if okA and nativeAtlas and nativeAtlas ~= "" then
            controlMask:SetAtlas(nativeAtlas)
        end
        local ulX, ulY, llX, llY, urX, urY, lrX, lrY = nativeMask:GetTexCoord()
        if urX and lrX then
            controlMask:SetTexCoord(ulX, ulY, llX, llY, urX, urY, lrX, lrY)
        end
        host:SetAllPoints(nativeMask)
    else
        host:SetAllPoints(portrait)
    end

    local info = {
        host = host, model = model, portrait = portrait,
        unit = unit, active = false, ready = false,
        stableTime = 0, checkElapsed = 0,
        retryCount = 0, retryPending = nil,
        activateTime = 0, loadedUnit = nil, loadedGUID = nil, portraitHiddenByUs = false,
        occluded = false,  -- 被覆盖界面（角色框/幻化框等）遮挡中，临时回退 2D
    }
    model._tx3dInfo = info
    host:Hide()

    -- 就绪检查：模型资源跨帧稳定后，才隐藏原生 2D 头像（原生 2D 在上层
    -- 覆盖加载过程，稳定前不会露出未裁剪的模型）
    host:SetScript("OnUpdate", function(_, elapsed)
        if not info.active or info.ready then return end
        info.checkElapsed = info.checkElapsed + elapsed
        if info.checkElapsed < TX3D_CHECK_INTERVAL then return end
        info.checkElapsed = 0
        if IsModelReady(model) then
            info.stableTime = info.stableTime + TX3D_CHECK_INTERVAL
            if info.stableTime >= TX3D_STABLE_TIME then
                info.ready = true
                info.retryCount = 0
                info.portraitHiddenByUs = true
                if portrait:IsShown() then
                    portrait:Hide()
                end
            end
        else
            info.stableTime = 0
            if GetTime() - info.activateTime > TX3D_LOAD_TIMEOUT then
                if info.retryCount >= TX3D_RETRY_LIMIT then
                    -- 重试耗尽：回退 2D，等待下次事件再尝试
                    Deactivate3D(info)
                else
                    Schedule3DRetry(info)
                    info.activateTime = GetTime()
                end
            end
        end
    end)

    -- 原生 2D 头像被暴雪刷新重新显示时，若 3D 已就绪则再次隐藏
    if not portrait._tx3dGuarded then
        portrait._tx3dGuarded = true
        hooksecurefunc(portrait, "Show", function(self)
            if info.ready then self:Hide() end
        end)
        hooksecurefunc(portrait, "SetShown", function(self, shown)
            if shown and info.ready then self:Hide() end
        end)
    end

    -- 事件驱动刷新
    model:SetScript("OnEvent", function(_, event, ...)
        local arg1 = ...
        if event == "PLAYER_TARGET_CHANGED" then
            -- 玩家目标变化：主目标和"目标的目标"都需要重建
            if info.unit == "target" or info.unit == "targettarget" then
                info.loadedUnit = nil
                Update3DPortrait(info)
            end
        elseif event == "UNIT_TARGET" then
            -- 目标的目标变化（目标本身没换，但目标切了它的目标）
            if info.unit == "targettarget" and arg1 == "target" then
                info.loadedUnit = nil
                Update3DPortrait(info)
            end
        elseif event == "UNIT_MODEL_CHANGED" or event == "UNIT_PORTRAIT_UPDATE" then
            if arg1 == info.unit then
                info.loadedUnit = nil
                Update3DPortrait(info)
            end
        elseif event == "GROUP_ROSTER_UPDATE" or event == "PARTY_MEMBER_ENABLE" then
            if info.unit and info.unit:match("^party%d$") then
                info.loadedUnit = nil
                Update3DPortrait(info)
            end
        elseif event == "CVAR_UPDATE" then
            -- 游戏"职业图标替换头像"设置切换时即时刷新 3D 头像
            -- （ReplaceMyPlayerPortrait / ReplaceOtherPlayerPortraits，兼容单数写法）
            if arg1 == "ReplaceMyPlayerPortrait" or arg1 == "ReplaceOtherPlayerPortraits"
               or arg1 == "ReplaceOtherPlayerPortrait" then
                Update3DPortrait(info)
            end
        end
    end)
    model:RegisterEvent("UNIT_MODEL_CHANGED")
    model:RegisterEvent("UNIT_PORTRAIT_UPDATE")
    model:RegisterEvent("CVAR_UPDATE")
    if unit == "target" or unit == "targettarget" then
        model:RegisterEvent("PLAYER_TARGET_CHANGED")
        if unit == "targettarget" then
            model:RegisterEvent("UNIT_TARGET")
        end
    elseif unit:match("^party") then
        model:RegisterEvent("GROUP_ROSTER_UPDATE")
        model:RegisterEvent("PARTY_MEMBER_ENABLE")
    end

    return info
end

-- 回退到 2D 头像：隐藏 host，恢复原生贴图显示
Deactivate3D = function(info)
    if not info then return end
    info.active = false
    info.ready = false
    info.stableTime = 0
    if info.host then info.host:Hide() end
    if info.portrait and info.portraitHiddenByUs then
        info.portraitHiddenByUs = false
        if not info.portrait:IsShown() then
            info.portrait:Show()
        end
    end
end

-- 3D 模型暂时无法加载时（副本/地下堡等环境），有限次数自动重试
Schedule3DRetry = function(info)
    if not info or info.retryPending then return end
    if info.retryCount >= TX3D_RETRY_LIMIT then return end
    info.retryCount = info.retryCount + 1
    info.retryPending = true
    C_Timer.After(TX3D_RETRY_INTERVAL, function()
        info.retryPending = nil
        if not info.active then return end
        local unit = info.unit
        if unit == "player" or (unit and UnitExists(unit) and UnitIsVisible(unit)) then
            info.loadedUnit = nil
            Update3DPortrait(info)
        end
    end)
end

-- 安全获取单位身份（GUID）：12.x 的 PVP 场景下可能返回受保护的 secret value，
-- 统一转成 nil（视为身份未知），避免参与比较时报错
local function GetUnitIdentity(unit)
    local ok, guid = pcall(UnitGUID, unit)
    if not ok then return nil end
    if issecretvalue and issecretvalue(guid) then return nil end
    if type(guid) ~= "string" or guid == "" then return nil end
    return guid
end

-- 是否处于实例内容中（副本/团队/场景/战场等）：
-- 实例内怪物/Boss 等非玩家单位受模型流式加载限制，3D 模型常无法读取，
-- 需要直接回退 2D 头像
local function IsInInstanceContent()
    local inInstance = IsInInstance()
    return inInstance == true
end

-- 读取游戏"职业图标替换头像"设置（Esc → 选项 → 界面 → 单位框体）：
--   ReplaceMyPlayerPortrait     = 替换我的框体头像（玩家自己的框体）
--   ReplaceOtherPlayerPortraits = 替换其他玩家单位框体头像（12.x 实为复数；
--                                个别版本/资料片为单数 ReplaceOtherPlayerPortrait，兼容两者）
local function IsPortraitClassIconEnabled(cvar)
    if C_CVar and C_CVar.GetCVarBool then
        local ok, v = pcall(C_CVar.GetCVarBool, cvar)
        if ok and type(v) == "boolean" then return v end
    end
    local ok2, s = pcall(C_CVar.GetCVar, cvar)
    return ok2 and (s == "1" or s == "true")
end

-- 游戏设置"用职业图标替换头像"开启时，3D 模式让位：
-- ReplaceMyPlayerPortrait=1 → 玩家框体头像用职业图标（不用 3D）
-- ReplaceOtherPlayerPortraits=1 → 其他玩家单位框体（目标是玩家/小队玩家）用职业图标（不用 3D）
-- 非玩家单位（怪物/Boss）不受该设置影响，仍走原有 3D 逻辑
local function ShouldShowClassIconInsteadOf3D(unit)
    if unit == "player" then
        return IsPortraitClassIconEnabled("ReplaceMyPlayerPortrait")
    end
    if UnitIsPlayer(unit) then
        return IsPortraitClassIconEnabled("ReplaceOtherPlayerPortraits")
            or IsPortraitClassIconEnabled("ReplaceOtherPlayerPortrait")
    end
    return false
end

-- 刷新单个 3D 头像：未启用/单位不可见时回退 2D，可见则加载模型并等待就绪
Update3DPortrait = function(info)
    if not info or not info.host then return end
    -- 被覆盖界面遮挡时（角色框/幻化框等与头像区域重叠）：保持 2D 头像，
    -- 防止 3D FrameBuffer 合成内容穿透显示在界面之上
    if info.occluded then
        Deactivate3D(info)
        return
    end
    if not Is3DPortraitEnabled() then
        Deactivate3D(info)
        return
    end
    local unit = info.unit
    if unit ~= "player" and not (unit and UnitExists(unit) and UnitIsVisible(unit)) then
        Deactivate3D(info)
        return
    end
    -- 副本/场景等实例中，怪物/Boss 等非玩家单位无法读取 3D 模型，
    -- 直接回退 2D 头像（秒切，不再进入 3D 加载与重试流程）
    if unit ~= "player" and not UnitIsPlayer(unit) and IsInInstanceContent() then
        Deactivate3D(info)
        return
    end
    -- 游戏设置"用职业图标替换头像"开启时，该单位不用 3D，
    -- 保留原生 2D 头像（游戏会自动显示职业图标）
    if ShouldShowClassIconInsteadOf3D(unit) then
        Deactivate3D(info)
        return
    end
    info.host:Show()
    info.active = true
    -- 修复：切换目标后 3D 头像不更新。
    -- 原逻辑只用 unit token（"target"/"party1"）比较，切换后 token 不变，
    -- 永远跳过 SetUnit，模型停留在旧目标上。
    -- 现改用 GUID 判断真实身份：token 相同但 GUID 不同（换目标/换队员）必须重绑模型；
    -- GUID 受保护不可读时（如 PVP 场景）按"身份未知"处理，强制重载以保证显示最新目标。
    local guid = GetUnitIdentity(unit)
    local sameGuid = guid ~= nil and info.loadedGUID ~= nil and guid == info.loadedGUID
    if info.loadedUnit ~= unit or not sameGuid then
        info.loadedUnit = unit
        info.loadedGUID = guid
        info.ready = false
        info.stableTime = 0
        info.activateTime = GetTime()
        -- 开启 3D 模式后不做 2D→3D 来回切换：加载新模型期间直接隐藏 2D 头像
        -- （短暂显示黑底加载态，不闪 2D），模型就绪后由 OnUpdate 切入 3D；
        -- 仅当模型始终加载失败时，由 Deactivate3D 一次性回退 2D（永久回退，不反复切换）
        if info.portrait then
            info.portraitHiddenByUs = true
            if info.portrait:IsShown() then
                info.portrait:Hide()
            end
        end
        pcall(function()
            info.model:ClearModel()
            info.model:SetUnit(unit)
            info.model:SetPortraitZoom(1)
        end)
    end
end

-- ==========================================
-- 3D 头像遮挡处理（修复 12.1.x：FrameBuffer 合成穿透覆盖界面）
--
-- 现象：打开角色框（C键）、幻化框等界面时，3D 头像的黑色轮廓/黑底
-- 会穿透显示在界面之上。原因是 3D 头像使用 FrameBuffer 合成，其合成
-- 结果在当前版本中会渲染在普通覆盖界面之上。
-- 方案：当覆盖界面与 3D 头像区域真正重叠时，临时回退原生 2D 头像；
--       界面关闭或移开后自动恢复 3D。仅在重叠时生效，不影响其他情况。
-- ==========================================

-- 覆盖界面名单（按需增补；与头像区域做重叠判定，仅重叠时生效）
local TX3D_OVERLAY_FRAMES = {
    "CharacterFrame",      -- 角色框（C键）
    "WardrobeFrame",       -- 幻化/外观框
    "TransmogFrame",       -- 旧版幻化框（兼容，现代版本不存在则自动跳过）
    "InspectFrame",        -- 查看目标
    "DressingRoomFrame",   -- 试衣间
    "VoidStorageFrame",    -- 虚空仓库
    "BankFrame",           -- 银行
    "GuildBankFrame",      -- 公会银行
    "MailFrame",           -- 邮箱
    "FriendsFrame",        -- 好友列表
    "GuildFrame",          -- 公会面板
    "PetJournalFrame",     -- 宠物手册
    "CollectionsJournal",  -- 收藏册
    "AuctionHouseFrame",   -- 拍卖行
    "SpellbookFrame",      -- 法术书
    "AchievementsFrame",   -- 成就
    "QuestLogFrame",       -- 任务日志
    "CalendarFrame",       -- 日历
    "EncounterJournal",    -- 冒险指南
}

-- 周期刷新计时器句柄（避免重复创建）
local TX3D_OCCLUSION_TICKER

-- 安全获取框架屏幕矩形（left, bottom, width, height；不可见、失败或含
-- secret 值时返回 nil）
local function GetFrameScreenRect(f)
    if not f or (f.IsShown and not f:IsShown()) then return nil end
    local ok, l, b, w, h = pcall(f.GetRect, f)
    if ok and IsUsableRectNumber(l) and IsUsableRectNumber(b)
       and IsUsableRectNumber(w) and IsUsableRectNumber(h) then
        return l, b, w, h
    end
    -- 兜底：GetRect 不可用时改用 GetLeft/GetBottom/GetWidth/GetHeight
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

-- 两个屏幕矩形是否重叠（屏幕坐标 y 向上）
-- 参数经 GetFrameScreenRect 过滤后均为可用数值；此处再用 pcall 兜底，
-- 即使意外传入 secret 值也只视为不重叠，绝不向外抛错。
local function RectsOverlapRectArith(l1, b1, w1, h1, l2, b2, w2, h2)
    return l1 + w1, b1 + h1, l2 + w2, b2 + h2
end
local function RectsOverlap(l1, b1, w1, h1, l2, b2, w2, h2)
    if not (l1 and b1 and w1 and h1 and l2 and b2 and w2 and h2) then return false end
    local ok, r1, t1, r2, t2 = pcall(RectsOverlapRectArith, l1, b1, w1, h1, l2, b2, w2, h2)
    if not ok then return false end
    return not (r1 <= l2 or r2 <= l1 or t1 <= b2 or t2 <= b1)
end

-- 判断某个 3D 头像是否被任一覆盖界面遮挡
-- 矩形取 3D 头像宿主；宿主隐藏（回退 2D 中）时改取原生头像贴图区域
local function IsHostOccluded(info)
    if not info then return false end
    local hl, hb, hw, hh = GetFrameScreenRect(info.host)
    if not hl then
        hl, hb, hw, hh = GetFrameScreenRect(info.portrait)
    end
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

-- 按遮挡状态切换：被遮挡 → 回退 2D；解除遮挡 → 恢复 3D
local function UpdateHostOcclusion(info)
    if not info or not info.host then return end
    local occluded = IsHostOccluded(info)
    if occluded and not info.occluded then
        info.occluded = true
        Deactivate3D(info)
    elseif not occluded and info.occluded then
        info.occluded = false
        Update3DPortrait(info)
    end
end

-- 刷新全部 3D 头像的遮挡状态（玩家/目标/目标的目标/小队）
local function RefreshAll3DOcclusion()
    UpdateHostOcclusion(tx3dPlayerModel)
    UpdateHostOcclusion(tx3dTargetModel)
    UpdateHostOcclusion(tx3dToTModel)
    for _, info in pairs(tx3dPartyModels) do
        UpdateHostOcclusion(info)
    end
end

-- 给覆盖界面挂 OnShow/OnHide/OnSizeChanged 钩子（幂等；晚加载的框架
-- 由周期刷新补挂）。事件触发即时判定，周期刷新兜底（窗口拖动/移动等）。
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

-- 初始化：登录后立即挂接并启动周期刷新（0.5 秒一次，开销极小）
local function Init3DOcclusion()
    HookOverlayWindows()
    if not TX3D_OCCLUSION_TICKER then
        TX3D_OCCLUSION_TICKER = C_Timer.NewTicker(0.5, function()
            HookOverlayWindows()
            RefreshAll3DOcclusion()
        end)
    end
end

-- 获取/创建小队成员 3D 头像（池化框架复用，按 frame 缓存）
local function GetOrCreatePartyModel(frame)
    if not frame then return nil end
    local info = tx3dPartyModels[frame]
    if not info then
        info = Create3DHost(frame, "party")
        tx3dPartyModels[frame] = info
    end
    if info and frame.unit and frame.unit ~= info.unit then
        info.unit = frame.unit
        info.loadedUnit = nil
        info.loadedGUID = nil
    end
    return info
end

-- 刷新全部小队成员 3D 头像
local function RefreshParty3DPortraits()
    if not PartyFrame then return end
    local frames = {}
    if PartyFrame.PartyMemberFramePool then
        for frame in PartyFrame.PartyMemberFramePool:EnumerateActive() do
            frames[#frames + 1] = frame
        end
    else
        for i = 1, 5 do
            local f = _G["PartyMemberFrame" .. i]
            if f then frames[#frames + 1] = f end
        end
    end
    for _, frame in ipairs(frames) do
        local unit = frame.unit
        if unit and unit:match("^party%d$") then
            local info = GetOrCreatePartyModel(frame)
            if info then
                Update3DPortrait(info)
            end
        end
    end
end

-- 小队框架 OnShow 时刷新 3D 头像（成员进出/换人时自动处理）
local function HookParty3DOnShow()
    if not PartyFrame then return end
    local function hookOne(frame)
        if frame and not frame._tx3dParty3DHooked then
            frame._tx3dParty3DHooked = true
            frame:HookScript("OnShow", function(self)
                if self.unit and self.unit:match("^party%d$") then
                    local info = GetOrCreatePartyModel(self)
                    if info then
                        Update3DPortrait(info)
                    end
                end
            end)
        end
    end
    if PartyFrame.PartyMemberFramePool then
        for frame in PartyFrame.PartyMemberFramePool:EnumerateActive() do
            hookOne(frame)
        end
    else
        for i = 1, 5 do
            hookOne(_G["PartyMemberFrame" .. i])
        end
    end
end

-- "目标的目标"框架 OnShow 时刷新 3D 头像（ToT 框架懒加载/显隐时自动重建）
local function HookToT3DOnShow()
    local totFrame = GetTargetTargetFrame()
    if not totFrame or totFrame._tx3dToT3DHooked then return end
    totFrame._tx3dToT3DHooked = true
    totFrame:HookScript("OnShow", function()
        if not tx3dToTModel then
            tx3dToTModel = Create3DHost(totFrame, "targettarget")
        end
        if tx3dToTModel then Update3DPortrait(tx3dToTModel) end
    end)
end

-- 刷新所有 3D 头像（玩家/目标/目标的目标/小队）
local function RefreshAll3DPortraits()
    Update3DPortrait(tx3dPlayerModel)
    Update3DPortrait(tx3dTargetModel)
    Update3DPortrait(tx3dToTModel)
    RefreshParty3DPortraits()
end

-- 初始化：为玩家/目标/目标的目标框架创建 3D 头像宿主（幂等，可重复调用）
-- 注意：无论开关状态都创建宿主，运行时切换开关无需 /reload 即可生效
local function Init3DPortraits()
    if not tx3dPlayerModel and PlayerFrame then
        tx3dPlayerModel = Create3DHost(PlayerFrame, "player")
    end
    if not tx3dTargetModel and TargetFrame then
        tx3dTargetModel = Create3DHost(TargetFrame, "target")
    end
    -- ToT 框架可能懒加载，拿不到时留待 PLAYER_TARGET_CHANGED / PLAYER_ENTERING_WORLD 补建
    if not tx3dToTModel then
        local totFrame = GetTargetTargetFrame()
        if totFrame then
            tx3dToTModel = Create3DHost(totFrame, "targettarget")
        end
    end
    Update3DPortrait(tx3dPlayerModel)
    Update3DPortrait(tx3dTargetModel)
    Update3DPortrait(tx3dToTModel)
end

-- ==========================================
-- 主事件处理框架
-- ==========================================

local mainFrame = CreateFrame("Frame")
mainFrame:RegisterEvent("PLAYER_LOGIN")
mainFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
mainFrame:RegisterEvent("PLAYER_FOCUS_CHANGED")
mainFrame:RegisterEvent("UNIT_HEALTH")
mainFrame:RegisterEvent("UNIT_MAXHEALTH")
mainFrame:RegisterEvent("UNIT_FACTION")
mainFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
mainFrame:RegisterEvent("PARTY_MEMBER_ENABLE")
mainFrame:RegisterEvent("UNIT_NAME_UPDATE")  -- 新增：职业数据同步后补刷颜色
-- 新增：监听进入/离开PVP实例，用于切换职业图标显示状态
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
            
            -- 小队血条职业染色
            for i = 1, 5 do
                if UnitExists("party"..i) then
                    ColorUnitHealthBar("party"..i)
                end
            end
            HookPartyFrames()
            SetupPartyFrameText()
            
            ApplyFontToAllFrames()
            
            -- 3D 头像：登录后刷新一次，确保模型加载
            HookParty3DOnShow()
            HookToT3DOnShow()
            RefreshAll3DPortraits()
        end)
        
    elseif event == "PLAYER_TARGET_CHANGED" then
        ColorUnitHealthBar("target")
        ColorUnitHealthBar("targettarget")
        if tx3dTargetModel then Update3DPortrait(tx3dTargetModel) end
        -- 目标切换后 ToT 框架可能尚未创建，补建后刷新
        if not tx3dToTModel then
            local totFrame = GetTargetTargetFrame()
            if totFrame then
                tx3dToTModel = Create3DHost(totFrame, "targettarget")
            end
        end
        if tx3dToTModel then Update3DPortrait(tx3dToTModel) end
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
        
    elseif event == "GROUP_ROSTER_UPDATE" or event == "PARTY_MEMBER_ENABLE" then
        -- 延迟执行，等待 PartyFrame 完成框架重建
        C_Timer.After(0.3, function()
            for i = 1, 5 do
                local pUnit = "party"..i
                if UnitExists(pUnit) then
                    ColorUnitHealthBar(pUnit)
                end
            end
            HookPartyFrames()
            SetupPartyFrameText()

            -- 3D 头像：小队成员变化后刷新
            HookParty3DOnShow()
            RefreshParty3DPortraits()
        end)
        
    elseif event == "UNIT_NAME_UPDATE" then
        -- 单位名称/职业数据同步后，补刷职业颜色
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
            
            -- 修复：避免提前 return 导致后续 ColorUnitHealthBar 和 party 逻辑被跳过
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
        
    -- 新增：处理进入/离开PVP实例时的图标状态切换
    elseif event == "PLAYER_ENTERING_WORLD" then
        C_Timer.After(1.5, function()
            -- 3D 头像：进入世界/切换场景后重建并刷新
            Init3DPortraits()
            HookToT3DOnShow()
            RefreshAll3DPortraits()
            Init3DOcclusion()
            RefreshAll3DOcclusion()
            
            if TargetFrame and TargetFrame.icon then
                -- 进入PVP实例时强制隐藏，离开后可正常显示
                if IsInPVPInstance() then
                    TargetFrame.icon:Hide()
                else
                    -- 离开PVP后，如果当前目标是玩家则重新显示图标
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

-- === 框架显示事件 Hook ===
if TargetFrame then
    TargetFrame:HookScript("OnShow", function()
        ColorUnitHealthBar("target")
        if tx3dTargetModel then Update3DPortrait(tx3dTargetModel) end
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

-- ==========================================
-- 血量/能量文字格式化（万/亿简写）
-- ==========================================

local numberFormatConfig = CreateAbbreviateConfig({
    {
        breakpoint = 1e10,
        abbreviation = LOCALE_zhCN and "亿" or "億",
        significandDivisor = 1e8,
        fractionDivisor = 1,
        abbreviationIsGlobal = false
    },
    {
        breakpoint = 1e9,
        abbreviation = LOCALE_zhCN and "亿" or "億",
        significandDivisor = 1e7,
        fractionDivisor = 10,
        abbreviationIsGlobal = false
    },
    {
        breakpoint = 1e8,
        abbreviation = LOCALE_zhCN and "亿" or "億",
        significandDivisor = 1e6,
        fractionDivisor = 100,
        abbreviationIsGlobal = false
    },
    {
        breakpoint = 1e7,
        abbreviation = LOCALE_zhCN and "万" or "萬",
        significandDivisor = 1e4,
        fractionDivisor = 1,
        abbreviationIsGlobal = false
    },
    {
        breakpoint = 1e4,
        abbreviation = LOCALE_zhCN and "万" or "萬",
        significandDivisor = 1e3,
        fractionDivisor = 10,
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

-- 获取小队成员血条百分比
-- 12.x 中 UnitHealth/UnitHealthMax 可能返回 secret value（尤其PVP环境），
-- 比较与运算必须包在 pcall 内，失败时退回从血条自身取值计算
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
    -- 小队血条：只显示百分比，数值不显示
    if statusBar._touxiangIsParty or (unit and unit:match("^party%d$")) then
        local percent = GetPartyHealthPercent(statusBar, unit)
        if percent then
            if statusBar.TextString then statusBar.TextString:SetText(percent .. "%") end
            if statusBar.RightText then statusBar.RightText:SetText("") end
        else
            -- 数值受保护无法读取时保持空白，避免显示默认数值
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
    -- 小队蓝条：数值和百分比都不显示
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
-- 血条：只显示百分比（数值隐藏）
-- 蓝条：数值与百分比全部隐藏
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

----------------------
------ 一些小修改 -------
----------------------

-- 隐藏玩家头像伤害治疗数字
-- 配置项：CfgLNui → 原生头像增强 → 隐藏玩家头像伤害治疗数字（默认开启）
-- 开关状态动态读取：开启时拦截原生 Show/SetShown 并强制隐藏，关闭后立即恢复，无需重载界面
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