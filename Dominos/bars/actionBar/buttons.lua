local AddonName, Addon = ...
local ActionButtons = CreateFrame('Frame', nil, nil, 'SecureHandlerAttributeTemplate')

local ACTION_BUTTON_NAME_TEMPLATE = AddonName .. "ActionButton%d"

ActionButtons.ShowGridReasons = {
    GAME_EVENT = 2,

    KEYBOUND_EVENT = 16,
    SHOW_EMPTY_BUTTONS_PER_BAR = 32
}

ActionButtons.buttons = {}
ActionButtons:Execute([[ ActionButtons = table.new() ]])

function ActionButtons:Initialize()

    self:SetScript("OnEvent", function(f, event, ...) f[event](f, ...); end)
    self:RegisterEvent("ACTIONBAR_HIDEGRID")
    self:RegisterEvent("ACTIONBAR_SHOWGRID")
    self:RegisterEvent("PET_BAR_HIDEGRID")
    self:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
    self:RegisterEvent("PLAYER_ENTERING_WORLD")
    self:RegisterEvent("SPELLS_CHANGED")

    Addon.RegisterCallback(self, "LAYOUT_LOADED")
    Addon.RegisterCallback(self, "SHOW_SPELL_ANIMATIONS_CHANGED")
    Addon.RegisterCallback(self, "SHOW_SPELL_GLOWS_CHANGED")

    local keybound = LibStub("LibKeyBound-1.0", true)
    if keybound then
        keybound.RegisterCallback(self, 'LIBKEYBOUND_ENABLED')
        keybound.RegisterCallback(self, 'LIBKEYBOUND_DISABLED')
        self:SetShowGrid(keybound:IsShown(), self.ShowGridReasons.KEYBOUND_EVENT)
    end

    self:SetAttributeNoHandler("SetShowGrid", [[
        local show, reason, force = ...
        local value = self:GetAttribute("showgrid") or 0
        local prevValue = value

        if show then
            if value % (reason * 2) < reason then
                value = value + reason
            end
        elseif value % (reason * 2) >= reason then
            value = value - reason
        end

        if (prevValue ~= value) or force then
            self:SetAttribute("showgrid", value)

            for button in pairs(ActionButtons) do
                button:RunAttribute("SetShowGrid", show, reason)
            end
        end
    ]])

    self:WrapScript(ActionButton1, "OnAttributeChanged", [[
        if name ~= "showgrid" then return end

        control:RunAttribute("SetShowGrid", value % 4 >= 2, 2)
    ]])

    if ActionButtonSpellAlertManager then
        hooksecurefunc(ActionButtonSpellAlertManager, "ShowAlert", function(manager, button)
            if not self.buttons[button] or Addon:ShowingSpellGlows() then return end

            local hasAlert, alertType = manager:HasAlert(button)
            if hasAlert and alertType ~= manager.SpellAlertType.AssistedCombatRotation then
                manager:HideAlert(button)
            end
        end)
    elseif type(ActionButton_ShowOverlayGlow) == "function" then
        hooksecurefunc("ActionButton_ShowOverlayGlow", function(button)
            if not self.buttons[button] or Addon:ShowingSpellGlows() then return end

            local alert = button.SpellActivationAlert

            if alert:IsShown() then
                if alert.ProcStartAnim:IsPlaying() then
                    alert.ProcStartAnim:Stop()
                end

                alert:Hide()
            end
        end)
    end

    ActionButton1:SetAttribute("showgrid", 0)

    self.Initialize = nil
end

function ActionButtons:ACTIONBAR_SHOWGRID()
    self:SetShowGrid(true, self.ShowGridReasons.GAME_EVENT)
end

function ActionButtons:ACTIONBAR_HIDEGRID()
    self:SetShowGrid(false, self.ShowGridReasons.GAME_EVENT)
end

function ActionButtons:PET_BAR_HIDEGRID()
    self:SetShowGrid(false, self.ShowGridReasons.GAME_EVENT)
end

function ActionButtons:ACTIONBAR_SLOT_CHANGED(slot)
    if slot == 0 or slot == nil then
        self:ForAll("OnSlotChanged")
    else
        self:ForActionSlot(slot, "OnSlotChanged")
    end
end

function ActionButtons:PLAYER_ENTERING_WORLD()
    self:ForAll("UpdateShown")
end

function ActionButtons:SPELLS_CHANGED()
    self:ForAll("UpdateShown")
end

function ActionButtons:LIBKEYBOUND_ENABLED()
    self:SetShowGrid(true, self.ShowGridReasons.KEYBOUND_EVENT)
end

function ActionButtons:LIBKEYBOUND_DISABLED()
    self:SetShowGrid(false, self.ShowGridReasons.KEYBOUND_EVENT)
end

function ActionButtons:SHOW_SPELL_ANIMATIONS_CHANGED(_, show)
    self:SetShowSpellAnimations(show)
end

function ActionButtons:SHOW_SPELL_GLOWS_CHANGED(_, show)
    self:SetShowSpellGlows(show)
end

function ActionButtons:LAYOUT_LOADED()
    self:SetShowSpellGlows(Addon:ShowingSpellGlows())
    self:SetShowSpellAnimations(Addon:ShowingSpellAnimations())
end

function ActionButtons:OnActionChanged(buttonName, action)
    local button = _G[buttonName]
    if button ~= nil then
        self.buttons[button] = action
    end
end

local ActionButton_AttributeChanged = [[
    if name == "action" then
        local prevValue = ActionButtons[self]
        if prevValue ~= value then
            ActionButtons[self] = value
            control:CallMethod("OnActionChanged", self:GetName(), value, prevValue)
        end
    elseif name == "showgrid" and type(value) == "number" then
        local filtered = (value % 4 - value % 2) + (value % 64 - value % 16)

        if filtered ~= value then
            self:SetAttribute("showgrid", filtered)
        end
    end
]]

local ActionButton_PreHide = [[
    if not self:IsShown() then
        return nil, "hidden"
    end
]]

local ActionButton_PostHide = [[
    self:RunAttribute("UpdateShown")
]]

local ActionButton_PostClick = [[
    if HasAction(self:GetAttribute("action")) then
        self:Show(true)
    end
]]

local ActionButton_ReceiveDragBefore = [[
    if kind then
        return "message", kind
    end
]]

local ActionButton_ReceiveDragAfter = [[
    if HasAction(self:GetAttribute("action")) then
        self:Show(true)
    end
]]

local function GetActionButtonName(id)
    if id <= 0 then
        return

    elseif id <= 12  then
        if Addon:UsingBlizzardKeybindHandlers()  then
            return ('ActionButton%d'):format(id)
        end
        return ACTION_BUTTON_NAME_TEMPLATE:format(id)

    elseif id <= 24 then
        return ACTION_BUTTON_NAME_TEMPLATE:format(id)

    elseif id <= 36 then
        return ("MultiBarRightButton%d"):format(id - 24)

    elseif id <= 48 then
        return ("MultiBarLeftButton%d"):format(id - 36)

    elseif id <= 60 then
        return ("MultiBarBottomRightButton%d"):format(id - 48)

    elseif id <= 72 then
        return ("MultiBarBottomLeftButton%d"):format(id - 60)

    elseif id <= 132 then
        return ACTION_BUTTON_NAME_TEMPLATE:format(id)

    elseif id <= 144 then
        return ("MultiBar5Button%d"):format(id - 132)

    elseif id <= 156 then
        return ("MultiBar6Button%d"):format(id - 144)

    elseif id <= 168 then
        return ("MultiBar7Button%d"):format(id - 156)
    end
end

local function SafeMixin(button, trait)
    for k, v in pairs(trait) do
        if rawget(button, k) ~= nil then
            error(("%s[%q] has alrady been set"):format(button:GetName(), k), 2)
        end

        button[k] = v
    end
end

function ActionButtons:GetOrCreateActionButton(id, parent, name)
    if name == nil then
        name = GetActionButtonName(id)

        if name == nil then
            error(("Invalid Action ID %q"):format(id))
        end
    end

    local button = _G[name]
    local created = false

    if button == nil then
        button = CreateFrame("CheckButton", name, parent, "ActionBarButtonTemplate")
        button.isDominosButton = true

        SafeMixin(button, Addon.ActionButton)

        button:OnCreate(id)
        created = true

    elseif self.buttons[button] == nil then

        SafeMixin(button, Addon.ActionButton)

        button:SetParent(parent)
        button:SetID(0)

        button.bar = nil

        button:OnCreate(id)
        created = true
    end

    if created then

        self:WrapScript(button, "OnAttributeChanged", ActionButton_AttributeChanged)
        self:WrapScript(button, "PostClick", ActionButton_PostClick)
        self:WrapScript(button, "OnReceiveDrag", ActionButton_ReceiveDragBefore, ActionButton_ReceiveDragAfter)

        if button:UsesBlizzardBindings() then
            self:WrapScript(button, "OnHide", ActionButton_PreHide, ActionButton_PostHide)
        else
            self:AddCastOnKeyPressSupport(button)
        end

        self:SetFrameRef("add", button)

        self:Execute([[
            local b = self:GetFrameRef("add")
            ActionButtons[b] = b:GetAttribute("action") or 0
        ]])

        self.buttons[button] = 0
    end

    return button
end

local function bindButton_PreClick(self, _, down)
    local owner = self:GetParent()

    if down then
        if owner:GetButtonState() == "NORMAL" then
            owner:SetButtonState("PUSHED")
        end
    else
        if owner:GetButtonState() == "PUSHED" then
            owner:SetButtonState("NORMAL")
        end
    end
end

local function bindButton_SetOverrideBindings(self, ...)
    ClearOverrideBindings(self)

    local name = self:GetName()
    for i = 1, select("#", ...) do
        SetOverrideBindingClick(self, false, select(i, ...), name, "HOTKEY")
    end
end

function ActionButtons:AddCastOnKeyPressSupport(button)
    local bind = CreateFrame("Button", "$parentHotkey", button, "SecureActionButtonTemplate")

    bind:SetAttributeNoHandler("type", "action")
    bind:SetAttributeNoHandler("typerelease", "actionrelease")
    bind:SetAttributeNoHandler("useparent-action", true)
    bind:SetAttributeNoHandler("useparent-checkfocuscast", true)
    bind:SetAttributeNoHandler("useparent-checkmouseovercast", true)
    bind:SetAttributeNoHandler("useparent-checkselfcast", true)
    bind:SetAttributeNoHandler("useparent-flyoutDirection", true)
    bind:SetAttributeNoHandler("useparent-pressAndHoldAction", true)
    bind:SetAttributeNoHandler("useparent-unit", true)

    bind:SetAttributeNoHandler("clickbutton", button)

    bind:EnableMouseWheel()
    bind:RegisterForClicks("AnyUp", "AnyDown")

    bind:SetScript("PreClick", bindButton_PreClick)

    bind.SetOverrideBindings = bindButton_SetOverrideBindings

    self:WrapScript(bind, "OnClick", [[
        if button == "HOTKEY" then
            if GetActionInfo(self:GetEffectiveAttribute("action")) == "flyout" then
                self:SetAttribute("type", "click")

                return "LeftButton", "flyout"
            end

            return "LeftButton"
        end
    ]], [[
        if message == "flyout" then
            self:SetAttribute("type", "action")
        end
    ]])

    button.bind = bind
    button:UpdateOverrideBindings()
end

function ActionButtons:SetShowGrid(show, reason, force)
    self:ForAll("SetShowGridInsecure", show, reason, force)
end

function ActionButtons:SetShowSpellGlows(enable)
    local f = ActionBarActionEventsFrame

    if enable then
        if not f:IsEventRegistered("SPELL_ACTIVATION_OVERLAY_GLOW_SHOW") then
            f:RegisterEvent("SPELL_ACTIVATION_OVERLAY_GLOW_SHOW")
            f:RegisterEvent("SPELL_ACTIVATION_OVERLAY_GLOW_HIDE")
        end
    else
        if f:IsEventRegistered("SPELL_ACTIVATION_OVERLAY_GLOW_SHOW") then
            f:UnregisterEvent("SPELL_ACTIVATION_OVERLAY_GLOW_SHOW")
            f:UnregisterEvent("SPELL_ACTIVATION_OVERLAY_GLOW_HIDE")
        end
    end
end

function ActionButtons:SetShowSpellAnimations(enable)
    local f = ActionBarActionEventsFrame

    if enable then
        if not f:IsEventRegistered("UNIT_SPELLCAST_SENT") then
            f:RegisterEvent("UNIT_SPELLCAST_SENT")
            f:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_START", "player")
            f:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_STOP", "player")
            f:RegisterUnitEvent("UNIT_SPELLCAST_EMPOWER_START", "player")
            f:RegisterUnitEvent("UNIT_SPELLCAST_EMPOWER_STOP", "player")
            f:RegisterUnitEvent("UNIT_SPELLCAST_FAILED", "player")
            f:RegisterUnitEvent("UNIT_SPELLCAST_INTERRUPTED", "player")
            f:RegisterUnitEvent("UNIT_SPELLCAST_RETICLE_CLEAR", "player")
            f:RegisterUnitEvent("UNIT_SPELLCAST_RETICLE_TARGET", "player")
            f:RegisterUnitEvent("UNIT_SPELLCAST_START", "player")
            f:RegisterUnitEvent("UNIT_SPELLCAST_STOP", "player")
            f:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
        end
    else
        if f:IsEventRegistered("UNIT_SPELLCAST_SENT") then
            f:UnregisterEvent("UNIT_SPELLCAST_SENT")
            f:UnregisterEvent("UNIT_SPELLCAST_CHANNEL_START")
            f:UnregisterEvent("UNIT_SPELLCAST_CHANNEL_STOP")
            f:UnregisterEvent("UNIT_SPELLCAST_EMPOWER_START")
            f:UnregisterEvent("UNIT_SPELLCAST_EMPOWER_STOP")
            f:UnregisterEvent("UNIT_SPELLCAST_FAILED")
            f:UnregisterEvent("UNIT_SPELLCAST_INTERRUPTED")
            f:UnregisterEvent("UNIT_SPELLCAST_RETICLE_CLEAR")
            f:UnregisterEvent("UNIT_SPELLCAST_RETICLE_TARGET")
            f:UnregisterEvent("UNIT_SPELLCAST_START")
            f:UnregisterEvent("UNIT_SPELLCAST_STOP")
            f:UnregisterEvent("UNIT_SPELLCAST_SUCCEEDED")
        end
    end
end

function ActionButtons:ForAll(method, ...)
    for button in pairs(self.buttons) do
        button[method](button, ...)
    end
end

function ActionButtons:ForActionSlot(slot, method, ...)
    for button, action in pairs(self.buttons) do
        if action == slot then
            button[method](button, ...)
        end
    end
end

function ActionButtons:GetAll()
    return pairs(self.buttons)
end

Addon.ActionButtons = ActionButtons
