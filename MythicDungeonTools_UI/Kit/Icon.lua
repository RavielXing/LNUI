local _, MDT = ...
local UI = MDT.UI

local Icon = {}
UI.Icon = Icon

local ZOOM = 0.2
local INSET = (1 - 1 / (1 + ZOOM)) / 2

Icon.ZOOMED_COORDS = { INSET, 1 - INSET, INSET, 1 - INSET }

function Icon.SetZoomed(texture, file)
  texture:SetTexture(file)
  texture:SetTexCoord(unpack(Icon.ZOOMED_COORDS))
end
