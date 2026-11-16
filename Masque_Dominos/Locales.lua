
local _, Core = ...

local Locale = GetLocale()
local L = {}

Core.Locale = setmetatable(L, {
	__index = function(self, k)
		self[k] = k
		return k
	end
})

if Locale == "deDE" then

elseif Locale == "esES" or Locale == "esMX" then

elseif Locale == "frFR" then

elseif Locale == "itIT" then

elseif Locale == "koKR" then

elseif Locale == "ptBR" then

elseif Locale == "ruRU" then

elseif Locale == "zhCN" then

elseif Locale == "zhTW" then

end
