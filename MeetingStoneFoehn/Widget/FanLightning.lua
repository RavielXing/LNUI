-- 老农粉丝小 logo 的常驻闪电：查找队伍（图标列 @）和管理队伍（申请人列表图标列 Icon）通用。
-- 两处画行最后都调 ListCell:SetIcon 给格子 .Icon 贴图，这里在原方法后统一按贴图路径判是不是 laonong 粉丝 logo：
-- 是就在 logo 下层点亮客户端“活动”按钮同款 3D 闪电（场景 1695 / 模型 166337），换图标、行复用或非粉丝行就收起。
-- 直接常驻触发，不绑悬停，也不动格子的 OnEnter/OnLeave，原“老农粉丝”悬停提示和整行金色跑马灯互不影响。
BuildEnv(...)

local UI = LibStub('FoehnUI-1.0')
local CellClass = UI and UI:GetClass('ListCell')
if not CellClass or type(CellClass.SetIcon) ~= 'function' then
    return
end

local SCENE_ID = 1695
local MODEL_FILE_ID = 166337
local SCENE_SIZE = 170          -- 闪电投影框边长：20×20 的 logo 外圈留出明显一圈闪电
local OFFSET_Y = -1             -- 中心略下移，让底部闪电和顶部一样露得出来
local ALPHA_MIN, ALPHA_MAX = 0.35, 0.85
local BREATH_PERIOD = 3.6

-- 格子 .Icon 的层级是 OVERLAY，所以闪电放同格子的 ARTWORK 层：压在行底色/高亮之上，又垫在 logo 之下。
local SCENE_DRAW_LAYER = 'ARTWORK'

local LAONONG_ICON_KEY = 'interface\\addons\\meetingstonefoehn\\media\\laonong'
local function IsLaonongIcon(icon)
    if type(icon) ~= 'string' then return false end
    local path = icon:match('^|T([^:|]+)') or icon
    path = path:lower():gsub('%.tga$', ''):gsub('/', '\\')
    return path == LAONONG_ICON_KEY
end

-- 一格最多一套闪电，挂在格子字段上随行走：格子/行/列表藏起来时子框自动跟着不渲染，OnUpdate 也自动停。
local function CreateLightning(cell)
    local iconTex = cell.Icon
    if not iconTex then return nil end

    local scene, actor
    local ok = pcall(function()
        scene = CreateFrame('ModelScene', nil, cell, 'NonInteractableModelSceneMixinTemplate')
        scene:Hide()
        scene:EnableMouse(false)
        scene:SetDrawLayer(SCENE_DRAW_LAYER, 0)
        scene:SetFrameLevel(cell:GetFrameLevel())
        scene:SetSize(SCENE_SIZE, SCENE_SIZE)
        scene:SetPoint('CENTER', iconTex, 'CENTER', 0, OFFSET_Y)
        scene:TransitionToModelSceneID(SCENE_ID, CAMERA_TRANSITION_TYPE_IMMEDIATE, CAMERA_MODIFICATION_TYPE_MAINTAIN)
        actor = scene:GetActorByTag('target')
    end)

    if ok and actor then
        actor:SetModelByFileID(MODEL_FILE_ID)
        actor:SetAlpha(ALPHA_MAX)

        local elapsed = 0
        scene:SetScript('OnUpdate', function(self, dt)
            if not iconTex:IsShown() then
                self:Hide()
                return
            end
            elapsed = elapsed + dt
            local phase = (elapsed % BREATH_PERIOD) / BREATH_PERIOD
            local wave = (0.5 + 0.5 * math.cos(phase * 2 * math.pi)) ^ 0.7
            actor:SetAlpha(ALPHA_MIN + (ALPHA_MAX - ALPHA_MIN) * wave)
        end)
        return { scene = scene, actor = actor }
    end

    -- 3D 场景创建失败时的轻量兜底：图标下层垫一圈 ADD 呼吸光晕
    if scene then scene:Hide() end
    local tex = cell:CreateTexture(nil, SCENE_DRAW_LAYER, nil, 0)
    tex:SetTexture('Interface\\UnitPowerBarAlt\\Atramedes_Circular_Flash')
    tex:SetBlendMode('ADD')
    tex:SetSize(52, 52)
    tex:SetPoint('CENTER', iconTex, 'CENTER', 0, OFFSET_Y)
    tex:Hide()

    local driver = CreateFrame('Frame', nil, cell)
    driver:Hide()
    local elapsed = 0
    driver:SetScript('OnUpdate', function(_, dt)
        elapsed = elapsed + dt
        local phase = (elapsed % BREATH_PERIOD) / BREATH_PERIOD
        local wave = (0.5 + 0.5 * math.cos(phase * 2 * math.pi)) ^ 0.7
        tex:SetAlpha(0.2 + 0.4 * wave)
    end)
    return { fallbackTex = tex, fallbackDriver = driver }
end

local function SetCellLightning(cell, show)
    if show and cell.Icon then
        show = cell.Icon:IsShown()
    end

    local fx = cell.MSFIconLightning
    if not show then
        if fx then
            if fx.scene then fx.scene:Hide() end
            if fx.fallbackTex then fx.fallbackTex:Hide() end
            if fx.fallbackDriver then fx.fallbackDriver:Hide() end
        end
        return
    end

    if not fx then
        local ok, created = pcall(CreateLightning, cell)
        if not ok or not created then return end
        fx = created
        cell.MSFIconLightning = fx
    end

    if fx.scene then
        if not fx.scene:IsShown() then fx.scene:Show() end
    end
    if fx.fallbackTex then
        fx.fallbackTex:Show()
        fx.fallbackDriver:Show()
    end
end

local origSetIcon = CellClass.SetIcon
CellClass.SetIcon = function(cell, icon, ...)
    origSetIcon(cell, icon, ...)
    SetCellLightning(cell, IsLaonongIcon(icon))
end
