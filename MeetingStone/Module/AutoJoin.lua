BuildEnv(...)

-- “自动进组”勾选：勾上后自动接受预创建队伍的入队邀请和职责确认。

function BrowsePanel:InitAutoJoin(quickJoinCheckBox)
	
    local AutoJoinCheckBox = GUI:GetClass('CheckBox'):New(self)
    do
        AutoJoinCheckBox:SetPoint('TOPLEFT', quickJoinCheckBox, 'TOPLEFT', 0, 24)
        AutoJoinCheckBox:SetText(L['自动进组'])
        --AutoJoinCheckBox.tooltip(['自动同意来自集合石的邀请'])
        AutoJoinCheckBox:SetSize(24, 24)
        -- 只回显存档里的开关，不动玩家的客户端设置。
        AutoJoinCheckBox:SetChecked(not not Profile:GetSetting('AUTO_JOIN'))
        AutoJoinCheckBox:SetScript("OnClick", function()
			Profile:SetSetting('AUTO_JOIN', AutoJoinCheckBox:GetChecked())
        end)
        GUI:Embed(AutoJoinCheckBox, 'Tooltip')
        AutoJoinCheckBox:SetTooltip(L["说明"], L["自动同意来自集合石的邀请"])
        AutoJoinCheckBox:SetTooltipAnchor("ANCHOR_BOTTOMRIGHT")
    end


    -- 职责确认框只能HookScript，别SetScript：暴雪自己的OnShow（LFDRoleCheckPopup_OnShow）管提示音、闪任务栏和乱斗事件，
    -- 覆盖掉以后不管开没开自动进组这些都没了，切出游戏的人会错过确认、超时作废。
    -- 勾选状态不用我们管：暴雪在LFG_ROLE_CHECK_SHOW里先刷勾选再弹框。
    local function AutoAcceptRoleCheck()
        if AutoJoinCheckBox:GetChecked() and LFDRoleCheckPopup:IsShown() then
            LFDRoleCheckPopupAccept_OnClick()
        end
    end
    LFDRoleCheckPopup:HookScript("OnShow", AutoAcceptRoleCheck)
    -- 框已经开着时又来一次职责确认，暴雪不先关框，OnShow不会再触发，用事件补一次。
    -- 推到下一帧是等暴雪刷完勾选；OnShow那边已经确认过的话框已关，这里什么也不做。
    self:RegisterEvent('LFG_ROLE_CHECK_SHOW', function()
        C_Timer.After(0, AutoAcceptRoleCheck)
    end)

    -- 同样用HookScript：暴雪这个框眼下没挂OnShow，以后加上的话SetScript会把它悄悄顶掉。
    LFGListInviteDialog:HookScript("OnShow", function(self)
        if AutoJoinCheckBox:GetChecked() then
            local _, status, _, _, role = C_LFGList.GetApplicationInfo(LFGListInviteDialog.resultID)
            -- 受限场景里状态可能是secret，比较会报错，读不到就不自动点，留给玩家手点。
            if issecretvalue(status) then
                return
            end
            if status == "invited" then
                LFGListInviteDialog.AcceptButton:Click()
            end
            if status == "inviteaccepted" then
                LFGListInviteDialog.AcknowledgeButton:Click()
            end
        end
    end)
end
