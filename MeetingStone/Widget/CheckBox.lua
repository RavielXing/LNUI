BuildEnv(...)

-- 跟列表框架那个GUI:GetClass('CheckBox')不是一个东西：这个是集合石自建的，勾选后会Fire('OnChanged')，
-- 赛季副本过滤面板和屏蔽名单面板要的就是这个回调。
CheckBox = Addon:NewClass('CheckBox', 'Frame')

function CheckBox:Constructor()
    local Check = CreateFrame('CheckButton', nil, self) do
        Check:SetNormalTexture([[Interface\Buttons\UI-CheckBox-Up]])
        Check:SetPushedTexture([[Interface\Buttons\UI-CheckBox-Down]])
        Check:SetHighlightTexture([[Interface\Buttons\UI-CheckBox-Highlight]])
        Check:SetCheckedTexture([[Interface\Buttons\UI-CheckBox-Check]])
        Check:SetDisabledCheckedTexture([[Interface\Buttons\UI-CheckBox-Check-Disabled]])
        Check:SetSize(22, 22)
        Check:SetPoint('TOPLEFT')
        Check:SetFontString(Check:CreateFontString(nil, 'ARTWORK'))
        Check:GetFontString():SetPoint('LEFT', Check, 'RIGHT', 2, 0)
        Check:SetNormalFontObject('GameFontHighlightSmall')
        Check:SetHighlightFontObject('GameFontNormalSmall')
        Check:SetDisabledFontObject('GameFontDisableSmall')
        Check:SetScript('OnClick', function()
            self:OnCheckClick()
        end)
    end

    self:SetHeight(20)

    self.Check = Check
    self.Check:SetChecked(false)
end

function CheckBox:OnCheckClick()
    self:Fire('OnChanged')
end

function CheckBox:Clear()
    self.Check:SetChecked(false)
end
