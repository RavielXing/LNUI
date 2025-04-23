local addonName = string.gsub((...), '_Config$', '')
local addon = _G[addonName]

local cfg = addon.cfg
local panel = addon.panel

panel.controls = {}

local soundList = {
	'', 'Off',
	566564, 'Bell 1',
	565853, 'Bell 2',
	839999, 'Ice Shard',
	623880, 'Impact',
	565875, 'Orb Explode',
	569673, 'Pet Call',
	542499, 'Roar Dwarf',
	542504, 'Roar Orc',
	644480, 'Swoosh',
	539153, 'Whistle',
	'Interface\\AddOns\\' .. addonName .. '\\sound1.mp3', 'Custom sound1.mp3',
	'Interface\\AddOns\\' .. addonName .. '\\sound2.mp3', 'Custom sound2.mp3',
	'Interface\\AddOns\\' .. addonName .. '\\sound1.ogg', 'Custom sound1.ogg',
	'Interface\\AddOns\\' .. addonName .. '\\sound2.ogg', 'Custom sound2.ogg',
}

local UniqueName
do
	local controlID = 1

	function UniqueName(name)
		controlID = controlID + 1
		return string.format('%s_%s_%02d', addonName, name, controlID)
	end
end

function panel:ConfigOkay()
	for _, control in pairs(self.controls) do
		control.SaveValue(control.currentValue)
	end
end

function panel:ConfigDefault()
	for _, control in pairs(self.controls) do
		control.currentValue = control.defaultValue

		control.SaveValue(control.currentValue)
	end
end

function panel:ConfigRefresh()
	for _, control in pairs(self.controls) do
		control.currentValue = control.LoadValue()

		control:UpdateValue()
	end
end

function panel:CreateHeading(text)
	local title = self:CreateFontString(nil, 'ARTWORK', 'GameFontNormalLeft')
	title:SetText(text)

	return title
end

function panel:CreateText(text)
	local blob = self:CreateFontString(nil, 'ARTWORK', 'GameFontHighlightSmallLeft')
	blob:SetText(text)

	return blob
end

function panel:CreateCheckBox(text, LoadValue, SaveValue, defaultValue)
	local checkBox = CreateFrame('CheckButton', UniqueName('CheckButton'), self, 'InterfaceOptionsCheckButtonTemplate')

	checkBox.LoadValue = LoadValue
	checkBox.SaveValue = SaveValue
	checkBox.defaultValue = defaultValue
	checkBox.UpdateValue = function(self) self:SetChecked(self.currentValue) end

	getglobal(checkBox:GetName() .. 'Text'):SetText(text)

	checkBox:SetScript('OnClick', function(self)
		self.currentValue = self:GetChecked()
		self.SaveValue(self.currentValue)
	end)

	self.controls[checkBox:GetName()] = checkBox

	return checkBox
end

local function DropDownOnClick(_, dropDown, selectedValue)
	dropDown.currentValue = selectedValue
	UIDropDownMenu_SetText(dropDown, dropDown.valueTexts[selectedValue])
	dropDown.SaveValue(selectedValue)
end

local function DropDownInitialize(frame)
	local info = UIDropDownMenu_CreateInfo()

	for i=1,#frame.valueList,2 do
		local k, v = frame.valueList[i], frame.valueList[i + 1]
		info.text = v
		info.value = k
		info.checked = frame.currentValue == k
		info.func = DropDownOnClick
		info.arg1, info.arg2 = frame, k
		UIDropDownMenu_AddButton(info)
	end
end

function panel:CreateDropDown(text, valueList, LoadValue, SaveValue, defaultValue)
	local dropDown = CreateFrame('Frame', UniqueName('DropDown'), self, 'UIDropDownMenuTemplate')

	local title = self:CreateFontString(nil, 'ARTWORK', 'GameFontNormalSmallLeft')
	title:SetText(text)
	title:SetPoint('BOTTOMLEFT', dropDown, 'TOPLEFT', 16, 0)

	dropDown.LoadValue = LoadValue
	dropDown.SaveValue = SaveValue
	dropDown.defaultValue = defaultValue
	dropDown.UpdateValue = function(self)
		UIDropDownMenu_SetText(self, self.valueTexts[self.currentValue])
	end

	dropDown.valueList = valueList
	dropDown.valueTexts = {}
	for i=1,#valueList,2 do
		local k, v = valueList[i], valueList[i + 1]
		dropDown.valueTexts[k] = v
	end

	dropDown:SetScript('OnShow', function(self)
		UIDropDownMenu_Initialize(self, DropDownInitialize)
	end)

	UIDropDownMenu_JustifyText(dropDown, 'LEFT')
	UIDropDownMenu_SetWidth(dropDown, 120)
	UIDropDownMenu_SetButtonWidth(dropDown, 144)

	self.controls[dropDown:GetName()] = dropDown

	return dropDown
end

function panel:Initialize()
	self.okay = self.ConfigOkay
	self.default = self.ConfigDefault
	self.refresh = self.ConfigRefresh

	local controlCheckBoxEnabled = self:CreateCheckBox(
		'启用插件',
		function() return cfg.isEnabled end,
		function(v) if v then addon:Enable() else addon:Disable() end end,
		true)
	controlCheckBoxEnabled:SetPoint('TOPLEFT', 16, -64)

	local controlDropDownSoundOwn = self:CreateDropDown(
		'自己打断时播放声音',
		soundList,
		function() return cfg.soundOwn end,
		function(v) cfg.soundOwn = v end,
		'')
	controlDropDownSoundOwn:SetPoint('TOPLEFT', controlCheckBoxEnabled, 'BOTTOMLEFT', 0, -24)

	local controlButtonSoundOwn = CreateFrame('Button', nil, panel)
	controlButtonSoundOwn:SetWidth(16)
	controlButtonSoundOwn:SetHeight(16)
	controlButtonSoundOwn:SetPoint('LEFT', controlDropDownSoundOwn, 'RIGHT', 0, 0)
	controlButtonSoundOwn:SetScript('OnClick', function()
		PlaySoundFile(controlDropDownSoundOwn.currentValue or '', 'MASTER')
	end)
	local speakerOwnOff = controlButtonSoundOwn:CreateTexture(nil, 'BACKGROUND')
	speakerOwnOff:SetTexture('Interface\\Common\\VoiceChat-Speaker')
	speakerOwnOff:SetAllPoints(controlButtonSoundOwn)
	local speakerOwnOn = controlButtonSoundOwn:CreateTexture(nil, 'HIGHLIGHT')
	speakerOwnOn:SetTexture('Interface\\Common\\VoiceChat-On')
	speakerOwnOn:SetAllPoints(controlButtonSoundOwn)

	local controlDropDownSoundOther = self:CreateDropDown(
		'队友打断时播放声音',
		soundList,
		function() return cfg.soundOther end,
		function(v) cfg.soundOther = v end,
		'')
	controlDropDownSoundOther:SetPoint('TOPLEFT', controlDropDownSoundOwn, 'TOPRIGHT', 32, 0)

	local controlButtonSoundOther = CreateFrame('Button', nil, panel)
	controlButtonSoundOther:SetWidth(16)
	controlButtonSoundOther:SetHeight(16)
	controlButtonSoundOther:SetPoint('LEFT', controlDropDownSoundOther, 'RIGHT', 0, 0)
	controlButtonSoundOther:SetScript('OnClick', function()
		PlaySoundFile(controlDropDownSoundOther.currentValue or '', 'MASTER')
	end)
	local speakerOtherOff = controlButtonSoundOther:CreateTexture(nil, 'BACKGROUND')
	speakerOtherOff:SetTexture('Interface\\Common\\VoiceChat-Speaker')
	speakerOtherOff:SetAllPoints(controlButtonSoundOther)
	local speakerOtherOn = controlButtonSoundOther:CreateTexture(nil, 'HIGHLIGHT')
	speakerOtherOn:SetTexture('Interface\\Common\\VoiceChat-On')
	speakerOtherOn:SetAllPoints(controlButtonSoundOther)

	local controlHeadingSolo = self:CreateHeading('独自一人时')
	controlHeadingSolo:SetPoint('TOPLEFT', controlDropDownSoundOwn, 'BOTTOMLEFT', 0, -20)

	local controlDropDownSoloOwn = self:CreateDropDown(
		'自己打断通告',
		{ 'off', '关', 'self', '自己可见', 'say', '说' },
		function() return cfg.solo.own end,
		function(v) cfg.solo.own = v end,
		'self')
	controlDropDownSoloOwn:SetPoint('TOPLEFT', controlHeadingSolo, 'BOTTOMLEFT', 0, -24)

	local controlHeadingInstance = self:CreateHeading('在副本队伍时')
	controlHeadingInstance:SetPoint('TOPLEFT', controlDropDownSoloOwn, 'BOTTOMLEFT', 0, -20)

	local controlDropDownInstanceOwn = self:CreateDropDown(
		'自己打断通告',
		{ 'off', '关', 'self', '自己可见', 'say', '说', 'instance', '副本频道' },
		function() return cfg.instance.own end,
		function(v) cfg.instance.own = v end,
		'self')
	controlDropDownInstanceOwn:SetPoint('TOPLEFT', controlHeadingInstance, 'BOTTOMLEFT', 0, -24)

	local controlDropDownInstanceOther = self:CreateDropDown(
		'队友打断时',
		{ 'off', '关', 'self', '自己可见', 'say', '说', 'instance', '副本频道' },
		function() return cfg.instance.other end,
		function(v) cfg.instance.other = v end,
		'self')
	controlDropDownInstanceOther:SetPoint('TOPLEFT', controlDropDownInstanceOwn, 'TOPRIGHT', 32, 0)

	local controlHeadingGroup = self:CreateHeading('在小队时')
	controlHeadingGroup:SetPoint('TOPLEFT', controlDropDownInstanceOwn, 'BOTTOMLEFT', 0, -20)

	local controlDropDownGroupOwn = self:CreateDropDown(
		'自己打断通告',
		{ 'off', '关', 'self', '自己可见', 'say', '说', 'party', '队伍频道' },
		function() return cfg.party.own end,
		function(v) cfg.party.own = v end,
		'self')
	controlDropDownGroupOwn:SetPoint('TOPLEFT', controlHeadingGroup, 'BOTTOMLEFT', 0, -24)

	local controlDropDownGroupOther = self:CreateDropDown(
		'队友打断时',
		{ 'off', '关', 'self', '自己可见', 'say', '说', 'party', '队伍频道' },
		function() return cfg.party.other end,
		function(v) cfg.party.other = v end,
		'self')
	controlDropDownGroupOther:SetPoint('TOPLEFT', controlDropDownGroupOwn, 'TOPRIGHT', 32, 0)

	local controlHeadingRaid = self:CreateHeading('在团队时')
	controlHeadingRaid:SetPoint('TOPLEFT', controlDropDownGroupOwn, 'BOTTOMLEFT', 0, -20)

	local controlDropDownRaidOwn = self:CreateDropDown(
		'自己打断通告',
		{ 'off', '关', 'self', '自己可见', 'say', '说', 'party', '队伍频道', 'raid', '团队频道' },
		function() return cfg.raid.own end,
		function(v) cfg.raid.own = v end,
		'say')
	controlDropDownRaidOwn:SetPoint('TOPLEFT', controlHeadingRaid, 'BOTTOMLEFT', 0, -24)

	local controlDropDownRaidOther = self:CreateDropDown(
		'队友打断时',
		{ 'off', '关', 'self', '自己可见', 'say', '说', 'party', '队伍频道', 'raid', '团队频道' },
		function() return cfg.raid.other end,
		function(v) cfg.raid.other = v end,
		'self')
	controlDropDownRaidOther:SetPoint('TOPLEFT', controlDropDownRaidOwn, 'TOPRIGHT', 32, 0)

	local controlTextExplain = self:CreateText('媛姐贴士:副本队伍是指通过队伍查找器建立的队伍')
	controlTextExplain:SetPoint('TOPLEFT', controlDropDownRaidOwn, 'BOTTOMLEFT', 0, -30)
	controlTextExplain:SetPoint('RIGHT', -16, 0)
end

panel:Hide()
panel:Initialize()
panel:ConfigRefresh()
panel:Show()
