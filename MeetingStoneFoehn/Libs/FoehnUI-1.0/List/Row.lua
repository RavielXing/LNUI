local UI = LibStub('FoehnUI-1.0')

local Row = UI:NewClass('ListRow', 'CheckButton')

local ROW_SCRIPTS = { 'OnClick', 'OnEnter', 'OnLeave', 'OnDoubleClick', 'OnMouseDown' }

function Row:Constructor(parent, highlightWithoutChecked)
    self.highlightWithoutChecked = highlightWithoutChecked
    self:SetFrameLevel(parent:GetFrameLevel() + 1)
    self:RegisterForClicks('LeftButtonUp', 'RightButtonUp')
    self:SetMotionScriptsWhileDisabled(true)
    for _, script in ipairs(ROW_SCRIPTS) do
        self:SetScript(script, self[script])
    end
end

function Row:SetOwner(list)
    self.ownerList = list
end

function Row:GetOwner()
    return self.ownerList
end

function Row:FireHandler(event, ...)
    local list = self.ownerList
    if not list then
        return
    end
    list:Fire(event, self, list:GetItem(self:GetID()), ...)
end

local function HideHoverHighlight(row)
    row:UnlockHighlight()
    local texture = row:GetHighlightTexture()
    if texture then
        texture:Hide()
    end
end

function Row:OnClick(button)
    PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    if not self.ownerList then
        return
    end
    self:SetChecked(not self:GetChecked())

    if button == 'RightButton' then
        self:FireHandler('OnItemMenu')
        return
    elseif button ~= 'LeftButton' then
        return
    end

    local selectable = not self.noSelectable
    if selectable and not IsModifierKeyDown() then
        self.ownerList:SetSelected(self:GetID())
    end
    self:FireHandler('OnItemClick')
    if selectable and self.highlightWithoutChecked then
        HideHoverHighlight(self)
    end
end

local LEFT_BUTTON_EVENTS = { OnMouseDown = 'OnItemMouseDown', OnDoubleClick = 'OnItemDoubleClick' }

for script, event in pairs(LEFT_BUTTON_EVENTS) do
    Row[script] = function(self, button)
        if button == 'LeftButton' then
            self:FireHandler(event)
        end
    end
end

function Row:OnEnter()
    self.isEntered = true
    if self.highlightWithoutChecked and self:GetChecked() then
        self:UnlockHighlight()
    else
        local texture = self:GetHighlightTexture()
        if texture then
            texture:Show()
        end
    end
    self:FireHandler('OnItemEnter')
end

function Row:OnLeave()
    self.isEntered = nil
    self:FireHandler('OnItemLeave')
end

function Row:SetSelectable(selectable)
    if selectable then
        self.noSelectable = nil
    else
        self.noSelectable = true
    end
end

function Row:Group(...)
    self:FireHandler('OnItemGrouped', ...)
end

function Row:FireFormat()
    self:FireHandler('OnItemFormatted')
    if self.isEntered then
        self:FireHandler('OnItemEnter')
    end
end
