local _, MDT = ...
local UI = MDT.UI
local Fonts = {}
UI.Fonts = Fonts
Fonts.alphabets = { "roman", "russian", "korean", "simplifiedchinese", "traditionalchinese" }
Fonts.defaultFile = "Interface\\AddOns\\MythicDungeonTools\\Fonts\\ArchivoNarrow-Bold.ttf"
Fonts.files = {
  roman = MDT.userFontFile or Fonts.defaultFile,
  russian = "Fonts\\FRIZQT___CYR.TTF",
  korean = "Fonts\\2002.TTF",
  simplifiedchinese = "Fonts\\ARKai_T.ttf",
  traditionalchinese = "Fonts\\blei00d.TTF",
}
Fonts.heightScale = { roman = 1, russian = 1, korean = 1.05, simplifiedchinese = 1.05, traditionalchinese = 1.05 }
local clientAlphabets = { ruRU = "russian", koKR = "korean", zhCN = "simplifiedchinese", zhTW = "traditionalchinese" }

function Fonts.ClientAlphabet(locale)
  return clientAlphabets[locale] or "roman"
end

function Fonts.Plan(locale, roles, flags)
  local client = Fonts.ClientAlphabet(locale)
  local plan = {}

  for role, def in pairs(roles) do
    local members = {}

    local function add(alphabet)
      members[#members + 1] = {
        alphabet = alphabet,
        file = Fonts.files[alphabet],
        height = math.floor(def.size * Fonts.heightScale[alphabet] + 0.5),
        flags = flags or "",
      }
    end

    add(client)

    for _, alphabet in ipairs(Fonts.alphabets) do
      if alphabet ~= client then add(alphabet) end
    end

    plan[role] = members
  end

  return plan
end

function Fonts.FallbackAlphabet(text, locale)
  local found = UI.Strings.Alphabet(text)
  local needed
  if found == "cyrillic" then needed = "russian"
  elseif found == "hangul" then needed = "korean"
  elseif found == "cjk" then needed = locale == "zhTW" and "traditionalchinese" or "simplifiedchinese"
  else return nil end
  if needed == Fonts.ClientAlphabet(locale) then return nil end

  return needed
end

Fonts.objects = { plain = {}, outline = {} }
Fonts.fallbacks = { plain = {}, outline = {} }
local VARIANTS = { plain = { suffix = "", flags = "" }, outline = { suffix = "_outline", flags = "OUTLINE" } }
Fonts.locale = "enUS"

local function familyName(role, variant) return "MDTFont_"..role..VARIANTS[variant].suffix end

local function samePath(a, b)
  return type(a) == "string" and (a:lower():gsub("/", "\\")) == (b:lower():gsub("/", "\\"))
end

function Fonts.Setup()
  Fonts.locale = GetLocale()

  for variant, spec in pairs(VARIANTS) do
    local plan = Fonts.Plan(Fonts.locale, UI.Theme.data.font, spec.flags)

    for role, members in pairs(plan) do
      local name = familyName(role, variant)
      local ok = type(CreateFontFamily) == "function" and pcall(CreateFontFamily, name, members)
      local font = ok and _G[name] or nil

      if not (font and samePath(font:GetFont(), Fonts.files.roman)) then
        font = CreateFont(name)
        font:SetFont(members[1].file, members[1].height, members[1].flags)
      end

      Fonts.objects[variant][role] = font
      Fonts.fallbacks[variant][role] = {}

      for _, member in ipairs(members) do
        if member.alphabet ~= members[1].alphabet then
          local fallback = CreateFont(name.."_"..member.alphabet)
          fallback:SetFont(member.file, member.height, member.flags)
          Fonts.fallbacks[variant][role][member.alphabet] = fallback
        end
      end
    end
  end
end

function Fonts.Get(role, outline)
  return Fonts.objects[outline and "outline" or "plain"][role] or error("Fonts: unknown role "..tostring(role), 2)
end

function Fonts.Apply(fontString, size, flags, text)
  local alphabet = text and Fonts.FallbackAlphabet(text, Fonts.locale) or Fonts.ClientAlphabet(Fonts.locale)
  fontString:SetFont(Fonts.files[alphabet], math.max(1, size * Fonts.heightScale[alphabet]), flags or "")
end

function Fonts.SetUserText(fontString, text, role, outline)
  local alphabet = Fonts.FallbackAlphabet(text or "", Fonts.locale)
  local font = alphabet and Fonts.fallbacks[outline and "outline" or "plain"][role][alphabet] or Fonts.Get(role, outline)
  fontString:SetFontObject(font)
  fontString:SetText(text)
end
