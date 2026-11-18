BuildEnv(...)

local APPLY_SETTLE_TIME = 1

function BrowsePanel:InitAutoJoin()
	
    local AutoJoinCheckBox = UI:GetClass('CheckBox'):New(self)
    do
        AutoJoinCheckBox:SetPoint('LEFT', LFGListFrame.SearchPanel.SearchBox, 'RIGHT', 10, 0)
        AutoJoinCheckBox:SetText(L['自动进组'])
        AutoJoinCheckBox:SetSize(24, 24)
        AutoJoinCheckBox:SetChecked(not not Profile:GetSetting('AUTO_JOIN'))
        AutoJoinCheckBox:SetScript("OnClick", function()
			Profile:SetSetting('AUTO_JOIN', AutoJoinCheckBox:GetChecked())
        end)
        UI:Embed(AutoJoinCheckBox, 'Tooltip')
        AutoJoinCheckBox:SetTooltip(L["说明"], L["自动同意所有职责确认（含随机本、战场）和集合石邀请"])
        AutoJoinCheckBox:SetTooltipAnchor("ANCHOR_BOTTOMRIGHT")
    end

    local function AutoAcceptRoleCheck()
        if AutoJoinCheckBox:GetChecked() and LFDRoleCheckPopup:IsShown() then
            LFDRoleCheckPopupAccept_OnClick()
        end
    end
    LFDRoleCheckPopup:HookScript("OnShow", AutoAcceptRoleCheck)
    self:RegisterEvent('LFG_ROLE_CHECK_SHOW', function()
        C_Timer.After(0, AutoAcceptRoleCheck)
    end)

    local function AutoAnswerInvite()
        if not AutoJoinCheckBox:GetChecked() or not LFGListInviteDialog:IsShown() then
            return
        end
        local _, status = C_LFGList.GetApplicationInfo(LFGListInviteDialog.resultID)
        if issecretvalue(status) then
            return
        end
        if status == "invited" then
            local wait = self.quickApplySentAt and self.quickApplySentAt + APPLY_SETTLE_TIME - GetTime()
            if wait and wait > 0 then
                C_Timer.After(wait, AutoAnswerInvite)
                return
            end
            LFGListInviteDialog.AcceptButton:Click()
        elseif status == "inviteaccepted" then
            LFGListInviteDialog.AcknowledgeButton:Click()
        end
    end
    LFGListInviteDialog:HookScript("OnShow", AutoAnswerInvite)
end
