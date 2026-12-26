local ADDON_NAME, T = ...
local S = T.shared
local EquipBestProficiencyTool, L, PROFESSION_TOOLS_BY_ID, SkinFrame, GameTooltip = S.EquipBestProficiencyTool, S.L, S.PROFESSION_TOOLS_BY_ID, S.SkinFrame, S.GameTooltip
local UPGRADE_PROF_MAP = S.UPGRADE_PROF_MAP
do
	local function StatName(st)
		local names = {P = ITEM_MOD_MULTICRAFT_SHORT, R = ITEM_MOD_RESOURCEFULNESS_SHORT, I = ITEM_MOD_INGENUITY_SHORT}
		return (st == "P" and "|cff66DD66" or st == "I" and "|cff9966EE" or "|cff66AAEE") .. (names[st] or names.R) .. "|r"
	end
	local function AddRecipeTip(frame, key)
		frame:EnableMouse(true)
		frame:SetScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetText(L(key), nil, nil, nil, nil, true)
			GameTooltip:Show()
		end)
		frame:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
	end
	local function ApplyRecipeConcentration(sf)
		if InCombatLockdown() then return end
		if not sf or sf.dfpoConcPending then return end
		sf.dfpoConcPending = true
		C_Timer.After(0, function()
			sf.dfpoConcPending = nil
			if InCombatLockdown() then return end
			if not DFCN_PatronOffersDB or not DFCN_PatronOffersDB.enableRecipeToolSwitch then return end
			if not sf.GetRecipeInfo then return end
			local recipeInfo = sf:GetRecipeInfo()
			local recipeID = recipeInfo and recipeInfo.recipeID
			if not recipeID then return end
			local concPref = DFCN_PatronOffersDB.recipeConcPref and DFCN_PatronOffersDB.recipeConcPref[recipeID]
			if not concPref then return end
			local btn
			local container = sf.Concentrate
			if container and container:IsShown() and container.ConcentrateToggleButton then
				btn = container.ConcentrateToggleButton
			end
			if not btn then
				local choices = sf.Details and sf.Details.CraftingChoicesContainer
				local concContainer = choices and choices.ConcentrateContainer
				if concContainer and concContainer:IsShown() then
					btn = concContainer.ConcentrateToggleButton
				end
			end
			if not btn or not btn:IsShown() then return end
			local transaction = sf.transaction
			if not transaction or not transaction.SetApplyConcentration or not transaction.IsApplyingConcentration then return end
			if btn.transaction and btn.transaction ~= transaction then return end
			if not btn:IsEnabled() then return end
			if btn.AtMaxQuality and btn:AtMaxQuality() then return end
			if btn.HasEnoughConcentration and not btn:HasEnoughConcentration() then return end
			if not btn:GetChecked() then
				btn:SetChecked(true)
			end
			if not transaction:IsApplyingConcentration() then
				transaction:SetApplyConcentration(true)
			end
		end)
	end
	local function FindSlotReagent(slot, entry)
		if type(entry) ~= "table" or not slot or not slot.reagents then return nil end
		for _, reagent in ipairs(slot.reagents) do
			if entry.itemID and reagent.itemID == entry.itemID then return reagent end
			if entry.currencyID and reagent.currencyID == entry.currencyID then return reagent end
		end
		return nil
	end
	local function RefreshRecipeMaterials(sf)
		if not sf then return end
		if sf.UpdateAllSlots then sf:UpdateAllSlots() end
		local event = ProfessionsRecipeSchematicFormMixin and ProfessionsRecipeSchematicFormMixin.Event
		if sf.TriggerEvent and event and event.AllocationsModified then
			sf:TriggerEvent(event.AllocationsModified)
		end
	end
	local function SnapRecipeMaterials(sf)
		if not sf or sf.dfpoMatApplying then return end
		local db = DFCN_PatronOffersDB
		if not db or not db.enableRecipeToolSwitch or type(db.recipeMatPref) ~= "table" then return end
		if not sf.GetRecipeInfo then return end
		local recipeInfo = sf:GetRecipeInfo()
		local recipeID = recipeInfo and recipeInfo.recipeID
		if not recipeID or not db.recipeMatPref[recipeID] then return end
		local transaction = sf.transaction
		local schematic = sf.recipeSchematic
		if not transaction or not transaction.GetAllocations or not schematic or not schematic.reagentSlotSchematics then return end
		local saved, total = {}, 0
		for slotIndex, slot in ipairs(schematic.reagentSlotSchematics) do
			if slot.reagentType == Enum.CraftingReagentType.Basic then
				local entries = {}
				local allocations = transaction:GetAllocations(slotIndex)
				if allocations and allocations.Enumerate then
					for _, allocation in allocations:Enumerate() do
						local reagent = allocation.GetReagent and allocation:GetReagent()
						local quantity = (allocation.GetQuantity and allocation:GetQuantity()) or 0
						if reagent and quantity > 0 then
							if reagent.itemID then
								table.insert(entries, {itemID = reagent.itemID, qty = quantity})
								total = total + 1
							elseif reagent.currencyID then
								table.insert(entries, {currencyID = reagent.currencyID, qty = quantity})
								total = total + 1
							end
						end
					end
				end
				saved[slotIndex] = entries
			end
		end
		if total > 0 then
			db.recipeMatPref[recipeID] = saved
			if transaction.SetManuallyAllocated then transaction:SetManuallyAllocated(true) end
		end
	end
	local function RestoreDefaultMaterials(sf)
		local transaction = sf and sf.transaction
		if not transaction then return end
		if transaction.SetManuallyAllocated then transaction:SetManuallyAllocated(false) end
		if Professions and Professions.AllocateAllBasicReagents and Professions.ShouldAllocateBestQualityReagents then
			Professions.AllocateAllBasicReagents(transaction, Professions.ShouldAllocateBestQualityReagents())
		end
		RefreshRecipeMaterials(sf)
	end
	local function ApplyRecipeMaterials(sf)
		if InCombatLockdown() then return end
		if not sf or sf.dfpoMatPending then return end
		sf.dfpoMatPending = true
		C_Timer.After(0, function()
			sf.dfpoMatPending = nil
			if InCombatLockdown() then return end
			local db = DFCN_PatronOffersDB
			if not db or not db.enableRecipeToolSwitch or type(db.recipeMatPref) ~= "table" then return end
			if not sf.GetRecipeInfo then return end
			local recipeInfo = sf:GetRecipeInfo()
			local recipeID = recipeInfo and recipeInfo.recipeID
			if not recipeID or recipeInfo.alwaysUsesLowestQuality then return end
			local saved = db.recipeMatPref[recipeID]
			if type(saved) ~= "table" then return end
			local transaction = sf.transaction
			local schematic = sf.recipeSchematic
			if not transaction or not transaction.GetAllocations or not transaction.SetManuallyAllocated then return end
			if not schematic or not schematic.reagentSlotSchematics then return end
			sf.dfpoMatApplying = true
			for slotIndex, slot in ipairs(schematic.reagentSlotSchematics) do
				local entries = saved[slotIndex]
				if type(entries) == "table" and slot.reagentType == Enum.CraftingReagentType.Basic then
					local allocations = transaction:GetAllocations(slotIndex)
					if allocations and allocations.Clear and allocations.Allocate then
						allocations:Clear()
						for _, entry in ipairs(entries) do
							local reagent = FindSlotReagent(slot, entry)
							if reagent and type(entry.qty) == "number" and entry.qty > 0 then
								allocations:Allocate(reagent, entry.qty)
							end
						end
					end
				end
			end
			transaction:SetManuallyAllocated(true)
			RefreshRecipeMaterials(sf)
			sf.dfpoMatApplying = nil
		end)
	end
	local function RegisterMatCapture(sf)
		if not sf or sf.dfpoMatHooked or not sf.RegisterCallback then return end
		local event = ProfessionsRecipeSchematicFormMixin and ProfessionsRecipeSchematicFormMixin.Event
		if not event or not event.AllocationsModified or not event.UseBestQualityModified then return end
		sf.dfpoMatHooked = true
		sf:RegisterCallback(event.AllocationsModified, function() SnapRecipeMaterials(sf) end)
		sf:RegisterCallback(event.UseBestQualityModified, function()
			local recipeInfo = sf.GetRecipeInfo and sf:GetRecipeInfo()
			local recipeID = recipeInfo and recipeInfo.recipeID
			if not recipeID then return end
			C_Timer.After(0, function()
				local nowInfo = sf.GetRecipeInfo and sf:GetRecipeInfo()
				if not nowInfo or nowInfo.recipeID ~= recipeID then return end
				SnapRecipeMaterials(sf)
			end)
		end)
	end
	local function InstallSchematicInitHook()
		local sf = ProfessionsFrame and ProfessionsFrame.CraftingPage and ProfessionsFrame.CraftingPage.SchematicForm
		if sf and sf.Init and not sf.dfpoHooked then
			hooksecurefunc(sf, "Init", function(self, recipeInfo, ...)
				if InCombatLockdown() then return end
				local function HideConcRow()
					if self.dfpoConcCB then self.dfpoConcCB:Hide() end
					if self.dfpoConcVal then self.dfpoConcVal:Hide() end
					if self.dfpoConcText then self.dfpoConcText:Hide() end
				end
				local function HideMatRow()
					if self.dfpoMatCB then self.dfpoMatCB:Hide() end
					if self.dfpoMatVal then self.dfpoMatVal:Hide() end
					if self.dfpoMatText then self.dfpoMatText:Hide() end
				end
				local function LayoutMatRow(aboveConc)
					if not self.dfpoMatVal or not self.dfpoToolVal then return end
					local anchor = aboveConc and self.dfpoConcVal or self.dfpoToolVal
					if not anchor then return end
					self.dfpoMatVal:ClearAllPoints()
					self.dfpoMatVal:SetPoint("RIGHT", anchor, "RIGHT", 0, 0)
					self.dfpoMatVal:SetPoint("BOTTOM", anchor, "TOP", 0, 8)
				end
				if not DFCN_PatronOffersDB.enableRecipeToolSwitch then
					if self.dfpoToolCB then self.dfpoToolCB:Hide() self.dfpoToolVal:Hide() end if self.dfpoAutoText then self.dfpoAutoText:Hide() end
					HideConcRow()
					HideMatRow()
					return
				end
				if not recipeInfo or not recipeInfo.recipeID then
					if self.dfpoToolCB then self.dfpoToolCB:Hide() self.dfpoToolVal:Hide() end
					HideConcRow()
					HideMatRow()
					return
				end
				local recipeID = recipeInfo.recipeID
				local cp = C_TradeSkillUI.GetProfessionChildSkillLineID()
				if cp and not (PROFESSION_TOOLS_BY_ID[cp] or PROFESSION_TOOLS_BY_ID[UPGRADE_PROF_MAP[cp]]) then
					if self.dfpoToolCB then self.dfpoToolCB:Hide() self.dfpoToolVal:Hide() end
					if self.dfpoAutoText then self.dfpoAutoText:Hide() end
					HideConcRow()
					HideMatRow()
					return
				end
				if not DFCN_PatronOffersDB.recipeToolPref then DFCN_PatronOffersDB.recipeToolPref = {} end
				RegisterMatCapture(self)
				if not self.dfpoToolCB then
					local trackCB = self.TrackRecipeCheckbox
					if not trackCB then return end
					if not trackCB:IsShown() then
						local isSalvage = self.recipeSchematic and self.recipeSchematic.recipeType == Enum.TradeskillRecipeType.Salvage
						if not isSalvage then return end
					end
					local cb = CreateFrame("CheckButton", nil, self, "UICheckButtonTemplate")
					cb:SetSize(24, 24)
					local autoText = self:CreateFontString(nil, "OVERLAY", "GameFontNormal")
					autoText:SetText(L"Auto Tool")
					local valText = self:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
					valText:SetPoint("RIGHT", self, "RIGHT", -20, 0)
					valText:SetPoint("TOP", self, "TOPRIGHT", -13, -102)
					autoText:SetPoint("RIGHT", valText, "LEFT", -4, 0)
					cb:SetPoint("RIGHT", autoText, "LEFT", 2, 0)
					AddRecipeTip(cb, "Tip_RecipeAutoTool")
					AddRecipeTip(autoText, "Tip_RecipeAutoTool")
					valText:SetText(L"Disabled")
					valText:EnableMouse(true)
					SkinFrame(cb)
					cb:SetScript("OnClick", function(cbSelf)
						local ri = self:GetRecipeInfo()
						if not ri then return end
						if cbSelf:GetChecked() then
							local p = DFCN_PatronOffersDB.recipeToolPref[ri.recipeID] or {}
							p.enabled = true
							if not p.stat then p.stat = "R" end
							DFCN_PatronOffersDB.recipeToolPref[ri.recipeID] = p
							EquipBestProficiencyTool(p.stat, true, ri.recipeID)
							if self.dfpoToolVal then
								self.dfpoToolVal:SetText(StatName(p.stat))
							end
						else
							DFCN_PatronOffersDB.recipeToolPref[ri.recipeID] = nil
							if self.dfpoToolVal then
								self.dfpoToolVal:SetText(L"Disabled")
							end
						end
					end)
					valText:SetScript("OnMouseDown", function(vSelf, button)
						if button ~= "LeftButton" then return end
						local ri = self:GetRecipeInfo()
						if not ri then return end
						local p = DFCN_PatronOffersDB.recipeToolPref[ri.recipeID] or {}
						p.stat = ({P="R",R="I",I="P"})[p.stat] or "R"
						if not p.enabled then p.enabled = true end
						DFCN_PatronOffersDB.recipeToolPref[ri.recipeID] = p
						vSelf:SetText(StatName(p.stat))
						if self.dfpoToolCB then self.dfpoToolCB:SetChecked(true) end
						EquipBestProficiencyTool(p.stat, true, ri.recipeID)
					end)
					local concCB = CreateFrame("CheckButton", nil, self, "UICheckButtonTemplate")
					concCB:SetSize(24, 24)
					local concText = self:CreateFontString(nil, "OVERLAY", "GameFontNormal")
					concText:SetText(L"Auto Concentration")
					local concVal = self:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
					concVal:SetPoint("RIGHT", valText, "RIGHT", 0, 0)
					concVal:SetPoint("BOTTOM", valText, "TOP", 0, 8)
					concText:SetPoint("RIGHT", concVal, "LEFT", -4, 0)
					concCB:SetPoint("RIGHT", concText, "LEFT", 2, 0)
					AddRecipeTip(concCB, "Tip_RecipeAutoConc")
					AddRecipeTip(concText, "Tip_RecipeAutoConc")
					concVal:SetText(L"Disabled")
					concVal:EnableMouse(true)
					SkinFrame(concCB)
					local function ToggleConcRow(enable)
						local ri = self:GetRecipeInfo()
						if not ri then return end
						if not DFCN_PatronOffersDB.recipeConcPref then DFCN_PatronOffersDB.recipeConcPref = {} end
						local store = DFCN_PatronOffersDB.recipeConcPref
						if enable then
							store[ri.recipeID] = true
						else
							store[ri.recipeID] = nil
							local tx = self.transaction
							if tx and tx.SetApplyConcentration and tx.IsApplyingConcentration and tx:IsApplyingConcentration() then
								tx:SetApplyConcentration(false)
							end
						end
						concCB:SetChecked(enable and true or false)
						concVal:SetText(enable and L"Enabled" or L"Disabled")
						if enable then ApplyRecipeConcentration(self) end
					end
					concCB:SetScript("OnClick", function(cbSelf)
						ToggleConcRow(cbSelf:GetChecked() and true or false)
					end)
					concVal:SetScript("OnMouseDown", function(_, button)
						if button ~= "LeftButton" then return end
						local ri = self:GetRecipeInfo()
						if not ri then return end
						local store = DFCN_PatronOffersDB.recipeConcPref
						ToggleConcRow(not (store and store[ri.recipeID]))
					end)
					self.dfpoConcCB = concCB
					self.dfpoConcVal = concVal
					self.dfpoConcText = concText
					local matCB = CreateFrame("CheckButton", nil, self, "UICheckButtonTemplate")
					matCB:SetSize(24, 24)
					local matText = self:CreateFontString(nil, "OVERLAY", "GameFontNormal")
					matText:SetText(L"Custom Materials")
					local matVal = self:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
					matVal:SetPoint("RIGHT", concVal, "RIGHT", 0, 0)
					matVal:SetPoint("BOTTOM", concVal, "TOP", 0, 8)
					matText:SetPoint("RIGHT", matVal, "LEFT", -4, 0)
					matCB:SetPoint("RIGHT", matText, "LEFT", 2, 0)
					AddRecipeTip(matCB, "Tip_RecipeCustomMats")
					AddRecipeTip(matText, "Tip_RecipeCustomMats")
					matVal:SetText(L"Disabled")
					matVal:EnableMouse(true)
					SkinFrame(matCB)
					local function ToggleMatRow(enable)
						local ri = self:GetRecipeInfo()
						if not ri then return end
						if type(DFCN_PatronOffersDB.recipeMatPref) ~= "table" then DFCN_PatronOffersDB.recipeMatPref = {} end
						local store = DFCN_PatronOffersDB.recipeMatPref
						if enable then
							store[ri.recipeID] = {}
							SnapRecipeMaterials(self)
							local st = store[ri.recipeID]
							if type(st) ~= "table" or next(st) == nil then
								store[ri.recipeID] = nil
								matCB:SetChecked(false)
								matVal:SetText(L"Disabled")
								return
							end
							if not matCB:GetChecked() then matCB:SetChecked(true) end
							matVal:SetText(L"Enabled")
						else
							store[ri.recipeID] = nil
							RestoreDefaultMaterials(self)
							matCB:SetChecked(false)
							matVal:SetText(L"Disabled")
						end
					end
					matCB:SetScript("OnClick", function(cbSelf)
						ToggleMatRow(cbSelf:GetChecked() and true or false)
					end)
					matVal:SetScript("OnMouseDown", function(_, button)
						if button ~= "LeftButton" then return end
						local ri = self:GetRecipeInfo()
						if not ri then return end
						local store = DFCN_PatronOffersDB.recipeMatPref
						ToggleMatRow(not (type(store) == "table" and store[ri.recipeID]))
					end)
					self.dfpoMatCB = matCB
					self.dfpoMatVal = matVal
					self.dfpoMatText = matText
					self.dfpoToolCB = cb
					self.dfpoToolVal = valText
					self.dfpoAutoText = autoText
				end
				local pref = DFCN_PatronOffersDB.recipeToolPref[recipeID]
				if self._prefTimer then self._prefTimer:Cancel() self._prefTimer = nil end
				if pref and pref.enabled then
					self.dfpoToolCB:SetChecked(true)
					self.dfpoToolVal:SetText(StatName(pref.stat))
					self._prefTimer = C_Timer.NewTimer(0.1, function()
						if ProfessionsFrame.CraftingPage and ProfessionsFrame.CraftingPage:IsShown() then
							EquipBestProficiencyTool(pref.stat, true, recipeID)
						end
					end)
				else
					self.dfpoToolCB:SetChecked(false)
					if self._prefTimer then self._prefTimer:Cancel() self._prefTimer = nil end
					self.dfpoToolVal:SetText(L"Disabled")
				end
				local concOn = DFCN_PatronOffersDB.recipeConcPref and DFCN_PatronOffersDB.recipeConcPref[recipeID]
				if self.dfpoConcCB then self.dfpoConcCB:SetChecked(concOn and true or false) end
				if self.dfpoConcVal then self.dfpoConcVal:SetText(concOn and L"Enabled" or L"Disabled") end
				local matOn = type(DFCN_PatronOffersDB.recipeMatPref) == "table" and DFCN_PatronOffersDB.recipeMatPref[recipeID]
				if self.dfpoMatCB then self.dfpoMatCB:SetChecked(matOn and true or false) end
				if self.dfpoMatVal then self.dfpoMatVal:SetText(matOn and L"Enabled" or L"Disabled") end
				local showCB = self.TrackRecipeCheckbox
				if showCB and not showCB:IsShown() then
					local isSalvage = self.recipeSchematic and self.recipeSchematic.recipeType == Enum.TradeskillRecipeType.Salvage
					if not isSalvage then
						if self.dfpoToolCB then self.dfpoToolCB:Hide() self.dfpoToolVal:Hide() end
						if self.dfpoAutoText then self.dfpoAutoText:Hide() end
						HideConcRow()
						HideMatRow()
						return
					end
				end
				self.dfpoToolCB:Show()
				self.dfpoToolVal:Show()
				if self.dfpoAutoText then self.dfpoAutoText:Show() end
				local concAvailable = false
				local miniConc = self.Concentrate
				if miniConc and miniConc:IsShown() then
					concAvailable = true
				else
					local concChoices = self.Details and self.Details.CraftingChoicesContainer
					local concBox = concChoices and concChoices.ConcentrateContainer
					if concBox and concBox:IsShown() then
						concAvailable = true
					end
				end
				if concAvailable then
					if self.dfpoConcCB then self.dfpoConcCB:Show() end
					if self.dfpoConcVal then self.dfpoConcVal:Show() end
					if self.dfpoConcText then self.dfpoConcText:Show() end
				else
					HideConcRow()
				end
				local matAvailable = false
				if not recipeInfo.alwaysUsesLowestQuality and self.recipeSchematic and Professions and Professions.DoesSchematicIncludeReagentQualities then
					matAvailable = Professions.DoesSchematicIncludeReagentQualities(self.recipeSchematic)
				end
				LayoutMatRow(concAvailable)
				if matAvailable then
					if self.dfpoMatCB then self.dfpoMatCB:Show() end
					if self.dfpoMatVal then self.dfpoMatVal:Show() end
					if self.dfpoMatText then self.dfpoMatText:Show() end
				else
					HideMatRow()
				end
				local function HookConcButton(concBtn)
					if not concBtn or concBtn.dfpoConcHooked then return end
					concBtn.dfpoConcHooked = true
					if type(concBtn.UpdateState) == "function" then
						hooksecurefunc(concBtn, "UpdateState", function(b)
							if not b or b.transaction ~= self.transaction then return end
							ApplyRecipeConcentration(self)
						end)
					end
				end
				if self.Concentrate then HookConcButton(self.Concentrate.ConcentrateToggleButton) end
				local detailsChoices = self.Details and self.Details.CraftingChoicesContainer
				local detailsConc = detailsChoices and detailsChoices.ConcentrateContainer
				if detailsConc then HookConcButton(detailsConc.ConcentrateToggleButton) end
				ApplyRecipeMaterials(self)
				ApplyRecipeConcentration(self)
			end)
			sf.dfpoHooked = true
		end
	end
	if DFCN_PatronOffersDB and DFCN_PatronOffersDB.enableRecipeToolSwitch then
		InstallSchematicInitHook()
	end
	T.InstallRecipeSchematicHook = InstallSchematicInitHook
	local professionShowFrame = CreateFrame("Frame")
	professionShowFrame:RegisterEvent("TRADE_SKILL_SHOW")
	professionShowFrame:SetScript("OnEvent", function()
		if DFCN_PatronOffersDB and DFCN_PatronOffersDB.enableRecipeToolSwitch then
			InstallSchematicInitHook()
		end
	end)
end
do
	local function IsQualityGateBlocked(page)
		local db = DFCN_PatronOffersDB
		if not db or not db.enableRecipeToolSwitch then return false end
		local concPrefs = db.recipeConcPref
		if type(concPrefs) ~= "table" then return false end
		local sf = page and page.SchematicForm
		if not sf or not sf.GetRecipeInfo or not sf.GetRecipeOperationInfo or not sf.transaction then return false end
		local recipeInfo = sf:GetRecipeInfo()
		if not recipeInfo or not recipeInfo.recipeID or not recipeInfo.supportsQualities then return false end
		if not concPrefs[recipeInfo.recipeID] then return false end
		local maxQuality = recipeInfo.maxQuality
		if not maxQuality or maxQuality <= 1 then return false end
		local operationInfo = sf:GetRecipeOperationInfo()
		if type(operationInfo) ~= "table" then return false end
		if issecrettable and issecrettable(operationInfo) then return false end
		local quality = operationInfo.craftingQuality
		if type(quality) ~= "number" then return false end
		if issecretvalue(quality) or issecretvalue(maxQuality) then return false end
		return quality < maxQuality
	end
	local function ApplyQualityGate(page)
		page = page or (ProfessionsFrame and ProfessionsFrame.CraftingPage)
		if not page or not page.SchematicForm then return end
		local createButton, createAllButton = page.CreateButton, page.CreateAllButton
		if not createButton or not createAllButton then return end
		if IsQualityGateBlocked(page) then
			page.dfpoQualityGate = true
			if createButton:IsEnabled() then
				createButton:SetEnabled(false)
				createAllButton:SetEnabled(false)
				local text = RED_FONT_COLOR:WrapTextInColorCode(L"Max Quality Concentration")
				createButton.tooltipText = text
				createAllButton.tooltipText = text
			end
		elseif page.dfpoQualityGate then
			page.dfpoQualityGate = false
			C_Timer.After(0, function()
				if page.dfpoQualityGate then return end
				page:ValidateControls()
			end)
		end
	end
	local function InstallQualityGateHooks()
		local page = ProfessionsFrame and ProfessionsFrame.CraftingPage
		if not page or not page.ValidateControls or page.dfpoQualityHooksInstalled then return end
		page.dfpoQualityHooksInstalled = true
		hooksecurefunc(page, "ValidateControls", function()
			ApplyQualityGate(page)
		end)
		EventRegistry:RegisterCallback("Professions.TransactionUpdated", function()
			C_Timer.After(0, function()
				ApplyQualityGate(page)
			end)
		end)
		local function HookConcButton(btn)
			if not btn or btn.dfpoQualityGateHooked or type(btn.UpdateState) ~= "function" then return end
			btn.dfpoQualityGateHooked = true
			hooksecurefunc(btn, "UpdateState", function(b)
				if not b or not page.SchematicForm or b.transaction ~= page.SchematicForm.transaction then return end
				ApplyQualityGate(page)
			end)
		end
		local sf = page.SchematicForm
		if sf then
			if sf.Concentrate then HookConcButton(sf.Concentrate.ConcentrateToggleButton) end
			local choices = sf.Details and sf.Details.CraftingChoicesContainer
			local concContainer = choices and choices.ConcentrateContainer
			if concContainer then HookConcButton(concContainer.ConcentrateToggleButton) end
		end
	end
	InstallQualityGateHooks()
	T.InstallRecipeQualityHooks = InstallQualityGateHooks
end