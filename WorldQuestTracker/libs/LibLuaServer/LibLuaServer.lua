LibStub = {}
function LibStub:NewLibrary(major, minor)end
function LibStub:GetLibrary(major, silent)end
function LibStub:IterateLibraries()end

BackdropTemplateMixin = {}

function debugprofilestop() return 0 end

INVSLOT_FIRST_EQUIPPED = true
INVSLOT_LAST_EQUIPPED = true
LE_PARTY_CATEGORY_INSTANCE = true

C_ChatInfo = true

C_Item = {}
function C_Item.PickupItem() end
function C_Item.IsBoundToAccountUntilEquip() end
function C_Item.LockItem() end
function C_Item.DoesItemMatchTargetEnchantingSpell() end
function C_Item.IsItemCorruptionRelated() end
function C_Item.GetItemIconByID() end
function C_Item.ConfirmOnUse() end
function C_Item.GetItemIDForItemInfo() end
function C_Item.IsCorruptedItem() end
function C_Item.GetBaseItemTransmogInfo() end
function C_Item.GetItemMaxStackSize() end
function C_Item.ConfirmNoRefundOnUse() end
function C_Item.GetFirstTriggeredSpellForItem() end
function C_Item.GetItemInventorySlotInfo() end
function C_Item.GetItemNameByID() end
function C_Item.IsItemCorrupted() end
function C_Item.ActionBindsItem() end
function C_Item.GetCurrentItemTransmogInfo() end
function C_Item.RequestLoadItemDataByID() end
function C_Item.GetItemSetInfo() end
function C_Item.GetItemCreationContext() end
function C_Item.IsEquippedItem() end
function C_Item.IsItemDataCachedByID() end
function C_Item.ItemHasRange() end
function C_Item.ConfirmBindOnUse() end
function C_Item.GetItemSpecInfo() end
function C_Item.EndBoundTradeable() end
function C_Item.EndRefund() end
function C_Item.UseItemByName() end
function C_Item.IsDressableItemByID() end
function C_Item.GetItemGUID() end
function C_Item.GetItemInventoryTypeByID() end
function C_Item.UnlockItem() end
function C_Item.RequestLoadItemData() end
function C_Item.IsItemInRange() end
function C_Item.IsItemConvertibleAndValidForPlayer() end
function C_Item.DoesItemExist() end
function C_Item.EquipItemByName() end
function C_Item.ReplaceTradeEnchant() end
function C_Item.UnlockItemByGUID() end
function C_Item.DoesItemExistByID() end
function C_Item.LockItemByGUID() end
function C_Item.GetItemQualityColor() end
function C_Item.GetItemIDByGUID() end
function C_Item.IsLocked() end
function C_Item.GetItemLocation() end
function C_Item.IsItemSpecificToPlayerClass() end
function C_Item.GetItemNumAddedSockets() end
function C_Item.IsItemKeystoneByID() end
function C_Item.IsConsumableItem() end
function C_Item.GetItemStats() end
function C_Item.IsCurioItem() end
function C_Item.GetItemStatDelta() end
function C_Item.IsItemDataCached() end
function C_Item.IsItemConduit() end
function C_Item.GetItemNumSockets() end
function C_Item.GetAppliedItemTransmogInfo() end
function C_Item.IsHelpfulItem() end
function C_Item.GetItemClassInfo() end
function C_Item.GetItemUniquenessByID() end
function C_Item.GetItemGemID() end
function C_Item.IsHarmfulItem() end
function C_Item.GetItemIcon() end
function C_Item.DropItemOnUnit() end

function C_Item.GetDetailedItemLevelInfo(itemInfo) return 0, 0, 0 end

function C_Item.IsEquippedItemType() end
function C_Item.GetItemFamily() end
function C_Item.GetLimitedCurrencyItemInfo() end
function C_Item.GetItemInventorySlotKey() end
function C_Item.IsEquippableItem() end
function C_Item.GetItemConversionOutputIcon() end
function C_Item.ReplaceEnchant() end
function C_Item.GetItemLearnTransmogSet() end
function C_Item.IsCurrentItem() end
function C_Item.IsItemGUIDInInventory() end
function C_Item.GetItemGem() end
function C_Item.IsBound() end
function C_Item.IsCosmeticItem() end
function C_Item.IsArtifactPowerItem() end
function C_Item.IsAnimaItemByID() end
function C_Item.ReplaceTradeskillEnchant() end
function C_Item.GetItemUniqueness() end
function C_Item.GetSetBonusesForSpecializationByItemID() end
function C_Item.GetItemCooldown() end
function C_Item.GetItemSpell() end
function C_Item.GetItemID() end
function C_Item.DoesItemMatchBonusTreeReplacement() end
function C_Item.IsUsableItem() end
function C_Item.GetCurrentItemLevel() end
function C_Item.DoesItemContainSpec() end
function C_Item.CanItemTransmogAppearance() end
function C_Item.GetItemQualityByID() end
function C_Item.GetItemLinkByGUID() end
function C_Item.BindEnchant() end
function C_Item.GetItemQuality() end
function C_Item.IsItemCorruptionResistant() end
function C_Item.CanViewItemPowers() end
function C_Item.GetItemChildInfo() end
function C_Item.GetItemLink() end
function C_Item.CanScrapItem() end

function C_Item.GetItemInfo() return "", "", 0, 0, 0, "", "", 0, "", 0, 0, 0, 0, 0, 0, 0, true end

function C_Item.GetItemName() end
function C_Item.GetItemSubClassInfo() end
function C_Item.GetItemInventoryType() end
function C_Item.GetItemMaxStackSizeByID() end
function C_Item.DoesItemMatchTrackJump() end
function C_Item.GetItemCount() end
function C_Item.GetItemInfoInstant() end
function C_Item.GetStackCount() end

C_UnitAuras = {}

function C_UnitAuras.AddPrivateAuraAnchor(privateAuraAnchor)end

function C_UnitAuras.AddPrivateAuraAppliedSound(privateAuraAnchor) return 0 end

function C_UnitAuras.AuraIsPrivate(spellID) return true end

function C_UnitAuras.SetPrivateWarningTextAnchor(parent, anchor) end

function C_UnitAuras.RemovePrivateAuraAnchor(anchorID) end

function C_UnitAuras.RemovePrivateAuraAppliedSound(privateAuraSoundID) end

function C_UnitAuras.GetAuraDataByAuraInstanceID(unitToken, auraInstanceID) return {} end

function C_UnitAuras.GetAuraDataByIndex(unitToken, auraIndex, filter) return {} end

function C_UnitAuras.GetAuraDataBySlot(unitToken, auraSlot) return {} end

function C_UnitAuras.GetAuraDataBySpellName(unitToken, spellName, filter) return {} end

function C_UnitAuras.GetAuraSlots(unitToken, filter, maxSlots, continuationToken) return 0, 0 end

function C_UnitAuras.GetBuffDataByIndex(unitToken, index, filter) return {} end

function C_UnitAuras.GetDebuffDataByIndex(unitToken, index, filter) return {} end

function C_UnitAuras.GetCooldownAuraBySpellID(spellID) return 0 end

function C_UnitAuras.GetPlayerAuraBySpellID(spellID) return {} end

function C_UnitAuras.IsAuraFilteredOutByInstanceID(unitToken, auraInstanceID, filterString) return true end

function C_UnitAuras.WantsAlteredForm(unitToken) return true end

function Lerp(startValue, endValue, amount) return 0 end

function Clamp(value, min, max) return 0 end

function Saturate(value) return 0 end

function Wrap(value, max) return 0 end

function ClampMod(value, mod) return 0 end

function ClampDegrees(value) return 0 end

function NegateIf(value, condition) return 0 end

function RandomFloatInRange(minValue, maxValue) return 0 end

function PercentageBetween(value, startValue, endValue) return 0 end

function ClampedPercentageBetween(value, startValue, endValue) return 0 end

function GetTickTime() return 0 end

function DeltaLerp(startValue, endValue, amount, timeSec) return 0 end

function FrameDeltaLerp(startValue, endValue, amount) return 0 end

function RoundToSignificantDigits(value, numDigits) return 0 end

function Square(value) return 0 end

function Sign(value) return 0 end

function WithinRange(value, min, max) return true end

function WithinRangeExclusive(value, min, max) return true end

function ApproximatelyEqual(v1, v2, epsilon) return true end

function CalculateDistanceSq(x1, y1, x2, y2) return 0 end

function CalculateDistance(x1, y1, x2, y2) return 0 end

function CalculateAngleBetween(x1, y1, x2, y2) return 0 end

function format(s, ...) return "" end

function strlen(s) return 0 end

function strsub(s, start, finish) return "" end

function Round(value) return 0 end

table.wipe = true
wipe = true

max = function(...) return 0 end

min = function(...) return 0 end

ColorMixin = {}

function ColorMixin:SetRGBA(r, g, b, a) end

function ColorMixin:SetRGB(r, g, b) end

function ColorMixin:GetRGB() return 0, 0, 0 end

function ColorMixin:GetRGBAsBytes() return 0, 0, 0 end

function ColorMixin:GetRGBA() return 0, 0, 0, 0 end

function ColorMixin:GetRGBAAsBytes() return 0, 0, 0, 0 end

function ColorMixin:IsRGBEqualTo(otherColor) return true end

function ColorMixin:IsEqualTo(otherColor) return true end

function ColorMixin:GenerateHexColor() return "" end

function ColorMixin:GenerateHexColorNoAlpha() return "" end

function ColorMixin:GenerateHexColorMarkup() return "" end

function ColorMixin:WrapTextInColorCode(text) return "" end

C_ChallengeMode = {}

function C_ChallengeMode.IsChallengeModeActive() return true end

function C_ChallengeMode.GetActiveChallengeMapID() return 0 end

function C_ChallengeMode.GetActiveKeystoneInfo() return 0, {}, true end

function C_ChallengeMode.GetCompletionInfo() return 0, 0, 0, true, 0, true, 0, 0, true, true, 0, true, {} end

function C_ChallengeMode.GetDeathCount() return 0, 0 end

function C_ChallengeMode.GetDungeonScoreRarityColor(dungeonScore) return {} end

function C_ChallengeMode.GetGuildLeaders() return {} end

function C_ChallengeMode.GetKeystoneLevelRarityColor(level) return {} end

function C_ChallengeMode.GetMapScoreInfo() return {} end

function C_ChallengeMode.GetMapTable() return {} end

function C_ChallengeMode.GetMapUIInfo(mapChallengeModeID) return "", 0 end

function C_ChallengeMode.GetAffixInfo(affixID) return "", "", 0 end

function C_ChallengeMode.CanUseKeystoneInCurrentMap(itemLocation) return true end

function C_ChallengeMode.ClearKeystone() end

function C_ChallengeMode.CloseKeystoneFrame() end

function C_ChallengeMode.HasSlottedKeystone() return true end

function C_ChallengeMode.RemoveKeystone() return true end

function C_ChallengeMode.RequestLeaders(mapChallengeModeID) end

function C_ChallengeMode.Reset() end

function C_ChallengeMode.SlotKeystone() end

function C_ChallengeMode.StartChallengeMode() return true end

function C_ChallengeMode.GetPowerLevelDamageHealthMod(powerLevel) return 0, 0 end

function C_ChallengeMode.GetOverallDungeonScore() return 0 end

function C_ChallengeMode.GetSlottedKeystoneInfo() return 0, {}, 0 end

function C_ChallengeMode.GetSpecificDungeonOverallScoreRarityColor(specificDungeonOverallScore) return {} end

function C_ChallengeMode.GetSpecificDungeonScoreRarityColor(specificDungeonScore) return {} end

function C_ChallengeMode.GetOverallDungeonScoreRarityColor(overallDungeonScore) return {} end



PixelUtil = {}

PixelUtil.SetStatusBarValue = function(object, value) end

PixelUtil.SetWidth = function(object, width) end

PixelUtil.SetHeight = function(object, height) end

PixelUtil.SetSize = function(object, width, height) end

PixelUtil.SetPoint = function(object, point, relativeTo, relativePoint, offsetX, offsetY) end

PixelUtil.ConvertPixelsToUI = function(desiredPixels, layoutScale) return 0 end

PixelUtil.GetNearestPixelSize = function(uiUnitSize, layoutScale, minPixels) return 0 end

PixelUtil.GetPixelToUIUnitFactor = function() return 0 end

PixelUtil.ConvertPixelsToUIForRegion = function(desiredPixels, region) return 0 end

AuraUtil = {}

AuraUtil.AuraFilters = {
    Cancelable = "CANCELABLE",                 -- Filter for cancelable auras.
    IncludeNameplateOnly = "INCLUDE_NAME_PLATE_ONLY", -- Filter for including nameplate-only auras.
    Harmful = "HARMFUL",                       -- Filter for harmful auras.
    Raid = "RAID",                             -- Filter for raid auras.
    NotCancelable = "NOT_CANCELABLE",          -- Filter for non-cancelable auras.
    Helpful = "HELPFUL",                       -- Filter for helpful auras.
    Player = "PLAYER",                         -- Filter for player auras.
    Maw = "MAW",                               -- Filter for Maw-related auras.
}

AuraUtil.IsPriorityDebuff = function(spellId) return true end

AuraUtil.ShouldDisplayBuff = function(unit, spellId) return true end

AuraUtil.CreateFilterString = function(filters) return "" end

AuraUtil.ShouldDisplayDebuff = function(unit, spellId) return true end

AuraUtil.ProcessAura = function(auraInfo, displayOnlyDispellableDebuffs, ignoreBuffs, ignoreDebuffs, ignoreDispelDebuffs) return 0 end

AuraUtil.FindAura = function(predicate, unit, filter, predicateArg1, predicateArg2, predicateArg3) end

AuraUtil.FindAuraByName = function(unit, auraName, filter) return table end

AuraUtil.DefaultAuraCompare = function(auraA, auraB) return true end

AuraUtil.AuraUpdateChangedType = {
    Dispel = 4,                                -- Updated type for dispel auras.
    Debuff = 2,                                -- Updated type for debuff auras.
    Buff = 3,                                  -- Updated type for buff auras.
    None = 1,                                  -- Updated type for no change.
}

AuraUtil.UnitFrameDebuffType = {
    NonBossDebuff = 5,                         -- Type for non-boss debuffs.
    NonBossRaidDebuff = 4,                     -- Type for non-boss raid debuffs.
    BossBuff = 2,                              -- Type for boss buffs.
    PriorityDebuff = 3,                        -- Type for priority debuffs.
    BossDebuff = 1,                            -- Type for boss debuffs.
}

AuraUtil.UnitFrameDebuffComparator = function(auraInfo1, auraInfo2) return table end

AuraUtil.UnpackAuraData = function(auraInfo) end

AuraUtil.DispellableDebuffTypes = {
    Poison = true,                             -- Type for poison debuffs.
    Curse = true,                              -- Type for curse debuffs.
    Magic = true,                              -- Type for magic debuffs.
    Disease = true,                            -- Type for disease debuffs.
}

AuraUtil.ForEachAura = function(unit, filter, maxCount, func, usePackedAura) end

bit = {}

function bit.band(x, y) return 0 end

function bit.bor(x, y) return 0 end

function bit.bxor(x, y) return 0 end

function bit.bnot(x) return 0 end

function bit.lshift(x, y) return 0 end

function bit.rshift(x, y) return 0 end

function bit.rol(x, y) return 0 end

function bit.ror(x, y) return 0 end

function GetServerTime() return 0 end


C_Timer = {}

function C_Timer.NewTimer(delay, callback) return {} end

function C_Timer.After(delay, callback) end

function C_Timer.CancelTimer(timerHandle) end

function C_Timer.NewTicker(delay, callback, repetitions) return {} end

function unpack(list, i, j) end

function abs(x) return 0 end

LE_PARTY_CATEGORY_HOME = 1
LE_PARTY_CATEGORY_INSTANCE = 2

function IsInGroup(partyCategory) return true end

function Ambiguate(name, server) return "" end

function IsInRaid() return true end

function ceil(x) return 0 end

function strsplit(str, separator, limit) return "" end

function floor(x) return 0 end

function tremove(table, index) return nil end

function loadstring(code) return function()end end

function date(format, time) return "" end

function time() return 0 end

GetNumGroupMembers = function() return 0 end

GetSpellCharges = function(spellId) return 0, 0, 0 end

AddTrackedAchievement = function(achievementId) end

CanShowAchievementUI = function() return true end
ClearAchievementComparisonUnit = function() end

GetAchievementCategory = function(achievementID) return 0 end

GetAchievementComparisonInfo = function(achievementID) return "", 0, 0, 0, 0, 0, 0, "", "", "", true, true, true, true, 0 end

GetAchievementCriteriaInfo = function(achievementID, criteriaIndex) return "", 0, true, true, 0, 0, "", 0, 0, "" end

GetAchievementInfo = function(achievementID) return "", 0, 0, 0, 0, 0, 0, "", "", "", true, true, true, true, 0 end

GetAchievementInfoFromCriteria = function(criteriaID) return 0 end

GetAchievementLink = function(achievementID) return "" end

GetAchievementNumCriteria = function(achievementID) return 0 end

GetSpecializationInfo = function(specIndex, isInspect, isPet, sex, level) return 0, "", "", "", 0, "" end

GetSpecializationInfoByID = function(specID, isInspect, isPet, inspectTarget) return 0, "", "", "", 0, "" end

GetSpecializationInfoForClassID = function(classID, index) return 0, "", "", "", 0, true, true, 0, 0 end

GetSpecializationInfoForSpecID = function(specID) return 0, "", "", "", 0, true, true, 0, 0 end

GetAchievementNumRewards = function(achievementID) return 0 end

GetCategoryInfo = function(categoryID) return "", "", 0 end

GetCategoryList = function() return {} end

GetSpecialization = function(isInspect, isPet) return 0 end

GetCategoryNumAchievements = function(categoryID) return 0 end

GetComparisonAchievementPoints = function() return 0 end

GetComparisonCategoryNumAchievements = function(categoryID) return 0 end

GetComparisonStatistic = function(statisticID) return "" end

GetLatestCompletedAchievements = function() return {} end

GetLatestCompletedComparisonAchievements = function() return {} end

GetLatestUpdatedComparisonStatsGetLatestUpdatedStats = function() return {} end

GetNextAchievement = function() return 0 end

GetNumComparisonCompletedAchievements = function() return 0 end

GetNumCompletedAchievements = function() return 0 end

GetPreviousAchievement = function() return 0 end

GetStatistic = function(categoryID) return "" end

GetStatisticsCategoryList = function() return {} end

GetTotalAchievementPoints = function() return 0 end

GetTrackedAchievements = function() return {} end

GetNumTrackedAchievements = function() return 0 end

RemoveTrackedAchievement = function(achievementID) end

SetAchievementComparisonUnit = function(unit) end

ActionButtonDown = function(slot) end

ActionButtonUp = function(slot) end

ActionHasRange = function(slot) return true end

CameraOrSelectOrMoveStart = function() end

CameraOrSelectOrMoveStop = function() end

ChangeActionBarPage = function(page) end

GetActionBarPage = function() return 0 end

GetActionBarToggles = function() return true, true, true end

GetActionCooldown = function(slot) return 0, 0 end

GetActionCount = function(slot) return 0 end

GetActionInfo = function(slot) return "", "", "", true, true, true, true end

GetActionText = function(slot) return "" end

GetActionTexture = function(slot) return "" end

GetBonusBarOffset = function() return 0 end

GetMouseButtonClicked = function() return "" end

GetMultiCastBarOffset = function() return 0 end

GetPossessInfo = function(slot) return true, "" end

HasAction = function(slot) return true end

IsActionInRange = function(slot) return 0 end

IsAttackAction = function(slot) return true end

IsAutoRepeatAction = function(slot) return true end

IsCurrentAction = function(slot) return true end

IsConsumableAction = function(slot) return true end

IsEquippedAction = function(slot) return true end

IsUsableAction = function(slot) return true, true end

PetHasActionBar = function() return true end

PickupAction = function(slot) end

PickupPetAction = function(slot) end

PlaceAction = function(slot) end

SetActionBarToggles = function(bottomLeftState, bottomRightState, sideRightState, sideRight2State, alwaysShow) end

StopAttack = function() end

TurnOrActionStart = function() end

TurnOrActionStop = function() end

UseAction = function(slot, checkCursor) end

AcceptDuel = function() end

AttackTarget = function() end

CancelDuel = function() end

CancelLogout = function() end

ClearTutorials = function() end

CancelSummon = function() end

ConfirmSummon = function() end

DescendStop = function() end

Dismount = function() end

FlagTutorial = function(tutorial) end

ForceQuit = function() end

GetPVPTimer = function() return 0 end

GetSummonConfirmAreaName = function() return "" end

GetSummonConfirmSummoner = function() return "" end

GetSummonConfirmTimeLeft = function() return 0 end

RandomRoll = function(min, max) end

SetPVP = function(enable) end

StartDuel = function(unit) end

TogglePVP = function() end

ToggleSheath = function() end

UseSoulstone = function(type) end

CanSolveArtifact = function() return true end

UIParent = {}

GetArtifactInfoByRace = function(raceIndex) return 0, "", "", 0, 0, 0, 0, 0 end

GetArtifactProgress = function() return 0, 0 end

GetNumArtifactsByRace = function(raceIndex) return 0 end

GetSelectedArtifactInfo = function() return 0, "", "", 0, 0, 0, 0, 0 end

IsArtifactCompletionHistoryAvailable = function() return true end

ItemAddedToArtifact = function(itemID) return true end

RemoveItemFromArtifact = function(itemID) end

RequestArtifactCompletionHistory = function() end

SocketItemToArtifact = function(itemID) end

AcceptArenaTeam = function(teamIndex) end

ArenaTeamInviteByName = function(playerName) end

ArenaTeamSetLeaderByName = function(playerName) end

ArenaTeamLeave = function(teamIndex) end

ArenaTeamRoster = function() end

ArenaTeamUninviteByName = function(playerName) end

ArenaTeamDisband = function() end

DeclineArenaTeam = function() end

GetArenaTeam = function(index) return "", "", 0, 0, 0, 0, 0, 0, 0 end

GetArenaTeamGdfInf = function() end

GetArenaTeamRosterInfo = function(index, member) return "", "", 0, 0, 0, 0, 0, 0, 0 end

GetBattlefieldTeamInfo = function(index) return 0, 0, 0, 0, 0, 0, 0, 0 end

GetCurrentArenaSeason = function() end

GetInspectArenaTeamData = function(unit) return "", "", 0, 0, 0, 0, 0, 0, 0 end

GetNumArenaTeamMembers = function(index) return 0 end

GetPreviousArenaSeason = function() end

IsActiveBattlefieldArena = function() end

IsArenaTeamCaptain = function() end

IsInArenaTeam = function() end

CalculateAuctionDeposit = function(duration, itemCount, stackSize) return 0 end

CanCancelAuction = function() end

CancelSell = function() end

CanSendAuctionQuery = function() end

CancelAuction = function(index) end

ClickAuctionSellItemButton = function() end

CloseAuctionHouse = function() end

GetAuctionHouseDepositRate = function() return 0 end

GetAuctionInvTypes = function() end

GetAuctionItemClasses = function() end

GetAuctionItemInfo = function(list, index) return "", "", 0, 0, 0, 0, 0, 0, 0, 0, 0 end

GetAuctionItemLink = function(list, index) return "" end

GetAuctionItemSubClasses = function() end

GetAuctionItemTimeLeft = function(list, index) return 0 end

GetAuctionSellItemInfo = function() return "", "", 0, 0, 0, 0, 0, 0, 0, 0, 0 end

GetBidderAuctionItems = function(index) return "", "", 0, 0, 0, 0, 0, 0, 0, 0, 0 end

GetNumAuctionItems = function(list) return 0 end

GetOwnerAuctionItems = function(index) return "", "", 0, 0, 0, 0, 0, 0, 0, 0, 0 end

GetSelectedAuctionItem = function(list) return 0 end

IsAuctionSortReversed = function() return true end

PlaceAuctionBid = function(list, index, bid) end

QueryAuctionItems = function(name, minLevel, maxLevel, page, isUsable, qualityIndex, getAll, exactMatch) end

SetAuctionsTabShowing = function(show) end

SetSelectedAuctionItem = function(list, index) end

SortAuctionItems = function(list, sort) end

StartAuction = function(minBid, buyoutPrice, runTime) end

BankButtonIDToInvSlotID = function(buttonID) return 0 end

CloseBankFrame = function() end

GetBankSlotCost = function() return 0 end

GetNumBankSlots = function() return 0 end

PurchaseSlot = function(numSlots) end

AcceptAreaSpiritHeal = function() end

AcceptBattlefieldPort = function(accept) end

CancelAreaSpiritHeal = function() end

CanJoinBattlefieldAsGroup = function() return true end

CheckSpiritHealerDist = function() return true end

GetAreaSpiritHealerTime = function() return 0 end

GetBattlefieldEstimatedWaitTime = function() return 0 end

GetBattlefieldFlagPosition = function() return 0, 0 end

GetBattlefieldInstanceExpiration = function() return 0 end

GetBattlefieldInstanceRunTime = function() return 0 end

GetBattlefieldMapIconScale = function() return 0 end

GetBattlefieldPortExpiration = function() return 0 end

GetBattlefieldPosition = function() return 0, 0 end

GetBattlefieldScore = function() return 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 end

GetBattlefieldStatData = function() return 0, 0, 0 end

GetBattlefieldStatInfo = function() return "", "" end

GetBattlefieldStatus = function() return 0, "", 0, 0, 0, 0, 0, 0, 0, 0, 0 end

GetBattlefieldTimeWaited = function() return 0 end

GetBattlefieldWinner = function() return 0 end

GetBattlegroundInfo = function() return "", "", 0, 0, 0, 0, 0, 0, 0, 0, 0 end

GetNumBattlefieldFlagPositions = function() return 0 end

GetNumBattlefieldPositions = function() return 0 end

GetNumBattlefieldScores = function() return 0 end

GetNumBattlefieldStats = function() end

GetNumWorldStateUI = function() end

GetWintergraspWaitTime = function() end

GetWorldStateUIInfo = function(index) end

IsPVPTimerRunning = function() end

JoinBattlefield = function(index, asGroup) end

LeaveBattlefield = function() end

ReportPlayerIsPVPAFK = function(player) end

RequestBattlefieldPositions = function() end

RequestBattlefieldScoreData = function() end

RequestBattlegroundInstanceInfo = function() end

SetBattlefieldScoreFaction = function(faction) end

GetBinding = function(index) return "", "", "" end

GetBindingAction = function(action) return "" end

GetBindingKey = function(binding) return "" end

GetBindingText = function(binding) return "" end

GetCurrentBindingSet = function() return 0, 0 end

GetNumBindings = function() return 0 end

LoadBindings = function(which) end

RunBinding = function(binding) end

SaveBindings = function(which) end

SetBinding = function(key, command) end

SetBindingSpell = function(key, spell) end

SetBindingClick = function(key, button) end

SetBindingItem = function(key, item) end

SetBindingMacro = function(key, macro) end

SetConsoleKey = function(key) end

SetOverrideBinding = function(key, command) end

SetOverrideBindingSpell = function(key, spell) end

SetOverrideBindingClick = function(key, button) end

SetOverrideBindingItem = function(key, item) end

SetOverrideBindingMacro = function(key, macro) end

ClearOverrideBindings = function() end

SetMouselookOverrideBinding = function(key) end

IsModifierKeyDown = function() return true end

IsModifiedClick = function(action) return true end

IsMouseButtonDown = function(button) return true end

CancelUnitBuff = function(unit, index) end

CancelShapeshiftForm = function() end

CancelItemTempEnchantment = function(slot) end

GetWeaponEnchantInfo = function() return true, 0, 0, 0, 0 end

UnitAura = function(unit, index) return "", "", "", 0, 0, 0, "", 0, "" end

UnitBuff = function(unit, index) return "", "", "", 0, 0, 0, "", 0, "" end

UnitDebuff = function(unit, index) return "", "", "", 0, 0, 0, "", 0, "" end

AddChatWindowChannel = function(index, name) end

ChannelBan = function(channel, player) end

ChannelInvite = function(channel, player) end

ChannelKick = function(channel, player) end

ChannelModerator = function(channel, player) end

ChannelMute = function(channel, player) end

ChannelToggleAnnouncements = function(channel) end

ChannelUnban = function(channel, player) end

ChannelUnmoderator = function(channel, player) end

ChannelUnmute = function(channel, player) end

DisplayChannelOwner = function(channel) end

DeclineInvite = function() end

EnumerateServerChannels = function() return {} end

GetChannelList = function() return {} end

GetChannelName = function(channel) return "" end

GetChatWindowChannels = function() return {} end

JoinChannelByName = function(channel) end

LeaveChannelByName = function(channel) end

ListChannelByName = function(channel) return {} end

ListChannels = function() return {} end

RemoveChatWindowChannel = function(index) end

SendChatMessage = function(msg, chatType, languageId, channel) end

SetChannelOwner = function(channel, newOwner) end

SetChannelPassword = function(channel, password) end

AcceptResurrect = function() end

AcceptXPLoss = function() end

CheckBinderDist = function() end

ConfirmBinder = function() end

DeclineResurrect = function() end

DestroyTotem = function(totemType) end

GetBindLocation = function() return "" end

GetComboPoints = function(unit) return 0 end

GetCorpseRecoveryDelay = function() return 0 end

GetCurrentTitle = function() return 0 end

GetMirrorTimerInfo = function(timerIndex) return "", 0, 0, true end

GetMirrorTimerProgress = function(timerIndex) return 0 end

GetMoney = function() return 0 end

GetNumTitles = function() return 0 end

GetPlayerFacing = function() return 0 end

GetPVPDesired = function() return true end

GetReleaseTimeRemaining = function() return 0 end

GetResSicknessDuration = function() return 0 end

GetRestState = function() return 0, "", true end

GetRuneCooldown = function(runeIndex) return 0, 0 end

GetRuneCount = function(runeIndex) return 0 end

GetRuneType = function(runeIndex) return 0 end

GetTimeToWellRested = function() return 0 end

GetTitleName = function(titleId) return "" end

GetUnitPitch = function(unit) return 0 end

GetXPExhaustion = function() return 0 end

HasFullControl = function() return true end

HasSoulstone = function() return "" end

IsFalling = function() return true end

IsFlying = function() return true end

IsFlyableArea = function() return true end

IsIndoors = function() return true end

IsMounted = function() return true end

IsOutdoors = function() return true end

IsOutOfBounds = function() return true end

IsResting = function() return true end

IsStealthed = function() return true end

IsSwimming = function() return true end

IsTitleKnown = function(titleId) return true end

IsXPUserDisabled = function() return true end

NotWhileDeadError = function() end

ResurrectHasSickness = function() return true end

ResurrectHasTimer = function() return true end

ResurrectGetOfferer = function() return "" end

RetrieveCorpse = function() end

SetCurrentTitle = function() end

TargetTotem = function() end

GetArmorPenetration = function() return 0 end

GetAttackPowerForStat = function(statId) return 0 end

GetAverageItemLevel = function() return 0 end

GetBlockChance = function() return 0 end

GetCombatRating = function(combatRatingIdentifier) return 0 end

GetCombatRatingBonus = function() return 0 end

GetCritChance = function() return 0 end

GetCritChanceFromAgility = function(unitId) return 0 end

GetDodgeChance = function() return 0 end

GetExpertise = function() return 0 end

GetExpertisePercent = function() return 0 end

GetManaRegen = function() return 0 end

GetMaxCombatRatingBonus = function() return 0 end

GetParryChance = function() return 0 end

GetPetSpellBonusDamage = function() return 0 end

GetPowerRegen = function() return 0 end

GetSpellBonusDamage = function(school) return 0 end

GetRangedCritChance = function() return 0 end

GetSpellBonusHealing = function() return 0 end

GetSpellCritChance = function() return 0 end

GetShieldBlock = function() return 0 end

GetSpellCritChanceFromIntellect = function() return 0 end

GetSpellPenetration = function() return 0 end

AddChatWindowChannel = function(index, channelName) end

ChangeChatColor = function(type, red, green, blue) end

ChatFrame_AddChannel = function(frame, channelName) end

ChatFrame_AddMessageEventFilter = function(event, filterFunc) end

ChatFrame_GetMessageEventFilters = function() return {} end

ChatFrame_OnHyperlinkShow = function(frame, link, text, button) end

ChatFrame_RemoveMessageEventFilter = function(event, filterFunc) end

GetAutoCompleteResults = function() return {} end

GetChatTypeIndex = function(chatType) return 0 end

GetChatWindowChannels = function(windowId) return {} end

GetChatWindowInfo = function(windowId) return "" end

GetChatWindowMessages = function(windowId) return {} end

JoinChannelByName = function(channelName) end

LoggingChat = function() end

LoggingCombat = function() end

RemoveChatWindowChannel = function(index) return true end

RemoveChatWindowMessages = function(index, message) return true end

SetChatWindowAlpha = function(index, alpha) return true end

SetChatWindowColor = function(index, red, green, blue) return true end

SetChatWindowDocked = function(index, docked) return true end

SetChatWindowLocked = function(index, locked) return true end

SetChatWindowName = function(index, name) return true end

SetChatWindowShown = function(index, shown) return true end

SetChatWindowSize = function(index, size) return true end

SetChatWindowUninteractable = function(index, uninteractable) return true end

DoEmote = function(token, unit, hold) end

GetDefaultLanguage = function() return "" end

GetLanguageByIndex = function(index) return "" end

GetNumLanguages = function() return 0 end

GetRegisteredAddonMessagePrefixes = function() return {} end

IsAddonMessagePrefixRegistered = function(prefix) return true end

RegisterAddonMessagePrefix = function(prefix) end

SendAddonMessage = function(prefix, message, channel, target, priority) return true end

SendChatMessage = function(message, chatType, language, target, target2, channel, target3, unknown1, unknown2, unknown3) return true end

CallCompanion = function(index) end

DismissCompanion = function(index) end

GetCompanionInfo = function(index) return "", "", "", 0, true end

GetNumCompanions = function() return 0 end

GetCompanionCooldown = function(index) return 0, 0, 0, 0 end

PickupCompanion = function(index) end

SummonRandomCritter = function() return true end

ContainerIDToInventoryID = function(bagID, slot) return 0 end

GetBagName = function(bagID) return "" end

GetContainerItemCooldown = function(bagID, slot) return 0, 0 end

GetContainerItemDurability = function(bagID, slot) return 0, 0, 0, 0 end

GetContainerItemGems = function(bagID, slot) return {} end

GetContainerItemID = function(bagID, slot) return 0 end

GetContainerItemInfo = function(bagID, slot) return "", "", 0, 0, true, true end

GetContainerItemLink = function(bagID, slot) return "" end

GetContainerNumSlots = function(bagID) return 0 end

GetContainerItemQuestInfo = function(bagID, slot) return "", true end

GetContainerNumFreeSlots = function(bagID) return 0 end

OpenAllBags = function() end

CloseAllBags = function() end

PickupBagFromSlot = function(slot) end

PickupContainerItem = function(bagID, slot) end

PutItemInBackpack = function() end

PutItemInBag = function(bagID) end

PutKeyInKeyRing = function() end

SplitContainerItem = function(bagID, slot, split) end

ToggleBackpack = function() end

ToggleBag = function(bagID) end

GetCoinText = function(money, separator) return "" end

GetCoinTextureString = function(money, highlight) return "" end

GetCurrencyInfo = function(index) return "", 0, true, true, true, true, true end

GetCurrencyListSize = function() return 0 end

GetCurrencyListInfo = function(index) return "", 0, 0, true end

ExpandCurrencyList = function() end

SetCurrencyUnused = function(index) end

GetNumWatchedTokens = function() return 0 end

GetBackpackCurrencyInfo = function(currencyType) return "", 0, 0, 0, 0, 0 end

SetCurrencyBackpack = function(currencyType, backpack) end

AutoEquipCursorItem = function() end

ClearCursor = function() end

CursorCanGoInSlot = function(bag, slot) return true end

CursorHasItem = function() return true end

CursorHasMoney = function() return true end

CursorHasSpell = function() return true end
DeleteCursorItem = function() end

DropCursorMoney = function(amount) end

DropItemOnUnit = function(unit) end

EquipCursorItem = function() end

GetCursorInfo = function() return "", "", 0 end

GetCursorPosition = function() return 0, 0 end

HideRepairCursor = function() end

InRepairMode = function() return true end

PickupAction = function(slot) end

PickupBagFromSlot = function(slot) end

PickupContainerItem = function(bagID, slot) end

PickupInventoryItem = function(unit, slot) end

PickupItem = function(itemName) end

PickupMacro = function(macroIndex) end

PickupMerchantItem = function(index) end

PickupPetAction = function(slot) end

PickupSpell = function(spellSlot) end

PickupStablePet = function(index) end

PickupTradeMoney = function() end

PlaceAction = function(slotID) end

PutItemInBackpack = function() end

PutItemInBag = function(bagID) end

ResetCursor = function() end

SetCursor = function(itemID) end

ShowContainerSellCursor = function() end

ShowInspectCursor = function() end

ShowInventorySellCursor = function() end

ShowMerchantSellCursor = function() end

ShowRepairCursor = function() end

SplitContainerItem = function(bagID, slot, split) end

GetWeaponEnchantInfo = function(weaponHand) return "", "", 0, "" end

ReplaceEnchant = function(index) end

ReplaceTradeEnchant = function(index) end

BindEnchant = function(index) end

CollapseFactionHeader = function(factionIndex) end

CollapseAllFactionHeaders = function() end

ExpandFactionHeader = function(factionIndex) end

ExpandAllFactionHeaders = function() end

FactionToggleAtWar = function(factionIndex) end

GetFactionInfo = function(index) return "", 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 end

GetNumFactions = function() return 0 end

GetSelectedFaction = function() return 0 end

GetWatchedFactionInfo = function() return "", 0, 0, 0, 0, true, true end

IsFactionInactive = function(factionIndex) return true end

SetFactionActive = function(factionIndex) end

SetFactionInactive = function(factionIndex) end

SetSelectedFaction = function(factionIndex) end

SetWatchedFactionIndex = function(factionIndex) end

UnitFactionGroup = function(unit) return "", 0 end

CreateFrame = function(frameType, name, parent, template) return {} end

CreateFont = function(fontName, fontHeight, fontFlags) return {} end

GetFramesRegisteredForEvent = function(eventName) return {} end

GetNumFrames = function() return 0 end

EnumerateFrames = function() return {} end

GetMouseFocus = function() return {} end

ToggleDropDownMenu = function(level, menuFrame, anchor, x, y, displayMode, autoHideDelay) end

UIFrameFadeIn = function(frame, fadeInTime, startAlpha, endAlpha) end

UIFrameFadeOut = function(frame, fadeOutTime, startAlpha, endAlpha) end

UIFrameFlash = function(frame, fadeInTime, fadeOutTime, flashDuration, showWhenDone, flashInHoldTime, flashOutHoldTime) end

EasyMenu = function(menuList, menuFrame, anchor, x, y, displayMode, autoHideDelay) end

AddFriend = function(name) end

AddOrRemoveFriend = function(name) end

GetFriendInfo = function(index) return "", "", 0, 0, true, true, true end

SetFriendNotes = function(friendName, notes) end

GetNumFriends = function() return 0 end

GetSelectedFriend = function() return 0 end

RemoveFriend = function(name) end

SetSelectedFriend = function(index) end

ShowFriends = function() end

ToggleFriendsFrame = function() end

GetNumGlyphSockets = function(index) return 0 end

GetGlyphSocketInfo = function(index) return "", "", 0 end

GetGlyphLink = function(index) return "" end

GlyphMatchesSocket = function(glyphID, socketID) return true end

PlaceGlyphInSocket = function(glyphID, socketID) end

RemoveGlyphFromSocket = function(socketID) end

SpellCanTargetGlyph = function(spellID) return true end

CanComplainChat = function() end

CanComplainInboxItem = function(index) return true end

ComplainChat = function(chatID) end

ComplainInboxItem = function(mailID) end

CloseGossip = function() end

ForceGossip = function(npcID) end

GetGossipActiveQuests = function() return {} end

GetGossipAvailableQuests = function() return {} end

GetGossipOptions = function() return {} end

GetGossipText = function() return "" end

GetNumGossipActiveQuests = function() return 0 end

GetNumGossipAvailableQuests = function() return 0 end

GetNumGossipOptions = function() return 0 end

SelectGossipActiveQuest = function(questIndex) end

SelectGossipAvailableQuest = function(questIndex) end

SelectGossipOption = function(optionIndex) end

AcceptGroup = function() end

ConfirmReadyCheck = function() end

ConvertToRaid = function() end

DeclineGroup = function() end

DoReadyCheck = function() end

GetLootMethod = function() return "", "" end

GetLootThreshold = function() return 0 end

GetMasterLootCandidate = function(index) return "", "" end

GetNumPartyMembers = function() return 0 end

GetRealNumPartyMembers = function() return 0 end

GetPartyLeaderIndex = function() return 0 end

GetPartyMember = function(unit) return "", "", "", "", 0, 0 end

InviteUnit = function(unit) end

IsPartyLeader = function(unit) return true end

LeaveParty = function() end

PromoteToLeader = function(unit) end

SetLootMethod = function(method, masterUnit) end

SetLootThreshold = function(threshold) end

UninviteUnit = function(unit) end

UnitInParty = function(unit) return true end

UnitIsPartyLeader = function(unit) return true end

AcceptGuild = function() end

BuyGuildCharter = function() end

CanEditGuildEvent = function() return true end

CanEditGuildInfo = function() return true end

CanEditMOTD = function() return true end

CanEditOfficerNote = function() return true end

CanEditPublicNote = function() return true end

CanGuildDemote = function(unit) return true end

CanGuildInvite = function(unit) return true end

CanGuildPromote = function(unit) return true end

CanGuildRemove = function(unit) return true end

CanViewOfficerNote = function() return true end

CloseGuildRegistrar = function() end

CloseGuildRoster = function() end

CloseTabardCreation = function() end

DeclineGuild = function() end

GetGuildCharterCost = function() return 0 end

GetGuildEventInfo = function(index) return "", "", 0, 0, 0, true, true, "", "" end

GetGuildInfo = function(unit) return "", "", 0, 0, 0, 0, "", "", 0, "" end

GetGuildInfoText = function() return "" end

GetGuildRosterInfo = function(index) return "", "", "", 0, 0, "", "", "", "", true, "", 0, true, true end

GetGuildRosterLastOnline = function(index) return 0 end

GetGuildRosterMOTD = function() return "" end

GetGuildRosterSelection = function() return 0 end

GetGuildRosterShowOffline = function() return true end

GetNumGuildEvents = function() return 0 end

GetNumGuildMembers = function() return 0 end

GetTabardCreationCost = function() return 0 end

GetTabardInfo = function() return "", "", 0, 0 end

GuildControlAddRank = function(rankName) end

GuildControlDelRank = function(rankOrder) end

GuildControlGetNumRanks = function() return 0 end

GuildControlGetRankFlags = function(rankOrder) return true, true, true, true, true, true, true, true end

GuildControlGetRankName = function(rankOrder) return "" end

GuildControlSaveRank = function() end

GuildControlSetRank = function(rankOrder, rankName) end

GuildControlSetRankFlag = function(rankOrder, enabled, allow, memberNote, officerNote, viewOfficerNote, editOfficerNote, invite, remove, promote, demote, speakInGuildChat, inviteRecruit) end

GuildDemote = function(unit, rankOrder) end

GuildDisband = function() end

GuildInfo = function(unit) end

GuildInvite = function(unit) end

GuildLeave = function() end

GuildPromote = function(unit) end

GuildRoster = function() end

GuildRosterSetOfficerNote = function(unit, officerNote) end

GuildRosterSetPublicNote = function(unit, publicNote) end

GuildSetMOTD = function(motd) end

GuildSetLeader = function(unit) end

GuildUninvite = function(unit) end

IsGuildLeader = function(unit) return true end

IsInGuild = function(unit) return true end

QueryGuildEventLog = function(eventIndex) end

SetGuildInfoText = function(text) end

SetGuildRosterSelection = function(index) end

SetGuildRosterShowOffline = function(showOffline) end

SortGuildRoster = function() end

UnitGetGuildXP = function(unit) return 0 end

AutoStoreGuildBankItem = function(tab, index) end

BuyGuildBankTab = function() end

CanGuildBankRepair = function() return true end

CanWithdrawGuildBankMoney = function() return true end

CloseGuildBankFrame = function() end

DepositGuildBankMoney = function(amount) end

GetCurrentGuildBankTab = function() return 0 end

GetGuildBankItemInfo = function(tab, slot) return "", "", 0, 0 end

GetGuildBankItemLink = function(tab, slot) return "" end

GetGuildBankMoney = function() return 0 end

GetGuildBankMoneyTransaction = function(transactionIndex) return 0, "", 0 end

GetGuildBankTabCost = function() return 0 end

GetGuildBankTabInfo = function(tab) return 0, "", "", 0, 0 end

GetGuildBankTabPermissions = function(tab, index) return true, true end

GetGuildBankText = function() return "" end

GetGuildBankTransaction = function(transactionIndex) return "", "", "", 0, 0, 0 end

GetGuildTabardFileNames = function() return "", "" end

GetNumGuildBankMoneyTransactions = function() return 0 end

GetNumGuildBankTabs = function() return 0 end

GetNumGuildBankTransactions = function() return 0 end

PickupGuildBankItem = function(tab, slot) end

PickupGuildBankMoney = function(amount) end

QueryGuildBankLog = function(logIndex) end

QueryGuildBankTab = function(tab) end

SetCurrentGuildBankTab = function(tab) end

SetGuildBankTabInfo = function(tab, name, icon, isViewable, canDeposit) end

SetGuildBankTabPermissions = function(tab, index, viewable, depositable) end

SplitGuildBankItem = function(itemID, quantity) end

WithdrawGuildBankMoney = function(amount) end

GetHolidayBGHonorCurrencyBonuses = function() return 0, 0, 0 end

GetInspectHonorData = function(unit) return 0, 0, 0, 0 end

GetPVPLifetimeStats = function() return 0, 0, 0, 0, 0 end

GetPVPRankInfo = function(factionIndex) return "", "", 0, 0, 0 end

GetPVPRankProgress = function() return 0, 0, 0 end

GetPVPSessionStats = function() return 0, 0, 0 end

GetPVPYesterdayStats = function() return 0, 0, 0 end

GetRandomBGHonorCurrencyBonuses = function() return 0, 0, 0 end

HasInspectHonorData = function(unit) return true end

RequestInspectHonorData = function(unit) end

UnitPVPName = function(unit, name) return "" end

UnitPVPRank = function(unit) return 0 end

AddIgnore = function(name) end

AddOrDelIgnore = function(name, add) end

DelIgnore = function(name) end

GetIgnoreName = function(index) return "" end

GetNumIgnores = function() return 0 end

GetSelectedIgnore = function() return 0 end

SetSelectedIgnore = function(index) end

CanInspect = function(unit) return true end

CheckInteractDistance = function(unit, distIndex) return true end

ClearInspectPlayer = function() end

GetInspectArenaTeamData = function() return "", 0, 0 end

HasInspectHonorData = function(unit) return true end

RequestInspectHonorData = function(unit) end

GetInspectHonorData = function(unit) return 0, 0, 0, 0 end

NotifyInspect = function(unit) end

InspectUnit = function(unit) end

CanShowResetInstances = function() end

GetPvpTalentInfoByID = function(talentId, specGroupIndex, isInspect, inspectUnit) return 0, "", 0, true, true, 0, true, 0, 0, true, true end

GetBattlefieldInstanceExpiration = function(index) return 0 end

GetBattlefieldInstanceInfo = function(index) return "", "", 0, 0, 0, 0, true, true, true, true, true end

GetBattlefieldInstanceRunTime = function() return 0, 0 end

GetInstanceBootTimeRemaining = function() return 0 end

GetInstanceInfo = function() return "", "", 0, "", 0, 0, true, 0, 0, 0 end

GetNumSavedInstances = function() return 0 end

GetSavedInstanceInfo = function(index) return "", "", 0, true, true, true, true, 0, true end

IsInInstance = function() return true, "" end

ResetInstances = function() end

GetDungeonDifficulty = function() return 0, 0 end

SetDungeonDifficulty = function(difficulty) end

GetInstanceDifficulty = function() return 0 end

GetInstanceLockTimeRemaining = function() return 0 end

GetInstanceLockTimeRemainingEncounter = function() return 0 end

AutoEquipCursorItem = function() end

BankButtonIDToInvSlotID = function(bankButtonID) return 0 end

CancelPendingEquip = function() end

ConfirmBindOnUse = function() end

ContainerIDToInventoryID = function(containerID, slot) return 0 end

CursorCanGoInSlot = function(slotID, bagID) return true end

EquipCursorItem = function() end

EquipPendingItem = function() end

GetInventoryAlertStatus = function() return true end

GetInventoryItemBroken = function(slotID) return true end

GetInventoryItemCooldown = function(slotID) return 0, 0 end

GetInventoryItemCount = function(slotID) return 0 end

GetInventoryItemDurability = function(slotID) return 0, 0 end

GetInventoryItemGems = function(slotID) return {} end

GetInventoryItemID = function(slotID) return 0 end

GetInventoryItemLink = function(slotID) return "" end

GetInventoryItemQuality = function(slotID) return 0 end

GetInventoryItemTexture = function(slotID) return "" end

GetInventorySlotInfo = function(slotName) return "", "", 0 end

GetWeaponEnchantInfo = function() return true end

HasWandEquipped = function() return true end

IsInventoryItemLocked = function(slotID) return true end

KeyRingButtonIDToInvSlotID = function(keyRingButtonID) return 0 end

PickupBagFromSlot = function(slotID) end

PickupInventoryItem = function(slotID) end

UpdateInventoryAlertStatus = function() end

UseInventoryItem = function(slotID) end

EquipItemByName = function(itemName) end

GetAuctionItemLink = function(index) return "" end

GetContainerItemLink = function(bagID, slot) return "" end

GetItemCooldown = function(slotID) return 0, 0 end

GetItemCount = function(itemID) return 0 end

GetItemFamily = function(itemID) return 0 end

GetItemIcon = function(itemID) return "" end

GetItemInfo = function(itemID) return "", "", 0, 0 end

GetItemQualityColor = function(quality) return {} end

GetItemSpell = function(itemID) return "" end

GetItemStats = function(itemID) return {} end

GetMerchantItemLink = function(index) return "" end

GetQuestItemLink = function(questID) return "" end

GetQuestLogItemLink = function(questLogIndex) return "" end

GetTradePlayerItemLink = function(index) return "" end

GetTradeSkillItemLink = function(index) return "" end

GetTradeSkillReagentItemLink = function(tradeSkillID, reagentIndex) return "" end

GetTradeTargetItemLink = function(index) return "" end

IsUsableItem = function(itemNameOrItemID) return true end

IsConsumableItem = function(itemNameOrItemID) return true end

IsCurrentItem = function() return true end

IsEquippedItem = function(itemNameOrItemID) return true end

IsEquippableItem = function(itemNameOrItemID) return true end

IsEquippedItemType = function(itemID) return true end

IsItemInRange = function(unit, itemID) return true end

ItemHasRange = function(itemNameOrItemID) return true end

OffhandHasWeapon = function() return true end

SplitContainerItem = function(bagID, slot, quantity) end

SetItemRef = function(link) end

AcceptSockets = function() end

ClickSocketButton = function(socketIndex) end

CloseSocketInfo = function() end

GetSocketItemInfo = function(socketIndex) return "", 0 end

GetSocketItemRefundable = function(socketIndex) return true end

GetSocketItemBoundTradeable = function(socketIndex) return true end

GetNumSockets = function() return 0 end

GetSocketTypes = function() return {} end

GetExistingSocketInfo = function(socketIndex) return "", "", 0 end

GetExistingSocketLink = function(socketIndex) return "" end

GetNewSocketInfo = function(socketIndex) return "", "", 0 end

GetNewSocketLink = function(socketIndex) return "" end

SocketInventoryItem = function(slot) end

SocketContainerItem = function(bagID, slot) end

CloseItemText = function() end

ItemTextGetCreator = function() return "" end

ItemTextGetItem = function() return "" end

ItemTextGetMaterial = function() return "" end

ItemTextGetPage = function(page) return "" end

ItemTextGetText = function() return "" end

ItemTextHasNextPage = function() return true end

ItemTextNextPage = function() end

ItemTextPrevPage = function() end

GetMinimapZoneText = function() return "" end

GetRealZoneText = function() return "" end

GetSubZoneText = function() return "" end

GetZonePVPInfo = function() return "", true, true end

GetZoneText = function() return "" end

CompleteLFGRoleCheck = function() end

GetLFGDeserterExpiration = function() return 0 end

GetLFGRandomCooldownExpiration = function() return 0 end

GetLFGBootProposal = function() return 0 end

GetLFGMode = function() return "" end

GetLFGQueueStats = function() return 0, 0, 0, 0, 0 end

GetLFGRoles = function() return true, true, true, true end

GetLFGRoleUpdate = function() end

GetLFGRoleUpdateSlot = function(slot) return 0 end

SetLFGBootVote = function(vote, slot) end

SetLFGComment = function(comment) end

SetLFGRoles = function(tank, healer, dps) end

UninviteUnit = function(unit) end

UnitGroupRolesAssigned = function(unit) return "" end

UnitHasLFGDeserter = function(unit) return true end

UnitHasLFGRandomCooldown = function(unit) return true end

CloseLoot = function() end

ConfirmBindOnUse = function() end

ConfirmLootRoll = function(rollID, roll) end

ConfirmLootSlot = function(slot) end

GetLootMethod = function() return "" end

GetLootRollItemInfo = function(index) return "", "", 0 end

GetLootRollItemLink = function(index) return "" end

GetLootRollTimeLeft = function(index) return 0 end

GetLootSlotInfo = function(index) return "", "", 0 end

GetLootSlotLink = function(index) return "" end

GetLootThreshold = function() return 0 end

GetMasterLootCandidate = function(index) return "" end

GetNumLootItems = function() return 0 end

GetOptOutOfLoot = function() return true end

GiveMasterLoot = function(candidate, index) end

IsFishingLoot = function() return true end

LootSlot = function(slot) end

LootSlotIsCoin = function(slot) return true end

LootSlotIsCurrency = function(slot) return true end

LootSlotIsItem = function(slot) return true end

RollOnLoot = function(index, roll) end

SetLootMethod = function(method, masterPlayer) end

SetLootPortrait = function(texture) end

SetLootThreshold = function(threshold) end

SetOptOutOfLoot = function(optOut) end

CursorHasMacro = function() return true end

DeleteMacro = function(index) end

GetMacroBody = function(index) return "" end

GetMacroIconInfo = function(index) return "", 0, 0 end

GetMacroItemIconInfo = function(index) return "", 0, 0 end

GetMacroIndexByName = function(name) return 0 end

GetMacroInfo = function(index) return "", "", "" end

GetNumMacroIcons = function() return 0 end

GetNumMacroItemIcons = function() return 0 end

GetNumMacros = function() return 0 end

PickupMacro = function(index) end

RunMacro = function(index) end

RunMacroText = function(index) end

SecureCmdOptionParse = function(option) return "" end

StopMacro = function() end

AutoLootMailItem = function(index) end

CheckInbox = function() end

ClearSendMail = function() end

ClickSendMailItemButton = function() end

CloseMail = function() end

DeleteInboxItem = function(index) end

GetCoinIcon = function(currencyIndex) return "" end

GetInboxHeaderInfo = function(index) return "", true, true, true, true, true, true, 0, 0 end

GetInboxItem = function(index, itemIndex) return "", 0, 0, "", 0 end

GetInboxItemLink = function(index, itemIndex) return "" end

GetInboxNumItems = function() return 0 end

GetInboxText = function(index) return "" end

GetInboxInvoiceInfo = function(index) return "", "", 0 end

GetNumPackages = function() return 0 end

GetNumStationeries = function() return 0 end

GetPackageInfo = function(index) return "", true end

GetSelectedStationeryTexture = function() return "" end

GetSendMailCOD = function() return 0 end

GetSendMailItem = function(index) return "", 0, 0, "", 0 end

GetSendMailItemLink = function(index) return "" end

GetSendMailMoney = function() return 0 end

GetSendMailPrice = function() return 0 end

GetStationeryInfo = function(index) return "", 0 end

HasNewMail = function() return true end

InboxItemCanDelete = function(index) return true end

ReturnInboxItem = function(index) end

SelectPackage = function(index) end

SelectStationery = function(index) end

SendMail = function(subject, body) end

SetSendMailCOD = function(codAmount) end

SetSendMailMoney = function(money) end

TakeInboxItem = function(index) end

TakeInboxMoney = function() return 0 end

TakeInboxTextItem = function(index) end

ClickLandmark = function() end

GetCorpseMapPosition = function() return 0, 0 end

GetCurrentMapContinent = function() return 0 end

GetCurrentMapDungeonLevel = function() return 0 end

GetNumDungeonMapLevels = function() return 0 end

GetCurrentMapAreaID = function() return 0 end

GetCurrentMapZone = function() return "" end

GetMapContinents = function() return {} end

GetMapDebugObjectInfo = function(index) return "", "", 0, 0, 0, 0, 0, 0 end

GetMapInfo = function(mapID) return "", "", 0, 0, 0, 0, 0, 0 end

GetMapLandmarkInfo = function(index) return "", 0, 0, 0 end

GetMapOverlayInfo = function(index) return "", 0, 0, 0, 0 end

GetMapZones = function(continentID) return {} end

GetNumMapDebugObjects = function() return 0 end

GetNumMapLandmarks = function() return 0 end

GetNumMapOverlays = function() return 0 end

GetPlayerMapPosition = function() return 0, 0 end

ProcessMapClick = function(cursorType) end

RequestBattlefieldPositions = function() end

SetDungeonMapLevel = function(dungeonLevel) end

SetMapByID = function(mapID) end

SetMapToCurrentZone = function() end

SetMapZoom = function(zoomLevel) end

PositionWorldMapArrowFrame = function(mapFrame) end

BuyMerchantItem = function(index, quantity) end

BuybackItem = function(index) end

CanMerchantRepair = function() return true end

CloseMerchant = function() end

GetBuybackItemInfo = function(index) return "", "", 0, 0 end

GetBuybackItemLink = function(index) return "" end

GetMerchantItemCostInfo = function(index) return 0, "", 0, 0, 0 end

GetMerchantItemCostItem = function(index) return "", 0 end

GetMerchantItemInfo = function(index) return "", "", 0, 0, 0, 0, 0, 0, 0 end

GetMerchantItemLink = function(index) return "" end

GetMerchantItemMaxStack = function(index) return 0 end

GetMerchantNumItems = function() return 0 end

GetRepairAllCost = function() return 0 end

HideRepairCursor = function() end

InRepairMode = function() return true end

PickupMerchantItem = function(index) end

RepairAllItems = function() end

ShowMerchantSellCursor = function() end

ShowRepairCursor = function() end

GetNumBuybackItems = function() return 0 end

CastPetAction = function(index) end

ClosePetStables = function() end

DropItemOnUnit = function(unit, bagID, slot) end

GetPetActionCooldown = function(slotID) return 0, 0, true end

GetPetActionInfo = function(slotID) return "", "", true, true end

GetPetActionSlotUsable = function(slotID) return true end

GetPetActionsUsable = function() return true end

GetPetExperience = function() return 0, 0, 0 end

GetPetFoodTypes = function() return {} end

GetPetHappiness = function() return 0 end

GetPetIcon = function() return "" end

GetPetTimeRemaining = function() return 0 end

GetStablePetFoodTypes = function() return {} end

GetStablePetInfo = function(index) return "", 0, 0, "", "", true, true end

HasPetSpells = function() return true end

HasPetUI = function() return true end

PetAbandon = function() end

PetAggressiveMode = function() end

PetAttack = function() end

IsPetAttackActive = function() return true end

PetStopAttack = function() end

PetCanBeAbandoned = function() return true end

PetCanBeDismissed = function() return true end

PetCanBeRenamed = function() return true end

PetDefensiveMode = function() end

PetDismiss = function() end

PetFollow = function() end

PetHasActionBar = function() return true end

PetPassiveMode = function() end

PetRename = function(name) end

PetWait = function() end

PickupPetAction = function(slotID) end

PickupStablePet = function() end

SetPetStablePaperdoll = function() end

TogglePetAutocast = function(slotID, enabled) end

ToggleSpellAutocast = function(index, enabled) end

GetSpellAutocast = function(index) return true end

AddQuestWatch = function() end

GetActiveLevel = function() return 0 end

GetActiveTitle = function() return "" end

GetAvailableLevel = function(questID) return 0 end

GetAvailableTitle = function(questID) return "" end

GetAvailableQuestInfo = function(questIndex) return "", true, true end

GetGreetingText = function(npcID) return "" end

GetNumQuestLeaderBoards = function() return 0 end

GetNumQuestWatches = function() return 0 end

GetObjectiveText = function(questIndex, objectiveIndex) return "" end

GetProgressText = function(questIndex, progressIndex) return "" end

GetQuestGreenRange = function(questLevel) return true end

GetQuestIndexForWatch = function(questID) return 0 end

GetQuestLink = function(questID) return "" end

GetQuestLogGroupNum = function(index) return 0 end

GetQuestLogLeaderBoard = function(questIndex, objectiveIndex) return "", "", true, 0, 0, true end

GetQuestLogTitle = function(index) return "", 0, 0, 0, 0, true, true end

GetQuestReward = function() return 0, "", 0, 0 end

GetRewardArenaPoints = function() return 0 end

GetRewardHonor = function() return 0 end

GetRewardMoney = function() return 0 end

GetRewardSpell = function() return 0 end

GetRewardTalents = function() return 0 end

GetRewardText = function() return "" end

GetRewardTitle = function() return "" end

GetRewardXP = function() return 0 end

IsQuestWatched = function(questID) return true end

IsUnitOnQuest = function(unit, questID) return true end

QuestFlagsPVP = function() end

QuestGetAutoAccept = function() return true end

RemoveQuestWatch = function(questIndex) end

ShiftQuestWatches = function(questIndex, offset) end

SortQuestWatches = function() end

QueryQuestsCompleted = function(questID) return true end

GetQuestsCompleted = function() return {} end

QuestIsDaily = function(questID) return true end

DemoteAssistant = function(unit) end

GetAllowLowLevelRaid = function() return true end

GetNumRaidMembers = function() return 0 end

GetRealNumRaidMembers = function() return 0 end

GetPartyAssignment = function(unit) return "", "" end

GetRaidRosterInfo = function(raidID) return "", "" end

GetRaidTargetIndex = function(unit) return 0 end

GetReadyCheckStatus = function() return true, true, true end

InitiateRolePoll = function() end

IsRaidLeader = function() return true end

IsRaidOfficer = function(unit) return true end

PlaceRaidMarker = function(raidTargetIndex) end

PromoteToAssistant = function(unit) end

RequestRaidInfo = function() end

SetPartyAssignment = function(unit, role) end

SetAllowLowLevelRaid = function(enabled) end

SetRaidRosterSelection = function(index) end

SetRaidSubgroup = function(unit, subgroup) end

SwapRaidSubgroup = function(unit1, unit2) end

SetRaidTarget = function(unit, raidTargetIndex) end

UnitInRaid = function(unit) return true end

GetInstanceLockTimeRemainingEncounter = function() end

SearchLFGGetEncounterResults = function(dungeonID) end

SearchLFGGetJoinedID = function() return 0 end

SearchLFGGetNumResults = function() return 0 end

SearchLFGGetPartyResults = function() return 0 end

SearchLFGGetResults = function() return 0 end

SearchLFGJoin = function(resultID) end

SearchLFGLeave = function() end

SearchLFGSort = function(sortOrder) end

SetLFGComment = function(comment) end

ClearAllLFGDungeons = function() end

JoinLFG = function(dungeonID) end

RequestLFDPlayerLockInfo = function(dungeonID) end

SetLFGDungeon = function(dungeonID) end

SetLFGDungeonEnabled = function(dungeonID, enabled) end

SetLFGHeaderCollapsed = function(categoryID, collapsed) end

GetFunctionCPUUsage = function(func) return 0 end

issecure = function(varName) return true end

forceinsecure = function(func) end

issecurevariable = function(varName) return true end

securecall = function(func, ...) return nil end

hooksecurefunc = function(tbl, origFunc, hookFunc) end

InCombatLockdown = function() end

CombatTextSetActiveUnit = function(unit) end

GetCVar = function(cvarName) return "" end

GetCVarDefault = function(cvarName) return "" end

GetCVarBool = function(cvarName) return true end

GetCVarInfo = function(cvarName) return {} end

DownloadSettings = function() return true end

GetCurrentMultisampleFormat = function() return 0 end

GetCurrentResolution = function() return 0 end

GetScriptCPUUsage = function() return 0 end

ResetCPUUsage = function() return true end

UpdateAddOnCPUUsage = function() return true end

UpdateAddOnMemoryUsage = function() return true end

GetGamma = function() return 0, 0, 0 end

GetMultisampleFormats = function() return {} end

GetRefreshRates = function(formatIndex) return {} end

GetScreenResolutions = function() return {} end

GetVideoCaps = function(category) return true end

IsThreatWarningEnabled = function() return true end

ResetPerformanceValues = function() return true end

ResetTutorials = function() return true end

RegisterCVar = function(cvarName, value) end

SetCVar = function(cvarName, value) end

SetEuropeanNumbers = function() end

SetGamma = function(gamma) end

SetLayoutMode = function(enabled) end

SetMultisampleFormat = function(formatIndex) end

SetScreenResolution = function(resolutionIndex) end

ShowCloak = function(show) return true end

ShowHelm = function(show) return true end

ShowNumericThreat = function(show) return true end

ShowingCloak = function() return true end

ShowingHelm = function() return true end

UploadSettings = function(settings)
    return true
end

AbandonSkill = function(skillIndex) end

CastShapeshiftForm = function(formIndex) end

CastSpell = function(spellName, target) end

CastSpellByName = function(spellName, target) end

GetMultiCastTotemSpells = function(totemIndex) return {} end

GetNumShapeshiftForms = function() return 0 end

GetNumSpellTabs = function() return 0 end

GetShapeshiftForm = function() return 0 end

GetShapeshiftFormCooldown = function(formIndex) return 0, 0, 0 end

GetShapeshiftFormInfo = function(formIndex) return "", false, false, 0 end

GetSpellAutocast = function(spellID) return true end

GetSpellBookItemInfo = function(spellSlot, bookType) return "", "" end

GetSpellBookItemName = function(spellSlot, bookType) return "" end

GetSpellCooldown = function(spellID) return 0, 0 end

GetSpellDescription = function(spellName) return "" end

GetSpellInfo = function(spellNameOrID) return "", 0, 0, 0, 0, 0, 0, 0 end

GetSpellLink = function(spellID) return "" end

GetSpellTabInfo = function(tabIndex, isFlyout) return "", "", 0, 0 end

GetSpellTexture = function(spellName) return "" end

GetTotemInfo = function(totemIndex) return "", 0, 0, 0, 0, 0, 0, 0, 0 end

IsAttackSpell = function(spellId) return true end

IsAutoRepeatSpell = function(spellId) return true end

IsPassiveSpell = function(spellId) return true end

IsSpellInRange = function(spellName, target) return true end

IsUsableSpell = function(spellName) return true end

PickupSpell = function(spellName) end

QueryCastSequence = function(sequenceName) return "" end

SetMultiCastSpell = function(spellName, totemIndex) end

SpellCanTargetUnit = function(unit, spellName) return true end

SpellHasRange = function(spellName) return true end

SpellIsTargeting = function() return true end

SpellStopCasting = function() return true end

SpellStopTargeting = function() return true end

SpellTargetUnit = function(unit) end

ToggleSpellAutocast = function() end

UnitCastingInfo = function() return "", "", 0, 0, false, "" end

UnitChannelInfo = function(unit) return "", "", 0, 0, false, "" end

ConsoleExec = function(command) end

GetBuildInfo = function() return "", "", "", 0 end

GetFramerate = function() return 0 end

GetGameTime = function() return 0, 0 end

GetLocale = function() return "" end

GetCursorPosition = function() return 0, 0 end

GetNetStats = function() return 0, 0, 0, 0 end

GetRealmName = function() return "" end

GetScreenHeight = function() return 0 end

GetScreenWidth = function() return 0 end

GetText = function(frame) return "" end

GetTime = function() return 0 end

IsAltKeyDown = function() return true end

InCinematic = function() return true end

IsControlKeyDown = function() return true end

DetectWowMouse = function() return true end

geterrorhandler = function() return function() end end

GetAddOnCPUUsage = function() return 0 end

LeaveLFG = function() end

RequestLFDPartyLockInfo = function() end

GetAddOnMemoryUsage = function() return 0 end

GetEventCPUUsage = function() return 0 end

GetFrameCPUUsage = function() return 0 end

LFGGetDungeonInfoByID = function(dungeonID) end

RefreshLFGList = function() end

QuestIsWeekly = function(questID) return true end

ClearRaidMarker = function(unit) end

ConvertToRaid = function() end

ConvertToParty = function() end

GetCurrentKeyBoardFocus = function() return {} end

GetExistingLocales = function() return {} end

IsDebugBuild = function() return true end

IsDesaturateSupported = function() return true end

IsLeftAltKeyDown = function() return true end

IsLeftControlKeyDown = function() return true end

IsLeftShiftKeyDown = function() return true end

IsLinuxClient = function() return true end

function ZoomOut() return true end

function SetupFullscreenScale(scale) end

function UpdateMapHighlight(highlightType, texturePath, textureX, textureY, pulseTexturePath, pulseTextureX, pulseTextureY) end

function CreateWorldMapArrowFrame() return {} end

function UpdateWorldMapArrowFrames(arrowFrame, playerX, playerY) end

function ShowWorldMapArrowFrame(arrowFrame) end

function IsLoggedIn() return true end

function IsMacClient() return true end

function IsRightAltKeyDown() return true end

function IsRightControlKeyDown() return true end

function IsRightShiftKeyDown() return true end

function IsShiftKeyDown() return true end

function IsStereoVideoAvailable() return true end

function IsWindowsClient() return true end

function OpeningCinematic(cinematicIndex) end

function PlayMusic(musicFile) end

function PlaySound(soundFile, channel, forceNoDuplicates, runFinishCallback) return true, 0 end

function PlaySoundFile(soundFile, channel) return true, 0 end

function StopSound(soundHandle, fadeOutTime) end

function MuteSoundFile(soundId) end

function UnmuteSoundFile(soundId) end

function ReloadUI() end

function RepopMe() end

function RequestTimePlayed() return 0, 0, 0, 0 end

function RestartGx() end

function RunScript(script) end

function Screenshot() end

function SetAutoDeclineGuildInvites(autoDecline) end

function seterrorhandler(errorHandler) end

function StopCinematic() end

function StopMusic() end

function UIParentLoadAddOn(addonName) end

function TakeScreenshot(delay) end

function BuyTrainerService(trainerIndex, talentIndex) end

function CheckTalentMasterDist() return 0, 0 end

function ConfirmTalentWipe() end

function GetActiveTalentGroup() return 0 end

function GetNumTalentTabs() return 0 end

function GetNumTalents(tabIndex) return 0 end

function GetTalentInfo(tabIndex, talentIndex, isInspect) return "", "", "", 0, 0, true end

function GetTalentLink(tabIndex, talentIndex, isInspect) return "" end

function GetTalentPrereqs(tabIndex, talentIndex, isInspect) return 0 end

function GetTalentTabInfo(tabIndex) return 0, "", "", 0, 0, "", 0, false end

function LearnTalent(tabIndex, talentIndex) end

function SetActiveTalentGroup(talentGroup) end

function GetNumTalentGroups() return 0 end

function GetActiveTalentGroup() return 0 end

function AddPreviewTalentPoints(amount) end

function GetGroupPreviewTalentPointsSpent(talentGroup) return 0 end

function GetPreviewTalentPointsSpent() return 0 end

function GetUnspentTalentPoints() return 0 end

function LearnPreviewTalents() end

function ResetGroupPreviewTalentPoints(talentGroup) end

function ResetPreviewTalentPoints() end

function AssistUnit(unit) end

function AttackTarget() end

function ClearTarget() end

function ClickTargetTradeButton() end

function TargetLastEnemy() end

function TargetLastTarget() end

function TargetNearestEnemy() end

function TargetNearestEnemyPlayer() end

function TargetNearestFriend() end

function TargetNearestFriendPlayer() end

function TargetNearestPartyMember() end

function TargetNearestRaidMember() end

function TargetUnit(unit) end

function ToggleBackpack() end

function ToggleBag() end

function ToggleCharacter() end

function ToggleFriendsFrame() end

function ToggleSpellBook() end

function TradeSkill() end

function CloseTradeSkill() end

function CollapseTradeSkillSubClass(index) end

function PickupPlayerMoney(amount) end

function PickupTradeMoney(amount) end

function SetTradeMoney(money) end

function ReplaceTradeEnchant(slotId) end

function AssistUnit(unit) end

function CheckInteractDistance(unit, maxDistance) return true end

function DropItemOnUnit(itemName, unit) end

function FollowUnit(unit) end

function FocusUnit(unit) end

function ClearFocus() end

function GetUnitName(unit) return "" end

function GetUnitPitch(unit) return 0 end

function GetUnitSpeed(unit) return 0 end

function InviteUnit(unit) end

function IsUnitOnQuest(unit, questID) return true end

function SpellCanTargetUnit(spellNameOrID, unit) return true end

function SpellTargetUnit(unit) end

function TargetUnit(unit) end

function UnitAffectingCombat(unit) return true end

function UnitArmor(unit) return 0 end

function UnitAttackBothHands(unit) return 0 end

function UnitAttackPower(unit) return 0 end

function UnitAttackSpeed(unit) return 0 end

function UnitAura(unit, index, filter) return "", 0, "", 0, 0, "" end

function UnitBuff(unit, index, filter) return "", 0, "", 0, 0, "" end

function UnitCanAssist(unit) return true end

function UnitCanAttack(unit) return true end

function UnitCanCooperate(unit) return true end

function UnitClass(unit) return "", "" end

function UnitClassification(unit) return "" end

function UnitCreatureFamily(unit) return "" end

function UnitCreatureType(unit) return "" end

function UnitDamage(unit) return 0, 0, 0, 0 end

function UnitDebuff(unit, index, filter) return "", 0, "", 0, 0, "" end

function UnitDefense(unit) return 0 end

function UnitDetailedThreatSituation(unit, mobUnit) return 0, "", 0, 0, 0 end

function UnitExists(unit) return true end

function UnitFactionGroup(unit) return "" end

function UnitGUID(unit) return "" end

function GetPlayerInfoByGUID(guid) return "", "", "", "" end

function UnitHasLFGDeserter(unit) return true end

function UnitHasLFGRandomCooldown(unit) return true end

function UnitHasRelicSlot(unit) return true end

function UnitHealth(unit) return 0 end

function UnitHealthMax(unit) return 0 end

function UnitInParty(unit) return true end

function UnitInRaid(unit) return true end

function UnitInBattleground(unit) return true end

function UnitIsInMyGuild(unit) return true end

function UnitInRange(unit) return true end

function UnitIsAFK(unit) return true end

function UnitIsCharmed(unit) return true end

function UnitIsConnected(unit) return true end

function UnitIsCorpse(unit) return true end

function UnitIsDead(unit) return true end

function UnitIsDeadOrGhost(unit) return true end

function UnitIsDND(unit) return true end

function UnitIsEnemy(unit) return true end

function UnitIsFeignDeath(unit) return true end

function UnitIsFriend(unit) return true end

function UnitIsGhost(unit) return true end

function UnitIsPVP(unit) return true end

function UnitIsPVPFreeForAll(unit) return true end

function UnitIsPVPSanctuary(unit) return true end

function UnitIsPartyLeader(unit) return true end

function UnitIsPlayer(unit) return true end

function UnitIsPossessed(unit) return true end

function UnitIsRaidOfficer(unit) return true end

function UnitIsSameServer(unit) return true end

function UnitIsTapped(unit) return true end

function UnitIsTappedByPlayer(unit) return true end

function UnitIsTappedByAllThreatList(unit) return true end

function UnitIsTrivial(unit) return true end

function UnitIsUnit(unit1, unit2) return true end

function UnitIsVisible(unit) return true end

function UnitLevel(unit) return 0 end

function UnitMana(unit) return 0 end

function UnitManaMax(unit) return 0 end

function UnitName(unit) return "" end

function UnitOnTaxi(unit) return true end

function UnitPlayerControlled(unit) return true end

function UnitPlayerOrPetInParty(unit) return true end

function UnitPlayerOrPetInRaid(unit) return true end

function UnitPVPName(unit) return "" end

function UnitPVPRank(unit) return 0 end

function UnitPower(unit, powerType) return 0 end

function UnitPowerMax(unit, powerType) return 0 end

function UnitPowerType(unit, powerType) return 0 end

function UnitRace(unit) return "" end

function UnitRangedAttack(unit) end

function UnitRangedAttackPower(unit) return 0 end

function UnitRangedDamage(unit) return 0, 0 end

function UnitReaction(unit, otherUnit) return 0 end

function UnitResistance(unit, school) return 0 end

function UnitSelectionColor(unit) return 0, 0, 0, 0 end

function UnitSex(unit) return 0 end

function UnitStat(unit, index) return 0 end

function UnitThreatSituation(unit, mobUnit) return 0, "", 0, 0, 0 end

function UnitUsingVehicle(unit) return true end

function GetThreatStatusColor(status) return 0, 0, 0 end

function UnitXP(unit) return 0 end

function UnitXPMax(unit) return 0 end

function SetPortraitTexture(frame, texture) end

function SetPortraitToTexture(frame, texture) end

function tinsert(table, value) end
