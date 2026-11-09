local UI = LibStub('FoehnUI-1.0')

local select, type, unpack = select, type, unpack

local CONFIRM = 'FOEHNUI_CONFIRM_DIALOG'
local COPY_URL = 'FOEHNUI_COPY_URL'
local COPY_TEXT = '请按<|cff00ff00Ctrl+C|r>复制'
local COPY_URL_TEXT = '请按<|cff00ff00Ctrl+C|r>复制网址到浏览器打开'
UI.COPY_URL_TEXT = COPY_URL_TEXT
local INPUT_TIMEOUT = 60
local INPUT_MAX_LETTERS = 32
local URL_BOX_WIDTH = 260

local WARNING, MESSAGE, INPUT = 1, 2, 3

local function NewRequest(kind, callback, ...)
    return { kind = kind, callback = callback, n = select('#', ...), ... }
end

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
    return UI.native and not UI:IsArtMissing('dialogNative')
end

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
    maxLetters = 0,
    button1 = OKAY,
    whileDead = 1, hideOnEscape = 1, exclusive = 1, timeout = 0,
}

function copyUrl.OnShow(dialog, url)
    FillUrl(dialog:GetEditBox(), url)
end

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
