local ADDON_NAME, T = ...

local EV, GameTooltip = T.Evie, T.NotGameTooltip

local ORDER_COLUMN_WIDTH, REWARD_COLUMN_WIDTH, PATRON_COLUMN_WIDTH = 440, 130, 206
local REWARD_COLUMN_XOFS, PATRON_COLUMN_XOFS = ORDER_COLUMN_WIDTH, ORDER_COLUMN_WIDTH + REWARD_COLUMN_WIDTH

local DUMMY_SORT = {sortType = 0, reversed=false}
local QUALITY_SLOT_ATLAS = {"Professions-Slot-Frame", "Professions-Slot-Frame-Green", "Professions-Slot-Frame-Blue", "Professions-Slot-Frame-Epic", "Professions-Slot-Frame-Legendary"}
local DIFFICULTY_ATLAS = {[0]="Professions-Icon-Skill-High", "Professions-Icon-Skill-Medium", "Professions-Icon-Skill-Low"}
local DIFFICULTY_COLOR_CODE = {[0]=DIFFICULT_DIFFICULTY_COLOR_CODE, FAIR_DIFFICULTY_COLOR_CODE, EASY_DIFFICULTY_COLOR_CODE}
local ACUITY_ITEM_ID, KNOWLEDGE_ITEMS = 210814, {
	[228729]=2, [228731]=2, [228727]=2, [228733]=2, [228739]=2, [228735]=2, [228725]=2, [228737]=2,
	[228738]=1, [228730]=1, [228726]=1, [228732]=1, [228724]=1, [228734]=1, [228728]=1, [228736]=1,
	-- Midnight
	[246321]=2, [246323]=2, [246325]=2, [246327]=2, [246329]=2, [246331]=2, [246333]=2, [246335]=2,
	[246320]=1, [246322]=1, [246324]=1, [246326]=1, [246328]=1, [246330]=1, [246332]=1, [246334]=1,
}
local ACUITY_CURRENCY_IDS = {
	[3256]=1, [3257]=1, [3258]=1, [3259]=1, [3261]=1, [3262]=1, [3263]=1, [3266]=1,
}
local EXPIRE_THRESHOLDS = {"|cffa0a0a0", 6*3600, "|cffe8e800", 3600, "|cffd84000", -math.huge}
local PROF_QUALITY_ATLAS = {
	"Professions-Icon-Quality-Tier1",
	"Professions-Icon-Quality-Tier2",
	"Professions-Icon-Quality-Tier3",
	"Professions-Icon-Quality-Tier4",
	"Professions-Icon-Quality-Tier5",
	"Professions-Icon-Quality-12-Tier1",
	"Professions-Icon-Quality-12-Tier2"
}
local OVERRIDE_QUALITY_ID = {
	["Professions-ChatIcon-Quality-12-Tier1"]=6,
	["Professions-ChatIcon-Quality-12-Tier2"]=7,
}
local ITEM_PROFQUALITY_CACHE = {}

local L, ui = newproxy(true), {syncID = 0} do
	local TL = T.L
	getmetatable(L).__call = function(_, k, a)
		return TL and TL[k] or (a or k)
	end
end

local function GetCraftingReagentCount(iid)
	return C_Item.GetItemCount(iid, true, false, nil, true)
end
local function GetProfQualityAtlas(iid)
	local C_TSUI = C_TradeSkillUI
	local cq, cqi = C_TSUI.GetItemReagentQualityByItemInfo(iid), "GetItemReagentQualityInfo"
	if not cq then
		cq = C_TSUI.GetItemCraftedQualityByItemInfo(iid), "GetItemCraftedQualityInfo"
	end
	if cq then
		local oq = ITEM_PROFQUALITY_CACHE[iid]
		if oq == nil then
			cqi = C_TSUI[cqi](iid)
			oq = OVERRIDE_QUALITY_ID[cqi and cqi.iconChat] or false
			ITEM_PROFQUALITY_CACHE[iid] = oq
		end
		return PROF_QUALITY_ATLAS[oq or cq], cq
	end
end
local function nextReagentOption(a, i)
	i = (i or 0) + 1
	local ri = a and a[i]
	if not ri then return end
	local iid, cid, cn, cq, qa = ri.itemID, ri.currencyID
	if iid then
		cn, qa, cq = GetCraftingReagentCount(iid), GetProfQualityAtlas(iid)
		cq = qa and "|A:" .. qa .. ":20:20:" .. (cq == 1 and "0" or "2").. ":1:|a" or nil
	elseif cid then
		cn = C_CurrencyInfo.GetCurrencyInfo(cid)
		cn = cn and cn.quantity or 0
	end
	return i, cn, cq, iid, cid
end

local Acquire, Release do
	local P, C, S, umeta = {}, {}, {}, {__metatable=false}
	local function newArray()
		local r = setmetatable({}, umeta)
		return r, r
	end
	local function GetShadow(o)
		return S[o]
	end
	local function SetShadow(o, s)
		S[o], S[s] = s, o
	end
	local function ReleaseOwnedTooltip(self)
		if GameTooltip:IsOwned(self) then
			GameTooltip:Hide()
		end
	end
	local function Icon_OnLinkClick(self)
		local s = GetShadow(self)
		local link = s.item and select(2, C_Item.GetItemInfo(s.item)) or s.currency and C_CurrencyInfo.GetCurrencyLink(s.currency, tonumber(s.currencyCount) or 1001)
		if link then
			ChatFrameUtil.InsertLink(link)
			return true
		end
	end
	local function Icons_OnLinkClick(wa)
		for i=1, #wa do
			if wa[i]:IsMouseOver() and Icon_OnLinkClick(wa[i]) then
				return true
			end
		end
	end
	local function Order_OnClick(self)
		local s = GetShadow(self)
		if IsModifiedClick("CHATLINK") then
			if Icons_OnLinkClick(s.rewardsW) or Icons_OnLinkClick(s.reagentsW) then
				return
			end
		end
		ProfessionsFrame.OrdersPage:ViewOrder(s.orderInfo)
	end
	function C.OrderRow()
		local f, s, t = CreateFrame("Button"), {}
		f:Hide()
		f:SetSize(770, 6+16+32)
		t = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		t:SetPoint("TOPLEFT", 8+48, -3)
		t:SetJustifyV("TOP")
		t, s.request, f.Request = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight"), t, t
		t:SetPoint("TOPLEFT", REWARD_COLUMN_XOFS+4, -3)
		t:SetJustifyV("TOP")
		t, s.reward, f.Reward = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight"), t, t
		t:SetPoint("TOPLEFT", PATRON_COLUMN_XOFS+4, -3)
		t, s.patron, f.Patron = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight"), t, t
		t:SetPoint("TOPLEFT", PATRON_COLUMN_XOFS+4, -3-18)
		t, s.timeLeft, f.TimeLeft = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight"), t, t
		t:SetPoint("LEFT", f, "TOPLEFT", 8+48+4, -18-32/2)
		t:SetText("|A:Professions-Icon-Customer:19:21:|a |cffc8c8c8" .. PROFESSIONS_CUSTOMER_ORDER_REAGENTS_ALL)
		t:SetJustifyV("MIDDLE")
		t, s.artText, f.AllReagentsProvidedText = Acquire("IconButton", f), t, t
		t.root:SetSize(48, 48)
		t.root:SetPoint("TOPLEFT", 2, -2)
		t, s.mainIcon, f.ProductIcon = f:CreateTexture(nil, "BACKGROUND", nil, -4), t, t.root
		t:SetAllPoints()
		t:SetColorTexture(1,1,1,0.025)
		s.root, s.evenBG, s.reagents, s.rewards = f, t, {}, {}
		s.reagentsW, f.Reagents = newArray()
		s.rewardsW, f.Rewards = newArray()
		f:SetHighlightAtlas("talents-pvpflyout-rowhighlight")
		f:GetHighlightTexture():SetTextureSliceMargins(100, 10, 50, 10)
		f:GetHighlightTexture():SetVertexColor(0.1, 0.6, 1)
		f:SetScript("OnClick", Order_OnClick)
		SetShadow(f, s)
		return f
	end
	local function Icon_OnEnter(self)
		GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT", -self:GetWidth(), -14)
		local s, o = GetShadow(self), ""
		local ed = s.extraData
		local isTableED = type(ed) == "table"
		if s.item then
			GameTooltip:SetHyperlink(type(s.item) == "number" and "item:" .. s.item or s.item)
		elseif s.currency then
			GameTooltip:SetCurrencyByID(s.currency)
			if isTableED then
				_G[GameTooltip:GetName() .. "TextLeft1"]:SetTextColor(1,1,1)
			end
		end
		for _, cn, cq in nextReagentOption, s.altReagents do
			if cn > 0 then
				o = (o ~= "" and o .. " / " or "") .. cn .. (cq or "")
			end
		end
		if isTableED then
			local cid, c1, c2, c3 = ed[1], ed[2], ed[3], ed[4]
			local nc, wc, rc = NORMAL_FONT_COLOR_CODE, WHITE_FONT_COLOR_CODE, RED_FONT_COLOR_CODE
			ed = nil
			local aq = C_CurrencyInfo.GetCurrencyInfo(cid)
			aq = aq and aq.quantity or 0
			if c2 and c2 ~= c1 then
				ed = nc .. L"With best available materials:" .. "|r " .. (aq >= c2 and wc or rc) .. c2 .. "|r"
			end
			if c3 and c3 ~= c2 and c3 ~= c1 then
				ed = (ed and ed .. "\n" or "") ..
				     nc .. L"With best materials:" .. "|r " .. (aq >= c3 and wc or rc) .. c3 .. "|r"
			end
			if ed and c1 then
				ed = nc .. L"With available reagents:" .. "|r " .. (aq >= c1 and wc or rc) .. c1 .. "|r\n" .. ed
			end
		end
		if o ~= "" or ed then
			GameTooltip:AddLine(" ")
		end
		if o ~= "" then
			GameTooltip:AddLine(NORMAL_FONT_COLOR_CODE .. L"Available:" .. "|r " .. HIGHLIGHT_FONT_COLOR_CODE .. o, 1,1,1)
		end
		if ed then
			local nc = NORMAL_FONT_COLOR
			GameTooltip:AddLine(ed, nc.r, nc.g, nc.b, 1)
		end
		GameTooltip:Show()
	end
	function C.IconButton()
		local f, s, t = CreateFrame("Frame"), {}
		f:SetSize(32,32)
		f:Hide()
		t, s.root = f:CreateTexture(nil, "ARTWORK"), f
		t:SetAllPoints()
		t:SetTexture("Interface/Icons/Temp")
		t, s.icon, f.icon = f:CreateFontString(nil, "ARTWORK", "NumberFontNormal"), t, t
		t:SetJustifyH("RIGHT")
		t:SetPoint("BOTTOMRIGHT", -2, 2)
		t, s.count, f.count = f:CreateTexture(nil, "ARTWORK", nil, 2), t, t
		t:SetAllPoints()
		t:SetAtlas("Professions-Slot-Frame")
		t, s.border, f.border = f:CreateMaskTexture(), t, t
		t:SetTexture("Interface/FrameGeneral/UIFrameIconMask")
		t:SetAllPoints(s.icon)
		s.icon:AddMaskTexture(t)
		f.mask = t
		f:SetPropagateMouseMotion(true)
		f:SetPropagateMouseClicks(true)
		f:SetScript("OnEnter", Icon_OnEnter)
		f:SetScript("OnLeave", ReleaseOwnedTooltip)
		SetShadow(f, s)
		return f
	end
	local function ColumnHeader_OnClick(self, b)
		ui.cycleSortOrder(self:GetID(), b == "RightButton")
	end
	local function Root_ShowVersionTip(self)
		GameTooltip:SetOwner(self, "ANCHOR_NONE")
		GameTooltip:ClearAllPoints()
		GameTooltip:SetPoint("TOPRIGHT", self, "BOTTOMRIGHT", 30, -2)
		GameTooltip:SetText(C_AddOns.GetAddOnMetadata(ADDON_NAME, "Title") .. HIGHLIGHT_FONT_COLOR_CODE .. " v" .. C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version"))
		GameTooltip:AddLine(C_AddOns.GetAddOnMetadata(ADDON_NAME, "X-Website"), 0.1, 0.6, 1)
		GameTooltip:Show()
	end
	function C.RootUI()
		local root, h, t = CreateFrame("Frame", "PatronOffersRoot", ProfessionsFrame.OrdersPage.BrowseFrame), {}
		root:SetSize(800, 542.5)
		root:Hide()
		t = root:CreateTexture(nil, "BACKGROUND")
		t:SetPoint("TOPLEFT", 3, -0.5)
		t:SetPoint("BOTTOMRIGHT", -4, 0)
		t:SetAtlas("auctionhouse-background-index", false)
		t = CreateFrame("Button", nil, root)
		t:SetPoint("TOPRIGHT", root:GetParent(), "TOPRIGHT", -50, -38)
		t:SetSize(215, 36)
		t:SetHitRectInsets(4,4,4,4)
		t:SetNormalFontObject(GameFontNormal)
		t:SetText("|cffa0a0a0" .. C_StringUtil.StripHyperlinks(C_AddOns.GetAddOnMetadata(ADDON_NAME, "Title")) .. " |cffe0e0e0v" .. (C_AddOns.GetAddOnMetadata(ADDON_NAME, "Version") or "?"))
		t:SetScript("OnEnter", Root_ShowVersionTip)
		t:SetScript("OnLeave", ReleaseOwnedTooltip)
		t, ui.version = t:CreateTexture(nil, "BACKGROUND"), t
		t:SetAtlas("CraftingOrder-RemainingOrders-Frame", true)
		t:SetTextureSliceMargins(8, 8, 8, 8)
		t:SetAllPoints()
		t:SetPoint("CENTER")
		t = CreateFrame("Button", nil, root, "ColumnDisplayButtonShortTemplate", 1)
		t:GetHighlightTexture():SetTextureSliceMargins(15, 0, 15, 0)
		t:SetPoint("TOPLEFT", 2, 19)
		t:SetSize(ORDER_COLUMN_WIDTH, 19)
		t:SetText(L"You craft/provide:")
		t:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		t:SetScript("OnClick", ColumnHeader_OnClick)
		t, h[1] = CreateFrame("Button", nil, root, "ColumnDisplayButtonShortTemplate", 2), t
		t:GetHighlightTexture():SetTextureSliceMargins(15, 0, 15, 0)
		t:SetPoint("TOPLEFT",REWARD_COLUMN_XOFS+1, 19)
		t:SetSize(REWARD_COLUMN_WIDTH, 19)
		t:SetText(L"You receive:")
		t:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		t:SetScript("OnClick", ColumnHeader_OnClick)
		t, h[2] = CreateFrame("Button", nil, root, "ColumnDisplayButtonShortTemplate", 3), t
		t:GetHighlightTexture():SetTextureSliceMargins(15, 0, 15, 0)
		t:SetPoint("TOPLEFT", PATRON_COLUMN_XOFS, 19)
		t:SetSize(PATRON_COLUMN_WIDTH, 19)
		t:SetText(L"Patron / Time remaining:")
		t:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		t:SetScript("OnClick", ColumnHeader_OnClick)
		t, h[3] = root:CreateTexture(nil, "ARTWORK", nil, 4), t
		t:SetAtlas("auctionhouse-ui-sortarrow", true)
		t:Hide()
		t, ui.sortArrow = CreateFrame("Frame", nil, root), t
		t:SetPoint("TOPLEFT", 4, -2)
		t:SetPoint("BOTTOMRIGHT", -20, 0)
		t:SetClipsChildren(true)
		t, ui.clip, root.View = CreateFrame("Frame", nil, t), t, t
		t:SetSize(1,1)
		t:SetPoint("TOPLEFT")
		t:Hide()
		t, ui.origin, root.Origin = T.exUI:Create("ScrollBar", nil, root), t, t
		t:SetPoint("TOPRIGHT", -6, 0)
		t:SetPoint("BOTTOMRIGHT", -6, 0)
		t:SetWheelScrollTarget(ui.clip)
		t:SetCoverTarget(ui.clip)
		t:SetValueStep(1)
		t:SetStepsPerPage(10, 3)
		t:SetWindowRange(10)
		t:SetScript("OnValueChanged", function(_, nv)
			ui.origin:SetPoint("TOPLEFT", 0, nv*54)
		end)
		root.ORDER_COLUMN_WIDTH, root.REWARD_COLUMN_WIDTH, root.PATRON_COLUMN_WIDTH = ORDER_COLUMN_WIDTH, REWARD_COLUMN_WIDTH, PATRON_COLUMN_WIDTH
		ui.root, ui.bar, ui.headers, ui.rows, C.RootUI = root, t, h, {}, nil
		ui.rowsW, root.Orders = newArray()
		SetShadow(root, ui)
		return root
	end
	function Acquire(kind, parent)
		local pl = P[kind]
		local w = pl and next(pl) or C[kind]()
		if pl then
			pl[w] = nil
		end
		if parent then
			w:SetParent(parent)
			w:Show()
		end
		return GetShadow(w)
	end
	function Release(kind, w)
		local pl = P[kind] or {}
		P[kind], pl[w] = pl, 1
		w:Hide()
		w:ClearAllPoints()
		w:SetParent(nil)
	end
end
local function releaseIconButtons(a, a2, ni)
	for i=#a, ni, -1 do
		a[i], a2[i] = Release("IconButton", a[i].root)
	end
end

local prepareOrders, sortOrders, mangleOrderName do
	local MUTABLE_DATASLOT_TYPE = Enum.TradeskillSlotDataType.ModifiedReagent
	local function itemLink(iid)
		if iid then
			local _, link = C_Item.GetItemInfo(iid)
			return link
		end
	end
	local function nameOrder(o)
		local iid, sid = o.itemID, o.spellID
		local si, qmin = o.recipeInfo, o.minQuality or 0
		if qmin > 0 and si.qualityIDs then
			local rg, reagents = o.reagents, {}
			for i=1, rg and #rg or 0 do
				reagents[i] = rg[i].reagent
			end
			local oi = C_TradeSkillUI.GetRecipeOutputItemData(sid, reagents, nil, si.qualityIDs[qmin], nil)
			local it = oi and (oi.hyperlink or itemLink(oi.itemID))
			if it then
				o.productItem = it
				return it
			end
		end
		local qiid = qmin == 0 and iid or qmin and si.qualityItemIDs and si.qualityItemIDs[qmin] or iid
		if qiid then
			o.productItem = qiid
			return itemLink(qiid)
		end
	end
	function mangleOrderName(o)
		local bad, nn = false, nameOrder(o)
		if ((nn or "") == "" or nn:match("|h%[ |A")) and o.spellID then
			bad, nn = true, C_Spell.GetSpellName(o.spellID)
			if nn and (o.minQuality or 0) > 0 then
				nn = nn .. " |A:Professions-Icon-Quality-Tier" .. o.minQuality .. "-Small:16:16:0:1:|a"
			end
		end
		o.requestName = ((nn or "???"):gsub("|h%[(.*)%]|h", "|h%1|h"):gsub("(|A:[^:]+:[^:|]*:[^:|]*:[^:|]*):[^:|]*", "%1:4"))
		o.badName, o.plainName = bad, C_StringUtil.StripHyperlinks(o.requestName)
	end
	local sortByFields, sortOrderData, sortBy = {"plainName", "rewardScore", "expirationTime"}
	local function cmpOrder(a, b)
		local oa, ob = sortOrderData[a], sortOrderData[b]
		local ac, bc = oa[sortBy], ob[sortBy]
		if ac ~= bc then
			return (ac < bc) == ui.sortAsc
		elseif oa.recipeInfo.learned ~= ob.recipeInfo.learned and not sortBy then
			return not ob.recipeInfo.learned
		elseif oa.rewardScore ~= ob.rewardScore then
			return oa.rewardScore > ob.rewardScore
		elseif oa.expirationTime ~= ob.expirationTime then
			return oa.expirationTime < ob.expirationTime
		end
		return a < b
	end
	local function cmpReagentPref(a,b)
		return (a.concPref or 0) > (b.concPref or 0)
	end
	local function checkConcentrationCost(onlyAvailableReagents, useBestReagents, minQuality, recipeID, schematicReagentSlots, mutReagents, lowerCost)
		if lowerCost == 0 then
			return 0
		end
		local oldMutReagentCount = #mutReagents
		local nextMutReagent = oldMutReagentCount+1
		for i=1, #schematicReagentSlots do
			local rs = schematicReagentSlots[i]
			local ra, isReq = rs.reagents, rs.required
			local rn1, reqQuant = #ra+1, rs.quantityRequired
			local fillSlot = (not rs.cover and not rs.locked and rs.dataSlotType == MUTABLE_DATASLOT_TYPE and (isReq or useBestReagents))
			for j=1, fillSlot and rn1-1 or 0 do
				local rj = ra[useBestReagents and j or (rn1-j)]
				local aq = (isReq or rj.concPref > 0) and (onlyAvailableReagents and GetCraftingReagentCount(rj.itemID) or reqQuant) or 0
				if aq > 0 then
					local uq = aq > reqQuant and reqQuant or aq
					local mr = {itemID=rj.itemID, dataSlotIndex=rs.dataSlotIndex, quantity = uq}
					mutReagents[nextMutReagent], mr.reagent, nextMutReagent = mr, mr, nextMutReagent + 1
					reqQuant = reqQuant - uq
					if reqQuant == 0 then
						break
					end
				end
			end
		end
		local ci = securecall(C_TradeSkillUI.GetCraftingOperationInfo, recipeID, mutReagents, nil, false)
		for i=#mutReagents, oldMutReagentCount+1, -1 do
			mutReagents[i] = nil
		end
		if not ci or (ci.craftingQuality+1) < minQuality then
			return math.huge
		elseif ci.craftingQuality >= minQuality then
			return 0
		end
		return ci.concentrationCost
	end
	local function augSchematicInfo(oi, mutReagents, tempReagent, tempPrefCache)
		local recipeInfo, orderReagents = oi.recipeInfo, oi.reagents
		local recipeID, minQuality = recipeInfo.recipeID, oi.minQuality or 0
		local schematicReagentSlots = oi.recipeSchematic.reagentSlotSchematics
		local coveredReagentSlots = {}
		for i=1, #orderReagents do
			local r = orderReagents[i]
			r.reagent = r.reagentInfo
			coveredReagentSlots[r.slotIndex] = r.reagent
		end
		for i=1, #schematicReagentSlots do
			local rs = schematicReagentSlots[i]
			local cover = coveredReagentSlots[rs.slotIndex]
			if cover then
				rs.cover, cover.schematic = cover, rs
			end
			if rs.slotInfo then
				rs.locked, rs.lockedReason = C_TradeSkillUI.GetReagentSlotStatus(rs.slotInfo.mcrSlotID, recipeInfo.recipeID, recipeInfo.skillLineAbilityID)
			else
				rs.locked, rs.lockedReason = nil, nil
			end
		end
		if minQuality == 0 then
			return
		end
		table.wipe(mutReagents)
		for i=1, #orderReagents do
			local r = orderReagents[i]
			local rs = r.reagent.schematic
			if (rs and rs.dataSlotType) == MUTABLE_DATASLOT_TYPE then
				mutReagents[#mutReagents+1] = r.reagent
			end
		end
		local GetCraftingOperationInfo = C_TradeSkillUI.GetCraftingOperationInfo
		local baseCraft = minQuality > 0 and securecall(GetCraftingOperationInfo, recipeID, mutReagents, nil, false)
		oi.concentrationCurrencyID = baseCraft and baseCraft.concentrationCurrencyID or oi.concentrationCurrencyID or nil
		if not (baseCraft and (baseCraft.craftingQuality or 0) < minQuality) then
			return
		end
		mutReagents[#mutReagents+1] = tempReagent
		local bcQuality, bcConc = baseCraft.craftingQuality or 0, baseCraft.concentrationCost
		local bcSkill, bcDifficulty = baseCraft.bonusSkill, baseCraft.bonusDifficulty
		for i=1, #schematicReagentSlots do
			local rs = schematicReagentSlots[i]
			if not rs.cover and not rs.locked and rs.dataSlotType == MUTABLE_DATASLOT_TYPE then
				tempReagent.dataSlotIndex = rs.dataSlotIndex
				tempReagent.quantity = rs.quantityRequired
				for j=1, #rs.reagents do
					local rj = rs.reagents[j]
					local itemID = rj.itemID
					local cachedConcPref = tempPrefCache[itemID]
					if itemID and not cachedConcPref then
						tempReagent.itemID = itemID
						local pref, ci = 0, securecall(GetCraftingOperationInfo, recipeID, mutReagents, nil, false)
						if ci then
							cachedConcPref = (ci.bonusSkill - bcSkill) - (ci.bonusDifficulty - bcDifficulty)
							if pref == 0 and (ci.craftingQuality or 0) == bcQuality then
								cachedConcPref = (bcConc - ci.concentrationCost)
							end
							tempPrefCache[itemID] = cachedConcPref
						end
					end
					rj.concPref = cachedConcPref or 0
				end
				table.sort(rs.reagents, cmpReagentPref)
			end
		end
		mutReagents[#mutReagents] = nil
		oi.lameConcentrationCost = checkConcentrationCost(true, false, minQuality, recipeID, schematicReagentSlots, mutReagents)
		oi.goodConcentrationCost = checkConcentrationCost(true,  true, minQuality, recipeID, schematicReagentSlots, mutReagents, oi.lameConcentrationCost)
		oi.bestConcentrationCost = checkConcentrationCost(false, true, minQuality, recipeID, schematicReagentSlots, mutReagents, oi.goodConcentrationCost)
	end
	function prepareOrders(oa)
		if oa and oa[1] and oa[1].orderType ~= 3 then
			return {}, true
		end
		local badData, tc1, tc2, tc3 = false, {}, {}, {}
		tc2.reagent = tc2
		for i=1, oa and #oa or 0 do
			local o, kp, ac = oa[i], 0, 0
			local si = C_TradeSkillUI.GetRecipeInfoForSkillLineAbility(o.skillLineAbilityID, 2)
			local recipeID = si.recipeID
			local sm = C_TradeSkillUI.GetRecipeSchematic(recipeID, false)
			o.recipeInfo, o.recipeSchematic = si, sm
			mangleOrderName(o)
			augSchematicInfo(o, tc1, tc2, tc3)
			for i=1, #(o.npcOrderRewards or "") do
				local ri = o.npcOrderRewards[i]
				local iid = ((ri.itemLink or ""):match("|Hitem:(%d+)") or 0) + 0
				local c = iid and ri.count or 0
				local isAcuity = iid == ACUITY_ITEM_ID or ACUITY_CURRENCY_IDS[ri.currencyType]
				kp, ac = kp + (KNOWLEDGE_ITEMS[iid] or 0)*c, ac + (isAcuity and c or 0)
			end
			local gold = (o.tipAmount - 0) - (o.consortiumCut or 0)
			o.rewardKnowledge, o.rewardAcuity = kp, ac
			o.rewardScore = (kp * 1e3 + (kp == 0 and ac or 0)) * 1e9 + (kp == 0 and ac == 0 and gold or 0)
			o.goldRewardString = gold > 0 and GetMoneyString(gold, true) or ""
			badData = badData or #(o.npcOrderRewards or "") == 0
		end
		return oa, badData
	end
	function sortOrders(oa)
		if oa and #oa > 1 then
			local ia = {}
			for i=1, #oa do ia[i] = i end
			sortOrderData, sortBy = oa, sortByFields[ui.sortBy]
			table.sort(ia, cmpOrder)
			for i=1,#ia do
				ia[i] = oa[ia[i]]
			end
			oa, sortOrderData = ia, nil
		end
		return oa
	end
end

local SHARED_CONC_DATA = {isConcentrationReagent=true}
local function confIconButton(ws, data, count, altReagents, extraData, isReagent)
	local w, icon, qa, _ = ws.root
	local item, cid, availQuant = data.productItem or data.itemLink or data.itemID, data.currencyID or data.currencyType, data.availableQuantity
	local infCount = count == math.huge
	if item then
		_,_,_,_, icon = C_Item.GetItemInfoInstant(item)
		qa = QUALITY_SLOT_ATLAS[C_Item.GetItemQualityByID(item)]
	elseif cid then
		local ci, ci2 = C_CurrencyInfo.GetBasicCurrencyInfo(cid, infCount and 1001 or count), C_CurrencyInfo.GetCurrencyInfo(cid)
		icon, qa, availQuant = ci and ci.icon, QUALITY_SLOT_ATLAS[ci and ci.quality], ci2 and ci2.quantity or 0
	end
	ws.item, ws.currency, ws.altReagents, ws.extraData, ws.currencyCount = item, cid, altReagents, extraData, cid and not infCount and count or nil
	w.item, w.currency = item, cid
	local n = altReagents and 0 or availQuant or count
	for _, cn in nextReagentOption, altReagents do
		n = n + cn
	end
	local showCount = (count or 0) > 1 or (count and n < count)
	local dispCount = showCount and (infCount and "●" or count)
	ws.icon:SetTexture(icon or "Interface/Icons/Temp")
	ws.border:SetAtlas(qa or QUALITY_SLOT_ATLAS[1])
	ws.count:SetText(dispCount or "")
	if isReagent and count and n < count then
		local r, g, b, a = 1, 0.15, 0, 0.7
		if cid and data.isConcentrationReagent then
			local c2, c3 = extraData[3], extraData[4]
			if c2 and c2 <= n then
				r,g,b,a = 1, 0.95, 0, 1
			elseif c3 and c3 <= n then
				r,g,b,a = 1, 0.4, 0, 1
			end
		end
		ws.count:SetTextColor(r, g, b)
		ws.icon:SetVertexColor(a, a, a)
	else
		ws.count:SetTextColor(1,1,1)
		ws.icon:SetVertexColor(1,1,1)
	end
end
local function SecondsToTime(d)
	return d < 60 and "<" .. D_MINUTES:format(1) or _G.SecondsToTime(d, true, true)
end
local function confOrderRowPatron(i, s, notify)
	local oi = s.orderInfo
	s.patron:SetText(tostring(oi.customerName))
	local d, cc = oi.expirationTime - C_CraftingOrders.GetCraftingOrderTime()
	for i=2,#EXPIRE_THRESHOLDS,2 do
		if d > EXPIRE_THRESHOLDS[i] then
			cc = EXPIRE_THRESHOLDS[i-1]
			break
		end
	end
	local r,g,b = cc:match("(%x%x)(%x%x)(%x%x)$")
	local ac = tonumber(r,16) .. ":" .. tonumber(g,16) .. ":" .. tonumber(b,16)
	s.timeLeft:SetText(cc .. "|A:auctionhouse-icon-clock:14:14:0:0:" .. ac .. "|a " .. SecondsToTime(d))
	if notify then
		EV("POFF_ORDER_TICK", s.root, i, oi.orderID)
	end
end
local function confOrderRow(s, oi, i, _cause)
	local wr, orderName, rei, rs, et = s.root, oi.requestName, oi.recipeInfo, ""
	if not rei.learned then
		orderName = "|A:transmog-icon-remove:12:12:|a|cffa0a0a0 " .. orderName:gsub("|c%x%x%x%x%x%x%x%x", "")
		et = "|A:transmog-icon-remove:12:12:|a|cffe01010 " .. PROFESSIONS_CRAFTER_CANT_CLAIM_UNLEARNED
	elseif rei.firstCraft then
		rs = (rs ~= "" and rs or "    ") .. "|A:Professions_Icon_FirstTimeCraft:14:12:0:1|a"
		et = "|A:Professions_Icon_FirstTimeCraft:14:10:0:1|a " .. PROFESSIONS_FIRST_CRAFT
	end
	if DIFFICULTY_ATLAS[rei.relativeDifficulty] and rei.canSkillUp then
		local d, sk = rei.relativeDifficulty, rei.numSkillUps
		rs = (rs ~= "" and rs or "  ") .. "  |A:" .. DIFFICULTY_ATLAS[d] .. ":13:14:|a"
		rs = (sk and sk > 1 and rs .. DIFFICULTY_COLOR_CODE[d] .. sk .. "|r" or rs)
	end
	s.orderInfo, wr.orderID, wr.skillLineAbilityID = oi, oi.orderID, oi.skillLineAbilityID
	s.request:SetText(orderName .. rs)
	s.reward:SetText(oi.goldRewardString)
	s.evenBG:SetShown(i % 2 == 0)
	confOrderRowPatron(i, s, false)
	confIconButton(s.mainIcon, oi, nil, nil, et)
	local rr, rrw = s.rewards, s.rewardsW
	for i=1, #oi.npcOrderRewards do
		local ri, rs = oi.npcOrderRewards[i], rr[i] or Acquire("IconButton", wr)
		rs.root:SetPoint("TOPLEFT", REWARD_COLUMN_XOFS + 4 + 36*(i-1), -18)
		confIconButton(rs, ri, ri.count)
		rr[i], rrw[i] = rs, rs.root
	end
	releaseIconButtons(rr, rrw, #oi.npcOrderRewards+1)
	local rr, rrw, sm, ni = s.reagents, s.reagentsW, oi.recipeSchematic, 1
	for i=1, #sm.reagentSlotSchematics do
		local rss = sm.reagentSlotSchematics[i]
		if rss.required and not rss.cover then
			local rs = rr[ni] or Acquire("IconButton", wr)
			rs.root:SetPoint("TOPLEFT", 21 + 36*ni, -18)
			rr[ni], rrw[ni], ni = rs, rs.root, ni + 1
			confIconButton(rs, rss.reagents[1], rss.quantityRequired, rss.reagents, nil, true)
		end
	end
	if (oi.lameConcentrationCost or 0) > 0 and oi.concentrationCurrencyID then
		local c1, c2, c3 = oi.lameConcentrationCost, oi.goodConcentrationCost, oi.bestConcentrationCost
		SHARED_CONC_DATA.currencyID = oi.concentrationCurrencyID
		local rs = rr[ni] or Acquire("IconButton", wr)
		rs.root:SetPoint("TOPLEFT", 21 + 36*ni, -18)
		rr[ni], rrw[ni], ni = rs, rs.root, ni + 1
		confIconButton(rs, SHARED_CONC_DATA, oi.lameConcentrationCost, nil, {oi.concentrationCurrencyID, c1, c2, c3}, true)
	end
	releaseIconButtons(rr, rrw, ni)
	s.artText:SetShown(ni == 1)
	EV("POFF_ORDER_INIT", wr, i, oi.orderID)
end
local function confOrderList(oa, cause)
	oa = sortOrders(oa)
	ui.nextUpdateTick, ui.forceResync = GetTime() + 60, nil
	ui.syncCount, ui.syncID, ui.orderList = oa and #oa or 0, ui.syncID + 1, oa
	local rows, rowsW, clip, origin = ui.rows, ui.rowsW, ui.clip, ui.origin
	for i=1, #oa do
		local oi, s = oa[i], rows[i] or Acquire("OrderRow", clip)
		s.root:SetPoint("TOPLEFT", origin, 0, -54 * (i-1))
		rows[i], rowsW[i] = s, s.root
		confOrderRow(s, oi, i, cause)
	end
	ui.bar:SetMinMaxValues(0, math.max(0, #oa-10))
	for i=#oa+1, #rows do
		local s = rows[i]
		releaseIconButtons(s.rewards, s.rewardsW, 1)
		releaseIconButtons(s.reagents, s.reagentsW, 1)
		rows[i], rowsW[i] = Release("OrderRow", s.root)
	end
end
local syncOrderList do
	local request = {
		profession=0, orderType=3, forCrafter=true, offset=0,
		searchFavorites=false, initialNonPublicSearch=false,
		primarySort=DUMMY_SORT, secondarySort=DUMMY_SORT,
		callback = function(res, ot)
			if res == 0 and ot == 3 and ui.root:IsVisible() then
				syncOrderList("rco-callback")
			end
		end
	}
	function syncOrderList(cause)
		local oa, profID, syncID;
		oa, ui.partialData = prepareOrders(C_CraftingOrders.GetCrafterOrders())
		if cause == "rco-callback" then
			ui.callbackSyncID, ui.callbackTime = ui.syncID, nil
		elseif (ui.partialData or #oa ~= ui.orderCount and ui.orderCount ~= 0 or not ui.callbackSyncID) then
			profID, syncID = C_TradeSkillUI.GetBaseProfessionInfo().profession, ui.syncID
			if profID and C_TradeSkillUI.IsNearProfessionSpellFocus(profID) then
				request.profession, ui.callbackTime = profID, GetTime()
				C_CraftingOrders.RequestCrafterOrders(request)
				if ui.syncID ~= syncID then
					return
				end
			end
		end
		return confOrderList(oa, cause)
	end
end

do -- UI
	local root = Acquire("RootUI", nil).root
	root:SetPoint("BOTTOMRIGHT", -2, 3)
	ui.clip:SetScript("OnShow", function()
		ui.forceResync = "onshow-resync"
	end)
	ui.clip:SetScript("OnUpdate", function()
		if ui.forceResync then
			syncOrderList(ui.forceResync)
		elseif ui.callbackTime and ui.callbackTime < (GetTime() - 0.125) then
			syncOrderList("rco-poll")
		elseif ui.nextUpdateTick and ui.nextUpdateTick < GetTime() then
			ui.nextUpdateTick = GetTime() + 60
			for i=1, #ui.rows do
				confOrderRowPatron(i, ui.rows[i], true)
			end
		end
	end)
	hooksecurefunc(ProfessionsFrame.OrdersPage, "SetCraftingOrderType", function(_, ot)
		local show = ot == 3 and not IsModifiedClick("ALT-SHIFT-BOOM")
		local bshow, bf = not show, ProfessionsFrame.OrdersPage.BrowseFrame
		bf.OrderList:SetShown(bshow)
		bf.SearchButton:SetShown(bshow)
		bf.FavoritesSearchButton:SetShown(bshow)
		ui.root:SetShown(show)
	end)
	function ui.cycleSortOrder(hid, reverse)
		if ui.sortBy ~= hid then
			ui.sortBy, ui.sortAsc = hid, not reverse
		elseif ui.sortAsc ~= reverse then
			ui.sortAsc = reverse
		else
			ui.sortBy = nil
		end
		if ui.sortBy then
			ui.sortArrow:SetParent(ui.headers[hid])
			ui.sortArrow:ClearAllPoints()
			ui.sortArrow:SetPoint("LEFT", ui.headers[hid]:GetFontString(), "RIGHT", 3, 0)
			ui.sortArrow:SetTexCoord(0, 1, ui.sortAsc and 1 or 0, ui.sortAsc and 0 or 1)
		end
		ui.sortArrow:SetShown(not not ui.sortBy)
		confOrderList(ui.orderList, "sort")
	end
	function root:RegisterOrderCallback(fun, includeTicks)
		assert(type(fun) == "function", 'Syntax: :RegisterOrderCallback(func[, includeTicks])')
		EV.POFF_ORDER_INIT = fun
		if includeTicks then
			EV.POFF_ORDER_TICK = fun
		end
	end
end

function EV:CRAFTINGORDERS_UPDATE_ORDER_COUNT(ot, count)
	if ot == 3 then
		if (ui.orderCount ~= count or ui.partialData) and ui.root:IsVisible() then
			ui.forceResync = "cuoc-resync"
		end
		ui.orderCount = count
	end
end
function EV:CRAFTINGORDERS_CAN_REQUEST()
	if (ui.syncCount ~= ui.orderCount or ui.partialData or not ui.callbackSyncID) and ui.root:IsVisible() then
		ui.forceResync = "ccr-resync"
	end
end
function EV:CRAFTINGORDERS_UPDATE_CUSTOMER_NAME(newCustomerName, orderID)
	for i=1,#ui.rows do
		local s = ui.rows[i]
		if s.orderInfo.orderID == orderID then
			s.orderInfo.customerName = newCustomerName
			confOrderRowPatron(i, s, true)
		end
	end
end
function EV:CRAFTINGORDERS_UPDATE_REWARDS(newRewards, orderID)
	for i=1,#ui.rows do
		local s = ui.rows[i]
		if s.orderInfo.orderID == orderID then
			s.orderInfo.npcOrderRewards = newRewards
			confOrderRow(s, s.orderInfo, i, "cur-refresh")
		end
	end
end
function EV:ITEM_DATA_LOAD_RESULT(iid, ok)
	for i=1, ok and not ui.forceResync and ui.root:IsVisible() and #ui.rows or 0 do
		local oi = ui.rows[i].orderInfo
		if oi.itemID == iid and oi.badName then
			mangleOrderName(oi)
			confOrderRow(ui.rows[i], oi, i, 'idlr-refresh')
		end
	end
end
function EV:TRADE_SKILL_DATA_SOURCE_CHANGED()
	ui.callbackSyncID = nil
end

local OrderMultiButton = CreateFrame("Button", nil, ProfessionsFrame.OrdersPage.OrderView.OrderInfo, "MainMenuFrameButtonTemplate,InsecureActionButtonTemplate") do
	local OrderView = ProfessionsFrame.OrdersPage.OrderView
	local OrderInfo = OrderView.OrderInfo
	local ConcToggleButton = OrderView.OrderDetails.SchematicForm.Details.CraftingChoicesContainer.ConcentrateContainer.ConcentrateToggleButton
	local function GetCurrentOrderMirrorButton()
		local b1, b2, b3 = OrderInfo.StartOrderButton, OrderView.CreateButton, OrderView.CompleteOrderButton
		if b2:IsShown() then
			if (C_CraftingOrders.GetClaimedOrder() or "").isFulfillable then
				return b3, 3
			end
			return b2, 2
		elseif b1:IsShown() then
			return b1, 1
		elseif b3:IsShown() then
			return b3, 3
		end
	end
	local function DoesCurrentOrderNeedConcentration()
		local oi = OrderView.order
		local reqQuality = oi and oi.minQuality or 0
		local curQualityBase = math.floor(ConcToggleButton.quality or 0) - (ConcToggleButton:GetChecked() and 1 or 0)
		return reqQuality > 1 and not ConcToggleButton:AtMaxQuality() and curQualityBase < reqQuality
	end
	local ConcMirrorButton = CreateFrame("CheckButton", nil, OrderMultiButton, "InsecureActionButtonTemplate") do
		ConcMirrorButton:SetSize(28,28)
		ConcMirrorButton:SetPoint("RIGHT", OrderMultiButton, "LEFT", -4, 0)
		ConcMirrorButton:SetNormalAtlas("UI-HUD-ActionBar-IconFrame")
		ConcMirrorButton:SetPushedAtlas("UI-HUD-ActionBar-IconFrame-Down")
		ConcMirrorButton:SetHighlightAtlas("UI-HUD-ActionBar-IconFrame-Mouseover")
		ConcMirrorButton:SetCheckedTexture("Interface/ICONS/Temp")
		ConcMirrorButton:GetCheckedTexture():SetAtlas("UI-HUD-ActionBar-IconFrame-Mouseover")
		ConcMirrorButton:SetDisabledTexture("Interface/ICONS/UI_Concentration")
		ConcMirrorButton:GetDisabledTexture():SetDesaturated(true)
		local ico = ConcMirrorButton:CreateTexture(nil, "BACKGROUND")
		ico:SetPoint("TOPLEFT")
		ico:SetPoint("BOTTOMRIGHT", -2, 0)
		ico:SetTexture("Interface/ICONS/UI_Concentration")
		ConcMirrorButton:RegisterForClicks("LeftButtonUp", "LeftButtonDown")
		ConcMirrorButton:SetMotionScriptsWhileDisabled(true)
		ConcMirrorButton:SetAttribute("useOnKeyDown", false)
		ConcMirrorButton:SetAttribute("type", "click")
		ConcMirrorButton:SetAttribute("clickbutton", ConcToggleButton)
		ConcMirrorButton:SetScript("OnEnter", function(_, ...)
			ConcToggleButton:GetScript("OnEnter")(ConcMirrorButton, ...)
		end)
		ConcMirrorButton:SetScript("OnLeave", function(_, ...)
			ConcToggleButton:GetScript("OnLeave")(ConcMirrorButton, ...)
		end)
		for k in pairs(ProfessionsConcentrateToggleButtonMixin) do
			ConcMirrorButton[k] = function(_, ...) return ConcToggleButton[k](ConcToggleButton, ...) end
		end
	end
	local CastBar, ClearCastBarHold, ArmCastBarMirror = CreateFrame("Frame", nil, OrderMultiButton) do
		CastBar:SetPoint("BOTTOMLEFT", 4, 3)
		CastBar:SetPoint("BOTTOMRIGHT", -4, 3)
		CastBar:SetHeight(2)
		CastBar:Hide()
		local bg = CastBar:CreateTexture(nil, "BACKGROUND")
		bg:SetColorTexture(0.2, 0.2, 0.2)
		bg:SetHeight(2)
		bg:SetPoint("LEFT")
		bg:SetPoint("RIGHT")
		local tex = CastBar:CreateTexture(nil, "ARTWORK")
		tex:SetPoint("LEFT")
		tex:SetHeight(2)
		tex:SetColorTexture(1, 1, 1)
		local trackGUID, hold, armTime
		local function CastOnUpdate()
			local _, _, _, st, et, isTrade, guid = UnitCastingInfo("player")
			if isTrade and st and et then
				local w, p = CastBar:GetWidth(), (GetTime()*1000-st)/(et-st)
				tex:SetWidth(math.min(w, math.max(0.01, w*p)))
				trackGUID = guid
			elseif hold then
				tex:SetWidth(CastBar:GetWidth())
			else
				CastBar:Hide()
			end
		end
		local function IsCurrentOrderCast()
			local isTrade, _, _, sid = select(6, UnitCastingInfo("player"))
			local co = OrderView.order
			return isTrade and sid == (co and co.spellID)
		end
		local function WatchCast(_, e, _, guid)
			if e == "UNIT_SPELLCAST_START" and armTime and (GetTime() - armTime) < 5 and IsCurrentOrderCast() and OrderMultiButton:IsVisible() then
				tex:SetVertexColor(1, 0.75, 0)
				CastBar:Show()
				CastOnUpdate(CastBar)
				armTime = nil
			elseif e == "UNIT_SPELLCAST_SUCCEEDED" and guid == trackGUID then
				CastBar:Show()
				tex:SetVertexColor(0.15, 0.85, 0.25)
				hold, trackGUID = 1, nil
			elseif e == "UNIT_SPELLCAST_STOP" and guid == trackGUID and not hold then
				CastBar:Hide()
			end
		end
		function ClearCastBarHold()
			hold = nil
		end
		function ArmCastBarMirror()
			armTime = GetTime()
		end
		CastBar:SetScript("OnEvent", WatchCast)
		CastBar:SetScript("OnUpdate", CastOnUpdate)
		CastBar:RegisterUnitEvent("UNIT_SPELLCAST_START", "player")
		CastBar:RegisterUnitEvent("UNIT_SPELLCAST_STOP", "player")
		CastBar:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
	end
	local abName, abInner = "POFF!" do
		local pfx, i = abName, 1
		while _G[abName] ~= nil do
			abName = pfx .. i
		end
		abInner = CreateFrame("Button", abName, nil, "InsecureActionButtonTemplate")
		abInner:SetAttribute("useOnKeyDown", false)
		local pendingClickA, pendingClickB, pendingClickC = nil
		local pendingSoundA = nil
		local function setPendingClickHandlers(a,b,c)
			pendingClickA, pendingClickB, pendingClickC = a,b,c
		end
		local function startOrder()
			return "click", OrderView.OrderInfo.StartOrderButton
		end
		local function craftOrderA()
			if ConcToggleButton:IsShown() and ConcToggleButton:GetChecked() and not DoesCurrentOrderNeedConcentration() then
				return "click", ConcToggleButton
			end
		end
		local function craftOrderB()
			local ok, psid = PlaySound(SOUNDKIT.IG_MAINMENU_OPEN)
			pendingSoundA = ok and psid or nil
			ArmCastBarMirror()
			return "click", OrderView.CreateButton
		end
		local function craftOrderC()
			local _, csp = StaticPopup_Visible("GENERIC_CONFIRMATION")
			if csp and csp.data.text == CRAFTING_ORDERS_OWN_REAGENTS_CONFIRMATION then
				return "click", csp:GetButton(1)
			end
		end
		local function completeOrder()
			return "click", OrderView.CompleteOrderButton
		end
		local function stopCasting()
			-- Outer SABT will have already executed /stopcasting for us.
			PlaySound(12334)
		end
		abInner:SetScript("PreClick", function()
			local at, aa
			if pendingClickA then
				at, aa = pendingClickA()
			end
			pendingClickA, pendingClickB, pendingClickC = pendingClickB, pendingClickC, nil
			if at == "click" then
				abInner:SetAttribute("type", "click")
				abInner:SetAttribute("clickbutton", aa)
			else
				abInner:SetAttribute("type", nil)
			end
		end)
		OrderMultiButton:SetScript("PreClick", function()
			if InCombatLockdown() then
				GameTooltip:SetOwner(OrderMultiButton, "ANCHOR_TOP")
				GameTooltip:SetText("|cffff2000" .. SPELL_FAILED_AFFECTING_COMBAT);
				return -- InSABT OnClick won't do anything
			end
			local _mbtn, idx = GetCurrentOrderMirrorButton()
			if idx == 1 then
				setPendingClickHandlers(startOrder)
			elseif idx == 2 then
				if UnitCastingInfo("player") then
					setPendingClickHandlers(stopCasting)
				else
					setPendingClickHandlers(craftOrderA, craftOrderB, craftOrderC)
				end
			elseif idx == 3 then
				setPendingClickHandlers(completeOrder)
			end
			OrderMultiButton:SetAttribute("type", pendingClickA and "macro" or nil)
			if pendingClickA then
				PlaySound(SOUNDKIT.U_CHAT_SCROLL_BUTTON)
			end
		end)
		OrderMultiButton:SetScript("PostClick", function()
			local sid, ok, esh
			sid, pendingSoundA = pendingSoundA
			setPendingClickHandlers(nil)
			if sid then
				ok, esh = PlaySound(SOUNDKIT.IG_MAINMENU_OPEN)
				for i=sid, math.min(ok and esh or sid, sid+10) do
					StopSound(i)
				end
			end
		end)
	end
	OrderMultiButton:SetAttribute("useOnKeyDown", false)
	OrderMultiButton:SetAttribute("type", "macro")
	OrderMultiButton:SetAttribute("macrotext", SLASH_STOPCASTING1 .. "\n" .. (SLASH_CLICK1 .. " " .. abName .. "\n"):rep(3))
	OrderMultiButton:SetHeight(32)
	OrderMultiButton:SetPoint("BOTTOM", 4, 50)
	OrderMultiButton:SetText("Magic Button")
	OrderMultiButton:SetNormalFontObject(GameFontNormalMed3)
	OrderMultiButton:SetHighlightFontObject(GameFontHighlightMedium)
	OrderMultiButton:SetDisabledFontObject(GameFontDisableMed3)
	local conParent = CreateFrame("Frame", nil, OrderInfo.StartOrderButton:GetParent())
	conParent:SetAllPoints()
	OrderInfo.StartOrderButton:SetParent(conParent)
	local function FixHighlightFont(b)
		b:LockHighlight()
		b:UnlockHighlight()
	end
	local function ValidateMultiButton()
		local mbtn, idx = GetCurrentOrderMirrorButton()
		OrderMultiButton:SetEnabled(mbtn and mbtn:IsEnabled() or false)
		FixHighlightFont(OrderMultiButton) -- Client bug: SetEnabled ignores highlight font
		OrderMultiButton:SetText(idx == 1 and PROFESSIONS_START_ORDER
		                      or idx == 2 and mbtn:GetText()
		                      or idx == 3 and PROFESSIONS_COMPLETE_ORDER or "???")
		if idx == 2 then
			ConcMirrorButton:SetChecked(ConcToggleButton:GetChecked())
			ConcMirrorButton:SetEnabled(ConcToggleButton:IsEnabled())
			ConcMirrorButton:SetShown(DoesCurrentOrderNeedConcentration())
		else
			ConcMirrorButton:Hide()
			ClearCastBarHold()
		end
	end
	OrderMultiButton:HookScript("OnShow", function()
		conParent:Hide()
		ValidateMultiButton()
	end)
	OrderMultiButton:HookScript("OnHide", function()
		conParent:Show()
		OrderMultiButton:Hide()
		ClearCastBarHold()
		if GameTooltip:IsOwned(OrderMultiButton) then
			GameTooltip:Hide()
		end
	end)
	local MirrorOnEnter do
		local mirroredOnEnterFor
		local function MirrorOnLeave(self)
			local onLeave = mirroredOnEnterFor and mirroredOnEnterFor:GetScript("OnLeave")
			if onLeave then
				securecall(onLeave, self)
			end
			mirroredOnEnterFor = nil
			if not OrderMultiButton:IsMouseMotionFocus() and GameTooltip:IsOwned(OrderMultiButton) then
				GameTooltip:Hide()
			end
		end
		function MirrorOnEnter(self, ...)
			local m = GetCurrentOrderMirrorButton()
			local mOnEnter = m and m:GetScript("OnEnter")
			if mirroredOnEnterFor and mirroredOnEnterFor ~= m then
				MirrorOnLeave(self)
			end
			mirroredOnEnterFor = mOnEnter and m
			if mOnEnter then
				mOnEnter(self, ...)
				local tip = _G.GameTooltip
				if tip:GetOwner() == mirroredOnEnterFor and tip:IsShown() then
					tip:ClearAllPoints()
					tip:SetPoint("TOPLEFT", self, "TOPRIGHT", 4, 8)
				end
			end
		end
		OrderMultiButton:SetScript("OnEnter", MirrorOnEnter)
		OrderMultiButton:SetScript("OnLeave", MirrorOnLeave)
	end
	hooksecurefunc(OrderView, "SetOrderState", function(self)
		if self ~= OrderView then return end
		ValidateMultiButton()
		if OrderMultiButton:IsMouseMotionFocus() then
			MirrorOnEnter(OrderMultiButton)
		end
	end)
	hooksecurefunc(OrderView, "UpdateCreateButton", ValidateMultiButton)
	hooksecurefunc(OrderView, "UpdateStartOrderButton", ValidateMultiButton)
	hooksecurefunc(OrderView, "SetOrder", function(_, order)
		local isNPCOrder = order.orderType == Enum.CraftingOrderType.Npc
		OrderMultiButton:SetShown(isNPCOrder)
	end)
end

local function pickOfferIfMatch(orderInfo, q, n)
	local qIsAcuity = q == "acuity" or q == "moxie"
	if orderInfo.recipeInfo.learned and
	  (qIsAcuity and orderInfo.rewardAcuity >= n or
	   q == "kp" and orderInfo.rewardKnowledge >= n or
	   q == "") then
		return true, ProfessionsFrame.OrdersPage:ViewOrder(orderInfo)
	end
end
local function maybeShowPickWarning()
	if ui.pendingPickWarning then
		ui.pendingPickWarning = nil
		print("|cfff00000" .. L"No matching patron orders available.")
	end
end
SLASH_POFF_PICK1, SLASH_POFF_PICK2, SLASH_POFF_PICK3 = "/pickpo", "/pickpoff", "/pickpatronoffer"
function SlashCmdList.POFF_PICK(msg)
	if not ui.root:IsVisible() then return end
	local qk, qc = msg:lower():match("^%s*(.-)%s*(%d*)%s*$")
	qc = qc ~= "" and qc+0 or 1
	for i=1, #ui.orderList do
		if pickOfferIfMatch(ui.orderList[i], qk, qc) then
			ui.pendingPickWarning = nil
			return
		end
	end
	if not ui.pendingPickWarning then
		ui.pendingPickWarning = 1
		C_Timer.After(0, maybeShowPickWarning)
	end
end

function ProfessionsFrame.OrdersPage.OrderView:SetOverrideCastBarActive()
	-- The original chokes on secrets when the view is tainted
end