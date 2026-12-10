ItemUpgradeTipHeadingMixin = {}

function ItemUpgradeTipHeadingMixin:OnLoad()

    if self.headingTextKeyValue ~= nil then
        self.HeadingText:SetText(self.headingTextKeyValue)
    end
end
