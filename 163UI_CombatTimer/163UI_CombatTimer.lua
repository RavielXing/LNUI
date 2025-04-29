local addon = ...
--/run ObjectiveTrackerBonusBannerFrame_PlayBanner(ObjectiveTrackerBonusBannerFrame, 41318)
local GetTime = GetTime

local U1CT = WW:Frame("U1CT", UIParent):Size(130, 27):TOP(0, -23) -- 宽度改为130以容纳图标
:CreateTexture():Key("bg"):ALL():SetAtlas("search-select"):up()
:CreateFontString():Key("text"):CENTER():SetFont(NumberFontNormal:GetFont(), "18", "OUTLINE")
:SetText("0.00"):SetTextColor(255,255,0):up()
-- 新增阵营图标
:CreateTexture():Key("LeftFaction"):Size(20,20):SetPoint("RIGHT", U1CT.text, "LEFT", -5, 0):up()
:CreateTexture():Key("RightFaction"):Size(20,20):SetPoint("LEFT", U1CT.text, "RIGHT", 5, 0):up()
:CreateAnimationGroup():Key("Anim"):SetLooping("BOUNCE")
:CreateAnimation("Scale"):SetChildKey("bg"):SetDuration(0.2):SetScaleFrom(0.8, 1):SetScaleTo(1, 1):up()
:CreateAnimation("Alpha"):SetChildKey("bg"):SetDuration(0.2):SetFromAlpha(0.5):SetToAlpha(1):up()
:up():un()

-- 设置阵营图标
local faction = UnitFactionGroup("player")
local factionTexture
if faction == "Alliance" then
	factionTexture = "Interface\\FriendsFrame\\PlusManz-Alliance"
elseif faction == "Horde" then
	factionTexture = "Interface\\FriendsFrame\\PlusManz-Horde"
end

function U1CT_SetFactionTexture()
	if U1GetCfgValue(addon, "show_faction_icon", true) then
		U1CT.LeftFaction:SetTexture(factionTexture)
		U1CT.RightFaction:SetTexture(factionTexture)
		CombatTimerEnterBanner.LeftFaction:SetTexture(factionTexture)
		CombatTimerEnterBanner.RightFaction:SetTexture(factionTexture)
		CombatTimerLeaveBanner.LeftFaction:SetTexture(factionTexture)
		CombatTimerLeaveBanner.RightFaction:SetTexture(factionTexture)
		U1CT.LeftFaction:Show()
		U1CT.RightFaction:Show()
		CombatTimerEnterBanner.LeftFaction:SetWidth(CombatTimerEnterBanner.LeftFaction:GetHeight())
		CombatTimerEnterBanner.RightFaction:SetWidth(CombatTimerEnterBanner.RightFaction:GetHeight())
		CombatTimerLeaveBanner.LeftFaction:SetWidth(CombatTimerLeaveBanner.LeftFaction:GetHeight())
		CombatTimerLeaveBanner.RightFaction:SetWidth(CombatTimerLeaveBanner.RightFaction:GetHeight())
	else
		U1CT.LeftFaction:SetTexture("")
		U1CT.RightFaction:SetTexture("")
		CombatTimerEnterBanner.LeftFaction:SetTexture("")
		CombatTimerEnterBanner.RightFaction:SetTexture("")
		CombatTimerLeaveBanner.LeftFaction:SetTexture("")
		CombatTimerLeaveBanner.RightFaction:SetTexture("")
		U1CT.LeftFaction:Hide()
		U1CT.RightFaction:Hide()
		CombatTimerEnterBanner.LeftFaction:SetWidth(0)
		CombatTimerEnterBanner.RightFaction:SetWidth(0)
		CombatTimerLeaveBanner.LeftFaction:SetWidth(0)
		CombatTimerLeaveBanner.RightFaction:SetWidth(0)
	end
end
U1CT_SetFactionTexture()

CoreUIMakeMovable(U1CT)

U1CT.onUpdate = function(self, elapsed)
    local now = GetTime()
    local combat = now - self.start
    if combat < 60 then
        self.text:SetFormattedText("%.2f", combat)
    else
        self.text:SetFormattedText("%d:%04.1f", combat / 60, combat % 60)
    end
    -- 确保图标始终可见
    self.LeftFaction:Show()
    self.RightFaction:Show()
end

function U1CT_PlayBanner(enter)
    local banner, title, label
    if enter then
        banner = CombatTimerEnterBanner
        CombatTimerLeaveBanner:Hide()
        title = U1GetCfgValue(addon, "enter_anim/title", true) or ""
        label = U1GetCfgValue(addon, "enter_anim/label", true) or LOCALE_zhCN and "进入战斗" or "進入戰鬥"
    else
        banner = CombatTimerLeaveBanner
        CombatTimerEnterBanner:Hide()
        title = U1GetCfgValue(addon, "leave_anim/title", true) or LOCALE_zhCN and "离开战斗" or "離開戰鬥"
    end

    banner:Show()
    banner.Title:SetText(title);
    banner.TitleFlash:SetText(title);
    if label then banner.BonusLabel:SetText(label); end

    local trackerFrame = U1CT:IsVisible() and U1CT or banner
    local x, y = trackerFrame:GetCenter()
    local xb, yb = banner:GetCenter()
    local xOffset = (x - xb) * 0.8
    local yOffset = (y - yb) * 0.8
    banner.Anim.BG1Translation:SetOffset(xOffset, yOffset);
    banner.Anim.TitleTranslation:SetOffset(xOffset, yOffset);
    banner.Anim.LeftFactionTranslation:SetOffset(xOffset, yOffset);
    banner.Anim.RightFactionTranslation:SetOffset(xOffset, yOffset);
    if label then
        banner.Anim.BonusLabelTranslation:SetOffset(xOffset, yOffset);
        banner.Anim.IconTranslation:SetOffset(xOffset, yOffset);
    end
    banner:Show();
    banner.Anim:Stop();
    banner.Anim:Play();
end

function U1CT_PlaySound(enter)
    if enter then
        local ogg = U1GetCfgValue(addon, "enter_sound/ogg")
        PlaySoundFile(ogg)
    else
        PlaySound(7963)
    end
end

function U1CT_StartTimer(start)
    if start then
        U1CT.start = GetTime()
        U1CT:SetScript("OnUpdate", U1CT.onUpdate)
        U1CT.text:SetTextColor(0,255,0)
        U1CT.Anim:Play()
    else
        U1CT.start = nil
        U1CT.text:SetTextColor(255,255,0)
        U1CT:SetScript("OnUpdate", nil)
        U1CT.Anim:Stop()
        -- 离开战斗时保持图标显示
        U1CT.LeftFaction:Show()
        U1CT.RightFaction:Show()
    end
end

U1CT_Enter = function(encounter)
    if encounter then U1CT.encounter = true end
    if U1CT.start then return end

    U1CT_StartTimer(true)

    if U1GetCfgValue(addon, "enter_anim") then
        U1CT_PlayBanner(true)
    end

    if U1GetCfgValue(addon, "enter_sound") then
        U1CT_PlaySound(true)
    end
end

function U1CT_IsSolo()
    return not IsInGroup() or (GetNumGroupMembers() == 1 and not UnitExists("party1") and not UnitExists("raid1"))
end

function U1CT_Leave(encounter)
    if not U1CT.start then return end
    if U1CT.encounter and not encounter and not U1CT_IsSolo() then return end
    U1CT.encounter = nil

    U1CT_StartTimer(false)

    if U1GetCfgValue(addon, "leave_anim") then
        U1CT_PlayBanner(false)
    end

    if U1GetCfgValue(addon, "leave_sound") then
        U1CT_PlaySound(false)
    end
end

U1CT:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_REGEN_DISABLED" or event == "ENCOUNTER_START" then
        U1CT_Enter(event == "ENCOUNTER_START")
    elseif event == "PLAYER_REGEN_ENABLED" or event == "ENCOUNTER_END" then
        U1CT_Leave(event == "ENCOUNTER_END")
    end
end)

U1CT.tooltipTitle = LOCALE_zhCN and "战斗计时" or "戰鬥計時"
U1CT.tooltipLines = LOCALE_zhCN and "战斗计时`进入/离开战斗提示`记录战斗持续时间`<右键点击>进行设置" or "戰鬥計時`進入/離開戰鬥提示`記錄戰鬥持續時間`<右鍵點擊>進行設置"
U1CT:SetScript("OnEnter", function()
    if InCombatLockdown() then return end
    CoreUIShowTooltip(U1CT, "ANCHOR_BOTTOM")
end)
U1CT:SetScript("OnLeave", function(self) if GameTooltip:GetOwner() == self then GameTooltip:Hide() end end)
U1CT:HookScript("OnMouseUp", function(self, button)
    if button == "RightButton" and not InCombatLockdown() then
        UUI.OpenToAddon("163UI_CombatTimer", true)
    end
end)