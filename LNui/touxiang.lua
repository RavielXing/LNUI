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
    local bossPortrait = TargetFrame.TargetFrameContainer and 
                         TargetFrame.TargetFrameContainer.BossPortraitFrameTexture

    if UnitExists(unit) and UnitIsPlayer(unit) and UnitIsConnected(unit) and not UnitIsDeadOrGhost(unit) then
        local classColor = GetClassColor(unit)
        if classColor then
            local r, g, b = classColor.r, classColor.g, classColor.b
            if targetBackgroundTexture then
                targetBackgroundTexture:SetColorTexture(r, g, b, 1)
            end
            if bossPortrait then
                bossPortrait:SetAtlas("UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold", 
                                       TextureKitConstants and TextureKitConstants.UseAtlasSize)
                bossPortrait:SetPoint("TOPRIGHT", -11, -8)
                bossPortrait:Show()
                bossPortrait:SetDesaturated(true)
                bossPortrait:SetVertexColor(r, g, b, 1)
            end
        end
    else
        if bossPortrait then
            bossPortrait:SetDesaturated(false)
            bossPortrait:SetVertexColor(1, 1, 1, 1)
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
-- 修改：在PVP环境下自动禁用此功能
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
-- 3D 头像模式（参考 TUnitFrame / 大脚插件）
-- 玩家、目标、小队框架：用 PlayerModel 实时 3D 模型替换 2D 平面头像
-- 无需设置，加载即生效；目标/队员不可见时自动回退 2D 头像
-- ==========================================

local tx3dPlayerModel
local tx3dTargetModel
local tx3dPartyModels = {}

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
    return nil
end

local Update3DPortrait

-- 判断 3D 模型是否真正加载出画面（GetModelFileID 返回 0/nil 表示模型数据尚未就绪）
local function ModelLoaded(model)
    local ok, fileID = pcall(function() return model:GetModelFileID() end)
    if ok and type(fileID) == "number" and fileID ~= 0 then
        return true
    end
    return false
end

-- 3D 模型暂时无法加载时（副本/地下堡等环境），有限次数自动重试，之后等待事件触发
local TX3D_RETRY_LIMIT = 5
local TX3D_RETRY_INTERVAL = 1.5

local function Schedule3DRetry(model)
    if model._tx3dRetryCount == nil then model._tx3dRetryCount = 0 end
    if model._tx3dRetryCount >= TX3D_RETRY_LIMIT then return end
    if model._tx3dRetryPending then return end
    model._tx3dRetryCount = model._tx3dRetryCount + 1
    model._tx3dRetryPending = true
    C_Timer.After(TX3D_RETRY_INTERVAL, function()
        model._tx3dRetryPending = nil
        if not model.frame then return end
        local unit = model.unit
        if unit and (unit == "player" or (UnitExists(unit) and UnitIsVisible(unit))) then
            Update3DPortrait(model)
        end
    end)
end

-- 创建 3D 模型并挂到指定框架（每个框架只创建一次）
local function Create3DPortrait(unit, frame, defaultSize, anchorPoint, ax, ay)
    local portrait = FindPortraitTexture(frame)
    local model = CreateFrame("PlayerModel", nil, frame)
    model.unit = unit
    model.frame = frame
    model.active = false

    -- 尺寸：略小于 2D 头像贴图，为头像边框留出边缘，3D 画面不会超出边框显示区域
    -- （参考 TUnitFrame 模板：带边框头像 58x58、内部模型 47x47，模型约为边框的 80%）
    local FIT = 0.8
    local w, h
    if portrait then
        w, h = portrait:GetSize()
    end
    if not w or w <= 0 then
        w, h = defaultSize, defaultSize
    end
    model:SetSize(w * FIT, h * FIT)

    -- 位置：对准 2D 头像贴图的中心（找不到时用默认偏移）
    local anchored = false
    if portrait then
        local pcx, pcy = portrait:GetCenter()
        local fcx, fcy = frame:GetCenter()
        if pcx and pcy and fcx and fcy then
            model:SetPoint("CENTER", frame, "CENTER", pcx - fcx, pcy - fcy)
            anchored = true
        end
    end
    if not anchored then
        model:SetPoint(anchorPoint or "TOPLEFT", frame, anchorPoint or "TOPLEFT", ax or 0, ay or 0)
    end

    -- 层级：放在框架内容之下、背景之上（参考 TUnitFrame）
    model:SetFrameStrata("BACKGROUND")
    model:SetFrameLevel(math.max(frame:GetFrameLevel() - 1, 0))

    -- 记录 2D 头像贴图：显示模型时隐藏，回退时恢复
    model.portrait = portrait
    if portrait and not portrait._tx3dGuarded then
        portrait._tx3dGuarded = true
        hooksecurefunc(portrait, "Show", function(self)
            if model.active then self:Hide() end
        end)
        hooksecurefunc(portrait, "SetShown", function(self, shown)
            if shown and model.active then self:Hide() end
        end)
    end

    -- 事件驱动刷新（参考 TUnitFrame）
    model:SetScript("OnEvent", function(self, event, ...)
        local arg1 = ...
        if event == "PLAYER_TARGET_CHANGED" then
            if self.unit == "target" then Update3DPortrait(self) end
        elseif event == "UNIT_MODEL_CHANGED" or event == "UNIT_PORTRAIT_UPDATE" then
            if arg1 == self.unit then Update3DPortrait(self) end
        elseif event == "GROUP_ROSTER_UPDATE" or event == "PARTY_MEMBER_ENABLE" then
            if self.unit and self.unit:match("^party%d$") then Update3DPortrait(self) end
        end
    end)
    model:RegisterEvent("UNIT_MODEL_CHANGED")
    model:RegisterEvent("UNIT_PORTRAIT_UPDATE")
    if unit == "target" then
        model:RegisterEvent("PLAYER_TARGET_CHANGED")
    elseif unit and unit:match("^party%d$") then
        model:RegisterEvent("GROUP_ROSTER_UPDATE")
        model:RegisterEvent("PARTY_MEMBER_ENABLE")
    end

    return model
end

-- 刷新单个 3D 头像：单位可见则显示模型并隐藏 2D，否则回退 2D 头像
Update3DPortrait = function(model)
    if not model or not model.frame then return end
    -- 未启用3D头像时：隐藏模型并恢复 2D 头像
    if not Is3DPortraitEnabled() then
        model.active = false
        model:Hide()
        if model.portrait then model.portrait:Show() end
        return
    end
    local unit = model.unit
    local showModel = (unit == "player") or (UnitExists(unit) and UnitIsVisible(unit))
    if showModel then
        model.active = true
        model:Show()
        if model.portrait then model.portrait:Hide() end
        local ok = pcall(function()
            model:ClearModel()
            model:SetUnit(unit)
        end)
        if ok then
            -- TUnitFrame 式相机回退：camera 0 无效时切换 camera 1
            local x1, y1, z1 = model:GetCameraPosition()
            pcall(function() model:SetCamera(0) end)
            local x2, y2, z2 = model:GetCameraPosition()
            if x1 and y1 and z1 and x1 == x2 and y1 == y2 and z1 == z2 then
                pcall(function() model:SetCamera(1) end)
            end
        end
        -- 3D 模型实际未加载（副本/地下堡等环境常见）：自动回退 2D 头像并稍后重试
        if not ModelLoaded(model) then
            model.active = false
            model:Hide()
            if model.portrait then model.portrait:Show() end
            Schedule3DRetry(model)
        else
            model._tx3dRetryCount = 0
        end
    else
        -- 单位不可见：回退 2D 头像
        model.active = false
        model:Hide()
        if model.portrait then model.portrait:Show() end
    end
end

-- 获取/创建小队成员模型（池化框架复用，按 frame 缓存）
local function GetOrCreatePartyModel(frame)
    if not Is3DPortraitEnabled() then return nil end
    local model = tx3dPartyModels[frame]
    if not model then
        model = Create3DPortrait(frame.unit or "party", frame, 40, "TOPLEFT", 8, -8)
        tx3dPartyModels[frame] = model
    end
    if frame.unit and frame.unit ~= model.unit then
        model.unit = frame.unit
    end
    return model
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
            local model = GetOrCreatePartyModel(frame)
            if model then
                model.unit = unit
                Update3DPortrait(model)
            end
        end
    end
end

-- 小队框架 OnShow 时刷新 3D 头像（成员进出/换人时自动处理）
local function HookParty3DOnShow()
    if not PartyFrame or not Is3DPortraitEnabled() then return end
    local function hookOne(frame)
        if frame and not frame._tx3dParty3DHooked then
            frame._tx3dParty3DHooked = true
            frame:HookScript("OnShow", function(self)
                if self.unit and self.unit:match("^party%d$") then
                    local model = GetOrCreatePartyModel(self)
                    model.unit = self.unit
                    Update3DPortrait(model)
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

-- 刷新所有 3D 头像（玩家/目标/小队）
local function RefreshAll3DPortraits()
    if tx3dPlayerModel then Update3DPortrait(tx3dPlayerModel) end
    if tx3dTargetModel then Update3DPortrait(tx3dTargetModel) end
    RefreshParty3DPortraits()
end

-- 初始化：为玩家/目标框架创建 3D 模型（幂等，可重复调用）
local function Init3DPortraits()
    if not Is3DPortraitEnabled() then return end
    if not tx3dPlayerModel and PlayerFrame then
        tx3dPlayerModel = Create3DPortrait("player", PlayerFrame, 42, "TOPLEFT", 24, -19)
    end
    if not tx3dTargetModel and TargetFrame then
        tx3dTargetModel = Create3DPortrait("target", TargetFrame, 42, "TOPRIGHT", -26, -19)
    end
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
            RefreshAll3DPortraits()
        end)
        
    elseif event == "PLAYER_TARGET_CHANGED" then
        ColorUnitHealthBar("target")
        ColorUnitHealthBar("targettarget")
        if tx3dTargetModel then Update3DPortrait(tx3dTargetModel) end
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
            RefreshAll3DPortraits()
            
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
        abbreviation = LOCALE_zhCN and "億" or "億",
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
    return GetCVar("statusTextDisplay") or "NUMERIC"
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
if PlayerFrame and PlayerFrame.PlayerFrameContent and PlayerFrame.PlayerFrameContent.PlayerFrameContentMain then
    local hitIndicator = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HitIndicator
    if hitIndicator then
        hitIndicator:Hide()
        hitIndicator.Show = function() end
    end
end

if PetHitIndicator then
    PetHitIndicator:Hide()
    PetHitIndicator.Show = function() end
end

-- 隐藏休息区动画
if PlayerFrame_UpdateStatus then
    hooksecurefunc("PlayerFrame_UpdateStatus", function()
        if PlayerFrame and PlayerFrame.PlayerFrameContent and PlayerFrame.PlayerFrameContent.PlayerFrameContentMain then
            local statusTexture = PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.StatusTexture
            if statusTexture then
                statusTexture:Hide()
            end
        end
    end)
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