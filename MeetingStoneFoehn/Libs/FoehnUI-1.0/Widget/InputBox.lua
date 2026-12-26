-- 输入框。普通框、数字框是同一个类：数字框只是在构造时打开那一套行为，名字（NumericBox）留着给业务按原来的叫法取。
--   普通：没字时显示灰色提示，回车/Esc收焦点，左侧可挂一个标签。
--   数字：只收数字，按上下限夹住，滚轮按步长加减，值变了发OnValueChanged。
-- 发给业务的回调（SetCallback）：OnTextChanged(userInput)、OnEditFocusGained、OnEditFocusLost、OnValueChanged(number)、OnMinMaxChanged(min, max)。
-- 脚本都挂同名方法，业务另外HookScript('OnTextChanged'/'OnMouseWheel')也照样生效。
local UI = LibStub('FoehnUI-1.0')

local floor, max, min, tostring, type, error = math.floor, math.max, math.min, tostring, type, error

local BORDER = [[Interface\Common\Common-Input-Border]]
local BORDER_CAP_WIDTH, BORDER_HEIGHT = 8, 20
local BORDER_V = 0.625
local TEXT_INSET = 8
local LABEL_GAP = 5

local NUMBER_MIN, NUMBER_MAX, NUMBER_STEP = 0, 99, 1

local InputBox = UI:NewClass('InputBox', 'EditBox')

local function AddBorderPiece(box, left, right)
    local piece = box:CreateTexture(nil, 'BACKGROUND')
    piece:SetTexture(BORDER)
    piece:SetTexCoord(left, right, 0, BORDER_V)
    return piece
end

function InputBox:Constructor()
    local capRatio = 1 / 16
    local leftCap = AddBorderPiece(self, 0, capRatio)
    leftCap:SetSize(BORDER_CAP_WIDTH, BORDER_HEIGHT)
    leftCap:SetPoint('LEFT')
    local rightCap = AddBorderPiece(self, 1 - capRatio, 1)
    rightCap:SetSize(BORDER_CAP_WIDTH, BORDER_HEIGHT)
    rightCap:SetPoint('RIGHT')
    local middle = AddBorderPiece(self, capRatio, 1 - capRatio)
    middle:SetPoint('TOPLEFT', leftCap, 'TOPRIGHT')
    middle:SetPoint('BOTTOMRIGHT', rightCap, 'BOTTOMLEFT')

    local prompt = self:CreateFontString(nil, 'ARTWORK', 'GameFontDisableSmall')
    prompt:SetJustifyH('LEFT')
    prompt:SetJustifyV('TOP')
    prompt:SetPoint('LEFT', TEXT_INSET, 0)
    self.Prompt = prompt

    self:SetFontObject('GameFontHighlightSmall')
    self:SetAutoFocus(false)
    self:SetTextInsets(TEXT_INSET, TEXT_INSET, 0, 0)

    self:SetScript('OnEscapePressed', self.ClearFocus)
    self:SetScript('OnEnterPressed', self.ClearFocus)
    self:SetScript('OnEditFocusGained', self.OnEditFocusGained)
    self:SetScript('OnEditFocusLost', self.OnEditFocusLost)
    self:SetScript('OnTextChanged', self.OnTextChanged)
    self:SetScript('OnEnable', self.OnEnable)
    self:SetScript('OnDisable', self.OnDisable)
end

-- nil当空串：EditBox:SetText(nil)会报错，业务有拿可能为nil的存档值直接填的。
function InputBox:SetText(text)
    if text == nil then
        text = ''
    end
    return self:SuperCall('SetText', text)
end

-- 框外的标签，默认在左边，anchor给'RIGHT'放右边。传空就藏起来。
function InputBox:SetLabel(text, anchor, spacing)
    local label = self.Label
    if not text or text == '' then
        if label then
            label:Hide()
        end
        return
    end
    if not label then
        label = self:CreateFontString(nil, 'OVERLAY', 'GameFontHighlight')
        self.Label = label
    end
    spacing = spacing or LABEL_GAP
    label:ClearAllPoints()
    if anchor == 'RIGHT' then
        label:SetPoint('LEFT', self, 'RIGHT', spacing, 0)
    else
        label:SetPoint('RIGHT', self, 'LEFT', -spacing, 0)
    end
    label:SetText(text)
    label:Show()
end

function InputBox:OnTextChanged(userInput)
    if self.numeric then
        return self:OnNumberChanged(userInput)
    end
    self.Prompt:SetShown(self:GetText() == '')
    self:Fire('OnTextChanged', userInput)
end

function InputBox:OnEditFocusGained()
    self:HighlightText()
    self:Fire('OnEditFocusGained')
end

-- 数字框失焦只按上下限把值夹一遍，不发OnEditFocusLost（一直是这样，设置页的范围框靠它回填）。
function InputBox:OnEditFocusLost()
    if self.numeric then
        return self:OnNumberChanged()
    end
    self:HighlightText(0, 0)
    self:Fire('OnEditFocusLost')
end

-- 灰掉时提示字和输入字一起变暗；提示没显示（框里有字）时不动字体。
function InputBox:OnDisable()
    if self.Prompt:IsShown() then
        self.Prompt:SetAlpha(0.5)
        self:SetFontObject('GameFontDisableSmall')
    end
end

function InputBox:OnEnable()
    if self.Prompt:IsShown() then
        self.Prompt:SetAlpha(1)
        self:SetFontObject('GameFontHighlightSmall')
    end
end

-- 数字框

function InputBox:EnableNumeric()
    self.numeric = true
    self:SetNumeric(true)
    self.step = NUMBER_STEP
    self:SetMinMaxValues(NUMBER_MIN, NUMBER_MAX)
    self:SetScript('OnMouseWheel', self.OnMouseWheel)
end

local function Clamp(self, number)
    return max(self.minValue, min(self.maxValue, number))
end

function InputBox:SetNumber(number)
    return self:SuperCall('SetNumber', Clamp(self, number))
end

function InputBox:SetMinMaxValues(minValue, maxValue)
    if type(minValue) ~= 'number' or type(maxValue) ~= 'number' then
        error('FoehnUI: SetMinMaxValues needs two numbers', 2)
    end
    if minValue < 0 or minValue > maxValue then
        error('FoehnUI: SetMinMaxValues needs 0 <= min <= max', 2)
    end
    self.minValue = floor(minValue)
    self.maxValue = floor(maxValue)
    -- 比上限多留一位：打满位数时才夹（见OnNumberChanged），多出的那一位用来认出“已经打满了”。
    self:SetMaxBytes(#tostring(self.maxValue) + 1)
    self:OnNumberChanged()
    self:Fire('OnMinMaxChanged', minValue, maxValue)
end

function InputBox:SetValueStep(step)
    self.step = step
end

-- 玩家打字时先不夹：打“15”要先经过“1”，下限是10的话一按1就被改成10了。打满位数、失焦、代码设值时才夹。
-- 夹了会再进一次这里（SetNumber改了字），值变的通知由那一次发。
function InputBox:OnNumberChanged(userInput)
    local value = self:GetNumber()
    local full = #self:GetText() == self:GetMaxBytes() - 1
    if (full or not userInput) and Clamp(self, value) ~= value then
        return self:SetNumber(value)
    end
    self:Fire('OnValueChanged', value)
end

function InputBox:OnMouseWheel(delta)
    if self:IsEnabled() then
        self:SetNumber(self:GetNumber() + delta * self.step)
    end
end

-- 搜索框用暴雪自己的外观，避免Common-Input-Border拉伸后边缘发虚。
-- 搜索词：去掉首尾空白再转小写。只敲了空格当没搜，“显示 ”跟“显示”一样。设置页、黑白名单都按它筛。
local function GetSearchQuery(box)
    return ((box:GetText() or ''):match('^%s*(.-)%s*$')):lower()
end

function UI:CreateNativeSearchBox(parent)
    local box = CreateFrame('EditBox', nil, parent, 'SearchBoxTemplate')
    box.GetQuery = GetSearchQuery
    box:SetHeight(26)
    for _, key in ipairs({ 'Left', 'Right', 'Middle' }) do
        local piece = box[key]
        if piece then
            piece:SetHeight(26)
        end
    end
    return box
end

local NumericBox = UI:NewClass('NumericBox', InputBox)

function NumericBox:Constructor()
    self:EnableNumeric()
end
