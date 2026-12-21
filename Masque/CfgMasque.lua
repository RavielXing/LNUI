local IsAddOnLoaded = IsAddOnLoaded or C_AddOns.IsAddOnLoaded

-- 皮肤名称的中文映射，值为 false 表示不在面板中显示
local names = {
	["Blizzard Modern"] = "暴雪现代",
	["Blizzard Classic"] = "暴雪经典",
	["Classic Enhanced"] = "暴雪经典: 增强",
	["Modern Enhanced"] = "暴雪现代: 增强",
	Dream = "梦幻",
	Zoomed = "放大",
	Cainyx = "圆角灰边框",
	["Cainyx Raven Highlights"] = false,
	["Cainyx - Modded Bartender4 font"] = false,
	["Cainyx Raven Highlights - Modded Bartender4 font"] = false,
	Caith = false,
	Cirque = false,
	["Cirque - Simple"] = false,
	CleanUI = "清爽",
	["CleanUI Thin"] = "清爽: 放大",
	["CleanUI Black"] = "清爽: 黑",
	["CleanUI White"] = false,
	["CleanUI Gray"] = false,
	["CleanUI Edged"] = false,
	["CleanUI White and Black"] = false,
	["CleanUI Black and White"] = false,
	Dominos = "多米诺",
	Gears = "齿轮",
	["Gears - Black"] = "齿轮: 黑",
	["Gears - Spark"] = "齿轮: 火花",
	["Gears - Random"] = "齿轮: 随机",
	["Goldpaw's UI: Normal"] = "浮雕",
	["Goldpaw's UI: Small"] = "浮雕: 小",
	["Goldpaw's UI: Normal Bright"] = "浮雕: 高亮",
	["Goldpaw's UI: Small Bright"] = "浮雕: 小高亮",
	["Goldpaw's UI: PetBar"] = false,
	["Masque: Shadow 1"] = "暗黑 1",
	["Masque: Shadow 2"] = "暗黑 2",
	["Masque: Shadow 3"] = "暗黑 3",
	["Masque: Shadow 4"] = "暗黑 4",
	["Masque: Shadow 5"] = "暗黑 5",
	Onyx = false,
	["Onyx Redux"] = false,
	["Onyx Classic"] = false,
	Parabole = "双线边框",
	Serenity = false,
	["Serenity - Redux"] = false,
	["Serenity - Square"] = false,
	["Serenity - Square Redux"] = false,
	kenzo = "圆角细黑边",
}

-- 排序优先级，数字越小越靠前
local orders = {
	["Blizzard Modern"] = 1,
	["Blizzard Classic"] = 2,
	["Modern Enhanced"] = 3,
	["Classic Enhanced"] = 4,
	Dream = 5,
	Zoomed = 6,
	Dominos = 900,
}

local SkinNames = {}
local SkinOptions = {}
local CoreGroup

local function sort_skin(s1, s2)
	local o1 = orders[s1] or 100
	local o2 = orders[s2] or 100

	if o1 ~= o2 then
		return o1 < o2
	end

	return s1 < s2
end

-- 列出已安装皮肤，组装成 显示名/皮肤ID 成对的选项列表
local function get_option()
	wipe(SkinNames)
	wipe(SkinOptions)

	local Masque = LibStub and LibStub("Masque", true)
	local Skins = Masque and Masque.GetSkins and Masque:GetSkins()

	if Skins then
		for skinName in next, Skins do
			table.insert(SkinNames, skinName)
		end

		table.sort(SkinNames, sort_skin)

		for _, skinName in ipairs(SkinNames) do
			local localeName = names[skinName]

			if localeName ~= false then
				table.insert(SkinOptions, localeName or skinName)
				table.insert(SkinOptions, skinName)
			end
		end
	end

	if #SkinOptions == 0 then
		table.insert(SkinOptions, "请先启用插件")
		table.insert(SkinOptions, "NONE")
	end

	return SkinOptions
end

-- 12.1.x 不再对外暴露 Masque.Core，这里用插件对象和库接口两种方式取核心
function U1GetMasqueCore()
	local AceAddon = LibStub and LibStub("AceAddon-3.0", true)
	local Masque = AceAddon and AceAddon:GetAddon("Masque", true)

	return Masque and Masque.Core
end

-- 取全局分组（ID 为 Masque），切换皮肤时由它向所有子分组扩散
local function getGlobal()
	if CoreGroup then
		return CoreGroup
	end

	local Masque = LibStub and LibStub("Masque", true)

	if Masque and Masque.GetGroupByID then
		local ok, group = pcall(Masque.GetGroupByID, Masque, "Masque")

		if ok then
			CoreGroup = group
		end
	end

	if not CoreGroup then
		local Core = U1GetMasqueCore()

		CoreGroup = Core and Core.GetGroup and Core.GetGroup()
	end

	return CoreGroup
end

U1RegisterAddon("Masque", {
	title = "按钮美化",
	defaultEnable = 0,
	minimap = "LibDBIcon10_Masque",
	load = "NORMAL",
	pics = 1,
	tags = { TAG_INTERFACE },
	icon = [[Interface\AddOns\Masque\Textures\Icon]],
	desc = "为动作条按钮提供样式切换，拥有众多的皮肤类扩展，是此类美化插件的第一选择。`在原版的基础上整合了玩家增益美化，并精选了几种有代表性的皮肤样式，可以用控制台轻松选择。当然，您也可以下载任意皮肤包放到插件目录里，对此提供良好的兼容。",
	{
		type = "text",
		text = "|cffFF2D2D勾选启用插件后，请“重载界面”。|r",
	},
	{
		type = "radio",
		var = "style",
		text = "请选择皮肤样式",
		tip = "说明`点击任意样式立即生效，无需重载界面。`切换后所有已美化的按钮（含各动作条、背包、增益等分组）会同步更换外观。`列表只显示当前已安装的皮肤包。",
		options = get_option,
		cols = 2,
		getvalue = function()
			local Group = getGlobal()

			return Group and Group.db and Group.db.SkinID
		end,
		callback = function(cfg, v, loading)
			if loading or not v or v == "NONE" then return end

			local Group = getGlobal()

			if not Group or Group.db.SkinID == v then return end

			Group:__Set("SkinID", v)
		end,
	},
	{
		text = "配置选项",
		callback = function() SlashCmdList["MASQUE"]() end,
	},
	{
		text = "重置皮肤",
		confirm = "会把所有皮肤的设置（比如颜色，光泽等）恢复到默认值，您确定吗？",
		callback = function()
			local Group = getGlobal()

			if Group then Group:__Reset() end
		end,
	},
	{
		text = "设置动作条布局",
		tip = "说明`打开多米诺动作条的设置面板。",
		callback = function() UUI.OpenToAddon("Dominos") end,
	},
	{
		text = "隐藏经验声望条",
		var = "hiderepexp",
		default = false,
		callback = function(cfg, v, loading)
			CoreUIShowOrHide(StatusTrackingBarManager, not v and not IsAddOnLoaded("Dominos"));
		end
	},
	{
		text = "隐藏地区按钮和额外按钮材质",
		var = "hidezoneabil",
		default = false,
		callback = function(cfg, v, loading)
			CoreUIShowOrHide(ZoneAbilityFrame.Style, not v)
			CoreUIShowOrHide(ExtraActionButton1.style, not v)
		end
	}
 });

U1RegisterAddon("Masque_Cainyx", { load = "NORMAL", protected = 1, hide = 1, });
U1RegisterAddon("Masque_CleanUI", { load = "NORMAL", protected = 1, hide = 1, });
U1RegisterAddon("Masque_Goldpaw", { load = "NORMAL", protected = 1, hide = 1, });
U1RegisterAddon("Masque_Kenzo", { load = "NORMAL", protected = 1, hide = 1, });
U1RegisterAddon("Masque_Parabole", { load = "NORMAL", protected = 1, hide = 1, });
U1RegisterAddon("Masque_Shadow", { load = "NORMAL", protected = 1, hide = 1, });
U1RegisterAddon("Masque_Dominos", { load = "NORMAL", protected = 1, hide = 1, });

CoreDependCall("Masque", function()
	CoreLeaveCombatCall("cfgmasque_blizz", nil, function()
		local Masque, GroupName = LibStub('Masque'), '暴雪动作条按钮'
		local AddButtonToGroup = function(btnname, index, subgroup, func)
			local Group = Masque:Group(GroupName, subgroup)

			for i = 1, index do
				local btn = _G[format(btnname, i)]

				if(btn) then
					Group:AddButton(btn)
					if(func) then pcall(func, btn) end
				end
			end
		end

		local AddButtonToGroupForPool = function(group, pool)
			CoreUIHookPool(pool, function(obj)
				group:AddButton(obj)
			end)
		end

		local group = '主动作条'
		AddButtonToGroup('ActionButton%d', NUM_ACTIONBAR_BUTTONS, group, function(btn)
			if not InCombatLockdown() then btn:SetFrameStrata'HIGH' end
		end)

		AddButtonToGroup('PetActionButton%d', PetActionBar.numButtons, '宠物动作条')
		AddButtonToGroup('MultiBarLeftButton%d', MultiBarLeft.numButtons, '右侧动作条1')
		AddButtonToGroup('MultiBarRightButton%d', MultiBarRight.numButtons, '右侧动作条2')
		AddButtonToGroup('MultiBarBottomLeftButton%d', MultiBarBottomLeft.numButtons, '左下动作条')
		AddButtonToGroup('MultiBarBottomRightButton%d', MultiBarBottomRight.numButtons, '右下动作条')

		for i = 5, 7 do
			AddButtonToGroup('MultiBar' .. i .. 'Button%d', _G['MultiBar'..i].numButtons, '动作条' .. (i+1))
		end

		AddButtonToGroup('PossessButton%d', PossessActionBar.numButtons, '控制动作条')
		AddButtonToGroup('StanceButton%d', StanceBar.numButtons, '姿态动作条')
	end)
end)
