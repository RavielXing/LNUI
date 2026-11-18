BuildEnv(...)

RangeCheckRow = Addon:NewClass('RangeCheckRow', 'Frame')

local BOX_WIDTH = 36
local CHECK_WIDTH = 22
local LABEL_GAP = 2
local BOX_GAP = 4
local DASH_GAP = 3

function RangeCheckRow:Constructor()
    local Check = CreateFrame('CheckButton', nil, self) do
        Check:SetSize(CHECK_WIDTH, 22)
        Check:SetPoint('LEFT')
        Check:SetNormalTexture([[Interface\Buttons\UI-CheckBox-Up]])
        Check:SetPushedTexture([[Interface\Buttons\UI-CheckBox-Down]])
        Check:SetHighlightTexture([[Interface\Buttons\UI-CheckBox-Highlight]])
        Check:SetCheckedTexture([[Interface\Buttons\UI-CheckBox-Check]])
        Check:SetDisabledCheckedTexture([[Interface\Buttons\UI-CheckBox-Check-Disabled]])
        Check:SetFontString(Check:CreateFontString(nil, 'ARTWORK'))
        Check:GetFontString():SetPoint('LEFT', Check, 'RIGHT', LABEL_GAP, 0)
        Check:SetNormalFontObject('GameFontHighlightSmall')
        Check:SetHighlightFontObject('GameFontNormalSmall')
        Check:SetDisabledFontObject('GameFontDisableSmall')
        Check:SetScript('OnClick', function()
            self:Fire('OnChanged')
        end)
    end

    local MinBox = UI:GetClass('NumericBox'):New(self) do
        MinBox:SetSize(BOX_WIDTH, 20)
    end

    local Dash = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmall') do
        Dash:SetPoint('LEFT', MinBox, 'RIGHT', DASH_GAP, 0)
        Dash:SetText('-')
    end

    local MaxBox = UI:GetClass('NumericBox'):New(self) do
        MaxBox:SetSize(BOX_WIDTH, 20)
        MaxBox:SetPoint('LEFT', Dash, 'RIGHT', DASH_GAP, 0)
    end

    for _, box in ipairs({ MinBox, MaxBox }) do
        box:HookScript('OnTextChanged', function(_, userInput)
            if userInput then
                self:OnBoxEdited()
            end
        end)
        box:HookScript('OnMouseWheel', function()
            self:OnBoxEdited()
        end)
        box:HookScript('OnEditFocusLost', function()
            self:SortBoxes()
        end)
    end

    self:SetHeight(22)
    self.Check = Check
    self.MinBox = MinBox
    self.MaxBox = MaxBox
    self.Dash = Dash
    self:SetLabelWidth(44)
end

function RangeCheckRow:SetLabelWidth(width)
    self.MinBox:ClearAllPoints()
    self.MinBox:SetPoint('LEFT', self, 'LEFT', CHECK_WIDTH + LABEL_GAP + width + BOX_GAP, 0)
    self.Check:SetHitRectInsets(0, -(LABEL_GAP + width), 0, 0)
end

function RangeCheckRow:GetTextWidth()
    return math.ceil(self.Check:GetFontString():GetStringWidth())
end

function RangeCheckRow:GetWidthFor(labelWidth)
    return CHECK_WIDTH + LABEL_GAP + labelWidth + BOX_GAP
        + BOX_WIDTH + DASH_GAP + math.ceil(self.Dash:GetStringWidth()) + DASH_GAP + BOX_WIDTH
end

function RangeCheckRow:SetTooltip(title, text)
    if not self.Check.SetTooltip then
        UI:Embed(self.Check, 'Tooltip')
        self.Check:SetTooltipAnchor('ANCHOR_RIGHT')
    end
    self.Check:SetTooltip(title, text)
end

function RangeCheckRow:SetText(text)
    self.Check:SetText(text)
end

function RangeCheckRow:SetMinMaxValues(low, high)
    self.MinBox:SetMinMaxValues(low, high)
    self.MaxBox:SetMinMaxValues(low, high)
end

local function ReadBox(box)
    local text = box:GetText()
    if text == nil or text == '' then
        return nil
    end
    return box:GetNumber()
end

local function WriteBox(box, value)
    box:SetText(type(value) == 'number' and tostring(value) or '')
end

function RangeCheckRow:SetValues(enabled, low, high)
    self.Check:SetChecked(enabled and true or false)
    WriteBox(self.MinBox, low)
    WriteBox(self.MaxBox, high)
end

function RangeCheckRow:GetValues()
    return not not self.Check:GetChecked(), ReadBox(self.MinBox), ReadBox(self.MaxBox)
end

function RangeCheckRow:OnBoxEdited()
    self.Check:SetChecked(true)
    self:Fire('OnChanged')
end

function RangeCheckRow:SortBoxes()
    local low, high = ReadBox(self.MinBox), ReadBox(self.MaxBox)
    if low and high and low > high then
        WriteBox(self.MinBox, high)
        WriteBox(self.MaxBox, low)
        self:Fire('OnChanged')
    end
end
