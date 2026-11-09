
local _, Core = ...
local WOW_RETAIL = Core.WOW_RETAIL
local WOW_CLASSIC = not WOW_RETAIL






local baseConfig = {


	Backdrop = { 
		CanHide = true,
		Ignore = true,
	},


	Icon = { 
		Key = "icon",
		Name = "Icon",
		Type = "Texture",
		CanMask = true,
		NoColor = true,
		NoTexture = true,
		Aura = { 
			Key = "Icon",
			Type = "Texture",
			CanMask = true,
			NoColor = true,
			NoTexture = true,
		},
		Item = { 
			Key = "icon",
			Name = "IconTexture",
			Type = "Texture",
			CanMask = true,
			NoColor = true,
			NoTexture = true,
		},
	},


	Duration = { 
		Key = "Duration",
		Type = "FontString",
		Iterate = true,
		NoColor = true,
	},


	Shadow = { 
		CanHide = true,
		Ignore = true,
	},


	Normal = { 
		Func = "GetNormalTexture",
		Name = "NormalTexture",
		Type = "Texture",
		CanHide = true,
		Item = { 
			Func = "GetNormalTexture",
			Key = (WOW_RETAIL and "NormalTexture") or nil,
			Name = "NormalTexture",
			Type = "Texture",
			CanHide = true,
		},
	},
	Disabled = { 
		Func = "GetDisabledTexture",
		Type = "Texture",
		CanHide = true,
		Hide = true,
		Iterate = true,
	},
	Pushed = { 
		Func = "GetPushedTexture",
		Key = "PushedTexture",
		Type = "Texture",
		CanMask = true,
		Iterate = true,
		UseColor = true,
		Item = { 
			Func = "GetPushedTexture",
			Key = (WOW_RETAIL and "PushedTexture") or nil,
			Type = "Texture",
			CanMask = true,
			Iterate = true,
			UseColor = true,
		},
	},
	Checked = { 
		Func = "GetCheckedTexture",
		Key = "CheckedTexture",
		Type = "Texture",
		Iterate = true,
	},


	Flash = { 
		Key = "Flash",
		Name = "Flash",
		Type = "Texture",
		CanMask = true,
		Iterate = true,
		UseColor = true,
		Item = { 
			Key = "flash",
			Type = "Texture",
			CanMask = true,
			Iterate = true,
			UseColor = true,
		},
	},


	Border = { 
		Key = "Border",
		Name = "Border",
		Type = "Texture",
		Iterate = true,
		NoColor = true,
		Aura = { 
			Key = "Border",
			Name = "Border",
			Type = "Texture",
			Iterate = true,
			NoColor = true,
		},
	},
	DebuffBorder = { 
		Key = "DebuffBorder",
		Type = "Texture",
		Iterate = true,
		NoColor = true,
	},
	EnchantBorder = { 
		Key = "TempEnchantBorder",
		Type = "Texture",
		Iterate = true,
		NoColor = true,
	},
	IconBorder = { 
		Key = "IconBorder",
		Type = "Texture",
		NoColor = true,
	},


	NewAction = { 
		Key = "NewActionTexture",
		Type = "Texture",
		Iterate = true,
	},
	SpellHighlight = { 
		Key = "SpellHighlightTexture",
		Type = "Texture",
		Iterate = true,
	},
	IconOverlay = { 
		Key = "IconOverlay",
		Type = "Texture",
		Iterate = true,
		NoColor = true,
		NoTexture = true,
	},
	UpgradeIcon = { 
		Key = "UpgradeIcon",
		Type = "Texture",
		Iterate = true,
	},
	Gloss = { 
		Ignore = true,
		CanHide = true,
	},
	IconOverlay2 = { 
		Key = "IconOverlay2",
		Type = "Texture",
		Iterate = true,
		NoColor = true,
		NoTexture = true,
	},
	NewItem = { 
		Key = "NewItemTexture",
		Type = "Texture",
		NoColor = true,
	},
	QuestBorder = { 
		Key = (WOW_RETAIL and "IconQuestTexture") or nil,
		Name = "IconQuestTexture",
		Type = "Texture",
	},


	SearchOverlay = { 
		Key = "searchOverlay",
		Name = "SearchOverlay",
		Type = "Texture",
		CanMask = true,
		Iterate = true,
		UseColor = true,
	},


	ContextOverlay = { 
		Key = "ItemContextOverlay",
		Type = "Texture",
		CanMask = true,
		Iterate = true,
		UseColor = true,
	},
	JunkIcon = { 
		Key = "JunkIcon",
		Type = "Texture",
		Iterate = true,
	},


	SlotHighlight = { 
		Key = "SlotHighlightTexture",
		Type = "Texture",
		Iterate = true,
	},


	Name = { 
		Key = "Name",
		Name = "Name",
		Type = "FontString",
		Iterate = true,
		NoColor = true,
	},


	Highlight = { 
		Func = "GetHighlightTexture",
		Key = "HighlightTexture",
		Type = "Texture",
		CanMask = true,
		Iterate = true,
		UseColor = true,
		Item = {
			Func = "GetHighlightTexture",
			Key = (WOW_RETAIL and "HighlightTexture") or nil,
			Type = "Texture",
			CanMask = true,
			Iterate = true,
			UseColor = true,
		},
	},


	Count = { 
		Key = "Count",
		Name = "Count",
		Type = "FontString",
		Iterate = true,
		NoColor = true,
		Aura = { 
			Key = "Count",
			Type = "FontString",
			Iterate = true,
			NoColor = true,
		},
	},
	HotKey = { 
		Key = "HotKey",
		Name = "HotKey",
		Type = "FontString",
		Iterate = true,
		NoColor = true,
	},


	AutoCast_Frame = { 
		Key = "AutoCastOverlay",
		Type = "Frame",
	},
	AutoCast_Shine = { 
		Key = "Shine",
		Parent = "AutoCastOverlay",
		Type = "Texture",
	},
	AutoCast_Mask = { 
		Key = "Shine",
		Parent = "AutoCastOverlay",
		Type = "Texture",
	},
	AutoCast_Corners = { 
		Key = "Shine",
		Parent = "AutoCastOverlay",
		Type = "Texture",
	},


	Cooldown = {
		Key = "cooldown",
		Name = "Cooldown",
		Type = "Cooldown",
		Item = {
			Key = (WOW_RETAIL and "Cooldown") or nil,
			Name = "Cooldown",
			Type = "Cooldown",
		},
	},
	CooldownLoC = {
		Key = "lossOfControlCooldown",
		Type = "Cooldown",
	},
	ChargeCooldown = {
		Key = "chargeCooldown",
		Type = "Cooldown",
	},
}


local actionConfig = {
	Backdrop = baseConfig.Backdrop,
	Icon = baseConfig.Icon,
	Normal = baseConfig.Normal,
	Disabled = baseConfig.Disabled, 
	Pushed = baseConfig.Pushed,
	Checked = baseConfig.Checked,
	Flash = baseConfig.Flash,
	Border = baseConfig.Border,
	NewAction = baseConfig.NewAction,
	SpellHighlight = baseConfig.SpellHighlight,
	Name = baseConfig.Name,
	Highlight = baseConfig.Highlight,
	Count = baseConfig.Count,
	HotKey = baseConfig.HotKey,
	AutoCast_Frame = baseConfig.AutoCast_Frame,
	AutoCast_Shine = baseConfig.AutoCast_Shine,
	AutoCast_Mask = baseConfig.AutoCast_Mask,
	AutoCast_Corners = baseConfig.AutoCast_Corners,
	Cooldown = baseConfig.Cooldown,
	CooldownLoC = baseConfig.CooldownLoC,
	ChargeCooldown = baseConfig.ChargeCooldown,
}


local auraConfig = {
	Icon = baseConfig.Icon.Aura,
	Duration = baseConfig.Duration,
	Normal = baseConfig.Normal, 
	Disabled = baseConfig.Disabled, 
	Pushed = baseConfig.Pushed, 
	Border = baseConfig.Border.Aura,
	DebuffBorder = baseConfig.DebuffBorder,
	EnchantBorder = baseConfig.EnchantBorder,
	Highlight = baseConfig.Highlight, 
	Count = baseConfig.Count.Aura,
	Cooldown = baseConfig.Cooldown,
	ChargeCooldown = baseConfig.ChargeCooldown,
}


local itemConfig = {
	Icon = baseConfig.Icon,
	Normal = baseConfig.Normal.Item,
	Disabled = baseConfig.Disabled,
	Pushed = baseConfig.Pushed.Item,
	Checked = baseConfig.Checked, 
	Border = baseConfig.Border, 
	IconBorder = baseConfig.IconBorder,
	IconOverlay = baseConfig.IconOverlay,
	UpgradeIcon = baseConfig.UpgradeIcon,
	IconOverlay2 = (WOW_RETAIL and baseConfig.IconOverlay2) or nil, 
	NewItem = baseConfig.NewItem,
	QuestBorder = baseConfig.QuestBorder,
	SearchOverlay = baseConfig.SearchOverlay,
	ContextOverlay = (WOW_RETAIL and baseConfig.ContextOverlay) or nil, 
	JunkIcon = baseConfig.JunkIcon,
	SlotHighlight = (WOW_RETAIL and baseConfig.SlotHighlight) or nil, 
	Highlight = baseConfig.Highlight.Item,
	Count = baseConfig.Count,
	Cooldown = baseConfig.Cooldown.Item,
	ChargeCooldown = baseConfig.ChargeCooldown,
}


local typeConfig = {
	Default = baseConfig,
	Action = actionConfig,
	Pet = actionConfig,
	Possess = actionConfig,
	Stance = actionConfig,
	Aura = auraConfig,
	Buff = auraConfig,
	Debuff = auraConfig,
	Enchant = auraConfig,
	Backpack = itemConfig,
	BagSlot = itemConfig,
	Item = itemConfig,
	KeyRing = itemConfig,
	ReagentBag = itemConfig,
}

local isBaseType = {
	Action = true,
	Aura = true,
	Item = true,
}

local isEmptyType = {
	Action = true,
	BagSlot = true,
	Item = true,
	Pet = true,
	ReagentBag = true,
}

local isCustomType = {}

local isType = {
	Action = {
		Action = true,
		Pet = true,
		Possess = true,
		Stance = true,
	},
	Aura = {
		Aura = true,
		Buff = true,
		Debuff = true,
		Enchant = true,
	},
	Item = {
		Backpack = true,
		BagSlot = true,
		Item = true,
		KeyRing = true,
		ReagentBag = true,
	},
}


Core.TypeConfig = typeConfig

Core.isBaseType = isBaseType
Core.isActionType = isType.Action
Core.isAuraType = isType.Aura
Core.isItemType = isType.Item
Core.isEmptyType = isEmptyType
Core.isCustomType = isCustomType


function Core.API:AddType(Name, List, BaseType)
	if type(Name) ~= "string" or typeConfig[Name] then
		if Core.Debug then
			error("Bad argument to API method 'AddType'. 'Name' must be a unique string.", 2)
		end
		return

	elseif type(List) ~= "table" or #List < 1 then
		if Core.Debug then
			error("Bad argument to API method 'AddType'. 'List' must be an indexed table.", 2)
		end
		return

	elseif BaseType then
		if type(BaseType) ~= "string" then
			if Core.Debug then
				error("Bad argument to API method 'AddType'. 'BaseType' must be a string.", 2)
			end
			return

		elseif not isBaseType[BaseType] then
			if Core.Debug then
				error("Bad argument to API method 'AddType'. 'BaseType' must be a valid type.", 2)
			end
			return
		end
	end

	local cache = {}

	for i = 1, #List do
		local key = List[i]
		local base = baseConfig[key]

		if base then
			cache[key] = (BaseType and base[BaseType]) or base
		end
	end

	typeConfig[Name] = cache
	isCustomType[Name] = true

	if BaseType then
		local typeList = isType[BaseType]

		typeList[Name] = true
		isEmptyType[Name] = isEmptyType[BaseType]
	end
end
