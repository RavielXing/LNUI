---@class addonTableCoolinator
local addonTable = select(2, ...)

addonTable.CallbackRegistry = CreateFromMixins(CallbackRegistryMixin)
addonTable.CallbackRegistry:OnLoad()
addonTable.CallbackRegistry:GenerateCallbackEvents(addonTable.Constants.Events)

local hidden = CreateFrame("Frame")
hidden:Hide()
addonTable.hiddenFrame = hidden

local function ImportExisting()
  if not C_CooldownViewer then
    return
  end

  local spec = addonTable.Utilities.GetSpecID()
  local existing = addonTable.Core.GetExistingLayoutName()
  local assignments = addonTable.Config.Get(addonTable.Config.Options.DESIGN_ASSIGNMENTS)
  -- Import existing layout (if set)
  if existing and (assignments[spec] == nil or assignments[spec] == addonTable.Constants.DefaultName) then
    local designs = addonTable.Config.Get(addonTable.Config.Options.DESIGNS)[spec]
    local newName = addonTable.Locales.IMPORTED_X:format(existing)
    local new = addonTable.Core.GenerateCoolinatorLayoutFromExisting(existing)
    if not new.entries[1] or #new.entries[1].entries == 0 then
      return
    end
    designs[newName] = new
    assignments[spec] = newName

    return true
  end
  return false
end

function addonTable.Core.AutoGenerateLayout(name)
  local spec = addonTable.Utilities.GetSpecID()
  local designs = addonTable.Config.Get(addonTable.Config.Options.DESIGNS)
  if not designs[spec] then
    designs[spec] = {}
  end
  designs[spec][name or addonTable.Constants.DefaultName] = addonTable.Core.GenerateDefaultCDMLayout()
  local assignments = addonTable.Config.Get(addonTable.Config.Options.DESIGN_ASSIGNMENTS)
  if assignments[spec] == nil then
    assignments[spec] = addonTable.Constants.DefaultName
  end
end

function addonTable.Core.Initialize()
  addonTable.Config.InitializeData()
  addonTable.SlashCmd.Initialize()

  addonTable.Core.MigrateSettings()

  addonTable.Assets.Initialize()

  addonTable.CustomiseDialog.Initialize()
  addonTable.Designer.Initialize()

  CreateFrame("Frame", "CoolinatorPrimaryGroupAnchor")

  addonTable.State.UsingMasque = C_AddOns.IsAddOnLoaded("Masque") and addonTable.Config.Get(addonTable.Config.Options.USE_MASQUE)

  addonTable.Skins.Initialize()
end

local function TriggerUpdate()
  if not addonTable.Core.GetCurrentDesign or not addonTable.Core.GetCDMOrderAurasOnly then
    -- 文件尚未加载完毕（例如登录后被插件管理器动态加载），跳过本次更新
    return
  end
  addonTable.CurrentNumberFont = addonTable.Core.GetFont()

  addonTable.Core.AutoGenerateLayout()
  addonTable.SpellEquivalence = addonTable.Core.GenerateSpellOverrides()
  ImportExisting()
  local layout = addonTable.Core.GetCurrentDesign()
  if layout then
    addonTable.Core.ApplyPresets(layout)
    addonTable.State.CDM = {auraMap = addonTable.Core.GetCDMMappingAuras()}
    addonTable.State.Bindings = addonTable.Core.StoreKeyBindings()
    addonTable.CallbackRegistry:TriggerEvent("Layout")
    addonTable.CallbackRegistry:TriggerEvent("Designer.Layout")
  end
end
addonTable.CallbackRegistry:RegisterCallback("RefreshStateChange", function(_, refreshState)
  if refreshState[addonTable.Constants.RefreshReason.Design] then
    TriggerUpdate()
  elseif refreshState[addonTable.Constants.RefreshReason.Reload] then
    addonTable.Dialogs.ShowConfirm(addonTable.Locales.SETTING_CHANGED_THAT_REQUIRES_A_RELOAD, RELOADUI, CANCEL, ReloadUI)
  end
end)

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("SPELLS_CHANGED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("UPDATE_BINDINGS")
frame:RegisterEvent("UPDATE_MACROS")
frame:RegisterEvent("GROUP_FORMED")
frame:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
frame:RegisterEvent("ACTIVE_PLAYER_SPECIALIZATION_CHANGED")
frame:RegisterEvent("TRAIT_CONFIG_UPDATED")
frame:RegisterEvent("UPDATE_SHAPESHIFT_FORM")
frame:RegisterEvent("LOADING_SCREEN_ENABLED")
frame:RegisterEvent("PVP_MATCH_STATE_CHANGED") -- Cooldowns sometimes reset on this event (PvP Shuffle rounds)
frame:RegisterUnitEvent("UNIT_PET", "player")
if C_EventUtils.IsEventValid("ACTIVE_TALENT_GROUP_CHANGED") then
  frame:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED")
end
frame:SetScript("OnEvent", function(_, eventName, data1, data2)
  if eventName == "ADDON_LOADED" and data1 == "Coolinator" then
    addonTable.Core.Initialize()
  elseif eventName == "TRAIT_CONFIG_UPDATED" or eventName == "ACTIVE_PLAYER_SPECIALIZATION_CHANGED" or eventName == "GROUP_FORMED" or eventName == "ACTIVE_TALENT_GROUP_CHANGED" then
    TriggerUpdate()
  elseif eventName == "SPELL_UPDATE_ICON" then
    addonTable.CallbackRegistry:TriggerEvent("Update.SpellIcons", data1)
  elseif eventName == "PLAYER_ENTERING_WORLD"  then
    C_Timer.After(0, function()
      frame:RegisterUnitEvent("UNIT_INVENTORY_CHANGED", "player")
    end)
    if not data1 and not data2 then
      addonTable.CallbackRegistry:TriggerEvent("Layout")
      addonTable.CallbackRegistry:TriggerEvent("Designer.Layout")
    end
  elseif eventName == "PVP_MATCH_STATE_CHANGED" then
    addonTable.CallbackRegistry:TriggerEvent("Layout")
  elseif eventName == "UPDATE_BINDINGS" or eventName == "ACTIONBAR_SLOT_CHANGED" or eventName == "UPDATE_MACROS" or eventName == "UPDATE_SHAPESHIFT_FORM" then
    addonTable.State.Bindings = addonTable.Core.StoreKeyBindings()
    addonTable.CallbackRegistry:TriggerEvent("Update.KeyBindings")
  elseif eventName == "SPELLS_CHANGED" then
    if not addonTable.Core.GetCurrentDesign then
      return
    end
    local layout = addonTable.Core.GetCurrentDesign()
    addonTable.State.CDM = addonTable.Core.GetCDMOrderAurasOnly()
    if layout then
      addonTable.CallbackRegistry:TriggerEvent("Update.SpellsDisplay")
    end
  elseif eventName == "UNIT_PET" then
    addonTable.CallbackRegistry:TriggerEvent("Layout")
  elseif eventName == "UNIT_INVENTORY_CHANGED" then
    frame:SetScript("OnUpdate", function()
      frame:SetScript("OnUpdate", nil)
      addonTable.CallbackRegistry:TriggerEvent("Layout")
      addonTable.CallbackRegistry:TriggerEvent("Designer.Layout")
    end)
  elseif eventName == "LOADING_SCREEN_ENABLED" then
    frame:UnregisterEvent("UNIT_INVENTORY_CHANGED")
  end
end)

-- 登录初始化。注意：如果插件是在玩家登录之后才被插件管理器动态加载
-- （例如老农插件中心里中途勾选启用），ContinueOnPlayerLogin 会在
-- Initialize.lua 的主chunk尚未执行完时就立即回调，此时 TOC 中排在本文件
-- 之后的文件（定义了 GetCDMOrderAurasOnly 等函数）还没有加载，直接调用
-- 会报 "attempt to call a nil value" 并中断主chunk，导致排在本文件末尾的
-- GetCurrentDesign 等函数永远定义不了。因此这里在函数缺失时推迟一帧重试。
local loginRetryCount = 0
local function PlayerLoginInit()
  if not addonTable.Core.GetCDMOrderAurasOnly then
    loginRetryCount = loginRetryCount + 1
    if loginRetryCount < 100 then
      C_Timer.After(0, PlayerLoginInit)
    end
    return
  end

  addonTable.CurrentNumberFont = addonTable.Core.GetFont()
  addonTable.State.CDM = addonTable.Core.GetCDMOrderAurasOnly()
  addonTable.SpellEquivalence = addonTable.Core.GenerateSpellOverrides()

  addonTable.Core.AutoGenerateLayout()
  local layout = addonTable.Core.GetCurrentDesign()
  if layout then
    addonTable.Core.ApplyPresets(layout)
  end

  addonTable.Display.LayoutManager = addonTable.Utilities.InitFrameWithMixin(UIParent, addonTable.Display.LayoutManagerNextMixin)
  addonTable.Designer.LayoutManager = addonTable.Utilities.InitFrameWithMixin(UIParent, addonTable.Designer.LayoutManagerMixin)
end
EventUtil.ContinueOnPlayerLogin(PlayerLoginInit)

local startupFrame = CreateFrame("Frame")
startupFrame:RegisterEvent("VARIABLES_LOADED")
startupFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
startupFrame:RegisterEvent("COOLDOWN_VIEWER_DATA_LOADED")
startupFrame:RegisterEvent("SPELLS_CHANGED")
local seen = 4
startupFrame:SetScript("OnEvent", function(_, eventName)
  startupFrame:UnregisterEvent(eventName)
  seen = seen - 1
  if seen == 0 then
    if ImportExisting() then
      local layout = addonTable.Core.GetCurrentDesign()
      addonTable.Core.ApplyPresets(layout)
    end

    C_CVar.SetCVar("cooldownViewerEnabled", "0")

    addonTable.CallbackRegistry:TriggerEvent("Layout")
  end
end)

function addonTable.Core.GetCurrentDesign()
  local spec = addonTable.Utilities.GetSpecID()
  local assignment = addonTable.Config.Get(addonTable.Config.Options.DESIGN_ASSIGNMENTS)[spec]
  local designs = addonTable.Config.Get(addonTable.Config.Options.DESIGNS)
  if not designs[spec] then
    return
  end
  return designs[spec][assignment or addonTable.Constants.DefaultName]
end

function Coolinator_AddonCompartmentCallback()
  addonTable.CustomiseDialog.Toggle()
end
