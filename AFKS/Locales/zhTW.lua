if GetLocale() ~= "zhTW" then return end

-- Slash Command
AFKS_CAMPON = "\124cFFFFEA00暫離模式開啓\124r"
AFKS_CAMPOFF = "\124cFFFFEA00暫離模式關閉\124r"

-- 變量
AFKS_CHATBAR_TEXT = "|cffff7fffW|r(%s) |cff00fffeBN|r(%s) |cffffc0c0CH|r(%s)"
AFKS_CHATBAR_GUILD = "|cff40ff40G|r(%s)"
AFKS_NOGUILD = "無公會"
AFKS_DATEFORMAT = "%s %d %d\n%s"

-- 選項
AFKS_ENABLED_TEXT = "啓用"
AFKS_ENABLED_TOOLTIP = "啓用 AFKS"
AFKS_HIDECHAT_TEXT = "隱藏聊天"
AFKS_HIDECHAT_TOOLTIP = "在 AFK 屏幕中隱藏聊天窗口"
AFKS_GROUP_TEXT = "在隊伍中顯示"
AFKS_GROUP_TOOLTIP = "即使在隊伍中也會顯示 AFK 屏幕"
AFKS_SPIN_TEXT = "旋轉鏡頭角度"
AFKS_SPIN_TOOLTIP = "在 AFK 屏幕中旋轉鏡頭"

AFKS_ANIMATION_TEXT = "選擇動畫"
AFKS_ANIMATION_TOOLTIP = "選擇模型播放的動畫"
AFKS_ANIMATION_RANDOM = "隨機"
AFKS_ANIMATION_DANCE = "跳舞"
AFKS_ANIMATION_LEAN = "倚靠"
AFKS_ANIMATION_SALUTE = "敬禮"
AFKS_ANIMATION_TALK = "交談"
AFKS_ANIMATION_SHY = "害羞"
AFKS_ANIMATION_ROAR = "咆哮"
AFKS_ANIMATION_BOW = "鞠躬"
AFKS_ANIMATION_CHEER = "歡呼"
AFKS_ANIMATION_APPLAUSE = "鼓掌"
AFKS_ANIMATION_FLEX = "秀肌肉"