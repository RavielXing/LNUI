CanIMogIt.AppearanceData = {}
CanIMogIt.AppearanceData.__index = CanIMogIt.AppearanceData

function CanIMogIt.AppearanceData:new(itemLink, playerKnowsTransmogFromItem, playerKnowsTransmog, isValidAppearanceForCharacter, characterCanLearnTransmog)
    if itemLink == nil
        or playerKnowsTransmogFromItem == nil
        or playerKnowsTransmog == nil
        or isValidAppearanceForCharacter == nil
        or characterCanLearnTransmog == nil then
        return nil
    end
    local this = setmetatable({}, CanIMogIt.AppearanceData)
    this.itemLink = itemLink
    this.key = CanIMogIt:CalculateKey(itemLink)
    this.playerKnowsTransmogFromItem = playerKnowsTransmogFromItem
    this.playerKnowsTransmog = playerKnowsTransmog
    this.isValidAppearanceForCharacter = isValidAppearanceForCharacter
    this.characterCanLearnTransmog = characterCanLearnTransmog
    this.status = this:CalculateKnownStatus()
    return this
end

function CanIMogIt.AppearanceData.FromItemLink(itemLink)
    if itemLink == nil then return end
    local playerKnowsTransmogFromItem = CanIMogIt:PlayerKnowsTransmogFromItem(itemLink)
    if playerKnowsTransmogFromItem == nil then return end
    local playerKnowsTransmog = CanIMogIt:PlayerKnowsTransmog(itemLink)
    if playerKnowsTransmog == nil then return end
    local isValidAppearanceForCharacter = CanIMogIt:IsValidAppearanceForCharacter(itemLink)
    if isValidAppearanceForCharacter == nil then return end
    local characterCanLearnTransmog = CanIMogIt:CharacterCanLearnTransmog(itemLink)
    if characterCanLearnTransmog == nil then return end
    return CanIMogIt.AppearanceData:new(itemLink, playerKnowsTransmogFromItem, playerKnowsTransmog, isValidAppearanceForCharacter, characterCanLearnTransmog)
end

function CanIMogIt.AppearanceData:CalculateKnownStatus()
    local status
    if self.playerKnowsTransmogFromItem then
        if self.isValidAppearanceForCharacter then

            status = CanIMogIt.KNOWN
        else

            status = CanIMogIt.KNOWN_BY_ANOTHER_CHARACTER
        end

    elseif self.playerKnowsTransmog then
        if self.isValidAppearanceForCharacter then

            status = CanIMogIt.KNOWN_FROM_ANOTHER_ITEM
        else

            status = CanIMogIt.KNOWN_FROM_ANOTHER_ITEM_AND_CHARACTER
        end
    else
        status = CanIMogIt.UNKNOWN
    end
    return status
end

function CanIMogIt.AppearanceData:CalculateBindStateText(bindData)
    local isItemWarbound = bindData.type == CanIMogIt.BindTypes.Warbound
    local isItemSoulbound = bindData.type == CanIMogIt.BindTypes.Soulbound
    local text, unmodifiedText;
    if self.status == CanIMogIt.KNOWN then
        if isItemWarbound then

            text = CanIMogIt.KNOWN_WARBOUND
            unmodifiedText = CanIMogIt.KNOWN_WARBOUND
        elseif isItemSoulbound then

            text = CanIMogIt.KNOWN
            unmodifiedText = CanIMogIt.KNOWN
        else

            text = CanIMogIt.KNOWN_BOE
            unmodifiedText = CanIMogIt.KNOWN_BOE
        end
    elseif self.status == CanIMogIt.KNOWN_BY_ANOTHER_CHARACTER then
        if isItemWarbound then

            text = CanIMogIt.KNOWN_BY_ANOTHER_CHARACTER_WARBOUND
            unmodifiedText = CanIMogIt.KNOWN_BY_ANOTHER_CHARACTER_WARBOUND
        elseif isItemSoulbound then

            text = CanIMogIt.KNOWN_BY_ANOTHER_CHARACTER
            unmodifiedText = CanIMogIt.KNOWN_BY_ANOTHER_CHARACTER
        else

            text = CanIMogIt.KNOWN_BY_ANOTHER_CHARACTER_BOE
            unmodifiedText = CanIMogIt.KNOWN_BY_ANOTHER_CHARACTER_BOE
        end
    elseif self.status == CanIMogIt.KNOWN_FROM_ANOTHER_ITEM then
        if isItemWarbound then

            text = CanIMogIt.KNOWN_FROM_ANOTHER_ITEM_WARBOUND
            unmodifiedText = CanIMogIt.KNOWN_FROM_ANOTHER_ITEM_WARBOUND
        elseif isItemSoulbound then

            text = CanIMogIt.KNOWN_FROM_ANOTHER_ITEM
            unmodifiedText = CanIMogIt.KNOWN_FROM_ANOTHER_ITEM
        else

            text = CanIMogIt.KNOWN_FROM_ANOTHER_ITEM_BOE
            unmodifiedText = CanIMogIt.KNOWN_FROM_ANOTHER_ITEM_BOE
        end
    elseif self.status == CanIMogIt.KNOWN_FROM_ANOTHER_ITEM_AND_CHARACTER then
        if isItemWarbound then

            text = CanIMogIt.KNOWN_FROM_ANOTHER_ITEM_AND_CHARACTER_WARBOUND
            unmodifiedText = CanIMogIt.KNOWN_FROM_ANOTHER_ITEM_AND_CHARACTER_WARBOUND
        elseif isItemSoulbound then

            text = CanIMogIt.KNOWN_FROM_ANOTHER_ITEM_AND_CHARACTER
            unmodifiedText = CanIMogIt.KNOWN_FROM_ANOTHER_ITEM_AND_CHARACTER
        else

            text = CanIMogIt.KNOWN_FROM_ANOTHER_ITEM_AND_CHARACTER_BOE
            unmodifiedText = CanIMogIt.KNOWN_FROM_ANOTHER_ITEM_AND_CHARACTER_BOE
        end
    elseif self.status == CanIMogIt.UNKNOWN then

        text = CanIMogIt.UNKNOWN
        unmodifiedText = CanIMogIt.UNKNOWN
    end
    return text, unmodifiedText
end
