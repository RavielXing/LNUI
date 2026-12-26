BuildEnv(...)

-- 设置页（游戏原生样式）：左分类、右单列滚动、顶上搜索、底栏按键。
-- 选项表、SettingPanel:OnInitialize在OptionPanel.lua；这里只管怎么画，不改选项表。
-- Module.xml里排在OptionPanel.lua后面：OnInitialize调BuildNativeOptions时这里的方法早已定义好。

local NAV_WIDTH = 150
local NAV_ITEM_HEIGHT = 32
-- 扩展插件的分类排在本插件分类下面，中间多空这么多，看得出是另一组。
local NAV_EXTERNAL_GAP = 8
-- 两组上面各有一行不能点的小标题（集合石本体、副本模块），占这么高：中文小字高15，下面留十几像素再接第一颗按钮。
local NAV_HEADER_HEIGHT = 32
-- 不按order的摆法：
-- NATIVE_FIRST：排到所在分类的最前面；NATIVE_PINNED：不进滚动列表、不进搜索，固定在设置页底栏。
local NATIVE_FIRST = { ['col1.ui.uiScale'] = true }
local NATIVE_PINNED = { ['col1.ui.key'] = true }
local KEY_BAR_PATH = { 'col1', 'ui', 'key' }
-- 底栏在窗口底部那条边框带里（内嵌底下面，跟右下角重载脚注同一带、黑白名单页底部按钮同一高度）；
-- 标签离窗口左边20，按钮紧跟在标签右边。
local KEY_BAR_LEFT = 20
local KEY_BAR_BOTTOM = 4
local KEY_BAR_GAP = 10

-- 没生效的可选模块：左栏最后一个设置分类下面出“可选模块”按钮，点开显示模块名（可复制）。
-- addon是插件目录名（模块加载了就不列，它自己的设置分类会出现在导航里）；text是弹窗里那行字。
local OPTIONAL_MODULES = {
    { addon = 'FoehnResonancePVE', text = L['副本模块-FoehnResonancePVE'] },
}
local OPTIONAL_MODULE_HEIGHT = 22
local OPTIONAL_MODULE_GAP = 10

-- 左分类、右单列滚动。只管渲染，不改options表。
-- prefix是这一组的路径（'col1.ui'）：NATIVE_FIRST里的项排最前，其余按order。
local function SortedArgs(group, prefix)
    local list = {}
    for key, option in pairs(group.args or {}) do
        list[#list + 1] = {
            key = key,
            option = option,
            order = type(option.order) == 'number' and option.order or 0,
            first = prefix and NATIVE_FIRST[prefix .. '.' .. key] and true or false,
        }
    end
    table.sort(list, function(a, b)
        if a.first ~= b.first then
            return a.first
        end
        if a.order == b.order then
            return a.key < b.key
        end
        return a.order < b.order
    end)
    return list
end

function SettingPanel:OptionNode(path)
    local node = self.options
    for i = 1, #path do
        node = node and node.args and node.args[path[i]]
    end
    return node
end

function SettingPanel:OptionGetter(path)
    local node, getter = self.options, self.options.get
    for i = 1, #path do
        node = node and node.args and node.args[path[i]]
        if not node then
            return nil
        end
        if node.get then
            getter = node.get
        end
    end
    return getter
end

function SettingPanel:OptionSetter(path)
    local node, setter = self.options, self.options.set
    for i = 1, #path do
        node = node and node.args and node.args[path[i]]
        if not node then
            return nil
        end
        if node.set then
            setter = node.set
        end
    end
    return setter
end

function SettingPanel:OptionMember(path, member)
    local node, value = self.options, nil
    for i = 1, #path do
        node = node and node.args and node.args[path[i]]
        if not node then
            return nil
        end
        if node[member] ~= nil then
            value = node[member]
        end
    end
    return value
end

function SettingPanel:OptionValue(path)
    local getter = self:OptionGetter(path)
    return getter and getter(path)
end

function SettingPanel:OptionSet(path, value)
    local setter = self:OptionSetter(path)
    if setter then
        setter(path, value)
    end
end

function SettingPanel:OptionFlag(path, flag)
    local value = self:OptionMember(path, flag)
    if type(value) == 'function' then
        return value(path)
    end
    return value
end

function SettingPanel:OptionText(path, field)
    local node = self:OptionNode(path)
    local value = node and node[field]
    if type(value) == 'function' then
        value = value(path)
    end
    return value
end

-- 原生设置页的控件按“用途:选项路径”各建一份，以后每次重排只挪位置、刷新值，不再新建。
-- 框体建出来就销毁不了，每点一次勾选、每敲一个字都整页重建的话，控件和命名滑条只增不减。
-- 一个选项在任何一个视图（某个分类、搜索结果）里最多出现一次，所以每条路径一份就够。
function SettingPanel:NativeWidget(key, create)
    local widget = self.nativeWidgets[key]
    if not widget then
        widget = create()
        self.nativeWidgets[key] = widget
        -- 开着其他字体时建出来先换上：开关句子、下拉标签的宽度是摆的时候按字量的，量完再换就对不上。
        if widget.GetChildren then
            UI:ApplyFont(widget)
        end
    end
    local shown = self.nativeShown
    shown[#shown + 1] = widget
    widget:ClearAllPoints()
    widget:Show()
    return widget
end

-- 按键行在等按键的话停下来，把键盘、滚轮还给游戏。切分类、进出搜索、重排、关设置页都走这里；没在等就什么都不做，重复调没事。
function SettingPanel:StopNativeKeyCapture()
    for _, widget in pairs(self.nativeWidgets) do
        if widget.waiting and widget.StopCapture then
            widget.StopCapture()
            widget.ShowCurrent()
        end
    end
end

-- 滑条下、开关句子里的输入框还有焦点的话收掉（收焦点=确认，按框里的字提交一次）。切分类、进出搜索、重排、关设置页都走这里。
-- 点框外的监听正常在失焦时注销；这里再注销一次，万一哪条路失焦没走OnEditFocusLost，也不会挂在藏起来的框上。
function SettingPanel:StopNativeInput()
    for _, widget in pairs(self.nativeWidgets) do
        local input = widget.inputBox
        if input then
            if input:HasFocus() then
                input:ClearFocus()
            end
            input:UnregisterEvent('GLOBAL_MOUSE_DOWN')
        end
    end
end

-- 重排开头：上一次摆出来的都藏掉，置灰过的字退回建出来时的颜色。
function SettingPanel:BeginNativeLayout()
    self:StopNativeKeyCapture()
    self:StopNativeInput()
    local shown = self.nativeShown
    for i = #shown, 1, -1 do
        shown[i]:Hide()
        shown[i] = nil
    end
    self.nativeLastToggle = nil
    local colors = self.nativeLabelColor
    for key, row in pairs(self.nativeRowByPath) do
        local color = colors[row.label]
        row.label:SetTextColor(color[1], color[2], color[3])
        self.nativeRowByPath[key] = nil
    end
    self.nativeContent:SetWidth(math.max(1, self.nativeScroll:GetWidth() - 24))
end

-- 重排收尾：offset是要保持的滚动位置（重排后内容变短就夹到底）。
function SettingPanel:EndNativeLayout(y, offset)
    local scroll = self.nativeScroll
    self.nativeContent:SetHeight(math.max(1, y))
    scroll:UpdateScrollChildRect()
    scroll:SetVerticalScroll(math.min(offset or 0, scroll:GetVerticalScrollRange() or 0))
    self:RefreshNativeKeyBar()
end

-- 取消搜索：清空搜索框（清空会走OnTextChanged→SearchNativeOptions，回到分类页）。
-- 点导航、关掉/切走设置页都算取消；框里本来就空的话什么都不用做。
function SettingPanel:CancelNativeSearch()
    local box = self.nativeSearchBox
    if not box then
        return
    end
    box:ClearFocus()
    if box:GetText() ~= '' then
        box:SetText('')
    elseif self.nativeSearching then
        -- 框里已经空了但还在搜索视图（不该出现，兜一下）：照清空的路子走一遍。
        self.nativeSearchText = ''
        self:SearchNativeOptions()
    end
end

-- 按当前视图重排、滚动位置不动：点了勾选以后别的项的disabled/hidden可能跟着变，得重排，但不能跳回顶上，
-- 也不能从搜索结果跳回分类。
function SettingPanel:RefreshNative()
    if self.nativeSearching then
        self:RenderNativeSearchResults(true)
    else
        self:RenderNativeCategory(self.nativeCategory, true)
    end
end

function SettingPanel:AddNativeSection(key, name, y)
    local content = self.nativeContent
    local header = self:NativeWidget('section:' .. key, function()
        return content:CreateFontString(nil, 'ARTWORK', 'GameFontNormalLarge')
    end)
    header:SetPoint('TOPLEFT', 0, -y)
    header:SetText(name)
    y = y + 26

    local line = self:NativeWidget('line:' .. key, function()
        local texture = content:CreateTexture(nil, 'ARTWORK')
        texture:SetColorTexture(1, 1, 1, 0.08)
        texture:SetHeight(1)
        return texture
    end)
    line:SetPoint('TOPLEFT', 0, -y)
    line:SetPoint('RIGHT', content, 'RIGHT', 0, 0)
    return y + 10
end

-- 选项说明改成鼠标提示：页面上不再画那一行灰字，停在控件上才显示；说明文本仍然进搜索索引。
-- 用HookScript挂在控件原有脚本后面，不替换：SetScript会连别处HookScript挂上的一起清掉（行内数字框的整句高亮就是挂上去的）。
local function NativeTipEnter(widget)
    if widget.nativeTip then
        GameTooltip:SetOwner(widget, 'ANCHOR_CURSOR')
        GameTooltip:SetText(widget.nativeTip, 1, 1, 1, 1, true)
        GameTooltip:Show()
    end
end

local function NativeTipLeave(widget)
    if GameTooltip:GetOwner() == widget then
        GameTooltip:Hide()
    end
end

function SettingPanel:AttachNativeTooltip(widget, desc)
    if not widget then
        return
    end
    -- 每次重排都按这一次的说明改写：说明变空了就别再显示上一次的。
    widget.nativeTip = desc ~= '' and desc or nil
    if not widget.nativeTip or widget.nativeTipHooked then
        return
    end
    widget.nativeTipHooked = true
    -- 置灰的按钮默认收不到鼠标事件，加了这句悬停才出提示（只有按钮有这个方法）。
    if widget.SetMotionScriptsWhileDisabled then
        widget:SetMotionScriptsWhileDisabled(true)
    end
    widget:HookScript('OnEnter', NativeTipEnter)
    widget:HookScript('OnLeave', NativeTipLeave)
    widget:HookScript('OnHide', NativeTipLeave)
end

-- 开关句子中间的数字框（开关选项带number = { min, max, get, set }）：“☐ name [框] suffix”。
-- 只收min到max之间的整数；空的、字母、小数、越界一律不存，框里退回当前存的值。
-- 框在字后面、不在勾选框的点击区里，点框不会勾/取消开关。
local INLINE_INPUT_WIDTH = 40
local INLINE_INPUT_HEIGHT = 20
local INLINE_GAP = 6
-- 输入框模板左边有一截边框画在框外面，往右多让5。
local INLINE_INPUT_LEFT = 5
-- 勾选框20宽、字离框2：句子从这里开始。
local CHECK_TEXT_LEFT = 22
local TOGGLE_LINE_HEIGHT = 24
local DISABLED_GREY = 0.5

local function ParseNumberInput(text, low, high)
    local digits = tostring(text or ''):match('^%s*(%d+)%s*$')
    local value = digits and tonumber(digits)
    if not value or value < low or value > high then
        return nil
    end
    return value
end

-- 数字输入框：回车、Esc、Tab、点别处、切分类/搜索/关页，失焦都算确认，在OnEditFocusLost里统一提交。
local function BindCommitOnBlur(panel, input, commit)
    input:SetScript('OnEnterPressed', input.ClearFocus)
    input:SetScript('OnEscapePressed', input.ClearFocus)
    input:SetScript('OnTabPressed', input.ClearFocus)
    input:SetScript('OnEditFocusGained', function()
        -- 按键框还在等按键的话先停：键盘已经归输入框了，按钮别再显示“按任意键”。
        panel:StopNativeKeyCapture()
        input:HighlightText()
        -- 点别处：客户端不一定会收走输入框焦点，自己听全局按下鼠标，按在框外就当确认。
        input:RegisterEvent('GLOBAL_MOUSE_DOWN')
    end)
    input:SetScript('OnEditFocusLost', function()
        input:UnregisterEvent('GLOBAL_MOUSE_DOWN')
        input:HighlightText(0, 0)
        commit()
    end)
    input:SetScript('OnEvent', function()
        if input:HasFocus() and not input:IsMouseOver() then
            input:ClearFocus()
        end
    end)
end

-- 行内数字框的整句开关：前半句由勾选框自己换字体，后半句和数字框悬停时这里补上，整句一起亮/灭。
local function SetInlineHover(box, on)
    if box.nativeDisabled then
        return
    end
    local font = on and (box:GetHighlightFontObject() or box:GetNormalFontObject()) or box:GetNormalFontObject()
    box.Text:SetFontObject(font)
    if box.suffix then
        box.suffix:SetFontObject(font)
    end
end

function SettingPanel:CreateInlineNumber(box, number)
    local input = CreateFrame('EditBox', nil, box, 'InputBoxTemplate')
    input:SetSize(INLINE_INPUT_WIDTH, INLINE_INPUT_HEIGHT)
    input:SetPoint('LEFT', box.Text, 'RIGHT', INLINE_GAP + INLINE_INPUT_LEFT, 0)
    input:SetFrameLevel(box:GetFrameLevel() + 2)
    input:SetAutoFocus(false)
    input:SetJustifyH('CENTER')
    input:SetNumeric(true)
    input:SetMaxLetters(#tostring(number.max))

    local function Commit()
        local value = ParseNumberInput(input:GetText(), number.min, number.max)
        if value and value ~= number.get() then
            number.set(value)
        end
        input:SetText(tostring(number.get() or ''))
    end
    BindCommitOnBlur(self, input, Commit)
    box.inputBox = input
    box.suffix = box:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
    box.suffix:SetJustifyH('LEFT')
    -- 后半句不是控件，悬停不到；盖一个只收鼠标移动、不收点击的透明框，整句一起亮，tooltip也走这一块。
    local suffixHover = CreateFrame('Frame', nil, box)
    suffixHover:SetAllPoints(box.suffix)
    suffixHover:SetMouseClickEnabled(false)
    suffixHover:SetMouseMotionEnabled(true)
    suffixHover:SetScript('OnEnter', function()
        SetInlineHover(box, true)
    end)
    suffixHover:SetScript('OnLeave', function()
        SetInlineHover(box, false)
    end)
    box.suffixHover = suffixHover
    box:HookScript('OnEnter', function()
        SetInlineHover(box, true)
    end)
    box:HookScript('OnLeave', function()
        SetInlineHover(box, false)
    end)
    input:HookScript('OnEnter', function()
        SetInlineHover(box, true)
    end)
    input:HookScript('OnLeave', function()
        SetInlineHover(box, false)
    end)
end

-- 摆句子：框跟在前半句后面；后半句一行放不下就折到第二行（框还在第一行句子里）。返回这一行的高度。
function SettingPanel:LayoutInlineNumber(box, number, suffixText, checked, disabled)
    local text, input, suffix = box.Text, box.inputBox, box.suffix
    box.nativeDisabled = disabled and true or nil
    local prefixWidth = math.ceil(text:GetStringWidth()) + 1
    text:SetWidth(prefixWidth)
    -- 点击区只到前半句的字尾，框和后半句不算。
    box:SetHitRectInsets(0, -prefixWidth, 0, 0)

    suffix:SetText(suffixText or '')
    suffix:ClearAllPoints()
    local room = self.nativeContent:GetWidth() - CHECK_TEXT_LEFT
    local suffixWidth = math.ceil(suffix:GetStringWidth()) + 1
    local height = TOGGLE_LINE_HEIGHT
    if prefixWidth + INLINE_GAP + INLINE_INPUT_LEFT + INLINE_INPUT_WIDTH + INLINE_GAP + suffixWidth <= room then
        suffix:SetWidth(suffixWidth)
        suffix:SetPoint('LEFT', input, 'RIGHT', INLINE_GAP, 0)
    else
        suffix:SetWidth(math.max(40, room))
        suffix:SetPoint('TOPLEFT', box, 'BOTTOMLEFT', CHECK_TEXT_LEFT, -4)
        height = height + math.ceil(suffix:GetStringHeight()) + 4
    end

    if not input:HasFocus() then
        input:SetText(tostring(number.get() or ''))
    end
    local editable = checked and not disabled
    input:SetEnabled(editable)
    if editable then
        input:SetTextColor(1, 1, 1)
    else
        input:SetTextColor(DISABLED_GREY, DISABLED_GREY, DISABLED_GREY)
    end
    if disabled then
        suffix:SetTextColor(DISABLED_GREY, DISABLED_GREY, DISABLED_GREY)
    else
        -- 后半句跟前半句平时的字体对象一样，整句同色。取按钮的Normal那份，不取字串眼下的：
        -- 点开关时鼠标正停在上面，字串眼下是高亮那份，照抄了后半句会一直停在高亮色。
        local font = box:GetNormalFontObject()
        if font then
            suffix:SetFontObject(font)
        else
            suffix:SetTextColor(1, 1, 1)
        end
    end
    return height
end

function SettingPanel:AddNativeToggle(option, path, key, y)
    local content = self.nativeContent
    local name = self:OptionText(path, 'name') or path[#path]
    if type(name) == 'string' then
        name = name:gsub('[\r\n]+', ' ')
    end
    local desc = self:OptionText(path, 'desc')
    local disabled = self:OptionFlag(path, 'disabled')
    local number = option.number

    local box = self:NativeWidget('option:' .. key, function()
        local check = UI:GetClass('CheckBox'):New(content)
        check.Text:SetJustifyH('LEFT')
        check:SetScript('OnClick', function()
            self:OptionSet(path, check:GetChecked() and true or false)
            self:RefreshNative()
        end)
        if number then
            self:CreateInlineNumber(check, number)
        end
        return check
    end)
    box:SetPoint('TOPLEFT', 0, -y)
    box:SetText(name)
    local checked = self:OptionValue(path) and true or false
    -- 原色要在置灰之前记：第一次摆出来就是禁用的，后记会把灰当成原色，启用以后字还是灰的。
    self:RegisterNativeRow(key, box.Text, y)
    -- 先落勾选/禁用状态，后半句才能拿到跟前半句同一个字体对象。
    box:SetChecked(checked)
    box:SetEnabled(not disabled)
    -- 句子右边贴一个小按钮（option.button）；带输入框的开关行（number）不配它。
    local button, buttonWidth
    if option.button and not number then
        button = self:NativeWidget('option:' .. key .. '.button', function()
            local b = UI:CreatePressButton(content)
            b:SetHeight(20)
            b:SetText(option.button.text or '')
            b:SetScript('OnClick', option.button.func)
            return b
        end)
        buttonWidth = math.max(64, math.ceil(button:GetFontString():GetUnboundedStringWidth()) + 20)
        button:SetWidth(buttonWidth)
    end
    local height
    if number then
        height = self:LayoutInlineNumber(box, number, self:OptionText(path, 'suffix'), checked, disabled)
    else
        if button then
            -- 句子多宽就占多宽，按钮紧跟在后面；窗口窄到放不下时句子折行，按钮留在右边不出框。
            -- 量不折行的宽度：上一轮设过的宽度不能反过来卡住这一轮（换了更宽的字体也能撑开）。
            local room = content:GetWidth() - 30 - 8 - buttonWidth
            box.Text:SetWidth(math.max(40, math.min(room, math.ceil(box.Text:GetUnboundedStringWidth()) + 1)))
            button:SetPoint('LEFT', box.Text, 'RIGHT', 8, 0)
        else
            box.Text:SetWidth(math.max(40, content:GetWidth() - 30))
        end
        local labelHeight = box.Text.GetStringHeight and box.Text:GetStringHeight() or 14
        height = math.max(TOGGLE_LINE_HEIGHT, math.ceil(labelHeight) + 8)
    end
    if disabled then
        box.Text:SetTextColor(DISABLED_GREY, DISABLED_GREY, DISABLED_GREY)
    end
    -- 紧跟着的下拉框（select带inline）要挂在这一行右边，记下这一行；别的类型一摆出来就清掉（AddNativeOption）。
    self.nativeLastToggle = self.nativeLastToggle or {}
    local last = self.nativeLastToggle
    last.box, last.parent = box, table.concat(path, '.', 1, #path - 1)

    y = y + height
    self:AttachNativeTooltip(box, desc)
    if number then
        self:AttachNativeTooltip(box.inputBox, desc)
        self:AttachNativeTooltip(box.suffixHover, desc)
    end
    return y + 8
end

function SettingPanel:AddNativeExecute(option, path, key, y)
    local content = self.nativeContent
    local name = self:OptionText(path, 'name') or path[#path]
    local desc = self:OptionText(path, 'desc')
    local disabled = self:OptionFlag(path, 'disabled')

    local button = self:NativeWidget('option:' .. key, function()
        local b = CreateFrame('Button', nil, content, 'UIPanelButtonTemplate')
        b:SetHeight(22)
        b:SetScript('OnClick', function()
            local confirm = option.confirm
            if type(confirm) == 'function' then
                confirm = confirm()
            end
            if confirm then
                UI:CallMessageDialog(confirm, function(accepted)
                    if accepted then
                        option.func()
                    end
                end)
            else
                option.func()
            end
        end)
        return b
    end)
    button:SetPoint('TOPLEFT', 0, -y)
    button:SetText(name)
    button:SetWidth(math.max(160, math.ceil(button:GetFontString():GetStringWidth()) + 30))
    self:RegisterNativeRow(key, button:GetFontString(), y)
    button:SetEnabled(not disabled)

    y = y + 26
    self:AttachNativeTooltip(button, desc)
    return y + 8
end

-- 滑条模板（UISliderTemplateWithLabels）没写尺寸，只设宽不设高的话高度是0，轨道和滑块都看不见；高度照暴雪OptionsSliderTemplate给17。
-- 模板的标题挂在滑条上沿外面，0.5/2.0挂在下沿外面、左右各伸出去4：滑条往下让出标题那一行、左右各缩进4，行高把上下的字都算进去。
local SLIDER_HEIGHT = 17
local SLIDER_LABEL_SPACE = 18
-- 滑条下面：0.5/2.0贴两端，中间放一个小输入框；框顶离滑条底2、高20，下面再留2。
local SLIDER_INPUT_WIDTH = 60
local SLIDER_INPUT_HEIGHT = 20
local SLIDER_INPUT_GAP = 2
local SLIDER_BELOW_SPACE = SLIDER_INPUT_GAP + SLIDER_INPUT_HEIGHT + 2
local SLIDER_INSET = 4

-- 带boxed的滑条整行围一圈细线（BOX_LINE_SIZE），底下垫一层很淡的暗色，四周留BOX_PAD。
-- 框只是背景：不收鼠标、垫在滑条下面一层，拖滑条、点输入框、滚滚轮都不经过它。直角，不为圆角引九宫格贴图。
local BOX_PAD = 8
local BOX_LINE_SIZE = 2
local BOX_LINE_ALPHA = 0.15
local BOX_FILL_ALPHA = 0.2
local BOX_DISABLED_ALPHA = 0.5

local function BoxEdge(box, from, to, horizontal)
    local edge = box:CreateTexture(nil, 'BORDER')
    edge:SetColorTexture(1, 1, 1, BOX_LINE_ALPHA)
    edge:SetPoint(from)
    edge:SetPoint(to)
    if horizontal then
        edge:SetHeight(BOX_LINE_SIZE)
    else
        edge:SetWidth(BOX_LINE_SIZE)
    end
end

function SettingPanel:NativeBox(key)
    local content = self.nativeContent
    return self:NativeWidget('box:' .. key, function()
        local box = CreateFrame('Frame', nil, content)
        box:EnableMouse(false)
        box:SetFrameLevel(content:GetFrameLevel())
        local fill = box:CreateTexture(nil, 'BACKGROUND')
        fill:SetColorTexture(0, 0, 0, BOX_FILL_ALPHA)
        fill:SetAllPoints(box)
        BoxEdge(box, 'TOPLEFT', 'TOPRIGHT', true)
        BoxEdge(box, 'BOTTOMLEFT', 'BOTTOMRIGHT', true)
        BoxEdge(box, 'TOPLEFT', 'BOTTOMLEFT', false)
        BoxEdge(box, 'TOPRIGHT', 'BOTTOMRIGHT', false)
        return box
    end)
end

local function FormatRangeValue(value)
    return string.format('%.1f', value)
end

-- 按步长取整、夹到上下限（1.46→1.5，0.2→0.5，9→2.0）。滑条拖动是连续的，写设置、显示的数都先过这里。
local function SnapRangeValue(value, low, high, step)
    if step and step > 0 then
        value = low + math.floor((value - low) / step + 0.5) * step
        value = tonumber(string.format('%.4f', value))
    end
    return math.min(high, math.max(low, value))
end

-- 输入框里的字 -> 能设的值：解析不出来返回nil。
local function ParseRangeInput(text, low, high, step)
    local value = tonumber((tostring(text or ''):gsub('^%s+', ''):gsub('%s+$', '')))
    if not value or value ~= value then
        return nil
    end
    return SnapRangeValue(value, low, high, step)
end

function SettingPanel:AddNativeRange(option, path, key, y)
    local content = self.nativeContent
    local labelText = self:OptionText(path, 'name') or path[#path]
    local desc = self:OptionText(path, 'desc')
    local disabled = self:OptionFlag(path, 'disabled')

    local slider = self:NativeWidget('option:' .. key, function()
        -- 带标签的滑条模板按全局名找Text/Low/High，名字只在第一次建的时候取一个。
        self.nativeSliderIndex = (self.nativeSliderIndex or 0) + 1
        local sliderName = 'MeetingStoneSettingSlider' .. self.nativeSliderIndex
        local s = CreateFrame('Slider', sliderName, content, 'UISliderTemplateWithLabels')
        -- 拖动时滑块连续跟手；值按步长取整以后才写设置、显示，松手时滑块落到那一档上。
        s:SetObeyStepOnDrag(false)
        s.labelText = _G[sliderName .. 'Text']
        s.lowText = _G[sliderName .. 'Low']
        s.highText = _G[sliderName .. 'High']
        s.valueText = s:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
        -- 当前值跟标题同一行，靠右。
        s.valueText:SetPoint('BOTTOMRIGHT', s, 'TOPRIGHT', 0, 0)

        -- 滑条正下方居中的小输入框：手输数值。只在确认时写设置，打字过程中不写。
        -- 回车、Esc、Tab、点别处、切分类/搜索/关页，凡是失焦都算确认（OnEditFocusLost里统一提交）。
        local input = CreateFrame('EditBox', nil, s, 'InputBoxTemplate')
        input:SetSize(SLIDER_INPUT_WIDTH, SLIDER_INPUT_HEIGHT)
        input:SetPoint('TOP', s, 'BOTTOM', 0, -SLIDER_INPUT_GAP)
        input:SetAutoFocus(false)
        input:SetJustifyH('CENTER')
        input:SetMaxLetters(6)
        local function Commit()
            local low, high = s:GetMinMaxValues()
            local value = ParseRangeInput(input:GetText(), low, high, s.step)
            -- 跟拖滑条走同一条路：SetValue→OnValueChanged→写设置（缩放0.5秒后生效）。值没变就不写。
            if value and math.abs(value - s:GetValue()) > 1e-6 then
                s:SetValue(value)
            end
            -- 空的、乱填的都退回当前值。
            input:SetText(FormatRangeValue(s:GetValue()))
        end
        BindCommitOnBlur(self, input, Commit)
        s.inputBox = input
        s:SetScript('OnMouseUp', function()
            local value = s.snapped
            if value and math.abs(s:GetValue() - value) > 1e-6 then
                s:SetValue(value)
            end
        end)

        s:SetScript('OnValueChanged', function(_, raw)
            local low, high = s:GetMinMaxValues()
            local value = SnapRangeValue(raw, low, high, s.step)
            -- 同一档里拖来拖去不算变。
            if value == s.snapped then
                return
            end
            s.snapped = value
            -- 重排时程序设值也会进这里，那不是玩家拖的，不写设置。
            if not s.syncing then
                self:OptionSet(path, value)
            end
            s.valueText:SetText(FormatRangeValue(value))
            -- 玩家正在框里打字时不改框里的字。
            if not input:HasFocus() then
                input:SetText(FormatRangeValue(value))
            end
        end)
        return s
    end)
    local top = y
    local pad = option.boxed and BOX_PAD or 0
    y = y + pad
    slider:SetPoint('TOPLEFT', pad + SLIDER_INSET, -(y + SLIDER_LABEL_SPACE))
    slider:SetSize(content:GetWidth() - (pad + SLIDER_INSET) * 2, SLIDER_HEIGHT)
    slider.syncing = true
    slider.step = option.step
    slider:SetMinMaxValues(option.min or 0, option.max or 1)
    slider:SetValueStep(option.step or 1)
    slider:SetValue(self:OptionValue(path) or option.min or 0)
    slider.syncing = nil
    slider.snapped = SnapRangeValue(slider:GetValue(), option.min or 0, option.max or 1, option.step)
    slider.valueText:SetText(FormatRangeValue(slider:GetValue()))
    if not slider.inputBox:HasFocus() then
        slider.inputBox:SetText(FormatRangeValue(slider:GetValue()))
    end
    if disabled then
        slider:Disable()
    else
        slider:Enable()
    end
    slider.inputBox:SetEnabled(not disabled)

    if slider.labelText then
        slider.labelText:SetText(labelText)
        self:RegisterNativeRow(key, slider.labelText, top)
    end
    if slider.lowText then
        slider.lowText:SetText(tostring(option.min or 0))
    end
    if slider.highText then
        slider.highText:SetText(tostring(option.max or 1))
    end

    y = y + SLIDER_LABEL_SPACE + SLIDER_HEIGHT + SLIDER_BELOW_SPACE + pad
    -- 框只包滑条这一行。
    if option.boxed then
        local box = self:NativeBox(key)
        box:SetPoint('TOPLEFT', 0, -top)
        box:SetPoint('RIGHT', content, 'RIGHT', 0, 0)
        box:SetHeight(y - top)
        box:SetAlpha(disabled and BOX_DISABLED_ALPHA or 1)
    end
    self:AttachNativeTooltip(slider, desc)
    return y + 8
end

local BINDING_IGNORE = {
    BUTTON1 = true, BUTTON2 = true, UNKNOWN = true,
    LSHIFT = true, LCTRL = true, LALT = true,
    RSHIFT = true, RCTRL = true, RALT = true,
}

-- OnMouseDown给的鼠标键名 -> 按键名：中键BUTTON3，侧键Button4/5…→BUTTON4/5…（跟Ace的按键控件一样）。左右键是BUTTON1/2，被上面忽略。
local function MouseButtonKey(button)
    if button == 'LeftButton' then
        return 'BUTTON1'
    elseif button == 'RightButton' then
        return 'BUTTON2'
    elseif button == 'MiddleButton' then
        return 'BUTTON3'
    end
    local n = type(button) == 'string' and button:match('^Button(%d+)$')
    return n and ('BUTTON' .. n) or nil
end

-- 按键按钮（底栏用）。按键项只有一个、固定在底栏（NATIVE_PINNED），列表里不画按键行；以后真要在列表里加按键行，用这个建法、parent传内容框。
function SettingPanel:CreateNativeKeyButton(option, path, parent)
    local b = CreateFrame('Button', nil, parent, 'UIPanelButtonTemplate')
    b:SetSize(180, 22)

    local function ShowCurrent()
        local current = self:OptionValue(path)
        b:SetText((current and current ~= '') and current or L['未绑定'])
    end
    b.ShowCurrent = ShowCurrent

    local function StopCapture()
        b.waiting = false
        b:EnableKeyboard(false)
        b:EnableMouseWheel(false)
        if b.EnableGamePadButton then
            b:EnableGamePadButton(false)
        end
        b:UnlockHighlight()
    end
    b.StopCapture = StopCapture

    local function Capture(k)
        if k == 'ESCAPE' then
            k = ''
        else
            if BINDING_IGNORE[k] then
                return
            end
            if IsShiftKeyDown() then
                k = 'SHIFT-' .. k
            end
            if IsControlKeyDown() then
                k = 'CTRL-' .. k
            end
            if IsAltKeyDown() then
                k = 'ALT-' .. k
            end
        end
        StopCapture()
        -- 新键已经绑在别的功能上，先问要不要覆盖（选项表里的confirm），点确定才改。
        local confirm = option.confirm
        if type(confirm) == 'function' then
            confirm = confirm(path, k)
        end
        if confirm then
            ShowCurrent()
            UI:CallMessageDialog(confirm, function(accepted)
                if accepted then
                    self:OptionSet(path, k)
                end
                ShowCurrent()
            end)
            return
        end
        self:OptionSet(path, k)
        ShowCurrent()
    end

    -- 左/右键只管开始、取消等按键；中键、侧键在等按键时由OnMouseDown当成要绑的键。
    -- 按下就触发（跟Ace的按键控件一样）；中键/侧键这一下也会进OnClick，按键名不是左右键直接不理，所以不会同时开/关捕获。
    b:RegisterForClicks('AnyDown')
    b:SetScript('OnClick', function(_, button)
        if button and button ~= 'LeftButton' and button ~= 'RightButton' then
            return
        end
        if b.waiting then
            StopCapture()
            ShowCurrent()
        else
            -- 搜索框有焦点时键盘还在它那儿：开始等待前收掉，否则F9之类的键按键框收不到。
            if self.nativeSearchBox then
                self.nativeSearchBox:ClearFocus()
            end
            b.waiting = true
            b:EnableKeyboard(true)
            b:EnableMouseWheel(true)
            if b.EnableGamePadButton then
                b:EnableGamePadButton(true)
            end
            b:LockHighlight()
            b:SetText(L['按任意键设置按键'])
        end
    end)
    b:SetScript('OnKeyDown', function(_, k)
        if b.waiting then
            Capture(k)
        end
    end)
    b:SetScript('OnMouseWheel', function(_, delta)
        if b.waiting then
            Capture(delta >= 0 and 'MOUSEWHEELUP' or 'MOUSEWHEELDOWN')
        end
    end)
    b:SetScript('OnMouseDown', function(_, button)
        if b.waiting then
            local k = MouseButtonKey(button)
            if k and not BINDING_IGNORE[k] then
                Capture(k)
            end
        end
    end)
    -- 设了OnKeyDown、OnMouseWheel脚本，客户端会顺手把键盘、滚轮打开（Ace的按键控件也是设完脚本马上关）。
    -- 不关的话这个按钮一显示就吞掉所有按键，“界面”这一页开着游戏快捷键全失灵。只在点了按钮、等按键的时候开。
    StopCapture()
    return b
end

-- 下拉框（select）：values是{值=显示的字}（或返回它的函数），sorting是值的顺序（或返回它的函数，不给就按显示的字排）。
-- onMenuOpening：点开菜单前调，返回true表示选项变了，先重排一次再开（菜单项要现扫的用）。
-- 带inline=true、前一项是同一组里的开关时，挂在那个开关那一行的右边（名字在前、框在后），不另占一行；
-- 搜索结果里前一项不是它的开关时，自己占一行。dropdownWidth是框宽，不给按100。
local SELECT_GAP = 16
local SELECT_LABEL_GAP = 6
local SELECT_DEFAULT_WIDTH = 100

local function SelectChoiceChecked(item, owner)
    return owner:GetValue() == item.value
end

function SettingPanel:AddNativeSelect(option, path, key, y)
    local content = self.nativeContent
    local name = self:OptionText(path, 'name') or path[#path]
    local desc = self:OptionText(path, 'desc')
    local disabled = self:OptionFlag(path, 'disabled')

    local row = self:NativeWidget('option:' .. key, function()
        local f = CreateFrame('Frame', nil, content)
        f:SetSize(1, 24)
        f.Label = f:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight')
        f.Label:SetPoint('LEFT', 0, 0)
        local drop = UI:GetClass('Dropdown'):New(f)
        drop:SetHeight(24)
        drop:SetPoint('LEFT', f.Label, 'RIGHT', SELECT_LABEL_GAP, 0)
        drop:SetCallback('OnSelectChanged', function(_, item)
            if not f.filling and item then
                self:OptionSet(path, item.value)
                self:RefreshNative()
            end
        end)
        drop:SetCallback('OnMenuOpening', function()
            local node = self:OptionNode(path)
            if node and type(node.onMenuOpening) == 'function' and node.onMenuOpening(path) then
                self:RefreshNative()
            end
        end)
        f.Drop = drop
        return f
    end)

    local values = option.values
    if type(values) == 'function' then
        values = values(path)
    end
    local order = option.sorting
    if type(order) == 'function' then
        order = order(path)
    end
    if type(order) ~= 'table' then
        order = {}
        for value in pairs(values or {}) do
            order[#order + 1] = value
        end
        table.sort(order, function(a, b)
            return tostring(values[a]) < tostring(values[b])
        end)
    end
    local items = {}
    for _, value in ipairs(order) do
        if values and values[value] ~= nil then
            items[#items + 1] = { text = tostring(values[value]), value = value, checkable = true, checked = SelectChoiceChecked }
        end
    end
    local drop = row.Drop
    -- maxItems：超过这么多行就出滚动条（菜单那边按行滚）；字体列表30行，加上自定义刚好不出空滚动条。
    if type(option.maxItems) == 'number' then
        drop:SetMaxItem(option.maxItems)
    end
    drop:SetWidth(type(option.dropdownWidth) == 'number' and option.dropdownWidth or SELECT_DEFAULT_WIDTH)
    drop:SetMenuTable(items)
    row.filling = true
    drop:SetValue(self:OptionValue(path))
    row.filling = false
    drop:SetEnabled(not disabled)
    row.Label:SetText(name)
    row:SetWidth(math.ceil(row.Label:GetStringWidth()) + SELECT_LABEL_GAP + drop:GetWidth())
    self:RegisterNativeRow(key, row.Label, y)
    if disabled then
        row.Label:SetTextColor(DISABLED_GREY, DISABLED_GREY, DISABLED_GREY)
    end

    local last = self.nativeLastToggle
    if option.inline and last and last.box and last.parent == table.concat(path, '.', 1, #path - 1) then
        -- 跟开关同一行：挂在开关字的右边，跟它竖直居中；行高、说明都算在开关那一行里，这里不往下推。
        local label = last.box.Text
        row:SetPoint('LEFT', label, 'LEFT', math.ceil(label:GetStringWidth()) + SELECT_GAP, 0)
        row:SetFrameLevel(last.box:GetFrameLevel() + 2)
        return y
    end
    row:SetPoint('TOPLEFT', 0, -y)
    y = y + 28
    self:AttachNativeTooltip(drop, desc)
    return y + 8
end

function SettingPanel:AddNativeOption(option, path, y)
    local key = table.concat(path, '.')
    -- 固定在底栏的项不进列表（底栏自己摆，见BuildNativeKeyBar）。
    if NATIVE_PINNED[key] or self:OptionFlag(path, 'hidden') then
        return y
    end

    local bottom = y
    if option.type == 'toggle' then
        bottom = self:AddNativeToggle(option, path, key, y)
    elseif option.type == 'execute' then
        bottom = self:AddNativeExecute(option, path, key, y)
    elseif option.type == 'range' then
        bottom = self:AddNativeRange(option, path, key, y)
    elseif option.type == 'select' then
        bottom = self:AddNativeSelect(option, path, key, y)
    end
    if option.type ~= 'toggle' and self.nativeLastToggle then
        self.nativeLastToggle.box = nil
    end
    return bottom
end

function SettingPanel:AddNativeGroup(path, y)
    local group = self:OptionNode(path)
    if not group then
        return y
    end
    for _, entry in ipairs(SortedArgs(group, table.concat(path, '.'))) do
        local childPath = {}
        for i = 1, #path do
            childPath[i] = path[i]
        end
        childPath[#childPath + 1] = entry.key

        if entry.option.type == 'group' then
            if not self:OptionFlag(childPath, 'hidden') then
                local name = self:OptionText(childPath, 'name')
                if name and name ~= '' then
                    y = self:AddNativeSection(table.concat(childPath, '.'), name, y)
                end
                y = self:AddNativeGroup(childPath, y)
            end
        else
            y = self:AddNativeOption(entry.option, childPath, y)
        end
    end
    return y
end

-- keepScroll：按原位置重排（点勾选、改尺寸）；否则回到顶上，搜索结果第一行就是第一条命中，不再往下滚。
function SettingPanel:RenderNativeCategory(index, keepScroll)
    local category = self.nativeCategories and self.nativeCategories[index]
    if not category or not self.nativeContent then
        return
    end

    local offset = keepScroll and self.nativeScroll:GetVerticalScroll() or 0
    self:BeginNativeLayout()
    local y = self:AddNativeGroup(category.path, 0)
    self:EndNativeLayout(y, offset)

    for i, item in ipairs(self.nativeNav) do
        local selected = i == index
        if item.active then
            -- 系统设置那样：选中整行金色底、白字，选中的这行不再叠悬停
            item.active:SetShown(selected)
            item.hover:SetAlpha(selected and 0 or 1)
        else
            -- 图缺了退回老样子：金字加左边细条
            if selected then
                item.text:SetTextColor(1, 0.82, 0)
            else
                item.text:SetTextColor(1, 1, 1)
            end
            item.bar:SetShown(selected)
        end
    end
end

-- 记下这次摆出来的行：重排开头（BeginNativeLayout）按它把置灰的字退回原色；y是这一行在内容里的纵坐标。
function SettingPanel:RegisterNativeRow(key, label, y)
    if not label then
        return
    end
    if not self.nativeLabelColor[label] then
        local r, g, b = label:GetTextColor()
        self.nativeLabelColor[label] = { r or 1, g or 1, b or 1 }
    end
    self.nativeRowByPath[key] = { label = label, y = y }
end

-- 颜色码、贴图码不进索引：项名后面挂的重载星号是|cffff8000*|r，不剥的话搜“ff”“c”之类会命中所有要重载的项。
local function PlainText(text)
    return (tostring(text):gsub('|c%x%x%x%x%x%x%x%x', ''):gsub('|r', ''):gsub('|T.-|t', ''))
end

function SettingPanel:BuildNativeSearchIndex()
    local entries = {}
    local function walk(path, node, category)
        if not node or not node.args then
            return
        end
        for _, item in ipairs(SortedArgs(node, table.concat(path, '.'))) do
            local key, child = item.key, item.option
            local childPath = {}
            for i = 1, #path do
                childPath[i] = path[i]
            end
            childPath[#childPath + 1] = key
            if child.type == 'group' then
                walk(childPath, child, category)
            elseif NATIVE_PINNED[table.concat(childPath, '.')] then
                -- 固定在底栏、所有分类和搜索时都看得见，不进搜索：搜“按键”不出命中，也不会出两份控件。
            elseif child.type == 'toggle' or child.type == 'execute' or child.type == 'range' or child.type == 'select' then
                local name = self:OptionText(childPath, 'name') or key
                local desc = self:OptionText(childPath, 'desc') or ''
                -- 句子中间嵌了数字框的开关：后半句也进索引，搜“秒”“邀请”也找得到。
                local suffix = self:OptionText(childPath, 'suffix')
                if suffix and suffix ~= '' then
                    name = tostring(name) .. '\n' .. tostring(suffix)
                end
                entries[#entries + 1] = {
                    path = childPath,
                    key = table.concat(childPath, '.'),
                    category = category,
                    -- 名字和说明用换行隔开：用空格的话，搜一个空格会命中全部，搜“名字结尾+说明开头”也会跨着命中。
                    text = PlainText(tostring(name) .. '\n' .. tostring(desc)):lower(),
                }
            end
        end
    end
    for i, category in ipairs(self.nativeCategories or {}) do
        walk(category.path, self:OptionNode(category.path), i)
    end
    self.nativeSearchEntries = entries
end

function SettingPanel:SearchNativeOptions()
    local query = self.nativeSearchText
    if not query or query == '' then
        self.nativeSearchMatches = nil
        self.nativeSearching = false
        self:RenderNativeCategory(self.nativeCategory)
        return
    end

    local matches = {}
    for _, entry in ipairs(self.nativeSearchEntries or {}) do
        if entry.text:find(query, 1, true) then
            matches[entry.key] = true
        end
    end
    self.nativeSearchMatches = matches
    self.nativeSearching = true
    self:RenderNativeSearchResults()
end

-- 搜索结果：按分类平铺全部命中。分类标题只在这个分类里真有一行摆出来时才出（命中的项被hidden藏着就不算）。
function SettingPanel:RenderNativeSearchResults(keepScroll)
    if not self.nativeContent then
        return
    end
    local offset = keepScroll and self.nativeScroll:GetVerticalScroll() or 0
    self:BeginNativeLayout()

    local content = self.nativeContent
    local matches = self.nativeSearchMatches or {}
    local y = 0
    for i, category in ipairs(self.nativeCategories or {}) do
        local header
        for _, entry in ipairs(self.nativeSearchEntries or {}) do
            if entry.category == i and matches[entry.key] and not self:OptionFlag(entry.path, 'hidden') then
                local option = self:OptionNode(entry.path)
                if option then
                    if not header then
                        header = self:NativeWidget('category:' .. i, function()
                            return content:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
                        end)
                        header:SetPoint('TOPLEFT', 0, -y)
                        header:SetText(category.name)
                        y = y + 24
                    end
                    y = self:AddNativeOption(option, entry.path, y)
                end
            end
        end
        if header then
            y = y + 8
        end
    end
    if y == 0 then
        local empty = self:NativeWidget('empty', function()
            return content:CreateFontString(nil, 'ARTWORK', 'GameFontDisable')
        end)
        empty:SetPoint('TOPLEFT', 0, 0)
        empty:SetText(L['没有匹配项'])
        y = 20
    end
    -- 新搜索从顶上开始：搜索结果里第一行就是第一条命中，再往下滚会把第一个分类标题滚出去。
    self:EndNativeLayout(y, offset)
end

-- 底栏：按键设置固定在设置页底部的边框带里，所有分类、搜索时都在，不跟列表滚。
-- 底栏是个普通框，不设OnKeyDown/OnMouseWheel、不开键盘；按钮建好即StopCapture（CreateNativeKeyButton），
-- 重排开头和设置页OnHide照样经StopNativeKeyCapture释放（缓存键仍是option:col1.ui.key）。
function SettingPanel:BuildNativeKeyBar()
    local path = KEY_BAR_PATH
    local option = self:OptionNode(path)
    if not option then
        return
    end
    local key = table.concat(path, '.')
    local bar = CreateFrame('Frame', nil, self)
    bar:SetSize(1, 22)
    bar:SetPoint('BOTTOMLEFT', MainPanel, 'BOTTOMLEFT', KEY_BAR_LEFT, KEY_BAR_BOTTOM)

    local label = bar:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight')
    label:SetPoint('LEFT', bar, 'LEFT', 0, 0)
    label:SetText(self:OptionText(path, 'name') or path[#path])

    local button = self:CreateNativeKeyButton(option, path, bar)
    button:SetPoint('LEFT', label, 'RIGHT', KEY_BAR_GAP, 0)

    self.nativeWidgets['label:' .. key] = label
    self.nativeWidgets['option:' .. key] = button
    self.nativeKeyBar = { frame = bar, label = label, button = button, path = path }
end

-- 每次重排收尾按存档刷一遍底栏按钮（显示当前键、可不可用）；还在等按键的已经在重排开头放掉了。
function SettingPanel:RefreshNativeKeyBar()
    local bar = self.nativeKeyBar
    if not bar then
        return
    end
    if bar.button.waiting then
        bar.button.StopCapture()
    end
    bar.button.ShowCurrent()
    bar.button:SetEnabled(not self:OptionFlag(bar.path, 'disabled'))
end

-- 设置页滚轮：一格24像素，跟列表一样平滑滑过去（UI:Glide）；点箭头也滑，一下挪多少跟模板原来一样。拖滚动条当场跟手；
-- 滑的途中滑块被别人动过（玩家拖、重排设值），没滑完的那段就不要了。
local SETTING_WHEEL_STEP = 24

-- glideAt是滑到的位置（带小数），滑块上只放取整后的像素（glideSet），比对它判断滑块有没有被别人动过。
local function GlideSettingScroll(scroll, elapsed)
    local bar = scroll.ScrollBar
    if math.abs(bar:GetValue() - scroll.glideSet) > 0.5 then
        scroll.glideTarget = nil
        scroll:SetScript('OnUpdate', nil)
        return
    end
    local at, done = UI:Glide(scroll.glideAt, scroll.glideTarget, elapsed)
    scroll.glideAt = at
    scroll.glideSet = math.floor(at + 0.5)
    bar:SetValue(scroll.glideSet)
    if done then
        scroll.glideTarget = nil
        scroll:SetScript('OnUpdate', nil)
    end
end

-- 往下挪by个像素（负数往上），从没滑到的目标接着算。
local function GlideSettingBy(scroll, by)
    local bar = scroll.ScrollBar
    if not bar then
        return
    end
    local low, high = bar:GetMinMaxValues()
    local target = (scroll.glideTarget or bar:GetValue()) + by
    target = math.min(high, math.max(low, target))
    if not scroll.glideTarget then
        scroll.glideAt = bar:GetValue()
        scroll.glideSet = scroll.glideAt
    end
    scroll.glideTarget = target
    scroll:SetScript('OnUpdate', GlideSettingScroll)
end

local function OnSettingWheel(scroll, delta)
    GlideSettingBy(scroll, -delta * SETTING_WHEEL_STEP)
end

local function OnSettingArrow(button)
    local bar = button:GetParent()
    local step = bar.scrollStep or bar:GetHeight() / 2
    GlideSettingBy(bar:GetParent(), button == bar.ScrollUpButton and -step or step)
    PlaySound(SOUNDKIT.U_CHAT_SCROLL_BUTTON)
end

-- 搜索时点导航（包括当前这一个）= 取消搜索、进这个分类。
function SettingPanel:SelectNativeCategory(index)
    if self.nativeSearching then
        self.nativeCategory = index
        self:CancelNativeSearch()
        return
    end
    if self.nativeCategory == index then
        return
    end
    self.nativeCategory = index
    self:RenderNativeCategory(index)
end

-- 本插件那组的小标题在最上面；扩展插件那组的小标题紧跟本插件最后一颗按钮，再空NAV_EXTERNAL_GAP。
local function ExternalHeaderTop(nativeCount)
    return NAV_HEADER_HEIGHT + nativeCount * NAV_ITEM_HEIGHT + NAV_EXTERNAL_GAP
end

local function CreateNavHeader(nav, text)
    local header = nav:CreateFontString(nil, 'ARTWORK', 'GameFontNormalSmall')
    header:SetJustifyH('LEFT')
    header:SetText(text)
    return header
end

-- 两个分组小标题：本体的一直在；副本模块的只在有扩展分类时出来，每次按现有分类重数一遍再摆。
function SettingPanel:RefreshNavHeaders()
    local nav = self.nativeNavFrame
    if not nav then
        return
    end
    local headers = self.nativeNavHeaders
    if not headers then
        headers = { host = CreateNavHeader(nav, L['集合石本体']), module = CreateNavHeader(nav, L['副本模块']) }
        self.nativeNavHeaders = headers
        headers.host:SetPoint('TOPLEFT', nav, 'TOPLEFT', 8, -4)
    end
    local nativeCount, externalCount = 0, 0
    for _, category in ipairs(self.nativeCategories or {}) do
        if category.external then
            externalCount = externalCount + 1
        else
            nativeCount = nativeCount + 1
        end
    end
    headers.module:ClearAllPoints()
    headers.module:SetPoint('TOPLEFT', nav, 'TOPLEFT', 8, -(ExternalHeaderTop(nativeCount) + 4))
    headers.module:SetShown(externalCount > 0)
end

-- 左边导航的第index颗按钮。扩展插件的分类（category.external）排在它自己的小标题下面。
function SettingPanel:AddNativeNavButton(index, category)
    local nav = self.nativeNavFrame
    local button = CreateFrame('Button', nil, nav)
    button:SetSize(NAV_WIDTH, 28)
    local top = NAV_HEADER_HEIGHT + (index - 1) * NAV_ITEM_HEIGHT
    if category.external then
        top = top + NAV_EXTERNAL_GAP + NAV_HEADER_HEIGHT
    end
    button:SetPoint('TOPLEFT', 0, -top)

    local text = button:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
    text:SetPoint('LEFT', 14, 0)
    text:SetText(category.name)
    text:SetTextColor(1, 1, 1)

    local active, hover = UI:NewRowArt(button)
    local bar
    if not active then
        button:SetHighlightTexture([[Interface\QuestFrame\UI-QuestTitleHighlight]], 'ADD')
        bar = button:CreateTexture(nil, 'ARTWORK')
        bar:SetColorTexture(0.85, 0.7, 0.25, 1)
        bar:SetSize(3, 18)
        bar:SetPoint('LEFT', 0, 0)
        bar:Hide()
    end

    local divider = nav:CreateTexture(nil, 'ARTWORK')
    divider:SetColorTexture(0.65, 0.65, 0.65, 0.28)
    divider:SetHeight(1)
    divider:SetPoint('BOTTOMLEFT', button, 'BOTTOMLEFT', 14, 0)
    divider:SetPoint('BOTTOMRIGHT', button, 'BOTTOMRIGHT', -8, 0)

    button:SetScript('OnClick', function()
        self:SelectNativeCategory(index)
    end)

    self.nativeNav[index] = { button = button, text = text, bar = bar, active = active, hover = hover }
end

-- 模块生效（加载）了才不显示：光有目录不算，角色把它禁用了就没有模块设置，这时按钮要出来。
local function IsOptionalModuleActive(addon)
    return C_AddOns.IsAddOnLoaded(addon)
end

-- 没生效的模块按钮挂在最后一个分类按钮下面；几个没生效的依次往下排。扩展分类后加时也要重排。
function SettingPanel:RefreshOptionalModules()
    local entries = self.nativeOptionalModules
    if not entries then
        return
    end
    local last = self.nativeNav[#self.nativeCategories]
    local anchor = last and last.button
    local previous
    for i = 1, #entries do
        local entry = entries[i]
        local shown = not IsOptionalModuleActive(entry.addon)
        entry.button:SetShown(shown)
        if shown and anchor then
            entry.button:ClearAllPoints()
            if previous then
                entry.button:SetPoint('TOP', previous, 'BOTTOM', 0, -OPTIONAL_MODULE_GAP)
            else
                entry.button:SetPoint('TOP', anchor, 'BOTTOM', 0, -OPTIONAL_MODULE_GAP)
            end
            previous = entry.button
        end
    end
end

function SettingPanel:BuildOptionalModules()
    local entries = {}
    self.nativeOptionalModules = entries
    for i = 1, #OPTIONAL_MODULES do
        local spec = OPTIONAL_MODULES[i]
        local button = CreateFrame('Button', nil, self.nativeNavFrame, 'UIPanelButtonTemplate')
        button:SetSize(NAV_WIDTH - 30, OPTIONAL_MODULE_HEIGHT)
        button:SetText(L['可选模块'])
        button:SetScript('OnClick', function()
            UI:CallSelectableTextDialog(L['可选模块'], spec.text)
        end)
        entries[i] = { addon = spec.addon, button = button }
    end
    self:RefreshOptionalModules()
end

-- 扩展插件的设置分类（经Logic/Extension.lua的RegisterSettings进来，组已经校验过）：
-- 组挂在options.args['ext_'..id]下，导航加一颗按钮，搜索索引重建一次。不装扩展插件时不会走到这里。
function SettingPanel:AddExternalCategory(id, title, group)
    local key = 'ext_' .. id
    self.options.args[key] = group
    local categories = self.nativeCategories
    local index = #categories + 1
    categories[index] = { name = title, path = { key }, external = true }
    self:AddNativeNavButton(index, categories[index])
    self:RefreshNavHeaders()
    self:RefreshOptionalModules()
    self:BuildNativeSearchIndex()
    if self:IsVisible() then
        self:RefreshNative()
    end
end

function SettingPanel:BuildNativeOptions(options, reloadMark)
    self.options = options
    self.nativeCategories = {
        { name = L['界面'], path = { 'col1', 'ui' } },
        { name = L['列表显示'], path = { 'col2', 'list' } },
        { name = L['过滤与屏蔽'], path = { 'col3', 'filter' } },
        { name = L['通知'], path = { 'col3', 'notice' } },
        { name = L['额外功能'], path = { 'col3', 'extraFeature' } },
        { name = L['其他'], path = { 'col3', 'other' } },
    }
    self.nativeCategory = 1
    self.nativeSearching = false
    self.nativeWidgets = {}
    self.nativeShown = {}
    self.nativeRowByPath = {}
    self.nativeLabelColor = {}

    local nav = CreateFrame('Frame', nil, self)
    nav:SetPoint('TOPLEFT', 0, -5)
    nav:SetPoint('BOTTOMLEFT', 0, 5)
    nav:SetWidth(NAV_WIDTH)
    self.nativeNavFrame = nav
    self.nativeNav = {}

    for i, category in ipairs(self.nativeCategories) do
        self:AddNativeNavButton(i, category)
    end
    self:RefreshNavHeaders()
    self:BuildOptionalModules()

    local pane = CreateFrame('Frame', nil, self)
    pane:SetPoint('TOPLEFT', nav, 'TOPRIGHT', 16, 0)
    pane:SetPoint('BOTTOMRIGHT', self, 'BOTTOMRIGHT', 0, 5)

    local separator = self:CreateTexture(nil, 'ARTWORK')
    separator:SetColorTexture(0.62, 0.47, 0.22, 1)
    separator:SetWidth(2)
    separator:SetPoint('TOPLEFT', nav, 'TOPRIGHT', 8, 0)
    separator:SetPoint('BOTTOMLEFT', nav, 'BOTTOMRIGHT', 8, 0)

    local scroll = CreateFrame('ScrollFrame', nil, pane, 'UIPanelScrollFrameTemplate')
    scroll:SetPoint('TOPLEFT', 12, -12)
    scroll:SetPoint('BOTTOMRIGHT', -26, 12)
    scroll:EnableMouseWheel(true)

    local content = CreateFrame('Frame', nil, scroll)
    content:SetPoint('TOPLEFT')
    content:SetSize(100, 1)
    scroll:SetScrollChild(content)
    scroll:SetScript('OnMouseWheel', OnSettingWheel)
    scroll.ScrollBar.ScrollUpButton:SetScript('OnClick', OnSettingArrow)
    scroll.ScrollBar.ScrollDownButton:SetScript('OnClick', OnSettingArrow)
    -- 开着设置页拖主窗时每帧都来：重建设置项太重，等松手再排一次。
    local function Relayout()
        if self:IsVisible() then
            self:RefreshNative()
        end
    end
    scroll:SetScript('OnSizeChanged', function()
        if UI:IsSizing() then
            UI:DeferUntilSized(scroll, Relayout)
        else
            Relayout()
        end
    end)

    self.nativeScroll = scroll
    self.nativeContent = content
    self:BuildNativeKeyBar()

    local resetAllButton = CreateFrame('Button', nil, self, 'UIPanelButtonTemplate')
    resetAllButton:SetPoint('TOP', MainPanel, 'TOP', 0, -40)
    resetAllButton:SetText(L['恢复全部默认设置'])
    resetAllButton:SetSize(math.max(200, math.ceil(resetAllButton:GetFontString():GetStringWidth()) + 40), 22)
    resetAllButton:SetScript('OnClick', function()
        UI:CallMessageDialog(L['集合石的设置全部恢复默认，最近搜索、最近创建、面板位置和尺寸一起清掉，黑/白名单、最近玩友和说明模板保留。点确定后界面会重载，不能撤销。'],
            function(accepted)
                if accepted then
                    Profile:ResetAllAndReload()
                end
            end)
    end)

    local searchBox = UI:CreateNativeSearchBox(self)
    searchBox:SetSize(220, 26)
    searchBox:SetPoint('TOPRIGHT', MainPanel, 'TOPRIGHT', -20, -38)
    searchBox:HookScript('OnTextChanged', function()
        self.nativeSearchText = searchBox:GetQuery()
        self:SearchNativeOptions()
    end)
    -- 跟缩放输入框一样：点进搜索框就停掉按键框的等待。
    searchBox:HookScript('OnEditFocusGained', function()
        self:StopNativeKeyCapture()
    end)
    self.nativeSearchBox = searchBox
    self:BuildNativeSearchIndex()

    local footnote = self:CreateFontString(nil, 'ARTWORK', 'GameFontDisableSmall')
    footnote:SetPoint('BOTTOMRIGHT', -8, -24)
    footnote:SetJustifyH('RIGHT')
    footnote:SetTextColor(1, 1, 1, 1)
    if footnote.SetDrawLayer then
        footnote:SetDrawLayer('OVERLAY')
    end
    footnote:SetText(reloadMark:sub(2) .. ' ' .. L['改动后需要重载界面'])

    -- 每次打开都按存档现读一遍（别处可能改过），回到顶上。
    self:HookScript('OnShow', function()
        self:RenderNativeCategory(self.nativeCategory)
    end)
    -- 关掉主窗、切到别的页签都算取消搜索：下次打开是干净的分类页，不带搜索词。按键行还在等按键的也停下。
    self:HookScript('OnHide', function()
        self:StopNativeKeyCapture()
        self:StopNativeInput()
        self:CancelNativeSearch()
    end)
end
