local _, MDT = ...


local LSM = LibStub("LibSharedMedia-3.0")

local name = MythicDungeonToolsDB.global.font
MDT.userFontFile = type(name) == "string" and LSM:Fetch("font", name, true) or nil
