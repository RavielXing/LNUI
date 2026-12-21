local Cell = select(2, ...)
_G.Cell = Cell

Cell.defaults = {}
Cell.frames = {}
Cell.vars = {}
Cell.snippetVars = {}
Cell.funcs = {}
Cell.iFuncs = {}
Cell.bFuncs = {}
Cell.uFuncs = {}
Cell.animations = {}

local F = Cell.funcs
local I = Cell.iFuncs

local P = Cell.pixelPerfectFuncs
local L = Cell.L

Cell.MIN_VERSION = 275
Cell.MIN_CLICKCASTINGS_VERSION = 275
Cell.MIN_LAYOUTS_VERSION = 275
Cell.MIN_INDICATORS_VERSION = 275
Cell.MIN_DEBUFFS_VERSION = 275
Cell.MIN_QUICKASSIST_VERSION = 275

-- fix from MiliUI: 原本看的是全域 debugMode，整個套組沒有人設它，所有 F.Debug 都是死的。
-- 改接除錯主控台（Modules/General/DebugConsole.lua）的「其他」分類。
-- 有明確歸屬的呼叫點直接寫 F.Log("<分類>", ...)；table 參數只記 "<table>"，不再 dump；
-- 不再執行 function 參數。
-- F.Log 先放一支空的佔位，主控台那支檔案載入後會蓋掉；萬一它沒載入，呼叫點也不會因此報錯。
function F.Log() end

function F.Debug(...)
    F.Log("misc", ...)
end

function F.Print(msg)
    print("|cFFFF3030[Cell]|r " .. msg)
end

local CellParent = CreateFrame("Frame", "CellParent", UIParent)
CellParent:SetAllPoints(UIParent)
CellParent:SetFrameLevel(0)

local delayedLayoutGroupType
local delayedFrame = CreateFrame("Frame")
delayedFrame:SetScript("OnEvent", function()
    delayedFrame:UnregisterEvent("PLAYER_REGEN_ENABLED")
    F.UpdateLayout(delayedLayoutGroupType)
end)

function F.UpdateLayout(layoutGroupType)
    if InCombatLockdown() then
        F.Log("layout", "|cFF7CFC00F.UpdateLayout(\""..layoutGroupType.."\") DELAYED")
        delayedLayoutGroupType = layoutGroupType
        delayedFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    else
        F.Log("layout", "|cFF7CFC00F.UpdateLayout(\""..layoutGroupType.."\")")

        if CellDB["layoutAutoSwitch"][Cell.vars.playerClass][Cell.vars.playerSpecID] then
            Cell.vars.layoutAutoSwitchBy = "spec"
            Cell.vars.layoutAutoSwitch = CellDB["layoutAutoSwitch"][Cell.vars.playerClass][Cell.vars.playerSpecID]
        else
            Cell.vars.layoutAutoSwitchBy = "role"
            Cell.vars.layoutAutoSwitch = CellDB["layoutAutoSwitch"]["role"][Cell.vars.playerSpecRole]
        end

        local layout = Cell.vars.layoutAutoSwitch[layoutGroupType]
        Cell.vars.layoutGroupType = layoutGroupType

        if layout == "hide" then
            Cell.vars.isHidden = true
            Cell.vars.currentLayout = "default"
            Cell.vars.currentLayoutTable = CellDB["layouts"]["default"]
        else
            Cell.vars.isHidden = false
            Cell.vars.currentLayout = layout
            Cell.vars.currentLayoutTable = CellDB["layouts"][layout]
        end

        F.IterateAllUnitButtons(function(b)
            b._indicatorsReady = nil
        end, true)

        Cell.Fire("UpdateLayout", layout)
        Cell.Fire("UpdateIndicators")
    end
end

local bgMaxPlayers = {
    [2197] = 40, -- 科尔拉克的复仇
}

local instanceType
local function PreUpdateLayout()
    if not (Cell.vars.playerSpecID and Cell.vars.playerSpecRole) then return end

    if instanceType == "pvp" then
        local name, _, _, _, _, _, _, id = GetInstanceInfo()
        if bgMaxPlayers[id] then
            if bgMaxPlayers[id] <= 15 then
                Cell.vars.inBattleground = 15
                F.UpdateLayout("battleground15")
            else
                Cell.vars.inBattleground = 40
                F.UpdateLayout("battleground40")
            end
        else
            Cell.vars.inBattleground = 15
            F.UpdateLayout("battleground15")
        end
    elseif instanceType == "arena" then
        Cell.vars.inBattleground = 5
        F.UpdateLayout("arena")
    else
        Cell.vars.inBattleground = false
        if Cell.vars.groupType == "solo" then
            F.UpdateLayout("solo")
        elseif Cell.vars.groupType == "party" then
            F.UpdateLayout("party")
        else
            if Cell.vars.inMythic then
                F.UpdateLayout("raid_mythic")
            elseif Cell.vars.inInstance then
                F.UpdateLayout("raid_instance")
            else
                F.UpdateLayout("raid_outdoor")
            end
        end
    end
end
Cell.RegisterCallback("GroupTypeChanged", "Core_GroupTypeChanged", PreUpdateLayout)
Cell.RegisterCallback("SpecChanged", "Core_SpecChanged", PreUpdateLayout)
Cell.RegisterCallback("LayoutAutoSwitchChanged", "Core_LayoutAutoSwitchChanged", PreUpdateLayout)

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("VARIABLES_LOADED")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")

function eventFrame:VARIABLES_LOADED()
    SetCVar("predictedHealth", 1)
end

local IsInRaid = IsInRaid
local IsInGroup = IsInGroup
local GetNumGroupMembers = GetNumGroupMembers
local GetRaidRosterInfo = GetRaidRosterInfo
local UnitGUID = UnitGUID

local GetAddOnMetadata = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata

function eventFrame:ADDON_LOADED(arg1)
    if arg1 == "Cell" then

        eventFrame:UnregisterEvent("ADDON_LOADED")

        if type(CellDB) ~= "table" then CellDB = {} end
        if type(CellDBBackup) ~= "table" then CellDBBackup = {} end

        if type(CellDB["optionsFramePosition"]) ~= "table" then CellDB["optionsFramePosition"] = {} end

        if type(CellDB["indicatorPreview"]) ~= "table" then
            CellDB["indicatorPreview"] = {
                ["scale"] = 2,
                ["showAll"] = false,
            }
        end

        if type(CellDB["customTextures"]) ~= "table" then CellDB["customTextures"] = {} end

        if type(CellDB["snippets"]) ~= "table" then CellDB["snippets"] = {} end
        if not CellDB["snippets"][0] then CellDB["snippets"][0] = F.GetDefaultSnippet() end

        Cell.vars.playerClass, Cell.vars.playerClassID = UnitClassBase("player")

        if type(CellDB["general"]) ~= "table" then
            CellDB["general"] = {
                ["enableTooltips"] = false,
                ["hideTooltipsInCombat"] = true,
                ["tooltipsPosition"] = {"BOTTOMLEFT", "Default", "TOPLEFT", 0, 15},
                ["hideBlizzardParty"] = true,
                ["hideBlizzardRaid"] = true,
                ["hideBlizzardRaidManager"] = true,
                ["locked"] = false,
                ["fadeOut"] = false,
                ["menuPosition"] = "top_bottom",
                ["alwaysUpdateAuras"] = false,
                ["framePriority"] = {
                    {"Main", true},
                    {"Spotlight", false},
                    {"Quick Assist", false},
                },
                ["useCleuHealthUpdater"] = false,
                ["translit"] = false,
                -- fix from MiliUI: 永恆的名字顯示姓氏（正式服沒有姓氏，這個鍵沒有作用）。
                -- 讀的地方一律 `~= false`，舊存檔沒有這個鍵也算開
                ["showSurname"] = true,
            }
        end
        Cell.vars.alwaysUpdateAuras = CellDB["general"]["alwaysUpdateAuras"]

        if type(CellDB["nicknames"]) ~= "table" then
            CellDB["nicknames"] = {
                ["mine"] = "",
                ["sync"] = false,
                ["custom"] = false,
                ["list"] = {},
                ["blacklist"] = {},
            }
        end

        if type(CellDB["tools"]) ~= "table" then
            CellDB["tools"] = {
                ["battleResTimer"] = {true, false, {}},
                ["buffTracker"] = {false, "left-to-right", 32, {}, {}},
                ["deathReport"] = {false, 10},
                ["readyAndPull"] = {false, "text_button", {"default", 7}, {}},
                ["marks"] = {false, false, "both_h", {}},
                ["fadeOut"] = false,
            }
        end

        do
            if type(CellDB["tools"]["clickCastingHints"]) ~= "table" then
                CellDB["tools"]["clickCastingHints"] = {}
            end
            local t = CellDB["tools"]["clickCastingHints"]
            local d = Cell.defaults.clickCastingHints

            if t["attach"] == nil and next(t) ~= nil then
                local a = t["anchor"]
                local hasOffset = type(a) == "table" and type(a[1]) == "number" and type(a[2]) == "number"
                local oldOrientation = type(t["orientation"]) == "string" and t["orientation"] or nil

                local untouched = t["snap"] == true and hasOffset
                    and (oldOrientation == nil or oldOrientation == "right-to-left")
                    and a[2] == -17 and (a[1] == -13 or a[1] == -139)

                if not untouched then

                    if oldOrientation then
                        t["attach"] = {
                            ["party"] = {["orientation"] = oldOrientation},
                            ["raid"] = {["orientation"] = oldOrientation},
                        }
                    end

                    if t["snap"] ~= true or a == false then

                        t["snap"] = false
                    elseif hasOffset then

                        t["legacyAnchor"] = {a[1], a[2], type(t["myAnchor"]) == "string" and t["myAnchor"] or "TOPLEFT"}
                        t["snap"] = false
                    end

                end

                t["anchor"] = nil
                t["myAnchor"] = nil
                t["orientation"] = nil
            end

            for key, value in pairs(d) do
                if type(value) ~= "table" and type(t[key]) ~= type(value) then
                    t[key] = value
                end
            end

            if type(t["position"]) ~= "table" then t["position"] = {} end

            if type(t["attach"]) ~= "table" then t["attach"] = {} end
            for context, values in pairs(d["attach"]) do
                if type(t["attach"][context]) ~= "table" then t["attach"][context] = {} end
                for key, value in pairs(values) do
                    if type(t["attach"][context][key]) ~= type(value) then
                        t["attach"][context][key] = value
                    end
                end
            end

            if type(t["keyLabels"]) ~= "table" then t["keyLabels"] = {} end
            for key, value in pairs(d["keyLabels"]) do
                if type(t["keyLabels"][key]) ~= "string" then t["keyLabels"][key] = value end
            end
        end

        do
            if type(CellDB["tools"]["partyTargets"]) ~= "table" then
                CellDB["tools"]["partyTargets"] = {}
            end
            local t = CellDB["tools"]["partyTargets"]
            local d = Cell.defaults.partyTargets
            F.MigratePartyTargets(t)
            for key, value in pairs(d) do
                if type(value) ~= "table" and type(t[key]) ~= type(value) then t[key] = value end
            end

            if type(t["colors"]) ~= "table" then t["colors"] = {} end
            for key, value in pairs(d["colors"]) do
                if type(t["colors"][key]) ~= "table" then t["colors"][key] = F.Copy(value) end
            end
        end

        if type(CellDB["spellRequest"]) ~= "table" then
            local POWER_INFUSION, POWER_INFUSION_ICON = F.GetSpellInfo(10060)
            local INNERVATE, INNERVATE_ICON = F.GetSpellInfo(29166)

            CellDB["spellRequest"] = {
                ["enabled"] = false,
                ["checkIfExists"] = true,
                ["knownSpellsOnly"] = true,
                ["freeCooldownOnly"] = true,
                ["replyCooldown"] = true,
                ["responseType"] = "me",
                ["timeout"] = 10,

                ["sharedIconOptions"] = {
                    "beat", 
                    27,
                    "BOTTOMRIGHT", 
                    "BOTTOMRIGHT", 
                    0,
                    0,
                },
                ["spells"] = {
                    {
                        ["spellId"] = 10060,
                        ["buffId"] = 10060,
                        ["keywords"] = POWER_INFUSION,
                        ["icon"] = POWER_INFUSION_ICON,
                        ["type"] = "icon",
                        ["iconColor"] = {1, 1, 0, 1},
                        ["glowOptions"] = {
                            "pixel", 
                            {
                                {1,1,0,1},
                                0,
                                0,
                                9,
                                0.25,
                                8,
                                2
                            }
                        },
                        ["isBuiltIn"] = true
                    },
                    {
                        ["spellId"] = 29166,
                        ["buffId"] = 29166,
                        ["keywords"] = INNERVATE,
                        ["icon"] = INNERVATE_ICON,
                        ["type"] = "icon",
                        ["iconColor"] = {0, 1, 1, 1},
                        ["glowOptions"] = {
                            "pixel", 
                            {
                                {0, 1, 1, 1},
                                0,
                                0,
                                9,
                                0.25,
                                8,
                                2
                            }
                        },
                        ["isBuiltIn"] = true
                    },
                },
            }
        end

        if type(CellDB["dispelRequest"]) ~= "table" then
            CellDB["dispelRequest"] = {
                ["enabled"] = false,
                ["dispellableByMe"] = true,
                ["responseType"] = "all",
                ["timeout"] = 10,
                ["debuffs"] = {},
                ["type"] = "text",
                ["textOptions"] = {
                    "A",
                    {1, 1, 1, 1},
                    32,
                    "TOPLEFT", 
                    "TOPLEFT", 
                    -1,
                    5,
                },
                ["glowOptions"] = {
                    "shine", 
                    {
                        {1, 0, 0.4, 1},
                        0,
                        0,
                        9,
                        0.5,
                        2,
                    }
                }
            }
        end

        if type(CellDB["quickAssist"]) ~= "table" then CellDB["quickAssist"] = {} end

        if type(CellDB["quickCast"]) ~= "table" then CellDB["quickCast"] = {} end

        for c, ct in pairs(CellDB["quickCast"]) do
            for s, st in pairs(ct) do
                if not st["enabled"] and st["outerBuff"] == 0 and st["innerBuff"] == 0 then
                    ct[s] = nil
                end
            end
            if F.Getn(ct) == 0 then
                CellDB["quickCast"][c] = nil
            end
        end

        if type(CellDB["appearance"]) ~= "table" then
            CellDB["appearance"] = F.Copy(Cell.defaults.appearance)
        end

        if type(CellDB["appearance"]["maxHealthLoss"]) ~= "table" then
            CellDB["appearance"]["maxHealthLoss"] = F.Copy(Cell.defaults.appearance["maxHealthLoss"])
        end

        if CellDB["appearance"]["accentColor"] then 
            if CellDB["appearance"]["accentColor"][1] == "custom" then
                Cell.OverrideAccentColor(CellDB["appearance"]["accentColor"][2])
            end
        end

        if type(CellDB["clickCastings"]) ~= "table" then CellDB["clickCastings"] = {} end

        if type(CellDB["clickCastings"][Cell.vars.playerClass]) ~= "table" then
            CellDB["clickCastings"][Cell.vars.playerClass] = {

                ["useCommon"] = false,
                ["smartResurrection"] = "disabled",
                ["alwaysTargeting"] = {
                    ["common"] = "disabled",
                },
                ["common"] = {
                    {"type1", "target"},
                    {"type2", "togglemenu"},
                },
            }

            for _, t in pairs(F.GetResurrectionClickCastings(Cell.vars.playerClass)) do
                tinsert(CellDB["clickCastings"][Cell.vars.playerClass]["common"], t)
            end

            local specs = {}
            if Cell.isForever then
                -- fix from MiliUI: 永恆（WoW Forever）沒有專精，GetNumSpecializationsForClassID 這個全域也
                -- 不存在（Blizzard_DeprecatedSpecialization 不載入）；唯一的「專精」key 是負的 classID，
                -- 見 UpdateSpecVars
                tinsert(specs, -Cell.vars.playerClassID)
            else
                local specID

                for i = 1, GetNumSpecializationsForClassID(Cell.vars.playerClassID) do
                    specID = GetSpecializationInfoForClassID(Cell.vars.playerClassID, i)
                    tinsert(specs, specID)
                end
                specID = GetSpecializationInfoForClassID(Cell.vars.playerClassID, 5)
                tinsert(specs, specID)
            end

            for _, specID in pairs(specs) do
                CellDB["clickCastings"][Cell.vars.playerClass]["alwaysTargeting"][specID] = "disabled"
                CellDB["clickCastings"][Cell.vars.playerClass][specID] = {
                    {"type1", "target"},
                    {"type2", "togglemenu"},
                }

                for _, t in pairs(F.GetResurrectionClickCastings(Cell.vars.playerClass)) do
                    tinsert(CellDB["clickCastings"][Cell.vars.playerClass][specID], t)
                end
            end
        end
        -- fix from MiliUI: 永恆（WoW Forever）的「專精」key 是負的 classID（見 UpdateSpecVars）。在正式服
        -- 建立、被玩家複製到永恆 WTF 的 CellDB 沒有這個 key，「每個專精獨立設定檔」一開就會對 nil 迭代；
        -- 這裡補成跟首次啟動一樣的預設（選目標／開選單＋復活術）。
        if Cell.isForever then
            local cc = CellDB["clickCastings"][Cell.vars.playerClass]
            local key = -Cell.vars.playerClassID
            if type(cc[key]) ~= "table" then
                cc[key] = {
                    {"type1", "target"},
                    {"type2", "togglemenu"},
                }
                for _, t in pairs(F.GetResurrectionClickCastings(Cell.vars.playerClass)) do
                    tinsert(cc[key], t)
                end
            end
            if type(cc["alwaysTargeting"]) == "table" and cc["alwaysTargeting"][key] == nil then
                cc["alwaysTargeting"][key] = "disabled"
            end
        end
        Cell.vars.clickCastings = CellDB["clickCastings"][Cell.vars.playerClass]

        if type(CellDB["layouts"]) ~= "table" then
            CellDB["layouts"] = {
                ["default"] = F.Copy(Cell.defaults.layout)
            }
        end

        if type(CellDB["layoutAutoSwitch"]) ~= "table" then
            CellDB["layoutAutoSwitch"] = {
                ["role"] = {
                    ["TANK"] = F.Copy(Cell.defaults.layoutAutoSwitch),
                    ["HEALER"] = F.Copy(Cell.defaults.layoutAutoSwitch),
                    ["DAMAGER"] = F.Copy(Cell.defaults.layoutAutoSwitch),
                }
            }
        end

        if type(CellDB["layoutAutoSwitch"][Cell.vars.playerClass]) ~= "table" then
            CellDB["layoutAutoSwitch"][Cell.vars.playerClass] = {}
        end

        if type(CellDB["dispelBlacklist"]) ~= "table" then
            CellDB["dispelBlacklist"] = I.GetDefaultDispelBlacklist()
        end
        Cell.vars.dispelBlacklist = F.ConvertTable(CellDB["dispelBlacklist"])

        if type(CellDB["debuffBlacklist"]) ~= "table" then
            CellDB["debuffBlacklist"] = I.GetDefaultDebuffBlacklist()
        end
        Cell.vars.debuffBlacklist = F.ConvertTable(CellDB["debuffBlacklist"])

        if type(CellDB["bigDebuffs"]) ~= "table" then
            CellDB["bigDebuffs"] = I.GetDefaultBigDebuffs()
        end
        Cell.vars.bigDebuffs = F.ConvertTable(CellDB["bigDebuffs"])

        if type(CellDB["debuffTypeColor"]) ~= "table" then
            I.ResetDebuffTypeColor()
        end

        if type(CellDB["defensives"]) ~= "table" then CellDB["defensives"] = {["disabled"]={}, ["custom"]={}} end
        if type(CellDB["externals"]) ~= "table" then CellDB["externals"] = {["disabled"]={}, ["custom"]={}} end
        if type(CellDB["offensives"]) ~= "table" then CellDB["offensives"] = {["disabled"]={}, ["custom"]={}} end

        if type(CellDB["raidDebuffs"]) ~= "table" then CellDB["raidDebuffs"] = {} end

        if type(CellDB["targetedSpellsList"]) ~= "table" then
            CellDB["targetedSpellsList"] = I.GetDefaultTargetedSpellsList()
        end
        Cell.vars.targetedSpellsList = F.ConvertTable(CellDB["targetedSpellsList"])

        if type(CellDB["targetedSpellsGlow"]) ~= "table" then
            CellDB["targetedSpellsGlow"] = I.GetDefaultTargetedSpellsGlow()
        end
        Cell.vars.targetedSpellsGlow = CellDB["targetedSpellsGlow"]

        if type(CellDB["crowdControls"]) ~= "table" then CellDB["crowdControls"] = {["disabled"]={}, ["custom"]={}} end

        if type(CellDB["actions"]) ~= "table" then
            CellDB["actions"] = I.GetDefaultActions()
        end
        Cell.vars.actions = I.ConvertActions(CellDB["actions"])

        Cell.version = GetAddOnMetadata("Cell", "version")
        Cell.versionNum = tonumber(string.match(Cell.version, "%d+"))
        F.Revise()
        F.CheckWhatsNew()
        F.RunSnippets()

        for _, roleOrClass in pairs(CellDB["layoutAutoSwitch"]) do
            for _, t in pairs(roleOrClass) do
                for groupType, layout in pairs(t) do
                    if layout ~= "hide" and not CellDB["layouts"][layout] then
                        t[groupType] = "default"
                    end
                end
            end
        end

        Cell.loaded = true
        Cell.Fire("AddonLoaded")
    end

end

Cell.vars.raidSetup = {
    ["TANK"]={["ALL"]=0},
    ["HEALER"]={["ALL"]=0},
    ["DAMAGER"]={["ALL"]=0},
}

function eventFrame:GROUP_ROSTER_UPDATE(skipFallbackUpdate)
    if IsInRaid() then
        if Cell.vars.groupType ~= "raid" then
            Cell.vars.groupType = "raid"
            F.Log("group", "|cffffbb77GroupTypeChanged:|r raid")
            Cell.Fire("GroupTypeChanged", "raid")
        end

        for _, t in pairs(Cell.vars.raidSetup) do
            for class in pairs(t) do
                if class == "ALL" then
                    t["ALL"] = 0
                else
                    t[class] = nil
                end
            end
        end

        for i = 1, GetNumGroupMembers() do

            local _, _, _, _, _, class, _, _, _, _, _, role = GetRaidRosterInfo(i)
            if not role or role == "NONE" then role = "DAMAGER" end

            Cell.vars.raidSetup[role]["ALL"] = Cell.vars.raidSetup[role]["ALL"] + 1

            if class then
                if not Cell.vars.raidSetup[role][class] then
                    Cell.vars.raidSetup[role][class] = 1
                else
                    Cell.vars.raidSetup[role][class] = Cell.vars.raidSetup[role][class] + 1
                end
            end
        end

        for i = GetNumGroupMembers()+1, 40 do
            Cell.unitButtons.raid.units["raid"..i] = nil
            _G["CellRaidFrameMember"..i] = nil
        end
        F.UpdateRaidSetup()

        Cell.unitButtons.party.units["player"] = nil
        Cell.unitButtons.party.units["pet"] = nil
        Cell.unitButtons.party.units["target"] = nil 
        for i = 1, 4 do
            Cell.unitButtons.party.units["party"..i] = nil
            Cell.unitButtons.party.units["partypet"..i] = nil
            Cell.unitButtons.party.units["party"..i.."target"] = nil 
        end

    elseif IsInGroup() then
        if Cell.vars.groupType ~= "party" then
            Cell.vars.groupType = "party"
            F.Log("group", "|cffffbb77GroupTypeChanged:|r party")
            Cell.Fire("GroupTypeChanged", "party")
        end

        for i = 1, 40 do
            Cell.unitButtons.raid.units["raid"..i] = nil
            _G["CellRaidFrameMember"..i] = nil
        end

        for i = GetNumGroupMembers(), 4 do
            Cell.unitButtons.party.units["party"..i] = nil
            Cell.unitButtons.party.units["partypet"..i] = nil
            Cell.unitButtons.party.units["party"..i.."target"] = nil 
        end

    else
        if Cell.vars.groupType ~= "solo" then
            Cell.vars.groupType = "solo"
            F.Log("group", "|cffffbb77GroupTypeChanged:|r solo")
            Cell.Fire("GroupTypeChanged", "solo")
        end

        for i = 1, 40 do
            Cell.unitButtons.raid.units["raid"..i] = nil
            _G["CellRaidFrameMember"..i] = nil
        end

        Cell.unitButtons.party.units["player"] = nil
        Cell.unitButtons.party.units["pet"] = nil
        Cell.unitButtons.party.units["target"] = nil 
        for i = 1, 4 do
            Cell.unitButtons.party.units["party"..i] = nil
            Cell.unitButtons.party.units["partypet"..i] = nil
            Cell.unitButtons.party.units["party"..i.."target"] = nil 
        end
    end

    if Cell.vars.hasPermission ~= F.HasPermission() or Cell.vars.hasPartyMarkPermission ~= F.HasPermission(true) then
        Cell.vars.hasPermission = F.HasPermission()
        Cell.vars.hasPartyMarkPermission = F.HasPermission(true)
        Cell.Fire("PermissionChanged")
        F.Log("group", "|cffbb00bbPermissionChanged")
    end

    if not skipFallbackUpdate then
        CellDB.fallbackGroupType = Cell.vars.groupType
    end
end

local inInstance

local function UpdateFallbackGroupType()
    if IsInRaid() then
        CellDB.fallbackGroupType = "raid"
    elseif IsInGroup() then
        CellDB.fallbackGroupType = "party"
    else
        CellDB.fallbackGroupType = "solo"
    end

    if Cell.vars.groupType ~= CellDB.fallbackGroupType then
        Cell.vars.groupType = CellDB.fallbackGroupType
        F.Log("group", "|cffffbb77GroupTypeChanged:|r", Cell.vars.groupType, "(fallback validation)")
        Cell.Fire("GroupTypeChanged", Cell.vars.groupType)
    end
end

function eventFrame:PLAYER_ENTERING_WORLD(isInitialLogin, isReloadingUi)

    F.Log("group", "|cffbbbbbb=== PLAYER_ENTERING_WORLD ===")
    Cell.vars.inMythic = false

    local isIn, iType = IsInInstance()
    instanceType = iType
    Cell.vars.inInstance = isIn
    Cell.vars.instanceType = iType

    C_Timer.After(1, UpdateFallbackGroupType)

    if isIn then
        F.Log("group", "|cffff1111*** Entered Instance:|r", iType)
        Cell.Fire("EnterInstance", iType)

        if (isInitialLogin or isReloadingUi) and CellDB.fallbackGroupType then
            F.Log("group", "|cffff1111*** Fallback:|r", Cell.vars.groupType, "->", CellDB.fallbackGroupType, CellDB.fallbackInMythic)
            Cell.vars.groupType = CellDB.fallbackGroupType
            Cell.vars.inMythic = CellDB.fallbackInMythic
            CellDB.fallbackGroupType = nil
            CellDB.fallbackInMythic = nil
            Cell.Fire("GroupTypeChanged", Cell.vars.groupType)
        else
            PreUpdateLayout()
        end
        inInstance = true

        if iType == "raid" and Cell.vars.groupType == "raid" then
            C_Timer.After(0.5, function()
                local difficultyID, difficultyName = select(3, GetInstanceInfo())
                Cell.vars.inMythic = difficultyID == 16
                CellDB.fallbackInMythic = Cell.vars.inMythic

                if Cell.vars.inMythic and Cell.vars.layoutGroupType ~= "raid_mythic" then
                    F.Log("group", "|cffff1111*** Switch to Mythic Raid layout|r")
                    Cell.Fire("EnterInstance", iType)
                    PreUpdateLayout()
                end
            end)
        else
            Cell.vars.inMythic = nil
        end

    elseif inInstance then
        F.Log("group", "|cffff1111*** Left Instance|r")
        Cell.Fire("LeaveInstance")
        PreUpdateLayout()
        inInstance = false

        if not InCombatLockdown() and not UnitAffectingCombat("player") then
            F.Log("group", "|cffbbbbbb--- LeftInstance: |cffff7777collectgarbage")
            collectgarbage("collect")
        end
    end

end

local function UpdateSpecVars()
    -- fix from MiliUI: 永恆（WoW Forever）沒有專精系統。playerSpecID 是整支 Cell 的存檔 key（點擊施法的
    -- 分專精設定檔、快速協助、快速施法、版面自動切換），要一個登入當下就拿得到、永遠不變、而且不會跟
    -- 別的職業撞的數字 → 用負的 classID（正式服的 specID 都是正數，不會撞；CellDB 是整個帳號共用的，
    -- 快速協助直接拿 specID 當 key，所以不能用 0 這種跨職業共用的值）。名稱／圖示顯示「沒有專精」；
    -- 角色只信隊伍指派的 UnitGroupRolesAssigned，沒指派就當 DAMAGER —— 主天賦樹推不出可靠的角色
    -- （德魯伊第三棵在 1.x 是恢復、正式服是守護者），而且全域 GetSpecialization 在永恆是 nil
    -- （Blizzard_DeprecatedSpecialization 不載入）。指派變了由 PLAYER_ROLES_ASSIGNED 再跑一次。
    if Cell.isForever then
        Cell.vars.playerSpecID = -Cell.vars.playerClassID
        Cell.vars.playerSpecName = L["No Spec"]
        Cell.vars.playerSpecIcon = 134400
        local role = F.Desecret(UnitGroupRolesAssigned("player"))
        if role ~= "TANK" and role ~= "HEALER" then role = "DAMAGER" end
        Cell.vars.playerSpecRole = role
        return
    end
    Cell.vars.playerSpecID, Cell.vars.playerSpecName, _, Cell.vars.playerSpecIcon, Cell.vars.playerSpecRole = GetSpecializationInfo(GetSpecialization())
    if not Cell.vars.playerSpecName or Cell.vars.playerSpecName == "" then
        Cell.vars.playerSpecName = L["No Spec"]
        Cell.vars.playerSpecIcon = 134400
    end
end

function eventFrame:PLAYER_LOGIN()
    F.Log("group", "|cffbbbbbb=== PLAYER_LOGIN ===")
    eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
    eventFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
    eventFrame:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
    eventFrame:RegisterEvent("UI_SCALE_CHANGED")
    if Cell.isForever then
        -- fix from MiliUI: 永恆沒有專精，playerSpecRole 來自隊伍指派（見 UpdateSpecVars），指派變了要重算
        eventFrame:RegisterEvent("PLAYER_ROLES_ASSIGNED")
        -- ⚠ 這裡不要主動呼叫 eventFrame:ACTIVE_TALENT_GROUP_CHANGED()。它會當場 Fire("SpecChanged") →
        -- PreUpdateLayout → F.UpdateLayout，而這個時間點 Cell.vars.groupType／playerNameShort 都還沒設
        -- （在下面才設），UpdateIndicators 拿 nil 當 activeLayouts 的 key 直接報錯，PLAYER_LOGIN 後半整段
        -- 跟著不跑（2026-11-05 永恆實機：UnitButton「table index is nil」＋ Nicknames 連鎖報錯）。
        -- 第一次 UpdateSpecVars 由下面那行無條件的 UpdateSpecVars() 負責（永恆給 playerSpecID = -classID），
        -- 接著 GROUP_ROSTER_UPDATE(true) 照正式服的順序排版面，不需要另外補事件。
    end

    Cell.vars.playerNameShort = GetUnitName("player")
    Cell.vars.playerNameFull = F.UnitFullName("player")

    if GetBattlegroundInfo then
        for i = 1, GetNumBattlegroundTypes() do
            local bgName, _, _, _, _, _, bgId, maxPlayers = GetBattlegroundInfo(i)
            if bgId then
                bgMaxPlayers[bgId] = maxPlayers
            end
        end
    end

    Cell.vars.playerGUID = UnitGUID("player")

    UpdateSpecVars()

    eventFrame:GROUP_ROSTER_UPDATE(true)

    Cell.Fire("UpdateClickCastings")

    Cell.Fire("UpdateAppearance")
    Cell.UpdateOptionsFont(CellDB["appearance"]["optionsFontSizeOffset"], CellDB["appearance"]["useGameFont"])
    Cell.UpdateAboutFont(CellDB["appearance"]["optionsFontSizeOffset"])

    Cell.Fire("UpdateTools")

    Cell.Fire("UpdateQuickCast")

    Cell.Fire("UpdateRaidDebuffs")

    if CellDB["general"]["hideBlizzardParty"] then F.HideBlizzardParty() end
    if CellDB["general"]["hideBlizzardRaid"] then F.HideBlizzardRaid() end
    if CellDB["general"]["hideBlizzardRaidManager"] then F.HideBlizzardRaidManager() end

    Cell.Fire("UpdateMenu")

    Cell.Fire("UpdateCLEU")

    I.UpdateDefensives(CellDB["defensives"])
    I.UpdateExternals(CellDB["externals"])
    I.UpdateOffensives(CellDB["offensives"])
    I.UpdateCrowdControls(CellDB["crowdControls"])

    Cell.Fire("UpdatePixelPerfect")

    F.UpdateFramePriority()
end

local function UpdatePixels()
    if not InCombatLockdown() then
        F.Log("layout", "UI_SCALE_CHANGED: ", UIParent:GetScale(), CellParent:GetEffectiveScale())
        Cell.Fire("UpdatePixelPerfect")
        Cell.Fire("UpdateAppearance", "scale")
    end
end

local updatePixelsTimer
local function DelayedUpdatePixels()
    if updatePixelsTimer then
        updatePixelsTimer:Cancel()
    end
    updatePixelsTimer = C_Timer.NewTimer(1, UpdatePixels)
end

function eventFrame:UI_SCALE_CHANGED()
    DelayedUpdatePixels()
end

hooksecurefunc(UIParent, "SetScale", DelayedUpdatePixels)

local checkSpecFrame = CreateFrame("Frame")
checkSpecFrame:SetScript("OnEvent", function()
    eventFrame:ACTIVE_TALENT_GROUP_CHANGED()
end)

local prevSpec
function eventFrame:ACTIVE_TALENT_GROUP_CHANGED()

    if InCombatLockdown() then
        checkSpecFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end

    local spec
    if Cell.isForever then
        -- fix from MiliUI: 永恆（WoW Forever）沒有專精。全域 GetSpecialization 是 nil
        -- （Blizzard_DeprecatedSpecialization 不載入），C_SpecializationInfo 版回的是主天賦樹索引、
        -- 沒點天賦時是 nil；這裡只拿它當「有沒有變」的訊號，nil 收成 0 讓第一次一定跟 prevSpec 不同，
        -- UpdateSpecVars 才會跑
        local CSI = C_SpecializationInfo
        spec = (CSI and CSI.GetSpecialization and CSI.GetSpecialization()) or 0
    else
        spec = GetSpecialization()
    end
    if prevSpec ~= spec then
        prevSpec = spec
        F.Log("group", "|cffbbbbbb=== ACTIVE_TALENT_GROUP_CHANGED ===")

        UpdateSpecVars()

        if not Cell.vars.playerSpecID or Cell.vars.playerSpecID == 0 then

            prevSpec = nil
            checkSpecFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
            F.Log("group", "|cffffbb77SpecChanged:|r FAILED")
        else
            checkSpecFrame:UnregisterEvent("PLAYER_ENTERING_WORLD")
            checkSpecFrame:UnregisterEvent("PLAYER_REGEN_ENABLED")
            F.Log("group", "|cffffbb77SpecChanged:|r", Cell.vars.playerSpecID, Cell.vars.playerSpecRole)
            if not CellDB["clickCastings"][Cell.vars.playerClass]["useCommon"] then
                Cell.Fire("UpdateClickCastings")
            end
            Cell.Fire("SpecChanged", Cell.vars.playerSpecID, Cell.vars.playerSpecRole)
        end
    end
end

-- fix from MiliUI: 永恆（WoW Forever）專用（PLAYER_LOGIN 只在永恆註冊）。隊伍裡的角色指派變了，
-- playerSpecRole 跟著變，版面自動切換（依角色）才會換到對的版面。
function eventFrame:PLAYER_ROLES_ASSIGNED()
    if not Cell.isForever then return end
    if InCombatLockdown() then
        -- 脫戰後走 ACTIVE_TALENT_GROUP_CHANGED 那條重算；prevSpec 清掉它才會真的跑 UpdateSpecVars
        prevSpec = nil
        checkSpecFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    local before = Cell.vars.playerSpecRole
    UpdateSpecVars()
    if Cell.vars.playerSpecRole ~= before then
        F.Log("group", "|cffffbb77RoleChanged:|r", Cell.vars.playerSpecRole)
        Cell.Fire("SpecChanged", Cell.vars.playerSpecID, Cell.vars.playerSpecRole)
    end
end

eventFrame:SetScript("OnEvent", function(self, event, ...)
    self[event](self, ...)
end)

SLASH_CELL1 = "/cell"
function SlashCmdList.CELL(msg, editbox)
    local command, rest = msg:match("^(%S*)%s*(.-)$")
    command = strlower(command or "")

    local rawRest = rest or ""
    rest = strlower(rest or "")

    if command == "" or command == "options" or command == "option" or command == "opt" then
        F.ShowOptionsFrame()

    elseif command == "healers" then
        F.FirstRun()

    elseif command == "debug" then
        -- fix from MiliUI: 除錯主控台
        F.ToggleDebugConsole()

    elseif command == "aura" then
        -- fix from MiliUI: 光環容器除錯工具，/cab 的正式入口（/cab 保留當簡寫）
        SlashCmdList["CELLAURACONTAINER"](rawRest)

    elseif command == "rescale" then
        CellDB["appearance"]["scale"] = P.GetRecommendedScale()
        ReloadUI()

    elseif command == "reset" then
        if rest == "position" then
            Cell.frames.anchorFrame:ClearAllPoints()
            Cell.frames.anchorFrame:SetPoint("TOPLEFT", CellParent, "CENTER")
            Cell.vars.currentLayoutTable["position"] = {}
            P.ClearPoints(Cell.frames.readyAndPullFrame)
            Cell.frames.readyAndPullFrame:SetPoint("TOPRIGHT", CellParent, "CENTER")
            CellDB["tools"]["readyAndPull"][4] = {}
            P.ClearPoints(Cell.frames.raidMarksFrame)
            Cell.frames.raidMarksFrame:SetPoint("BOTTOMRIGHT", CellParent, "CENTER")
            CellDB["tools"]["marks"][4] = {}
            P.ClearPoints(Cell.frames.buffTrackerFrame)
            Cell.frames.buffTrackerFrame:SetPoint("BOTTOMLEFT", CellParent, "CENTER")
            CellDB["tools"]["buffTracker"][4] = {}

            CellDB["tools"]["clickCastingHints"]["position"] = {}
            CellDB["tools"]["clickCastingHints"]["legacyAnchor"] = nil
            CellDB["tools"]["clickCastingHints"]["snap"] = true
            Cell.Fire("UpdateTools", "clickCastingHints")

        elseif rest == "all" then
            Cell.frames.anchorFrame:ClearAllPoints()
            Cell.frames.anchorFrame:SetPoint("TOPLEFT", CellParent, "CENTER")
            Cell.frames.readyAndPullFrame:ClearAllPoints()
            Cell.frames.readyAndPullFrame:SetPoint("TOPRIGHT", CellParent, "CENTER")
            Cell.frames.raidMarksFrame:ClearAllPoints()
            Cell.frames.raidMarksFrame:SetPoint("BOTTOMRIGHT", CellParent, "CENTER")
            Cell.frames.buffTrackerFrame:ClearAllPoints()
            Cell.frames.buffTrackerFrame:SetPoint("BOTTOMLEFT", CellParent, "CENTER")

            Cell.frames.clickCastingHintsFrame:ClearAllPoints()
            Cell.frames.clickCastingHintsFrame:SetPoint("TOPLEFT", CellParent, "CENTER")
            CellDB = nil
            ReloadUI()

        elseif rest == "layouts" then
            CellDB["layouts"] = nil
            ReloadUI()

        elseif rest == "clickcastings" then
            CellDB["clickCastings"] = nil
            ReloadUI()

        elseif rest == "raiddebuffs" then
            CellDB["raidDebuffs"] = nil
            ReloadUI()

        elseif rest == "snippets" then
            CellDB["snippets"] = {}
            CellDB["snippets"][0] = F.GetDefaultSnippet()
            ReloadUI()

        elseif rest == "quickassist" then
            CellDB["quickAssist"][Cell.vars.playerSpecID] = nil
            ReloadUI()
        end

    elseif command == "report" then
        rest = tonumber(rest:format("%d"))
        if rest and rest >= 0 and rest <= 40 then
            if rest == 0 then
                F.Print(L["Cell will report all deaths during a raid encounter."])
            else
                F.Print(string.format(L["Cell will report first %d deaths during a raid encounter."], rest))
            end
            CellDB["tools"]["deathReport"][2] = rest
            Cell.Fire("UpdateTools", "deathReport")
        else
            F.Print(L["A 0-40 integer is required."])
        end

    else

        F.Print(L["Available slash commands"]..":\n"..
            "|cFFFFB5C5/cell|r, |cFFFFB5C5/cell options|r, |cFFFFB5C5/cell opt|r: "..L["show Cell options frame"]..".\n"..
            "|cFFFFB5C5/cell cmd|r, |cFFFFB5C5/cell command|r: "..L["show this command list"]..".\n"..
            "|cFFFFB5C5/cell healers|r: "..L["create a \"Healers\" indicator"]..".\n"..
            "|cFFFFB5C5/cell rescale|r: "..strlower(L["Apply Recommended Scale"])..".\n"..
            "|cFFFFB5C5/cell debug|r: "..L["toggle the debug console"]..".\n"..
            "|cFFFFB5C5/cell aura|r: "..L["aura display diagnostics (inspect, gate, test...)"]..".\n"..
            "|cFFFF7777"..L["These \"reset\" commands below affect all your characters in this account"]..".|r\n"..
            "|cFFFFB5C5/cell reset position|r: "..L["reset Cell position"]..".\n"..
            "|cFFFFB5C5/cell reset layouts|r: "..L["reset all Layouts and Indicators"]..".\n"..
            "|cFFFFB5C5/cell reset clickcastings|r: "..L["reset all Click-Castings"]..".\n"..
            "|cFFFFB5C5/cell reset raiddebuffs|r: "..L["reset all Raid Debuffs"]..".\n"..
            "|cFFFFB5C5/cell reset snippets|r: "..L["reset all Code Snippets"]..".\n"..
            "|cFFFFB5C5/cell reset quickassist|r: "..L["reset Quick Assist for current spec"]..".\n"..
            "|cFFFFB5C5/cell reset all|r: "..L["reset all Cell settings"].."."
        )
    end
end

function Cell_OnAddonCompartmentClick()
    F.ShowOptionsFrame()
end

do
    local probeFrame = CreateFrame("Frame")
    probeFrame:RegisterEvent("PLAYER_LOGIN")
    probeFrame:SetScript("OnEvent", function(self)
        self:UnregisterAllEvents()
        self:SetScript("OnEvent", nil)
        local probe = _G.MiliUITraceProbe
        if type(probe) ~= "table" or type(probe.Wanted) ~= "function" then return end
        local ok, wanted = pcall(probe.Wanted)
        if not (ok and wanted) then return end
        for _, m in ipairs({ Cell.AuraDisplay, Cell.bFuncs }) do
            if type(m) == "table" and type(m._TraceProbe) == "function" then
                pcall(m._TraceProbe, probe)
            end
        end
    end)
end
