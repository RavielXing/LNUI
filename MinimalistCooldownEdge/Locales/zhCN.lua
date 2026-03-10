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

-- Group Headers
L["General"] = "常规"
L["Typography (Cooldown Numbers)"] = "字体（冷却数字）"
L["Swipe Animation"] = "扫描动画"
L["Stack Counters / Charges"] = "层数计数/充能"
L["Maintenance"] = "维护"
L["Danger Zone"] = "危险区域"
L["Style"] = "样式"
L["Positioning"] = "定位"
L["CooldownManager Viewers"] = "冷却管理器查看器"
L["MiniCC Frame Types"] = "MiniCC框架类型"

-- Toggles & Settings
L["Enable %s"] = "启用 %s"
L["Toggle styling for this category."] = "切换此分类的样式。"
L["Font Face"] = "字体"
L["Font"] = "字体"
L["Size"] = "大小"
L["Outline"] = "描边"
L["Color"] = "颜色"
L["Hide Numbers"] = "隐藏数字"
L["Hide the text entirely (useful if you only want the swipe edge or stacks)."] = "完全隐藏文字（如果你只想要扫描边缘或层数时有用）。"
L["Anchor Point"] = "锚点"
L["Offset X"] = "X偏移"
L["Offset Y"] = "Y偏移"
L["Essential Viewer Size"] = "必要查看器大小"
L["Utility Viewer Size"] = "实用查看器大小"
L["Buff Icon Viewer Size"] = "增益图标查看器大小"
L["CC Text Size"] = "CC文字大小"
L["Nameplates Text Size"] = "姓名板文字大小"
L["Portraits Text Size"] = "头像文字大小"
L["Alerts / Overlay Text Size"] = "警报/覆盖文字大小"
L["Toggle Test Icons"] = "切换测试图标"
L["Show Swipe Edge"] = "显示扫描边缘"
L["Shows the white line indicating cooldown progress."] = "显示指示冷却进度的白线。"
L["Edge Thickness"] = "边缘厚度"
L["Scale of the swipe line (1.0 = Default)."] = "扫描线的缩放比例（1.0 = 默认）。"
L["Customize Stack Text"] = "自定义层数文字"
L["Take control over the charge counter (e.g., 2 stacks of Conflagrate)."] = "控制充能计数器（例如，燃烧的2层）。"
L["Reset %s"] = "重置 %s"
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
L["Resets the entire profile to default values and reloads the UI."] = "将整个配置文件重置为默认值并重新加载UI。"

-- Banner
L["BANNER_DESC"] = "极简配置你的冷却。选择左侧的分类开始。"

-- Chat Messages
L["%s settings reset."] = "%s 设置已重置。"
L["Profile reset. Reloading UI..."] = "配置文件已重置。正在重新加载UI..."

-- Status Indicators
L["ON"] = "开"
L["OFF"] = "关"

-- General Dashboard
L["Enable categories styling"] = "启用分类样式"
L["LIVE_CONTROLS_DESC"] = "更改立即生效。只保留你积极使用的分类启用，以获得更简洁的设置。"

-- Links
L["Copy this link to open the CurseForge project page in your browser."] = "复制此链接在浏览器中打开CurseForge项目页面。"
L["Copy this link to view other projects from Anahkas on CurseForge."] = "复制此链接在CurseForge上查看Anahkas的其他项目。"

-- Help
L["Help & Support"] = "帮助与支持"
L["Project"] = "项目"
L["Useful Addons"] = "有用的插件"
L["Support & Feedback"] = "支持与反馈"
L["MCE_HELP_INTRO"] = "快速项目链接和一些值得尝试的插件。"
L["HELP_SUPPORT_DESC"] = "始终欢迎建议和反馈。\n\n如果你发现错误或有功能想法，请随时在CurseForge上留言或发送私信。"
L["HELP_COMPANION_DESC"] = "与MiniCE搭配良好的简洁选择。"
L["HELP_MINICC_DESC"] = "紧凑的CC追踪器。MiniCE也可以样式化其文字。"
L["Copy this link to open the MiniCC CurseForge page in your browser."] = "复制此链接在浏览器中打开MiniCC的CurseForge页面。"
L["HELP_PVPTAB_DESC"] = "使TAB键仅在PvP中目标玩家。非常适合竞技场和战场。"
L["Copy this link to open Smart PvP Tab Targeting on CurseForge."] = "复制此链接在CurseForge上打开Smart PvP Tab Targeting。"

-- Quick Toggles Dashboard
L["QUICK_TOGGLES_DESC"] = "从一个地方切换你的主要冷却分类。"

-- Danger Zone / Maintenance
L["DANGER_ZONE_DESC"] = "此操作无法撤销。你的配置文件将被完全重置，UI将重新加载。"
L["MAINTENANCE_DESC"] = "将此分类恢复为出厂默认值。其他分类不受影响。"

-- Category Descriptions
L["ACTIONBAR_DESC"] = "自定义主要动作条上的冷却，包括Bartender4、Dominos和ElvUI动作条。"
L["NAMEPLATE_DESC"] = "样式化显示在敌友姓名板上的冷却（Plater、KuiNameplates等）。"
L["UNITFRAME_DESC"] = "调整玩家、目标和焦点单位框架上的冷却样式。"
L["COOLDOWNMANAGER_DESC"] = "CooldownManager查看器的共享图标样式。可以为必要、实用和增益图标查看器独立设置倒计时文字大小。"
L["MINICC_DESC"] = "MiniCC冷却图标的专用样式。当加载MiniCC时，支持MiniCC的控制技能图标、姓名板、头像和覆盖样式模块。"
L["OTHERS_DESC"] = "不属其他分类的冷却的总称（背包、菜单、杂项插件）。"

-- Dynamic Text Colors
L["Dynamic Text Colors"] = "动态文字颜色"
L["Color by Remaining Time"] = "根据剩余时间着色"
L["Dynamically colors the countdown text based on how much time is left."] = "根据剩余时间动态着色倒计时文字。"
L["DYNAMIC_COLORS_DESC"] = "根据剩余冷却时间改变文字颜色。启用时覆盖上述静态颜色。"
L["Expiring Soon"] = "即将结束"
L["Short Duration"] = "短持续时间"
L["Long Duration"] = "长持续时间"
L["Beyond Thresholds"] = "超出阈值"
L["Threshold (seconds)"] = "阈值（秒）"
L["Default Color"] = "默认颜色"
L["Color used when the remaining time exceeds all thresholds."] = "剩余时间超出所有阈值时使用的颜色。"