local _, GF = ...
GF = GF.GF or GF
local UI = GF.UI

-- Modal emphasis is brightness, independent of the window's entrance/exit alpha.
-- A lease per owner prevents one closing dialog from undimming another dialog.
local function contentTop(frame, excluded, strata)
	local top = frame:GetFrameLevel()
	if frame.GetChildren then
		for _, child in ipairs({ frame:GetChildren() }) do
			if child ~= excluded and child:IsShown()
				and child:GetFrameStrata() == strata then
				top = math.max(top, contentTop(child, excluded, strata))
			end
		end
	end
	return top
end

function UI.GetPanelContentTop(frame)
	local dimmer = frame._gfPanelDimmer
	return contentTop(frame, dimmer and dimmer.frame, frame:GetFrameStrata())
end

function UI.RefreshPanelDimmer(frame)
	local dimmer = frame and frame._gfPanelDimmer
	if not dimmer then return end
	dimmer.frame:SetFrameStrata(frame:GetFrameStrata())
	dimmer.frame:SetFrameLevel(UI.GetPanelContentTop(frame) + 1)
	return dimmer.frame:GetFrameLevel()
end

local function finish(dimmer)
	dimmer.frame:SetScript("OnUpdate", nil)
	dimmer.value = dimmer.target
	dimmer.frame:SetAlpha(dimmer.value)
	dimmer.active = dimmer.value > 0
	if not dimmer.active then dimmer.frame:Hide() end
end

local function createDimmer(frame)
	local shade = CreateFrame("Frame", nil, frame)
	shade:SetAllPoints(frame)
	shade:EnableMouse(false)
	shade:SetAlpha(0)
	local fill = shade:CreateTexture(nil, "OVERLAY")
	fill:SetAllPoints(shade)
	fill:SetColorTexture(0, 0, 0, 1)
	shade:Hide()
	local dimmer = { frame = shade, owners = {}, value = 0, target = 0 }
	frame._gfPanelDimmer = dimmer
	frame:HookScript("OnHide", function() finish(dimmer) end)
	frame:HookScript("OnShow", function()
		UI.RefreshPanelDimmer(frame)
		finish(dimmer)
		if dimmer.active then shade:Show() end
	end)
	return dimmer
end

function UI.SetPanelDimmed(frame, owner, dimmed)
	if not frame or not owner then return false end
	local dimmer = frame._gfPanelDimmer
	if not dimmer and not dimmed then return true end
	dimmer = dimmer or createDimmer(frame)
	dimmer.owners[owner] = dimmed and true or nil
	local style = GF.PANEL_DIM_STYLE
	local target = next(dimmer.owners) and (1 - style.brightness) or 0
	UI.RefreshPanelDimmer(frame)
	if target ~= dimmer.target then
		dimmer.target = target
		dimmer.active = true
		dimmer.frame:Show()
		local start, elapsed = dimmer.value, 0
		local duration = target > start and style.fadeIn or style.fadeOut
		if not frame:IsShown() or duration <= 0 then
			finish(dimmer)
		else
			dimmer.frame:SetScript("OnUpdate", function(_, delta)
				elapsed = elapsed + delta
				local t = math.min(elapsed / duration, 1)
				dimmer.value = start + (target - start) * t * t * (3 - 2 * t)
				dimmer.frame:SetAlpha(dimmer.value)
				if t == 1 then finish(dimmer) end
			end)
		end
	end
	if UI.ApplySatelliteFrameLayers then UI.ApplySatelliteFrameLayers() end
	return true
end
