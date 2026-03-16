-- zhCN.lua (Simplified Chinese)
local L = LibStub("AceLocale-3.0"):NewLocale("MinimalistCooldownEdge", "zhCN")
if not L then return end

-- Core
L["Cannot open options in combat."] = "战斗中无法打开选项。"
L["MiniCC test command is unavailable."] = "MiniCC测试命令不可用。"

-- Category Names
L["Action Bars"] = "动作条"
L["Nameplates"] = "姓名板"
L["Unit Frames"] = "单位框架"
L["CooldownManager"] = "冷却管理器"
L["MiniCC"] = "MiniCC"
L["Others"] = "其他"
L["Profiles"] = "配置文件"

-- Group Headers
L["General"] = "常规"
L["Typography (Cooldown Numbers)"] = "文字样式（冷却数字）"
L["Swipe Animation"] = "扫光动画"
L["Stack Counters / Charges"] = "层数计数器/充能"
L["Maintenance"] = "维护"
L["Danger Zone"] = "危险区域"
L["Style"] = "样式"
L["Positioning"] = "位置"
L["CooldownManager Viewers"] = "冷却管理器视图"
L["MiniCC Frame Types"] = "MiniCC框架类型"

-- Toggles & Settings
L["Enable %s"] = "启用%s"
L["Toggle styling for this category."] = "切换此分类的样式。"
L["Font Face"] = "字体"
L["Font"] = "字体"
L["Size"] = "大小"
L["Outline"] = "描边"
L["Color"] = "颜色"
L["Hide Numbers"] = "隐藏数字"
L["Compact Party / Raid Aura Text"] = "紧凑队伍/团队光环文本"
L["Enable Party Aura Text"] = "启用队伍光环文本"
L["Enable Raid Aura Text"] = "启用团队光环文本"
L["Hide the text entirely (useful if you only want the swipe edge or stacks)."] = "完全隐藏文本（如果你只想要扫光边缘或层数时有用）。"
L["Shows styled countdown text on Blizzard CompactPartyFrame buff and debuff icons. Disabling this hides aura countdown text on party frames."] = "在暴雪紧凑队伍框架的增益和减益图标上显示样式化的倒计时文本。禁用此选项将隐藏队伍框架上的光环倒计时文本。"
L["Shows styled countdown text on Blizzard CompactRaidFrame buff and debuff icons. Disabling this hides aura countdown text on raid frames."] = "在暴雪紧凑团队框架的增益和减益图标上显示样式化的倒计时文本。禁用此选项将隐藏团队框架上的光环倒计时文本。"
L["Anchor Point"] = "锚点"
L["Offset X"] = "X偏移"
L["Offset Y"] = "Y偏移"
L["Essential Viewer Size"] = "核心视图大小"
L["Utility Viewer Size"] = "实用视图大小"
L["Buff Icon Viewer Size"] = "增益图标视图大小"
L["CC Text Size"] = "控制技能文本大小"
L["Nameplates Text Size"] = "姓名板文本大小"
L["Portraits Text Size"] = "头像文本大小"
L["Alerts / Overlay Text Size"] = "警报/覆盖文本大小"
L["Toggle Test Icons"] = "切换测试图标"
L["Show Swipe Edge"] = "显示扫光边缘"
L["Shows the white line indicating cooldown progress."] = "显示表示冷却进度的白线。"
L["Edge Thickness"] = "边缘厚度"
L["Scale of the swipe line (1.0 = Default)."] = "扫光线的缩放比例（1.0 = 默认）。"
L["Swipe Shade Alpha"] = "扫光阴影透明度"
L["0% = transparent, 100% = full dark."] = "0% = 透明，100% = 完全黑暗。"
L["Customize Stack Text"] = "自定义层数文本"
L["Take control over the charge counter (e.g., 2 stacks of Conflagrate)."] = "控制充能计数器（例如，燃烧的2层）。"
L["Hide Charge Timers"] = "隐藏充能计时器"
L["Hide timers while charges are restoring (only show timer when all charges are spent)."] = "充能恢复时隐藏计时器（仅当所有充能都用完时显示计时器）。"
L["Hide Stack Text"] = "隐藏层数文本"
L["Hide stacks and charges entirely."] = "完全隐藏层数和充能。"
L["Reset %s"] = "重置%s"
L["Revert this category to default settings."] = "将此分类恢复为默认设置。"
L["Toggle MiniCC's built-in test icons using /minicc test."] = "使用/minicc test切换MiniCC内置的测试图标。"

-- Outline Values
L["None"] = "无"
L["Thick"] = "粗"
L["Mono"] = "单色"

-- Anchor Point Values
L["Bottom Right"] = "右下"
L["Bottom Left"] = "左下"
L["Top Right"] = "右上"
L["Top Left"] = "左上"
L["Center"] = "居中"

-- General Tab
L["Factory Reset (All)"] = "恢复出厂设置（全部）"
L["Resets the entire profile to default values and reloads the UI."] = "将整个配置文件重置为默认值并重新加载界面。"
L["Import / Export"] = "导入/导出"
L["PROFILE_IMPORT_EXPORT_DESC"] = "将当前活动的AceDB配置文件导出为可分享的字符串，或导入字符串以替换当前配置文件设置。"
L["Export current profile"] = "导出当前配置文件"
L["Generate export"] = "生成导出"
L["Export code"] = "导出代码"
L["Generate an export string, then click inside this box and copy it with Ctrl+C."] = "生成导出字符串，然后点击此框内并用Ctrl+C复制。"
L["Import profile"] = "导入配置文件"
L["Import code"] = "导入代码"
L["Paste an exported string here, then click Import."] = "在此粘贴导出的字符串，然后点击导入。"
L["Import"] = "导入"
L["Importing will overwrite the current profile settings. Continue?"] = "导入将覆盖当前配置文件设置。是否继续？"
L["Export string generated. Copy it with Ctrl+C."] = "导出字符串已生成。使用Ctrl+C复制。"
L["Profile import completed."] = "配置文件导入完成。"
L["No active profile available."] = "没有可用的活动配置文件。"
L["Failed to encode export string."] = "编码导出字符串失败。"
L["Paste an import string first."] = "请先粘贴导入字符串。"
L["Invalid import string format."] = "导入字符串格式无效。"
L["Failed to decode import string."] = "解码导入字符串失败。"
L["Failed to decompress import string."] = "解压缩导入字符串失败。"
L["Failed to deserialize import string."] = "反序列化导入字符串失败。"

-- Banner
L["BANNER_DESC"] = "为您的冷却计时提供简约配置。从左侧选择一个分类开始。"

-- Chat Messages
L["%s settings reset."] = "%s设置已重置。"
L["Profile reset. Reloading UI..."] = "配置文件已重置。正在重新加载界面..."

-- Status Indicators
L["ON"] = "ON"
L["OFF"] = "OFF"

-- General Dashboard
L["Enable categories styling"] = "启用分类样式"
L["LIVE_CONTROLS_DESC"] = "更改立即生效。仅保留你实际使用的分类启用，以获得更简洁的设置。"
L["COMPACT_PARTY_AURA_TEXT_DESC"] = "在暴雪紧凑队伍框架和紧凑团队框架的增益和减益图标上显示样式化的倒计时文本。队伍和团队可以分别开关。此项独立于“其他”分类。"

-- Links
L["Copy this link to open the CurseForge project page in your browser."] = "复制此链接以在浏览器中打开CurseForge项目页面。"
L["Copy this link to view other projects from Anahkas on CurseForge."] = "复制此链接以在CurseForge上查看Anahkas的其他项目。"

-- Help
L["Help & Support"] = "帮助与支持"
L["Project"] = "项目"
L["Useful Addons"] = "实用插件"
L["Support & Feedback"] = "支持与反馈"
L["MCE_HELP_INTRO"] = "快速项目链接和一些值得尝试的插件。"
L["HELP_SUPPORT_DESC"] = "始终欢迎建议和反馈。\n\n如果你发现错误或有功能想法，请随时在CurseForge上留言或私信。"
L["HELP_COMPANION_DESC"] = "与MiniCE搭配良好的简洁选择。"
L["HELP_MINICC_DESC"] = "紧凑的控制技能追踪器。MiniCE也可以样式化其文本。"
L["Copy this link to open the MiniCC CurseForge page in your browser."] = "复制此链接以在浏览器中打开MiniCC的CurseForge页面。"
L["HELP_PVPTAB_DESC"] = "使TAB键仅在PvP中瞄准玩家。适用于竞技场和战场。"
L["Copy this link to open Smart PvP Tab Targeting on CurseForge."] = "复制此链接以在CurseForge上打开智能PvP Tab目标选择插件。"

-- Quick Toggles Dashboard
L["QUICK_TOGGLES_DESC"] = "在一个地方切换你的主要冷却分类。"

-- Danger Zone / Maintenance
L["DANGER_ZONE_DESC"] = "此操作无法撤销。你的配置文件将被完全重置，界面将重新加载。"
L["MAINTENANCE_DESC"] = "将此分类恢复为出厂默认设置。其他分类不受影响。"

-- Category Descriptions
L["ACTIONBAR_DESC"] = "自定义主动作条上的冷却，包括Bartender4、Dominos和ElvUI动作条。"
L["NAMEPLATE_DESC"] = "样式化显示在敌方和友方姓名板上的冷却（Plater、KuiNameplates等）。"
L["UNITFRAME_DESC"] = "调整玩家、目标和焦点单位框架上的冷却样式。"
L["COOLDOWNMANAGER_DESC"] = "为冷却管理器视图提供共享图标样式。可以为核心、实用和增益图标视图独立设置倒计时文本大小。"
L["MINICC_DESC"] = "为MiniCC冷却图标提供专用样式。当加载MiniCC时，支持MiniCC的控制技能图标、姓名板、头像和覆盖样式模块。"
L["OTHERS_DESC"] = "包含不属于其他分类的冷却（背包、菜单、杂项插件）。"

-- Dynamic Text Colors
L["Dynamic Text Colors"] = "动态文本颜色"
L["Color by Remaining Time"] = "按剩余时间着色"
L["Dynamically colors the countdown text based on how much time is left."] = "根据剩余时间动态着色倒计时文本。"
L["DYNAMIC_COLORS_DESC"] = "根据剩余冷却时间更改文本颜色。启用时覆盖上面的静态颜色。"
L["DYNAMIC_COLORS_GENERAL_DESC"] = "将相同的剩余时间阈值应用于每个启用的MiniCE分类，包括紧凑队伍/团队光环文本。当暴雪暴露隐藏值时，使用跨午夜安全的持续时间处理。"
L["Behavior"] = "行为"
L["Expiring Soon"] = "即将结束"
L["Short Duration"] = "短持续时间"
L["Long Duration"] = "长持续时间"
L["Advanced Threshold Settings"] = "高级阈值设置"
L["Threshold Colors"] = "阈值颜色"
L["THRESHOLD_COLORS_DESC"] = "每个区间定义了该剩余时间范围使用的阈值和颜色。"
L["Threshold (seconds)"] = "阈值（秒）"
L["Threshold Transition Offset"] = "阈值过渡偏移"
L["Moves the start of each next color band. Negative values switch slightly earlier."] = "移动每个下一个颜色区间的起点。负值会稍微提前切换。"
L["Beyond Thresholds Color"] = "超出阈值颜色"
L["Default Color"] = "默认颜色"
L["Color used when the remaining time exceeds all thresholds."] = "当剩余时间超出所有阈值时使用的颜色。"

-- Abbreviation
L["Abbreviate Above"] = "缩写阈值"
L["Abbreviate Above (seconds)"] = "缩写阈值（秒）"
L["Cooldown numbers above this threshold will be abbreviated (e.g. 5m instead of 300)."] = "高于此阈值的冷却数字将被缩写（例如，5m代替300）。"
L["ABBREV_THRESHOLD_DESC"] = "控制冷却数字何时切换为缩写格式。高于此阈值的计时器显示缩短后的值，如5m或1h。"