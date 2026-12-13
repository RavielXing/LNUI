-- 菜单的自动收起，挂在菜单上当子框（New(菜单)）：
--   * 菜单的主人（打开它的按钮）不显示了，马上收；业务另给的条件（OnUpdateCheck回调返回真）成立，也马上收；
--   * 鼠标离开菜单和主人后过一段时间（默认1.5秒）收，回到上面就不收；
--   * 菜单开着时按游戏菜单键（默认Esc）先收菜单，这一下不弹游戏菜单。
--
-- Esc怎么接：一个公用的接键框在有菜单开着时显示，用OnKeyDown看按键。接键框默认“放行”（按键照常传给游戏），
-- 只在Esc真收掉了菜单时临时改成“不放行”吃掉这一下，下一帧改回。SetPropagateKeyboardInput是受保护的，
-- 战斗中调不了，所以战斗中一律不改：菜单照收，Esc也照常传给游戏。静止态始终是放行，接键框显示着也不会吞键盘。
local UI = LibStub('FoehnUI-1.0')

local GetTime, InCombatLockdown, GetBindingKey = GetTime, InCombatLockdown, GetBindingKey

local AutoHide = UI:NewClass('AutoHideController', 'Frame')

local DEFAULT_DELAY = 1.5
-- 看鼠标在不在上面的间隔，不用每帧看。
local HOVER_CHECK_INTERVAL = 0.5

local controllers = {}

local keyCatcher = CreateFrame('Frame', nil, UIParent)
keyCatcher:Hide()

-- 战斗中改不了，返回false。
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

-- 加载时摆好放行；战斗中/reload的话等脱战补，进战斗前一刻也补一次。
RestorePassKeys()
keyCatcher:RegisterEvent('PLAYER_REGEN_DISABLED')
keyCatcher:RegisterEvent('PLAYER_REGEN_ENABLED')
keyCatcher:SetScript('OnEvent', RestorePassKeys)

-- 两个键都认；没绑键时GetBindingKey返回nil，别让nil跟nil相等把所有键都当成菜单键。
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
        -- 正在淡出的菜单已经在收了，这一下Esc不算它的。
        if controller:IsVisible() and not controller:GetParent().closing then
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

-- 菜单有自己的收起（DropMenu:Collapse，带过渡）就走它。
function AutoHide:CloseMenu()
    self.deadline = nil
    local menu = self:GetParent()
    if menu.Collapse then
        menu:Collapse()
    else
        menu:Hide()
    end
end

-- 自己是菜单的子框、自己从不Hide，所以显隐跟着菜单走：菜单一显示这里就进OnShow。
function AutoHide:OnShow()
    self.deadline = nil
    self.nextHoverCheck = 0
    -- 放行没设上（只会是战斗中）就不接Esc，宁可不接也别吞键盘。
    if not keyCatcher:GetPropagateKeyboardInput() then
        SetPassKeys(true)
    end
    if keyCatcher:GetPropagateKeyboardInput() then
        keyCatcher:Show()
    end
end

-- 菜单被别的路径关掉也要清倒计时，不然残留的到点会把下一次打开的菜单关掉。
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
    -- 菜单正在淡出（已经在收了），不用再判。
    if self:GetParent().closing then
        return
    end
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
