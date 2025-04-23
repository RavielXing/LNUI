--[[------------------------------------------------------------
输入框位于窗口上部, 如果超过屏幕下方则自动
---------------------------------------------------------------]]
--- 因为可能是editbox:OnShow触发的, 而editbox和ChatFrame可能没有关联，所以无法写单独ChatFrame的，每次都要全更新
function U1_Chat_UpdateAllEditBoxPosition(editBoxOrChatFrameOrNil)
    local isOnTop = forceTop or U1GetCfgValue("163UI_Chat", "editontop")
    WithAllChatFrameOnce(function(f)
        if not f.editBox:IsVisible() then return end
        local p1, rel1, rp1, x1, y1 = f.editBox:GetPoint(1)
        local p2, rel2, rp2, x2, y2 = f.editBox:GetPoint(2)
        -- p2是RIGHT，顺序会变
        if p1 ~= "BOTTOMLEFT" and p1 ~= "TOPLEFT" then
            p2, rel2, rp2, x2, y2, p1, rel1, rp1, x1, y1 = p1, rel1, rp1, x1, y1, p2, rel2, rp2, x2, y2
        end

        local forceOnTopOrBottom
        if isOnTop then
            local offset = U1GetCfgValue("163UI_Chat", "editontop/offset") or 0
            f.editBox:ClearAllPoints()
            f.editBox:SetPoint("BOTTOMLEFT", rel1, "TOPLEFT", x1, 20+offset)
            f.editBox:SetPoint(p2, rel2, rp2, x2, y2)
            if f.editBox:GetTop() > GetScreenHeight() + 10 then
                forceOnTopOrBottom = "bottom"
            end
        else
            f.editBox:ClearAllPoints()
            f.editBox:SetPoint("TOPLEFT", rel1, "BOTTOMLEFT", x1, -2)
            f.editBox:SetPoint(p2, rel2, rp2, x2, y2)
            if f.editBox:GetBottom() < -10 then
                forceOnTopOrBottom = "top"
            end
        end
        if forceOnTopOrBottom == "top" then
            f.editBox:ClearAllPoints()
            f.editBox:SetPoint("BOTTOMLEFT", rel1, "TOPLEFT", x1, 20)
            f.editBox:SetPoint(p2, rel2, rp2, x2, y2)
        elseif forceOnTopOrBottom == "bottom" then
            f.editBox:ClearAllPoints()
            f.editBox:SetPoint("TOPLEFT", rel1, "BOTTOMLEFT", x1, -2)
            f.editBox:SetPoint(p2, rel2, rp2, x2, y2)
        end
    end)
end

WithAllAndFutureChatFrames(function(f)
    --移动到屏幕下方的时候显示到上面
    CoreHookScript(f.editBox, "OnShow", U1_Chat_UpdateAllEditBoxPosition, true)
    --CoreHookScript(f.editBox, "OnHide", U1_Chat_UpdateAllEditBoxPosition, true)
    if f.editBox:IsShown() then U1_Chat_UpdateAllEditBoxPosition() end
end)


--自动把全角顿号改成/，但是会导致污染
if DEBUG_MODE then
    hooksecurefunc("ChatEdit_OnTextChanged", function(self, userInput)
        local text = self:GetText()
        if (userInput) then
            if text == "、" then
                self:SetText("/")
                U1Message(LOCALE_zhCN and "自动将、替换为/，但会导致安全命令失效" or "自動將、替換為/，但會導致安全命令失效")
            end
        end
    end)
end