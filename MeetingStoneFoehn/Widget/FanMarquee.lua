BuildEnv(...)

local Profile = Addon:GetModule('Profile')

-- 没用LNuiChat那套幻化循环图集（transmog-itemSlot-flipbook-loop-*，ChannelBar.lua的AttachTransmogPendingFX）：
local MARQUEE_R, MARQUEE_G, MARQUEE_B = 1, 0.82, 0.18
local MARQUEE_RIM_ALPHA = 0.55
local MARQUEE_SWEEP_SECONDS = 2.4
local MARQUEE_BAR_HEIGHT = 5
local MARQUEE_BAR_ALPHA = 0.95

local function LayoutMarquee(fx)
    local row = fx:GetParent()
    local width, height = row:GetWidth(), row:GetHeight()
    if width <= 0 or height <= 0 then return end

    fx.RimTop:ClearAllPoints()
    fx.RimTop:SetSize(width, 1)
    fx.RimTop:SetPoint('TOPLEFT', row, 'TOPLEFT', 0, 0)
    fx.RimBottom:ClearAllPoints()
    fx.RimBottom:SetSize(width, 1)
    fx.RimBottom:SetPoint('BOTTOMLEFT', row, 'BOTTOMLEFT', 0, 0)
    fx.RimLeft:ClearAllPoints()
    fx.RimLeft:SetSize(1, height)
    fx.RimLeft:SetPoint('TOPLEFT', row, 'TOPLEFT', 0, 0)
    fx.RimRight:ClearAllPoints()
    fx.RimRight:SetSize(1, height)
    fx.RimRight:SetPoint('TOPRIGHT', row, 'TOPRIGHT', 0, 0)

    local barWidth = math.max(60, width * 0.28)
    local travel = width + barWidth

    local top, bottom = fx.TopSweep, fx.BottomSweep
    if top then
        top:ClearAllPoints()
        top:SetSize(barWidth, MARQUEE_BAR_HEIGHT)
        top:SetPoint('CENTER', row, 'TOPLEFT', -barWidth / 2, 0)
        local stepWidth = barWidth / #top.Steps
        for i = 1, #top.Steps do top.Steps[i]:SetWidth(stepWidth) end
        if top.Move then top.Move:SetOffset(travel, 0) end
    end
    if bottom then
        bottom:ClearAllPoints()
        bottom:SetSize(barWidth, MARQUEE_BAR_HEIGHT)
        bottom:SetPoint('CENTER', row, 'TOPLEFT', width + barWidth / 2, -height)
        local stepWidth = barWidth / #bottom.Steps
        for i = 1, #bottom.Steps do bottom.Steps[i]:SetWidth(stepWidth) end
        if bottom.Move then bottom.Move:SetOffset(-travel, 0) end
    end
end

local function AddRim(fx)
    local texture = fx:CreateTexture(nil, 'OVERLAY', nil, 0)
    texture:SetColorTexture(MARQUEE_R, MARQUEE_G, MARQUEE_B, MARQUEE_RIM_ALPHA)
    return texture
end

local function AddSweep(fx, key)
    local bar = CreateFrame('Frame', nil, fx)
    bar:SetHeight(MARQUEE_BAR_HEIGHT)

    local highlight = CreateColor(MARQUEE_R, MARQUEE_G, MARQUEE_B, MARQUEE_BAR_ALPHA)
    local clear = CreateColor(MARQUEE_R, MARQUEE_G, MARQUEE_B, 0)

    local leftHalf = bar:CreateTexture(nil, 'OVERLAY', nil, 1)
    leftHalf:SetColorTexture(1, 1, 1, 1)
    leftHalf:SetGradient('HORIZONTAL', clear, highlight)
    leftHalf:SetPoint('TOPLEFT')
    leftHalf:SetPoint('BOTTOMLEFT')

    local rightHalf = bar:CreateTexture(nil, 'OVERLAY', nil, 1)
    rightHalf:SetColorTexture(1, 1, 1, 1)
    rightHalf:SetGradient('HORIZONTAL', highlight, clear)
    rightHalf:SetPoint('TOPLEFT', leftHalf, 'TOPRIGHT')
    rightHalf:SetPoint('BOTTOMLEFT', leftHalf, 'BOTTOMRIGHT')

    bar.Steps = { leftHalf, rightHalf }
    fx[key] = bar
    return bar
end

local runningMarquees = setmetatable({}, { __mode = 'k' })
local syncTicker

local function RestartRunning()
    for fx in pairs(runningMarquees) do
        if fx:IsShown() then
            for i = 1, #fx.Sweeps do
                local anim = fx.Sweeps[i].Anim
                if anim then
                    anim:Stop()
                    anim:Play()
                end
            end
        end
    end
end

local function UpdateTicker()
    if next(runningMarquees) then
        if not syncTicker then
            syncTicker = C_Timer.NewTicker(MARQUEE_SWEEP_SECONDS, RestartRunning)
        end
    elseif syncTicker then
        syncTicker:Cancel()
        syncTicker = nil
    end
end

local function SetMarqueeRunning(fx, running)
    local sweeps = fx.Sweeps
    if not sweeps then return end
    if running then
        if fx.Running then return end
        if not fx:IsVisible() then return end
        fx.Running = true
        runningMarquees[fx] = true
        for i = 1, #sweeps do
            local anim = sweeps[i].Anim
            if anim and not anim:IsPlaying() then
                anim:Play()
            end
        end
        UpdateTicker()
    else
        if not fx.Running then return end
        fx.Running = false
        runningMarquees[fx] = nil
        for i = 1, #sweeps do
            local anim = sweeps[i].Anim
            if anim and anim:IsPlaying() then
                anim:Stop()
            end
        end
        UpdateTicker()
    end
end

local function CreateMarquee(row)
    local fx = CreateFrame('Frame', nil, row)
    fx:SetAllPoints(row)
    fx:SetFrameLevel(row:GetFrameLevel() + 2)
    fx:EnableMouse(false)
    fx:Hide()

    fx.RimTop, fx.RimBottom = AddRim(fx), AddRim(fx)
    fx.RimLeft, fx.RimRight = AddRim(fx), AddRim(fx)
    local top, bottom = AddSweep(fx, 'TopSweep'), AddSweep(fx, 'BottomSweep')
    fx.Sweeps = { top, bottom }

    for i = 1, #fx.Sweeps do
        local bar = fx.Sweeps[i]
        local anim = bar:CreateAnimationGroup()
        anim:SetLooping('REPEAT')
        local move = anim:CreateAnimation('Translation')
        move:SetDuration(MARQUEE_SWEEP_SECONDS)
        move:SetSmoothing('NONE')
        bar.Anim, bar.Move = anim, move
    end

    fx:SetScript('OnSizeChanged', LayoutMarquee)
    fx:SetScript('OnShow', function(self)
        LayoutMarquee(self)
        SetMarqueeRunning(self, true)
    end)
    fx:SetScript('OnHide', function(self)
        SetMarqueeRunning(self, false)
    end)

    LayoutMarquee(fx)
    return fx
end

local function ApplyMarquee(row, show)
    if show and not Profile:GetExtra('LAONONG_MARQUEE') then
        show = false
    end
    local fx = row.MSFLaonongFX

    if not show then
        if fx then
            fx:Hide()
            SetMarqueeRunning(fx, false)
        end
        return
    end

    if not fx then
        fx = CreateMarquee(row)
        row.MSFLaonongFX = fx
    end
    if not fx:IsShown() then
        fx:Show()
    end
    SetMarqueeRunning(fx, true)
end

local function RefreshVisible(list)
    if not list then return end
    for i = 1, list:GetShownCount() do
        local row = list:GetButton(i)
        if row then row:FireFormat() end
    end
end

Addon.LaonongMarquee = { Apply = ApplyMarquee, RefreshList = RefreshVisible }
