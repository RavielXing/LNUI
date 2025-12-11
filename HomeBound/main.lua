local _, db = ...
local HORDE_ICON_TEXTURE = "Interface\\AddOns\\HomeBound\\Assets\\horde"
local ALLIANCE_ICON_TEXTURE = "Interface\\AddOns\\HomeBound\\Assets\\alliance"

-- 由 电视卫士 于 2025/12/10 为 HomeBound 1.16c 版本汉化，免费且随意分享，所有权利属于原作者，请勿用于任何盈利用途
-- 汉化版发布：NGA插件区（https://bbs.nga.cn/read.php?tid=45680796）、新手盒子
-- 感谢NGA男爵凯恩、水蓝群群友（尤其是皮皮大佬）的信息支持和测试协助

hb_settings = hb_settings or { 
    scale = 1.1, 
    hideCompleted = false, 
    useTomTom = true,
    closeOnEsc = true,
    toggleKeybind = nil,
    completedAchievs = {}, 
    completedQuest = {}, 
    completedDrop = {},
    showMinimapButton = true, 
    filters = { achievement = true, quest = true, neutral = true, alliance = true, horde = true } 
}
dbHB = {minimap = {hide = false}}

local vendorSessionCache = {}
local activeWidgets = {}
local collapsedHeaders = {}
local itemNameCache = {} 
local LibDBIcon = LibStub("LibDBIcon-1.0", true)
local minimapButton
local questTitleCache = {}
local currentFaction = 1
local currentTab = "decor"
local hb_options_category = nil

--Loading items
local refreshTimer = nil
local function RequestUpdate()
    if refreshTimer then refreshTimer:Cancel() end
    refreshTimer = C_Timer.NewTimer(0.2, function()
        refreshTimer = nil
        if HB_MainFrame and HB_MainFrame:IsShown() then
            BuildUI()
        end
    end)
end

--Check if an item is collected
local function IsItemCollected(itemID)
  if hb_settings.completedDrop[itemID] then return true end

  local decorID = db.decorItem[itemID].decorID
  local info = C_HousingCatalog.GetCatalogEntryInfoByRecordID(1, decorID, true)
  --0 means collected
  if info and info.firstAcquisitionBonus == 0 then
    hb_settings.completedDrop[itemID] = true; return true
  end
  
  return false
end

--Check vendor status
local function GetVendorStatus(npcID)
  if vendorSessionCache[npcID] then
    return vendorSessionCache[npcID].isComplete, vendorSessionCache[npcID].missingCount
  end

  local items = db.vendorItems[npcID]
  local missingCount = 0
  
  for _, itemID in ipairs(items) do
    if not IsItemCollected(itemID) then missingCount = missingCount + 1 end
  end

  local isComplete = (missingCount == 0)
  vendorSessionCache[npcID] = {isComplete = isComplete, missingCount = missingCount}

  return isComplete, missingCount
end

--Check if achievement is complete
local function IsAchievementComplete(achievementID)
  if not achievementID then return false end
  if type(achievementID) == "table" then
    for _, id in ipairs(achievementID) do
      if IsAchievementComplete(id) then return true end
    end
    return false
  end
  if hb_settings.completedAchievs[achievementID] then return true end
  local _, _, _, completed = GetAchievementInfo(achievementID)
  if completed then hb_settings.completedAchievs[achievementID] = true end
  return completed or false
end

--Check if quest is complete
local function IsQuestComplete(questID)
  if not questID then return false end
  if type(questID) == "table" then
    for _, id in ipairs(questID) do
      if IsQuestComplete(id) then return true end
    end
    return false
  end
  if hb_settings.completedQuest[questID] then return true end
  local completed = C_QuestLog.IsQuestFlaggedCompletedOnAccount(questID)
  if completed then hb_settings.completedQuest[questID] = true end
  return completed
end

--Generic completion check
local function IsRewardComplete(reward)
    if currentTab == "vendors" then 
      local complete = GetVendorStatus(reward.id)
      return complete
    elseif currentTab == "drops" then
      return IsItemCollected(reward.id)
    end
    
    if reward.type == "quest" then return IsQuestComplete(reward.id)
    --Default to achievement
    else return IsAchievementComplete(reward.id) end
end

--Get faction
local function GetRewardFaction(reward)
    if not reward.icon then return "neutral"
    elseif reward.icon == ALLIANCE_ICON_TEXTURE then return "alliance"
    elseif reward.icon == HORDE_ICON_TEXTURE then return "horde"
    else return "neutral" end
end

local function GetFullTexturePath(texturePath)
  if texturePath and not string.match(texturePath, "[\\/]") then
    return "Interface\\AddOns\\HomeBound\\Assets\\" .. texturePath
  end
  return texturePath
end

local frame = CreateFrame("Frame", "HB_MainFrame", UIParent, "BackdropTemplate")
frame:SetSize(650, 500)
frame:SetPoint("CENTER")
frame:SetFrameStrata("HIGH")
frame:SetBackdrop({
  bgFile = "Interface\\Buttons\\WHITE8x8",
  edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
  tile = false, edgeSize = 16,
  insets = { left = 4, right = 4, top = 4, bottom = 4 }
})
frame:SetBackdropColor(0.02, 0.02, 0.02, 0.95)
frame:SetBackdropBorderColor(0.3, 0.3, 0.3, 1)
frame:SetMovable(true)
frame:EnableMouse(true)
frame:Hide()

frame:SetScript("OnMouseDown", function(self, button)
  if button == "LeftButton" then self:StartMoving() end
end)
frame:SetScript("OnMouseUp", function(self, button)
  if button == "LeftButton" then self:StopMovingOrSizing() end
end)

local bindingFrame = CreateFrame("Button", "HB_KeyBindListener", UIParent)
bindingFrame:RegisterForClicks("AnyDown")
bindingFrame:SetScript("OnClick", function()
    if not frame:IsShown() then BuildUI() end
    frame:SetShown(not frame:IsShown())
end)

local vendorPopup = CreateFrame("Frame", "HB_VendorPopup", UIParent, "BackdropTemplate")
vendorPopup:SetSize(350, 100) 
vendorPopup:SetPoint("CENTER")
vendorPopup:SetFrameStrata("DIALOG")
vendorPopup:Hide()
vendorPopup:SetBackdrop({
  bgFile = "Interface\\Buttons\\WHITE8x8",
  edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
  edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 }
})
vendorPopup:SetBackdropColor(0.1, 0.1, 0.1, 1)
vendorPopup:SetBackdropBorderColor(0.64, 0.64, 0.64, 1)

local popupGradient = vendorPopup:CreateTexture(nil, "BACKGROUND")
popupGradient:SetPoint("TOPLEFT", 4, -4); popupGradient:SetPoint("BOTTOMRIGHT", -4, 4)
popupGradient:SetColorTexture(1, 1, 1, 1)
popupGradient:SetGradient("VERTICAL", CreateColor(0.12, 0.12, 0.12, 1), CreateColor(0.05, 0.05, 0.05, 1))

local vendorPopupTitle = vendorPopup:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
vendorPopupTitle:SetPoint("TOP", 0, -12); vendorPopupTitle:SetText("Vendor Items"); vendorPopupTitle:SetTextColor(1, 0.82, 0)

local titleSeparator = vendorPopup:CreateTexture(nil, "ARTWORK")
titleSeparator:SetHeight(2); titleSeparator:SetColorTexture(0.4, 0.4, 0.4, 0.8)
titleSeparator:SetPoint("TOPLEFT", 10, -36); titleSeparator:SetPoint("TOPRIGHT", -10, -36)

local vendorPopupCloseBtn = CreateFrame("Button", nil, vendorPopup, "UIPanelCloseButton")
vendorPopupCloseBtn:SetPoint("TOPRIGHT", 0, 0); vendorPopupCloseBtn:SetSize(30, 30)
vendorPopupCloseBtn:SetScript("OnClick", function() vendorPopup:Hide() end)

vendorPopup:EnableMouse(true); vendorPopup:SetMovable(true)
vendorPopup:SetScript("OnMouseDown", function(self, button) if button == "LeftButton" then self:StartMoving() end end)
vendorPopup:SetScript("OnMouseUp", function(self, button) if button == "LeftButton" then self:StopMovingOrSizing() end end)

local vendorIconCache = {} 
local function ShowVendorPopup(npcID, vendorName)
    if not npcID or not db.vendorItems or not db.vendorItems[npcID] then 
        print("HomeBound：未在数据库中找到商人售卖的任何商品")
        return
    end

    local items = db.vendorItems[npcID]
    vendorPopupTitle:SetText((vendorName or "Vendor") .. "售卖：")
    
    --Hide all existing item frames
    for _, frame in pairs(vendorIconCache) do frame:Hide() end

    local tileSize, margin, columns = 50, 12, 6
    local startX, startY = 25, -48
    
    for i, itemID in ipairs(items) do
        local itemFrame = vendorIconCache[i]
        if not itemFrame then
            itemFrame = CreateFrame("Frame", nil, vendorPopup, "BackdropTemplate")
            itemFrame:SetSize(tileSize, tileSize); itemFrame:SetClipsChildren(true)
            itemFrame:SetBackdrop({ edgeFile = "Interface\\Buttons\\WHITE8x8", edgeSize = 2 })
            
            local btn = CreateFrame("Button", nil, itemFrame)
            btn:SetAllPoints(itemFrame)
            
            local glow = btn:CreateTexture(nil, "BACKGROUND")
            glow:SetPoint("TOPLEFT", -2, 2); glow:SetPoint("BOTTOMRIGHT", 2, -2)
            glow:SetColorTexture(0, 0, 0, 0.5); btn.glow = glow
            
            local icon = btn:CreateTexture(nil, "ARTWORK")
            icon:SetPoint("TOPLEFT", 2, -2); icon:SetPoint("BOTTOMRIGHT", -2, 2)
            icon:SetTexCoord(0.08, 0.92, 0.08, 0.92); btn.icon = icon
            
            btn:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square")
            btn:GetHighlightTexture():SetBlendMode("ADD"); btn:GetHighlightTexture():SetAllPoints(icon)
            itemFrame.btn = btn
            table.insert(vendorIconCache, itemFrame)
        end
        
        local isCollected = IsItemCollected(itemID)
        if isCollected then
          itemFrame:SetBackdropBorderColor(1, 1, 1, 1)
        else
          itemFrame:SetBackdropBorderColor(0.4, 0.4, 0.4, 1)
        end

        local col = (i - 1) % columns
        local row = math.floor((i - 1) / columns)
        itemFrame:SetPoint("TOPLEFT", vendorPopup, "TOPLEFT", startX + (col * (tileSize + margin)), startY - (row * (tileSize + margin)))
        
        --Update the button data
        local btn = itemFrame.btn
        local texture = GetItemIcon(itemID)
        btn.icon:SetTexture(texture or "Interface\\Icons\\INV_Misc_QuestionMark")
        
        btn:SetScript("OnEnter", function(self)
          SetCursor("INSPECT_CURSOR")
          if isCollected then
            itemFrame:SetBackdropBorderColor(1, 1, 1, 1)
            self.glow:SetColorTexture(1, 1, 1, 0.1)
          else
            itemFrame:SetBackdropBorderColor(1, 0.82, 0, 1)
            self.glow:SetColorTexture(1, 0.82, 0, 0.2)
          end
          GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
          GameTooltip:SetHyperlink("item:" .. itemID)
          GameTooltip:Show()
        end)
        
        btn:SetScript("OnLeave", function(self)
          ResetCursor()
          if isCollected then
            itemFrame:SetBackdropBorderColor(1, 1, 1, 1)
          else
            itemFrame:SetBackdropBorderColor(0.4, 0.4, 0.4, 1)
          end
          self.glow:SetColorTexture(0, 0, 0, 0.5)
          GameTooltip:Hide()
        end)
        
        btn:SetScript("OnClick", function() DressUpItemLink("item:" .. itemID) end)
        itemFrame:Show()
    end

    local totalRows = math.floor((#items - 1) / columns) + 1
    local totalHeight = math.abs(startY) + (totalRows * (tileSize + margin)) + 4
    local totalWidth = (startX * 2) + (columns * (tileSize + margin)) - margin

    vendorPopup:SetSize(totalWidth, totalHeight)
    vendorPopup:SetScale(hb_settings.scale or 1.0) 
    vendorPopup:Show()
end

--Create reusable frame for the texture
local previewFrame = CreateFrame("Frame", "HB_RewardFrame", UIParent, "BackdropTemplate")
previewFrame:SetSize(300, 330); previewFrame:SetFrameStrata("TOOLTIP")
previewFrame:SetBackdrop({
  bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
  tile = false, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 }
})
previewFrame:SetBackdropColor(0.05, 0.05, 0.05, 0.98); previewFrame:SetBackdropBorderColor(0.5, 0.5, 0.5, 1); previewFrame:Hide()

local previewTitle = previewFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
previewTitle:SetFont(STANDARD_TEXT_FONT, 15); previewTitle:SetPoint("TOP", 0, -12); previewTitle:SetText("住宅装饰")
previewTitle:SetWidth(280); previewTitle:SetTextColor(1, 0.82, 0)

previewFrame.currentReward = nil
previewFrame.currentRewardIndex = 1
previewFrame.totalRewards = 0

--Legacy 2D texture
local previewTexture = previewFrame:CreateTexture(nil, "ARTWORK")
previewTexture:SetSize(288, 288); previewTexture:SetPoint("BOTTOM", 0, 6)
previewTexture:SetTexCoord(0.08, 0.92, 0.08, 0.92); previewFrame.texture = previewTexture

--3D model frame
local previewModel = CreateFrame("PlayerModel", nil, previewFrame)
previewModel:SetSize(288, 288); previewModel:SetPoint("BOTTOM", 0, 6)
previewModel:SetScript("OnModelLoaded", function(self)
  self:MakeCurrentCameraCustom()
  local modelID = self:GetModelFileID()
  local posData = db.modelPositions[modelID]
  if posData then
    self:SetPosition(posData.model_x, 0, posData.model_z); self:SetCameraPosition(0, 0, posData.camera_y); self:SetCameraDistance(posData.zoom)
  else
    self:SetPosition(0, 0, 0); self:SetCameraPosition(0, 0, 4); self:SetCameraDistance(10)
  end
end)
previewFrame.model = previewModel; previewModel:Hide()

local smallPreviewFrame = CreateFrame("Frame", "HB_SmallPreviewFrame", UIParent, "BackdropTemplate")
smallPreviewFrame:SetSize(300, 300); smallPreviewFrame:SetFrameStrata("TOOLTIP")
smallPreviewFrame:SetBackdrop({
  bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
  tile = false, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 }
})
smallPreviewFrame:SetBackdropColor(0.05, 0.05, 0.05, 0.98); smallPreviewFrame:SetBackdropBorderColor(0.5, 0.5, 0.5, 1); smallPreviewFrame:Hide()
local smallPreviewTexture = smallPreviewFrame:CreateTexture(nil, "ARTWORK")
smallPreviewTexture:SetPoint("TOPLEFT", 4, -4); smallPreviewTexture:SetPoint("BOTTOMRIGHT", -4, 4)
smallPreviewTexture:SetTexCoord(0.08, 0.92, 0.08, 0.92)

local rotation = 0
local rotationSpeed = 0.5
previewFrame:SetScript("OnUpdate", function(self, elapsed)
  if self:IsShown() and self.model:IsShown() then
    rotation = rotation + (rotationSpeed * elapsed)
    if rotation >= (math.pi * 2) then rotation = rotation - (math.pi * 2) end
    self.model:SetFacing(rotation)
  end
end)

local wowheadPopup = CreateFrame("Frame", "HB_WowheadLinkFrame", UIParent, "BackdropTemplate")
wowheadPopup:SetSize(350, 90); wowheadPopup:SetFrameStrata("DIALOG")
wowheadPopup:SetBackdrop({
  bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background", edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
  tile = true, tileSize = 32, edgeSize = 32, insets = { left = 8, right = 8, top = 8, bottom = 8 }
})
wowheadPopup:SetBackdropColor(0.1, 0.1, 0.1, 1); wowheadPopup:SetPoint("CENTER")
wowheadPopup:EnableMouse(true); wowheadPopup:SetMovable(true); wowheadPopup:RegisterForDrag("LeftButton")
wowheadPopup:SetScript("OnDragStart", wowheadPopup.StartMoving)
wowheadPopup:SetScript("OnDragStop", wowheadPopup.StopMovingOrSizing); wowheadPopup:Hide()

local wowheadPopupTitle = wowheadPopup:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
wowheadPopupTitle:SetPoint("TOP", 0, -14); wowheadPopupTitle:SetText("按Ctrl+C复制"); wowheadPopupTitle:SetTextColor(1, 0.82, 0)
local wowheadPopupEditBox = CreateFrame("EditBox", nil, wowheadPopup, "InputBoxTemplate")
wowheadPopupEditBox:SetSize(300, 20); wowheadPopupEditBox:SetPoint("CENTER", 0, -5); wowheadPopupEditBox:SetAutoFocus(false)
wowheadPopupEditBox:SetScript("OnEscapePressed", function() wowheadPopup:Hide() end)
local wowheadPopupCloseBtn = CreateFrame("Button", nil, wowheadPopup, "UIPanelCloseButton")
wowheadPopupCloseBtn:SetPoint("TOPRIGHT", 2, 2); wowheadPopupCloseBtn:SetSize(30, 30)
wowheadPopupCloseBtn:SetScript("OnClick", function() wowheadPopup:Hide() end)

local function ShowWowheadLinkPopup(id, rewardType)
  local url = (rewardType == "quest") and ("https://www.wowhead.com/cn/quest=" .. tostring(id)) or ("https://www.wowhead.com/cn/achievement=" .. tostring(id))
  wowheadPopupEditBox:SetText(url)
  wowheadPopup:SetPoint("CENTER", UIParent, "CENTER")
  wowheadPopup:Show()
  wowheadPopupEditBox:SetFocus()
  wowheadPopupEditBox:HighlightText()
end

local supportFrame = CreateFrame("Frame", "HB_SupportFrame", UIParent, "BackdropTemplate")
supportFrame:SetSize(450, 224); supportFrame:SetPoint("CENTER")
supportFrame:SetBackdrop({
  bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
  tile = false, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 }
})
supportFrame:SetBackdropColor(0.02, 0.02, 0.02, 0.95); supportFrame:SetBackdropBorderColor(0.3, 0.3, 0.3, 1)
supportFrame:SetFrameStrata("DIALOG"); supportFrame:SetMovable(true); supportFrame:EnableMouse(true); supportFrame:Hide()
supportFrame:SetScript("OnMouseDown", function(self, button) if button == "LeftButton" then self:StartMoving() end end)
supportFrame:SetScript("OnMouseUp", function(self, button) if button == "LeftButton" then self:StopMovingOrSizing() end end)

local supportTitleBg = supportFrame:CreateTexture(nil, "BACKGROUND")
supportTitleBg:SetTexture("Interface\\Buttons\\WHITE8x8")
supportTitleBg:SetPoint("TOPLEFT", 4, -4); supportTitleBg:SetPoint("TOPRIGHT", -4, -4); supportTitleBg:SetHeight(40)
supportTitleBg:SetGradient("VERTICAL", CreateColor(0.15, 0.15, 0.15, 1), CreateColor(0.08, 0.08, 0.08, 1))
local supportTitle = supportFrame:CreateFontString(nil, "OVERLAY")
supportTitle:SetFont(STANDARD_TEXT_FONT, 16, "OUTLINE"); supportTitle:SetPoint("TOP", 0, -16); supportTitle:SetText("社区与支持"); supportTitle:SetTextColor(1, 0.85, 0, 1)
local supportCloseBtn = CreateFrame("Button", nil, supportFrame, "UIPanelCloseButton")
supportCloseBtn:SetPoint("TOPRIGHT", -2, -2); supportCloseBtn:SetSize(28, 28)

local discordText = supportFrame:CreateFontString(nil, "OVERLAY")
discordText:SetFont(STANDARD_TEXT_FONT, 13); discordText:SetPoint("TOPLEFT", 20, -54); discordText:SetText("加入我们的Discord社区！"); discordText:SetTextColor(0.9, 0.9, 0.9, 1)
local discordEditBox = CreateFrame("EditBox", nil, supportFrame, "InputBoxTemplate")
discordEditBox:SetSize(408, 20); discordEditBox:SetPoint("TOPLEFT", 22, -74); discordEditBox:SetAutoFocus(false); discordEditBox:SetText("https://dsc.gg/homebound")
discordEditBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end); discordEditBox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)

local shareText = supportFrame:CreateFontString(nil, "OVERLAY")
shareText:SetFont(STANDARD_TEXT_FONT, 13); shareText:SetPoint("TOPLEFT", 20, -110); shareText:SetText("分享本插件给你的朋友"); shareText:SetTextColor(0.9, 0.9, 0.9, 1)
local shareEditBox = CreateFrame("EditBox", nil, supportFrame, "InputBoxTemplate")
shareEditBox:SetSize(408, 20); shareEditBox:SetPoint("TOPLEFT", 22, -130); shareEditBox:SetAutoFocus(false); shareEditBox:SetText("https://www.curseforge.com/wow/addons/home-bound")
shareEditBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end); shareEditBox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)

local tipText = supportFrame:CreateFontString(nil, "OVERLAY")
tipText:SetFont(STANDARD_TEXT_FONT, 13); tipText:SetPoint("TOPLEFT", 20, -166); tipText:SetText("欢迎赞赏！"); tipText:SetTextColor(0.9, 0.9, 0.9, 1)
local tipEditBox = CreateFrame("EditBox", nil, supportFrame, "InputBoxTemplate")
tipEditBox:SetSize(408, 20); tipEditBox:SetPoint("TOPLEFT", 22, -186); tipEditBox:SetAutoFocus(false); tipEditBox:SetText("https://buymeacoffee.com/bettiold")
tipEditBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end); tipEditBox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)

frame:SetScript("OnHide", function()
    if wowheadPopup and wowheadPopup:IsShown() then wowheadPopup:Hide() end
    if supportFrame and supportFrame:IsShown() then supportFrame:Hide() end
    if vendorPopup and vendorPopup:IsShown() then vendorPopup:Hide() end
end)

local titleBg = frame:CreateTexture(nil, "BACKGROUND")
titleBg:SetTexture("Interface\\Buttons\\WHITE8x8")
titleBg:SetPoint("TOPLEFT", 4, -4); titleBg:SetPoint("TOPRIGHT", -4, -4); titleBg:SetHeight(50)
titleBg:SetGradient("VERTICAL", CreateColor(0.15, 0.15, 0.15, 1), CreateColor(0.08, 0.08, 0.08, 1))

local title = frame:CreateFontString(nil, "OVERLAY")
title:SetFont(STANDARD_TEXT_FONT, 16, "OUTLINE"); title:SetPoint("TOP", 0, -14); title:SetText("HomeBound 家宅装饰清单"); title:SetTextColor(1, 0.85, 0, 1)

local subtitle = frame:CreateFontString(nil, "OVERLAY")
subtitle:SetFont(STANDARD_TEXT_FONT, 11); subtitle:SetPoint("TOP", title, "BOTTOM", 0, -2); subtitle:SetText("追踪你的住宅装饰奖励"); subtitle:SetTextColor(0.7, 0.7, 0.7, 1)

--Info icon
local infoIcon = CreateFrame("Button", nil, frame)
infoIcon:SetSize(24, 24); infoIcon:SetPoint("TOPLEFT", 8, -8)
local iconTexture = infoIcon:CreateTexture(nil, "ARTWORK")
iconTexture:SetTexture("Interface\\BUTTONS\\UI-GuildButton-PublicNote-Up"); iconTexture:SetAllPoints(infoIcon)
infoIcon:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight", "ADD")
infoIcon:SetScript("OnEnter", function(self)
  GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
  GameTooltip:AddLine("家宅清单提示", 1, 0.82, 0)
  GameTooltip:AddLine("\n右键单击可获取Wowhead链接", 1, 1, 1, true)
  GameTooltip:AddLine("左键点击可在成就面板中打开一项成就", 1, 1, 1, true)
  GameTooltip:AddLine("\n要准确追踪成就完成信息，请至少登录你的联盟和部落角色各一次", 1, 1, 1, true)
  GameTooltip:Show()
end)
infoIcon:SetScript("OnLeave", function(self) GameTooltip:Hide() end)

--Support icon
local supportIcon = CreateFrame("Button", nil, frame)
supportIcon:SetSize(24, 24); supportIcon:SetPoint("LEFT", infoIcon, "RIGHT", 6, 0)
local supportIconTexture = supportIcon:CreateTexture(nil, "ARTWORK")
supportIconTexture:SetTexture("Interface\\AddOns\\HomeBound\\Assets\\discord"); supportIconTexture:SetAllPoints(supportIcon)
supportIcon:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight", "ADD")
supportIcon:SetScript("OnEnter", function(self)
  GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
  GameTooltip:AddLine("社区与支持", 1, 0.82, 0)
  GameTooltip:AddLine("\n点击分享本插件", 1, 1, 1, true)
  GameTooltip:Show()
end)
supportIcon:SetScript("OnLeave", function(self) GameTooltip:Hide() end)
supportIcon:SetScript("OnClick", function() supportFrame:Show() end)

local closeBtn = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
closeBtn:SetPoint("TOPRIGHT", -2, -2); closeBtn:SetSize(28, 28)

--Tabs
local tabs = {}
local currentTabX = 0

local function UpdateTabStyles()
  for _, t in pairs(tabs) do
    if t.id == string.lower(currentTab) or (t.text and string.lower(t.text) == currentTab) then
      t:SetBackdropColor(0.02, 0.02, 0.02, 1); t:SetBackdropBorderColor(1, 0.82, 0, 1); t:SetFrameLevel(frame:GetFrameLevel() + 2)
    else
      t:SetBackdropColor(0.1, 0.1, 0.1, 1); t:SetBackdropBorderColor(0.3, 0.3, 0.3, 1); t:SetFrameLevel(frame:GetFrameLevel() + 1)
    end
  end
end

local function CreateBottomTab(id, text, iconPath)
    local tab = CreateFrame("Button", "HB_Tab_"..id, frame, "BackdropTemplate")
    tab:SetHeight(32)
    tab:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 15, insets = { left = 2, right = 2, top = 2, bottom = 2 }
    })
    local tabIcon = tab:CreateTexture(nil, "ARTWORK"); tabIcon:SetSize(20, 20); tabIcon:SetPoint("LEFT", 10, 0); tabIcon:SetTexture(iconPath)
    local tabText = tab:CreateFontString(nil, "OVERLAY", "GameFontNormal"); tabText:SetPoint("LEFT", tabIcon, "RIGHT", 6, 0); tabText:SetText(text)
    
    local textWidth = tabText:GetStringWidth()
    local myWidth = 10 + 20 + 6 + textWidth + 10
    tab:SetWidth(myWidth)
    
    tab.xPos = currentTabX
    tab:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", tab.xPos, 1)

    currentTabX = currentTabX + myWidth - 1

    tab.id = string.lower(id); tab.text = text
    table.insert(tabs, tab)
    
    tab:SetScript("OnMouseDown", function(self)
      if currentTab ~= self.id then
        self:ClearAllPoints(); self:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", self.xPos, -1)
      end
    end)
    tab:SetScript("OnMouseUp", function(self)
      if currentTab ~= self.id then
        self:ClearAllPoints(); self:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", self.xPos, 1)
      end
    end)
    tab:SetScript("OnClick", function()
      currentTab = string.lower(id); UpdateTabStyles(); BuildUI()
    end)
    return tab
end

local tabDecor = CreateBottomTab("Decor", "可解锁", "Interface\\Icons\\INV_Crate_03")
local tabVendors = CreateBottomTab("Vendors", "商人", "Interface\\Icons\\INV_Misc_Bag_10")
local tabDrops = CreateBottomTab("Drops", "掉落", "Interface\\Icons\\Achievement_Boss_Onyxia") 
UpdateTabStyles()

--Filters dropdown
local filterButton = CreateFrame("DropdownButton", "HB_FilterButton", frame, "WowStyle1FilterDropdownTemplate")
filterButton:SetSize(120, 24); filterButton:SetPoint("TOPLEFT", 10, -60); filterButton:SetText("筛选")
filterButton.Text:ClearAllPoints(); filterButton.Text:SetPoint("CENTER")
filterButton:SetupMenu(function(dropdown, rootDescription)
    rootDescription:CreateCheckbox("隐藏已完成", function() return hb_settings.hideCompleted end, function() hb_settings.hideCompleted = not hb_settings.hideCompleted; BuildUI() end)
    rootDescription:CreateDivider()
    if currentTab == "decor" then
        rootDescription:CreateCheckbox("成就", function() return hb_settings.filters.achievement end, function() hb_settings.filters.achievement = not hb_settings.filters.achievement; BuildUI() end)
        rootDescription:CreateCheckbox("任务", function() return hb_settings.filters.quest end, function() hb_settings.filters.quest = not hb_settings.filters.quest; BuildUI() end)
        rootDescription:CreateDivider()
    end

    --Faction filter
    local factionMenu = rootDescription:CreateButton("阵营")
    factionMenu:CreateCheckbox("中立", function() return hb_settings.filters.neutral end, function() hb_settings.filters.neutral = not hb_settings.filters.neutral; BuildUI() end)
    factionMenu:CreateCheckbox("联盟", function() return hb_settings.filters.alliance end, function() hb_settings.filters.alliance = not hb_settings.filters.alliance; BuildUI() end)
    factionMenu:CreateCheckbox("部落", function() return hb_settings.filters.horde end, function() hb_settings.filters.horde = not hb_settings.filters.horde; BuildUI() end)
    rootDescription:CreateDivider()
    rootDescription:CreateButton("重置筛选", function() hb_settings.filters.achievement = true; hb_settings.filters.quest = true; hb_settings.filters.neutral = true; hb_settings.filters.alliance = true; hb_settings.filters.horde = true; BuildUI() end)
end)

local minimapCheckbox = CreateFrame("CheckButton", "HB_MinimapCheckbox", frame, "UICheckButtonTemplate")
minimapCheckbox:SetPoint("TOPLEFT", filterButton, "TOPRIGHT", 10, 0); minimapCheckbox:SetSize(26, 26)
local minimapCheckboxText = minimapCheckbox:CreateFontString(nil, "OVERLAY", "GameFontNormal")
minimapCheckboxText:SetPoint("LEFT", minimapCheckbox, "RIGHT", 2, 0); minimapCheckboxText:SetText("小地图按钮")
minimapCheckbox:SetScript("OnClick", function(self)
  if LibDBIcon then
    if hb_settings.showMinimapButton then LibDBIcon:Hide("HomeBound"); hb_settings.showMinimapButton = false
    else LibDBIcon:Show("HomeBound"); hb_settings.showMinimapButton = true end
  end
end)

local tomtomCheckbox = CreateFrame("CheckButton", "HB_TomTomCheckbox", frame, "UICheckButtonTemplate")
tomtomCheckbox:SetPoint("LEFT", minimapCheckboxText, "RIGHT", 10, 0); tomtomCheckbox:SetSize(26, 26); tomtomCheckbox:Hide() 
local tomtomCheckboxText = tomtomCheckbox:CreateFontString(nil, "OVERLAY", "GameFontNormal")
tomtomCheckboxText:SetPoint("LEFT", tomtomCheckbox, "RIGHT", 2, 0); tomtomCheckboxText:SetText("TomTom")
tomtomCheckbox:SetScript("OnClick", function(self) hb_settings.useTomTom = self:GetChecked() end)

local scaleSlider = CreateFrame("Slider", "HB_ScaleSlider", frame, "UISliderTemplate")
scaleSlider:SetPropagateMouseMotion(true); scaleSlider:SetWidth(150); scaleSlider:SetHeight(22)
scaleSlider:SetMinMaxValues(0.5, 1.5); scaleSlider:SetValueStep(0.05)
scaleSlider:SetPoint("TOPRIGHT", -120, -60); scaleSlider:SetValue(hb_settings.scale or 1.0)

local scaleValueText = frame:CreateFontString(nil, "ARTWORK", "GameFontNormal")
scaleValueText:SetFont(STANDARD_TEXT_FONT, 14); scaleValueText:SetPoint("TOPLEFT", scaleSlider, "TOPRIGHT", 8, -3)
scaleSlider:SetScript("OnValueChanged", function(_, value)
  local roundedValue = tonumber(string.format("%.2f", value))
  scaleValueText:SetText(string.format("UI缩放：%.2f", roundedValue))
end)
scaleSlider:SetScript("OnMouseUp", function(self)
  local value = self:GetValue()
  local roundedValue = tonumber(string.format("%.2f", value))
  hb_settings.scale = roundedValue
  frame:SetScale(roundedValue); supportFrame:SetScale(roundedValue); vendorPopup:SetScale(roundedValue)
end)
scaleValueText:SetText(string.format("UI缩放：%.2f", hb_settings.scale or 1.0))

local scrollFrame = CreateFrame("ScrollFrame", nil, frame, "ScrollFrameTemplate")
scrollFrame:SetPoint("TOPLEFT", 12, -90); scrollFrame:SetPoint("BOTTOMRIGHT", -32, 12)
local scrollChild = CreateFrame("Frame", nil, scrollFrame)
scrollChild:SetSize(620, 1); scrollFrame:SetScrollChild(scrollChild)
scrollFrame.ScrollBar:ClearAllPoints(); scrollFrame.ScrollBar:SetPoint("TOPRIGHT", scrollFrame, "TOPRIGHT", 15, -8); scrollFrame.ScrollBar:SetHeight(385)

local function ClearWidgets()
  for _, widget in ipairs(activeWidgets) do widget:Hide(); widget:ClearAllPoints() end
  wipe(activeWidgets)
  local kids = {scrollChild:GetChildren()}
  for _, child in ipairs(kids) do child:Hide(); child:ClearAllPoints() end
  local regions = {scrollChild:GetRegions()}
  for _, region in ipairs(regions) do if region:IsObjectType("FontString") or region:IsObjectType("Texture") then region:Hide() end end
end

local function CreateHeader(parent, group, visibleRewards, y)
  local total, completed = 0, 0
  for _, reward in ipairs(visibleRewards) do
    total = total + 1
    if IsRewardComplete(reward) then completed = completed + 1 end
  end

  if collapsedHeaders[group.name] == nil then collapsedHeaders[group.name] = true end
  local collapsed = collapsedHeaders[group.name]
  local percent = total > 0 and math.floor((completed / total) * 100) or 0

  local header = CreateFrame("Button", nil, parent)
  header:SetPoint("TOPLEFT", 0, y); header:SetSize(600, 32)
  local bg = header:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetTexture("Interface\\Buttons\\WHITE8x8")
  bg:SetGradient("HORIZONTAL", CreateColor(0.12, 0.12, 0.12, 0.8), CreateColor(0.08, 0.08, 0.08, 0.8))

  local icon = header:CreateFontString(nil, "OVERLAY"); icon:SetFont(STANDARD_TEXT_FONT, 14, "OUTLINE")
  icon:SetPoint("LEFT", 8, 0); icon:SetText(collapsed and "+" or "−"); icon:SetTextColor(0.8, 0.8, 0.8, 1)

  local text = header:CreateFontString(nil, "OVERLAY"); text:SetFont(STANDARD_TEXT_FONT, 13, "OUTLINE")
  text:SetPoint("LEFT", 28, 0); text:SetText(group.name); text:SetTextColor(1, 1, 1, 1)

  local progress = header:CreateFontString(nil, "OVERLAY"); progress:SetFont(STANDARD_TEXT_FONT, 11); progress:SetPoint("RIGHT", -8, 0)
  local color = (percent == 100) and CreateColor(0.2, 1, 0.2, 1) or ((percent >= 50) and CreateColor(1, 0.82, 0, 1) or CreateColor(0.9, 0.9, 0.9, 1))
  progress:SetText(string.format("%d/%d (%d%%)", completed, total, percent)); progress:SetTextColor(color:GetRGBA())

  header:SetScript("OnClick", function() collapsedHeaders[group.name] = not collapsed; BuildUI() end)
  header:SetScript("OnEnter", function(self) bg:SetGradient("HORIZONTAL", CreateColor(0.18, 0.18, 0.18, 1), CreateColor(0.12, 0.12, 0.12, 1)) end)
  header:SetScript("OnLeave", function(self) bg:SetGradient("HORIZONTAL", CreateColor(0.12, 0.12, 0.12, 0.8), CreateColor(0.08, 0.08, 0.08, 0.8)) end)
  table.insert(activeWidgets, header)
  return header, collapsed, y - 36, (completed == total)
end

local function UpdatePreviewDisplay()
    if not previewFrame.currentReward or not previewFrame:IsShown() then return end
    local reward = previewFrame.currentReward
    local index = previewFrame.currentRewardIndex

    --Update title
    local titleText = (type(reward.title) == "table") and reward.title[index] or reward.title or "装饰奖励"
    previewTitle:SetText(titleText)

    --Update model or texture
    local hasPreview = false
    if reward.model3D then
        local modelId = (type(reward.model3D) == "table") and reward.model3D[index] or reward.model3D
        if modelId then
            previewFrame.model:Show(); previewFrame.texture:Hide(); previewFrame.model:SetModel(modelId); rotation = 0; hasPreview = true
        end
    elseif reward.texture then
        local textureId = (type(reward.texture) == "table") and reward.texture[index] or reward.texture
        if textureId and textureId ~= "" then
            previewFrame.model:Hide(); previewFrame.texture:Show()
            local fullTexturePath = GetFullTexturePath(tostring(textureId))
            if fullTexturePath then previewFrame.texture:SetTexture(fullTexturePath); hasPreview = true end
        end
    end
    if not hasPreview then previewFrame:Hide() end
end

--Cycle through multiple rewards
local function CycleReward(direction) --Direction is 1 for next, -1 for prev
    if not previewFrame:IsShown() or previewFrame.totalRewards <= 1 then return end
    local newIndex = previewFrame.currentRewardIndex + direction
    if newIndex > previewFrame.totalRewards then newIndex = 1 end
    if newIndex < 1 then newIndex = previewFrame.totalRewards end
    previewFrame.currentRewardIndex = newIndex
    UpdatePreviewDisplay()
end

--Create vendor line
local function CreateVendorLine(parent, vendor, y)
  local isComplete, missingCount = GetVendorStatus(vendor.id)
  
  local line = CreateFrame("Button", nil, parent); line:SetPoint("TOPLEFT", 10, y); line:SetSize(590, 22); line:RegisterForClicks("AnyUp")

  local collectedDot = line:CreateTexture(nil, "OVERLAY"); collectedDot:SetSize(32, 32); collectedDot:SetScale(0.3); collectedDot:SetPoint("LEFT", 0, 0)
  
  local nameText = vendor.title or "未知NPC"
  if not isComplete and missingCount > 0 then
    nameText = nameText .. "（" .. missingCount .. "缺失）"
  end
  
  local text = line:CreateFontString(nil, "OVERLAY"); text:SetFont(STANDARD_TEXT_FONT, 12); text:SetPoint("LEFT", 20, 0); text:SetJustifyH("LEFT"); text:SetText(nameText)

  if isComplete then text:SetTextColor(0.64, 0.64, 0.64, 1); collectedDot:SetTexture("Interface\\AddOns\\HomeBound\\Assets\\collected")
  else text:SetTextColor(0.9, 0.9, 0.9, 1); collectedDot:SetTexture("Interface\\AddOns\\HomeBound\\Assets\\progress") end

  --Icon
  if vendor.icon then
      local specialIcon = line:CreateTexture(nil, "OVERLAY"); specialIcon:SetSize(22, 22); specialIcon:SetPoint("LEFT", text, "RIGHT", 16, 0); specialIcon:SetTexture(vendor.icon)
  end
  local mapText = line:CreateFontString(nil, "OVERLAY"); mapText:SetFont(STANDARD_TEXT_FONT, 11); mapText:SetPoint("RIGHT", -10, 0)
  local mapName = "未知区域"
  if vendor.mapID then
      local mapInfo = C_Map.GetMapInfo(vendor.mapID); if mapInfo and mapInfo.name then mapName = mapInfo.name end
  end
  mapText:SetText(mapName); mapText:SetTextColor(0.7, 0.7, 0.7)
  line:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")

  line:SetScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
      GameTooltip:AddLine(vendor.title, 1, 1, 1)
      if vendor.mapID then GameTooltip:AddLine(mapName, 1, 0.82, 0) end
      GameTooltip:AddLine("\n|cff00ff00<左键点击>|r查看售卖商品", 1, 1, 1)
      GameTooltip:AddLine("|cff00ff00<右键点击>|r添加地图标记", 1, 1, 1)
      GameTooltip:Show()
  end)
  line:SetScript("OnClick", function(self, button)
    if button == "LeftButton" then ShowVendorPopup(vendor.id, vendor.title)
    elseif button == "RightButton" then
      if InCombatLockdown() then return end
      local targetMapID = vendor.mapIDWaypoint or vendor.mapID
      if targetMapID and vendor.x and vendor.y then
        if TomTom and hb_settings.useTomTom then TomTom:AddWaypoint(targetMapID, vendor.x / 100, vendor.y / 100, { title = vendor.title })
        else
          local waypoint = UiMapPoint.CreateFromCoordinates(targetMapID, vendor.x / 100, vendor.y / 100)
          C_Map.SetUserWaypoint(waypoint); C_SuperTrack.SetSuperTrackedUserWaypoint(true)
        end
        C_Map.OpenWorldMap(vendor.mapID)
      end
    end
  end)
  line:SetScript("OnLeave", function(self) GameTooltip:Hide() end)
  table.insert(activeWidgets, line)
  return y - 24
end

--Create drop line
local function CreateDropLine(parent, dropItem, y)
    local isComplete = IsItemCollected(dropItem.id)
    local itemID = dropItem.id

    --Load item name
    local itemName = itemNameCache[itemID]
    local isLoading = false
    
    local line = CreateFrame("Button", nil, parent); line:SetPoint("TOPLEFT", 10, y); line:SetSize(590, 22); line:RegisterForClicks("AnyUp")
    local text = line:CreateFontString(nil, "OVERLAY"); text:SetFont(STANDARD_TEXT_FONT, 12); text:SetPoint("LEFT", 20, 0); text:SetJustifyH("LEFT")

    if not itemName then
      itemName = "物品加载中…"; isLoading = true
      local item = Item:CreateFromItemID(itemID)
      if not item:IsItemEmpty() then
        --Request an update
        item:ContinueOnItemLoad(function() itemNameCache[itemID] = item:GetItemName(); RequestUpdate() end)
      end
    end
    
    local collectedDot = line:CreateTexture(nil, "OVERLAY"); collectedDot:SetSize(32, 32); collectedDot:SetScale(0.3); collectedDot:SetPoint("LEFT", 0, 0)
    local leftText = itemName
    if not isLoading and dropItem.sources and #dropItem.sources >= 2 then leftText = leftText .. "（" .. #dropItem.sources .. "个来源）" end
    text:SetText(leftText)

    if isComplete then text:SetTextColor(0.64, 0.64, 0.64, 1); collectedDot:SetTexture("Interface\\AddOns\\HomeBound\\Assets\\collected")
    else text:SetTextColor(0.9, 0.9, 0.9, 1); collectedDot:SetTexture("Interface\\AddOns\\HomeBound\\Assets\\progress") end

    local mapText = line:CreateFontString(nil, "OVERLAY"); mapText:SetFont(STANDARD_TEXT_FONT, 11); mapText:SetPoint("RIGHT", -10, 0)
    local rightTextString = "未知来源"
    local mapName = "未知区域"
    if dropItem.sources and #dropItem.sources > 0 then
        local firstSource = dropItem.sources[1]
        local mapInfo = C_Map.GetMapInfo(firstSource.mapID)
        if mapInfo and mapInfo.name then mapName = mapInfo.name end
        rightTextString = (#dropItem.sources == 1) and (firstSource.title .. " - " .. mapName) or ("多处掉落：" .. mapName)
    end
    mapText:SetText(rightTextString); mapText:SetTextColor(0.7, 0.7, 0.7)
    line:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")

    line:SetScript("OnEnter", function(self)
      SetCursor("INSPECT_CURSOR")
      local item = Item:CreateFromItemID(itemID)
      item:ContinueOnItemLoad(function()
        if not self:IsMouseOver() then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT"); GameTooltip:SetItemByID(itemID); GameTooltip:AddLine("\n掉落自：", 1, 0.82, 0)
        if dropItem.sources then for _, src in ipairs(dropItem.sources) do GameTooltip:AddLine(src.title, 1, 1, 1) end end
        GameTooltip:AddLine("\n|cff00ff00<左键点击>|r查看装饰预览", 1, 1, 1)
        GameTooltip:AddLine("|cff00ff00<右键点击>|r创建地图标记", 1, 1, 1)
        GameTooltip:Show()
        
        local decorData = db.decorItem[itemID]
        if not decorData.thumbnailID then
          local info = C_HousingCatalog.GetCatalogEntryInfoByRecordID(1, decorData.decorID, true)
          decorData.thumbnailID = info.iconTexture
        end
        
        local icon = decorData.thumbnailID
        smallPreviewFrame:ClearAllPoints()
        local tooltipBottomY = GameTooltip:GetBottom()
        local previewScaledHeight = smallPreviewFrame:GetHeight() * smallPreviewFrame:GetEffectiveScale()
        if tooltipBottomY and (tooltipBottomY - previewScaledHeight - 30 < 0) then smallPreviewFrame:SetPoint("BOTTOMLEFT", GameTooltip, "TOPLEFT", 0, 5)
        else smallPreviewFrame:SetPoint("TOPLEFT", GameTooltip, "BOTTOMLEFT", 0, -5) end
        smallPreviewTexture:SetTexture(icon); smallPreviewFrame:Show()
      end)
    end)
    line:SetScript("OnClick", function(self, button)
      if button == "LeftButton" then DressUpItemLink("item:" .. itemID)
      elseif button == "RightButton" then
        if InCombatLockdown() then return end
        if dropItem.sources and #dropItem.sources > 0 then
          local firstSource = dropItem.sources[1]
          if TomTom and hb_settings.useTomTom then
            for _, src in ipairs(dropItem.sources) do if src.mapID and src.x and src.y then TomTom:AddWaypoint(src.mapID, src.x / 100, src.y / 100, { title = src.title }) end end
          else
            if firstSource.mapID and firstSource.x and firstSource.y then
              local waypoint = UiMapPoint.CreateFromCoordinates(firstSource.mapID, firstSource.x / 100, firstSource.y / 100)
              C_Map.SetUserWaypoint(waypoint); C_SuperTrack.SetSuperTrackedUserWaypoint(true)
            end
          end
          C_Map.OpenWorldMap(firstSource.mapID)
        end
      end
    end)
    line:SetScript("OnLeave", function(self) ResetCursor(); GameTooltip:Hide(); smallPreviewFrame:Hide() end)
    table.insert(activeWidgets, line)
    return y - 24
end

--Create reward line
local function CreateRewardLine(parent, reward, y)
  local primaryID = reward.id
  if type(reward.id) == "table" then primaryID = reward.id[currentFaction] end
  local displayName, isQuestLoading = nil, false
  if reward.type == "quest" then
      displayName = questTitleCache[primaryID] or C_QuestLog.GetTitleForQuestID(primaryID)
      if displayName then questTitleCache[primaryID] = displayName else displayName = "任务加载中…"; isQuestLoading = true end
  else
      local _, name = GetAchievementInfo(primaryID)
      displayName = name or "未知成就"
  end

  local isComplete = IsRewardComplete(reward)
  local line = CreateFrame("Button", nil, parent); line:SetPoint("TOPLEFT", 10, y); line:SetSize(590, 22); line:RegisterForClicks("AnyUp")

  local collectedDot = line:CreateTexture(nil, "OVERLAY"); collectedDot:SetSize(32, 32); collectedDot:SetScale(0.3); collectedDot:SetPoint("LEFT", 0, 0)
  local text = line:CreateFontString(nil, "OVERLAY"); text:SetFont(STANDARD_TEXT_FONT, 12); text:SetPoint("LEFT", 20, 0); text:SetJustifyH("LEFT"); text:SetText(displayName)

  if isQuestLoading then
      QuestEventListener:AddCallback(primaryID, function()
          local newName = C_QuestLog.GetTitleForQuestID(primaryID)
          if newName and text:IsVisible() then text:SetText(newName); questTitleCache[primaryID] = newName
          elseif text:IsVisible() then text:SetText("未知任务") end
      end)
  end

  if isComplete then text:SetTextColor(0.64, 0.64, 0.64, 1); collectedDot:SetTexture("Interface\\AddOns\\HomeBound\\Assets\\collected")
  else text:SetTextColor(0.9, 0.9, 0.9, 1); collectedDot:SetTexture("Interface\\AddOns\\HomeBound\\Assets\\progress") end
  
  --Special icon
  if reward.icon then
    local specialIcon = line:CreateTexture(nil, "OVERLAY"); specialIcon:SetSize(22, 22); specialIcon:SetPoint("LEFT", text, "RIGHT", 16, 0); specialIcon:SetTexture(reward.icon)
  end

  local typeText = line:CreateFontString(nil, "OVERLAY"); typeText:SetFont(STANDARD_TEXT_FONT, 11); typeText:SetPoint("RIGHT", -10, 0)
  --local rewardTypeString = reward.type and (reward.type:sub(1,1):upper() .. reward.type:sub(2)) or "Achievement"
  local typeMap = { quest = "任务", achievement = "成就" }
  local rewardTypeString = typeMap[reward.type] or "成就"
  --汉化陷阱…
  typeText:SetText(rewardTypeString); typeText:SetTextColor(0.7, 0.7, 0.7)
  line:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")

  --Clickable /Next/ button for multiple rewards
  local nextButton = CreateFrame("Button", nil, line); nextButton:SetPoint("RIGHT", typeText, "LEFT", -8, 0); nextButton:SetSize(48, 22); nextButton:Hide()
  local nextButtonText = nextButton:CreateFontString(nil, "ARTWORK", "GameFontNormal"); nextButtonText:SetAllPoints(); nextButtonText:SetFont(STANDARD_TEXT_FONT, 12)
  nextButtonText:SetText("（下一步）"); nextButton:SetPropagateMouseMotion(true)
  local defaultNextColor = {1, 0.82, 0}; nextButtonText:SetTextColor(unpack(defaultNextColor))
  nextButton:SetScript("OnEnter", function() nextButtonText:SetTextColor(1, 1, 1) end)
  nextButton:SetScript("OnLeave", function() nextButtonText:SetTextColor(unpack(defaultNextColor)) end)
  nextButton:SetScript("OnClick", function() CycleReward(1) end)

  line:SetScript("OnClick", function(self, button)
    if button == "LeftButton" then
      if reward.type ~= "quest" then
        if not AchievementFrame then AchievementFrame_LoadUI() end
        if not AchievementFrame:IsShown() then AchievementFrame_ToggleAchievementFrame() end
        AchievementFrame_SelectAchievement(primaryID)
      end
    elseif button == "RightButton" then ShowWowheadLinkPopup(primaryID, reward.type) end
  end)

  line:SetScript("OnEnter", function(self)
    if not isComplete then text:SetTextColor(1, 0.82, 0, 1) end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if reward.type == "quest" then GameTooltip:SetHyperlink("quest:" .. primaryID) else GameTooltip:SetHyperlink(GetAchievementLink(primaryID)) end
    GameTooltip:Show()
    previewFrame.currentReward = reward; previewFrame.currentRewardIndex = 1
    local rewardsTable = reward.model3D or reward.texture
    if type(rewardsTable) == "table" then previewFrame.totalRewards = #rewardsTable
    else previewFrame.totalRewards = (rewardsTable ~= nil and rewardsTable ~= "") and 1 or 0 end
    if previewFrame.totalRewards > 1 then nextButton:Show() end
    if previewFrame.totalRewards > 0 then
        previewFrame:ClearAllPoints()
        local tooltipBottomY = GameTooltip:GetBottom()
        local previewScaledHeight = previewFrame:GetHeight() * previewFrame:GetEffectiveScale()
        if tooltipBottomY and (tooltipBottomY - previewScaledHeight - 30 < 0) then previewFrame:SetPoint("BOTTOMLEFT", GameTooltip, "TOPLEFT", 0, 5)
        else previewFrame:SetPoint("TOPLEFT", GameTooltip, "BOTTOMLEFT", 0, -5) end
        previewFrame:Show(); UpdatePreviewDisplay()
    end
  end)

  line:SetScript("OnLeave", function(self)
    if isComplete then text:SetTextColor(0.64, 0.64, 0.64, 1) else text:SetTextColor(0.9, 0.9, 0.9, 1) end
    GameTooltip:Hide(); previewFrame:Hide(); previewFrame.model:Hide(); previewFrame.texture:Hide(); previewFrame.currentReward = nil; nextButton:Hide()
  end)
  table.insert(activeWidgets, line)
  return y - 24
end

--Create UI
function BuildUI()
  ClearWidgets()
  local y = 0
  local hasContent = false
  local dataSource = (currentTab == "vendors" and db.vendors) or (currentTab == "drops" and db.drops) or db.collections
  if not dataSource then return end

  for _, group in ipairs(dataSource) do
      local visibleRewards = {}
      local items = (currentTab == "vendors" and group.npcs) or (currentTab == "drops" and group.items) or group.achievements
      if items then
          for _, item in ipairs(items) do
              local rewardFaction = GetRewardFaction(item)
              local showItem = true

              --Apply faction filters
              local factionMatch = (rewardFaction == "neutral" and hb_settings.filters.neutral) or (rewardFaction == "alliance" and hb_settings.filters.alliance) or (rewardFaction == "horde" and hb_settings.filters.horde)
              if not factionMatch then showItem = false end
              
              --Apply type filters (only for decor)
              if currentTab == "decor" then
                  local rewardType = item.type or "achievement"
                  local typeMatch = (rewardType == "quest" and hb_settings.filters.quest) or (rewardType == "achievement" and hb_settings.filters.achievement)
                  if not typeMatch then showItem = false end
              end
              if showItem then table.insert(visibleRewards, item) end
          end
      end
      
      if #visibleRewards > 0 then
          local catTotal, catCompleted = 0, 0
          for _, reward in ipairs(visibleRewards) do
              catTotal = catTotal + 1
              if IsRewardComplete(reward) then catCompleted = catCompleted + 1 end
          end
          local isFullyComplete = (catTotal > 0 and catTotal == catCompleted)

          if not (hb_settings.hideCompleted and isFullyComplete) then
              hasContent = true
              local header, collapsed, newY = CreateHeader(scrollChild, group, visibleRewards, y)
              y = newY
              if not collapsed then
                  local original_y = y
                  for _, item in ipairs(visibleRewards) do 
                      if not (hb_settings.hideCompleted and IsRewardComplete(item)) then
                          if currentTab == "vendors" then y = CreateVendorLine(scrollChild, item, y)
                          elseif currentTab == "drops" then y = CreateDropLine(scrollChild, item, y)
                          else y = CreateRewardLine(scrollChild, item, y) end
                      end
                  end
                  if y < original_y then y = y - 10 end
              end
          end
      end
  end
  if not hasContent then
    local msg = scrollChild:CreateFontString(nil, "OVERLAY")
    msg:SetFont(STANDARD_TEXT_FONT, 14); msg:SetPoint("TOP", 0, -50)
    msg:SetText("此分类的成就/任务住宅装饰已集齐！\n尝试调整筛选规则")
    msg:SetTextColor(0.9, 0.9, 0.9, 1); table.insert(activeWidgets, msg)
  end
  scrollChild:SetHeight(math.abs(y) + 20)
end

--Esc logic
local function UpdateEscBehavior()
    local frameName = "HB_MainFrame"
    local foundIndex = nil
    for i, v in pairs(UISpecialFrames) do if v == frameName then foundIndex = i break end end
    
    if hb_settings.closeOnEsc then
        if not foundIndex then table.insert(UISpecialFrames, frameName) end
    else
        if foundIndex then table.remove(UISpecialFrames, foundIndex) end
    end
end

--Keybind logic
local function UpdateKeyBinding()
    if InCombatLockdown() then return end
    ClearOverrideBindings(bindingFrame)
    if hb_settings.toggleKeybind and hb_settings.toggleKeybind ~= "" then
        SetOverrideBindingClick(bindingFrame, true, hb_settings.toggleKeybind, "HB_KeyBindListener")
    end
end

--Options panel
local function CreateOptionsPanel()
  local configFrame = CreateFrame("Frame", "HB_ConfigFrame", UIParent)
  configFrame.name = "Home Bound"
  
  local configTitle = configFrame:CreateFontString(nil, "ARTWORK")
  configTitle:SetFont(STANDARD_TEXT_FONT, 16);
  configTitle:SetPoint("TOPLEFT", 16, -16)
  configTitle:SetText("HomeBound设置")
  
  local escCheck = CreateFrame("CheckButton", nil, configFrame, "UICheckButtonTemplate")
  escCheck:SetPoint("TOPLEFT", configTitle, "BOTTOMLEFT", 0, -20)
  escCheck.Text:SetFont(STANDARD_TEXT_FONT, 14); escCheck.Text:SetTextColor(1, 0.82, 0)
  escCheck.Text:SetText("按ESC关闭HomeBound界面")
  escCheck:SetChecked(hb_settings.closeOnEsc)
  escCheck:SetScript("OnClick", function(self)
      hb_settings.closeOnEsc = self:GetChecked()
      UpdateEscBehavior()
  end)
  
  local keybindLabel = configFrame:CreateFontString(nil, "ARTWORK")
  keybindLabel:SetFont(STANDARD_TEXT_FONT, 14); keybindLabel:SetTextColor(1, 0.82, 0)
  keybindLabel:SetPoint("TOPLEFT", escCheck, "BOTTOMLEFT", 0, -20)
  keybindLabel:SetText("设置界面快捷键")
  
  local keybindBtn = CreateFrame("Button", nil, configFrame, "UIPanelButtonTemplate")
  keybindBtn:SetPoint("LEFT", keybindLabel, "RIGHT", 10, 0)
  keybindBtn:SetSize(140, 28)
  keybindBtn.Text:SetFont(STANDARD_TEXT_FONT, 14)
  keybindBtn:RegisterForClicks("AnyUp") -- Updated to support Right Click
  keybindBtn:SetText(hb_settings.toggleKeybind or "未绑定")
  
  -- Tooltip logic
  keybindBtn:SetScript("OnEnter", function(self)
      if hb_settings.toggleKeybind and hb_settings.toggleKeybind ~= "" then
          GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
          GameTooltip:AddLine("Home Bound（" .. hb_settings.toggleKeybind .. "）", 1, 1, 1)
          GameTooltip:AddLine("|cff00ff00<右键点击解除绑定>", 1, 1, 1)
          GameTooltip:Show()
      end
  end)
  
  keybindBtn:SetScript("OnLeave", function(self)
      GameTooltip:Hide()
  end)

  keybindBtn:SetScript("OnClick", function(self, button)
    if button == "RightButton" then
      hb_settings.toggleKeybind = nil
      self:SetText("未绑定")
      UpdateKeyBinding()
      GameTooltip:Hide()
    else
      self:SetText("请设置按键……")
      self:EnableKeyboard(true)
      self:SetScript("OnKeyDown", function(btn, key)
        --Ignore the modifier key
        if key == "LSHIFT" or key == "RSHIFT" or key == "LCTRL" or key == "RCTRL" or key == "LALT" or key == "RALT" then
          return
        end
        
        if key == "ESCAPE" then
          btn:EnableKeyboard(false)
          btn:SetText(hb_settings.toggleKeybind or "Not Bound")
          btn:SetScript("OnKeyDown", nil)
        else
          local modifier = ""
          if IsAltKeyDown() then modifier = modifier .. "ALT-" end
          if IsControlKeyDown() then modifier = modifier .. "CTRL-" end
          if IsShiftKeyDown() then modifier = modifier .. "SHIFT-" end
          
          local fullKey = modifier .. key
          hb_settings.toggleKeybind = fullKey
          
          btn:SetText(fullKey)
          btn:EnableKeyboard(false)
          btn:SetScript("OnKeyDown", nil)
          UpdateKeyBinding()
        end
      end)
    end
  end)

  local category, layout = Settings.RegisterCanvasLayoutCategory(configFrame, "HomeBound装饰清单")
  Settings.RegisterAddOnCategory(category)
  hb_options_category = category
end

--Initialize
local init = CreateFrame("Frame")
init:RegisterEvent("ADDON_LOADED")
init:RegisterEvent("PLAYER_ENTERING_WORLD")
init:RegisterEvent("ACHIEVEMENT_EARNED")
init:RegisterEvent("QUEST_TURNED_IN")
init:RegisterEvent("HOUSE_DECOR_ADDED_TO_CHEST")

init:SetScript("OnEvent", function(self, event, addon, ...)
  if event == "ADDON_LOADED" and addon == "HomeBound" then
    hb_settings.completedAchievs = hb_settings.completedAchievs or {}
    hb_settings.completedQuest = hb_settings.completedQuest or {}
    hb_settings.completedDrop = hb_settings.completedDrop or {}
    
    db.decorIdToItemId = {}
    for itemID, data in pairs(db.decorItem) do
      db.decorIdToItemId[data.decorID] = itemID
    end

    hb_settings.showMinimapButton = hb_settings.showMinimapButton == nil and true or hb_settings.showMinimapButton
    if hb_settings.useTomTom == nil then hb_settings.useTomTom = true end
    if hb_settings.closeOnEsc == nil then hb_settings.closeOnEsc = true end

    hb_settings.filters = hb_settings.filters or { achievement = true, quest = true, neutral = true, alliance = true, horde = true }
    if hb_settings.filters.neutral == nil then hb_settings.filters.neutral = true end
    if hb_settings.filters.alliance == nil then hb_settings.filters.alliance = true end
    if hb_settings.filters.horde == nil then hb_settings.filters.horde = true end
    
    minimapCheckbox:SetChecked(hb_settings.showMinimapButton)
    
    if not AchievementFrame then AchievementFrame_LoadUI() end
    local ldb = LibStub:GetLibrary("LibDataBroker-1.1", true)
    if ldb then
      local dataobj = ldb:NewDataObject("HomeBound", { type = "launcher", icon = 7252953, label = "HomeBound", text = "HomeBound", name = "HomeBound",
        OnClick = function(_, button)
          if button == "LeftButton" then
            if not frame:IsShown() then BuildUI() end
            frame:SetShown(not frame:IsShown())
          elseif button == "RightButton" then
            Settings.OpenToCategory(hb_options_category:GetID()) --Options
          end
        end
      })
      function dataobj:OnTooltipShow() self:AddLine("|cffffffffHomeBound装饰清单|r"); self:AddLine("|cff00ff00<左键点击展开窗口>\n<右键点击打开设置>"); self:SetScale(GameTooltip:GetScale()) end
      LibDBIcon:Register("HomeBound", dataobj, dbHB.minimap)
    end
  elseif event == "PLAYER_ENTERING_WORLD" then
    if UnitFactionGroup("player") == "Horde" then currentFaction = 2 end

    local scale = hb_settings.scale or 1.0
    frame:SetScale(scale); supportFrame:SetScale(scale); scaleSlider:SetValue(scale)
    scaleValueText:SetText(string.format("UI缩放：%.2f", scale))
    vendorPopup:SetScale(scale)
    BuildUI()
    CreateOptionsPanel()
    UpdateEscBehavior()
    UpdateKeyBinding()

    if not hb_settings.showMinimapButton then LibDBIcon:Hide("HomeBound") end

    if TomTom then
        tomtomCheckbox:Show()
        tomtomCheckbox:SetChecked(hb_settings.useTomTom)
    else tomtomCheckbox:Hide() end

    self:UnregisterEvent("PLAYER_ENTERING_WORLD")
  elseif event == "ACHIEVEMENT_EARNED" or event == "QUEST_TURNED_IN" then
    C_Timer.After(0.5, BuildUI)
  elseif event == "HOUSE_DECOR_ADDED_TO_CHEST" then
    local decorID = ...
    local itemID = db.decorIdToItemId[decorID]
    if itemID and not hb_settings.completedDrop[itemID] then
      hb_settings.completedDrop[itemID] = true
      --print("|cffffd700HomeBound：|r新装饰已收集：" .. (itemNameCache[itemID] or "物品" .. itemID))
      
      --Refresh vendor cache
      for npcID, info in pairs(vendorSessionCache) do
        if not info.isComplete then
          vendorSessionCache[npcID] = nil
          GetVendorStatus(npcID)
        end
      end
      
      BuildUI()
    end
  end
end)

--Slash commands
SLASH_HB1 = "/hb"
SLASH_HB2 = "/homebound"
SlashCmdList["HB"] = function()
  if not frame:IsShown() then BuildUI() end
  frame:SetShown(not frame:IsShown())
end