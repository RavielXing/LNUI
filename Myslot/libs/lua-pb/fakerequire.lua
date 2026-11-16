local _, ADDONSELF = ...
ADDONSELF.luapb = {}

ADDONSELF.luapb.require = function(modname)
	if modname == 'bit' then
		return bit
	elseif modname == 'struct' then

		return {}
	end

	modname = string.gsub(modname, '.*%.', '')
	return ADDONSELF.luapb[modname]
end
