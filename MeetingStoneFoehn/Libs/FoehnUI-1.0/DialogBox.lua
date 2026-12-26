-- 对话框：警告、询问、输入、复制网址共用一张框。
-- 外框是暴雪Dialog九宫格（菱形金属边），里面铺深色底；按钮、输入框都用暴雪控件。
-- 暴雪件缺了时不用它，走Dialog.lua里那套StaticPopup。
local UI = LibStub('FoehnUI-1.0')

local select, type, unpack = select, type, unpack
local tinsert, max = table.insert, math.max

local WARNING, MESSAGE, INPUT, URL, SELECTABLE = 1, 2, 3, 4, 5

local WIDTH = 420
local PADDING = 24
local BUTTON_WIDTH, BUTTON_HEIGHT = 100, 22
local BUTTON_GAP = 10
local INPUT_BOX_HEIGHT = 52
local BOTTOM_PADDING = 18
local INPUT_MAX_LETTERS = 32
local ALERT_FILE = [[Interface\DialogFrame\UI-Dialog-Icon-AlertNew]]

local function NewRequest(kind, callback, ...)
    return { kind = kind, callback = callback, n = select('#', ...), ... }
end

-- 警告框只回传参数；询问、输入框前面加(是否确定, 输入的字)。
local function Call(request, ok, text)
    local callback = request.callback
    if type(callback) ~= 'function' then
        return
    end
    if request.kind == WARNING then
        callback(unpack(request, 1, request.n))
    else
        callback(ok, text, unpack(request, 1, request.n))
    end
end

local DialogBox = UI:NewClass('DialogBox', 'Frame.FoehnUIDialogTemplate')
DialogBox._Meta.__uiname = 'FoehnUIDialogBox'

function DialogBox:Constructor()
    self:SetFrameStrata('DIALOG')
    self:SetToplevel(true)
    self:EnableMouse(true)
    self:SetClampedToScreen(true)
    self:SetSize(WIDTH, 140)
    self:SetPoint('CENTER', UIParent, 'CENTER', 0, 0)

    local bg = self:CreateTexture(nil, 'BACKGROUND')
    bg:SetAllPoints()
    bg:SetColorTexture(0.012, 0.012, 0.016, 1)
    self.Bg = bg

    if self.Border then
        self.Border:SetFrameLevel(self:GetFrameLevel())
    end

    local text = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight')
    text:SetJustifyH('LEFT')
    text:SetJustifyV('TOP')
    text:SetWordWrap(true)
    self.Text = text

    local alert = self:CreateTexture(nil, 'ARTWORK')
    alert:SetTexture(ALERT_FILE)
    alert:SetSize(32, 32)
    alert:Hide()
    self.Alert = alert

    local ok = CreateFrame('Button', nil, self, 'UIPanelButtonTemplate')
    ok:SetSize(BUTTON_WIDTH, BUTTON_HEIGHT)
    ok:SetText(OKAY)
    ok:SetScript('OnClick', function()
        self:Accept()
    end)
    self.OkButton = ok

    local cancel = CreateFrame('Button', nil, self, 'UIPanelButtonTemplate')
    cancel:SetSize(BUTTON_WIDTH, BUTTON_HEIGHT)
    cancel:SetText(CANCEL)
    cancel:SetScript('OnClick', function()
        self:Cancel()
    end)
    self.CancelButton = cancel

    local input = CreateFrame('ScrollFrame', nil, self, 'InputScrollFrameTemplate')
    input:SetSize(WIDTH - 2 * PADDING, INPUT_BOX_HEIGHT)
    if input.CharCount then
        input.CharCount:Hide()
    end
    if input.ScrollBar then
        input.ScrollBar:Hide()
    end
    local edit = input.EditBox
    edit:SetAutoFocus(false)
    edit:SetMaxLetters(0)
    edit:SetScript('OnEscapePressed', function()
        self:Cancel()
    end)
    -- 这个输入框是多行模板，不接回车的话回车就是换行，备注里会存进换行符。
    -- 输入框回车=确定（跟暴雪StaticPopup一样）；复制框里回车什么都不做。设了这个脚本以后回车不再插换行。
    edit:SetScript('OnEnterPressed', function()
        local request = self.request
        if request and request.kind == INPUT then
            self:Accept()
        end
    end)
    edit:HookScript('OnTextChanged', function()
        local url = self.url
        if url and self.Input:IsShown() and edit:GetText() ~= url then
            self:FillUrl(url)
        end
    end)
    self.Input = input
    self.EditBox = edit

    -- 普通弹窗里可选中复制的正文，平时藏着。
    local body = CreateFrame('EditBox', nil, self)
    body:SetAutoFocus(false)
    body:SetMultiLine(true)
    body:SetMaxLetters(0)
    body:SetFontObject('GameFontHighlight')
    body:SetTextInsets(0, 0, 0, 0)
    body:EnableMouse(true)
    body:Hide()
    body:SetScript('OnEscapePressed', function()
        self:Cancel()
    end)
    body:SetScript('OnEnterPressed', function()
        self:Accept()
    end)
    body:HookScript('OnTextChanged', function(editBox)
        local wanted = self.bodyText
        if wanted and self.Body:IsShown() and editBox:GetText() ~= wanted then
            editBox:SetText(wanted)
            editBox:SetCursorPosition(0)
        end
    end)
    self.Body = body

    self:SetScript('OnHide', function()
        local request = self.request
        self.request = nil
        self.url = nil
        self.bodyText = nil
        if request and request.kind ~= WARNING then
            Call(request, false)
        end
        -- 被整个界面带着藏的（Alt+Z、过场）：请求已经按取消算了，自己也关掉，不然界面回来时留个按不动的框。
        if self:IsShown() then
            self:Hide()
        end
        C_Timer.After(0, function()
            UI.dialogOpen = self:IsShown()
        end)
    end)

    if UISpecialFrames and self:GetName() then
        tinsert(UISpecialFrames, self:GetName())
    end

    self:Hide()
end

function DialogBox:Layout(showAlert, hasEditBox)
    self:SetWidth(WIDTH)

    local left = showAlert and 60 or PADDING
    local width = WIDTH - left - PADDING
    self.Text:ClearAllPoints()
    self.Text:SetPoint('TOPLEFT', left, -PADDING)
    self.Text:SetWidth(width)

    if showAlert then
        self.Alert:ClearAllPoints()
        self.Alert:SetPoint('TOPLEFT', PADDING, -PADDING)
        self.Alert:Show()
    else
        self.Alert:Hide()
    end

    local text = self.Text:GetText() or ''
    local lines = 1
    for _ in text:gmatch('\n') do
        lines = lines + 1
    end
    local textHeight = max(self.Text.GetStringHeight and self.Text:GetStringHeight() or 0, lines * 14, 14)
    local contentBottom = PADDING + textHeight

    if hasEditBox then
        self.Input:ClearAllPoints()
        self.Input:SetPoint('TOPLEFT', PADDING, -(contentBottom + 12))
        self.Input:SetSize(WIDTH - 2 * PADDING, INPUT_BOX_HEIGHT)
        self.Input:Show()
        self.EditBox:SetWidth(WIDTH - 2 * PADDING - 10)
        self.EditBox:SetHeight(INPUT_BOX_HEIGHT - 10)
        contentBottom = contentBottom + 12 + INPUT_BOX_HEIGHT
    else
        self.Input:Hide()
    end

    if self.Body:IsShown() then
        local bodyHeight = max(self.Text.GetStringHeight and self.Text:GetStringHeight() or 0, 14) + 4
        self.Body:ClearAllPoints()
        self.Body:SetPoint('TOPLEFT', PADDING, -(contentBottom + 12))
        self.Body:SetWidth(width)
        self.Body:SetHeight(bodyHeight)
        contentBottom = contentBottom + 12 + bodyHeight
    end

    self:SetHeight(contentBottom + 14 + BUTTON_HEIGHT + BOTTOM_PADDING)

    self.OkButton:ClearAllPoints()
    self.CancelButton:ClearAllPoints()
    if self.CancelButton:IsShown() then
        local total = BUTTON_WIDTH * 2 + BUTTON_GAP
        self.OkButton:SetPoint('BOTTOM', self, 'BOTTOM', -total / 2 + BUTTON_WIDTH / 2, BOTTOM_PADDING)
        self.CancelButton:SetPoint('LEFT', self.OkButton, 'RIGHT', BUTTON_GAP, 0)
    else
        self.OkButton:SetPoint('BOTTOM', self, 'BOTTOM', 0, BOTTOM_PADDING)
    end
end

function DialogBox:Begin(request, text, showAlert, hasEditBox)
    if self:IsShown() then
        self.request = nil
        self.url = nil
        self:Hide()
    end

    self.request = request
    self.url = nil
    self.bodyText = nil
    UI.dialogOpen = true
    self.Input:Hide()
    self.Body:Hide()
    self.EditBox:ClearFocus()
    self.EditBox:SetText('')
    self.EditBox:SetMaxLetters(0)
    self.Text:SetText(text or '')

    if request.kind == WARNING or request.kind == URL or request.kind == SELECTABLE then
        self.CancelButton:Hide()
    else
        self.CancelButton:Show()
    end
    self.OkButton:Show()

    self:Show()
    self:Layout(showAlert, hasEditBox)
    self:Raise()
    if SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPEN then
        PlaySound(SOUNDKIT.IG_MAINMENU_OPEN)
    end
    return self
end

function DialogBox:ShowWarning(text, showAlert, key, callback, ...)
    local request = NewRequest(WARNING, callback, ...)
    request.key = key
    return self:Begin(request, text, showAlert, false)
end

function DialogBox:ShowMessage(text, callback, key, ...)
    local request = NewRequest(MESSAGE, callback, ...)
    request.key = key
    return self:Begin(request, text, nil, false)
end

function DialogBox:ShowInput(text, callback, key, default, maxLetters, width, ...)
    local request = NewRequest(INPUT, callback, ...)
    request.key = key
    local dialog = self:Begin(request, text, nil, true)
    self.EditBox:SetMaxLetters(maxLetters or INPUT_MAX_LETTERS)
    if default and default ~= '' then
        self.EditBox:SetText(default)
        self.EditBox:HighlightText(0, #default)
    end
    self.EditBox:SetFocus()
    return dialog
end

function DialogBox:ShowUrl(url, text, showAlert)
    local request = NewRequest(URL, nil)
    local dialog = self:Begin(request, text, showAlert, true)
    self.EditBox:SetMaxLetters(0)
    self:FillUrl(url)
    return dialog
end

-- 普通弹窗，正文放在下边，可选中复制。不自动全选，也不抢焦点。
function DialogBox:ShowSelectable(title, text)
    local request = NewRequest(SELECTABLE, nil)
    local dialog = self:Begin(request, title, nil, false)
    self.bodyText = text or ''
    self.Body:SetText(self.bodyText)
    self.Body:SetCursorPosition(0)
    self.Body:Show()
    self:Layout(nil, false)
    return dialog
end

function DialogBox:FillUrl(url)
    self.url = url
    self.EditBox:SetText(url)
    self.EditBox:HighlightText()
    self.EditBox:SetCursorPosition(0)
    self.EditBox:SetFocus()
end

function DialogBox:Accept()
    local request = self.request
    if not request then
        return
    end
    local text = self.Input:IsShown() and self.EditBox:GetText() or nil
    -- 粘贴进来的换行也去掉：输入框要的都是一行字。
    if text and request.kind == INPUT then
        text = text:gsub('[\r\n]+', ' ')
    end
    self.request = nil
    self.url = nil
    self:Hide()
    Call(request, true, text)
end

function DialogBox:Cancel()
    local request = self.request
    if not request then
        return
    end
    self.request = nil
    self.url = nil
    self:Hide()
    if request.kind ~= WARNING then
        Call(request, false)
    end
end

function UI:GetDialogBox()
    local box = UI.dialogBox
    if not box then
        box = UI:GetClass('DialogBox'):New(UIParent)
        UI.dialogBox = box
        UI:ApplyFont(box, true)
    end
    return box
end
