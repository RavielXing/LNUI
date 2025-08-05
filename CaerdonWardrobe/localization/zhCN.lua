local ADDON_NAME, namespace = ...
local L = namespace.L
local LOCALE = GetLocale()

-- TODO: Just an example of how this works...
-- Will add localized strings if users provide them
if LOCALE == "zhCN" then
	L["BoA"] = "帐绑"
	L["BoE"] = "装绑"
	L["Equip:"] = "装备:"
	L["Binding Text"] = "绑定文字"
	L["Text Position:"] = "文字位置："
	L["Show Status On:"] = "显示状态在："
	L["Bank & Bags"] = "银行与背包"
	L["Guild Bank"] = "公会银行"
	L["Merchant"] = "商店介面"
	L["Show Gear Sets"] = "显示装备套装"
	L["As Icons"] = "如同图示"
	L["Show Bind on Account"] = "显示帐号绑定"
	L["Show Bind on Equip"] = "显示装备绑定"
	L["Transmog Icon"] = "塑形图示"
	L["Icon Position:"] = "图示位置："
	L["Show Learnable On:"] = "显示可学习的在："
	L["Auction House"] = "拍卖场"
	L["Show Learnable By Another Toon On:"] = "显示可学习的在其他角色："
	L["Show Old Expansion Items"] = "显示旧资料片物品"
	L["Show Sellable On:"] = "显示可出售在："
	L["Show Icon Animation"] = "显示图示动画"
	L["Include different items / same look (you completionist, you)"] = "包含不同物品/模组相同(你已完成收集)"
	L["Caerdon Wardrobe"] = "Caerdon衣柜"
	L["Caerdon Addons"] = "Caerdon插件"
	L["Copy Mouseover Link"] = "複制鼠标停留连结"
	L["Print Mouseover Link Details"] = "发送鼠标停留连结详细讯息"
	L["Enable Debug"] = "启用侦错"
	L["Show Old Expansion Items:"] = "显示旧资料片物品:"
	L["Reagents"] = "材料"
	L["Other Items"] = "其他物品"
	L["Include Usable Items"] = "包含可使用物品"
	L["Include Unknown Expansion"] = "包含未知资料片"
	L["Show in Auction House"] = "显示在拍卖场"
	L["Show Quest Items"] = "显示任务物品"
	L["Include different items / same look (you completionist, you)"] = "包含不同物品 / 同模组 (你完美主义者, you)"
	L["Can Learn"] = "可以收藏"
	L["Transmog appearances that can be unlocked by the current toon"] = "当前角色可以解锁塑形外观"
	L["Can Learn Other"] = "其他人可以收藏"
	L["Identifies transmog appearances that still need to be learned"] = "鑑别需要被收藏的塑形外观"
	L["General"] = "一般"
	L["These are general settings that apply broadly to Caerdon Wardrobe."] = "这裡是广泛适用于Caerdon Wardrobe的一般设置。"
	L[ [[
This addon started as a simple way for me to track unlearned transmog appearances.  Over the years, it has grown into so much more!

Caerdon Wardrobe now provides tracking of unlearned recipes, pets, mounts, toys, and transmog appearances.  It shows locked and openable containers.  It tracks BoE and BoA bindings, equipment sets, and can highlight gear to sell that is not tradeable, not part of a set, and has no other potentially interesting use.

New for Shadowlands, it also tracks unlearned conduits, and I've even added an old expansion indicator that can help you clean out your bags for your new journey!

Caerdon Wardrobe leverages a set of icons and text where appropriate to call out all of the above items in the following locations: Bank & Bags, Guild Banks, Auction House, Merchants, Dungeon and Raid Journal, Loot Pickup, Group Loot Roll, and the World Map.

It also provides integration for your favorite bag add-ons: AdiBags, ArkInventory, Bagnon, Baud Bag, cargBags_Nivaya, Combuctor, ElvUI, Inventorian, and LiteBag.  Additionally it supports a few other World Quest addons: World Quest Tab and Zygor World Quest Planner.

I don't like slow addons and try my best to keep this addon from impacting your fun.  If Caerdon Wardrobe is causing a performance impact on your game, please let me know!
]] ] = [[这个插件起初是我追踪未收藏的塑形外观的一种简单方法。多年来，它已发展成更多。

现在，Caerdon Wardrobe可以追踪未学到的食谱，宠物，坐骑，玩具和塑形的外观。它显示了可上锁的容器。它追踪BoE和BoA的绑定，装备套装，并突出显示不可交易，出售不属于套装的一部分并且没有其他潜在有趣用途的设备。暗影之境的新功能，它还可以追踪未学习的传导器，我甚至还添加了一个旧的资料片指示器，可以帮助您清理行李以进行新的旅程！

Caerdon Wardrobe在适当的位置利用了一组图示和文字来在以下位置调用上述所有项目：银行与背包，公会银行，拍卖行，商人，地下城与团队日记，战利品拾取，团体战利品掷骰以及世界地图。它还为您喜欢的包包插件提供整合：AdiBags，ArkInventory，Bagnon，Baud Bag，cargBags_Nivaya，Combuctor，ElvUI，Inventorian和LiteBag。此外，它还支持其他一些World Quest插件：World Quest Tab和Zygor World Quest Planner。

我试图真正专注于性能。如果Caerdon Wardrobe对您的游戏性能造成影响，请告诉我！]]
	
return end
