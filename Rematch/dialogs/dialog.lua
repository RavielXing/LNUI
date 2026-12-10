local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.dialog = RematchDialog
local dialogInfo = {}
local openDialog
local openLayout
local lastLayout
local refreshHappening
local applyLayout
rematch.events:Register(rematch.dialog,"PLAYER_LOGIN",function(self)
    self.InsetBg:SetPoint("BOTTOMRIGHT",-6,C.BOTTOMBAR_HEIGHT+6)
    self:Reset()
    self.CloseButton:SetScript("OnKeyDown",self.CloseButton.OnKeyDown)
    self.MinimizeButton:SetScript("OnClick",function(self,button)

        if self.nextDialog then
            local layout = rematch.dialog:GetOpenLayout()
            local tabsShown = rematch.dialog.Canvas.LayoutTabs:IsVisible()
            rematch.dialog:ShowDialog(self.nextDialog)

            if rematch.dialog:GetOpenLayout()~=layout then
                if tabsShown then
                    rematch.dialog.Canvas.LayoutTabs:GoToTab(layout)
                else
                    rematch.dialog:ChangeLayout(layout)
                end
            end
        end
    end)
end)

function rematch.dialog:OnMouseDown()
    self:StartMoving()
end

function rematch.dialog:OnMouseUp()
    self:StopMovingOrSizing()
end

function rematch.dialog:Register(name,info)
    assert(type(name)=="string","Dialog "..(name or "nil").." has an invalid name")
    assert(type(info)=="table","Dialog "..name.." has no info table")
    info.name = name
    dialogInfo[name] = info
    dialogInfo[name].hasPrompt = info.prompt and true

    if info.layout then
        assert(type(select(2,next(info.layout)))~="table","Default layout for "..name.." is a nested table. Meant to use layouts?")
        info.layouts= {Default = CopyTable(info.layout)}
        info.layout = nil
    end

    if info.layouts then
        for layoutName,layout in pairs(info.layouts) do
            for _,parentKey in ipairs(layout) do
                assert(self.Canvas[parentKey],"Dialog layout "..layoutName.." for "..name.." has an invalid control "..parentKey)
            end
        end
    end
end

function rematch.dialog:GetDialogInfo(dialog)

    if dialog then
        return dialogInfo[dialog]
    elseif self:IsVisible() then
        return dialogInfo[openDialog]
    end
end

function rematch.dialog:GetOpenDialog()
    return rematch.dialog:IsVisible() and openDialog
end

function rematch.dialog:GetOpenLayout()
    return rematch.dialog:IsVisible() and openLayout or "Default"
end

function rematch.dialog:GetSubject()

    if openDialog and rematch.dialog:IsVisible() and dialogInfo[openDialog] then
        return dialogInfo[openDialog].subject
    end
end

function rematch.dialog:HideDialog()

    if openDialog and rematch.dialog:IsVisible() then
        rematch.dialog.CancelButton:Click()
    else
        rematch.dialog:Hide()
    end
end

function rematch.dialog:ToggleDialog(name,subject,layoutTab)

    if openDialog==name and dialogInfo[name] and rematch.utils:AreSame(dialogInfo[name].subject,subject) then
        rematch.dialog:HideDialog()
    else
        rematch.dialog:ShowDialog(name,subject,layoutTab)
    end
end

function rematch.dialog:ShowDialog(name,subject,layoutTab)
    local info = dialogInfo[name]
    assert(info,"Dialog named "..(name or "nil").." doesn't exist.")
    if not info then return end
    rematch.utils:HideWidgets()
    rematch.dialog:Hide()
    openDialog = name
    lastLayout = nil
    info.subject = subject
    info.layoutTab = layoutTab or "Default"
    self.Title:SetText(info.title)
    local yoff = C.DIALOG_BOTTOM_MARGIN

    if info.hasPrompt then
        self.Prompt.Text:SetText(info.prompt)
        self.Prompt:Show()
        yoff = yoff + C.DIALOG_PROMPT_HEIGHT
    else
        self.Prompt:Hide()
    end

    self.Canvas:SetPoint("TOPLEFT",C.DIALOG_LEFT_MARGIN,-C.DIALOG_TOP_MARGIN)
    self.Canvas:SetPoint("BOTTOMRIGHT",-C.DIALOG_RIGHT_MARGIN,yoff)
    self.CancelButton.Text:SetText(info.cancel)
    self.CancelButton:SetShown(info.cancel and true)
    self.AcceptButton.Text:SetText(info.accept)
    self.AcceptButton:SetShown(info.accept and true)
    self.OtherButton.Text:SetText(info.other)
    self.OtherButton:SetShown(info.other and true)
    self.MinimizeButton:SetShown(type(info.minimize)=="table")

    if type(info.minimize)=="table" then
        self.MinimizeButton:SetIcon(info.minimize.nextState)
        self.MinimizeButton.nextDialog = info.minimize.nextDialog
    end

    self:ChangeLayout("Default",true)
    rematch.dialog:Show()

    if layoutTab and layoutTab~="Default" and self.Canvas.LayoutTabs:IsVisible() then
        self.Canvas.LayoutTabs:GoToTab(layoutTab)
    end
end

function rematch.dialog:ChangeLayout(layoutName,firstRun)
    local info = dialogInfo[openDialog]

    if info.layouts[layoutName] and (openLayout~=layoutName or firstRun) then
        applyLayout(self,layoutName)

        if info.refreshFunc then
            refreshHappening = true
            self:StartRefresh()
            info.refreshFunc(self.Canvas,info,info.subject,firstRun)
        end

        self:Resize()
    end
end

function rematch.dialog:SetTitle(text)
    self.Title:SetText(text)
end

function rematch.dialog:Reset()
    openDialog = nil
    openLayout = nil

    for _,child in pairs({self.Canvas:GetChildren()}) do
        child:Hide()

        if type(child.Reset)=="function" then
            child.Reset(child)
        end
    end

    self.MinimizeButton:Hide()
    self.MinimizeButton.nextDialog = nil
    self.AcceptButton:Enable()
    self.OtherButton:Enable()
    self.CancelButton:Enable()
    self.OtherButton.tooltipTitle = nil
    self.OtherButton.tooltipBody = nil
end

function rematch.dialog:Refresh()
    local info = dialogInfo[openDialog]
    if not info then return end

    if info.refreshFunc then
        self:StartRefresh()
        info.refreshFunc(self.Canvas,info,info.subject)
    end
end

function rematch.dialog:OnHide()
    self:Reset()
    rematch.utils:SetUIJustChanged()
    rematch.menus:Hide()
    PlaySound(C.SOUND_DIALOG_CLOSE)
end

function rematch.dialog:OnShow()
    PlaySound(C.SOUND_DIALOG_OPEN)
end

function rematch.dialog.CloseButton:OnKeyDown(key)

    if key==GetBindingKey("TOGGLEGAMEMENU") then
        if settings.CollapseOnEsc and rematch.dialog.Canvas.TeamPicker.Picker.List:IsVisible() and rematch.dialog.Canvas.TeamPicker.Picker.List:IsAnyExpanded() then
            rematch.dialog.Canvas.TeamPicker.Picker.List:ToggleAllHeaders()
        else
            rematch.dialog.CancelButton:Click()
        end

        self:SetPropagateKeyboardInput(false)
    else
        self:SetPropagateKeyboardInput(true)
    end
end

function applyLayout(self,layoutName)
    local info = dialogInfo[openDialog]
    if not info then return end

    for _,child in pairs({self.Canvas:GetChildren()}) do
        child:Hide()
    end

    local layout = info.layouts and info.layouts[layoutName]
    assert(type(layout)=="table","Layout "..(layoutName or "nil").. " doesn't exist for "..info.name)
    lastLayout = openLayout
    openLayout = layoutName
    local canvas = self.Canvas
    local lastControl

    for _,parentKey in pairs(layout) do
        if parentKey=="Help" and settings.HideMenuHelp then
        elseif info.conditions and type(info.conditions[parentKey])=="function" and not info.conditions[parentKey](self.Canvas,info,info.subject) then
        else
            local control = canvas[parentKey]

            if control then
                if control.fixedWidth==0 then
                elseif control.fixedWidth then
                    control:SetWidth(control.fixedWidth)
                else
                    control:SetWidth((info.width or C.DIALOG_DEFAULT_WIDTH)-2*C.DIALOG_OUTER_PADDING)
                end

                control:ClearAllPoints()

                if not lastControl then
                    control:SetPoint("TOP",0,-C.DIALOG_OUTER_PADDING)
                else
                    control:SetPoint("TOP",lastControl,"BOTTOM",0,-C.DIALOG_INNER_PADDING)
                end

                lastControl = control
                control:Show()
            end
        end
    end
end

function rematch.dialog:ReturnToPreviousLayout()
    local info = dialogInfo[openDialog]
    if not info then return end

    if lastLayout and info.layouts and info.layouts[lastLayout] then
        rematch.dialog:ChangeLayout(lastLayout)
    end
end

function rematch.dialog:Resize()
    local width,height
    local info = dialogInfo[openDialog]
    if not info then return end
    width = max(info.width or C.DIALOG_DEFAULT_WIDTH,C.DIALOG_MIN_WIDTH)
    self:SetWidth(width + C.DIALOG_LEFT_MARGIN + C.DIALOG_RIGHT_MARGIN)
    local buttonWidth = (width+10)/3
    self.CancelButton:SetWidth(buttonWidth)
    self.AcceptButton:SetWidth(buttonWidth)
    self.OtherButton:SetWidth(buttonWidth)

    if info.layouts and openLayout and info.layouts[openLayout] then
        height = C.DIALOG_OUTER_PADDING*2

        for _,parentKey in pairs(info.layouts[openLayout]) do
            if parentKey=="Help" and settings.HideMenuHelp then
            elseif info.conditions and type(info.conditions[parentKey])=="function" and not info.conditions[parentKey](self.Canvas,info,info.subject) then
            else
                height = height + self.Canvas[parentKey]:GetHeight() + C.DIALOG_INNER_PADDING
            end
        end

        height = height - C.DIALOG_INNER_PADDING
    else
        height = info.height or C.DIALOG_DEFAULT_HEIGHT
    end

    height = max(height,C.DIALOG_MIN_HEIGHT)

    if info.minHeight and not info.height then
        height = max(height,info.minHeight)
    end

    self:SetHeight(height + C.DIALOG_TOP_MARGIN + (info.hasPrompt and C.DIALOG_PROMPT_HEIGHT or 0) + C.DIALOG_BOTTOM_MARGIN)
end

function rematch.dialog:OnChange(force)

    if refreshHappening then
        return
    end

    local info = dialogInfo[openDialog]
    if not info then return end

    if info.changeFunc then
        info.changeFunc(rematch.dialog.Canvas,info,info.subject)
    end
end

local function finishRefresh()
    refreshHappening = false
end

function rematch.dialog:StartRefresh()
    refreshHappening = true
    rematch.timer:Start(0,finishRefresh)
end
