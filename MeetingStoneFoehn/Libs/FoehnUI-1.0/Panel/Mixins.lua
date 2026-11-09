local UI = LibStub('FoehnUI-1.0')

local IsShiftKeyDown = IsShiftKeyDown

local Owner = UI:NewMixin('Owner')

function Owner:SetOwner(owner)
    self.owner = owner
end

function Owner:GetOwner()
    return self.owner
end

local boxesOf = setmetatable({}, { __mode = 'k' })
local pageOf = setmetatable({}, { __mode = 'k' })

local function Usable(box)
    return box:IsVisible() and box:IsEnabled()
end

local function Neighbour(boxes, start, step)
    local count = #boxes
    local at = start
    for _ = 1, count do
        at = (at - 1 + step) % count + 1
        if Usable(boxes[at]) then
            return boxes[at]
        end
    end
    return boxes[start]
end

local function OnTabPressed(box)
    local page = pageOf[box]
    if not page then
        return
    end
    local step = IsShiftKeyDown() and -1 or 1
    Neighbour(boxesOf[page], box:GetID(), step):SetFocus()
end

local Tab = UI:NewMixin('Tab')

function Tab:RegisterInputBox(box)
    local boxes = boxesOf[self]
    if not boxes then
        boxes = {}
        boxesOf[self] = boxes
    end
    boxes[#boxes + 1] = box
    pageOf[box] = self
    box:SetID(#boxes)
    box:SetScript('OnTabPressed', OnTabPressed)
end

function Tab:ClearInputBoxFocus()
    local boxes = boxesOf[self]
    if boxes then
        for i = 1, #boxes do
            boxes[i]:ClearFocus()
        end
    end
end

local Refresh = UI:NewMixin('Refresh')

local function RunPendingUpdate(frame)
    frame:SetScript('OnUpdate', nil)
    frame:Update()
end

function Refresh:Refresh()
    if type(self.Update) == 'function' then
        self:SetScript('OnUpdate', RunPendingUpdate)
    end
end
