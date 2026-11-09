local BFBM = select(2, ...)
local L = BFBM.L
local AF = _G.AbstractFramework

local SEND_INTERVAL = 99

local GetHotItem = C_BlackMarket.GetHotItem
local GetNumItems = C_BlackMarket.GetNumItems
local GetItemInfoByIndex = C_BlackMarket.GetItemInfoByIndex
local GetItemInfoInstant = C_Item.GetItemInfoInstant
local GetServerTime = GetServerTime

local lastSent
local function BLACK_MARKET_ITEM_UPDATE()
    local numItems = GetNumItems()
    if not numItems or numItems == 0 then
        return
    end

    local lastScanned = {}
    for itemID, t in pairs(BFBM.currentServerData.items) do
        lastScanned[itemID] = {
            numBids = t.numBids,
            timeLeft = t.timeLeft,
        }
    end
    wipe(BFBM.currentServerData.items)

    local dataChanged



    for i = 1, numItems do
        local name, texture, quantity, itemType, usable, level, levelType, sellerName, minBid, minIncrement, currBid, youHaveHighBid, numBids, timeLeft, link, marketID, quality = GetItemInfoByIndex(i)
        local itemID = GetItemInfoInstant(link)

        if youHaveHighBid then
            BFBM_DB.favorites[itemID] = true
            BFBM.currentServerBids[itemID] = {currBid, GetServerTime()}
        end

        BFBM.currentServerData.items[itemID] = {
            name = name,
            texture = texture,
            quantity = quantity,
            quality = quality,
            itemType = itemType,
            currBid = currBid == 0 and minBid or currBid,
            numBids = numBids,
            timeLeft = timeLeft,
            link = link,
        }

        if not lastScanned[itemID] or lastScanned[itemID].numBids ~= numBids or lastScanned[itemID].timeLeft ~= timeLeft then
            dataChanged = true
        end
    end

    BFBM.UpdateHistoryCache(AF.player.realm, nil, BFBM.currentServerData.items)

    if dataChanged then
        BFBM.currentServerData.lastUpdate = GetServerTime()
        BFBM.UpdateCurrentItems(AF.player.realm, true)
        BFBM.UpdateHistoryItems()
        BFBM.AlertFavorites(AF.player.realm, BFBM.currentServerData.items)
    end

    if dataChanged or not lastSent or time() - lastSent >= SEND_INTERVAL then
        lastSent = time()
        BFBM.UpdateDataForSend()
        BFBM.SendData("channel")
        BFBM.SendData("guild")
        BFBM.SendData("group")
    end
end
BFBM:RegisterEvent("BLACK_MARKET_ITEM_UPDATE", AF.GetDelayedInvoker(0.5, BLACK_MARKET_ITEM_UPDATE))

function BFBM.UpdateHistoryCache(server, lastUpdate, items)
    lastUpdate = lastUpdate or GetServerTime()

    for itemID, t in pairs(items) do
        local name = t.name
        local texture = t.texture
        local link = t.link
        local quality = t.quality
        local itemType = t.itemType
        local currBid = t.currBid
        local numBids = t.numBids
        local timeLeft = t.timeLeft

        if not BFBM_DB.data.items[itemID] then
            BFBM_DB.data.items[itemID] = {
                name = name,
                texture = texture,
                link = link,
                quality = quality,
                itemType = itemType,
                history = {},
            }
        end

        if not BFBM_DB.data.items[itemID].history[server] then
            BFBM_DB.data.items[itemID].history[server] = {}
        end

        local day = AF.GetDateString(lastUpdate)
        if not BFBM_DB.data.items[itemID].history[server][day] then
            BFBM_DB.data.items[itemID].history[server][day] = {
                bids = {},
                finalBid = nil,
            }
        end

        local changed

        if not BFBM_DB.data.items[itemID].history[server][day].bids[numBids] then
            BFBM_DB.data.items[itemID].history[server][day].bids[numBids] = currBid
            BFBM_DB.data.items[itemID].lastUpdate = lastUpdate
            changed = true
        end

        if not BFBM_DB.data.items[itemID].history[server][day].finalBid and (currBid >= BFBM.MAX_BID or timeLeft == 0) then
            BFBM_DB.data.items[itemID].history[server][day].finalBid = currBid
            changed = true
        end

        if changed then
            AF.Fire("BFBM_ITEM_HISTORY_UPDATE", server, lastUpdate, itemID)
        end
    end
end

function BFBM.UpdateLocalCache(server, lastUpdate, items)
    if not BFBM_DB.data.servers[server] then
        BFBM_DB.data.servers[server] = {
            items = items,
            lastUpdate = lastUpdate,
        }

    elseif not BFBM_DB.data.servers[server].lastUpdate or BFBM_DB.data.servers[server].lastUpdate < lastUpdate then

        BFBM_DB.data.servers[server].items = items
        BFBM_DB.data.servers[server].lastUpdate = lastUpdate

    else
        return
    end

    BFBM.UpdateHistoryCache(server, lastUpdate, items)

    BFBM.UpdateCurrentItems(server)
    BFBM.UpdateHistoryItems()
    BFBM.UpdateDataForSend()
    BFBM.AlertFavorites(server, items)
    BFBM.ShowChatAlerts(server)
end

function BFBM.AlertFavorites(server, items)
    if not BFBM_DB.config.priceChangeAlerts then return end
    if not BFBM_DB.alert.servers[server] then
        BFBM_DB.alert.servers[server] = {}
    end

    for itemID, t in pairs(items) do
        if BFBM_DB.favorites[itemID] then
            if BFBM_DB.myBids[server] and BFBM_DB.myBids[server][itemID] then
                if BFBM_DB.myBids[server][itemID][1] < t.currBid then
                    BFBM_DB.myBids[server][itemID] = nil
                    local currBid = AF.FormatMoney(t.currBid, nil, true, true)
                    local text = L["%s\nYou've been outbid!\nCurrent bid: %s\nServer: %s"]:format(t.link, currBid, server)
                    AF.ShowNotificationPopup(text, 60, t.texture, AF.GetSound("notification1"), 220, "LEFT", BFBM.OpenCurrentFrame, server, itemID)
                end
            elseif BFBM_DB.alert.servers[server][itemID] == nil then
                local currBid = AF.FormatMoney(t.currBid, nil, true, true)
                local text = L["%s\nis on the Black Market!\nCurrent bid: %s\nServer: %s"]:format(t.link, currBid, server)
                AF.ShowNotificationPopup(text, 60, t.texture, AF.GetSound("notification1"), 220, "LEFT", BFBM.OpenCurrentFrame, server, itemID)
            elseif BFBM_DB.alert.servers[server][itemID] ~= t.numBids then
                local currBid = AF.FormatMoney(t.currBid, nil, true, true)
                local text = L["%s\nThe bid price has changed!\nCurrent bid: %s\nServer: %s"]:format(t.link, currBid, server)
                AF.ShowNotificationPopup(text, 60, t.texture, AF.GetSound("notification1"), 220, "LEFT", BFBM.OpenCurrentFrame, server, itemID)
            end
            BFBM_DB.alert.servers[server][itemID] = t.numBids
        end
    end
end

local lastAlerts = {}

function BFBM.ShowChatAlerts(server)
    if BFBM_DB.config.chatAlerts == "all" or (BFBM_DB.config.chatAlerts == "current" and AF.IsConnectedRealm(server)) then
        if BFBM_DB.config.chatAlertsInterval and BFBM_DB.config.chatAlertsInterval ~= 0 then
            if lastAlerts[server] and time() - lastAlerts[server] < BFBM_DB.config.chatAlertsInterval then
                return
            end
            lastAlerts[server] = time()
        end

        local serverName
        if AF.IsConnectedRealm(server) then
            serverName = AF.WrapTextInColor(server, "softlime")
        else
            serverName = AF.WrapTextInColor(server, "yellow_text")
        end

        local link = ("|c%s|Haddon:BFBlackMarket:%s|h%s|h|r"):format(AF.GetAccentColorHex(), server, L["here"])
        AF.Print(L["%s data updated, click %s to view details!"]:format(serverName, link))
    end
end


EventRegistry:RegisterCallback("SetItemRef", function(_, link)
    local linkType, addonName, server = strsplit(":", link)
    if linkType == "addon" and addonName == "BFBlackMarket" then
        BFBM.OpenCurrentFrame(nil, nil, server)
    end
end)




