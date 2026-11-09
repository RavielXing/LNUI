

local _, addon = ...
local PinController = addon.MapPinController;
local WorldMapFrame = WorldMapFrame;


local Processor = {};
Processor.dbKey = "WorldMapPin_PlayerPing";
Processor.shouldChangeTexture = true;


function Processor:OnMapChanged(uiMapID, mapScale)
	if not self.enabled then return end;

	local changeTexture = self.shouldChangeTexture;
	if changeTexture then
		self.shouldChangeTexture = nil;
	end

	for pin in (WorldMapFrame:EnumeratePinsByTemplate("GroupMembersPinTemplate")) do
		pin:StartPlayerPing(2.75, 0.5);

		if changeTexture then
			pin:SetPlayerPingTexture(Enum.PingTextureType.Center, "Interface/AddOns/Plumber/Art/MapPin/UI-Minimap-Ping-Center", 32, 32);    
			pin:SetPlayerPingTexture(Enum.PingTextureType.Expand, "Interface/AddOns/Plumber/Art/MapPin/UI-Minimap-Ping-Expand", 64, 64);    
			pin:SetPlayerPingTexture(Enum.PingTextureType.Rotation, "Interface/AddOns/Plumber/Art/MapPin/UI-Minimap-Ping-Rotate", 128, 128);  
		end
	end
end

function Processor:OnModifiderStateChanged()
	self:OnMapChanged();
end


PinController:AddMapProcessor(Processor);


do
	local function EnableModule(state)
		PinController:RequestLoadSettings();
	end

	local moduleData = {
		name = addon.L["ModuleName PlayerPing"],
		dbKey = Processor.dbKey,
		description = addon.L["ModuleDescription PlayerPing"],
		toggleFunc = EnableModule,
		categoryID = 1,
		uiOrder = 1102,
		moduleAddedTime = 1761240000,
		categoryKeys = {"Map"},
	};

	addon.ControlCenter:AddModule(moduleData);
end
