------------------------
--      战场增强     --
------------------------
local addonName, BF = ...
local AceEvent = LibStub('AceEvent-3.0')
local AceTimer = LibStub('AceTimer-3.0')

-- 嵌入库功能
AceEvent:Embed(BF)
AceTimer:Embed(BF)

-- 局部变量
BF.requestTimer = nil

-- 请求战场记分板数据
local function RequestBoard()
    local instanceType = select(2, IsInInstance())
    if instanceType == 'pvp' then
        RequestBattlefieldScoreData()
    else
        BF:CancelRequestTimer()
    end
end

-- 取消请求计时器
function BF:CancelRequestTimer()
    if self.requestTimer then
        self:CancelTimer(self.requestTimer)
        self.requestTimer = nil
    end
end

-- 创建计数文本
function BF:CreateCountText(frame, name)
    if frame[name] then return frame[name] end
    
    local text = frame:CreateFontString(nil, 'OVERLAY')
    frame[name] = text
    
    text:SetFont(STANDARD_TEXT_FONT, 10, 'OUTLINE')
    text:SetPoint('CENTER', frame.Icon or _G[frame:GetName()..'Icon'])
    
    return text
end

-- 更新 battlefield 分数
function BF:UPDATE_BATTLEFIELD_SCORE()
    if not AlwaysUpFrame2 then return end

    local allianceText = AlwaysUpFrame1._txt or self:CreateCountText(AlwaysUpFrame1, '_txt')
    local hordeText = AlwaysUpFrame2._txt or self:CreateCountText(AlwaysUpFrame2, '_txt')

    local instanceType = select(2, IsInInstance())
    if instanceType == 'pvp' then
        local _, _, _, _, numHorde = GetBattlefieldTeamInfo(0)     -- 0 is Horde
        local _, _, _, _, numAlliance = GetBattlefieldTeamInfo(1)  -- 1 is Alliance
        
        hordeText:SetText(numHorde or 0)
        allianceText:SetText(numAlliance or 0)
    else
        hordeText:SetText("")
        allianceText:SetText("")
    end
end

-- 玩家死亡处理
function BF:PLAYER_DEAD()
    if U1GetCfgValue(addonName, 'bfautorelease') then
        RepopMe()
    end
end

-- 玩家进入世界处理
function BF:PLAYER_ENTERING_WORLD()
    local instanceType = select(2, IsInInstance())
    
    if instanceType == 'pvp' then
        self:RegisterEvent('PLAYER_DEAD')
        
        -- 检查是否需要显示记分板
        local noScoreboard = (U1IsAddonEnabled'capping' or U1IsAddonEnabled'battleinfo')
        if not noScoreboard then
            self:RegisterEvent('UPDATE_BATTLEFIELD_SCORE')
            RequestBattlefieldScoreData()

            if not self.requestTimer then
                self.requestTimer = self:ScheduleRepeatingTimer(RequestBoard, 5)
            end
        end
    else
        self:UnregisterEvent('PLAYER_DEAD')
        self:UnregisterEvent('UPDATE_BATTLEFIELD_SCORE')
        self:CancelRequestTimer()
    end
end

-- 初始化插件
function BF:Init()
    self:RegisterEvent('PLAYER_ENTERING_WORLD')
end

-- 启动插件
BF:Init()

--------------------------------
--      队友地图标记颜色      --
--------------------------------

-- 检查 Mapster 是否存在
local hasMapster = select(5, GetAddOnInfo'mapster') ~= 'MISSING'
if not hasMapster then return end

-- 创建 RaidColor 模块
local RaidColor = {}
U1PLUGIN_ColorRostersOnMap = RaidColor

-- 嵌入库功能
AceEvent:Embed(RaidColor)
AceTimer:Embed(RaidColor)

-- 常量定义
local TEXTURE_PATH = [[Interface\AddOns\Mapster\Artwork\]]
local ICON_SIZE = 18
local updateTimer = nil

-- 修复单位图标
local function FixUnitIcon(texture, unit)
    if not texture or not unit then return end
    
    local raidIndex = tonumber(unit:match("raid(%d+)"))
    if not raidIndex then return end
    
    local _, _, subgroup = GetRaidRosterInfo(raidIndex)
    local _, class = UnitClass(unit)
    
    if subgroup and subgroup > 0 then
        texture:SetTexture(TEXTURE_PATH..'Group'..subgroup)
    end
    
    -- 保存原始方法
    if not texture.originalSetVertexColor then
        texture.originalSetVertexColor = texture.SetVertexColor
        texture.SetVertexColor = function() end -- 空函数
    end
    
    -- 根据单位状态设置颜色
    local color
    if GetTime() % 1 < 0.5 then
        if UnitAffectingCombat(unit) then
            color = {r = 0.8, g = 0, b = 0}
        elseif UnitIsDeadOrGhost(unit) then
            color = {r = 0.2, g = 0.2, b = 0.2}
        elseif UnitIsPVP(unit) and PlayerIsPVPInactive and PlayerIsPVPInactive(unit) then
            color = {r = 0.5, g = 0.2, b = 0.8}
        end
    end
    
    if not color then
        color = RAID_CLASS_COLORS[class] or {r = 0.8, g = 0.8, b = 0.8}
    end
    
    texture:originalSetVertexColor(color.r, color.g, color.b)
end

-- 修复战场小地图单位
local function FixBattlefieldMinimapUnit(index, unit)
    local texture = _G['BattlefieldMinimapRaid'..index..'Icon']
    FixUnitIcon(texture, unit)
end

-- 修复世界地图单位
local function FixWorldMapUnit(index, unit)
    local texture = _G['WorldMapRaid'..index..'Icon']
    FixUnitIcon(texture, unit)
    
    if texture and not texture.originalSetTexCoord then
        texture.originalSetTexCoord = texture.SetTexCoord
        texture.SetTexCoord = function() end -- 空函数
        texture:GetParent():SetSize(ICON_SIZE, ICON_SIZE)
    end
end

-- 更新组图标
local function UpdateGroupIcons()
    local battlefieldMapShown = BattlefieldMinimap and BattlefieldMinimap:IsVisible()
    local worldMapShown = WorldMapFrame and WorldMapFrame:IsVisible()
    
    if not (battlefieldMapShown or worldMapShown) then
        RaidColor:StopUpdateTimer()
        return
    end
    
    -- 更新所有团队单位
    for i = 1, 40 do
        local unit = "raid"..i
        if UnitExists(unit) then
            if battlefieldMapShown then
                FixBattlefieldMinimapUnit(i, unit)
            end
            if worldMapShown then
                FixWorldMapUnit(i, unit)
            end
        end
    end
end

-- 停止更新计时器
function RaidColor:StopUpdateTimer()
    if updateTimer then
        self:CancelTimer(updateTimer)
        updateTimer = nil
    end
end

-- 开始更新计时器
function RaidColor:StartUpdateTimer()
    if not updateTimer then
        updateTimer = self:ScheduleRepeatingTimer(UpdateGroupIcons, 0.5)
    end
end

-- 地图显示状态变化时启动定时器
local function OnMapStateChange()
    local battlefieldMapShown = BattlefieldMinimap and BattlefieldMinimap:IsVisible()
    local worldMapShown = WorldMapFrame and WorldMapFrame:IsVisible()
    
    if battlefieldMapShown or worldMapShown then
        RaidColor:StartUpdateTimer()
    else
        RaidColor:StopUpdateTimer()
    end
end

-- 初始化 RaidColor
function RaidColor:Init()
    if U1GetCfgValue(addonName, 'map_raid_color') then
        self:Enable()
    else
        self:Disable()
    end
end

-- 启用 RaidColor
function RaidColor:Enable()
    if self.enabled then return end
    self.enabled = true
    
    -- 使用地图显示/隐藏事件来触发更新
    if WorldMapFrame then
        WorldMapFrame:HookScript("OnShow", OnMapStateChange)
        WorldMapFrame:HookScript("OnHide", OnMapStateChange)
    end
    
    if BattlefieldMinimap then
        BattlefieldMinimap:HookScript("OnShow", OnMapStateChange)
        BattlefieldMinimap:HookScript("OnHide", OnMapStateChange)
    end
    
    -- 初始检查
    OnMapStateChange()
end

-- 禁用 RaidColor
function RaidColor:Disable()
    if not self.enabled then return end
    self.enabled = false
    
    self:StopUpdateTimer()
end

-- 初始化 RaidColor 模块
RaidColor:Init()