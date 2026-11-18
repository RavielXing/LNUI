
local _, ns = ...
if not ns then return end

local lib = {}
lib.glowList = {}
lib.startList = {}
lib.stopList = {}
ns.MiliUIGlow = lib

local Masque = _G.LibStub and _G.LibStub("Masque", true)
local AnimateTexCoords = (TextureUtil and TextureUtil.AnimateTexCoords) or _G.AnimateTexCoords

local GATE = 1 / 60

local _reg, _regFn, _regIndex, _regCount = {}, {}, {}, 0
local _driver, _accum = nil, 0

local function VisProbe(f) return f:IsVisible() end

local function DriverRemove(f)
    local i = _regIndex[f]
    if not i then return end
    local last = _reg[_regCount]
    _reg[i], _regFn[i] = last, _regFn[_regCount]
    _regIndex[last] = i
    _reg[_regCount], _regFn[_regCount] = nil, nil
    _regCount = _regCount - 1
    _regIndex[f] = nil
    if _regCount == 0 and _driver then _driver:Hide() end
end

local function DriverOnUpdate(self, elapsed)
    local dt = _accum + elapsed
    if dt < GATE then
        _accum = dt
        return
    end
    _accum = 0
    local i = 1
    while i <= _regCount do
        local f = _reg[i]
        if f._glowBlind then
            local fn = _regFn[i]
            if fn and not pcall(fn, f, dt) then
                DriverRemove(f)
            end
            if _reg[i] == f then i = i + 1 end
        else
        local ok, vis = pcall(VisProbe, f)
        if not ok then
            DriverRemove(f)
        else
            if issecretvalue and issecretvalue(vis) then
            elseif vis then
                local fn = _regFn[i]
                if fn then fn(f, dt) end
            end
            if _reg[i] == f then i = i + 1 end
        end
        end
    end
    if _regCount == 0 then self:Hide() end
end

local function DriverAdd(f, fn)
    local i = _regIndex[f]
    if i then
        _regFn[i] = fn
        return
    end
    _regCount = _regCount + 1
    _reg[_regCount], _regFn[_regCount] = f, fn
    _regIndex[f] = _regCount
    if _regCount == 1 then
        if not _driver then
            _driver = CreateFrame("Frame")
            _driver:Hide()
            _driver:SetScript("OnUpdate", DriverOnUpdate)
        end
        _accum = 0
        _driver:Show()
    end
end

local isRetail = WOW_PROJECT_ID == WOW_PROJECT_MAINLINE
local textureList = {
    empty = [[Interface\AdventureMap\BrokenIsles\AM_29]],
    white = [[Interface\BUTTONS\WHITE8X8]],
    shine = [[Interface\ItemSocketingFrame\UI-ItemSockets]]
}

local shineCoords = {0.3984375, 0.4453125, 0.40234375, 0.44921875}
if isRetail then
    textureList.shine = [[Interface\Artifacts\Artifacts]]
    shineCoords = {0.8115234375,0.9169921875,0.8798828125,0.9853515625}
end

function lib.RegisterTextures(texture,id)
    textureList[id] = texture
end

local GlowParent = UIParent
local GlowMaskPool = {
    createFunc = function(self)
        return self.parent:CreateMaskTexture()
    end,
    resetFunc = function(self, mask)
        mask:Hide()
        mask:ClearAllPoints()
    end,
    AddObject = function(self, object)
        local dummy = true
        self.activeObjects[object] = dummy
        self.activeObjectCount = self.activeObjectCount + 1
    end,
    ReclaimObject = function(self, object)
        tinsert(self.inactiveObjects, object)
        self.activeObjects[object] = nil
        self.activeObjectCount = self.activeObjectCount - 1
    end,
    Release = function(self, object)
        local active = self.activeObjects[object] ~= nil
        if active then
            self:resetFunc(object)
            self:ReclaimObject(object)
        end
        return active
    end,
    Acquire = function(self)
        local object = tremove(self.inactiveObjects)
        local new = object == nil
        if new then
            object = self:createFunc()
            self:resetFunc(object, new)
        end
        self:AddObject(object)
        return object, new
    end,
    Init = function(self, parent)
        self.activeObjects = {}
        self.inactiveObjects = {}
        self.activeObjectCount = 0
        self.parent = parent
    end
}
GlowMaskPool:Init(GlowParent)

local TexPoolResetter = function(pool,tex)
    local maskNum = tex:GetNumMaskTextures()
    for i = maskNum , 1, -1 do
        tex:RemoveMaskTexture(tex:GetMaskTexture(i))
    end
    tex:Hide()
    tex:ClearAllPoints()
end
local GlowTexPool = CreateTexturePool(GlowParent ,"ARTWORK",7,nil,TexPoolResetter)
lib.GlowTexPool = GlowTexPool

local FramePoolResetter = function(framePool,frame)
    DriverRemove(frame)
    local parent = frame:GetParent()
    if parent[frame.name] then
        parent[frame.name] = nil
    end
    if frame.textures then
        for _, texture in pairs(frame.textures) do
            GlowTexPool:Release(texture)
        end
    end
    if frame.bg then
        GlowTexPool:Release(frame.bg)
        frame.bg = nil
    end
    if frame.masks then
        for _,mask in pairs(frame.masks) do
            GlowMaskPool:Release(mask)
        end
        frame.masks = nil
    end
    frame.textures = {}
    frame.info = {}
    frame.name = nil
    frame.timer = nil
    frame:Hide()
    frame:ClearAllPoints()
end
local GlowFramePool = CreateFramePool("Frame",GlowParent,nil,FramePoolResetter)
lib.GlowFramePool = GlowFramePool

local function addFrameAndTex(r,color,name,key,N,xOffset,yOffset,texture,texCoord,desaturated,frameLevel)
    key = key or ""
	frameLevel = frameLevel or 8
    if not r[name..key] then
        r[name..key] = GlowFramePool:Acquire()
        r[name..key]:SetParent(r)
        r[name..key].name = name..key
    end
    local f = r[name..key]
	f:SetFrameLevel(r:GetFrameLevel()+frameLevel)
    f:SetPoint("TOPLEFT",r,"TOPLEFT",-xOffset+0.05,yOffset+0.05)
    f:SetPoint("BOTTOMRIGHT",r,"BOTTOMRIGHT",xOffset,-yOffset+0.05)
    f:Show()

    if not f.textures then
        f.textures = {}
    end

    for i=1,N do
        if not f.textures[i] then
            f.textures[i] = GlowTexPool:Acquire()
            f.textures[i]:SetTexture(texture)
            f.textures[i]:SetTexCoord(texCoord[1],texCoord[2],texCoord[3],texCoord[4])
            f.textures[i]:SetDesaturated(desaturated)
            f.textures[i]:SetParent(f)
            f.textures[i]:SetDrawLayer("ARTWORK",7)
            if not isRetail and name == "_AutoCastGlow" then
                f.textures[i]:SetBlendMode("ADD")
            end
        end

        if type(color) == "table" and color.GetRGBA then
            f.textures[i]:SetVertexColor(color:GetRGBA())
        else
            f.textures[i]:SetVertexColor(color[1],color[2],color[3],color[4])
        end
        f.textures[i]:Show()
    end
    while #f.textures>N do
        GlowTexPool:Release(f.textures[#f.textures])
        table.remove(f.textures)
    end
end

local pCalc1 = function(progress,s,th,p)
    local c
    if progress>p[3] or progress<p[0] then
        c = 0
    elseif progress>p[2] then
        c =s-th-(progress-p[2])/(p[3]-p[2])*(s-th)
    elseif progress>p[1] then
        c =s-th
    else
        c = (progress-p[0])/(p[1]-p[0])*(s-th)
    end
    return math.floor(c+0.5)
end

local pCalc2 = function(progress,s,th,p)
    local c
    if progress>p[3] then
        c = s-th-(progress-p[3])/(p[0]+1-p[3])*(s-th)
    elseif progress>p[2] then
        c = s-th
    elseif progress>p[1] then
        c = (progress-p[1])/(p[2]-p[1])*(s-th)
    elseif progress>p[0] then
        c = 0
    else
        c = s-th-(progress+1-p[3])/(p[0]+1-p[3])*(s-th)
    end
    return math.floor(c+0.5)
end

local  pUpdate = function(self,elapsed)
    self.timer = self.timer+elapsed/self.info.period
    if self.timer>1 or self.timer <-1 then
        self.timer = self.timer%1
    end
    local progress = self.timer
    local width,height
    if self.info.fixedW then
        width,height = self.info.fixedW,self.info.fixedH
    else
        width,height = self:GetSize()
    end
    if width ~= self.info.width or height ~= self.info.height then
        local perimeter = 2*(width+height)
        if not (perimeter>0) then
            return
        end
        self.info.width = width
        self.info.height = height
        self.info.pTLx = {
            [0] = (height+self.info.length/2)/perimeter,
            [1] = (height+width+self.info.length/2)/perimeter,
            [2] = (2*height+width-self.info.length/2)/perimeter,
            [3] = 1-self.info.length/2/perimeter
        }
        self.info.pTLy ={
            [0] = (height-self.info.length/2)/perimeter,
            [1] = (height+width+self.info.length/2)/perimeter,
            [2] = (height*2+width+self.info.length/2)/perimeter,
            [3] = 1-self.info.length/2/perimeter
        }
        self.info.pBRx ={
            [0] = self.info.length/2/perimeter,
            [1] = (height-self.info.length/2)/perimeter,
            [2] = (height+width-self.info.length/2)/perimeter,
            [3] = (height*2+width+self.info.length/2)/perimeter
        }
        self.info.pBRy ={
            [0] = self.info.length/2/perimeter,
            [1] = (height+self.info.length/2)/perimeter,
            [2] = (height+width-self.info.length/2)/perimeter,
            [3] = (height*2+width-self.info.length/2)/perimeter
        }
    end
    if self._glowBlind or self:IsShown() then
        if not self._glowBlind then
        if not (self.masks[1]:IsShown()) then
            self.masks[1]:Show()
            self.masks[1]:SetPoint("TOPLEFT",self,"TOPLEFT",self.info.th,-self.info.th)
            self.masks[1]:SetPoint("BOTTOMRIGHT",self,"BOTTOMRIGHT",-self.info.th,self.info.th)
        end
        if self.masks[2] and not(self.masks[2]:IsShown()) then
            self.masks[2]:Show()
            self.masks[2]:SetPoint("TOPLEFT",self,"TOPLEFT",self.info.th+1,-self.info.th-1)
            self.masks[2]:SetPoint("BOTTOMRIGHT",self,"BOTTOMRIGHT",-self.info.th-1,self.info.th+1)
        end
        if self.bg and not(self.bg:IsShown()) then
            self.bg:Show()
        end
        end
        for k,line  in pairs(self.textures) do
            line:SetPoint("TOPLEFT",self,"TOPLEFT",pCalc1((progress+self.info.step*(k-1))%1,width,self.info.th,self.info.pTLx),-pCalc2((progress+self.info.step*(k-1))%1,height,self.info.th,self.info.pTLy))
            line:SetPoint("BOTTOMRIGHT",self,"TOPLEFT",self.info.th+pCalc2((progress+self.info.step*(k-1))%1,width,self.info.th,self.info.pBRx),-height+pCalc1((progress+self.info.step*(k-1))%1,height,self.info.th,self.info.pBRy))
        end
    end
end

function lib.PixelGlow_Start(r,color,N,frequency,length,th,xOffset,yOffset,border,key,frameLevel)
    if not r then
        return
    end
    if not color then
        color = {0.95,0.95,0.32,1}
    end

    if not(N and N>0) then
        N = 8
    end

    local period
    if frequency then
        if not(frequency>0 or frequency<0) then
            period = 4
        else
            period = 1/frequency
        end
    else
        period = 4
    end
    local width,height = r:GetSize()
    length = length or math.floor((width+height)*(2/N-0.1))
    length = min(length,min(width,height))
    th = th or 1
    xOffset = xOffset or 0
    yOffset = yOffset or 0
    key = key or ""

    addFrameAndTex(r,color,"_PixelGlow",key,N,xOffset,yOffset,textureList.white,{0,1,0,1},nil,frameLevel)
    local f = r["_PixelGlow"..key]
    if not f.masks then
        f.masks = {}
    end
    if not f.masks[1] then
        f.masks[1] = GlowMaskPool:Acquire()
        f.masks[1]:SetTexture(textureList.empty, "CLAMPTOWHITE","CLAMPTOWHITE")
        f.masks[1]:Show()
    end
    f.masks[1]:SetPoint("TOPLEFT",f,"TOPLEFT",th,-th)
    f.masks[1]:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-th,th)

    if not(border==false) then
        if not f.masks[2] then
            f.masks[2] = GlowMaskPool:Acquire()
            f.masks[2]:SetTexture(textureList.empty, "CLAMPTOWHITE","CLAMPTOWHITE")
        end
        f.masks[2]:SetPoint("TOPLEFT",f,"TOPLEFT",th+1,-th-1)
        f.masks[2]:SetPoint("BOTTOMRIGHT",f,"BOTTOMRIGHT",-th-1,th+1)

        if not f.bg then
            f.bg = GlowTexPool:Acquire()
            f.bg:SetColorTexture(0.1,0.1,0.1,0.8)
            f.bg:SetParent(f)
            f.bg:SetAllPoints(f)
            f.bg:SetDrawLayer("ARTWORK",6)
            f.bg:AddMaskTexture(f.masks[2])
        end
    else
        if f.bg then
            GlowTexPool:Release(f.bg)
            f.bg = nil
        end
        if f.masks[2] then
            GlowMaskPool:Release(f.masks[2])
            f.masks[2] = nil
        end
    end
    for _,tex in pairs(f.textures) do
        if tex:GetNumMaskTextures() < 1 then
            tex:AddMaskTexture(f.masks[1])
        end
    end
    f.timer = f.timer or 0
    f.info = f.info or {}
    f.info.step = 1/N
    f.info.period = period
    f.info.th = th
    if f.info.length ~= length then
        f.info.width = nil
        f.info.length = length
    end
    pUpdate(f, 0)
    DriverAdd(f, pUpdate)
end

function lib.PixelGlow_Stop(r,key)
    if not r then
        return
    end
    key = key or ""
    if not r["_PixelGlow"..key] then
        return false
    else
        GlowFramePool:Release(r["_PixelGlow"..key])
    end
end

table.insert(lib.glowList, "Pixel Glow")
lib.startList["Pixel Glow"] = lib.PixelGlow_Start
lib.stopList["Pixel Glow"] = lib.PixelGlow_Stop

local function acUpdate(self,elapsed)
    local width,height
    if self.info.fixedW then
        width,height = self.info.fixedW,self.info.fixedH
    else
        width,height = self:GetSize()
    end
    if width ~= self.info.width or height ~= self.info.height then
        if width*height == 0 then return end
        self.info.width = width
        self.info.height = height
        self.info.perimeter = 2*(width+height)
        self.info.bottomlim = height*2+width
        self.info.rightlim = height+width
        self.info.space = self.info.perimeter/self.info.N
    end

    local texIndex = 0;
    for k=1,4 do
        self.timer[k] = self.timer[k]+elapsed/(self.info.period*k)
        if self.timer[k] > 1 or self.timer[k] <-1 then
            self.timer[k] = self.timer[k]%1
        end
        for i = 1,self.info.N do
            texIndex = texIndex+1
            local position = (self.info.space*i+self.info.perimeter*self.timer[k])%self.info.perimeter
            if position>self.info.bottomlim then
                self.textures[texIndex]: SetPoint("CENTER",self,"BOTTOMRIGHT",-position+self.info.bottomlim,0)
            elseif position>self.info.rightlim then
                self.textures[texIndex]: SetPoint("CENTER",self,"TOPRIGHT",0,-position+self.info.rightlim)
            elseif position>self.info.height then
                self.textures[texIndex]: SetPoint("CENTER",self,"TOPLEFT",position-self.info.height,0)
            else
                self.textures[texIndex]: SetPoint("CENTER",self,"BOTTOMLEFT",0,position)
            end
        end
    end
end

function lib.AutoCastGlow_Start(r,color,N,frequency,scale,xOffset,yOffset,key,frameLevel)
    if not r then
        return
    end

    if not color then
        color = {0.95,0.95,0.32,1}
    end

    if not(N and N>0) then
        N = 4
    end

    local period
    if frequency then
        if not(frequency>0 or frequency<0) then
            period = 8
        else
            period = 1/frequency
        end
    else
        period = 8
    end
    scale = scale or 1
    xOffset = xOffset or 0
    yOffset = yOffset or 0
    key = key or ""

    addFrameAndTex(r,color,"_AutoCastGlow",key,N*4,xOffset,yOffset,textureList.shine,shineCoords, true, frameLevel)
    local f = r["_AutoCastGlow"..key]
    local sizes = {7,6,5,4}
    for k,size in pairs(sizes) do
        for i = 1,N do
            f.textures[i+N*(k-1)]:SetSize(size*scale,size*scale)
        end
    end
    f.timer = f.timer or {0,0,0,0}
    f.info = f.info or {}
    f.info.N = N
    f.info.period = period
    DriverAdd(f, acUpdate)
    acUpdate(f, 0)
end

function lib.AutoCastGlow_Stop(r,key)
    if not r then
        return
    end

    key = key or ""
    if not r["_AutoCastGlow"..key] then
        return false
    else
        GlowFramePool:Release(r["_AutoCastGlow"..key])
    end
end

table.insert(lib.glowList, "Autocast Shine")
lib.startList["Autocast Shine"] = lib.AutoCastGlow_Start
lib.stopList["Autocast Shine"] = lib.AutoCastGlow_Stop

local function ButtonGlowResetter(framePool,frame)
    DriverRemove(frame)
    local parent = frame:GetParent()
    if parent._ButtonGlow then
        parent._ButtonGlow = nil
    end
    frame:Hide()
    frame:ClearAllPoints()
end
local ButtonGlowPool = CreateFramePool("Frame",GlowParent,nil,ButtonGlowResetter)
lib.ButtonGlowPool = ButtonGlowPool

local function CreateScaleAnim(group, target, order, duration, x, y, delay)
    local scale = group:CreateAnimation("Scale")
    scale:SetChildKey(target)
    scale:SetOrder(order)
    scale:SetDuration(duration)
    scale:SetScale(x, y)

    if delay then
        scale:SetStartDelay(delay)
    end
end

local function CreateAlphaAnim(group, target, order, duration, fromAlpha, toAlpha, delay, appear)
    local alpha = group:CreateAnimation("Alpha")
    alpha:SetChildKey(target)
    alpha:SetOrder(order)
    alpha:SetDuration(duration)
    alpha:SetFromAlpha(fromAlpha)
    alpha:SetToAlpha(toAlpha)
    if delay then
        alpha:SetStartDelay(delay)
    end
    if appear then
        table.insert(group.appear, alpha)
    else
        table.insert(group.fade, alpha)
    end
end

local function AnimIn_OnPlay(group)
    local frame = group:GetParent()
    local frameWidth, frameHeight = frame:GetSize()
    frame.spark:SetSize(frameWidth, frameHeight)
    frame.spark:SetAlpha(not(frame.color) and 1.0 or 0.3*frame.color[4])
    frame.innerGlow:SetSize(frameWidth / 2, frameHeight / 2)
    frame.innerGlow:SetAlpha(not(frame.color) and 1.0 or frame.color[4])
    frame.innerGlowOver:SetAlpha(not(frame.color) and 1.0 or frame.color[4])
    frame.outerGlow:SetSize(frameWidth * 2, frameHeight * 2)
    frame.outerGlow:SetAlpha(not(frame.color) and 1.0 or frame.color[4])
    frame.outerGlowOver:SetAlpha(not(frame.color) and 1.0 or frame.color[4])
    frame.ants:SetSize(frameWidth * 0.85, frameHeight * 0.85)
    frame.ants:SetAlpha(0)
    frame:Show()
end

local function AnimIn_OnFinished(group)
    local frame = group:GetParent()
    local frameWidth, frameHeight = frame:GetSize()
    frame.spark:SetAlpha(0)
    frame.innerGlow:SetAlpha(0)
    frame.innerGlow:SetSize(frameWidth, frameHeight)
    frame.innerGlowOver:SetAlpha(0.0)
    frame.outerGlow:SetSize(frameWidth, frameHeight)
    frame.outerGlowOver:SetAlpha(0.0)
    frame.outerGlowOver:SetSize(frameWidth, frameHeight)
    frame.ants:SetAlpha(not(frame.color) and 1.0 or frame.color[4])
end

local function AnimIn_OnStop(group)
    local frame = group:GetParent()
    local frameWidth, frameHeight = frame:GetSize()
    frame.spark:SetAlpha(0)
    frame.innerGlow:SetAlpha(0)
    frame.innerGlowOver:SetAlpha(0.0)
    frame.outerGlowOver:SetAlpha(0.0)
end

local function bgHide(self)
    if self.animOut:IsPlaying() then
        self.animOut:Stop()
        ButtonGlowPool:Release(self)
    end
end

local function bgUpdate(self, elapsed)
    AnimateTexCoords(self.ants, 256, 256, 48, 48, 22, elapsed, self.throttle);
    local cooldown = self:GetParent().cooldown;
    local duration = cooldown and cooldown:IsShown() and cooldown:GetCooldownDuration()
    if((not issecretvalue or not issecretvalue(duration)) and duration and duration > 3000) then
        self:SetAlpha(0.5);
    else
        self:SetAlpha(1.0);
    end
end

local function configureButtonGlow(f,alpha)
    f.spark = f:CreateTexture(nil, "BACKGROUND")
    f.spark:SetPoint("CENTER")
    f.spark:SetAlpha(0)
    f.spark:SetTexture([[Interface\SpellActivationOverlay\IconAlert]])
    f.spark:SetTexCoord(0.00781250, 0.61718750, 0.00390625, 0.26953125)

    f.innerGlow = f:CreateTexture(nil, "ARTWORK")
    f.innerGlow:SetPoint("CENTER")
    f.innerGlow:SetAlpha(0)
    f.innerGlow:SetTexture([[Interface\SpellActivationOverlay\IconAlert]])
    f.innerGlow:SetTexCoord(0.00781250, 0.50781250, 0.27734375, 0.52734375)

    f.innerGlowOver = f:CreateTexture(nil, "ARTWORK")
    f.innerGlowOver:SetPoint("TOPLEFT", f.innerGlow, "TOPLEFT")
    f.innerGlowOver:SetPoint("BOTTOMRIGHT", f.innerGlow, "BOTTOMRIGHT")
    f.innerGlowOver:SetAlpha(0)
    f.innerGlowOver:SetTexture([[Interface\SpellActivationOverlay\IconAlert]])
    f.innerGlowOver:SetTexCoord(0.00781250, 0.50781250, 0.53515625, 0.78515625)

    f.outerGlow = f:CreateTexture(nil, "ARTWORK")
    f.outerGlow:SetPoint("CENTER")
    f.outerGlow:SetAlpha(0)
    f.outerGlow:SetTexture([[Interface\SpellActivationOverlay\IconAlert]])
    f.outerGlow:SetTexCoord(0.00781250, 0.50781250, 0.27734375, 0.52734375)

    f.outerGlowOver = f:CreateTexture(nil, "ARTWORK")
    f.outerGlowOver:SetPoint("TOPLEFT", f.outerGlow, "TOPLEFT")
    f.outerGlowOver:SetPoint("BOTTOMRIGHT", f.outerGlow, "BOTTOMRIGHT")
    f.outerGlowOver:SetAlpha(0)
    f.outerGlowOver:SetTexture([[Interface\SpellActivationOverlay\IconAlert]])
    f.outerGlowOver:SetTexCoord(0.00781250, 0.50781250, 0.53515625, 0.78515625)

    f.ants = f:CreateTexture(nil, "OVERLAY")
    f.ants:SetPoint("CENTER")
    f.ants:SetAlpha(0)
    f.ants:SetTexture([[Interface\SpellActivationOverlay\IconAlertAnts]])

    f.animIn = f:CreateAnimationGroup()
    f.animIn.appear = {}
    f.animIn.fade = {}
    CreateScaleAnim(f.animIn, "spark",          1, 0.2, 1.5, 1.5)
    CreateAlphaAnim(f.animIn, "spark",          1, 0.2, 0, alpha, nil, true)
    CreateScaleAnim(f.animIn, "innerGlow",      1, 0.3, 2, 2)
    CreateScaleAnim(f.animIn, "innerGlowOver",  1, 0.3, 2, 2)
    CreateAlphaAnim(f.animIn, "innerGlowOver",  1, 0.3, alpha, 0, nil, false)
    CreateScaleAnim(f.animIn, "outerGlow",      1, 0.3, 0.5, 0.5)
    CreateScaleAnim(f.animIn, "outerGlowOver",  1, 0.3, 0.5, 0.5)
    CreateAlphaAnim(f.animIn, "outerGlowOver",  1, 0.3, alpha, 0, nil, false)
    CreateScaleAnim(f.animIn, "spark",          1, 0.2, 2/3, 2/3, 0.2)
    CreateAlphaAnim(f.animIn, "spark",          1, 0.2, alpha, 0, 0.2, false)
    CreateAlphaAnim(f.animIn, "innerGlow",      1, 0.2, alpha, 0, 0.3, false)
    CreateAlphaAnim(f.animIn, "ants",           1, 0.2, 0, alpha, 0.3, true)
    f.animIn:SetScript("OnPlay", AnimIn_OnPlay)
    f.animIn:SetScript("OnStop", AnimIn_OnStop)
    f.animIn:SetScript("OnFinished", AnimIn_OnFinished)

    f.animOut = f:CreateAnimationGroup()
    f.animOut.appear = {}
    f.animOut.fade = {}
    CreateAlphaAnim(f.animOut, "outerGlowOver", 1, 0.2, 0, alpha, nil, true)
    CreateAlphaAnim(f.animOut, "ants",          1, 0.2, alpha, 0, nil, false)
    CreateAlphaAnim(f.animOut, "outerGlowOver", 2, 0.2, alpha, 0, nil, false)
    CreateAlphaAnim(f.animOut, "outerGlow",     2, 0.2, alpha, 0, nil, false)
    f.animOut:SetScript("OnFinished", function(self) ButtonGlowPool:Release(self:GetParent())  end)

    f:SetScript("OnHide", bgHide)
end

local function updateAlphaAnim(f,alpha)
    for _,anim in pairs(f.animIn.appear) do
        anim:SetToAlpha(alpha)
    end
    for _,anim in pairs(f.animIn.fade) do
        anim:SetFromAlpha(alpha)
    end
    for _,anim in pairs(f.animOut.appear) do
        anim:SetToAlpha(alpha)
    end
    for _,anim in pairs(f.animOut.fade) do
        anim:SetFromAlpha(alpha)
    end
end

local ButtonGlowTextures = {["spark"] = true,["innerGlow"] = true,["innerGlowOver"] = true,["outerGlow"] = true,["outerGlowOver"] = true,["ants"] = true}

local function noZero(num)
    if num == 0 then
        return 0.001
    else
        return num
    end
end

function lib.ButtonGlow_Start(r,color,frequency,frameLevel)
    if not r then
        return
    end
	frameLevel = frameLevel or 8;
    local throttle
    if frequency and frequency > 0 then
        throttle = 0.25/frequency*0.01
    else
        throttle = 0.01
    end
    if r._ButtonGlow then
        local f = r._ButtonGlow
        local width,height = r:GetSize()
        f:SetFrameLevel(r:GetFrameLevel()+frameLevel)
        f:SetSize(width*1.4 , height*1.4)
        f:SetPoint("TOPLEFT", r, "TOPLEFT", -width * 0.2, height * 0.2)
        f:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", width * 0.2, -height * 0.2)
        f.ants:SetSize(width*1.4*0.85, height*1.4*0.85)
        f.color = color or false
        local alpha = color and color[4] or 1
        updateAlphaAnim(f, alpha)
        for texture in pairs(ButtonGlowTextures) do
            if not color then
                f[texture]:SetDesaturated(nil)
                f[texture]:SetVertexColor(1,1,1)
            else
                f[texture]:SetDesaturated(1)
                if type(color) == "table" and color.GetRGBA then
                    local r, g, b = color:GetRGBA()
                    f[texture]:SetVertexColor(r, g, b)
                else
                    f[texture]:SetVertexColor(color[1],color[2],color[3])
                end
            end
        end
		AnimIn_OnFinished(f.animIn)
        f.outerGlow:SetAlpha(alpha)
        if f.animOut:IsPlaying() then
            f.animOut:Stop()
            f.animIn:Play()
        end
        f.throttle = throttle
    else
        local f, new = ButtonGlowPool:Acquire()
        if new then
            configureButtonGlow(f,color and color[4] or 1)
        else
            updateAlphaAnim(f,color and color[4] or 1)
        end
        r._ButtonGlow = f
        local width,height = r:GetSize()
        f:SetParent(r)
        f:SetFrameLevel(r:GetFrameLevel()+frameLevel)
        f:SetSize(width * 1.4, height * 1.4)
        f:SetPoint("TOPLEFT", r, "TOPLEFT", -width * 0.2, height * 0.2)
        f:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", width * 0.2, -height * 0.2)
        if not(color) then
            f.color = false
            for texture in pairs(ButtonGlowTextures) do
                f[texture]:SetDesaturated(nil)
                f[texture]:SetVertexColor(1,1,1)
            end
        else
            f.color = color
            for texture in pairs(ButtonGlowTextures) do
                f[texture]:SetDesaturated(1)
                if type(color) == "table" and color.GetRGBA then
                    local r, g, b = color:GetRGBA()
                    f[texture]:SetVertexColor(r, g, b)
                else
                    f[texture]:SetVertexColor(color[1],color[2],color[3])
                end
            end
        end
        f.throttle = throttle
        DriverAdd(f, bgUpdate)

        f.animIn:Play()

        if Masque and Masque.UpdateSpellAlert then
            Masque:UpdateSpellAlert(r, f)
        end
    end
end

function lib.ButtonGlow_Stop(r)
    if r._ButtonGlow then
        if r._ButtonGlow.animOut:IsPlaying() then

        elseif r._ButtonGlow.animIn:IsPlaying() then
            r._ButtonGlow.animIn:Stop()
            ButtonGlowPool:Release(r._ButtonGlow)
        elseif r:IsVisible() then
            r._ButtonGlow.animOut:Play()
        else
            ButtonGlowPool:Release(r._ButtonGlow)
        end
    end
end

table.insert(lib.glowList, "Action Button Glow")
lib.startList["Action Button Glow"] = lib.ButtonGlow_Start
lib.stopList["Action Button Glow"] = lib.ButtonGlow_Stop

local function ProcGlowResetter(framePool, frame)
    frame:Hide()
    frame:ClearAllPoints()
    frame:SetScript("OnShow", nil)
    frame:SetScript("OnHide", nil)
    local parent = frame:GetParent()
    if frame.key and parent[frame.key] then
        parent[frame.key] = nil
    end
end

local ProcGlowPool = CreateFramePool("Frame", GlowParent, nil, ProcGlowResetter)
lib.ProcGlowPool = ProcGlowPool

local function InitProcGlow(f)
    f.ProcStart = f:CreateTexture(nil, "ARTWORK")
    f.ProcStart:SetBlendMode("ADD")
    f.ProcStart:SetAtlas("UI-HUD-ActionBar-Proc-Start-Flipbook")
    f.ProcStart:SetAlpha(1)
    f.ProcStart:SetSize(150, 150)
    f.ProcStart:SetPoint("CENTER")

    f.ProcLoop = f:CreateTexture(nil, "ARTWORK")
    f.ProcLoop:SetAtlas("UI-HUD-ActionBar-Proc-Loop-Flipbook")
    f.ProcLoop:SetAlpha(0)
    f.ProcLoop:SetAllPoints()

    f.ProcLoopAnim = f:CreateAnimationGroup()
    f.ProcLoopAnim:SetLooping("REPEAT")
    f.ProcLoopAnim:SetToFinalAlpha(true)

    local alphaRepeat = f.ProcLoopAnim:CreateAnimation("Alpha")
    alphaRepeat:SetChildKey("ProcLoop")
    alphaRepeat:SetFromAlpha(1)
    alphaRepeat:SetToAlpha(1)
    alphaRepeat:SetDuration(.001)
    alphaRepeat:SetOrder(0)
    f.ProcLoopAnim.alphaRepeat = alphaRepeat

    local flipbookRepeat = f.ProcLoopAnim:CreateAnimation("FlipBook")
    flipbookRepeat:SetChildKey("ProcLoop")
    flipbookRepeat:SetDuration(1)
    flipbookRepeat:SetOrder(0)
    flipbookRepeat:SetFlipBookRows(6)
    flipbookRepeat:SetFlipBookColumns(5)
    flipbookRepeat:SetFlipBookFrames(30)
    flipbookRepeat:SetFlipBookFrameWidth(0)
    flipbookRepeat:SetFlipBookFrameHeight(0)
    f.ProcLoopAnim.flipbookRepeat = flipbookRepeat

    f.ProcStartAnim = f:CreateAnimationGroup()
    f.ProcStartAnim:SetToFinalAlpha(true)

    local flipbookStartAlphaIn = f.ProcStartAnim:CreateAnimation("Alpha")
    flipbookStartAlphaIn:SetChildKey("ProcStart")
    flipbookStartAlphaIn:SetDuration(.001)
    flipbookStartAlphaIn:SetOrder(0)
    flipbookStartAlphaIn:SetFromAlpha(1)
    flipbookStartAlphaIn:SetToAlpha(1)

    local flipbookStart = f.ProcStartAnim:CreateAnimation("FlipBook")
    flipbookStart:SetChildKey("ProcStart")
    flipbookStart:SetDuration(0.7)
    flipbookStart:SetOrder(1)
    flipbookStart:SetFlipBookRows(6)
    flipbookStart:SetFlipBookColumns(5)
    flipbookStart:SetFlipBookFrames(30)
    flipbookStart:SetFlipBookFrameWidth(0)
    flipbookStart:SetFlipBookFrameHeight(0)

    local flipbookStartAlphaOut = f.ProcStartAnim:CreateAnimation("Alpha")
    flipbookStartAlphaOut:SetChildKey("ProcStart")
    flipbookStartAlphaOut:SetDuration(.001)
    flipbookStartAlphaOut:SetOrder(2)
    flipbookStartAlphaOut:SetFromAlpha(1)
    flipbookStartAlphaOut:SetToAlpha(0)

    f.ProcStartAnim.flipbookStart = flipbookStart
    f.ProcStartAnim:SetScript("OnFinished", function(self)
        self:GetParent().ProcLoopAnim:Play()
        self:GetParent().ProcLoop:Show()
    end)

end

local function SetupProcGlow(f, options)
    f.key = "_ProcGlow" .. options.key
    f:SetScript("OnHide", function(self)
        if self.ProcStartAnim:IsPlaying() then
            self.ProcStartAnim:Stop()
        end
        if self.ProcLoopAnim:IsPlaying() then
            self.ProcLoopAnim:Stop()
        end
    end)
    f:SetScript("OnShow", function(self)
        if self.startAnim then
            if not self.ProcStartAnim:IsPlaying() and not self.ProcLoopAnim:IsPlaying() then

                local width, height = self:GetSize()
                self.ProcStart:SetSize((width / 42 * 150) / 1.4, (height / 42 * 150) / 1.4)
                self.ProcStart:Show()
                self.ProcLoop:Hide()
                self.ProcStartAnim:Play()
            end
        else
            if not self.ProcLoopAnim:IsPlaying() then
                self.ProcStart:Hide()
                self.ProcLoop:Show()
                self.ProcLoopAnim:Play()
            end
        end
    end)
    if not options.color then
        f.ProcStart:SetDesaturated(nil)
        f.ProcStart:SetVertexColor(1, 1, 1, 1)
        f.ProcLoop:SetDesaturated(nil)
        f.ProcLoop:SetVertexColor(1, 1, 1, 1)
    else
        f.ProcStart:SetDesaturated(1)
        f.ProcStart:SetVertexColor(options.color[1], options.color[2], options.color[3], options.color[4])
        f.ProcLoop:SetDesaturated(1)
        f.ProcLoop:SetVertexColor(options.color[1], options.color[2], options.color[3], options.color[4])
    end
    f.ProcLoopAnim.flipbookRepeat:SetDuration(options.duration)
    f.startAnim = options.startAnim
end

local ProcGlowDefaults = {
    frameLevel = 8,
    color = nil,
    startAnim = true,
    xOffset = 0,
    yOffset = 0,
    duration = 1,
    key = ""
}

function lib.ProcGlow_Start(r, options)
    if not r then
        return
    end
    options = options or {}
    setmetatable(options, { __index = ProcGlowDefaults })
    local key = "_ProcGlow" .. options.key
    local f, new
    if r[key] then
        f = r[key]
    else
        f, new = ProcGlowPool:Acquire()
        if new then
            InitProcGlow(f)
        end
        r[key] = f
    end
    f:SetParent(r)
    f:SetFrameLevel(r:GetFrameLevel() + options.frameLevel)

    local width, height = r:GetSize()
    local xOffset = options.xOffset + width * 0.2
    local yOffset = options.yOffset + height * 0.2
    f:SetPoint("TOPLEFT", r, "TOPLEFT", -xOffset, yOffset)
    f:SetPoint("BOTTOMRIGHT", r, "BOTTOMRIGHT", xOffset, -yOffset)

    SetupProcGlow(f, options)
    f:Show()
end

function lib.ProcGlow_Stop(r, key)
    key = key or ""
    local f = r["_ProcGlow" .. key]
    if f then
        ProcGlowPool:Release(f)
    end
end

table.insert(lib.glowList, "Proc Glow")
lib.startList["Proc Glow"] = lib.ProcGlow_Start
lib.stopList["Proc Glow"] = lib.ProcGlow_Stop

local LOOP_EPS = 0.0001

local function AttachColor(t, color)
    if type(color) == "table" and color.GetRGBA then
        t:SetVertexColor(color:GetRGBA())
    else
        t:SetVertexColor(color[1], color[2], color[3], color[4])
    end
end

local function AttachTextures(f, N, texture, texCoord, desaturated, color, parents)
    f.textures = f.textures or {}
    for i = 1, N do
        local t = f.textures[i]
        if not t then
            local p = parents and parents[(i - 1) % #parents + 1] or f
            t = p:CreateTexture(nil, "ARTWORK", nil, 7)
            t:SetTexture(texture)
            t:SetTexCoord(texCoord[1], texCoord[2], texCoord[3], texCoord[4])
            t:SetDesaturated(desaturated)
            if not isRetail and texture == textureList.shine then
                t:SetBlendMode("ADD")
            end
            f.textures[i] = t
        end
        AttachColor(t, color)
        if f._glowEngineShown then
            t:SetAlpha(1)
        else
            t:Show()
        end
    end
    for i = N + 1, #f.textures do
        if f._glowEngineShown then
            f.textures[i]:SetAlpha(0)
        else
            f.textures[i]:Hide()
        end
    end
end

local function AttachMask(f, idx, inset)
    f.masks = f.masks or {}
    if not f.masks[idx] then
        f.masks[idx] = f:CreateMaskTexture()
        f.masks[idx]:SetTexture(textureList.empty, "CLAMPTOWHITE", "CLAMPTOWHITE")
    end
    f.masks[idx]:SetPoint("TOPLEFT", f, "TOPLEFT", inset, -inset)
    f.masks[idx]:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -inset, inset)
    f.masks[idx]:Show()
    return f.masks[idx]
end

local function StopAnims(f)
    if f._glowAnims then
        for _, ag in ipairs(f._glowAnims) do ag:Stop() end
    end
    f._glowAnimOn = nil
end

local function PlayAnims(f)
    if f._glowAnimOn then return end
    if f._glowAnims then
        for _, ag in ipairs(f._glowAnims) do ag:Play() end
    end
    f._glowAnimOn = true
end

local function RetimeAnims(f, period)
    if f._glowPeriod == period then return end
    StopAnims(f)
    local t = f._glowTimed
    if t then
        for i = 1, #t, 2 do t[i]:SetDuration(period * t[i + 1]) end
    end
    f._glowPeriod = period
end

local function AttachKind(f, kind)
    if f._glowKind == kind then return end
    if f._glowKind then
        lib.Glow_Detach(f)
        f.textures = nil
    end
    f._glowKind = kind
    f._glowAnims, f._glowTimed, f._glowGeo, f._glowPeriod = nil, nil, nil, nil
end

local function BuildLegLoop(ag, legs, perimeter, period, into, timed, mult)
    mult = mult or 1
    if period < 0 then
        local rev = {}
        for i = #legs, 1, -1 do
            local L = legs[i]
            rev[#rev + 1] = { L[1], -L[2], -L[3], L[4] }
        end
        legs, into, period = rev, perimeter - into, -period
    end
    into = into % perimeter
    local n, leg, ox, oy = #legs, 1, 0, 0
    while leg < n and into >= legs[leg][1] do
        into = into - legs[leg][1]
        ox, oy = ox + legs[leg][2], oy + legs[leg][3]
        leg = leg + 1
    end
    local cur = legs[leg]
    local frac = into / cur[1]
    if frac > 1 then frac = 1 end
    ox, oy = ox + cur[2] * frac, oy + cur[3] * frac

    ag:SetLooping("REPEAT")
    local order = 0
    local function piece(L, f0, f1)
        local part = (f1 - f0) * L[1]
        if part <= LOOP_EPS then return end
        order = order + 1
        local share = part / perimeter * mult
        local tr = ag:CreateAnimation("Translation")
        tr:SetOffset(L[2] * (f1 - f0), L[3] * (f1 - f0))
        tr:SetDuration(period * share)
        tr:SetOrder(order)
        tr:SetSmoothing("NONE")
        timed[#timed + 1] = tr
        timed[#timed + 1] = share
        if L[4] then
            local a = ag:CreateAnimation("Alpha")
            a:SetFromAlpha(L[4])
            a:SetToAlpha(L[4])
            a:SetDuration(period * share)
            a:SetOrder(order)
            timed[#timed + 1] = a
            timed[#timed + 1] = share
        end
    end
    piece(cur, frac, 1)
    for i = leg + 1, n do piece(legs[i], 0, 1) end
    for i = 1, leg - 1 do piece(legs[i], 0, 1) end
    piece(cur, 0, frac)
    return ox, oy
end

local function PeriodOf(frequency, default)
    if frequency and (frequency > 0 or frequency < 0) then return 1 / frequency end
    return default
end

function lib.PixelGlow_Attach(f, color, N, frequency, length, th, width, height)
    if not f then return end
    color = color or {0.95, 0.95, 0.32, 1}
    if not (N and N > 0) then N = 8 end
    local period = PeriodOf(frequency, 4)
    length = length or math.floor((width + height) * (2 / N - 0.1))
    length = min(length, min(width, height))
    th = th or 1
    local short = min(width, height)
    if length >= short then length = short - 1 end
    if not (length > 0 and short > th) then return end

    AttachKind(f, "pixel")
    if not f._pxClipV then
        f._pxClipV = CreateFrame("Frame", nil, f)
        f._pxClipV:SetAllPoints(f)
        f._pxClipV:SetClipsChildren(true)
        f._pxClipH = CreateFrame("Frame", nil, f)
        f._pxClipH:SetClipsChildren(true)
    end
    f._pxClipH:ClearAllPoints()
    f._pxClipH:SetPoint("TOPLEFT", f, "TOPLEFT", th, 0)
    f._pxClipH:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -th, 0)

    AttachTextures(f, 2 * N, textureList.white, {0, 1, 0, 1}, nil, color, {f._pxClipH, f._pxClipV})
    local bgMask = AttachMask(f, 2, th + 1)
    if not f.bg then
        f.bg = f:CreateTexture(nil, "ARTWORK", nil, 6)
        f.bg:SetColorTexture(0.1, 0.1, 0.1, 0.8)
        f.bg:SetAllPoints(f)
        f.bg:AddMaskTexture(bgMask)
    end
    if f._glowEngineShown then
        f.bg:SetAlpha(1)
    else
        f.bg:Show()
    end

    local w, h, L = width, height, length
    local geo = w .. ":" .. h .. ":" .. N .. ":" .. L .. ":" .. th .. ":" .. (period < 0 and "-" or "+")
    if f._glowGeo ~= geo then
        StopAnims(f)
        local P = 2 * (w + h)
        local legsV = {
            { h + L, 0, h + L, 1 },
            { w - L, w - th, 0, 0 },
            { h + L, 0, -(h + L), 1 },
            { w - L, -(w - th), 0, 0 },
        }
        local legsH = {
            { w + L, w + L, 0, 1 },
            { h - L, 0, -(h - th), 0 },
            { w + L, -(w + L), 0, 1 },
            { h - L, 0, h - th, 0 },
        }
        local anims, timed = {}, {}
        for k = 1, N do
            local s = P * (k - 1) / N
            local H, V = f.textures[2 * k - 1], f.textures[2 * k]

            local ag = H:CreateAnimationGroup()
            local ox, oy = BuildLegLoop(ag, legsH, P, period, s - (h - L / 2), timed)
            H:ClearAllPoints()
            H:SetSize(L, th)
            H:SetPoint("TOPLEFT", f, "TOPLEFT", -L + ox, oy)
            anims[#anims + 1] = ag

            ag = V:CreateAnimationGroup()
            ox, oy = BuildLegLoop(ag, legsV, P, period, s + L / 2, timed)
            V:ClearAllPoints()
            V:SetSize(th, L)
            V:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", ox, -L + oy)
            anims[#anims + 1] = ag
        end
        f._glowAnims, f._glowTimed = anims, timed
        f._glowGeo, f._glowPeriod = geo, math.abs(period)
    else
        RetimeAnims(f, math.abs(period))
    end
    PlayAnims(f)
end

function lib.AutoCastGlow_Attach(f, color, N, frequency, scale, width, height)
    if not f then return end
    color = color or {0.95, 0.95, 0.32, 1}
    if not (N and N > 0) then N = 4 end
    local period = PeriodOf(frequency, 8)
    scale = scale or 1
    local w, h = width, height
    if not (w > 0 and h > 0) then return end

    AttachKind(f, "shine")
    AttachTextures(f, N * 4, textureList.shine, shineCoords, true, color)
    local sizes = {7, 6, 5, 4}
    for k, size in pairs(sizes) do
        for i = 1, N do
            f.textures[i + N * (k - 1)]:SetSize(size * scale, size * scale)
        end
    end

    local geo = w .. ":" .. h .. ":" .. N .. ":" .. (period < 0 and "-" or "+")
    if f._glowGeo ~= geo then
        StopAnims(f)
        local P = 2 * (w + h)
        local legs = { { h, 0, h }, { w, w, 0 }, { h, 0, -h }, { w, -w, 0 } }
        local space = P / N
        local anims, timed = {}, {}
        for k = 1, 4 do
            for i = 1, N do
                local t = f.textures[i + N * (k - 1)]
                local ag = t:CreateAnimationGroup()
                local ox, oy = BuildLegLoop(ag, legs, P, period, space * i, timed, k)
                t:ClearAllPoints()
                t:SetPoint("CENTER", f, "BOTTOMLEFT", ox, oy)
                anims[#anims + 1] = ag
            end
        end
        f._glowAnims, f._glowTimed = anims, timed
        f._glowGeo, f._glowPeriod = geo, math.abs(period)
    else
        RetimeAnims(f, math.abs(period))
    end
    PlayAnims(f)
end

function lib.ButtonGlow_Attach(f, color, frequency, width, height)
    if not f then return end
    local alpha = color and color[4] or 1
    local throttle = 0.01
    if frequency and frequency > 0 then throttle = 0.25 / frequency * 0.01 end

    AttachKind(f, "normal")
    if not f.ants then
        f.spark = f:CreateTexture(nil, "BACKGROUND")
        f.spark:SetPoint("CENTER")
        f.spark:SetAlpha(0)
        f.spark:SetTexture([[Interface\SpellActivationOverlay\IconAlert]])
        f.spark:SetTexCoord(0.00781250, 0.61718750, 0.00390625, 0.26953125)

        f.outerGlow = f:CreateTexture(nil, "ARTWORK")
        f.outerGlow:SetPoint("CENTER")
        f.outerGlow:SetTexture([[Interface\SpellActivationOverlay\IconAlert]])
        f.outerGlow:SetTexCoord(0.00781250, 0.50781250, 0.27734375, 0.52734375)

        f.ants = f:CreateTexture(nil, "OVERLAY")
        f.ants:SetPoint("CENTER")
        f.ants:SetTexture([[Interface\SpellActivationOverlay\IconAlertAnts]])

        f.animIn = f:CreateAnimationGroup()
        f.animIn.appear = {}
        f.animIn.fade = {}
        CreateScaleAnim(f.animIn, "spark", 1, 0.2, 1.5, 1.5)
        CreateAlphaAnim(f.animIn, "spark", 1, 0.2, 0, alpha, nil, true)
        CreateScaleAnim(f.animIn, "spark", 2, 0.2, 2 / 3, 2 / 3)
        CreateAlphaAnim(f.animIn, "spark", 2, 0.2, alpha, 0, nil, false)
    end
    if not f._antsAnims then
        local ag = f.ants:CreateAnimationGroup()
        ag:SetLooping("REPEAT")
        local fb = ag:CreateAnimation("FlipBook")
        fb:SetOrder(1)
        fb:SetFlipBookRows(5)
        fb:SetFlipBookColumns(5)
        fb:SetFlipBookFrames(22)
        fb:SetFlipBookFrameWidth(48)
        fb:SetFlipBookFrameHeight(48)
        f._antsAnims, f._antsTimed = { ag }, { fb, 22 }
    end
    f.spark:SetSize(width, height)
    f.outerGlow:SetSize(width, height)
    f.ants:SetSize(width * 0.85, height * 0.85)
    for _, tex in pairs({f.spark, f.outerGlow, f.ants}) do
        if color then
            tex:SetDesaturated(1)
            if type(color) == "table" and color.GetRGBA then
                local r, g, b = color:GetRGBA()
                tex:SetVertexColor(r, g, b)
            else
                tex:SetVertexColor(color[1], color[2], color[3])
            end
        else
            tex:SetDesaturated(nil)
            tex:SetVertexColor(1, 1, 1)
        end
    end
    f.outerGlow:SetAlpha(alpha)
    f.ants:SetAlpha(alpha)
    for _, anim in pairs(f.animIn.appear) do anim:SetToAlpha(alpha) end
    for _, anim in pairs(f.animIn.fade) do anim:SetFromAlpha(alpha) end

    f._glowAnims, f._glowTimed = f._antsAnims, f._antsTimed
    RetimeAnims(f, throttle)
    PlayAnims(f)
    return f.animIn
end

function lib.ProcGlow_Attach(f, color, duration, width, height)
    if not f then return end
    AttachKind(f, "proc")
    if not f.ProcLoop then
        f.ProcLoop = f:CreateTexture(nil, "ARTWORK")
        f.ProcLoop:SetAtlas("UI-HUD-ActionBar-Proc-Loop-Flipbook")
        f.ProcLoop:SetAlpha(0)
        f.ProcLoop:SetAllPoints(f)

        f.ProcLoopAnim = f:CreateAnimationGroup()
        f.ProcLoopAnim:SetLooping("REPEAT")
        f.ProcLoopAnim:SetToFinalAlpha(true)

        local alphaRepeat = f.ProcLoopAnim:CreateAnimation("Alpha")
        alphaRepeat:SetChildKey("ProcLoop")
        alphaRepeat:SetFromAlpha(1)
        alphaRepeat:SetToAlpha(1)
        alphaRepeat:SetDuration(.001)
        alphaRepeat:SetOrder(0)

        local flipbookRepeat = f.ProcLoopAnim:CreateAnimation("FlipBook")
        flipbookRepeat:SetChildKey("ProcLoop")
        flipbookRepeat:SetOrder(0)
        flipbookRepeat:SetFlipBookRows(6)
        flipbookRepeat:SetFlipBookColumns(5)
        flipbookRepeat:SetFlipBookFrames(30)
        flipbookRepeat:SetFlipBookFrameWidth(0)
        flipbookRepeat:SetFlipBookFrameHeight(0)
        f.ProcLoopAnim.flipbookRepeat = flipbookRepeat
    end
    if color then
        f.ProcLoop:SetDesaturated(1)
        f.ProcLoop:SetVertexColor(color[1], color[2], color[3], color[4])
    else
        f.ProcLoop:SetDesaturated(nil)
        f.ProcLoop:SetVertexColor(1, 1, 1, 1)
    end
    f._glowAnims, f._glowTimed = { f.ProcLoopAnim }, { f.ProcLoopAnim.flipbookRepeat, 1 }
    RetimeAnims(f, duration or 1)
    PlayAnims(f)
    return nil
end

function lib.Glow_Suspend() end

function lib.Glow_Resume() end

function lib.Glow_Regions(f)
    local out = {}
    if not f then return out end
    if f.textures then
        for i = 1, #f.textures do out[#out + 1] = f.textures[i] end
    end
    if f.bg then out[#out + 1] = f.bg end
    if f.spark then out[#out + 1] = f.spark end
    if f.outerGlow then out[#out + 1] = f.outerGlow end
    if f.ants then out[#out + 1] = f.ants end
    if f.ProcLoop then out[#out + 1] = f.ProcLoop end
    return out
end

function lib.Glow_Detach(f)
    if not f then return end
    StopAnims(f)
    local engine = f._glowEngineShown
    if f.textures then
        for _, t in pairs(f.textures) do
            if engine then t:SetAlpha(0) else t:Hide() end
        end
    end
    if f.bg then
        if engine then f.bg:SetAlpha(0) else f.bg:Hide() end
    end
    if f.outerGlow then f.outerGlow:SetAlpha(0) end
    if f.ants then f.ants:SetAlpha(0) end
    if f.ProcLoop then f.ProcLoop:SetAlpha(0) end
end

do
    local SOLID = "Interface\\Buttons\\WHITE8X8"
    local STYLES = { halo = true, sweep = true, pulse = true }
    lib.BarGlowStyles = { "halo", "sweep", "pulse" }

    local CS, CE = 0.0625, 0.9375
    local EDGE_UV = {
        TopLeftCorner     = { 0.5078125, CS, 0.5078125, CE, 0.6171875, CS, 0.6171875, CE },
        TopRightCorner    = { 0.6328125, CS, 0.6328125, CE, 0.7421875, CS, 0.7421875, CE },
        BottomLeftCorner  = { 0.7578125, CS, 0.7578125, CE, 0.8671875, CS, 0.8671875, CE },
        BottomRightCorner = { 0.8828125, CS, 0.8828125, CE, 0.9921875, CS, 0.9921875, CE },
        TopEdge           = { 0.2578125, CE, 0.3671875, CE, 0.2578125, CS, 0.3671875, CS },
        BottomEdge        = { 0.3828125, CE, 0.4921875, CE, 0.3828125, CS, 0.4921875, CS },
        LeftEdge          = { 0.0078125, CS, 0.0078125, CE, 0.1171875, CS, 0.1171875, CE },
        RightEdge         = { 0.1328125, CS, 0.1328125, CE, 0.2421875, CS, 0.2421875, CE },
    }
    local CORNER_POINT = { TopLeftCorner = "TOPLEFT", TopRightCorner = "TOPRIGHT",
                           BottomLeftCorner = "BOTTOMLEFT", BottomRightCorner = "BOTTOMRIGHT" }
    local EDGES = {
        TopEdge    = { "TopLeftCorner", "TOPRIGHT", "TopRightCorner", "BOTTOMLEFT" },
        BottomEdge = { "BottomLeftCorner", "TOPRIGHT", "BottomRightCorner", "BOTTOMLEFT" },
        LeftEdge   = { "TopLeftCorner", "BOTTOMLEFT", "BottomLeftCorner", "TOPRIGHT" },
        RightEdge  = { "TopRightCorner", "BOTTOMLEFT", "BottomRightCorner", "TOPRIGHT" },
    }

    local PULSE_PERIOD, PULSE_FADE, PULSE_STEP = 1.0, 0.45, 0.11
    local PULSE_ALPHA = { 1, 0.8, 0.6 }

    local function Soft(t)
        if t.SetSnapToPixelGrid then
            t:SetSnapToPixelGrid(false)
            t:SetTexelSnappingBias(0)
        end
        return t
    end

    local function Clamp(v, lo, hi)
        if v < lo then return lo elseif v > hi then return hi end
        return v
    end

    local function Lighten(r, g, b, k)
        return r + (1 - r) * k, g + (1 - g) * k, b + (1 - b) * k
    end

    local function NewRing(parent, edgeFile)
        local fr = CreateFrame("Frame", nil, parent)
        local ring = { frame = fr, tex = {} }
        for name, uv in pairs(EDGE_UV) do
            local t = Soft(fr:CreateTexture(nil, "ARTWORK"))
            if edgeFile then t:SetTexture(edgeFile) end
            t:SetTexCoord(uv[1], uv[2], uv[3], uv[4], uv[5], uv[6], uv[7], uv[8])
            t:SetBlendMode("ADD")
            ring.tex[name] = t
        end
        for name, p in pairs(CORNER_POINT) do ring.tex[name]:SetPoint(p, fr, p, 0, 0) end
        for name, a in pairs(EDGES) do
            local t = ring.tex[name]
            t:SetPoint("TOPLEFT", ring.tex[a[1]], a[2], 0, 0)
            t:SetPoint("BOTTOMRIGHT", ring.tex[a[3]], a[4], 0, 0)
        end
        return ring
    end

    local function PlaceRing(ring, host, outset, thick, r, g, b, a)
        local fr, d = ring.frame, outset + thick
        fr:ClearAllPoints()
        fr:SetPoint("TOPLEFT", host, "TOPLEFT", -d, d)
        fr:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", d, -d)
        for name in pairs(CORNER_POINT) do ring.tex[name]:SetSize(thick, thick) end
        for _, t in pairs(ring.tex) do t:SetVertexColor(r, g, b, a) end
    end

    local function NewLines(parent)
        local lines = {}
        for i = 1, 4 do
            local t = Soft(parent:CreateTexture(nil, "OVERLAY"))
            t:SetTexture(SOLID)
            lines[i] = t
        end
        return lines
    end

    local function PlaceLines(lines, host, th, r, g, b, a)
        local top, bottom, left, right = lines[1], lines[2], lines[3], lines[4]
        top:ClearAllPoints()
        top:SetPoint("TOPLEFT", host, "TOPLEFT", 0, 0)
        top:SetPoint("TOPRIGHT", host, "TOPRIGHT", 0, 0)
        top:SetHeight(th)
        bottom:ClearAllPoints()
        bottom:SetPoint("BOTTOMLEFT", host, "BOTTOMLEFT", 0, 0)
        bottom:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", 0, 0)
        bottom:SetHeight(th)
        left:ClearAllPoints()
        left:SetPoint("TOPLEFT", host, "TOPLEFT", 0, -th)
        left:SetPoint("BOTTOMLEFT", host, "BOTTOMLEFT", 0, th)
        left:SetWidth(th)
        right:ClearAllPoints()
        right:SetPoint("TOPRIGHT", host, "TOPRIGHT", 0, -th)
        right:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", 0, th)
        right:SetWidth(th)
        for i = 1, 4 do lines[i]:SetVertexColor(r, g, b, a) end
    end

    local function StopGroups(g)
        for _, ag in ipairs(g.groups) do ag:Stop() end
    end

    local function PlayGroups(g)
        for _, ag in ipairs(g.groups) do
            if not ag:IsPlaying() then ag:Play() end
        end
    end

    local function Build(host, style, edgeFile)
        local g = { style = style, groups = {}, on = false }
        local root = CreateFrame("Frame", nil, host)
        root:SetAllPoints(host)
        root:Hide()
        g.root = root
        g.lineHost = CreateFrame("Frame", nil, root)
        g.lineHost:SetAllPoints(root)
        g.lines = NewLines(g.lineHost)

        if style == "halo" then
            g.breath = CreateFrame("Frame", nil, root)
            g.breath:SetAllPoints(root)
            g.rings = { NewRing(g.breath, edgeFile), NewRing(g.breath, edgeFile) }
            local ag = g.breath:CreateAnimationGroup()
            ag:SetLooping("BOUNCE")
            local a = ag:CreateAnimation("Alpha")
            a:SetFromAlpha(1)
            a:SetToAlpha(0.35)
            a:SetDuration(0.55)
            a:SetSmoothing("IN_OUT")
            g.groups[1] = ag
        elseif style == "sweep" then
            g.rings = { NewRing(root, edgeFile) }
            g.clip = CreateFrame("Frame", nil, root)
            g.clip:SetAllPoints(root)
            g.clip:SetClipsChildren(true)
            g.band = CreateFrame("Frame", nil, g.clip)
            g.bandL = g.band:CreateTexture(nil, "OVERLAY")
            g.bandL:SetTexture(SOLID)
            g.bandL:SetBlendMode("ADD")
            g.bandL:SetPoint("TOPLEFT", g.band, "TOPLEFT", 0, 0)
            g.bandL:SetPoint("BOTTOMRIGHT", g.band, "BOTTOM", 0, 0)
            g.bandR = g.band:CreateTexture(nil, "OVERLAY")
            g.bandR:SetTexture(SOLID)
            g.bandR:SetBlendMode("ADD")
            g.bandR:SetPoint("TOPLEFT", g.band, "TOP", 0, 0)
            g.bandR:SetPoint("BOTTOMRIGHT", g.band, "BOTTOMRIGHT", 0, 0)
            local ag = g.band:CreateAnimationGroup()
            ag:SetLooping("REPEAT")
            g.move = ag:CreateAnimation("Translation")
            g.move:SetDuration(0.75)
            g.move:SetEndDelay(0.4)
            g.groups[1] = ag
        else
            g.rings = { NewRing(root, edgeFile), NewRing(root, edgeFile), NewRing(root, edgeFile) }
            for i, ring in ipairs(g.rings) do
                ring.frame:SetAlpha(0)
                local delay = (i - 1) * PULSE_STEP
                local ag = ring.frame:CreateAnimationGroup()
                ag:SetLooping("REPEAT")
                local a = ag:CreateAnimation("Alpha")
                a:SetFromAlpha(1)
                a:SetToAlpha(0)
                a:SetStartDelay(delay)
                a:SetDuration(PULSE_FADE)
                a:SetEndDelay(PULSE_PERIOD - PULSE_FADE - delay)
                a:SetSmoothing("OUT")
                g.groups[#g.groups + 1] = ag
            end
            local ag = g.lineHost:CreateAnimationGroup()
            ag:SetLooping("REPEAT")
            local a = ag:CreateAnimation("Alpha")
            a:SetFromAlpha(1)
            a:SetToAlpha(0.4)
            a:SetDuration(PULSE_FADE)
            a:SetEndDelay(PULSE_PERIOD - PULSE_FADE)
            a:SetSmoothing("OUT")
            g.groups[#g.groups + 1] = ag
        end

        root:SetScript("OnShow", function() if g.on then PlayGroups(g) end end)
        return g
    end

    local function Configure(g, color, opts)
        local r, gr, b, a = color[1] or 1, color[2] or 1, color[3] or 1, color[4] or 1
        local W, H = tonumber(opts.width) or 200, tonumber(opts.height) or 20
        local px = tonumber(opts.px) or 1
        local lr, lg, lb = Lighten(r, gr, b, 0.55)
        local root = g.root
        PlaceLines(g.lines, g.lineHost, 2 * px, lr, lg, lb, a)
        if g.style == "halo" then
            local thick = Clamp(H * 0.7, 10, 18)
            PlaceRing(g.rings[1], root, 0, thick, r, gr, b, 0.75 * a)
            PlaceRing(g.rings[2], root, 0, thick * 0.45, lr, lg, lb, a)
        elseif g.style == "sweep" then
            PlaceRing(g.rings[1], root, 0, Clamp(H * 0.4, 6, 10), r, gr, b, 0.85 * a)
            local bw = Clamp(H * 3, 36, 96)
            if bw > W * 0.6 then bw = W * 0.6 end
            g.band:ClearAllPoints()
            g.band:SetSize(bw, H)
            g.band:SetPoint("RIGHT", g.clip, "LEFT", 0, 0)
            local br, bg, bb = Lighten(r, gr, b, 0.75)
            if g.bandL.SetGradient and CreateColor then
                local clear, peak = CreateColor(br, bg, bb, 0), CreateColor(br, bg, bb, 0.9 * a)
                g.bandL:SetGradient("HORIZONTAL", clear, peak)
                g.bandR:SetGradient("HORIZONTAL", peak, clear)
            else
                g.bandL:SetVertexColor(br, bg, bb, 0.45 * a)
                g.bandR:SetVertexColor(br, bg, bb, 0.45 * a)
            end
            g.move:SetOffset(W + bw, 0)
        else
            local step = Clamp(H * 0.28, 4, 7)
            for i, ring in ipairs(g.rings) do
                PlaceRing(ring, root, (i - 1) * step, step * 1.8, r, gr, b, PULSE_ALPHA[i] * a)
            end
        end
    end

    local function Off(g)
        g.on = false
        StopGroups(g)
        g.root:Hide()
    end

    function lib.BarGlow_Start(host, style, color, opts)
        if not host then return false end
        if not STYLES[style] then style = "halo" end
        color, opts = color or {}, opts or {}
        local all = host._barGlow
        if not all then
            all = {}
            host._barGlow = all
        end
        for st, o in pairs(all) do
            if st ~= style and o.on then Off(o) end
        end
        local g = all[style]
        if not g then
            g = Build(host, style, opts.edgeFile)
            all[style] = g
        end
        local sig = string.format("%.3f,%.3f,%.3f,%.3f,%.2f,%.2f,%.4f", color[1] or 1, color[2] or 1, color[3] or 1,
            color[4] or 1, tonumber(opts.width) or 200, tonumber(opts.height) or 20, tonumber(opts.px) or 1)
        if g.sig ~= sig then
            StopGroups(g)
            Configure(g, color, opts)
            g.sig = sig
        end
        g.on = true
        g.root:Show()
        PlayGroups(g)
        return true
    end

    function lib.BarGlow_Stop(host)
        local all = host and host._barGlow
        if not all then return end
        for _, g in pairs(all) do
            if g.on then Off(g) end
        end
    end
end
