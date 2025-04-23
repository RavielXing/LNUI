U1PLUG["DragonSpeed"] = function()

local _, _, home, world = GetNetStats()
local last = 0
local lastLag = 0
local tick = 0
local factor = 1 -- 8.1
local width, height = 100, 20

local events = { 'OnUpdate' }

local vigorFrame = _G["EncounterBar"]
local speedFrame = CreateFrame("Frame", "SpeedFrame", vigorFrame)

speedFrame:SetSize(width, height)
speedFrame:SetPoint("BOTTOM", vigorFrame, "BOTTOM", 0, 0)
speedFrame:SetFrameStrata("HIGH")
speedFrame:SetFrameLevel(10)

speedFrame.background = speedFrame:CreateTexture(nil, "BACKGROUND")
speedFrame.background:SetSize(width, height)
speedFrame.background:SetPoint("CENTER", speedFrame, "CENTER", 0, -18)
speedFrame.background:SetTexture("Interface\\AddOns\\LNui\\bg.tga")
speedFrame.background:SetTexCoord(0, 0.703125, 0, 0.90625)

speedFrame.text = speedFrame:CreateFontString(nil, "OVERLAY")
speedFrame.text:SetFont(STANDARD_TEXT_FONT, 14, "OUTLINE")
speedFrame.text:SetPoint("CENTER", speedFrame, "CENTER", 0, -18)
speedFrame.text:SetTextColor(1, 1, 1)
speedFrame.text:SetText("")

function compute(self, elapsed)
	last = last + elapsed
	lastLag = lastLag + elapsed

	if lastLag >= 10 then
		_, _, home, world = GetNetStats()
		lastLag = 0
	end

	if last >= 1 then
		local isGliding, canGlide, forwardSpeed = C_PlayerInfo.GetGlidingInfo()
		if isGliding and canGlide and forwardSpeed and forwardSpeed > 1 then
			local speed = math.floor(forwardSpeed) * factor
			if forwardSpeed * factor > 100 * factor then
				speed = '> ' .. (100 * factor)
			end
			speedFrame.text:SetText(speed .. '%')
			if forwardSpeed * factor > 60 * factor then
				speedFrame.text:SetTextColor(0, 0.9 , 1)
			elseif forwardSpeed * factor > 45 * factor then
				speedFrame.text:SetTextColor(1, 1, 0)
			else
				speedFrame.text:SetTextColor(1, 0.3, 0.3)
			end
			speedFrame.background:Show()
		else
			speedFrame.text:SetTextColor(1, 1, 1)
			speedFrame.text:SetText("")
			speedFrame.background:Hide()
		end
		last = 0
	end
end

for _, event in pairs(events) do
	speedFrame:SetScript(event, compute)
end

--坐骑动画特效，作者：雨夜独行客
do
    local function GetFillUpFramesVisInfoData(widgetID)
        local widgetInfo = C_UIWidgetManager.GetFillUpFramesWidgetVisualizationInfo(widgetID)
        if widgetInfo and widgetInfo.shownState ~= Enum.WidgetShownState.Hidden then
            if widgetID == 4460 then
                widgetInfo.textureKit = "dragonriding_sgvigor"
                widgetInfo.frameTextureKit = "gold" -- "dark","gold","silver","bronze"四种样式选择，替换"gold"就可以
            end
            return widgetInfo
        end
    end

    local widgetTypeInfo = UIWidgetManager:GetWidgetTypeInfo(Enum.UIWidgetVisualizationType.FillUpFrames)
    if widgetTypeInfo then
        widgetTypeInfo.visInfoDataFunction = GetFillUpFramesVisInfoData
    end
end

end