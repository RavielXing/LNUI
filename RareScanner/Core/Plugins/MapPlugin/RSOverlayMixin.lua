


local ADDON_NAME, private = ...


local RSConstants = private.ImportLib("RareScannerConstants")


local RSGeneralDB = private.ImportLib("RareScannerGeneralDB")
local RSConfigDB = private.ImportLib("RareScannerConfigDB")


local RSMinimap = private.ImportLib("RareScannerMinimap")


local RSUtils = private.ImportLib("RareScannerUtils")
local RSTooltip = private.ImportLib("RareScannerTooltip")

RSOverlayMixin = CreateFromMixins(RSPinMixin);

function RSOverlayMixin:OnLoad()
	RSPinMixin.OnLoad(self)
	self:SetScalingLimits(1, 1.4, 2.5);
end

function RSOverlayMixin:OnAcquired(x, y, r, g, b, poi, groupPin)
	self:SetFrameStrata("HIGH")
	self:SetFrameLevel(self:GetParent():GetFrameLevel() + 1)

	
	
	self.pin = groupPin or poi
	self.childPOI = groupPin and poi or nil
	self.x = RSUtils.FixCoord(x)
	self.y = RSUtils.FixCoord(y)
	self.Texture:SetTexture(RSConstants.OVERLAY_SPOT_TEXTURE)
	self.Texture:SetVertexColor(r, g, b, 0.9)
	self:UpdateScale()
end

function RSOverlayMixin:OnMouseEnter()
	if (not self.pin.ShowPingAnim:IsPlaying() and not self.pin:IsReputationHighlight()) then
		self.pin.ShowPingAnim:Play()
	end

	RSTooltip.Tooltip:SetOwner(self, "ANCHOR_CURSOR")
	
	if (self.childPOI) then
		RSTooltip.Tooltip:SetText(self.childPOI.name)
	elseif (self.pin.POI) then
		RSTooltip.Tooltip:SetText(self.pin.POI.name)
	else
		RSTooltip.Tooltip:SetText(self.pin.name)
	end
	RSTooltip.Tooltip:Show()
end

function RSOverlayMixin:OnMouseLeave()
	if (self.pin.ShowPingAnim and self.pin.ShowPingAnim:IsPlaying()) then
		self.pin.ShowPingAnim:Stop();
	end

	RSTooltip.Tooltip:Hide()
end

function RSOverlayMixin:OnMouseDown(button)
	if (button == "RightButton") then
		for pin in self:GetMap():EnumeratePinsByTemplate("RSOverlayTemplate") do
			if (pin ~= self and pin:GetEntityID() == self:GetEntityID()) then
				self:GetMap():RemovePin(pin)
			end
		end

		self:GetMap():RemovePin(self)
		RSGeneralDB.RemoveOverlayActive(self:GetEntityID())

		
		RSMinimap.RefreshAllData(true)
	end
end

function RSOverlayMixin:GetEntityID()
	if (self.childPOI) then
		return self.childPOI.entityID
	elseif (self.pin.POI) then
		return self.pin.POI.entityID
	else
		return self.pin.entityID
	end
end