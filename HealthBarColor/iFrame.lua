-- 系统头像增强iTiny，https://nga.178.com/read.php?tid=4445779&fav=:F531F5C92，作者：nj55top @ NGA

local colorbyclass = false									-- 血条按职业着色
local iURCEnable = false								    -- 队友/目标/焦点超出治疗范围，框体变淡（仅作用于治疗职业）
local showPlayerSpeed = false								-- 显示玩家移动速度
local showTargetSpeed = false								-- 显示目标移动速度

function SetNameColor(frame)
	if frame.name and frame.unit then
		local color = UnitIsPlayer(frame.unit) and RAID_CLASS_COLORS[select(2, UnitClass(frame.unit))] or NORMAL_FONT_COLOR
		frame.name:SetTextColor(color.r, color.g, color.b)
	end
end

hooksecurefunc("UnitFrame_Update", function(self)
	if self.name and self.unit then
		SetNameColor(self)
	end
end)


function CreateBarPctText(frame, ap, rp, x, y, height)
	local bar = frame.healthbar
	if bar then
		bar.pctText = frame:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
		bar.pctText:SetPoint(ap, bar, rp, x, y)
		bar.pctText:SetTextHeight(height or 12)
		frame.addPctText = true
	end
end

function CreateClassIcon(parent, scale, ap, rp, x, y)
	local icon = CreateFrame("Button", nil, parent)
	icon:Hide()
	icon:SetWidth(33*scale)
	icon:SetHeight(33*scale)
	icon:SetFrameLevel(parent:GetFrameLevel()+3)
	icon:SetPoint(ap, parent, rp, x, y)

	icon.tex = icon:CreateTexture(nil, "BACKGROUND")
	icon.tex:SetWidth(20*scale)
	icon.tex:SetHeight(20*scale)
	icon.tex:SetTexture("Interface\\TargetingFrame\\UI-Classes-Circles")
	icon.tex:SetPoint("CENTER")

	icon.lay = icon:CreateTexture(nil, "OVERLAY")
	icon.lay:SetWidth(54*scale)
	icon.lay:SetHeight(54*scale)
	icon.lay:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
	icon.lay:SetPoint("TOPLEFT")

	return icon
end

CreateBarPctText(PlayerFrame, "LEFT", "RIGHT", 4, 0, 14)
-- PlayerName:SetTextHeight(13)

CreateBarPctText(PetFrame, "LEFT", "RIGHT", 4, 0)
-- PetName:SetTextHeight(12)
PetFrameHealthBarText:SetTextHeight(9)
PetFrameManaBarText:SetTextHeight(9)

CreateBarPctText(TargetFrame, "RIGHT", "LEFT", -4, 0, 14)
-- TargetFrame.TargetFrameContent.TargetFrameContentMain.Name:SetTextHeight(13)
TargetFrame.TargetFrameContent.TargetFrameContentContextual.NumericalThreat.text:SetTextHeight(10)
CreateBarPctText(TargetFrameToT, "BOTTOMRIGHT", "TOPRIGHT", 0, 16)
-- TargetFrameToT.Name:SetTextHeight(12)

CreateBarPctText(FocusFrame, "RIGHT", "LEFT", 0, 0, 13)
CreateBarPctText(FocusFrameToT, "BOTTOMRIGHT", "TOPRIGHT", 0, 15)

for i = 1, MAX_BOSS_FRAMES do
	local bossFrame = _G["Boss"..i.."TargetFrame"]
	CreateBarPctText(bossFrame, "BOTTOMLEFT", "TOPRIGHT", 17, 17, 14)
	bossFrame.TargetFrameContent.TargetFrameContentContextual.NumericalThreat.text:SetTextHeight(10)
end

TargetFrame.icon = CreateClassIcon(TargetFrame, 1, "TOPRIGHT", "TOPRIGHT", -14, -5)
TargetFrame.icon:SetScript("OnClick", function()
	if InCombatLockdown() then return end
	InitiateTrade("target")
end)
-- 添加鼠标提示：点击交易
TargetFrame.icon:EnableMouse(true)
TargetFrame.icon:SetScript("OnEnter", function(self)
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	GameTooltip:SetText("点击交易")
	GameTooltip:Show()
end)
TargetFrame.icon:SetScript("OnLeave", function(self)
	GameTooltip:Hide()
end)

hooksecurefunc(TargetFrame, "Update", function(self)
	if not UnitExists(self.unit) then return end
	local type, color
	if UnitIsPlayer(self.unit) then
		if self.icon then
			local coord = CLASS_ICON_TCOORDS[select(2, UnitClass(self.unit))]
			self.icon.tex:SetTexCoord(unpack(coord))
			self.icon:Show()
		end
		type = UnitRace(self.unit)
		if UnitFactionGroup(self.unit) == UnitFactionGroup("player") then
			color = GREEN_FONT_COLOR
		else
			color = RED_FONT_COLOR
		end
	else
		if self.icon then self.icon:Hide() end
		type = UnitCreatureType(self.unit) or ""
		if UnitCanAttack(self.unit, "player") then
			color = UnitPlayerControlled(self.unit) and ORANGE_FONT_COLOR or YELLOW_FONT_COLOR
		else
			color = HIGHLIGHT_FONT_COLOR
		end
	end
	if self.type then
		self.type:SetText(type)
		self.type:SetTextColor(color.r, color.g, color.b)
	end
end)

local hasTarget, updateElapsed, lastPlayerSpeed, lastTargetSpeed

local healingSpell = { ["德鲁伊"]   = "回春术",
					   ["牧师"]     = "快速治疗",
					   ["圣骑士"]   = "圣光闪现",
					   ["萨满祭司"] = "治疗之涌",
					   ["武僧"]     = "活血术",
					   ["唤魔师"]   = "活化烈焰"  }
local iURCSpell = healingSpell[UnitClass("player")] or nil

local function rangeCheck(frame, isParty)
	if not frame:IsShown() or not frame.unit then return end
	local outRange
	if isParty then
		if UnitIsUnit(frame.unit, PlayerFrame.unit) then return end
		outRange = not UnitInRange(frame.unit)
	else
		if not iURCSpell then return end
		outRange = C_Spell.IsSpellInRange(iURCSpell, frame.unit) == false
	end
	if outRange then
		frame:SetAlpha(0.5)
	else
		frame:SetAlpha(1)
	end
end

local function GetSpeedText(speed)
	local text = ""
	if speed and speed > 0 then
		text = format("|cffffff00%d%%|r", speed * 100 / 7 + 0.5)
	end
	return text
end

local iFrame = CreateFrame("Frame")
iFrame:RegisterEvent("PLAYER_TARGET_CHANGED")

iFrame:SetScript("OnEvent", function(self, event, ...)
	-- if event == "PLAYER_TARGET_CHANGED" then
		-- hasTarget = UnitExists("target") and not UnitIsUnit("vehicle", "target")
	-- end
end)

PlayerFrame.speed = PlayerFrame:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
PlayerFrame.speed:SetPoint("LEFT", PlayerFrame.manabar, "RIGHT", 5, 0)
TargetFrame.speed = TargetFrame:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
TargetFrame.speed:SetPoint("RIGHT", TargetFrame.manabar, "LEFT", -5, 0)

iFrame:SetScript("OnUpdate", function(self, elapsed)
	updateElapsed = (updateElapsed or 0) + elapsed
	if updateElapsed > TOOLTIP_UPDATE_TIME then
		updateElapsed = 0
		if iURCEnable then
			rangeCheck(TargetFrame)
			rangeCheck(FocusFrame)
			for frame in PartyFrame.PartyMemberFramePool:EnumerateActive() do
				rangeCheck(frame, true)
			end
		end
		if showPlayerSpeed then
			local isGliding, canGlide, forwardSpeed = C_PlayerInfo.GetGlidingInfo()
			local playerSpeed = isGliding and forwardSpeed or GetUnitSpeed(PlayerFrame.unit)
			if lastPlayerSpeed ~= playerSpeed then
				lastPlayerSpeed = playerSpeed
				PlayerFrame.speed:SetText(GetSpeedText(playerSpeed))
			end
		end
		if showTargetSpeed then
			local targetSpeed = (Exists("target") and not UnitIsUnit("vehicle", "target")) and GetUnitSpeed("target") or nil
			if lastTargetSpeed ~= targetSpeed then
				lastTargetSpeed = targetSpeed
				TargetFrame.speed:SetText(GetSpeedText(targetSpeed))
			end
		end
	end
end)


------Debuff图标大小-------------
hooksecurefunc("TargetFrame_UpdateDebuffAnchor", function(_, buff)
    local auraInstanceID = buff.auraInstanceID
    local aqqa = C_UnitAuras.GetAuraDataByAuraInstanceID("target", auraInstanceID)
    if aqqa and aqqa["sourceUnit"] == "player" then
        buff:SetSize(28,28) --这里改大小
    end
end)

--头像框架上伤害数字大小
-- PlayerFrame.PlayerFrameContent.PlayerFrameContentMain.HitIndicator.HitText:SetFont(SystemFont_Outline_Small:GetFont(), 30, "OUTLINE")

-- 头像隐藏伤害治疗数字
PlayerFrame:UnregisterEvent("UNIT_COMBAT")PetFrame:UnregisterEvent("UNIT_COMBAT")

--屏蔽宠物框架上伤害数字
PetHitIndicator:SetText(nil)
PetHitIndicator.SetText = function() end

-- 隐藏目标框体名字下的蓝色背景颜色
TargetFrame.TargetFrameContent.TargetFrameContentMain.ReputationColor:Hide();

-- 简化头像血量字体为中文格式
local f = function(v)
    if (v <= 0) then 
        return ""
    end
    
    local absV = math.abs(v)
    local formatStr, formattedValue
    
    if (absV >= 1e9) then
        formatStr = LOCALE_zhCN and "%.1f亿" or "%.1f億"
        formattedValue = v / 1e8
    elseif (absV >= 1e8) then
        formatStr = LOCALE_zhCN and "%.2f亿" or "%.2f億"
        formattedValue = v / 1e8
    elseif (absV >= 1e5) then
        formatStr = LOCALE_zhCN and "%.1f万" or "%.1f萬"
        formattedValue = v / 1e4
    elseif (absV >= 1e4) then
        formatStr = LOCALE_zhCN and "%.2f万" or "%.2f萬"
        formattedValue = v / 1e4
    else
        formatStr = "%d"
        formattedValue = v
    end
    
    return string.format(formatStr, formattedValue)
end

local updateTextString=function(s)
        if not GetCVarBool("statusTextPercentage") then
            if    s.TextString and s.currValue then
                s.TextString:SetText(f(s:GetValue()))
            end
            if    s.RightText and s.currValue then
                s.RightText:SetText(f(s:GetValue()))
            end
        end
end

-- 方案一：全局显示
hooksecurefunc("UnitFrameHealthBar_OnUpdate", updateTextString)--血量
hooksecurefunc("UnitFrameManaBar_OnUpdate", updateTextString)--蓝量

-- 方案二：只头像和目标显示
-- hooksecurefunc(PlayerFrame_GetHealthBar(),"UpdateTextString",updateTextString)
hooksecurefunc(TargetFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBar,"UpdateTextString",updateTextString)
-- hooksecurefunc(PlayerFrame_GetManaBar(), "UpdateTextString", updateTextString)
hooksecurefunc(TargetFrame.TargetFrameContent.TargetFrameContentMain.ManaBar, "UpdateTextString", updateTextString)