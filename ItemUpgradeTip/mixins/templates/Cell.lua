ItemUpgradeTipCellMixin = {}

function ItemUpgradeTipCellMixin:Populate(rowData, index)
    self.rowData = rowData
    self.index = index
end

function ItemUpgradeTipCellMixin:OnEnter()
    local parentButton = self:GetParent()

    if parentButton == nil then
        return
    end

    if parentButton.OnEnter ~= nil then
        parentButton:OnEnter()
    end
end

function ItemUpgradeTipCellMixin:OnLeave()
    local parentButton = self:GetParent()

    if parentButton == nil then
        return
    end

    if parentButton.OnLeave ~= nil then
        parentButton:OnLeave()
    end
end

function ItemUpgradeTipCellMixin:OnClick(...)
    local parentButton = self:GetParent()

    if parentButton == nil then
        return
    end

    if parentButton.OnClick ~= nil then
        parentButton:OnClick(...)
    end
end
