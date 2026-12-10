WW = {}
local lib_meta = {}
local wrapper_meta = {}
_G.WidgetWrapper = WW
local SupportedTypes = {"Frame", "Button", "CheckButton", "ColorSelect", "Cooldown", "GameTooltip", "ScrollFrame", "SimpleHTML", "Slider", "StatusBar", "EditBox", "MessageFrame", "ScrollingMessageFrame", "Model", "PlayerModel", "DressUpModel", "TabardModel", "Minimap", "ArchaeologyDigSiteFrame", "MovieFrame", "QuestPOIFrame", }
for i=1, #SupportedTypes do SupportedTypes[SupportedTypes[i]] = true end
local CALLING_ARGS = {}
local CALLING_ARGS_LEN = 0

local function transferArgs(...)
    table.wipe(CALLING_ARGS)
    CALLING_ARGS_LEN = select("#", ...)

    for i=1, CALLING_ARGS_LEN do
        local argi = select(i,...)

        if argi and getmetatable(argi)==wrapper_meta then
            CALLING_ARGS[i] = argi._F
        else
            CALLING_ARGS[i] = argi
        end
    end
end

lib_meta.__index = function(lib, key)
    local func

    if SupportedTypes[key] then
        func = function(self, ...)
            transferArgs(...);
            local frame = CreateFrame(key, unpack(CALLING_ARGS,1,CALLING_ARGS_LEN))

            return self:Wrap(frame)
        end

        lib[key] = func

        return func
    elseif  key == "Font" then
        func = function(self, ...)
            local font = CreateFont(...)

            return self:Wrap(font)
        end

        lib[key] = func

        return func
    end
end

local MAX_REUSE = 10;
local REUSE_WRAPPERS = {}

function WW:Wrap(frame, keep)
    if getmetatable(frame) == wrapper_meta then return frame end
    if frame.__wrapper then return frame.__wrapper end
    local wrapper = table.remove(REUSE_WRAPPERS) or {}
    rawset(wrapper, "_F", frame);
    if keep then frame.__wrapper = wrapper; end
    setmetatable(wrapper, wrapper_meta);

    return wrapper;
end

function WW:un(frame)
    if getmetatable(frame) == wrapper_meta then return frame() end

    return frame
end

function WW:Font(name, inherit, fontHeight, r, g, b, alpha)
    local font = self:Wrap(CreateFont(name));
    font:CopyFontObject(inherit);
    if(fontHeight) then font:SetFontHeight(fontHeight) end

    if(r and g and b) then
        font:SetTextColor(r,g,b,alpha)
    end

    return font;
end

function WW:Font3(prefix, inherit, fontHeight, colors, flags, shadowX, shadowY)
    local n, h, d
    n = WW:Font(prefix.."N", inherit, fontHeight, unpack(colors[1]))
    h = WW:Font(prefix.."H", inherit, fontHeight, unpack(colors[2]))

    if colors[3] then
        d = WW:Font(prefix.."D", inherit, fontHeight, unpack(colors[3]))
    end

    if flags then n:SetFontFlags(flags) h:SetFontFlags(flags) if d then d:SetFontFlags(flags) end end
    if shadowX then n:SetShadowOffset(shadowX, shadowY) h:SetShadowOffset(shadowX, shadowY) if d then d:SetShadowOffset(shadowX, shadowY) end end

    return n:un(), h:un(), d and d:un()
end

function WW:CallFonts3(prefix, funcName, ...)
    local n, h, d
    local n = prefix.."N" assert(_G[n], format("Font %s not exists.", n)) n=_G[n]
    local h = prefix.."H" assert(_G[h], format("Font %s not exists.", h)) h=_G[h]
    local d = _G[prefix.."D"]
    n[funcName](n, ...)
    h[funcName](h, ...)
    if d then d[funcName](d, ...) end

    return n, h, d
end

lib_meta.__call = WW.Wrap
setmetatable(WW, lib_meta);
wrapper_meta.__div = function(op1, op2)
    return op1._F;
end

local GETTER_PATTERNS = {"^Has[A-Z]", "^Is[A-Z]", "^Can[A-Z]", "^Create[A-Z]", "^Get[A-Z]"}

local function IsGetterMethod(methodName)

    for i=1, #GETTER_PATTERNS do
        if methodName:find(GETTER_PATTERNS[i]) then
            return true
        end
    end
end

wrapper_meta.__index = function(wrapper, key)
    assert(key~="_F", "this wrapper is clear and reused.");
    local func
    func = wrapper_meta[key]
    if func then return func end

    if SupportedTypes[key] then
        func = function(self, name, template, parentKey)
            local frame = CreateFrame(key, name, self._F, template)
            local wrapped = WW:Wrap(frame)
            self._F.__wrapper = self;

            if parentKey then
                self._F[parentKey] = frame
            end

            return wrapped
        end

        wrapper_meta[key] = func

        return func
    end

    if key=="CreateAnimation" or key=="CreateAnimationGroup" or key=="CreateFontString" or key=="CreateTexture" or key=="CreateControlPoint" then
        func = function(self, ...)
            local obj = self._F[key](self._F, ...)

            return WW:Wrap(obj)
        end

        wrapper_meta[key] = func

        return func
    end

    if type(wrapper._F[key])=="function" then
        if not IsGetterMethod(key) then
            func = function(self, ...)
                assert(self._F[key], "attempt to call method '"..key.."' (a nil value)");
                transferArgs(...);
                local _1,_2,_3,_4,_5 = self._F[key](self._F, unpack(CALLING_ARGS,1,CALLING_ARGS_LEN))

                return self
            end

            wrapper_meta[key] = func

            return func
        else
            func = function(self, ...)
                assert(self._F[key], "attempt to call method '"..key.."' (a nil value)");

                return self._F[key](self._F, ...)
            end

            wrapper_meta[key] = func

            return func
        end
    end

    return wrapper._F[key]
end

wrapper_meta.__newindex = function(wrapper, key, value)

    if getmetatable(value)==wrapper_meta then
        wrapper._F[key] = value:un();
    else
        wrapper._F[key] = value
    end
end

wrapper_meta.__call = function(self, func, ...)

    if(func)then
        return self._F[func](self._F,...);
    else
        return self._F;
    end
end

function wrapper_meta:un()
    local f = self._F;
    f.__wrapper = nil;
    self._F = nil;

    if(#REUSE_WRAPPERS<MAX_REUSE) then
        table.insert(REUSE_WRAPPERS, self);
    end

    return f;
end

function wrapper_meta:Returned()
    assert(false, "This function is deprecated due to memory consideration.")

    return rawget(self, "_1"),rawget(self, "_2"),rawget(self, "_3"),rawget(self, "_4"),rawget(self, "_5")
end

function wrapper_meta:up()
    local _F = rawget(self, "_F");
    local parent = _F:GetParent();
    self:un();
    local wrapped = WW:Wrap(parent);

    return wrapped;
end

function wrapper_meta:SetSize(width, height)
    self._F:SetWidth(width)
    self._F:SetHeight(height or width)

    return self
end

wrapper_meta.Size = wrapper_meta.SetSize

function wrapper_meta:On(script, ...)
    self._F:GetScript("On"..script)(self._F, ...)

    return self
end

function wrapper_meta:Load(script)
    return self:On("Load")
end

function wrapper_meta:AddFrameLevel(delta, relative)
    relative = relative or self._F
    self._F:SetFrameLevel(relative:GetFrameLevel()+delta);

    return self;
end

function wrapper_meta:Backdrop(bgFile, edgeFile, edgeSize, insets, tileSize)
    local left, right, top, bottom, inset_obj

    if type(insets)=="number" then
        left=insets right=insets top=insets bottom=insets
    elseif type(insets)=="table" then
        if #insets==1 then
            left=insets[1] right=insets[1] top=insets[1] bottom=insets[1]
        elseif #insets==2 then
            left=insets[1] right=insets[1] top=insets[2] bottom=insets[2]
        elseif #insets==4 then
            left=insets[1] right=insets[2] top=insets[3] bottom=insets[4]
        else
            error("insets should have 1 or 2 or 4 elements.")
        end
    end

    inset_obj = {left=left, right=right, top=top, bottom=bottom}
    self:SetBackdrop({bgFile=bgFile, edgeFile=edgeFile, edgeSize=edgeSize, tile=(tileSize and true or nil), tileSize=tileSize, insets=inset_obj})

    return self
end

function wrapper_meta:SetBackdropBG(bgFile, tileSize)
    local backdrop = self._F:GetBackdrop() or {};
    backdrop.bgFile = bgFile;

    if tileSize then
        backdrop.tile = tileSize > 0;
        backdrop.tileSize = tileSize;
    end

    self._F:SetBackdrop(backdrop);

    return self;
end

function wrapper_meta:SetBackdropEdge(edgeFile, edgeSize, left, right, top, bottom)
    local backdrop = self._F:GetBackdrop() or {};
    backdrop.edgeFile = edgeFile;
    if(edgeSize)then backdrop.edgeSize = edgeSize end

    if(left)then
        backdrop.insets.left = left;
        backdrop.insets.right = right;
        backdrop.insets.top = top;
        backdrop.insets.bottom = bottom;
    end

    self._F:SetBackdrop(backdrop);

    return self;
end

function wrapper_meta:SetParentKey(key)
    local parent = self._F:GetParent()

    if parent then
        parent[key] = self._F
    end

    return self
end

wrapper_meta.Key=wrapper_meta.SetParentKey

function wrapper_meta:kv(key, value)
    self._F[key] = value

    return self
end

function wrapper_meta:AddToScroll(scroll)
    if not scroll then scroll = self._F:GetParent() end
    scroll:SetScrollChild(self._F);

    return self;
end

local abbr_points = {
    ["TL"] = "TOPLEFT",
    ["BL"] = "BOTTOMLEFT",
    ["TR"] = "TOPRIGHT",
    ["BR"] = "BOTTOMRIGHT",
    ["T"] = "TOP",
    ["B"] = "BOTTOM",
    ["L"] = "LEFT",
    ["R"] = "RIGHT",
}

function wrapper_meta:Point(point, relativeTo, relativePoint, x, y)

    if type(relativeTo)=="string" then
        if relativeTo=="$parent" then
            relativeTo = self._F:GetParent()
        else
            if relativeTo:find("%$parent") then
                local parentName = ""
                local parent = self._F:GetParent()
                while parent and not parent:GetName() do parent = parent:GetParent() end
                if parent and parent:GetName() then parentName = parent:GetName() end
                relativeTo = relativeTo:gsub("%$parent", parentName)
            end

            relativeTo = _G[relativeTo]
        end
    end

    if type(relativeTo)=="table" and type(relativePoint)=="number" then
        y = x
        x = relativePoint
        relativePoint = point
    end

    point = abbr_points[point] or point

    if(relativeTo==nil) then
        return self:SetPoint(point)
    else
        relativePoint = abbr_points[relativePoint] or relativePoint

        return self:SetPoint(point, relativeTo, relativePoint, x, y)
    end
end

function wrapper_meta:LEFT(...) return self:Point("LEFT", ...) end

function wrapper_meta:RIGHT(...) return self:Point("RIGHT", ...) end

function wrapper_meta:CENTER(...) return self:Point("CENTER", ...) end

function wrapper_meta:TOP(...) return self:Point("TOP", ...) end

function wrapper_meta:BOTTOM(...) return self:Point("BOTTOM", ...) end

function wrapper_meta:TOPLEFT(...) return self:Point("TOPLEFT", ...) end

function wrapper_meta:TOPRIGHT(...) return self:Point("TOPRIGHT", ...) end

function wrapper_meta:BOTTOMLEFT(...) return self:Point("BOTTOMLEFT", ...) end

function wrapper_meta:BOTTOMRIGHT(...) return self:Point("BOTTOMRIGHT", ...) end
wrapper_meta.TL = wrapper_meta.TOPLEFT
wrapper_meta.TR = wrapper_meta.TOPRIGHT
wrapper_meta.BL = wrapper_meta.BOTTOMLEFT
wrapper_meta.BR = wrapper_meta.BOTTOMRIGHT

function wrapper_meta:ALL(...) return self:SetAllPoints(...) end

function wrapper_meta:CLEAR(...) return self:ClearAllPoints(...) end

function wrapper_meta:SetButtonFont(font)

    if font then
        self._F:SetNormalFontObject(WW:un(font))
    end

    if not self._F:GetFontString() then
        self._F:SetText(" ")
    end

    return self;
end

function wrapper_meta:SetTextFont(font, size, flag)

    if type(font) ~= "string" then
        font = font:GetFont()
    end

    self._F.Text:SetFont(font, size, flag)

    return self;
end

function wrapper_meta:GetButtonText()
    return WW(self._F:GetFontString())
end

function wrapper_meta:AutoWidth()
    self._F:SetWidth(self._F:GetFontString():GetStringWidth()+(self._F.mid and 12 or 0));

    return self;
end

function wrapper_meta:SetFontHeightAndFlags(height, flags)
    local f = self._F

    if f:GetObjectType()~="Font" and f:GetObjectType()~="FontString" then
        f = f:GetFontObject();
        assert(f and f:GetObjectType()=="Font", "Need a font object.");
    end

    local name, oldheight, oldflags = f:GetFont();
    f:SetFont(name, height or oldheight, flags or oldflags);

    return self;
end

function wrapper_meta:SetFontHeight(height)
    return self:SetFontHeightAndFlags(height, nil);
end

function wrapper_meta:SetFontFlags(flags)
    return self:SetFontHeightAndFlags(nil, flags);
end

function wrapper_meta:Set3Fonts(prefix)
    local f = self._F
    assert(f:GetObjectType()=="Button" or f:GetObjectType()=="CheckButton", "Need a button object.")
    local normal = prefix.."N" assert(_G[normal], format("Font %s not exists.", normal))
    local highlight = prefix.."H" assert(_G[highlight], format("Font %s not exists.", highlight))
    f:SetNormalFontObject(normal)
    f:SetHighlightFontObject(highlight)
    local disabled = prefix.."D"

    if disabled then
        f:SetDisabledFontObject(disabled)
    end

    return self
end

function wrapper_meta:SetFile(str_texture, ...)
    self:SetTexture(str_texture)
    if ... then self:SetTexCoord(...) end

    return self
end

function wrapper_meta:Texture(name, layer, str_texture, ...)
    return self:CreateTexture(name, layer):SetFile(str_texture, ...)
end

function wrapper_meta:SetTexRotate(angel)

    if angel==0 then
        self:SetTexCoord(0,0,0,1,1,0,1,1)
    elseif angel==90 then
        self:SetTexCoord(0,1,1,1,0,0,1,0)
    elseif angel==180 or angel==-180 then
        self:SetTexCoord(1,1,1,0,0,1,0,0)
    elseif angel==270 or angel==-90 then
        self:SetTexCoord(1,0,0,0,1,1,0,1)
    elseif angel=="V" then
        self:SetTexCoord(0,1,0,0,1,1,1,0)
    elseif angel=="H" then
        self:SetTexCoord(1,0,1,1,0,0,0,1)
    else
        error("can't rotate by angel: "..angel)
    end

    return self
end

local cacheToTexture = setmetatable({}, {__index=function(self, type) self[type]="Set"..type.."Texture" return self[type] end})

function wrapper_meta:ToTexture(type, ...)
    local parent = self._F:GetParent()
    parent[cacheToTexture[type]](parent, self._F, ...)

    return self
end

WWRun = function(func, name) return WidgetWrapper:Run(func, name) end
