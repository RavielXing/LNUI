local _, MySlot = ...
local L = MySlot.L
local crc32 = MySlot.crc32
local base64 = MySlot.base64
local pblua = MySlot.luapb
local _MySlot = pblua.load_proto_ast(MySlot.ast)
local MYSLOT_AUTHOR = "Boshi Lian <farmer1992@gmail.com>"
local MYSLOT_VER = 42
local PickupSpell = C_Spell and C_Spell.PickupSpell or _G.PickupSpell
local PickupItem = C_Item and C_Item.PickupItem or _G.PickupItem
local GetSpellInfo = C_Spell and C_Spell.GetSpellName or _G.GetSpellInfo
local GetSpellLink = C_Spell and C_Spell.GetSpellLink or _G.GetSpellLink
local PickupSpellBookItem = C_SpellBook and C_SpellBook.PickupSpellBookItem or _G.PickupSpellBookItem
local GetAddOnMetadata = (C_AddOns and C_AddOns.GetAddOnMetadata) and C_AddOns.GetAddOnMetadata or _G.GetAddOnMetadata
local GetFlyoutInfo = _G.GetFlyoutInfo or function() return nil end
local MacroConsts = _G.Constants and _G.Constants.MacroConsts
local MAX_ACCOUNT_MACROS = _G.MAX_ACCOUNT_MACROS
    or (MacroConsts and MacroConsts.MAX_ACCOUNT_MACROS) or 120
local MAX_CHARACTER_MACROS = _G.MAX_CHARACTER_MACROS
    or (MacroConsts and MacroConsts.MAX_CHARACTER_MACROS) or 30
local MYSLOT_LINE_SEP = IsWindowsClient() and "\r\n" or "\n"
local MYSLOT_MAX_ACTIONBAR = 180
local MYSLOT_SPELL = _MySlot.Slot.SlotType.SPELL
local MYSLOT_COMPANION = _MySlot.Slot.SlotType.COMPANION
local MYSLOT_ITEM = _MySlot.Slot.SlotType.ITEM
local MYSLOT_MACRO = _MySlot.Slot.SlotType.MACRO
local MYSLOT_FLYOUT = _MySlot.Slot.SlotType.FLYOUT
local MYSLOT_EQUIPMENTSET = _MySlot.Slot.SlotType.EQUIPMENTSET
local MYSLOT_EMPTY = _MySlot.Slot.SlotType.EMPTY
local MYSLOT_SUMMONPET = _MySlot.Slot.SlotType.SUMMONPET
local MYSLOT_SUMMONMOUNT = _MySlot.Slot.SlotType.SUMMONMOUNT
local MYSLOT_OUTFIT = _MySlot.Slot.SlotType.OUTFIT
local MYSLOT_NOTFOUND = "notfound"
MySlot.SLOT_TYPE = {
    ["spell"] = MYSLOT_SPELL,
    ["companion"] = MYSLOT_COMPANION,
    ["macro"] = MYSLOT_MACRO,
    ["item"] = MYSLOT_ITEM,
    ["flyout"] = MYSLOT_FLYOUT,
    ["petaction"] = MYSLOT_EMPTY,
    ["futurespell"] = MYSLOT_EMPTY,
    ["equipmentset"] = MYSLOT_EQUIPMENTSET,
    ["summonpet"] = MYSLOT_SUMMONPET,
    ["summonmount"] = MYSLOT_SUMMONMOUNT,
    ["outfit"] = MYSLOT_OUTFIT,
    [MYSLOT_NOTFOUND] = MYSLOT_EMPTY,
}
local MYSLOT_BIND_CUSTOM_FLAG = 0xFFFF
local geterrorhandler = _G.geterrorhandler or function() return print end

local function MaybeYield(progress)
    local co, isMain = coroutine.running()

    if co and not isMain then
        coroutine.yield(progress)
    end
end

function MySlot:RunAsync(fn, onProgress, onDone)

    if not (C_Timer and C_Timer.After) then
        local ok, err = pcall(fn)

        if not ok then
            geterrorhandler()(err)
        end

        if onProgress then onProgress(1) end
        if onDone then onDone(ok) end

        return
    end

    local co = coroutine.create(fn)

    local function step()
        local ok, progress = coroutine.resume(co)

        if not ok then
            geterrorhandler()(progress)
            if onDone then onDone(false) end

            return
        end

        if coroutine.status(co) == "dead" then
            if onProgress then onProgress(1) end
            if onDone then onDone(true) end

            return
        end

        if onProgress and type(progress) == "number" then
            onProgress(progress)
        end

        C_Timer.After(0, step)
    end

    step()
end

local function MergeTable(target, source)

    if source then
        assert(type(target) == 'table' and type(source) == 'table')
        local n = 0

        for _, b in ipairs(source) do
            assert(b < 256)
            target[#target + 1] = b
            n = n + 1

            if n % 1024 == 0 then
                MaybeYield()
            end
        end

        return #source
    else
        return 0
    end
end

local function StringToTable(s)

    if type(s) ~= 'string' then
        return {}
    end

    local r = {}

    for i = 1, string.len(s) do
        r[#r + 1] = string.byte(s, i)

        if i % 1024 == 0 then
            MaybeYield()
        end
    end

    return r
end

local function TableToString(s)

    if type(s) ~= 'table' then
        return ''
    end

    local t = {}
    local n = 0

    for _, c in pairs(s) do
        t[#t + 1] = string.char(c)
        n = n + 1

        if n % 1024 == 0 then
            MaybeYield()
        end
    end

    return table.concat(t)
end

local function CreateSpellOverrideMap()
    local spellOverride = {}

    if C_SpellBook and C_SpellBook.GetNumSpellBookSkillLines then
        for skillLineIndex = 1, C_SpellBook.GetNumSpellBookSkillLines() do
            local skillLineInfo = C_SpellBook.GetSpellBookSkillLineInfo(skillLineIndex)

            for i = 1, skillLineInfo.numSpellBookItems do
                local spellIndex = skillLineInfo.itemIndexOffset + i
                local spellType, id, spellId = C_SpellBook.GetSpellBookItemType(spellIndex, Enum.SpellBookSpellBank.Player)

                if spellId then
                    local newid = C_Spell.GetOverrideSpell(spellId)

                    if newid ~= spellId then
                        spellOverride[newid] = spellId
                    end
                elseif spellType == Enum.SpellBookItemType.Flyout then
                    local _, _, numSlots, isKnown = GetFlyoutInfo(id);

                    if isKnown and (numSlots > 0) then
                        for k = 1, numSlots do
                            local spellID, overrideSpellID = GetFlyoutSlotInfo(id, k)
                            spellOverride[overrideSpellID] = spellID
                        end
                    end
                end
            end
        end

        if GetNumSpecGroups and GetTalentInfo and MAX_TALENT_TIERS and NUM_TALENT_COLUMNS then
            local isInspect = false

            for specIndex = 1, GetNumSpecGroups(isInspect) do
                for tier = 1, MAX_TALENT_TIERS do
                    for column = 1, NUM_TALENT_COLUMNS do
                        local spellId = select(6, GetTalentInfo(tier, column, specIndex))

                        if spellId then
                            local newid = C_Spell.GetOverrideSpell(spellId)

                            if newid ~= spellId then
                                spellOverride[newid] = spellId
                            end
                        end
                    end
                end
            end
        end

        if C_SpecializationInfo and C_SpecializationInfo.GetPvpTalentSlotInfo and GetPvpTalentInfoByID then
            for pvpTalentSlot = 1, 3 do
                local slotInfo = C_SpecializationInfo.GetPvpTalentSlotInfo(pvpTalentSlot)

                if slotInfo ~= nil then
                    for i, pvpTalentID in ipairs(slotInfo.availableTalentIDs) do
                        local spellId = select(6, GetPvpTalentInfoByID(pvpTalentID))

                        if spellId then
                            local newid = C_Spell.GetOverrideSpell(spellId)

                            if newid ~= spellId then
                                spellOverride[newid] = spellId
                            end
                        end
                    end
                end
            end
        end
    end

    return spellOverride
end

function MySlot:Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage("|CFFFF0000<|r|CFFFFD100Myslot|r|CFFFF0000>|r" .. (msg or "nil"))
end

function MySlot:GetMacroInfo(macroId)
    local name, iconTexture, body  = GetMacroInfo(macroId)

    if not name then
        return nil
    end

    iconTexture = gsub(strupper(iconTexture or "INV_Misc_QuestionMark"), "INTERFACE\\ICONS\\", "")
    local msg = _MySlot.Macro()
    msg.id = macroId
    msg.icon = iconTexture
    msg.name = name
    msg.body = body

    return msg
end

function MySlot:GetActionInfo(slotId)
    local slotType, index, subType = GetActionInfo(slotId)
    local strindexOverride = nil

    if MySlot.SLOT_TYPE[slotType] == MYSLOT_EQUIPMENTSET then
        for i = 0, C_EquipmentSet.GetNumEquipmentSets() do
            if C_EquipmentSet.GetEquipmentSetInfo(i) == index then
                index = i
                break
            end
        end
    elseif MySlot.SLOT_TYPE[slotType] == MYSLOT_OUTFIT then
        if C_TransmogOutfitInfo and C_TransmogOutfitInfo.GetOutfitInfo then
            local outfitInfo = C_TransmogOutfitInfo.GetOutfitInfo(index)

            if outfitInfo then
                strindexOverride = outfitInfo.name
            end
        end
    elseif not MySlot.SLOT_TYPE[slotType] then
        if slotType then
            self:Print(L["[WARN] Ignore unsupported Slot Type [ %s ] , contact %s please"]:format(slotType, MYSLOT_AUTHOR))
        end

        return nil
    elseif slotType == "macro" and subType then
        PickupAction(slotId)
        _, index = GetCursorInfo()
        PlaceAction(slotId)
    elseif slotType == "spell" and subType == "assistedcombat" then
        index = C_AssistedCombat.GetActionSpell()
    elseif not index then
        return nil
    end

    local msg = _MySlot.Slot()
    msg.id = slotId
    msg.type = MySlot.SLOT_TYPE[slotType]

    if type(index) == 'string' then
        msg.strindex = index
        msg.index = 0
    else
        msg.index = index
    end

    if strindexOverride then
        msg.strindex = strindexOverride
    end

    return msg
end

function MySlot:GetPetActionInfo(slotId)
    local name, _, isToken, _, _, _, spellID = GetPetActionInfo(slotId)
    local msg = _MySlot.Slot()
    msg.id = slotId
    msg.type = MYSLOT_SPELL

    if isToken then
        msg.strindex = name
        msg.index = 0
    elseif spellID then
        msg.index = spellID
    elseif not name then
        msg.index = 0
        msg.type = MYSLOT_EMPTY
    else
        return nil
    end

    return msg
end

local function KeyToByte(key, command)

    if not key then
        return nil
    end

    local mod = nil
    local _, _, _mod, _key = string.find(key, "(.+)-(.+)")

    if _mod and _key then
        mod, key = _mod, _key
    end

    mod = mod or "NONE"
    local modCode, modMask = MySlot:EncodeModKey(mod)

    if not modCode then
        MySlot:Print(L["[WARN] Ignore unsupported Key Binding [ %s ] , contact %s please"]:format(mod, MYSLOT_AUTHOR))

        return nil
    end

    local msg = _MySlot.Key()

    if MySlot.KEYS[key] then
        msg.key = MySlot.KEYS[key]
    else
        msg.key = MySlot.KEYS["KEYCODE"]
        msg.keycode = key
    end

    msg.mod = modCode
    msg.modmask = modMask

    return msg
end

function MySlot:GetBindingKind(key)
    local gamepad

    if IsBindingForGamePad then
        gamepad = IsBindingForGamePad(key)
    else
        gamepad = key:find("^PAD") or key:find("%-PAD")
    end

    return gamepad and "GAMEPAD" or "KEYBOARD"
end

function MySlot:IsBindingKeyIgnored(opt, key)

    if not opt then
        return false
    end

    if opt.ignoreBinding then
        return true
    end

    return opt.ignoreBindings ~= nil and opt.ignoreBindings[self:GetBindingKind(key)] == true
end

function MySlot:GetBindingInfo(index, opt)
    local _command = GetBinding(index, true)
    local allKeys = { select(3, GetBinding(index, true)) }

    if not _command then
        return
    end

    local command = MySlot.BINDS[_command]
    local msg = _MySlot.Bind()

    if not command then
        msg.command = _command
        command = MYSLOT_BIND_CUSTOM_FLAG
    end

    msg.id = command
    local kept = {}

    for i = 1, table.maxn(allKeys) do
        local key = allKeys[i]

        if key and not self:IsBindingKeyIgnored(opt, key) then
            local k = KeyToByte(key)

            if k then
                kept[#kept + 1] = k
            end
        end
    end

    msg.key1 = kept[1]
    msg.key2 = kept[2]

    for i = 3, #kept do
        msg.keys = msg.keys or {}
        table.insert(msg.keys, kept[i])
    end

    if msg.key1 or msg.key2 or msg.keys then
        return msg
    else
        return nil
    end
end

function MySlot:GetTalentString()

    if GetTalentTabInfo then
        if tonumber(select(3, GetTalentTabInfo(1)), 10) then
            return select(3, GetTalentTabInfo(1)) ..  "/" .. select(3, GetTalentTabInfo(2)) .. "/" .. select(3, GetTalentTabInfo(3))
        end

        if tonumber(select(5, GetTalentTabInfo(1)), 10) then
            return select(5, GetTalentTabInfo(1)) ..  "/" .. select(5, GetTalentTabInfo(2)) .. "/" .. select(5, GetTalentTabInfo(3))
        end
    end

    if PlayerSpellsFrame_LoadUI then
        return self:GetActiveTalentString()
    end

    return nil
end

local TALENT_STRING_MIN_INTERFACE = 100000

function MySlot:IsTalentStringSupported()
    return (select(4, GetBuildInfo()) or 0) >= TALENT_STRING_MIN_INTERFACE
end

local MYSLOT_TALENT_STRING_MIN_LEN = 20

local function IsLoadoutString(value)
    return #value >= MYSLOT_TALENT_STRING_MIN_LEN and value:match("^[%w%+/=]+$") ~= nil
end

function MySlot:ParseTalentString(text)

    if type(text) ~= "string" then
        return nil
    end

    local label = type(TALENTS) == "string" and TALENTS or "Talents"
    local guess

    for line in text:gmatch("[^\r\n]+") do
        local first = line:sub(1, 1)

        if first == "#" then
            local key, value = line:match("^#%s*(.-)%s*:%s*(.-)%s*$")

            if value and IsLoadoutString(value) then
                if key == label or key == "Talents" then
                    return value
                end

                guess = guess or value
            end
        elseif first ~= "@" and strtrim(line) ~= "" then
            break
        end
    end

    return guess
end

local MYSLOT_TALENT_LOADOUT_NAME = "Myslot"
local MYSLOT_TALENT_APPLY_TIMEOUT = 30
local talentCodec

local function GetTalentCodec()

    if not talentCodec then
        if PlayerSpellsFrame_LoadUI then
            PlayerSpellsFrame_LoadUI()
        end

        if ClassTalentImportExportMixin and CreateFromMixins then
            talentCodec = CreateFromMixins(ClassTalentImportExportMixin)
        end
    end

    return talentCodec
end

local function CurrentSpecID()
    local index = GetSpecialization and GetSpecialization()

    return index and GetSpecializationInfo(index) or nil
end

local function IsTalentWindowShown()
    return PlayerSpellsFrame and PlayerSpellsFrame:IsShown() or false
end

local function ActiveTreeID(configID, specID)
    local configInfo = configID and C_Traits.GetConfigInfo(configID)

    return configInfo and configInfo.treeIDs and configInfo.treeIDs[1]
        or (configID and specID and C_ClassTalents.GetTraitTreeForSpec(specID))
end

function MySlot:GetActiveTalentString()
    local codec = GetTalentCodec()

    if not (codec and ExportUtil and ExportUtil.MakeExportDataStream and C_Traits and C_ClassTalents) then
        return nil
    end

    local configID = C_ClassTalents.GetActiveConfigID()
    local specID = CurrentSpecID()
    local treeID = ActiveTreeID(configID, specID)

    if not (configID and specID and treeID) then
        return nil
    end

    local ok, str = pcall(function()
        local stream = ExportUtil.MakeExportDataStream()
        codec:WriteLoadoutHeader(stream, C_Traits.GetLoadoutSerializationVersion(), specID, C_Traits.GetTreeHash(treeID))
        codec:WriteLoadoutContent(stream, configID, treeID)

        return stream:GetExportString()
    end)

    return ok and str or nil
end

local function ReadTalentSelections(str)
    local codec = GetTalentCodec()

    if not (codec and ExportUtil and C_Traits and C_ClassTalents) then
        return nil
    end

    local ok, specID, content, treeID, configID = pcall(function()
        local stream = ExportUtil.MakeImportDataStream(str)
        local headerValid, serializationVersion, specID = codec:ReadLoadoutHeader(stream)

        if not headerValid or serializationVersion ~= C_Traits.GetLoadoutSerializationVersion() then
            return nil
        end

        local treeID, configID

        if specID == CurrentSpecID() then
            configID = C_ClassTalents.GetActiveConfigID()
            treeID = ActiveTreeID(configID, specID)
        end

        treeID = treeID or C_ClassTalents.GetTraitTreeForSpec(specID)

        if not treeID then
            return nil
        end

        return specID, codec:ReadLoadoutContent(stream, treeID), treeID, configID
    end)

    if not ok or type(content) ~= "table" then
        return nil
    end

    return specID, content, treeID, configID
end

local function TalentNodeMaxRanks(treeID, configID, index)

    if not (configID and C_Traits.GetTreeNodes and C_Traits.GetNodeInfo) then
        return nil
    end

    local ok, maxRanks = pcall(function()
        local nodeID = C_Traits.GetTreeNodes(treeID)[index]
        local info = nodeID and C_Traits.GetNodeInfo(configID, nodeID)

        return info and info.maxRanks
    end)

    if ok and type(maxRanks) == "number" and maxRanks > 0 then
        return maxRanks
    end

    return nil
end

local function TalentNodeRanks(node, maxRanks)

    if node.isPartiallyRanked then
        return node.partialRanksPurchased
    end

    return maxRanks or "max"
end

local function IsSameTalentNode(a, b, maxRanksOf)

    if not a.isNodeSelected or not b.isNodeSelected then
        return (not a.isNodeSelected) == (not b.isNodeSelected)
    end

    if (not a.isNodeGranted) ~= (not b.isNodeGranted) or (not a.isChoiceNode) ~= (not b.isChoiceNode) then
        return false
    end

    if a.isChoiceNode and a.choiceNodeSelection ~= b.choiceNodeSelection then
        return false
    end

    if a.isNodeGranted then
        return true
    end

    if a.isPartiallyRanked and b.isPartiallyRanked then
        return a.partialRanksPurchased == b.partialRanksPurchased
    end

    if not a.isPartiallyRanked and not b.isPartiallyRanked then
        return true
    end

    local maxRanks = maxRanksOf()

    return TalentNodeRanks(a, maxRanks) == TalentNodeRanks(b, maxRanks)
end

function MySlot:IsSameTalentString(a, b)

    if a == b then
        return true
    end

    if type(a) ~= "string" or type(b) ~= "string" or not self:IsTalentStringSupported() then
        return false
    end

    local specA, nodesA, treeID, configID = ReadTalentSelections(a)
    local specB, nodesB = ReadTalentSelections(b)

    if not (nodesA and nodesB) or specA ~= specB or #nodesA ~= #nodesB then
        return false
    end

    for i, nodeA in ipairs(nodesA) do
        local maxRanksOf = function() return TalentNodeMaxRanks(treeID, configID, i) end

        if not IsSameTalentNode(nodeA, nodesB[i], maxRanksOf) then
            return false
        end
    end

    return true
end

local pendingTalentApply
local pendingTalentDelete
local talentEventFrame
local OnTalentEvent

local function GetTalentEventFrame()

    if not talentEventFrame then
        talentEventFrame = CreateFrame("Frame")
        talentEventFrame:SetScript("OnEvent", function(...)
            OnTalentEvent(...)
        end)
    end

    return talentEventFrame
end

local function FinishTalentApply(ok, err)
    local pending = pendingTalentApply
    pendingTalentApply = nil

    if talentEventFrame then
        talentEventFrame:UnregisterEvent("TRAIT_CONFIG_CREATED")
        talentEventFrame:UnregisterEvent("TRAIT_CONFIG_UPDATED")
    end

    if pending and pending.onDone then
        pending.onDone(ok, err)
    end
end

local MYSLOT_TALENT_DELETE_TIMEOUT = 2

local function FinishTalentDelete()
    local job = pendingTalentDelete
    pendingTalentDelete = nil

    if talentEventFrame then
        talentEventFrame:UnregisterEvent("TRAIT_CONFIG_DELETED")
    end

    if job and job.onDone then
        job.onDone(job.deleted, job.failed)
    end
end

local function DeleteNextTalentLoadout(job)

    while pendingTalentDelete == job do
        job.index = job.index + 1
        local configID = job.configIDs[job.index]

        if not configID then
            FinishTalentDelete()

            return
        end

        job.current = configID
        local called, requested = pcall(C_ClassTalents.DeleteConfig, configID)

        if not called then
            job.failed = job.failed + 1
        elseif C_Timer and C_Timer.After then
            local step = job.index
            C_Timer.After(MYSLOT_TALENT_DELETE_TIMEOUT, function()

                if pendingTalentDelete == job and job.index == step then
                    job.failed = job.failed + 1
                    DeleteNextTalentLoadout(job)
                end
            end)

            return
        elseif requested then
            job.deleted = job.deleted + 1
        else
            job.failed = job.failed + 1
        end
    end
end

local function OnTalentLoadoutDeleted(configID)
    local job = pendingTalentDelete

    if not job or configID ~= job.current then
        return
    end

    job.current = nil
    job.deleted = job.deleted + 1
    DeleteNextTalentLoadout(job)
end

local function FindMyslotTalentLoadouts(specIDs)
    local configIDs = {}
    local active = C_ClassTalents.GetActiveConfigID()

    for _, specID in ipairs(specIDs) do
        for _, configID in ipairs(C_ClassTalents.GetConfigIDsBySpecID(specID) or {}) do
            local info = C_Traits.GetConfigInfo(configID)

            if configID ~= active and info and info.name == MYSLOT_TALENT_LOADOUT_NAME then
                configIDs[#configIDs + 1] = configID
            end
        end
    end

    return configIDs
end

local function StartTalentDelete(configIDs, onDone)
    local job = {
        configIDs = configIDs,
        index = 0,
        deleted = 0,
        failed = 0,
        onDone = onDone,
    }
    pendingTalentDelete = job
    GetTalentEventFrame():RegisterEvent("TRAIT_CONFIG_DELETED")
    DeleteNextTalentLoadout(job)
end

local function OnTalentLoadoutReady(pending)

    if pendingTalentApply == pending then
        FinishTalentApply(true)
    end
end

OnTalentEvent = function(_, event, ...)

    if event == "TRAIT_CONFIG_DELETED" then
        OnTalentLoadoutDeleted(...)

        return
    end

    local pending = pendingTalentApply

    if not pending then
        return
    end

    if event == "TRAIT_CONFIG_CREATED" then
        local configInfo = ...

        if pending.configID or not configInfo or configInfo.name ~= MYSLOT_TALENT_LOADOUT_NAME then
            return
        end

        if Enum.TraitConfigType and configInfo.type ~= Enum.TraitConfigType.Combat then
            return
        end

        pending.configID = configInfo.ID

        if not pending.hasRanks or C_ClassTalents.IsConfigPopulated(pending.configID) then
            OnTalentLoadoutReady(pending)
        end
    elseif event == "TRAIT_CONFIG_UPDATED" then
        local configID = ...

        if pending.configID and configID == pending.configID then
            OnTalentLoadoutReady(pending)
        end
    end
end

local function DecodeTalentString(str)
    local codec = GetTalentCodec()

    if not (codec and ExportUtil and C_Traits and C_ClassTalents) then
        return nil, nil, LOADOUT_ERROR_IMPORT_FAILED, "invalid"
    end

    local stream = ExportUtil.MakeImportDataStream(str)
    local headerValid, serializationVersion, specID, treeHash = codec:ReadLoadoutHeader(stream)

    if not headerValid then
        return nil, nil, LOADOUT_ERROR_BAD_STRING, "invalid"
    end

    if serializationVersion ~= C_Traits.GetLoadoutSerializationVersion() then
        return nil, nil, LOADOUT_ERROR_SERIALIZATION_VERSION_MISMATCH, "format"
    end

    if specID ~= CurrentSpecID() then
        local specName = GetSpecializationInfoByID and select(2, GetSpecializationInfoByID(specID))

        if specName then
            return nil, nil, L["These talents are for %s, switch to that specialization first"]:format(specName), "spec"
        end

        return nil, nil, LOADOUT_ERROR_WRONG_SPEC, "spec"
    end

    local configID = C_ClassTalents.GetActiveConfigID()
    local treeID = ActiveTreeID(configID, specID)

    if not treeID then
        return nil, nil, LOADOUT_ERROR_IMPORT_FAILED, "invalid"
    end

    local outdated = not codec:IsHashEmpty(treeHash)
        and not codec:HashEquals(treeHash, C_Traits.GetTreeHash(treeID))
    local ok, entries = pcall(function()
        local content = codec:ReadLoadoutContent(stream, treeID)

        return codec:ConvertToImportLoadoutEntryInfo(configID, treeID, content)
    end)

    if not ok or type(entries) ~= "table" then
        return nil, nil, outdated and LOADOUT_ERROR_TREE_CHANGED or LOADOUT_ERROR_BAD_STRING, "invalid"
    end

    return entries, specID, outdated and "outdated" or nil
end

function MySlot:CheckTalentString(str)

    if not self:IsTalentStringSupported() or type(str) ~= "string" or str == "" then
        return false, LOADOUT_ERROR_BAD_STRING, "invalid"
    end

    local entries, _, warningOrErr, reason = DecodeTalentString(str)

    if not entries then
        return false, warningOrErr, reason
    end

    if warningOrErr == "outdated" then
        return true, LOADOUT_ERROR_TREE_CHANGED, "outdated"
    end

    return true
end

function MySlot:DeleteTalentLoadouts(onDone)

    if not self:IsTalentStringSupported() or not (C_ClassTalents and C_Traits) then
        return false, L["Talent loadouts are not supported by this game version"]
    end

    if InCombatLockdown() then
        return false, L["Talents cannot be changed in combat"]
    end

    if pendingTalentApply or pendingTalentDelete then
        return false, L["Talents are already being applied"]
    end

    local specIDs = {}

    for index = 1, (GetNumSpecializations and GetNumSpecializations()) or 0 do
        specIDs[#specIDs + 1] = GetSpecializationInfo(index)
    end

    local configIDs = FindMyslotTalentLoadouts(specIDs)
    StartTalentDelete(configIDs, onDone)

    return #configIDs
end

local function ImportPendingTalentLoadout(pending)

    if pendingTalentApply ~= pending then
        return
    end

    if C_ClassTalents.CanCreateNewConfig and not C_ClassTalents.CanCreateNewConfig() then
        FinishTalentApply(false, L["Too many saved talent loadouts, delete one first"])

        return
    end

    if IsTalentWindowShown() then
        FinishTalentApply(false, L["Close the talent window first"])

        return
    end

    local frame = GetTalentEventFrame()
    frame:RegisterEvent("TRAIT_CONFIG_CREATED")
    frame:RegisterEvent("TRAIT_CONFIG_UPDATED")
    local ok, importError = C_ClassTalents.ImportLoadout(C_ClassTalents.GetActiveConfigID(), pending.entries,
        MYSLOT_TALENT_LOADOUT_NAME, pending.importString)

    if not ok then
        FinishTalentApply(false, importError ~= "" and importError or LOADOUT_ERROR_IMPORT_FAILED)

        return
    end

    if C_Timer and C_Timer.After then
        C_Timer.After(MYSLOT_TALENT_APPLY_TIMEOUT, function()

            if pendingTalentApply == pending then
                FinishTalentApply(false, L["Timed out applying talents"])
            end
        end)
    end
end

function MySlot:ApplyTalentString(str, onDone)

    if not self:IsTalentStringSupported() or type(str) ~= "string" or str == "" then
        return false, LOADOUT_ERROR_BAD_STRING
    end

    if InCombatLockdown() then
        return false, L["Talents cannot be changed in combat"]
    end

    if pendingTalentApply or pendingTalentDelete then
        return false, L["Talents are already being applied"]
    end

    if IsTalentWindowShown() then
        return false, L["Close the talent window first"]
    end

    if C_ClassTalents and C_ClassTalents.CanEditTalents then
        local canEdit, changeError = C_ClassTalents.CanEditTalents()

        if not canEdit then
            return false, changeError
        end
    end

    local entries, specID, warningOrErr = DecodeTalentString(str)

    if not entries then
        return false, warningOrErr
    end

    local pending = {
        specID = specID,
        entries = entries,
        hasRanks = #entries > 0,
        importString = warningOrErr ~= "outdated" and str or nil,
        onDone = onDone,
    }
    pendingTalentApply = pending
    StartTalentDelete(FindMyslotTalentLoadouts({ specID }), function(_, failed)

        if failed > 0 then
            self:Print(L["Could not delete %d 'Myslot' talent loadout(s)"]:format(failed))
        end

        ImportPendingTalentLoadout(pending)
    end)

    return true
end
do
    local names = {
        "autoLootDefault", "deselectOnClick", "interactOnLeftClick", "autoClearAFK",
        "autointeract", "cameraSmoothTrackingStyle", "cameraWaterCollision", "cameraSmoothStyle",
        "autoSelfCast", "enableMouseoverCast", "empowerTapControls", "ActionButtonUseKeyHeldSpell",
        "showTargetOfTarget", "doNotFlashLowHealthWarning", "lossOfControl",
        "lockActionBars", "countdownForCooldowns",
        "spellActivationOverlayOpacity", "displaySpellActivationOverlays",
        "statusTextDisplay", "statusText", "showInGameNavigation",
        "chatBubbles", "chatBubblesParty", "chatBubblesRaid",
        "nameplateShowSelf", "nameplateShowAll", "nameplateShowEnemies",
        "nameplateShowEnemyMinions", "nameplateShowEnemyMinus", "nameplateShowFriendlyPlayers",
        "nameplateShowFriendlyPlayerMinions", "nameplateShowFriendlyNpcs",
        "nameplateShowFriendlyClassColor", "nameplateShowClassColor",
    }
    local allowed = {}
    for _, name in ipairs(names) do allowed[name:lower()] = name end

    local function APIs()
        local info = (C_CVar and C_CVar.GetCVarInfo) or _G.GetCVarInfo
        local set = (C_CVar and C_CVar.SetCVar) or _G.SetCVar

        return info, set
    end

    function MySlot:IsCVarSupported()
        local info, set = APIs()

        return type(info) == "function" and type(set) == "function"
    end

    local function Pack(...)
        return select("#", ...), { ... }
    end

    local function Read(name)
        local info = APIs()
        if type(info) ~= "function" then return nil, L["CVar API unavailable"] end
        local count, r = Pack(pcall(info, name))
        local ok, value = r[1], r[2]
        if not ok then return nil, tostring(value), true end
        if type(value) ~= "string" then return nil, L["CVar not available on this client"] end
        local returned = count - 1
        local locked, secure, readOnly = r[6], r[7], r[8]
        if returned == 6 then readOnly = false end

        if returned < 6 or locked ~= false or secure ~= false or readOnly ~= false then
            return nil, L["CVar is protected or its permissions are unavailable"]
        end

        return value
    end

    function MySlot:GetCVars()

        if not self:IsCVarSupported() then
            self:Print(L["CVar API unavailable"])

            return nil
        end

        local entries = {}

        for _, name in ipairs(names) do
            local value, reason, failed = Read(name)

            if failed then
                self:Print(L["Could not read CVar %s: %s"]:format(name, reason))

                return nil
            end

            if value ~= nil then
                local entry = _MySlot.CVar()
                entry.name, entry.value = name, value
                entries[#entries + 1] = entry
            end
        end

        return entries
    end

    function MySlot:ApplyCVars(entries)
        local applied, skipped, failed = 0, 0, 0
        local pending = {}

        for _, entry in ipairs(entries or {}) do
            local name = type(entry) == "table" and entry.name
            local canonical = type(name) == "string" and allowed[name:lower()]
            local reason

            if not canonical then
                reason = L["CVar is not in the gameplay/UI allowlist"]
            elseif type(entry.value) ~= "string" or entry.value:find("\0", 1, true) then
                reason = L["Invalid CVar value"]
            elseif pending[canonical] ~= nil then
                reason = L["Duplicate CVar entry"]
            end

            if reason then
                skipped = skipped + 1
                self:Print(L["Skipped CVar %s: %s"]:format(tostring(name or "?"), reason))
            else
                pending[canonical] = entry.value
            end
        end

        for _, name in ipairs(names) do
            local value = pending[name]

            if value ~= nil then
                local current, reason = Read(name)
                local _, set = APIs()

                if InCombatLockdown() then
                    reason = L["Import is not allowed when you are in combat"]
                elseif type(set) ~= "function" then
                    reason = L["CVar API unavailable"]
                end

                if reason then
                    skipped = skipped + 1
                    self:Print(L["Skipped CVar %s: %s"]:format(name, reason))
                elseif current == value then
                    applied = applied + 1
                else
                    local ok, result = pcall(set, name, value)
                    local actual, readReason = Read(name)

                    if not ok or result == false or actual ~= value then
                        failed = failed + 1
                        local detail = not ok and tostring(result)
                            or readReason or L["CVar value was not accepted"]
                        self:Print(L["Could not apply CVar %s: %s"]:format(name, detail))
                    else
                        applied = applied + 1
                    end
                end
            end
        end

        self:Print(L["CVars: %d applied, %d skipped, %d failed."]:format(applied, skipped, failed))

        return applied, skipped, failed
    end
end

function MySlot:Export(opt)

    if InCombatLockdown() then
        self:Print(L["Export is not allowed when you are in combat"])

        return nil
    end

    local msg = _MySlot.Charactor()
    msg.ver = MYSLOT_VER
    msg.name = UnitName("player")
    msg.macro = {}

    if not opt.ignoreMacros["ACCOUNT"] then
        for i = 1, MAX_ACCOUNT_MACROS  do
            local m = self:GetMacroInfo(i)

            if m then
                msg.macro[#msg.macro + 1] = m
            end
        end
    end

    if not opt.ignoreMacros["CHARACTOR"] then
        for i = MAX_ACCOUNT_MACROS + 1, MAX_ACCOUNT_MACROS + MAX_CHARACTER_MACROS do
            local m = self:GetMacroInfo(i)

            if m then
                msg.macro[#msg.macro + 1] = m
            end
        end
    end

    msg.slot = {}
    local spellOverride = CreateSpellOverrideMap()

    for i = 1, MYSLOT_MAX_ACTIONBAR do
        if not opt.ignoreActionBars[math.ceil(i / 12)] then
            local m = self:GetActionInfo(i)

            if m then
                if m.type == 'SPELL' then
                    if spellOverride[m.index] then
                        m.index = spellOverride[m.index]
                    end
                end

                msg.slot[#msg.slot + 1] = m
            end
        end

        if i % 12 == 0 then
            MaybeYield()

            if InCombatLockdown() then
                self:Print(L["Export is not allowed when you are in combat"])

                return nil
            end
        end
    end

    msg.bind = {}

    if not opt.ignoreBinding then
        for i = 1, GetNumBindings() do
            local m = self:GetBindingInfo(i, opt)

            if m then
                msg.bind[#msg.bind + 1] = m
            end

            if i % 32 == 0 then
                MaybeYield()
            end
        end
    end

    msg.petslot = {}

    if not opt.ignorePetActionBar and IsPetActive() then
        for i = 1, NUM_PET_ACTION_SLOTS, 1 do
            local m = self:GetPetActionInfo(i)

            if m then
                msg.petslot[#msg.petslot + 1] = m
            end
        end
    end

    if not opt.ignoreCooldownManager and self:IsCooldownManagerSupported() then
        local layout = C_CooldownViewer.GetLayoutData()

        if layout and layout ~= "" then
            msg.cooldownManager = layout
        end
    end

    msg.clickBinding = {}

    if not opt.ignoreClickBindings and self:IsClickBindingSupported() then
        for _, info in ipairs(C_ClickBindings.GetProfileInfo()) do
            local c = _MySlot.ClickBinding()
            c.type = info.type
            c.actionID = info.actionID or 0
            c.button = info.button
            c.modifiers = info.modifiers or 0
            msg.clickBinding[#msg.clickBinding + 1] = c
        end
    end

    if opt.ignoreCVars == false then
        msg.cvar = self:GetCVars()
        if not msg.cvar then return nil end
    end

    local ct = msg:Serialize()
    local t = { MYSLOT_VER, 86, 04, 22, 0, 0, 0, 0 }
    MergeTable(t, StringToTable(ct))
    local crc = crc32.enc(t)
    t[5] = bit.rshift(crc, 24)
    t[6] = bit.band(bit.rshift(crc, 16), 255)
    t[7] = bit.band(bit.rshift(crc, 8), 255)
    t[8] = bit.band(crc, 255)
    local talent = MySlot:GetTalentString()
    local s = ""
    s = "# --------------------" .. MYSLOT_LINE_SEP .. s
    s = "# " .. L["Feedback"] .. "  farmer1992@gmail.com" .. MYSLOT_LINE_SEP .. s
    s = "# " .. MYSLOT_LINE_SEP .. s
    s = "# " .. LEVEL .. ": " .. UnitLevel("player") .. MYSLOT_LINE_SEP .. s

    if talent then
        s = "# " .. TALENTS .. ": " .. talent .. MYSLOT_LINE_SEP .. s
    end

    if GetSpecialization then
        s = "# " ..
        SPECIALIZATION ..
        ": " ..
        (GetSpecialization() and select(2, GetSpecializationInfo(GetSpecialization())) or NONE_CAPS) ..
        MYSLOT_LINE_SEP .. s
    end

    s = "# " .. CLASS .. ": " .. UnitClass("player") .. MYSLOT_LINE_SEP .. s
    s = "# " .. PLAYER .. ": " .. UnitName("player") .. MYSLOT_LINE_SEP .. s
    s = "# " .. L["Time"] .. ": " .. date() .. MYSLOT_LINE_SEP .. s

    if GetAddOnMetadata then
        s = "# Addon Version: " .. GetAddOnMetadata("Myslot", "Version") .. MYSLOT_LINE_SEP .. s
    end

    s = "# Wow Version: " .. GetBuildInfo() .. MYSLOT_LINE_SEP .. s
    s = "# Myslot (https://myslot.net " .. L["<- share your profile here"]  ..")" .. MYSLOT_LINE_SEP .. s
    local d = base64.enc(t)
    local LINE_LEN = 60

    for i = 1, d:len(), LINE_LEN do
        s = s .. d:sub(i, i + LINE_LEN - 1) .. MYSLOT_LINE_SEP
    end

    s = strtrim(s)
    s = s .. MYSLOT_LINE_SEP .. "# --------------------"
    s = s .. MYSLOT_LINE_SEP .. "# END OF MYSLOT"

    return s
end

local function IsEmptyTable(t)
    return (t == nil) or (next(t) == nil)
end

local function DecodeImportText(text)
    local s = text or ""
    s = string.gsub(s, "(@.[^\n]*\n*)", "")
    s = string.gsub(s, "(#.[^\n]*\n*)", "")
    s = string.gsub(s, "\n", "")
    s = string.gsub(s, "\r", "")
    s = base64.dec(s)

    if #s < 8 then
        return nil
    end

    local crc = s[5] * 2 ^ 24 + s[6] * 2 ^ 16 + s[7] * 2 ^ 8 + s[8]
    s[5], s[6], s[7], s[8] = 0, 0, 0, 0

    return s, crc == crc32.enc(s) % 2 ^ 32
end

function MySlot:IsValidExportText(text)
    local s, crcOk = DecodeImportText(text)

    return s ~= nil and crcOk
end

function MySlot:Import(text, opt)

    if InCombatLockdown() then
        MySlot:Print(L["Import is not allowed when you are in combat"])

        return
    end

    local s, crcOk = DecodeImportText(text)

    if not s then
        MySlot:Print(L["Bad importing text [TEXT]"])

        return
    end

    local force = opt.force

    if not crcOk then
        MySlot:Print(L["Bad importing text [CRC32]"])

        if force then
            MySlot:Print(L["Skip bad CRC32"] .. " " .. L["Try force importing"])
        else
            return
        end
    end

    local ct = {}

    for i = 9, #s do
        ct[#ct + 1] = s[i]
    end

    ct = TableToString(ct)
    local msg = _MySlot.Charactor():Parse(ct)
    if IsEmptyTable(msg.slot) and IsEmptyTable(msg.bind) and IsEmptyTable(msg.macro)
        and IsEmptyTable(msg.clickBinding)
        and IsEmptyTable(msg.cvar)
        and IsEmptyTable(msg.petslot)
        and (msg.cooldownManager == nil or msg.cooldownManager == "") and not force then
        MySlot:Print(L["Nothing to import"])

        return
    end

    return msg
end

local function UnifyCRLF(text)
    text = string.gsub(text, "\r", "")

    return strtrim(text)
end

function MySlot:BuildMacroIndex(into, noYield)
    local localMacro = into or {}

    for k in pairs(localMacro) do
        localMacro[k] = nil
    end

    for i = 1, MAX_ACCOUNT_MACROS + MAX_CHARACTER_MACROS do
        local name, _, body = GetMacroInfo(i)

        if name then
            body = UnifyCRLF(body)
            localMacro[name .. "_" .. body] = i
            localMacro[body] = i
        end

        if not noYield and i % 30 == 0 then
            MaybeYield()
        end
    end

    return localMacro
end

local function LookupMacro(localMacro, name, body)
    local idx = localMacro[name .. "_" .. body]
    local needName = idx ~= nil
    idx = idx or localMacro[body]

    if not idx then
        return nil
    end

    local curName, _, curBody = GetMacroInfo(idx)

    if curName and UnifyCRLF(curBody) == body and (not needName or curName == name) then
        return idx
    end

    return nil
end

function MySlot:FindMacro(macroInfo, localMacro)

    if not macroInfo then
        return
    end

    local fresh = not localMacro
    localMacro = localMacro or MySlot:BuildMacroIndex(nil, true)
    local name = macroInfo["name"]
    local body = macroInfo["body"]
    body = UnifyCRLF(body)
    local idx = LookupMacro(localMacro, name, body)

    if not idx and not fresh then
        MySlot:BuildMacroIndex(localMacro, true)
        idx = LookupMacro(localMacro, name, body)
    end

    return idx
end

function MySlot:FindOrCreateMacro(macroInfo, localMacro)

    if not macroInfo then
        return
    end

    localMacro = localMacro or MySlot:BuildMacroIndex()
    local localIndex = MySlot:FindMacro(macroInfo, localMacro)

    if localIndex then
        return localIndex
    else
        local id = macroInfo["oldid"]
        local name = macroInfo["name"]
        local icon = macroInfo["icon"]
        local body = macroInfo["body"]
        body = UnifyCRLF(body)
        local numglobal, numperchar = GetNumMacros()
        local perchar = id > MAX_ACCOUNT_MACROS and 2 or 1
        local testallow = bit.bor(numglobal < MAX_ACCOUNT_MACROS and 1 or 0, numperchar < MAX_CHARACTER_MACROS and 2 or 0)
        perchar = bit.band(perchar, testallow)
        perchar = perchar == 0 and testallow or perchar

        if perchar ~= 0 then
            if strsub(body, 0, 12) == '#showtooltip' then
                icon = 'INV_Misc_QuestionMark'
            end

            local newid = CreateMacro(name, icon, body, perchar >= 2)

            if newid then
                localMacro[name .. "_" .. body] = newid
                localMacro[body] = newid

                return newid
            end
        end

        self:Print(L["Macro %s was ignored, check if there is enough space to create"]:format(name))

        return nil
    end
end

local function CreateFlyoutSpellbookMap()
    local flyouts = {}

    if SPELLS_PER_PAGE then
        for i = 1, GetNumSpellTabs() do
            local _, _, offset, numSpells, _, offSpecID = GetSpellTabInfo(i)
            offSpecID = (offSpecID ~= 0)

            if not offSpecID then
                offset = offset + 1
                local tabEnd = offset + numSpells

                for j = offset, tabEnd - 1 do
                    local spellType, spellId = GetSpellBookItemInfo(j, BOOKTYPE_SPELL)

                    if spellType == "FLYOUT" then
                        local slot = j + (SPELLS_PER_PAGE * (SPELLBOOK_PAGENUMBERS[i] - 1))
                        flyouts[spellId] = { slot, BOOKTYPE_SPELL }
                    end
                end
            end
        end
    end

    if BOOKTYPE_PROFESSION then
        if GetProfessions then
            for _, p in pairs({ GetProfessions() }) do
                local _, _, _, _, numSpells, spelloffset = GetProfessionInfo(p)

                for i = 1, numSpells do
                    local slot = i + spelloffset
                    local spellType, spellId = GetSpellBookItemInfo(slot, BOOKTYPE_PROFESSION)

                    if spellType == "FLYOUT" then
                        flyouts[spellId] = { slot, BOOKTYPE_PROFESSION }
                    end
                end
            end
        end
    end

    if C_SpellBook and C_SpellBook.GetNumSpellBookSkillLines then
        for skillLineIndex = 1, C_SpellBook.GetNumSpellBookSkillLines() do
            local skillLineInfo = C_SpellBook.GetSpellBookSkillLineInfo(skillLineIndex)

            for i = 1, skillLineInfo.numSpellBookItems do
                local spellIndex = skillLineInfo.itemIndexOffset + i
                local spellTypeEnum, spellId = C_SpellBook.GetSpellBookItemType(spellIndex, Enum.SpellBookSpellBank.Player);

                if spellId and spellTypeEnum == Enum.SpellBookItemType.Flyout then
                    flyouts[spellId] = { spellIndex, Enum.SpellBookSpellBank.Player }
                end
            end
        end
    end

    return flyouts
end

local cooldownPendingBlob
local cooldownAnnouncePending = false
local cooldownWriting = false
local cooldownHookInstalled = false

local function IsCooldownSettingsShown()
    local settings = CooldownViewerSettings

    return settings and settings.IsShown and settings:IsShown() and true or false
end

local function OnCooldownLayoutDataSet(data)

    if cooldownWriting or not cooldownPendingBlob or data == cooldownPendingBlob then
        return
    end

    if IsCooldownSettingsShown() then
        cooldownPendingBlob = nil
        MySlot:Print(L["You saved changes in the Cooldown Manager, so the layout Myslot saved earlier will not be applied."])

        return
    end

    cooldownWriting = true
    C_CooldownViewer.SetLayoutData(cooldownPendingBlob)
    cooldownWriting = false
end

local function WriteCooldownLayoutData(blob, quiet)

    if C_CooldownViewer.GetLayoutData() == blob then
        return false
    end

    if not cooldownHookInstalled and hooksecurefunc then
        hooksecurefunc(C_CooldownViewer, "SetLayoutData", OnCooldownLayoutDataSet)
        cooldownHookInstalled = true
    end

    cooldownWriting = true
    C_CooldownViewer.SetLayoutData(blob)
    cooldownWriting = false
    cooldownPendingBlob = blob

    if not quiet then
        cooldownAnnouncePending = true
    end

    return true
end

function MySlot:SetCooldownManagerLayout(blob)

    if not (C_CooldownViewer and C_CooldownViewer.GetLayoutData and C_CooldownViewer.SetLayoutData) then
        return false
    end

    WriteCooldownLayoutData(blob, true)
    cooldownAnnouncePending = false

    return true
end

local function CreateCooldownLayoutSandbox(blob)
    if not (CreateFromMixins and CooldownViewerLayoutManagerMixin
        and CooldownViewerSettingsDataProviderMixin
        and CooldownViewerDataStoreSerializationMixin) then
        return nil
    end

    local store = { data = blob or "" }
    local persistence = {
        GetSerializedData = function() return store.data end,
        SetSerializedData = function(_, data) store.data = data end,
        ClearSerializedData = function() store.data = "" end,
    }
    local layoutManager = CreateFromMixins(CooldownViewerLayoutManagerMixin)
    local dataProvider = CreateFromMixins(CooldownViewerSettingsDataProviderMixin)
    local serializer = CreateFromMixins(CooldownViewerDataStoreSerializationMixin)
    layoutManager.NotifyListeners = function() end
    layoutManager.SetHasPendingChanges = function(self, hasPendingChanges, isVerboseChange)
        self.isVerboseChange = self.isVerboseChange or isVerboseChange
        self.hasPendingChanges = hasPendingChanges
    end

    layoutManager:Init(dataProvider, serializer)
    serializer:Init(layoutManager, persistence)
    dataProvider:SetLayoutManager(layoutManager)
    layoutManager:SetHasPendingChanges(false)
    dataProvider:GetOrderedCooldownIDs()
    dataProvider:SwitchToBestLayoutForSpec()

    return layoutManager, dataProvider, store, serializer
end

local MYSLOT_COOLDOWN_LAYOUT_NAME = "Myslot"

local function MergeCooldownLayouts(currentBlob, profileBlob)
    local source = CreateCooldownLayoutSandbox(profileBlob)
    local target, _, store, serializer = CreateCooldownLayoutSandbox(currentBlob)

    if not (source and target) then
        return nil
    end

    local _, _, classID = UnitClass("player")
    local currentTag = target:GetCurrentSpecTag()

    local function IsPlayerClass(specTag)
        return classID and math.floor(specTag / 10) == classID
    end

    local chosen, useDefault = {}, {}

    for specTag, layoutID in source:EnumeratePreviouslyActiveLayoutIDs() do
        if source:IsDefaultLayoutID(layoutID) then
            useDefault[specTag] = true
        else
            chosen[specTag] = source:GetLayout(layoutID)
        end
    end

    for _, layout in source:EnumerateLayouts() do
        local specTag = CooldownManagerLayout_GetClassAndSpecTag(layout)

        if not useDefault[specTag] then
            chosen[specTag] = chosen[specTag] or layout
        end
    end

    local specTags = {}

    for specTag in pairs(chosen) do
        if IsPlayerClass(specTag) then
            specTags[#specTags + 1] = specTag
        end
    end

    table.sort(specTags, function(a, b)

        if (a == currentTag) ~= (b == currentTag) then
            return a == currentTag
        end

        return a < b
    end)

    local imported, skipped = 0, 0

    for specTag in pairs(useDefault) do
        if IsPlayerClass(specTag) then
            target:SetPreviouslyActiveLayoutForSpecToDefault(specTag)
            imported = imported + 1
        end
    end

    for _, specTag in ipairs(specTags) do
        local stale = {}

        for layoutID, layout in target:EnumerateLayouts() do
            if CooldownManagerLayout_GetClassAndSpecTag(layout) == specTag
                and CooldownManagerLayout_GetName(layout) == MYSLOT_COOLDOWN_LAYOUT_NAME then
                stale[#stale + 1] = layoutID
            end
        end

        for _, layoutID in ipairs(stale) do
            target:RemoveLayout(layoutID)
        end

        if target:AreLayoutsFullyMaxed() then
            skipped = skipped + 1
        else
            local copy = target:CopyLayout(chosen[specTag])
            CooldownManagerLayout_SetName(copy, MYSLOT_COOLDOWN_LAYOUT_NAME)
            local added = target:CheckAddFullLayout(copy, CooldownManagerLayout_GetID(copy))
            target:SetPreviouslyActiveLayout(added)
            imported = imported + 1
        end
    end

    serializer:WriteData()

    return store.data, imported, skipped
end

function MySlot:ImportCooldownManagerLayout(profileBlob)

    if not (C_CooldownViewer and C_CooldownViewer.GetLayoutData and C_CooldownViewer.SetLayoutData) then
        return false
    end

    local ok, merged, imported, skipped = pcall(MergeCooldownLayouts, C_CooldownViewer.GetLayoutData(), profileBlob)

    if not (ok and merged) then
        self:Print(L["Could not import the Cooldown Manager layout"])

        return false
    end

    if skipped > 0 then
        self:Print(L["Skipped %d Cooldown Manager layout(s): this character already has the maximum number of layouts."]:format(skipped))
    end

    if imported == 0 then
        if skipped == 0 then
            self:Print(L["The profile has no Cooldown Manager layout for your class"])
        end

        return false
    end

    WriteCooldownLayoutData(merged)

    return true
end

local function MoveAllCooldownsToNotDisplayed()

    if not (C_CooldownViewer and C_CooldownViewer.GetLayoutData and C_CooldownViewer.SetLayoutData) then
        return false
    end

    local category = Enum and Enum.CooldownViewerCategory

    if not category then
        return false
    end

    local hiddenSpell = category.HiddenSpell or -1
    local hiddenAura = category.HiddenAura or -2
    local hiddenByCategory = {
        [category.Essential] = hiddenSpell,
        [category.Utility] = hiddenSpell,
        [category.TrackedBuff] = hiddenAura,
        [category.TrackedBar] = hiddenAura,
    }
    local ok, layoutManager, dataProvider, store = pcall(CreateCooldownLayoutSandbox, C_CooldownViewer.GetLayoutData())
    if not (ok and layoutManager and dataProvider and store
        and dataProvider.SetCooldownToCategory and dataProvider.GetOrderedCooldownIDsForCategory) then
        return false
    end

    ok = pcall(function()

        for cooldownCategory, hiddenCategory in pairs(hiddenByCategory) do
            local cooldownIDs = dataProvider:GetOrderedCooldownIDsForCategory(cooldownCategory)

            if cooldownIDs then
                for _, cooldownID in ipairs(cooldownIDs) do
                    dataProvider:SetCooldownToCategory(cooldownID, hiddenCategory)
                end
            end
        end

        layoutManager:SaveLayouts()
    end)

    if not ok then
        return false
    end

    WriteCooldownLayoutData(store.data)

    return true
end

function MySlot:GetCooldownLayoutImportString()

    if not cooldownPendingBlob then
        return nil
    end

    local ok, result = pcall(function()
        local layoutManager, _, _, serializer = CreateCooldownLayoutSandbox(cooldownPendingBlob)
        local layoutID = layoutManager and layoutManager:GetActiveLayoutID()

        if layoutID then
            return serializer:SerializeLayouts(layoutID)
        end
    end)

    return ok and result or nil
end

function MySlot:AnnounceCooldownManagerPending()

    if not cooldownAnnouncePending then
        return
    end

    cooldownAnnouncePending = false
    local msg = L["Cooldown Manager layout saved. It takes effect the next time you log in or /reload."]

    if self.FormatCooldownApplyLink and self:GetCooldownLayoutImportString() then
        msg = msg .. " " .. self.FormatCooldownApplyLink(L["Apply now"])
    end

    self:Print(msg)

    if self.ShowPopup then
        self:ShowPopup("MYSLOT_RELOAD_COOLDOWN")
    end
end

local IsAddOnLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or _G.IsAddOnLoaded

function MySlot:IsCooldownManagerSupported()
    return IsAddOnLoaded
        and IsAddOnLoaded("Blizzard_CooldownViewer")
        and C_CooldownViewer
        and C_CooldownViewer.GetLayoutData
        and C_CooldownViewer.SetLayoutData
        and true
        or false
end

function MySlot:IsClickBindingSupported()
    return C_ClickBindings
        and C_ClickBindings.GetProfileInfo
        and C_ClickBindings.SetProfileByInfo
        and true
        or false
end

local PET_CAPABLE_CLASSES = {
    HUNTER = true,
    WARLOCK = true,
    DEATHKNIGHT = true,
}
local MAGE_PET_MIN_INTERFACE = 30000

function MySlot:IsPetActionBarSupported()
    local _, class = UnitClass("player")

    if class == nil then
        return false
    end

    if PET_CAPABLE_CLASSES[class] then
        return true
    end

    if class == "MAGE" then
        return (select(4, GetBuildInfo()) or 0) >= MAGE_PET_MIN_INTERFACE
    end

    return false
end

function MySlot:OrderLoadouts(exports, sort, filterClass, myClass)
    sort = sort or "date"
    local order = {}

    for i = 1, #exports do
        local e = exports[i]

        if e and not (filterClass and e.class and e.class ~= myClass) then
            order[#order + 1] = i
        end
    end

    local function byName(a, b)
        local na, nb = (exports[a].name or ""):lower(), (exports[b].name or ""):lower()

        if na == nb then
            return a < b
        end

        return na < nb
    end

    if sort == "name" then
        table.sort(order, byName)
    elseif sort == "class" then
        table.sort(order, function(a, b)
            local ca, cb = exports[a].class, exports[b].class

            if ca ~= cb then
                if not ca then return false end
                if not cb then return true end

                return ca < cb
            end

            return byName(a, b)
        end)
    else
        for i = 1, math.floor(#order / 2) do
            order[i], order[#order - i + 1] = order[#order - i + 1], order[i]
        end
    end

    local rows = {}
    local lastClass, haveLast = nil, false

    for _, i in ipairs(order) do
        if sort == "class" then
            local c = exports[i].class or false

            if not haveLast or c ~= lastClass then
                lastClass, haveLast = c, true
                rows[#rows + 1] = { header = c }
            end
        end

        rows[#rows + 1] = { index = i }
    end

    return rows
end

local function PetSlotKey(slotId)
    local name, _, isToken, _, _, _, spellID = GetPetActionInfo(slotId)

    if isToken and name then
        return "t:" .. name
    elseif spellID then
        return "s:" .. spellID
    end
end

local function PickupPetCommandFromSpellBook(token)
    local label = _G[token]

    if not label or not (C_SpellBook and C_SpellBook.HasPetSpells and Enum and Enum.SpellBookSpellBank) then
        return
    end

    local bank = Enum.SpellBookSpellBank.Pet

    for i = 1, C_SpellBook.HasPetSpells() or 0 do
        local info = C_SpellBook.GetSpellBookItemInfo(i, bank)

        if info and info.itemType == Enum.SpellBookItemType.PetAction and info.name == label then
            C_SpellBook.PickupSpellBookItem(i, bank)

            return
        end
    end
end

function MySlot:RestorePetActionBar(petslots)
    local want = {}

    for _, p in ipairs(petslots) do
        if p.id and p.id >= 1 and p.id <= NUM_PET_ACTION_SLOTS then
            if p.strindex and p.strindex ~= "" then
                want[p.id] = "t:" .. p.strindex
            elseif _MySlot.Slot.SlotType[p.type] == MYSLOT_EMPTY then
                want[p.id] = false
            elseif p.index and p.index ~= 0 then
                want[p.id] = "s:" .. p.index
            end
        end
    end

    local done = {}

    local function findOnBar(key, target)

        for i = 1, NUM_PET_ACTION_SLOTS, 1 do
            if i ~= target and not done[i] and PetSlotKey(i) == key then
                return i
            end
        end
    end

    local function findFreeSlot(target)

        for i = 1, NUM_PET_ACTION_SLOTS, 1 do
            if i ~= target and not done[i] and not GetPetActionInfo(i) then
                return i
            end
        end
    end

    for slot = 1, NUM_PET_ACTION_SLOTS, 1 do
        local key = want[slot]

        if key then
            if PetSlotKey(slot) ~= key then
                local src = findOnBar(key, slot)

                if src then
                    PickupPetAction(src)

                    if GetCursorInfo() then
                        PickupPetAction(slot)

                        if GetCursorInfo() then
                            PickupPetAction(src)
                        end
                    end
                else
                    local cur = PetSlotKey(slot)
                    local stuck = cur and cur:sub(1, 2) == "t:" and not findFreeSlot(slot)

                    if not stuck then
                        if key:sub(1, 2) == "t:" then
                            PickupPetCommandFromSpellBook(key:sub(3))
                        else
                            PickupPetSpell(tonumber(key:sub(3)))
                        end

                        if GetCursorInfo() then
                            PickupPetAction(slot)

                            if GetCursorInfo() then
                                local free = findFreeSlot(slot)

                                if free then
                                    PickupPetAction(free)
                                end
                            end
                        end
                    end
                end

                ClearCursor()
            end

            done[slot] = PetSlotKey(slot) == key
        end
    end

    for slot = 1, NUM_PET_ACTION_SLOTS, 1 do
        if want[slot] == false then
            local key = PetSlotKey(slot)

            if key and key:sub(1, 2) == "s:" then
                PickupPetAction(slot)
                ClearCursor()
            end
        end
    end
end

function MySlot:RecoverData(msg, opt)

    local function StoppedByCombat()

        if InCombatLockdown() then
            MySlot:Print(L["Import stopped: you entered combat. Import again once out of combat."])

            return true
        end

        return false
    end

    if StoppedByCombat() then
        return
    end

    local spellOverride = CreateSpellOverrideMap()
    local flyouts = CreateFlyoutSpellbookMap()
    local mounts = {}

    if C_MountJournal then
        local numMounts = C_MountJournal.GetNumDisplayedMounts
            and C_MountJournal.GetNumDisplayedMounts() or C_MountJournal.GetNumMounts()

        for i = 1, numMounts do
            local _, _, _, _, _, _, _, _, _, _, isCollected, mountID =
                C_MountJournal.GetDisplayedMountInfo(i)
            if isCollected and mountID then mounts[mountID] = i end
        end
    end

    local slotBucket = {}
    local numMacro = msg.macro and #msg.macro or 0
    local numSlot  = msg.slot and #msg.slot or 0
    local totalWork = numMacro + numSlot + MYSLOT_MAX_ACTIONBAR

    local function pct(done)
        if totalWork <= 0 then return nil end

        return done / totalWork
    end

    local macro = {}
    local macroIdMap = {}
    local localMacro = MySlot:BuildMacroIndex()

    if StoppedByCombat() then
        return
    end

    for _, s in pairs(msg.slot or {}) do
        local slotId = s.id
        local slotType = _MySlot.Slot.SlotType[s.type]
        local index = s.index

        if slotType == MYSLOT_MACRO then
            if macro[index] then
                table.insert(macro[index], slotId)
            else
                macro[index] = {slotId}
            end
        end
    end

    local macroProcessed = 0

    for _, m in pairs(msg.macro or {}) do
        local macroId = m.id
        local icon = m.icon
        local name = m.name
        local body = m.body
        local info = {
            ["oldid"] = macroId,
            ["name"] = name,
            ["icon"] = icon,
            ["body"] = body,
        }
        local newid = nil
        if (not opt.actionOpt.ignoreMacros["ACCOUNT"] and macroId <= MAX_ACCOUNT_MACROS)
        or (not opt.actionOpt.ignoreMacros["CHARACTOR"] and macroId > MAX_ACCOUNT_MACROS)
        then
            newid = self:FindOrCreateMacro(info, localMacro)
        end

        if not newid then
            newid = self:FindMacro(info, localMacro)
        end

        if newid then
            macroIdMap[macroId] = info

            for _, slotId in pairs(macro[macroId] or {}) do
                if not opt.actionOpt.ignoreActionBars[math.ceil(slotId / 12)] then
                    PickupMacro(newid)
                    PlaceAction(slotId)
                end
            end
        else
            MySlot:Print(L["Ignore unknown macro [id=%s]"]:format(macroId))
        end

        macroProcessed = macroProcessed + 1
        MaybeYield(pct(macroProcessed))

        if StoppedByCombat() then
            return
        end
    end

    local slotProcessed = 0

    for _, s in pairs(msg.slot or {}) do
        local slotId = s.id
        local slotType = _MySlot.Slot.SlotType[s.type]
        local index = s.index
        local strindex = s.strindex
        local curType, curIndex = GetActionInfo(slotId)
        curType = MySlot.SLOT_TYPE[curType or MYSLOT_NOTFOUND]
        slotBucket[slotId] = true
        if not pcall(function()

                if opt.actionOpt.ignoreActionBars[math.ceil(slotId / 12)] then
                    return
                end

                if curIndex ~= index or curType ~= slotType then
                    if slotType == MYSLOT_SPELL then
                        PickupSpell(index)

                        if not GetCursorInfo() then
                            if spellOverride[index] then
                                PickupSpell(spellOverride[index])
                            end
                        end

                        if not GetCursorInfo() then
                            local spellName = GetSpellInfo(index)

                            if spellName then
                                PickupSpell(spellName)
                            end
                        end

                        if not GetCursorInfo() and FindBaseSpellByID then
                            local baseSpellId = FindBaseSpellByID(index)

                            if baseSpellId then
                                PickupSpell(baseSpellId)
                            end
                        end

                        if not GetCursorInfo() then
                            MySlot:Print(L["Ignore unlearned skill [id=%s], %s"]:format(index, GetSpellLink(index) or ""))
                        end
                    elseif slotType == MYSLOT_FLYOUT then
                        local flyout = flyouts[index]

                        if flyout then
                            PickupSpellBookItem(flyout[1], flyout[2])
                        end

                        if not GetCursorInfo() then
                            local ok, fname = pcall(GetFlyoutInfo, index)
                            MySlot:Print(L["Ignore unlearned skill [flyoutid=%s], %s"]:format(index, (ok and fname) or ""))
                        end
                    elseif slotType == MYSLOT_COMPANION then
                        PickupSpell(index)

                        if not GetCursorInfo() then
                            MySlot:Print(L["Ignore unattained companion [id=%s], %s"]:format(index, GetSpellLink(index) or ""))
                        end
                    elseif slotType == MYSLOT_ITEM then
                        PickupItem(index)

                        if not GetCursorInfo() then
                            MySlot:Print(L["Ignore missing item [id=%s]"]:format(index)) 
                        end
                    elseif slotType == MYSLOT_SUMMONPET and strindex and strindex ~= curIndex then
                        C_PetJournal.PickupPet(strindex, false)

                        if not GetCursorInfo() then
                            C_PetJournal.PickupPet(strindex, true)
                        end

                        if not GetCursorInfo() then
                            MySlot:Print(L["Ignore unattained pet [id=%s]"]:format(strindex))
                        end
                    elseif slotType == MYSLOT_SUMMONMOUNT then
                        if index == 0x0FFFFFFF then
                            C_MountJournal.Pickup(0)
                        else
                            local displayIndex = mounts[index]

                            if displayIndex then
                                C_MountJournal.Pickup(displayIndex)
                            end

                            if not GetCursorInfo() then
                                local _, mountSpellID = C_MountJournal.GetMountInfoByID(index)

                                if mountSpellID then
                                    PickupSpell(mountSpellID)
                                end
                            end

                            if not GetCursorInfo() then
                                C_MountJournal.Pickup(0)
                                MySlot:Print(L["Use random mount instead of an unattained mount"])
                            end
                        end
                    elseif slotType == MYSLOT_EMPTY then
                        PickupAction(slotId)
                    elseif slotType == MYSLOT_EQUIPMENTSET then
                        C_EquipmentSet.PickupEquipmentSet(index)
                    elseif slotType == MYSLOT_OUTFIT then
                        if C_TransmogOutfitInfo and C_TransmogOutfitInfo.PickupOutfit then
                            C_TransmogOutfitInfo.PickupOutfit(index)
                            if not GetCursorInfo() and strindex and strindex ~= ""
                                and C_TransmogOutfitInfo.GetOutfitInfoByName then
                                local outfitInfo = C_TransmogOutfitInfo.GetOutfitInfoByName(strindex)

                                if outfitInfo then
                                    C_TransmogOutfitInfo.PickupOutfit(outfitInfo.outfitID)
                                end
                            end

                            if not GetCursorInfo() then
                                MySlot:Print(L["Ignore unknown outfit [id=%s, name=%s]"]:format(index, strindex or ""))
                            end
                        end
                    end

                    if GetCursorInfo() then
                        PlaceAction(slotId)
                    end

                    ClearCursor()
                end
            end) then

            MySlot:Print(L["[WARN] Ignore slot due to an unknown error DEBUG INFO = [S=%s T=%s I=%s] Please send Importing Text and DEBUG INFO to %s"]:format(slotId, slotType, index, MYSLOT_AUTHOR))
        end

        slotProcessed = slotProcessed + 1

        if slotProcessed % 12 == 0 then
            MaybeYield(pct(numMacro + slotProcessed))

            if StoppedByCombat() then
                return
            end
        end
    end

    local clearProcessed = 0

    for i = 1, MYSLOT_MAX_ACTIONBAR do
        if not opt.actionOpt.ignoreActionBars[math.ceil(i / 12)] and not slotBucket[i] then
            if GetActionInfo(i) then
                PickupAction(i)
                ClearCursor()
            end
        end

        clearProcessed = clearProcessed + 1

        if clearProcessed % 12 == 0 then
            MaybeYield(pct(numMacro + numSlot + clearProcessed))

            if StoppedByCombat() then
                return
            end
        end
    end

    if not opt.actionOpt.ignoreBinding then
        local bindProcessed = 0

        for _, b in pairs(msg.bind or {}) do
            local command = b.command

            if b.id ~= MYSLOT_BIND_CUSTOM_FLAG then
                command = MySlot.R_BINDS[b.id]
            end

            local bindingContext = 1

            if C_KeyBindings and C_KeyBindings.GetBindingContextForAction then
                bindingContext = C_KeyBindings.GetBindingContextForAction(command)
            end

            local keys = { b.key1, b.key2 }

            for _, k in ipairs(b.keys or {}) do
                table.insert(keys, k)
            end

            for i = 1, table.maxn(keys) do
                local k = keys[i]
                local mod = k and MySlot:DecodeModKey(k.mod, k.modmask)
                local key = k and MySlot.R_KEYS[k.key]

                if key == "KEYCODE" then
                    key = k.keycode
                end

                if mod and key then
                    key = (mod ~= "NONE" and (mod .. "-") or "") .. key

                    if not self:IsBindingKeyIgnored(opt.actionOpt, key) then
                        SetBinding(key, command, bindingContext)
                    end
                end
            end

            bindProcessed = bindProcessed + 1

            if bindProcessed % 32 == 0 then
                MaybeYield()

                if StoppedByCombat() then
                    return
                end
            end
        end

        SaveBindings(GetCurrentBindingSet())
    end

    if not opt.actionOpt.ignorePetActionBar and IsPetActive() then
        self:RestorePetActionBar(msg.petslot or {})
    end

    if not opt.actionOpt.ignoreCooldownManager and msg.cooldownManager and msg.cooldownManager ~= ""
        and self:IsCooldownManagerSupported() then
        self:ImportCooldownManagerLayout(msg.cooldownManager)
    end

    if not opt.actionOpt.ignoreClickBindings and not IsEmptyTable(msg.clickBinding)
        and self:IsClickBindingSupported() then
        local MACRO_TYPE = (Enum and Enum.ClickBindingType and Enum.ClickBindingType.Macro) or 2
        local profile = {}

        for _, c in ipairs(msg.clickBinding) do
            local actionID = c.actionID
            local keep = true

            if c.type == MACRO_TYPE then
                local info = macroIdMap[c.actionID]
                actionID = info and self:FindMacro(info, localMacro)
                keep = actionID ~= nil
            end

            if keep then
                profile[#profile + 1] = {
                    type = c.type,
                    actionID = actionID,
                    button = c.button,
                    modifiers = c.modifiers or 0,
                }
            end
        end

        C_ClickBindings.SetProfileByInfo(profile)
    end

    if opt.actionOpt.ignoreCVars == false and not IsEmptyTable(msg.cvar) then
        self:ApplyCVars(msg.cvar)
    end

    MySlot:Print(L["All slots were restored"])
    MySlot:AnnounceCooldownManagerPending()
end

function MySlot:Clear(what, opt)

    if (what == "ACTION" or what == "MACRO" or what == "BINDING") and InCombatLockdown() then
        self:Print(L["Clear is not allowed when you are in combat"])

        return
    end

    if what == "ACTION" then
        for i = 1, MYSLOT_MAX_ACTIONBAR do
            if opt[math.ceil(i / 12)] then
                PickupAction(i)
                ClearCursor()
            end
        end
    elseif what == "MACRO" then
        if opt["ACCOUNT"] then
            for i = MAX_ACCOUNT_MACROS, 1, -1   do
                DeleteMacro(i)
            end
        end

        if opt["CHARACTOR"] then
            for i = MAX_ACCOUNT_MACROS + MAX_CHARACTER_MACROS,  MAX_ACCOUNT_MACROS + 1, -1 do
                DeleteMacro(i)
            end
        end
    elseif what == "BINDING" then
        for i = 1, GetNumBindings() do
            local action = GetBinding(i, true)

            for _, key in pairs({ select(3, GetBinding(i, true)) }) do
                if key and opt and opt[self:GetBindingKind(key)] then
                    local bindingContext = 1

                    if C_KeyBindings and C_KeyBindings.GetBindingContextForAction then
                        bindingContext = C_KeyBindings.GetBindingContextForAction(action)
                    end

                    SetBinding(key, nil, bindingContext)
                end
            end
        end

        SaveBindings(GetCurrentBindingSet())
    elseif what == "COOLDOWNMANAGER" then
        if self:IsCooldownManagerSupported() and not MoveAllCooldownsToNotDisplayed() then
            self:Print(L["Could not clear the Cooldown Manager layout"])
        end
    elseif what == "CLICKBINDING" then
        if self:IsClickBindingSupported() and not InCombatLockdown() then
            C_ClickBindings.SetProfileByInfo({})
        end
    elseif what == "TALENTLOADOUT" then
        local found, err = self:DeleteTalentLoadouts(function(deleted, failed)
            self:Print(L["Deleted %d 'Myslot' talent loadout(s)"]:format(deleted))

            if failed > 0 then
                self:Print(L["Could not delete %d 'Myslot' talent loadout(s)"]:format(failed))
            end
        end)

        if not found then
            self:Print(err)
        elseif found > 0 and pendingTalentDelete then
            self:Print(L["Deleting %d 'Myslot' talent loadout(s)..."]:format(found))
        end
    end
end
