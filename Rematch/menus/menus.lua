local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
local settings = rematch.settings
rematch.menus = {}
local allMenus = {}
local menuFrames = {}
local buttonPool = {}
local reverseMenuAnchor = false
local menuFuncs = {}
rematch.events:Register(rematch.menus,"PLAYER_LOGIN",function(self)
    self.sideButtons = RematchMenuSideButtons
end)

local function getMenuFrame(level)

    if not menuFrames[level] then
        menuFrames[level] = CreateFrame("Frame",nil,UIParent,"RematchMenuFrameTemplate")
        menuFrames[level].menuLevel = level
        menuFrames[level].buttons = {}

        if level==1 then
            local closeButton = CreateFrame("Button",nil,menuFrames[level])
            closeButton:SetScript("OnKeyDown",rematch.menus.CloseButtonOnKeyDown)
        end
    end

    menuFrames[level]:Hide()

    return menuFrames[level]
end

local function getMenuButton(parent)

    for _,button in ipairs(buttonPool) do
        if not button.isUsed then
            button.isUsed = true
            button:SetParent(parent)
            button:Show()

            return button
        end
    end

    local button = CreateFrame("Button",nil,parent,"RematchMenuButtonTemplate")
    button.isUsed = true
    button.Arrow:SetTexCoord(0,1,1,1,0,0,1,0)
    tinsert(buttonPool,button)

    return button
end

local function evaluate(expression,info,subject)

    if type(expression)=="function" then
        return expression(info,subject)
    else
        return expression
    end
end

function rematch.menus:Register(menuName,menuTable,openFunc,closeFunc)
    assert(menuName,"menuName is nil")
    assert(type(menuTable)=="table","menuTable for "..menuName.." is not an ordered table.")
    allMenus[menuName] = CopyTable(menuTable)

    if openFunc or closeFunc then
        menuFuncs[menuName] = {openFunc,closeFunc}
    end
end

function rematch.menus:AddToMenu(menuName,menuItem,afterText)
    assert(menuName and allMenus[menuName],"Menu definition doesn't exist for "..(menuName or "nil"))
    assert(type(menuItem)=="table" and menuItem.text,"Invalid menuItem in AddToMenu")
    local def = allMenus[menuName]
    local index = 1

    if def[index].title then
        index = 2
    end

    if afterText then
        for i=1,#def do
            if def[i].text==afterText then
                index = i+1
            end
        end
    end

    tinsert(def,index,menuItem)
end

function rematch.menus:GetDefinition(menuName)
    assert(menuName and allMenus[menuName],"Menu definition doesn't exist for "..(menuName or "nil"))

    return allMenus[menuName]
end

function rematch.menus:Toggle(menuName,parent,subject,...)
    rematch.dragFrame:Hide()

    for _,menuFrame in pairs(menuFrames) do
        if menuFrame:IsVisible() and menuFrame.menuName==menuName then
            menuFrame:Hide()

            return
        end
    end

    rematch.menus:Show(menuName,parent,subject,...)
end

function rematch.menus:IsMenuOpen(menuName)

    for _,menuFrame in pairs(menuFrames) do
        if menuFrame.menuName==menuName and menuFrame:IsVisible() then
            return true
        end
    end

    return false
end

function rematch.menus:Show(menuName,parent,subject,...)
    assert(menuName,"menuName is 'nil'")
    assert(allMenus[menuName],"menu '"..menuName.."' is undefined")
    assert(type(parent)=="table" and parent.GetObjectType,"parent for menu "..menuName.." is not a frame or button")
    rematch.dragFrame:Hide()
    rematch.cardManager:HideCard(rematch.notes)
    local parentFrame = parent:GetParent()
    local level = (parentFrame and parentFrame.isRematchMenu) and parentFrame.menuLevel+1 or 1
    local menuFrame = getMenuFrame(level)
    menuFrame.relativeTo = parent
    menuFrame:SetParent(level==1 and UIParent or parent)
    menuFrame:SetFrameStrata("FULLSCREEN_DIALOG")
    menuFrame.menuName = menuName
    menuFrame.subject = subject
    menuFrame.reverseMenuAnchor = false
    local frameWidth = rematch.menus:Fill(menuFrame,subject)
    local uiScale = UIParent:GetEffectiveScale()
    menuFrame:ClearAllPoints()

    if select(1,...)=="cursor" then
        local x,y = GetCursorPosition()
		local uiScale = menuFrame:GetEffectiveScale()
		menuFrame:SetPoint("TOPLEFT",UIParent,"BOTTOMLEFT",x/uiScale-4,y/uiScale+4)
    elseif select(1,...) then
        menuFrame:SetPoint(...)
    else
        local yoff = (allMenus[menuName][1] and allMenus[menuName][1].title) and 30 or 0

        if (parent.reverseMenuAnchor or (parent:GetParent() and parent:GetParent().reverseMenuAnchor)) or (parent:GetRight()+frameWidth)*parent:GetEffectiveScale() > UIParent:GetRight()*UIParent:GetEffectiveScale() then
            menuFrame:SetPoint("TOPRIGHT",parent,"TOPLEFT",1,yoff)
            menuFrame.reverseMenuAnchor = true
        else
            menuFrame:SetPoint("TOPLEFT",parent,"TOPRIGHT",-1,yoff)
            menuFrame.reverseMenuAnchor = false
        end
    end

    menuFrame:Show()

    if menuFuncs[menuName] and menuFuncs[menuName][1] then
        menuFuncs[menuName][1](parent,subject)
    end
end

function rematch.menus:Hide()

    if #menuFrames>0 then
        for _,menuFrame in pairs(menuFrames) do
            menuFrame:Hide()
        end
    end
end

function rematch.menus:Fill(menuFrame,subject)
    local menu = allMenus[menuFrame.menuName]
    local maxWidth,height = 0,C.MENU_FRAME_PADDING
    menuFrame.Title:Hide()
    wipe(menuFrame.buttons)

    for index,info in ipairs(menu) do
        local width = 0

        if type(info.minWidth)=="number" then
            maxWidth = max(maxWidth,info.minWidth)
        end

        if evaluate(info.hidden,info,subject) then
        elseif info.title then
            assert(index==1,"Menu title must be first menu entry in "..menuFrame.menuName)
            menuFrame.Title:Show()
            menuFrame.Title.Text:SetText(evaluate(info.title,info,subject))
            height = height + C.MENU_TITLE_HEIGHT
            maxWidth = max(maxWidth,menuFrame.Title.Text:GetStringWidth())
        elseif info.spacer then
            height = height + (evaluate(info.height,info,subject) or C.MENU_SPACER_HEIGHT)
        else
            local button = getMenuButton(menuFrame)
            button.info = info
            tinsert(menuFrame.buttons,button)
            button:SetPoint("TOPLEFT",C.MENU_FRAME_PADDING,-height)
            local leftOff,rightOff = 0,0

            if evaluate(info.indent,info,subject) then
                leftOff = C.MENU_INDENT_SIZE
                width = C.MENU_INDENT_SIZE
            end

            local isRadio = evaluate(info.radio,info,subject)

            if evaluate(info.check,info,subject) or isRadio then
                button.Check:SetPoint("LEFT",leftOff-2,isRadio and -1 or 0)
                button.Check:Show()
                button.isChecked = evaluate(info.isChecked,info,subject)
                rematch.menus:ButtonSetChecked(button,button.isChecked,isRadio)
                leftOff = leftOff + 20
                width = width + 20
            else
                button.Check:Hide()
            end

            local icon = evaluate(info.icon,info,subject)

            if icon then
                button.Icon:SetPoint("LEFT",leftOff,0)
                button.Icon.leftOff = leftOff
                button.Icon:SetTexture(icon)
                local texCoords = evaluate(info.iconCoords,info,subject)

                if texCoords then
                    button.Icon:SetTexCoord(unpack(texCoords))
                else
                    button.Icon:SetTexCoord(0.075,0.925,0.075,0.925)
                end

                button.Icon:Show()
                leftOff = leftOff + 20
                width = width + 20
            else
                button.Icon:Hide()
            end

            local subMenu = evaluate(info.subMenu,info,subject)

            if subMenu then
                button.Arrow:Show()
                rightOff = rightOff + 12
                width = width + 12
            else
                button.Arrow:Hide()
            end

            local showDeleteButton = evaluate(info.deleteButton,info,subject)
            local showEditButton = evaluate(info.editButton,info,subject)

            if showDeleteButton or showEditButton then
                width = width + 2
            end

            if showDeleteButton then
                width = width + 16
            end

            if showEditButton then
                width = width + 16
            end

            button.Text:SetText(evaluate(info.text,info,subject))
            button.Text:SetPoint("LEFT",leftOff,0)
            button.Text.leftOff = leftOff
            width = width + button.Text:GetStringWidth()

            if evaluate(info.highlight,info,subject) then
                button.Text:SetTextColor(1,0.82,0)
            else
                button.Text:SetTextColor(1,1,1)
            end

            rematch.menus:ButtonSetDisabled(button,evaluate(info.isDisabled,info,menuFrame.subject))
            height = height + C.MENU_BUTTON_HEIGHT
            maxWidth = max(maxWidth,width)
        end
    end

    for _,button in ipairs(menuFrame.buttons) do
        button:SetWidth(maxWidth)
    end

    local frameWidth = maxWidth+C.MENU_FRAME_PADDING*2
    menuFrame:SetSize(frameWidth,height+C.MENU_FRAME_PADDING)

    return frameWidth
end

function rematch.menus:ButtonSetChecked(button,isChecked,isRadio)
	local offset = (isRadio and 0.5 or 0) + (isChecked and 0.25 or 0)
	button.Check:SetTexCoord(offset,offset+0.25,0.5,0.75)
end

function rematch.menus:ButtonSetDisabled(button,isDisabled)
    button.Icon:SetDesaturated(isDisabled)
    button.Check:SetDesaturated(isDisabled)

    if isDisabled then
        button.Text:SetTextColor(0.5,0.5,0.5)
    end

    button.isDisabled = isDisabled
end

function rematch.menus:RefreshMenus()

    for _,menuFrame in ipairs(menuFrames) do
        if menuFrame:IsVisible() then
            for _,button in ipairs(menuFrame.buttons) do
                if button:IsVisible() then
                    local info = button.info
                    local isRadio = evaluate(info.radio,info,subject)

                    if info.check or isRadio then
                        button.isChecked = evaluate(info.isChecked,info,menuFrame.subject)
                        rematch.menus:ButtonSetChecked(button,button.isChecked,isRadio)
                    end

                    if evaluate(info.highlight,info,menuFrame.subject) then
                        button.Text:SetTextColor(1,0.82,0)
                    else
                        button.Text:SetTextColor(1,1,1)
                    end

                    rematch.menus:ButtonSetDisabled(button,evaluate(info.isDisabled,info,menuFrame.subject))
                end
            end
        end
    end
end

function rematch.menus:CloseButtonOnKeyDown(key)

    if key==GetBindingKey("TOGGLEGAMEMENU") and not rematch.journal:IsActive() then
        rematch.menus:Hide()
        self:SetPropagateKeyboardInput(false)

        return
    else
        self:SetPropagateKeyboardInput(true)
    end
end

RematchMenuFrameMixin = {}

function RematchMenuFrameMixin:OnHide()
    self:Hide()
    self:ClearAllPoints()

    for _,button in ipairs(self.buttons) do
        button.isUsed = false
        button:ClearAllPoints()
        button:Hide()
    end

    rematch.utils:SetUIJustChanged()
    wipe(self.buttons)

    if menuFuncs[self.menuName] and menuFuncs[self.menuName][2] then
        menuFuncs[self.menuName][2](self:GetParent(),self.subject)
    end
end

function RematchMenuFrameMixin:OnUpdate(elapsed)
    local focus = GetMouseFoci()[1]
    local menuName = focus and (focus.menuName or (focus and focus:GetParent() and focus:GetParent().menuName))

    if menuName and allMenus[menuName] or ((menuFrames[1] and menuFrames[1].relativeTo and MouseIsOver(menuFrames[1].relativeTo)) or MouseIsOver(rematch.menus.sideButtons)) then
        self.timer = 0
    else
        self.timer = self.timer+elapsed

        if self.timer > C.MENU_OPEN_TIMER then
            self.timer = 0
            self:Hide()
        end
    end
end

RematchMenuButtonMixin = {}

function RematchMenuButtonMixin:OnEnter()
    self.Highlight:Show()
    local parent = self:GetParent()
    local parentLevel = parent.menuLevel
    local subMenuLevel = parentLevel and parentLevel+1

    if subMenuLevel and menuFrames[subMenuLevel] and menuFrames[subMenuLevel]:IsVisible() then
        menuFrames[subMenuLevel]:Hide()
    end

    local info = self.info
    local subject = parent.subject

    if info then
        if info.subMenu and allMenus[info.subMenu] then
            if info.subMenuFunc and type(info.subMenuFunc)=="function" then
                info.subMenuFunc(self,subject)
            end

            rematch.menus:Show(info.subMenu,self,subject)
        end

        local tooltipTitle = evaluate(info.tooltipTitle,info,subject)
        local tooltipBody = evaluate(info.tooltipBody,info,subject)

        if evaluate(info.isDisabled,info,subject) then
            local disabledTooltip = evaluate(info.disabledTooltip,info,subject)

            if disabledTooltip then
                tooltipBody = C.HEX_RED..disabledTooltip
            end
        end

        if tooltipTitle or tooltipBody then
            rematch.tooltip:ShowSimpleTooltip(self,tooltipTitle,tooltipBody,nil,nil,nil,nil,nil,info.isHelp)
        end

        local showDeleteButton = evaluate(info.deleteButton,info,subject)
        local showEditButton = evaluate(info.editButton,info,subject)

        if showDeleteButton or showEditButton then
            rematch.menus.sideButtons.subject = subject
            rematch.menus.sideButtons:SetParent(self)
            rematch.menus.sideButtons:SetPoint("RIGHT")
            rematch.menus.sideButtons:SetWidth((showEditButton and 16 or 0)+(showDeleteButton and 16 or 0))
            rematch.menus.sideButtons.DeleteButton:SetShown(showDeleteButton)
            rematch.menus.sideButtons.EditButton:SetShown(showEditButton)
            rematch.menus.sideButtons:Show()
            rematch.menus.sideButtons.DeleteButton.tooltipBody = evaluate(info.deleteTooltip,info,subject)
            rematch.menus.sideButtons.EditButton.tooltipBody = evaluate(info.editTooltip,info,subject)
        end
    end
end

function RematchMenuButtonMixin:OnLeave()
    self.Highlight:Hide()

    if self.info and self.info.subMenu then
        for _,menuFrame in ipairs(menuFrames) do
            if menuFrame.menuName==self.info.subMenu and not MouseIsOver(menuFrame) then
                menuFrame:Hide()
            end
        end
    end

    rematch.tooltip:Hide()

    if not MouseIsOver(rematch.menus.sideButtons) then
        rematch.menus.sideButtons:Hide()
    end
end

function RematchMenuButtonMixin:OnMouseDown()

    if self.isDisabled then
        return
    end

    if self.Icon:IsVisible() and self.Icon.leftOff then
        self.Icon:SetPoint("LEFT",self.Icon.leftOff-1,-2)
    end

    if self.Text:IsVisible() and self.Text.leftOff then
        self.Text:SetPoint("LEFT",self.Text.leftOff-1,-2)
    end
end

function RematchMenuButtonMixin:OnMouseUp()

    if self.Icon:IsVisible() and self.Icon.leftOff then
        self.Icon:SetPoint("LEFT",self.Icon.leftOff,0)
    end

    if self.Text:IsVisible() and self.Text.leftOff then
        self.Text:SetPoint("LEFT",self.Text.leftOff,0)
    end
end

function RematchMenuButtonMixin:OnClick(button)

    if self.isDisabled then
        return
    end

    if self.info and self.info.func and type(self.info.func)=="function" then
        self.info.func(self.info,self:GetParent().subject)
        rematch.menus:RefreshMenus()
    end

    if self.info and self.info.postFunc and type(self.info.postFunc)=="function" then
        self.info.postFunc(self.info,self:GetParent().subject)
    end

    if not (self.info and (self.info.stay or self.info.subMenu or self.info.check or self.info.radio)) then
        rematch.menus:Hide()
    end
end

RematchMenuSideButtonMixin = {}

function RematchMenuSideButtonMixin:OnEnter()
    self:GetParent():GetParent().Highlight:Show()
end

function RematchMenuSideButtonMixin:OnLeave()
    local parent = self:GetParent()

	if not MouseIsOver(parent) or not parent:GetParent():IsVisible() then
		parent:Hide()
		parent:GetParent().Highlight:Hide()
	end
end

function RematchMenuSideButtonMixin:OnClick(button)
    local parent = self:GetParent()
    local info = parent:GetParent().info

    if self==parent.DeleteButton and info.deleteFunc then
        info.deleteFunc(info,parent.subject)
    elseif self==parent.EditButton and info.editFunc then
        info.editFunc(info,parent.subject)
    end
end
