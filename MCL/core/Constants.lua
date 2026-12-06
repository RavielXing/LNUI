




local _, MCLcore = ...

MCLcore.C = {}
local C = MCLcore.C















C.COLORS = {
    
    SURFACE_0           = { 0.055, 0.058, 0.070, 1 },  
    SURFACE_1           = { 0.078, 0.082, 0.098, 1 },  
    SURFACE_2           = { 0.105, 0.110, 0.130, 1 },  
    SURFACE_3           = { 0.135, 0.142, 0.168, 1 },  
    SURFACE_RAISED      = { 0.170, 0.190, 0.240, 1 },  
    SURFACE_SEL         = { 0.150, 0.200, 0.290, 1 },  

    
    CHROME_BAR          = { 0.095, 0.100, 0.120, 1 },  

    
    BORDER_SUBTLE       = { 0.20, 0.21, 0.26, 1 },     
    BORDER_DEFAULT      = { 0.27, 0.28, 0.34, 1 },     
    BORDER_STRONG       = { 0.36, 0.38, 0.46, 1 },     

    
    ACCENT              = { 0.36, 0.68, 0.92, 1 },
    ACCENT_BRIGHT       = { 0.52, 0.82, 1.00, 1 },     
    ACCENT_MUTED        = { 0.24, 0.46, 0.68, 1 },     
    ACCENT_RULE         = { 0.30, 0.60, 0.90, 0.45 },  

    
    TEXT_PRIMARY        = { 0.92, 0.94, 0.98, 1 },     
    TEXT_BODY           = { 0.72, 0.76, 0.84, 1 },     
    TEXT_MUTED          = { 0.50, 0.54, 0.62, 1 },     
    TEXT_DISABLED       = { 0.36, 0.38, 0.44, 1 },     

    
    STATUS_LOW          = { 0.85, 0.35, 0.35, 1 },
    STATUS_MID          = { 0.90, 0.62, 0.28, 1 },
    STATUS_HIGH         = { 0.45, 0.78, 0.42, 1 },
    STATUS_COMPLETE     = { 0.36, 0.68, 0.92, 1 },     
    STATUS_NEUTRAL      = { 0.42, 0.44, 0.50, 1 },
    DANGER              = { 0.78, 0.28, 0.28, 1 },     

    
    ACCENT_BLUE         = { 0.4,  0.78, 0.95, 1 },
    
    LABEL               = { 0.72, 0.76, 0.84, 1 },
    
    LABEL_DIM           = { 0.50, 0.54, 0.62, 1 },
    
    TEXT                = { 0.8,  0.8,  0.85, 1 },
    
    WHITE               = { 1,    1,    1,    1 },

    
    DARK_BG             = { 0.055, 0.058, 0.070, 1 },
    PANEL_BG            = { 0.078, 0.082, 0.098, 0.8 },
    HEADER_BG           = { 0.095, 0.100, 0.120, 1 },
    CARD_BG             = { 0.105, 0.110, 0.130, 0.95 },

    
    BORDER_DIM          = { 0.20, 0.21, 0.26,  0.8 },
    BORDER_MEDIUM       = { 0.27, 0.28, 0.34,  1 },
    BORDER_ACCENT       = { 0.30, 0.60, 0.90,  1 },

    
    WP_BG               = { 0.12, 0.12, 0.18, 0.9 },
    WP_BG_HOVER         = { 0.18, 0.18, 0.26, 1 },
    WP_BORDER           = { 0.2,  0.6,  0.9,  0.6 },
    WP_BORDER_HOVER     = { 0.3,  0.7,  1,    1 },
    WP_ICON             = { 0.2,  0.6,  0.9,  1 },
    WP_TEXT             = { 0.4,  0.78, 0.95, 1 },

    
    WP_QUEST_BORDER       = { 0.9,  0.7,  0.2,  0.6 },
    WP_QUEST_BORDER_HOVER = { 1,    0.8,  0.3,  1 },
    WP_QUEST_ICON         = { 0.9,  0.7,  0.2,  1 },
    WP_QUEST_TEXT         = { 0.95, 0.82, 0.4,  1 },

    
    GREEN_FLASH         = { 0.3,  0.85, 0.4,  1 },

    
    CB_BG_OFF           = { 0.078, 0.082, 0.098, 0.9 },
    CB_BG_ON            = { 0.150, 0.200, 0.290, 1 },
    CB_BORDER_OFF       = { 0.27, 0.28, 0.34, 1 },
    CB_BORDER_ON        = { 0.30, 0.60, 0.90, 1 },
    CB_BORDER_HOVER     = { 0.52, 0.82, 1.00, 0.9 },

    
    PB_BG               = { 0.055, 0.058, 0.070, 0.9 },
    PB_BORDER           = { 0.20, 0.21, 0.26, 0.9 },
    PB_TEXT             = { 0.92, 0.94, 0.98, 1 },
    PB_HOVER            = { 0.52, 0.82, 1.00, 1 },
    PB_GRAY             = { 0.42, 0.44, 0.50, 1 },

    
    SLIDER_TRACK_BG     = { 0.08, 0.08, 0.1,  1 },
    SLIDER_TRACK_BORDER = { 0.2,  0.2,  0.25, 0.6 },

    
    PINNED_BORDER       = { 0,    0.45, 0,    0.4 },

    
    COLLECTED_TINT      = { 1,    1,    1,    1 },
}




C.PROGRESS_FALLBACK = {
    LOW      = { 0.85, 0.35, 0.35 },
    MEDIUM   = { 0.90, 0.62, 0.28 },
    HIGH     = { 0.45, 0.78, 0.42 },
    COMPLETE = { 0.36, 0.68, 0.92 },
}


C.PROGRESS_THRESHOLDS = {
    LOW    = 33,
    MEDIUM = 66,
    HIGH   = 100,
}




C.TEXTURES = {
    WHITE8x8       = "Interface\\Buttons\\WHITE8x8",
    STATUS_BAR     = "Interface\\TargetingFrame\\UI-StatusBar",
    TOOLTIP_BORDER = "Interface\\Tooltips\\UI-Tooltip-Border",
    CHECKBOX       = "Interface\\Buttons\\UI-CheckBox-Check",
    PIN_ICON       = "Interface\\AddOns\\MCL\\icons\\pin",
}








C.TYPE = {
    DISPLAY = 20,   
    HEADING = 15,   
    SUBHEAD = 13,   
    BODY    = 12,   
    CAPTION = 10,   
}






C.UI_SCALE_MIN = 0.7
C.UI_SCALE_MAX = 1.4










function C.IsForever()
    local _, _, _, toc = GetBuildInfo()
    return toc ~= nil and toc >= 16000 and toc < 20000
end

function C.UIScale()
    local scale = MCL_SETTINGS and MCL_SETTINGS.uiScale
    if type(scale) ~= "number" then return 1 end
    return math.max(C.UI_SCALE_MIN, math.min(scale, C.UI_SCALE_MAX))
end





function C.ApplyUIScale(scale)
    scale = scale or C.UIScale()
    if MCL_mainFrame then MCL_mainFrame:SetScale(scale) end
    if MCL_MountCard then MCL_MountCard:SetScale(scale) end
    
    C.RefreshPixelEdges()
    return scale
end






























local pixelEdgeFrames = setmetatable({}, { __mode = "k" })
local pendingUnsnap = {}
local unsnapQueued = false

local BACKDROP_PIECES = {
    "TopLeftCorner", "TopRightCorner", "BottomLeftCorner", "BottomRightCorner",
    "TopEdge", "BottomEdge", "LeftEdge", "RightEdge", "Center",
}

local function UnsnapBackdrop(frame)
    for i = 1, #BACKDROP_PIECES do
        local piece = frame[BACKDROP_PIECES[i]]
        if piece and piece.SetSnapToPixelGrid then
            piece:SetSnapToPixelGrid(false)
            piece:SetTexelSnappingBias(0)
        end
    end
end

local function FlushUnsnap()
    unsnapQueued = false
    for frame in pairs(pendingUnsnap) do
        pendingUnsnap[frame] = nil
        UnsnapBackdrop(frame)
    end
end

function C.PixelEdge(frame, px)
    px = px or 1
    if frame then
        pixelEdgeFrames[frame] = px
        pendingUnsnap[frame] = true
        if not unsnapQueued and C_Timer and C_Timer.After then
            unsnapQueued = true
            C_Timer.After(0, FlushUnsnap)
        end
    end
    if not (PixelUtil and PixelUtil.GetNearestPixelSize) then return px end
    local scale = (frame and frame.GetEffectiveScale and frame:GetEffectiveScale())
        or UIParent:GetEffectiveScale()
    return PixelUtil.GetNearestPixelSize(px, scale, px)
end

local function copyTable(t)
    local out = {}
    for k, v in pairs(t) do out[k] = v end
    return out
end





function C.PixelBackdrop(frame, info)
    if type(info) ~= "table" or info.edgeSize ~= 1 then return info end
    local copy = copyTable(info)
    copy.edgeSize = C.PixelEdge(frame, 1)
    return copy
end




function C.RefreshPixelEdges()
    for frame, px in pairs(pixelEdgeFrames) do
        local info = frame.backdropInfo
        if not frame:GetParent() then
            
            pixelEdgeFrames[frame] = nil
        elseif info and frame.SetBackdrop then
            local size = C.PixelEdge(frame, px)
            if info.edgeSize ~= size then
                local r, g, b, a = frame:GetBackdropColor()
                local br, bg, bb, ba = frame:GetBackdropBorderColor()
                local copy = copyTable(info)
                copy.edgeSize = size
                frame:SetBackdrop(copy)
                UnsnapBackdrop(frame)
                if r then frame:SetBackdropColor(r, g, b, a) end
                if br then frame:SetBackdropBorderColor(br, bg, bb, ba) end
            end
        end
    end
end


MCL_PixelEdge = C.PixelEdge
MCL_PixelBackdrop = C.PixelBackdrop



function C.ApplyType(fontString, size, outline)
    if not fontString or not fontString.GetFont then return fontString end
    local file, _, flags = fontString:GetFont()
    if not file then return fontString end
    fontString:SetFont(file, size, outline and "OUTLINE" or flags)
    return fontString
end







function C.Surface(token, weight)
    local c = C.COLORS[token] or C.COLORS.SURFACE_1
    local opacity = (MCL_SETTINGS and MCL_SETTINGS.opacity) or 0.94
    return c[1], c[2], c[3], (weight or 1) * opacity
end




C.DIMS = {
    
    
    
    
    
    NAV_ITEM_H       = 30,
    NAV_ITEM_GAP     = 4,

    
    CARD_HEADER_H    = 26,
    ROW_HEADER_H     = 28,
    TOGGLE_SIZE      = 16,

    
    MAIN_WIDTH       = 900,
    MAIN_HEIGHT      = 600,
    NAV_WIDTH        = 180,

    
    MOUNT_CARD_WIDTH = 400,

    
    WP_BUTTON_WIDTH  = 80,
    WP_BUTTON_HEIGHT = 16,
    WP_ICON_SIZE     = 12,

    
    CB_SIZE          = 18,
    CB_CHECK_SIZE    = 14,
    CB_LABEL_OFFSET  = 8,

    
    PB_HEIGHT        = 18,
    PB_WIDTH         = 150,
    PB_EDGE_SIZE     = 1,

    
    MOUNTS_PER_ROW_MIN     = 6,
    MOUNTS_PER_ROW_MAX     = 24,
    MOUNTS_PER_ROW_DEFAULT = 12,
    MOUNT_SPACING          = 4,

    
    CATEGORY_PADDING = 20,
}




C.TIMING = {
    WAYPOINT_FLASH     = 1.5,
    UI_REFRESH         = 0.1,
    UI_FAST            = 0.05,
    TOOLTIP_RETRY      = 0.15,
    TOAST_DELAY        = 0.5,
    BATCH_DELAY        = 0.02,
    COLLECTION_RETRY   = 2,
    MOUNT_POLL_INTERVAL = 1,
}




C.BACKDROP = {
    PANEL = {
        bgFile   = C.TEXTURES.WHITE8x8,
        edgeFile = C.TEXTURES.WHITE8x8,
        edgeSize = 1,
    },
    TOOLTIP = {
        bgFile   = C.TEXTURES.WHITE8x8,
        edgeFile = C.TEXTURES.TOOLTIP_BORDER,
        edgeSize = 8,
        insets   = { left = 2, right = 2, top = 2, bottom = 2 },
    },
    BORDER_ONLY = {
        edgeFile = C.TEXTURES.WHITE8x8,
        edgeSize = 1,
    },
}




C.COMPARE = {
    CHUNK_SIZE      = 230,
    CHUNK_DELAY     = 0.4,
    MAX_RETRIES     = 3,
    CONSENT_TIMEOUT = 30,
    PARTY_TIMEOUT   = 8,
}




C.SEARCH = {
    MAX_RESULTS = 50,
}
