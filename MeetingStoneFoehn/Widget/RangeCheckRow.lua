BuildEnv(...)
-- 一行区间过滤：勾选框、标签、两个数字框，浏览页的大秘境和团队副本面板用。
-- 勾选框是唯一的开关：勾掉就不参与，框里的数留着；改了数字自动勾上，填0也算改了。
-- 空框表示这一端不限（GetValues给nil），填0就是真的0，所以不能拿GetNumber()判空。
-- 两端写反了判定时自动对调（GroupFilter.InRange），失焦时再把框里的显示也对调过来，打字途中不动。
RangeCheckRow = Addon:NewClass('RangeCheckRow', 'Frame')
-- 36是照文本内缩算的：InputBox左右各留8，26只剩10px，一个数字加光标就顶到边框底下（进了框却看不见）；团本输出上限40，两位数也得放得下。
local BOX_WIDTH = 36
local CHECK_WIDTH = 22
-- 勾选框和标签之间、标签和数字框之间、数字框和横杠之间的空隙。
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

    -- 只认玩家动手改的：NumericBox的OnValueChanged回填、失焦时也会发，挂在它上面的话点一下框再点走就被勾上了。
    -- 滚轮走的是SetNumber（不算userInput），单独挂一下。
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

-- 标签宽度决定数字框从哪开始，同一列的几行设成一样才对得齐。勾选框的点击范围顺带盖住标签。
-- 宽度按字实测（GetTextWidth）取同一列里最大的，别写死：中文“坦克人数”和英文客户端的长度都不一样。
function RangeCheckRow:SetLabelWidth(width)
    self.MinBox:ClearAllPoints()
    self.MinBox:SetPoint('LEFT', self, 'LEFT', CHECK_WIDTH + LABEL_GAP + width + BOX_GAP, 0)
    self.Check:SetHitRectInsets(0, -(LABEL_GAP + width), 0, 0)
end

-- 标签文字实际有多宽（向上取整）。
function RangeCheckRow:GetTextWidth()
    return math.ceil(self.Check:GetFontString():GetStringWidth())
end

-- 标签宽度给定时，这一行从勾选框到右边数字框末端一共多宽。
function RangeCheckRow:GetWidthFor(labelWidth)
    return CHECK_WIDTH + LABEL_GAP + labelWidth + BOX_GAP
        + BOX_WIDTH + DASH_GAP + math.ceil(self.Dash:GetStringWidth()) + DASH_GAP + BOX_WIDTH
end

-- 说明挂在勾选框上（连标签那段），数字框上不挂，免得打字时挡视线。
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

-- 回填存档里的值，不发OnChanged。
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
