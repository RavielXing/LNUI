-- 竖分隔线（创建页左右两栏中间那条）。贴图是暴雪频道面板的竖条：上下两个端头，中间拉伸。
-- 高度由调用方的两个锚点定，宽固定。
local UI = LibStub('FoehnUI-1.0')

local VerticalLine = UI:NewClass('VerticalLine', 'Frame')

local TEXTURE = [[Interface\FriendsFrame\UI-ChannelFrame-VerticalBar]]
local WIDTH = 12
local CAP = 12
-- 贴图64×128，三段在图上的位置（左、右、上、下，按0~1）。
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
