local _,rematch = ...
local L = rematch.localization
local C = rematch.constants
rematch.settings = {}


Rematch5Settings = {} 

local defaults = {
    LockPosition = false, 
    CurrentLayout = C.DEFAULT_STANDALONE_LAYOUT, 
    StandaloneLayout = C.DEFAULT_STANDALONE_LAYOUT, 
    MaximizedLayout = C.DEFAULT_STANDALONE_LAYOUT, 
    JournalLayout = C.DEFAULT_JOURNAL_LAYOUT, 
    LastOpenLayout = C.DEFAULT_STANDALONE_LAYOUT, 
    LastOpenJournal = false, 
    PetSatchelIndex = 1, 
    UseTypeBar = false, 
    TypeBarTab = C.TYPEBAR_TAB_TYPE, 
    Filters = {}, 
    FavoriteFilters = {}, 
    HiddenPets = {}, 
    ScriptFilters = {}, 
    PetMarkers = {}, 
    PetMarkerNames = {}, 
    GroupOrder = {}, 
    ExpandedGroups = {}, 
    ExpandedTargets = {}, 
    SpecialSlots = {}, 
    LockNotesPosition = false, 
    NotesLeft = false, 
    NotesBottom = false, 
    NotesWidth = false, 
    NotesHeight = false, 
    PetNotes = {}, 
    LevelingQueue = {}, 
    DefaultPreferences = {}, 
    PreferencesPaused = false, 
    QueueActiveSort = false, 
    QueueSortOrder = C.QUEUE_SORT_ASC, 
    QueueSortInTeamsFirst = false, 
    QueueSortFavoritesFirst = false, 
    QueueSortRaresFirst = false, 
    QueueSortAlpha = false, 
    LastToastedPetID = false, 
    ExportIncludePreferences = false, 
    ExportIncludeNotes = false, 
    ImportConflictOverwrite = false, 
    LastSelectedGroup = "group:none", 
    MinimapButtonPosition = -162, 
    BarChartCategory = C.BARCHART_IN_JOURNAL, 
    ConvertedTeams = {}, 
    BackupCount = 0, 
    WasShownOnLogout = false, 
    RankWinsByPercent = false, 
    MinimizePetSummary = true, 
    DontDeleteOnCombine = false, 

    InteractOnTarget = C.INTERACT_NONE, 
    InteractOnSoftInteract = C.INTERACT_NONE, 
    InteractOnMouseover = C.INTERACT_NONE, 
    InteractAlways = false, 
    InteractAlwaysEvenLoaded = false, 
    InteractPreferUninjured = false, 
    InteractShowAfterLoad = false, 
    InteractOnlyWhenInjured = false, 

    Anchor = "BOTTOMRIGHT",
    PanelTabAnchor = "BOTTOMRIGHT",
    LockWindow = false, 
    StayForBattle = false, 
    StayOnLogout = false, 
    LockDrawer = false, 
    DontMinTabToggle = false, 
    PreferPetsTab = false, 
    LowerStrata = false, 
    CustomScale = false, 
    CustomScaleValue = 100, 
    ShowAfterBattle = false, 
    ShowAfterPVEOnly = false, 
    PreferMinimized = false, 

    CompactPetList = false, 
    CompactTeamList = false, 
    CompactTargetList = false, 
    CompactQueueList = false, 
    HideLevelBubbles = false, 
    HideRarityBorders = false, 
    ColorPetNames = true, 
    ColorTeamNames = true, 
    ColorTargetNames = true, 
    DisplayUniqueTotal = false, 
    ShowAbilityNumbers = false, 
    ShowAbilityNumbersLoaded = false, 

    HideTeamBadges = false, 
    HideLevelingBadges = false, 
    HideMarkerBadges = false, 
    HideTargetBadges = false, 
    HidePreferenceBadges = false, 
    HideNotesBadges = false, 

    CardBehavior = C.MOUSE_SPEED_NORMAL, 
    TooltipBehavior = C.MOUSE_SPEED_NORMAL, 
    CollapseOnEsc = false, 
    MousewheelSpeed = C.MOUSE_SPEED_NORMAL, 

    ReverseToolbar = false, 
    ToolbarDismiss = false, 
    SafariHatShine = false, 
    AlwaysUsePetSatchel = false, 

    UseDefaultJournal = false, 
    KeepCompanion = false, 
    UseMinimapButton = false, 
    NoSummonOnDblClick = false, 
    DisableShare = false, 

    StrongVsLevel = false, 
    ResetFilters = false, 
    ResetSortWithFilters = false, 
    ResetExceptSearch = false, 
    SortByNickname = false, 
    StickyNewPets = false, 
    HideNonBattlePets = false, 
    AllowHiddenPets = false, 
    DontSortByRelevance = false, 
    ExportSimplePetList = false, 

    BreedSource = false, 
    BreedFormat = C.BREED_FORMAT_LETTERS, 
    HideBreedsLists = false, 
    HideBreedsLoadouts = false, 
    LargerBreedText = false, 

    PetCardBackground = "Expansion", 
    PetCardFlipKey = "Alt", 
    PetCardCanPin = false, 
    PetCardNoMouseoverFlip = false, 
    PetCardBackground = "Expansion", 
    PetCardShowExpansionStat = false, 
    ShowSpeciesID = false, 
    PetCardCompactCollected = false, 
    PetCardHidePossibleBreeds = false, 
    PetCardAlwaysShowHPXPText = false, 
    PetCardAlwaysShowHPBar = false, 
    BoringLoreFont = false, 
    PetCardInBattle = false, 
    PetCardForLinks = false, 

    LoadHealthiest = false, 
    LoadHealthiestAny = false, 
    LoadHealthiestAfterBattle = false, 
    ShowNewGroupTab = false, 
    AlwaysTeamTabs = false, 
    NeverTeamTabs = false, 
    EchoTeamDrag = false, 
    EnableDrag = true, 
    ClickToDrag = false, 
    CombineGroupKey = "None", 
    ImportRememberOverride = false, 
    PrioritizeBreedOnImport = false, 

    RandomPetRules = C.RANDOM_RULES_NORMAL, 
    PickAggressiveCounters = false, 
    RandomAbilitiesToo = false, 
    WarnWhenRandomNot25 = false, 

    KeepNotesOnScreen = false, 
    NotesNoEsc = false, 
    ShowNotesOnLoad = false, 
    ShowNotesInBattle = false, 
    ShowNotesOnce = false, 
    NotesFont = "GameFontHighlight", 
    HideNotesButtonInBattle = false, 

    HideWinRecord = false, 
    AutoWinRecord = false, 
    AutoWinRecordPVPOnly = false, 
    AlternateWinRecord = false, 

    AbilityBackground = "Icon", 
    ShowAbilityID = false, 

    DontConfirmHidePets = false, 
    DontConfirmCaging = false, 
    DontConfirmDeleteTeams = false, 
    DontConfirmDeleteNotes = false, 
    DontConfirmFillQueue = false, 
    DontConfirmActiveSort = false, 
    DontConfirmRemoveQueue = false, 
    DontWarnMissing = false, 
    NoBackupReminder = false, 

    HideMenuHelp = false, 
    HideTooltips = false, 
    HideToolbarTooltips = false, 
    HideOptionTooltips = false, 
    HideTruncatedTooltips = false, 

    ShowLoadedTeamPreferences = false, 
    QueueSortByNameToo = false, 
    HidePetToast = false, 
    ShowFillQueueMore = false, 
    QueueSkipDead = false, 
    QueuePreferFullHP = false, 
    QueueDoubleClick = false, 
    QueueAutoLearn = false, 
    QueueAutoLearnOnly = false, 
    QueueAutoLearnRare = false, 
    QueueRandomWhenEmpty = false, 
    QueueRandomMaxLevel = false, 
    QueueAutoImport = true, 
}

local function getter(self,key)
    if Rematch5Settings[key]==nil then 
        if defaults[key] and type(defaults[key])=="table" then
            Rematch5Settings[key] = CopyTable(defaults[key])
        else
            Rematch5Settings[key] = defaults[key]
        end
    end
    return Rematch5Settings[key]
end

local function setter(self,key,value)
    Rematch5Settings[key] = value 
end

local copyOfDefaults
function rematch.settings:GetDefaults()
    if not copyOfDefaults then
        copyOfDefaults = CopyTable(defaults)
    end
    return copyOfDefaults
end

setmetatable(rematch.settings,{__index = getter, __newindex = setter})

rematch.events:Register(rematch.settings,"PLAYER_LOGIN",function(self)
    if rematch.settings.ResetFilters then 
        rematch.filters:ClearAll()
        if rematch.settings.ResetExceptSearch then 
            rematch.filters:SetSearch("")
        end
    end
end)
