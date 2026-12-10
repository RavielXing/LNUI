U1PLUG["DejaPRFader"] = function()

local function WaitForMouseToGoAway(self)

	if not self:IsMouseOver() then
		self:SetScript("OnUpdate", nil)
		self:SetAlpha(0)
	end
end

CompactRaidFrameManager:HookScript("OnEnter", function(self)
	self:SetScript("OnUpdate", nil)
	self:SetAlpha(1)
end)

CompactRaidFrameManager:HookScript("OnLeave", function(self)

	if self.collapsed then
		self:SetScript("OnUpdate", WaitForMouseToGoAway)
	end
end)

local function CheckMouseOver(self)
	local handler

	if self:IsMouseOver() and not self.collapsed then
		handler = self:GetScript("OnEnter")
	else
		handler = self:GetScript("OnLeave")
	end

	if handler then handler(self) end
end

hooksecurefunc("CompactRaidFrameManager_Collapse", function(self) CheckMouseOver(CompactRaidFrameManager) end)
hooksecurefunc("CompactRaidFrameManager_Expand", function(self) CheckMouseOver(CompactRaidFrameManager) end)
CompactRaidFrameManager:HookScript("OnShow", function(self) CheckMouseOver(CompactRaidFrameManager) end)
end