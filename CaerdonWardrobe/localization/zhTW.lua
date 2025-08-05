local ADDON_NAME, namespace = ...
local L = namespace.L
local LOCALE = GetLocale()

-- TODO: Just an example of how this works...
-- Will add localized strings if users provide them
if LOCALE == "zhTW" then
	L["BoA"] = "帳綁"
	L["BoE"] = "裝綁"
	L["Equip:"] = "裝備:"
	L["Binding Text"] = "綁定文字"
	L["Text Position:"] = "文字位置："
	L["Show Status On:"] = "顯示狀態在："
	L["Bank & Bags"] = "銀行與背包"
	L["Guild Bank"] = "公會銀行"
	L["Merchant"] = "商店介面"
	L["Show Gear Sets"] = "顯示裝備套裝"
	L["As Icons"] = "如同圖示"
	L["Show Bind on Account"] = "顯示帳號綁定"
	L["Show Bind on Equip"] = "顯示裝備綁定"
	L["Transmog Icon"] = "塑形圖示"
	L["Icon Position:"] = "圖示位置："
	L["Show Learnable On:"] = "顯示可學習的在："
	L["Auction House"] = "拍賣場"
	L["Show Learnable By Another Toon On:"] = "顯示可學習的在其他角色："
	L["Show Old Expansion Items"] = "顯示舊資料片物品"
	L["Show Sellable On:"] = "顯示可出售在："
	L["Show Icon Animation"] = "顯示圖示動畫"
	L["Include different items / same look (you completionist, you)"] = "包含不同物品/模組相同(你已完成收集)"
	L["Caerdon Wardrobe"] = "Caerdon衣櫃"
	L["Caerdon Addons"] = "Caerdon插件"
	L["Copy Mouseover Link"] = "複製鼠標停留連結"
	L["Print Mouseover Link Details"] = "發送鼠標停留連結詳細訊息"
	L["Enable Debug"] = "啟用偵錯"
	L["Show Old Expansion Items:"] = "顯示舊資料片物品:"
	L["Reagents"] = "材料"
	L["Other Items"] = "其他物品"
	L["Include Usable Items"] = "包含可使用物品"
	L["Include Unknown Expansion"] = "包含未知資料片"
	L["Show in Auction House"] = "顯示在拍賣場"
	L["Show Quest Items"] = "顯示任務物品"
	L["Include different items / same look (you completionist, you)"] = "包含不同物品 / 同模組 (你完美主義者, you)"
	L["Can Learn"] = "可以收藏"
	L["Transmog appearances that can be unlocked by the current toon"] = "當前角色可以解鎖塑形外觀"
	L["Can Learn Other"] = "其他人可以收藏"
	L["Identifies transmog appearances that still need to be learned"] = "鑑別需要被收藏的塑形外觀"
	L["General"] = "一般"
	L["These are general settings that apply broadly to Caerdon Wardrobe."] = "這裡是廣泛適用於Caerdon Wardrobe的一般設置。"
	L[ [[
This addon started as a simple way for me to track unlearned transmog appearances.  Over the years, it has grown into so much more!

Caerdon Wardrobe now provides tracking of unlearned recipes, pets, mounts, toys, and transmog appearances.  It shows locked and openable containers.  It tracks BoE and BoA bindings, equipment sets, and can highlight gear to sell that is not tradeable, not part of a set, and has no other potentially interesting use.

New for Shadowlands, it also tracks unlearned conduits, and I've even added an old expansion indicator that can help you clean out your bags for your new journey!

Caerdon Wardrobe leverages a set of icons and text where appropriate to call out all of the above items in the following locations: Bank & Bags, Guild Banks, Auction House, Merchants, Dungeon and Raid Journal, Loot Pickup, Group Loot Roll, and the World Map.

It also provides integration for your favorite bag add-ons: AdiBags, ArkInventory, Bagnon, Baud Bag, cargBags_Nivaya, Combuctor, ElvUI, Inventorian, and LiteBag.  Additionally it supports a few other World Quest addons: World Quest Tab and Zygor World Quest Planner.

I don't like slow addons and try my best to keep this addon from impacting your fun.  If Caerdon Wardrobe is causing a performance impact on your game, please let me know!
]] ] = [[這個插件起初是我追蹤未收藏的塑形外觀的一種簡單方法。多年來，它已發展成更多。

現在，Caerdon Wardrobe可以追蹤未學到的食譜，寵物，坐騎，玩具和塑形的外觀。它顯示了可上鎖的容器。它追蹤BoE和BoA的綁定，裝備套裝，並突出顯示不可交易，出售不屬於套裝的一部分並且沒有其他潛在有趣用途的設備。暗影之境的新功能，它還可以追蹤未學習的傳導器，我甚至還添加了一個舊的資料片指示器，可以幫助您清理行李以進行新的旅程！

Caerdon Wardrobe在適當的位置利用了一組圖示和文字來在以下位置調用上述所有項目：銀行與背包，公會銀行，拍賣行，商人，地下城與團隊日記，戰利品拾取，團體戰利品擲骰以及世界地圖。它還為您喜歡的包包插件提供整合：AdiBags，ArkInventory，Bagnon，Baud Bag，cargBags_Nivaya，Combuctor，ElvUI，Inventorian和LiteBag。此外，它還支持其他一些World Quest插件：World Quest Tab和Zygor World Quest Planner。

我試圖真正專註於性能。如果Caerdon Wardrobe對您的遊戲性能造成影響，請告訴我！]]
	
return end
