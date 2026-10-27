
local GUI = LibStub('NetEaseGUI-2.0')

local L = LibStub('AceLocale-3.0'):GetLocale('NetEaseGUI-2.0')

StaticPopupDialogs['NECLOUD_CONFIRM_DIALOG'] = {}
StaticPopupDialogs['NETEASE_COPY_URL'] = {
    text = L.DialogCopyUrl,
    button1 = OKAY,
    timeout = 0,
    exclusive = 1,
    whileDead = 1,
    hideOnEscape = 1,
    hasEditBox = true,
    editBoxWidth = 260,
    -- 0表示不限字数。弹窗框是共用的（StaticPopup1..N），12.1的SetupEditBox只在定义里带maxLetters时才设上限（GameDialog.lua），
    -- 不写就沿用上一个弹窗留下的上限（比如改备注那个32），链接会被截断。
    maxLetters = 0,
    -- 12.1的弹窗显示时不写输入框，关闭时暴雪清空输入框又会触发下面的回调，用旧数据把框填回去。
    -- 不在显示时按本次数据填一遍的话，第一次打开是空框，之后显示的都是上一次的内容。
    OnShow = function(dialog, url)
        local editBox = dialog:GetEditBox()
        editBox:SetText(url)
        editBox:HighlightText()
        editBox:SetCursorPosition(0)
        editBox:SetFocus()
    end,
    EditBoxOnTextChanged = function(editBox, url)
        -- 关弹窗时暴雪会清空输入框（StaticPopup_OnHide），也会进这里：框已经不显示了，别再写回去、抢焦点。
        if not editBox:IsVisible() then
            return
        end
        if editBox:GetText() ~= url then
            editBox:SetText(url)
            editBox:HighlightText()
            editBox:SetCursorPosition(0)
            editBox:SetFocus()
        end
    end
}

function GUI:CallWarningDialog(text, showAlert, key, callback, ...)
    local t = wipe(StaticPopupDialogs['NECLOUD_CONFIRM_DIALOG'])

    t.text = text
    t.whileDead = 1
    t.hideOnEscape = 1
    t.button1 = OKAY
    t.showAlert = showAlert

    if type(callback) == 'function' then
        local args = {...}
        local argCount = select('#', ...)
        t.OnAccept = function()
            callback(unpack(args, 1, argCount))
        end
    end

    return StaticPopup_Show('NECLOUD_CONFIRM_DIALOG', nil, nil, key)
end

function GUI:CallMessageDialog(text, callback, key, ...)
    local t = wipe(StaticPopupDialogs['NECLOUD_CONFIRM_DIALOG'])

    t.text = text
    t.whileDead = 1
    t.hideOnEscape = 1
    t.button1 = OKAY
    t.button2 = CANCEL

    if type(callback) == 'function' then
        local args = {...}
        local argCount = select('#', ...)
        t.OnAccept = function()
            callback(true, nil, unpack(args, 1, argCount))
        end
        t.OnCancel = function()
            callback(false, nil, unpack(args, 1, argCount))
        end
    end

    return StaticPopup_Show('NECLOUD_CONFIRM_DIALOG', nil, nil, key)
end

function GUI:CallInputDialog(text, callback, key, default, maxBytes, width, ...)
    local t = wipe(StaticPopupDialogs['NECLOUD_CONFIRM_DIALOG'])

    t.text = text
    t.whileDead = 1
    t.hideOnEscape = 1
    t.button1 = OKAY
    t.button2 = CANCEL
    t.hasEditBox = true
    t.maxLetters = maxBytes or 32
    t.maxBytes = maxBytes or 255
    t.timeout = 60
    t.editBoxWidth = width

    if type(callback) == 'function' then
        local args = {...}
        local argCount = select('#', ...)

        t.OnAccept = function(self)
            -- 12.1的弹窗输入框字段是EditBox（大写），小写的editBox已经没有了。
            callback(true, self:GetEditBox():GetText(), unpack(args, 1, argCount))
        end
        t.EditBoxOnEnterPressed = function(self)
            callback(true, self:GetText(), unpack(args, 1, argCount))
            self:GetParent():Hide()
        end
        t.EditBoxOnEscapePressed = function(self)
            callback(false, nil, unpack(args, 1, argCount))
            self:GetParent():Hide()
        end
        t.OnCancel = function()
            callback(false, nil, unpack(args, 1, argCount))
        end
    end

    local dialog = StaticPopup_Show('NECLOUD_CONFIRM_DIALOG', nil, nil, key)
    if dialog and default and default ~= '' then
        dialog:GetEditBox():SetText(default)
        dialog:GetEditBox():HighlightText(0, #default)
    end
    return dialog
end

function GUI:CallUrlDialog(url, title, showAlert)
    local info = StaticPopupDialogs['NETEASE_COPY_URL']

    info.text = title or L.DialogCopyUrl
    info.showAlert = showAlert or nil

    StaticPopup_Show('NETEASE_COPY_URL', nil, nil, url)
end
