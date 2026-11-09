local AF = select(2, ...)
local L = AF.L

local ceil, max = math.ceil, math.max
local strgsub, strfind = string.gsub, string.find

local parent, mover
local popups = {}

local MAX_POPUPS = 5
local DEFAULT_WIDTH = 227
local DEFAULT_OFFSET = 10
local DEFAULT_NOTIFICATION_TIMEOUT = 10
local DEFAULT_PROGRESS_TIMEOUT = 5

local DEFAULT_SETTINGS = {
    position = {"BOTTOMLEFT", 1, 420},
    orientation = "bottom_to_top"
}

local notificationPool, confirmPool, progressPool

local function CreateParent()
    parent = CreateFrame("Frame", "AFPopupParent", AF.UIParent)
    AF.SetSize(parent, DEFAULT_WIDTH, 60)
    AF.SetPoint(parent, "BOTTOMLEFT", 0, 420)
    parent:SetFrameStrata("DIALOG")
    parent:SetFrameLevel(1000)
    parent:SetClampedToScreen(true)

    function parent:UpdatePixels()
        AF.ReSize(parent)
    end

    AF.AddToPixelUpdater_Auto(parent)
end

local function ShowPopups(stopMoving, reparent)
    if not parent then return end

    for i, p in ipairs(popups) do
        if reparent then
            p:SetParent(parent)
            p:UpdatePixels()
        end

        if stopMoving then
            p:StopMoving()
        end

        if i <= MAX_POPUPS and not popups[i]:IsShown() then
            popups[i]:FadeIn()
        end

        local point, relativePoint, offset
        if parent.orientation == "bottom_to_top" then
            point, relativePoint = "BOTTOMLEFT", "TOPLEFT"
            offset = DEFAULT_OFFSET
        else
            point, relativePoint = "TOPLEFT", "BOTTOMLEFT"
            offset = -DEFAULT_OFFSET
        end

        AF.ClearPoints(popups[i])
        if i == 1 then
            AF.SetPoint(popups[i], point)
        else
            AF.SetPoint(popups[i], point, popups[i - 1], relativePoint, 0, offset)
        end
    end
end

local hidingQueue = {}

local hidingHandler = CreateFrame("Frame")
hidingHandler:Hide()
hidingHandler:SetScript("OnUpdate", function()
    if hidingQueue[1] then
        if not hidingHandler.isProcessing then
            hidingHandler.isProcessing = true
            hidingQueue[1]:FadeOut()
        end
    else
        hidingHandler:Hide()
        hidingHandler.isProcessing = nil
    end
end)

local function HandleNext()
    ShowPopups()
    hidingQueue[1].isInQueue = nil
    tremove(hidingQueue, 1)
    hidingHandler.isProcessing = nil
end

local function AddToHidingQueue(p)
    if p.isInQueue then return end 
    p.isInQueue = true
    tinsert(hidingQueue, p)
    hidingHandler:Show()
end

local function WipeHidingQueue()
    for _, p in ipairs(hidingQueue) do
        p.isInQueue = nil
    end
    wipe(hidingQueue)
end

local function OnPopupShow(p)
    RunNextFrame(function()
        p.text:SetText(p.msg)
    end)

    if p.sound then
        PlaySoundFile(p.sound, "Master")
    else
        AF.PlaySound("pop")
    end

    if p.icon then
        p.iconTex:SetTexture(strgsub(p.icon, "^!", ""))

        if type(p.icon) == "number" then
            AF.ApplyDefaultTexCoord(p.iconTex) 
        else
            AF.ClearTexCoord(p.iconTex)
        end

        if strfind(p.icon, "^!") then
            AF.Show(p.iconTex)
        else
            AF.Show(p.iconTex, p.iconBGTex)
        end
        AF.SetPoint(p.text, "LEFT", p._textLeftX + 7 + 32, p._textLeftY)
    else
        AF.Hide(p.iconTex, p.iconBGTex)
        AF.SetPoint(p.text, "LEFT", p._textLeftX, p._textLeftY)
    end
end

local function OnPopupHide(p)
    for i = p.index + 1, #popups do
        popups[i].index = popups[i].index - 1
    end
    tremove(popups, p.index)

    if #popups == 0 then
        WipeHidingQueue()
    else
        local hooked
        for i = p.index, MAX_POPUPS do
            if not popups[i] then break end

            if not hooked then
                hooked = true
                popups[i]:SetOnMoveFinished(HandleNext)
            else
                popups[i]:SetOnMoveFinished()
            end
            popups[i]:Move(ceil(p:GetHeight()) + DEFAULT_OFFSET)
        end

        if not hooked then
            HandleNext()
        end
    end

    p.text:SetText("")

    p.index = nil
    p.sound = nil
end

local function CreateAnimation(p)
    AF.CreateFadeInOutAnimation(p)

    local move_ag = p:CreateAnimationGroup()
    local move_a = move_ag:CreateAnimation("Translation")
    move_a:SetDuration(0.25)

    function p:Move(offset)
        if not p:IsShown() then p:FadeIn() end
        if not move_ag:IsPlaying() then
            if parent.orientation == "bottom_to_top" then
                move_a:SetOffset(0, -offset)
            else
                move_a:SetOffset(0, offset)
            end
            move_ag:Play()
        end
    end

    function p:SetOnMoveFinished(script)
        move_ag:SetScript("OnFinished", script)
    end

    function p:StopMoving()
        if move_ag:IsPlaying() then
            move_ag:Finish()
        end
    end
end

local function CreateIcon(p)
    local iconTex = AF.CreateTexture(p, nil, nil, "OVERLAY")
    p.iconTex = iconTex
    iconTex:Hide()
    AF.SetSize(iconTex, 32, 32)
    AF.SetPoint(iconTex, "LEFT", 7, p._textLeftY)

    local iconBGTex = AF.CreateTexture(p, nil, "black", "BORDER")
    p.iconBGTex = iconBGTex
    iconBGTex:Hide()
    AF.SetOnePixelOutside(iconBGTex, iconTex)
end

local npCreationFn = function()
    local p = AF.CreateBorderedFrame(parent)
    p:Hide()

    AF.ShowNormalGlow(p, "shadow", 2)

    CreateAnimation(p)
    p:EnableMouse(true)

    local text = AF.CreateFontString(p)
    p.text = text
    p._textLeftX = 7
    p._textLeftY = 2
    AF.SetPoint(p.text, "RIGHT", -7, 2)
    text:SetWordWrap(true)
    text:SetSpacing(3)

    CreateIcon(p)

    local timerBar = CreateFrame("StatusBar", nil, p)
    p.timerBar = timerBar
    timerBar:SetStatusBarTexture(AF.GetPlainTexture())
    timerBar:SetStatusBarColor(AF.GetColorRGB("accent"))
    AF.SetPoint(timerBar, "BOTTOMLEFT", 1, 1)
    AF.SetPoint(timerBar, "BOTTOMRIGHT", -1, 1)
    AF.SetHeight(timerBar, 1)

    p:SetOnMouseUp(function(_, button)
        if button == "LeftButton" then
            if p.onClick then p:onClick(button, unpack(p.onClickArgs)) end
        end

        if p.timer then
            p.timer:Cancel()
            p.timer = nil
        end
        AddToHidingQueue(p)
    end)

    p:SetOnHide(function()
        OnPopupHide(p)
        notificationPool:Release(p)
    end)

    p:SetOnUpdate(function()
        p:SetHeight(ceil(p.text:GetHeight()) + 30)
    end)

    function p:SetTimeout(timeout)
        p:SetOnShow(function()
            OnPopupShow(p)
            p.timer = C_Timer.NewTimer(timeout, function()
                p.timer = nil
                AddToHidingQueue(p)
            end)
            timerBar:SetMinMaxValues(0, timeout)
            timerBar:SetValue(timeout)
            timerBar:SetScript("OnUpdate", function(self, elapsed)
                timeout = max(0, timeout - elapsed)
                timerBar:SetValue(timeout)
            end)
        end)
    end

    function p:UpdatePixels()
        AF.ReSize(p)
        AF.RePoint(p)
        AF.ReBorder(p)
        AF.ReSize(timerBar)
        AF.RePoint(timerBar)
    end

    return p
end
notificationPool = CreateObjectPool(npCreationFn)

local cpCreationFn = function()
    local p = AF.CreateBorderedFrame(parent)
    p:Hide()

    AF.ShowNormalGlow(p, "shadow", 2)

    CreateAnimation(p)
    p:EnableMouse(true)

    local text = AF.CreateFontString(p)
    p.text = text
    p._textLeftX = 7
    p._textLeftY = 5
    AF.SetPoint(p.text, "RIGHT", -7, 5)
    text:SetWordWrap(true)
    text:SetSpacing(3)

    CreateIcon(p)

    local no = AF.CreateIconButton(p, AF.GetIcon("Fluent_Color_No"), 16, 16, 1, "gray", "white")
    p.no = no
    AF.SetPoint(no, "BOTTOMRIGHT")
    no:SetOnClick(function()
        if p.onCancel then p.onCancel() end
        AddToHidingQueue(p)
    end)

    local yes = AF.CreateIconButton(p, AF.GetIcon("Fluent_Color_Yes"), 16, 16, 1, "gray", "white")
    p.yes = yes
    AF.SetPoint(yes, "BOTTOMRIGHT", no, "BOTTOMLEFT", -2, 0)
    yes:SetOnClick(function()
        if p.onConfirm then p.onConfirm() end
        AddToHidingQueue(p)
    end)

    local ok = AF.CreateIconButton(p, AF.GetIcon("Fluent_Color_Yes"), 16, 16, 1, "gray", "white")
    p.ok = ok
    AF.SetPoint(ok, "BOTTOMRIGHT", -1, 0)
    ok:SetOnClick(function()
        if p.onConfirm then p.onConfirm() end
        AddToHidingQueue(p)
    end)

    p:SetOnShow(function()
        OnPopupShow(p)
        if p.onCancel == false then
            p.yes:Hide()
            p.no:Hide()
            p.ok:Show()
        else
            p.yes:Show()
            p.no:Show()
            p.ok:Hide()
        end
    end)

    p:SetOnHide(function()
        OnPopupHide(p)
        confirmPool:Release(p)
    end)

    p:SetOnUpdate(function()
        p:SetHeight(ceil(p.text:GetHeight()) + 35)
    end)

    p:SetOnMouseUp(function(_, button)
        if button == "LeftButton" and p.onClick then p:onClick(button, unpack(p.onClickArgs)) end
    end)


    return p
end
confirmPool = CreateObjectPool(cpCreationFn)

local ppCreationFn = function()
    local p = AF.CreateBorderedFrame(parent)
    p:Hide()

    AF.ShowNormalGlow(p, "shadow", 2)

    CreateAnimation(p)
    p:EnableMouse(true)

    local text = AF.CreateFontString(p)
    p.text = text
    p._textLeftX = 7
    p._textLeftY = 4
    AF.SetPoint(p.text, "RIGHT", -7, 4)
    text:SetWordWrap(true)
    text:SetSpacing(3)

    CreateIcon(p)

    local bar = AF.CreateBlizzardStatusBar(p, nil, nil, 5, 5, "accent", nil, "percentage")
    p.bar = bar
    AF.SetPoint(bar, "BOTTOMLEFT")
    AF.SetPoint(bar, "BOTTOMRIGHT")

    AF.ClearPoints(bar.progressText)
    AF.SetPoint(bar.progressText, "BOTTOMRIGHT", -2, 2)
    bar.progressText:SetFontObject("AF_FONT_SMALL")

    p.callback = function(value)
            p.bar:SetSmoothedValue(value)
        if value >= bar.maxValue then
            if p:IsShown() then
                C_Timer.After(DEFAULT_PROGRESS_TIMEOUT, function()
                    AddToHidingQueue(p)
                end)
            end
        end
    end

    p:SetOnShow(function()
        OnPopupShow(p)
        if bar:GetValue() >= bar.maxValue then
            C_Timer.After(DEFAULT_PROGRESS_TIMEOUT, function()
                AddToHidingQueue(p)
            end)
        end
    end)

    p:SetOnHide(function()
        OnPopupHide(p)
        progressPool:Release(p)
    end)

    p:SetOnUpdate(function()
        p:SetHeight(ceil(p.text:GetHeight()) + 30)
    end)

    p:SetOnMouseUp(function(_, button)
        if button == "LeftButton" and p.onClick then p:onClick(button, unpack(p.onClickArgs)) end
    end)

    return p
end
progressPool = CreateObjectPool(ppCreationFn)

function AF.ShowNotificationPopup(text, timeout, icon, sound, width, justify, onClick, ...)
    local p = notificationPool:Acquire()
    AF.SetWidth(p, width or DEFAULT_WIDTH)
    p:SetTimeout(timeout or DEFAULT_NOTIFICATION_TIMEOUT)
    p.text:SetJustifyH(justify or "CENTER")

    p.msg = text
    p.icon = icon
    p.sound = sound
    p.onClick = onClick
    p.onClickArgs = {...}

    tinsert(popups, p)
    p.index = #popups
    ShowPopups(true)
end

function AF.ShowConfirmPopup(text, onConfirm, onCancel, icon, sound, width, justify, onClick, ...)
    local p = confirmPool:Acquire()
    AF.SetWidth(p, width or DEFAULT_WIDTH)
    p.text:SetJustifyH(justify or "CENTER")

    p.msg = text
    p.onConfirm = onConfirm
    p.onCancel = onCancel
    p.icon = icon
    p.sound = sound
    p.onClick = onClick
    p.onClickArgs = {...}

    tinsert(popups, p)
    p.index = #popups
    ShowPopups(true)
end

function AF.ShowProgressPopup(text, maxValue, icon, sound, width, justify, onClick, ...)
    local p = progressPool:Acquire()
    AF.SetWidth(p, width or DEFAULT_WIDTH)
    p.text:SetJustifyH(justify or "CENTER")
    p.bar:SetMinMaxSmoothedValue(0, maxValue)
    p.bar:SetBarValue(0)

    p.msg = text
    p.icon = icon
    p.sound = sound
    p.onClick = onClick
    p.onClickArgs = {...}

    tinsert(popups, p)
    p.index = #popups
    ShowPopups(true)

    return p.callback
end

function AF.SetupPopups(config)
    if not parent then
        CreateParent()
        AF.CreateMover(parent, L["Popups"], L["Popups"], AFConfig.popups.position)
    end

    assert(type(config) == "table", "AF.SetupPopups: config must be a table")
    AFConfig.popups.position = config.position or DEFAULT_SETTINGS.position
    AFConfig.popups.orientation = config.orientation or DEFAULT_SETTINGS.orientation

    AF.LoadPosition(parent, AFConfig.popups.position)
    parent.orientation = AFConfig.popups.orientation

    ShowPopups(true, true)
end