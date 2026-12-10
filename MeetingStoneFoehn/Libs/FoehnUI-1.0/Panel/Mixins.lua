-- 面板常用的三个混入，业务用UI:Embed(面板, 'Owner', 'Tab', 'Refresh')挂上。
--   Owner：记一个“归谁管”的对象。主窗登记页面时会给每页挂上，页面里拿它找主窗。
--   Tab：输入框按Tab键在同一页里轮着跳，Shift+Tab倒着跳，藏着的、灰掉的跳过。
--   Refresh：把Update推迟到下一帧再跑，一帧里连着要求刷新多次只刷一次。
local UI = LibStub('FoehnUI-1.0')
local IsShiftKeyDown = IsShiftKeyDown
local Owner = UI:NewMixin('Owner')

function Owner:SetOwner(owner)
    self.owner = owner
end

function Owner:GetOwner()
    return self.owner
end

-- 一页的输入框按登记先后排成一圈；框记着自己属于哪一页。两张表都按弱键存，页面和框没了就跟着没。
local boxesOf = setmetatable({}, { __mode = 'k' })
local pageOf = setmetatable({}, { __mode = 'k' })

local function Usable(box)
    return box:IsVisible() and box:IsEnabled()
end

-- 从start往step方向绕一圈找第一个能用的；绕回自己还没有，就停在自己身上。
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

-- 没有Update的页面调了也不出事，什么都不做。
function Refresh:Refresh()

    if type(self.Update) == 'function' then
        self:SetScript('OnUpdate', RunPendingUpdate)
    end
end
