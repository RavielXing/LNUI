local MASQUE, Core = ...

assert(LibStub, MASQUE.." requires LibStub.")


local print = print

local L = Core.Locale


local Masque = LibStub("AceAddon-3.0"):NewAddon(MASQUE)

Masque.Core = Core

local API_VERSION = 110000

local WOW_VERSION = select(4, GetBuildInfo()) or 0
local WOW_RETAIL = (WOW_VERSION >= 100000 and true) or nil

local function MigrateDB()
	local db = Core.db.profile

	if db.API_VERSION < 100002 then
		local GetSkinID = Core.GetSkinID

		for _, gDB in pairs(db.Groups) do
			local SkinID = gDB.SkinID
			local NewID = GetSkinID(SkinID)

			if SkinID == "Default" then
				gDB.SkinID = Core.DEFAULT_SKIN_ID

			elseif NewID then
				gDB.SkinID = NewID
			end
		end
	end

	db.API_VERSION = API_VERSION
end

Core.API_VERSION = API_VERSION
Core.OLD_VERSION = 70200

Core.API = LibStub:NewLibrary(MASQUE, API_VERSION)

Core.WOW_VERSION = WOW_VERSION
Core.WOW_RETAIL = WOW_RETAIL

Core.Version = GetAddOnMetadata(MASQUE, "Version")
Core.Discord = "https://discord.gg/DDVqkd6"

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
	local db = Core.db.profile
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
	self.Debug = self.db.profile.Debug

	MigrateDB()

	local Global = self.GetGroup()
	Global:__Update()

	self.Setup("Info")

	local LDBI = LibStub("LibDBIcon-1.0", true)
	if LDBI then
		LDBI:Refresh(MASQUE, Core.db.profile.LDB)
	end
end

function Masque:OnInitialize()
	local Defaults = {
		profile = {
			API_VERSION = 0,
			AltSort = false,
			Debug = false,
			SkinInfo = true,
			StandAlone = true,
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
			LDB = {
				hide = true,
				minimapPos = 220,
				radius = 80,
			},
		},
	}

	local db = LibStub("AceDB-3.0"):New("MasqueDB", Defaults, true)
	db.RegisterCallback(Core, "OnProfileChanged", "UpdateProfile")
	db.RegisterCallback(Core, "OnProfileCopied", "UpdateProfile")
	db.RegisterCallback(Core, "OnProfileReset", "UpdateProfile")
	Core.db = db

	local LDS = (WOW_VERSION > 30000) and LibStub("LibDualSpec-1.0", true)

	if LDS then
		LDS:EnhanceDatabase(Core.db, MASQUE)
		Core.USE_LDS = true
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
	MigrateDB()

	local Setup = Core.Setup

	if Setup then
		Setup("Core")
		Setup("LDB")
	end

	if Core.Queue then
		Core.Queue:ReSkin()
	end
end

function Masque:CopyProfile(Name, Silent)
	Core.db:CopyProfile(Name, Silent)
end

function Masque:SetProfile(Name)
	Core.db:SetProfile(Name)
end
