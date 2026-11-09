
local InCombatLockdown = InCombatLockdown
local IsFlying = IsFlying
local GetSpecialization = GetSpecialization
local GetNumSpecializations = GetNumSpecializations
local GetSpecializationInfo = GetSpecializationInfo

local _, addon = ...
local L = addon.L

local talentList = {}
local initialized = false

local function InitSpecializationList()
    if initialized then return end  

    local talentNum = GetNumSpecializations()
    for i = 1, talentNum do
        local specID, specName, specDescription, specIcon, specRole, specClass = GetSpecializationInfo(i)
        if specIcon == 132115 then specIcon = 132122	
        elseif specIcon == 132276 then specIcon = 1378702 end	
        talentList[i] = { icon = specIcon, name = specName, desc = specDescription }
    end
    initialized = true
end

local button = addon:CreateActionButton("TalentSwitch", L["switch talents"])
C_Timer.After(0.2, function ()
	InitSpecializationList()
	button:SetScrollable(talentList, 'macro')
end)

button:SetFlyProtect(nil)
button:SetScript("OnClick", function(self)
	if not InCombatLockdown() and not IsFlying() and self.index ~= GetSpecialization() then
		C_SpecializationInfo.SetSpecialization(self.index)
	end
end)

function button:OnValidate()
	return GetNumSpecializations() > 1
end

local function ValidateButton()
	if button:IsEnabled() and button:OnValidate() then
		button:Show()
	else
		button:Hide()
	end
end

function button:OnTalentUpdate(combat)
	if not combat then
		ValidateButton()
	end

	if self:OnValidate() then
		self:UpdateTimer()
	end
end

function button:OnTooltipText(tooltip)
	if not initialized or button.deferredScroll then
		InitSpecializationList()
		button:SetScrollable(talentList, 'macro')
	end

	local currentSpec = GetSpecialization()
	local index = button.index
	if not talentList[index] then return end

	if index == currentSpec then
		tooltip:AddLine(talentList[index].name..": "..talentList[index].desc, 0, 1, 0, 1 )
	else
		tooltip:AddLine(talentList[index].name..": "..talentList[index].desc, 0.6, 0.6, 0.6, 1)
	end
end

function button:OnLeaveCombat()
	ValidateButton()
end
