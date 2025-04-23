if GetLocale() ~= "zhTW" then return end

-- Variables
AFKS_CHATBAR_TEXT = "|cffff7fff悄悄話|r(%s) |cff00fffe戰網|r(%s) |cffffc0c0頻道|r(%s)"
AFKS_CHATBAR_GUILD = "|cff40ff40公會|r(%s)"
AFKS_NOGUILD = "沒有公會"
AFKS_DATEFORMAT = "%d年 %d月 %d日\n%s"

-- Options
AFKS_ENABLED_TEXT = "啓用"
AFKS_ENABLED_TOOLTIP = "啓用AFKS屛保"
AFKS_HIDECHAT_TEXT = "屛蔽聊天窗口"
AFKS_HIDECHAT_TOOLTIP = "隱藏afk屛幕中的聊天窗口"
AFKS_GROUP_TEXT = "在隊伍中也顯示"
AFKS_GROUP_TOOLTIP = "即使在隊伍中也顯示AFKS屛保"