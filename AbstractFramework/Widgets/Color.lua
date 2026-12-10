local AF = select(2, ...)
local RAID_CLASS_COLORS = RAID_CLASS_COLORS
local UnitPowerType = UnitPowerType
local UnitReaction = UnitReaction
local UnitIsPlayer = UnitIsPlayer
local UnitInPartyIsAI = UnitInPartyIsAI
local UnitClassBase = AF.UnitClassBase
local UnitGUID = UnitGUID
local UnitEffectiveLevel = UnitEffectiveLevel
local UnitIsWildBattlePet = UnitIsWildBattlePet
local UnitIsBattlePetCompanion = UnitIsBattlePetCompanion
local GetRelativeDifficultyColor = GetRelativeDifficultyColor
local GetCreatureDifficultyColor = GetCreatureDifficultyColor
local QuestDifficultyColors = QuestDifficultyColors
local GetPetTeamAverageLevel = C_PetJournal and C_PetJournal.GetPetTeamAverageLevel
local ACCENT_COLOR = {["hex"] = "ffff6600", ["t"] = {1, 0.4, 0, 1}, ["normal"] = {1, 0.4, 0, 0.3}, ["hover"] = {1, 0.4, 0, 0.6}}
local ACCENT_COLOR_ALT = {["hex"] = "ffff0066", ["t"] = {1, 0, 0.4, 1}, ["normal"] = {1, 0, 0.4, 0.3}, ["hover"] = {1, 0, 0.4, 0.6}}
local COLORS = {
    ["accent"] = AF.Copy(ACCENT_COLOR),
    ["blazing_tangerine"] = AF.Copy(ACCENT_COLOR),
    ["vivid_raspberry"] = AF.Copy(ACCENT_COLOR_ALT),
    ["background"] = {["hex"] = "d91a1a1a", ["t"] = {0.1, 0.1, 0.1, 0.85}},
    ["background_lighter"] = {["hex"] = "d9333333", ["t"] = {0.2, 0.2, 0.2, 0.85}},
    ["border"] = {["hex"] = "ff000000", ["t"] = {0, 0, 0, 1}},
    ["header"] = {["hex"] = "ff202020", ["t"] = {0.127, 0.127, 0.127, 1}},
    ["widget"] = {["hex"] = "ff262626", ["t"] = {0.15, 0.15, 0.15, 1}},
    ["widget_dark"] = {["hex"] = "ff202020", ["t"] = {0.127, 0.127, 0.127, 1}},
    ["widget_highlight"] = {["hex"] = "ff333333", ["t"] = {0.2, 0.2, 0.2, 1}},
    ["mask"] = {["hex"] = "b3333333", ["t"] = {0.2, 0.2, 0.2, 0.7}},
    ["combat_mask"] = {["hex"] = "bf332b2b", ["t"] = {0.2, 0.17, 0.17, 0.75}},
    ["disabled"] = {["hex"] = "ff666666", ["t"] = {0.4, 0.4, 0.4, 1}},
    ["none"] = {["hex"] = "00000000", ["t"] = {0, 0, 0, 0}},
    ["yellow_text"] = {["hex"] = "ffffd100", ["t"] = {1, 0.82, 0, 1}},
    ["shadow"] = {["hex"] = "3f000000", ["t"] = {0, 0, 0, 0.25}},
    ["font_shadow"] = {["hex"] = "ff000000", ["t"] = {0, 0, 0, 1}},
    ["tip"] = {["hex"] = "ffb2b2b2", ["t"] = {0.7, 0.7, 0.7, 1}},
    ["highlight"] = {["hex"] = "40ffffff", ["t"] = {1, 1, 1, 0.25}},
    ["highlight_add"] = {["hex"] = "ff1a1a1a", ["t"] = {0.1, 0.1, 0.1, 1}},
    ["sheet_normal"] = {["t"] = {0.15, 0.15, 0.15, 0.9}},
    ["sheet_normal2"] = {["t"] = {0.17, 0.17, 0.17, 0.9}},
    ["sheet_highlight"] = {["t"] = {0.2, 0.2, 0.2, 0.9}},
    ["sheet_cell_highlight"] = {["t"] = {0.3, 0.3, 0.3, 0.9}},
    ["red"] = {["hex"] = "ffff0000", ["t"] = {1, 0, 0, 1}},
    ["yellow"] = {["hex"] = "ffffff00", ["t"] = {1, 1, 0, 1}},
    ["green"] = {["hex"] = "ff00ff00", ["t"] = {0, 1, 0, 1}},
    ["cyan"] = {["hex"] = "ff00ffff", ["t"] = {0, 1, 1, 1}},
    ["blue"] = {["hex"] = "ff0000ff", ["t"] = {0, 0, 1, 1}},
    ["purple"] = {["hex"] = "ffff00ff", ["t"] = {1, 0, 1, 1}},
    ["white"] = {["hex"] = "ffffffff", ["t"] = {1, 1, 1, 1}},
    ["black"] = {["hex"] = "ff000000", ["t"] = {0, 0, 0, 1}},
    ["coin_gold"] = {["hex"] = "ffffd300", ["t"] = {1, 0.827, 0, 1}},
    ["coin_silver"] = {["hex"] = "ffb2b2b2", ["t"] = {0.7, 0.7, 0.7, 1}},
    ["coin_copper"] = {["hex"] = "ffcc7f3f", ["t"] = {0.8, 0.5, 0.25, 1}},
    ["darkgray"] = {["hex"] = "ff919191", ["t"] = {0.57, 0.57, 0.57, 1}},
    ["gray"] = {["hex"] = "ffb2b2b2", ["t"] = {0.7, 0.7, 0.7, 1}},
    ["lightgray"] = {["hex"] = "ffd3d3d3", ["t"] = {0.83, 0.83, 0.83, 1}},
    ["sand"] = {["hex"] = "ffeccc68", ["t"] = {0.93, 0.8, 0.41, 1}},
    ["gold"] = {["hex"] = "ffffd300", ["t"] = {1, 0.827, 0, 1}},
    ["darkred"] = {["hex"] = "ff402020", ["t"] = {0.17, 0.13, 0.13, 1}},
    ["orange"] = {["hex"] = "ffffa502", ["t"] = {1, 0.65, 0.01, 1}},
    ["orangered"] = {["hex"] = "ffff4f00", ["t"] = {1, 0.31, 0, 1}},
    ["firebrick"] = {["hex"] = "ffff3030", ["t"] = {1, 0.19, 0.19, 1}},
    ["coral"] = {["hex"] = "ffff7f50", ["t"] = {1, 0.5, 0.31, 1}},
    ["tomato"] = {["hex"] = "ffff6348", ["t"] = {1, 0.39, 0.28, 1}},
    ["lightred"] = {["hex"] = "ffff4757", ["t"] = {1, 0.28, 0.34, 1}},
    ["classicrose"] = {["hex"] = "fffbcce7", ["t"] = {0.98, 0.8, 0.91, 1}},
    ["lavender"] = {["hex"] = "fff5baff", ["t"] = {0.96, 0.73, 1, 1}},
    ["pink"] = {["hex"] = "fffb7299", ["t"] = {0.98, 0.45, 0.6, 1}},
    ["hotpink"] = {["hex"] = "ffff4466", ["t"] = {1, 0.27, 0.4, 1}},
    ["softlime"] = {["hex"] = "ff7bed9f", ["t"] = {0.48, 0.93, 0.62, 1}},
    ["lime"] = {["hex"] = "ff2ed573", ["t"] = {0.18, 0.84, 0.45, 1}},
    ["brightgreen"] = {["hex"] = "ff66ff00", ["t"] = {0.4, 1, 0, 1}},
    ["chartreuse"] = {["hex"] = "ff80ff00", ["t"] = {0.502, 1, 0, 1}},
    ["lightblue"] = {["hex"] = "ffadd8e6", ["t"] = {0.68, 0.85, 0.9, 1}},
    ["skyblue"] = {["hex"] = "ff00ccff", ["t"] = {0, 0.8, 1, 1}},
    ["vividblue"] = {["hex"] = "ff1e90ff", ["t"] = {0.12, 0.56, 1, 1}},
    ["softblue"] = {["hex"] = "ff5352ed", ["t"] = {0.33, 0.32, 0.93, 1}},
    ["brightblue"] = {["hex"] = "ff3742fa", ["t"] = {0.22, 0.26, 0.98, 1}},
    ["guild"] = {["hex"] = "ff40ff40", ["t"] = {0.251, 1, 0.251, 1}},
    ["DEATHKNIGHT"] = {["hex"] = "ffc41e3a", ["t"] = {0.7686275243759155, 0.1176470667123795, 0.2274509966373444}},
    ["DEMONHUNTER"] = {["hex"] = "ffa330c9", ["t"] = {0.6392157077789307, 0.1882353127002716, 0.7882353663444519}},
    ["DRUID"] = {["hex"] = "ffff7c0a", ["t"] = {1, 0.4862745404243469, 0.03921568766236305}},
    ["EVOKER"] = {["hex"] = "ff33937f", ["t"] = {0.2000000178813934, 0.5764706134796143, 0.4980392456054688}},
    ["HUNTER"] = {["hex"] = "ffaad372", ["t"] = {0.6666666865348816, 0.8274510502815247, 0.4470588564872742}},
    ["MAGE"] = {["hex"] = "ff3fc7eb", ["t"] = {0.2470588386058807, 0.7803922295570374, 0.9215686917304993}},
    ["MONK"] = {["hex"] = "ff00ff98", ["t"] = {0, 1, 0.5960784554481506}},
    ["PALADIN"] = {["hex"] = "fff48cba", ["t"] = {0.9568628072738647, 0.5490196347236633, 0.729411780834198}},
    ["PRIEST"] = {["hex"] = "ffffffff", ["t"] = {1, 1, 1}},
    ["ROGUE"] = {["hex"] = "fffff468", ["t"] = {1, 0.9568628072738647, 0.4078431725502014}},
    ["SHAMAN"] = {["hex"] = "ff0070dd", ["t"] = {0, 0.4392157196998596, 0.8666667342185974}},
    ["WARLOCK"] = {["hex"] = "ff8788ee", ["t"] = {0.529411792755127, 0.5333333611488342, 0.9333333969116211}},
    ["WARRIOR"] = {["hex"] = "ffc69b6d", ["t"] = {0.7764706611633301, 0.6078431606292725, 0.4274510145187378}},
    ["UNKNOWN"] = {["hex"] = "ff666666", ["t"] = {0.4, 0.4, 0.4}},
    ["PET"] = {["hex"] = "ff7f7fff", ["t"] = {0.5, 0.5, 1}},
    ["VEHICLE"] = {["hex"] = "ff00ff33", ["t"] = {0, 1, 0.2}},
    ["NPC"] = {["hex"] = "ff00ff33", ["t"] = {0, 1, 0.2}},
    ["Horde"] = {["hex"] = "ffc70000", ["t"] = {0.78, 0, 0}},
    ["Alliance"] = {["hex"] = "ff1a80ff", ["t"] = {0.1, 0.5, 1}},
    ["TANK"] = {["hex"] = "ff627ee2", ["t"] = {0.38, 0.49, 0.89}},
    ["HEALER"] = {["hex"] = "ff4baa4e", ["t"] = {0.29, 0.67, 0.31}},
    ["DAMAGER"] = {["hex"] = "ffa74c4d", ["t"] = {0.65, 0.3, 0.3}},
    ["FRIENDLY"] = {["hex"] = "ff4ab04d", ["t"] = {0.29, 0.69, 0.3}},
    ["NEUTRAL"] = {["hex"] = "ffd9c45c", ["t"] = {0.85, 0.77, 0.36}},
    ["HOSTILE"] = {["hex"] = "ffc74040", ["t"] = {0.78, 0.25, 0.25}},
    ["OFFLINE"] = {["hex"] = "ff666666", ["t"] = {0.4, 0.4, 0.4}},
    ["CHARMED"] = {["hex"] = "ff8000ff", ["t"] = {0.5, 0, 1}},
    ["TAP_DENIED"] = {["hex"] = "ff7f7f7f", ["t"] = {0.5, 0.5, 0.5}},
    ["aura_curse"] = {["hex"] = "ff9900ff", ["t"] = {0.6, 0, 1}},
    ["aura_disease"] = {["hex"] = "ff996600", ["t"] = {0.6, 0.4, 0}},
    ["aura_magic"] = {["hex"] = "ff3399ff", ["t"] = {0.2, 0.6, 1}},
    ["aura_poison"] = {["hex"] = "ff009900", ["t"] = {0, 0.6, 0}},
    ["aura_bleed"] = {["hex"] = "ffff3399", ["t"] = {1, 0.2, 0.6}},
    ["aura_debuff"] = {["hex"] = "ffcc0000", ["t"] = {0.8, 0, 0}},
    ["aura_none"] = {["hex"] = "ff000000", ["t"] = {0, 0, 0}},
    ["aura_castbyme"] = {["hex"] = "ff00cc00", ["t"] = {0, 0.8, 0}},
    ["aura_dispellable"] = {["hex"] = "ffffff00", ["t"] = {1, 1, 0}},
    ["marker1"] = {["hex"] = "ffffff00", ["t"] = {1, 1, 0}},
    ["marker2"] = {["hex"] = "ffff7f3f", ["t"] = {1, 0.5, 0.25}},
    ["marker3"] = {["hex"] = "ffa335ee", ["t"] = {0.6, 0.2, 0.8}},
    ["marker4"] = {["hex"] = "ff1eff00", ["t"] = {0.118, 1, 0}},
    ["marker5"] = {["hex"] = "ffaaaadd", ["t"] = {0.67, 0.67, 0.87}},
    ["marker6"] = {["hex"] = "ff0070dd", ["t"] = {0, 0.439, 0.867}},
    ["marker7"] = {["hex"] = "ffff2020", ["t"] = {1, 0.125, 0.125}},
    ["marker8"] = {["hex"] = "ffffffff", ["t"] = {1, 1, 1}},
    ["MANA"] = {["hex"] = "ff007fff", ["t"] = {0, 0.5, 1}},
    ["RAGE"] = {["hex"] = "ffff0000", ["t"] = {1, 0, 0}},
    ["FOCUS"] = {["hex"] = "ffff7f3f", ["t"] = {1, 0.50, 0.25}},
    ["ENERGY"] = {["hex"] = "ffffff00", ["t"] = {1, 1, 0}},
    ["COMBO_POINTS"] = {["hex"] = "fffff468", ["t"] = {1, 0.96, 0.41}},
    ["RUNE_BLOOD"] = {["hex"] = "ffff4040", ["t"] = {1, 0.25, 0.25}},
    ["RUNE_FROST"] = {["hex"] = "ff5798db", ["t"] = {0.34, 0.6, 0.86}},
    ["RUNE_UNHOLY"] = {["hex"] = "ff99d144", ["t"] = {0.6, 0.82, 0.27}},
    ["RUNIC_POWER"] = {["hex"] = "ff00d1ff", ["t"] = {0, 0.82, 1}},
    ["SOUL_SHARDS"] = {["hex"] = "ff9482c9", ["t"] = {0.58, 0.51, 0.79}},
    ["LUNAR_POWER"] = {["hex"] = "ff4c84e5", ["t"] = {0.30, 0.52, 0.90}},
    ["HOLY_POWER"] = {["hex"] = "fff2e54d", ["t"] = {0.95, 0.9, 0.3}},
    ["MAELSTROM"] = {["hex"] = "ff007fff", ["t"] = {0, 0.5, 1}},
    ["INSANITY"] = {["hex"] = "ff9933ff", ["t"] = {0.6, 0.2, 1}},
    ["CHI"] = {["hex"] = "ffb5ffea", ["t"] = {0.71, 1, 0.92}},
    ["ESSENCE"] = {["hex"] = "FF76DFD1", ["t"] = {0.46, 0.87, 0.82}, ["start"] = {0.71, 0.82, 1}, ["end"] = {1, 0.75, 0.75}},
    ["ARCANE_CHARGES"] = {["hex"] = "ff009eff", ["t"] = {0, 0.62, 1}},
    ["FURY"] = {["hex"] = "ffc842fc", ["t"] = {0.788, 0.259, 0.992}},
    ["PAIN"] = {["hex"] = "ffff9c00", ["t"] = {1, 0.612, 0}},
    ["AMMOSLOT"] = {["hex"] = "ffcc9900", ["t"] = {0.80, 0.60, 0}},
    ["FUEL"] = {["hex"] = "ff008c7f", ["t"] = {0.0, 0.55, 0.5}},
    ["EBON_MIGHT"] = {["hex"] = "ffe58c4c", ["t"] = {0.9, 0.55, 0.3}},
    ["STAGGER_GREEN"] = {["hex"] = "ff84ff84", ["t"] = {0.52, 1, 0.52,}},
    ["STAGGER_YELLOW"] = {["hex"] = "fffff9b7", ["t"] = {1, 0.98, 0.72}},
    ["STAGGER_RED"] = {["hex"] = "ffff6b6b", ["t"] = {1, 0.42, 0.42}},
    ["Poor"] = {["hex"] = "ff9d9d9d", ["t"] = {0.615686297416687, 0.615686297416687, 0.615686297416687, 1}},
    ["Common"] = {["hex"] = "ffffffff", ["t"] = {1, 1, 1, 1}},
    ["Uncommon"] = {["hex"] = "ff1eff00", ["t"] = {0.1176470667123795, 1, 0, 1}},
    ["Rare"] = {["hex"] = "ff0070dd", ["t"] = {0, 0.4392157196998596, 0.8666667342185974, 1}},
    ["Epic"] = {["hex"] = "ffa335ee", ["t"] = {0.6392157077789307, 0.207843154668808, 0.9333333969116211, 1}},
    ["Legendary"] = {["hex"] = "ffff8000", ["t"] = {1, 0.501960813999176, 0, 1}},
    ["Artifact"] = {["hex"] = "ffe6cc80", ["t"] = {0.9019608497619629, 0.8000000715255737, 0.501960813999176, 1}},
    ["Heirloom"] = {["hex"] = "ff00ccff", ["t"] = {0, 0.8000000715255737, 1, 1}},
    ["WoWToken"] = {["hex"] = "ff00ccff", ["t"] = {0, 0.8000000715255737, 1, 1}},
}
AF.RegisterCallback("AF_LOADED", function()

    if AFConfig.accentColor.type == "custom" then
        COLORS["accent"] = AFConfig.accentColor.color
    elseif AFConfig.accentColor.type == "class" then
        COLORS["accent"] = AF.BuildAccentColorTable(AF.player.class)
    end
end, "high")

function AF.HasColor(color)
    return COLORS[color] and true or false
end

function AF.GetColorRGB(color, alpha, factor)
    color = color or "white"

    if color:find("^#") then
        if alpha or factor then
            color = AF.ScaleColorHex(color, factor, alpha)
        end

        return AF.ConvertHEXToRGB(color)
    end

    if alpha or factor then
        factor = factor or 1
        alpha = alpha or COLORS[color]["t"][4] or 1

        return COLORS[color]["t"][1] * factor, COLORS[color]["t"][2] * factor, COLORS[color]["t"][3] * factor, alpha
    end

    return COLORS[color]["t"][1], COLORS[color]["t"][2], COLORS[color]["t"][3], COLORS[color]["t"][4] or 1
end

function AF.GetColorTable(color, alpha, factor)
    color = color or "white"

    if color:find("^#") then
        if alpha or factor then
            color = AF.ScaleColorHex(color, factor, alpha)
        end

        return {AF.ConvertHEXToRGB(color)}
    end

    factor = factor or 1
    alpha = alpha or COLORS[color]["t"][4] or 1

    return {COLORS[color]["t"][1] * factor, COLORS[color]["t"][2] * factor, COLORS[color]["t"][3] * factor, alpha}
end

function AF.GetColorHex(color, alpha, factor)
    color = color or "white"

    if color:find("^#") then
        if alpha or factor then
            return AF.ScaleColorHex(color, factor, alpha)
        else
            return color:gsub("#", "")
        end
    end

    if alpha or factor then
        local r, g, b, a = AF.GetColorRGB(color, alpha, factor)

        return AF.ConvertRGBToHEX(r, g, b, a)
    end

    if not COLORS[color]["hex"] then
        COLORS[color]["hex"] = AF.ConvertRGB256ToHEX(AF.ConvertToRGB256(unpack(COLORS[color]["t"])))
    end

    return COLORS[color]["hex"]
end

function AF.GetColorStr(color, alpha, factor)
    local hex = AF.GetColorHex(color, alpha, factor)

    if #hex == 8 then
        return "|c" .. hex
    else
        return "|cff" .. hex
    end
end

function AF.GetAuraTypeColor(auraType, alpha)
    auraType = auraType and "aura_" .. strlower(auraType)

    if COLORS[auraType] then
        return AF.GetColorRGB(auraType, alpha)
    else
        return AF.GetColorRGB("black", alpha)
    end
end

local GetItemQualityColor = C_Item.GetItemQualityColor
local QUALITY_MAP = AF.TransposeTable(Enum.ItemQuality)

function AF.GetItemQualityColor(quality, useDefault)

    if not quality then
        return 0, 0, 0
    end

    local r, g, b

    if useDefault then
        r, g, b = GetItemQualityColor(quality)
    else
        r, g, b = AF.GetColorRGB(QUALITY_MAP[quality] or "none")
    end

    return r, g, b
end

local ADDONS = AF.REGISTERED_ADDONS
local GetAddon = AF.GetAddon

local function BuildColorTable(color)

    if type(color) == "string" then
        if COLORS[color] then
            return COLORS[color]
        else
            color = color:gsub("#", "")
            color = strlower(color)
            local hex = strlen(color) == 6 and "ff" .. color or color

            return {["hex"] = hex, ["t"] = {AF.ConvertHEXToRGB(hex)}}
        end
    elseif type(color) == "table" then
        if #color == 3 then
            color[4] = 1
        end

        return {["hex"] = AF.ConvertRGBToHEX(AF.UnpackColor(color)), ["t"] = color}
    end
end

function AF.BuildAccentColorTable(color, buttonNormalColor, buttonHoverColor)
    local t = BuildColorTable(color)
    local normal

    if buttonNormalColor then
        normal = BuildColorTable(buttonNormalColor)["t"]
    else
        normal = AF.Copy(t["t"])
        normal[4] = 0.3
    end

    local hover

    if buttonHoverColor then
        hover = BuildColorTable(buttonHoverColor)["t"]
    else
        hover = AF.Copy(t["t"])
        hover[4] = 0.6
    end

    return {["hex"] = t["hex"], ["t"] = t["t"], ["normal"] = normal, ["hover"] = hover}
end

function AF.SetAccentColor(color, buttonNormalColor, buttonHoverColor)
    assert(AFConfig, "AFConfig not loaded")
    COLORS["accent"] = AF.BuildAccentColorTable(color, buttonNormalColor, buttonHoverColor)
    AFConfig.accentColor.type = "custom"
    AFConfig.accentColor.color = COLORS["accent"]
end

function AF.ResetAccentColor()
    assert(AFConfig, "AFConfig not loaded")
    COLORS["accent"] = AF.Copy(ACCENT_COLOR)
    AFConfig.accentColor.type = "default"
end

function AF.GetAccentColorRGB(alpha, factor)
    return AF.GetColorRGB("accent", alpha, factor)
end

function AF.GetAccentColorTable(alpha, factor)
    return AF.GetColorTable("accent", alpha, factor)
end

function AF.GetAccentColorHex(alpha, factor)
    return AF.GetColorHex("accent", alpha, factor)
end

function AF.SetAddonAccentColor(addon, color, buttonNormalColor, buttonHoverColor)
    addon = addon or GetAddon()
    assert(type(addon) == "string", "no registered addon found")
    local t = BuildColorTable(color)
    local normal

    if buttonNormalColor then
        normal = BuildColorTable(buttonNormalColor)["t"]
    else
        normal = AF.Copy(t["t"])
        normal[4] = 0.3
    end

    local hover

    if buttonHoverColor then
        hover = BuildColorTable(buttonHoverColor)["t"]
    else
        hover = AF.Copy(t["t"])
        hover[4] = 0.6
    end

    COLORS[addon] = {["hex"] = t["hex"], ["t"] = t["t"], ["normal"] = normal, ["hover"] = hover}

    if type(AF.REGISTERED_ADDONS[addon]) == "string" then
        COLORS[AF.REGISTERED_ADDONS[addon]] = COLORS[addon]
    end
end

function AF.GetAddonAccentColorName(addon)
    addon = addon or GetAddon()

    if addon and COLORS[addon] then
        return addon
    end

    return "accent"
end

function AF.GetAddonAccentColorTable(addon, alpha, factor)
    return AF.GetColorTable(AF.GetAddonAccentColorName(addon), alpha, factor)
end

function AF.GetAddonAccentColorRGB(addon, alpha, factor)
    return AF.GetColorRGB(AF.GetAddonAccentColorName(addon), alpha, factor)
end

function AF.GetAddonAccentColorHex(addon, alpha, factor)
    return AF.GetColorHex(AF.GetAddonAccentColorName(addon), alpha, factor)
end

function AF.GetClassColor(class, alpha, factor)
    factor = factor or 1

    if class and COLORS[class] then
        return AF.GetColorRGB(class, alpha, factor)
    end

    if class and RAID_CLASS_COLORS[class] then
        local r, g, b = RAID_CLASS_COLORS[class]:GetRGB()

        return r * factor, g * factor, b * factor, alpha or 1
    end

    return AF.GetColorRGB("UNKNOWN")
end

function AF.GetUnitClassColor(unit)
    local class

    if UnitIsPlayer(unit) or UnitInPartyIsAI(unit) then
        class = UnitClassBase(unit)
    elseif AF.IsPet(unit) then
        class = "PET"
    elseif AF.IsVehicle(UnitGUID(unit)) then
        class = "VEHICLE"
    else
        class = "NPC"
    end

    return AF.GetClassColor(class)
end

function AF.GetReactionColor(unit, alpha, factor)
    local reaction = UnitReaction(unit, "player") or 0

    if reaction <= 2 then
        return AF.GetColorRGB("HOSTILE", alpha, factor)
    elseif reaction <= 4 then
        return AF.GetColorRGB("NEUTRAL", alpha, factor)
    else
        return AF.GetColorRGB("FRIENDLY", alpha, factor)
    end
end

function AF.GetUnitColor(unit)

    if UnitIsPlayer(unit) or UnitInPartyIsAI(unit) then
        local class = UnitClassBase(unit)

        return AF.GetClassColor(class)
    else
        return AF.GetReactionColor(unit)
    end
end

function AF.GetUnitColorName(unit)
    local name

    if UnitIsPlayer(unit) or UnitInPartyIsAI(unit) then
        local class = UnitClassBase(unit)
        name = class
    else
        local reaction = UnitReaction(unit, "player") or 0

        if reaction <= 2 then
            name = "HOSTILE"
        elseif reaction <= 4 then
            name = "NEUTRAL"
        else
            name = "FRIENDLY"
        end
    end

    return name
end

function AF.GetLevelColor(unit)

    if (AF.isRetail or AF.isMists) and (UnitIsWildBattlePet(unit) or UnitIsBattlePetCompanion(unit)) then
        local teamLevel = GetPetTeamAverageLevel()
        local level = UnitBattlePetLevel(unit)

        if teamLevel ~= level then
            color = GetRelativeDifficultyColor(teamLevel, level)
        else
            color = QuestDifficultyColors.difficult
        end
    else
        color = GetCreatureDifficultyColor(UnitEffectiveLevel(unit))
    end

    return color.r, color.g, color.b
end

function AF.GetPowerColor(power, unit, alpha, factor)
    factor = factor or 1

    if COLORS[power] then
        if COLORS[power]["start"] then
            return COLORS[power]["start"][1] * factor, COLORS[power]["start"][2] * factor, COLORS[power]["start"][3] * factor, alpha,
                COLORS[power]["end"][1] * factor, COLORS[power]["end"][2] * factor, COLORS[power]["end"][3] * factor, alpha
        else
            return AF.GetColorRGB(power, alpha, factor)
        end
    end

    if unit then
        local r, g, b = select(3, UnitPowerType(unit))

        if r then
            return r * factor, g * factor, b * factor, alpha
        end
    end

    return AF.GetColorRGB("MANA", alpha, factor)
end

function AF.AddColor(name, color)

    if type(color) == "string" then
        color = color:gsub("#", "")
        color = strlower(color)
        local hex = strlen(color) == 6 and "ff" .. color or color
        COLORS[name] = {["hex"] = hex, ["t"] = {AF.ConvertHEXToRGB(hex)}}
    elseif type(color) == "table" then
        if #color == 3 then
            color[4] = 1
        end

        COLORS[name] = {["t"] = color, ["hex"] = AF.ConvertRGBToHEX(AF.UnpackColor(color))}
    end
end

function AF.AddColors(t)

    for k, v in pairs(t) do
        AF.AddColor(k, v)
    end
end

function AF.UnpackColor(t, alpha)
    return t[1], t[2], t[3], alpha or t[4] or 1
end

function AF.ExtractColor(t, alpha)
    return t.r, t.g, t.b, alpha or t.a or 1
end

function AF.ColorFontString(fs, color)
    local r, g, b, a

    if type(color) == "string" then
        r, g, b, a = AF.GetColorRGB(color)
    elseif type(color) == "table" then
        r, g, b, a = AF.UnpackColor(color)
    else
        r, g, b, a = 1, 1, 1, 1
    end

    fs:SetTextColor(r, g, b, a)
end

function AF.WrapTextInColor(text, name)

    if not COLORS[name] then
        return text
    end

    return AF.WrapTextInColorCode(text, AF.GetColorHex(name))
end

function AF.WrapTextInColorRGB(text, r, g, b)
    return AF.WrapTextInColorCode(text, AF.ConvertRGBToHEX(r, g, b, 1))
end

function AF.WrapTextInQualityColor(text, quality)
    local hex = select(4, GetItemQualityColor(quality))

    return format("|c%s%s|r", hex, text)
end

function AF.WrapTextInColorCode(text, colorHexString)
    colorHexString = colorHexString:gsub("#", "")
    colorHexString = colorHexString or "ffffffff"

    if #colorHexString == 6 then
        colorHexString = "ff" .. colorHexString
    end

    return format("|c%s%s|r", colorHexString, text)
end

function AF.GetGradientText(text, startColor, endColor)
    local gradient = ""
    local length = string.utf8len(text)
    local r1, g1, b1, r2, g2, b2

    if COLORS[startColor] then
        r1, g1, b1 = AF.ConvertHEXToRGB256(AF.GetColorHex(startColor))
    else
        r1, g1, b1 = AF.ConvertHEXToRGB256(startColor)
    end

    if COLORS[endColor] then
        r2, g2, b2 = AF.ConvertHEXToRGB256(AF.GetColorHex(endColor))
    else
        r2, g2, b2 = AF.ConvertHEXToRGB256(endColor)
    end

    local r, g, b, hex

    for i = 0, length - 1 do
        r = AF.Interpolate(r1, r2, i, length - 1)
        g = AF.Interpolate(g1, g2, i, length - 1)
        b = AF.Interpolate(b1, b2, i, length - 1)
        hex = AF.ConvertRGB256ToHEX(r, g, b)
        gradient = gradient .. "|cff" .. hex .. string.utf8sub(text, i + 1, i + 1) .. "|r"
    end

    return gradient
end

local BUTTON_COLOR_NORMAL = COLORS.widget.t
local BUTTON_COLOR_HOVER = COLORS.widget_highlight.t
local BUTTON_COLOR_TRANSPARENT = COLORS.none.t
local BUTTON_COLORS = {
    ["static"] = {["normal"] = BUTTON_COLOR_NORMAL, ["hover"] = BUTTON_COLOR_NORMAL},
    ["widget"] = {["normal"] = BUTTON_COLOR_NORMAL, ["hover"] = BUTTON_COLOR_HOVER},
    ["none"] = {["normal"] = BUTTON_COLOR_TRANSPARENT, ["hover"] = BUTTON_COLOR_TRANSPARENT},
    ["gray_hover"] = {["normal"] = BUTTON_COLOR_TRANSPARENT, ["hover"] = {1, 1, 1, 0.1}},
    ["red"] = {["normal"] = {0.6, 0.1, 0.1, 0.6}, ["hover"] = {0.6, 0.1, 0.1, 1}},
    ["green"] = {["normal"] = {0.1, 0.6, 0.1, 0.6}, ["hover"] = {0.1, 0.6, 0.1, 1}},
    ["blue"] = {["normal"] = {0, 0.5, 0.8, 0.6}, ["hover"] = {0, 0.5, 0.8, 1}},
}

function AF.GetButtonNormalColor(name)
    name = name or GetAddon() or "accent"

    if BUTTON_COLORS[name] then
        return BUTTON_COLORS[name]["normal"]
    end

    if name:find("transparent$") then
        return BUTTON_COLOR_TRANSPARENT
    end

    if name:find("hover$") then
        return BUTTON_COLOR_NORMAL
    end

    if name:find("^accent") then
        return COLORS["accent"]["normal"]
    end

    if COLORS[name] then
        if COLORS[name]["normal"] then
            return COLORS[name]["normal"]
        else
            return {COLORS[name]["t"][1], COLORS[name]["t"][2], COLORS[name]["t"][3], min(0.3, COLORS[name]["t"][4] or 1)}
        end
    end

    error("no such button normal color: " .. name)
end

function AF.GetButtonHoverColor(name)
    name = name or GetAddon() or "accent"
    local baseName = name:gsub("_hover$", ""):gsub("_transparent$", "")

    if BUTTON_COLORS[name] then
        return BUTTON_COLORS[name]["hover"]
    elseif BUTTON_COLORS[baseName] then
        return BUTTON_COLORS[baseName]["hover"]
    end

    if name:find("^accent") then
        return COLORS["accent"]["hover"]
    end

    if COLORS[name] then
        if COLORS[name]["hover"] then
            return COLORS[name]["hover"]
        else
            return {COLORS[name]["t"][1], COLORS[name]["t"][2], COLORS[name]["t"][3], min(0.6, COLORS[name]["t"][4] or 1)}
        end
    elseif COLORS[baseName] then
        if COLORS[baseName]["hover"] then
            return COLORS[baseName]["hover"]
        else
            return {COLORS[baseName]["t"][1], COLORS[baseName]["t"][2], COLORS[baseName]["t"][3], min(0.6, COLORS[baseName]["t"][4] or 1)}
        end
    end

    error("no such button hover color: " .. name)
end

function AF.AddButtonColor(name, normalColor, hoverColor)
    BUTTON_COLORS[name] = {["normal"] = normalColor, ["hover"] = hoverColor}
end

function AF.AddButtonColors(t)

    for k, v in pairs(t) do
        AF.AddColor(k, v.normalColor, v.hoverColor)
    end
end