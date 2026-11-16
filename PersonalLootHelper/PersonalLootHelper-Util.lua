PLH_WAIT_FOR_ENABLE_OR_DISABLE = 1
PLH_WAIT_FOR_INSPECT = 2

local waitFrames = {}
local waitTables = {}

local function GetNameWithoutSpacesInRealm(name)
	if name == nil or string.find(name, '-') == nil then
		return name
	else
		local shortname, realm = name:match('(.+)-(.+)')
		realm = realm:gsub("%s+","")
		return shortname .. '-' .. realm
	end
end

function PLH_GetFullName(name)
	if name == nil then
		return nil
	elseif not canaccessvalue(name) then
		return nil
	elseif string.find(name, '-') ~= nil then
		return GetNameWithoutSpacesInRealm(name)
	else
		local guid = UnitGUID(name)
		if guid ~= nil then
			local shortname, realm = UnitNameFromGUID(guid)
			if not canaccessvalue(shortname) or not canaccessvalue(realm) then
				return nil
			end
			if not realm or realm == '' then
				realm = GetRealmName()
			end
			if shortname == nil then
				return nil
			elseif realm == nil then
				return shortname
			else
				return GetNameWithoutSpacesInRealm(shortname .. '-' .. realm)
			end
		else
			return name
		end
	end
end

local function CanUseRaidWarning()
	return UnitIsGroupLeader('player') or UnitIsRaidOfficer('player')
end

local function GetBroadcastChannel(isHighPriority)
	local channel
	if IsInGroup() then
		if IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then
			if CanUseRaidWarning() and isHighPriority then
				channel = 'RAID_WARNING'
			else
				channel = 'INSTANCE_CHAT'
			end
		elseif IsInRaid() then
			if CanUseRaidWarning() and isHighPriority then
				channel = 'RAID_WARNING'
			else
				channel = 'RAID'
			end
		else
			channel = 'PARTY'
		end
	else
		channel = 'EMOTE'
	end
	return channel
end

-- 12.x 客户端已移除部分 *_FONT_COLOR_CODE 全局，这里统一取色并自带兜底，
-- 避免任何一处颜色常量缺失时 string 拼接直接报 "attempt to concatenate a nil value"。
local function GetFontColorCode(colorName, fallback)
	local colorCode = _G[colorName .. '_FONT_COLOR_CODE']
	if type(colorCode) == 'string' and colorCode ~= '' then
		return colorCode
	end
	local color = _G[colorName .. '_FONT_COLOR']
	if type(color) == 'table' and color.GenerateHexColorMarkup then
		return color:GenerateHexColorMarkup()
	end
	return fallback
end

local COLOR_YELLOW			= GetFontColorCode('YELLOW', '|cffffd100')
local COLOR_LIGHTYELLOW		= GetFontColorCode('LIGHTYELLOW', '|cfffff468')
local COLOR_GREEN			= GetFontColorCode('GREEN', '|cff1eff00')
local COLOR_GRAY			= GetFontColorCode('GRAY', '|cff808080')
local FONT_COLOR_CLOSE		= _G.FONT_COLOR_CODE_CLOSE or '|r'
local PLH_CHAT_PREFIX		= '|TInterface/AddOns/PersonalLootHelper/laonong:20|t|cff19CCF9[老农整合包]:|r '

local function GetColoredMessage(message, color)
	if message == nil then
		return ''
	end
	if type(message) ~= 'string' then
		message = tostring(message)
	end
	if type(color) ~= 'string' or color == '' then
		color = COLOR_YELLOW
	end
	message = color .. message
	message = string.gsub(message, '|r', '|r' .. color)
	message = message .. FONT_COLOR_CLOSE
	return message
end

function PLH_SendBroadcast(message, isHighPriority)
	SendChatMessage(PLH_CHAT_PREFIX .. tostring(message), GetBroadcastChannel(isHighPriority))
end

function PLH_SendWhisper(message, person)
	SendChatMessage(PLH_CHAT_PREFIX .. tostring(message), 'WHISPER', nil, person)
end

function PLH_SendAlert(message)
	print(GetColoredMessage(PLH_CHAT_PREFIX, COLOR_YELLOW) .. GetColoredMessage(message, COLOR_GREEN))
end

function PLH_SendUserMessage(message)
	print(GetColoredMessage(PLH_CHAT_PREFIX, COLOR_YELLOW) .. GetColoredMessage(message, COLOR_LIGHTYELLOW))
end

function PLH_SendDebugMessage(message)
	if PLH_PREFS and PLH_PREFS[PLH_PREFS_DEBUG] then
		print(GetColoredMessage(PLH_CHAT_PREFIX, COLOR_YELLOW) .. GetColoredMessage(message, COLOR_GRAY))
	end
end

function PLH_GetWhisperMessage(itemLink, message)
	if message == nil then
		message = PLH_PREFS and PLH_PREFS[PLH_PREFS_WHISPER_MESSAGE]
	end
	if type(message) ~= 'string' or message == '' then
		message = (PLH_DEFAULT_PREFS and PLH_DEFAULT_PREFS[PLH_PREFS_WHISPER_MESSAGE]) or '%item'
	end
	if itemLink == nil then
		itemLink = ''
	else
		itemLink = tostring(itemLink)
	end
	-- 用函数做替换串，避免物品链接里的 % 被当作捕获引用
	return (message:gsub('%%item', function() return itemLink end))
end

function PLH_wait(waitType, delay, func, ...)
	if (type(delay) == 'number' and type(func) == 'function') then
		if waitTables[waitType] == nil then
			waitTables[waitType] = {}
		end
		if waitFrames[waitType] == nil then
			waitFrames[waitType] = CreateFrame('Frame', 'PLH_WaitFrame' .. waitType, UIParent)
			waitFrames[waitType]:SetScript('onUpdate', function (self, elapse)
				local count = #waitTables[waitType]
				local i = 1
				while i <= count do
					local waitRecord = tremove(waitTables[waitType], i)
					local d = tremove(waitRecord, 1)
					local f = tremove(waitRecord, 1)
					local p = tremove(waitRecord, 1)
					if d > elapse then
						tinsert(waitTables[waitType], i, {d - elapse, f, p})
						i = i + 1
					else
						count = count - 1
						f(unpack(p))
					end
				end
			end);
		end
		tinsert(waitTables[waitType], {delay, func, {...}});
	else
		print('Bad types in PLH_wait')
	end
end

function PLH_PreemptWait(waitType)
	local waiting = #waitTables[waitType] ~= nil and #waitTables[waitType] > 0
	waitTables[waitType] = {}
	return waiting
end

