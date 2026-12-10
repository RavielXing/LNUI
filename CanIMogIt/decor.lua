function CanIMogIt:IsItemDecor(itemLink)
    local catalogEntryInfo = C_HousingCatalog.GetCatalogEntryInfoByItem(itemLink)

    if catalogEntryInfo and catalogEntryInfo.entryID and catalogEntryInfo.entryID.entryType == 1 then
        return true
    end

    return false
end

function CanIMogIt:PlayerOwnsDecor(itemLink)
    local catalogEntryInfo = C_HousingCatalog.GetCatalogEntryInfoByItem(itemLink)

    if catalogEntryInfo and catalogEntryInfo.quantity > 0 or catalogEntryInfo.numPlaced > 0 then
        return true
    end

    return false
end

function CanIMogIt:CalculateDecorText(itemLink)

    if not CanIMogItOptions["showDecorItems"] then
        return CanIMogIt.NOT_TRANSMOGABLE, CanIMogIt.NOT_TRANSMOGABLE
    end

    local playerOwnsDecor = CanIMogIt:PlayerOwnsDecor(itemLink)

    if playerOwnsDecor then
        return CanIMogIt.KNOWN, CanIMogIt.KNOWN
    else
        return CanIMogIt.UNKNOWN, CanIMogIt.UNKNOWN
    end
end

local function InitDecor()
    if not CanIMogItOptions["showDecorItems"] then return end
    C_HousingCatalog.CreateCatalogSearcher()
end

CanIMogIt.eventFrame:AddSmartEvent(InitDecor, {"GARRISON_HIDE_LANDING_PAGE"})

local function OnLearnedDecor()
    CanIMogIt:ResetCache()
end

CanIMogIt.eventFrame:AddSmartEvent(OnLearnedDecor, {"HOUSE_DECOR_ADDED_TO_CHEST"})