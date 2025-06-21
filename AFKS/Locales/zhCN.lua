if GetLocale() ~= "zhCN" then return end

-- Variables
AFKS_CHATBAR_TEXT = "|cffff7fff悄悄话|r(%s) |cff00fffe战网|r(%s) |cffffc0c0频道|r(%s)"
AFKS_CHATBAR_GUILD = "|cff40ff40公会|r(%s)"
AFKS_NOGUILD = "没有公会"
AFKS_DATEFORMAT = "%d年 %d月 %d日\n%s"

-- Options
AFKS_ENABLED_TEXT = "启用"
AFKS_ENABLED_TOOLTIP = "启用 AFKS"
AFKS_HIDECHAT_TEXT = "隐藏聊天"
AFKS_HIDECHAT_TOOLTIP = "隐藏AFK屏幕中的聊天窗口"
AFKS_GROUP_TEXT = "显示队伍"
AFKS_GROUP_TOOLTIP = "即使在队伍中也显示AFK屏幕"