local _, MDT = ...
local UI = MDT.UI
local Theme = UI.Theme
local Pixel = {}
UI.Pixel = Pixel
local registry = setmetatable({}, { __mode = "k" })

function Pixel.Track(object)
  registry[object] = true
end

function Pixel.Size(frame)
  return PixelUtil.GetPixelToUIUnitFactor() / frame:GetEffectiveScale()
end

local Border = {}
Border.__index = Border

function Border:Refresh()
  local px = Pixel.Size(self.frame) * Theme.data.border

  for edge, texture in pairs(self.textures) do
    if edge == "top" or edge == "bottom" then texture:SetHeight(px) else texture:SetWidth(px) end
  end
end

function Border:SetToken(token)
  self.token = token
  for _, texture in pairs(self.textures) do Theme.Bind(texture, token) end
end

function Border:SetShown(shown)
  for _, texture in pairs(self.textures) do texture:SetShown(shown) end
end

local anchors = {
  top = { "TOPLEFT", "TOPRIGHT" }, bottom = { "BOTTOMLEFT", "BOTTOMRIGHT" },
  left = { "TOPLEFT", "BOTTOMLEFT" }, right = { "TOPRIGHT", "BOTTOMRIGHT" },
}

function Pixel.Border(frame, token, edges)
  local border = setmetatable({ frame = frame, textures = {}, token = token }, Border)

  for _, edge in ipairs(edges or { "top", "bottom", "left", "right" }) do
    local texture = frame:CreateTexture(nil, "BORDER")
    texture:SetSnapToPixelGrid(false)
    texture:SetTexelSnappingBias(0)
    local points = anchors[edge]
    texture:SetPoint(points[1], frame, points[1])
    texture:SetPoint(points[2], frame, points[2])
    border.textures[edge] = texture
  end

  border:SetToken(token)
  border:Refresh()
  registry[border] = true
  frame.kitPixelBorders = frame.kitPixelBorders or {}
  frame.kitPixelBorders[border] = true

  return border
end

function Pixel.Refresh()
  for object in pairs(registry) do object:Refresh() end
end

function Pixel.RefreshFrame(frame)
  for border in pairs(frame.kitPixelBorders or {}) do border:Refresh() end
end
