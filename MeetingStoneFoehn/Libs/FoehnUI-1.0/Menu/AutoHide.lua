local UI = LibStub('FoehnUI-1.0')

local GetTime, InCombatLockdown, GetBindingKey = GetTime, InCombatLockdown, GetBindingKey

local AutoHide = UI:NewClass('AutoHideController', 'Frame')

local DEFAULT_DELAY = 1.5
local HOVER_CHECK_INTERVAL = 0.5

local controllers = {}

local keyCatcher = CreateFrame('Frame', nil, UIParent)
keyCatcher:Hide()

local function SetPassKeys(flag)
    if InCombatLockdown() then
        return false
    end
    keyCatcher:SetPropagateKeyboardInput(flag)
    return true
end

local function RestorePassKeys()
    SetPassKeys(true)
end

RestorePassKeys()
keyCatcher:RegisterEvent('PLAYER_REGEN_DISABLED')
keyCatcher:RegisterEvent('PLAYER_REGEN_ENABLED')
keyCatcher:SetScript('OnEvent', RestorePassKeys)

local function IsGameMenuKey(key)
    if key == nil then
        return false
    end
    local key1, key2 = GetBindingKey('TOGGLEGAMEMENU')
    return key == key1 or key == key2
end

local function CloseShownMenus()
    local closed = false
    for controller in pairs(controllers) do
        if controller:IsVisible() then
            controller:CloseMenu()
            closed = true
        end
    end
    return closed
end

keyCatcher:SetScript('OnKeyDown', function(self, key)
    if not IsGameMenuKey(key) or not CloseShownMenus() then
        return
    end
    self:Hide()
    if SetPassKeys(false) then
        C_Timer.After(0, RestorePassKeys)
    end
end)

function AutoHide:Constructor()
    self.delay = DEFAULT_DELAY
    self.nextHoverCheck = 0
    controllers[self] = true
    self:SetScript('OnShow', self.OnShow)
    self:SetScript('OnHide', self.OnHide)
    self:SetScript('OnUpdate', self.OnUpdate)
end

function AutoHide:SetAutoHideDelay(delay)
    self.delay = delay or DEFAULT_DELAY
end

function AutoHide:GetAutoHideDelay()
    return self.delay
end

function AutoHide:GetOwner()
    return self:GetParent():GetOwner()
end

function AutoHide:IsMenuOver()
    return self:GetParent():IsMouseOver()
end

function AutoHide:CloseMenu()
    self.deadline = nil
    self:GetParent():Hide()
end

function AutoHide:OnShow()
    self.deadline = nil
    self.nextHoverCheck = 0
    if not keyCatcher:GetPropagateKeyboardInput() then
        SetPassKeys(true)
    end
    if keyCatcher:GetPropagateKeyboardInput() then
        keyCatcher:Show()
    end
end

function AutoHide:OnHide()
    self.deadline = nil
    for controller in pairs(controllers) do
        if controller:IsVisible() then
            return
        end
    end
    keyCatcher:Hide()
end

function AutoHide:OnUpdate()
    local owner = self:GetOwner()
    if not owner or not owner:IsVisible() or self:Fire('OnUpdateCheck') then
        return self:CloseMenu()
    end
    local now = GetTime()
    if self.deadline and now >= self.deadline then
        return self:CloseMenu()
    end
    if now < self.nextHoverCheck then
        return
    end
    self.nextHoverCheck = now + HOVER_CHECK_INTERVAL
    if owner:IsMouseOver() or self:IsMenuOver() then
        self.deadline = nil
    elseif not self.deadline then
        self.deadline = now + self.delay
    end
end
