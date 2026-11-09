
local MASQUE, Core = ...

assert(LibStub, MASQUE.." requires LibStub.")


local print = print


local LIB_DBI = LibStub("LibDBIcon-1.0", true)
local LIB_LDS = LibStub("LibDualSpec-1.0", true)


local L = Core.Locale


local Masque = LibStub("AceAddon-3.0"):NewAddon(MASQUE)

local API_VERSION = 120001

local WOW_VERSION = select(4, GetBuildInfo()) or 0
local WOW_RETAIL = ((WOW_VERSION > 110000) and true) or nil


local function UpdateDB()
	local db = Core.db.profile

	db.API_VERSION = API_VERSION
	db.CB_Warn = nil

	Core:UpdateIconPosition()
	Core.Debug = db.Developer.Debug
end


Core.LIB_DBI = LIB_DBI
Core.LIB_LDS = LIB_LDS

Core.API_VERSION = API_VERSION
Core.OLD_VERSION = 70200

Core.API = LibStub:NewLibrary(MASQUE, API_VERSION)

Core.WOW_VERSION = WOW_VERSION
Core.WOW_RETAIL = WOW_RETAIL

Core.Version = "12.1.8"
Core.Discord = "https://discord.gg/7MTWRgDzz8"

Core.Authors = {
	"StormFX",
	"|cff999999JJSheets|r",
}
Core.Websites = {
	"https://github.com/SFX-WoW/Masque",
	"https://www.curseforge.com/wow/addons/masque",
	"https://addons.wago.io/addons/masque",
	"https://www.wowinterface.com/downloads/info12097",
}

function Core.ToggleDebug()
	local db = Core.db.profile.Developer
	local Debug = not db.Debug

	db.Debug = Debug
	Core.Debug = Debug

	if Debug then
		print("|cffffff99"..L["Masque debug mode enabled."].."|r")
	else
		print("|cffffff99"..L["Masque debug mode disabled."].."|r")
	end
end

function Core:UpdateProfile()
	if LIB_DBI then
		LIB_DBI:Refresh(MASQUE, Core.db.profile.LDB)
	end

	UpdateDB()

	local Global = self.GetGroup()
	Global:__Update()

	self.Setup("Info")
end


function Masque:OnInitialize()
	local Defaults = {
		profile = {
			API_VERSION = 0,
			Developer = {
				Debug = false,
			},
			Groups = {
				["*"] = {
					Backdrop = false,
					Colors = {},
					Disabled = false,
					Gloss = false,
					Inherit = true,
					Pulse = true,
					Scale = 1,
					Shadow = false,
					SkinID = Core.DEFAULT_SKIN_ID,
					UseScale = false,
				},
			},
			Interface = {
				AltSort = false,
				ProfileFontFix = true,
				SkinInfo = true,
				StandAlone = true,
			},
			LDB = {
				hide = false,
				minimapPos = 240,
				position = 1,
				radius = 80,
			},
			Effects = {
				Castbar = true,
				Interrupt = true,
				Reticle = true,
			},
			SpellAlert = {
				State = 1,
				Style = 0,
			},
		},
	}

	local db = LibStub("AceDB-3.0"):New("MasqueDB", Defaults, true)

	db.RegisterCallback(Core, "OnProfileChanged", "UpdateProfile")
	db.RegisterCallback(Core, "OnProfileCopied", "UpdateProfile")
	db.RegisterCallback(Core, "OnProfileReset", "UpdateProfile")

	Core.db = db

	if LIB_LDS then
		LIB_LDS:EnhanceDatabase(Core.db, MASQUE)
	end

	SLASH_MASQUE1 = "/msq"
	SLASH_MASQUE2 = "/masque"

	SlashCmdList["MASQUE"] = function(Cmd, ...)
		if Cmd == "debug" then
			Core.ToggleDebug()
		else
			Core:ToggleOptions()
		end
	end
end

function Masque:OnEnable()
	UpdateDB()

	if Core.Queue then
		Core.Queue:ReSkin()
	end

	local Setup = Core.Setup

	if Setup then
		Setup("Core")
		Setup("LDB")
	end
end

if WOW_RETAIL then
	local MSQ_EVENTS_FRAME = CreateFrame("Frame", "MSQ_EVENTS_FRAME")
	MSQ_EVENTS_FRAME:Hide()

	local function OnEvent(...)
		local db = Core.db.profile
		local UpdateEffect = Core.UpdateEffect

		for k, v in pairs(db.Effects) do
			UpdateEffect(k, v)
		end
	end

	MSQ_EVENTS_FRAME:RegisterEvent("PLAYER_ENTERING_WORLD")
	MSQ_EVENTS_FRAME:SetScript("OnEvent", OnEvent)
end

function Masque:CopyProfile(Name, Silent)
	Core.db:CopyProfile(Name, Silent)
end

function Masque:SetProfile(Name)
	Core.db:SetProfile(Name)
end


local function NoOp() end

Core.NoOp = NoOp
Core.HasSecrets = _G.hasanysecretvalues or NoOp


Core.API.Register = NoOp
