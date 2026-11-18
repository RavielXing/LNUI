local UI = LibStub('FoehnUI-1.0')

local VerticalLine = UI:NewClass('VerticalLine', 'Frame')

local TEXTURE = [[Interface\FriendsFrame\UI-ChannelFrame-VerticalBar]]
local WIDTH = 12
local CAP = 12
local TOP_COORDS = { 0, 12 / 64, 0, 12 / 128 }
local MIDDLE_COORDS = { 0, 12 / 64, 12 / 128, 1 }
local BOTTOM_COORDS = { 52 / 64, 1, 112 / 128, 124 / 128 }

local function Piece(frame, coords)
    local texture = frame:CreateTexture(nil, 'OVERLAY')
    texture:SetTexture(TEXTURE)
    texture:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
    return texture
end

function VerticalLine:Constructor()
    self:SetWidth(WIDTH)

    local head = Piece(self, TOP_COORDS)
    head:SetSize(CAP, CAP)
    head:SetPoint('TOP')

    local tail = Piece(self, BOTTOM_COORDS)
    tail:SetSize(CAP, CAP)
    tail:SetPoint('BOTTOM')

    local body = Piece(self, MIDDLE_COORDS)
    body:SetPoint('TOPLEFT', head, 'BOTTOMLEFT')
    body:SetPoint('BOTTOMRIGHT', tail, 'TOPRIGHT')
end
