------------------------------------------------------------
-- Scrollable.lua
--
-- Abin
-- 2012/1/26
------------------------------------------------------------

local type = type
local InCombatLockdown = InCombatLockdown

local _, addon = ...
local L = addon.L
local templates = addon.templates

local PREFIX = [[
	local count = self:GetAttribute("spellCount") or 0
	if count > 1 then
		local index = self:GetAttribute("index") - (delta or 0)
		if index < 1 then
			index = count
		elseif index > count then
			index = 1
		end
		self:SetAttribute("index", index)
		local spell = self:GetAttribute("spellList"..index)
		local attr = self:GetAttribute("scrollattr")
		if attr then
			self:SetAttribute(attr, spell)
		end
]]

local SURFIX = [[
		self:CallMethod("_OnIndexChanged", index, 1)
	end
]]

local function Button_UpdateAttribute(self, index)
    if(index) then self:SetAttribute('index', index) end
    return self:Execute[[ self:RunAttribute'_onmousewheel' ]]
end

local function Button_OnIndexChanged(self, index, save)
	self.index = index
	self:SetSpell(self.spellList[index])
	if self.spellList2 then
		self:SetSpell2(self.spellList2[index])
	end

	if save then
		addon:SaveData("specdb", self.key, index)
	end

	self:Call("OnIndexChanged", index, self.spell)
end

local function Button_SetMaxIndex(self, maxIndex)
	if InCombatLockdown() then
		return
	end

	if type(maxIndex) ~= "number" or maxIndex < 1 or maxIndex >= #self.spellList then
		maxIndex = nil
	end

	self.maxIndex = maxIndex
	if maxIndex then
		self:SetAttribute("spellCount", maxIndex)
		if self.index > maxIndex then
			Button_OnIndexChanged(self, maxIndex, 1)
			Button_UpdateAttribute(self, maxIndex)
			-- 只剩1项时滚轮片段(count > 1)整段不跑, 点击属性还停在原来那项: 直接写上, 图标和点击才一致
			if maxIndex == 1 and self.scrollAttr and self.spellList[1] then
				self:SetAttribute(self.scrollAttr, self.spellList[1].id)
			end
		end
	else
		self:SetAttribute("spellCount", #self.spellList)
	end
end

-- 存档里这个按钮选到第几项; 没记录或超出当前列表就落默认
local function SavedIndex(self)
	local index = addon:LoadData("specdb", self.key)
	if type(index) ~= "number" or index < 1 or index > #self.spellList then
		index = addon.DEFAULTS.scrollIndex
	end
	return index
end

local function Button_OnTalentSwitch(self)
	local index = SavedIndex(self)

	self:SetAttribute("index", index)
	Button_OnIndexChanged(self, index)
	Button_UpdateAttribute(self, index)
	self:UpdateTimer()
end

local function Button_GetListSpell(self, index)
	return self.spellList[index]
end

local function Button_ModifyListSpell(self, index, data)
	if type(data) ~= "table" then
		return
	end

	local old = Button_GetListSpell(self, index)
	if data ~= old then
		self.spellList[index] = data
		if self.index == index then
			Button_OnIndexChanged(self, index)
			Button_UpdateAttribute(self, index)
			self:UpdateTimer()
		end
	end

	return old
end

local function Button_OnTooltipScrollText(self, tooltip)
	tooltip:AddLine(L["mouse wheel choose"]..self.category, 1, 1, 1, 1)
end

-- 战斗中不能对受保护按钮SetAttribute, 把整个滚轮配置推迟到脱战
local function ApplyButtonScrollable(button, spellList, attr, snippet)
	if type(attr) ~= "string" then
		attr = "spell"
	end

	if type(spellList) ~= "table" then
		spellList = {}
	end

	button.spellList = spellList
	local scrollSnippet = PREFIX
	if type(snippet) == "string" then
		scrollSnippet = scrollSnippet.."\n"..snippet
	end
	scrollSnippet = scrollSnippet.."\n"..SURFIX

	-- 学会/遗忘技能时不少按钮会在OnSpellUpdate里重挂列表(变形/图腾/诅咒/毒药),
	-- 这里直接按存档选中项装好, 不然序号被拨回1, 要等换专精或重新启用才回来
	-- 文件加载期specdb还没就绪, 读不到就是默认项, 跟原来一样
	local index = SavedIndex(button)
	-- 列表变短时清掉多出来的旧项, 换属性时清掉旧属性
	local previousCount = button.scrollAttributeCount or 0
	for i = #spellList + 1, previousCount do
		button:SetAttribute("spellList"..i, nil)
	end
	if button.scrollAttr and button.scrollAttr ~= attr then
		button:SetAttribute(button.scrollAttr, nil)
	end
	button.scrollAttributeCount = #spellList
	button.scrollAttr = attr

	button:SetAttribute("_onmousewheel", scrollSnippet)
	button:SetAttribute("index", index)
	button:SetAttribute("spellCount", #spellList)
	button:SetAttribute(attr, nil)
	button:SetAttribute("scrollattr", attr)

	local i
	for i = 1, #spellList do
		local data = spellList[i]
		if type(data) == "table" then
			button:SetAttribute("spellList"..i, data.id)
			if i == index then
				button:SetAttribute(attr, data.id)
			end
		end
	end

	button.OnTooltipScrollText = Button_OnTooltipScrollText
	button._OnIndexChanged = Button_OnIndexChanged
	button.SetMaxIndex = Button_SetMaxIndex
	button.GetListSpell = Button_GetListSpell
	button.ModifyListSpell = Button_ModifyListSpell
	Button_OnIndexChanged(button, index)
	button:HookMethod("OnTalentSwitch", Button_OnTalentSwitch)


    button.__UpdateScrollAttr_163 = Button_UpdateAttribute
end

local function Button_ApplyDeferredScroll(self, combat)
	if combat or not self.deferredScroll then
		return
	end
	local args = self.deferredScroll
	self.deferredScroll = nil
	ApplyButtonScrollable(self, args[1], args[2], args[3])
end

function templates.SetButtonScrollable(button, spellList, attr, snippet)
	if InCombatLockdown() then
		button.deferredScroll = { spellList, attr, snippet }
		button:HookMethod("OnLeaveCombat", Button_ApplyDeferredScroll)
		return
	end

	ApplyButtonScrollable(button, spellList, attr, snippet)
end
