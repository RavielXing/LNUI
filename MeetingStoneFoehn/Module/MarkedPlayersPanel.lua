-- NGA封神榜屏蔽名单：设置页“查看名单”打开的只读小窗。
-- 列表来自Logic/MarkedPlayers.lua，显示GUID后缀、明文名字、服务器；不改名单、不参与提醒。
BuildEnv(...)

local panel

local WIDTH = 600
local PADDING = 26
local HEADER_Y = -48
local ROW_HEIGHT = 18
local WHEEL_STEP = ROW_HEIGHT * 3
local ROW_FONT = 'GameFontHighlightSmall'
local COLUMNS = {
    { x = 0, width = 100 },
    { x = 112, width = 180 },
    { x = 300, width = 230 },
}

local function Cell(parent, x, y, width, text, font)
    local fs = parent:CreateFontString(nil, 'ARTWORK', font)
    fs:SetPoint('TOPLEFT', x, -y)
    fs:SetSize(width, ROW_HEIGHT)
    fs:SetJustifyH('LEFT')
    fs:SetWordWrap(false)
    fs:SetText(text)
    return fs
end

local function Build()
    local f = CreateFrame('Frame', 'FoehnNGAMarkedList', UIParent, 'BackdropTemplate')
    f:SetSize(WIDTH, 500)
    f:SetPoint('CENTER', UIParent, 'CENTER', 0, 40)
    f:SetFrameStrata('DIALOG')
    f:SetToplevel(true)
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:EnableMouse(true)
    f:RegisterForDrag('LeftButton')
    f:SetScript('OnDragStart', f.StartMoving)
    f:SetScript('OnDragStop', f.StopMovingOrSizing)
    f:SetBackdrop({
        bgFile = 'Interface\\Buttons\\WHITE8X8',
        edgeFile = 'Interface\\DialogFrame\\UI-DialogBox-Border',
        tile = false, edgeSize = 32,
        insets = { left = 8, right = 8, top = 8, bottom = 8 },
    })
    f:SetBackdropColor(0, 0, 0, 1)

    local title = f:CreateFontString(nil, 'ARTWORK', 'GameFontNormalLarge')
    title:SetPoint('TOP', 0, -16)
    title:SetText(L['NGA封神榜屏蔽名单'])

    local close = CreateFrame('Button', nil, f, 'UIPanelCloseButton')
    close:SetPoint('TOPRIGHT', -6, -6)

    local headerText = { L['ID'], L['名称'], L['服务器'] }
    for i, col in ipairs(COLUMNS) do
        local fs = Cell(f, PADDING + col.x, -HEADER_Y, col.width, headerText[i], 'GameFontNormalSmall')
        fs:SetTextColor(0.95, 0.82, 0.45)
    end

    local headerLine = f:CreateTexture(nil, 'ARTWORK')
    headerLine:SetPoint('TOPLEFT', PADDING, HEADER_Y - 20)
    headerLine:SetSize(WIDTH - PADDING * 2, 1)
    headerLine:SetColorTexture(0.55, 0.45, 0.25, 0.8)

    local scroll = CreateFrame('ScrollFrame', nil, f)
    scroll:SetPoint('TOPLEFT', PADDING, HEADER_Y - 28)
    scroll:SetPoint('BOTTOMRIGHT', -18, 24)
    scroll:EnableMouseWheel(true)
    local content = CreateFrame('Frame', nil, scroll)
    local contentWidth = WIDTH - PADDING - 36
    content:SetWidth(contentWidth)
    scroll:SetScrollChild(content)

    -- 现代细滑条，不要UIPanelScrollFrameTemplate自带的箭头条。
    local bar = CreateFrame('EventFrame', nil, f, 'MinimalScrollBar')
    bar:SetWidth(8)
    bar:SetPoint('TOPLEFT', scroll, 'TOPRIGHT', 2, 0)
    bar:SetPoint('BOTTOMLEFT', scroll, 'BOTTOMRIGHT', 2, 0)
    bar:SetFrameLevel(scroll:GetFrameLevel() + 10)
    local back = bar:GetBackStepper()
    local forward = bar:GetForwardStepper()
    if back then
        back:Hide()
    end
    if forward then
        forward:Hide()
    end
    -- 只要滑块，不要轨道两头的帽子。
    local track = bar:GetTrack()
    if track then
        track:ClearAllPoints()
        track:SetPoint('TOP', bar, 'TOP', 0, 0)
        track:SetPoint('BOTTOM', bar, 'BOTTOM', 0, 0)
        if track.Begin then
            track.Begin:Hide()
        end
        if track.Middle then
            track.Middle:Hide()
        end
        if track.End then
            track.End:Hide()
        end
    end
    bar:SetHideIfUnscrollable(true)
    scroll.ScrollBar = bar
    ScrollUtil.InitScrollFrameWithScrollBar(scroll, bar)

    -- 滚轮要滑过去，不能一帧跳到位。这里全按像素算（ScrollFrame的滚动位置）；滑条那边的0-1由ScrollUtil自己换。
    -- glideAt是上一帧滑到的位置：对不上就是玩家拖了滑块，停下来让给他。滑到头就摘掉OnUpdate，平时不空转。
    local function GlideScroll(frame, elapsed)
        if math.abs(frame:GetVerticalScroll() - frame.glideAt) > 0.5 then
            frame.glideTarget = nil
            frame:SetScript('OnUpdate', nil)
            return
        end
        local at, done = UI:Glide(frame.glideAt, frame.glideTarget, elapsed)
        frame.glideAt = at
        frame:SetVerticalScroll(at)
        if done then
            frame.glideTarget = nil
            frame:SetScript('OnUpdate', nil)
        end
    end

    local function OnWheel(_, delta)
        local range = scroll:GetVerticalScrollRange()
        if not range or range <= 0 then
            return
        end
        local current = scroll.glideTarget or scroll:GetVerticalScroll()
        if not scroll.glideTarget then
            scroll.glideAt = current
        end
        scroll.glideTarget = math.min(range, math.max(0, current - delta * WHEEL_STEP))
        scroll:SetScript('OnUpdate', GlideScroll)
    end
    -- 鼠标停在滑条上滚也走同一套，不然那里是滑条自己的步长、一帧到位。
    -- 滑条的Track/Thumb是子框，滚轮不一定冒泡到bar，逐个接上。
    scroll:SetScript('OnMouseWheel', OnWheel)
    bar:EnableMouseWheel(true)
    bar:SetScript('OnMouseWheel', OnWheel)
    if track then
        track:EnableMouseWheel(true)
        track:SetScript('OnMouseWheel', OnWheel)
        if track.Thumb then
            track.Thumb:EnableMouseWheel(true)
            track.Thumb:SetScript('OnMouseWheel', OnWheel)
        end
    end

    local entries = MarkedPlayers:GetList()
    if #entries == 0 then
        local empty = content:CreateFontString(nil, 'ARTWORK', 'GameFontDisable')
        empty:SetPoint('TOPLEFT', 0, 0)
        empty:SetText(L['名单为空'])
    else
        local y = 0
        for i, entry in ipairs(entries) do
            if i % 2 == 0 then
                local stripe = content:CreateTexture(nil, 'BACKGROUND')
                stripe:SetPoint('TOPLEFT', 0, -y)
                stripe:SetSize(contentWidth, ROW_HEIGHT)
                stripe:SetColorTexture(1, 1, 1, 0.025)
            end
            Cell(content, COLUMNS[1].x, y, COLUMNS[1].width, entry.id, ROW_FONT)
            Cell(content, COLUMNS[2].x, y, COLUMNS[2].width, entry.name or L['未知'], ROW_FONT)
            Cell(content, COLUMNS[3].x, y, COLUMNS[3].width, entry.realm or L['未知'], ROW_FONT)
            y = y + ROW_HEIGHT
        end
        content:SetHeight(math.max(1, y + 6))
    end

    -- 内容高度是建完行后才有的，主动刷一次滚动范围，否则ScrollUtil的范围还是0。
    scroll:UpdateScrollChildRect()
    local onRangeChanged = scroll:GetScript('OnScrollRangeChanged')
    if onRangeChanged then
        onRangeChanged(scroll, 0, scroll:GetVerticalScrollRange())
    end

    UI:ApplyFont(f, true)
    tinsert(UISpecialFrames, 'FoehnNGAMarkedList')
    panel = f
end

function ShowMarkedPlayers()
    if not panel then
        Build()
    end
    panel:Show()
end
