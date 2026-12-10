local AddonName, Addon = ...
local KeyBound = LibStub('LibKeyBound-1.0')
local COMMAND_TEMPLATE = 'CLICK %s:HOTKEY'

local function getButtonBindingAction(button)
    return button:GetAttribute("commandName")
        or COMMAND_TEMPLATE:format(button:GetName())
end

local function getButtonBindingActionName(button)
    return button:GetAttribute("displayName")
        or _G["BINDING_NAME_" .. getButtonBindingAction(button)]
        or button:GetName()
end

local function getButtonBindings(button)
    return GetBindingKey(getButtonBindingAction(button))
end

local function getButtonHotkey(button)
    local key = (getButtonBindings(button))

    if key then
        if IsBindingForGamePad(key) then
            return GetBindingText(key, true)
        end

        return KeyBound:ToShortKey(key)
    end

    return ''
end

local function getButtonBindingsList(button)
    return strjoin(' ', getButtonBindings(button))
end

local function setButtonBinding(button, key)
    return SetBinding(key, getButtonBindingAction(button))
end

local function clearButtonBindings(button)
    local key = (getButtonBindings(button))

    while key do
        SetBinding(key, nil)
        key = (getButtonBindings(button))
    end
end

local BindableButtonProxy = Addon:CreateHiddenFrame('Frame', AddonName .. 'BindableButtonProxy')

local function whenExists(obj, func, ...)

    if obj then
        return func(obj, ...)
    end
end

function BindableButtonProxy:GetHotkey()
    return whenExists(self:GetParent(), getButtonHotkey)
end

function BindableButtonProxy:SetKey(key)
    return whenExists(self:GetParent(), setButtonBinding, key)
end

function BindableButtonProxy:GetBindings()
    return whenExists(self:GetParent(), getButtonBindingsList)
end

function BindableButtonProxy:ClearBindings()
    return whenExists(self:GetParent(), clearButtonBindings)
end

function BindableButtonProxy:GetActionName()
    return whenExists(self:GetParent(), getButtonBindingActionName) or UNKNOWN
end

BindableButtonProxy:SetScript('OnLeave', function(self)
    self:ClearAllPoints()
    self:SetParent(nil)
end)

local BindableButton = {}

function BindableButton:AddQuickBindingSupport(button)
    button:HookScript('OnEnter', BindableButton.OnEnter)

    if button.UpdateHotkeys then
        hooksecurefunc(button, 'UpdateHotkeys', BindableButton.UpdateHotkeys)
    else
        button.UpdateHotkeys = BindableButton.UpdateHotkeys
    end

    button:UpdateHotkeys()
end

function BindableButton:UpdateHotkeys()
    local key = (self.GetHotkey or getButtonHotkey)(self) or ''
    local hotkey = self.HotKey
    hotkey:SetText(key)
    hotkey:SetShown(key ~= '')
end

function BindableButton:OnEnter()

    if not KeyBound:IsShown() then
        return
    end

    BindableButtonProxy:ClearAllPoints()
    BindableButtonProxy:SetParent(self)
    BindableButtonProxy:SetAllPoints()
    KeyBound:Set(BindableButtonProxy)
end

Addon.BindableButton = BindableButton
