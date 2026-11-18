BuildEnv(...)

local NAV_WIDTH = 150
local NAV_ITEM_HEIGHT = 32
local NATIVE_FIRST = { ['col1.ui.uiScale'] = true }
local NATIVE_PINNED = { ['col1.ui.key'] = true }
local KEY_BAR_PATH = { 'col1', 'ui', 'key' }
local KEY_BAR_LEFT = 20
local KEY_BAR_BOTTOM = 4
local KEY_BAR_GAP = 10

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

function SettingPanel:NativeWidget(key, create)
    local widget = self.nativeWidgets[key]
    if not widget then
        widget = create()
        self.nativeWidgets[key] = widget
    end
    local shown = self.nativeShown
    shown[#shown + 1] = widget
    widget:ClearAllPoints()
    widget:Show()
    return widget
end

function SettingPanel:StopNativeKeyCapture()
    for _, widget in pairs(self.nativeWidgets) do
        if widget.waiting and widget.StopCapture then
            widget.StopCapture()
            widget.ShowCurrent()
        end
    end
end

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

function SettingPanel:BeginNativeLayout()
    self:StopNativeKeyCapture()
    self:StopNativeInput()
    local shown = self.nativeShown
    for i = #shown, 1, -1 do
        shown[i]:Hide()
        shown[i] = nil
    end
    local colors = self.nativeLabelColor
    for key, row in pairs(self.nativeRowByPath) do
        local color = colors[row.label]
        row.label:SetTextColor(color[1], color[2], color[3])
        self.nativeRowByPath[key] = nil
    end
    self.nativeContent:SetWidth(math.max(1, self.nativeScroll:GetWidth() - 24))
end

function SettingPanel:EndNativeLayout(y, offset)
    local scroll = self.nativeScroll
    self.nativeContent:SetHeight(math.max(1, y))
    scroll:UpdateScrollChildRect()
    scroll:SetVerticalScroll(math.min(offset or 0, scroll:GetVerticalScrollRange() or 0))
    self:RefreshNativeKeyBar()
end

function SettingPanel:CancelNativeSearch()
    local box = self.nativeSearchBox
    if not box then
        return
    end
    box:ClearFocus()
    if box:GetText() ~= '' then
        box:SetText('')
    elseif self.nativeSearching then
        self.nativeSearchText = ''
        self:SearchNativeOptions()
    end
end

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

function SettingPanel:AddNativeDescription(key, desc, y, indent)
    if not desc or desc == '' then
        return y
    end
    local content = self.nativeContent
    local f = self:NativeWidget('desc:' .. key, function()
        local fs = content:CreateFontString(nil, 'ARTWORK', 'GameFontDisableSmall')
        fs:SetJustifyH('LEFT')
        fs:SetJustifyV('TOP')
        return fs
    end)
    f:SetWidth(content:GetWidth() - (indent or 0))
    f:SetPoint('TOPLEFT', indent or 0, -y)
    f:SetText(desc)
    local height = f.GetStringHeight and f:GetStringHeight() or 14
    return y + math.max(14, math.ceil(height)) + 6
end

function SettingPanel:AddNativeToggle(option, path, key, y)
    local content = self.nativeContent
    local name = self:OptionText(path, 'name') or path[#path]
    if type(name) == 'string' then
        name = name:gsub('[\r\n]+', ' ')
    end
    local desc = self:OptionText(path, 'desc')
    local disabled = self:OptionFlag(path, 'disabled')

    local box = self:NativeWidget('option:' .. key, function()
        local check = UI:GetClass('CheckBox'):New(content)
        check.Text:SetJustifyH('LEFT')
        check:SetScript('OnClick', function()
            self:OptionSet(path, check:GetChecked() and true or false)
            self:RefreshNative()
        end)
        return check
    end)
    box:SetPoint('TOPLEFT', 0, -y)
    box:SetText(name)
    box.Text:SetWidth(math.max(40, content:GetWidth() - 30))
    self:RegisterNativeRow(key, box.Text, y)
    box:SetChecked(self:OptionValue(path) and true or false)
    box:SetEnabled(not disabled)
    if disabled then
        box.Text:SetTextColor(0.5, 0.5, 0.5)
    end

    local labelHeight = box.Text.GetStringHeight and box.Text:GetStringHeight() or 14
    y = y + math.max(24, math.ceil(labelHeight) + 8)
    return self:AddNativeDescription(key, desc, y, 24) + 8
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
    return self:AddNativeDescription(key, desc, y, 0) + 8
end

local SLIDER_HEIGHT = 17
local SLIDER_LABEL_SPACE = 18
local SLIDER_INPUT_WIDTH = 60
local SLIDER_INPUT_HEIGHT = 20
local SLIDER_INPUT_GAP = 2
local SLIDER_BELOW_SPACE = SLIDER_INPUT_GAP + SLIDER_INPUT_HEIGHT + 2
local SLIDER_INSET = 4

local function FormatRangeValue(value)
    return string.format('%.1f', value)
end

local function ParseRangeInput(text, low, high, step)
    local value = tonumber((tostring(text or ''):gsub('^%s+', ''):gsub('%s+$', '')))
    if not value or value ~= value then
        return nil
    end
    if step and step > 0 then
        value = low + math.floor((value - low) / step + 0.5) * step
        value = tonumber(string.format('%.4f', value))
    end
    return math.min(high, math.max(low, value))
end

function SettingPanel:AddNativeRange(option, path, key, y)
    local content = self.nativeContent
    local labelText = self:OptionText(path, 'name') or path[#path]
    local desc = self:OptionText(path, 'desc')
    local disabled = self:OptionFlag(path, 'disabled')

    local slider = self:NativeWidget('option:' .. key, function()
        self.nativeSliderIndex = (self.nativeSliderIndex or 0) + 1
        local sliderName = 'MeetingStoneSettingSlider' .. self.nativeSliderIndex
        local s = CreateFrame('Slider', sliderName, content, 'UISliderTemplateWithLabels')
        s:SetObeyStepOnDrag(true)
        s.labelText = _G[sliderName .. 'Text']
        s.lowText = _G[sliderName .. 'Low']
        s.highText = _G[sliderName .. 'High']
        s.valueText = s:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall')
        s.valueText:SetPoint('BOTTOMRIGHT', s, 'TOPRIGHT', 0, 0)

        local input = CreateFrame('EditBox', nil, s, 'InputBoxTemplate')
        input:SetSize(SLIDER_INPUT_WIDTH, SLIDER_INPUT_HEIGHT)
        input:SetPoint('TOP', s, 'BOTTOM', 0, -SLIDER_INPUT_GAP)
        input:SetAutoFocus(false)
        input:SetJustifyH('CENTER')
        input:SetMaxLetters(6)
        local function Commit()
            local low, high = s:GetMinMaxValues()
            local value = ParseRangeInput(input:GetText(), low, high, s.step)
            if value and math.abs(value - s:GetValue()) > 1e-6 then
                s:SetValue(value)
            end
            input:SetText(FormatRangeValue(s:GetValue()))
        end
        input:SetScript('OnEnterPressed', input.ClearFocus)
        input:SetScript('OnEscapePressed', input.ClearFocus)
        input:SetScript('OnTabPressed', input.ClearFocus)
        input:SetScript('OnEditFocusGained', function()
            self:StopNativeKeyCapture()
            input:HighlightText()
            input:RegisterEvent('GLOBAL_MOUSE_DOWN')
        end)
        input:SetScript('OnEditFocusLost', function()
            input:UnregisterEvent('GLOBAL_MOUSE_DOWN')
            input:HighlightText(0, 0)
            Commit()
        end)
        input:SetScript('OnEvent', function()
            if input:HasFocus() and not input:IsMouseOver() then
                input:ClearFocus()
            end
        end)
        s.inputBox = input

        s:SetScript('OnValueChanged', function(_, value)
            if not s.syncing then
                self:OptionSet(path, value)
            end
            s.valueText:SetText(FormatRangeValue(value))
            if not input:HasFocus() then
                input:SetText(FormatRangeValue(value))
            end
        end)
        return s
    end)
    slider:SetPoint('TOPLEFT', SLIDER_INSET, -(y + SLIDER_LABEL_SPACE))
    slider:SetSize(content:GetWidth() - SLIDER_INSET * 2, SLIDER_HEIGHT)
    slider.syncing = true
    slider.step = option.step
    slider:SetMinMaxValues(option.min or 0, option.max or 1)
    slider:SetValueStep(option.step or 1)
    slider:SetValue(self:OptionValue(path) or option.min or 0)
    slider.syncing = nil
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
        self:RegisterNativeRow(key, slider.labelText, y)
    end
    if slider.lowText then
        slider.lowText:SetText(tostring(option.min or 0))
    end
    if slider.highText then
        slider.highText:SetText(tostring(option.max or 1))
    end

    y = y + SLIDER_LABEL_SPACE + SLIDER_HEIGHT + SLIDER_BELOW_SPACE
    return self:AddNativeDescription(key, desc, y, 0) + 8
end

local BINDING_IGNORE = {
    BUTTON1 = true, BUTTON2 = true, UNKNOWN = true,
    LSHIFT = true, LCTRL = true, LALT = true,
    RSHIFT = true, RCTRL = true, RALT = true,
}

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

    b:RegisterForClicks('AnyDown')
    b:SetScript('OnClick', function(_, button)
        if button and button ~= 'LeftButton' and button ~= 'RightButton' then
            return
        end
        if b.waiting then
            StopCapture()
            ShowCurrent()
        else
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
    StopCapture()
    return b
end

function SettingPanel:AddNativeOption(option, path, y)
    local key = table.concat(path, '.')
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
        if i == index then
            item.text:SetTextColor(1, 0.82, 0)
            item.bar:Show()
        else
            item.text:SetTextColor(1, 1, 1)
            item.bar:Hide()
        end
    end
end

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
            elseif child.type == 'toggle' or child.type == 'execute' or child.type == 'range' then
                local name = self:OptionText(childPath, 'name') or key
                local desc = self:OptionText(childPath, 'desc') or ''
                entries[#entries + 1] = {
                    path = childPath,
                    key = table.concat(childPath, '.'),
                    category = category,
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
    self:EndNativeLayout(y, offset)
end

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
    self.nativeNav = {}

    local function SelectCategory(index)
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

    for i, category in ipairs(self.nativeCategories) do
        local index = i
        local button = CreateFrame('Button', nil, nav)
        button:SetSize(NAV_WIDTH, 28)
        button:SetPoint('TOPLEFT', 0, -(i - 1) * NAV_ITEM_HEIGHT)
        if not UI:IsArtMissing('menuNative') then
            button:SetHighlightTexture([[Interface\Buttons\WHITE8X8]], 'ADD')
            local highlight = button:GetHighlightTexture()
            highlight:SetVertexColor(1, 1, 1, 0.06)
            highlight:SetAllPoints(button)
        else
            button:SetHighlightTexture([[Interface\QuestFrame\UI-QuestTitleHighlight]], 'ADD')
        end

        local text = button:CreateFontString(nil, 'ARTWORK', 'GameFontNormal')
        text:SetPoint('LEFT', 14, 0)
        text:SetText(category.name)
        text:SetTextColor(1, 1, 1)

        local bar = button:CreateTexture(nil, 'ARTWORK')
        bar:SetColorTexture(0.85, 0.7, 0.25, 1)
        bar:SetSize(3, 18)
        bar:SetPoint('LEFT', 0, 0)
        bar:Hide()

        local divider = nav:CreateTexture(nil, 'ARTWORK')
        divider:SetColorTexture(0.65, 0.65, 0.65, 0.28)
        divider:SetHeight(1)
        divider:SetPoint('BOTTOMLEFT', button, 'BOTTOMLEFT', 14, 0)
        divider:SetPoint('BOTTOMRIGHT', button, 'BOTTOMRIGHT', -8, 0)

        button:SetScript('OnClick', function()
            SelectCategory(index)
        end)

        self.nativeNav[i] = { button = button, text = text, bar = bar }
    end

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
    scroll:SetScript('OnMouseWheel', function(_, delta)
        local bar = scroll.ScrollBar
        if bar then
            bar:SetValue(bar:GetValue() - delta * 24)
        end
    end)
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
        UI:CallMessageDialog(L['所有设置恢复默认，最近搜索、最近创建、面板位置和尺寸一起清掉，黑/白名单和最近玩友保留。点确定后界面会重载，不能撤销。'],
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

    self:HookScript('OnShow', function()
        self:RenderNativeCategory(self.nativeCategory)
    end)
    self:HookScript('OnHide', function()
        self:StopNativeKeyCapture()
        self:StopNativeInput()
        self:CancelNativeSearch()
    end)
end
