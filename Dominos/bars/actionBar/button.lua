local _, Addon = ...
local ActionButton = {}

local function GetActionButtonCommand(id)

    if id <= 0 then
        return

    elseif id <= 12 then
        return "ACTIONBUTTON" .. id

    elseif id <= 24 then
        return

    elseif id <= 36 then
        return "MULTIACTIONBAR3BUTTON" .. (id - 24)

    elseif id <= 48 then
        return "MULTIACTIONBAR4BUTTON" .. (id - 36)

    elseif id <= 60 then
        return "MULTIACTIONBAR2BUTTON" .. (id - 48)

    elseif id <= 72 then
        return "MULTIACTIONBAR1BUTTON" .. (id - 60)

    elseif id <= 132 then
        return

    elseif id <= 144 then
        return "MULTIACTIONBAR5BUTTON" .. (id - 132)

    elseif id <= 156 then
        return "MULTIACTIONBAR6BUTTON" .. (id - 144)

    elseif id <= 168 then
        return "MULTIACTIONBAR7BUTTON" .. (id - 156)
    end
end

function ActionButton:OnCreate(id)

    self:SetAttributeNoHandler("action", 0)
    self:SetAttributeNoHandler("commandName", GetActionButtonCommand(id) or ("CLICK %s:HOTKEY"):format(self:GetName()))
    self:SetAttributeNoHandler("showgrid", 0)
    self:SetAttributeNoHandler("useparent-checkfocuscast", true)
    self:SetAttributeNoHandler("useparent-checkmouseovercast", true)
    self:SetAttributeNoHandler("useparent-checkselfcast", true)

    self:EnableMouseWheel()
    self:RegisterForClicks("AnyUp", "AnyDown")

    self:SetAttributeNoHandler('_childupdate-state', [[
        local id = self:GetAttribute('action-' .. message) or self:GetAttribute('action-base')

        if self:GetAttribute('action') ~= id then
            self:SetAttribute('action', id)

            local show = (self:GetAttribute("showgrid") > 0 or HasAction(id))
                and not self:GetAttribute("statehidden")

            if show then
                self:Show(true)
            else
                self:Hide(true)
            end
        end
    ]])

    self:SetAttributeNoHandler('_childupdate-overrideoffset', [[
        local index = self:GetAttribute('index')
        local id = 0

        if index <= PageLength then
            id = index + message
        end

        self:SetAttribute('action-override', id)
    ]])

    self:SetAttributeNoHandler("SetShowGrid", [[
        local show, reason, force = ...
        local value = self:GetAttribute("showgrid")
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

            local show = (value > 0 or HasAction(self:GetAttribute("action")))
                and not self:GetAttribute("statehidden")

            if show then
                self:Show(true)
            else
                self:Hide(true)
            end
        end
    ]])

    Addon.BindableButton:AddQuickBindingSupport(self)
end

function ActionButton:OnSlotChanged()
    local action = self:GetAttribute("action")

    local icon = GetActionTexture(action)
    if icon then
        self.icon:SetTexture(icon)
        self.icon:Show()
    else
        self.icon:Hide()
    end

    self:UpdateShown()
end

function ActionButton:UsesBlizzardBindings()
    return Addon:UsingBlizzardKeybindHandlers() and not self.isDominosButton
end

function ActionButton:UpdateOverrideBindings()
    if InCombatLockdown() or self:UsesBlizzardBindings() then return end

    if C_HouseEditor and C_HouseEditor.IsHouseEditorActive() then
        ClearOverrideBindings(self.bind)
    else
        self.bind:SetOverrideBindings(GetBindingKey(self:GetAttribute("commandName")))
    end
end

function ActionButton:UpdateShown()
    if InCombatLockdown() then return end

    self:SetShown(
        (self:GetAttribute("showgrid") > 0 or HasAction(self:GetAttribute("action")))
        and not self:GetAttribute("statehidden")
    )
end

function ActionButton:SetFlyoutDirectionInsecure(direction)
    if InCombatLockdown() then return end

    self:SetAttribute("flyoutDirection", direction)
end

function ActionButton:SetShowBindingText(show)
    local parent = (show and self) or Addon.ShadowUIParent

    if self.HotKey:GetParent() ~= parent then
        self.HotKey:SetParent(parent)
    end
end

function ActionButton:SetShowCooldowns(show)
    if show then
        if self.cooldown:GetParent() ~= self then
            self.cooldown:SetParent(self)

            if not Addon:IsGameType("standard", "forever") then
                ActionButton_UpdateCooldown(self)
            end
        end
    else
        self.cooldown:SetParent(Addon.ShadowUIParent)
    end
end

function ActionButton:SetShowCounts(show)
    self.Count:SetShown(show)
end

function ActionButton:SetShowEquippedItemBorders(show)
    local parent = (show and self) or Addon.ShadowUIParent

    if self.Border:GetParent() ~= parent then
        self.Border:SetParent(parent)
    end
end

function ActionButton:SetShowEmptyButtons(show, force)
    self:SetShowGridInsecure(show, Addon.ActionButtons.ShowGridReasons.SHOW_EMPTY_BUTTONS_PER_BAR, force)
end

function ActionButton:SetShowGridInsecure(show, reason, force)
    if InCombatLockdown() then return end

    if type(reason) ~= "number" then
        error("Usage: ActionButton:SetShowGridInsecure(show, reason, force?)", 2)
    end

    local value = self:GetAttribute("showgrid") or 0
    local prevValue = value

    if show then
        value = bit.bor(value, reason)
    else
        value = bit.band(value, bit.bnot(reason))
    end

    if (value ~= prevValue) or force then
        self:SetAttribute("showgrid", value)
        self:UpdateShown()
    end
end

function ActionButton:SetShowMacroText(show)
    self.Name:SetShown(show and true)
end

Addon.ActionButton = ActionButton
