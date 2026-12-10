if not (PlayerPowerBarAlt or UIWidgetPowerBarContainerFrame) then return end
local AddonName, Addon = ...
local L = LibStub('AceLocale-3.0'):GetLocale(AddonName)
local PowerBar = Addon:CreateClass('Frame', Addon.Frame)

function PowerBar:New()
	local frame = PowerBar.proto.New(self, 'encounter')
	frame:SetShowInOverrideUI(true)
	frame:SetShowInPetBattleUI(true)
	frame:Layout()

	return frame
end

function PowerBar:GetDisplayName()
	return L.EncounterBarDisplayName
end

function PowerBar:GetDefaults()
	return { point = 'CENTER', displayLayer = 'HIGH' }
end

PowerBar:Extend('OnCreate', function(self)
	self.frames = {}
	local ppb = PlayerPowerBarAlt

	if ppb then
		self:AttachChild(ppb)

		if type(ppb.SetupPlayerPowerBarPosition) == "function" then
			hooksecurefunc(ppb, "SetupPlayerPowerBarPosition", function(bar)
				self:AttachChild(bar)
			end)
		end

		if type(UnitPowerBarAlt_SetUp) == "function" then
			hooksecurefunc("UnitPowerBarAlt_SetUp", function(bar)

				if bar.isPlayerBar then
					self:AttachChild(bar)
				end
			end)
		end

		ppb:HookScript("OnSizeChanged", function() self:Layout() end)
		self.frames[#self.frames + 1] = ppb
	end

	local uiPowerBar = UIWidgetPowerBarContainerFrame

	if uiPowerBar then
		self:AttachChild(uiPowerBar)
		uiPowerBar:HookScript("OnSizeChanged", function() self:Layout() end)
		self.frames[#self.frames + 1] = uiPowerBar
	end
end)

function PowerBar:Layout()
	local width, height = 0, 0

	for _, frame in pairs(self.frames) do
		local w, h = frame:GetSize()
		width = math.max(w, width)
		height = math.max(h, height)
	end

	if width > 0 and height > 0 then
		local pW, pH = self:GetPadding()
		self:TrySetSize(width + pW, height + pH)
	else
		self:TrySetSize(36 * 6, 36)
	end
end

local PowerBarModule = Addon:NewModule('EncounterBar', 'AceEvent-3.0')

function PowerBarModule:Load()

	if self.frame == nil then
		self.frame = PowerBar:New()
	end
end

function PowerBarModule:Unload()

	if self.frame then
		self.frame:Free()
		self.frame = nil
	end
end

function PowerBarModule:OnFirstLoad()
	local ppb = PlayerPowerBarAlt

	if ppb then
		ppb:SetMovable(true)
		ppb:SetUserPlaced(true)

		if not Addon:IsGameType("standard") then
			ppb.ignoreFramePositionManager = true
		end

		self:RegisterEvent("PLAYER_LOGOUT")
	end
end

function PowerBarModule:PLAYER_LOGOUT()
	local ppb = PlayerPowerBarAlt

	if ppb then
		ppb:SetUserPlaced(false)
	end
end

Addon.EncounterBar = PowerBar
