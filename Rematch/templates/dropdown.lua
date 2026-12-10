local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
rematch.dropdown = {}
local currentMenuID = 1

local function getMenu(self)
    return rematch.menus:GetDefinition(self.menuName)
end

local function setDropDownText(self,text,icon,iconCoords)
    self.Text:SetText(text)

    if icon then
        self.Text:SetPoint("TOPLEFT",23,0)
        self.Icon:SetTexture(icon)

        if iconCoords then
            self.Icon:SetTexCoord(iconCoords[1],iconCoords[2],iconCoords[3],iconCoords[4])
        else
            self.Icon:SetTexCoord(0.075,0.925,0.075,0.925)
        end

        self.Icon:Show()
    else
        self.Text:SetPoint("TOPLEFT",self.forComboBox and 6 or 8,0)
        self.Icon:Hide()
    end
end

local function postMenuItemOnClick(self,subject)
    setDropDownText(subject,self.text,self.icon,self.iconCoords)
    subject.selectedValue = self.value
end

RematchDropDownMixin = {}

function RematchDropDownMixin:BasicSetup(menu,func)
    local dropdown = self

    local function dropdownFunc(self) if func then func(self.value) end end

    local function dropdownHighlight(self)

        if dropdown.forComboBox then
            return self.text==dropdown.Text:GetText()
        else
            return self.value==dropdown.selectedValue
        end
    end

    for i,info in ipairs(menu) do
        assert(info.value and info.text,"All dropdown menu entries must have a value and text. See templates\\dropdown.lua.")
        info.func = dropdownFunc
        info.highlight = dropdownHighlight

        if i==1 then
            self.selectedValue = info.value
        end
    end

    self:SetMenu(menu)
    self:SetSelection("value",self.selectedValue)
end

function RematchDropDownMixin:SetMenu(menu)

    if not self.menuName then
        self.menuName = format("DropDownMenu%d",rematch.utils:GetNewMenuID())
    end

    for _,menuItem in ipairs(menu) do
        menuItem.postFunc = postMenuItemOnClick
    end

    rematch.menus:Register(self.menuName,menu)
end

function RematchDropDownMixin:SetSelection(key,value)

    if value==nil then
        value = key
        key = "value"
    end

    if self.menuName then
        local menu = getMenu(self)

        for _,info in ipairs(menu) do
            if info[key]==value then
                self.selectedValue = value
                setDropDownText(self,info.text,info.icon,info.iconCoords)

                return
            end
        end
    end

    assert(false,"value '"..(value or "nil").."' doesn't exist for '"..(key or "nil").."' in dropdown menu")
end

function RematchDropDownMixin:GetSelection()
    return self.selectedValue
end

function RematchDropDownMixin:OnEnter()
    rematch.textureHighlight:Show(self.DropDownButton,self.Left,self.Right,self.Middle)
end

function RematchDropDownMixin:OnLeave()
    rematch.textureHighlight:Hide()
end

function RematchDropDownMixin:OnMouseDown()
    rematch.textureHighlight:Hide()
end

function RematchDropDownMixin:OnMouseUp()

    if self:IsMouseMotionFocus() then
        rematch.textureHighlight:Show(self.DropDownButton,self.Left,self.Right,self.Middle)
    end
end

function RematchDropDownMixin:OnClick(button)

    if self.menuName then
        local menu = getMenu(self)

        if menu and menu[1] then
            menu[1].minWidth = self:GetWidth()-(C.MENU_FRAME_PADDING*2)
        end

        rematch.menus:Toggle(self.menuName,self,self,"TOPRIGHT",self,"BOTTOMRIGHT",0,2)
        PlaySound(C.SOUND_CHECKBUTTON)
    end
end

function RematchDropDownMixin:OnHide()
    rematch.menus:Hide()
end
