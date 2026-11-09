local BFC = select(2, ...)
BFC.name = "BFCraftsman"
BFC.channelName = "BFChannel"
BFC.channelID = 0
BFC.minVersion = 7

_G.BFCraftsman = BFC

local L = BFC.L

local AF = _G.AbstractFramework

AF.RegisterAddon(BFC.name, L["BFCraftsman"])


function BFC.IsStale(lastUpdate)
    return time() - lastUpdate > 310 
end

local ChatEdit_ActivateChat = ChatEdit_ActivateChat
local ChatEdit_DeactivateChat = ChatEdit_DeactivateChat
local ChatEdit_ChooseBoxForSend = ChatEdit_ChooseBoxForSend

function BFC.SendWhisper(name)
    local editBox = ChatEdit_ChooseBoxForSend()
    ChatEdit_DeactivateChat(editBox)
    ChatEdit_ActivateChat(editBox)
    editBox:SetText("/w " .. name .. " ")
end

AF.AddEventHandler(BFC)
BFC:RegisterEvent("ADDON_LOADED", function(_, _, addon)
    if addon == BFC.name then
        BFC.version = AF.GetAddOnMetadata("Version")
        BFC.versionNum = tonumber(BFC.version:match("%d+"))

        if type(BFC_DB) ~= "table" then
            BFC_DB = {
                scale = 1,
                publish = {
                    mode = "disabled",
                    tagline = "",
                    craftingFee = nil,
                    characters = {
                    },
                },
                list = {
                },
                favorite = {},
                blacklist = {},
                showStale = false,
                showBlacklisted = false,
                minimap = {},
            }
        end
        BFCMainFrame:SetScale(BFC_DB.scale)

        if type(BFC_DB.whisperTemplate) ~= "string" then
            BFC_DB.whisperTemplate = L["WHISPER_TEMPLATE"]
        end

        if type(BFC_DB.publish.enabled) == "boolean" then
            BFC_DB.publish.mode = BFC_DB.publish.enabled and "always" or "disabled"
            BFC_DB.publish.enabled = nil
        end

        if type(BFC_DB.publish.currentServerOnly) ~= "boolean" then
            BFC_DB.publish.currentServerOnly = true
        end

        for id, t in pairs(BFC_DB.list) do
            if type(id) ~= "string" or #id ~= 32 or type(t.professions) ~= "table" or type(t.recipes) ~= "table" then
                BFC_DB.list[id] = nil
            else
                t._lastServicesUpdate = nil
            end
        end
        for _, t in pairs(BFC_DB.publish.characters) do
            if type(t.prof1.enabled) ~= "boolean" then t.prof1.enabled = true end
            if type(t.prof2.enabled) ~= "boolean" then t.prof2.enabled = true end
        end

        AF.NewMinimapButton(BFC.name, "Interface\\AddOns\\BFCraftsman\\BFC", BFC_DB.minimap, BFC.ToggleMainFrame, L["BFCraftsman"])

    elseif addon == "Blizzard_ProfessionsCustomerOrders" then
        local button1 = AF.CreateButton(ProfessionsCustomerOrdersFrame.TitleContainer, nil, "accent_hover", 20, 20)
        AF.SetPoint(button1, "RIGHT", ProfessionsCustomerOrdersFrameCloseButton, "LEFT", -1, 0)
        AF.SetTooltip(button1, "TOP", 0, 5, L["BFCraftsman"])
        button1:SetTexture("Interface\\AddOns\\BFCraftsman\\BFC")
        button1:SetOnClick(BFC.ToggleMainFrame)

        if not BFC_DB.orderFrameHelpViewed then
            AF.ShowHelpTip({
                widget = button1,
                position = "TOP",
                text = L["Click this button to open BFCraftsman"],
                glow = true,
                callback = function()
                    BFC_DB.orderFrameHelpViewed = true
                end,
            })
        end

        local button2 = AF.CreateButton(ProfessionsCustomerOrdersFrame.Form, L["Find Craftsmen"], "accent", 120, 20)
        AF.SetPoint(button2, "BOTTOMRIGHT", ProfessionsCustomerOrdersFrame.Form, "TOPRIGHT", -2, 7)
        button2:SetOnClick(BFC.ShowListFrame)
        button2:SetOnHide(BFC.HideListFrame)

        if not BFC_DB.formFrameHelpViewed then
            AF.ShowHelpTip({
                widget = button2,
                position = "RIGHT",
                text = L["Click this button to show craftsmen list"],
                glow = true,
                callback = function()
                    BFC_DB.formFrameHelpViewed = true
                end,
            })
        end



        hooksecurefunc(ProfessionsCustomerOrdersFrame.Form, "InitSchematic", BFC.HandleOrderData)

    elseif addon == "Blizzard_Professions" then
        local button = AF.CreateButton(ProfessionsFrame.TitleContainer, nil, "accent_hover", 20, 20)
        AF.SetTooltip(button, "TOP", 0, 5, L["BFCraftsman"])
        button:SetTexture("Interface\\AddOns\\BFCraftsman\\BFC")
        button:SetOnClick(BFC.ToggleMainFrame)

        if C_AddOns.IsAddOnLoaded("TradeSkillMaster") then
            AF.SetPoint(button, "RIGHT", ProfessionsFrame.MaximizeMinimize, "LEFT", -65, 0)
        else
            AF.SetPoint(button, "RIGHT", ProfessionsFrame.MaximizeMinimize, "LEFT", -1, 0)
        end

        if not BFC_DB.professionsFrameHelpViewed then
            AF.ShowHelpTip({
                widget = button,
                position = "TOP",
                text = L["Click this button to open BFCraftsman"],
                glow = true,
                callback = function()
                    BFC_DB.professionsFrameHelpViewed = true
                end,
            })
        end

        BFC.SetupSchematicSimulation()
    end
end)

local BNGetInfo = BNGetInfo
BFC:RegisterEvent("PLAYER_LOGIN", function()
    local bTag = select(2, BNGetInfo())
    if bTag then
        BFC.battleTag = AF.Libs.MD5.sumhexa(bTag)
    end

    BFC.UpdateLearnedProfessions()
    BFC.UpdateLearnedRecipes()
    BFC.UpdateSendingData()
    BFC.ScheduleNextSync(true)

    if C_AddOns.IsAddOnLoaded("BigFootCommonweal") then
        local text = L["BFCraftsman is not compatible with %s.\nDisable it?"]:format(AF.WrapTextInColor(LOCALE_zhCN and "大脚公益助手" or "BigFootCommonweal", "accent"))
        AF.ShowGlobalDialog(text, function()
            C_AddOns.DisableAddOn("BigFootCommonweal")
            ReloadUI()
        end)
    end
end)

AF.UnregisterChannel("BFCraftsman") 
AF.RegisterTemporaryChannel(BFC.channelName)
AF.BlockChatConfigFrameInteractionForChannel(BFC.channelName)
AF.RegisterCallback("AF_JOIN_TEMP_CHANNEL", function(_, channelName, channelID)
    if channelName == BFC.channelName then
        BFC.channelID = channelID
        BFC.BroadcastVersion()
        BFC.UpdateInstanceStatus()
    end
end)

SLASH_BFCRAFTSMAN1 = "/bfc"
SlashCmdList["BFCRAFTSMAN"] = function(msg)
    if msg == "reset" then
        BFC_DB = nil
        ReloadUI()
    elseif msg == "clear list" then
        wipe(BFC_DB.list)
        BFC.UpdateList()
    elseif msg == "clear favorite" then
        wipe(BFC_DB.favorite)
        BFC.UpdateList()
    elseif msg == "clear blacklist" then
        wipe(BFC_DB.blacklist)
        BFC.UpdateList()


    else
        BFC.ToggleMainFrame()
    end
end

function BFC_OnAddonCompartmentClick()
    BFC.ToggleMainFrame()
end