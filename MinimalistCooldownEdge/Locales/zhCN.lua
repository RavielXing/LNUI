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
L["Typography (Cooldown Numbers)"] = "字体样式（冷却数字）"
L["Swipe Animation"] = "扫光动画"
L["Stack Counters / Charges"] = "层数计数/充能"
L["Maintenance"] = "维护"
L["Danger Zone"] = "危险区域"
L["Style"] = "样式"
L["Positioning"] = "位置"
L["CooldownManager Viewers"] = "冷却管理器查看器"
L["MiniCC Frame Types"] = "MiniCC框架类型"

-- Toggles & Settings
L["Enable %s"] = "启用%s"
L["Toggle styling for this category."] = "切换此类别样式的启用状态。"
L["Font Face"] = "字体"
L["Font"] = "字体"
L["Size"] = "大小"
L["Outline"] = "描边"
L["Color"] = "颜色"
L["Hide Numbers"] = "隐藏数字"
L["Compact Party / Raid Aura Text"] = "紧凑队伍/团队光环文字"
L["Enable Party Aura Text"] = "启用队伍光环文字"
L["Enable Raid Aura Text"] = "启用团队光环文字"
L["Hide the text entirely (useful if you only want the swipe edge or stacks)."] = "完全隐藏文字（如果你只想显示扫光边缘或层数时有用）。"
L["Shows styled countdown text on Blizzard CompactPartyFrame buff and debuff icons. Disabling this hides aura countdown text on party frames."] = "在暴雪紧凑队伍框架的增益和减益图标上显示样式化的倒计时文字。禁用此项将隐藏队伍框架上的光环倒计时文字。"
L["Shows styled countdown text on Blizzard CompactRaidFrame buff and debuff icons. Disabling this hides aura countdown text on raid frames."] = "在暴雪紧凑团队框架的增益和减益图标上显示样式化的倒计时文字。禁用此项将隐藏团队框架上的光环倒计时文字。"
L["Anchor Point"] = "锚点"
L["Offset X"] = "X偏移"
L["Offset Y"] = "Y偏移"
L["Essential Viewer Size"] = "基础查看器大小"
L["Utility Viewer Size"] = "实用查看器大小"
L["Buff Icon Viewer Size"] = "增益图标查看器大小"
L["CC Text Size"] = "控场文字大小"
L["Nameplates Text Size"] = "姓名板文字大小"
L["Portraits Text Size"] = "头像文字大小"
L["Alerts / Overlay Text Size"] = "警报/覆盖文字大小"
L["Toggle Test Icons"] = "切换测试图标"
L["Show Swipe Edge"] = "显示扫光边缘"
L["Shows the white line indicating cooldown progress."] = "显示表示冷却进度的白色线条。"
L["Edge Thickness"] = "边缘厚度"
L["Scale of the swipe line (1.0 = Default)."] = "扫光线的缩放比例（1.0=默认）。"
L["Customize Stack Text"] = "自定义层数文字"
L["Take control over the charge counter (e.g., 2 stacks of Conflagrate)."] = "控制充能计数（例如，燃烧的2层）。"
L["Reset %s"] = "重置%s"
L["Revert this category to default settings."] = "将此类别恢复为默认设置。"
L["Toggle MiniCC's built-in test icons using /minicc test."] = "使用/minicc test切换MiniCC内置测试图标。"

-- Outline Values
L["None"] = "无"
L["Thick"] = "粗"
L["Mono"] = "单色"

-- Anchor Point Values
L["Bottom Right"] = "右下"
L["Bottom Left"] = "左下"
L["Top Right"] = "右上"
L["Top Left"] = "左上"
L["Center"] = "中心"

-- General Tab
L["Factory Reset (All)"] = "恢复出厂设置（全部）"
L["Resets the entire profile to default values and reloads the UI."] = "重置整个配置文件为默认值并重新加载界面。"
L["Import / Export"] = "导入/导出"
L["PROFILE_IMPORT_EXPORT_DESC"] = "将当前AceDB配置文件导出为可分享的字符串，或导入字符串以替换当前配置文件设置。"
L["Export current profile"] = "导出当前配置文件"
L["Generate export"] = "生成导出"
L["Export code"] = "导出代码"
L["Generate an export string, then click inside this box and copy it with Ctrl+C."] = "生成导出字符串，然后点击此框并使用Ctrl+C复制。"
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
L["Invalid import string format."] = "无效的导入字符串格式。"
L["Failed to decode import string."] = "解码导入字符串失败。"
L["Failed to decompress import string."] = "解压缩导入字符串失败。"
L["Failed to deserialize import string."] = "反序列化导入字符串失败。"

-- Banner
L["BANNER_DESC"] = "Minimalist冷却配置。从左侧选择类别开始。"

-- Chat Messages
L["%s settings reset."] = "%s设置已重置。"
L["Profile reset. Reloading UI..."] = "配置文件已重置。正在重载界面..."

-- Status Indicators
L["ON"] = "开"
L["OFF"] = "关"

-- General Dashboard
L["Enable categories styling"] = "启用类别样式"
L["LIVE_CONTROLS_DESC"] = "更改即时生效。仅保留你实际使用的类别以获得更简洁的设置。"
L["COMPACT_PARTY_AURA_TEXT_DESC"] = "在暴雪紧凑队伍框架和紧凑团队框架的增益和减益图标上显示样式化的倒计时文字。队伍和团队可单独切换。此设置独立于其他类别。"

-- Links
L["Copy this link to open the CurseForge project page in your browser."] = "复制此链接以在浏览器中打开CurseForge项目页面。"
L["Copy this link to view other projects from Anahkas on CurseForge."] = "复制此链接以在CurseForge上查看Anahkas的其他项目。"

-- Help
L["Help & Support"] = "帮助与支持"
L["Project"] = "项目"
L["Useful Addons"] = "实用插件"
L["Support & Feedback"] = "支持与反馈"
L["MCE_HELP_INTRO"] = "快速项目链接和几个值得尝试的插件。"
L["HELP_SUPPORT_DESC"] = "欢迎提供建议和反馈。\n\n如果你发现bug或有功能想法，欢迎在CurseForge上留言或私信。"
L["HELP_COMPANION_DESC"] = "与MiniCE搭配良好的简洁选择。"
L["HELP_MINICC_DESC"] = "紧凑控场追踪器。MiniCE也可以为其文字设置样式。"
L["Copy this link to open the MiniCC CurseForge page in your browser."] = "复制此链接以在浏览器中打开MiniCC的CurseForge页面。"
L["HELP_PVPTAB_DESC"] = "使TAB键在PvP中仅选择玩家。适用于竞技场和战场。"
L["Copy this link to open Smart PvP Tab Targeting on CurseForge."] = "复制此链接以在CurseForge上打开Smart PvP Tab Targeting。"

-- Quick Toggles Dashboard
L["QUICK_TOGGLES_DESC"] = "从一个位置切换你的主要冷却类别。"

-- Danger Zone / Maintenance
L["DANGER_ZONE_DESC"] = "此操作无法撤消。你的配置文件将被完全重置，界面将重新加载。"
L["MAINTENANCE_DESC"] = "将此类别恢复为出厂默认设置。其他类别不受影响。"

-- Category Descriptions
L["ACTIONBAR_DESC"] = "自定义你的主动作条上的冷却样式，包括Bartender4、Dominos和ElvUI动作条。"
L["NAMEPLATE_DESC"] = "设置敌人和友好姓名板上显示的冷却样式（Plater、KuiNameplates等）。"
L["UNITFRAME_DESC"] = "调整玩家、目标和焦点单位框架上的冷却样式。"
L["COOLDOWNMANAGER_DESC"] = "冷却管理器查看器的共享图标样式。倒计时文字大小可为基础、实用和增益图标查看器独立设置。"
L["MINICC_DESC"] = "MiniCC冷却图标的专用样式。支持MiniCC的控场图标、姓名板、头像和覆盖样式模块（当MiniCC加载时）。"
L["OTHERS_DESC"] = "不属于其他类别的冷却的汇总（背包、菜单、杂项插件）。"

-- Dynamic Text Colors
L["Dynamic Text Colors"] = "动态文字颜色"
L["Color by Remaining Time"] = "根据剩余时间着色"
L["Dynamically colors the countdown text based on how much time is left."] = "根据剩余时间动态为倒计时文字着色。"
L["DYNAMIC_COLORS_DESC"] = "根据剩余冷却时间改变文字颜色。启用时覆盖上方的静态颜色。"
L["DYNAMIC_COLORS_GENERAL_DESC"] = "将相同的剩余时间阈值应用于每个启用的MiniCE类别，包括紧凑队伍/团队光环文字。当暴雪暴露秘密值时，使用午夜安全的持续时间处理。"
L["Expiring Soon"] = "即将结束"
L["Short Duration"] = "短时"
L["Long Duration"] = "长时"
L["Beyond Thresholds"] = "超出阈值"
L["Threshold (seconds)"] = "阈值（秒）"
L["Default Color"] = "默认颜色"
L["Color used when the remaining time exceeds all thresholds."] = "当剩余时间超出所有阈值时使用的颜色。"

-- Abbreviation
L["Abbreviate Above"] = "缩写阈值"
L["Abbreviate Above (seconds)"] = "缩写阈值（秒）"
L["Cooldown numbers above this threshold will be abbreviated (e.g. 5m instead of 300)."] = "超过此阈值的冷却数字将被缩写（例如显示5m而不是300）。"
L["ABBREV_THRESHOLD_DESC"] = "控制冷却数字何时切换到缩写格式。超过此阈值的计时器显示缩短的值，如5m或1h。"