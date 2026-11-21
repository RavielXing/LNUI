local AUCTIONATOR_EVENTS = {

  "PLAYER_LOGIN",
  "ADDON_LOADED",

}

AuctionatorInitializeMixin = {}

function AuctionatorInitializeMixin:OnLoad()
  Auctionator.Debug.Message("Auctionator.Events.CoreFrameLoaded")
  C_ChatInfo.RegisterAddonMessagePrefix("Auctionator")

  FrameUtil.RegisterFrameForEvents(self, AUCTIONATOR_EVENTS)
end

function AuctionatorInitializeMixin:OnEvent(event, ...)

  if event == "PLAYER_LOGIN" then
    Auctionator.Variables.InitializeLate()
  elseif event == "ADDON_LOADED" and (...) == "Auctionator" then
    Auctionator.Variables.Initialize()

    Auctionator.SlashCmd.Initialize()
  elseif event == "CHAT_MSG_ADDON" then

  end
end

function AuctionatorInitializeMixin:AddonDataLoaded(event, ...)
  Auctionator.Debug.Message("AuctionatorInitializeMixin:VariablesLoaded")
end
