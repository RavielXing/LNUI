














local _, MCLcore = ...

MCLcore.Anim = {}
local A = MCLcore.Anim







function A:IsEnabled()
    if not MCL_SETTINGS then return true end
    if MCL_SETTINGS.enableAnimations == nil then return true end
    return MCL_SETTINGS.enableAnimations and true or false
end




local Ease = {
    linear   = function(t) return t end,
    inQuad   = function(t) return t * t end,
    outQuad  = function(t) return 1 - (1 - t) * (1 - t) end,
    inOutQuad = function(t)
        if t < 0.5 then return 2 * t * t end
        local u = -2 * t + 2
        return 1 - (u * u) / 2
    end,
    outCubic = function(t)
        local u = 1 - t
        return 1 - u * u * u
    end,
    inOutCubic = function(t)
        if t < 0.5 then return 4 * t * t * t end
        local u = -2 * t + 2
        return 1 - (u * u * u) / 2
    end,
    
    outBack  = function(t)
        local c1, c3 = 1.70158, 2.70158
        local u = t - 1
        return 1 + c3 * u * u * u + c1 * u * u
    end,
}
A.Ease = Ease




local driver = CreateFrame("Frame", "MCL_AnimDriver")
local activeTweens = {}
local liveCount = 0

local function detach(tween)
    local owner = tween.owner
    if owner and owner.__mclTweens and owner.__mclTweens[tween.name] == tween then
        owner.__mclTweens[tween.name] = nil
    end
end

local function driverOnUpdate(_, elapsed)
    if liveCount == 0 then
        driver:SetScript("OnUpdate", nil)
        return
    end

    
    for i = liveCount, 1, -1 do
        local tw = activeTweens[i]
        
        
        
        if not tw then break end
        local dead = tw.cancelled

        if not dead then
            tw.elapsed = tw.elapsed + elapsed
            local t = tw.duration > 0 and (tw.elapsed / tw.duration) or 1
            if t >= 1 then t = 1 end
            local k = tw.ease(t)

            local from, to, out = tw.from, tw.to, tw.scratch
            for n = 1, tw.n do
                out[n] = from[n] + (to[n] - from[n]) * k
            end

            
            
            local ok = pcall(tw.setter, tw.owner, out[1], out[2], out[3], out[4])
            if not ok or t >= 1 then
                dead = true
            end
        end

        if dead then
            detach(tw)
            activeTweens[i] = activeTweens[liveCount]
            activeTweens[liveCount] = nil
            liveCount = math.max(liveCount - 1, 0)
            if tw.onDone and not tw.cancelled then
                pcall(tw.onDone, tw.owner)
            end
        end
    end

    if liveCount <= 0 then
        driver:SetScript("OnUpdate", nil)
    end
end











function A:Tween(owner, name, duration, from, to, setter, ease, onDone)
    if not owner or not setter then return end

    local n = #to
    if n == 0 then return end

    
    self:Cancel(owner, name)

    if not self:IsEnabled() or not duration or duration <= 0 then
        pcall(setter, owner, to[1], to[2], to[3], to[4])
        if onDone then pcall(onDone, owner) end
        return
    end

    local tw = {
        owner    = owner,
        name     = name,
        duration = duration,
        elapsed  = 0,
        from     = from,
        to       = to,
        n        = n,
        scratch  = {},
        setter   = setter,
        ease     = Ease[ease or "outQuad"] or Ease.outQuad,
        onDone   = onDone,
    }

    owner.__mclTweens = owner.__mclTweens or {}
    owner.__mclTweens[name] = tw

    liveCount = liveCount + 1
    activeTweens[liveCount] = tw

    if liveCount == 1 then
        driver:SetScript("OnUpdate", driverOnUpdate)
    end

    return tw
end

function A:Cancel(owner, name)
    if not owner or not owner.__mclTweens then return end
    local tw = owner.__mclTweens[name]
    if tw then
        tw.cancelled = true
        owner.__mclTweens[name] = nil
    end
end




local GROUP_KEYS = { "__mclPop", "__mclPulse", "__mclSweep", "__mclEnter" }






local REGION_KEYS = { "text", "icon", "tex" }

local function cancelOwnerTweens(owner)
    if not (owner and owner.__mclTweens) then return end
    for name, tw in pairs(owner.__mclTweens) do
        tw.cancelled = true
        owner.__mclTweens[name] = nil
    end
end

function A:Release(owner)
    if not owner then return end

    cancelOwnerTweens(owner)
    for _, key in ipairs(REGION_KEYS) do
        cancelOwnerTweens(owner[key])
    end
    if owner.__mclFX then
        cancelOwnerTweens(owner.__mclFX.glow)
    end

    for _, key in ipairs(GROUP_KEYS) do
        local group = owner[key]
        if group and group.Stop then
            pcall(group.Stop, group)
        end
    end
end




function A:StopAll()
    for i = liveCount, 1, -1 do
        local tw = activeTweens[i]
        if tw and not tw.cancelled then
            pcall(tw.setter, tw.owner, tw.to[1], tw.to[2], tw.to[3], tw.to[4])
        end
        if tw then detach(tw) end
        activeTweens[i] = nil
    end
    liveCount = 0
    driver:SetScript("OnUpdate", nil)
end




local function setBackdropColor(f, r, g, b, a)
    f:SetBackdropColor(r, g, b, a)
end
local function setBorderColor(f, r, g, b, a)
    f:SetBackdropBorderColor(r, g, b, a)
end
local function setTextColor(f, r, g, b, a)
    f:SetTextColor(r, g, b, a)
end
local function setVertexColor(f, r, g, b, a)
    f:SetVertexColor(r, g, b, a)
end

local DEFAULT_HOVER_TIME = 0.14

local function tweenColor(owner, name, getter, setter, to, duration, ease)
    if not owner or not to then return end
    local ok, r, g, b, a = pcall(getter, owner)
    if not ok or r == nil then
        pcall(setter, owner, to[1], to[2], to[3], to[4] or 1)
        return
    end
    A:Tween(owner, name, duration or DEFAULT_HOVER_TIME,
        { r, g, b, a or 1 },
        { to[1], to[2], to[3], to[4] or 1 },
        setter, ease or "outQuad")
end

function A:BackdropColor(frame, to, duration, ease)
    if not (frame and frame.GetBackdropColor) then return end
    tweenColor(frame, "bg", frame.GetBackdropColor, setBackdropColor, to, duration, ease)
end

function A:BorderColor(frame, to, duration, ease)
    if not (frame and frame.GetBackdropBorderColor) then return end
    tweenColor(frame, "border", frame.GetBackdropBorderColor, setBorderColor, to, duration, ease)
end

function A:TextColor(fontString, to, duration, ease)
    if not (fontString and fontString.GetTextColor) then return end
    tweenColor(fontString, "text", fontString.GetTextColor, setTextColor, to, duration, ease)
end

function A:VertexColor(texture, to, duration, ease)
    if not (texture and texture.GetVertexColor) then return end
    tweenColor(texture, "vertex", texture.GetVertexColor, setVertexColor, to, duration, ease)
end














function A:GlideTo(frame, spec, duration, ease)
    if not (frame and spec) then return end
    local d = duration or DEFAULT_HOVER_TIME
    if spec.bg     then self:BackdropColor(frame, spec.bg, d, ease) end
    if spec.border then self:BorderColor(frame, spec.border, d, ease) end
    if spec.text   then self:TextColor(frame.text, spec.text, d, ease) end
    if spec.icon   then self:VertexColor(frame.icon, spec.icon, d, ease) end
    if spec.alpha then
        self:Tween(frame, "alpha", d, { frame:GetAlpha() }, { spec.alpha },
            function(f, v) f:SetAlpha(v) end, ease or "outQuad")
    end
end




local function ensureGroup(frame, key)
    local group = frame[key]
    if group then
        group:Stop()
        return group, false
    end
    group = frame:CreateAnimationGroup()
    frame[key] = group
    return group, true
end


























function A:EnterFrom(frame, dx, dy, duration)
    if not frame then return end
    duration = duration or 0.16

    if not self:IsEnabled() then
        frame:SetAlpha(1)
        return
    end

    local group = frame.__mclEnter
    if not group then
        group = frame:CreateAnimationGroup()
        group.fade = group:CreateAnimation("Alpha")
        group.fade:SetOrder(1)
        group.fade:SetFromAlpha(0)
        group.fade:SetToAlpha(1)
        group.fade:SetSmoothing("OUT")
        group.hop = group:CreateAnimation("Translation")
        group.hop:SetOrder(1)
        group.hop:SetDuration(0)
        group.ride = group:CreateAnimation("Translation")
        group.ride:SetOrder(2)
        group.ride:SetSmoothing("OUT")
        local function settle() frame:SetAlpha(1) end
        group:SetScript("OnFinished", settle)
        group:SetScript("OnStop", settle)
        frame.__mclEnter = group
    else
        group:Stop()
    end

    group.fade:SetDuration(duration)
    group.hop:SetOffset(dx or 0, dy or 0)
    group.ride:SetOffset(-(dx or 0), -(dy or 0))
    group.ride:SetDuration(duration)

    frame:SetAlpha(0)
    group:Play()
end



function A:PopIn(frame, delay, duration)
    if not frame then return end
    if not self:IsEnabled() then
        frame:SetAlpha(1)
        return
    end
    duration = duration or 0.22

    local group, fresh = ensureGroup(frame, "__mclPop")
    if fresh then
        group.a = group:CreateAnimation("Alpha")
        group.a:SetOrder(1)
        group.a:SetFromAlpha(0)
        group.a:SetToAlpha(1)
        group.a:SetSmoothing("OUT")
        group:SetScript("OnFinished", function() frame:SetAlpha(1) end)
        group:SetScript("OnStop", function() frame:SetAlpha(1) end)
    end

    group.a:SetDuration(duration)
    group.a:SetStartDelay(delay or 0)

    frame:SetAlpha(0)
    group:Play()
end







local function setBarValue(bar, v)
    bar:SetValue(v)
end






function A:CanAnimateBar(bar)
    if not self:IsEnabled() then return false end
    if MCLcore.rebuilding then return false end
    if not (bar and bar.IsVisible and bar:IsVisible()) then return false end
    local window = MCLcore.MCL_MF
    if not (window and window:IsShown()) then return false end
    return true
end

function A:BarTo(bar, value, duration, onDone)
    if not bar then return end
    local current = bar:GetValue() or 0
    if not self:CanAnimateBar(bar) or math.abs(current - value) < 0.01 then
        self:Cancel(bar, "barvalue")
        bar:SetValue(value)
        if onDone then onDone(bar) end
        return
    end
    self:Tween(bar, "barvalue", duration or 0.45, { current }, { value },
        setBarValue, "outCubic", onDone)
end



function A:BarSweep(bar, duration)
    if not bar or not self:IsEnabled() then return end

    if not bar.__mclSheen then
        local sheen = bar:CreateTexture(nil, "OVERLAY")
        sheen:SetTexture("Interface\\Buttons\\WHITE8x8")
        sheen:SetBlendMode("ADD")
        sheen:SetVertexColor(MCL_SHADE("TINT_NONE", 0.20))
        sheen:SetWidth(26)
        sheen:Hide()
        bar.__mclSheen = sheen

        local group = sheen:CreateAnimationGroup()
        local move = group:CreateAnimation("Translation")
        move:SetOrder(1)
        move:SetSmoothing("IN_OUT")
        local fade = group:CreateAnimation("Alpha")
        fade:SetOrder(1)
        fade:SetFromAlpha(0)
        fade:SetToAlpha(1)
        group:SetScript("OnPlay", function() sheen:Show() end)
        group:SetScript("OnFinished", function() sheen:Hide() end)
        group:SetScript("OnStop", function() sheen:Hide() end)
        bar.__mclSweep = group
        bar.__mclSweepMove = move
        bar.__mclSweepFade = fade
    end

    local width = bar:GetWidth() or 0
    if width <= 0 then return end

    duration = duration or 0.55
    local sheen = bar.__mclSheen
    sheen:ClearAllPoints()
    sheen:SetPoint("TOP", bar, "TOP", 0, 0)
    sheen:SetPoint("BOTTOM", bar, "BOTTOM", 0, 0)
    sheen:SetPoint("LEFT", bar, "LEFT", -30, 0)

    bar.__mclSweepMove:SetDuration(duration)
    bar.__mclSweepMove:SetOffset(width + 60, 0)
    bar.__mclSweepFade:SetDuration(duration)

    bar.__mclSweep:Stop()
    bar.__mclSweep:Play()
end
