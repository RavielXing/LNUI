if GetLocale() ~= "zhCN" then return end

-- Variables
AFKS_CHATBAR_TEXT = "|cffff7fff悄悄话|r(%s) |cff00fffe战网|r(%s) |cffffc0c0频道|r(%s)"
AFKS_CHATBAR_GUILD = "|cff40ff40公会|r(%s)"
AFKS_NOGUILD = "没有公会"
AFKS_DATEFORMAT = "%d年 %d月 %d日\n%s"

-- 选项
AFKS_ENABLED_TEXT = "启用"
AFKS_ENABLED_TOOLTIP = "启用离开状态功能"
AFKS_HIDECHAT_TEXT = "隐藏聊天框"
AFKS_HIDECHAT_TOOLTIP = "在离开状态界面隐藏聊天窗口"
AFKS_GROUP_TEXT = "队伍中显示"
AFKS_GROUP_TOOLTIP = "即使在队伍中，也显示离开状态界面"