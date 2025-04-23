-- We should probably move this into another file too
local MESSAGES = {
  {
    Version = "10.1.6",
    Description = AUCTIONATOR_L_SPLASH_100106_DESCRIPTION,
    Sections = {
      {
        Title = AUCTIONATOR_L_SPLASH_100106_SHOPPING_TAB_BOTH_HEADER,
        Entries = {
          AUCTIONATOR_L_SPLASH_100106_SHOPPING_TAB_BOTH_1,
          AUCTIONATOR_L_SPLASH_100106_SHOPPING_TAB_BOTH_2,
          AUCTIONATOR_L_SPLASH_100106_SHOPPING_TAB_BOTH_3,
        },
      },
      {
        Title = AUCTIONATOR_L_SPLASH_100106_SHOPPING_TAB_RETAIL_HEADER,
        Entries = {
          AUCTIONATOR_L_SPLASH_100106_SHOPPING_TAB_RETAIL_1,
          AUCTIONATOR_L_SPLASH_100106_SHOPPING_TAB_RETAIL_2,
          AUCTIONATOR_L_SPLASH_100106_SHOPPING_TAB_RETAIL_3,
        },
      },
      {
        Title = AUCTIONATOR_L_SPLASH_100106_SELLING_TAB_RETAIL_HEADER,
        Entries = {
          AUCTIONATOR_L_SPLASH_100106_SELLING_TAB_RETAIL_1,
          AUCTIONATOR_L_SPLASH_100106_SELLING_TAB_RETAIL_2,
          AUCTIONATOR_L_SPLASH_100106_SELLING_TAB_RETAIL_3,
        },
      },
      {
        Title = AUCTIONATOR_L_SPLASH_100106_SELLING_TAB_CLASSIC_HEADER,
        Entries = {
          AUCTIONATOR_L_SPLASH_100106_SELLING_TAB_CLASSIC_1,
          AUCTIONATOR_L_SPLASH_100106_SELLING_TAB_CLASSIC_2,
        },
      },
      {
        Title = AUCTIONATOR_L_SPLASH_100106_CRAFTING_INFO_HEADER,
        Entries = {
          AUCTIONATOR_L_SPLASH_100106_CRAFTING_INFO_1,
          AUCTIONATOR_L_SPLASH_100106_CRAFTING_INFO_2,
          AUCTIONATOR_L_SPLASH_100106_CRAFTING_INFO_3,
        },
      },
      {
        Title = AUCTIONATOR_L_SPLASH_100106_OTHER_HEADER,
        Entries = {
          AUCTIONATOR_L_SPLASH_100106_OTHER_1,
          AUCTIONATOR_L_SPLASH_100106_OTHER_2,
        },
      },
    },
  },
}

local NEW_MESSAGE_FONTS = {
  entry = GameFontHighlight,
  title = GameFontNormal,
  description = GameFontHighlight,
  version = GameFontNormalHuge
}

local VIEWED_MESSAGE_FONTS = {
  entry = GameFontDisable,
  title = GameFontDisable,
  description = GameFontDisable,
  version = GameFontDisableHuge
}

local STRING_WIDTH = 550

AuctionatorSplashScreenMixin = {}

function AuctionatorSplashScreenMixin:OnLoad()
  Auctionator.Debug.Message("AuctionatorSplashScreenMixin:OnLoad()")

  --Trap mouse events (prevents click-through the frame)
  self:EnableMouse(true)

  local view = CreateScrollBoxLinearView()
  view:SetPadding(0, 25, 10, 10, 0)
  view:SetPanExtent(50)
  ScrollUtil.InitScrollBoxWithScrollBar(self.ScrollBox, self.ScrollBar, view);

  self.ScrollBox.Content.OnCleaned = function()
    self.ScrollBox:FullUpdate(ScrollBoxConstants.UpdateImmediately);
  end

  table.insert(UISpecialFrames, self:GetName())

  self:ReformatCheckbox()
  self:CreateMessagesText()

  self:ShowIfNeeded()
end

function AuctionatorSplashScreenMixin:OnShow()
  Auctionator.Config.Set(Auctionator.Config.Options.SPLASH_SCREEN_VERSION, MESSAGES[1].Version)
end

function AuctionatorSplashScreenMixin:ReformatCheckbox()
  self.HideCheckbox.CheckBox:SetSize(28, 28)
  self.HideCheckbox.CheckBox:SetScript("OnClick", function()
    Auctionator.Config.Set(
      Auctionator.Config.Options.HIDE_SPLASH_SCREEN,
      self.HideCheckbox.CheckBox:GetChecked()
    )
  end)

  self.HideCheckbox.CheckBox.Label:SetPoint("TOPLEFT", self.HideCheckbox.CheckBox, "TOPRIGHT", 3, -7 )
end

function AuctionatorSplashScreenMixin:ShowIfNeeded()
  local lastViewedSplashScreenVersion = Auctionator.Config.Get(Auctionator.Config.Options.SPLASH_SCREEN_VERSION)
  local mostRecentSplashScreenVersion = self:GetMostRecentVersion()

  if lastViewedSplashScreenVersion ~= mostRecentSplashScreenVersion then
    Auctionator.Config.Set(
      Auctionator.Config.Options.HIDE_SPLASH_SCREEN,
      false
    )
  end

  if not Auctionator.Config.Get(Auctionator.Config.Options.HIDE_SPLASH_SCREEN) then
    self:Hide() -- LNui
  end
end

function AuctionatorSplashScreenMixin:GetMostRecentVersion()
  return MESSAGES[1].Version
end

function AuctionatorSplashScreenMixin:CreateMessagesText()
  local lastVersion = Auctionator.Config.Get(Auctionator.Config.Options.SPLASH_SCREEN_VERSION)
  local fonts = NEW_MESSAGE_FONTS

  local previous
  local current

  for _, messageSpec in ipairs(MESSAGES) do
    -- Gray out previously viewed versions
    if lastVersion == messageSpec.Version then
      fonts = VIEWED_MESSAGE_FONTS
    end

    -- Add version string
    current = self:CreateString(messageSpec.Version, fonts.version, previous, -30)
    previous = current

    -- Add description string
    if messageSpec.Description ~= nil then
      current = self:CreateString(messageSpec.Description, fonts.description, previous)
      previous = current
    end

    -- Add sections
    for _, section in ipairs(messageSpec.Sections or {}) do
      current = self:CreateString(section.Title, fonts.title, previous, -8)
      previous = current

      for _, entry in ipairs(section.Entries) do
        current = self:CreateBulletedString(entry, fonts.entry, previous)
        previous = current
      end
    end
  end

  self.ScrollBox.Content:SetWidth(600)
  self.ScrollBox.Content:MarkDirty()
end

function AuctionatorSplashScreenMixin:CreateString(text, font, previousElement, offset)
  local entry = self.ScrollBox.Content:CreateFontString(nil, "ARTWORK")

  if offset == nil then
    offset = -5
  end

  entry:SetFontObject(font)
  entry:SetText(text)
  entry:SetJustifyH("LEFT")
  entry:SetWidth(STRING_WIDTH)

  if previousElement ~= nil then
    entry:SetPoint("TOPLEFT", previousElement, "BOTTOMLEFT", 0, offset)
  else
    entry:SetPoint("TOPLEFT", self.ScrollBox.Content, "TOPLEFT", 0, -10)
  end

  return entry
end

-- Did this just to get nice alignment on the bulleted entries (otherwise the text wrapped below the bullet)
function AuctionatorSplashScreenMixin:CreateBulletedString(text, font, previousElement, offset)
  local bullet = self:CreateString("* ", font, previousElement, offset)
  bullet:SetWidth(20)
  bullet:SetJustifyV("TOP")

  local entry = self:CreateString(text, font, previousElement, offset)
  entry:SetPoint("TOPLEFT", bullet, "TOPRIGHT")
  entry:SetWidth(STRING_WIDTH - 20)

  bullet:SetHeight(entry:GetStringHeight())

  return bullet
end
