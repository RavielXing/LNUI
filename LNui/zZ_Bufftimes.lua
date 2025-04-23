U1PLUG["zZ_Bufftimes"] = function()

--高频变压器 @ NGA
--2023.7.22_v2.0
--https://nga.178.com/read.php?tid=32246801

--显示设定：
local aa = 2;       --设为1 以字母显示：d、h、m、s      设为2 以汉字显示：天、时、分、秒
local bb = 1;       --设为1 N/A显示                     设为2 N/A不显示


function Bufftimes(seconds)
    if ( aa==1 ) then
        if ( seconds > 86400 ) then
	        local d = floor(seconds / 86400)
            return format("|cff00ff00%0.0fd|r", d)
        elseif ( seconds > 3600 ) then
		    local h = floor((seconds % 86400 / 3600)*10 + 0.5) / 10
            return format("|cff00ff00%0.1fh|r", h)
        elseif ( seconds > 60 ) then
            local m = floor(seconds / 60)
            return format("|c00fffc01%dm|r", m)
        elseif ( seconds > 0 ) then
	        local s = seconds % 60
            return format("|cffFF1A1A%01ds|r", s)
	    end
	    return ""
    elseif ( aa==2 ) then
        if ( seconds > 86400 ) then
	        local d = floor(seconds / 86400)
            return format("|cff00ff00%0.0f天|r", d)
        elseif ( seconds > 3600 ) then
		    local h = floor((seconds % 86400 / 3600)*10 + 0.5) / 10
            return format(LOCALE_zhCN and "|cff00ff00%0.1f时|r" or "|cff00ff00%0.1f時|r", h)
        elseif ( seconds > 60 ) then
            local m = floor(seconds / 60)
            return format("|c00fffc01%d分|r", m)
        elseif ( seconds > 0 ) then
	        local s = seconds % 60
            return format("|cffFF1A1A%01d秒|r", s)
	    end
	    return ""
    end
end
SecondsToTimeAbbrev = Bufftimes

function Buff(self)
    self.Duration:SetFont(STANDARD_TEXT_FONT, 14, "OUTLINE")	--时间文字大小
    if ( GetLocale() == "zhTW" ) then
	    if ( self.buttonInfo.expirationTime == 0 ) then
            self.Duration:SetPoint("BOTTOM", 0, -4);
		else
		    self.Duration:SetPoint("BOTTOM", 0, 6);
		end
    end
	if ( bb==1 ) then
		if ( self.buttonInfo.expirationTime == 0 ) then
        	self.Duration:SetText("|cff00ff00N/A|r");
        	self.Duration:Show();
    	end
	end
end

function UpBuffDate()
    for _, Bufficon in ipairs(BuffFrame.auraFrames) do
	    hooksecurefunc(Bufficon, "Update", Buff);
	end
    for _, DeBufficon in ipairs(DebuffFrame.auraFrames) do
	    if DeBufficon.OnUpdate then
	        hooksecurefunc(DeBufficon, "Update", Buff);
		end
	end
end
UpBuffDate();

end