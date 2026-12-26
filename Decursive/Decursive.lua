local addonName, T = ...;
if not T._FatalError then
StaticPopupDialogs["DECURSIVE_ERROR_FRAME"] = {
    text = "|cFFFF0000Decursive Error:|r\n%s",
    button1 = "OK",
    OnAccept = function()
        return false;
    end,
    timeout = 0,
    whileDead = 1,
    hideOnEscape = 1,
    showAlert = 1,
    preferredIndex = 3,
    };
T._FatalError = function (TheError) T._StaticPopupDialogsWasShown = true; StaticPopup_Show ("DECURSIVE_ERROR_FRAME", TheError); end
end
if not T._LoadedFiles or not T._LoadedFiles["Dcr_Raid.lua"] then
    if not DecursiveInstallCorrupted then T._FatalError("Decursive installation is corrupted! (Dcr_Raid.lua not loaded)"); end;
    DecursiveInstallCorrupted = true;
    return;
end
T._LoadedFiles["Decursive.lua"] = false;

local D = T.Dcr;

local L = D.L;
local LC = D.LC;
local DC = T._C;

local _G                = _G;
local pairs             = _G.pairs;
local ipairs            = _G.ipairs;
local type              = _G.type;
local table             = _G.table;
local t_sort            = _G.table.sort;
local t_wipe            = _G.table.wipe;
local UnitName          = _G.UnitName;
local UnitDebuff        = _G.UnitDebuff;
local UnitBuff          = _G.UnitBuff;
local UnitIsCharmed     = _G.UnitIsCharmed;
local UnitCanAttack     = _G.UnitCanAttack;
local UnitClass         = _G.UnitClass;
local UnitExists        = _G.UnitExists;
local GetNetStats       = _G.GetNetStats;
local canaccessvalue    = _G.canaccessvalue or function(_) return true; end
local _;

function D:Show_Cure_Order()
    self:Println("printing cure order:");
    for index, unit in ipairs(self.Status.Unit_Array) do
        self:Println( unit, " - ", self:MakePlayerName((self:UnitName(unit))) , " Index: ", index);
    end
end

function D:ShowHideLiveList(hide)

    if not D.DcrFullyInitialized then
        return;
    end

    if (hide==1 or (not hide and DcrLiveList:IsVisible())) then
        D.profile.HideLiveList = true;
        DcrLiveList:Hide();
        D:CancelDelayedCall("Dcr_LLupdate");
    else
        D.profile.HideLiveList = false;
        DcrLiveList:ClearAllPoints();
        DcrLiveList:SetPoint("TOPLEFT", "DecursiveMainBar", "BOTTOMLEFT");
        DcrLiveList:Show();

        D:ScheduleRepeatedCall("Dcr_LLupdate", D.LiveList.Update_Display, D.profile.ScanTime, D.LiveList);
    end

end

function D:HideBar(hide)

    if not D.DcrFullyInitialized then
        return;
    end

    if (hide==1 or (not hide and DecursiveMainBar:IsVisible())) then
        if (D.profile.LiveListTied) then
            D:ShowHideLiveList(1);
        end
        D.profile.BarHidden = true;
        DecursiveMainBar:Hide();
    else
        if (D.profile.LiveListTied) then
            D:ShowHideLiveList(0);
        end
        D.profile.BarHidden = false;
        DecursiveMainBar:Show();
    end

    if DecursiveMainBar:IsVisible() and DcrLiveList:IsVisible() then
        DcrLiveList:ClearAllPoints();
        DcrLiveList:SetPoint("TOPLEFT", "DecursiveMainBar", "BOTTOMLEFT");
    else
        D:ColorPrint(0.3, 0.5, 1, L["SHOW_MSG"]);
    end

    LibStub("AceConfigRegistry-3.0"):NotifyChange(D.name);
end

function D:ShowHidePriorityListUI()

    if not D.DcrFullyInitialized then
        return;
    end

    if (DecursivePriorityListFrame:IsVisible()) then
        DecursivePriorityListFrame:Hide();
    else
        DecursivePriorityListFrame:Show();
    end
end

function D:ShowHideSkipListUI()

    if not D.DcrFullyInitialized then
        return;
    end

    if (DecursiveSkipListFrame:IsVisible()) then
        DecursiveSkipListFrame:Hide();
    else
        DecursiveSkipListFrame:Show();
    end
end

function D:ShowHideButtons(UseCurrentValue)

    if not D.DcrFullyInitialized then
        return;
    end

    if not D.profile then
        return;
    end

    local DcrFrame = "DecursiveMainBar";
    local buttons = {
        DcrFrame .. "Priority",
        DcrFrame .. "Skip",
        DcrFrame .. "Hide",
    }

    local DCRframeObject = _G[DcrFrame];

    if (not UseCurrentValue) then
        D.profile.HideButtons = (not D.profile.HideButtons);
    end

    for _, ButtonName in pairs(buttons) do
        local Button = _G[ButtonName];

        if (D.profile.HideButtons) then
            Button:Hide();
            DCRframeObject.isLocked = 1;
        else
            Button:Show();
            DCRframeObject.isLocked = 0;
        end

    end

end

function D:ResetWindow()

    DecursiveMainBar:ClearAllPoints();
    DecursiveMainBar:SetPoint("CENTER", UIParent);
    DecursiveMainBar:Show();

    DcrLiveList:ClearAllPoints();
    DcrLiveList:SetPoint("TOPLEFT", DecursiveMainBar, "BOTTOMLEFT");
    DcrLiveList:Show();

    DecursivePriorityListFrame:ClearAllPoints();
    DecursivePriorityListFrame:SetPoint("CENTER", UIParent);

    DecursiveSkipListFrame:ClearAllPoints();
    DecursiveSkipListFrame:SetPoint("CENTER", UIParent);

    DecursivePopulateListFrame:ClearAllPoints();
    DecursivePopulateListFrame:SetPoint("CENTER", UIParent);

    D.MFContainer:ClearAllPoints();
    D.MFContainer:SetPoint("CENTER", UIParent, "CENTER", 0, 0);

    DecursiveAnchor:ClearAllPoints();
    DecursiveAnchor:SetPoint("TOP", UIErrorsFrame, "BOTTOM", 0, 0);

end

function D:PlaySound (UnitID, Caller)
    if self.profile.PlaySound and not self.Status.SoundPlayed then
        local Debuffs, IsCharmed = self:UnitCurableDebuffs(UnitID, true);
        if Debuffs[1] or IsCharmed then

            self:SafePlaySoundFile(self.profile.SoundFile);

            self.Status.SoundPlayed = true;

            if self.debug then
                self:Debug("Sound scheduled by", Caller);
            end

        end
    end
end

function D:PlaceLL ()
    local UIScale       = UIParent:GetEffectiveScale()
    local FrameScale    = DecursiveMainBar:GetEffectiveScale();
    local x, y = D.profile.MainBarX, D.profile.MainBarY;

    if x and y and (x + 10 > UIParent:GetWidth() * UIScale or x < 0 or (-1 * y + 10) > UIParent:GetHeight() * UIScale or y > 0) then
        x = false;
        T._FatalError("Decursive's bar position reset to default");
    end

    if (not x or not y) then
        x =    (UIParent:GetWidth()  * UIScale) / 2;
        y =  - (UIParent:GetHeight() * UIScale) / 8;

        D.profile.MainBarX = x;
        D.profile.MainBarY = y;
    end

    DecursiveMainBar:ClearAllPoints();
    DecursiveMainBar:SetPoint("TOPLEFT", UIParent, "TOPLEFT", x/FrameScale , y/FrameScale);
    DcrLiveList:ClearAllPoints();
    DcrLiveList:SetPoint("TOPLEFT", DecursiveMainBar, "BOTTOMLEFT");
end

function D:SaveLLPos ()
    if self.profile and DecursiveMainBar:IsVisible() then
        self.profile.MainBarX = DecursiveMainBar:GetEffectiveScale() * DecursiveMainBar:GetLeft();
        self.profile.MainBarY = DecursiveMainBar:GetEffectiveScale() * DecursiveMainBar:GetTop() - UIParent:GetHeight() * UIParent:GetEffectiveScale();

        if self.profile.MainBarX < 0 then
            self.profile.MainBarX = 0;
        end

        if self.profile.MainBarY > 0 then
            self.profile.MainBarY = 0;
        end

        D:Debug("LL pos Saved:", self.profile.MainBarX, self.profile.MainBarY);

    end
end

function D:SetLLScale (NewScale)

    D:SaveLLPos ();
    DecursiveMainBar:SetScale(NewScale);
    DcrLiveList:SetScale(NewScale);
    D:PlaceLL ();

end

do
   local iterator = 1;
   local DebuffHistHashTable = {};

   function D:Debuff_History_Add(DebuffName, DebuffType, spellID)
       if not (canaccessvalue(DebuffName) and canaccessvalue(DebuffType) and canaccessvalue(spellID)) then
          return
       end

       if type(spellID) ~= "number" or spellID <= 0 or not (DebuffName and DebuffType) then
           T._AddDebugText("Debuff_History_Add() bad usage, args:", DebuffName, DebuffType, spellID);
           return
       end

       if not DebuffHistHashTable[DebuffName] then

           if iterator > DC.DebuffHistoryLength then
               iterator = 1;
           end

           if D.DebuffHistory[iterator] and DebuffHistHashTable[D.DebuffHistory[iterator][1]] then
               DebuffHistHashTable[D.DebuffHistory[iterator][1]] = nil;
           end

           DebuffHistHashTable[DebuffName] = (DebuffType and DC.NameToTypes[DebuffType] or DC.NOTYPE);

           D.DebuffHistory[iterator] = {DebuffName, spellID};

           iterator = iterator + 1;

           if DC.RESTRICTED_AURAS then
               D:AddKnownSpellIDToSoundReg(spellID, DC.NameToTypes[DebuffType])

               D.db.global.t_SpellIDsSoundReg[spellID] = {["spellType"] = DC.NameToTypes[DebuffType], ["from"] = "history", ["enabled"] = true}
           end
       end

   end

   function D:Debuff_History_Get (Index, Colored)

       local HumanIndex = iterator - Index;

       if HumanIndex < 1 then
           HumanIndex = HumanIndex + DC.DebuffHistoryLength;
       end

       if not D.DebuffHistory[HumanIndex] then
           return "|cFF777777Empty|r", false;
       end

       if Colored then
           return D:ColorText(D.DebuffHistory[HumanIndex][1], D.profile.TypeColors[DebuffHistHashTable[D.DebuffHistory[HumanIndex][1]]]), D.DebuffHistory[HumanIndex][2], true;
       else
           return D.DebuffHistory[HumanIndex][1], D.DebuffHistory[HumanIndex][2], true;
       end
   end

end

do

    local D                 = D;
    local C_UnitAuras       = _G.C_UnitAuras

    local filter = nil

    local ShouldUnitAuraIndexBeSecret = _G.C_Secrets and C_Secrets.ShouldUnitAuraIndexBeSecret

    local UnitDebuff        = (not DC.RESTRICTED_AURAS and _G.UnitDebuff) or function (unitToken, i)

        if D:AurasRestricted() or ShouldUnitAuraIndexBeSecret and ShouldUnitAuraIndexBeSecret(unitToken, i, filter) then
            return nil
        end

        local auraData = C_UnitAuras.GetDebuffDataByIndex(unitToken, i, filter);

        if not auraData then
			return nil;
		end

        return auraData.name,
		auraData.icon,
		auraData.applications,
		auraData.dispelName,
		auraData.duration,
		auraData.expirationTime,
		nil,
		nil,
		nil,
		auraData.spellId,
        DC.RESTRICTED_AURAS and auraData.auraInstanceID or nil;
    end

    D.UnitDebuff = UnitDebuff

    local UnitIsCharmed     = _G.UnitIsCharmed;
    local UnitCanAttack     = _G.UnitCanAttack;
    local GetTime           = _G.GetTime;
    local GetSpellDescription = _G.C_Spell and _G.C_Spell.GetSpellDescription or _G.GetSpellDescription;
    local IsSpellDataCached    = _G.C_Spell.IsSpellDataCached
    local RequestLoadSpellData = _G.C_Spell.RequestLoadSpellData

    local UnTrustedUnitIDs = {
        ['mouseover'] = true,
        ['target'] = true,
    };

    local Name, Texture, Applications, TypeName, Duration, ExpirationTime, _, SpellID, secretMode, auraInstanceID;
    local function GetUnitDebuff  (Unit, i)
        if D.LiveList.TestItemDisplayed and UnitExists(Unit) then
            if i == 1 then
                Name, Texture, Applications, TypeName, Duration, ExpirationTime, SpellID = "Test item", "Interface\\AddOns\\Decursive\\iconON.tga", 2, DC.TypeNames[D.Status.ReversedCureOrder[1]], 70, (D.LiveList.TestItemDisplayed + 70), 0;
                return true;
            else
                i = i - 1;
            end
        end

        if D:AurasRestricted() then
            return false
        end

        Name, Texture, Applications, TypeName, Duration, ExpirationTime, _, _, _, SpellID, auraInstanceID = UnitDebuff (Unit, i);

        secretMode = not canaccessvalue(TypeName)

        if Name then
            return true;
        else
            return false;
        end
    end

    local DebuffUnitCache = {};

    local Type, i, StoredDebuffIndex, CharmFound, IsCharmed;

    local DcrC = T._C;

    local function checkSpellIDForBleed()
        if not SpellID or D.Status.t_CheckBleedDebuffsActiveIDs[SpellID] ~= nil
            or not D.db.global.BleedAutoDetection then
            return
        end

        if not IsSpellDataCached(SpellID) then
            RequestLoadSpellData(SpellID);

        elseif D.Status.P_BleedEffectsKeywords_noCase ~= false then
            if D:hasDescBleedEffectkeyword(D.spell_desc_cache[SpellID]) then
                D.Status.t_CheckBleedDebuffsActiveIDs[SpellID] = true;
                D.db.global.t_BleedEffectsIDCheck[SpellID] = true;

                if DC.RESTRICTED_AURAS then
                    D:AddKnownSpellIDToSoundReg(SpellID, DC.BLEED)
                end
            else
                D.Status.t_CheckBleedDebuffsActiveIDs[SpellID] = false;
            end

        end
    end

    function D:IsUnitCharmed(Unit)
        return not UnTrustedUnitIDs[Unit] and UnitCanAttack("player", Unit)
    end

    function D:GetUnitDebuffAll (Unit)

        if not DebuffUnitCache[Unit] then
            DebuffUnitCache[Unit] = {};
        end

        local ThisUnitDebuffs = DebuffUnitCache[Unit];

        i = 1;
        StoredDebuffIndex = 1;
        CharmFound = false;

        if D:IsUnitCharmed(Unit) then
            IsCharmed = true;
        else
            IsCharmed = false;
        end

        if self.LiveList.TestItemDisplayed and not UnTrustedUnitIDs[Unit] and (D.Status.ReversedCureOrder[1] == DC.CHARMED or D.Status.ReversedCureOrder[1] == DC.ENEMYMAGIC) then
            IsCharmed = true;
        end

        while true do
            if not GetUnitDebuff(Unit, i) then
                if not IsCharmed or CharmFound then
                    break;
                else
                    Name = "*Charm effect*";
                    Texture = "Interface\\AddOns\\Decursive\\iconON.tga";
                    ExpirationTime = false;
                    Duration = false;
                    Applications = 0;
                end
            end

            local isSpellIDScret = not canaccessvalue(SpellID)

            local s_color = auraInstanceID and (not D:AurasRestricted()) and C_UnitAuras.GetAuraDispelTypeColor(Unit, auraInstanceID, D.Status.dsCurve)

            if not secretMode then
                if TypeName and TypeName ~= "" then
                    Type = DC.NameToTypes[TypeName];
                elseif not isSpellIDScret and DC.IS_OMNI_DEBUFF[SpellID] then
                    TypeName = DC.TypeNames[self.Status.ReversedCureOrder[1]];
                    Type = DC.NameToTypes[TypeName]
                elseif not isSpellIDScret and self.Status.CuringSpells[DC.BLEED] then
                    checkSpellIDForBleed();
                    if D.Status.t_CheckBleedDebuffsActiveIDs[SpellID] then
                        Type = DC.NameToTypes["Bleed"]
                        TypeName = DC.TypeNames[DC.BLEED];
                    else
                        Type = false;
                    end
                else
                    Type = false;
                end
            elseif s_color then
                TypeName = DC.TypeNames[self.Status.ReversedCureOrder[1]];
                Type = DC.NameToTypes[TypeName]
            else
                Type = false;
            end

            if IsCharmed and (not CharmFound or Type == DC.MAGIC) then
                if (Type == DC.MAGIC and self.Status.CuringSpells[DC.ENEMYMAGIC]) then
                    Type = DC.ENEMYMAGIC;

                else
                    Type = DC.CHARMED;
                    TypeName = DC.TypeNames[DC.CHARMED];
                end
                CharmFound = true;
            end

            if Type then
                if (not ThisUnitDebuffs[StoredDebuffIndex]) then
                    ThisUnitDebuffs[StoredDebuffIndex] = {};
                end

                ThisUnitDebuffs[StoredDebuffIndex].Duration       = Duration;
                ThisUnitDebuffs[StoredDebuffIndex].ExpirationTime = ExpirationTime;
                ThisUnitDebuffs[StoredDebuffIndex].Texture        = Texture;
                ThisUnitDebuffs[StoredDebuffIndex].Applications   = Applications;
                ThisUnitDebuffs[StoredDebuffIndex].TypeName       = TypeName;
                ThisUnitDebuffs[StoredDebuffIndex].Type           = Type;
                ThisUnitDebuffs[StoredDebuffIndex].Name           = Name;
                ThisUnitDebuffs[StoredDebuffIndex].SpellID        = SpellID;
                ThisUnitDebuffs[StoredDebuffIndex].auraInstanceID = auraInstanceID;
                ThisUnitDebuffs[StoredDebuffIndex].secretMode     = secretMode;
                ThisUnitDebuffs[StoredDebuffIndex].s_color        = s_color;
                ThisUnitDebuffs[StoredDebuffIndex].index          = i;

                StoredDebuffIndex = StoredDebuffIndex + 1;

                if DC.RESTRICTED_AURAS and not secretMode and SpellID and SpellID > 0 then
                    D:Debuff_History_Add(Name, TypeName, SpellID);
                end
            end

            i = i + 1;

            if not isSpellIDScret and DC.IS_DEADLY_DEBUFF[SpellID] then
                StoredDebuffIndex = 1;
                break;
            end
        end

        while (ThisUnitDebuffs[StoredDebuffIndex]) do
            ThisUnitDebuffs[StoredDebuffIndex].Type = false;
            StoredDebuffIndex = StoredDebuffIndex + 1;
        end

        return ThisUnitDebuffs, IsCharmed;
    end
end

do
    local ManagedDebuffUnitCache = D.ManagedDebuffUnitCache;

    local continue_;
    local D = D;
    local _;
    local CureOrder;
    local sorting = function (a, b)
        local aApps = canaccessvalue(a.Applications) and a.Applications or 0
        local bApps = canaccessvalue(b.Applications) and b.Applications or 0
        return CureOrder[a.Type] * 10000 - aApps < CureOrder[b.Type] * 10000 - bApps
    end

    local NotRaidOrParty = {
        ["player"]      = true,
        ["target"]      = true,
        ["focus"]       = true,
        ["mouseover"]   = true,
    };

    local HostileHolders = {
        ["target"]      = true,
        ["focus"]       = true,
        ["mouseover"]   = true,
    };

    local function UnitFilteringTest(unit, filterValue)

        if not filterValue then
            return nil;
        end

        if filterValue==1 and unit ~= 'player' then
            return true;
        elseif filterValue==2 and NotRaidOrParty[unit] then
            return true;
        end

    end

    D.UnitFilteringTest = UnitFilteringTest;

    function D:UnitCurableDebuffs (Unit, JustOne)

        if not Unit then
            D:AddDebugText("No unit supplied to UnitCurableDebuffs()");
            return DC.EMPTY_TABLE, false;
        end

        CureOrder = D:GetCureOrderTable();

        if not ManagedDebuffUnitCache[Unit] then
            ManagedDebuffUnitCache[Unit] = {};
        end

        local ManagedDebuffs = ManagedDebuffUnitCache[Unit];

        if ManagedDebuffs[1] then
            t_wipe(ManagedDebuffs);
        end

        local AllUnitDebuffs, IsCharmed = self:GetUnitDebuffAll(Unit);

        local Spells    = self.Status.CuringSpells;

        for _, Debuff in ipairs(AllUnitDebuffs) do

            continue_ = true;

            if not Debuff.Type then
                continue_ = false;
                break
            end

            local nameAccessible = canaccessvalue(Debuff.Name)

            if UnitFilteringTest(Unit, self.Status.UnitFilteringTypes[Debuff.Type]) then
                continue_ = false;
            end

            if nameAccessible and self.profile.DebuffsToIgnore[Debuff.Name] then
                break;
            end

            if nameAccessible and self.profile.BuffDebuff[Debuff.Name] then
                continue_ = false;
            end

            if self.Status.Combat or nameAccessible and self.profile.DebuffAlwaysSkipList[Debuff.Name] then
                local _, EnUClass = UnitClass(Unit);
                if canaccessvalue(EnUClass) and self.profile.skipByClass[EnUClass] then
                    if  nameAccessible and self.profile.skipByClass[EnUClass][Debuff.Name] then

                        if not self.profile.DebuffAlwaysSkipList[Debuff.Name] then
                            self:AddDelayedFunctionCall("ReScan"..Unit, D.MicroUnitF.UpdateMUFUnit, D.MicroUnitF, Unit);
                        end

                        D:Debug("UnitCurableDebuffs(): %s is configured to be skipped", Debuff.Name);
                        continue_ = false;
                    end
                end
            end

            if continue_ then

                if Spells[Debuff.Type] and CureOrder[Debuff.Type] then

                    if Spells[Debuff.Type] then

                        ManagedDebuffs[#ManagedDebuffs + 1] = Debuff;

                        if JustOne then
                            break;
                        end
                    end
                end
            end
        end

        if ManagedDebuffs[1] then

            if #ManagedDebuffs > 1 then
                t_sort(ManagedDebuffs, sorting);
            end

            if not D.UnitDebuffed[Unit] then
                D.UnitDebuffed[Unit] = true;
                D.ForLLDebuffedUnitsNum = D.ForLLDebuffedUnitsNum + 1;
            end

        else
            if D.UnitDebuffed[Unit] then
                D.UnitDebuffed[Unit] = false;
                D.ForLLDebuffedUnitsNum = D.ForLLDebuffedUnitsNum - 1;
            end
            return DC.EMPTY_TABLE, false;
        end

        return ManagedDebuffs, IsCharmed;

    end

    local GetTime               = _G.GetTime;
    local Debuffs               = DC.EMPTY_TABLE; local IsCharmed = false; local Unit; local MUF; local IsDebuffed = false; local IsMUFDebuffed = false; local CheckStealth = false;
    local NoScanStatuses        = false;
    local band                  = _G.bit.band;
    function D:ScanEveryBody()

        if not NoScanStatuses then
            NoScanStatuses = {[DC.ABSENT] = true, [DC.FAR] = true, [DC.BLACKLISTED] = true};
        end

        local UnitArray = self.Status.Unit_Array; local i = 1;
        local CheckStealth = self.profile.Show_Stealthed_Status;

        while UnitArray[i] do
            Unit = UnitArray[i];
            MUF = self.MicroUnitF.UnitToMUF[Unit];

            if MUF and not NoScanStatuses[MUF.UnitStatus] then
                IsMUFDebuffed = MUF.Debuffs[1] and true or band(MUF.UnitStatus, DC.CHARMED_STATUS) == DC.CHARMED_STATUS;
                local MUFDebuffName = MUF.Debuffs[1] and MUF.Debuffs[1].Name

                Debuffs, IsCharmed = self:UnitCurableDebuffs(Unit, true);

                if CheckStealth then
                    self.Stealthed_Units[Unit] = self:CheckUnitStealth(Unit);
                end

                IsDebuffed = (Debuffs[1] and true) or IsCharmed;
                if (IsDebuffed ~= IsMUFDebuffed) and not D:DelayedCallExixts("Dcr_Update" .. Unit) then

                    if IsDebuffed then
                        self.Status.delayedDebuffOccurences = self.Status.delayedDebuffOccurences + 1;
                        self.db.global.delayedDebuffOccurences = self.db.global.delayedDebuffOccurences + 1;
                    else
                        self.Status.delayedUnDebuffOccurences = self.Status.delayedUnDebuffOccurences + 1;
                        self.db.global.delayedUnDebuffOccurences = self.db.global.delayedUnDebuffOccurences + 1;
                    end

                    if (not DC.RESTRICTED_AURAS) and (not self.Status.delayedDebuffReportDisabled) and self.db.global.MFScanEverybodyReport then
                        if IsDebuffed then
                            self:AddDebugText("delayed debuff found by scaneveryone (you can disable this error by unchecking the `Periodic scan debug reporting` option in the MUFs performance options - see Decursive 2.7.16 release notes)", Unit, Debuffs[1].Name);
                        else
                            self:AddDebugText("delayed UNdebuff found by scaneveryone (you can disable this error by unchecking the `Periodic scan debug reporting` option in the MUFs performance options - see Decursive 2.7.16 release notes)", Unit, MUFDebuffName, IsDebuffed, IsMUFDebuffed, MUF.UnitStatus);
                        end
                    else
                        self:Debug("delayed buff found but no-report is set")
                    end

                    self.MicroUnitF:UpdateMUFUnit(Unit, true);

                end
            end

            i = i + 1;
        end
        self.Status.delayedDebuffReportDisabled = false;

    end

    function D:tests()

        local test = "test1";
        local start = GetTime();
        local strings = {"string1", "string2", "strring3"};
        local teststring = "unitraid5"
        for i =1, 1000000 do
            teststring = strings[i%3 + 1];
            test = "test_"..teststring;
        end
        D:Debug("pass (\"\".. completed in:", GetTime() - start, test);

        start = GetTime();
        for i =1, 1000000 do
            local t = strings[i%3 + 1];
            test = ("test_%s"):format(teststring);
        end
        D:Debug("pass format completed in:", GetTime() - start, test);

    end

end

do
    local G_UnitBuff = _G.UnitBuff;
    local GetAuraDataBySpellName = C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName or nil;
    local buffName;
    local GetCVarBool = _G.GetCVarBool

    local function UnitBuff(unit, BuffNameToCheck)

        local restricted = D:AurasRestricted()
        if not restricted and GetAuraDataBySpellName and GetAuraDataBySpellName(unit, BuffNameToCheck) then

            return GetAuraDataBySpellName(unit, BuffNameToCheck).auraInstanceID
        elseif not restricted and not GetAuraDataBySpellName then

            for i = 1, 40 do
                buffName = G_UnitBuff(unit, i)
                if not buffName then
                    return false
                else
                    if BuffNameToCheck == buffName then
                        return (G_UnitBuff(unit, i)) and true or false
                    end
                end
            end
        end

        return false
    end

    function D:CheckUnitForBuffs(unit, BuffNamesToCheck)

        if DC.RESTRICTED_AURAS then
            D:Debug("12.1: CheckUnitForBuffs was called!", debugstack(2))
            return false
        end

        if type(BuffNamesToCheck) == "string" then

            return UnitBuff(unit, BuffNamesToCheck)

        else
            for buff in pairs(BuffNamesToCheck) do

                return UnitBuff(unit, buff)

            end
        end

        return false;
    end
end

function D:CheckUnitStealth(unit)
    if not DC.RESTRICTED_AURAS then
        return self:CheckUnitForBuffs(unit, DC.IS_STEALTH_BUFF)
    else
        return false
    end
end

T._LoadedFiles["Decursive.lua"] = "2.9.0-RC6";
