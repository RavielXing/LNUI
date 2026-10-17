--[[
	AUTO REPAIR FUNCTIONALITY
	Automatically repairs equipment when visiting merchants.
]]--
local _, ptable = ...
local _ = nil

-- [[ hooking Merchant Frame ]]--
local function IsSecretValue(value)
	return issecretvalue and issecretvalue(value)
end

local function RefreshMerchantFrameState()
	AutoTurnIn:HandleMerchantDeferred()
end

local function DeferMerchantFrameRefresh()
	AutoTurnIn:DeferHookAction("merchant-frame", RefreshMerchantFrameState)
end

hooksecurefunc(MerchantFrame, "Show", DeferMerchantFrameRefresh)
hooksecurefunc(MerchantFrame, "Hide", DeferMerchantFrameRefresh)

function AutoTurnIn:HandleMerchantDeferred()
	if not MerchantFrame then
		return
	end

	local shown = MerchantFrame:IsShown()
	if IsSecretValue(shown) then
		return
	end

	if not shown then
		self.defer.merchant.repair = false
		return
	end

	if not self.db or not self.db.profile or not self.db.profile.enabled then
		return
	end

	if self.db.profile.auto_repair and CanMerchantRepair() then
		self:RepairEquipment()
	end
end

function AutoTurnIn:RepairEquipment()
	local repairCost, canRepair = GetRepairAllCost()
	if not canRepair or not repairCost or repairCost <= 0 then
		return
	end

	local useGuildMoney = false
	if CanGuildBankRepair() then
		local withdrawLimit = GetGuildBankWithdrawMoney() or 0
		local guildMoney = GetGuildBankMoney() or 0
		-- Blizzard uses a negative limit for unlimited withdrawals. Large unsigned
		-- limits also pass the cost comparison; nil and NaN do not grant access.
		useGuildMoney = guildMoney >= repairCost
			and (withdrawLimit < 0 or withdrawLimit >= repairCost)
	end

	if not useGuildMoney and GetMoney() < repairCost then
		return
	end

	RepairAllItems(useGuildMoney)
	self:Print("Repaired for:", C_CurrencyInfo.GetCoinTextureString(repairCost))
	if self.db.profile.debug then
		self:DebugPrint(useGuildMoney and "Repair used guild funds" or "Repair used personal funds")
	end
end
