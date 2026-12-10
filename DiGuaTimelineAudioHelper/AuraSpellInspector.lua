local addonName, addonTable = ...

local function Log(msg)
    print("|cff00ccff[DiGua/查询]|r " .. tostring(msg))
end

local function Warn(msg)
    print("|cffff4444[DiGua/查询]|r " .. tostring(msg))
end

local function SafeCall(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, v = pcall(fn, ...)
    if not ok or v == nil then return nil end
    if issecretvalue and issecretvalue(v) then return nil end

    return v
end

local function SpellName(spellID)
    return SafeCall(C_Spell and C_Spell.GetSpellName, spellID)
        or SafeCall(GetSpellInfo, spellID)
end

local function SpellFlags(spellID)
    local priority = SafeCall(AuraUtil and AuraUtil.IsPriorityDebuff, spellID)
    local important = SafeCall(C_Spell and C_Spell.IsSpellImportant, spellID)
    local secrecy = SafeCall(C_Secrets and C_Secrets.GetSpellAuraSecrecy, spellID)
    local neverSecret = (secrecy ~= nil and Enum and Enum.SecrecyLevel
        and secrecy == Enum.SecrecyLevel.NeverSecret) or false

    return priority, important, secrecy, neverSecret
end

local function ReportOne(spellID)
    local name = SpellName(spellID)
    local priority, important, secrecy, neverSecret = SpellFlags(spellID)
    Log("法术 ID " .. spellID .. "：")
    Log("  名称                = " .. tostring(name or "（查不到，ID 可能不对）"))
    Log("  isPriorityAura      = " .. tostring(priority)
        .. "   ← true 可用 priorityOnly = true")
    Log("  IsSpellImportant    = " .. tostring(important)
        .. "   ← true 可用 extraFilter = \"IMPORTANT\"")
    Log("  GetSpellAuraSecrecy = " .. tostring(secrecy)
        .. (neverSecret and "（NeverSecret → 可用 includeSpellIDs）"
            or "（非 NeverSecret → includeSpellIDs 会被门控挡掉）"))
end

local function CollectNormalAuraSpellIDs()
    local list, seen = {}, {}
    local root = addonTable and addonTable.NormalAura
    if type(root) ~= "table" then return list end

    for _, sub in pairs(root) do
        if type(sub) == "table" then
            for spellID in pairs(sub) do
                if type(spellID) == "number" and not seen[spellID] then
                    seen[spellID] = true
                    list[#list + 1] = spellID
                end
            end
        end
    end

    table.sort(list)

    return list
end

local MAX_LINES = 80

local function ReportScan(arg)

    if type(addonTable and addonTable.NormalAura) ~= "table" then
        Warn("拿不到 addonTable.NormalAura（NormalAuraSound.lua 没加载？）")

        return
    end

    local ids = CollectNormalAuraSpellIDs()
    local showAll = (arg == "all")
    local keyword = (arg ~= "" and arg ~= "all") and arg or nil
    Log("光环表里共 " .. #ids .. " 个技能 ID，逐个查属性…"
        .. (keyword and ("（只看名字含「" .. keyword .. "」的）") or ""))
    local hits, shown, skipped = 0, 0, 0

    for _, spellID in ipairs(ids) do
        local name = SpellName(spellID)
        local priority, important, secrecy, neverSecret = SpellFlags(spellID)
        local matchKeyword = true

        if keyword then
            matchKeyword = (type(name) == "string")
                and name:lower():find(keyword, 1, true) ~= nil
        end

        if matchKeyword and (showAll or priority or important) then
            if priority or important then hits = hits + 1 end

            if shown < MAX_LINES then
                shown = shown + 1
                Log("  " .. spellID .. "  " .. tostring(name or "?")
                    .. "  priority=" .. tostring(priority)
                    .. "  important=" .. tostring(important)
                    .. "  secrecy=" .. tostring(secrecy)
                    .. (neverSecret and "（NeverSecret，可用 includeSpellIDs）" or ""))
            else
                skipped = skipped + 1
            end
        end
    end

    Log("扫完：priority/important 命中 " .. hits .. " 个，显示 " .. shown .. " 行"
        .. (skipped > 0 and ("，还有 " .. skipped .. " 条未显示") or ""))
end

SLASH_DIGUAASQ1 = "/asq"

SlashCmdList["DIGUAASQ"] = function(msg)
    msg = tostring(msg or ""):lower():gsub("%s+", "")

    if msg == "" then
        Log("用法：/asq <法术ID> = 查单个；/asq scan [all|关键词] = 扫插件光环表")
    elseif msg:sub(1, 4) == "scan" then
        ReportScan(msg:sub(5))
    else
        local spellID = tonumber(msg)

        if spellID then
            ReportOne(spellID)
        else
            Log("看不懂这个参数：「" .. msg .. "」；用法：/asq <法术ID> 或 /asq scan [all|关键词]")
        end
    end
end
