local SI, L = unpack((select(2, ...)))
local Module = SI:NewModule("TradeSkill", "AceEvent-3.0", "AceTimer-3.0", "AceBucket-3.0")

local _G = _G
local abs, date, floor, format, ipairs = abs, date, floor, format, ipairs
local pairs, time, tonumber, type = pairs, time, tonumber, type

local C_Item_GetItemCooldown = C_Item.GetItemCooldown
local C_Item_GetItemInfo = C_Item.GetItemInfo
local C_Spell_GetSpellLink = C_Spell.GetSpellLink
local C_Spell_GetSpellName = C_Spell.GetSpellName
local C_TradeSkillUI_GetAllRecipeIDs = C_TradeSkillUI.GetAllRecipeIDs
local C_TradeSkillUI_GetFilteredRecipeIDs = C_TradeSkillUI.GetFilteredRecipeIDs
local C_TradeSkillUI_GetRecipeCooldown = C_TradeSkillUI.GetRecipeCooldown
local C_TradeSkillUI_IsTradeSkillGuild = C_TradeSkillUI.IsTradeSkillGuild
local C_TradeSkillUI_IsTradeSkillLinked = C_TradeSkillUI.IsTradeSkillLinked

local tradeSpells = {
  [11479] = "310", 
  [11480] = "310", 
  [17559] = "310", 
  [17560] = "310", 
  [17561] = "310", 
  [17562] = "310", 
  [17563] = "310", 
  [17564] = "310", 
  [17565] = "310", 
  [17566] = "310", 
  [28566] = "2355", 
  [28567] = "2355", 
  [28568] = "2355", 
  [28569] = "2355", 
  [28580] = "2355", 
  [28581] = "2355", 
  [28582] = "2355", 
  [28583] = "2355", 
  [28584] = "2355", 
  [28585] = "2355", 
  [53771] = "2356", 
  [53773] = "2356", 
  [53774] = "2356", 
  [53775] = "2356", 
  [53776] = "2356", 
  [53777] = "2356", 
  [53779] = "2356", 
  [53780] = "2356", 
  [53781] = "2356", 
  [53782] = "2356", 
  [53783] = "2356", 
  [53784] = "2356", 
  [54020] = "2356", 
  [60893] = true, 
  [66658] = "2356", 
  [66659] = "2356", 
  [66660] = "2356", 
  [66662] = "2356", 
  [66663] = "2356", 
  [66664] = "2356", 
  [78866] = "2357", 
  [80244] = "2357", 
  [114780] = true, 
  [156587] = "1477", 
  [156588] = "1477", 
  [156589] = "1477", 
  [156590] = "1477", 
  [156592] = "1477", 
  [156593] = "1477", 
  [168042] = true, 
  [175880] = true, 
  [181643] = true, 
  [188800] = "1479", 
  [188801] = "1479", 
  [188802] = "1479", 
  [213248] = "1199", 
  [213249] = "1199", 
  [213250] = "1199", 
  [213251] = "1199", 
  [213252] = "1199", 
  [213253] = "1199", 
  [213254] = "1199", 
  [213255] = "1199", 
  [213256] = "1199", 
  [213257] = "1199", 
  [247701] = "1199", 
  [251305] = "1199", 
  [251306] = "1199", 
  [251309] = "1199", 
  [251310] = "1199", 
  [251311] = "1199", 
  [251314] = "1199", 
  [251808] = "1199", 
  [251822] = "1199", 
  [251832] = "1199", 
  [286547] = "1199", 
  [307142] = "1902", 
  [307143] = "1199", 
  [307144] = "1902", 
  [370707] = "2038", 
  [370708] = "2038", 
  [370710] = "2038", 
  [370711] = "2038", 
  [370714] = "2038", 
  [370715] = "2038", 
  [370743] = "2034", 
  [370745] = "2034", 
  [370746] = "2034", 
  [370747] = "2034", 
  [405847] = "2038", 
  [430345] = true, 
  [430618] = "2216", 
  [430619] = "2216", 
  [430620] = "2216", 
  [430621] = "2216", 
  [430622] = "2216", 
  [430623] = "2216", 
  [449571] = "2216", 
  [449572] = "2216", 
  [449573] = "2216", 
  [449574] = "2216", 
  [449575] = "2216", 
  [449938] = "2216", 
  [1230856] = true, 
  [1230887] = "2527", 
  [1230888] = "2527", 
  [1230889] = "2527", 
  [1230890] = "2527", 
  [1230891] = "2528", 
  [1230892] = "2528", 
  [1230893] = "2528", 

  [138646] = true, 
  [143255] = true, 
  [171690] = true, 
  [176090] = true, 
  [453727] = true, 

  [139176] = true, 
  [169080] = true, 
  [177054] = true, 
  [178242] = true, 
  [382354] = true, 
  [382358] = true, 
  [447312] = true, 
  [447374] = true, 

  [32866] = "1154", 
  [32867] = "1154", 
  [32868] = "1154", 
  [32869] = "1154", 
  [32870] = "1154", 
  [32871] = "1154", 
  [32872] = "1154", 
  [32873] = "1154", 
  [32874] = "1154", 
  [39961] = "1154", 
  [39963] = "1154", 
  [44794] = "1154", 
  [46597] = "1154", 
  [46601] = "1154", 
  [47280] = true, 
  [73478] = true, 
  [131593] = "1409", 
  [131686] = "1409", 
  [131688] = "1409", 
  [131690] = "1409", 
  [131691] = "1409", 
  [131695] = "1409", 
  [140050] = true, 
  [170700] = true, 
  [176087] = true, 
  [374546] = true, 
  [374547] = true, 
  [374548] = true, 
  [374549] = true, 
  [374550] = true, 
  [374551] = true, 
  [435337] = true, 
  [435338] = true, 
  [435339] = true, 
  [435369] = true, 
  [435370] = true, 

  [140040] = "1434", 
  [140041] = "1434", 
  [142976] = true, 
  [171391] = true, 
  [171713] = true, 
  [176089] = true, 

  [56005] = true, 
  [75141] = true, 
  [75142] = true, 
  [75144] = true, 
  [75145] = true, 
  [75146] = true, 
  [125557] = true, 
  [143011] = true, 
  [168835] = true, 
  [169669] = true, 
  [176058] = true, 
  [376556] = true, 
  [376557] = true, 
  [446927] = true, 
  [446928] = true, 
  [1227926] = true, 
  [1228060] = true, 

  [28027] = "1174", 
  [28028] = "1174", 
  [116499] = true, 
  [169092] = true, 
  [177043] = true, 
  [178241] = true, 

  [86654] = "1267", 
  [89244] = "1267", 
  [112996] = true, 
  [169081] = true, 
  [176513] = true, 
  [177045] = true, 
  [178240] = true, 

  [378302] = true, 

  [54710] = "item", 
  [67826] = "item", 
  [126459] = "item", 
  [161414] = "item", 
  [200061] = "item", 
  [261602] = "item", 
  [298926] = "item", 
  [67833] = "item", 
  [126755] = "item", 
  [163830] = "item", 
  [250796] = "item", 
  [299083] = "item", 
  [299084] = "item", 
  [324031] = "item", 
  [386379] = "item", 
  [448126] = "item", 
  [23453] = "item", 
  [36941] = "item", 
  [382134] = "item", 
  [442680] = "item", 
}

local itemCDs = { 
  [54710] = 40768, 
  [67826] = 49040, 
  [126459] = 87214, 
  [161414] = 111821, 
  [200061] = 144341, 
  [261602] = 156833, 
  [298926] = 168667, 
  [67833] = 48933, 
  [126755] = 87215, 
  [163830] = 112059, 
  [250796] = 151652, 
  [299083] = 168807, 
  [299084] = 168808, 
  [324031] = 172924, 
  [386379] = 198156, 
  [448126] = 221966, 
  [23453] = 18986, 
  [36941] = 30544, 
  [382134] = 193906, 
  [442680] = 219007, 
}

local categoryNames = {
  ["310"] = C_Spell_GetSpellName(2259) .. ": " .. L["Transmute"],
  ["1154"] = C_Spell_GetSpellName(25229) .. ": " .. L["Outland Cut Jewel"],
  ["1174"] = C_Spell_GetSpellName(7411) .. ": " .. C_Spell_GetSpellName(28027),
  ["1199"] = C_Spell_GetSpellName(2259) .. ": " .. L["Legion Transmute"],
  ["1267"] = C_Spell_GetSpellName(45357) .. ": " .. C_Spell_GetSpellName(86654),
  ["1409"] = C_Spell_GetSpellName(25229) .. ": " .. L["Facets of Research"],
  ["1434"] = C_Spell_GetSpellName(2108) .. ": " .. C_Spell_GetSpellName(140040),
  ["1477"] = C_Spell_GetSpellName(2259) .. ": " .. C_Spell_GetSpellName(156587),
  ["1479"] = C_Spell_GetSpellName(2259) .. ": " .. L["Wild Transmute"],
  ["1902"] = C_Spell_GetSpellName(2259) .. ": " .. C_Spell_GetSpellName(307142),
  ["2034"] = C_Spell_GetSpellName(2259) .. ": " .. L["Dragonflight Experimentation"],
  ["2038"] = C_Spell_GetSpellName(2259) .. ": " .. L["Dragonflight Transmute"],
  ["2216"] = C_Spell_GetSpellName(2259) .. ": " .. L["Khaz Algar Transmute"],
  ["2355"] = C_Spell_GetSpellName(2259) .. ": " .. L["Outland Transmute"],
  ["2356"] = C_Spell_GetSpellName(2259) .. ": " .. L["Northrend Transmute"],
  ["2357"] = C_Spell_GetSpellName(2259) .. ": " .. L["Cataclysm Transmute"],
  ["2527"] = C_Spell_GetSpellName(2259) .. ": " .. L["Midnight Mote Transmute"],
  ["2528"] = C_Spell_GetSpellName(2259) .. ": " .. L["Midnight Transmute"],
}

function Module:OnEnable()
  self:RegisterBucketEvent("TRADE_SKILL_LIST_UPDATE", 1)
  self:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
end

function Module:ScanItemCDs()
  for spellID, itemID in pairs(itemCDs) do
    local start, duration = C_Item_GetItemCooldown(itemID)
    if start and duration and start > 0 then
      self:RecordSkill(spellID, SI:GetTimeToTime(start + duration))
    end
  end
end

function Module:RecordSkill(spellID, expires)
  if not spellID then
    return
  end
  local info = tradeSpells[spellID]
  if not info then
    self.missingWarned = self.missingWarned or {}
    if expires and expires > 0 and not self.missingWarned[spellID] then
      self.missingWarned[spellID] = true
      SI:BugReport("Unrecognized trade skill cd " .. (C_Spell_GetSpellName(spellID) or "??") .. " (" .. spellID .. ")")
    end
    return
  end

  local t = SI.db.Toons[SI.thisToon]
  t.Skills = t.Skills or {}

  local index = spellID
  local spellName = C_Spell_GetSpellName(spellID)
  local title = spellName
  local link = nil
  if info == "item" then
    if not expires then
      self:ScheduleTimer("ScanItemCDs", 2) 
      return
    elseif expires - time() < 6 then
      return
    end
    if itemCDs[spellID] then
      title, link = C_Item_GetItemInfo(itemCDs[spellID])
      title = title or spellName
    end
  elseif type(info) == "string" then
    index = info
    title = categoryNames[info] or title
  elseif expires ~= 0 then
    local slink = C_Spell_GetSpellLink(spellID)
    if slink and #slink > 0 then 
      link = "\124cffffd000\124Henchant:" .. spellID .. "\124h[X]\124h\124r"
      SI.ScanTooltip:SetOwner(UIParent, "ANCHOR_NONE")
      SI.ScanTooltip:SetHyperlink(link)
      SI.ScanTooltip:Show()
      local line = _G[SI.ScanTooltip:GetName() .. "TextLeft1"]
      line = line and line:GetText()
      if line and #line > 0 then
        title = line
        link = link:gsub("X", line)
      else
        link = nil
      end
    end
  end

  if expires == 0 then
    if t.Skills[index] then 
      SI:Debug("Clearing Trade skill cd: %s (%s)", spellName, spellID)
    end
    t.Skills[index] = nil
    return
  elseif not expires then
    expires = SI:GetNextDailySkillResetTime()
    if not expires then
      return
    end 
    if type(info) == "number" then 
      expires = expires + (info - 1) * 24 * 60 * 60
    end
  end
  expires = floor(expires)

  local skillInfo = t.Skills[index] or {}
  t.Skills[index] = skillInfo
  local change = expires - (skillInfo.Expires or 0)
  if abs(change) > 180 then 
    SI:Debug(
      "Trade skill cd: "
        .. (link or title)
        .. " ("
        .. spellID
        .. ") "
        .. (skillInfo.Expires and format("%d", change) .. " sec" or "(new)")
        .. " Local time: "
        .. date("%c", expires)
    )
  end
  skillInfo.Title = title
  skillInfo.Link = link
  skillInfo.Expires = expires

  return true
end

function Module:RescanTradeSkill(spellID)
  local count = self:ScanTradeSkill()

  if count == 0 or not self.cooldownFound or not self.cooldownFound[spellID] then
    local rescanCount = self:ScanTradeSkill(true)
    SI:Debug("Rescan: " .. (rescanCount == count and "Failed" or "Success"))
  end
end

function Module:ScanTradeSkill(isAll)
  if C_TradeSkillUI_IsTradeSkillLinked() or C_TradeSkillUI_IsTradeSkillGuild() then
    return
  end

  local count = 0
  local data = isAll and C_TradeSkillUI_GetAllRecipeIDs() or C_TradeSkillUI_GetFilteredRecipeIDs()
  for _, spellID in ipairs(data) do
    local cooldown, isDayCooldown = C_TradeSkillUI_GetRecipeCooldown(spellID)
    if
      cooldown
      and isDayCooldown 
      and not tonumber(tradeSpells[spellID]) 
    then
      cooldown = SI:GetNextDailySkillResetTime()
    elseif cooldown then
      cooldown = time() + cooldown 
    else
      cooldown = 0 
    end

    self:RecordSkill(spellID, cooldown)
    if cooldown then
      self.cooldownFound = self.cooldownFound or {}
      self.cooldownFound[spellID] = true
      count = count + 1
    end
  end

  return count
end

function Module:TRADE_SKILL_LIST_UPDATE()
  self:ScanTradeSkill()
end

function Module:UNIT_SPELLCAST_SUCCEEDED(_, unit, _, spellID)
  if unit ~= "player" or not tradeSpells[spellID] then
    return
  end

  SI:Debug("UNIT_SPELLCAST_SUCCEEDED: %s (%s)", C_Spell_GetSpellLink(spellID), spellID)

  if not self:RecordSkill(spellID) then
    return
  end
  self:ScheduleTimer("RescanTradeSkill", 0.5, spellID)
end
