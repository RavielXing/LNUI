local _, ns = ...
--颜色检查
function ns.FindDotColor(unitFrame)
	if not unitFrame.useHpColor then return	end
	local dot1,dot2,dot3
	for _, aura in pairs(unitFrame.useHpColor) do
		if type(PlateColorDB["Auras"][aura.spellId]) == "table" then
			if PlateColorDB["Auras"][aura.spellId]["usehp"] then
				if aura.applications == 0 or aura.applications >= PlateColorDB["Auras"][aura.spellId]["stack"] then
					if not dot1 then
						dot1 = PlateColorDB["Auras"][aura.spellId]["color"]
					elseif not dot2 then
						dot2 = PlateColorDB["Auras"][aura.spellId]["color"]
					elseif not dot3 then
						dot3 = PlateColorDB["Auras"][aura.spellId]["color"]
					end
				end
			end
		end
	end
	if dot1 and dot2 and dot3 then
		return PlateColorDB.threeColor
	elseif dot1 and dot2 then
		return PlateColorDB.doubleColor
	elseif dot1 then
		return dot1
	else
		return nil
	end
end
--名字检查颜色
function ns.NameFindDotColor(unitFrame)
	if not unitFrame.useHpName then return	end
	local dot1,dot2,dot3
	for _, aura in pairs(unitFrame.useHpName) do
		if type(PlateColorDB["Auras"][aura.spellId]) == "table" then
			if PlateColorDB["Auras"][aura.spellId]["usename"] then
				if aura.applications == 0 or aura.applications >= PlateColorDB["Auras"][aura.spellId]["stack"] then
					if not dot1 then
						dot1 = PlateColorDB["Auras"][aura.spellId]["color"]
					elseif not dot2 then
						dot2 = PlateColorDB["Auras"][aura.spellId]["color"]
					elseif not dot3 then
						dot3 = PlateColorDB["Auras"][aura.spellId]["color"]
					end
				end
			end
		end
	end
	if dot1 and dot2 and dot3 then
		return PlateColorDB.threeColor
	elseif dot1 and dot2 then
		return PlateColorDB.doubleColor
	elseif dot1 then
		return dot1
	else
		return nil
	end
end
--材质检查
function ns.FindDotTexture(unitFrame)
	if not unitFrame.useHpTexture then return end
	for _, aura in pairs(unitFrame.useHpTexture) do
		if type(PlateColorDB["Auras"][aura.spellId]) == "table" then
			if PlateColorDB["Auras"][aura.spellId]["usetexture"] then
				if aura.applications ~= 0 and aura.applications < PlateColorDB["Auras"][aura.spellId]["stack"] then
					return false
				else
					return true
				end
			end
		end
	end
end

--光环应用到姓名版对应的属性
local AurasEvent = CreateFrame('Frame')
AurasEvent:RegisterEvent("UNIT_AURA")
AurasEvent:RegisterEvent("NAME_PLATE_UNIT_ADDED")
AurasEvent:SetScript("OnEvent", function(self, event,frame, unitAuraUpdateInfo)
	if not string.match(frame,"nameplate") then return end
	local namePlate = C_NamePlate.GetNamePlateForUnit(frame,false)
	if not namePlate then return end
	local unitFrame = namePlate.UnitFrame
	if not unitFrame then return end
	if not unitFrame.unit then return end
	local UpdateNamePlateBar = false
	local UpdateNamePlateName = false
	local UpdateNamePlateBarTexture = false
	if event == "NAME_PLATE_UNIT_ADDED" then
		unitFrame.useHpColor = {}
		unitFrame.useHpName = {}
		unitFrame.useHpTexture = {}
		UpdateNamePlateBar = true
		UpdateNamePlateName = true
		UpdateNamePlateBarTexture = true
		AuraUtil.ForEachAura(unitFrame.unit, "HARMFUL",nil, function(aura)
			if aura.sourceUnit == "player" or aura.sourceUnit == "pet" or aura.sourceUnit == "vehicle" then
				if type(PlateColorDB["Auras"][aura.spellId]) == "table" then
					if PlateColorDB["Auras"][aura.spellId]["usehp"] then
						unitFrame.useHpColor[aura.auraInstanceID] = aura
					end
					if PlateColorDB["Auras"][aura.spellId]["usename"] then
						unitFrame.useHpName[aura.auraInstanceID] = aura
					end
					if PlateColorDB["Auras"][aura.spellId]["usetexture"] then
						unitFrame.useHpTexture[aura.auraInstanceID] = aura
					end
				end
			end
		end,true)
		
	end
	
	if event == "UNIT_AURA" then
		if not unitFrame.useHpColor then
			unitFrame.useHpColor = {}
		end
		if not unitFrame.useHpName then
			unitFrame.useHpName = {}
		end
		if not unitFrame.useHpTexture then
			unitFrame.useHpTexture = {}
		end
		if unitAuraUpdateInfo.addedAuras ~= nil then
			for _, aura in ipairs(unitAuraUpdateInfo.addedAuras) do
				if aura.sourceUnit == "player" or aura.sourceUnit == "pet" or aura.sourceUnit == "vehicle" then
					if type(PlateColorDB["Auras"][aura.spellId]) == "table" then
						if PlateColorDB["Auras"][aura.spellId]["usehp"] then
							unitFrame.useHpColor[aura.auraInstanceID] = aura
							UpdateNamePlateBar = true
						end
						if PlateColorDB["Auras"][aura.spellId]["usename"] then
							unitFrame.useHpName[aura.auraInstanceID] = aura
							UpdateNamePlateName = true
						end
						if PlateColorDB["Auras"][aura.spellId]["usetexture"] then
							unitFrame.useHpTexture[aura.auraInstanceID] = aura
							UpdateNamePlateBarTexture = true
						end
					end
				end
			end
		end
		if unitAuraUpdateInfo.updatedAuraInstanceIDs ~= nil then
			for _, auraInstanceID in ipairs(unitAuraUpdateInfo.updatedAuraInstanceIDs) do
				if unitFrame.useHpColor and unitFrame.useHpColor[auraInstanceID] ~= nil then
					local aura = C_UnitAuras.GetAuraDataByAuraInstanceID(unitFrame.unit, auraInstanceID);
					unitFrame.useHpColor[auraInstanceID] = aura
					UpdateNamePlateBar = true
				end
				if unitFrame.useHpName and unitFrame.useHpName[auraInstanceID] ~= nil then
					local aura = C_UnitAuras.GetAuraDataByAuraInstanceID(unitFrame.unit, auraInstanceID);
					unitFrame.useHpName[auraInstanceID] = aura
					UpdateNamePlateName = true
				end
				if unitFrame.useHpTexture and unitFrame.useHpTexture[auraInstanceID] ~= nil then
					local aura = C_UnitAuras.GetAuraDataByAuraInstanceID(unitFrame.unit, auraInstanceID);
					unitFrame.useHpTexture[auraInstanceID] = aura
					UpdateNamePlateBarTexture = true
				end
			end
		end

		if unitAuraUpdateInfo.removedAuraInstanceIDs ~= nil then
			for _, auraInstanceID in ipairs(unitAuraUpdateInfo.removedAuraInstanceIDs) do
				if unitFrame.useHpColor and unitFrame.useHpColor[auraInstanceID] ~= nil then
					unitFrame.useHpColor[auraInstanceID] = nil
					UpdateNamePlateBar = true
				end
				if unitFrame.useHpName and unitFrame.useHpName[auraInstanceID] ~= nil then
					unitFrame.useHpName[auraInstanceID] = nil
					UpdateNamePlateName = true
				end
				if unitFrame.useHpTexture and unitFrame.useHpTexture[auraInstanceID] ~= nil then
					unitFrame.useHpTexture[auraInstanceID] = nil
					UpdateNamePlateBarTexture = true
				end
			end
		end
	end

	if UpdateNamePlateBar then
		C_Timer.After(0,function()
			ns.UpdateHpbarColor(unitFrame)
		end)
	end
	if UpdateNamePlateName then
		C_Timer.After(0,function()
			ns.CteatNewPlateName(unitFrame)
		end)
	end
	if UpdateNamePlateBarTexture then
		C_Timer.After(0,function()
			ns.UpdateHpTexture(unitFrame)
		end)
	end
	
end)