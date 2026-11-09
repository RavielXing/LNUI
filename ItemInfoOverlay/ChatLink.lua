local ADDON_NAME, ItemInfoOverlay = ...

local Module = ItemInfoOverlay:NewModule("chatLink")
local L = ItemInfoOverlay.Locale

local CONFIG_CHAT_HYPERLINK_ENHANCE = "hyperlinkEnhance.enable"
local CONFIG_CHAT_HYPERLINK_ENHANCE_DISPLAY_ICON = "hyperlinkEnhance.displayIcon"
local CONFIG_CHAT_HYPERLINK_ENHANCE_DISPLAY_ITEM_LEVEL = "hyperlinkEnhance.displayItemLevel"
local CONFIG_CHAT_HYPERLINK_ENHANCE_DISPLAY_ITEM_TYPE = "hyperlinkEnhance.displayItemType"
local CONFIG_CHAT_HYPERLINK_ENHANCE_DISPLAY_SOCKETS = "hyperlinkEnhance.displaySockets"
local CONFIG_CHAT_HYPERLINK_ENHANCE_APPLY_TO_GUILD_NEWS = "hyperlinkEnhance.applyToGuildNews"

local function HandleItemLink(itemLink)
    local color, metaData, itemName = itemLink:match("\124c([\\a-zA-Z0-9:]+)\124Hitem:([^\124]+)\124h(%b[])\124h\124r")
    local sourceItemName = strsub(itemName, 2, -2)
    local sourceItemNameWithoutIcon = sourceItemName:gsub("\124.*", "")
    local name, _, itemQuality, itemLevel, itemMinLevel, itemType, itemSubType, _, itemEquipLoc, itemTexture, _, classID, subclassID, bindType, expacID, setID, isCraftingReagent = C_Item.GetItemInfo(itemLink)
    local displayItemName = sourceItemNameWithoutIcon

    if not name then return end

    local bonding
    local canUse = true
    local sockets = ""

    local tooltipInfo = C_TooltipInfo.GetHyperlink(itemLink)
    if tooltipInfo and tooltipInfo.type == Enum.TooltipDataType.Item and tooltipInfo.lines then
        for i, line in ipairs(tooltipInfo.lines) do
            if line.type == Enum.TooltipDataLineType.ItemBinding then
                bonding = line.bonding
            elseif Module:GetConfig(CONFIG_CHAT_HYPERLINK_ENHANCE_DISPLAY_SOCKETS) and line.type == Enum.TooltipDataLineType.GemSocket then
                if line.gemIcon then
                    sockets = sockets.."|T"..line.gemIcon..":12:12:0:0|t"
                elseif line.socketType then
                    sockets = sockets.."|T"..string.format("Interface\\ItemSocketingFrame\\UI-EmptySocket-%s", line.socketType)..":12:12:0:0|t"
                end
            elseif line.type == Enum.TooltipDataLineType.RestrictedRaceClass and line.leftColor and line.leftColor:GenerateHexColor() ~= "ffffffff" then
                canUse = false
            elseif strfind(line.leftText, ITEM_LEVEL:gsub("%%d", "%%d+")) then
                local i, j = strfind(line.leftText, "%d+")
                local ilvl = tonumber(strsub(line.leftText, i, j))
                if ilvl then
                    itemLevel = ilvl
                end
            end
        end
    end

    if sockets ~= "" then
        sockets = sockets.." "
    end

    if Module:GetConfig(CONFIG_CHAT_HYPERLINK_ENHANCE_DISPLAY_ITEM_TYPE) then
        local displayType
        if classID == Enum.ItemClass.Armor then
            if subclassID == Enum.ItemArmorSubclass.Generic or itemEquipLoc == "INVTYPE_CLOAK" then
                displayType = _G[itemEquipLoc]
            elseif subclassID == Enum.ItemArmorSubclass.Shield then
                displayType = itemSubType
            else
                displayType = itemSubType.."||".._G[itemEquipLoc]
            end
        elseif classID == Enum.ItemClass.Tradegoods and subclassID == 11 then
            displayType = PROFESSIONS_MODIFIED_CRAFTING_REAGENT_BASIC
        elseif (
            (classID == Enum.ItemClass.Consumable and subclassID == Enum.ItemConsumableSubclass.Other) or                                           
            (classID == Enum.ItemClass.Gem and subclassID ~= Enum.ItemGemSubclass.Artifactrelic) or                                                 
            classID == Enum.ItemClass.ItemEnhancement or                                                                                            
            (classID == Enum.ItemClass.Miscellaneous and subclassID == Enum.ItemMiscellaneousSubclass.Junk and itemQuality > Enum.ItemQuality.Poor) 
        ) then
            displayType = itemType
        else
            displayType = itemSubType or itemType
        end

        if displayType and (
            classID == Enum.ItemClass.Weapon or
            classID == Enum.ItemClass.Armor or
            classID == Enum.ItemClass.Profession or
            (classID == Enum.ItemClass.Miscellaneous and Enum.ItemMiscellaneousSubclass.Junk and itemQuality >= Enum.ItemQuality.Epic)  
        ) then
            if bonding == 7 then
                displayType = "|cffffffff装绑|r||"..displayType--lnui
            elseif bonding == 10 then
            end
        end

        if displayType then
            displayItemName = "("..displayType..")"..displayItemName
        end
    end

    if classID == Enum.ItemClass.Reagent and subclassID == Enum.ItemReagentSubclass.Keystone then
        local data = strsplittable(":", metaData)
        if tonumber(data[16]) and tonumber(data[18]) then
            local mapName = C_ChallengeMode.GetMapUIInfo(tonumber(data[16]))
            if mapName then
                displayItemName = CHALLENGE_MODE_KEYSTONE_HYPERLINK:format(mapName, tonumber(data[18]))
            end
        end
    end

    if C_Item.IsCosmeticItem(itemLink) then
        color = "ffff80ff"
    elseif
        bonding == Enum.TooltipDataItemBinding.Account or                   
        bonding == Enum.TooltipDataItemBinding.BnetAccount or               
        bonding == Enum.TooltipDataItemBinding.BindToBnetAccount or         
        bonding == Enum.TooltipDataItemBinding.AccountUntilEquipped or      
        bonding == Enum.TooltipDataItemBinding.BindToAccountUntilEquipped   
    then
        color = "ff00ccff"
    elseif not canUse then
        color = "ffff2020"
    end

    if Module:GetConfig(CONFIG_CHAT_HYPERLINK_ENHANCE_DISPLAY_ITEM_LEVEL) and (
        classID == Enum.ItemClass.Weapon or                                                                                                         
        classID == Enum.ItemClass.Armor or                                                                                                          
        classID == Enum.ItemClass.Profession or                                                                                                     
        (classID == Enum.ItemClass.Gem and subclassID == Enum.ItemGemSubclass.Artifactrelic) or                                                     
        (classID == Enum.ItemClass.Miscellaneous and subclassID == Enum.ItemMiscellaneousSubclass.Junk and itemQuality >= Enum.ItemQuality.Epic)    
    ) and not C_Item.IsCosmeticItem(itemLink) then
        displayItemName = itemLevel..":"..displayItemName
    end

    local newItemLink = "|c"..color.."|H".."item:"..metaData.."|h".."["..sourceItemName:gsub(sourceItemNameWithoutIcon:gsub("[%(%)%.%%%+%-%*%?%[%^%$%]]", "%%%1"), displayItemName).."]".."|h".."|r"

    if Module:GetConfig(CONFIG_CHAT_HYPERLINK_ENHANCE_DISPLAY_ICON) and itemTexture then
        newItemLink = "|T"..itemTexture..":12:12:1:0|t"..newItemLink
    end

    if Module:GetConfig(CONFIG_CHAT_HYPERLINK_ENHANCE_DISPLAY_SOCKETS) then
        newItemLink = newItemLink..sockets
    end

    return newItemLink
end

local function chatFilter(chatFrame, event, message, ...)
    if SanluliUtils then return end 
    if not Module:GetConfig(CONFIG_CHAT_HYPERLINK_ENHANCE) then return end
    local newMessage = message:gsub("\124c[\\a-zA-Z0-9:]+\124Hitem:[^\124]+\124h%b[]\124h\124r", HandleItemLink
    ):gsub("(\124c[\\a-zA-Z0-9:]+\124Hkeystone:([0-9]+):[^\124]+\124h(%b[])\124h\124r)", function(link, itemIDStr, keystoneName)
        if Module:GetConfig(CONFIG_CHAT_HYPERLINK_ENHANCE_DISPLAY_ICON) then
            local itemID = tonumber(itemIDStr)
            local name, _, itemQuality, itemLevel, itemMinLevel, itemType, itemSubType, _, itemEquipLoc, itemTexture = C_Item.GetItemInfo(itemID)

            if itemTexture then
                return "|T"..itemTexture..":12:12:1:0|t"..link
            end
        end
    end):gsub("(\124c[\\a-zA-Z0-9:]+\124Hcurrency:([0-9]+):[^\124]+\124h(%b[])\124h\124r)", function(link, currencyIDLink, currencyName)
        if Module:GetConfig(CONFIG_CHAT_HYPERLINK_ENHANCE_DISPLAY_ICON) then
            local info = C_CurrencyInfo.GetCurrencyInfoFromLink(link)

            if info and info.iconFileID then
                return "|T"..info.iconFileID..":12:12:1:0|t"..link
            end
        end
    end):gsub("(\124c[\\a-zA-Z0-9:]+\124Hspell:[^\124]+\124h(%b[])\124h\124r)", function(link, spellName)
        if Module:GetConfig(CONFIG_CHAT_HYPERLINK_ENHANCE_DISPLAY_ICON) then
            local info = C_Spell.GetSpellInfo(link)

            if info and info.iconID then
                return "|T"..info.iconID..":12:12:1:0|t"..link
            end
        end
    end):gsub("(\124c[\\a-zA-Z0-9:]+\124Hmount:([0-9]+):[^\124]+\124h(%b[])\124h\124r)", function(link, spellIDStr, spellName)
        if Module:GetConfig(CONFIG_CHAT_HYPERLINK_ENHANCE_DISPLAY_ICON) then
            local spellID = tonumber(spellIDStr)
            local spellInfo = C_Spell.GetSpellInfo(spellID)

            if spellInfo and spellInfo.iconID then
                return "|T"..spellInfo.iconID..":12:12:1:0|t"..link
            end
        end
    end)

    return false, newMessage, ...
end
ChatFrame_AddMessageEventFilter("CHAT_MSG_SAY", chatFilter)                     
ChatFrame_AddMessageEventFilter("CHAT_MSG_EMOTE", chatFilter)                   
ChatFrame_AddMessageEventFilter("CHAT_MSG_YELL", chatFilter)                    
ChatFrame_AddMessageEventFilter("CHAT_MSG_GUILD", chatFilter)                   
ChatFrame_AddMessageEventFilter("CHAT_MSG_WHISPER", chatFilter)                 
ChatFrame_AddMessageEventFilter("CHAT_MSG_WHISPER_INFORM", chatFilter)          
ChatFrame_AddMessageEventFilter("CHAT_MSG_BN_WHISPER", chatFilter)              
ChatFrame_AddMessageEventFilter("CHAT_MSG_BN_WHISPER_INFORM", chatFilter)       
ChatFrame_AddMessageEventFilter("CHAT_MSG_PARTY", chatFilter)                   
ChatFrame_AddMessageEventFilter("CHAT_MSG_PARTY_LEADER", chatFilter)            
ChatFrame_AddMessageEventFilter("CHAT_MSG_RAID", chatFilter)                    
ChatFrame_AddMessageEventFilter("CHAT_MSG_RAID_LEADER", chatFilter)             
ChatFrame_AddMessageEventFilter("CHAT_MSG_INSTANCE_CHAT", chatFilter)           
ChatFrame_AddMessageEventFilter("CHAT_MSG_INSTANCE_CHAT_LEADER", chatFilter)    
ChatFrame_AddMessageEventFilter("CHAT_MSG_CHANNEL", chatFilter)                 
ChatFrame_AddMessageEventFilter("CHAT_MSG_LOOT", chatFilter)                    
ChatFrame_AddMessageEventFilter("CHAT_MSG_CURRENCY", chatFilter)                
ChatFrame_AddMessageEventFilter("CHAT_MSG_GUILD_ITEM_LOOTED", chatFilter)       

hooksecurefunc("GuildNewsButton_SetText", function(button, text_color, text, text1, text2, ...)
    if SanluliUtils then return end 
    if not Module:GetConfig(CONFIG_CHAT_HYPERLINK_ENHANCE_APPLY_TO_GUILD_NEWS) then return end

    if true and (text2 and type(text2) == "string") then
        text2 = text2:gsub("\124c[\\a-zA-Z0-9:]+\124Hitem:[^\124]+\124h%b[]\124h\124r", HandleItemLink)
        button.text:SetFormattedText(text, text1, text2, ...)
    end
end)
