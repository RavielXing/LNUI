-- 弹窗：确认（只有确定）、询问（确定/取消）、输入、复制、可选文本。
-- 平时走DialogBox；对话框的暴雪件缺了（Art.lua里兜底为dialogNative）时用暴雪StaticPopup，样子、Esc、超时、排队跟游戏里别的弹窗一致。
-- 前三种共用一张弹窗定义，同一时间只开得出一个，后来的顶掉先开的（先开的那个不回调）。
-- 回调跟着每次请求走（放在弹窗的data里），不写进共用的定义表：定义表下一次请求就被改了，
-- 回调要是挂在它上面，点旧弹窗会调到新请求的回调。
local UI = LibStub('FoehnUI-1.0')

local select, type, unpack = select, type, unpack

local CONFIRM = 'FOEHNUI_CONFIRM_DIALOG'
local COPY_URL = 'FOEHNUI_COPY_URL'
local COPY_TEXT = '请按<|cff00ff00Ctrl+C|r>复制'
local INPUT_TIMEOUT = 60
local INPUT_MAX_LETTERS = 32
local URL_BOX_WIDTH = 260

local WARNING, MESSAGE, INPUT = 1, 2, 3

-- 一次请求：种类、回调、调用方多带的参数（原样回传）。
local function NewRequest(kind, callback, ...)
    return { kind = kind, callback = callback, n = select('#', ...), ... }
end

-- 确认框只回传参数；询问、输入框前面加(是否确定, 输入的字)。
local function Answer(request, ok, text)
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

local confirm = {
    whileDead = 1,
    hideOnEscape = 1,
    -- 前一个还开着时暴雪会复用那个框，默认先调一遍OnCancel；先开的那个不该收到“取消”。
    noCancelOnReuse = 1,
    button1 = OKAY,
}

function confirm.OnAccept(dialog, request)
    if request.kind == INPUT then
        Answer(request, true, dialog:GetEditBox():GetText())
    else
        Answer(request, true)
    end
end

-- Esc、取消钮、输入框超时都走这里。确认框没有“取消”这回事。
function confirm.OnCancel(_, request)
    if request.kind ~= WARNING then
        Answer(request, false)
    end
end

function confirm.EditBoxOnEnterPressed(editBox, request)
    Answer(request, true, editBox:GetText())
    editBox:GetParent():Hide()
end

function confirm.EditBoxOnEscapePressed(editBox, request)
    Answer(request, false)
    editBox:GetParent():Hide()
end

StaticPopupDialogs[CONFIRM] = confirm

local function ShowConfirm(text, request, buttonCancel, showAlert)
    confirm.text = text
    confirm.button2 = buttonCancel
    confirm.showAlert = showAlert
    confirm.hasEditBox = nil
    confirm.maxLetters = nil
    confirm.editBoxWidth = nil
    confirm.timeout = nil
    return StaticPopup_Show(CONFIRM, nil, nil, request)
end

local function UseCustomDialog()
    return not UI:IsArtMissing('dialogNative')
end

-- key只是调用方给的标记，记在请求上；同一时间只开一个框，同一个key重复请求跟不同key一样是后来的顶掉先开的。
function UI:CallWarningDialog(text, showAlert, key, callback, ...)
    if UseCustomDialog() then
        return UI:GetDialogBox():ShowWarning(text, showAlert, key, callback, ...)
    end
    local request = NewRequest(WARNING, callback, ...)
    request.key = key
    return ShowConfirm(text, request, nil, showAlert)
end

function UI:CallMessageDialog(text, callback, key, ...)
    if UseCustomDialog() then
        return UI:GetDialogBox():ShowMessage(text, callback, key, ...)
    end
    local request = NewRequest(MESSAGE, callback, ...)
    request.key = key
    return ShowConfirm(text, request, CANCEL)
end

-- 退到StaticPopup时输入框60秒后按取消关掉；DialogBox不限时，玩家改字、挑图标多久都行。maxBytes是能输入的字数（暴雪弹窗按字数限），不给就32；width只StaticPopup用，DialogBox统一占满。
function UI:CallInputDialog(text, callback, key, default, maxBytes, width, ...)
    if UseCustomDialog() then
        return UI:GetDialogBox():ShowInput(text, callback, key, default, maxBytes, width, ...)
    end
    local request = NewRequest(INPUT, callback, ...)
    request.key = key
    confirm.text = text
    confirm.button2 = CANCEL
    confirm.showAlert = nil
    confirm.hasEditBox = true
    confirm.maxLetters = maxBytes or INPUT_MAX_LETTERS
    confirm.editBoxWidth = width
    confirm.timeout = INPUT_TIMEOUT
    local dialog = StaticPopup_Show(CONFIRM, nil, nil, request)
    if dialog and default and default ~= '' then
        local editBox = dialog:GetEditBox()
        editBox:SetText(default)
        editBox:HighlightText(0, #default)
    end
    return dialog
end

-- 复制网址：插件写不了剪贴板，弹一个选中了网址的输入框让玩家自己Ctrl+C。框里的字改不掉，改了就填回去。
local function FillUrl(editBox, url)
    editBox:SetText(url)
    editBox:HighlightText()
    editBox:SetCursorPosition(0)
    editBox:SetFocus()
end

local copyUrl = {
    text = COPY_TEXT,
    hasEditBox = true,
    editBoxWidth = URL_BOX_WIDTH,
    -- 0是不限字数。暴雪的弹窗框是共用的，不写的话沿用上一个弹窗设的上限（比如改备注的32），长链接会被截断。
    maxLetters = 0,
    button1 = OKAY,
    whileDead = 1, hideOnEscape = 1, exclusive = 1, timeout = 0,
}

-- 暴雪显示弹窗时不填输入框，这里按本次的网址填。
function copyUrl.OnShow(dialog, url)
    FillUrl(dialog:GetEditBox(), url)
end

-- 关弹窗时暴雪清空输入框也会进这里，框已经不显示了就别填回去、别抢焦点。
function copyUrl.EditBoxOnTextChanged(editBox, url)
    if editBox:IsVisible() and editBox:GetText() ~= url then
        FillUrl(editBox, url)
    end
end

StaticPopupDialogs[COPY_URL] = copyUrl

function UI:CallUrlDialog(url, title, showAlert)
    if UseCustomDialog() then
        return UI:GetDialogBox():ShowUrl(url, title or COPY_TEXT, showAlert)
    end
    copyUrl.text = title or COPY_TEXT
    copyUrl.showAlert = showAlert
    return StaticPopup_Show(COPY_URL, nil, nil, url)
end

-- 可选中的正文：不自动全选、不抢焦点，想复制的自己拖选或Ctrl+A。
local SELECTABLE = 'FOEHNUI_SELECTABLE_TEXT'
local selectable = {
    text = '',
    hasEditBox = true,
    editBoxWidth = URL_BOX_WIDTH,
    maxLetters = 0,
    button1 = OKAY,
    whileDead = 1, hideOnEscape = 1, exclusive = 1, timeout = 0,
}
function selectable.OnShow(dialog, body)
    local editBox = dialog:GetEditBox()
    editBox:SetText(body or '')
    editBox:SetCursorPosition(0)
end
function selectable.EditBoxOnTextChanged(editBox, body)
    if editBox:IsVisible() and editBox:GetText() ~= body then
        editBox:SetText(body or '')
        editBox:SetCursorPosition(0)
    end
end
StaticPopupDialogs[SELECTABLE] = selectable

function UI:CallSelectableTextDialog(title, text)
    if UseCustomDialog() then
        return UI:GetDialogBox():ShowSelectable(title, text)
    end
    selectable.text = title
    return StaticPopup_Show(SELECTABLE, nil, nil, text)
end
