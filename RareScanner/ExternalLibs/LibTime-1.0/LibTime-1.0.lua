local MAJOR, MINOR = "LibTime-1.0", tonumber((gsub("r41","r",""))) or 999;
local lib = LibStub:NewLibrary(MAJOR, MINOR);

if not lib then return; end

local GetGameTime, date, time, _G = GetGameTime, date, time, _G;
local RequestTimePlayed,strsplit,ipairs = RequestTimePlayed,strsplit,ipairs;
local tonumber,tinsert,unpack = tonumber,tinsert,unpack;
local hms,hm = "%02d:%02d:%02d","%02d:%02d";
local realmTime,minute = nil,nil;
local IsPlayerLoggedIn,IsPlayedTimeRequested = false,false;
local playedTotal, playedLevel, playedSession;
local realmTimeSyncTicker,chatFrames,UnregisterEvent,RegisterEvent
local events = {};

lib.countryLocalizedNames = {}; -- filled on end of the file

local countries = {};
local countryNames = {};
local countryList = {
	"Afghanistan;4.5;0","Alaska;-9;1","Arabian;3;0","Argentina;-3;0","Armenia;4;1","Australian Central;9.5;1","Australian Eastern;10;1",
	"AustralianWestern;8;0","Azerbaijan;4;1","Azores;-1;1","Bangladesh;6;0","Bhutan;6;0","Bolivia;-4;0","Brazil;-3;0","Brunei;8;0","Cape Verde;-1;0",
	"Central Africa;2;0","Central Brazilian;-4;1","Central European;1;1","Central Greenland;-3;1","Central Indonesian;8;0","Chamorro;10;0","Chile;-4;1",
	"China;8;0","Christmas Island;7;0","Chuuk;10;0","Cocos Islands;6.5;0","Colombia;-5;0","Cook Islands;-10;0","East Africa;3;0","Eastern;-5;1",
	"Eastern European;2;1","Eastern Indonesian;9;0","Eastern Kazakhstan;6;0","East Greenland;-1;1","East Timor;9;0","Ecuador;-5;0","Falkland Island;-4;0",
	"Fernando de Noronha;-2;0","Fiji;12;1","French Guiana;-3;0","Galapagos;-6;0","Georgia;4;0","Germany;1;1","Gilbert Island;12;0","Greenwich Mean;0;1",
	"Gulf;4;0","Guyana;-4;0","Hawaii;-10;1","Hovd;7;0","Indian;5.5;0","Indochina;7;0","Iran;3.5;1","Irkutsk;9;0","Israel;2;1","Japan;9;0",
	"Kaliningrad;3;0","Korea;9;0","Krasnoyarsk;8;0","Kyrgyzstan;5;0","Magadan;12;0","Malaysia;8;0","Maldives;5;0","Marshall Islands;12;0","Mauritius;4;0",
	"Moscow;4;0","Mountain;-7;1","Myanmar;6.5;0","Nauru;12;0","Nepal;5.75;0","New Caledonia;11;0","Newfoundland;-3.5;1","New Zealand;12;1","Niue;-11;0",
	"Norfolk;11.5;0","Omsk;7;0","Pacific;-8;1","Pakistan;5;0","Palau;9;0","Papua New Guinea;10;0","Paraguay;-4;1","Peru;-5;0","Philippine;8;0",
	"Pierre & Miquelon;-3;1","Ponape;11;0","Reunion;4;0","Seychelles;4;0","Singapore;8;0","Solomon Islands;11;0","South Africa;2;0","Sri Lanka;5.5;0",
	"Suriname;-3;0","Tahiti;-10;0","Tajikistan;5;0","Tokelau;13;0","Tonga;13;0","Turkmenistan;5;0","Tuvalu;12;0","Ulaanbaatar;8;0","Uruguay;-3;1",
	"US Central Standart Time (CST);-6;1","Uzbekistan;5;0","Vanuatu;11;0","Venezuela;-4.5;0","Vladivostok;11;0","Wallis & Futuna;12;0","West Africa;1;1",
	"Western European;0;1","Western Indonesian;7;0","Western Kazakhstan;5;0","West Samoa;13;1","Yakutsk;10;0","Yap;10;0","Yekaterinburg;6;0"
};


--[[ internal event and update functions ]]--

local function toggleChatFramesTimePlayedMsgEvent()
	if not UnregisterEvent then
		local mt = getmetatable(_G["ChatFrame1"]).__index;
		if mt and mt.UnregisterEvent then
			UnregisterEvent = mt.UnregisterEvent;
			RegisterEvent = mt.RegisterEvent;
		end
	end
	if not chatFrames then
		-- unregister TIME_PLAYED_MSG to hide played time message in chat
		chatFrames = {};
		for i=1, 10 do
			local frame = _G["ChatFrame"..i];
			if frame and frame.messageTypeList then
				for _, group in ipairs(frame.messageTypeList) do
					if group=="SYSTEM" then
						UnregisterEvent(frame,"TIME_PLAYED_MSG");
						tinsert(chatFrames,i);
					end
				end
			end
		end
	else
		-- re register event TIME_PLAYED_MSG
		for i=1, #chatFrames do
			if _G["ChatFrame"..chatFrames[i]] then
				RegisterEvent(_G["ChatFrame"..chatFrames[i]],"TIME_PLAYED_MSG");
			end
		end
		chatFrames = nil
	end
end

local function DoRequestTimePlayed()
	-- played time already known
	if playedTotal then
		return
	end
	-- disable played message output in chat windows
	toggleChatFramesTimePlayedMsgEvent();
	-- request /played if event PLAYER_LOGIN already fired
	if IsPlayerLoggedIn then
		RequestTimePlayed();
	end
end

local function realmTimeSyncTickerFunc()
	local hours, minutes, seconds = GetGameTime();
	if minute~=minutes then
		minute = nil;
		local t = date("*t");
		t.hour,t.min,t.sec = hours,minutes,0;
		realmTime = time() - time(t);
		realmTimeSyncTicker:Cancel();
	end
end

function events.PLAYER_LOGIN()
	for index,data in ipairs(countryList) do
		local name,shift,dst = strsplit(";",data);
		countries[index] = {name=lib.countryLocalizedNames[name] or name,timeshift=tonumber(shift),dst=dst==1};
		countryNames[index] = lib.countryLocalizedNames[name] or name;
	end
	countryList=nil;

	local hours, minutes, seconds = GetGameTime();
	playedSession = time();
	if tonumber(seconds) then
		-- YEAH! Surprise! GetGameTime returns time "with seconds"... [maybe in future? ^_^]
		lib.GetGameTime = GetGameTime;
	else
		minute = minutes;
		realmTimeSyncTicker = C_Timer.NewTicker(0.5,realmTimeSyncTickerFunc);
	end
	IsPlayerLoggedIn=true;
	if IsPlayedTimeRequested then
		DoRequestTimePlayed()
	end
end

function events.TIME_PLAYED_MSG(...)
	playedTotal, playedLevel = ...;
	if chatFrames and #chatFrames>0 then
		-- reenable played time messages in chat windows
		toggleChatFramesTimePlayedMsgEvent();
	end
	UIParent:UnregisterEvent("TIME_PLAYED_MSG");
end

UIParent:HookScript("OnEvent",function(self,event,...)
	if events[event] then
		events[event](...);
		events[event]=nil;
	end
end);

UIParent:RegisterEvent("TIME_PLAYED_MSG");


--[[ library functions ]]--
local function get_date(timeval,b24h,bUTC)
	local datestr = (bUTC and "!" or "") .. (b24h and "%H:%M:%S" or "%I:%M:%S:%p");
	local t = {strsplit(":",date(datestr,timeval))};
	return tonumber(t[1]),tonumber(t[2]),tonumber(t[3]), t[4];
end

function lib.GetGameTime(b24hours,inSeconds)
	if realmTime then
		local t = time()-realmTime;
		if inSeconds==true then
			return t,(minute==nil);
		end
		local H,M,S,P = get_date(t,b24hours);
		return H,M,S,P,(minute==nil)
	end
	if inSeconds==true then
		return time();
	end
	return lib.GetLocalTime(b24hours);
end

function lib.GetLocalTime(b24hours)
	return get_date(nil,b24hours);
end

function lib.GetUTCTime(b24hours,inSeconds)
	if inSeconds==true then
		return time(date("!*t"));
	end
	return get_date(nil,b24hours,true);
end

function lib.GetCountryTime(countryId,b24hours,inSeconds)
	assert(countryId and countries[countryId], "usage: <LibTime-1.0>.GetCountryTime(<iCountryId>[,<bInSeconds>])");
	local country = countries[countryId];
	local t = lib.GetUTCTime(true);
	local l = date("*t");
	if (l.isdst==true and country.dst==0) then
		t = t - 3600;
	elseif (l.isdst==false and country.dst==1) then
		t = t + 3600;
	end
	t = t+(3600*country.timeshift);
	if inSeconds==true then
		return t, country.name;
	end
	local H,M,S,P = get_date(t,b24hours);
	return H,M,S,P,country.name;
end

function lib.iterateCountryList()
	return ipairs(countryNames);
end

function lib.GetPlayedTime()
	local session = time()-playedSession;
	if (playedTotal) then
		return playedTotal+session, playedLevel+session, session;
	end
	return 0, 0, session;
end

function lib.RequestPlayedTime()
	if playedTotal then
		return -- played time already known
	end
	-- request /played if event PLAYER_LOGIN already fired
	if IsPlayerLoggedIn then
		DoRequestTimePlayed();
	else -- wait on event PLAYER_LOGIN for request from client api
		IsPlayedTimeRequested = true;
	end
end

function lib.GetTimeString(name,b24hours,displaySeconds,countryId)
	assert(lib["Get"..name],"Usage: <LibTime-1.0>.GetTimeString(<GameTime|LocalTime|UTCTime|CountryTime>[,<b24hours>[,<bDisplaySeconds>[,<iCountryId>]]])");
	if b24hours==nil then
		b24hours = true;
	end
	local params = {b24hours};
	if countryId then
		tinsert(params,1,countryId);
	end
	local h,m,s,p,synced = lib["Get"..name](unpack(params));
	local suffix = p and " "..p or "";
	if (displaySeconds==true) then
		if name=="GameTime" and not synced then
			suffix = ":−−"..suffix;
		else
			return hms:format(h,m,s)..suffix;
		end
	end
	return hm:format(h,m)..suffix;
end

function lib.SuppressAllPlayedForSeconds()
	print("LibTime-1.0:", " Warning. SuppressAllPlayedForSeconds function is deprecated. Will be removed soon.")
end

do
	local L = lib.countryLocalizedNames;
	if _G["LOCALE_deDE"] then
		L["Afghanistan"] = "Afghanistan"
		L["Alaska"] = "Alaska"
		L["Arabian"] = "arabisch"
		L["Argentina"] = "Argentinien"
		L["Armenia"] = "Armenien"
		L["Australian Central"] = "Australische Zentrale"
		L["Australian Eastern"] = "Australischer Osten"
		L["AustralianWestern"] = "Australischer Western"
		L["Azerbaijan"] = "Aserbaidschan"
		L["Azores"] = "Azoren"
		L["Bangladesh"] = "Bangladesch"
		L["Bhutan"] = "Bhutan"
		L["Bolivia"] = "Bolivien"
		L["Brazil"] = "Brasilien"
		L["Brunei"] = "Brunei"
		L["Cape Verde"] = "Kap Verde"
		L["Central Africa"] = "Zentralafrika"
		L["Central Brazilian"] = "Zentralbrasilianisch"
		L["Central European"] = "Mitteleuropäisch"
		L["Central Greenland"] = "Zentralgrönland"
		L["Central Indonesian"] = "Zentralindonesisch"
		L["Chamorro"] = "Chamorro"
		L["Chile"] = "Chile"
		L["China"] = "China"
		L["Christmas Island"] = "Weihnachtsinsel"
		L["Chuuk"] = "Chuuk"
		L["Cocos Islands"] = "Kokosinseln"
		L["Colombia"] = "Kolumbien"
		L["Cook Islands"] = "Cookinseln"
		L["East Africa"] = "Ostafrika"
		L["Eastern"] = "Östlich"
		L["Eastern European"] = "Osteuropäer"
		L["Eastern Indonesian"] = "Ostindonesisch"
		L["Eastern Kazakhstan"] = "Ostkasachstan"
		L["East Greenland"] = "Ostgrönland"
		L["East Timor"] = "Osttimor"
		L["Ecuador"] = "Ecuador"
		L["Falkland Island"] = "Falklandinsel"
		L["Fernando de Noronha"] = "Fernando de Noronha"
		L["Fiji"] = "Fidschi"
		L["French Guiana"] = "Französisch-Guayana"
		L["Galapagos"] = "Galapagos"
		L["Georgia"] = "Georgia"
		L["Germany"] = "Deutschland"
		L["Gilbert Island"] = "Gilbert-Insel"
		L["Greenwich Mean"] = "Greenwich-Mittelwert"
		L["Gulf"] = "Golf"
		L["Guyana"] = "Guyana"
		L["Hawaii"] = "Hawaii"
		L["Hovd"] = "Hovd"
		L["Indian"] = "indisch"
		L["Indochina"] = "Indochina"
		L["Iran"] = "Iran"
		L["Irkutsk"] = "Irkutsk"
		L["Israel"] = "Israel"
		L["Japan"] = "Japan"
		L["Kaliningrad"] = "Kaliningrad"
		L["Korea"] = "Korea"
		L["Krasnoyarsk"] = "Krasnojarsk"
		L["Kyrgyzstan"] = "Kirgisistan"
		L["Magadan"] = "Magadan"
		L["Malaysia"] = "Malaysia"
		L["Maldives"] = "Malediven"
		L["Marshall Islands"] = "Marshallinseln"
		L["Mauritius"] = "Mauritius"
		L["Moscow"] = "Moskau"
		L["Mountain"] = "Berg"
		L["Myanmar"] = "Myanmar"
		L["Nauru"] = "Nauru"
		L["Nepal"] = "Nepal"
		L["New Caledonia"] = "Neu-Kaledonien"
		L["Newfoundland"] = "Neufundland"
		L["New Zealand"] = "Neuseeland"
		L["Niue"] = "Niue"
		L["Norfolk"] = "Norfolk"
		L["Omsk"] = "Omsk"
		L["Pacific"] = "Pazifik"
		L["Pakistan"] = "Pakistan"
		L["Palau"] = "Palau"
		L["Papua New Guinea"] = "Papua Neu-Guinea"
		L["Paraguay"] = "Paraguay"
		L["Peru"] = "Peru"
		L["Philippine"] = "Philippinisch"
		L["Pierre & Miquelon"] = "Pierre und Miquelon"
		L["Ponape"] = "Ponape"
		L["Reunion"] = "Wiedervereinigung"
		L["Seychelles"] = "Seychellen"
		L["Singapore"] = "Singapur"
		L["Solomon Islands"] = "Salomon-Inseln"
		L["South Africa"] = "Südafrika"
		L["Sri Lanka"] = "Sri Lanka"
		L["Suriname"] = "Surinam"
		L["Tahiti"] = "Tahiti"
		L["Tajikistan"] = "Tadschikistan"
		L["Tokelau"] = "Tokelau"
		L["Tonga"] = "Tonga"
		L["Turkmenistan"] = "Turkmenistan"
		L["Tuvalu"] = "Tuvalu"
		L["Ulaanbaatar"] = "Ulaanbaatar"
		L["Uruguay"] = "Uruguay"
		L["US Central Standart Time (CST)"] = "US Central Standard Time (CST)"
		L["Uzbekistan"] = "Usbekistan"
		L["Vanuatu"] = "Vanuatu"
		L["Venezuela"] = "Venezuela"
		L["Vladivostok"] = "Wladiwostok"
		L["Wallis & Futuna"] = "Wallis und Futuna"
		L["West Africa"] = "Westafrika"
		L["Western European"] = "Westeuropäische"
		L["Western Indonesian"] = "Westindonesisch"
		L["Western Kazakhstan"] = "Westkasachstan"
		L["West Samoa"] = "West-Samoa"
		L["Yakutsk"] = "Jakutsk"
		L["Yap"] = "Kläffen"
		L["Yekaterinburg"] = "Jekaterinburg"
	elseif _G["LOCALE_zhCN"] then
		L["Afghanistan"] = "阿富汗"
		L["Alaska"] = "阿拉斯加州"
		L["Arabian"] = "阿拉伯"
		L["Argentina"] = "阿根廷"
		L["Armenia"] = "亚美尼亚"
		L["Australian Central"] = "澳大利亚中央"
		L["Australian Eastern"] = "澳大利亚东部"
		L["AustralianWestern"] = "澳洲西部"
		L["Azerbaijan"] = "阿塞拜疆"
		L["Azores"] = "亚速尔群岛"
		L["Bangladesh"] = "孟加拉国"
		L["Bhutan"] = "不丹"
		L["Bolivia"] = "玻利维亚"
		L["Brazil"] = "巴西"
		L["Brunei"] = "文莱"
		L["Cape Verde"] = "佛得角"
		L["Central Africa"] = "中非"
		L["Central Brazilian"] = "巴西中部"
		L["Central European"] = "中欧"
		L["Central Greenland"] = "格陵兰中部"
		L["Central Indonesian"] = "中印尼语"
		L["Chamorro"] = "查莫罗"
		L["Chile"] = "智利"
		L["China"] = "中国"
		L["Christmas Island"] = "圣诞岛"
		L["Chuuk"] = "丘克"
		L["Cocos Islands"] = "科科斯群岛"
		L["Colombia"] = "哥伦比亚"
		L["Cook Islands"] = "库克群岛"
		L["East Africa"] = "东非"
		L["Eastern"] = "东"
		L["Eastern European"] = "东欧"
		L["Eastern Indonesian"] = "印尼东部"
		L["Eastern Kazakhstan"] = "东哈萨克斯坦"
		L["East Greenland"] = "东格陵兰"
		L["East Timor"] = "东帝汶"
		L["Ecuador"] = "厄瓜多尔"
		L["Falkland Island"] = "福克兰群岛"
		L["Fernando de Noronha"] = "费尔南多·迪诺罗尼亚群岛"
		L["Fiji"] = "斐济"
		L["French Guiana"] = "法属圭亚那"
		L["Galapagos"] = "加拉帕戈斯群岛"
		L["Georgia"] = "乔治亚州"
		L["Germany"] = "德国"
		L["Gilbert Island"] = "吉尔伯特岛"
		L["Greenwich Mean"] = "格林威治平均值"
		L["Gulf"] = "海湾"
		L["Guyana"] = "圭亚那"
		L["Hawaii"] = "夏威夷"
		L["Hovd"] = "霍夫德"
		L["Indian"] = "印度人"
		L["Indochina"] = "印度支那"
		L["Iran"] = "伊朗"
		L["Irkutsk"] = "伊尔库茨克"
		L["Israel"] = "以色列"
		L["Japan"] = "日本"
		L["Kaliningrad"] = "加里宁格勒"
		L["Korea"] = "韩国"
		L["Krasnoyarsk"] = "克拉斯诺亚尔斯克"
		L["Kyrgyzstan"] = "吉尔吉斯斯坦"
		L["Magadan"] = "马加丹"
		L["Malaysia"] = "马来西亚"
		L["Maldives"] = "马尔代夫"
		L["Marshall Islands"] = "马绍尔群岛"
		L["Mauritius"] = "毛里求斯"
		L["Moscow"] = "莫斯科"
		L["Mountain"] = "山"
		L["Myanmar"] = "缅甸"
		L["Nauru"] = "瑙鲁"
		L["Nepal"] = "尼泊尔"
		L["New Caledonia"] = "新喀里多尼亚"
		L["Newfoundland"] = "纽芬兰"
		L["New Zealand"] = "新西兰"
		L["Niue"] = "纽埃"
		L["Norfolk"] = "诺福克"
		L["Omsk"] = "鄂木斯克"
		L["Pacific"] = "太平洋"
		L["Pakistan"] = "巴基斯坦"
		L["Palau"] = "帕劳"
		L["Papua New Guinea"] = "巴布亚新几内亚"
		L["Paraguay"] = "巴拉圭"
		L["Peru"] = "秘鲁"
		L["Philippine"] = "菲律宾语"
		L["Pierre & Miquelon"] = "皮埃尔和密克隆群岛"
		L["Ponape"] = "波纳佩"
		L["Reunion"] = "团圆"
		L["Seychelles"] = "塞舌尔"
		L["Singapore"] = "新加坡"
		L["Solomon Islands"] = "所罗门群岛"
		L["South Africa"] = "南非"
		L["Sri Lanka"] = "斯里兰卡"
		L["Suriname"] = "苏里南"
		L["Tahiti"] = "大溪地"
		L["Tajikistan"] = "塔吉克斯坦"
		L["Tokelau"] = "托克劳"
		L["Tonga"] = "汤加"
		L["Turkmenistan"] = "土库曼斯坦"
		L["Tuvalu"] = "图瓦卢"
		L["Ulaanbaatar"] = "乌兰巴托"
		L["Uruguay"] = "乌拉圭"
		--L["US Central Standart Time (CST)"] = "美国中部标准时间 (CST)"
		L["Uzbekistan"] = "乌兹别克斯坦"
		L["Vanuatu"] = "瓦努阿图"
		L["Venezuela"] = "委内瑞拉"
		L["Vladivostok"] = "符拉迪沃斯托克"
		L["Wallis & Futuna"] = "瓦利斯群岛和富图纳群岛"
		L["West Africa"] = "西非（非洲西部"
		L["Western European"] = "西欧"
		L["Western Indonesian"] = "西印尼语"
		L["Western Kazakhstan"] = "西哈萨克斯坦"
		L["West Samoa"] = "西萨摩亚"
		L["Yakutsk"] = "雅库茨克"
		L["Yap"] = "邑"
		L["Yekaterinburg"] = "叶卡捷琳堡"
	elseif _G["LOCALE_zhTW"] then
		L["Afghanistan"] = "阿富汗"
		L["Alaska"] = "阿拉斯加州"
		L["Arabian"] = "阿拉伯"
		L["Argentina"] = "阿根廷"
		L["Armenia"] = "亞美尼亞"
		L["Australian Central"] = "澳大利亞中央"
		L["Australian Eastern"] = "澳大利亞東部"
		L["AustralianWestern"] = "澳洲西部"
		L["Azerbaijan"] = "阿塞拜疆"
		L["Azores"] = "亞速爾群島"
		L["Bangladesh"] = "孟加拉國"
		L["Bhutan"] = "不丹"
		L["Bolivia"] = "玻利維亞"
		L["Brazil"] = "巴西"
		L["Brunei"] = "文萊"
		L["Cape Verde"] = "佛得角"
		L["Central Africa"] = "中非"
		L["Central Brazilian"] = "巴西中部"
		L["Central European"] = "中歐"
		L["Central Greenland"] = "格陵蘭中部"
		L["Central Indonesian"] = "中印尼語"
		L["Chamorro"] = "查莫羅"
		L["Chile"] = "智利"
		L["China"] = "中國"
		L["Christmas Island"] = "聖誕島"
		L["Chuuk"] = "丘克"
		L["Cocos Islands"] = "科科斯群島"
		L["Colombia"] = "哥倫比亞"
		L["Cook Islands"] = "庫克群島"
		L["East Africa"] = "東非"
		L["Eastern"] = "東"
		L["Eastern European"] = "東歐"
		L["Eastern Indonesian"] = "印尼東部"
		L["Eastern Kazakhstan"] = "東哈薩克斯坦"
		L["East Greenland"] = "東格陵蘭"
		L["East Timor"] = "東帝汶"
		L["Ecuador"] = "厄瓜多爾"
		L["Falkland Island"] = "福克蘭群島"
		L["Fernando de Noronha"] = "費爾南多·迪諾羅尼亞群島"
		L["Fiji"] = "斐濟"
		L["French Guiana"] = "法屬圭亞那"
		L["Galapagos"] = "加拉帕戈斯群島"
		L["Georgia"] = "喬治亞州"
		L["Germany"] = "德國"
		L["Gilbert Island"] = "吉爾伯特島"
		L["Greenwich Mean"] = "格林威治平均值"
		L["Gulf"] = "海灣"
		L["Guyana"] = "圭亞那"
		L["Hawaii"] = "夏威夷"
		L["Hovd"] = "霍夫德"
		L["Indian"] = "印度人"
		L["Indochina"] = "印度支那"
		L["Iran"] = "伊朗"
		L["Irkutsk"] = "伊爾庫茨克"
		L["Israel"] = "以色列"
		L["Japan"] = "日本"
		L["Kaliningrad"] = "加里寧格勒"
		L["Korea"] = "韓國"
		L["Krasnoyarsk"] = "克拉斯諾亞爾斯克"
		L["Kyrgyzstan"] = "吉爾吉斯斯坦"
		L["Magadan"] = "馬加丹"
		L["Malaysia"] = "馬來西亞"
		L["Maldives"] = "馬爾代夫"
		L["Marshall Islands"] = "馬紹爾群島"
		L["Mauritius"] = "毛里求斯"
		L["Moscow"] = "莫斯科"
		L["Mountain"] = "山"
		L["Myanmar"] = "緬甸"
		L["Nauru"] = "瑙魯"
		L["Nepal"] = "尼泊爾"
		L["New Caledonia"] = "新喀裡多尼亞"
		L["Newfoundland"] = "紐芬蘭"
		L["New Zealand"] = "新西蘭"
		L["Niue"] = "紐埃"
		L["Norfolk"] = "諾福克"
		L["Omsk"] = "鄂木斯克"
		L["Pacific"] = "太平洋"
		L["Pakistan"] = "巴基斯坦"
		L["Palau"] = "帕勞"
		L["Papua New Guinea"] = "巴布亞新幾內亞"
		L["Paraguay"] = "巴拉圭"
		L["Peru"] = "秘魯"
		L["Philippine"] = "菲律賓語"
		L["Pierre & Miquelon"] = "皮埃爾和密克隆群島"
		L["Ponape"] = "波納佩"
		L["Reunion"] = "團圓"
		L["Seychelles"] = "塞舌爾"
		L["Singapore"] = "新加坡"
		L["Solomon Islands"] = "所羅門群島"
		L["South Africa"] = "南非"
		L["Sri Lanka"] = "斯里蘭卡"
		L["Suriname"] = "蘇里南"
		L["Tahiti"] = "大溪地"
		L["Tajikistan"] = "塔吉克斯坦"
		L["Tokelau"] = "托克勞"
		L["Tonga"] = "湯加"
		L["Turkmenistan"] = "土庫曼斯坦"
		L["Tuvalu"] = "圖瓦盧"
		L["Ulaanbaatar"] = "烏蘭巴托"
		L["Uruguay"] = "烏拉圭"
		--L["US Central Standart Time (CST)"] = "美國中部標準時間 (CST)"
		L["Uzbekistan"] = "烏茲別克斯坦"
		L["Vanuatu"] = "瓦努阿圖"
		L["Venezuela"] = "委內瑞拉"
		L["Vladivostok"] = "符拉迪沃斯托克"
		L["Wallis & Futuna"] = "瓦利斯群島和富圖納群島"
		L["West Africa"] = "西非（非洲西部"
		L["Western European"] = "西歐"
		L["Western Indonesian"] = "西印尼語"
		L["Western Kazakhstan"] = "西哈薩克斯坦"
		L["West Samoa"] = "西薩摩亞"
		L["Yakutsk"] = "雅庫茨克"
		L["Yap"] = "邑"
		L["Yekaterinburg"] = "葉卡捷琳堡"
	end
end
