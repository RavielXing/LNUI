-- 短过渡（展开/收起）：悬浮窗摘要、右侧面板、菜单共用。
-- 一个补间就是挂在宿主上的一个小框，只在过渡的那零点几秒挂OnUpdate，到头立刻摘掉；每帧只做算术和调一次step，不建表、不建闭包。
-- 进度统一是0到1（0收起、1展开），step(主人, 进度)按进度摆样子，done(主人, 终点)在落到终点时调一次。
-- 半路反向从当前进度接着走，时间按剩下的距离折算；同方向重复调不重来。
-- 开关、拖窗口、改尺寸都由本库判：关着、正在拖、正在拉尺寸时一律当场落到终点（瞬变）。开关由插件按自己的设置告诉本库。
local UI = LibStub('FoehnUI-1.0')

local pairs, InCombatLockdown = pairs, InCombatLockdown

-- 插件没告诉之前按关着算：存档还没读进来时不动画。
UI.animationsEnabled = UI.animationsEnabled or false
-- 正在拖的框（没在拖是false）。
UI.moving = UI.moving or false

-- 正在跑的补间，关开关、开始拖窗口时要一起落到终点。
local running = {}

-- 先快后慢（三次方缓出），结尾慢慢停住，没有回弹。
local function EaseOut(x)
    local r = 1 - x
    return 1 - r * r * r
end

local Tween = {}

local function OnFrame(self, elapsed)
    local time = self.time + elapsed
    self.time = time
    if time >= self.duration then
        return self:Finish()
    end
    local value = self.from + (self.to - self.from) * EaseOut(time / self.duration)
    self.value = value
    self.step(self.owner, value)
end

local function Halt(self)
    if self.running then
        self.running = false
        running[self] = nil
        self:SetScript('OnUpdate', nil)
    end
end

-- 宿主被藏（比如父框关了）时OnUpdate就停了，别停在半路：直接落到终点。
local function OnDriverHide(self)
    if self.running then
        self:Finish()
    end
end

-- 落到终点：停掉OnUpdate，按终点摆一次，再调done。
function Tween:Finish()
    Halt(self)
    local to = self.to
    self.value = to
    self.step(self.owner, to)
    if self.done then
        self.done(self.owner, to)
    end
end

-- 不动画，直接到to（照样调done）。
function Tween:Jump(to)
    self.to = to
    self:Finish()
end

-- 只改当前进度、按它摆一次，不调done（开之前先摆成“收着”的样子用）。
function Tween:Set(value)
    Halt(self)
    self.from, self.to, self.value = value, value, value
    self.step(self.owner, value)
end

-- 往to走，full是从0走满到1要的秒数。能不能动画由UI:CanAnimate判，不能就当场到；
-- 宿主看不见（父框关着）时OnUpdate不跑，也当场到。
function Tween:Run(to, full)
    if self.running and self.to == to then
        return
    end
    local distance = to - self.value
    if distance < 0 then
        distance = -distance
    end
    if distance <= 0 or not self.host:IsVisible() or not UI:CanAnimate() then
        return self:Jump(to)
    end
    self.from, self.to, self.time = self.value, to, 0
    self.duration = full * distance
    if not self.running then
        self.running = true
        running[self] = true
        self:SetScript('OnUpdate', OnFrame)
    end
end

function Tween:GetValue()
    return self.value
end

-- host：要动的框（补间挂在它下面，它藏了补间就落到终点）；owner：step/done收到的第一个参数，不给就是host。
-- value是一开始的进度。
function UI:NewTween(host, owner, step, done, value)
    local tween = CreateFrame('Frame', nil, host)
    for key, fn in pairs(Tween) do
        tween[key] = fn
    end
    tween.host, tween.owner, tween.step, tween.done = host, owner or host, step, done
    value = value or 0
    tween.value, tween.from, tween.to, tween.time, tween.duration = value, value, value, 0, 0
    tween.running = false
    tween:SetScript('OnHide', OnDriverHide)
    return tween
end

function UI:SetAnimationsEnabled(enabled)
    self.animationsEnabled = enabled and true or false
    if not self.animationsEnabled then
        self:FinishTweens()
    end
end

-- 关着、拖窗口、拉尺寸时不动画。（战斗中受保护的框在SetSlideShown里另走一条路，进战斗时正在跑的全部落到终点。）
-- 拖着的框中途被藏了可能收不到OnDragStop，所以“在拖”只认那个框还看得见的时候，免得一直卡在不动画。
function UI:CanAnimate()
    local mover = self.moving
    if not self.animationsEnabled or self.sizing or (mover and mover:IsVisible()) then
        return false
    end
    return true
end

-- 正在跑的全部落到终点。先抄一份再逐个落：落的时候done里可能又起别的补间，别边遍历边往running里加。
local finishing = {}
function UI:FinishTweens()
    local count = 0
    for tween in pairs(running) do
        count = count + 1
        finishing[count] = tween
    end
    for i = 1, count do
        local tween = finishing[i]
        finishing[i] = nil
        if tween.running then
            tween:Finish()
        end
    end
end

-- 进战斗前一刻把正在跑的落到终点：受保护的框战斗中挪锚点会被拦，别每帧去碰。
local combatWatcher = UI.tweenCombatWatcher or CreateFrame('Frame')
UI.tweenCombatWatcher = combatWatcher
combatWatcher:RegisterEvent('PLAYER_REGEN_DISABLED')
combatWatcher:SetScript('OnEvent', function()
    UI:FinishTweens()
end)

-- 拖窗口：按下开始拖时把正在跑的落到终点，拖着的时候不起新的。frame是被拖的框。
function UI:BeginMoving(frame)
    self.moving = frame
    self:FinishTweens()
end

function UI:EndMoving()
    self.moving = false
end

-- 右侧面板：从贴边处往外滑一小段、同时淡入；收起反向，到头再Hide。
-- 面板只认第一个锚点（右侧面板都是单锚点贴在主窗右边），开的时候记下来，过渡里按它加偏移，到头回到原锚点。
-- 挂在上方往下展开的面板（EnableSlide第二参true）改走纵向：从锚点上方16处落下来。
local SLIDE_DISTANCE = 16
local SLIDE_OPEN_TIME = 0.22
local SLIDE_CLOSE_TIME = 0.16

local function StepSlide(frame, value)
    frame:SetAlpha(value)
    frame:ClearAllPoints()
    local offset = SLIDE_DISTANCE * (1 - value)
    if frame.slideVertical then
        frame:SetPoint(frame.slidePoint, frame.slideRelative, frame.slideRelativePoint,
            frame.slideX, frame.slideY + offset)
    else
        frame:SetPoint(frame.slidePoint, frame.slideRelative, frame.slideRelativePoint,
            frame.slideX - offset, frame.slideY)
    end
end

local function DoneSlide(frame, value)
    if value <= 0 then
        frame:Hide()
        StepSlide(frame, 1)
    end
end

-- 关闭按钮（UIPanelCloseButton）问的回调：自己收，返回false让它别再HideUIPanel。
local function SlideCloseCallback(closeButton)
    UI:SetSlideShown(closeButton:GetParent(), false)
    return false
end

local function GetSlideTween(frame)
    local tween = frame.slideTween
    if not tween then
        local point, relative, relativePoint, x, y = frame:GetPoint(1)
        frame.slidePoint, frame.slideRelative, frame.slideRelativePoint = point, relative, relativePoint
        frame.slideX, frame.slideY = x or 0, y or 0
        tween = UI:NewTween(frame, frame, StepSlide, DoneSlide, frame:IsShown() and 1 or 0)
        frame.slideTween = tween
        frame.onCloseCallback = SlideCloseCallback
    end
    return tween
end

-- 面板“开着”：显示着而且不是正在收。
function UI:IsSlideShown(frame)
    if not frame:IsShown() then
        return false
    end
    local tween = frame.slideTween
    return not (tween and tween.running and tween.to == 0)
end

-- 右侧面板的显隐都走这里（三个面板共用）。关闭按钮建好后调一次EnableSlide，点叉也走这里。
function UI:SetSlideShown(frame, shown)
    -- 战斗中受保护的框挪不了也藏不了：跟以前一样只调一次显隐（要拦就拦这一次），锚点、透明度都不碰。
    if InCombatLockdown() and frame:IsProtected() then
        frame:SetShown(shown)
        return
    end
    local tween = GetSlideTween(frame)
    -- 别处直接Show/Hide过（比如面板重建后照原样开着）：没在过渡时，进度按现在显不显示对上。
    if not tween.running then
        local now = frame:IsShown() and 1 or 0
        if tween.value ~= now then
            tween:Set(now)
        end
    end
    if shown then
        if not frame:IsShown() then
            tween:Set(0)
            frame:Show()
        end
        tween:Run(1, SLIDE_OPEN_TIME)
    elseif frame:IsShown() then
        tween:Run(0, SLIDE_CLOSE_TIME)
    end
end

-- 面板建好、锚点定好以后调：记下锚点，关闭按钮改走SetSlideShown。
-- vertical为真：纵向从上往下展开（按钮下面挂的弹出窗）；不给就是右侧面板那种横向滑。
function UI:EnableSlide(frame, vertical)
    frame.slideVertical = vertical and true or nil
    GetSlideTween(frame)
end
