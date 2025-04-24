local _, ns = ...

local function CreateShadow(f)
	if shadow then return end
	local color = RAID_CLASS_COLORS[select(2, UnitClass("player"))]
	local shadow = CreateFrame("Frame", nil, f, "BackdropTemplate")
	shadow:SetFrameLevel(0)
	shadow:SetFrameStrata(f:GetFrameStrata())
	shadow:SetPoint("TOPLEFT", -4, 4)
	shadow:SetPoint("BOTTOMRIGHT", 4, -4)
	shadow:SetBackdrop{edgeFile = 'Interface\\Buttons\\WHITE8x8',edgeSize = 2}--lnui
	shadow:SetBackdropBorderColor(0, 1, 1, 1)
	shadow:Hide()
	return shadow
end

function ns.UpdateBorderColor(unitFrame,info)
	if unitFrame:IsForbidden() then return end
	if not unitFrame.unit then return end

	if not unitFrame.PCBorder then
		unitFrame.PCBorder = CreateShadow(unitFrame.healthBar)
	end
	if UnitIsUnit(unitFrame.unit, "mouseover") then
		unitFrame.PCBorder:Show()
		
	else
		unitFrame.PCBorder:Hide()
	end	
end

hooksecurefunc(GameTooltip,"SetWorldCursor", function(frame)
	if not PlateColorDB.mGlow then return end
	if frame:IsForbidden() then return end
	C_Timer.After(0,function()
		for i, namePlate in ipairs(C_NamePlate.GetNamePlates()) do
			ns.UpdateBorderColor(namePlate.UnitFrame)
		end
	end)
end)