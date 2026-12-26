BuildEnv(...)

FilterBox = Addon:NewClass('FilterBox', 'Frame')

function FilterBox:Constructor()
    local Check = CreateFrame('CheckButton', nil, self) do
        Check:SetSize(22, 22)
        Check:SetPoint('TOPLEFT')
        Check:SetNormalTexture([[Interface\Buttons\UI-CheckBox-Up]])
        Check:SetPushedTexture([[Interface\Buttons\UI-CheckBox-Down]])
        Check:SetHighlightTexture([[Interface\Buttons\UI-CheckBox-Highlight]])
        Check:SetCheckedTexture([[Interface\Buttons\UI-CheckBox-Check]])
        Check:SetDisabledCheckedTexture([[Interface\Buttons\UI-CheckBox-Check-Disabled]])
        Check:SetFontString(Check:CreateFontString(nil, 'ARTWORK'))
        Check:GetFontString():SetPoint('LEFT', Check, 'RIGHT', 2, 0)
        Check:SetNormalFontObject('GameFontHighlightSmall')
        Check:SetHighlightFontObject('GameFontNormalSmall')
        Check:SetDisabledFontObject('GameFontDisableSmall')
        Check:SetScript('OnClick', function()
            self:OnCheckClick()
        end)
    end

    local MinBox = UI:GetClass('NumericBox'):New(self) do
        MinBox:SetSize(60, 20)
        MinBox:SetPoint('TOPLEFT', Check, 'BOTTOMRIGHT', 0, -5)
    end

    local Text = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlight') do
        Text:SetPoint('LEFT', MinBox, 'RIGHT', 5, 0)
        Text:SetText('-')
    end

    local MaxBox = UI:GetClass('NumericBox'):New(self) do
        MaxBox:SetSize(60, 20)
        MaxBox:SetPoint('LEFT', Text, 'RIGHT', 5, 0)
    end

    local function NumberChanged()
        self:OnNumberChanged()
    end

    MinBox:SetCallback('OnValueChanged', NumberChanged)
    MaxBox:SetCallback('OnValueChanged', NumberChanged)

    self:SetHeight(60)

    self.MinBox = MinBox
    self.MaxBox = MaxBox
    self.lastMin, self.lastMax = MinBox:GetNumber(), MaxBox:GetNumber()
    self.Check = Check
end

-- 数字改了只把新范围报出去，绝不改勾选：勾是玩家点的那一下决定的。失焦还会再发一次同样的值，没变就别重复报。
function FilterBox:OnNumberChanged()
    local low, high = self.MinBox:GetNumber(), self.MaxBox:GetNumber()
    if low == self.lastMin and high == self.lastMax then
        return
    end
    self.lastMin, self.lastMax = low, high
    self:Fire('OnChanged')
end

function FilterBox:OnCheckClick()
    self:Fire('OnChanged')
end

-- 面板上的“重置”：数字清空，勾也去掉。
function FilterBox:Clear()
    self.MinBox:SetText('')
    self.MaxBox:SetText('')
    self.Check:SetChecked(false)
end
