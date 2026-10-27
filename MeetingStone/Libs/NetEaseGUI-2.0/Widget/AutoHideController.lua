
local WIDGET, VERSION = 'AutoHideController', 2

local GUI = LibStub('NetEaseGUI-2.0')
local AutoHideController = GUI:NewClass('AutoHideController', 'Frame', VERSION)
if not AutoHideController then
    return
end

LibStub('AceTimer-3.0'):Embed(AutoHideController)

AutoHideController._Objects = AutoHideController._Objects or {}
AutoHideController.ESCHandler = AutoHideController.ESCHandler or CreateFrame('Frame', nil, UIParent)
AutoHideController.ESCHandler:Hide()

local ESCHandler = AutoHideController.ESCHandler

-- 菜单开着时接管游戏菜单键（默认ESC），按它先把菜单收掉。
-- SetPropagateKeyboardInput是框上的持久属性，默认不放行；战斗锁定中插件调它会被拦下（报“界面行为失效”）。
-- 所以静止态一直放行，只有ESC确实收掉了菜单才翻成不放行吃掉这一下，下一帧翻回；战斗中不翻，这一键照样传给游戏。
-- 注意：框显示着时放行必须是开的，设不上就别显示，宁可不接管ESC也别把整个键盘吞掉。

local function SetPropagate(flag)
    -- 战斗中改不动，索性不调（调用本身就会报错）。
    if not ESCHandler.SetPropagateKeyboardInput or InCombatLockdown() then
        return false
    end
    ESCHandler:SetPropagateKeyboardInput(flag)
    return true
end

-- 方法不在就当放行：宿主框没这套接口时本来也不接管按键。
local function IsPropagating()
    if not ESCHandler.GetPropagateKeyboardInput then
        return true
    end
    return ESCHandler:GetPropagateKeyboardInput()
end

local function RestorePropagate()
    SetPropagate(true)
end

-- 加载时先摆好静止态，战斗中重载就等脱战再补。进战斗那一刻也补一次，保证打起来时框上是放行。
RestorePropagate()
ESCHandler:RegisterEvent('PLAYER_REGEN_DISABLED')
ESCHandler:RegisterEvent('PLAYER_REGEN_ENABLED')
ESCHandler:SetScript('OnEvent', RestorePropagate)

local function IsMenuKey(key)
    -- 没绑键时返回nil，直接比会把每个按键都判成菜单键；绑了两个键时两个都认。
    local key1, key2 = GetBindingKey('TOGGLEGAMEMENU')
    return key ~= nil and (key == key1 or key == key2)
end

local function CloseVisibleMenus()
    local found = false
    for object in pairs(AutoHideController._Objects) do
        if object:IsVisible() then
            object:OnTimer()
            found = true
        end
    end
    return found
end

ESCHandler:SetScript('OnKeyDown', function(self, key)
    if not IsMenuKey(key) or not CloseVisibleMenus() then
        -- 普通按键：静止态就是放行，一个接口都不用调。
        return
    end
    self:Hide()
    -- 吃掉这一下ESC（不弹游戏菜单）。战斗中改不了，就让它传给游戏。
    if SetPropagate(false) then
        C_Timer.After(0, RestorePropagate)
    end
end)

-- 菜单（父框）隐藏时触发，父框隐藏会把OnHide一并传给子框。
-- 控制器自己从不Hide，IsShown()恒为真，所以判还有没有菜单开着要用IsVisible()。
function AutoHideController:OnHide()
    -- 这两句不能省：菜单被别的路径关掉时没人清计时器，残留的那个到点会把下次打开的菜单关掉。
    self:CancelAllTimers()
    self.timer = nil

    for object in pairs(AutoHideController._Objects) do
        if object:IsVisible() then
            return
        end
    end
    ESCHandler:Hide()
end


function AutoHideController:Constructor()
    self:SetScript('OnUpdate', self.OnUpdate)
    self:SetScript('OnHide', self.OnHide)
    self:SetScript('OnShow', self.OnShow)
    self._Objects[self] = true
end

function AutoHideController:GetOwner()
    return self:GetParent():GetOwner()
end

function AutoHideController:IsOwnerVisible()
    return self:GetOwner() and self:GetOwner():IsVisible()
end

function AutoHideController:IsOwnerOver()
    return self:GetOwner() and self:GetOwner():IsMouseOver()
end

function AutoHideController:IsMenuOver()
    return self:GetParent():IsMouseOver()
end

function AutoHideController:OnUpdate(elapsed)
    if not self:IsOwnerVisible() or self:Fire('OnUpdateCheck') then
        return self:OnTimer()
    end
    
    self.updater = (self.updater or 0) - elapsed
    if self.updater > 0 then
        return
    end
    self.updater = 0.5

    if self:IsOwnerOver() or self:IsMenuOver() then
        self:CancelAllTimers()
        self.timer = nil
    elseif not self.timer then
        self.timer = self:ScheduleTimer('OnTimer', self:GetAutoHideDelay())
    end
end

function AutoHideController:OnTimer()
    self:GetParent():Hide()
    self:CancelAllTimers()
    self.timer = nil
end

function AutoHideController:OnShow()
    if not IsPropagating() then
        SetPropagate(true)
    end
    -- 见文件头：放行没设上（只可能是战斗中）就不接管ESC，别把键盘吞了。
    if IsPropagating() then
        ESCHandler:Show()
    end
end

function AutoHideController:SetAutoHideDelay(delay)
    self.autoHideDelay = delay
end

function AutoHideController:GetAutoHideDelay()
    return self.autoHideDelay or 1.5
end
