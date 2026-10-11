if GetLocale() ~= "zhCN" then return end

-- Slash Command
AFKS_CAMPON = "\124cFFFFEA00暂离模式开启\124r"
AFKS_CAMPOFF = "\124cFFFFEA00暂离模式关闭\124r"

-- 变量
AFKS_CHATBAR_TEXT = "|cffff7fffW|r(%s) |cff00fffeBN|r(%s) |cffffc0c0CH|r(%s)"
AFKS_CHATBAR_GUILD = "|cff40ff40G|r(%s)"
AFKS_NOGUILD = "无公会"
AFKS_DATEFORMAT = "%s %d %d\n%s"

-- 选项
AFKS_ENABLED_TEXT = "启用"
AFKS_ENABLED_TOOLTIP = "启用 AFKS"
AFKS_HIDECHAT_TEXT = "隐藏聊天"
AFKS_HIDECHAT_TOOLTIP = "在 AFK 屏幕中隐藏聊天窗口"
AFKS_GROUP_TEXT = "在队伍中显示"
AFKS_GROUP_TOOLTIP = "即使在队伍中也会显示 AFK 屏幕"
AFKS_SPIN_TEXT = "旋转镜头角度"
AFKS_SPIN_TOOLTIP = "在 AFK 屏幕中旋转镜头"

AFKS_ANIMATION_TEXT = "选择动画"
AFKS_ANIMATION_TOOLTIP = "选择模型播放的动画"
AFKS_ANIMATION_RANDOM = "随机"
AFKS_ANIMATION_DANCE = "跳舞"
AFKS_ANIMATION_LEAN = "倚靠"
AFKS_ANIMATION_SALUTE = "敬礼"
AFKS_ANIMATION_TALK = "交谈"
AFKS_ANIMATION_SHY = "害羞"
AFKS_ANIMATION_ROAR = "咆哮"
AFKS_ANIMATION_BOW = "鞠躬"
AFKS_ANIMATION_CHEER = "欢呼"
AFKS_ANIMATION_APPLAUSE = "鼓掌"
AFKS_ANIMATION_FLEX = "秀肌肉"