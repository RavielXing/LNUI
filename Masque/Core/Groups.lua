
local MASQUE, Core = ...


local error, setmetatable, type = error, setmetatable, type


local Group_MT = Core.Group_MT


local Groups = {}
local GetGroup


local function GetID(Addon, Group, StaticID)
	local ID = MASQUE

	if Addon then
		ID = Addon
		if Group then
			if StaticID then
				ID = ID.."_"..StaticID
			else
				ID = ID.."_"..Group
			end
		end
	end

	return ID
end

local function NewGroup(ID, Addon, Group, StaticID)
	local obj = {
		ID = ID,
		Addon = Addon,
		Group = Group,
		Buttons = {},
		Callbacks = {},
		SubList = (not Group and {}) or nil,
		StaticID = (Group and StaticID) or nil,
	}

	setmetatable(obj, Group_MT)
	Groups[ID] = obj

	local Parent

	if Group then
		Parent = GetGroup(Addon)
	elseif Addon then
		Parent = GetGroup()
	end

	if Parent then
		Parent.SubList[ID] = obj
		obj.Parent = Parent
	end

	obj:__Update(true)
	return obj
end

function GetGroup(Addon, Group, StaticID)
	local ID = GetID(Addon, Group, StaticID)
	return Groups[ID] or NewGroup(ID, Addon, Group, StaticID)
end


Core.GetID = GetID
Core.Groups = Groups
Core.GetGroup = GetGroup


function Core.API:Group(Addon, Group, StaticID, Deprecated)
	if type(Addon) ~= "string" or Addon == MASQUE then
		if Core.Debug then
			error("Bad argument to API method 'Group'. 'Addon' must be a string.", 2)
		end
		return
	elseif Group and type(Group) ~= "string" then
		if Core.Debug then
			error("Bad argument to API method 'Group'. 'Group' must be a string.", 2)
		end
		return
	elseif type(StaticID) ~= "string" then
		if type(Deprecated) == "string" then
			StaticID = Deprecated
		else
			StaticID = nil
		end
	end

	return GetGroup(Addon, Group, StaticID)
end

function Core.API:GetGroupByID(StaticID)
	if type(StaticID) ~= "string" then
		if Core.Debug then
			error("Bad argument to API method 'GetGroupByID'. 'StaticID' must be a string.", 2)
		end
		return
	end

	local Group = Groups[StaticID]

	if not Group then
		if Core.Debug then
			error("The requested group, '"..StaticID.."', does not exist.", 2)
		end
		return
	end

	return Groups[StaticID]
end
