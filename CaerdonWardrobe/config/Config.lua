CaerdonWardrobeConfigMixin = {}

local ADDON_NAME, NS = ...
local L = NS.L
local components, pendingConfig

CAERDON_CONFIG_LABEL = L["Caerdon Wardrobe... and more!"]
CAERDON_CONFIG_SUBTEXT = L[ [[
这个插件起初是我追踪未收藏的塑形外观的一种简单方法。多年来，它已发展成更多。

现在，Caerdon Wardrobe可以追踪未学到的食谱，宠物，坐骑，玩具和塑形的外观。它显示了可上锁的容器。它追踪BoE和BoA的绑定，装备套装，并突出显示不可交易，出售不属于套装的一部分并且没有其他潜在有趣用途的设备。暗影之境的新功能，它还可以追踪未学习的传导器，我甚至还添加了一个旧的资料片指示器，可以帮助您清理行李以进行新的旅程！

Caerdon Wardrobe在适当的位置利用了一组图示和文字来在以下位置调用上述所有项目：银行与背包，公会银行，拍卖行，商人，地下城与团队日记，战利品拾取，团体战利品掷骰以及世界地图。它还为您喜欢的包包插件提供整合：AdiBags，ArkInventory，Bagnon，Baud Bag，cargBags_Nivaya，Combuctor，ElvUI，Inventorian和LiteBag。此外，它还支持其他一些World Quest插件：World Quest Tab和Zygor World Quest Planner。

我试图真正专注于性能。如果Caerdon Wardrobe对您的游戏性能造成影响，请告诉我！
]] ]

function CaerdonWardrobeConfigMixin:OnLoad()
    self:RegisterEvent("VARIABLES_LOADED");

    self.name = "Caerdon Wardrobe"
    self.okay = self.OnSave

    self.OnCommit = self.okay;
    self.OnDefault = self.default;
    self.OnRefresh = self.refresh;

    local category, layout = Settings.RegisterCanvasLayoutCategory(self, self.name, self.name);
    category.ID = self.name;
    Settings.RegisterAddOnCategory(category);

    -- Any anchors assigned to the frame will be disposed. Intended anchors need to be provided through
    -- the layout object. If no anchor points are provided, the frame will be anchored to TOPLEFT (0,0)
    -- and BOTTOMRIGHT (0,0).
    -- layout:AddAnchorPoint("TOPLEFT", 10, -10);
    -- layout:AddAnchorPoint("BOTTOMRIGHT", -10, 10);
end

function CaerdonWardrobeConfigMixin:OnEvent(event, ...)
    -- BlizzardOptionsPanel_OnEvent(self, event, ...);

    if (event == "VARIABLES_LOADED") then
        self.variablesLoaded = true;
        self:UnregisterEvent(event);

        if not CaerdonWardrobeConfig or CaerdonWardrobeConfig.Version ~= NS:GetDefaultConfig().Version then
			-- print("Caerdon: Old settings detected - updating to defaults.  Please check your settings!")  --lnui
            CaerdonWardrobeConfig = CopyTable(NS:GetDefaultConfig())
        end

        -- Ensure new config sections exist for users with existing configs
        if not CaerdonWardrobeConfig.Merchant then
            CaerdonWardrobeConfig.Merchant = CopyTable(NS:GetDefaultConfig().Merchant)
        end
        if not CaerdonWardrobeConfig.Merchant.Filter then
            CaerdonWardrobeConfig.Merchant.Filter = CopyTable(NS:GetDefaultConfig().Merchant.Filter)
        end
        if CaerdonWardrobeConfig.Icon.ShowUpgradeLevelDelta == nil then
            CaerdonWardrobeConfig.Icon.ShowUpgradeLevelDelta = NS:GetDefaultConfig().Icon.ShowUpgradeLevelDelta
        end
        if not CaerdonWardrobeConfig.Icon.SameLevelBehavior then
            CaerdonWardrobeConfig.Icon.SameLevelBehavior = NS:GetDefaultConfig().Icon.SameLevelBehavior
        end
        if CaerdonWardrobeConfig.Icon.ShowUpgradeIcon == nil then
            CaerdonWardrobeConfig.Icon.ShowUpgradeIcon = NS:GetDefaultConfig().Icon.ShowUpgradeIcon
        end
        if CaerdonWardrobeConfig.Icon.ShowMismatchedSpecUpgrades == nil then
            CaerdonWardrobeConfig.Icon.ShowMismatchedSpecUpgrades =
                NS:GetDefaultConfig().Icon.ShowMismatchedSpecUpgrades
        end

        CaerdonWardrobe:RefreshItems()
    end
end

function CaerdonWardrobeConfigMixin:OnSave()
    -- Make sure that errors aren't swallowed for InterfaceOption callbacks
    xpcall(function()
        CaerdonWardrobe:RefreshItems()
    end, geterrorhandler())
end

function CaerdonWardrobeConfigMixin:OpenDebugFrame()
    -- Find and open our Debug Frame feature
    local frame = _G["CaerdonWardrobe"]
    local features = frame:GetRegisteredFeatures()
    for _, feature in pairs(features) do
        if feature:GetName() == "DebugFrame" then
            feature:ToggleDebugFrame()
            return
        end
    end
end

function NS:GetDefaultConfig()
    return {
        Version = 25,

        Debug = {
            Enabled = false,
            ShowDebugFrame = false
        },

        Icon = {
            EnableAnimation = true,
            Position = "TOPLEFT",  --lnui

            ShowLearnable = {
                BankAndBags = true,
                GuildBank = true,
                Merchant = true,
                Auction = true,
                SameLookDifferentItem = false,
                SameLookDifferentLevel = true
            },

            ShowUpgrades = {
                BankAndBags = false  --LNUI
            },

            ShowLearnableByOther = {
                BankAndBags = true,
                GuildBank = true,
                Merchant = true,
                Auction = true,
                EncounterJournal = true
            },

            ShowSellable = {
                BankAndBags = true,
                GuildBank = false
            },

            ShowOldExpansion = {
                Unknown = false,
                Reagents = true,
                Usable = false,
                Other = false,
                Auction = true
            },

            ShowQuestItems = true,
            ShowUpgradeLevelDelta = false,
            SameLevelBehavior = "none",
            ShowUpgradeIcon = true,
            ShowMismatchedSpecUpgrades = false,
        },

        Binding = {
            ShowStatus = {
                BankAndBags = true,
                GuildBank = true,
                Merchant = true
            },

            ShowBoA = false,  --lnui
            ShowBoARepItems = false,
            ShowBoE = false,  --lnui
            ShowGearSets = false,  --lnui
            ShowGearSetsAsIcon = false,
            Position = "CENTER"  --lnui
        },

        Merchant = {
            Filter = {
                HideCollected = false,
                SuppressLegionRemixHelperWarning = false
            }
        }
    }
end
