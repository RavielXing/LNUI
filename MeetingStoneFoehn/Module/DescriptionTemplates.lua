BuildEnv(...)
-- 说明模板：创建页“队伍说明”标题右边的“模板设置”按钮打开的小窗。
-- 窗口挂UIParent、普通框（没有安全按钮），可拖动，Esc、右上角叉都能关；关窗只调自己的Hide，战斗中也能开关。
-- 上面是已存模板（最多10条，一行一条、不滚动）：行首序号是拖动把手，中间点一下把模板填进说明框（替换原文），
-- 行尾“编辑”“删除”。下面是多行输入框，右边“清空内容”“保存模板/保存编辑”。
-- 存档在MEETINGSTONE_UI_DB.DESC_TEMPLATES，全账号一份，就是一张按显示顺序排的字符串数组；序号不写进文本。
-- 表单收起（切页签、关主窗、交还暴雪）时窗口跟着关；关窗丢掉没保存的输入和编辑态，重开是干净的。
DescriptionTemplates = {}
local Templates = DescriptionTemplates
local MAX_TEMPLATES = 10
-- 说明框的字数上限读不到时按这个（暴雪LFGListCreationDescription的maxLetters）。
local DEFAULT_MAX_LETTERS = 255
local FRAME_NAME = 'MeetingStoneFoehnTemplateFrame'
local WIDTH = 400
local PADDING = 16
local LIST_TOP = 44
local ROW_HEIGHT = 20
local NUMBER_WIDTH = 22
local ACTION_WIDTH = 48
local ACTION_GAP = 4
local BUTTON_WIDTH = 88
-- 输入框至少4行字高；行高按输入框字体的字号加行距算，读不到字号按12。
local INPUT_LINES = 4
local INPUT_LINE_GAP = 4
local INPUT_PADDING = 8
-- 输入框外框比框本身四边各大5（InputScrollFrameTemplate的边框贴图）。
local INPUT_BORDER = 5
local BACKGROUND = { 0.012, 0.012, 0.016, 1 }
local EDIT_MARK = { 0.2, 0.6, 1, 0.22 }
local GAP_COLOR = { 0.2, 0.6, 1, 1 }
local OK_COLOR = { 0.3, 1, 0.3 }
local ERROR_COLOR = { 1, 0.3, 0.3 }
local STATUS_SECONDS = 3
-- 撤销：连续打字在这段时间里算一步；最多记这么多步。
local UNDO_MERGE_SECONDS = 1
local UNDO_DEPTH = 30
-- 序号：中文客户端用带圈数字，别的语言的默认字体没有这些字，用阿拉伯数字。
local NUMBERS
do
    local locale = GAME_LOCALE or GetLocale()

    if locale == 'zhCN' or locale == 'zhTW' then
        NUMBERS = { '①', '②', '③', '④', '⑤', '⑥', '⑦', '⑧', '⑨', '⑩' }
    else
        NUMBERS = {}

        for i = 1, MAX_TEMPLATES do
            NUMBERS[i] = tostring(i)
        end
    end
end

-- 存档
-- 第一次取时整理一遍：不是字符串的、空的丢掉，多于10条的只留前10条（老存档、手改存档不报错）。
local checked

local function List()
    local db = _G.MEETINGSTONE_UI_DB
    local list = db and db.DESC_TEMPLATES

    if type(list) ~= 'table' then
        list = {}

        if db then
            db.DESC_TEMPLATES = list
        end

        checked = true
    end

    if not checked then
        checked = true
        local kept = {}

        for i = 1, #list do
            local text = list[i]

            if type(text) == 'string' and text:find('%S') and #kept < MAX_TEMPLATES then
                kept[#kept + 1] = text
            end
        end

        wipe(list)

        for i = 1, #kept do
            list[i] = kept[i]
        end
    end

    return list
end

-- 按字符（UTF-8码点）截到maxLetters个，跟EditBox的SetMaxLetters同一个数法（中文一个字算1个）。
local function CutLetters(text, maxLetters)

    if type(maxLetters) ~= 'number' or maxLetters <= 0 then
        return text
    end

    local count, i, len = 0, 1, #text

    while i <= len do
        count = count + 1

        if count > maxLetters then
            return text:sub(1, i - 1)
        end

        local c = text:byte(i)
        i = i + (c >= 0xF0 and 4 or c >= 0xE0 and 3 or c >= 0xC0 and 2 or 1)
    end

    return text
end

Templates.CutLetters = CutLetters
-- 说明框的字数上限：以暴雪说明框自己的为准，读不到（或0＝不限）按255。
function Templates:GetMaxLetters()
    local box = CreatePanel and CreatePanel.SummaryBox
    local n = box and box.GetMaxLetters and box:GetMaxLetters()

    if type(n) ~= 'number' or n <= 0 then
        return DEFAULT_MAX_LETTERS
    end

    return n
end

local function IsBlank(text)
    return type(text) ~= 'string' or not text:find('%S')
end

function Templates:GetList()
    return List()
end

-- 新增一条，放末尾。返回(成功, 失败原因)。
function Templates:Add(text)

    if IsBlank(text) then
        return false, L['内容为空，没有保存']
    end

    local list = List()

    if #list >= MAX_TEMPLATES then
        return false, format(L['最多保存%d条模板'], MAX_TEMPLATES)
    end

    list[#list + 1] = CutLetters(text, self:GetMaxLetters())

    return true
end

-- 用新文本覆盖第index条；新文本是空的就删掉这一条。返回(成功, 删了没有)。
function Templates:Update(index, text)
    local list = List()

    if not list[index] then
        return false
    end

    if IsBlank(text) then
        tremove(list, index)

        return true, true
    end

    list[index] = CutLetters(text, self:GetMaxLetters())

    return true, false
end

function Templates:Remove(index)
    local list = List()

    if not list[index] then
        return false
    end

    tremove(list, index)

    return true
end

-- 第from条挪到第to位（按挪完以后的位置算）。没挪地方返回假。
function Templates:Move(from, to)
    local list = List()

    if not list[from] or to < 1 or to > #list or to == from then
        return false
    end

    local text = tremove(list, from)
    tinsert(list, to, text)

    return true
end

-- 一条挪了位置以后，原来第i条现在在第几条。
local function MovedIndex(i, from, to)

    if i == from then
        return to
    elseif from < to and i > from and i <= to then
        return i - 1
    elseif from > to and i >= to and i < from then
        return i + 1
    end

    return i
end

Templates.MovedIndex = MovedIndex
-- 显示用：换行换成空格（行里只有一行），'|'双写（不然玩家写的竖线会被当成颜色码）。
local function OneLine(text)
    return (text:gsub('|', '||'):gsub('\r?\n', ' '))
end

local function Escape(text)
    return (text:gsub('|', '||'))
end

-- 窗口
local function NewPressButton(parent, text, width, height)
    local button = UI:CreatePressButton(parent)
    button:SetSize(width, height)
    button:SetText(text)

    return button
end

function Templates:SetStatus(text, ok)
    local status = self.status
    status:SetText(text or '')
    local color = ok and OK_COLOR or ERROR_COLOR
    status:SetTextColor(color[1], color[2], color[3])

    if self.statusTimer then
        self.statusTimer:Cancel()
        self.statusTimer = nil
    end

    if text and text ~= '' then
        self.statusTimer = C_Timer.NewTimer(STATUS_SECONDS, function()
            self.statusTimer = nil
            status:SetText('')
        end)
    end
end

local function RowContentEnter(button)
    local text = button.row.text

    if not text then
        return
    end

    GameTooltip:SetOwner(button, 'ANCHOR_RIGHT')
    GameTooltip:SetText(L['点击复制'], 0.1, 1, 0.1)

    for line in (Escape(text) .. '\n'):gmatch('(.-)\r?\n') do
        GameTooltip:AddLine(line ~= '' and line or ' ', 1, 1, 1, true)
    end

    GameTooltip:Show()
end

local function NumberEnter(button)

    if not button.row.text then
        return
    end

    GameTooltip:SetOwner(button, 'ANCHOR_RIGHT')
    GameTooltip:SetText(L['拖动调整顺序'], 1, 1, 1)
    GameTooltip:Show()
end

function Templates:CreateRow(parent, index)
    local row = CreateFrame('Frame', nil, parent)
    row:SetHeight(ROW_HEIGHT)
    row:SetPoint('TOPLEFT', 0, -(index - 1) * ROW_HEIGHT)
    row:SetPoint('TOPRIGHT', 0, -(index - 1) * ROW_HEIGHT)
    row.slot = index
    local mark = row:CreateTexture(nil, 'BACKGROUND')
    mark:SetAllPoints()
    mark:SetColorTexture(EDIT_MARK[1], EDIT_MARK[2], EDIT_MARK[3], EDIT_MARK[4])
    mark:Hide()
    row.mark = mark
    -- 序号：只管拖，点了什么也不做。按住挪过游戏自己的拖动门槛才算拖。
    local number = CreateFrame('Button', nil, row)
    number:SetSize(NUMBER_WIDTH, ROW_HEIGHT)
    number:SetPoint('LEFT')
    number:SetNormalFontObject('GameFontNormal')
    number:SetHighlightTexture([[Interface\QuestFrame\UI-QuestTitleHighlight]], 'ADD')
    number:RegisterForDrag('LeftButton')
    number:SetScript('OnDragStart', function()
        self:BeginDrag(row)
    end)

    number:SetScript('OnDragStop', function()
        self:EndDrag(true)
    end)

    number:SetScript('OnEnter', NumberEnter)
    number:SetScript('OnLeave', GameTooltip_Hide)
    number.row = row
    row.number = number
    local delete = NewPressButton(row, L['删除'], ACTION_WIDTH, ROW_HEIGHT)
    delete:SetPoint('RIGHT')
    delete:SetScript('OnClick', function()
        self:DeleteAt(row.index)
    end)

    row.delete = delete
    -- 模板内容：一行，放不下暴雪自己补省略号；点了选中到输入框（复制/编辑同一入口）。
    local content = CreateFrame('Button', nil, row)
    content:SetPoint('LEFT', number, 'RIGHT', 4, 0)
    content:SetPoint('RIGHT', delete, 'LEFT', -ACTION_GAP, 0)
    content:SetHeight(ROW_HEIGHT)
    content:SetHighlightTexture([[Interface\QuestFrame\UI-QuestTitleHighlight]], 'ADD')
    local label = content:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
    label:SetPoint('LEFT', 2, 0)
    label:SetPoint('RIGHT', -2, 0)
    label:SetJustifyH('LEFT')
    label:SetWordWrap(false)
    content.label = label
    content.row = row
    content:SetScript('OnClick', function()
        self:EditAt(row.index)
    end)

    content:SetScript('OnEnter', RowContentEnter)
    content:SetScript('OnLeave', GameTooltip_Hide)
    row.content = content

    return row
end

-- 输入框的Ctrl+Z：只撤输入框里玩家自己打的字。暴雪的EditBox没有自带撤销，这里记一小串“改之前的字”：
-- 一段连续打字（间隔不到1秒）算一步；程序SetText（编辑、保存、清空、撤销本身）不进栈，编辑/保存/清空还会把栈清掉。
local function UndoTextChanged(box, userInput)
    local undo = box.undo
    local text = box:GetText()

    if userInput then
        local now = GetTime()

        if text ~= undo.last and (now - (undo.time or 0) > UNDO_MERGE_SECONDS or #undo == 0) then
            undo[#undo + 1] = undo.last

            if #undo > UNDO_DEPTH then
                tremove(undo, 1)
            end
        end

        undo.time = now
    elseif not undo.restoring then
        wipe(undo)
        undo.time = nil
    end

    undo.last = text
end

local function Undo(box)
    local undo = box.undo
    local text = tremove(undo)

    if not text then
        return
    end

    undo.restoring = true
    box:SetText(text)
    undo.restoring = nil
    undo.time = nil
    box:SetCursorPosition(#text)
end

local function UndoKeyDown(box, key)

    if key == 'Z' and (IsControlKeyDown() or (IsMetaKeyDown and IsMetaKeyDown())) then
        Undo(box)
    end
end

function Templates:Create()
    local f = CreateFrame('Frame', FRAME_NAME, UIParent)
    f:SetFrameStrata('DIALOG')
    f:SetToplevel(true)
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag('LeftButton')
    f:SetScript('OnDragStart', f.StartMoving)
    f:SetScript('OnDragStop', f.StopMovingOrSizing)
    f:SetClampedToScreen(true)
    f:Hide()
    local bg = f:CreateTexture(nil, 'BACKGROUND')
    bg:SetAllPoints()
    bg:SetColorTexture(BACKGROUND[1], BACKGROUND[2], BACKGROUND[3], BACKGROUND[4])
    local border = CreateFrame('Frame', nil, f, 'SecureDialogBorderDarkTemplate')
    border:SetAllPoints()
    border:SetFrameLevel(f:GetFrameLevel())
    local title = f:CreateFontString(nil, 'ARTWORK', 'GameFontNormalLarge')
    title:SetPoint('TOPLEFT', PADDING, -16)
    title:SetText(L['模板设置'])
    local close = CreateFrame('Button', nil, f, 'UIPanelCloseButtonNoScripts')
    close:SetPoint('TOPRIGHT', -4, -4)
    close:SetScript('OnClick', function()
        f:Hide()
    end)

    -- 出错/保存的短句，几秒后自己消失，不常驻。放标题右边，不另占一行。
    local status = f:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
    status:SetPoint('LEFT', title, 'RIGHT', 12, 0)
    status:SetPoint('RIGHT', close, 'LEFT', -4, 0)
    status:SetJustifyH('LEFT')
    status:SetWordWrap(false)
    self.status = status
    -- 列表：固定10行高，不滚动；不足10条下面空着。
    local listFrame = CreateFrame('Frame', nil, f)
    listFrame:SetPoint('TOPLEFT', PADDING, -LIST_TOP)
    listFrame:SetPoint('TOPRIGHT', -PADDING, -LIST_TOP)
    listFrame:SetHeight(ROW_HEIGHT * MAX_TEMPLATES)
    self.listFrame = listFrame
    self.rows = {}

    for i = 1, MAX_TEMPLATES do
        self.rows[i] = self:CreateRow(listFrame, i)
    end

    -- 输入框：跟说明框同一个暴雪模板（多行、框里滚动、同一套边框），字数上限跟说明框一样。
    local input = CreateFrame('ScrollFrame', nil, f, 'InputScrollFrameTemplate')
    local box = input.EditBox
    local _, fontSize = box:GetFont()

    if type(fontSize) ~= 'number' or fontSize <= 0 then
        fontSize = 12
    end

    local inputHeight = math.ceil(INPUT_LINES * (fontSize + INPUT_LINE_GAP) + INPUT_PADDING)
    local inputWidth = WIDTH - 2 * PADDING - BUTTON_WIDTH - 12 - 2 * INPUT_BORDER
    local inputTop = LIST_TOP + ROW_HEIGHT * MAX_TEMPLATES + 10 + INPUT_BORDER
    input:SetPoint('TOPLEFT', PADDING + INPUT_BORDER, -inputTop)
    input:SetSize(inputWidth, inputHeight)
    -- 模板加载时框还是0宽，这几样要按真尺寸再设一次（照InputScrollFrame_OnLoad）。
    box:SetWidth(inputWidth - 18)
    box:SetMaxLetters(self:GetMaxLetters())
    box.Instructions:SetWidth(inputWidth)
    box.Instructions:SetText(L['输入模板内容'])

    if input.CharCount then
        input.CharCount:Hide()
    end

    box.undo = {}
    box:HookScript('OnTextChanged', UndoTextChanged)
    box:SetScript('OnKeyDown', UndoKeyDown)
    self.input = input
    self.box = box
    local clear = NewPressButton(f, L['清空内容'], BUTTON_WIDTH, 22)
    clear:SetPoint('TOPRIGHT', -PADDING, -(inputTop - INPUT_BORDER))
    clear:SetScript('OnClick', function()
        self:ClearInput()
    end)

    self.clearButton = clear
    local save = NewPressButton(f, L['保存模板'], BUTTON_WIDTH, 22)
    save:SetPoint('TOP', clear, 'BOTTOM', 0, -6)
    save:SetScript('OnClick', function()
        self:Save()
    end)

    self.saveButton = save
    local back = NewPressButton(f, L['返回'], BUTTON_WIDTH, 22)
    back:Hide()
    back:SetScript('OnClick', function()
        self:Back()
    end)

    self.backButton = back
    self.buttonTop = inputTop - INPUT_BORDER
    f:SetSize(WIDTH, inputTop + inputHeight + INPUT_BORDER + PADDING)
    f:SetPoint('CENTER', UIParent, 'CENTER', 0, 60)
    -- 拖动：松手事件由按下的那个序号按钮收（行按位置固定，拖动中它一直显示）；万一松手那一下丢了，
    -- 看见左键已经抬起也按松手处理。半透明副本跟着鼠标，能插的那道缝亮一条蓝线；副本和蓝线都不接鼠标。
    local ghost = CreateFrame('Frame', nil, f)
    ghost:SetSize(WIDTH - 2 * PADDING, ROW_HEIGHT)
    ghost:SetFrameStrata('TOOLTIP')
    ghost:EnableMouse(false)
    ghost:SetAlpha(0.6)
    ghost:Hide()
    local ghostBg = ghost:CreateTexture(nil, 'BACKGROUND')
    ghostBg:SetAllPoints()
    ghostBg:SetColorTexture(0.2, 0.2, 0.2, 0.9)
    local ghostNumber = ghost:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
    ghostNumber:SetPoint('CENTER', ghost, 'LEFT', NUMBER_WIDTH / 2, 0)
    local ghostText = ghost:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
    ghostText:SetPoint('LEFT', NUMBER_WIDTH + 6, 0)
    ghostText:SetPoint('RIGHT', -6, 0)
    ghostText:SetJustifyH('LEFT')
    ghostText:SetWordWrap(false)
    ghost.number, ghost.text = ghostNumber, ghostText
    self.ghost = ghost
    local gapLine = CreateFrame('Frame', nil, listFrame)
    gapLine:SetSize(WIDTH - 2 * PADDING, 2)
    gapLine:SetFrameLevel(listFrame:GetFrameLevel() + 20)
    gapLine:EnableMouse(false)
    gapLine:Hide()
    local gapTexture = gapLine:CreateTexture(nil, 'OVERLAY')
    gapTexture:SetAllPoints()
    gapTexture:SetColorTexture(GAP_COLOR[1], GAP_COLOR[2], GAP_COLOR[3], GAP_COLOR[4])
    self.gapLine = gapLine
    self.dragOwner = CreateFrame('Frame', nil, f)
    f:SetScript('OnShow', function()
        self:Reset()
        self:Paint()
    end)

    -- 关窗（Esc、叉、表单收起）：拖动取消不改顺序，没保存的输入和编辑态都丢掉。
    f:SetScript('OnHide', function()
        self:EndDrag(false)
        self:Reset()
    end)

    -- 按Esc关：输入框有焦点时Esc先让出焦点（输入框自己处理），再按一次关窗。
    tinsert(UISpecialFrames, FRAME_NAME)
    self.frame = f
    f:SetScale(MainPanel and MainPanel.GetScale and MainPanel:GetScale() or 1)

    if Addon and Addon.RegisterMessage then
        Addon:RegisterMessage('MEETINGSTONE_UI_SCALE_CHANGED', function(_, scale)

            if type(scale) == 'number' and scale > 0 then
                f:SetScale(scale)
            end
        end)
    end
end

-- 回到干净状态：不在编辑、输入框空、撤销栈空、没有提示。
function Templates:Reset()
    self.editing = nil
    self.box:SetText('')
    self.box:ClearFocus()
    self:SetStatus(nil)
    self:UpdateSaveButton()
end

function Templates:UpdateSaveButton()
    self.saveButton:SetText(self.editing and L['保存编辑'] or L['保存模板'])
    self:LayoutButtons()
end

function Templates:LayoutButtons()
    local top = -self.buttonTop

    if self.editing then
        self.backButton:Show()
        self.backButton:SetPoint('TOPRIGHT', -PADDING, top)
        self.clearButton:ClearAllPoints()
        self.clearButton:SetPoint('TOP', self.backButton, 'BOTTOM', 0, -4)
        self.saveButton:ClearAllPoints()
        self.saveButton:SetPoint('TOP', self.clearButton, 'BOTTOM', 0, -4)
    else
        self.backButton:Hide()
        self.clearButton:ClearAllPoints()
        self.clearButton:SetPoint('TOPRIGHT', -PADDING, top)
        self.saveButton:ClearAllPoints()
        self.saveButton:SetPoint('TOP', self.clearButton, 'BOTTOM', 0, -6)
    end
end

function Templates:Back()

    if not self.editing then
        return
    end

    self.editing = nil
    self.box:SetText('')
    self:UpdateSaveButton()
end

-- 按当前顺序画10行；拖动中画的是“拿掉被拖那条以后”的顺序（其余行往上补）。
function Templates:Paint()

    if not self.frame then
        return
    end

    local list = List()
    local drag = self.drag
    local order = drag and drag.order or list

    for i = 1, MAX_TEMPLATES do
        local row = self.rows[i]
        local text = order[i]
        row.text = text
        row.index = not drag and text and i or nil

        if text then
            row.number:SetText(NUMBERS[i])
            row.content.label:SetText(OneLine(text))
            row.mark:SetShown(not drag and self.editing == i)
            row.content:Show()
            row.delete:Show()
            row.number:Show()
        else
            row.mark:Hide()
            row.content:Hide()
            row.delete:Hide()
            -- 被拖的序号按钮要一直显示到松手（它收松手事件），只把字清掉。
            row.number:SetText('')
            row.number:SetShown(drag and drag.row == row or false)
        end
    end
end

function Templates:EditAt(index)
    local text = index and List()[index]

    if not text then
        return
    end

    self.editing = index
    self.box:SetText(text)
    self.box:SetFocus()
    self.box:HighlightText(0, #text)
    self.box:SetCursorPosition(#text)
    self:UpdateSaveButton()
    self:Paint()
end

function Templates:DeleteAt(index)

    if not index or not self:Remove(index) then
        return
    end

    local editing = self.editing

    if editing == index then
        -- 删的正是在编辑的那条：退出编辑、清空输入，免得接着编辑一条已经没了的模板。
        self.editing = nil
        self.box:SetText('')
        self:UpdateSaveButton()
    elseif editing and editing > index then
        self.editing = editing - 1
    end

    self:Paint()
end

function Templates:ClearInput()
    self.box:SetText('')
end

function Templates:Save()
    local text = self.box:GetText()
    local editing = self.editing

    if editing then
        local ok, removed = self:Update(editing, text)
        self.editing = nil
        self.box:SetText('')
        self:UpdateSaveButton()

        if ok then
            self:SetStatus(removed and L['已删除'] or L['已保存'], true)
        end
    else
        local ok, reason = self:Add(text)

        if not ok then
            self:SetStatus(reason)

            return
        end

        self.box:SetText('')
        self:SetStatus(L['已保存'], true)
    end

    self:Paint()
end

-- 拖动排序（照StatDiminishing属性悬浮窗的做法）
local function CursorInListSpace(frame)
    local x, y = GetCursorPosition()
    local scale = frame:GetEffectiveScale()

    if type(scale) ~= 'number' or scale <= 0 then
        scale = 1
    end

    return x / scale, y / scale
end

function Templates:DragUpdate()
    local drag = self.drag
    local listFrame = self.listFrame
    local x, y = CursorInListSpace(listFrame)
    self.ghost:ClearAllPoints()
    self.ghost:SetPoint('TOPLEFT', UIParent, 'BOTTOMLEFT', x - drag.dx, y - drag.dy)
    -- 缝的编号：0是第一行上面，n是第n行下面；压在某行上半就是它上面那道，下半就是下面那道。拖出列表就没有缝（松手算取消）。
    local gap
    local left, right, top, bottom = listFrame:GetLeft(), listFrame:GetRight(), listFrame:GetTop(), listFrame:GetBottom()

    if left and x >= left and x <= right and y <= top and y >= bottom then
        gap = math.floor((top - y) / ROW_HEIGHT + 0.5)

        if gap < 0 then
            gap = 0
        elseif gap > drag.count then
            gap = drag.count
        end
    end

    if gap ~= drag.gap then
        drag.gap = gap

        if gap then
            self.gapLine:ClearAllPoints()
            self.gapLine:SetPoint('TOPLEFT', listFrame, 'TOPLEFT', 0, math.min(0, 1 - gap * ROW_HEIGHT))
            self.gapLine:Show()
        else
            self.gapLine:Hide()
        end
    end
end

function Templates:BeginDrag(row)
    local from = row.index

    if self.drag or not from then
        return
    end

    local list = List()
    local order = {}

    for i = 1, #list do
        if i ~= from then
            order[#order + 1] = list[i]
        end
    end

    local x, y = CursorInListSpace(self.listFrame)
    self.drag = {
        from = from,
        row = row,
        order = order,
        count = #order,
        dx = x - (row:GetLeft() or 0),
        dy = y - (row:GetTop() or 0),
    }
    GameTooltip_Hide()
    self.ghost.number:SetText(NUMBERS[from])
    self.ghost.text:SetText(OneLine(list[from]))
    self.ghost:Show()
    self:Paint()
    self:DragUpdate()
    self.dragOwner:SetScript('OnUpdate', function()

        if not IsMouseButtonDown('LeftButton') then
            self:EndDrag(true)
        else
            self:DragUpdate()
        end
    end)
end

-- commit为真、松手时停在列表里的某道缝上才改顺序；拖出列表松手、关窗都只收场不改。
function Templates:EndDrag(commit)
    local drag = self.drag

    if not drag then
        return
    end

    -- 按松手这一刻的光标重算一次缝，别拿上一帧的：拖出列表后马上松手要算取消。
    if commit then
        self:DragUpdate()
    end

    self.drag = nil
    self.dragOwner:SetScript('OnUpdate', nil)
    self.ghost:Hide()
    self.gapLine:Hide()
    local from, gap = drag.from, drag.gap

    if commit and gap and self:Move(from, gap + 1) then
        if self.editing then
            self.editing = MovedIndex(self.editing, from, gap + 1)
        end
    end

    self:Paint()
end

-- 入口
function Templates:Toggle()

    if not self.frame then
        self:Create()
    end

    self.frame:SetShown(not self.frame:IsShown())
end

function Templates:Hide()

    if self.frame then
        self.frame:Hide()
    end
end
