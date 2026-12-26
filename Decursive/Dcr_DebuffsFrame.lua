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

if not T._LoadedFiles or not T._LoadedFiles["Dcr_lists.xml"] or not T._LoadedFiles["Dcr_lists.lua"] then
    if not DecursiveInstallCorrupted then T._FatalError("Decursive installation is corrupted! (Dcr_lists.xml or Dcr_lists.lua not loaded)"); end;
    DecursiveInstallCorrupted = true;
    return;
end
T._LoadedFiles["Dcr_DebuffsFrame.lua"] = false;

local D   = T.Dcr;

local L     = D.L;
local LC    = D.LC;
local DC    = T._C;

local _G                = _G;
local setmetatable      = _G.setmetatable;
local unpack            = _G.unpack;
local select            = _G.select;
local pairs             = _G.pairs;
local ipairs            = _G.ipairs;
local bit               = _G.bit;
local GetTime           = _G.GetTime;
local IsControlKeyDown  = _G.IsControlKeyDown;
local IsAltKeyDown      = _G.IsAltKeyDown;
local IsShiftKeyDown    = _G.IsShiftKeyDown;
local floor             = _G.math.floor;
local table             = _G.table;
local t_insert          = _G.table.insert;
local UnitExists        = _G.UnitExists;
local UnitClass         = _G.UnitClass;
local fmod              = _G.math.fmod;
local UnitIsUnit        = _G.UnitIsUnit;
local InCombatLockdown  = _G.InCombatLockdown;
local GetRaidTargetIndex= _G.GetRaidTargetIndex;
local CreateFrame       = _G.CreateFrame;
local canaccessvalue    = _G.canaccessvalue or function(_) return true; end

D.MicroUnitF = {};
local MicroUnitF = D.MicroUnitF;
MicroUnitF.prototype = {};
MicroUnitF.metatable ={ __index = MicroUnitF.prototype };

function MicroUnitF:new(...)
    local instance = setmetatable({}, self.metatable);
    instance:init(...);
    return instance;
end

MicroUnitF.ExistingPerUNIT          = {};
MicroUnitF.UnitToMUF                = {};
MicroUnitF.Number                   = 0;
MicroUnitF.UnitShown                = 0;
MicroUnitF.UnitsDebuffedInRange     = 0;
MicroUnitF.DraggingHandle           = false;
D.ForLLDebuffedUnitsNum             = 0;

local NORMAL                = DC.NORMAL;
local ABSENT                = DC.ABSENT;
local FAR                   = DC.FAR;
local STEALTHED             = DC.STEALTHED;
local BLACKLISTED           = DC.BLACKLISTED;
local AFFLICTED             = DC.AFFLICTED;
local AFFLICTED_NIR         = DC.AFFLICTED_NIR;
local CHARMED_STATUS        = DC.CHARMED_STATUS;
local AFFLICTED_AND_CHARMED = DC.AFFLICTED_AND_CHARMED;
local EMPTY_TABLE           = DC.EMPTY_TABLE;

local MF_colors = { };

DC.MouseButtonsReadable = {
    ["*%s1"]        =   L["HLP_LEFTCLICK"],
    ["*%s2"]        =   L["HLP_RIGHTCLICK"],
    ["*%s3"]        =   L["HLP_MIDDLECLICK"],
    ["*%s4"]        =   L["HLP_MOUSE4"],
    ["*%s5"]        =   L["HLP_MOUSE5"],
    ["ctrl-%s1"]    =   L["CTRL"]  .. "-" .. L["HLP_LEFTCLICK"],
    ["ctrl-%s2"]    =   L["CTRL"]  .. "-" .. L["HLP_RIGHTCLICK"],
    ["ctrl-%s3"]    =   L["CTRL"]  .. "-" .. L["HLP_MIDDLECLICK"],
    ["ctrl-%s4"]    =   L["CTRL"]  .. "-" .. L["HLP_MOUSE4"],
    ["ctrl-%s5"]    =   L["CTRL"]  .. "-" .. L["HLP_MOUSE5"],
    ["shift-%s1"]   =   L["SHIFT"] .. "-" .. L["HLP_LEFTCLICK"],
    ["shift-%s2"]   =   L["SHIFT"] .. "-" .. L["HLP_RIGHTCLICK"],
    ["shift-%s3"]   =   L["SHIFT"] .. "-" .. L["HLP_MIDDLECLICK"],
    ["shift-%s4"]   =   L["SHIFT"] .. "-" .. L["HLP_MOUSE4"],
    ["shift-%s5"]   =   L["SHIFT"] .. "-" .. L["HLP_MOUSE5"],
    ["alt-%s1"]     =   L["ALT"]   .. "-" .. L["HLP_LEFTCLICK"],
    ["alt-%s2"]     =   L["ALT"]   .. "-" .. L["HLP_RIGHTCLICK"],
    ["alt-%s3"]     =   L["ALT"]   .. "-" .. L["HLP_MIDDLECLICK"],
    ["alt-%s4"]     =   L["ALT"]   .. "-" .. L["HLP_MOUSE4"],
    ["alt-%s5"]     =   L["ALT"]   .. "-" .. L["HLP_MOUSE5"],
};

local AvailableModifier = {
    "shift","ctrl","alt",
}

function MicroUnitF:Show()
    D.MFContainer:SetScale(D.profile.DebuffsFrameElemScale);
    self:Place ();
    D.MFContainer:Show();
    D.profile.ShowDebuffsFrame = true;
    self:ResetAllPositions();
end

function MicroUnitF:RegisterMUFcolors ()
    D:tcopy(MF_colors, D.profile.MF_colors);
end

function MicroUnitF:GetFarthestVerticalMUF()

    if D.profile.DebuffsFrameVerticalDisplay then

        if self.UnitShown > D.profile.DebuffsFramePerline then
            return D.profile.DebuffsFramePerline;
        else
            return self.UnitShown;
        end

    else

        if self.UnitShown > D.profile.DebuffsFramePerline then
            return floor( self.UnitShown / D.profile.DebuffsFramePerline ) * D.profile.DebuffsFramePerline
            + ((self.UnitShown % D.profile.DebuffsFramePerline ~= 0) and 1 or - D.profile.DebuffsFramePerline + 1);
        else
            return 1;
        end

    end

end

function MicroUnitF:ToString()
    return "Decursive Micro Unit Frame Object";
end

function MicroUnitF:Create(Unit, ID)

    if InCombatLockdown() then
        D:AddDelayedFunctionCall (
        "Create"..Unit, self.Create,
        Unit, ID);
        return false;
    end

    if self.ExistingPerUNIT[Unit] then
        return false;
    end

    self.ExistingPerUNIT[Unit] = self:new(D.MFContainer, Unit, self.Number + 1, ID);

    self.Number = self.Number + 1;

    return self.ExistingPerUNIT[Unit];
end

function MicroUnitF:MFUsableNumber ()
    return ((self.MaxUnit > D.Status.UnitNum) and D.Status.UnitNum or self.MaxUnit);
end

function MicroUnitF:ResetAllPositions ()

    D:ScheduleDelayedCall("Dcr_MicroUnitF_ResetAllPositions", function()

        if InCombatLockdown() then
            D:AddDelayedFunctionCall (
            "ResetAllPositions", self.ResetAllPositions,
            self);
            return false;
        end

        if self:MFsDisplay_Update () == false then
            D:Debug("ResetAllPositions(): |cFFFFAA33We are not ready, let's call ourself back later...|r");
            self:ResetAllPositions();
            return false;
        end

        local Unit_Array = D.Status.Unit_Array;

        D:Debug("Resetting all MF position", 'perRow:', D.profile.DebuffsFramePerline, '#Unit_Array:', #Unit_Array);

        for i=1, #Unit_Array do
            local MF = self.ExistingPerUNIT[ Unit_Array[i] ]

            if MF then
                MF.Frame:SetPoint(unpack(self:GetMUFAnchor(i)));
            end
        end

        self:Place();
        return true;

    end, 0.5);

end

do
    local Anchor = { "BOTTOMLEFT", 0, 0, "BOTTOMLEFT" };
    function MicroUnitF:GetMUFAnchor (ID)

        local RowNum, NumOnRow

        if not D.profile.DebuffsFrameVerticalDisplay then
            RowNum =   floor( (ID - 1) / D.profile.DebuffsFramePerline);
            NumOnRow = fmod( (ID - 1), D.profile.DebuffsFramePerline);
        else
            RowNum =   fmod(  (ID - 1),  D.profile.DebuffsFramePerline );
            NumOnRow = floor( (ID - 1) / D.profile.DebuffsFramePerline );
        end

        local x = NumOnRow * (DC.MFSIZE + D.profile.DebuffsFrameXSpacing);
        local y = (D.profile.DebuffsFrameGrowToTop and 1 or -1) * RowNum * (D.profile.DebuffsFrameYSpacing + DC.MFSIZE);

        Anchor[2] = x; Anchor[3] = y;

        return Anchor;
    end

    function MicroUnitF:GetHelperAnchor (atBottom, withScale)
        local scale = withScale and self.Frame:GetEffectiveScale() / UIParent:GetEffectiveScale() or 1

        if atBottom then
            self:GetMUFAnchor(D.profile.DebuffsFrameGrowToTop and 1 or self:GetFarthestVerticalMUF());
            Anchor[3] = Anchor[3] - (D.profile.DebuffsFrameYSpacing + DC.MFSIZE);

            return "TOPLEFT", self.Frame, Anchor[2], Anchor[3] * scale, "BOTTOMLEFT";
        else
            self:GetMUFAnchor(D.profile.DebuffsFrameGrowToTop and self:GetFarthestVerticalMUF() or 1);
            Anchor[3] = Anchor[3] + (D.profile.DebuffsFrameYSpacing + DC.MFSIZE);

            return "BOTTOMLEFT", self.Frame, Anchor[2], Anchor[3] * scale, "BOTTOMLEFT";
        end

    end

end

function MicroUnitF:Delayed_MFsDisplay_Update ()
    if D.profile.ShowDebuffsFrame then
        D:ScheduleDelayedCall("Dcr_Delayed_MFsDisplay_Update", self.MFsDisplay_Update, 1.5, self);
    end
end

function MicroUnitF:MFsDisplay_Update ()

    if (not D.profile.ShowDebuffsFrame) then
        return;
    end

    if InCombatLockdown() then
        D:AddDelayedFunctionCall (
        "UpdateMicroUnitFrameDisplay", self.MFsDisplay_Update,
        self);
        return false;
    end

    D:GetUnitArray();

    local NumToShow = self:MFUsableNumber();

    if (self.Number < NumToShow) then
        self:Delayed_MFsDisplay_Update ();
        return false;
    end

    local MF = false;
    local i = 1;
    local Old_UnitShown = self.UnitShown;

    D:Debug("Update required: NumToShow = ", NumToShow);

    local Unit_Array_UnitToGUID = D.Status.Unit_Array_UnitToGUID;
    local Unit_Array            = D.Status.Unit_Array;

    local Updated = 0;
    for i, Unit in ipairs(Unit_Array) do

        MF = self.ExistingPerUNIT[Unit];
        if MF then
            MF.ID = i;

            if not MF.Shown and i <= NumToShow then

                MF.Shown = true;
                self.UnitShown = self.UnitShown + 1;
                MF.ToPlace = true;
                Updated = Updated + 1;

                D:ScheduleDelayedCall("Dcr_Update"..MF.CurrUnit, MF.UpdateWithCS, D.db.global.DebuffsFrameRefreshRate * (0.9 + Updated / D.db.global.DebuffsFramePerUPdate), MF);
            end
        else
            self:Delayed_MFsDisplay_Update ();
        end

    end

    if self.UnitShown > NumToShow then

        for Unit, MF in  pairs(self.ExistingPerUNIT) do

            if MF.Shown and (not Unit_Array_UnitToGUID[Unit] or MF.ID > NumToShow ) then

                if D.UnitDebuffed[MF.CurrUnit] then
                    D.UnitDebuffed[MF.CurrUnit] = false;
                    D.ForLLDebuffedUnitsNum = D.ForLLDebuffedUnitsNum - 1;
                end

                MF.Debuffs                      = EMPTY_TABLE;
                MF.Debuff1Prio                  = false;
                MF.PrevDebuff1Prio              = false;
                D.Stealthed_Units[MF.CurrUnit]  = false;

                MF.Shown = false;
                self.UnitShown = self.UnitShown - 1;
                Updated = Updated + 1;
                D:ScheduleDelayedCall("Dcr_Update"..MF.CurrUnit, MF.Update, D.db.global.DebuffsFrameRefreshRate * (0.9 + Updated / D.db.global.DebuffsFramePerUPdate), MF);
                MF.Frame:Hide();
            end

        end
    end

    if self.UnitShown > 0 and Old_UnitShown ~= self.UnitShown then
        MicroUnitF:Place();
    end

    return true;
end

function MicroUnitF:Delayed_Force_FullUpdate ()
    if (D.profile.ShowDebuffsFrame) then
        D:ScheduleDelayedCall("Dcr_Force_FullUpdate", self.Force_FullUpdate, 0.3, self);
    end
end

function MicroUnitF:Force_FullUpdate ()
    if (not D.profile.ShowDebuffsFrame) then
        return false;
    end

    if InCombatLockdown() then
        D:AddDelayedFunctionCall (
        "Force_FullUpdate", self.Force_FullUpdate,
        self);
        return false;
    end

    D.Status.SpellsChanged = GetTime();

    D.MicroUnitF.UnitsDebuffedInRange = 0;
    local i = 1;
    for Unit, MF in  pairs(self.ExistingPerUNIT) do

            MF.UnitStatus = 0;

        MF.CenterFontString:SetTextColor(unpack(MF_colors["COLORCHRONOS"]));

        MF.InnerTexture:SetColorTexture(unpack(MF_colors[CHARMED_STATUS]));

        D:ScheduleDelayedCall("Dcr_Update"..MF.CurrUnit, MF.UpdateWithCS, D.db.global.DebuffsFrameRefreshRate * (0.9 + i / D.db.global.DebuffsFramePerUPdate), MF);
        i = i + 1;
    end

    return true
end

do
    local UIScale = 0;
    local FrameScale = 0;

    local function TestMUFCorner(x, y, margin)

        if not (x < 0 or x + margin > DC.ScreenWidth) then
            x = nil;
        end

        if not (y < 0 or y + margin > DC.ScreenHeight) then
            y = nil;
        end

        return x, y;
    end

    function MicroUnitF.prototype:IsOnScreen(xDelta, yDelta)

        local left, bottom, width, height = self.Frame:GetRect();

        return TestMUFCorner(left * FrameScale - xDelta, bottom * FrameScale - yDelta, width * FrameScale);

    end

    function MicroUnitF:Place ()

        if self.UnitShown == 0 or self.DraggingHandle then return end

        if InCombatLockdown() then
            D:AddDelayedFunctionCall (
            "MicroUnitFPlace", self.Place,
            self);
            return false;
        end

        local UIParent = UIParent;

        UIScale       = UIParent:GetEffectiveScale()
        FrameScale    = self.Frame:GetEffectiveScale();

        DC.ScreenWidth  = UIParent:GetWidth() * UIScale;
        DC.ScreenHeight = UIParent:GetHeight() * UIScale;

        local saved_x, saved_y = D.profile.DebuffsFrameContainer_x, D.profile.DebuffsFrameContainer_y;
        local current_x, current_y = self.Frame:GetRect();
        current_x = current_x * FrameScale;
        current_y = current_y * FrameScale;

        if (not saved_x or not saved_y) then
            saved_x =    (UIParent:GetWidth() * UIScale) - (UIParent:GetWidth() * UIScale) / 4;
            saved_y =    (UIParent:GetHeight() * UIScale) - (UIParent:GetWidth() * UIScale) / 5;

            D.profile.DebuffsFrameContainer_x = saved_x;
            D.profile.DebuffsFrameContainer_y = saved_y;
        end

        local Handle_x_offset = 0;
        local Handle_y_offset = 0;
        local StickToRightOffest = 0;

        local Unit_Array = D.Status.Unit_Array;
        local x_out_arrays = {};
        local y_out_arrays = {};

        if D.profile.DebuffsFrameStickToRight then
            local FirstLineNum = 0;
            if not D.profile.DebuffsFrameVerticalDisplay then
                if self.UnitShown > D.profile.DebuffsFramePerline then
                    FirstLineNum = D.profile.DebuffsFramePerline;
                else FirstLineNum = self.UnitShown; end
            else
                if self.UnitShown > D.profile.DebuffsFramePerline then
                    FirstLineNum = floor( (self.UnitShown ) /  D.profile.DebuffsFramePerline ) + ((self.UnitShown % D.profile.DebuffsFramePerline ~= 0) and 1 or 0);
                else FirstLineNum = 1; end
            end

            StickToRightOffest = FrameScale * (FirstLineNum * (DC.MFSIZE + D.profile.DebuffsFrameXSpacing) - D.profile.DebuffsFrameXSpacing );
        end

        for i=1, self.UnitShown do
            local MF = self.ExistingPerUNIT[ Unit_Array[i] ];

            if MF then
                x_out_arrays[#x_out_arrays + 1], y_out_arrays[#y_out_arrays + 1] = MF:IsOnScreen(current_x - saved_x + StickToRightOffest, current_y - saved_y)
            end
        end

        if #x_out_arrays then table.sort(x_out_arrays) end
        if #y_out_arrays then table.sort(y_out_arrays) end

        if (x_out_arrays[1] and x_out_arrays[1] < 0 and  (x_out_arrays[#x_out_arrays] > DC.ScreenWidth))
            or (y_out_arrays[1] and y_out_arrays[1] < 0 and  (y_out_arrays[#y_out_arrays] > DC.ScreenHeight)) then
            D:Print(D:ColorText("WARNING: Your Micro-Unit-Frames' window is too big to fit entirely on your screen, you should change MUFs display settings (scale and/or disposition)! (Type /Decursive)", "FFFF0000"));
        end

        if x_out_arrays[1] then
            if x_out_arrays[1] < 0 then
                Handle_x_offset = -  x_out_arrays[1];
            else
                Handle_x_offset = - (x_out_arrays[#x_out_arrays] + DC.MFSIZE * FrameScale - DC.ScreenWidth)
            end
        end

        if y_out_arrays[1] then
            if y_out_arrays[1] < 0 then
                Handle_y_offset = -  y_out_arrays[1];
            else
                Handle_y_offset = - (y_out_arrays[#y_out_arrays] + DC.MFSIZE * FrameScale - DC.ScreenHeight)
            end
        end

        saved_x = saved_x + Handle_x_offset - StickToRightOffest;
        saved_y = saved_y + Handle_y_offset;

        self.Frame:ClearAllPoints();
        self.Frame:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", saved_x/FrameScale , saved_y/FrameScale);
        D:Debug("MUF Window position set");

        D.MFContainerHandle:ClearAllPoints();
        D.MFContainerHandle:SetPoint(self:GetHelperAnchor());

        if floor(D.MFContainerHandle:GetTop() * FrameScale + 0.5) == floor(UIParent:GetTop() * UIScale + 0.5) then

            D.MFContainerHandle:ClearAllPoints();
            D.MFContainerHandle:SetPoint(self:GetHelperAnchor(true));

            D:Debug("|cff00ff00Handle moved|r");

        end

        return true

    end

    function MicroUnitF:SavePos ()

        if self.UnitShown == 0 then return end

        if self.Frame:IsVisible() then
            D.profile.DebuffsFrameContainer_x = self.Frame:GetEffectiveScale() * self.Frame:GetLeft();
            D.profile.DebuffsFrameContainer_y = self.Frame:GetEffectiveScale() * self.Frame:GetBottom();
            D:Debug("MUF pos:", D.profile.DebuffsFrameContainer_x, D.profile.DebuffsFrameContainer_y);

            if D.profile.DebuffsFrameStickToRight then

                local FirstLineNum;

                if not D.profile.DebuffsFrameVerticalDisplay then
                    if self.UnitShown > D.profile.DebuffsFramePerline then
                        FirstLineNum = D.profile.DebuffsFramePerline;
                    else
                        FirstLineNum = self.UnitShown;
                    end
                else
                    if self.UnitShown > D.profile.DebuffsFramePerline then
                        FirstLineNum = floor( self.UnitShown / D.profile.DebuffsFramePerline ) + ((self.UnitShown % D.profile.DebuffsFramePerline ~= 0) and 1 or 0);
                    else
                        FirstLineNum = 1;
                    end
                end

                D.profile.DebuffsFrameContainer_x = D.profile.DebuffsFrameContainer_x + self.Frame:GetEffectiveScale() * (FirstLineNum * (DC.MFSIZE + D.profile.DebuffsFrameXSpacing) - D.profile.DebuffsFrameXSpacing);
            end

            D:Debug("MUF pos saved:", D.profile.DebuffsFrameContainer_x, D.profile.DebuffsFrameContainer_y);
        end

    end
end

function MicroUnitF:SetScale (NewScale)

    self.Frame:SetScale(NewScale);
    self:Place ();

end

function MicroUnitF:UpdateMUFUnit(Unitid, CheckStealth, o_auraUpdateInfo)
    if not D.profile.ShowDebuffsFrame then
        return;
    end

    local unit = false;

    if (D.Status.Unit_Array_UnitToGUID[Unitid]) then
        unit = Unitid;
    else
        D:Debug("Unit", Unitid, "not in raid or party!" );
        return;
    end

    local MF = self.UnitToMUF[unit];

    if (MF and MF.Shown) then
        if (not D:DelayedCallExixts("Dcr_Update"..unit)) then
            D.DebuffUpdateRequest = D.DebuffUpdateRequest + 1;
            D:ScheduleDelayedCall("Dcr_Update"..unit
                , CheckStealth and MF.UpdateWithCS or MF.Update
                , D.db.global.DebuffsFrameRefreshRate * (0.9 + D.DebuffUpdateRequest / D.db.global.DebuffsFramePerUPdate)
                , MF
            );

            D:Debug("Update scheduled for, ", unit, MF.ID);

            return true;
        end
    else
        D:Debug("No MUF found for ", unit, Unitid);
    end
end

do
    local UnitGUID = _G.UnitGUID;
    local GetSpellInfo = _G.C_Spell and _G.C_Spell.GetSpellInfo or _G.GetSpellInfo;
    local GetSpellName = _G.C_Spell and _G.C_Spell.GetSpellName or function (spellId) return (GetSpellInfo(spellId)) end;
    local ttHelpLines = {};
    local TooltipUpdate = 0;
    local ttNumLine = 2
    D.temp_tt_taint_debug = 0

    local tip = CreateFrame("GameTooltip", "DcrSecretTooltip", UIParent, "SharedTooltipTemplate")
    tip:SetClampedToScreen(true)

    local tipRA = DC.RESTRICTED_AURAS and CreateFrame("GameTooltip", "DcrTopSecretTooltip", UIParent, "GameTooltipTemplate")

    if tipRA then
        tipRA:SetClampedToScreen(true)
    end

    local function ShowMUFToolTip(unit, status, debuffs)
        tip:SetOwner(D.MFContainer, "ANCHOR_NONE")

        local index = GetRaidTargetIndex(unit)

        local icon = index and string.format("|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_%d:0|t ", index) or ""

        local coloredUnitName = D:ColorTextNA((D:PetUnitName(unit, true)), ((UnitClass(unit)) and DC.HexClassColor[ D:SafeUnitClass2(unit) ] or "AAAAAA"))
        .. "  |cFF3F3F3F(".. unit .. ")|r"

        local playerLine = string.format("%s %s", icon or "", coloredUnitName)

        tip:AddLine(playerLine)
        tip:AddLine(status)

        if debuffs[1] then
            for _, Debuff in ipairs(debuffs) do
                local s_color = Debuff.s_color

                local colored = s_color and
                    s_color:WrapTextInColorCode(Debuff.Name)
                    or
                    D:ColorTextNA(Debuff.Name, D.profile.TypeColors[Debuff.Type])

                local appCount = s_color and Debuff.auraInstanceID and (not D:AurasRestricted()) and
                    C_StringUtil.WrapString(C_UnitAuras.GetAuraApplicationDisplayCount(unit, Debuff.auraInstanceID, 1), " (x", ")")
                    or
                    (Debuff.Applications > 0 and (" (x%s)"):format(Debuff.Applications) or "")

                tip:AddLine(colored .. appCount)
                ttNumLine = ttNumLine + 1
            end
        end

        tip:ClearAllPoints()
        tip:SetPoint(MicroUnitF:GetHelperAnchor(false, true))
        tip:Show()
        D.temp_tt_taint_debug = D.temp_tt_taint_debug + 1

        local wasAdjusted = false
        if tip:GetTop() and floor(tip:GetTop() + 40) >= floor(UIParent:GetTop()) then
            tip:ClearAllPoints();
            tip:SetPoint(MicroUnitF:GetHelperAnchor(true, true));
            wasAdjusted = true
        end

        if tipRA then
            tipRA:SetOwner(D.MFContainer, "ANCHOR_NONE")
            tipRA:ClearAllPoints()
            tipRA:SetUnitDebuff(unit, 1, "HARMFUL|RAID_PLAYER_DISPELLABLE")
            tipRA:SetPoint(not wasAdjusted and "BOTTOMLEFT" or "TOPLEFT", tip, not wasAdjusted and "BOTTOMRIGHT" or "TOPRIGHT", 3, 0)
            tipRA:Show()

            if tipRA:GetRight() and floor(tipRA:GetRight() + 40) >= floor(UIParent:GetRight()) then
                tipRA:ClearAllPoints();
                tipRA:SetPoint(not wasAdjusted and "BOTTOMRIGHT" or "TOPRIGHT", tip, not wasAdjusted and "BOTTOMLEFT" or "TOPLEFT", 3, 0)
            end
        end
    end

    function MicroUnitF:OnEnter(frame)
        D.Status.MouseOveringMUF = true;

        local MF = frame.Object;
        local Status;

        local Unit = MF.CurrUnit;
        local TooltipText = "";

        local unitguid = UnitGUID(Unit);

        if canaccessvalue(unitguid) and (unitguid ~= D.Status.Unit_Array_UnitToGUID[Unit] or Unit ~= D.Status.Unit_Array_GUIDToUnit[unitguid]) then

            if unitguid then
                D.Status.Unit_Array_UnitToGUID[Unit] = unitguid;
                D.Status.Unit_Array_GUIDToUnit[unitguid] = Unit;
            end

        end

        MF:Update(false, false, true);
        MF:SetClassBorder();

        if not Unit then
            return;
        end

        if MF.Debuffs[1] then
            for i, Debuff in ipairs(MF.Debuffs) do
                if Debuff.Type then
                    if canaccessvalue(Debuff.Name) and DC.IS_HARMFULL_DEBUFF[Debuff.Name] then
                        D:Println("|cFFFF0000 ==> %s !!|r (%s)", Debuff.Name, D:MakePlayerName((D:PetUnitName(      Unit, true    ))));
                        D:SafePlaySoundFile(DC.DeadlyDebuffAlert);
                    end
                end
            end
        end

        if D.profile.AfflictionTooltips then
            local StatusText = "";

            Status = bit.band(MF.UnitStatus,  bit.bnot(CHARMED_STATUS));

            if Status == NORMAL then
                local restricted = D:AurasRestricted() and "?" or ""

                StatusText = L["NORMAL"] .. restricted;

            elseif Status == ABSENT then
                StatusText = L["ABSENT"]:format(Unit);

            elseif Status == FAR then
                StatusText = L["TOOFAR"];

            elseif Status == BLACKLISTED then
                StatusText = L["BLACKLISTED"];

            elseif MF.Debuffs[1] and (Status == AFFLICTED or Status == AFFLICTED_NIR) then
                local DebuffType = MF.Debuffs[1].Type;
                if not MF.Debuffs[1].secretMode then
                    StatusText = L["AFFLICTEDBY"]:format(D:ColorTextNA(L[DC.TypeNames[DebuffType]:upper()], D.profile.TypeColors[DebuffType]) );
                else
                    StatusText = L["AFFLICTEDBY"]:format(MF.Debuffs[1].s_color:WrapTextInColorCode(MF.Debuffs[1].TypeName))
                end

            elseif Status == STEALTHED then
                StatusText = L["STEALTHED"];
            end

            ShowMUFToolTip(Unit, StatusText, MF.Debuffs)
        end

        if D.profile.DebuffsFrameShowHelp then
            if (D.Status.SpellsChanged ~= TooltipUpdate and not D.Status.Combat) then
                ttHelpLines = {};
                local MouseButtons = D.db.global.MouseButtons;

                for Spell, Prio in pairs(D.Status.CuringSpellsPrio) do
                    ttHelpLines[Prio] = {[D:ColorText(DC.MouseButtonsReadable[MouseButtons[Prio]], D:NumToHexColor(MF_colors[Prio]))] =

                    ("%s%s"):format(GetSpellName(Spell) or Spell, (D.Status.FoundSpells[Spell] and D.Status.FoundSpells[Spell][5]) and "|cFFFF0000*|r" or "")}
                end

                t_insert(ttHelpLines, {[DC.MouseButtonsReadable[MouseButtons[#MouseButtons - 1]]] = ("%s"):format(L["TARGETUNIT"])});
                t_insert(ttHelpLines, {[DC.MouseButtonsReadable[MouseButtons[#MouseButtons    ]]] = ("%s"):format(L["FOCUSUNIT"])});

                TooltipUpdate = D.Status.SpellsChanged;
            end

            D:DisplayLQTGameTooltip(ttHelpLines, frame)
        end

    end

    local function cleanAndHideToolTip()
        tip:ClearLines()
        for i=1, ttNumLine, 1 do
            tip:AddLine(("cleanText_%d"):format(i))
        end

        tip:Hide()

        if tipRA then
            tipRA:Hide()
        end

        D.temp_tt_taint_debug = D.temp_tt_taint_debug - 1
    end

    function MicroUnitF:OnLeave(frame)
        D.Status.MouseOveringMUF = false;
        cleanAndHideToolTip();

    end

    local keyTemplate = "|cFF11FF11%s|r-|cFF11FF11%s|r";

    local keyHelp;

    function D.MicroUnitF:OnCornerLeave(frame)
    end

    function D.MicroUnitF:OnCornerEnter(frame)
        if tip:IsShown() then
            cleanAndHideToolTip();
        end

        if not keyHelp then
            keyHelp = {
                {[keyTemplate:format(D.L["ALT"],   D.L["HLP_LEFTCLICK"]) ] = D.L["HANDLEHELP"]},
                {[-1] =  -1},
                {[keyTemplate:format(D.L["ALT"],   D.L["HLP_RIGHTCLICK"])] = D.L["BINDING_NAME_DCRSHOWOPTION"]},
                {[-1] =  -1},
                {[keyTemplate:format(D.L["CTRL"],  D.L["HLP_LEFTCLICK"]) ] = D.L["BINDING_NAME_DCRPRSHOW"] },
                {[keyTemplate:format(D.L["SHIFT"], D.L["HLP_LEFTCLICK"]) ] = D.L["BINDING_NAME_DCRSKSHOW"] },
                {[-1] =  -1},
                {[keyTemplate:format(D.L["SHIFT"], D.L["HLP_RIGHTCLICK"])] = D.L["BINDING_NAME_DCRSHOW"] },
            }
        end

        if D.profile.DebuffsFrameShowHelp then
            D:DisplayLQTGameTooltip(keyHelp, frame);
        end;
    end
end

function MicroUnitF:OnLoad(frame)
    frame:SetScript("PreClick", self.OnPreClick);
    frame:SetScript("PostClick", self.OnPostClick);
end

function MicroUnitF.OnPreClick(frame, Button)
    D:Debug("Micro unit Preclicked: ", Button);

    local RequestedPrio;
    local ButtonsString = "";
    local modifier;

    if IsControlKeyDown() then
        modifier = "ctrl-";
    elseif IsAltKeyDown() then
        modifier = "alt-";
    elseif IsShiftKeyDown() then
        modifier = "shift-";
    end

    if Button == "LeftButton" then
        ButtonsString = "*%s1";
    elseif Button == "RightButton" then
        ButtonsString = "*%s2";
    elseif Button == "MiddleButton" then
        ButtonsString = "*%s3";
    elseif Button == "Button4" then
        ButtonsString = "*%s4";
    elseif Button == "Button5" then
        ButtonsString = "*%s5";
    else
        D:Debug("unknown button", Button);
        return;
    end

    RequestedPrio = D:tGiveValueIndex(D.db.global.MouseButtons, modifier and (modifier .. ButtonsString:sub(-3)) or ButtonsString);

    D:Debug("RequestedPrio:", RequestedPrio);
    if DC.RESTRICTED_AURAS and RequestedPrio and D:tcheckforval(D.Status.CuringSpellsPrio, RequestedPrio) then
        D.Status.LastCureSpellPrio = RequestedPrio
    end

    if not DC.RESTRICTED_AURAS and frame.Object.UnitStatus == NORMAL and D:tcheckforval(D.Status.CuringSpellsPrio, RequestedPrio) then

        D:Println(L["HLP_NOTHINGTOCURE"]);

    elseif (frame.Object.UnitStatus == AFFLICTED and frame.Object.Debuffs[1] and not frame.Object.Debuffs[1].secretMode) then
        local NeededPrio = D:GiveSpellPrioNum(frame.Object.Debuffs[1].Type);
        local Unit = frame.Object.CurrUnit;

        if modifier and RequestedPrio and not D:tcheckforval(D.Status.CuringSpellsPrio, RequestedPrio) then

            D:Debug("No spell registered for", RequestedPrio);

            local RequestedPrioNoMod = D:tGiveValueIndex(D.db.global.MouseButtons, ButtonsString);

            local NoModSpell = D:tGiveValueIndex(D.Status.CuringSpellsPrio, RequestedPrioNoMod)

            if NoModSpell and D.Status.FoundSpells[NoModSpell][5] then
                D:Debug("But spell used by", ButtonsString, "is a user nacro");
                RequestedPrio = RequestedPrioNoMod;
            end
        end

        if not DC.RESTRICTED_AURAS then
            if RequestedPrio and NeededPrio ~= RequestedPrio then
                D:errln(L["HLP_WRONGMBUTTON"]);
                if NeededPrio and MF_colors[NeededPrio] then
                    D:Println(L["HLP_USEXBUTTONTOCURE"], D:ColorText(DC.MouseButtonsReadable[ D.db.global.MouseButtons[NeededPrio] ], D:NumToHexColor(MF_colors[NeededPrio])));
                end
            elseif RequestedPrio and D.Status.HasSpell then
                D.Status.ClickCastingWIP = true;
                D:Debug("ClickCastingWIP")
                D.Status.ClickedMF = frame.Object;
                D.Status.ClickedMF.SPELL_CAST_SUCCESS = false;
                local spell = D.Status.CuringSpells[frame.Object.Debuffs[1].Type];

                D.Status.ClickedMF.CastingSpell = "notyet";
                D:Debuff_History_Add(frame.Object.Debuffs[1].Name, frame.Object.Debuffs[1].TypeName, frame.Object.Debuffs[1].SpellID);
            end
        end
    end
end

function MicroUnitF:OnPostClick(frame, button)
    D:Debug("Micro unit PostClicked");
    D.Status.ClickCastingWIP = false;
end

function MicroUnitF.prototype:init(Container, Unit, FrameNum, ID)

    D:Debug("Initializing MicroUnit object", Unit, "with FrameNum=", FrameNum, " and ID", ID);

    self.Parent             = Container;
    self.ID                 = ID;
    self.FrameNum           = FrameNum;
    self.ToPlace            = true;
    self.Debuffs            = EMPTY_TABLE;
    self.Debuff1Prio        = false;
    self.PrevDebuff1Prio    = false;
    self.CurrUnit           = false;
    self.UnitName           = false;
    self.UnitGUID           = false;
    self.UnitClass          = false;
    self.UnitStatus         = 0;
    self.FirstDebuffType    = 0;
    self.NormalAlpha        = false;
    self.BorderAlpha        = false;
    self.Color              = {};
    self.IsCharmed          = false;
    self.UpdateCountDown    = 3;
    self.LastAttribUpdate   = 0;
    self.CenterText         = false;
    self.PrevCenterText     = false;
    self.Shown              = false;
    self.UpdateCD           = 0;
    self.RaidTargetIcon     = false;
    self.PrevRaidTargetIndex= false;

    local petminus = 0;
    if Unit:find("pet") then
        petminus = 4;
    end

    self.Frame  = CreateFrame ("Button", nil, self.Parent, "DcrMicroUnitTemplateSecure");
    self.CooldownFrame = CreateFrame ("Cooldown", nil, self.Frame, "DcrMicroUnitCDTemplate");
    self.CooldownFrame:SetHideCountdownNumbers(not DC.RESTRICTED_AURAS)

    if DC.RESTRICTED_AURAS then
        self.CooldownFrame:SetFrameLevel(self.Frame:GetFrameLevel() + 20)
        self.CooldownFrame:SetDrawEdge(false)
        self.CooldownFrame:SetSwipeColor(0, 0, 0, 0.75)
        self.CooldownFrame:Show()
    end

    if DC.RESTRICTED_AURAS then
        self.auraContainer = CreateFrame("AuraContainer", nil, self.Frame, "CustomAuraContainerTemplate")
        self.auraContainer:SetAllPoints(self.Frame)
        self.auraSlotKeys = {}
    end

    if petminus ~= 0 then
        self.Frame:SetWidth(20 - petminus);
        self.Frame:SetHeight(20 - petminus);
        self.CooldownFrame:SetWidth(16 - petminus);
        self.CooldownFrame:SetHeight(16 - petminus);
    end

    self.OuterTexture1 = self.Frame:CreateTexture(nil, "BORDER", nil, 1);
    self.OuterTexture1:SetPoint("BOTTOMLEFT", self.Frame, "BOTTOMLEFT", 0, 0);
    self.OuterTexture1:SetPoint("TOPRIGHT", self.Frame, "BOTTOMRIGHT",  0, 2);

    self.OuterTexture2 = self.Frame:CreateTexture(nil, "BORDER", nil, 1);
    self.OuterTexture2:SetPoint("TOPLEFT", self.Frame, "TOPLEFT", 0, -2);
    self.OuterTexture2:SetPoint("BOTTOMRIGHT", self.Frame, "BOTTOMLEFT", 2, 2);

    self.OuterTexture3 = self.Frame:CreateTexture(nil, "BORDER", nil, 1);
    self.OuterTexture3:SetPoint("TOPLEFT", self.Frame, "TOPLEFT", 0, 0);
    self.OuterTexture3:SetPoint("BOTTOMRIGHT", self.Frame, "TOPRIGHT", 0, -2);

    self.OuterTexture4 = self.Frame:CreateTexture(nil, "BORDER", nil, 1);
    self.OuterTexture4:SetPoint("TOPRIGHT", self.Frame, "TOPRIGHT", 0, -2);
    self.OuterTexture4:SetPoint("BOTTOMLEFT", self.Frame, "BOTTOMRIGHT", -2, 2);

    self.Texture = self.Frame:CreateTexture(nil, "BACKGROUND", nil, 2);
    self.Texture:SetPoint("CENTER",self.Frame ,"CENTER",0,0)
    self.Texture:SetHeight(16 - petminus);
    self.Texture:SetWidth(16 - petminus);

    if self.auraContainer then
        local c = self.auraContainer

        local setAuraButtonCommonSettings = function(ab, prio, options)
            ab:EnableMouse(false)

            ab:ClearAllPoints()
            ab:SetPoint("CENTER", self.Frame, "CENTER", 0, 0)
            ab:SetSize(16 - petminus, 16 - petminus)

            ab:SetFrameLevel(self.Frame:GetFrameLevel() + prio)

            local border = ab:CreateTexture(nil, "OVERLAY")
            border:ClearAllPoints()
            border:SetAllPoints(ab)
            border:SetColorTexture(1, 1, 1, 1)
            border:Show()

            ab:ClearDispelTypeTextures()
            ab:AddDispelTypeTexture(border, options)
        end

        local setButton = function(ab, prio)
            setAuraButtonCommonSettings(ab,
            9 - prio,
            {
                showIcon = false,
                showWhenHarmful = true,
                showWhenHelpful = false,
                showWithoutDispelType = false,
                style = Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset,
                customDispelColorCurve = D.Status.dsCurve,
            })
        end

        c:AddAuraSlot(
        "DCR_STEALTH_INDICATOR",
        "HELPFUL",
        {
            sortMethod = 0,
            sortDirection = 0,
            candidateFilters = {includeSpellIDs = DC.RESTRICTED_AURAS_STEALTH_BUFFS},
            initializeFrame = function(ab)
                setAuraButtonCommonSettings(ab, 1, {
                    showIcon = false,
                    showWhenHarmful = false,
                    showWhenHelpful = true,
                    showWithoutDispelType = true,
                    style = Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset,
                    customDispelColorCurve = D.Status.stealthCurve,
                })
            end,
        }
        )

        local filters = D:GetAuraCandidateFiltersByPrio(Unit, self.UnitClass)
        for prio = 7, 1, -1 do
            local slotPrio = prio
            local slotKey = "DCR_DISPELLABLE_" .. slotPrio
            self.auraSlotKeys[slotPrio] = slotKey

            c:AddAuraSlot(
                slotKey,
                "HARMFUL",
                {
                    sortMethod = 0,
                    sortDirection = 0,
                    candidateFilters = filters and filters[slotPrio] or { includeDispelTypes = {} },
                    initializeFrame = function(auraButton)
                        setButton(auraButton, slotPrio)
                    end,
                }
            )
        end

        c:SetUnit(Unit)
        c:SetShown(true)
        c:SetEnabled(true)
    end

    self.InnerTexture = self.Frame:CreateTexture(nil, "OVERLAY", nil, 6);
    self.InnerTexture:SetPoint("TOPRIGHT",self.Frame ,"TOPRIGHT",0,0);
    self.InnerTexture:SetHeight(7 - petminus);
    self.InnerTexture:SetWidth(7 - petminus);
    self.InnerTexture:SetColorTexture(unpack(MF_colors[CHARMED_STATUS]));

    self.CenterFontString = self.Frame:CreateFontString(nil, "ARTWORK", "DcrMicroUnitChronoFont");
    self.CenterFontString:SetFont(DC.NumberFontFileName, 12.2, "THICKOUTLINE, MONOCHROME")
    self.CenterFontString:SetPoint("CENTER",self.Frame ,"CENTER",1.6,0)
    self.CenterFontString:SetPoint("BOTTOM",self.Frame ,"BOTTOM",0,1)
    self.CenterFontString:SetTextColor(unpack(MF_colors["COLORCHRONOS"]));

    self.RaidIconTexture = self.Frame:CreateFontString(nil, "OVERLAY", "DcrMicroUnitRaidIconFont");
    self.RaidIconTexture:SetPoint("CENTER",self.Frame ,"CENTER",3,9)

    self.Frame.Object = self;

    self.Frame:RegisterForClicks("AnyUp");
    self.Frame:SetAttribute("useOnKeyDown", false);
    self.Frame:SetFrameStrata("MEDIUM");

    self:UpdateAttributes(Unit);

    MicroUnitF:Delayed_MFsDisplay_Update();
end

function MicroUnitF.prototype:Update(SkipSetColor, SkipDebuffs, CheckStealth, o_auraUpdateInfo)

    local MF = self;
    local ActionsDone = 0;

    local Unit = MF.CurrUnit;

    if MF.CurrUnit == Unit and D.Status.Unit_Array_UnitToGUID[self.CurrUnit] ~= self.UnitGUID then
        if MF:SetClassBorder() then
            ActionsDone = ActionsDone + 1;
        end
        SkipSetColor = false; SkipDebuffs = false; CheckStealth = true;
    end

    if (D.Status.SpellsChanged ~= MF.LastAttribUpdate ) then
        if (MF:UpdateAttributes(Unit, true)) then
            ActionsDone = ActionsDone + 1;
            SkipSetColor = false; SkipDebuffs = false;
        end
    end

    if (not SkipSetColor) then
        if (not SkipDebuffs) then
            MF:SetDebuffs(o_auraUpdateInfo);
            if CheckStealth then
                D.Stealthed_Units[MF.CurrUnit] = D:CheckUnitStealth(MF.CurrUnit);
            end
        end

        if (MF:SetColor()) then
            ActionsDone = ActionsDone + 1;
        end
    end

    return ActionsDone;
end

function MicroUnitF.prototype:UpdateWithCS(o_auraUpdateInfo)
    self:Update(false, false, true, o_auraUpdateInfo);
end

function MicroUnitF.prototype:UpdateSkippingSetBuf()
    self:Update(false, true);
end

do
    local ReturnValue = false;
    local tmp;
    function MicroUnitF.prototype:SetUnstableAttribute(attribute, value)
        self.Frame:SetAttribute(attribute, value);
        self.usedAttributes[attribute] = self.LastAttribUpdate;
    end

    function MicroUnitF.prototype:CleanDefuncUnstableAttributes()
        for attribute, lastupdate in pairs(self.usedAttributes) do
            if lastupdate ~= self.LastAttribUpdate then
                self.Frame:SetAttribute(attribute, nil);
                self.usedAttributes[attribute] = nil;
                D:Debug("Removed defunc attribute", attribute);
            end
        end
    end

    function MicroUnitF.prototype:UpdateAttributes(Unit, DoNotDelay)

        if InCombatLockdown() then
            if not DoNotDelay then
                D:AddDelayedFunctionCall (
                "MicroUnit_" .. Unit,
                self.UpdateAttributes, self, Unit);
            end
            return false;
        end

        ReturnValue = false;

        if not self.usedAttributes then
            self.usedAttributes = {};
        end

        if not self.CurrUnit then
            self.Frame:SetAttribute("unit", Unit);

            if self.auraContainer then
                self.auraContainer:SetUnit(Unit)
            end

            MicroUnitF.UnitToMUF[Unit] = self;
            self.CurrUnit = Unit;

            self:SetClassBorder();

            ReturnValue = self;
        end

        if (D.Status.SpellsChanged == self.LastAttribUpdate) then
            return ReturnValue;
        end

        if self.auraContainer then
            if self.auraSlotKeys then
                local filters = D:GetAuraCandidateFiltersByPrio(Unit, self.UnitClass)
                for prio, slotKey in ipairs(self.auraSlotKeys) do
                    self.auraContainer:SetAuraSlotCandidateFilters(
                    slotKey,
                    filters and filters[prio] or { includeDispelTypes = {} }
                    )
                end
            end

            self.auraContainer:SetAuraSlotCandidateFilters(
            "DCR_STEALTH_INDICATOR",
            {
                includeSpellIDs = D.profile.Show_Stealthed_Status and DC.RESTRICTED_AURAS_STEALTH_BUFFS or {}
            }
)
        end

        if self.LastAttribUpdate == 0 then
            self.Frame:SetAttribute("*type1", "macro");
            self.Frame:SetAttribute("ctrl-type1", "macro");
            self.Frame:SetAttribute("alt-type1", "macro");
            self.Frame:SetAttribute("shift-type1", "macro");

            self.Frame:SetAttribute("*type2", "macro");
            self.Frame:SetAttribute("ctrl-type2", "macro");
            self.Frame:SetAttribute("alt-type2", "macro");
            self.Frame:SetAttribute("shift-type2", "macro");

            self.Frame:SetAttribute("*type3", "macro");
            self.Frame:SetAttribute("ctrl-type3", "macro");
            self.Frame:SetAttribute("alt-type3", "macro");
            self.Frame:SetAttribute("shift-type3", "macro");

            self.Frame:SetAttribute("*type4", "macro");
            self.Frame:SetAttribute("ctrl-type4", "macro");
            self.Frame:SetAttribute("alt-type4", "macro");
            self.Frame:SetAttribute("shift-type4", "macro");

            self.Frame:SetAttribute("*type5", "macro");
            self.Frame:SetAttribute("ctrl-type5", "macro");
            self.Frame:SetAttribute("alt-type5", "macro");
            self.Frame:SetAttribute("shift-type5", "macro");
        end

        local MouseButtons = D.db.global.MouseButtons;

        self:SetUnstableAttribute(MouseButtons[#MouseButtons - 1]:format("macrotext"), ("/target %s"):format(Unit));
        self:SetUnstableAttribute(MouseButtons[#MouseButtons    ]:format("macrotext"), ("/focus %s"):format(Unit));

        local FoundSpells = D.Status.FoundSpells;
        local ReversedCureOrder = D.Status.ReversedCureOrder;
        local CuringSpells = D.Status.CuringSpells;

        for prio, macroData in pairs(D.Status.prio_macro) do
            if not D.UnitFilteringTest (Unit, macroData.unitFiltering) then
                self:SetUnstableAttribute(MouseButtons[prio]:format("macrotext"), macroData.macroText)
            end
        end

        self:CleanDefuncUnstableAttributes();

        self.Debuff1Prio = false;

        self.LastAttribUpdate = D.Status.SpellsChanged;
        return self;
    end
end

function MicroUnitF.prototype:SetDebuffs(o_auraUpdateInfo)

    self.Debuffs, self.IsCharmed = D:UnitCurableDebuffs(self.CurrUnit);

    if self.Debuffs[1] then
        self.Debuff1Prio = D:GiveSpellPrioNum( self.Debuffs[1].Type );
    else
        self.Debuff1Prio                = false;
        self.PrevDebuff1Prio            = false;
    end
end

function MicroUnitF.prototype:IsDebuffed()
    return self.Debuffs[1] and true or false;
end

do
    local DebuffType, Unit, PreviousStatus, BorderAlpha, Class, ClassColor, ReturnValue, RangeStatus, Alpha, PrioChanged, Time, Status;
    local profile = {};

    local IsSpellInRange    = D.IsSpellInRange;
    local IsItemInRange     = _G.C_Item and _G.C_Item.IsItemInRange or _G.IsItemInRange;
    local IsUsableItem      = _G.C_Item and _G.C_Item.IsUsableItem or _G.IsUsableItem;
    local UnitClass         = _G.UnitClass;
    local UnitExists        = _G.UnitExists;
    local UnitIsVisible     = _G.UnitIsVisible;
    local UnitLevel         = _G.UnitLevel;
    local unpack            = _G.unpack;
    local select            = _G.select;
    local GetTime           = _G.GetTime;
    local floor             = _G.math.floor;
    local fmod              = _G.math.fmod;
    local CooldownFrame_Set = _G.CooldownFrame_Set;
    local GetSpellCooldown  = _G.C_Spell and _G.C_Spell.GetSpellCooldown and function(spellid)
        local cooldownInfo = _G.C_Spell.GetSpellCooldown(spellid);

        if cooldownInfo then
            return cooldownInfo.startTime, cooldownInfo.duration, cooldownInfo.isEnabled;
        else
            return nil, nil, nil;
        end
    end or _G.GetSpellCooldown;

    local GetItemCooldown   = _G.C_Container and _G.C_Container.GetItemCooldown or _G.GetItemCooldown;
    local GetRaidTargetIndex= _G.GetRaidTargetIndex;
    local bor               = _G.bit.bor;
    local band              = _G.bit.band;
    local SpellID;

    local function UpdateMidnightCooldown(MF)
        if MF.NativeCooldownUpdate == Status.UpdateCooldown then
            return
        end

        local spell = Status.LastCureSpellPrio and D:tGiveValueIndex(Status.CuringSpellsPrio, Status.LastCureSpellPrio)
        local spellData = spell and Status.FoundSpells[spell]
        local spellID = spellData and spellData[2]

        if spellID and spellID > 0 then
            MF.CooldownFrame:SetCooldownFromDurationObject(C_Spell.GetSpellCooldownDuration(spellID, true), true)
        elseif spellID and spellID < 0 then
            CooldownFrame_Set(MF.CooldownFrame, GetItemCooldown(-spellID))
        else
            MF.CooldownFrame:Clear()
        end

        MF.CooldownFrame:Show()
        MF.NativeCooldownUpdate = Status.UpdateCooldown
    end

    function MicroUnitF.prototype:SetColor()

        profile = D.profile;
        Status  = D.Status;

        if DC.RESTRICTED_AURAS then
            UpdateMidnightCooldown(self)
        end

        BorderAlpha =  profile.DebuffsFrameElemBorderAlpha;

        DebuffType = false;
        ReturnValue = false;
        Unit = self.CurrUnit;
        PreviousStatus = self.UnitStatus;

        local debuff_1 = self.Debuffs[1]

        if not UnitExists(Unit) then
            if PreviousStatus ~= ABSENT then
                self.Color = MF_colors[ABSENT];
                self.UnitStatus = ABSENT;
                if self.CenterText then
                    self.CenterText = false;
                    self.CenterFontString:SetText(" ");
                end
            end

        elseif not UnitIsVisible(Unit) or UnitLevel(Unit) < 1 then
            if PreviousStatus ~= FAR then
                self.Color = MF_colors[FAR];
                self.UnitStatus = FAR;
                if self.CenterText then
                    self.CenterText = false;
                    self.CenterFontString:SetText(" ");

                end
            end

        else
            if profile.Show_Stealthed_Status and D.Stealthed_Units[Unit] and not debuff_1 then
                if PreviousStatus ~= STEALTHED then
                    self.Color = MF_colors[STEALTHED];
                    self.UnitStatus = STEALTHED;
                    if self.CenterText then
                        self.CenterText = false;
                        self.CenterFontString:SetText(" ");

                    end
                end

            elseif Status.Blacklisted_Array[Unit] then
                if PreviousStatus ~= BLACKLISTED then
                    self.Color = MF_colors[BLACKLISTED];
                    self.UnitStatus = BLACKLISTED;
                    if self.CenterText then
                        self.CenterText = false;
                        self.CenterFontString:SetText(" ");

                    end
                end

            elseif debuff_1 then
                DebuffType = debuff_1.Type;

                self.Color = MF_colors[self.Debuff1Prio];
                if self.PrevDebuff1Prio ~= self.Debuff1Prio then
                    self.PrevDebuff1Prio = self.Debuff1Prio;
                    PrioChanged = true;
                end

                if Status.CuringSpells[DebuffType] then
                    SpellID = Status.FoundSpells[Status.CuringSpells[DebuffType]][2];
                    RangeStatus = SpellID > 0 and IsSpellInRange(Status.CuringSpells[DebuffType], Unit) or D:isItemUsable(-1 * SpellID) and IsItemInRange(-1 * SpellID, Unit);
                else
                    RangeStatus = false;
                end

                Time = GetTime();

                if RangeStatus and self.UpdateCD < Status.UpdateCooldown then
                    if SpellID > 0 then
                        if not DC.RESTRICTED_AURAS then
                            CooldownFrame_Set (self.CooldownFrame, GetSpellCooldown(Status.CuringSpells[DebuffType]));
                        else
                            self.CooldownFrame:SetCooldownFromDurationObject(C_Spell.GetSpellCooldownDuration(Status.CuringSpells[DebuffType]));
                        end
                    else
                        CooldownFrame_Set (self.CooldownFrame, GetItemCooldown(-1 * SpellID));
                    end
                    self.UpdateCD = Time;
                end

                local centerAccess = canaccessvalue(self.CenterText)

                if profile.CenterTextDisplay ~= '4_NONE' then

                    if centerAccess then
                        self.PrevCenterText = self.CenterText;
                    end

                    if Status.CenterTextDisplay ~= '3_STACKS' and debuff_1.ExpirationTime and canaccessvalue(debuff_1.ExpirationTime) then

                        if Status.CenterTextDisplay == '2_TELAPSED' then
                            self.CenterText = floor(debuff_1.Duration - (debuff_1.ExpirationTime - Time));

                            if self.CenterText ~= self.PrevCenterText then
                                self.CenterFontString:SetText( ((self.CenterText < 60) and self.CenterText or (floor(self.CenterText / 60) .. "\'") ));
                            end
                        elseif debuff_1.ExpirationTime > 0 then

                            self.CenterText = floor(debuff_1.ExpirationTime - Time);

                            if self.CenterText ~= self.PrevCenterText then
                                self.CenterFontString:SetText( ((self.CenterText < 60) and (self.CenterText + 1) or (floor(self.CenterText / 60 + 1) .. "\'") ));
                            end
                        elseif self.PrevCenterText then
                            self.CenterText = false;
                            self.CenterFontString:SetText("");
                        end

                    elseif debuff_1.Applications then

                        self.CenterText = debuff_1.Applications;
                        local appAccess = canaccessvalue(self.CenterText)

                        local appCount = debuff_1.s_color and debuff_1.auraInstanceID and (not D:AurasRestricted()) and
                            C_UnitAuras.GetAuraApplicationDisplayCount(Unit, debuff_1.auraInstanceID, 1)
                            or
                            (appAccess and self.CenterText > 0 and self.CenterText or "")

                        if not appAccess or self.CenterText ~= self.PrevCenterText then
                            self.CenterFontString:SetText(appCount);
                        end

                    end

                end

                local index = GetRaidTargetIndex(Unit)
                if canaccessvalue(index) then
                    if self.PrevRaidTargetIndex ~= index then
                        local icon = index and string.format("|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_%d:11:11|t ", index) or ""
                        self.RaidIconTexture:SetText(icon)
                        self.RaidTargetIcon = index
                        self.PrevRaidTargetIndex = index
                    end
                else
                    local icon = string.format("|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_%d:11:11|t ", index)
                    self.RaidIconTexture:SetText(icon);
                    self.RaidTargetIcon = -1
                    self.PrevRaidTargetIndex = -1
                end

                if (not RangeStatus or RangeStatus == 0) then
                    Alpha = 0.40;
                    self.UnitStatus = AFFLICTED_NIR;
                else
                    Alpha = 1;
                    self.UnitStatus = AFFLICTED;
                    BorderAlpha = 1;
                end
            elseif PreviousStatus ~= NORMAL then
                self.Color = MF_colors[NORMAL];
                self.UnitStatus = NORMAL;
                if self.CenterText then
                    self.CenterText = false;
                    self.CenterFontString:SetText(" ");
                end

                if self.RaidTargetIcon then
                    self.RaidIconTexture:SetText("");
                    self.RaidTargetIcon = false;
                    self.PrevRaidTargetIndex = false;
                end

                if PreviousStatus == FAR then
                    D.MicroUnitF:UpdateMUFUnit(self.CurrUnit, true);
                end
            end
        end

        if not profile.DebuffsFrameElemBorderShow then
            BorderAlpha = 0;
        end

        if self.BorderAlpha ~= BorderAlpha then
            self.OuterTexture1:SetAlpha(BorderAlpha);
            self.OuterTexture2:SetAlpha(BorderAlpha);
            self.OuterTexture3:SetAlpha(BorderAlpha);
            self.OuterTexture4:SetAlpha(BorderAlpha);

            self.BorderAlpha = BorderAlpha;

            ReturnValue = true;
        end

        if self.IsCharmed then
            self.UnitStatus = bor(self.UnitStatus, CHARMED_STATUS);
        end

        if not DebuffType then
            Alpha = self.Color[4] * profile.DebuffsFrameElemAlpha;
            self.PrevDebuff1Prio = false;
        end

        if self.UnitStatus ~= PreviousStatus or self.NormalAlpha ~= profile.DebuffsFrameElemAlpha or PrioChanged then

            if band(PreviousStatus, AFFLICTED)~=0 then
                MicroUnitF.UnitsDebuffedInRange =  MicroUnitF.UnitsDebuffedInRange - 1;
                D:Debug("SetColor(): UnitsDebuffedInRange decreased:",  MicroUnitF.UnitsDebuffedInRange);

                if MicroUnitF.UnitsDebuffedInRange == 0 and profile.HideLiveList then
                    D:Debug("SetColor(): No more unit, sound re-enabled");
                    Status.SoundPlayed = false;
                end
            end

            if band(self.UnitStatus, AFFLICTED)~=0 then
                MicroUnitF.UnitsDebuffedInRange =  MicroUnitF.UnitsDebuffedInRange + 1;
                D:Debug("SetColor(): UnitsDebuffedInRange INCREASED:",  MicroUnitF.UnitsDebuffedInRange);

                if not Status.SoundPlayed then
                    D:PlaySound (self.CurrUnit, "SetColor()");
                end
            end

            if PrioChanged then PrioChanged = false; end

            self.Texture:SetColorTexture(self.Color[1], self.Color[2], self.Color[3], Alpha);

            if DC.RESTRICTED_AURAS and debuff_1 and debuff_1.secretMode and debuff_1.s_color then
                local color = debuff_1.s_color
                self.Texture:SetColorTexture(color.r, color.g, color.b, Alpha);
            end

            if self.IsCharmed then
                self.InnerTexture:Show();
            else
                self.InnerTexture:Hide();
            end

            self.NormalAlpha = profile.DebuffsFrameElemAlpha;
            self.FirstDebuffType = DebuffType;

            ReturnValue = true;
        end

        return ReturnValue;

    end

    function MicroUnitF.prototype:SetClassBorder()
        ReturnValue = false;
        if (D.profile.DebuffsFrameElemBorderShow and (D.Status.Unit_Array_UnitToGUID[self.CurrUnit] ~= self.UnitGUID or (not self.UnitClass and UnitExists(self.CurrUnit)))) then

            self.UnitGUID = D.Status.Unit_Array_UnitToGUID[self.CurrUnit];

            if self.UnitGUID then
                local maybeSecretClass = select(2, UnitClass(self.CurrUnit))
                Class = canaccessvalue(maybeSecretClass) and maybeSecretClass or false
            else
                Class = false;
            end

            if (Class and Class ~= self.UnitClass) then
                ClassColor = DC.ClassesColors[Class];
                self.OuterTexture1:SetColorTexture(  unpack(ClassColor) );
                self.OuterTexture2:SetColorTexture(  unpack(ClassColor) );
                self.OuterTexture3:SetColorTexture(  unpack(ClassColor) );
                self.OuterTexture4:SetColorTexture(  unpack(ClassColor) );

                self.UnitClass = Class;

                ReturnValue = true;

            elseif not Class and self.UnitClass then
                self.UnitClass = false;
                BorderAlpha = 0;
                self.OuterTexture1:SetAlpha(BorderAlpha);
                self.OuterTexture2:SetAlpha(BorderAlpha);
                self.OuterTexture3:SetAlpha(BorderAlpha);
                self.OuterTexture4:SetAlpha(BorderAlpha);

                self.BorderAlpha = BorderAlpha;

                ReturnValue = true;
            end
        end
        return ReturnValue;
    end

end

do
    local MicroFrameUpdateIndex = 1;
    local NumToShow, ActionsDone, Unit, MF, pass, UnitNum;
    function D:DebuffsFrame_Update()

        local Unit_Array = self.Status.Unit_Array;
        local UnitToGUID = self.Status.Unit_Array_UnitToGUID;

        UnitNum = self.Status.UnitNum;
        NumToShow = ((MicroUnitF.MaxUnit > UnitNum) and UnitNum or MicroUnitF.MaxUnit);

        ActionsDone = 0;

        for pass = 1, self.db.global.DebuffsFramePerUPdate do

            if (MicroFrameUpdateIndex > UnitNum) then
                MicroFrameUpdateIndex = 1;
            end

            Unit = Unit_Array[MicroFrameUpdateIndex];

            if not Unit then
                return false;
            end

            MF = MicroUnitF.ExistingPerUNIT[Unit];

            if (not MF) then
                if not InCombatLockdown() then
                    MF = MicroUnitF:Create(Unit, MicroFrameUpdateIndex);
                    ActionsDone = ActionsDone + 1;
                end
            end

            if MF and MF.ToPlace ~= MicroFrameUpdateIndex and not InCombatLockdown() then

                MF.ToPlace = MicroFrameUpdateIndex;

                MF.Frame:SetPoint(unpack(MicroUnitF:GetMUFAnchor(MicroFrameUpdateIndex)));

                if MF.Shown then
                    MF.Frame:Show();
                end

                if UnitToGUID[MF.CurrUnit] ~= MF.UnitGUID then
                    MF.UpdateCountDown = 0;
                end

                ActionsDone = ActionsDone + 1;
            end

            if MF and MicroFrameUpdateIndex <= NumToShow then
                if not (MF.Debuffs[1] or MF.IsCharmed) and MF.UpdateCountDown ~= 0 then
                    MF.UpdateCountDown = MF.UpdateCountDown - 1;
                else
                    ActionsDone = ActionsDone + MF:Update(false, true);
                    MF.UpdateCountDown = 3;
                end
            end

            MicroFrameUpdateIndex = MicroFrameUpdateIndex + 1;

            if (ActionsDone > 5 or pass == UnitNum) then
                break;
            end

        end
    end
end

function D:GiveSpellPrioNum (Type)
    return D.Status.CuringSpellsPrio[D.Status.CuringSpells[Type]];
end

function MicroUnitF:OnAttributeChanged(self, name, value)
    D:Debug("Micro unit", name, "AttributeChanged to", value);
end

T._LoadedFiles["Dcr_DebuffsFrame.lua"] = "2.9.0-RC6";
