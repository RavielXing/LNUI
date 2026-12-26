BuildEnv(...)

-- “自动进组”勾选：勾上后自动接受所有职责确认（含随机本、战场）和集合石队伍的入队邀请。

-- 双击申请发出后多久内不自动接受邀请（秒）。
local APPLY_SETTLE_TIME = 1

function BrowsePanel:InitAutoJoin()
	
    local AutoJoinCheckBox = UI:GetClass('CheckBox'):New(self)
    do
        -- 先放底栏中间；过滤面板装上以后改接在“过滤0分队伍”的字后面（BrowseSeasonPanel的CreateScoreFilter）。
        AutoJoinCheckBox:SetPoint('BOTTOM', MainPanel, 'BOTTOM', 0, 3)
        AutoJoinCheckBox:SetText(L['自动进组'])
        AutoJoinCheckBox:SetSize(24, 24)
        -- 只回显存档里的开关，不动玩家的客户端设置。
        AutoJoinCheckBox:SetChecked(not not Profile:GetSetting('AUTO_JOIN'))
        AutoJoinCheckBox:SetScript("OnClick", function()
			Profile:SetSetting('AUTO_JOIN', AutoJoinCheckBox:GetChecked())
        end)
        UI:Embed(AutoJoinCheckBox, 'Tooltip')
        AutoJoinCheckBox:SetTooltip(L["说明"], L["自动同意所有职责确认（含随机本、战场）和集合石邀请"])
        AutoJoinCheckBox:SetTooltipAnchor("ANCHOR_TOPLEFT")
    end
    self.AutoJoinCheckBox = AutoJoinCheckBox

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

    -- 双击刚发出申请的这一小会儿不自动接受，等申请先落地：两样前后脚到服务端的话，
    -- 进组后客户端可能留下一条服务端已经不认的申请（见BrowsePanel:CheckQuickApplyState）。
    -- 到点再看一次：框关了、换了一个邀请、状态变了，都按那时的样子来。
    local function AutoAnswerInvite()
        if not AutoJoinCheckBox:GetChecked() or not LFGListInviteDialog:IsShown() then
            return
        end
        local _, status = C_LFGList.GetApplicationInfo(LFGListInviteDialog.resultID)
        -- 受限场景里状态可能是secret，比较会报错，读不到就不自动点，留给玩家手点。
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
    -- 同样用HookScript：暴雪这个框眼下没挂OnShow，以后加上的话SetScript会把它悄悄顶掉。
    LFGListInviteDialog:HookScript("OnShow", AutoAnswerInvite)
end
