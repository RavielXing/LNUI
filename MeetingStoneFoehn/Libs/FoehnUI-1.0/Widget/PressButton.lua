-- 通用按压按钮：银框按钮（暴雪UIMenuButtonStretchTemplate那张贴图）按下时外框不动，里面的脸、字、图标一起缩。
-- 结构：
--   外框：贴图外圈4个纹素（银线+内侧黑线），16块，钉在按钮四边，永远不动。
--   脸：贴图里面那块（纹素4..76 × 4..22），9块，钉在一个看不见的脸框上；平时离按钮四边4，按下四边各再缩 inset。
--       缩出来的那一圈不铺颜色，露出按钮后面的底（脸本身是半透明黑，露出来的圈比脸亮，四边都看得出来）。
--   内容：一个子框 content，按钮的字、ARTWORK/OVERLAY层的图标都挂到它下面。按下时 content 锚在按钮中心、
--       SetScale(scale)，里面所有东西围着按钮中心一起缩；松开 SetScale(1)、铺满按钮。
-- 按下/松开时从不改业务的字和图标的锚点、尺寸、字号：只改 content 自己的缩放和脸框。
-- 字和图标挂进 content 时（建按钮时一次；之后新建的在第一次按下前一刻），把“相对按钮”的锚点换成“相对 content”，
-- 偏移原样；content 不缩放时和按钮一样大、同一个位置，所以换完画面一个像素都不变。
-- 按钮自己的字串（ButtonText）挂进内容框后，按钮还得管得到它（禁用换灰字、悬停换亮字）。第一次建按钮时拿一个临时按钮
-- 试一次；不行就退一步：字串留在按钮上，只把锚点换成相对内容框（位置跟着缩），字号按下时用SetTextScale缩、松开放回。
-- 按钮的“按下文字偏移”（PushedTextOffset）设成0：暴雪按钮默认按下时把字往右下挪、松开挪回，
-- 这个挪动是在锚点上加减的，和改锚点的做法叠在一起会越点越偏。
-- 入口（只有这一套实现）：
--   UI:CreatePressButton(parent[, name])   新建一个银框按钮（带UIMenuButtonStretchTemplate的字体和高亮）
--   UI:GetClass('PressButton')             同上的类，业务类继承它
--   UI:ApplyPressButton(button, ...)       把现成的按钮改成这样；...是另外也算“按下”的子按钮（下拉框右边的小三角）
--   UI:SetPressButtonColor(button, r, g, b) 外框的银线染成这个颜色，不给颜色是原样的银色
--   UI:GetPressContent(button)             内容框：自己新建的字/图标想直接挂在里面，可以用它当父框和锚点
-- 用了这套的按钮，别再SetScript('OnMouseDown'/'OnMouseUp'/'OnSizeChanged')，要加逻辑用HookScript
-- （OnSizeChanged上挂着“尺寸变了重排脸”）。
-- ApplyPressButton对同一个按钮只生效一次：第二次调用直接返回，带的“另外也算按下”的子按钮不会再挂。
-- 之后才建的图标想从头就在内容框里，用GetPressContent当父框建（留在按钮上的要到第一次按下才挂进去，
-- 那之前它压在按钮的悬停高亮下面）。
local UI = LibStub('FoehnUI-1.0')

local TEXTURE = [[Interface\Buttons\UI-Silver-Button-Up]]
local TEX_W, TEX_H = 128, 32

-- 贴图切线（纹素）和它们在按钮上的位置：{相对哪条边, 偏移}
local TX = { 0, 4, 12, 68, 76, 80 }
local TY = { 0, 4, 6, 20, 22, 26 }
local X_EDGES = { { 'LEFT', 0 }, { 'LEFT', 4 }, { 'LEFT', 12 }, { 'RIGHT', -12 }, { 'RIGHT', -4 }, { 'RIGHT', 0 } }
local Y_EDGES = { { 'TOP', 0 }, { 'TOP', -4 }, { 'TOP', -6 }, { 'BOTTOM', 6 }, { 'BOTTOM', 4 }, { 'BOTTOM', 0 } }

local FACE_INSET = 4        -- 脸平时离按钮四边
local FACE_CORNER_W = 8     -- 脸左右两端不拉伸的宽度（纹素4..12、68..76）
local FACE_CORNER_H = 2     -- 脸上下两端不拉伸的高度（纹素4..6、20..22）

-- 按下的量。按下那一刻读，改了下一次按就生效。
--   inset：脸四边各再缩多少（UI单位，取整到物理像素，至少1像素）
--   scale：内容（字、图标、▼）围着按钮中心缩到多少
local PressConfig = { inset = 2, scale = 0.90 }
UI.PressButtonConfig = PressConfig

-- 原模板自己的九块：换成拆层后藏起来（模板的OnShow/OnEnable还会给它们换贴图，藏着不影响）。
local TEMPLATE_PIECES = {
    'TopLeft', 'TopRight', 'BottomLeft', 'BottomRight',
    'TopMiddle', 'MiddleLeft', 'MiddleRight', 'BottomMiddle', 'MiddleMiddle',
}

local function Place(texture, relative, x0, y0, x1, y1)
    texture:ClearAllPoints()
    texture:SetPoint('TOPLEFT', relative, y0[1] .. x0[1], x0[2], y0[2])
    texture:SetPoint('BOTTOMRIGHT', relative, y1[1] .. x1[1], x1[2], y1[2])
end

local function NewPiece(button, own, i, j, sublevel)
    local texture = button:CreateTexture(nil, 'BACKGROUND', nil, sublevel)
    texture:SetTexture(TEXTURE)
    texture:SetTexCoord(TX[i] / TEX_W, TX[i + 1] / TEX_W, TY[j] / TEX_H, TY[j + 1] / TEX_H)
    own[texture] = true
    return texture
end

-- 物理像素在这个按钮上合多少UI单位。
local function PixelUnit(button)
    local scale = button:GetEffectiveScale()
    if not scale or scale <= 0 then
        return 1
    end
    return PixelUtil.GetPixelToUIUnitFactor() / scale
end

local function PressInset(button)
    local unit = PixelUnit(button)
    return math.max(unit, math.floor(PressConfig.inset / unit + 0.5) * unit)
end

-- 脸框四边离按钮inset；脸的左右端宽度不超过脸宽一半，上下端高度不超过脸高一半（小按钮按下时不翻转）。
local function LayoutFace(state, inset)
    local button, box = state.button, state.box
    box:ClearAllPoints()
    box:SetPoint('TOPLEFT', button, 'TOPLEFT', inset, -inset)
    box:SetPoint('BOTTOMRIGHT', button, 'BOTTOMRIGHT', -inset, inset)

    local width = (button:GetWidth() or 0) - 2 * inset
    local height = (button:GetHeight() or 0) - 2 * inset
    local cw, ch = FACE_CORNER_W, FACE_CORNER_H
    if width > 0 and width < 2 * cw then
        cw = width / 2
    end
    if height > 0 and height < 2 * ch then
        ch = height / 2
    end
    local xs = { { 'LEFT', 0 }, { 'LEFT', cw }, { 'RIGHT', -cw }, { 'RIGHT', 0 } }
    local ys = { { 'TOP', 0 }, { 'TOP', -ch }, { 'BOTTOM', ch }, { 'BOTTOM', 0 } }
    for i = 1, 3 do
        for j = 1, 3 do
            Place(state.face[(i - 1) * 3 + j], box, xs[i], ys[j], xs[i + 1], ys[j + 1])
        end
    end
end

-- 哪些算“内容”：字串，和ARTWORK/OVERLAY层的贴图；外框/脸、按钮的四态贴图、底层和高亮层都不算。
local function IsContent(state, region)
    if state.own[region] then
        return false
    end
    local button = state.button
    if region == button:GetHighlightTexture() or region == button:GetNormalTexture()
        or region == button:GetPushedTexture() or region == button:GetDisabledTexture() then
        return false
    end
    local kind = region:GetObjectType()
    if kind == 'FontString' then
        return true
    end
    if kind == 'Texture' then
        local layer = region:GetDrawLayer()
        return layer == 'ARTWORK' or layer == 'OVERLAY'
    end
    return false
end

-- 锚点里“相对按钮”的换成“相对内容框”，偏移原样；没有相对按钮的锚点就不碰。
local function Rebase(region, button, content)
    local count = region:GetNumPoints()
    local points, found = {}, false
    for i = 1, count do
        local point, relativeTo, relativePoint, x, y = region:GetPoint(i)
        if relativeTo == button then
            relativeTo, found = content, true
        end
        points[i] = { point, relativeTo, relativePoint or point, x or 0, y or 0 }
    end
    if not found then
        return
    end
    region:ClearAllPoints()
    for i = 1, count do
        local p = points[i]
        region:SetPoint(p[1], p[2], p[3], p[4], p[5])
    end
end

-- 按钮的字串换到别的父框下，按钮还管不管得到它（换字体对象）。只试一次。
local reparentText
local function CanReparentText()
    if reparentText == nil then
        local ok, result = pcall(function()
            local probe = CreateFrame('Button', nil, UIParent, 'UIMenuButtonStretchTemplate')
            probe:Hide()
            probe:SetNormalFontObject('GameFontNormal')
            probe:SetDisabledFontObject('GameFontDisable')
            probe:SetText('x')
            local text = probe:GetFontString()
            text:SetParent(CreateFrame('Frame', nil, probe))
            probe:Disable()
            local disabled = text:GetFontObject() == probe:GetDisabledFontObject()
            probe:Enable()
            local normal = text:GetFontObject() == probe:GetNormalFontObject()
            return disabled and normal
        end)
        reparentText = ok and result and true or false
    end
    return reparentText
end

-- 把按钮身上的内容挂进内容框。只在内容框没缩放时调（建按钮时、每次按下前一刻），这时换父框和锚点画面不变。
local function Adopt(state)
    local button, content = state.button, state.content
    local text = state.keepText and button:GetFontString()
    for _, region in ipairs({ button:GetRegions() }) do
        if region == text then
            Rebase(region, button, content)
        elseif IsContent(state, region) then
            region:SetParent(content)
        end
    end
    for _, region in ipairs({ content:GetRegions() }) do
        Rebase(region, button, content)
    end
end

-- 同一时间只会有一个按钮按着。看门的框每帧看：鼠标还按着、还在按钮上、按钮还显示还可用，不满足就松开。
-- 不靠OnLeave/OnHide/OnDisable：业务会SetScript这些脚本，钩子会被冲掉。
local current, currentMouse
local watcher = CreateFrame('Frame')
watcher:Hide()

local function Rest(state)
    if state.textScale then
        local text = state.button:GetFontString()
        if text then
            text:SetTextScale(state.textScale)
        end
        state.textScale = nil
    end
    local content = state.content
    content:SetScale(1)
    content:ClearAllPoints()
    content:SetAllPoints(state.button)
    LayoutFace(state, FACE_INSET)
end

local function Release(state)
    if not state or current ~= state then
        return
    end
    current, currentMouse = nil, nil
    watcher:Hide()
    Rest(state)
end

local function Press(state, mouse)
    local button = state.button
    if current == state then
        return
    end
    if current then
        Release(current)
    end
    if not button:IsEnabled() or not button:IsVisible() then
        return
    end
    current, currentMouse = state, mouse or 'LeftButton'
    watcher:Show()

    -- 先在没缩放时把新内容挂进来，再缩。
    Rest(state)
    Adopt(state)
    local width, height = button:GetSize()
    local content = state.content
    content:ClearAllPoints()
    content:SetPoint('CENTER', button, 'CENTER', 0, 0)
    content:SetSize(width, height)
    content:SetScale(PressConfig.scale)
    local text = state.keepText and button:GetFontString()
    if text then
        state.textScale = text:GetTextScale()
        text:SetTextScale(state.textScale * PressConfig.scale)
    end
    LayoutFace(state, FACE_INSET + PressInset(button))
end

watcher:SetScript('OnUpdate', function()
    local state = current
    if not state then
        watcher:Hide()
        return
    end
    local button = state.button
    if not button:IsVisible() or not button:IsEnabled() or not button:IsMouseOver()
        or not IsMouseButtonDown(currentMouse) then
        Release(state)
    end
end)

function UI:ApplyPressButton(button, ...)
    if button.FoehnPress then
        return button
    end
    local own = {}
    local state = { button = button, own = own, face = {}, frame = {}, keepText = not CanReparentText() }
    button.FoehnPress = state

    for _, key in ipairs(TEMPLATE_PIECES) do
        local piece = button[key]
        if piece then
            piece:Hide()
        end
    end

    -- 外框：5×5格去掉中间3×3
    for i = 1, 5 do
        for j = 1, 5 do
            if not (i >= 2 and i <= 4 and j >= 2 and j <= 4) then
                local piece = NewPiece(button, own, i, j, 0)
                state.frame[#state.frame + 1] = piece
                Place(piece, button, X_EDGES[i], Y_EDGES[j], X_EDGES[i + 1], Y_EDGES[j + 1])
            end
        end
    end

    local box = button:CreateTexture(nil, 'BACKGROUND', nil, -8)
    box:SetColorTexture(0, 0, 0, 0)
    own[box] = true
    state.box = box

    for i = 1, 3 do
        for j = 1, 3 do
            state.face[(i - 1) * 3 + j] = NewPiece(button, own, i + 1, j + 1, 2)
        end
    end

    -- 内容框：不接鼠标，点击照旧落在按钮上。
    local content = CreateFrame('Frame', nil, button)
    content:EnableMouse(false)
    state.content = content
    Rest(state)

    -- 按下时字不另外挪（见文件头）。
    if button.SetPushedTextOffset then
        button:SetPushedTextOffset(0, 0)
    end
    -- 模板自带的字现在就挂进来：业务之后SetPoint不写相对谁的，就是相对内容框。
    Adopt(state)

    local function OnMouseDown(_, mouse)
        Press(state, mouse)
    end
    local function OnMouseUp()
        Release(state)
    end
    -- 换掉模板的按下/松开（它换整张Down贴图、把Icon挪1像素，禁用后松开就不挪回来），别的脚本不动。
    button:SetScript('OnMouseDown', OnMouseDown)
    button:SetScript('OnMouseUp', OnMouseUp)
    for i = 1, select('#', ...) do
        local trigger = select(i, ...)
        trigger:HookScript('OnMouseDown', OnMouseDown)
        trigger:HookScript('OnMouseUp', OnMouseUp)
    end
    -- 尺寸变了重排脸（小按钮的脸两端宽度跟着尺寸算）；按着的时候不动，松开会重排。
    button:HookScript('OnSizeChanged', function()
        if current ~= state then
            LayoutFace(state, FACE_INSET)
        end
    end)
    return button
end

function UI:SetPressButtonColor(button, r, g, b)
    for _, piece in ipairs(button.FoehnPress.frame) do
        piece:SetVertexColor(r or 1, g or 1, b or 1)
    end
end

function UI:GetPressContent(button)
    local state = button.FoehnPress
    return state and state.content
end

function UI:CreatePressButton(parent, name)
    local button = CreateFrame('Button', name, parent, 'UIMenuButtonStretchTemplate')
    return self:ApplyPressButton(button)
end

local PressButton = UI:NewClass('PressButton', 'Button.UIMenuButtonStretchTemplate')

function PressButton:Constructor()
    UI:ApplyPressButton(self)
end
